//! Conformance harness: runs every test under `tests/run` and
//! `tests/compile_fail` at the repository root (format:
//! docs/evals/conformance.md), plus determinism checks.

use std::path::{Path, PathBuf};
use std::process::{Command, Output};

const MILESTONE: &str = "v0.01";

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
    expect_errors: Vec<String>,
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
    let text = std::fs::read_to_string(path).map_err(|e| e.to_string())?;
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
            "expect-error" => h.expect_errors.push(value.trim().to_string()),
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
    let out: Output = andlang()
        .args(["run", "--error-format=short", &rel(path), "--"])
        .args(&h.args)
        .output()
        .map_err(|e| e.to_string())?;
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
            let code = rest.split(']').next()?;
            let mut parts = loc.rsplitn(3, ':');
            let col = parts.next()?;
            let line = parts.next()?;
            Some(format!("{} at {}:{}", code, line, col))
        })
        .collect()
}

fn check_fail(path: &Path, h: &Headers) -> Result<(), String> {
    let out =
        andlang().args(["check", "--error-format=short", &rel(path)]).output().map_err(|e| e.to_string())?;
    let stderr = String::from_utf8_lossy(&out.stderr).into_owned();
    let got = diagnostics(&stderr);
    let mut problems = Vec::new();
    if out.status.code() != Some(1) {
        problems.push(format!("compiler exit code {:?} (expected 1)", out.status.code()));
    }
    for want in &h.expect_errors {
        if !got.contains(want) {
            problems.push(format!("missing `{}`", want));
        }
    }
    if h.no_other {
        for g in &got {
            if !h.expect_errors.contains(g) {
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
    let mut run = Vec::new();
    let mut fail = Vec::new();
    collect(&root.join("tests/run"), &mut run);
    collect(&root.join("tests/compile_fail"), &mut fail);
    assert!(!run.is_empty() && !fail.is_empty(), "no tests found under {}", root.display());

    let mut failures = Vec::new();
    let mut passed = 0;
    for (paths, kind) in [(&run, "run"), (&fail, "compile_fail")] {
        for p in paths.iter() {
            let result = headers(p).and_then(|h| {
                if !applies(&h) {
                    return Ok(());
                }
                if kind == "run" {
                    check_run(p, &h)
                } else {
                    check_fail(p, &h)
                }
            });
            match result {
                Ok(()) => passed += 1,
                Err(e) => failures.push(format!("FAIL {}: {}", rel(p), e)),
            }
        }
    }
    eprintln!("conformance: {} passed, {} failed", passed, failures.len());
    if !failures.is_empty() {
        panic!("\n{}\n", failures.join("\n"));
    }
}

/// Emitting C twice, from different working directories and paths, gives
/// byte-identical output (v0.01 exit criterion; v0.1 criterion 6).
#[test]
fn deterministic_c_output() {
    let root = repo_root();
    let mut run = Vec::new();
    collect(&root.join("tests/run"), &mut run);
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
