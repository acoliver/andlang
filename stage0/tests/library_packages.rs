//! Library packages ([pkg.manifest]): a package with `src/lib.and` and no
//! `src/main.and` has no program, but it can be checked and tested on its
//! own. Both compilers decide which packages are libraries the same way,
//! and say the same thing about every command on one.
//!
//! The two fixtures `tests/check/library_package` and
//! `tests/run/test/library_package` cover the ordinary cases in the
//! fixture harness. These tests cover what a fixture cannot: how the kind
//! of a package is decided, the commands that need a program, and
//! `emit-c --test`, which only the self-hosted compiler has.

mod fixtures;

use std::path::{Path, PathBuf};
use std::process::{Command, Output};
use std::sync::OnceLock;

/// The self-hosted compiler, built once by stage0 with `--release`.
fn self_hosted() -> &'static Path {
    static EXE: OnceLock<PathBuf> = OnceLock::new();
    EXE.get_or_init(|| fixtures::build_stage1("andlang-libpkg-stage1"))
}

fn stage0() -> &'static Path {
    Path::new(env!("CARGO_BIN_EXE_andlang"))
}

const LIBRARY: &str = "pub fn double(x: i32) -> i32 { x * 2 }\n\n\
    @test\nfn doubles() {\n    assert_eq(double(21), 42)\n}\n\n\
    @test\nfn fails() {\n    assert_eq(double(1), 3)\n}\n";

const PROGRAM: &str = "fn main() {\n    println(\"ran\")\n}\n";

/// A package `name` in a fresh directory under `group`, with the given
/// extra `[package]` line and files in `src`.
fn package(group: &str, name: &str, kind: &str, files: &[(&str, &str)]) -> PathBuf {
    let dir = Path::new(env!("CARGO_TARGET_TMPDIR")).join(group).join(name);
    let _ = std::fs::remove_dir_all(&dir);
    std::fs::create_dir_all(dir.join("src")).unwrap();
    std::fs::write(
        dir.join("andlang.toml"),
        format!("[package]\nname = \"{name}\"\nversion = \"0.1.0\"\nedition = \"2027\"\n{kind}"),
    )
    .unwrap();
    for (file, text) in files {
        std::fs::write(dir.join("src").join(file), text).unwrap();
    }
    dir
}

/// `compiler ARGS .` in the package `dir`.
fn run(compiler: &Path, args: &[&str], dir: &Path) -> Output {
    let root = fixtures::root();
    Command::new(compiler)
        .args(args)
        .args(["--error-format=short", "."])
        .current_dir(dir)
        .env("ANDLANG_STD_DIR", root.join("stage0/std"))
        .env("ANDLANG_RUNTIME_DIR", root.join("stage0/runtime"))
        .env("ANDLANG_CACHE_DIR", Path::new(env!("CARGO_TARGET_TMPDIR")).join("libpkg-cache"))
        .output()
        .unwrap()
}

/// The status, stdout and stderr of `command` on `dir` in both compilers,
/// which must be the same.
fn both(command: &str, dir: &Path) -> (Option<i32>, String, String) {
    let seen = |o: Output| {
        (
            o.status.code(),
            String::from_utf8_lossy(&o.stdout).into_owned(),
            String::from_utf8_lossy(&o.stderr).into_owned(),
        )
    };
    let (want, got) = (seen(run(stage0(), &[command], dir)), seen(run(self_hosted(), &[command], dir)));
    assert_eq!(want, got, "`{command}` in {}: stage0, then the self-hosted compiler", dir.display());
    want
}

const NEEDS_A_PROGRAM: [&str; 4] = ["run", "build", "emit-c", "ir"];

fn refusal(command: &str) -> String {
    format!(
        "error[E0200]: `{command}` needs a program, and this package is a library; a library can be checked and tested\n"
    )
}

/// A package with `src/lib.and` and no `src/main.and` is a library: both
/// compilers check it without a `main`, run its tests, report a failing
/// test at its place in `src/lib.and`, and refuse the commands that need
/// a program.
#[test]
fn a_library_package_is_checked_and_tested_and_not_run() {
    let dir = package("libpkg-basic", "util", "", &[("lib.and", LIBRARY)]);
    assert_eq!(both("check", &dir), (Some(0), String::new(), String::new()));
    let (status, stdout, stderr) = both("test", &dir);
    assert_eq!(status, Some(1), "{stdout}{stderr}");
    assert!(stdout.starts_with("running 2 tests\ntest doubles ... ok\ntest fails ... FAILED\n"), "{stdout}");
    assert!(stdout.contains("  at src/lib.and:10:5\n"), "{stdout}");
    assert!(stdout.ends_with("test result: FAILED. 1 passed; 1 failed; 0 filtered out\n"), "{stdout}");
    for command in NEEDS_A_PROGRAM {
        assert_eq!(both(command, &dir), (Some(1), String::new(), refusal(command)), "{command}");
    }
}

/// An error in a library is reported from `src/lib.and`, and the missing
/// `main` is not an error (E0001) on top of it.
#[test]
fn a_library_package_reports_its_errors_and_no_missing_main() {
    let dir = package("libpkg-error", "broken", "", &[("lib.and", "pub fn two() -> i32 { \"two\" }\n")]);
    let (status, stdout, stderr) = both("check", &dir);
    assert_eq!((status, stdout.as_str()), (Some(1), ""), "{stderr}");
    assert!(stderr.starts_with("src/lib.and:1:23: error[E0401]: mismatched types"), "{stderr}");
    assert!(!stderr.contains("E0001"), "{stderr}");
}

/// What decides the kind of a package, in both compilers: `kind` if the
/// manifest gives one (a library unless it lists `bin`), or else the
/// files in `src` (a library if there is a `lib.and` and no `main.and`).
#[test]
fn the_kind_of_a_package_is_decided_the_same_way_by_both_compilers() {
    let group = "libpkg-kinds";
    // Both files, no kind: a program, whose `main.and` is the root.
    let dir = package(group, "both", "", &[("lib.and", LIBRARY), ("main.and", PROGRAM)]);
    assert_eq!(both("run", &dir), (Some(0), "ran\n".to_string(), String::new()));
    // Both files and `kind = ["lib"]`: a library, whose `lib.and` is the root.
    let dir = package(group, "kindlib", "kind = [\"lib\"]\n", &[("lib.and", LIBRARY), ("main.and", PROGRAM)]);
    assert_eq!(both("run", &dir), (Some(1), String::new(), refusal("run")));
    assert!(both("test", &dir).1.starts_with("running 2 tests\n"));
    // `kind` listing both: a program.
    let dir = package(
        group,
        "kindboth",
        "kind = [\"lib\", \"bin\"]\n",
        &[("lib.and", LIBRARY), ("main.and", PROGRAM)],
    );
    assert_eq!(both("run", &dir), (Some(0), "ran\n".to_string(), String::new()));
    // A library may declare a function named `main`; it is not an entry point.
    let dir = package(group, "libmain", "", &[("lib.and", "pub fn main() -> i32 { 1 }\n")]);
    assert_eq!(both("check", &dir), (Some(0), String::new(), String::new()));
    // `kind` says program and there is no `main.and`: both fail to find it
    // (E0003; they word the path differently, as for any missing file).
    let dir = package(group, "kindbin", "kind = [\"bin\"]\n", &[("lib.and", LIBRARY)]);
    for compiler in [stage0(), self_hosted()] {
        let out = run(compiler, &["check"], &dir);
        let stderr = String::from_utf8_lossy(&out.stderr);
        assert!(out.status.code() == Some(1) && stderr.starts_with("error[E0003]: "), "{stderr}");
        assert!(stderr.contains("src/main.and"), "{stderr}");
    }
}

/// `emit-c --test` (self-hosted compiler only) writes a library's test
/// program, as it does a program's: the C has a `main`, which is the
/// harness. Without `--test` there is no program to write, and `--lib`,
/// which builds a C library, does not take a library package yet.
#[test]
fn emit_c_test_writes_a_library_packages_test_program() {
    let dir = package("libpkg-emit", "util", "", &[("lib.and", LIBRARY)]);
    let out = run(self_hosted(), &["emit-c", "--test"], &dir);
    assert!(out.status.success(), "{}", String::from_utf8_lossy(&out.stderr));
    let c = String::from_utf8_lossy(&out.stdout);
    assert_eq!(c.matches("int main(").count(), 1, "one C `main`");
    assert!(c.contains("doubles") && c.contains("fails"), "the tests are in the C");
    let out = run(self_hosted(), &["check", "--test"], &dir);
    assert!(out.status.success() && out.stderr.is_empty(), "{}", String::from_utf8_lossy(&out.stderr));
    let out = run(self_hosted(), &["emit-c"], &dir);
    assert_eq!(String::from_utf8_lossy(&out.stderr), refusal("emit-c"));
    for args in [&["check", "--lib"][..], &["emit-c", "--lib"][..]] {
        let out = run(self_hosted(), args, &dir);
        let stderr = String::from_utf8_lossy(&out.stderr);
        assert!(
            out.status.code() == Some(1)
                && stderr.starts_with("error[E0200]: `--lib` does not build a library package yet"),
            "{stderr}"
        );
    }
}
