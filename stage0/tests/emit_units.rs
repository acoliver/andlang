//! `emit-c --units` ([#29]): the self-hosted compiler writes the C that
//! `build` compiles, as units with their common header and `@link`
//! libraries, so that another build driver can compile and cache the
//! units itself. Tested by compiling and linking what it writes.
//!
//! [#29]: https://github.com/acoliver/andlang/issues/29

mod fixtures;

use fixtures::compiler::self_hosted_command;
use std::path::{Path, PathBuf};
use std::process::Command;

// `emit-c --units` is a self-hosted compiler feature: the Rust compiler
// rejects the flag. The cases below run on a self-hosted compiler: the
// shared selection when it is self-hosted, or a stage1 compiler built
// by the Rust binary under `ANDLANG_TEST_COMPILER=rust`.
fn compiler() -> Command {
    self_hosted_command()
}

/// `emit-c --units -o DIR` writes the C a build compiles, for another
/// build driver: `common.h`, the units listed in `units`, and the `@link`
/// libraries in `libraries`. Built as one unit, the program's one unit is
/// exactly what `emit-c` prints. Split into units, compiling every unit
/// and linking them with the listed libraries gives a program with the
/// fixture's output.
#[test]
fn emit_c_units_compile_and_link_to_the_program() {
    let root = fixtures::root();
    let fixture = root.join("tests/run/unsafe/link_libm.and");
    let tmp = Path::new(env!("CARGO_TARGET_TMPDIR")).join("emit-c-units");
    let _ = std::fs::remove_dir_all(&tmp);
    let read = |p: PathBuf| std::fs::read_to_string(&p).unwrap_or_else(|e| panic!("{}: {e}", p.display()));
    let emit = |split: &str, dir: &Path| {
        let out = compiler()
            .args(["emit-c", "--units", "--error-format=short"])
            .arg(&fixture)
            .arg("-o")
            .arg(dir)
            .env("ANDLANG_SPLIT_FUNCTIONS", split)
            .current_dir(&root)
            .output()
            .unwrap();
        assert!(out.status.success(), "{}", String::from_utf8_lossy(&out.stderr));
    };

    let one = tmp.join("one");
    emit("100000", &one);
    let printed = compiler()
        .args(["emit-c", "--error-format=short"])
        .arg(&fixture)
        .current_dir(&root)
        .output()
        .unwrap();
    assert!(printed.status.success());
    assert_eq!(read(one.join("units")), "unit-0000.c\n");
    assert_eq!(read(one.join("common.h")), "");
    assert!(read(one.join("unit-0000.c")).as_bytes() == printed.stdout, "the one unit differs from `emit-c`");
    assert_eq!(read(one.join("libraries")), "m\n");
    assert_eq!(read(one.join("version")), "1\n");
    assert_eq!(read(one.join("ldflags")), "-lm\n-lm\n", "the @link library, then the runtime's -lm");

    let split = tmp.join("split");
    emit("0", &split);
    assert_eq!(read(split.join("libraries")), "m\n");
    let units: Vec<String> = read(split.join("units")).lines().map(str::to_string).collect();
    assert!(units.len() > 1, "not split: {units:?}");
    // Compiled and linked only with what the directory says.
    let cflags: Vec<String> = read(split.join("cflags")).lines().map(str::to_string).collect();
    let ldflags: Vec<String> = read(split.join("ldflags")).lines().map(str::to_string).collect();
    assert!(cflags.contains(&"-DAND_CONTRACTS=2".to_string()), "debug contract level: {cflags:?}");
    let mut objects = Vec::new();
    for u in &units {
        let obj = format!("{u}.o");
        let mut cc = stage0::driver::cc_command();
        let out = Command::new(cc.remove(0))
            .args(cc)
            .args(&cflags)
            .args(["-c", u.as_str(), "-o", obj.as_str()])
            .current_dir(&split)
            .output()
            .unwrap();
        assert!(out.status.success(), "{u}: {}", String::from_utf8_lossy(&out.stderr));
        objects.push(obj);
    }
    let mut cc = stage0::driver::cc_command();
    let out = Command::new(cc.remove(0))
        .args(cc)
        .args(&objects)
        .args(["-o", "program"])
        .args(&ldflags)
        .current_dir(&split)
        .output()
        .unwrap();
    assert!(out.status.success(), "link: {}", String::from_utf8_lossy(&out.stderr));
    let run = Command::new(split.join("program")).output().unwrap();
    assert!(run.status.success());
    assert_eq!(String::from_utf8_lossy(&run.stdout), "3.0000 5 1.5\n");
}

/// The profile and contract level reach `cflags`; the C is the same.
#[test]
fn emit_c_units_cflags_follow_the_profile() {
    let root = fixtures::root();
    let tmp = Path::new(env!("CARGO_TARGET_TMPDIR")).join("emit-c-units-profile");
    let _ = std::fs::remove_dir_all(&tmp);
    let emit = |extra: &[&str], dir: &str| {
        let out = compiler()
            .args(["emit-c", "--units", "--error-format=short"])
            .args(extra)
            .arg("tests/run/hello.and")
            .arg("-o")
            .arg(tmp.join(dir))
            .current_dir(&root)
            .output()
            .unwrap();
        assert!(out.status.success(), "{}", String::from_utf8_lossy(&out.stderr));
        std::fs::read_to_string(tmp.join(dir).join("cflags")).unwrap()
    };
    let debug = emit(&[], "debug");
    let release = emit(&["--release", "--contracts=none"], "release");
    assert!(
        debug.contains("-O1\n")
            && debug.contains("-DAND_COUNT_ALLOCS\n")
            && debug.contains("-DAND_CONTRACTS=2\n"),
        "{debug}"
    );
    assert!(
        release.contains("-O2\n")
            && !release.contains("AND_COUNT_ALLOCS")
            && release.contains("-DAND_CONTRACTS=0\n"),
        "{release}"
    );
    let unit = |d: &str| std::fs::read(tmp.join(d).join("unit-0000.c")).unwrap();
    assert!(unit("debug") == unit("release"), "the C differs between profiles");
}

/// `DIR` is replaced whole or not at all: a directory that holds files is
/// refused, its files are left alone, and nothing else is left behind.
/// Usage errors exit 2.
#[test]
fn emit_c_units_refuses_a_used_directory_and_bad_usage() {
    let root = fixtures::root();
    let tmp = Path::new(env!("CARGO_TARGET_TMPDIR")).join("emit-c-units-errors");
    let _ = std::fs::remove_dir_all(&tmp);
    std::fs::create_dir_all(tmp.join("used")).unwrap();
    std::fs::write(tmp.join("used").join("unit-0005.c"), "old").unwrap();
    let run = |args: &[&str]| compiler().args(args).current_dir(&root).output().unwrap();
    let used = tmp.join("used");
    let out = run(&[
        "emit-c",
        "--units",
        "--error-format=short",
        "tests/run/hello.and",
        "-o",
        used.to_str().unwrap(),
    ]);
    assert_eq!(out.status.code(), Some(1));
    assert!(String::from_utf8_lossy(&out.stderr).contains("must not exist or must be empty"));
    assert_eq!(std::fs::read_to_string(used.join("unit-0005.c")).unwrap(), "old");
    let names: Vec<_> = std::fs::read_dir(&tmp).unwrap().map(|e| e.unwrap().file_name()).collect();
    assert_eq!(names, vec![std::ffi::OsString::from("used")], "a temporary directory was left behind");

    let empty = tmp.join("empty");
    std::fs::create_dir_all(&empty).unwrap();
    assert!(run(&[
        "emit-c",
        "--units",
        "--error-format=short",
        "tests/run/hello.and",
        "-o",
        empty.to_str().unwrap()
    ])
    .status
    .success());
    assert!(empty.join("unit-0000.c").exists());

    // A trailing slash names the same directory, whether or not it exists:
    // the temporary directory goes beside it, not inside it.
    for (name, exists) in [("slash-new", false), ("slash-empty", true)] {
        let dir = tmp.join(name);
        if exists {
            std::fs::create_dir_all(&dir).unwrap();
        }
        let out = run(&[
            "emit-c",
            "--units",
            "--error-format=short",
            "tests/run/hello.and",
            "-o",
            &format!("{}/", dir.to_str().unwrap()),
        ]);
        assert!(out.status.success(), "{name}/: {}", String::from_utf8_lossy(&out.stderr));
        let mut inside: Vec<_> =
            std::fs::read_dir(&dir).unwrap().map(|e| e.unwrap().file_name().into_string().unwrap()).collect();
        inside.sort();
        assert!(
            inside.contains(&"unit-0000.c".to_string()) && !inside.iter().any(|n| n.contains(".tmp")),
            "{name}/: {inside:?}"
        );
    }

    assert_eq!(run(&["emit-c", "--units", "tests/run/hello.and"]).status.code(), Some(2), "no -o");
    assert_eq!(run(&["build", "--units", "tests/run/hello.and"]).status.code(), Some(2), "not emit-c");
}

/// `emit-c --units --test` writes the program `andlang test` builds: run
/// with no arguments it lists the `@test` functions (a `should_panic` test
/// marked), and run with a name it runs that test. `cfg(test)` items are
/// compiled in. `--test` applies only to `emit-c` and `check`.
#[test]
fn emit_c_units_test_writes_the_test_program() {
    let root = fixtures::root();
    let tmp = Path::new(env!("CARGO_TARGET_TMPDIR")).join("emit-c-units-test");
    let _ = std::fs::remove_dir_all(&tmp);
    std::fs::create_dir_all(&tmp).unwrap();
    let dir = tmp.join("units");
    let out = compiler()
        .args([
            "emit-c",
            "--units",
            "--test",
            "--error-format=short",
            "tests/run/test/test_functions.and",
            "-o",
        ])
        .arg(&dir)
        .current_dir(&root)
        .output()
        .unwrap();
    assert!(out.status.success(), "{}", String::from_utf8_lossy(&out.stderr));
    let read = |name: &str| std::fs::read_to_string(dir.join(name)).unwrap();
    let flags = |name: &str| read(name).lines().map(str::to_string).collect::<Vec<_>>();
    let mut objects = Vec::new();
    for u in read("units").lines() {
        let obj = format!("{u}.o");
        let mut cc = stage0::driver::cc_command();
        let st = Command::new(cc.remove(0))
            .args(cc)
            .args(flags("cflags"))
            .args(["-c", u, "-o", obj.as_str()])
            .current_dir(&dir)
            .status()
            .unwrap();
        assert!(st.success(), "compiling {u}");
        objects.push(obj);
    }
    let mut cc = stage0::driver::cc_command();
    let st = Command::new(cc.remove(0))
        .args(cc)
        .args(&objects)
        .args(["-o", "tests"])
        .args(flags("ldflags"))
        .current_dir(&dir)
        .status()
        .unwrap();
    assert!(st.success(), "linking");
    let program = dir.join("tests");
    let listing = Command::new(&program).output().unwrap();
    assert!(listing.status.success());
    let names = String::from_utf8_lossy(&listing.stdout).to_string();
    assert_eq!(names.lines().count(), 7, "{names}");
    assert!(names.lines().any(|l| l == "overflow_panics should_panic"), "{names}");
    assert!(
        Command::new(&program).arg("uses_cfg_test_helper").status().unwrap().success(),
        "a cfg(test) helper"
    );
    assert_eq!(Command::new(&program).arg("fails").output().unwrap().status.code(), Some(101));

    let rejected = compiler()
        .args(["run", "--test", "tests/run/test/test_functions.and"])
        .current_dir(&root)
        .output()
        .unwrap();
    assert_eq!(rejected.status.code(), Some(2), "--test on run");
    assert!(String::from_utf8_lossy(&rejected.stderr).contains("`--test` applies to emit-c and check"));
}
