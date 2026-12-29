//! Gate 5 #243: v0.2 angle-bracket formatting in `andlang fmt`.
//!
//! Regression tests for the formatter only: a generic close followed
//! by `=` or `(` must take a space on the first pass, a generic inside
//! a string interpolation must not disturb the bracket stack, binary
//! operators after a generic close keep their spaces, and closing
//! braces after a generic close keep the space the v0.1 printer gives
//! them. Each case runs `fmt` twice (first and second pass) and then
//! `fmt --check`, and the v0.1 cases pin the unmodified HEAD output.

mod fixtures;

use std::path::{Path, PathBuf};
use std::process::Command;
use std::sync::OnceLock;

fn compiler() -> &'static Path {
    static EXE: OnceLock<PathBuf> = OnceLock::new();
    EXE.get_or_init(|| fixtures::build_stage1("andlang-angle-format-stage1"))
}

fn scratch(name: &str, text: &str) -> PathBuf {
    let dir = Path::new(env!("CARGO_TARGET_TMPDIR")).join("angle-format");
    std::fs::create_dir_all(&dir).unwrap();
    let path = dir.join(name);
    std::fs::write(&path, text).unwrap();
    path
}

fn fmt(path: &Path, version: Option<&str>, check: bool) -> std::process::Output {
    let mut cmd = Command::new(compiler());
    cmd.arg("fmt");
    if let Some(v) = version {
        cmd.arg(format!("--language-version={v}"));
    }
    if check {
        cmd.arg("--check");
    }
    cmd.arg(path).output().unwrap()
}

fn assert_fmt_ok(path: &Path, version: Option<&str>) {
    let out = fmt(path, version, false);
    assert!(out.status.success(), "fmt failed:\n{}", String::from_utf8_lossy(&out.stderr));
}

/// Formats `path` twice, asserts the second pass changes nothing, then
/// asserts `fmt --check` is clean. Returns the final text.
fn format_twice_and_check(path: &Path, version: Option<&str>) -> String {
    assert_fmt_ok(path, version);
    let first = std::fs::read_to_string(path).unwrap();
    assert_fmt_ok(path, version);
    let second = std::fs::read_to_string(path).unwrap();
    assert_eq!(second, first, "second fmt pass changed the file");
    let out = fmt(path, version, true);
    assert!(
        out.status.success(),
        "fmt --check failed after formatting:\n{}",
        String::from_utf8_lossy(&out.stderr)
    );
    second
}

#[test]
fn v02_generic_close_takes_space_before_assign_and_paren_on_first_pass() {
    let path = scratch(
        "assign.and",
        "fn main() {\n    var xs: List<i32>=(List.new())\n    var ys: List<List<i32>>=(List.new())\n}\n",
    );
    let out = format_twice_and_check(&path, Some("v0.2"));
    assert_eq!(
        out,
        "fn main() {\n    var xs: List<i32> = (List.new())\n    var ys: List<List<i32>> = (List.new())\n}\n"
    );
    assert!(out.contains("List<i32> = (List.new())"), "first-pass space missing:\n{out}");
    assert!(out.contains("List<List<i32>> = (List.new())"), "nested close space missing:\n{out}");
}

#[test]
fn v02_leading_assign_and_dot_initializer_keep_continuation_indent() {
    let path = scratch(
        "leading.and",
        "fn main() {\n    var zs: List<i32>\n        = List.new()\n    var xs: List<i32> =\n        .new()\n}\n",
    );
    let out = format_twice_and_check(&path, Some("v0.2"));
    assert_eq!(
        out,
        "fn main() {\n    var zs: List<i32>\n        = List.new()\n    var xs: List<i32> =\n        .new()\n}\n"
    );
}

#[test]
fn v02_generic_in_interpolation_does_not_dedent_following_statement() {
    let path = scratch(
        "interp.and",
        "fn id<T>(take v: T) -> T { v }\nfn main() {\n    println(\"{id<i32>(42)}\")\n    println(\"after\")\n}\n",
    );
    let out = format_twice_and_check(&path, Some("v0.2"));
    assert_eq!(
        out,
        "fn id<T>(take v: T) -> T { v }\nfn main() {\n    println(\"{id<i32>(42)}\")\n    println(\"after\")\n}\n"
    );
    assert!(out.contains("    println(\"after\")"), "following println was dedented:\n{out}");
}

#[test]
fn v02_binary_operator_after_generic_close_keeps_spaces() {
    let path = scratch("cmp.and", "fn main() {\n    const ok = a<T> == b<U>\n}\n");
    let out = format_twice_and_check(&path, Some("v0.2"));
    assert_eq!(out, "fn main() {\n    const ok = a<T> == b<U>\n}\n");
    assert!(out.contains("a<T> == b<U>"), "binary operator spacing lost:\n{out}");
}

#[test]
fn v02_struct_generic_close_before_closing_brace_keeps_space() {
    let path = scratch("struct.and", "struct Box<T> { x: List<T> }\nfn main() {}\n");
    let out = format_twice_and_check(&path, Some("v0.2"));
    assert_eq!(out, "struct Box<T> { x: List<T> }\nfn main() {}\n");
}

#[test]
fn v01_struct_bracket_close_before_closing_brace_keeps_space() {
    let path = scratch("struct01.and", "struct Box[T] { x: List[T] }\nfn main() {}\n");
    let out = format_twice_and_check(&path, None);
    assert_eq!(out, "struct Box[T] { x: List[T] }\nfn main() {}\n");
}

#[test]
fn v02_struct_multiline_and_comment_before_closing_brace() {
    let path =
        scratch("struct_comment.and", "struct Box<T> {\n    x: List<T>\n    // note\n}\nfn main() {}\n");
    let out = format_twice_and_check(&path, Some("v0.2"));
    assert_eq!(out, "struct Box<T> {\n    x: List<T>\n    // note\n}\nfn main() {}\n");
}

#[test]
fn v01_comment_and_blank_line_before_closing_brace_follow_original_rules() {
    let path = scratch(
        "blank_comment.and",
        "fn main() {\n    if true {\n        const x = 1\n\n        // note\n\n    }\n}\n",
    );
    let out = format_twice_and_check(&path, None);
    assert_eq!(out, "fn main() {\n    if true {\n        const x = 1\n\n        // note\n    }\n}\n");
}

#[test]
fn v02_comment_and_blank_line_before_closing_brace_follow_original_rules() {
    let path = scratch(
        "blank_comment_v02.and",
        "fn main() {\n    if true {\n        const x = 1\n\n        // note\n\n    }\n}\n",
    );
    let out = format_twice_and_check(&path, Some("v0.2"));
    assert_eq!(out, "fn main() {\n    if true {\n        const x = 1\n\n        // note\n    }\n}\n");
}

#[test]
fn v02_combined_cases_format_idempotently() {
    let path = scratch(
        "combined.and",
        "fn id<T>(take v: T) -> T { v }\nfn main() {\n    var xs: List<i32>=(List.new())\n    var ys: List<List<i32>>=(List.new())\n    var zs: List<i32>\n        = List.new()\n    println(\"{id<i32>(42)}\")\n    println(\"after\")\n    const ok = a<T> == b<U>\n}\n",
    );
    let out = format_twice_and_check(&path, Some("v0.2"));
    assert_eq!(
        out,
        "fn id<T>(take v: T) -> T { v }\nfn main() {\n    var xs: List<i32> = (List.new())\n    var ys: List<List<i32>> = (List.new())\n    var zs: List<i32>\n        = List.new()\n    println(\"{id<i32>(42)}\")\n    println(\"after\")\n    const ok = a<T> == b<U>\n}\n"
    );
}

/// The v0.2 `tests/fmt/v02/*.in.and` pairs, formatted with the selector
/// `fixtures::is_v02` gives them and checked with the same selector.
/// Versioned pairs live here, not in `self_host.rs`, whose shared
/// loop formats `tests/fmt/` with the default v0.1 parse. The
/// top-level `tests/fmt` pairs stay covered there.
#[test]
fn v02_fmt_fixture_pairs_match_their_outputs() {
    let dir = Path::new(env!("CARGO_TARGET_TMPDIR")).join("angle-format/v02-fixtures");
    let _ = std::fs::remove_dir_all(&dir);
    std::fs::create_dir_all(&dir).unwrap();
    let fixtures_dir = fixtures::root().join("tests/fmt/v02");
    let mut names: Vec<String> = std::fs::read_dir(&fixtures_dir)
        .unwrap()
        .filter_map(|e| e.unwrap().file_name().to_str()?.strip_suffix(".in.and").map(str::to_string))
        .collect();
    names.sort();
    assert!(!names.is_empty(), "no v0.2 formatter fixtures in {}", fixtures_dir.display());
    for name in &names {
        let source = fixtures_dir.join(format!("{name}.in.and"));
        assert!(fixtures::is_v02(&source), "{name}.in.and is not declared v0.2");
        let work = dir.join(format!("{name}.and"));
        std::fs::copy(&source, &work).unwrap();
        let out = format_twice_and_check(&work, Some("v0.2"));
        let want = std::fs::read_to_string(fixtures_dir.join(format!("{name}.out.and"))).unwrap();
        assert_eq!(out, want, "{name}");
    }
}
