//! The two compilers load the modules of a package the same way
//! ([mod.import], [pkg.manifest]).
//!
//! Each layout below is checked by stage0 and by the self-hosted compiler
//! (`compiler/src/loader.and`), and both must give the status and the
//! diagnostics written here. An import whose first segment is no
//! dependency of its package is E0305 at that segment. Every module is
//! read before anything is checked, so the syntax diagnostics and import
//! errors of all of them are reported, module by module in the order the
//! modules are found, the entry first. The imports of a module with a
//! syntax error are not followed, and nothing is checked after an error
//! of loading.
//!
//! This is how stage0 reports, which the port follows. Not all of it is
//! in the specification, so these are not conformance fixtures.
//!
//! The JSON parity test compares the two compilers' JSON diagnostics
//! (`--error-format=json`, docs/design/tooling.md) on every fixture that
//! has diagnostics.
//!
//! Not covered, because the compilers still differ: a diagnostic in a
//! module of a dependency names the file by its full path in stage0 and
//! from the dependency's root in the self-hosted compiler; and an import
//! of a module whose file is missing is a located E0003 in stage0, which
//! goes on, and an unlocated one in the self-hosted compiler, which stops.

mod fixtures;

use std::path::{Path, PathBuf};
use std::process::Command;
use std::sync::OnceLock;

/// The self-hosted compiler, built once by stage0 with `--release`.
fn self_hosted() -> &'static Path {
    static EXE: OnceLock<PathBuf> = OnceLock::new();
    EXE.get_or_init(|| fixtures::build_stage1("andlang-modules-stage1"))
}

fn stage0() -> &'static Path {
    Path::new(env!("CARGO_BIN_EXE_andlang"))
}

/// A function whose body is a syntax warning (W0201) on its second line.
const WARN: &str = "fn odd(a: i64, b: i64) -> bool {\n    a & b == 0\n}\n";

/// The root package's dependency on `dep`, which depends on `inner`.
const DEP: &str = "dep = { path = \"../dep\" }\n";

/// One layout: the root package's `[dependencies]` lines and its files
/// under `src/`, and what `check` gives for it.
struct Case {
    label: &'static str,
    deps: &'static str,
    files: Vec<(&'static str, String)>,
    status: i32,
    stderr: String,
}

fn case(
    label: &'static str,
    deps: &'static str,
    files: &[(&'static str, &str)],
    status: i32,
    stderr: &[String],
) -> Case {
    let files = files.iter().map(|(path, text)| (*path, (*text).to_string())).collect();
    Case { label, deps, files, status, stderr: stderr.concat() }
}

fn unknown(at: &str, alias: &str) -> String {
    format!("{at}: error[E0305]: no direct dependency alias `{alias}` in this package\n")
}

fn keyword(at: &str) -> String {
    format!("{at}: error[E0108]: `let` is not an Andlang keyword\n")
}

fn mixed(at: &str) -> String {
    format!("{at}: warning[W0201]: `&` mixed with `==` without parentheses\n")
}

fn manifest(name: &str, deps: &str) -> String {
    let mut text = format!("[package]\nname = \"{name}\"\nversion = \"0.1.0\"\nedition = \"2027\"\n");
    if !deps.is_empty() {
        text.push_str("\n[dependencies]\n");
        text.push_str(deps);
    }
    text
}

/// Writes the layout of `c` in `dir` (the packages `app`, `dep` and
/// `inner`, side by side) and gives the root package's directory.
fn write(dir: &Path, c: &Case) -> PathBuf {
    let _ = std::fs::remove_dir_all(dir);
    let put = |rel: &str, text: &str| {
        let path = dir.join(rel);
        std::fs::create_dir_all(path.parent().unwrap()).unwrap();
        std::fs::write(path, text).unwrap();
    };
    put("app/andlang.toml", &manifest("app", c.deps));
    put("dep/andlang.toml", &manifest("dep", "inner = { path = \"../inner\" }\n"));
    put("dep/src/lib.and", "import inner\n\npub fn two() -> i32 { inner.two() }\n");
    put("inner/andlang.toml", &manifest("inner", ""));
    put("inner/src/lib.and", "pub fn two() -> i32 { 2 }\n");
    for (rel, text) in &c.files {
        put(&format!("app/src/{rel}"), text);
    }
    dir.join("app")
}

/// The status, stdout and stderr of `check` of the package in `app`.
fn check(compiler: &Path, app: &Path) -> (Option<i32>, String, String) {
    check_target(compiler, app, ".")
}

/// The same of `target`, a path relative to `dir`.
fn check_target(compiler: &Path, dir: &Path, target: &str) -> (Option<i32>, String, String) {
    let root = fixtures::root();
    let out = Command::new(compiler)
        .args(["check", "--error-format=short", target])
        .current_dir(dir)
        .env("ANDLANG_STD_DIR", root.join("std"))
        .env("ANDLANG_RUNTIME_DIR", root.join("runtime"))
        .env("ANDLANG_CACHE_DIR", Path::new(env!("CARGO_TARGET_TMPDIR")).join("module-parity-cache"))
        .output()
        .unwrap();
    let text = |bytes: &[u8]| String::from_utf8_lossy(bytes).into_owned();
    (out.status.code(), text(&out.stdout), text(&out.stderr))
}

/// Both compilers give each case of `group` what it says.
fn agree(group: &str, cases: &[Case]) {
    let base = Path::new(env!("CARGO_TARGET_TMPDIR")).join("module-parity").join(group);
    let mut failures = Vec::new();
    for (n, c) in cases.iter().enumerate() {
        let app = write(&base.join(n.to_string()), c);
        let want = (Some(c.status), String::new(), c.stderr.clone());
        let old = check(stage0(), &app);
        if old != want {
            failures.push(format!("{}:\n  expected {want:?}\n  stage0   {old:?}", c.label));
        }
        let new = check(self_hosted(), &app);
        if new != old {
            failures.push(format!("{}:\n  stage0      {old:?}\n  self-hosted {new:?}", c.label));
        }
    }
    assert!(failures.is_empty(), "{}", failures.join("\n"));
}

const EMPTY_MAIN: &str = "\nfn main() {}\n";
const USES_DEP: &str = "\nfn main() {\n    println(\"{dep.two()}\")\n}\n";

/// E0305 at the first segment of each import of the entry that names no
/// dependency of the package; nothing is checked after it.
#[test]
fn an_unknown_alias_is_e0305_at_its_import() {
    let main = |imports: &str, rest: &str| format!("{imports}{rest}");
    let at = |line: u32, alias: &str| unknown(&format!("src/main.and:{line}:8"), alias);
    let cases = [
        case(
            "the first import",
            "",
            &[("main.and", &main("import nothere\n", EMPTY_MAIN))],
            1,
            &[at(1, "nothere")],
        ),
        case(
            "a later import, with items",
            DEP,
            &[("main.and", &main("import dep\nimport nothere.sub.{x}\n", USES_DEP))],
            1,
            &[at(2, "nothere")],
        ),
        case(
            "two aliases",
            "",
            &[("main.and", &main("import aaa\nimport bbb\n", EMPTY_MAIN))],
            1,
            &[at(1, "aaa"), at(2, "bbb")],
        ),
        case(
            "one alias twice",
            "",
            &[("main.and", &main("import nothere\nimport nothere.more\n", EMPTY_MAIN))],
            1,
            &[at(1, "nothere"), at(2, "nothere")],
        ),
        case(
            "after a line that is not ASCII",
            "",
            &[("main.and", &main("// caf\u{e9}\nimport nothere\n", EMPTY_MAIN))],
            1,
            &[at(2, "nothere")],
        ),
        case(
            "with a type error after it, which is not reported",
            "",
            &[("main.and", "import nothere\n\nfn main() {\n    const x: i32 = \"s\"\n}\n")],
            1,
            &[at(1, "nothere")],
        ),
    ];
    agree("alias", &cases);
}

const REFUSED: &str = "import std.nosuch\nimport std\nimport self\nimport other\n\nfn main() {}\n";

/// The other imports that name no module, each reported at its path.
#[test]
fn an_import_that_names_no_module_is_refused_at_its_path() {
    let refused = |file: &str, other: &str| {
        [
            format!("{file}:1:8: error[E0200]: standard module `std.nosuch` is not yet bundled\n"),
            format!("{file}:2:8: error[E0200]: standard module `std.lib` is not yet bundled\n"),
            format!("{file}:3:8: error[E0203]: expected a module name after `self` in an import\n"),
            format!("{file}:4:8: error{other}\n"),
        ]
    };
    let alias = "[E0305]: no direct dependency alias `other` in this package";
    let cases = [case("a package", "", &[("main.and", REFUSED)], 1, &refused("src/main.and", alias))];
    agree("refused", &cases);

    let dir = Path::new(env!("CARGO_TARGET_TMPDIR")).join("module-parity-standalone");
    std::fs::create_dir_all(&dir).unwrap();
    std::fs::write(dir.join("one.and"), REFUSED).unwrap();
    let graph = "[E0200]: external package imports require a dependency graph";
    let want = (Some(1), String::new(), refused("one.and", graph).concat());
    assert_eq!(check_target(&fixtures::compiler::selected().exe, &dir, "one.and"), want);
}

/// A call of an inaccessible method is E0306 at its name, and its
/// arguments are still checked.
#[test]
fn an_inaccessible_method_is_e0306_and_its_arguments_are_checked() {
    let module = "pub struct S { pub n: i32 }\nimpl S {\n    fn new(n: i32) -> S { S { n } }\n    fn add(self, n: i32) -> i32 { self.n + n }\n}\npub fn make() -> S { S.new(1) }\n";
    let main = "import self.m.{S, make}\n\nfn main() {\n    const a = S.new(missing)\n    const b = make().add(absent)\n}\n";
    let private = |at: &str, name: &str| {
        format!("{at}: error[E0306]: method `{name}` is private to its declaring module\n")
    };
    let name = |at: &str, name: &str| format!("{at}: error[E0305]: unknown name `{name}`\n");
    let cases = [case(
        "an associated function and a method",
        "",
        &[("main.and", main), ("m.and", module)],
        1,
        &[
            private("src/main.and:4:17", "new"),
            name("src/main.and:4:21", "missing"),
            private("src/main.and:5:22", "add"),
            name("src/main.and:5:26", "absent"),
        ],
    )];
    agree("method", &cases);
}

#[test]
fn unsafe_function_value_is_e0901_at_the_name() {
    let main = "import self.m\nfn main() { const f = m.danger }\n";
    let module = "pkg unsafe fn danger() {}\n";
    let cases = [case(
        "qualified unsafe function",
        "",
        &[("main.and", main), ("m.and", module)],
        1,
        &["src/main.and:2:25: error[E0901]: using the unsafe function `danger` as a value requires an `unsafe` block\n".to_string()],
    )];
    agree("unsafe-value", &cases);
}

/// The same in every module, the entry's first; a dependency of a
/// dependency is not a dependency.
#[test]
fn an_alias_belongs_to_the_importing_package() {
    let main = |imports: &str, rest: &str| format!("{imports}{rest}");
    let at = |line: u32, alias: &str| unknown(&format!("src/main.and:{line}:8"), alias);
    let cases = [
        case(
            "in a module, after spaces",
            "",
            &[
                ("main.and", "import self.util\n\nfn main() {\n    println(\"{util.one()}\")\n}\n"),
                ("util.and", "// A module.\nimport   nothere.deep\n\npub fn one() -> i32 { 1 }\n"),
            ],
            1,
            &[unknown("src/util.and:2:10", "nothere")],
        ),
        case(
            "a dependency of a dependency",
            DEP,
            &[("main.and", &main("import dep\nimport inner\n", USES_DEP))],
            1,
            &[at(2, "inner")],
        ),
        case(
            "in the entry and in a module",
            "",
            &[
                ("main.and", &main("import self.aaa\nimport zzz\n", EMPTY_MAIN)),
                ("aaa.and", "import yyy\n\npub fn one() -> i32 { 1 }\n"),
            ],
            1,
            &[at(2, "zzz"), unknown("src/aaa.and:1:8", "yyy")],
        ),
        case(
            "no unknown alias",
            DEP,
            &[
                (
                    "main.and",
                    "import dep\nimport self.util\n\nfn main() {\n    println(\"{dep.two()} {util.one()}\")\n}\n",
                ),
                ("util.and", "pkg fn one() -> i32 { 1 }\n"),
            ],
            0,
            &[],
        ),
    ];
    agree("package", &cases);
}

/// A syntax error in one module hides neither one in another nor an
/// import error; the imports of the module that has it are not followed.
#[test]
fn syntax_errors_of_every_module_are_reported() {
    let two = "import self.aaa\nimport self.bbb\n\nfn main() {}\n";
    let broken = "pub fn one() -> i32 { let }\n";
    let cases = [
        case(
            "an unknown alias, and a syntax error later in the file",
            "",
            &[("main.and", "import nothere\n\nfn main() { let }\n")],
            1,
            &[keyword("src/main.and:3:13")],
        ),
        case(
            "an unknown alias in one module, a syntax error in the next",
            "",
            &[
                ("main.and", two),
                ("aaa.and", "import nothere\n\npub fn one() -> i32 { 1 }\n"),
                ("bbb.and", broken),
            ],
            1,
            &[unknown("src/aaa.and:1:8", "nothere"), keyword("src/bbb.and:1:23")],
        ),
        case(
            "an unknown alias in the entry, a syntax error in its module",
            "",
            &[("main.and", "import nothere\nimport self.util\n\nfn main() {}\n"), ("util.and", broken)],
            1,
            &[unknown("src/main.and:1:8", "nothere"), keyword("src/util.and:1:23")],
        ),
        case(
            "syntax errors in two modules",
            "",
            &[("main.and", two), ("aaa.and", broken), ("bbb.and", broken)],
            1,
            &[keyword("src/aaa.and:1:23"), keyword("src/bbb.and:1:23")],
        ),
        case(
            "a module with a syntax error imports a module that does not exist",
            "",
            &[
                (
                    "main.and",
                    "import self.first\nimport nowhere\nimport self.second\n\nfn main() {\n    \
                     println(\"{first.one()} {second.two()}\")\n}\n",
                ),
                ("first.and", "pkg fn one() -> i32 { let x = 1 }\n"),
                ("second.and", "import self.absent\nlet y = 2\n\npkg fn two() -> i32 { 2 }\n"),
            ],
            1,
            &[
                unknown("src/main.and:2:8", "nowhere"),
                keyword("src/first.and:1:23"),
                keyword("src/second.and:2:1"),
            ],
        ),
    ];
    agree("syntax", &cases);
}

/// A module's syntax warnings come before its import errors, and are
/// reported with the errors of other modules.
#[test]
fn syntax_warnings_keep_their_place_among_the_errors() {
    let warned = |imports: &str| format!("{imports}\n{WARN}\nfn main() {{}}\n");
    let cases = [
        case(
            "a warning and an unknown alias in the entry",
            "",
            &[("main.and", &warned("import nothere\n"))],
            1,
            &[mixed("src/main.and:4:5"), unknown("src/main.and:1:8", "nothere")],
        ),
        case(
            "a warning in the entry, a syntax error in its module",
            "",
            &[("main.and", &warned("import self.util\n")), ("util.and", "pub fn one() -> i32 { let }\n")],
            1,
            &[mixed("src/main.and:4:5"), keyword("src/util.and:1:23")],
        ),
        case(
            "an unknown alias in the entry, a warning in its module",
            "",
            &[("main.and", "import self.util\nimport nothere\n\nfn main() {}\n"), ("util.and", WARN)],
            1,
            &[unknown("src/main.and:2:8", "nothere"), mixed("src/util.and:2:5")],
        ),
        case(
            "a warning and an unknown alias in one module",
            "",
            &[
                ("main.and", "import self.aaa\nimport self.bbb\n\nfn main() {}\n"),
                ("aaa.and", &format!("import nothere\n\n{WARN}")),
                ("bbb.and", "pub fn two() -> i32 { 2 }\n"),
            ],
            1,
            &[mixed("src/aaa.and:4:5"), unknown("src/aaa.and:1:8", "nothere")],
        ),
        case(
            "warnings only",
            "",
            &[("main.and", &warned("import self.util\n")), ("util.and", &WARN.replace("odd", "even"))],
            0,
            &[mixed("src/main.and:4:5"), mixed("src/util.and:2:5")],
        ),
    ];
    agree("warning", &cases);
}

/// A compiler's status and JSON diagnostics for one fixture, run from the
/// repository root as the conformance tests run it.
fn json_diagnostics(compiler: &Path, command: &str, path: &Path) -> (Option<i32>, String) {
    let root = fixtures::root();
    let out = Command::new(compiler)
        .args([command, "--error-format=json", &fixtures::rel(path)])
        .current_dir(&root)
        .env("ANDLANG_STD_DIR", root.join("std"))
        .env("ANDLANG_RUNTIME_DIR", root.join("runtime"))
        .env("ANDLANG_CACHE_DIR", Path::new(env!("CARGO_TARGET_TMPDIR")).join("json-parity-cache"))
        .output()
        .unwrap();
    (out.status.code(), String::from_utf8(out.stderr).expect("UTF-8 JSON diagnostics"))
}

/// Compare the entire UTF-8 stream, including optional fields and line endings.
fn json_agreement(path: &Path) -> Option<Result<usize, String>> {
    let h = fixtures::headers(path).ok()?;
    if !fixtures::applies_at(&h, fixtures::MILESTONE) || !fixtures::applies_at(&h, fixtures::SELF_HOSTED) {
        return None;
    }
    let command = if h.test_command { "test" } else { "check" };
    let (old_status, old) = json_diagnostics(stage0(), command, path);
    let (new_status, new) = json_diagnostics(self_hosted(), command, path);
    if new_status != old_status || new != old {
        return Some(Err(format!(
            "{}:\n  stage0 (status {old_status:?}): {old:?}\n  self-hosted (status {new_status:?}): {new:?}",
            fixtures::rel(path)
        )));
    }
    Some(Ok(old.lines().count()))
}

/// For every shared check and compile-fail fixture, require the same exit
/// status and byte-identical JSON diagnostics. Pin coverage separately.
#[test]
fn json_diagnostics_match_stage0() {
    let root = fixtures::root();
    let mut programs = Vec::new();
    for dir in ["tests/compile_fail", "tests/check"] {
        fixtures::collect(&root.join(dir), &mut programs);
    }
    let next = std::sync::atomic::AtomicUsize::new(0);
    let results = std::sync::Mutex::new(Vec::new());
    let _ = self_hosted();
    std::thread::scope(|s| {
        for _ in 0..std::thread::available_parallelism().map_or(1, |n| n.get()) {
            s.spawn(|| loop {
                let i = next.fetch_add(1, std::sync::atomic::Ordering::Relaxed);
                let Some(path) = programs.get(i) else { break };
                if let Some(r) = json_agreement(path) {
                    results.lock().unwrap().push(r);
                }
            });
        }
    });
    let results = results.into_inner().unwrap();
    let mut differ: Vec<&String> = results.iter().filter_map(|r| r.as_ref().err()).collect();
    differ.sort();
    assert!(differ.is_empty(), "{}", differ.iter().map(|d| d.as_str()).collect::<Vec<_>>().join("\n"));
    let lines: usize = results.iter().flatten().sum();
    eprintln!("JSON diagnostics: {} programs, {lines} lines, all identical", results.len());
    assert_eq!((results.len(), lines), (948, 2078), "programs and diagnostic lines");
}

/// The diagnostic and the edit use the same byte offsets. Compare both
/// on independent copies at the same display path, including the notice.
#[test]
fn syntax_fixes_match_stage0() {
    let dir = Path::new(env!("CARGO_TARGET_TMPDIR")).join("syntax-fixes");
    std::fs::create_dir_all(&dir).unwrap();
    let path = dir.join("entry.and");
    let bindings = "fn main() {\n    let mutable = 1\n    let\tmut n = 2\n    n += mutable\n}\n";
    let fixed = "fn main() {\n    const mutable = 1\n    var n = 2\n    n += mutable\n}\n";
    let interpolation = "fn main() {\n    println(\"é {let}\")\n}\n";
    let multiline = "fn main() {\n    const s = \"\"\"\n        {let}\n        \"\"\"\n}\n";
    for (text, expected) in [
        (bindings, fixed),
        ("\u{feff}fn main() { let x = 1 }\n", "fn main() { const x = 1 }\n"),
        (interpolation, "fn main() {\n    println(\"é {const}\")\n}\n"),
        (multiline, multiline),
    ] {
        for format in ["--error-format=short", "--error-format=json"] {
            let apply = |exe: &Path| {
                std::fs::write(&path, text).unwrap();
                let out = Command::new(exe)
                    .args(["check", "--fix", format])
                    .arg(&path)
                    .current_dir(fixtures::root())
                    .env("ANDLANG_CACHE_DIR", dir.join("cache"))
                    .env("ANDLANG_STD_DIR", fixtures::root().join("std"))
                    .env("ANDLANG_RUNTIME_DIR", fixtures::root().join("runtime"))
                    .output()
                    .unwrap();
                assert_eq!(out.status.code(), Some(1), "{exe:?}: {out:?}");
                assert!(out.stdout.is_empty(), "{exe:?}: {out:?}");
                assert_eq!(std::fs::read_to_string(&path).unwrap(), expected, "{exe:?}");
                String::from_utf8(out.stderr).unwrap()
            };
            let reference = apply(stage0());
            assert!(reference.contains("E0108"), "{reference}");
            assert_eq!(apply(self_hosted()), reference);
        }
    }
}

#[test]
fn syntax_fixes_do_not_escape_the_entry_file() {
    let dir = Path::new(env!("CARGO_TARGET_TMPDIR")).join("syntax-fix-scope");
    let src = dir.join("src");
    std::fs::create_dir_all(&src).unwrap();
    std::fs::write(
        dir.join("andlang.toml"),
        "[package]\nname = \"app\"\nversion = \"0.1.0\"\nedition = \"2027\"\n",
    )
    .unwrap();
    let entry = src.join("main.and");
    let child = src.join("child.and");
    let main = "import self.child\nfn main() {}\n";
    let module = "pub fn f() { let x = 1 }\n";
    std::fs::write(&entry, main).unwrap();
    std::fs::write(&child, module).unwrap();
    // An imported file is not an edit target until it is itself the input.
    for (path, args, expected) in [
        (&dir, vec!["--fix", "--error-format=short"], module),
        (&dir, vec!["--fix"], module),
        (&child, vec!["--error-format=json"], module),
        (&child, vec!["--fix"], "pub fn f() { const x = 1 }\n"),
    ] {
        let out = Command::new(self_hosted())
            .arg("check")
            .args(args)
            .arg(path)
            .current_dir(fixtures::root())
            .env("ANDLANG_CACHE_DIR", dir.join("cache"))
            .env("ANDLANG_STD_DIR", fixtures::root().join("std"))
            .env("ANDLANG_RUNTIME_DIR", fixtures::root().join("runtime"))
            .output()
            .unwrap();
        assert_eq!(out.status.code(), Some(1), "{out:?}");
        assert!(String::from_utf8_lossy(&out.stderr).contains("E0108"), "{out:?}");
        assert_eq!(std::fs::read_to_string(&entry).unwrap(), main);
        assert_eq!(std::fs::read_to_string(&child).unwrap(), expected);
    }
}

/// A driver error has no place in a file. In JSON both compilers print it
/// as one object with a null span and the path it concerns; a program
/// without diagnostics prints nothing.
#[test]
fn json_driver_errors_agree() {
    let missing = Path::new("/nonexistent/andlang-json-parity.and");
    for command in ["check", "emit-c"] {
        let old = json_diagnostics(stage0(), command, missing);
        assert_eq!(old.0, Some(1), "{old:?}");
        assert!(
            old.1.lines().count() == 1 && old.1.trim_end().ends_with(",\"span\":null,\"help\":null}"),
            "{old:?}"
        );
        assert_eq!(json_diagnostics(self_hosted(), command, missing), old, "{command}");
    }
    let hello = fixtures::root().join("tests/run/hello.and");
    let chosen = fixtures::compiler::selected().exe;
    assert_eq!(json_diagnostics(&chosen, "check", &hello), (Some(0), String::new()));
}

/// The checked-facts interface uses byte offsets into a specific module,
/// not the displayed name of a binding or the order of compiler instances.
fn facts(dir: &Path, args: &[&str], status: i32) -> String {
    let root = fixtures::root();
    let out = Command::new(self_hosted())
        .args(["facts", "--error-format=json", "."])
        .args(args)
        .current_dir(dir)
        .env("ANDLANG_STD_DIR", root.join("std"))
        .env("ANDLANG_RUNTIME_DIR", root.join("runtime"))
        .env("ANDLANG_CACHE_DIR", dir.join("cache"))
        .output()
        .unwrap();
    assert_eq!(out.status.code(), Some(status), "{args:?}: {out:?}");
    if status != 0 {
        assert!(out.stdout.is_empty(), "{out:?}");
        assert!(!out.stderr.is_empty());
        return String::from_utf8(out.stderr).unwrap();
    }
    assert!(out.stderr.is_empty(), "{out:?}");
    String::from_utf8(out.stdout).unwrap()
}

#[test]
fn facts_select_the_smallest_checked_span_in_the_requested_module() {
    let main = "import self.util\nimport std.env\nfn main() { const r#type = util.twice(3) }\n";
    let util = "\u{feff}// é\npub fn twice(n: i32) -> i32 { n + n }\n";
    let dir = Path::new(env!("CARGO_TARGET_TMPDIR")).join("facts-package");
    let app = write(&dir, &case("facts", "", &[("main.and", main), ("util.and", util)], 0, &[]));
    let prefix = concat!(
        r#"{"version":1,"definitions":["#,
        r#"{"source":"u0:main","path":"src/main.and","package":"app","kind":"fn","name":"main","span":{"start":35,"end":39},"type":"fn()"},"#,
        r#"{"source":"u0:main","path":"src/main.and","package":"app","kind":"local","name":"type","span":{"start":50,"end":56},"type":"i32"},"#,
        r#"{"source":"u0:util","path":"src/util.and","package":"app","kind":"fn","name":"twice","span":{"start":13,"end":18},"type":"fn(i32) -> i32"},"#,
        r#"{"source":"u0:util","path":"src/util.and","package":"app","kind":"parameter","name":"n","span":{"start":19,"end":20},"type":"i32"}],"query":"#,
    );
    assert_eq!(facts(&app, &[], 0), format!("{prefix}null}}\n"));
    for (at, ty, span) in [
        (13, r#""fn(i32) -> i32""#, r#"{"start":13,"end":18}"#),
        (36, r#""i32""#, r#"{"start":36,"end":37}"#),
        (37, r#""i32""#, r#"{"start":36,"end":41}"#),
        (0, "null", "null"),
    ] {
        let query = format!(
            r#"{{"source":"u0:util","path":"src/util.and","offset":{at},"type":{ty},"span":{span}}}"#
        );
        let out = facts(&app, &["--source", "u0:util", "--at", &at.to_string()], 0);
        assert_eq!(out, format!("{prefix}{query}}}\n"));
    }
    assert!(
        facts(&app, &["--at", "50"], 0).ends_with("\"type\":\"i32\",\"span\":{\"start\":50,\"end\":56}}}\n")
    );
    for args in [
        &["--source", "u0:util", "--at", "4"][..], // inside é
        &["--source", "std:env", "--at", "0"],
        &["--source", "u0:util"],
        &["--at", "999"],
        &["--at", "18446744073709551616"],
        &["--at", "0x10"],
        &["--at", "0", "--at", "1"],
        &["--fix"],
        &["--", "arg"],
    ] {
        facts(&app, args, 2);
    }
}

/// A library package has facts as it can be checked: every function it
/// defines, used or not, and its `@test` functions only with `--test`.
/// Each record names its package, so a dependency's `src/lib.and` is told
/// apart from the root's.
#[test]
fn facts_list_a_library_and_name_each_record_package() {
    let lib = "pub fn add(a: i32, b: i32) -> i32 { a + b }\nfn unused() -> i32 { 7 }\n@test\nfn adds() { assert(add(1, 2) == 3) }\n";
    let dir = Path::new(env!("CARGO_TARGET_TMPDIR")).join("facts-library").join("mylib");
    let _ = std::fs::remove_dir_all(&dir);
    std::fs::create_dir_all(dir.join("src")).unwrap();
    std::fs::write(dir.join("andlang.toml"), manifest("mylib", "")).unwrap();
    std::fs::write(dir.join("src/lib.and"), lib).unwrap();
    let record = |kind: &str, name: &str, start: usize, end: usize, ty: &str| {
        format!(
            r#"{{"source":"u0:lib","path":"src/lib.and","package":"mylib","kind":"{kind}","name":"{name}","span":{{"start":{start},"end":{end}}},"type":"{ty}"}}"#
        )
    };
    let library = [
        record("fn", "add", 7, 10, "fn(i32, i32) -> i32"),
        record("parameter", "a", 11, 12, "i32"),
        record("parameter", "b", 19, 20, "i32"),
        record("fn", "unused", 47, 53, "fn() -> i32"),
    ]
    .join(",");
    let listed = |records: &str| format!("{{\"version\":1,\"definitions\":[{records}],\"query\":null}}\n");
    assert_eq!(facts(&dir, &[], 0), listed(&library));
    let tested = format!("{library},{}", record("fn", "adds", 78, 82, "fn()"));
    assert_eq!(facts(&dir, &["--test"], 0), listed(&tested));

    let main = "import dep\nfn main() { const n = dep.two() }\n";
    let root = Path::new(env!("CARGO_TARGET_TMPDIR")).join("facts-dependencies");
    let app = write(&root, &case("facts", "dep = { path = \"../dep\" }\n", &[("main.and", main)], 0, &[]));
    let out = facts(&app, &[], 0);
    for (label, package, name) in
        [("u0:main", "app", "main"), ("u1:lib", "dep", "two"), ("u2:lib", "inner", "two")]
    {
        let wanted = format!(
            r#"{{"source":"{label}","path":"src/{}.and","package":"{package}","kind":"fn","name":"{name}""#,
            &label[3..]
        );
        assert!(out.contains(&wanted), "{wanted} in {out}");
    }
}

#[test]
fn facts_use_templates_not_instances_and_require_a_checked_program() {
    let text = "struct Wrap[T] { value: T }\nfn id[T](take x: T) -> T { x }\nfn main() {\n    const n = id(1)\n    const b = id(true)\n}\n";
    let dir = Path::new(env!("CARGO_TARGET_TMPDIR")).join("facts-generics");
    let app = write(&dir, &case("facts", "", &[("main.and", text)], 0, &[]));
    let at = text.find("true").unwrap().to_string();
    let out = facts(&app, &["--at", &at], 0);
    assert_eq!(out, facts(&app, &["--at", &at], 0));
    assert_eq!(out.matches(r#""name":"id""#).count(), 1);
    assert_eq!(out.matches(r#""kind":"type_parameter""#).count(), 2);
    assert!(out.contains(r#""kind":"field","name":"value""#));
    assert!(out.contains(r#""type":"fn(take T) -> T""#));
    assert!(out.split_once(r#""query":"#).unwrap().1.contains(r#""type":"bool""#));
    let rejected = "fn main() {\n    const s = String.new()\n    const t = s\n    println(\"{s}\")\n}\n";
    std::fs::write(app.join("src/main.and"), rejected).unwrap();
    assert!(facts(&app, &[], 1).contains(r#""code":"E0505""#));
}
