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

#[test]
fn std_modules_and_prelude_keep_build_configuration_under_test() {
    let status = Command::new("python3")
        .arg(fixtures::root().join("tools/test_std_cfg.py"))
        .arg(self_hosted())
        .status()
        .unwrap();
    assert!(status.success(), "std configuration probe: {status}");
}

fn stage0() -> &'static Path {
    Path::new(env!("CARGO_BIN_EXE_andlang"))
}

const LIBRARY: &str = "pub fn double(x: i32) -> i32 { x * 2 }\n\n\
    @test\nfn doubles() {\n    assert_eq(double(21), 42)\n}\n\n\
    @test\nfn fails() {\n    assert_eq(double(1), 3)\n}\n";

const PROGRAM: &str = "fn main() {\n    println(\"ran\")\n}\n";

/// A library whose root module declares a function named `main`, which
/// another function and a test call.
const LIBRARY_MAIN: &str = "pub fn main() -> i32 { 1 }\n\npub fn twice() -> i32 { main() + main() }\n\n\
    @test\nfn one() {\n    assert_eq(main(), 1)\n}\n";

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
        .env("ANDLANG_STD_DIR", root.join("std"))
        .env("ANDLANG_RUNTIME_DIR", root.join("runtime"))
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
    // A library may declare a function named `main`; `check` does not take
    // it for an entry point.
    let dir = package(group, "libmain", "", &[("lib.and", LIBRARY_MAIN)]);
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

/// Under `andlang test` the harness's `main` replaces the root module's.
/// In a program nothing else can depend on that function; in a library
/// its own code and its tests can, and they would silently call the
/// harness. So a library that declares `main` is not tested: E0200 at the
/// name, the same in both compilers, and nothing is built.
#[test]
fn a_library_that_declares_main_is_not_tested() {
    let dir = package("libpkg-main", "libmain", "", &[("lib.and", LIBRARY_MAIN)]);
    let refusal = "src/lib.and:1:8: error[E0200]: the test harness takes the name `main`: \
        a library's root module cannot declare a function named `main` when it is tested\n";
    assert_eq!(both("test", &dir), (Some(1), String::new(), refusal.to_string()));
    // The same package is fine to check, and a module other than the root
    // may declare `main`: the harness does not replace that one.
    assert_eq!(both("check", &dir), (Some(0), String::new(), String::new()));
    let root = "import self.inner\n\n@test\nfn one() {\n    assert_eq(inner.main(), 1)\n}\n";
    let dir = package(
        "libpkg-main",
        "inner",
        "",
        &[("lib.and", root), ("inner.and", "pub fn main() -> i32 { 1 }\n")],
    );
    let (status, stdout, stderr) = both("test", &dir);
    assert!(status == Some(0) && stdout.starts_with("running 1 test\ntest one ... ok\n"), "{stdout}{stderr}");
}

/// The command line refuses every command on a library package that would
/// emit something. stage0's driver refuses too, for a caller that reaches
/// it without the command line: the root a library is checked with is a
/// stand-in, and no dump or C is ever made from it.
#[test]
fn stage0s_driver_makes_nothing_from_a_library_package_but_its_tests() {
    use stage0::driver::{self, CompileMode, Timings};
    use stage0::ir::Depth;
    use stage0::package::{DependencyGraph, ModuleGraph};
    let compile = |fixture: &str, test: bool, mode: CompileMode| {
        let deps = DependencyGraph::load(fixtures::root().join(fixture)).unwrap();
        let mut config = stage0::cfg::Config::host(true);
        (config.library_package, config.test) = (true, test);
        let graph = ModuleGraph::load_with_dependencies(&deps, "lib", config).unwrap();
        let c = driver::compile_package(&graph, "library", mode, &mut Timings::new(false));
        let codes: Vec<&str> = c.diags.items.iter().map(|d| d.code).collect();
        (c.output.map(|o| o.matches("int main(").count()), c.program.is_some(), codes.join(","))
    };
    let library = "tests/check/library_package";
    // Checked: accepted, and nothing is written.
    assert_eq!(compile(library, false, CompileMode::Check), (None, true, String::new()));
    // Anything else: no program, no output, and E0200.
    let modes = [
        CompileMode::EmitC,
        CompileMode::Flow,
        CompileMode::Ir(Depth::Bodies),
        CompileMode::Ir(Depth::Declarations),
        CompileMode::Ir(Depth::Types),
    ];
    for mode in modes {
        assert_eq!(compile(library, false, mode), (None, false, "E0200".to_string()));
    }
    // Its tests: C with one `main`, the harness's.
    let tested = compile("tests/run/test/library_package", true, CompileMode::EmitC);
    assert_eq!(tested, (Some(1), true, String::new()));
}

/// A library `util` for the next test: `twice`, and a `mode` that says
/// how the package was compiled.
const UTIL: &str = "pub fn twice(n: i32) -> i32 { n * 2 }\n\npub fn mode() -> str { \"plain\" }\n";

/// `andlang test` tests the package it is given ([items.test]). A package
/// it depends on is compiled as `build` compiles it, so nothing the
/// dependency keeps for its own tests can change, or break, the
/// dependent's: not a failing test, not one that does not type-check or
/// is malformed, and not a `@cfg(test)` item. Both compilers agree, and
/// the dependency's own `test` still sees all of it.
#[test]
fn a_dependencys_test_code_is_not_compiled_when_its_dependent_is_tested() {
    let group = "libpkg-deptests";
    let main = "import util\n\nfn main() {\n    println(\"{util.twice(2)} {util.mode()}\")\n}\n\n\
        @test\nfn app_test() {\n    assert_eq(util.twice(2), 4)\n}\n\n\
        @test\nfn dependency_is_built() {\n    assert_eq(util.mode(), \"plain\")\n}\n";
    let app =
        package(group, "app", "\n[dependencies]\nutil = { path = \"../util\" }\n", &[("main.and", main)]);
    let passed = "running 2 tests\ntest app_test ... ok\ntest dependency_is_built ... ok\n\n\
        test result: ok. 2 passed; 0 failed; 0 filtered out\n";
    let twin =
        "pub fn twice(n: i32) -> i32 { n * 2 }\n\n@cfg(not(test))\npub fn mode() -> str { \"plain\" }\n\n\
        @cfg(test)\npub fn mode() -> str { \"under test\" }\n";
    let cases = [
        ("no test code", UTIL.to_string()),
        ("a failing test", format!("{UTIL}\n@test\nfn wrong() {{\n    assert_eq(twice(3), 7)\n}}\n")),
        ("an ill-typed test", format!("{UTIL}\n@test\nfn ill_typed() {{\n    const x: i32 = \"no\"\n}}\n")),
        ("a malformed test", format!("{UTIL}\n@test\nfn takes(x: i32) {{}}\n")),
        ("an ill-typed cfg(test) item", format!("{UTIL}\n@cfg(test)\nfn only() -> i32 {{ no_such_name }}\n")),
        ("a cfg(test) twin", twin.to_string()),
    ];
    for (case, lib) in &cases {
        package(group, "util", "", &[("lib.and", lib)]);
        assert_eq!(both("test", &app), (Some(0), passed.to_string(), String::new()), "test, {case}");
        assert_eq!(both("run", &app), (Some(0), "4 plain\n".to_string(), String::new()), "run, {case}");
        // What another build driver compiles is the same program.
        let out = run(self_hosted(), &["emit-c", "--test"], &app);
        let c = String::from_utf8_lossy(&out.stdout);
        assert!(out.status.success() && c.contains("app_test"), "emit-c --test, {case}");
        assert!(!c.contains("wrong") && !c.contains("ill_typed") && !c.contains("under test"), "{case}");
    }
    // The dependency's own `test` compiles all of it, as before.
    let util = package(group, "util", "", &[("lib.and", &cases[1].1)]);
    let (status, stdout, _) = both("test", &util);
    assert!(status == Some(1) && stdout.contains("test wrong ... FAILED"), "{stdout}");
    let util = package(group, "util", "", &[("lib.and", &cases[2].1)]);
    let (status, _, stderr) = both("test", &util);
    assert!(status == Some(1) && stderr.starts_with("src/lib.and:7:20: error[E0401]"), "{stderr}");
    let util = package(group, "util", "", &[("lib.and", twin)]);
    let (status, stdout, _) = both("test", &util);
    assert!(status == Some(0) && stdout.starts_with("running 0 tests\n"), "{stdout}");
    // Inside the package under test, a `@test` outside the root module must
    // run ([items.test]). A compiler that does not run it yet must refuse
    // it in the author's file; that is reported as pending (#247).
    let files = [
        ("main.and", "import self.helper\n\nfn main() {\n    println(\"{helper.one()}\")\n}\n"),
        (
            "helper.and",
            "pub fn one() -> i32 { 1 }\n\n@test\nfn helper_test() {\n    assert_eq(one(), 1)\n}\n",
        ),
    ];
    let one = package(group, "one", "", &files);
    let refused =
        "src/helper.and:4:4: error[E0200]: stage0 runs only the `@test` functions of the entry module\n";
    for (name, compiler) in [("stage0", stage0()), ("self-hosted", self_hosted())] {
        let out = run(compiler, &["test"], &one);
        let (stdout, stderr) = (String::from_utf8_lossy(&out.stdout), String::from_utf8_lossy(&out.stderr));
        if out.status.success() {
            assert!(
                stdout.contains("helper_test ... ok\n") && stdout.contains(" 1 passed; 0 failed"),
                "{stdout}"
            );
            continue;
        }
        assert_eq!((out.status.code(), &*stdout, &*stderr), (Some(1), "", refused), "{name}");
        eprintln!(
            "pending #247 {name}, `@test` in a module: required: 1 passed; actual: {}",
            stderr.trim_end()
        );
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
