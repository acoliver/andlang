//! Gate 7 F dependency for #243: the `language-version` marker in the
//! selected std directory. The marker selects the syntax of the
//! prelude and of every imported `std.*` module; an absent marker is
//! v0.1, a marker naming anything else is an error, and the caller's
//! own selection (a standalone flag) never leaks into the std.
//!
//! The angle-sensitive tests use a minimal scratch std written by
//! hand, so they pin the marker to the files that parse as v0.2
//! without re-implementing the generic converter. The loader bundles
//! eight files, so the scratch tree writes all eight, seven of them
//! one inert function, plus a small `std/fs`. The positive
//! real-stdlib checks read the checked-in std through the layout that
//! exists today, and through `ANDLANG_STD_DIR`, so they stay real
//! without editing the checked-in tree.

mod fixtures;

use std::path::{Path, PathBuf};
use std::process::{Command, Output};
use std::sync::OnceLock;

fn compiler() -> &'static Path {
    static EXE: OnceLock<PathBuf> = OnceLock::new();
    EXE.get_or_init(|| fixtures::build_stage1("andlang-std-language-version-stage1"))
}

fn scratch_root() -> PathBuf {
    Path::new(env!("CARGO_TARGET_TMPDIR")).join("std-marker")
}

fn write(path: &Path, text: &str) {
    std::fs::create_dir_all(path.parent().unwrap()).unwrap();
    std::fs::write(path, text).unwrap();
}

/// The checked-in std, at the repo root after the Gate 7 move
/// (`std/`), or `stage0/std` today.
fn checked_in_std(root: &Path) -> PathBuf {
    if root.join("std").is_dir() {
        root.join("std")
    } else {
        root.join("stage0/std")
    }
}

/// The files the loader bundles, in `STD_FILES` order.
const STD_FILES: [&str; 8] = [
    "prelude.and",
    "primitives.and",
    "tuple_cmp.and",
    "tuple_clone_fmt_hash.and",
    "list.and",
    "map.and",
    "arena_id.and",
    "ffi.and",
];

const BRACKET_PRELUDE: &str = r#"@lang("option")
pub enum Option[T] { None, Some(T) }
@lang("result")
pub enum Result[T, E] { Ok(T), Err(E) }
pub fn marker_probe[T](take x: T) -> T { x }
"#;

const ANGLE_PRELUDE: &str = r#"@lang("option")
pub enum Option<T> { None, Some(T) }
@lang("result")
pub enum Result<T, E> { Ok(T), Err(E) }
pub fn marker_probe<T>(take x: T) -> T { x }
"#;

const BRACKET_FS: &str = r#"pub struct FsError { pub code: i32 }
pub fn read_to_string(path: str) -> Result[String, FsError] {
    Err(FsError { code: 1 })
}
"#;

const ANGLE_FS: &str = r#"pub struct FsError { pub code: i32 }
pub fn read_to_string(path: str) -> Result<String, FsError> {
    Err(FsError { code: 1 })
}
"#;

/// A fresh minimal scratch std in the given notation, with no marker.
/// Every bundled file is present, so a pass here also proves the
/// loader read all eight files at the marker's version.
fn scratch_std(name: &str, angle: bool) -> PathBuf {
    let dir = scratch_root().join("std").join(name);
    let _ = std::fs::remove_dir_all(&dir);
    std::fs::create_dir_all(&dir).unwrap();
    write(&dir.join("prelude.and"), if angle { ANGLE_PRELUDE } else { BRACKET_PRELUDE });
    for file in STD_FILES.iter().skip(1) {
        write(&dir.join(file), "pub fn scratch_probe() {}\n");
    }
    write(&dir.join("fs.and"), if angle { ANGLE_FS } else { BRACKET_FS });
    dir
}

fn marker(dir: &Path, contents: &str) {
    write(&dir.join("language-version"), contents);
}

fn check_with_std(path: &Path, std: &Path) -> Output {
    Command::new(compiler())
        .current_dir(fixtures::root())
        .args(["check", "--error-format=short"])
        .arg(path)
        .env("ANDLANG_STD_DIR", std)
        .output()
        .unwrap()
}

fn check_with_std_version(path: &Path, std: &Path, version: &str) -> Output {
    Command::new(compiler())
        .current_dir(fixtures::root())
        .args(["check", "--error-format=short", &format!("--language-version={version}")])
        .arg(path)
        .env("ANDLANG_STD_DIR", std)
        .output()
        .unwrap()
}

fn assert_ok(out: &Output, what: &str) {
    assert!(out.status.success(), "{what} should check:\n{}", String::from_utf8_lossy(&out.stderr));
}

fn assert_rejected(out: &Output, want: &str, what: &str) {
    assert_eq!(out.status.code(), Some(1), "{what} should reject:\n{}", String::from_utf8_lossy(&out.stderr));
    assert!(
        String::from_utf8_lossy(&out.stderr).contains(want),
        "{what}: expected `{want}` in:\n{}",
        String::from_utf8_lossy(&out.stderr)
    );
}

// Publish each shared input only after the writer has closed it. Parallel
// tests must not truncate a program that another compiler is reading.
fn plain_program() -> &'static Path {
    static PROGRAM: OnceLock<PathBuf> = OnceLock::new();
    PROGRAM.get_or_init(|| {
        let prog = scratch_root().join("plain.and");
        write(&prog, "fn main() { println(\"ok\") }\n");
        prog
    })
}

fn import_program() -> &'static Path {
    static PROGRAM: OnceLock<PathBuf> = OnceLock::new();
    PROGRAM.get_or_init(|| {
        let prog = scratch_root().join("import-fs.and");
        write(&prog, "import std.fs\nfn main() { println(\"ok\") }\n");
        prog
    })
}

#[test]
fn absent_marker_keeps_the_bracket_std_at_v01() {
    let std = scratch_std("absent", false);
    assert_ok(&check_with_std(import_program(), &std), "absent marker, bracket prelude and std.fs");
}

#[test]
fn explicit_v01_marker_keeps_the_bracket_std() {
    for contents in ["v0.1", "v0.1\n"] {
        let std = scratch_std("explicit-v01", false);
        marker(&std, contents);
        assert_ok(&check_with_std(plain_program(), &std), &format!("marker `{contents:?}`"));
    }
}

#[test]
fn v02_marker_parses_an_angle_prelude_and_imported_std() {
    for contents in ["v0.2", "v0.2\n"] {
        let std = scratch_std("v02", true);
        marker(&std, contents);
        assert_ok(
            &check_with_std(import_program(), &std),
            &format!("marker `{contents:?}`, angle prelude and std.fs"),
        );
    }
}

#[test]
fn v02_marker_rejects_the_bracket_prelude() {
    let std = scratch_std("v02-bracket-prelude", false);
    marker(&std, "v0.2");
    assert_rejected(
        &check_with_std(plain_program(), &std),
        "std/prelude.and",
        "v0.2 marker with bracket prelude",
    );
}

#[test]
fn v02_marker_rejects_bracket_imported_std() {
    // The angle prelude parses, so the failure must come from the
    // imported module itself, not from the prelude.
    let std = scratch_std("v02-bracket-fs", true);
    marker(&std, "v0.2");
    write(&std.join("fs.and"), BRACKET_FS);
    assert_rejected(&check_with_std(import_program(), &std), "std/fs.and", "v0.2 marker with bracket std.fs");
}

#[test]
fn v02_std_does_not_leak_into_a_v01_caller() {
    let std = scratch_std("v02-caller-v01", true);
    marker(&std, "v0.2");
    let prog = scratch_root().join("v02-caller-v01.and");
    // Bracket generic syntax only parses at v0.1, so a pass here
    // proves the v0.2 std marker did not leak into the caller.
    write(&prog, "fn id[T](take v: T) -> T { v }\nfn main() { const n = id[i32](1); println(\"{n}\") }\n");
    assert_ok(&check_with_std_version(&prog, &std, "v0.1"), "v0.1 caller against v0.2 std");
}

#[test]
fn v01_marker_rejects_an_angle_std() {
    let std = scratch_std("v01-angle", true);
    marker(&std, "v0.1\n");
    assert_rejected(
        &check_with_std(plain_program(), &std),
        "std/prelude.and",
        "v0.1 marker with angle prelude",
    );
}

#[test]
fn malformed_markers_are_rejected_not_silently_v01() {
    for contents in ["v0.3", "v0.3\n", "garbage", "", "v0.2 extra", "v0.2\n\n"] {
        let std = scratch_std("malformed", false);
        marker(&std, contents);
        let out = check_with_std(plain_program(), &std);
        assert_rejected(&out, "unknown language version", &format!("malformed marker `{contents:?}`"));
    }
}

#[test]
fn directory_marker_is_an_unreadable_marker_not_v01() {
    let std = scratch_std("directory-marker", false);
    std::fs::create_dir_all(std.join("language-version")).unwrap();
    let out = check_with_std(plain_program(), &std);
    assert_rejected(&out, "cannot read", "directory marker");
    assert!(
        String::from_utf8_lossy(&out.stderr).contains("language-version"),
        "directory marker diagnostic should name the marker:\n{}",
        String::from_utf8_lossy(&out.stderr)
    );
}

#[test]
fn checked_in_std_has_no_marker_and_parses_at_v01() {
    let root = fixtures::root();
    let std = checked_in_std(&root);
    assert!(!std.join("language-version").exists(), "the checked-in std must carry no marker until the flip");
    let out = Command::new(compiler())
        .current_dir(&root)
        .args(["check", "--error-format=short"])
        .arg(import_program())
        .env("ANDLANG_STD_DIR", &std)
        .output()
        .unwrap();
    assert_ok(&out, "checked-in std via ANDLANG_STD_DIR");
}

#[test]
fn checked_in_std_imports_and_rejects_angle_syntax_in_imported_std() {
    let root = fixtures::root();
    let std = checked_in_std(&root);
    let probe = import_program();
    assert_ok(&check_with_std(probe, &std), "checked-in std.fs imports at v0.1");

    let scratch = scratch_root().join("real-std-angle-copy");
    let _ = std::fs::remove_dir_all(&scratch);
    std::fs::create_dir_all(&scratch).unwrap();
    for entry in std::fs::read_dir(&std).unwrap() {
        let src = entry.unwrap().path();
        if src.extension().is_some_and(|e| e == "and") {
            std::fs::copy(&src, scratch.join(src.file_name().unwrap())).unwrap();
        }
    }
    write(&scratch.join("fs.and"), ANGLE_FS);
    assert_rejected(&check_with_std(probe, &scratch), "std/fs.and", "angle fs.and without a marker");
}
