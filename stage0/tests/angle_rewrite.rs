//! Gate 5 #243 G5-d, dry run: `andlang fmt --to-angle FILE` prints the
//! converted program to stdout and never edits the file. It is only for
//! a standalone v0.1 file that lexes, parses and checks clean. Each
//! conversion is compared by dumping `ir` for the original (default
//! v0.1) and the converted text (with `--language-version=v0.2`) from
//! the same path, so the program name in the dump matches and only the
//! notation changes. The scratch programs are written already in
//! canonical form, so the converted text keeps the original layout and
//! the two dumps must be byte-for-byte identical, spans included: no
//! span stripping, which would hide a re-read comparison. A v0.1
//! comparison such as `f(a < b, c > (d))` that v0.2 would re-read as a
//! generic call is refused, with no stdout. Refusals keep the file's
//! bytes and make no stdout.
//!
//! These tests exercise the preview tool's contract only. They build
//! the self-hosted compiler once with `fixtures::build_stage1` and run
//! it against scratch files under `CARGO_TARGET_TMPDIR`.

mod fixtures;

use std::path::{Path, PathBuf};
use std::process::{Command, Output};
use std::sync::OnceLock;

fn compiler() -> &'static Path {
    static EXE: OnceLock<PathBuf> = OnceLock::new();
    EXE.get_or_init(|| fixtures::build_stage1("andlang-angle-rewrite-stage1"))
}

/// A fresh scratch file: `dir/name`, recreated each call.
fn scratch(dir: &Path, name: &str, text: &str) -> PathBuf {
    std::fs::create_dir_all(dir).unwrap();
    let path = dir.join(name);
    std::fs::write(&path, text).unwrap();
    path
}

fn run(args: &[&str]) -> Output {
    Command::new(compiler()).current_dir(fixtures::root()).args(args).output().unwrap()
}

fn fmt_to_angle(path: &Path) -> Output {
    run(&["fmt", "--to-angle", path.to_str().unwrap()])
}

/// `ir` for `path`, which must succeed and have empty stderr.
fn ir(path: &Path, version: Option<&str>) -> String {
    let mut args: Vec<String> = vec!["ir".to_string(), "--error-format=short".to_string()];
    if let Some(v) = version {
        args.push(format!("--language-version={v}"));
    }
    args.push(path.to_str().unwrap().to_string());
    let out = Command::new(compiler()).current_dir(fixtures::root()).args(&args).output().unwrap();
    assert!(
        out.status.success(),
        "ir failed for {}:\n{}",
        path.display(),
        String::from_utf8_lossy(&out.stderr)
    );
    assert!(
        out.stderr.is_empty(),
        "ir wrote stderr for {}: {}",
        path.display(),
        String::from_utf8_lossy(&out.stderr)
    );
    String::from_utf8_lossy(&out.stdout).into_owned()
}

/// Reports only the first differing line between two IR dumps, so a
/// failing comparison stays readable instead of printing both dumps.
fn assert_ir_equal(original: &str, converted: &str, converted_text: &str) {
    if original == converted {
        return;
    }
    let mut original_lines = original.lines();
    let mut converted_lines = converted.lines();
    let mut line_no = 0;
    loop {
        line_no += 1;
        match (original_lines.next(), converted_lines.next()) {
            (Some(a), Some(b)) => {
                if a != b {
                    panic!(
                        "ir differs after conversion at line {line_no}:\n  original:  {a}\n  converted: {b}\nconverted text:\n{converted_text}"
                    );
                }
            }
            (Some(a), None) => {
                panic!("ir differs after conversion: converted dump ends at line {line_no}, original has:\n  {a}\nconverted text:\n{converted_text}");
            }
            (None, Some(b)) => {
                panic!("ir differs after conversion: original dump ends at line {line_no}, converted has:\n  {b}\nconverted text:\n{converted_text}");
            }
            (None, None) => break,
        }
    }
    // One dump is a prefix of the other but not byte-identical (a
    // trailing newline): name the first differing byte.
    panic!(
        "ir differs after conversion: byte {} differs\nconverted text:\n{converted_text}",
        original
            .bytes()
            .zip(converted.bytes())
            .position(|(a, b)| a != b)
            .unwrap_or(original.len().min(converted.len()))
    );
}

/// Converts `text` in place of `program.and`, asserting the file is
/// untouched and that the converted text dumps to the same `ir` as the
/// original. The scratch `text` must already be in canonical form, so
/// formatting the converted text preserves its layout and the dumps
/// are byte-for-byte identical. Returns the converted text.
fn convert_and_compare(dir: &Path, text: &str) -> String {
    let path = scratch(dir, "program.and", text);
    let before = std::fs::read(&path).unwrap();
    let out = fmt_to_angle(&path);
    assert!(out.status.success(), "fmt --to-angle failed:\n{}", String::from_utf8_lossy(&out.stderr));
    assert_eq!(std::fs::read(&path).unwrap(), before, "fmt --to-angle edited the input");
    let converted = String::from_utf8_lossy(&out.stdout).into_owned();
    assert!(!converted.is_empty(), "fmt --to-angle printed nothing");
    // The converted text replaces the original at the same path, so the
    // program name in the dumps matches and only the notation differs.
    let original_ir = ir(&path, None);
    std::fs::write(&path, &converted).unwrap();
    let converted_ir = ir(&path, Some("v0.2"));
    assert_ir_equal(&original_ir, &converted_ir, &converted);
    converted
}

/// `fmt --to-angle` on `text` must fail with no stdout and leave the
/// file's bytes alone.
fn assert_refused(dir: &Path, name: &str, text: &str) {
    let path = scratch(dir, name, text);
    let before = std::fs::read(&path).unwrap();
    let out = fmt_to_angle(&path);
    assert!(
        !out.status.success(),
        "fmt --to-angle accepted {name}:\n{}",
        String::from_utf8_lossy(&out.stdout)
    );
    assert!(out.stdout.is_empty(), "refusal printed stdout:\n{}", String::from_utf8_lossy(&out.stdout));
    assert!(!out.stderr.is_empty(), "refusal gave no diagnostic for {name}");
    assert_eq!(std::fs::read(&path).unwrap(), before, "refusal edited {name}");
}

#[test]
fn ambiguous_index_and_generic_convert_together() {
    let dir = Path::new(env!("CARGO_TARGET_TMPDIR")).join("angle-rewrite");
    // `xs[i]` is an index and `first[i64]` a generic call; `xs[..]` and
    // `xs[1..3]` are ranges, `grid2[1][0]` nested indexes. Only the
    // generic sites change, and the comment's `List[i32]` stays as
    // written.
    let converted = convert_and_compare(
        &dir,
        "fn first[T: Clone](xs: [T]) -> T { xs[0].clone() }\n\
         fn id[T](take v: T) -> T { v }\n\
         fn pair[K, V](take k: K, take v: V) -> (K, V) { (k, v) }\n\
         fn main() {\n\
         \x20   // List[i32] in a comment, and xs[0], stay as written\n\
         \x20   const xs = [10, 20, 30]\n\
         \x20   const i = 1\n\
         \x20   const picked = xs[i]\n\
         \x20   const head = first[i64](xs[..])\n\
         \x20   const part = xs[1..3]\n\
         \x20   const grid2 = [[1, 2], [3, 4]]\n\
         \x20   const nested_index = grid2[1][0]\n\
         \x20   var grid: List[List[i32]] = List.new()\n\
         \x20   var by_key: Map[i64, List[i32]] = Map.new()\n\
         \x20   const lookup = Map[List[i32], str].new()\n\
         \x20   var pairs = List[[i32; 2]].new()\n\
         \x20   const p = pair[i64, str](1, \"x < y [z]\")\n\
         \x20   const o = id[i32?](None)\n\
         \x20   const label = \"brackets [i32] and <angle> stay\"\n\
         \x20   println(\"{head} {picked} {nested_index}\")\n\
         }\n",
    );
    // Single and multi-parameter generics, nested types, and a
    // `[i32; 2]` length type inside `List`, all become `<>`.
    for want in [
        "fn first<T: Clone>",
        "fn id<T>",
        "fn pair<K, V>",
        "first<i64>(xs[..])",
        "List<List<i32>>",
        "Map<i64, List<i32>>",
        "Map<List<i32>, str>",
        "List<[i32; 2]>",
        "pair<i64, str>",
        "id<i32?>",
    ] {
        assert!(converted.contains(want), "converted text lacks `{want}`:\n{converted}");
    }
    // Indexing, array literals and the `[T]` slice type keep `[ ]`.
    for want in ["xs[i]", "xs[1..3]", "grid2[1][0]", "xs: [T]", "const xs = [10, 20, 30]"] {
        assert!(converted.contains(want), "converted text lost `{want}`:\n{converted}");
    }
    // Comments and string literals are not rewritten.
    assert!(
        converted.contains("// List[i32] in a comment, and xs[0], stay as written"),
        "comment rewritten:\n{converted}"
    );
    assert!(converted.contains("\"x < y [z]\""), "string rewritten:\n{converted}");
    assert!(converted.contains("\"brackets [i32] and <angle> stay\""), "string rewritten:\n{converted}");
    assert!(!converted.contains("[i64](xs[..])"), "generic call not converted:\n{converted}");
}

#[test]
fn v01_comparison_trap_is_refused_not_rewritten() {
    let dir = Path::new(env!("CARGO_TARGET_TMPDIR")).join("angle-rewrite-trap");
    // `f(a < b, c > (d))` is two comparison arguments in v0.1. Under
    // v0.2 the same bytes re-read as one generic call `a<b, c>(d)`, so
    // the preview must refuse before printing anything, not emit the
    // reinterpreted call.
    let trap = "fn f(a: bool, b: bool) -> bool { a && b }\n\
                fn main() {\n\
                \x20   const a = 1\n\
                \x20   const b = 2\n\
                \x20   const c = 3\n\
                \x20   const d = 4\n\
                \x20   const trap = f(a < b, c > (d))\n\
                \x20   println(\"{trap}\")\n\
                }\n";
    let path = scratch(&dir, "trap.and", trap);
    let before = std::fs::read(&path).unwrap();
    let out = fmt_to_angle(&path);
    assert_eq!(
        out.status.code(),
        Some(1),
        "fmt --to-angle accepted the comparison trap:\n{}",
        String::from_utf8_lossy(&out.stdout)
    );
    assert!(out.stdout.is_empty(), "trap refusal printed stdout:\n{}", String::from_utf8_lossy(&out.stdout));
    let stderr = String::from_utf8_lossy(&out.stderr);
    assert!(!stderr.is_empty(), "trap refusal gave no diagnostic");
    assert!(stderr.contains("parenthesize"), "trap refusal gave no actionable reason:\n{stderr}");
    assert_eq!(std::fs::read(&path).unwrap(), before, "trap refusal edited the input");
    // The parenthesized form converts cleanly: each comparison is
    // parenthesized, so v0.2 keeps them as comparisons.
    let converted = convert_and_compare(
        &dir,
        "fn f(a: bool, b: bool) -> bool { a && b }\n\
         fn main() {\n\
         \x20   const a = 1\n\
         \x20   const b = 2\n\
         \x20   const c = 3\n\
         \x20   const d = 4\n\
         \x20   const ok = f((a < b), (c > (d)))\n\
         \x20   println(\"{ok}\")\n\
         }\n",
    );
    assert!(converted.contains("f((a < b), (c > (d)))"), "parenthesized comparisons changed:\n{converted}");
    // A comparison whose `>` is not followed by `(` stays a
    // comparison under v0.2 and converts.
    let converted = convert_and_compare(
        &dir,
        "fn f(a: bool, b: bool) -> bool { a && b }\n\
         fn main() {\n\
         \x20   const a = 1\n\
         \x20   const b = 2\n\
         \x20   const c = 3\n\
         \x20   const d = 4\n\
         \x20   const pair = f(a < b, c > d)\n\
         \x20   println(\"{pair}\")\n\
         }\n",
    );
    assert!(converted.contains("f(a < b, c > d)"), "plain comparisons changed:\n{converted}");
}

#[test]
fn cast_before_comparison_is_refused_until_cast_is_parenthesized() {
    let dir = Path::new(env!("CARGO_TARGET_TMPDIR")).join("angle-rewrite-cast-comparison");
    // `id.index as usize < 3` is a cast then a comparison in v0.1.
    // Under v0.2 the `<` after a cast type re-reads as generic
    // arguments, so the preview must refuse with no stdout. Wrapping
    // only the whole comparison does not help: the cast still sits
    // directly before `<`. Parenthesizing the cast operand does.
    let unparenthesized = r#"struct Id { index: u32 }
fn f(id: Id) -> bool { id.index as usize < 3 }
fn main() { println("{f(Id { index: 1 })}") }
"#;
    let path = scratch(&dir, "cast.and", unparenthesized);
    let before = std::fs::read(&path).unwrap();
    let out = fmt_to_angle(&path);
    assert_eq!(
        out.status.code(),
        Some(1),
        "fmt --to-angle accepted an unparenthesized cast before `<`:\n{}",
        String::from_utf8_lossy(&out.stdout)
    );
    assert!(out.stdout.is_empty(), "cast refusal printed stdout:\n{}", String::from_utf8_lossy(&out.stdout));
    let stderr = String::from_utf8_lossy(&out.stderr);
    assert!(stderr.contains("cast"), "cast refusal gave no cast-specific reason:\n{stderr}");
    assert!(stderr.contains("parenthesize"), "cast refusal gave no actionable reason:\n{stderr}");
    assert_eq!(std::fs::read(&path).unwrap(), before, "cast refusal edited the input");
    assert_refused(
        &dir,
        "cast-outer-only.and",
        r#"struct Id { index: u32 }
fn f(id: Id) -> bool { (id.index as usize < 3) }
fn main() { println("{f(Id { index: 1 })}") }
"#,
    );
    // The parenthesized cast converts cleanly and dumps to the same
    // `ir` as the original (convert_and_compare checks both).
    let converted = convert_and_compare(
        &dir,
        r#"struct Id { index: u32 }
fn f(id: Id) -> bool { (id.index as usize) < 3 }
fn main() { println("{f(Id { index: 1 })}") }
"#,
    );
    assert!(converted.contains("(id.index as usize) < 3"), "parenthesized cast changed:\n{converted}");
}

#[test]
fn single_and_multi_parameter_generics_convert() {
    let dir = Path::new(env!("CARGO_TARGET_TMPDIR")).join("angle-rewrite-single-multi");
    let converted = convert_and_compare(
        &dir,
        "fn first[T: Clone](xs: [T]) -> T { xs[0].clone() }\n\
         fn main() {\n\
         \x20   var grid: List[List[i32]] = List.new()\n\
         \x20   var by_key: Map[i64, List[i32]] = Map.new()\n\
         \x20   const lookup = Map[List[i32], str].new()\n\
         \x20   println(\"{grid.len()} {by_key.len()}\")\n\
         }\n",
    );
    assert!(converted.contains("fn first<T: Clone>"), "declaration not converted:\n{converted}");
    assert!(converted.contains("List<List<i32>>"), "nested type not converted:\n{converted}");
    assert!(converted.contains("Map<i64, List<i32>>"), "multi-parameter type not converted:\n{converted}");
    assert!(converted.contains("Map<List<i32>, str>"), "nested instantiation not converted:\n{converted}");
}

#[test]
fn syntax_and_type_errors_are_refused() {
    let dir = Path::new(env!("CARGO_TARGET_TMPDIR")).join("angle-rewrite-refusals");
    assert_refused(&dir, "syntax.and", "fn main() {\n    const xs = [1, 2\n}\n");
    assert_refused(&dir, "type.and", "fn main() {\n    const x: i32 = true\n}\n");
    assert_refused(
        &dir,
        "unknown-type.and",
        "fn main() {\n    var xs: List[Nope] = List.new()\n    println(\"{xs.len()}\")\n}\n",
    );
}

#[test]
fn incompatible_flags_are_refused() {
    let dir = Path::new(env!("CARGO_TARGET_TMPDIR")).join("angle-rewrite-flags");
    let path = scratch(
        &dir,
        "program.and",
        "fn id[T](take v: T) -> T { v }\nfn main() {\n    const n = id[i32](1)\n    println(\"{n}\")\n}\n",
    );
    let before = std::fs::read(&path).unwrap();
    // `--to-angle` takes a v0.1 file; asking for the v0.2 notation,
    // spelling the v0.1 selector it implies, or for a check on top of
    // a dry run is a usage error.
    for args in [
        ["fmt", "--to-angle", "--language-version=v0.2", path.to_str().unwrap()],
        ["fmt", "--to-angle", "--check", path.to_str().unwrap()],
        ["fmt", "--to-angle", "--language-version=v0.1", path.to_str().unwrap()],
    ] {
        let out = run(&args);
        assert_eq!(
            out.status.code(),
            Some(2),
            "expected usage error for {args:?}, got:\n{}",
            String::from_utf8_lossy(&out.stdout)
        );
        assert!(out.stdout.is_empty(), "usage error printed stdout for {args:?}");
        assert!(!out.stderr.is_empty(), "usage error gave no message for {args:?}");
    }
    assert_eq!(std::fs::read(&path).unwrap(), before, "a refused flag edited the input");
}

#[test]
fn test_only_generic_calls_convert() {
    let dir = Path::new(env!("CARGO_TARGET_TMPDIR")).join("angle-rewrite-test-only");
    // A generic call inside a `@test` function or a `cfg(test)` item
    // is checked only in test mode. The preview checks both modes and
    // converts the call, instead of printing the file with the
    // declaration converted and the call still in `[]` notation.
    let converted = convert_and_compare(
        &dir,
        "fn id[T](take x: T) -> T { x }\n\
         \n\
         @test\n\
         fn probe() { const x = id[i32](1) }\n\
         \n\
         fn main() {}\n",
    );
    assert!(converted.contains("fn id<T>(take x: T) -> T { x }"), "declaration not converted:\n{converted}");
    assert!(converted.contains("id<i32>(1)"), "test-only generic call not converted:\n{converted}");
    assert!(!converted.contains("id[i32]"), "test-only generic call left in [] notation:\n{converted}");
    let converted = convert_and_compare(
        &dir,
        "fn id[T](take x: T) -> T { x }\n\
         \n\
         @cfg(test)\n\
         fn probe() { const x = id[i32](1) }\n\
         \n\
         fn main() {}\n",
    );
    assert!(converted.contains("id<i32>(1)"), "cfg(test) generic call not converted:\n{converted}");
    assert!(!converted.contains("id[i32]"), "cfg(test) generic call left in [] notation:\n{converted}");
}

#[test]
fn test_only_errors_are_refused() {
    let dir = Path::new(env!("CARGO_TARGET_TMPDIR")).join("angle-rewrite-test-errors");
    // A type error inside a `@test` function checks in normal mode
    // but not in test mode. The preview refuses with no stdout rather
    // than converting a file that does not check in both modes.
    assert_refused(
        &dir,
        "bad-test.and",
        "fn id[T](take x: T) -> T { x }\n@test\nfn probe() { const x: i32 = true }\nfn main() {}\n",
    );
}

#[test]
fn generic_calls_in_interpolations_convert() {
    let dir = Path::new(env!("CARGO_TARGET_TMPDIR")).join("angle-rewrite-interp");
    // A generic call inside a string interpolation is checked and
    // marked, but its bracket is not a top-level token. The rewrite
    // resolves it in the interpolation's own source, so the call
    // converts and the literal text around it stays as written.
    let converted = convert_and_compare(
        &dir,
        "fn id[T](take x: T) -> T { x }\n\
         fn main() {\n\
         \x20   println(\"{id[i32](1)} brackets [i32] and <angle> stay\")\n\
         }\n",
    );
    assert!(converted.contains("{id<i32>(1)}"), "interpolated generic call not converted:\n{converted}");
    assert!(converted.contains("brackets [i32] and <angle> stay"), "string text rewritten:\n{converted}");
    assert!(!converted.contains("id[i32]"), "interpolated generic call left in [] notation:\n{converted}");
    // Two interpolations in one literal convert independently.
    let converted = convert_and_compare(
        &dir,
        "fn id[T](take x: T) -> T { x }\n\
         fn main() {\n\
         \x20   println(\"{id[i32](1)} {id[i32](2)}\")\n\
         }\n",
    );
    assert!(converted.contains("{id<i32>(1)} {id<i32>(2)}"), "interpolations not converted:\n{converted}");
}
