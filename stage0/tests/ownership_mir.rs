//! The ownership MIR pilot (`andlang oc`, docs/design/ownership-migration.md,
//! "One ownership MIR"), in shadow: production admission is unchanged. Each
//! pair is decided by the proved validator on the graph the MIR emits, and
//! a rejection must be at the disputed operation.

mod fixtures;

use std::path::{Path, PathBuf};
use std::process::{Command, Output};
use std::sync::OnceLock;

fn compiler() -> &'static Path {
    static EXE: OnceLock<PathBuf> = OnceLock::new();
    EXE.get_or_init(|| fixtures::build_stage1("andlang-oc-stage1"))
}

fn oc(name: &str, source: &str) -> Output {
    let file = Path::new(env!("CARGO_TARGET_TMPDIR")).join(format!("oc_{name}.and"));
    std::fs::write(&file, source).unwrap();
    Command::new(compiler())
        .args(["oc", "--error-format=short"])
        .arg(&file)
        .current_dir(fixtures::root())
        .output()
        .unwrap()
}

/// The node the validator rejected, from the printed graph and the PC the
/// compiler reports.
fn rejected_node(out: &Output) -> String {
    let err = String::from_utf8_lossy(&out.stderr);
    let pc: usize = err
        .split("rejected at PC ")
        .nth(1)
        .and_then(|rest| rest.split(' ').next())
        .and_then(|n| n.parse().ok())
        .unwrap_or_else(|| panic!("no rejection: {err}"));
    let graph = String::from_utf8_lossy(&out.stdout);
    let code = graph.split("List.nth_error [").nth(1).unwrap();
    code.lines().nth(pc + 1).unwrap_or_default().to_string()
}

fn verdict(out: &Output) -> &'static str {
    let graph = String::from_utf8_lossy(&out.stdout);
    if graph.contains("main_rows result after = true.") {
        "true"
    } else if graph.contains("main_rows result after = false.") {
        "false"
    } else {
        panic!("no verdict: {}", String::from_utf8_lossy(&out.stderr))
    }
}

const NAMED: &str = "struct Named { name: String, id: i64 }\n\n\
fn rename(mut a: Named) -> usize {\n    a.name = \"longer\".to_string()\n    1\n}\n\n";

/// The nested call lending local 0 `mut`, where each conflict is.
const NESTED_MUT: &str = "[(Core2.Lend (Syntax.Owner (0, [])))])";

/// The argument pair, with an unrelated trailing owned argument: the
/// earlier shared loan of `a` is held across the nested `mut`, and the
/// later move cannot end it. Each conflict is the call of `rename`.
#[test]
fn argument_pairs() {
    let callee = "fn name_len(x: Named, n: usize, take extra: Named) -> usize { x.name.len() + n }\n\n";
    let start = "fn main() {\n    var a = Named { name: \"abc\".to_string(), id: 1 }\n    var b = Named { name: \"b\".to_string(), id: 2 }\n";
    let bad = format!("{NAMED}{callee}{start}    println(\"{{name_len(a, rename(mut a), take b)}}\")\n}}\n");
    let good = format!("{NAMED}{callee}{start}    const n = rename(mut a)\n    println(\"{{name_len(a, n, take b)}}\")\n}}\n");
    let out = oc("trail_bad", &bad);
    assert_eq!(verdict(&out), "false");
    assert!(rejected_node(&out).contains(NESTED_MUT), "{}", rejected_node(&out));
    assert_eq!(verdict(&oc("trail_good", &good)), "true");
    for (kind, want) in [("bad", "false"), ("good", "true")] {
        let path = fixtures::root().join(format!("formal/cases/ownership/argument.{kind}.and"));
        let out = oc(&format!("argument_{kind}"), &std::fs::read_to_string(path).unwrap());
        assert_eq!(verdict(&out), want, "argument.{kind}");
    }
}

/// [own.param]: a copy-type argument is a value taken when evaluated, so a
/// later `mut` of the same place is legal for an integer and a `copy
/// struct`, by borrow or `take`. For an ordinary struct the place is lent
/// at the call, and the same shape is a conflict at the nested call.
#[test]
fn copies_are_values() {
    let g = "fn g(mut a: P) -> i64 {\n    a.x = 9\n    1\n}\n\n";
    for (name, decl, param, want) in [
        ("copy_borrow", "copy struct", "b: P", "true"),
        ("copy_take", "copy struct", "take b: P", "true"),
        ("owned_borrow", "struct", "b: P", "false"),
    ] {
        let source = format!(
            "{decl} P {{ x: i64, y: i64 }}\n\n{g}fn f({param}, n: i64) -> i64 {{ b.x + n }}\n\n\
fn main() {{\n    var p = P {{ x: 1, y: 2 }}\n    println(\"{{f(p, g(mut p))}}\")\n}}\n"
        );
        let out = oc(name, &source);
        assert_eq!(verdict(&out), want, "{name}: {}", String::from_utf8_lossy(&out.stderr));
        if want == "false" {
            assert!(rejected_node(&out).contains(NESTED_MUT), "{name}: {}", rejected_node(&out));
        }
    }
    let int = "fn g(mut a: i64) -> i64 {\n    a = 9\n    1\n}\n\nfn f(b: i64, n: i64) -> i64 { b + n }\n\n\
fn main() {\n    var x = 1\n    println(\"{f(x, g(mut x))}\")\n}\n";
    assert_eq!(verdict(&oc("int_borrow", int)), "true");
}

fn check(name: &str) -> Output {
    let file = Path::new(env!("CARGO_TARGET_TMPDIR")).join(format!("oc_{name}.and"));
    Command::new(compiler())
        .args(["check", "--error-format=short"])
        .arg(&file)
        .current_dir(fixtures::root())
        .output()
        .unwrap()
}

/// Programs the source rejects, found in review. Each is rejected by the
/// validator (`false`) or refused (status 3), as listed, and never
/// accepted; `check` rejects each source.
#[test]
fn review_counterexamples_never_validate() {
    let s = "struct S { a: String, b: String }\n\n";
    let arr = "fn f(a: [i64; 2], n: i64) {}\n\nfn g(mut a: [i64; 2]) -> i64 { 1 }\n\n";
    for (name, source, want) in [
        // The second field reads `x.a` after the first moved it: the old
        // value stays until every field is evaluated.
        ("double_move", format!("{s}fn main() {{\n    var x = S {{ a: \"one\".to_string(), b: \"two\".to_string() }}\n    x = S {{ a: take x.a, b: take x.a }}\n}}\n"), "false"),
        // A unit part of a moved value is not readable.
        ("unit_part", "struct U { a: (), b: String }\n\nfn f(a: ()) {}\n\nfn main() {\n    const x = U { a: (), b: \"hi\".to_string() }\n    const y = take x\n    f(x.a)\n}\n".to_string(), "3"),
        ("unit_uninit", "fn f(a: ()) {}\n\nfn main() {\n    var x: ()\n    f(x)\n}\n".to_string(), "3"),
        // A field of a wholly moved local cannot be assigned.
        ("moved_parent", "struct T { a: String, b: i64 }\n\nfn main() {\n    var x = T { a: \"one\".to_string(), b: 1 }\n    const old = take x\n    x.b = 2\n    println(\"{x.b}\")\n}\n".to_string(), "3"),
        // E0507: a named move needs `take`.
        ("unmarked_take", "fn eat(take a: String) {}\n\nfn main() {\n    const x = \"x\".to_string()\n    eat(x)\n}\n".to_string(), "3"),
        // A generic definition is checked as written, not only per instance.
        ("generic_twice", "fn bad[T](take p: T) {\n    const y = p\n    const z = p\n}\n\nfn main() {\n    bad(1)\n}\n".to_string(), "3"),
        // A borrowed array stays lent for the call.
        ("array_nested", format!("{arr}fn h(mut a: [i64; 2]) {{\n    f(a, g(mut a))\n}}\n\nfn main() {{}}\n"), "false"),
    ] {
        let out = oc(name, &source);
        let err = String::from_utf8_lossy(&out.stderr).to_string();
        if want == "3" {
            assert_eq!(out.status.code(), Some(3), "{name}: {err}");
            assert!(err.contains("not yet ported: oc: "), "{name}: {err}");
        } else {
            assert_eq!(verdict(&out), "false", "{name}: {err}");
        }
        assert!(!check(name).status.success(), "{name}: check accepts it");
    }
    // Foreign functions get no stand-in; the source is legal, the pilot refuses.
    let out = oc("foreign", "extern \"C\" {\n    @safe fn outside(x: i32) -> i32\n}\n\nfn main() {\n    println(\"{outside(0)}\")\n}\n");
    assert_eq!(out.status.code(), Some(3), "{}", String::from_utf8_lossy(&out.stderr));
}

/// Lending a place and moving it in the same call leaves the callee a
/// view of a value it may already have destroyed; `check` accepts it
/// today (#217), and a callee that replaces the moved value prints freed
/// memory through the view. The MIR keeps the
/// loan and the move at the call, and the validator rejects it.
#[test]
fn lend_and_move_in_one_call() {
    let source = "fn two(a: String, take b: String) -> usize {\n    const n = b.len()\n    a.len() + n\n}\n\nfn main() {\n    const s = \"abc\".to_string()\n    println(\"{two(s, take s)}\")\n}\n";
    let out = oc("lend_move", source);
    assert_eq!(verdict(&out), "false", "{}", String::from_utf8_lossy(&out.stderr));
}

/// The legal neighbours of those counterexamples validate.
#[test]
fn review_neighbours_validate() {
    let arr = "fn f(a: [i64; 2], n: i64) {}\n\nfn g(mut a: [i64; 2]) -> i64 { 1 }\n\n";
    for (name, source) in [
        ("swap_fields", "struct S { a: String, b: String }\n\nfn main() {\n    var x = S { a: \"one\".to_string(), b: \"two\".to_string() }\n    x = S { a: take x.b, b: take x.a }\n    println(\"{x.a.len()}\")\n}\n".to_string()),
        ("array_seq", format!("{arr}fn h(mut a: [i64; 2]) {{\n    const n = g(mut a)\n    f(a, n)\n}}\n\nfn main() {{}}\n")),
        ("string_eq", "fn main() {\n    const x = \"a\".to_string()\n    const y = \"b\".to_string()\n    const z = x == y\n    println(\"{x.len()}\")\n}\n".to_string()),
    ] {
        let out = oc(name, &source);
        assert_eq!(verdict(&out), "true", "{name}: {}", String::from_utf8_lossy(&out.stderr));
    }
}

/// Two loans held over one call end in order, and a borrowed parameter
/// read after they end is named through its own grant again: each ended
/// loan's region is left, so the names shift back.
#[test]
fn holds_end_and_names_return() {
    let two = "fn f(a: String, b: String, n: i64) {}\n\nfn main() {\n    const a = \"A\".to_string()\n    const b = \"B\".to_string()\n    f(a, b, 0 + 1)\n}\n";
    assert_eq!(verdict(&oc("two_holds", two)), "true");
    let after = "fn f(mut a: i64, b: i64) { a = b }\n\nfn h(mut a: i64, b: i64) -> i64 {\n    f(mut a, b)\n    b\n}\n\nfn main() {\n    var x = 1\n    println(\"{h(mut x, 2)}\")\n}\n";
    let out = oc("after_release", after);
    assert_eq!(verdict(&out), "true");
    let graph = String::from_utf8_lossy(&out.stdout);
    assert!(
        graph.contains("(CallGraph.Eval (Core2.Atom (Syntax.CopyInt (Syntax.Via 1 []))) CallGraph.Give)"),
        "{graph}"
    );
}

/// A form the pilot does not build yet is refused with status 3.
#[test]
fn unbuilt_forms_are_refused() {
    let out = oc("loop", "fn main() {\n    var i = 0\n    while i < 3 {\n        i = i + 1\n    }\n}\n");
    assert_eq!(out.status.code(), Some(3), "{}", String::from_utf8_lossy(&out.stderr));
    assert!(String::from_utf8_lossy(&out.stderr).contains("not yet ported: oc: "));
}
