//! G5-d: preview the compiler and its loaded std in a single batch.
//! Compare the original IR with both library versions. Formatting can
//! shift byte offsets, but every other byte of the IR must match.

mod fixtures;

use std::path::{Path, PathBuf};
use std::process::{Command, Output};
use std::sync::OnceLock;

fn compiler() -> &'static Path {
    static EXE: OnceLock<PathBuf> = OnceLock::new();
    EXE.get_or_init(|| fixtures::build_stage1("andlang-angle-scratch-migration-stage1"))
}

fn root() -> PathBuf {
    fixtures::root()
}

/// The checked-in std tree, at `std/` after the #250 move or
/// `stage0/std` before it. This names the tree only to snapshot it
/// and to assert it carries no marker; the batch requests below use
/// `std/...` request syntax, which the compiler resolves through the
/// loader, so they work under either layout.
fn checked_in_std() -> PathBuf {
    let root = root();
    if root.join("std").is_dir() {
        root.join("std")
    } else {
        root.join("stage0/std")
    }
}

/// All 13 real std files the loader loads: the eight bundled prelude
/// files plus the five imported `std.*` modules. `arena.and` is never
/// loaded by a current compiler.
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

fn write_file(dir: &Path, rel: &str, text: impl AsRef<[u8]>) {
    let path = dir.join(rel);
    std::fs::create_dir_all(path.parent().unwrap()).unwrap();
    std::fs::write(path, text).unwrap();
}

fn snapshot(root: &Path) -> Vec<(PathBuf, Vec<u8>)> {
    fn walk(dir: &Path, root: &Path, out: &mut Vec<(PathBuf, Vec<u8>)>) {
        let mut entries: Vec<PathBuf> = std::fs::read_dir(dir)
            .unwrap_or_else(|e| panic!("snapshot {}: {e}", dir.display()))
            .map(|e| e.expect("snapshot entry").path())
            .collect();
        entries.sort();
        for p in entries {
            if p.file_name().is_some_and(|n| n == ".andlang-cache") {
                // Ignored by git, and written by any build running beside this.
                continue;
            }
            if p.is_dir() {
                walk(&p, root, out);
            } else {
                out.push((
                    p.strip_prefix(root).expect("snapshot path under root").to_path_buf(),
                    std::fs::read(&p).unwrap_or_else(|e| panic!("snapshot {}: {e}", p.display())),
                ));
            }
        }
    }
    let mut out = Vec::new();
    walk(root, root, &mut out);
    out
}

fn assert_untouched(label: &str, root: &Path, before: &[(PathBuf, Vec<u8>)]) {
    assert_eq!(&snapshot(root), before, "{label} was edited");
}

/// A scratch command against the shared stage1. `std_dir` selects a
/// scratch standard library; `None` pins the checked-in one by
/// removing `ANDLANG_STD_DIR` from the environment.
fn command(args: &[&str], std_dir: Option<&Path>) -> Command {
    let mut c = Command::new(compiler());
    c.current_dir(root()).args(args);
    match std_dir {
        Some(dir) => {
            c.env("ANDLANG_STD_DIR", dir);
        }
        None => {
            c.env_remove("ANDLANG_STD_DIR");
        }
    }
    c.env_remove("ANDLANG_RUNTIME_DIR");
    c
}

fn fmt_preview(pkg: &Path, rel: &str, std_dir: Option<&Path>) -> Output {
    command(&["fmt", "--to-angle", pkg.to_str().unwrap(), rel], std_dir).output().unwrap()
}

fn fmt_batch(pkg: &Path, rels: &[String], std_dir: Option<&Path>) -> Output {
    let mut args = vec!["fmt", "--to-angle", "--batch", pkg.to_str().unwrap()];
    args.extend(rels.iter().map(String::as_str));
    command(&args, std_dir).output().unwrap()
}

fn ok(what: &str, pkg: &Path, out: &Output) {
    assert!(
        out.status.success(),
        "{what} failed for {}:\n{}",
        pkg.display(),
        String::from_utf8_lossy(&out.stderr)
    );
    assert!(
        out.stderr.is_empty(),
        "{what} wrote stderr for {}: {}",
        pkg.display(),
        String::from_utf8_lossy(&out.stderr)
    );
}

fn ir_package(pkg: &Path, std_dir: Option<&Path>) -> String {
    let out = command(&["ir", "--error-format=short", pkg.to_str().unwrap()], std_dir).output().unwrap();
    ok("ir", pkg, &out);
    assert!(!out.stdout.is_empty(), "empty IR for {}", pkg.display());
    String::from_utf8(out.stdout)
        .unwrap_or_else(|e| panic!("ir stdout for {} is not UTF-8: {e}", pkg.display()))
}

fn check_package(pkg: &Path, std_dir: Option<&Path>) {
    let out = command(&["check", "--error-format=short", pkg.to_str().unwrap()], std_dir).output().unwrap();
    ok("check", pkg, &out);
}

/// Parses one decimal length line: digits only, no sign,
/// no leading zeros unless the length is exactly `0`, terminated by
/// a single `\n`.
fn frame_len(stdout: &[u8], at: usize) -> (usize, usize) {
    let nl = stdout[at..]
        .iter()
        .position(|&b| b == b'\n')
        .unwrap_or_else(|| panic!("frame at {at}: no length newline"));
    let digits = &stdout[at..at + nl];
    assert!(
        !digits.is_empty() && digits.iter().all(|b| b.is_ascii_digit()),
        "frame at {at}: bad length {:?}",
        String::from_utf8_lossy(digits)
    );
    assert!(digits.len() == 1 || digits[0] != b'0', "frame at {at}: leading zero");
    let len = std::str::from_utf8(digits).unwrap().parse().unwrap_or_else(|e| panic!("frame at {at}: {e}"));
    (len, at + nl + 1)
}

/// Strictly splits batch stdout into its frames, in request order.
/// Every frame must fit exactly and decode as UTF-8; trailing
/// bytes after the last frame are an error.
fn split_frames(stdout: &[u8], want: usize) -> Vec<Vec<u8>> {
    let mut frames = Vec::new();
    let mut at = 0;
    while at < stdout.len() {
        let (len, body) = frame_len(stdout, at);
        assert!(
            len <= stdout.len() - body,
            "frame at {at} declares {len} bytes, only {} remain",
            stdout.len() - body
        );
        frames.push(stdout[body..body + len].to_vec());
        at = body + len;
    }
    assert_eq!(frames.len(), want, "batch returned {} frames, wanted {want}", frames.len());
    frames
}

fn batch_texts(pkg: &Path, rels: &[String], std_dir: Option<&Path>) -> Vec<(String, String)> {
    let out = fmt_batch(pkg, rels, std_dir);
    assert!(
        out.status.success(),
        "batch failed for {}:\n{}",
        rels.join(", "),
        String::from_utf8_lossy(&out.stderr)
    );
    assert!(out.stderr.is_empty(), "batch wrote stderr: {}", String::from_utf8_lossy(&out.stderr));
    split_frames(&out.stdout, rels.len())
        .into_iter()
        .zip(rels)
        .map(|(bytes, rel)| {
            (
                rel.clone(),
                String::from_utf8(bytes).unwrap_or_else(|e| panic!("frame for {rel} is not UTF-8: {e}")),
            )
        })
        .collect()
}

/// `line` up to and including the `@` of the ` @start:end` annotation it
/// ends with, if it ends with one.
fn without_offsets(line: &str) -> Option<&str> {
    let at = line.rfind(" @")? + 2;
    let (start, end) = line[at..].split_once(':')?;
    let digits = |s: &str| !s.is_empty() && s.bytes().all(|b| b.is_ascii_digit());
    (digits(start) && digits(end)).then_some(&line[..at])
}

/// The IR dump with only the offsets of its `@start:end` annotations
/// dropped. The printer writes one last on its line, or before a final
/// ` pattern`. A string is printed on one line and ends with its quote,
/// so text in it never ends a line. The `program` line has no annotation
/// and shows library names unquoted: it is kept as it is.
fn normalize_ir(dump: &str) -> String {
    let mut out = String::with_capacity(dump.len());
    for line in dump.split_inclusive('\n') {
        let (text, newline) = line.strip_suffix('\n').map_or((line, ""), |t| (t, "\n"));
        let (body, suffix) = text.strip_suffix(" pattern").map_or((text, ""), |t| (t, " pattern"));
        match without_offsets(body) {
            Some(kept) if !text.starts_with("program ") => {
                out.push_str(kept);
                out.push_str(suffix);
            }
            _ => out.push_str(text),
        }
        out.push_str(newline);
    }
    out
}

fn assert_normalized_ir_equal(label: &str, original: &str, converted: &str) {
    let original = normalize_ir(original);
    let converted = normalize_ir(converted);
    if original == converted {
        return;
    }
    let (a, b): (Vec<&str>, Vec<&str>) = (original.lines().collect(), converted.lines().collect());
    let at = a.iter().zip(&b).position(|(x, y)| x != y).unwrap_or(a.len().min(b.len()));
    panic!(
        "{label}: normalized ir differs at line {}:\n  original:  {}\n  converted: {}",
        at + 1,
        a.get(at).unwrap_or(&"<end>"),
        b.get(at).unwrap_or(&"<end>")
    );
}

fn assert_normalized_ir_differs(label: &str, a: &str, b: &str) {
    assert_ne!(normalize_ir(a), normalize_ir(b), "{label}: normalized ir unexpectedly matches");
}

fn set_language_version(text: &str) -> String {
    assert!(text.lines().any(|line| line == "[package]"));
    text.replacen("[package]", "[package]\nlanguage-version = \"v0.2\"", 1)
}

#[test]
fn scratch_migration_converts_real_compiler_and_std() {
    let dir = Path::new(env!("CARGO_TARGET_TMPDIR")).join("angle-scratch-migration");
    let _ = std::fs::remove_dir_all(&dir);
    std::fs::create_dir_all(&dir).unwrap();
    let compiler_dir = root().join("compiler");
    let std_dir = checked_in_std();
    assert!(!std_dir.join("language-version").exists(), "the checked-in std already has a version marker");
    let before_compiler = snapshot(&compiler_dir);
    let before_std = snapshot(&std_dir);

    let mut rels: Vec<String> = before_compiler
        .iter()
        .map(|(path, _)| path)
        .filter(|path| path.starts_with("src") && path.extension().is_some_and(|ext| ext == "and"))
        .map(|path| path.to_str().unwrap().replace('\\', "/"))
        .collect();
    assert!(!rels.is_empty(), "no compiler sources found");
    rels.extend(ALL_STD_FILES.iter().map(|file| format!("std/{file}")));
    let converted_dir = dir.join("converted-compiler");
    let scratch_std = dir.join("scratch-std");
    for (rel, text) in batch_texts(&compiler_dir, &rels, None) {
        if let Some(name) = rel.strip_prefix("std/") {
            write_file(&scratch_std, name, text);
        } else {
            write_file(&converted_dir, &rel, text);
        }
    }
    write_file(&scratch_std, "language-version", "v0.2\n");
    let manifest = std::fs::read_to_string(compiler_dir.join("andlang.toml")).unwrap();
    write_file(&converted_dir, "andlang.toml", set_language_version(&manifest));

    // The converted compiler checks against both the real v0.1 std
    // and the scratch v0.2 std, and dumps the same IR as the
    // original in both pairings.
    let original_ir = ir_package(&compiler_dir, None);
    let with_real_std = ir_package(&converted_dir, None);
    let with_scratch_std = ir_package(&converted_dir, Some(&scratch_std));
    check_package(&converted_dir, None);
    check_package(&converted_dir, Some(&scratch_std));
    assert_normalized_ir_equal("converted compiler against real std", &original_ir, &with_real_std);
    assert_normalized_ir_equal("converted compiler against scratch std", &original_ir, &with_scratch_std);

    assert_untouched("compiler", &compiler_dir, &before_compiler);
    assert_untouched("checked-in std", &std_dir, &before_std);
}

fn write_probe(dir: &Path, subdir: &str, version: Option<&str>, main: &str) -> PathBuf {
    // The `program` header of the IR dump names the package, so every
    // probe in a comparison shares one package name; only the
    // directory differs.
    let pkg = dir.join(subdir);
    let manifest = format!(
        "[package]\nname = \"neg_probe\"\nversion = \"1.0.0\"\nedition = \"2027\"\n{}",
        version.map(|v| format!("language-version = \"{v}\"\n")).unwrap_or_default()
    );
    write_file(&pkg, "andlang.toml", &manifest);
    write_file(&pkg, "src/main.and", main);
    pkg
}

#[test]
fn migration_comparison_catches_semantic_and_string_changes() {
    let dir = Path::new(env!("CARGO_TARGET_TMPDIR")).join("angle-scratch-migration-negative");
    let _ = std::fs::remove_dir_all(&dir);
    std::fs::create_dir_all(&dir).unwrap();
    // A generic call and a string literal that looks exactly like an
    // IR annotation. The conversion must keep the literal and only
    // change the generic notation.
    let original = "fn id[T](take v: T) -> T { v }\nfn main() {\n    const x = id[i64](41)\n    println(\"{x} @12:34\")\n}\n";
    let orig_pkg = write_probe(&dir, "neg_probe", None, original);
    let before = snapshot(&orig_pkg);
    let out = fmt_preview(&orig_pkg, "src/main.and", None);
    ok("preview", &orig_pkg, &out);
    let converted =
        String::from_utf8(out.stdout).unwrap_or_else(|e| panic!("preview stdout is not UTF-8: {e}"));
    assert!(converted.contains("id<i64>(41)"), "generic call not converted:\n{converted}");
    assert!(converted.contains("@12:34"), "annotation-looking string literal lost:\n{converted}");
    assert_untouched("negative probe", &orig_pkg, &before);

    let conv_pkg = write_probe(&dir, "neg_conv", Some("v0.2"), &converted);
    let original_ir = ir_package(&orig_pkg, None);
    let converted_ir = ir_package(&conv_pkg, None);
    assert_normalized_ir_equal("clean conversion", &original_ir, &converted_ir);

    // A semantic change in the converted source (41 to 42) must be
    // visible through the normalized comparison.
    let semantic = converted.replacen("id<i64>(41)", "id<i64>(42)", 1);
    assert_ne!(semantic, converted, "semantic tamper did not apply");
    let semantic_pkg = write_probe(&dir, "neg_semantic", Some("v0.2"), &semantic);
    assert_normalized_ir_differs("semantic change", &original_ir, &ir_package(&semantic_pkg, None));

    // Changing only the annotation-looking string literal must also
    // be visible: normalization drops real `@start:end` offsets
    // outside strings, never string data.
    let string_tamper = converted.replacen("@12:34", "@99:99", 1);
    assert_ne!(string_tamper, converted, "string tamper did not apply");
    let string_pkg = write_probe(&dir, "neg_string", Some("v0.2"), &string_tamper);
    assert_normalized_ir_differs(
        "annotation-looking string change",
        &original_ir,
        &ir_package(&string_pkg, None),
    );
}

#[test]
fn normalize_ir_drops_only_annotation_offsets_outside_strings() {
    // Offset-only differences normalize away.
    assert_eq!(
        normalize_ir("  fn 0 main normal u0:t src=0 params=[] ret=() loops=0 export=- inline=-\n    local 0 x i64 const @5:6\n"),
        normalize_ir("  fn 0 main normal u0:t src=0 params=[] ret=() loops=0 export=- inline=-\n    local 0 x i64 const @99:100\n")
    );
    // Presence of an annotation still counts.
    assert_ne!(normalize_ir("    local 0 x i64 const @5:6\n"), normalize_ir("    local 0 x i64 const\n"));
    // A semantic difference is not normalized away.
    assert_ne!(normalize_ir("int 1 : i64 @5:6\n"), normalize_ir("int 2 : i64 @5:6\n"));
    // Annotation-looking text inside a string literal is preserved:
    // only the real annotation after the string may change.
    assert_eq!(normalize_ir("str \"@12:34\" : str @5:6\n"), normalize_ir("str \"@12:34\" : str @77:88\n"));
    assert_ne!(normalize_ir("str \"@12:34\" : str @5:6\n"), normalize_ir("str \"@99:99\" : str @5:6\n"));
    // An escaped quote inside a string does not end the string, so
    // the annotation-looking text after it is still string data.
    assert_eq!(
        normalize_ir("str \"a \\\" @1:2\" : str @5:6\n"),
        normalize_ir("str \"a \\\" @1:2\" : str @9:10\n")
    );
    assert_ne!(
        normalize_ir("str \"a \\\" @1:2\" : str @5:6\n"),
        normalize_ir("str \"a \\\" @3:4\" : str @5:6\n")
    );
    // A bare `@` that is not `digits:digits` is kept as written.
    assert_eq!(normalize_ir("elems @- local 0\n"), "elems @- local 0\n");
    // An annotation followed by a `pattern` suffix is still an annotation.
    assert_eq!(
        normalize_ir("local 0 x i64 const @5:6 pattern\n"),
        normalize_ir("local 0 x i64 const @99:100 pattern\n")
    );
    // A library name in the header is not an annotation.
    assert_ne!(
        normalize_ir("program p main main=1 link=demo@12:34\n"),
        normalize_ir("program p main main=1 link=demo@99:99\n")
    );
    assert_ne!(
        normalize_ir("program p main main=1 link=a @12:34\n"),
        normalize_ir("program p main main=1 link=a @99:99\n")
    );
    // Nor is text before the end of a line.
    assert_ne!(
        normalize_ir("str \"@1:2 pattern\" : str @5:6\n"),
        normalize_ir("str \"@3:4 pattern\" : str @5:6\n")
    );
    assert_ne!(normalize_ir("x @5:6 y\n"), normalize_ir("x @7:8 y\n"));
    // `digits:digits` glued to other text is not an annotation position.
    assert_eq!(normalize_ir("x @5:6y\n"), "x @5:6y\n");
    assert_ne!(normalize_ir("x @5:6y\n"), normalize_ir("x @7:8y\n"));
}

/// A two-file package for the batch contract tests: a sibling
/// module and a main module that calls a generic function in it,
/// with a non-ASCII string literal and a byte order mark in main.
fn batch_package(dir: &Path) -> PathBuf {
    let root = dir.join("batch-app");
    let _ = std::fs::remove_dir_all(&root);
    write_file(
        &root,
        "andlang.toml",
        "[package]\nname = \"batch_app\"\nversion = \"1.0.0\"\nedition = \"2027\"\n",
    );
    write_file(&root, "src/sibling.and", "pub fn first[T: Clone](xs: [T]) -> T { xs[0].clone() }\n");
    write_file(
        &root,
        "src/main.and",
        b"\xef\xbb\xbfimport self.sibling.{first}\n\nfn main() {\n    const xs = [1, 2]\n    println(\"{first[i64](xs[..])} caf\xc3\xa9\")\n}\n",
    );
    root
}

#[test]
fn batch_matches_single_previews_with_bom_and_non_ascii() {
    let dir = Path::new(env!("CARGO_TARGET_TMPDIR")).join("angle-batch");
    let root = batch_package(&dir);
    let before = snapshot(&root);
    let rels = vec!["src/main.and".to_string(), "src/sibling.and".to_string()];
    let batched = batch_texts(&root, &rels, None);
    let expected: Vec<(String, String)> = rels
        .iter()
        .map(|rel| {
            let out = fmt_preview(&root, rel, None);
            ok("single preview", &root, &out);
            (rel.clone(), String::from_utf8(out.stdout).unwrap())
        })
        .collect();
    assert_eq!(batched, expected, "batch frames differ from independent previews");
    assert!(
        batched[0].1.starts_with('\u{feff}'),
        "batch lost the byte order mark:\n{:?}",
        &batched[0].1[..batched[0].1.len().min(8)]
    );
    assert!(batched[0].1.contains("first<i64>(xs[..])"), "batch main not converted:\n{}", batched[0].1);
    assert!(batched[0].1.contains("caf\u{e9}"), "batch main lost non-ASCII text:\n{}", batched[0].1);
    assert!(batched[1].1.contains("fn first<T: Clone>"), "batch sibling not converted:\n{}", batched[1].1);
    assert_untouched("batch package", &root, &before);
}

#[test]
fn batch_failure_later_in_request_keeps_stdout_empty() {
    let dir = Path::new(env!("CARGO_TARGET_TMPDIR")).join("angle-batch-failure");
    let root = batch_package(&dir);
    let before = snapshot(&root);
    // The first source converts, the second is not loaded: the
    // batch must not emit the first frame before refusing.
    let rels = vec!["src/main.and".to_string(), "src/unused.and".to_string()];
    let out = fmt_batch(&root, &rels, None);
    let single = fmt_preview(&root, "src/unused.and", None);
    assert_eq!(out.status.code(), Some(1), "batch accepted an unloaded source");
    assert!(out.stdout.is_empty(), "batch failure printed stdout:\n{}", String::from_utf8_lossy(&out.stdout));
    let why = String::from_utf8_lossy(&out.stderr);
    assert!(why.contains("src/unused.and cannot be converted"), "wrong refusal: {why}");
    assert_eq!((out.status.code(), &out.stderr), (single.status.code(), &single.stderr));
    assert_untouched("batch failure package", &root, &before);
}

#[test]
fn batch_refuses_invalid_paths_before_checks() {
    let dir = Path::new(env!("CARGO_TARGET_TMPDIR")).join("angle-batch-usage");
    let root = batch_package(&dir);
    let before = snapshot(&root);
    // A package that is not there is status 1 once it is read, so a
    // usage error for it shows that the paths were refused first.
    let missing = dir.join("no-such-package");
    let out = fmt_batch(&missing, &["src/main.and".to_string()], None);
    assert_eq!(out.status.code(), Some(1), "a missing package is not a usage error");
    for rels in [
        vec!["main.and".to_string()],
        vec!["/tmp/abs.and".to_string()],
        vec!["src/../src/main.and".to_string()],
        vec!["src/main.rs".to_string()],
        vec!["std/sub/env.and".to_string()],
        vec!["src/main.and".to_string(), "src/../src/main.and".to_string()],
    ] {
        let out = fmt_batch(&missing, &rels, None);
        assert_eq!(out.status.code(), Some(2), "expected usage error for {rels:?}");
        assert!(out.stdout.is_empty(), "usage error printed stdout for {rels:?}");
        assert!(out.stderr.starts_with(b"usage: "), "usage error gave no usage for {rels:?}");
    }
    let out = Command::new(compiler())
        .current_dir(fixtures::root())
        .args(["fmt", "--to-angle", "--batch", root.to_str().unwrap()])
        .output()
        .unwrap();
    assert_eq!(out.status.code(), Some(2), "batch with no sources should exit 2");
    assert!(out.stdout.is_empty(), "batch with no sources printed stdout");
    assert_untouched("batch usage package", &root, &before);
}

#[test]
fn split_frames_is_strict() {
    assert_eq!(split_frames(b"3\nabc", 1), vec![b"abc".to_vec()]);
    assert_eq!(split_frames(b"0\n", 1), vec![Vec::<u8>::new()]);
    assert_eq!(split_frames(b"2\nhi3\nbye", 2), vec![b"hi".to_vec(), b"bye".to_vec()]);
    assert!(std::panic::catch_unwind(|| split_frames(b"03\nabc", 1)).is_err(), "leading zero accepted");
    assert!(std::panic::catch_unwind(|| split_frames(b"-1\na", 1)).is_err(), "signed length accepted");
    assert!(std::panic::catch_unwind(|| split_frames(b"5\nabc", 1)).is_err(), "short frame accepted");
    assert!(std::panic::catch_unwind(|| split_frames(b"1\naX", 1)).is_err(), "trailing bytes accepted");
    assert!(std::panic::catch_unwind(|| split_frames(b"1\na", 2)).is_err(), "frame count mismatch accepted");
}

#[test]
fn set_language_version_lands_inside_package() {
    let manifest =
        "[package]\nname = \"x\"\nversion = \"1.0.0\"\n\n[dependencies]\nhelper = { path = \"helper\" }\n";
    let out = set_language_version(manifest);
    let pkg_end = out.find("[dependencies]").unwrap();
    let version_at = out.find("language-version").unwrap();
    assert!(version_at < pkg_end, "version landed outside [package]:\n{out}");
    assert!(out.starts_with("[package]\nlanguage-version = \"v0.2\"\n"));
}
