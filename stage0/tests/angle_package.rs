//! Gate 5 #243 G5-d, package preview: `andlang fmt --to-angle PACKAGE
//! RELATIVE_SOURCE` prints one loaded source of a package directory,
//! converted from the marks of the package's normal and test checks,
//! and writes nothing. The package is a real scratch multi-module
//! package: a root module calling generic functions in a sibling
//! module and in a path dependency, with indexing, a `@test` function,
//! a `cfg(test)` item, and a dependency whose manifest asks for v0.2
//! (its sources are never converted; the root's are). Each converted
//! file is written into a scratch copy of the package with every
//! manifest's `language-version` set to v0.2, and the `ir` dump of the
//! original package is byte-compared with the dump of the converted
//! copy: only the notation differs, so the dumps must match exactly.
//! A file the loader never read, a file of a dependency, and a
//! package file with an item neither check sees are refused with no
//! stdout and no edits.

mod fixtures;

use std::path::{Path, PathBuf};
use std::process::{Command, Output};
use std::sync::OnceLock;

fn compiler() -> &'static Path {
    static EXE: OnceLock<PathBuf> = OnceLock::new();
    EXE.get_or_init(|| fixtures::build_stage1("andlang-angle-package-stage1"))
}

fn run(args: &[&str]) -> Output {
    Command::new(compiler()).current_dir(fixtures::root()).args(args).output().unwrap()
}

fn write(dir: &Path, rel: &str, text: &str) -> PathBuf {
    let path = dir.join(rel);
    std::fs::create_dir_all(path.parent().unwrap()).unwrap();
    std::fs::write(&path, text).unwrap();
    path
}

fn snapshot(root: &Path) -> Vec<(PathBuf, Vec<u8>)> {
    fn walk(dir: &Path, root: &Path, out: &mut Vec<(PathBuf, Vec<u8>)>) {
        let mut entries: Vec<PathBuf> = std::fs::read_dir(dir).unwrap().flatten().map(|e| e.path()).collect();
        entries.sort();
        for p in entries {
            if p.is_dir() {
                walk(&p, root, out);
            } else {
                out.push((p.strip_prefix(root).unwrap().to_path_buf(), std::fs::read(&p).unwrap()));
            }
        }
    }
    let mut out = Vec::new();
    walk(root, root, &mut out);
    out
}

fn assert_untouched(root: &Path, before: &[(PathBuf, Vec<u8>)]) {
    assert_eq!(&snapshot(root), before, "the preview edited the package at {}", root.display());
}

fn fmt_package(root: &Path, rel: &str) -> Output {
    run(&["fmt", "--to-angle", root.to_str().unwrap(), rel])
}

fn ir_package(root: &Path) -> String {
    let out = Command::new(compiler())
        .current_dir(fixtures::root())
        .args(["ir", "--error-format=short"])
        .arg(root)
        .output()
        .unwrap();
    assert!(
        out.status.success(),
        "ir failed for {}:\n{}",
        root.display(),
        String::from_utf8_lossy(&out.stderr)
    );
    assert!(
        out.stderr.is_empty(),
        "ir wrote stderr for {}: {}",
        root.display(),
        String::from_utf8_lossy(&out.stderr)
    );
    String::from_utf8_lossy(&out.stdout).into_owned()
}

const ROOT_MANIFEST: &str = "[package]\nname = \"preview_app\"\nversion = \"1.0.0\"\nedition = \"2027\"\n\n[dependencies]\nhelper = { path = \"helper\" }\n";
const DEP_MANIFEST: &str = "[package]\nname = \"helper\"\nversion = \"1.0.0\"\nedition = \"2027\"\nlanguage-version = \"v0.2\"\nkind = [\"lib\"]\n";
const DEP_LIB: &str = "pub fn twice<T: Clone>(take v: T) -> T { v.clone() }\n";
const SIBLING: &str = "pub fn first[T: Clone](xs: [T]) -> T { xs[0].clone() }\n\npub fn pick[T: Clone](take xs: List[T]) -> T { xs[0].clone() }\n";
const MAIN: &str = "import self.sibling.{first, pick}\nimport helper\n\nfn main() {\n    const xs = [10, 20, 30]\n    const head = first[i64](xs[..])\n    const doubled = helper.twice[i64](41)\n    var ys = List[i64].new()\n    ys.push(1)\n    const chosen = pick[i64](take ys)\n    println(\"{head} {doubled} {chosen}\")\n}\n\n@test\nfn probe() {\n    const xs = [7]\n    assert_eq(first[i64](xs[..]), 7)\n}\n\n@cfg(test)\nfn test_only[T: Clone](xs: [T]) -> T { first[T](xs) }\n";

/// A scratch package root and its dependency, in canonical form.
fn package(dir: &Path) -> PathBuf {
    let root = dir.join("app");
    let _ = std::fs::remove_dir_all(&root);
    write(&root, "andlang.toml", ROOT_MANIFEST);
    write(&root, "src/main.and", MAIN);
    write(&root, "src/sibling.and", SIBLING);
    write(&root, "helper/andlang.toml", DEP_MANIFEST);
    write(&root, "helper/src/lib.and", DEP_LIB);
    root
}

fn assert_refused_package(_dir: &Path, name: &str, root: &Path, rel: &str) {
    let before = snapshot(root);
    let out = fmt_package(root, rel);
    assert!(
        !out.status.success(),
        "{name}: package preview accepted {rel}:\n{}",
        String::from_utf8_lossy(&out.stdout)
    );
    assert!(
        out.stdout.is_empty(),
        "{name}: refusal printed stdout:\n{}",
        String::from_utf8_lossy(&out.stdout)
    );
    assert!(!out.stderr.is_empty(), "{name}: refusal gave no diagnostic for {rel}");
    assert_untouched(root, &before);
}

#[test]
fn package_files_convert_from_package_marks() {
    let dir = Path::new(env!("CARGO_TARGET_TMPDIR")).join("angle-package");
    let root = package(&dir);
    let before = snapshot(&root);
    let original_ir = ir_package(&root);

    // The root module: cross-module generic calls, indexing, a
    // dependency call, and test-only code, all converted.
    let out = fmt_package(&root, "src/main.and");
    assert!(out.status.success(), "main preview failed:\n{}", String::from_utf8_lossy(&out.stderr));
    let converted_main = String::from_utf8_lossy(&out.stdout).into_owned();
    for want in
        ["first<i64>(xs[..])", "helper.twice<i64>(41)", "List<i64>", "pick<i64>(take ys)", "first<T>(xs)"]
    {
        assert!(converted_main.contains(want), "converted main lacks `{want}`:\n{converted_main}");
    }
    assert!(!converted_main.contains("first[i64]"), "generic call left in [] notation:\n{converted_main}");
    assert!(converted_main.contains("xs[..]"), "indexing rewritten:\n{converted_main}");
    assert_untouched(&root, &before);

    // The sibling module: its declarations convert too.
    let out = fmt_package(&root, "src/sibling.and");
    assert!(out.status.success(), "sibling preview failed:\n{}", String::from_utf8_lossy(&out.stderr));
    let converted_sibling = String::from_utf8_lossy(&out.stdout).into_owned();
    assert!(
        converted_sibling.contains("fn first<T: Clone>"),
        "sibling declaration not converted:\n{converted_sibling}"
    );
    assert!(converted_sibling.contains("xs[0].clone()"), "sibling indexing rewritten:\n{converted_sibling}");
    assert_untouched(&root, &before);

    // A scratch copy with every converted file and v0.2 manifests:
    // the ir dump must be byte-identical to the original's.
    let copy = dir.join("converted-app");
    let _ = std::fs::remove_dir_all(&copy);
    std::fs::create_dir_all(&copy).unwrap();
    write(
        &copy,
        "andlang.toml",
        &ROOT_MANIFEST.replace("[dependencies]", "language-version = \"v0.2\"\n\n[dependencies]"),
    );
    write(&copy, "src/main.and", &converted_main);
    write(&copy, "src/sibling.and", &converted_sibling);
    write(&copy, "helper/andlang.toml", DEP_MANIFEST);
    write(&copy, "helper/src/lib.and", DEP_LIB);
    let converted_ir = ir_package(&copy);
    assert_eq!(original_ir, converted_ir, "ir differs between original and converted package:\noriginal:\n{original_ir}\nconverted:\n{converted_ir}");
}

#[test]
fn package_preview_refuses_unloaded_and_dependency_files() {
    let dir = Path::new(env!("CARGO_TARGET_TMPDIR")).join("angle-package-refusals");
    let root = package(&dir);
    // A file that exists but no module imports: the loader never read
    // it, so its generic sites are not marked by any check.
    write(&root, "src/unused.and", "pub fn unused[T](take v: T) -> T { v }\n");
    let before = snapshot(&root);
    assert_refused_package(&dir, "unimported", &root, "src/unused.and");
    // A dependency's file: it belongs to another package, and this
    // dependency already asks for v0.2.
    assert_refused_package(&dir, "dependency", &root, "helper/src/lib.and");
    assert_eq!(&snapshot(&root), &before, "refusals edited the package");
}

#[test]
fn sibling_test_only_generic_call_converts() {
    let dir = Path::new(env!("CARGO_TARGET_TMPDIR")).join("angle-package-sibling-test-only");
    let root = package(&dir);
    // The generic call lives in a @cfg(test) item of the sibling
    // module, not main. Normal mode drops it, so only the test
    // check marks it; selecting src/sibling.and must use the test
    // check's id for that file.
    write(
        &root,
        "src/sibling.and",
        &SIBLING.replace(
            "pub fn pick",
            "@cfg(test)
pub fn probe[T: Clone](xs: [T]) -> T { first[T](xs) }

pub fn pick",
        ),
    );
    let before = snapshot(&root);
    let out = fmt_package(&root, "src/sibling.and");
    assert!(
        out.status.success(),
        "sibling test-only preview failed:
{}",
        String::from_utf8_lossy(&out.stderr)
    );
    let converted = String::from_utf8_lossy(&out.stdout).into_owned();
    assert!(
        converted.contains("first<T>(xs)"),
        "test-only generic call in sibling not converted:
{converted}"
    );
    assert!(
        !converted.contains("first[T]"),
        "test-only generic call left in [] notation:
{converted}"
    );
    assert!(
        converted.contains("fn probe<T: Clone>"),
        "test-only declaration not converted:
{converted}"
    );
    assert_untouched(&root, &before);
    // Main must still convert: the sibling's test-only item does not
    // affect main's own marks.
    let out = fmt_package(&root, "src/main.and");
    assert!(
        out.status.success(),
        "main preview after sibling test-only item failed:
{}",
        String::from_utf8_lossy(&out.stderr)
    );
    assert!(String::from_utf8_lossy(&out.stdout).contains("first<i64>(xs[..])"));
}

#[test]
fn standalone_inactive_cfg_item_is_refused() {
    let dir = Path::new(env!("CARGO_TARGET_TMPDIR")).join("angle-standalone-cfg");
    let path = dir.join("program.and");
    std::fs::create_dir_all(&dir).unwrap();
    std::fs::write(
        &path,
        "fn id[T](take v: T) -> T { v }\n\nfn main() { const x = id[i32](1) }\n\n@cfg(target_os = \"nowhere\")\nfn dormant[T](take v: T) -> T { id[T](v) }\n",
    )
    .unwrap();
    let before = std::fs::read(&path).unwrap();
    let out = run(&["fmt", "--to-angle", path.to_str().unwrap()]);
    assert!(
        !out.status.success(),
        "standalone preview accepted inactive cfg item:\n{}",
        String::from_utf8_lossy(&out.stdout)
    );
    assert!(out.stdout.is_empty(), "refusal printed stdout:\n{}", String::from_utf8_lossy(&out.stdout));
    assert!(!out.stderr.is_empty(), "refusal gave no diagnostic");
    assert_eq!(std::fs::read(&path).unwrap(), before, "refusal edited the file");
}

#[test]
fn package_preview_refuses_inactive_cfg_items() {
    let dir = Path::new(env!("CARGO_TARGET_TMPDIR")).join("angle-package-cfg");
    let root = package(&dir);
    // An item no check sees: its generic call is marked by neither
    // the normal nor the test check, so converting would be partial.
    write(
        &root,
        "src/main.and",
        &MAIN.replace(
            "@cfg(test)\nfn test_only",
            "@cfg(target_os = \"nowhere\")\nfn dormant[T](take v: T) -> T { v }\n\n@cfg(test)\nfn test_only",
        ),
    );
    assert_refused_package(&dir, "inactive cfg", &root, "src/main.and");
}

#[test]
fn package_preview_refuses_v02_package() {
    let dir = Path::new(env!("CARGO_TARGET_TMPDIR")).join("angle-package-v02");
    let root = package(&dir);
    write(
        &root,
        "andlang.toml",
        &ROOT_MANIFEST.replace("[dependencies]", "language-version = \"v0.2\"\n\n[dependencies]"),
    );
    // The root package now asks for v0.2, so its files are parsed as
    // v0.2 and have no `[]` sites left to turn. The preview refuses
    // rather than echo them back.
    assert_refused_package(&dir, "v0.2 package", &root, "src/main.and");
}

#[test]
fn package_preview_missing_package_is_refused() {
    let dir = Path::new(env!("CARGO_TARGET_TMPDIR")).join("angle-package-missing");
    let missing = dir.join("no-such-package");
    let out = run(&["fmt", "--to-angle", missing.to_str().unwrap(), "src/main.and"]);
    assert!(
        !out.status.success(),
        "missing package accepted:
{}",
        String::from_utf8_lossy(&out.stdout)
    );
    assert!(out.stdout.is_empty(), "missing package printed stdout");
    assert!(!out.stderr.is_empty(), "missing package gave no diagnostic");
    let out = run(&["fmt", "--to-angle", dir.join("no-such.and").to_str().unwrap()]);
    assert!(!out.status.success(), "missing standalone file accepted");
    assert!(out.stdout.is_empty(), "missing standalone file printed stdout");
    assert!(!out.stderr.is_empty(), "missing standalone file gave no diagnostic");
}

#[test]
fn package_preview_usage_errors_write_nothing() {
    let dir = Path::new(env!("CARGO_TARGET_TMPDIR")).join("angle-package-usage");
    let root = package(&dir);
    let before = snapshot(&root);
    for rel in ["main.and", "/tmp/abs.and", "src/../src/main.and", "src/main.rs", "src/main.and "] {
        let out = fmt_package(&root, rel);
        assert_eq!(
            out.status.code(),
            Some(2),
            "expected usage error for {rel:?}, got:\n{}",
            String::from_utf8_lossy(&out.stdout)
        );
        assert!(out.stdout.is_empty(), "usage error printed stdout for {rel:?}");
        assert!(!out.stderr.is_empty(), "usage error gave no message for {rel:?}");
    }
    assert_eq!(&snapshot(&root), &before, "usage errors edited the package");
}

/// The package that loads the standard library for the std preview
/// tests: it imports `std.env` (a bundled module) and uses `List`,
/// so every bundled prelude file and `env` are loaded by both
/// checks. `std.fs` and `std.path` are not imported, and `std/arena`
/// is never loaded by any current compiler.
const STD_PROBE: &str = "import std.env\n\nfn main() {\n    var xs = List[i64].new()\n    xs.push(1)\n    println(\"{xs.len()} {env.target_os().len()}\")\n}\n";

fn std_package(dir: &Path) -> PathBuf {
    let root = dir.join("std-probe");
    let _ = std::fs::remove_dir_all(&root);
    write(
        &root,
        "andlang.toml",
        "[package]\nname = \"std_probe\"\nversion = \"1.0.0\"\nedition = \"2027\"\n",
    );
    write(&root, "src/main.and", STD_PROBE);
    root
}

fn fmt_std(root: &Path, rel: &str) -> Output {
    run(&["fmt", "--to-angle", root.to_str().unwrap(), rel])
}

#[test]
fn std_prelude_converts_from_package_marks() {
    let dir = Path::new(env!("CARGO_TARGET_TMPDIR")).join("angle-std-prelude");
    let root = std_package(&dir);
    let before = snapshot(&root);
    let out = fmt_std(&root, "std/prelude.and");
    assert!(out.status.success(), "prelude preview failed:\n{}", String::from_utf8_lossy(&out.stderr));
    let converted = String::from_utf8_lossy(&out.stdout).into_owned();
    assert!(
        converted.contains("pub enum Option<T> { None, Some(T) }"),
        "prelude enum not converted:\n{converted}"
    );
    assert!(
        converted.contains("pub enum Result<T, E> { Ok(T), Err(E) }"),
        "prelude Result not converted:\n{converted}"
    );
    assert!(converted.contains("impl<T> Option<T>"), "prelude impl not converted:\n{converted}");
    assert!(!converted.contains("pub enum Option[T]"), "prelude left in [] notation:\n{converted}");
    assert_untouched(&root, &before);
}

#[test]
fn std_imported_module_converts_from_package_marks() {
    let dir = Path::new(env!("CARGO_TARGET_TMPDIR")).join("angle-std-env");
    let root = std_package(&dir);
    let before = snapshot(&root);
    let out = fmt_std(&root, "std/env.and");
    assert!(out.status.success(), "env preview failed:\n{}", String::from_utf8_lossy(&out.stderr));
    let converted = String::from_utf8_lossy(&out.stdout).into_owned();
    assert!(converted.contains("pub fn args() -> List<String>"), "env args not converted:\n{converted}");
    assert!(!converted.contains("List[String]"), "env left in [] notation:\n{converted}");
    assert_untouched(&root, &before);
}

#[test]
fn std_bundled_list_converts_generic_calls() {
    let dir = Path::new(env!("CARGO_TARGET_TMPDIR")).join("angle-std-list");
    let root = std_package(&dir);
    let before = snapshot(&root);
    let out = fmt_std(&root, "std/list.and");
    assert!(out.status.success(), "list preview failed:\n{}", String::from_utf8_lossy(&out.stderr));
    let converted = String::from_utf8_lossy(&out.stdout).into_owned();
    assert!(converted.contains("pub struct List<T>"), "list struct not converted:\n{converted}");
    assert!(converted.contains("std.mem.alloc<T>(n)"), "list generic call not converted:\n{converted}");
    assert!(converted.contains("std.ptr.null<T>()"), "list null call not converted:\n{converted}");
    // Comments name `List[T]` in prose; only code sites convert.
    assert!(
        !converted.contains("pub struct List[T]") && !converted.contains("fn new() -> List[T]"),
        "list left in [] notation:\n{converted}"
    );
    assert_untouched(&root, &before);
}

#[test]
fn std_preview_refuses_unloaded_and_lookalike_names() {
    let dir = Path::new(env!("CARGO_TARGET_TMPDIR")).join("angle-std-refusals");
    let root = std_package(&dir);
    let before = snapshot(&root);
    for rel in [
        "std/fs.and",       // not imported by this package
        "std/arena.and",    // seed-only compat file, never loaded
        "std/nope.and",     // no such std file
        "std/sub/env.and",  // nested path, not a std identity
        "std/env.rs",       // wrong extension
        "std/prelude.and ", // trailing space
        "std//prelude.and", // double slash
        "src/../std/prelude.and",
    ] {
        let out = fmt_std(&root, rel);
        assert!(
            !out.status.success(),
            "std preview accepted {rel}:\n{}",
            String::from_utf8_lossy(&out.stdout)
        );
        assert!(
            out.stdout.is_empty(),
            "std preview printed stdout for {rel}:\n{}",
            String::from_utf8_lossy(&out.stdout)
        );
        assert!(!out.stderr.is_empty(), "std preview gave no diagnostic for {rel}");
    }
    assert_eq!(&snapshot(&root), &before, "std refusals edited the package");
}

/// A package that imports every bundled `std.*` module, so all 13 real
/// std files the loader can load are previewable: the eight bundled
/// prelude files plus the five imported modules. `std/arena.and` is
/// not one of them; no current compiler loads it. Its caller stays
/// bracket syntax, so its checks load the checked-in std at v0.1.
const STD_ALL_PROBE: &str = "import std.env\nimport std.fs\nimport std.io\nimport std.path\nimport std.process\nimport std.process.{Command}\n\nfn main() {\n    const joined = path.join(\"a\", \"b\")\n    const ext = path.extension(\"a.txt\").unwrap_or(\"none\")\n    println(\"{joined} {ext} {env.target_os()} {process.id()} {io.stdout().flush().is_ok()}\")\n    const _ = fs.exists(\"no-such\").unwrap_or(false)\n    const _ = Command.new(\"echo\").arg(\"x\").status().is_ok()\n}\n";

fn std_all_package(dir: &Path) -> PathBuf {
    let root = dir.join("std-all-probe");
    let _ = std::fs::remove_dir_all(&root);
    write(
        &root,
        "andlang.toml",
        "[package]\nname = \"std_all_probe\"\nversion = \"1.0.0\"\nedition = \"2027\"\n",
    );
    write(&root, "src/main.and", STD_ALL_PROBE);
    root
}

fn fmt_std_with_std_dir(root: &Path, rel: &str, std_dir: &Path) -> Output {
    Command::new(compiler())
        .current_dir(fixtures::root())
        .args(["fmt", "--to-angle", root.to_str().unwrap(), rel])
        .env("ANDLANG_STD_DIR", std_dir)
        .output()
        .unwrap()
}

fn check_package_with_std(root: &Path, std_dir: &Path) -> Output {
    Command::new(compiler())
        .current_dir(fixtures::root())
        .args(["check", "--error-format=short"])
        .arg(root)
        .env("ANDLANG_STD_DIR", std_dir)
        .output()
        .unwrap()
}

fn check_package(root: &Path) -> Output {
    Command::new(compiler())
        .current_dir(fixtures::root())
        .args(["check", "--error-format=short"])
        .arg(root)
        .output()
        .unwrap()
}

/// The checked-in std, at the repo root after the Gate 7 move
/// (`std/`), or `stage0/std` today.
fn checked_in_std() -> PathBuf {
    let root = fixtures::root();
    if root.join("std").is_dir() {
        root.join("std")
    } else {
        root.join("stage0/std")
    }
}

/// All 13 real std files the loader loads, in `STD_FILES` order plus
/// the imported `std.*` modules. No `arena.and`: nothing loads it.
const ALL_STD_FILES: [&str; 13] = [
    "prelude.and",
    "primitives.and",
    "tuple_cmp.and",
    "tuple_clone_fmt_hash.and",
    "list.and",
    "map.and",
    "arena_id.and",
    "ffi.and",
    "env.and",
    "fs.and",
    "io.and",
    "path.and",
    "process.and",
];

#[test]
fn std_preview_refuses_an_already_angle_marked_std() {
    let dir = Path::new(env!("CARGO_TARGET_TMPDIR")).join("angle-std-already-angle");
    let root = std_all_package(&dir);
    let before = snapshot(&root);
    let checked_in = checked_in_std();

    // Build a real angle std: preview every loaded std file from the
    // bracket std, and save each successful preview's stdout. This
    // uses the default std (no marker), so the previews convert from
    // the checked-in bracket sources.
    let angle_std = dir.join("angle-std");
    let _ = std::fs::remove_dir_all(&angle_std);
    std::fs::create_dir_all(&angle_std).unwrap();
    for file in ALL_STD_FILES {
        let out = fmt_std(&root, &format!("std/{file}"));
        assert!(
            out.status.success(),
            "preview of std/{file} failed while building the angle std:\n{}",
            String::from_utf8_lossy(&out.stderr)
        );
        assert!(
            !out.stdout.is_empty(),
            "preview of std/{file} printed no converted source while building the angle std"
        );
        assert!(
            std::fs::write(angle_std.join(file), &out.stdout).is_ok(),
            "could not save the converted std/{file}"
        );
    }
    // The previews themselves wrote nothing into the caller package.
    assert_eq!(&snapshot(&root), &before, "building the angle std edited the package");

    // Mark the converted std v0.2. Only now is the refusal a property
    // of a genuinely angle std, not of bracket sources parsed as v0.2.
    std::fs::write(angle_std.join("language-version"), "v0.2\n").unwrap();

    // Prove the converted library actually works: a bracket caller
    // checks against it through ANDLANG_STD_DIR.
    let out = check_package_with_std(&root, &angle_std);
    assert!(
        out.status.success(),
        "bracket caller did not check against the converted v0.2 std:\n{}",
        String::from_utf8_lossy(&out.stderr)
    );
    assert!(
        out.stderr.is_empty(),
        "check against the converted v0.2 std wrote stderr: {}",
        String::from_utf8_lossy(&out.stderr)
    );

    // Now previewing an already-v0.2 file must refuse, specifically
    // because it is already v0.2, with empty stdout.
    for rel in ["std/prelude.and", "std/list.and", "std/env.and"] {
        let out = fmt_std_with_std_dir(&root, rel, &angle_std);
        assert!(
            !out.status.success(),
            "std preview accepted {rel} under a v0.2 marker:\n{}",
            String::from_utf8_lossy(&out.stdout)
        );
        assert!(
            out.stdout.is_empty(),
            "std preview printed stdout for {rel} under a v0.2 marker:\n{}",
            String::from_utf8_lossy(&out.stdout)
        );
        assert!(
            String::from_utf8_lossy(&out.stderr).contains("already uses language-version v0.2"),
            "std preview for {rel} did not refuse because the source is already v0.2:\n{}",
            String::from_utf8_lossy(&out.stderr)
        );
    }
    assert_eq!(&snapshot(&root), &before, "v0.2-marker refusals edited the package");
    assert!(!checked_in.join("language-version").exists(), "the checked-in std gained a marker");
    // The caller itself is untouched and still checks at the default
    // bracket std, so the marker never leaked into the caller.
    let out = check_package(&root);
    assert!(
        out.status.success(),
        "caller no longer checks at the default std:\n{}",
        String::from_utf8_lossy(&out.stderr)
    );
}
