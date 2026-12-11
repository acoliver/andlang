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
//! The last test compares the two compilers' JSON diagnostics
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
    let root = fixtures::root();
    let out = Command::new(compiler)
        .args(["check", "--error-format=short", "."])
        .current_dir(app)
        .env("ANDLANG_STD_DIR", root.join("stage0/std"))
        .env("ANDLANG_RUNTIME_DIR", root.join("stage0/runtime"))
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
fn json_diagnostics(compiler: &Path, command: &str, path: &Path) -> (Option<i32>, Vec<String>) {
    let root = fixtures::root();
    let out = Command::new(compiler)
        .args([command, "--error-format=json", &fixtures::rel(path)])
        .current_dir(&root)
        .env("ANDLANG_STD_DIR", root.join("stage0/std"))
        .env("ANDLANG_RUNTIME_DIR", root.join("stage0/runtime"))
        .env("ANDLANG_CACHE_DIR", Path::new(env!("CARGO_TARGET_TMPDIR")).join("json-parity-cache"))
        .output()
        .unwrap();
    (out.status.code(), String::from_utf8_lossy(&out.stderr).lines().map(str::to_owned).collect())
}

/// `line` without the place `key` of its `borrow` member and without
/// the `related` entry whose message ends with `message`: what stage0's
/// line is when that place is not known.
fn without_place(line: &str, key: &str, message: &str) -> String {
    let mut out = line.to_string();
    let member = format!(",\"{key}\":{{");
    if let Some(start) = out.find(&member) {
        let end = start + out[start..].find('}').expect("a place is an object") + 1;
        out.replace_range(start..end, "");
    }
    let closing = format!("{message}\"}}");
    if let Some(at) = out.find(&closing) {
        let end = at + closing.len();
        let start = out[..at].rfind("{\"path\":").expect("a related entry starts with its path");
        // The entry goes with one of the commas beside it.
        if out[..start].ends_with(',') {
            out.replace_range(start - 1..end, "");
        } else if out[end..].starts_with(',') {
            out.replace_range(start..end + 1, "");
        } else {
            out.replace_range(start..end, "");
        }
        out = out.replace(",\"related\":[]", "");
    }
    out
}

/// Whether the self-hosted compiler's JSON diagnostic `new` is stage0's
/// `old`, or `old` without the places this compiler does not record yet:
/// where a borrow is used later, and where an iterator's or a split's
/// borrow was made.
fn agrees_as_far_as_it_goes(old: &str, new: &str) -> bool {
    let later = without_place(old, "later_use", "the borrow is used later here");
    let unmade = |line: &str| without_place(line, "creation", " is borrowed here");
    let loop_borrow = old.contains("\"live_borrow\":\"the iterator\"")
        || old.contains("\"live_borrow\":\"the split input\"");
    new == old || new == later || (loop_borrow && (new == unmade(old) || new == unmade(&later)))
}

/// What the two compilers gave for one fixture: its lines and how many
/// are identical in every member; or why they disagree.
fn json_agreement(path: &Path) -> Option<Result<(usize, usize), String>> {
    let h = fixtures::headers(path).ok()?;
    if !fixtures::applies_at(&h, fixtures::MILESTONE) || !fixtures::applies_at(&h, fixtures::SELF_HOSTED) {
        return None;
    }
    let command = if h.test_command { "test" } else { "check" };
    let (old_status, old) = json_diagnostics(stage0(), command, path);
    let (new_status, new) = json_diagnostics(self_hosted(), command, path);
    let agree = new.len() == old.len() && old.iter().zip(&new).all(|(o, n)| agrees_as_far_as_it_goes(o, n));
    if new_status != old_status || !agree {
        return Some(Err(format!(
            "{}:\n  stage0 (status {old_status:?}): {old:?}\n  self-hosted (status {new_status:?}): {new:?}",
            fixtures::rel(path)
        )));
    }
    Some(Ok((old.len(), old.iter().zip(&new).filter(|(a, b)| a == b).count())))
}

/// On every fixture of `tests/compile_fail` and `tests/check` that applies
/// to both compilers, the self-hosted compiler prints stage0's JSON
/// diagnostics: the same status, the same lines in the same order, and in
/// each the same severity, code, message, path, span and `help`. After
/// `help` it writes `borrow`, `related` and `fixes` as stage0 does, except
/// that it does not yet know every place a borrow is used later, or where
/// an iterator's or a split's borrow was made: there it leaves the place
/// out and never writes another. The last count below is the lines that
/// are stage0's in full, and rises as those places are ported.
#[test]
fn json_diagnostics_agree_on_their_common_members() {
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
    let lines: usize = results.iter().flatten().map(|r| r.0).sum();
    let whole: usize = results.iter().flatten().map(|r| r.1).sum();
    eprintln!("JSON diagnostics: {} programs, {lines} lines, {whole} identical in full", results.len());
    assert_eq!(
        (results.len(), lines, whole),
        (914, 1879, 1534),
        "programs, lines, and lines identical in full"
    );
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
        assert!(old.1.len() == 1 && old.1[0].ends_with(",\"span\":null,\"help\":null}"), "{old:?}");
        assert_eq!(json_diagnostics(self_hosted(), command, missing), old, "{command}");
    }
    let hello = fixtures::root().join("tests/run/hello.and");
    for compiler in [stage0(), self_hosted()] {
        assert_eq!(
            json_diagnostics(compiler, "check", &hello),
            (Some(0), Vec::new()),
            "{}",
            compiler.display()
        );
    }
}
