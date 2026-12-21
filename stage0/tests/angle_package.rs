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
