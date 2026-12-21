//! Regression tests for generic-closer diagnostics and `lex`/`parse`
//! with no file: v0.2 reports `>` for a malformed angle list, v0.1
//! keeps `]`, and a version selector alone is a usage error (exit 2).

mod fixtures;

use std::path::{Path, PathBuf};
use std::process::Command;
use std::sync::OnceLock;

fn compiler() -> &'static Path {
    static EXE: OnceLock<PathBuf> = OnceLock::new();
    EXE.get_or_init(|| fixtures::build_stage1("andlang-angle-cli-stage1"))
}

fn scratch(name: &str, text: &str) -> PathBuf {
    let dir = Path::new(env!("CARGO_TARGET_TMPDIR")).join("angle-cli");
    std::fs::create_dir_all(&dir).unwrap();
    let path = dir.join(name);
    std::fs::write(&path, text).unwrap();
    path
}

fn check(path: &Path, version: &str) -> std::process::Output {
    Command::new(compiler())
        .current_dir(fixtures::root())
        .args(["check", "--error-format=short", &format!("--language-version={version}")])
        .arg(path)
        .output()
        .unwrap()
}

fn assert_closer(path: &Path, version: &str, closer: &str) {
    let out = check(path, version);
    assert_eq!(out.status.code(), Some(1), "check should reject:\n{}", String::from_utf8_lossy(&out.stderr));
    let stderr = String::from_utf8_lossy(&out.stderr);
    let want = format!("expected `,` or `{closer}`, found");
    assert!(stderr.contains(&want), "expected `{want}` in:\n{stderr}");
    assert!(!stderr.contains(&format!("expected `,` or `{}`", if closer == ">" { "]" } else { ">" })));
}

#[test]
fn v02_generic_closer_is_angle() {
    assert_closer(&scratch("type-arg.and", "fn bad(x: List<i32) {}\n"), "v0.2", ">");
    assert_closer(&scratch("param-list.and", "fn bad<T()\n"), "v0.2", ">");
}

#[test]
fn v01_generic_closer_is_bracket() {
    assert_closer(&scratch("type-arg-v01.and", "fn bad(x: List[i32) {}\n"), "v0.1", "]");
    assert_closer(&scratch("param-list-v01.and", "fn bad[T()\n"), "v0.1", "]");
}

#[test]
fn lex_and_parse_need_a_file_with_only_a_version() {
    for command in ["lex", "parse"] {
        let out = Command::new(compiler()).args([command, "--language-version=v0.2"]).output().unwrap();
        assert_eq!(out.status.code(), Some(2), "{command} should exit 2 with no file");
        assert!(out.stdout.is_empty(), "{command} printed output with no file");
        assert!(
            String::from_utf8_lossy(&out.stderr).contains(&format!("`{command}` needs at least one FILE")),
            "{command} should name the missing file in:\n{}",
            String::from_utf8_lossy(&out.stderr)
        );
    }
}
