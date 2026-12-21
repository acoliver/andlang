//! The v0.09 `lox_interpreter` criterion: the Lox interpreter written in
//! Andlang passes the Crafting Interpreters test suite, judged as the book's
//! runner (`tool/bin/test.dart`) judges jlox. The suite is vendored in
//! tests/maturity/lox_interpreter/lox (see its README).

mod fixtures;

use fixtures::compiler::selected;
use std::path::{Path, PathBuf};
use std::process::Command;

fn repo_root() -> PathBuf {
    Path::new(env!("CARGO_MANIFEST_DIR")).parent().unwrap().to_path_buf()
}

/// Tests the book skips for jlox: other chapters' suites, benchmarks, NaN
/// equality on boxed doubles, and clox's fixed limits.
const SKIPPED_DIRS: &[&str] = &["test/scanning/", "test/expressions/", "test/benchmark/"];
const SKIPPED_FILES: &[&str] = &[
    "test/number/nan_equality.lox",
    "test/limit/loop_too_large.lox",
    "test/limit/no_reuse_constants.lox",
    "test/limit/too_many_constants.lox",
    "test/limit/too_many_locals.lox",
    "test/limit/too_many_upvalues.lox",
    "test/limit/stack_overflow.lox",
];

fn lox_files(dir: &Path, out: &mut Vec<PathBuf>) {
    let mut entries: Vec<_> = std::fs::read_dir(dir).unwrap().map(|e| e.unwrap().path()).collect();
    entries.sort();
    for p in entries {
        if p.is_dir() {
            lox_files(&p, out);
        } else if p.extension().is_some_and(|e| e == "lox") {
            out.push(p);
        }
    }
}

/// What a test expects, from its `// expect...` and `// Error...` comments.
#[derive(Default)]
struct Expected {
    output: Vec<String>,
    errors: Vec<String>,
    /// The line and message of an expected runtime error.
    runtime: Option<(usize, String)>,
    exit: i32,
}

fn after<'a>(line: &'a str, marker: &str) -> Option<&'a str> {
    line.find(marker).map(|i| &line[i + marker.len()..])
}

fn expected(text: &str) -> Expected {
    let mut e = Expected::default();
    for (i, line) in text.lines().enumerate() {
        let n = i + 1;
        if let Some(rest) = after(line, "// expect: ") {
            e.output.push(rest.to_string());
        } else if let Some(rest) = after(line, "// expect runtime error: ") {
            e.runtime = Some((n, rest.to_string()));
            e.exit = 70;
        } else if let Some(rest) = after(line, "// Error") {
            e.errors.push(format!("[{n}] Error{rest}"));
            e.exit = 65;
        } else if let Some(rest) = after(line, "// [") {
            // `// [line N] Error...`, or `[java line N]`/`[c line N]` for
            // one implementation only.
            let rest = rest.strip_prefix("java ").unwrap_or(rest);
            if let Some(rest) = rest.strip_prefix("line ") {
                let (num, msg) = rest.split_once("] ").unwrap();
                e.errors.push(format!("[{num}] {msg}"));
                e.exit = 65;
            }
        }
    }
    e
}

/// `[line N] Error...` or `[line N] Error at 'x': ...` as `[N] Error...`.
fn reported_error(line: &str) -> Option<String> {
    let rest = line.strip_prefix("[line ")?;
    let (num, msg) = rest.split_once("] ")?;
    msg.starts_with("Error").then(|| format!("[{num}] {msg}"))
}

fn check(exe: &Path, path: &Path) -> Vec<String> {
    let text = std::fs::read_to_string(path).unwrap();
    let want = expected(&text);
    let out = Command::new(exe).arg(path).output().unwrap();
    let stdout = String::from_utf8_lossy(&out.stdout);
    let stderr = String::from_utf8_lossy(&out.stderr);
    let mut problems = Vec::new();
    let got: Vec<&str> = stdout.lines().collect();
    if got != want.output {
        problems.push(format!("output {:?}, expected {:?}", got, want.output));
    }
    let errors: Vec<&str> = stderr.lines().filter(|l| !l.is_empty()).collect();
    match &want.runtime {
        Some((line, msg)) => {
            if errors.first() != Some(&msg.as_str())
                || errors.get(1) != Some(&format!("[line {line}]").as_str())
            {
                problems.push(format!("stderr {errors:?}, expected runtime error `{msg}` on line {line}"));
            }
        }
        None => {
            let reported: Vec<Option<String>> = errors.iter().map(|l| reported_error(l)).collect();
            for (line, r) in errors.iter().zip(&reported) {
                if !r.as_ref().is_some_and(|r| want.errors.contains(r)) {
                    problems.push(format!("unexpected stderr `{line}`"));
                }
            }
            for e in &want.errors {
                if !reported.contains(&Some(e.clone())) {
                    problems.push(format!("missing error `{e}`"));
                }
            }
        }
    }
    if out.status.code() != Some(want.exit) {
        problems.push(format!("exit {:?}, expected {}", out.status.code(), want.exit));
    }
    problems
}

#[test]
fn lox_interpreter_passes_the_crafting_interpreters_suite() {
    let root = repo_root();
    let dir = std::env::temp_dir().join(format!("andlang-lox-{}", std::process::id()));
    std::fs::create_dir_all(&dir).unwrap();
    let exe = dir.join("lox_interpreter");
    let sel = selected();
    let status = fixtures::compiler::command_for(&sel)
        .args(["build", "--release", "tests/maturity/lox_interpreter", "-o"])
        .arg(&exe)
        .status()
        .unwrap();
    assert!(status.success(), "building lox_interpreter failed");

    let suite = root.join("tests/maturity/lox_interpreter/lox");
    let mut files = Vec::new();
    lox_files(&suite.join("test"), &mut files);
    let mut ran = 0;
    let mut failures = Vec::new();
    for path in &files {
        let rel = path.strip_prefix(&suite).unwrap().to_string_lossy().replace('\\', "/");
        if SKIPPED_DIRS.iter().any(|d| rel.starts_with(d)) || SKIPPED_FILES.contains(&rel.as_str()) {
            continue;
        }
        ran += 1;
        let problems = check(&exe, path);
        if !problems.is_empty() {
            failures.push(format!("{rel}: {}", problems.join("; ")));
        }
    }
    std::fs::remove_dir_all(&dir).ok();
    assert!(ran > 200, "only {ran} Lox tests found");
    assert!(failures.is_empty(), "{} of {ran} Lox tests failed:\n{}", failures.len(), failures.join("\n"));
}
