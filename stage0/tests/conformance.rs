//! Conformance harness: runs every test under `tests/run`,
//! `tests/maturity`, `tests/compile_fail` and `tests/check` at the
//! repository root (format:
//! docs/evals/conformance.md), plus determinism checks.

mod common;

use common::spec_labels;
use std::io::Write;
use std::path::{Path, PathBuf};
use std::process::{Command, Output, Stdio};

/// The milestone in progress. Its fixtures run too: a fixture is committed
/// with the feature it tests, so one that is "not yet due" would only go
/// unchecked. Later milestones' fixtures are skipped.
const MILESTONE: &str = "v0.09";

fn repo_root() -> PathBuf {
    Path::new(env!("CARGO_MANIFEST_DIR")).parent().unwrap().to_path_buf()
}

fn andlang() -> Command {
    let mut c = Command::new(env!("CARGO_BIN_EXE_andlang"));
    c.current_dir(repo_root());
    c.env("ANDLANG_CACHE_DIR", cache_dir());
    c
}

fn cache_dir() -> PathBuf {
    Path::new(env!("CARGO_TARGET_TMPDIR")).join("andlang-cache")
}

fn collect(dir: &Path, out: &mut Vec<PathBuf>) {
    // A package is one test program. Its imported files are not standalone tests.
    if dir.join("andlang.toml").is_file() {
        out.push(dir.to_owned());
        return;
    }
    let Ok(entries) = std::fs::read_dir(dir) else { return };
    let mut entries: Vec<_> = entries.flatten().map(|e| e.path()).collect();
    entries.sort();
    for p in entries {
        if p.is_dir() {
            collect(&p, out);
        } else if p.extension().is_some_and(|e| e == "and") {
            out.push(p);
        }
    }
}

#[derive(Default, Debug)]
struct Headers {
    spec: Vec<String>,
    since: Option<String>,
    stdout: Option<Vec<u8>>,
    stderr: Option<Vec<u8>>,
    stderr_contains: Vec<String>,
    exit: i32,
    args: Vec<String>,
    /// Bytes for the program's standard input (empty if not given).
    stdin: Vec<u8>,
    /// `// command: test` runs the fixture with `andlang test` instead of
    /// `run` (or `check`, for diagnostics) ([items.test]).
    test_command: bool,
    expect_errors: Vec<String>,
    expect_warnings: Vec<String>,
    no_other: bool,
}

fn unescape(s: &str) -> Vec<u8> {
    let mut out = Vec::new();
    let mut chars = s.chars();
    while let Some(c) = chars.next() {
        if c == '\\' {
            match chars.next() {
                Some('n') => out.push(b'\n'),
                Some('t') => out.push(b'\t'),
                Some('\\') => out.push(b'\\'),
                Some('0') => out.push(0),
                // `\xHH`: one byte, for input that is not UTF-8.
                Some('x') => {
                    let hex: String = chars.by_ref().take(2).collect();
                    out.push(u8::from_str_radix(&hex, 16).expect("two hex digits after `\\x`"));
                }
                Some(o) => {
                    out.push(b'\\');
                    out.extend(o.to_string().as_bytes());
                }
                None => out.push(b'\\'),
            }
        } else {
            out.extend(c.to_string().as_bytes());
        }
    }
    out
}

fn headers(path: &Path) -> Result<Headers, String> {
    let entry;
    let path = if path.is_dir() {
        entry = path.join("src/main.and");
        &entry
    } else {
        path
    };
    let text = std::fs::read_to_string(path).map_err(|e| e.to_string())?;
    // A leading byte order mark is ignored, as the compiler ignores it ([lex.source]).
    let text = text.strip_prefix('\u{feff}').unwrap_or(&text);
    let mut h = Headers::default();
    for line in text.lines() {
        let Some(rest) = line.strip_prefix("// ") else { break };
        let (key, value) = match rest.split_once(':') {
            Some((k, v)) => (k.trim(), v.strip_prefix(' ').unwrap_or(v)),
            None => (rest.trim(), ""),
        };
        match key {
            "spec" => h.spec = value.split(',').map(|s| s.trim().to_string()).collect(),
            "since" => h.since = Some(value.trim().to_string()),
            "profile" => {}
            "stdout" => h.stdout = Some(unescape(value)),
            "stdout-file" => {
                let p = path.parent().unwrap().join(value.trim());
                h.stdout = Some(std::fs::read(&p).map_err(|e| format!("{}: {}", p.display(), e))?);
            }
            "stderr" => h.stderr = Some(unescape(value)),
            "stderr-contains" => h.stderr_contains.push(value.to_string()),
            "exit" => h.exit = value.trim().parse().map_err(|_| format!("bad exit: {}", value))?,
            "args" => h.args = value.split_whitespace().map(String::from).collect(),
            "stdin" => h.stdin = unescape(value),
            "command" if value.trim() == "test" => h.test_command = true,
            "command" => return Err(format!("unknown command `{}`: only `test` can be given", value.trim())),
            "stdin-file" => {
                let p = path.parent().unwrap().join(value.trim());
                h.stdin = std::fs::read(&p).map_err(|e| format!("{}: {}", p.display(), e))?;
            }
            "expect-error" => h.expect_errors.push(value.trim().to_string()),
            "expect-warning" => h.expect_warnings.push(value.trim().to_string()),
            "no-other-diagnostics" => h.no_other = true,
            _ => break, // first ordinary comment ends the header
        }
    }
    if h.spec.is_empty() {
        return Err("missing `// spec:` header".into());
    }
    Ok(h)
}

fn rel(p: &Path) -> String {
    p.strip_prefix(repo_root()).unwrap_or(p).to_string_lossy().into_owned()
}

fn show(bytes: &[u8]) -> String {
    format!("{:?}", String::from_utf8_lossy(bytes))
}

fn applies(h: &Headers) -> bool {
    // Milestones compare as version strings with a fixed format (v0.NN).
    h.since.as_deref().is_none_or(|s| s <= MILESTONE)
}

fn check_run(path: &Path, h: &Headers) -> Result<(), String> {
    let mut child = andlang()
        .args([if h.test_command { "test" } else { "run" }, "--error-format=short", &rel(path), "--"])
        .env_remove("ANDLANG_BACKTRACE")
        .args(&h.args)
        .stdin(Stdio::piped())
        .stdout(Stdio::piped())
        .stderr(Stdio::piped())
        .spawn()
        .map_err(|e| e.to_string())?;
    // Small inputs fit the pipe buffer; the compiler does not read stdin.
    let mut stdin = child.stdin.take().expect("piped stdin");
    stdin.write_all(&h.stdin).map_err(|e| e.to_string())?;
    drop(stdin);
    let out: Output = child.wait_with_output().map_err(|e| e.to_string())?;
    let mut problems = Vec::new();
    let code = out.status.code().unwrap_or(-1);
    if code != h.exit {
        problems.push(format!("exit code {} (expected {})", code, h.exit));
    }
    let want_stdout = h.stdout.clone().unwrap_or_default();
    if out.stdout != want_stdout {
        problems.push(format!("stdout {} (expected {})", show(&out.stdout), show(&want_stdout)));
    }
    if let Some(want) = &h.stderr {
        if &out.stderr != want {
            problems.push(format!("stderr {} (expected {})", show(&out.stderr), show(want)));
        }
    } else if h.stderr_contains.is_empty() && !out.stderr.is_empty() {
        problems.push(format!("unexpected stderr {}", show(&out.stderr)));
    }
    let stderr = String::from_utf8_lossy(&out.stderr);
    for s in &h.stderr_contains {
        if !stderr.contains(s.as_str()) {
            problems.push(format!("stderr does not contain {:?}", s));
        }
    }
    if problems.is_empty() {
        Ok(())
    } else {
        Err(problems.join("; "))
    }
}

/// Parses `path:L:C: error[CODE]: msg` lines into `CODE at L:C`.
fn diagnostics(stderr: &str) -> Vec<String> {
    stderr
        .lines()
        .filter_map(|l| {
            let (loc, rest) = l.split_once(": error[").or_else(|| l.split_once(": warning["))?;
            // Diagnostics inside the file only (not `error[E0002]` lines).
            if !loc.contains(".and:") {
                return None;
            }
            let code = rest.split(']').next()?;
            let mut parts = loc.rsplitn(3, ':');
            let col = parts.next()?;
            let line = parts.next()?;
            Some(format!("{} at {}:{}", code, line, col))
        })
        .collect()
}

/// `compile_fail` tests must be rejected (exit 1); `check` tests must be
/// accepted (exit 0). Both compare the listed diagnostics.
fn check_diagnostics(path: &Path, h: &Headers, expect_exit: i32) -> Result<(), String> {
    let command = if h.test_command { "test" } else { "check" };
    let out =
        andlang().args([command, "--error-format=short", &rel(path)]).output().map_err(|e| e.to_string())?;
    let stderr = String::from_utf8_lossy(&out.stderr).into_owned();
    let got = diagnostics(&stderr);
    let mut problems = Vec::new();
    if out.status.code() != Some(expect_exit) {
        problems.push(format!("compiler exit code {:?} (expected {})", out.status.code(), expect_exit));
    }
    for text in &h.stderr_contains {
        if !stderr.contains(text) {
            problems.push(format!("stderr does not contain `{}`", text));
        }
    }
    let expected: Vec<&String> = h.expect_errors.iter().chain(&h.expect_warnings).collect();
    for want in &expected {
        if !got.contains(want) {
            problems.push(format!("missing `{}`", want));
        }
    }
    if h.no_other {
        for g in &got {
            if !expected.contains(&g) {
                problems.push(format!("unexpected `{}`", g));
            }
        }
    }
    if problems.is_empty() {
        Ok(())
    } else {
        Err(format!("{}\n    compiler output:\n{}", problems.join("; "), indent(&stderr)))
    }
}

fn indent(s: &str) -> String {
    s.lines().map(|l| format!("      {}\n", l)).collect()
}

#[test]
fn conformance() {
    let root = repo_root();
    let mut tests: Vec<(PathBuf, &str)> = Vec::new();
    for kind in ["run", "maturity", "compile_fail", "check"] {
        let mut paths = Vec::new();
        collect(&root.join("tests").join(kind), &mut paths);
        tests.extend(paths.into_iter().map(|p| (p, kind)));
    }
    assert!(tests.len() > 10, "no tests found under {}", root.display());

    let labels = spec_labels(&root);
    let mut failures = Vec::new();
    let (mut passed, mut not_due) = (0, 0);
    for (p, kind) in &tests {
        let h = match headers(p) {
            Ok(h) => h,
            Err(e) => {
                failures.push(format!("FAIL {}: {}", rel(p), e));
                continue;
            }
        };
        if let Some(l) = h.spec.iter().find(|l| !labels.contains(l.as_str())) {
            failures.push(format!("FAIL {}: `{}` is not a label in docs/spec/full", rel(p), l));
            continue;
        }
        if !applies(&h) {
            not_due += 1;
            continue;
        }
        let result = match *kind {
            "run" | "maturity" => check_run(p, &h),
            "compile_fail" => check_diagnostics(p, &h, 1),
            _ => check_diagnostics(p, &h, 0),
        };
        match result {
            Ok(()) => passed += 1,
            Err(e) => failures.push(format!("FAIL {}: {}", rel(p), e)),
        }
    }
    eprintln!("conformance: {} passed, {} failed, {} not yet due", passed, failures.len(), not_due);
    if !failures.is_empty() {
        panic!("\n{}\n", failures.join("\n"));
    }
}

#[test]
fn library_panic_source_frame() {
    for (file, expected) in [
        (
            "nested_library_caller.and",
            "panic: key not found in the map\n  at nested_library_caller.and:17:15\n  in std/map.and:196:58\n",
        ),
        (
            "list_capacity.and",
            "panic: capacity overflow\n  at list_capacity.and:6:16\n  in std/list.and:45:24\n",
        ),
        (
            "expect_err.and",
            "panic: load failed: -7\n  at expect_err.and:9:15\n  in std/prelude.and:68:19\n",
        ),
    ] {
        let out = andlang()
            .args(["run", &format!("tests/run/panic/{file}")])
            .env("ANDLANG_BACKTRACE", "1")
            .output()
            .unwrap();
        assert_eq!(out.status.code(), Some(101), "{file}");
        assert_eq!(String::from_utf8_lossy(&out.stderr), expected, "{file}");
    }
}

/// Emitting C twice, from different working directories and paths, gives
/// byte-identical output (v0.01 exit criterion; v0.1 criterion 6).
#[test]
fn deterministic_c_output() {
    let root = repo_root();
    let mut run = Vec::new();
    collect(&root.join("tests/run"), &mut run);
    collect(&root.join("tests/maturity"), &mut run);
    for p in &run {
        let a = andlang().args(["emit-c", &rel(p)]).output().unwrap();
        let b = Command::new(env!("CARGO_BIN_EXE_andlang"))
            .current_dir(p.parent().unwrap())
            .args(["emit-c", p.file_name().unwrap().to_str().unwrap()])
            .env("ANDLANG_HASH_SEED", "different")
            .output()
            .unwrap();
        assert!(a.status.success(), "{}: {}", rel(p), String::from_utf8_lossy(&a.stderr));
        assert_eq!(a.stdout, b.stdout, "{}: C output differs between runs", rel(p));
        let text = String::from_utf8_lossy(&a.stdout);
        assert!(!text.contains(&*root.to_string_lossy()), "{}: C output contains an absolute path", rel(p));
    }
}
