//! The fixtures under `tests/` and how a compiler is checked against their
//! headers (format: docs/evals/conformance.md): shared by the conformance
//! harness (stage0) and the self-hosting tests (the self-hosted compiler).
#![allow(dead_code)]

use std::io::Write;
use std::path::{Path, PathBuf};
use std::process::{Command, Output, Stdio};

/// The milestone in progress. Its fixtures run too: a fixture is committed
/// with the feature it tests, so one that is "not yet due" would only go
/// unchecked. Later milestones' fixtures are skipped.
pub const MILESTONE: &str = "v0.09";

/// The repository root.
pub fn root() -> PathBuf {
    Path::new(env!("CARGO_MANIFEST_DIR")).parent().unwrap().to_path_buf()
}

/// The fixtures under `dir`: files, and package directories as one each.
pub fn collect(dir: &Path, out: &mut Vec<PathBuf>) {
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
pub struct Headers {
    pub spec: Vec<String>,
    pub since: Option<String>,
    pub stdout: Option<Vec<u8>>,
    pub stderr: Option<Vec<u8>>,
    pub stderr_contains: Vec<String>,
    pub exit: i32,
    pub args: Vec<String>,
    /// Bytes for the program's standard input (empty if not given).
    pub stdin: Vec<u8>,
    /// `// command: test` runs the fixture with `andlang test` instead of
    /// `run` (or `check`, for diagnostics) ([items.test]).
    pub test_command: bool,
    pub expect_errors: Vec<String>,
    pub expect_warnings: Vec<String>,
    pub no_other: bool,
}

pub fn unescape(s: &str) -> Vec<u8> {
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

pub fn headers(path: &Path) -> Result<Headers, String> {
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

pub fn rel(p: &Path) -> String {
    p.strip_prefix(root()).unwrap_or(p).to_string_lossy().into_owned()
}

pub fn show(bytes: &[u8]) -> String {
    format!("{:?}", String::from_utf8_lossy(bytes))
}

pub fn applies(h: &Headers) -> bool {
    // Milestones compare as version strings with a fixed format (v0.NN).
    h.since.as_deref().is_none_or(|s| s <= MILESTONE)
}

pub fn check_run(mut compiler: Command, path: &Path, h: &Headers) -> Result<(), String> {
    let mut child = compiler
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
