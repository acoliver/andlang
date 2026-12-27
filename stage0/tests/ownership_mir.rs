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

/// Static text has a grant in its argument position, even when first
/// needed inside a branch. Other loans and moves are still checked.
#[test]
fn static_text_arguments() {
    for (name, source, accepted) in [
        ("lit_after_move", "fn eat(take x: String) {}\nfn f(x: str, s: String, y: str) {}\nfn main() { const s = \"n\".to_string(); eat(take s); f(\"first\", s, \"last\") }\n", false),
        ("lit_drop", "fn show(a: str) { println(a) }\nfn main() { defer { show(\"end\") }; show(\"begin\") }\n", true),
        ("lit_first", "fn f(x: str, take s: String, tag: str, n: i64) {}\nfn main() { const s = \"n\".to_string(); f(\"a\", take s, \"b\", s.len() as! i64) }\n", false),
        ("lit_id", "fn id(a: str) -> str { a }\nfn main() { const x = id(\"hello\"); println(x) }\n", true),
        ("lit_loop", "fn id(a: str) -> str { a }\nfn main() { for i in 0..2 { const v = id(\"text\"); println(v) }; const v = id(\"more\"); println(v) }\n", true),
        ("lit_paths", "fn count(a: str, b: str) -> usize { a.len() + b.len() }\nfn f(flag: bool) -> usize {\n    var n: usize = 0\n    if flag { n = count(\"a\", \"b\") }\n    for i in 0..3 { n = n + count(\"c\", \"c\") }\n    const x = \"end\"\n    const y = x\n    n + count(y, \"!\")\n}\nfn main() {}\n", true),
        ("lit_select", "fn pick(a: str, b: str) -> str { b }\nfn main() { var x = \"owner\".to_string(); const t = pick(\"a\", x.as_str()); x.clear(); println(t) }\n", false),
        ("lit_select_good", "fn pick(a: str, b: str) -> str { b }\nfn main() { var x = \"owner\".to_string(); const t = pick(\"a\", x.as_str()); println(t); x.clear() }\n", true),
        ("lit_var", "fn show(a: str) { println(a) }\nfn main() { var x = \"hi\"; show(\"begin\"); println(x); x = \"x\"; show(\"end\"); println(x) }\n", true),
        ("lit_zero", "fn f(a: str) -> usize { a.len() }\nfn main() { const x = if true { \"hello\" } else { \"\" }; const n = f(x); println(\"{n}\") }\n", true),
    ] {
        let out = oc(name, source);
        assert_eq!(verdict(&out), if accepted { "true" } else { "false" }, "{name}");
        assert_eq!(check(name).status.success(), accepted, "{name}");
    }
    // A literal alongside a temporary does not extend the temporary.
    let out = oc("lit_temp", "fn pick(a: str, b: String) -> str { b.as_str() }\nfn main() { const t = pick(\"a\", \"b\".to_string()); println(t) }\n");
    assert_eq!(out.status.code(), Some(3));
    assert!(String::from_utf8_lossy(&out.stderr).contains("borrows a temporary"));
    assert!(String::from_utf8_lossy(&check("lit_temp").stderr).contains("E0614"));
    // The shared loan across the intervening literal conflicts at bump.
    let out = oc("lit_later", "fn bump(mut x: String) -> i64 { x.clear(); 0 }\nfn f(s: str, x: String, tag: str, n: i64) {}\nfn main() { var x = \"n\".to_string(); f(\"a\", x, \"b\", bump(mut x)) }\n");
    assert_eq!(verdict(&out), "false");
    assert!(rejected_node(&out).contains(NESTED_MUT));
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
        ("unit_part", "struct U { a: (), b: String }\n\nfn f(a: ()) {}\n\nfn main() {\n    const x = U { a: (), b: \"hi\".to_string() }\n    const y = take x\n    f(x.a)\n}\n".to_string(), "false"),
        ("unit_uninit", "fn f(a: ()) {}\n\nfn main() {\n    var x: ()\n    f(x)\n}\n".to_string(), "false"),
        // A field of a wholly moved local cannot be assigned.
        ("moved_parent", "struct T { a: String, b: i64 }\n\nfn main() {\n    var x = T { a: \"one\".to_string(), b: 1 }\n    const old = take x\n    x.b = 2\n    println(\"{x.b}\")\n}\n".to_string(), "false"),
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

/// Control flow (oc_flow): moves and reinitialisations across branches,
/// loops, `break`, `continue`, `return`, `&&` and `||`. Each program is
/// decided, as `check` decides it: a `bad` one is rejected by both, a
/// `good` one accepted by both.
#[test]
fn control_flow_pairs() {
    for (name, source) in [
        ("if_move_bad", "fn eat(take s: String) {}\nfn main() {\n    const s = \"a\".to_string()\n    const c = 1\n    if c > 0 {\n        eat(take s)\n    }\n    eat(take s)\n}\n"),
        ("if_move_good", "fn eat(take s: String) {}\nfn main() {\n    const s = \"a\".to_string()\n    const c = 1\n    if c > 0 {\n        eat(take s)\n    } else {\n        eat(take s)\n    }\n}\n"),
        ("loop_move_bad", "fn eat(take s: String) {}\nfn main() {\n    const s = \"a\".to_string()\n    var i = 0\n    while i < 3 {\n        eat(take s)\n        i = i + 1\n    }\n}\n"),
        ("loop_move_good", "fn eat(take s: String) {}\nfn main() {\n    var i = 0\n    while i < 3 {\n        const s = \"a\".to_string()\n        eat(take s)\n        i = i + 1\n    }\n}\n"),
        ("break_move_bad", "fn eat(take s: String) {}\nfn main() {\n    const s = \"a\".to_string()\n    loop {\n        eat(take s)\n        break\n    }\n    eat(take s)\n}\n"),
        ("break_move_good", "fn eat(take s: String) {}\nfn main() {\n    const s = \"a\".to_string()\n    loop {\n        eat(take s)\n        break\n    }\n}\n"),
        ("cont_skip_bad", "fn eat(take s: String) {}\nfn main() {\n    var s = \"a\".to_string()\n    for i in 0..3 {\n        eat(take s)\n        if i == 1 {\n            continue\n        }\n        s = \"b\".to_string()\n    }\n}\n"),
        ("cont_move_good", "fn eat(take s: String) {}\nfn main() {\n    const s = \"a\".to_string()\n    for i in 0..3 {\n        if i == 1 {\n            continue\n        }\n        eat(take s)\n        break\n    }\n}\n"),
        ("nested_break_bad", "fn eat(take s: String) {}\nfn main() {\n    var s = \"a\".to_string()\n    var i = 0\n    while i < 3 {\n        {\n            eat(take s)\n            if i > 1 {\n                break\n            }\n        }\n        s = \"b\".to_string()\n        i = i + 1\n    }\n    eat(take s)\n}\n"),
        ("nested_break_good", "fn eat(take s: String) {}\nfn main() {\n    var s = \"a\".to_string()\n    var i = 0\n    while i < 3 {\n        {\n            eat(take s)\n            s = \"c\".to_string()\n            if i > 1 {\n                break\n            }\n        }\n        i = i + 1\n    }\n    eat(take s)\n}\n"),
        ("inner_loop_bad", "fn eat(take s: String) {}\nfn main() {\n    const s = \"a\".to_string()\n    for i in 0..2 {\n        for j in 0..2 {\n            eat(take s)\n            break\n        }\n    }\n}\n"),
        ("reinit_good", "fn eat(take s: String) {}\nfn main() {\n    var s = \"a\".to_string()\n    for i in 0..3 {\n        eat(take s)\n        s = \"b\".to_string()\n    }\n    eat(take s)\n}\n"),
        ("logic_bad", "fn eat(take s: String) -> bool { true }\nfn main() {\n    const s = \"a\".to_string()\n    const c = 1\n    if c > 0 && eat(take s) {\n        println(\"{c}\")\n    }\n    eat(take s)\n}\n"),
        ("or_cond_bad", "fn eat(take s: String) -> bool { true }\nfn main() {\n    const s = \"a\".to_string()\n    var i = 0\n    while i < 1 || eat(take s) {\n        i = i + 1\n    }\n}\n"),
        ("ret_loop_good", "fn eat(take s: String) {}\nfn f() -> i64 {\n    var i = 0\n    loop {\n        const s = \"a\".to_string()\n        if i > 2 {\n            eat(take s)\n            return i\n        }\n        i = i + 1\n    }\n}\nfn main() {\n    println(\"{f()}\")\n}\n"),
        ("dead_ret_good", "fn f(c: i64) -> i64 {\n    if c > 0 {\n        return 1\n    } else {\n        return 2\n    }\n}\nfn g() -> i64 {\n    var i = 0\n    loop {\n        if i > 3 {\n            return i\n        }\n        i = i + 1\n    }\n}\nfn main() {\n    println(\"{f(1)}\")\n    println(\"{g()}\")\n}\n"),
        ("ifval_good", "fn main() {\n    const c = 2\n    const n = if c > 1 { c + 1 } else { 0 }\n    var t = 0\n    for i in 0..n {\n        t = t + i\n    }\n    println(\"{t}\")\n}\n"),
    ] {
        let out = oc(name, source);
        let want = if name.ends_with("_bad") { "false" } else { "true" };
        assert_eq!(verdict(&out), want, "{name}: {}", String::from_utf8_lossy(&out.stderr));
        assert_eq!(check(name).status.success(), want == "true", "{name}: check disagrees");
    }
}

/// Views (oc_view, oc_live): a `str` name watches the place it views
/// until its last use, along every path. Each program is decided as
/// `check` decides it.
#[test]
fn view_pairs() {
    for (name, source) in [
        ("write_live_bad", "fn main() {\n    var s = \"a\".to_string()\n    const v = s.as_str()\n    s.push_str(\"x\")\n    println(v)\n}\n"),
        ("write_dead_good", "fn main() {\n    var s = \"a\".to_string()\n    const v = s.as_str()\n    println(v)\n    s.push_str(\"x\")\n    println(s)\n}\n"),
        ("move_live_bad", "fn eat(take s: String) {}\nfn main() {\n    const s = \"a\".to_string()\n    const v = s.as_str()\n    eat(take s)\n    println(v)\n}\n"),
        ("alias_bad", "fn main() {\n    var s = \"a\".to_string()\n    const v = s.as_str()\n    const w = v\n    s.push_str(\"x\")\n    println(w)\n}\n"),
        ("lend_mut_bad", "fn grow(mut s: String, t: str) { s.push_str(t) }\nfn main() {\n    var s = \"a\".to_string()\n    const v = s.as_str()\n    grow(mut s, v)\n}\n"),
        ("lend_ok_good", "fn grow(mut s: String, t: str) { s.push_str(t) }\nfn main() {\n    var s = \"a\".to_string()\n    const t = \"b\".to_string()\n    const v = t.as_str()\n    grow(mut s, v)\n    println(s)\n}\n"),
        ("loop_view_bad", "fn main() {\n    var s = \"a\".to_string()\n    const v = s.as_str()\n    var i = 0\n    while i < 2 {\n        println(v)\n        s.push_str(\"x\")\n        i = i + 1\n    }\n}\n"),
        ("loop_view_good", "fn main() {\n    var s = \"a\".to_string()\n    var i = 0\n    while i < 2 {\n        const v = s.as_str()\n        println(v)\n        s.push_str(\"x\")\n        i = i + 1\n    }\n}\n"),
        ("branch_use_bad", "fn main() {\n    var s = \"a\".to_string()\n    const v = s.as_str()\n    const c = 1\n    if c > 0 {\n        s.push_str(\"x\")\n    }\n    println(v)\n}\n"),
        ("param_view_good", "fn show(t: String) {\n    const v = t.as_str()\n    println(v)\n}\nfn main() {\n    const s = \"a\".to_string()\n    show(s)\n}\n"),
        ("nested_arg_bad", "fn two(a: str, b: usize) {}\nfn bump(mut s: String) -> usize { s.push_str(\"x\"); 1 }\nfn main() {\n    var s = \"a\".to_string()\n    const v = s.as_str()\n    two(v, bump(mut s))\n}\n"),
        ("len_good", "fn main() {\n    var s = \"ab\".to_string()\n    const v = s.as_str()\n    const n = v.len()\n    s.push_str(\"x\")\n    println(\"{n} {s}\")\n}\n"),
        ("ret_view_local_bad", "fn f() -> usize {\n    const s = \"ab\".to_string()\n    const v = s.as_str()\n    const t = take s\n    v.len()\n}\nfn main() { println(\"{f()}\") }\n"),
        ("fmt_view_move_bad", "fn eat(take s: String) -> usize { 1 }\nfn bump(mut s: String) -> usize {\n    s.push_str(\"x\")\n    1\n}\nfn main() {\n    var s = \"a\".to_string()\n    const v = s.as_str()\n    println(\"{v} {eat(take s)}\")\n}\n"),
        ("fmt_inline_move_bad", "fn eat(take s: String) -> usize { 1 }\nfn bump(mut s: String) -> usize {\n    s.push_str(\"x\")\n    1\n}\nfn main() {\n    var s = \"a\".to_string()\n    println(\"{s.as_str()} {eat(take s)}\")\n}\n"),
        ("fmt_view_mut_bad", "fn eat(take s: String) -> usize { 1 }\nfn bump(mut s: String) -> usize {\n    s.push_str(\"x\")\n    1\n}\nfn main() {\n    var s = \"a\".to_string()\n    const v = s.as_str()\n    println(\"{v} {bump(mut s)}\")\n}\n"),
        ("fmt_inline_mut_bad", "fn eat(take s: String) -> usize { 1 }\nfn bump(mut s: String) -> usize {\n    s.push_str(\"x\")\n    1\n}\nfn main() {\n    var s = \"a\".to_string()\n    println(\"{s.as_str()} {bump(mut s)}\")\n}\n"),
        ("fmt_debug_mut_bad", "fn eat(take s: String) -> usize { 1 }\nfn bump(mut s: String) -> usize {\n    s.push_str(\"x\")\n    1\n}\nfn main() {\n    var s = \"a\".to_string()\n    const v = s.as_str()\n    println(\"{v:?} {bump(mut s)}\")\n}\n"),
        ("fmt_read_then_mut_good", "fn eat(take s: String) -> usize { 1 }\nfn bump(mut s: String) -> usize {\n    s.push_str(\"x\")\n    1\n}\nfn main() {\n    var s = \"a\".to_string()\n    println(\"{s} {s.len()}\")\n    const n = bump(mut s)\n    println(\"{s} {n}\")\n}\n"),
        ("view_from_block_good", "fn main() {\n    const s = \"a\".to_string()\n    const v = {\n        const w = s.as_str()\n        w\n    }\n    println(v)\n}\n"),
        ("cond_origin_good", "fn main() {\n    var a = \"a\".to_string()\n    var b = \"b\".to_string()\n    var c = \"c\".to_string()\n    const flag = a.len() > 0\n    const s = if flag { a.as_str() } else { b.as_str() }\n    c.push_str(\"!\")\n    println(\"{s} {c}\")\n    a.push_str(\"x\")\n    b.push_str(\"y\")\n}\n"),
        ("cond_origin_bad", "fn main() {\n    var a = \"a\".to_string()\n    var b = \"b\".to_string()\n    const flag = a.len() > 0\n    const s = if flag { a.as_str() } else { b.as_str() }\n    b.push_str(\"y\")\n    println(\"{s}\")\n}\n"),
    ] {
        let out = oc(name, source);
        let want = if name.ends_with("_bad") { "false" } else { "true" };
        assert_eq!(verdict(&out), want, "{name}: {}", String::from_utf8_lossy(&out.stderr));
        assert_eq!(check(name).status.success(), want == "true", "{name}: check disagrees");
    }
}

/// A `mut self` receiver written before the method name is lent at the
/// call, after the other arguments, when it is a local or parameter with
/// field projections only: the arguments may read, write or lend it `mut`
/// (`p.add(p.grow())`, `p.add(bump(mut p.n))`, `p.put(p.size(),
/// p.grow())`), as the emitted code evaluates them before it uses the
/// receiver (batch 33). A view an argument keeps, or a move out of it
/// (`p.add(take_pad(take p))`, which the source checkers accept, #217),
/// still conflicts at the call. Any other receiver is reserved while the
/// arguments run, and a held argument keeps that reservation innermost by
/// re-reserving it.
#[test]
fn receiver_pairs() {
    for (name, source) in [
        ("recv_reserved_again_good", "struct Item { n: i64, name: String }\nstruct Holder { items: Item, other: Item }\nstruct Pad { n: i64, name: String }\nimpl Pad {\n    fn size(self) -> i64 { self.n }\n    fn mix(mut self, q: Pad, a: i64, s: str, b: i64) { self.n = self.n + q.n + a + b }\n}\nfn main() {\n    var p = Pad { n: 1, name: \"a\".to_string() }\n    const q = Pad { n: 2, name: \"b\".to_string() }\n    const r = Holder { items: Item { n: 3, name: \"c\".to_string() }, other: Item { n: 4, name: \"d\".to_string() } }\n    p.mix(q, p.size(), r.items.name.as_str(), q.size())\n    println(\"{p.n}\")\n}\n"),
        ("recv_param_nested_good", "struct Item { n: i64 }\nstruct Pair { items: Item, other: Item }\nimpl Item {\n    fn size(self) -> i64 { self.n }\n    fn add(mut self, k: i64) { self.n = self.n + k }\n    fn link(mut self, o: Item, k: i64) -> i64 { self.n = self.n + o.n + k; self.n }\n}\nfn use_pair(mut r: Pair) {\n    r.items.add(r.other.link(r.items, r.items.size()))\n}\nfn main() {\n    var r = Pair { items: Item { n: 1 }, other: Item { n: 2 } }\n    use_pair(mut r)\n    println(\"{r.items.n}\")\n}\n"),
        ("recv_param_nested_write_good", "struct Item { n: i64 }\nstruct Pair { items: Item, other: Item }\nimpl Item {\n    fn size(self) -> i64 { self.n }\n    fn add(mut self, k: i64) { self.n = self.n + k }\n    fn link(mut self, o: Item, k: i64) -> i64 { self.n = self.n + o.n + k; self.n }\n}\nfn use_pair(mut r: Pair) {\n    r.items.add(r.items.link(r.other, r.other.size()))\n}\nfn main() {\n    var r = Pair { items: Item { n: 1 }, other: Item { n: 2 } }\n    use_pair(mut r)\n    println(\"{r.items.n}\")\n}\n"),
        ("recv_held_view_bad", "struct Pad { n: i64, name: String }\nimpl Pad {\n    fn size(self) -> i64 { self.n }\n    fn note(mut self, s: str, k: i64) { self.name.push_str(s); self.n = self.n + k }\n}\nfn main() {\n    var p = Pad { n: 1, name: \"a\".to_string() }\n    const v = p.name.as_str()\n    p.note(v, p.size())\n}\n"),
        ("recv_read_good", "struct Pad { n: i64, name: String }\nimpl Pad {\n    fn size(self) -> i64 { self.n }\n    fn add(mut self, k: i64) { self.n = self.n + (k) }\n    fn put(mut self, a: i64, b: i64) { self.n = self.n + (a + b) }\n    fn grow(mut self) -> i64 { self.n = self.n + (1); self.n }\n    fn eat(take self) -> i64 { self.n }\n    fn note(mut self, s: str, k: i64) { self.name.push_str(s); self.n = self.n + (k) }\n    fn link(mut self, o: Pad, k: i64) { self.n = self.n + (o.n + k) }\n}\nfn take_pad(take p: Pad) -> i64 { p.n }\nfn bump(mut x: i64) -> i64 { x = x + 1; x }\n\nfn main() {\n    var p = Pad { n: 1, name: \"a\".to_string() }\n    var q = Pad { n: 2, name: \"b\".to_string() }\n    p.add(p.size())\n    p.put(p.size(), p.size())\n    println(\"{p.n}\")\n}\n"),
        ("recv_other_mut_good", "struct Pad { n: i64, name: String }\nimpl Pad {\n    fn size(self) -> i64 { self.n }\n    fn add(mut self, k: i64) { self.n = self.n + (k) }\n    fn put(mut self, a: i64, b: i64) { self.n = self.n + (a + b) }\n    fn grow(mut self) -> i64 { self.n = self.n + (1); self.n }\n    fn eat(take self) -> i64 { self.n }\n    fn note(mut self, s: str, k: i64) { self.name.push_str(s); self.n = self.n + (k) }\n    fn link(mut self, o: Pad, k: i64) { self.n = self.n + (o.n + k) }\n}\nfn take_pad(take p: Pad) -> i64 { p.n }\nfn bump(mut x: i64) -> i64 { x = x + 1; x }\n\nfn main() {\n    var p = Pad { n: 1, name: \"a\".to_string() }\n    var q = Pad { n: 2, name: \"b\".to_string() }\n    p.add(q.grow())\n    println(\"{q.n}\")\n}\n"),
        ("recv_lend_other_good", "struct Pad { n: i64, name: String }\nimpl Pad {\n    fn size(self) -> i64 { self.n }\n    fn add(mut self, k: i64) { self.n = self.n + (k) }\n    fn put(mut self, a: i64, b: i64) { self.n = self.n + (a + b) }\n    fn grow(mut self) -> i64 { self.n = self.n + (1); self.n }\n    fn eat(take self) -> i64 { self.n }\n    fn note(mut self, s: str, k: i64) { self.name.push_str(s); self.n = self.n + (k) }\n    fn link(mut self, o: Pad, k: i64) { self.n = self.n + (o.n + k) }\n}\nfn take_pad(take p: Pad) -> i64 { p.n }\nfn bump(mut x: i64) -> i64 { x = x + 1; x }\n\nfn main() {\n    var p = Pad { n: 1, name: \"a\".to_string() }\n    var q = Pad { n: 2, name: \"b\".to_string() }\n    p.link(q, p.size())\n}\n"),
        ("recv_nested_good", "struct Pad { n: i64, name: String }\nimpl Pad {\n    fn size(self) -> i64 { self.n }\n    fn add(mut self, k: i64) { self.n = self.n + (k) }\n    fn put(mut self, a: i64, b: i64) { self.n = self.n + (a + b) }\n    fn grow(mut self) -> i64 { self.n = self.n + (1); self.n }\n    fn eat(take self) -> i64 { self.n }\n    fn note(mut self, s: str, k: i64) { self.name.push_str(s); self.n = self.n + (k) }\n    fn link(mut self, o: Pad, k: i64) { self.n = self.n + (o.n + k) }\n}\nfn take_pad(take p: Pad) -> i64 { p.n }\nfn bump(mut x: i64) -> i64 { x = x + 1; x }\n\nfn main() {\n    var p = Pad { n: 1, name: \"a\".to_string() }\n    var q = Pad { n: 2, name: \"b\".to_string() }\n    p.add(q.size() + p.size())\n}\n"),
        ("recv_view_after_good", "struct Pad { n: i64, name: String }\nimpl Pad {\n    fn size(self) -> i64 { self.n }\n    fn add(mut self, k: i64) { self.n = self.n + (k) }\n    fn put(mut self, a: i64, b: i64) { self.n = self.n + (a + b) }\n    fn grow(mut self) -> i64 { self.n = self.n + (1); self.n }\n    fn eat(take self) -> i64 { self.n }\n    fn note(mut self, s: str, k: i64) { self.name.push_str(s); self.n = self.n + (k) }\n    fn link(mut self, o: Pad, k: i64) { self.n = self.n + (o.n + k) }\n}\nfn take_pad(take p: Pad) -> i64 { p.n }\nfn bump(mut x: i64) -> i64 { x = x + 1; x }\n\nfn main() {\n    var p = Pad { n: 1, name: \"a\".to_string() }\n    var q = Pad { n: 2, name: \"b\".to_string() }\n    const v = p.name.as_str()\n    println(v)\n    p.add(p.size())\n}\n"),
        ("recv_view_bad", "struct Pad { n: i64, name: String }\nimpl Pad {\n    fn size(self) -> i64 { self.n }\n    fn add(mut self, k: i64) { self.n = self.n + (k) }\n    fn put(mut self, a: i64, b: i64) { self.n = self.n + (a + b) }\n    fn grow(mut self) -> i64 { self.n = self.n + (1); self.n }\n    fn eat(take self) -> i64 { self.n }\n    fn note(mut self, s: str, k: i64) { self.name.push_str(s); self.n = self.n + (k) }\n    fn link(mut self, o: Pad, k: i64) { self.n = self.n + (o.n + k) }\n}\nfn take_pad(take p: Pad) -> i64 { p.n }\nfn bump(mut x: i64) -> i64 { x = x + 1; x }\n\nfn main() {\n    var p = Pad { n: 1, name: \"a\".to_string() }\n    var q = Pad { n: 2, name: \"b\".to_string() }\n    const v = p.name.as_str()\n    p.add(p.size())\n    println(v)\n}\n"),
        ("recv_write_good", "struct Pad { n: i64, name: String }\nimpl Pad {\n    fn size(self) -> i64 { self.n }\n    fn add(mut self, k: i64) { self.n = self.n + (k) }\n    fn put(mut self, a: i64, b: i64) { self.n = self.n + (a + b) }\n    fn grow(mut self) -> i64 { self.n = self.n + (1); self.n }\n    fn eat(take self) -> i64 { self.n }\n    fn note(mut self, s: str, k: i64) { self.name.push_str(s); self.n = self.n + (k) }\n    fn link(mut self, o: Pad, k: i64) { self.n = self.n + (o.n + k) }\n}\nfn take_pad(take p: Pad) -> i64 { p.n }\nfn bump(mut x: i64) -> i64 { x = x + 1; x }\n\nfn main() {\n    var p = Pad { n: 1, name: \"a\".to_string() }\n    var q = Pad { n: 2, name: \"b\".to_string() }\n    p.add(p.grow())\n}\n"),
        ("recv_move_bad", "struct Pad { n: i64, name: String }\nimpl Pad {\n    fn size(self) -> i64 { self.n }\n    fn add(mut self, k: i64) { self.n = self.n + (k) }\n    fn put(mut self, a: i64, b: i64) { self.n = self.n + (a + b) }\n    fn grow(mut self) -> i64 { self.n = self.n + (1); self.n }\n    fn eat(take self) -> i64 { self.n }\n    fn note(mut self, s: str, k: i64) { self.name.push_str(s); self.n = self.n + (k) }\n    fn link(mut self, o: Pad, k: i64) { self.n = self.n + (o.n + k) }\n}\nfn take_pad(take p: Pad) -> i64 { p.n }\nfn bump(mut x: i64) -> i64 { x = x + 1; x }\n\nfn main() {\n    var p = Pad { n: 1, name: \"a\".to_string() }\n    var q = Pad { n: 2, name: \"b\".to_string() }\n    p.add(take_pad(take p))\n}\n"),
        ("recv_field_write_good", "struct Pad { n: i64, name: String }\nimpl Pad {\n    fn size(self) -> i64 { self.n }\n    fn add(mut self, k: i64) { self.n = self.n + (k) }\n    fn put(mut self, a: i64, b: i64) { self.n = self.n + (a + b) }\n    fn grow(mut self) -> i64 { self.n = self.n + (1); self.n }\n    fn eat(take self) -> i64 { self.n }\n    fn note(mut self, s: str, k: i64) { self.name.push_str(s); self.n = self.n + (k) }\n    fn link(mut self, o: Pad, k: i64) { self.n = self.n + (o.n + k) }\n}\nfn take_pad(take p: Pad) -> i64 { p.n }\nfn bump(mut x: i64) -> i64 { x = x + 1; x }\n\nfn main() {\n    var p = Pad { n: 1, name: \"a\".to_string() }\n    var q = Pad { n: 2, name: \"b\".to_string() }\n    p.add(bump(mut p.n))\n}\n"),
        ("recv_hold_mut_good", "struct Pad { n: i64, name: String }\nimpl Pad {\n    fn size(self) -> i64 { self.n }\n    fn add(mut self, k: i64) { self.n = self.n + (k) }\n    fn put(mut self, a: i64, b: i64) { self.n = self.n + (a + b) }\n    fn grow(mut self) -> i64 { self.n = self.n + (1); self.n }\n    fn eat(take self) -> i64 { self.n }\n    fn note(mut self, s: str, k: i64) { self.name.push_str(s); self.n = self.n + (k) }\n    fn link(mut self, o: Pad, k: i64) { self.n = self.n + (o.n + k) }\n}\nfn take_pad(take p: Pad) -> i64 { p.n }\nfn bump(mut x: i64) -> i64 { x = x + 1; x }\n\nfn main() {\n    var p = Pad { n: 1, name: \"a\".to_string() }\n    var q = Pad { n: 2, name: \"b\".to_string() }\n    p.put(p.size(), p.grow())\n}\n"),
    ] {
        let out = oc(name, source);
        let want = if name.ends_with("_bad") { "false" } else { "true" };
        assert_eq!(verdict(&out), want, "{name}: {}", String::from_utf8_lossy(&out.stderr));
        if want == "true" || name == "recv_view_bad" || name == "recv_held_view_bad" {
            assert_eq!(check(name).status.success(), want == "true", "{name}: check disagrees");
        }
    }
}

/// Patterns (oc_match): each arm tests, then binds. A binding of an
/// owned place borrows the part under a watching name until its last use;
/// a temporary or `match take` scrutinee gives its parts to the bindings;
/// a matched place is read whole. Each program is decided as the
/// self-hosted `check` decides it (stage0 accepts the three that assign
/// the matched place while a binding still borrows it).
#[test]
fn pattern_pairs() {
    for (name, source) in [
        ("pat_var_owned_good", "enum E { A(String), B }\nfn main() {\n    const x = E.A(\"x\".to_string())\n    match take x {\n        E.A(var s) => {\n            s.push_str(\"y\")\n            println(s)\n        },\n        E.B => {},\n    }\n}\n"),
        ("pat_build_good", "enum Shape { Dot, Named(String, i64), Pair(String, String) }\nfn eat(take s: String) {}\nfn see(s: String) {}\nfn mk() -> Shape { Shape.Named(\"t\".to_string(), 3) }\n\nfn main() {\n    const s = \"a\".to_string()\n    const x = Shape.Named(take s, 1)\n    const y = Shape.Dot\n    const t = (1, \"b\".to_string())\n    see(t.1)\n}\n"),
        ("pat_build_moved_bad", "enum Shape { Dot, Named(String, i64), Pair(String, String) }\nfn eat(take s: String) {}\nfn see(s: String) {}\nfn mk() -> Shape { Shape.Named(\"t\".to_string(), 3) }\n\nfn main() {\n    const s = \"a\".to_string()\n    const x = Shape.Named(take s, 1)\n    see(s)\n}\n"),
        ("pat_borrow_dead_good", "enum Shape { Dot, Named(String, i64), Pair(String, String) }\nfn eat(take s: String) {}\nfn see(s: String) {}\nfn mk() -> Shape { Shape.Named(\"t\".to_string(), 3) }\n\nfn main() {\n    var x = mk()\n    match x {\n        Shape.Named(n, k) => {\n            see(n)\n            x = Shape.Dot\n        },\n        _ => {},\n    }\n}\n"),
        ("pat_borrow_write_bad", "enum Shape { Dot, Named(String, i64), Pair(String, String) }\nfn eat(take s: String) {}\nfn see(s: String) {}\nfn mk() -> Shape { Shape.Named(\"t\".to_string(), 3) }\n\nfn main() {\n    var x = mk()\n    match x {\n        Shape.Named(n, k) => {\n            x = Shape.Dot\n            see(n)\n        },\n        _ => {},\n    }\n}\n"),
        ("pat_copy_bind_good", "enum Shape { Dot, Named(String, i64), Pair(String, String) }\nfn eat(take s: String) {}\nfn see(s: String) {}\nfn mk() -> Shape { Shape.Named(\"t\".to_string(), 3) }\n\nfn main() {\n    var x = mk()\n    match x {\n        Shape.Named(_, k) => {\n            x = Shape.Dot\n            println(\"{k}\")\n        },\n        _ => {},\n    }\n}\n"),
        ("pat_if_is_good", "enum Shape { Dot, Named(String, i64), Pair(String, String) }\nfn eat(take s: String) {}\nfn see(s: String) {}\nfn mk() -> Shape { Shape.Named(\"t\".to_string(), 3) }\n\nfn main() {\n    var x = mk()\n    if x is Shape.Named(n, _) {\n        see(n)\n    }\n    x = Shape.Dot\n}\n"),
        ("pat_if_is_bad", "enum Shape { Dot, Named(String, i64), Pair(String, String) }\nfn eat(take s: String) {}\nfn see(s: String) {}\nfn mk() -> Shape { Shape.Named(\"t\".to_string(), 3) }\n\nfn main() {\n    var x = mk()\n    if x is Shape.Named(n, _) {\n        x = Shape.Dot\n        see(n)\n    }\n}\n"),
        ("pat_is_moved_bad", "enum Shape { Dot, Named(String, i64), Pair(String, String) }\nfn eat(take s: String) {}\nfn see(s: String) {}\nfn mk() -> Shape { Shape.Named(\"t\".to_string(), 3) }\n\nfn main() {\n    const x = mk()\n    eat_shape(take x)\n    if x is Shape.Dot {\n        println(\"d\")\n    }\n}\nfn eat_shape(take x: Shape) {\n}\n"),
        ("pat_is_test_good", "enum Shape { Dot, Named(String, i64), Pair(String, String) }\nfn eat(take s: String) {}\nfn see(s: String) {}\nfn mk() -> Shape { Shape.Named(\"t\".to_string(), 3) }\n\nfn main() {\n    const x = mk()\n    const d = x is Shape.Dot\n    println(\"{d}\")\n}\n"),
        ("pat_loop_bind_bad", "enum Shape { Dot, Named(String, i64), Pair(String, String) }\nfn eat(take s: String) {}\nfn see(s: String) {}\nfn mk() -> Shape { Shape.Named(\"t\".to_string(), 3) }\n\nfn main() {\n    var x = mk()\n    var i = 0\n    while i < 2 {\n        match x {\n            Shape.Named(n, _) => {\n                see(n)\n                eat_shape(take x)\n                see(n)\n            },\n            _ => {},\n        }\n        i = i + 1\n    }\n}\nfn eat_shape(take x: Shape) {\n}\n"),
        ("pat_moved_scrut_bad", "enum Shape { Dot, Named(String, i64), Pair(String, String) }\nfn eat(take s: String) {}\nfn see(s: String) {}\nfn mk() -> Shape { Shape.Named(\"t\".to_string(), 3) }\n\nfn main() {\n    const x = mk()\n    const y = take x\n    match x {\n        Shape.Dot => {},\n        _ => {},\n    }\n}\n"),
        ("pat_nested_bad", "enum Shape { Dot, Named(String, i64), Pair(String, String) }\nfn eat(take s: String) {}\nfn see(s: String) {}\nfn mk() -> Shape { Shape.Named(\"t\".to_string(), 3) }\n\nfn main() {\n    var x = mk()\n    var y = mk()\n    match x {\n        Shape.Named(n, _) => match y {\n            Shape.Named(m, _) => {\n                y = Shape.Dot\n                see(m)\n            },\n            _ => {},\n        },\n        _ => {},\n    }\n}\n"),
        ("pat_take_match_good", "enum Shape { Dot, Named(String, i64), Pair(String, String) }\nfn eat(take s: String) {}\nfn see(s: String) {}\nfn mk() -> Shape { Shape.Named(\"t\".to_string(), 3) }\n\nfn main() {\n    const x = mk()\n    match take x {\n        Shape.Named(n, k) => eat(take n),\n        Shape.Pair(a, b) => {\n            eat(take a)\n            see(b)\n        },\n        Shape.Dot => {},\n    }\n}\n"),
        ("pat_take_then_use_bad", "enum Shape { Dot, Named(String, i64), Pair(String, String) }\nfn eat(take s: String) {}\nfn see(s: String) {}\nfn mk() -> Shape { Shape.Named(\"t\".to_string(), 3) }\n\nfn main() {\n    const x = mk()\n    match take x {\n        Shape.Named(n, k) => eat(take n),\n        _ => {},\n    }\n    match x {\n        Shape.Dot => {},\n        _ => {},\n    }\n}\n"),
        ("pat_temp_scrut_good", "enum Shape { Dot, Named(String, i64), Pair(String, String) }\nfn eat(take s: String) {}\nfn see(s: String) {}\nfn mk() -> Shape { Shape.Named(\"t\".to_string(), 3) }\n\nfn main() {\n    match mk() {\n        Shape.Named(n, k) => eat(take n),\n        _ => {},\n    }\n}\n"),
        ("pat_value_good", "enum Shape { Dot, Named(String, i64), Pair(String, String) }\nfn eat(take s: String) {}\nfn see(s: String) {}\nfn mk() -> Shape { Shape.Named(\"t\".to_string(), 3) }\n\nfn main() {\n    const x = mk()\n    const k = match x {\n        Shape.Named(n, k) => k,\n        Shape.Pair(_, _) => 2,\n        Shape.Dot => 0,\n    }\n    println(\"{k}\")\n}\n"),
        ("pat_view_of_binding_bad", "enum Shape { Dot, Named(String, i64), Pair(String, String) }\nfn eat(take s: String) {}\nfn see(s: String) {}\nfn mk() -> Shape { Shape.Named(\"t\".to_string(), 3) }\n\nfn main() {\n    var x = mk()\n    match x {\n        Shape.Named(n, _) => {\n            const v = n.as_str()\n            x = Shape.Dot\n            println(v)\n        },\n        _ => {},\n    }\n}\n"),
    ] {
        let out = oc(name, source);
        let want = if name.ends_with("_bad") { "false" } else { "true" };
        assert_eq!(verdict(&out), want, "{name}: {}", String::from_utf8_lossy(&out.stderr));
        assert_eq!(check(name).status.success(), want == "true", "{name}: check disagrees");
    }
}

/// Pattern bindings the source rejects whatever follows them are refused
/// (status 3): a `var` binding of a borrowed place (E0531), and an unused
/// view of a binding the arm owns (E0614), which liveness alone would end
/// before the arm does.
#[test]
fn unfaithful_bindings_are_refused() {
    for (name, source) in [
        ("pat_var_of_place", "enum E { A(String), B }\nfn main() {\n    const x = E.A(\"x\".to_string())\n    if x is E.A(var s) { println(s) }\n}\n"),
        ("pat_var_of_param", "enum E { A(String), B }\nfn show(x: E) {\n    match x { E.A(var s) => println(s), _ => {} }\n}\nfn main() { show(E.A(\"x\".to_string())) }\n"),
        ("pat_view_escapes_arm", "enum E { A(String) }\nfn main() {\n    const v = match E.A(\"x\".to_string()) {\n        E.A(s) => s.as_str(),\n    }\n}\n"),
        ("pat_view_escapes_take_arm", "enum E { A(String) }\nfn main() {\n    var x = E.A(\"x\".to_string())\n    const v = match take x {\n        E.A(s) => s.as_str(),\n    }\n}\n"),
    ] {
        let out = oc(name, source);
        assert_eq!(out.status.code(), Some(3), "{name}: {}", String::from_utf8_lossy(&out.stderr));
        assert!(!check(name).status.success(), "{name}: check accepts it");
    }
}

/// Views functions return ([own.ref.return]): the callee returns a view
/// of a part of a parameter lent shared, and the caller holds the result
/// as a loan of the arguments it derives from until the last statement
/// that mentions it. Each program is decided as `check` decides it.
#[test]
fn returned_view_pairs() {
    for (name, source) in [
        ("rview_move_live_bad", "struct Doc { title: String, body: String }\nfn title_of(d: Doc) -> str { d.title.as_str() }\nfn pick(a: str, b: str) -> str { a }\nfn same(s: str) -> str {\n    const v = s\n    v\n}\nfn eat(take d: Doc) {}\nfn show(s: str) { println(s) }\nimpl Doc {\n    fn name(self) -> str { self.title.as_str() }\n}\n\nfn main() {\n    var d = Doc { title: \"t\".to_string(), body: \"b\".to_string() }\n    const t = title_of(d)\n    eat(take d)\n    println(t)\n}\n"),
        ("rview_move_after_good", "struct Doc { title: String, body: String }\nfn title_of(d: Doc) -> str { d.title.as_str() }\nfn pick(a: str, b: str) -> str { a }\nfn same(s: str) -> str {\n    const v = s\n    v\n}\nfn eat(take d: Doc) {}\nfn show(s: str) { println(s) }\nimpl Doc {\n    fn name(self) -> str { self.title.as_str() }\n}\n\nfn main() {\n    var d = Doc { title: \"t\".to_string(), body: \"b\".to_string() }\n    const t = title_of(d)\n    show(t)\n    eat(take d)\n}\n"),
        ("rview_lend_good", "struct Doc { title: String, body: String }\nfn title_of(d: Doc) -> str { d.title.as_str() }\nfn pick(a: str, b: str) -> str { a }\nfn same(s: str) -> str {\n    const v = s\n    v\n}\nfn eat(take d: Doc) {}\nfn show(s: str) { println(s) }\nimpl Doc {\n    fn name(self) -> str { self.title.as_str() }\n}\n\nfn main() {\n    var d = Doc { title: \"t\".to_string(), body: \"b\".to_string() }\n    const t = title_of(d)\n    show(t)\n    const n = t.len()\n    println(\"{n}\")\n}\n"),
        ("rview_method_good", "struct Doc { title: String, body: String }\nfn title_of(d: Doc) -> str { d.title.as_str() }\nfn pick(a: str, b: str) -> str { a }\nfn same(s: str) -> str {\n    const v = s\n    v\n}\nfn eat(take d: Doc) {}\nfn show(s: str) { println(s) }\nimpl Doc {\n    fn name(self) -> str { self.title.as_str() }\n}\n\nfn main() {\n    var d = Doc { title: \"t\".to_string(), body: \"b\".to_string() }\n    const t = d.name()\n    println(t)\n    d.title.clear()\n}\n"),
        ("rview_two_good", "struct Doc { title: String, body: String }\nfn title_of(d: Doc) -> str { d.title.as_str() }\nfn pick(a: str, b: str) -> str { a }\nfn same(s: str) -> str {\n    const v = s\n    v\n}\nfn eat(take d: Doc) {}\nfn show(s: str) { println(s) }\nimpl Doc {\n    fn name(self) -> str { self.title.as_str() }\n}\n\nfn main() {\n    var d = Doc { title: \"t\".to_string(), body: \"b\".to_string() }\n    var e = Doc { title: \"u\".to_string(), body: \"c\".to_string() }\n    const t = title_of(d)\n    const u = title_of(e)\n    println(u)\n    println(t)\n    e.title.clear()\n    d.title.clear()\n}\n"),
        ("rview_param_str_good", "struct Doc { title: String, body: String }\nfn title_of(d: Doc) -> str { d.title.as_str() }\nfn pick(a: str, b: str) -> str { a }\nfn same(s: str) -> str {\n    const v = s\n    v\n}\nfn eat(take d: Doc) {}\nfn show(s: str) { println(s) }\nimpl Doc {\n    fn name(self) -> str { self.title.as_str() }\n}\n\nfn main() {\n    var d = Doc { title: \"t\".to_string(), body: \"b\".to_string() }\n    const t = same(d.title.as_str())\n    println(t)\n    d.title.clear()\n}\n"),
        ("rview_loop_good", "struct Doc { title: String, body: String }\nfn title_of(d: Doc) -> str { d.title.as_str() }\nfn pick(a: str, b: str) -> str { a }\nfn same(s: str) -> str {\n    const v = s\n    v\n}\nfn eat(take d: Doc) {}\nfn show(s: str) { println(s) }\nimpl Doc {\n    fn name(self) -> str { self.title.as_str() }\n}\n\nfn main() {\n    var d = Doc { title: \"t\".to_string(), body: \"b\".to_string() }\n    var i = 0\n    while i < 2 {\n        const t = title_of(d)\n        println(t)\n        d.title.push_str(\"x\")\n        i = i + 1\n    }\n}\n"),
        ("rview_in_param_good", "struct Doc { title: String, body: String }\nfn title_of(d: Doc) -> str { d.title.as_str() }\nfn show(s: str) { println(s) }\nfn twice(x: Doc, mut d: Doc) {\n    const t = title_of(d)\n    show(t)\n    show(x.title.as_str())\n    d.body.push_str(\"y\")\n    const u = title_of(x)\n    println(u)\n}\nfn main() {\n    var d = Doc { title: \"t\".to_string(), body: \"b\".to_string() }\n    const x = Doc { title: \"x\".to_string(), body: \"b\".to_string() }\n    twice(x, mut d)\n}\n"),
        ("rview_named_owner_good", "fn view(s: String) -> str { s.as_str() }\nfn main() {\n    const o = \"abc\".to_string()\n    const t = view(o)\n    println(t)\n}\n"),
        ("rview_hard_good", "struct Doc { title: String, body: String }\n\nfn title_of(d: Doc) -> str { d.title.as_str() }\n\nfn main() {\n    var d = Doc { title: \"t\".to_string(), body: \"b\".to_string() }\n    var log = List[String].new()\n    const t = title_of(d)\n    log.push(t.to_string())\n    println(\"{t} {log.len()}\")\n    d.body.push_str(\"x\")\n}\n"),
    ] {
        let out = oc(name, source);
        let want = if name.ends_with("_bad") { "false" } else { "true" };
        assert_eq!(verdict(&out), want, "{name}: {}", String::from_utf8_lossy(&out.stderr));
        assert_eq!(check(name).status.success(), want == "true", "{name}: check disagrees");
    }
}

/// Programs that change what a returned view still borrows: a write of the
/// origin while the view is live, through a field, a method's `self`, a
/// second origin, a loop or a block. [own.ref.return] keeps every
/// derived-from argument borrowed while the result is used; the source
/// checkers accept these (#217), and `rview_hard_bad` prints freed memory.
/// The MIR rejects each.
#[test]
fn returned_view_writes_are_rejected() {
    for (name, source) in [
        ("rview_body_live_bad", "struct Doc { title: String, body: String }\nfn title_of(d: Doc) -> str { d.title.as_str() }\nfn pick(a: str, b: str) -> str { a }\nfn same(s: str) -> str {\n    const v = s\n    v\n}\nfn eat(take d: Doc) {}\nfn show(s: str) { println(s) }\nimpl Doc {\n    fn name(self) -> str { self.title.as_str() }\n}\n\nfn main() {\n    var d = Doc { title: \"t\".to_string(), body: \"b\".to_string() }\n    const t = title_of(d)\n    d.body.push_str(\"x\")\n    println(t)\n}\n"),
        ("rview_method_bad", "struct Doc { title: String, body: String }\nfn title_of(d: Doc) -> str { d.title.as_str() }\nfn pick(a: str, b: str) -> str { a }\nfn same(s: str) -> str {\n    const v = s\n    v\n}\nfn eat(take d: Doc) {}\nfn show(s: str) { println(s) }\nimpl Doc {\n    fn name(self) -> str { self.title.as_str() }\n}\n\nfn main() {\n    var d = Doc { title: \"t\".to_string(), body: \"b\".to_string() }\n    const t = d.name()\n    d.title.clear()\n    println(t)\n}\n"),
        ("rview_two_bad", "struct Doc { title: String, body: String }\nfn title_of(d: Doc) -> str { d.title.as_str() }\nfn pick(a: str, b: str) -> str { a }\nfn same(s: str) -> str {\n    const v = s\n    v\n}\nfn eat(take d: Doc) {}\nfn show(s: str) { println(s) }\nimpl Doc {\n    fn name(self) -> str { self.title.as_str() }\n}\n\nfn main() {\n    var d = Doc { title: \"t\".to_string(), body: \"b\".to_string() }\n    var e = Doc { title: \"u\".to_string(), body: \"c\".to_string() }\n    const t = title_of(d)\n    const u = title_of(e)\n    println(u)\n    e.title.clear()\n    d.title.clear()\n    println(t)\n}\n"),
        ("rview_pick_bad", "struct Doc { title: String, body: String }\nfn title_of(d: Doc) -> str { d.title.as_str() }\nfn pick(a: str, b: str) -> str { a }\nfn same(s: str) -> str {\n    const v = s\n    v\n}\nfn eat(take d: Doc) {}\nfn show(s: str) { println(s) }\nimpl Doc {\n    fn name(self) -> str { self.title.as_str() }\n}\n\nfn main() {\n    var d = Doc { title: \"t\".to_string(), body: \"b\".to_string() }\n    var e = Doc { title: \"u\".to_string(), body: \"c\".to_string() }\n    const t = pick(d.title.as_str(), e.title.as_str())\n    e.title.clear()\n    println(t)\n}\n"),
        ("rview_loop_bad", "struct Doc { title: String, body: String }\nfn title_of(d: Doc) -> str { d.title.as_str() }\nfn pick(a: str, b: str) -> str { a }\nfn same(s: str) -> str {\n    const v = s\n    v\n}\nfn eat(take d: Doc) {}\nfn show(s: str) { println(s) }\nimpl Doc {\n    fn name(self) -> str { self.title.as_str() }\n}\n\nfn main() {\n    var d = Doc { title: \"t\".to_string(), body: \"b\".to_string() }\n    var i = 0\n    while i < 2 {\n        const t = title_of(d)\n        d.title.push_str(\"x\")\n        println(t)\n        i = i + 1\n    }\n}\n"),
        ("rview_block_bad", "struct Doc { title: String, body: String }\nfn title_of(d: Doc) -> str { d.title.as_str() }\nfn pick(a: str, b: str) -> str { a }\nfn same(s: str) -> str {\n    const v = s\n    v\n}\nfn eat(take d: Doc) {}\nfn show(s: str) { println(s) }\nimpl Doc {\n    fn name(self) -> str { self.title.as_str() }\n}\n\nfn main() {\n    var d = Doc { title: \"t\".to_string(), body: \"b\".to_string() }\n    const n = {\n        const t = title_of(d)\n        d.title.clear()\n        t.len()\n    }\n    println(\"{n}\")\n}\n"),
        ("rview_in_param_bad", "struct Doc { title: String, body: String }\nfn title_of(d: Doc) -> str { d.title.as_str() }\nfn show(s: str) { println(s) }\nfn twice(x: Doc, mut d: Doc) {\n    const t = title_of(d)\n    show(x.title.as_str())\n    d.title.push_str(\"y\")\n    show(t)\n    const u = title_of(x)\n    println(u)\n}\nfn main() {\n    var d = Doc { title: \"t\".to_string(), body: \"b\".to_string() }\n    const x = Doc { title: \"x\".to_string(), body: \"b\".to_string() }\n    twice(x, mut d)\n}\n"),
        ("ref_method_bad", "struct Item { kind: i64, name: String }\nstruct Store { head: Item, tail: Item, count: i64 }\nfn item(s: Store, k: usize) -> ref Item { s.head }\nfn second(s: Store) -> ref Item { s.tail }\nfn show(i: Item) { println(i.name) }\nfn eat(take s: Store) {}\nfn mk() -> Store { Store { head: Item { kind: 1, name: \"a\".to_string() }, tail: Item { kind: 2, name: \"b\".to_string() }, count: 0 } }\n\nimpl Store {\n    fn first(self) -> ref Item { self.head }\n}\nfn main() {\n    var s = mk()\n    const it = s.first()\n    s.head.name.push_str(\"x\")\n    show(it)\n}\n"),
        ("rview_hard_bad", "struct Doc { title: String, body: String }\n\nfn title_of(d: Doc) -> str { d.title.as_str() }\n\nfn main() {\n    var d = Doc { title: \"t\".to_string(), body: \"b\".to_string() }\n    const t = title_of(d)\n    d.title.push_str(\"x\")\n    println(\"{t}\")\n}\n"),
    ] {
        let out = oc(name, source);
        assert_eq!(verdict(&out), "false", "{name}: {}", String::from_utf8_lossy(&out.stderr));
    }
}

/// A view a call returns derives from every borrowed argument, and a
/// computed argument is a temporary the statement destroys ([own.drop]),
/// so binding such a view is refused (status 3; `check` gives E0614),
/// even where the callee returns a view of another argument.
#[test]
fn views_of_temporaries_are_refused() {
    for (name, source) in [
        ("rview_of_temporary", "fn view(s: String) -> str { s.as_str() }\nfn main() {\n    const t = view(\"abc\".to_string())\n    println(t)\n}\n"),
        ("rview_of_temporary_struct", "struct Doc { title: String, body: String }\nfn title(d: Doc) -> str { d.title.as_str() }\nfn main() {\n    const t = title(Doc { title: \"abc\".to_string(), body: \"xyz\".to_string() })\n    println(t)\n}\n"),
        ("rview_of_unselected_temporary", "fn second(a: String, b: String) -> str { b.as_str() }\nfn main() {\n    var s = \"hello\".to_string()\n    const t = second(\"abc\".to_string(), s)\n    println(t)\n}\n"),
        ("rview_of_temporary_receiver", "struct Doc { title: String }\nimpl Doc {\n    fn name(self) -> str { self.title.as_str() }\n}\nfn mk() -> Doc { Doc { title: \"a\".to_string() } }\nfn main() {\n    const t = mk().name()\n    println(t)\n}\n"),
        ("rview_of_temporary_from_view", "fn view(s: String) -> str { s.as_str() }\nfn main() {\n    var s = \"hello\".to_string()\n    const t = view(s)\n    const u = view(t.to_string())\n    println(u)\n}\n"),
    ] {
        let out = oc(name, source);
        assert_eq!(out.status.code(), Some(3), "{name}: {}", String::from_utf8_lossy(&out.stderr));
        assert!(!check(name).status.success(), "{name}: check accepts it");
    }
}

/// `for x in xs` over a list place (oc_each): the element is an alias of
/// the list, whose name the head of every iteration uses, so a write,
/// `mut` lend or move of the list in the body is rejected on the paths
/// that loop again and allowed on those that leave (`break`). Compound
/// assignment of integers evaluates the right side, then reads the place
/// and stores, so a right side that moves the place is rejected. Each program is decided as `check` decides it.
#[test]
fn each_and_compound_pairs() {
    for (name, source) in [
        ("each_read_good", "fn see(s: String) {}\nfn eat(take xs: List[String]) {}\nfn mk() -> List[String] {\n    var xs = List[String].new()\n    xs.push(\"a\".to_string())\n    xs\n}\n\nfn main() {\n    var xs = mk()\n    var ns = List[i64].new()\n    ns.push(1)\n    for x in xs {\n        see(x)\n        println(x)\n    }\n    xs.push(\"z\".to_string())\n}\n"),
        ("each_write_bad", "fn see(s: String) {}\nfn eat(take xs: List[String]) {}\nfn mk() -> List[String] {\n    var xs = List[String].new()\n    xs.push(\"a\".to_string())\n    xs\n}\n\nfn main() {\n    var xs = mk()\n    var ns = List[i64].new()\n    ns.push(1)\n    for x in xs {\n        xs.push(\"b\".to_string())\n    }\n}\n"),
        ("each_lastuse_bad", "fn see(s: String) {}\nfn eat(take xs: List[String]) {}\nfn mk() -> List[String] {\n    var xs = List[String].new()\n    xs.push(\"a\".to_string())\n    xs\n}\n\nfn main() {\n    var xs = mk()\n    var ns = List[i64].new()\n    ns.push(1)\n    for x in xs {\n        see(x)\n        xs.push(\"b\".to_string())\n    }\n}\n"),
        ("each_brk_good", "fn see(s: String) {}\nfn eat(take xs: List[String]) {}\nfn mk() -> List[String] {\n    var xs = List[String].new()\n    xs.push(\"a\".to_string())\n    xs\n}\n\nfn main() {\n    var xs = mk()\n    var ns = List[i64].new()\n    ns.push(1)\n    for x in xs {\n        xs.push(\"b\".to_string())\n        break\n    }\n}\n"),
        ("each_move_bad", "fn see(s: String) {}\nfn eat(take xs: List[String]) {}\nfn mk() -> List[String] {\n    var xs = List[String].new()\n    xs.push(\"a\".to_string())\n    xs\n}\n\nfn main() {\n    var xs = mk()\n    var ns = List[i64].new()\n    ns.push(1)\n    for x in xs {\n        eat(take xs)\n    }\n}\n"),
        ("each_moved_src_bad", "fn see(s: String) {}\nfn eat(take xs: List[String]) {}\nfn mk() -> List[String] {\n    var xs = List[String].new()\n    xs.push(\"a\".to_string())\n    xs\n}\n\nfn main() {\n    var xs = mk()\n    var ns = List[i64].new()\n    ns.push(1)\n    eat(take xs)\n    for x in xs {\n        see(x)\n    }\n}\n"),
        ("each_ints_good", "fn see(s: String) {}\nfn eat(take xs: List[String]) {}\nfn mk() -> List[String] {\n    var xs = List[String].new()\n    xs.push(\"a\".to_string())\n    xs\n}\n\nfn main() {\n    var xs = mk()\n    var ns = List[i64].new()\n    ns.push(1)\n    var t = 0\n    for n in ns {\n        t = t + n\n        ns.len()\n    }\n    for (i, n) in ns.enumerate() {\n        t = t + i as! i64\n    }\n    println(\"{t}\")\n}\n"),
        ("each_ints_write_bad", "fn see(s: String) {}\nfn eat(take xs: List[String]) {}\nfn mk() -> List[String] {\n    var xs = List[String].new()\n    xs.push(\"a\".to_string())\n    xs\n}\n\nfn main() {\n    var xs = mk()\n    var ns = List[i64].new()\n    ns.push(1)\n    for n in ns {\n        ns.push(n)\n    }\n}\n"),
        ("each_idx_write_bad", "fn main() {\n    var ns = List[i64].new()\n    ns.push(1)\n    for (i, n) in ns.enumerate() {\n        ns.push(i as! i64)\n        println(\"{n}\")\n    }\n}\n"),
        ("each_view_bad", "fn see(s: String) {}\nfn eat(take xs: List[String]) {}\nfn mk() -> List[String] {\n    var xs = List[String].new()\n    xs.push(\"a\".to_string())\n    xs\n}\n\nfn main() {\n    var xs = mk()\n    var ns = List[i64].new()\n    ns.push(1)\n    for x in xs {\n        const v = x.as_str()\n        xs.clear()\n        println(v)\n    }\n}\n"),
        ("each_nested_good", "fn see(s: String) {}\nfn eat(take xs: List[String]) {}\nfn mk() -> List[String] {\n    var xs = List[String].new()\n    xs.push(\"a\".to_string())\n    xs\n}\n\nfn main() {\n    var xs = mk()\n    var ns = List[i64].new()\n    ns.push(1)\n    for x in xs {\n        for y in xs {\n            see(x)\n            see(y)\n        }\n    }\n    xs.clear()\n}\n"),
        ("each_tmp_good", "fn see(s: String) {}\nfn eat(take xs: List[String]) {}\nfn mk() -> List[String] {\n    var xs = List[String].new()\n    xs.push(\"a\".to_string())\n    xs\n}\n\nfn main() {\n    var xs = mk()\n    var ns = List[i64].new()\n    ns.push(1)\n    for x in mk() {\n        see(x)\n    }\n}\n"),
        ("each_param_good", "fn see(s: String) {}\nfn eat(take xs: List[String]) {}\nfn mk() -> List[String] {\n    var xs = List[String].new()\n    xs.push(\"a\".to_string())\n    xs\n}\n\nfn show(xs: List[String]) {\n    for x in xs {\n        println(x)\n    }\n}\nfn main() { show(mk()) }\n"),
        ("compound_loop_good", "fn main() {\n    var n = 0\n    for i in 0..4 {\n        n += i\n    }\n    var s = \"a\".to_string()\n    var k = 0\n    while k < 3 {\n        k += 1\n        s.push_str(\"x\")\n    }\n    println(\"{n} {k}\")\n}\n"),
        ("compound_field_good", "struct C { n: i64, s: String }\nfn bump(mut c: C, k: i64) {\n    c.n += k\n    c.n -= 1\n}\nfn main() {\n    var c = C { n: 1, s: \"a\".to_string() }\n    bump(mut c, 3)\n    println(\"{c.n}\")\n}\n"),
        ("compound_uninit_bad", "fn main() {\n    var n: i64\n    n += 1\n    println(\"{n}\")\n}\n"),
        ("compound_self_take_bad", "fn main() {\n    var n = 1\n    n += take n\n}\n"),
        ("compound_cond_take_bad", "fn main() {\n    var xs = List[i64].new()\n    var n = 0\n    for (i, x) in xs.enumerate() {\n        n += if i == 0 { take n } else { x }\n    }\n}\n"),
        ("compound_moved_bad", "fn eat(take s: String) -> i64 { 1 }\nfn main() {\n    const s = \"a\".to_string()\n    var n = 0\n    n += eat(take s)\n    n += eat(take s)\n    println(\"{n}\")\n}\n"),
    ] {
        let out = oc(name, source);
        let want = if name.ends_with("_bad") { "false" } else { "true" };
        assert_eq!(verdict(&out), want, "{name}: {}", String::from_utf8_lossy(&out.stderr));
        assert_eq!(check(name).status.success(), want == "true", "{name}: check disagrees");
    }
}

/// `ref` locals ([own.ref.return]): `const it = item(s, k)` holds the
/// loan the call returns until the last statement that mentions `it`, and
/// reads parts of the item through it. A shared loan pending for a call
/// stays pending across arguments that only compute integers from
/// copies, which cannot conflict with it. Each program is decided as
/// `check` decides it.
#[test]
fn ref_local_pairs() {
    for (name, source) in [
        ("ref_read_good", "struct Item { kind: i64, name: String }\nstruct Store { head: Item, tail: Item, count: i64 }\nfn item(s: Store, k: usize) -> ref Item { s.head }\nfn second(s: Store) -> ref Item { s.tail }\nfn show(i: Item) { println(i.name) }\nfn eat(take s: Store) {}\nfn mk() -> Store { Store { head: Item { kind: 1, name: \"a\".to_string() }, tail: Item { kind: 2, name: \"b\".to_string() }, count: 0 } }\n\nfn main() {\n    var s = mk()\n    const it = item(s, 0)\n    const k = it.kind\n    show(it)\n    println(it.name)\n    s = mk()\n}\n"),
        ("ref_after_good", "struct Item { kind: i64, name: String }\nstruct Store { head: Item, tail: Item, count: i64 }\nfn item(s: Store, k: usize) -> ref Item { s.head }\nfn second(s: Store) -> ref Item { s.tail }\nfn show(i: Item) { println(i.name) }\nfn eat(take s: Store) {}\nfn mk() -> Store { Store { head: Item { kind: 1, name: \"a\".to_string() }, tail: Item { kind: 2, name: \"b\".to_string() }, count: 0 } }\n\nfn main() {\n    var s = mk()\n    const it = item(s, 0)\n    show(it)\n    eat(take s)\n}\n"),
        ("ref_loop_good", "struct Item { kind: i64, name: String }\nstruct Store { head: Item, tail: Item, count: i64 }\nfn item(s: Store, k: usize) -> ref Item { s.head }\nfn second(s: Store) -> ref Item { s.tail }\nfn show(i: Item) { println(i.name) }\nfn eat(take s: Store) {}\nfn mk() -> Store { Store { head: Item { kind: 1, name: \"a\".to_string() }, tail: Item { kind: 2, name: \"b\".to_string() }, count: 0 } }\n\nfn main() {\n    var s = mk()\n    var i = 0\n    while i < 2 {\n        const it = item(s, 0)\n        show(it)\n        s = mk()\n        i = i + 1\n    }\n}\n"),
        ("ref_tmp_idx_good", "struct Item { kind: i64, name: String }\nstruct Store { head: Item, tail: Item, count: i64 }\nfn item(s: Store, k: usize) -> ref Item { s.head }\nfn second(s: Store) -> ref Item { s.tail }\nfn show(i: Item) { println(i.name) }\nfn eat(take s: Store) {}\nfn mk() -> Store { Store { head: Item { kind: 1, name: \"a\".to_string() }, tail: Item { kind: 2, name: \"b\".to_string() }, count: 0 } }\n\nfn main() {\n    var s = mk()\n    const n: usize = 1\n    const it = item(s, n + 1)\n    show(it)\n}\n"),
        ("ref_pending_shared_good", "struct Item { kind: i64, name: String }\nstruct Store { head: Item, tail: Item, count: i64 }\nfn item(s: Store, k: usize) -> ref Item { s.head }\nfn second(s: Store) -> ref Item { s.tail }\nfn show(i: Item) { println(i.name) }\nfn eat(take s: Store) {}\nfn mk() -> Store { Store { head: Item { kind: 1, name: \"a\".to_string() }, tail: Item { kind: 2, name: \"b\".to_string() }, count: 0 } }\n\nfn main() {\n    var s = mk()\n    lend_two(s, s.count)\n    s = mk()\n}\nfn lend_two(s: Store, k: i64) {\n}\n"),
        ("ref_write_live_bad", "struct Item { kind: i64, name: String }\nstruct Store { head: Item, tail: Item, count: i64 }\nfn item(s: Store, k: usize) -> ref Item { s.head }\nfn second(s: Store) -> ref Item { s.tail }\nfn show(i: Item) { println(i.name) }\nfn eat(take s: Store) {}\nfn mk() -> Store { Store { head: Item { kind: 1, name: \"a\".to_string() }, tail: Item { kind: 2, name: \"b\".to_string() }, count: 0 } }\n\nfn main() {\n    var s = mk()\n    const it = item(s, 0)\n    s = mk()\n    println(\"{it.kind}\")\n}\n"),
        ("ref_unselected_origin_bad", "fn first(a: String, b: String) -> ref String { a }\nfn show(x: String) { println(x) }\n\nfn main() {\n    const a = \"a\".to_string()\n    var b = \"b\".to_string()\n    const it = first(a, b)\n    b.clear()\n    show(it)\n}\n"),
        ("ref_move_live_bad", "struct Item { kind: i64, name: String }\nstruct Store { head: Item, tail: Item, count: i64 }\nfn item(s: Store, k: usize) -> ref Item { s.head }\nfn second(s: Store) -> ref Item { s.tail }\nfn show(i: Item) { println(i.name) }\nfn eat(take s: Store) {}\nfn mk() -> Store { Store { head: Item { kind: 1, name: \"a\".to_string() }, tail: Item { kind: 2, name: \"b\".to_string() }, count: 0 } }\n\nfn main() {\n    var s = mk()\n    const it = item(s, 0)\n    eat(take s)\n    show(it)\n}\n"),
        ("ref_mut_lend_bad", "struct Item { kind: i64, name: String }\nstruct Store { head: Item, tail: Item, count: i64 }\nfn item(s: Store, k: usize) -> ref Item { s.head }\nfn second(s: Store) -> ref Item { s.tail }\nfn show(i: Item) { println(i.name) }\nfn eat(take s: Store) {}\nfn mk() -> Store { Store { head: Item { kind: 1, name: \"a\".to_string() }, tail: Item { kind: 2, name: \"b\".to_string() }, count: 0 } }\n\nfn main() {\n    var s = mk()\n    const it = item(s, 0)\n    bump(mut s)\n    show(it)\n}\nfn bump(mut s: Store) {\n}\n"),
        ("ref_loop_bad", "struct Item { kind: i64, name: String }\nstruct Store { head: Item, tail: Item, count: i64 }\nfn item(s: Store, k: usize) -> ref Item { s.head }\nfn second(s: Store) -> ref Item { s.tail }\nfn show(i: Item) { println(i.name) }\nfn eat(take s: Store) {}\nfn mk() -> Store { Store { head: Item { kind: 1, name: \"a\".to_string() }, tail: Item { kind: 2, name: \"b\".to_string() }, count: 0 } }\n\nfn main() {\n    var s = mk()\n    var i = 0\n    while i < 2 {\n        const it = item(s, 0)\n        s = mk()\n        show(it)\n        i = i + 1\n    }\n}\n"),
        ("ref_callee_mut_bad", "struct Item { kind: i64, name: String }\nstruct Store { head: Item, tail: Item, count: i64 }\nfn item(s: Store, k: usize) -> ref Item { s.head }\nfn second(s: Store) -> ref Item { s.tail }\nfn show(i: Item) { println(i.name) }\nfn eat(take s: Store) {}\nfn mk() -> Store { Store { head: Item { kind: 1, name: \"a\".to_string() }, tail: Item { kind: 2, name: \"b\".to_string() }, count: 0 } }\n\nfn grab(mut s: Store) -> ref Item { s.head }\nfn main() {\n    var s = mk()\n    const it = grab(mut s)\n    s = mk()\n    show(it)\n}\n"),
        ("ref_pending_move_bad", "struct Item { kind: i64, name: String }\nstruct Store { head: Item, tail: Item, count: i64 }\nfn item(s: Store, k: usize) -> ref Item { s.head }\nfn second(s: Store) -> ref Item { s.tail }\nfn show(i: Item) { println(i.name) }\nfn eat(take s: Store) {}\nfn mk() -> Store { Store { head: Item { kind: 1, name: \"a\".to_string() }, tail: Item { kind: 2, name: \"b\".to_string() }, count: 0 } }\n\nfn main() {\n    var s = mk()\n    give(take s, s.count)\n}\nfn give(take s: Store, k: i64) {\n}\n"),
    ] {
        let out = oc(name, source);
        let want = if name.ends_with("_bad") { "false" } else { "true" };
        assert_eq!(verdict(&out), want, "{name}: {}", String::from_utf8_lossy(&out.stderr));
        assert_eq!(check(name).status.success(), want == "true", "{name}: check disagrees");
    }
}

/// A `ref` bound from a call lending a temporary (E0614), and one
/// returned of a local (E0613), are refused.
#[test]
fn unfaithful_refs_are_refused() {
    for (name, source) in [
        ("ref_tmp_bad", "struct Item { kind: i64, name: String }\nstruct Store { head: Item, tail: Item, count: i64 }\nfn item(s: Store, k: usize) -> ref Item { s.head }\nfn second(s: Store) -> ref Item { s.tail }\nfn show(i: Item) { println(i.name) }\nfn eat(take s: Store) {}\nfn mk() -> Store { Store { head: Item { kind: 1, name: \"a\".to_string() }, tail: Item { kind: 2, name: \"b\".to_string() }, count: 0 } }\n\nfn main() {\n    var s = mk()\n    const it = item(mk(), 0)\n    show(it)\n}\n"),
        ("ref_callee_local_bad", "struct Item { kind: i64, name: String }\nstruct Store { head: Item, tail: Item, count: i64 }\nfn item(s: Store, k: usize) -> ref Item { s.head }\nfn second(s: Store) -> ref Item { s.tail }\nfn show(i: Item) { println(i.name) }\nfn eat(take s: Store) {}\nfn mk() -> Store { Store { head: Item { kind: 1, name: \"a\".to_string() }, tail: Item { kind: 2, name: \"b\".to_string() }, count: 0 } }\n\nfn local() -> ref Item {\n    const s = mk()\n    s.head\n}\nfn main() {}\n"),
    ] {
        let out = oc(name, source);
        assert_eq!(out.status.code(), Some(3), "{name}: {}", String::from_utf8_lossy(&out.stderr));
        assert!(!check(name).status.success(), "{name}: check accepts it");
    }
}

/// Indexed places (oc_index): an element is the whole list in the graph,
/// so reading, lending, viewing or writing it reads, lends, watches or
/// writes the list; each index is evaluated where the source evaluates
/// it, so its reads and effects are checked. Each program is decided as
/// `check` decides it.
#[test]
fn index_pairs() {
    for (name, source) in [
        ("index_alias_index_bad", "enum E { A(List[usize]), B }\nfn main() {\n    var items = List[usize].new()\n    items.push(1)\n    var x = E.A(take items)\n    if x is E.A(xs) {\n        const n = xs[{ x = E.B; 0 }]\n        println(\"{n}\")\n    }\n}\n"),
        ("index_arr_arg_bad", "fn f(a: [i64; 2], n: i64) {}\nfn g(mut a: [i64; 2]) -> i64 { a[0] = 1; 0 }\nfn h(mut xs: List[[i64; 2]]) {\n    f(xs[0], g(mut xs[0]))\n}\nfn main() {}\n"),
        ("index_arr_arg_good", "fn f(a: [i64; 2], n: i64) {}\nfn g(a: [i64; 2]) -> i64 { a[0] }\nfn h(mut xs: List[[i64; 2]]) {\n    f(xs[0], g(xs[0]))\n    xs[0][1] = 2\n}\nfn main() {}\n"),
        ("index_idx_conflict_bad", "struct V { tag: i64, text: String }\ncopy struct K { a: i64, b: i64 }\nfn show(s: String) { println(s) }\nfn tot(k: K) -> i64 { k.a + k.b }\nfn bump(mut xs: List[String]) -> usize { xs.push(\"z\".to_string()); 0 }\nfn grow(mut s: String) { s.push_str(\"!\") }\nfn eat(take xs: List[String]) {}\n\nfn main() {\n    var xs = List[String].new()\n    xs.push(\"a\".to_string())\n    var ns = List[i64].new()\n    ns.push(1)\n    var ks = List[K].new()\n    ks.push(K { a: 1, b: 2 })\n    var i: usize = 0\n    two(xs[0], bump(mut xs))\n}\nfn two(s: String, k: usize) {\n}\n"),
        ("index_idx_effect_good", "struct V { tag: i64, text: String }\ncopy struct K { a: i64, b: i64 }\nfn show(s: String) { println(s) }\nfn tot(k: K) -> i64 { k.a + k.b }\nfn bump(mut xs: List[String]) -> usize { xs.push(\"z\".to_string()); 0 }\nfn grow(mut s: String) { s.push_str(\"!\") }\nfn eat(take xs: List[String]) {}\n\nfn main() {\n    var xs = List[String].new()\n    xs.push(\"a\".to_string())\n    var ns = List[i64].new()\n    ns.push(1)\n    var ks = List[K].new()\n    ks.push(K { a: 1, b: 2 })\n    var i: usize = 0\n    const k = ns[bump(mut xs)]\n    println(\"{k}\")\n}\n"),
        ("index_idx_moved_bad", "struct V { tag: i64, text: String }\ncopy struct K { a: i64, b: i64 }\nfn show(s: String) { println(s) }\nfn tot(k: K) -> i64 { k.a + k.b }\nfn bump(mut xs: List[String]) -> usize { xs.push(\"z\".to_string()); 0 }\nfn grow(mut s: String) { s.push_str(\"!\") }\nfn eat(take xs: List[String]) {}\n\nfn main() {\n    var xs = List[String].new()\n    xs.push(\"a\".to_string())\n    var ns = List[i64].new()\n    ns.push(1)\n    var ks = List[K].new()\n    ks.push(K { a: 1, b: 2 })\n    var i: usize = 0\n    eat(take xs)\n    show(xs[0])\n}\n"),
        ("index_idx_uninit_bad", "struct V { tag: i64, text: String }\ncopy struct K { a: i64, b: i64 }\nfn show(s: String) { println(s) }\nfn tot(k: K) -> i64 { k.a + k.b }\nfn bump(mut xs: List[String]) -> usize { xs.push(\"z\".to_string()); 0 }\nfn grow(mut s: String) { s.push_str(\"!\") }\nfn eat(take xs: List[String]) {}\n\nfn main() {\n    var xs = List[String].new()\n    xs.push(\"a\".to_string())\n    var ns = List[i64].new()\n    ns.push(1)\n    var ks = List[K].new()\n    ks.push(K { a: 1, b: 2 })\n    var i: usize = 0\n    var j: usize\n    const k = ns[j]\n    println(\"{k}\")\n}\n"),
        ("index_nested_good", "struct V { tag: i64, text: String }\ncopy struct K { a: i64, b: i64 }\nfn show(s: String) { println(s) }\nfn tot(k: K) -> i64 { k.a + k.b }\nfn bump(mut xs: List[String]) -> usize { xs.push(\"z\".to_string()); 0 }\nfn grow(mut s: String) { s.push_str(\"!\") }\nfn eat(take xs: List[String]) {}\n\nfn main() {\n    var xs = List[String].new()\n    xs.push(\"a\".to_string())\n    var ns = List[i64].new()\n    ns.push(1)\n    var ks = List[K].new()\n    ks.push(K { a: 1, b: 2 })\n    var i: usize = 0\n    var m = List[List[i64]].new()\n    m.push(List[i64].new())\n    m[0].push(1)\n    m[0][0] = 5\n    println(\"{m[0][0]}\")\n}\n"),
        ("index_param_good", "struct V { tag: i64, text: String }\ncopy struct K { a: i64, b: i64 }\nfn show(s: String) { println(s) }\nfn tot(k: K) -> i64 { k.a + k.b }\nfn bump(mut xs: List[String]) -> usize { xs.push(\"z\".to_string()); 0 }\nfn grow(mut s: String) { s.push_str(\"!\") }\nfn eat(take xs: List[String]) {}\n\nstruct S { items: List[i64], names: List[String] }\nfn top(xs: List[i64]) -> i64 { xs[xs.len() - 1] }\nfn bump_last(mut s: S) { s.items[s.items.len() - 1] += 1 }\nfn first(xs: List[String]) -> str { xs[0].as_str() }\nfn main() {\n    var s = S { items: List[i64].new(), names: List[String].new() }\n    s.items.push(1)\n    s.names.push(\"a\".to_string())\n    bump_last(mut s)\n    const f = first(s.names)\n    println(\"{top(s.items)} {f}\")\n}\n"),
        ("index_read_good", "struct V { tag: i64, text: String }\ncopy struct K { a: i64, b: i64 }\nfn show(s: String) { println(s) }\nfn tot(k: K) -> i64 { k.a + k.b }\nfn bump(mut xs: List[String]) -> usize { xs.push(\"z\".to_string()); 0 }\nfn grow(mut s: String) { s.push_str(\"!\") }\nfn eat(take xs: List[String]) {}\n\nfn main() {\n    var xs = List[String].new()\n    xs.push(\"a\".to_string())\n    var ns = List[i64].new()\n    ns.push(1)\n    var ks = List[K].new()\n    ks.push(K { a: 1, b: 2 })\n    var i: usize = 0\n    const n = ns[i] + ns[0]\n    show(xs[i])\n    const t = tot(ks[i])\n    ns[i] = n + t\n    ns[i + 0] += 1\n    xs[0] = \"b\".to_string()\n    grow(mut xs[0])\n    println(\"{n}\")\n}\n"),
        ("index_rhs_moves_bad", "struct V { tag: i64, text: String }\ncopy struct K { a: i64, b: i64 }\nfn show(s: String) { println(s) }\nfn tot(k: K) -> i64 { k.a + k.b }\nfn bump(mut xs: List[String]) -> usize { xs.push(\"z\".to_string()); 0 }\nfn grow(mut s: String) { s.push_str(\"!\") }\nfn eat(take xs: List[String]) {}\n\nfn main() {\n    var xs = List[String].new()\n    xs.push(\"a\".to_string())\n    var ns = List[i64].new()\n    ns.push(1)\n    var ks = List[K].new()\n    ks.push(K { a: 1, b: 2 })\n    var i: usize = 0\n    xs[0] = { eat(take xs); \"q\".to_string() }\n}\n"),
        ("index_rhs_ok_good", "struct V { tag: i64, text: String }\ncopy struct K { a: i64, b: i64 }\nfn show(s: String) { println(s) }\nfn tot(k: K) -> i64 { k.a + k.b }\nfn bump(mut xs: List[String]) -> usize { xs.push(\"z\".to_string()); 0 }\nfn grow(mut s: String) { s.push_str(\"!\") }\nfn eat(take xs: List[String]) {}\n\nfn main() {\n    var xs = List[String].new()\n    xs.push(\"a\".to_string())\n    var ns = List[i64].new()\n    ns.push(1)\n    var ks = List[K].new()\n    ks.push(K { a: 1, b: 2 })\n    var i: usize = 0\n    xs[0] = xs[0].clone()\n}\n"),
        ("index_store_moved_bad", "struct V { tag: i64, text: String }\ncopy struct K { a: i64, b: i64 }\nfn show(s: String) { println(s) }\nfn tot(k: K) -> i64 { k.a + k.b }\nfn bump(mut xs: List[String]) -> usize { xs.push(\"z\".to_string()); 0 }\nfn grow(mut s: String) { s.push_str(\"!\") }\nfn eat(take xs: List[String]) {}\n\nfn main() {\n    var xs = List[String].new()\n    xs.push(\"a\".to_string())\n    var ns = List[i64].new()\n    ns.push(1)\n    var ks = List[K].new()\n    ks.push(K { a: 1, b: 2 })\n    var i: usize = 0\n    eat(take xs)\n    xs[0] = \"b\".to_string()\n}\n"),
        ("index_store_uninit_bad", "struct V { tag: i64, text: String }\ncopy struct K { a: i64, b: i64 }\nfn show(s: String) { println(s) }\nfn tot(k: K) -> i64 { k.a + k.b }\nfn bump(mut xs: List[String]) -> usize { xs.push(\"z\".to_string()); 0 }\nfn grow(mut s: String) { s.push_str(\"!\") }\nfn eat(take xs: List[String]) {}\n\nfn main() {\n    var xs = List[String].new()\n    xs.push(\"a\".to_string())\n    var ns = List[i64].new()\n    ns.push(1)\n    var ks = List[K].new()\n    ks.push(K { a: 1, b: 2 })\n    var i: usize = 0\n    var ys: List[i64]\n    ys[0] = 1\n}\n"),
        ("index_struct_elem_good", "struct V { tag: i64, text: String }\ncopy struct K { a: i64, b: i64 }\nfn show(s: String) { println(s) }\nfn tot(k: K) -> i64 { k.a + k.b }\nfn bump(mut xs: List[String]) -> usize { xs.push(\"z\".to_string()); 0 }\nfn grow(mut s: String) { s.push_str(\"!\") }\nfn eat(take xs: List[String]) {}\n\nfn main() {\n    var xs = List[String].new()\n    xs.push(\"a\".to_string())\n    var ns = List[i64].new()\n    ns.push(1)\n    var ks = List[K].new()\n    ks.push(K { a: 1, b: 2 })\n    var i: usize = 0\n    var vs = List[V].new()\n    vs.push(V { tag: 1, text: \"a\".to_string() })\n    vs[0] = V { tag: 2, text: \"b\".to_string() }\n    show(vs[0].text)\n    vs[0].tag += 1\n    println(\"{vs[0].tag}\")\n}\n"),
        ("index_take_idx_bad", "struct V { tag: i64, text: String }\ncopy struct K { a: i64, b: i64 }\nfn show(s: String) { println(s) }\nfn tot(k: K) -> i64 { k.a + k.b }\nfn bump(mut xs: List[String]) -> usize { xs.push(\"z\".to_string()); 0 }\nfn grow(mut s: String) { s.push_str(\"!\") }\nfn eat(take xs: List[String]) {}\n\nfn main() {\n    var xs = List[String].new()\n    xs.push(\"a\".to_string())\n    var ns = List[i64].new()\n    ns.push(1)\n    var ks = List[K].new()\n    ks.push(K { a: 1, b: 2 })\n    var i: usize = 0\n    ns[{ const j = i; eat(take xs); j }] = 2\n    show(xs[0])\n}\n"),
        ("index_view_after_good", "struct V { tag: i64, text: String }\ncopy struct K { a: i64, b: i64 }\nfn show(s: String) { println(s) }\nfn tot(k: K) -> i64 { k.a + k.b }\nfn bump(mut xs: List[String]) -> usize { xs.push(\"z\".to_string()); 0 }\nfn grow(mut s: String) { s.push_str(\"!\") }\nfn eat(take xs: List[String]) {}\n\nfn main() {\n    var xs = List[String].new()\n    xs.push(\"a\".to_string())\n    var ns = List[i64].new()\n    ns.push(1)\n    var ks = List[K].new()\n    ks.push(K { a: 1, b: 2 })\n    var i: usize = 0\n    const v = xs[i].as_str()\n    println(v)\n    xs.push(\"c\".to_string())\n}\n"),
        ("index_view_live_bad", "struct V { tag: i64, text: String }\ncopy struct K { a: i64, b: i64 }\nfn show(s: String) { println(s) }\nfn tot(k: K) -> i64 { k.a + k.b }\nfn bump(mut xs: List[String]) -> usize { xs.push(\"z\".to_string()); 0 }\nfn grow(mut s: String) { s.push_str(\"!\") }\nfn eat(take xs: List[String]) {}\n\nfn main() {\n    var xs = List[String].new()\n    xs.push(\"a\".to_string())\n    var ns = List[i64].new()\n    ns.push(1)\n    var ks = List[K].new()\n    ks.push(K { a: 1, b: 2 })\n    var i: usize = 0\n    const v = xs[i].as_str()\n    xs.push(\"c\".to_string())\n    println(v)\n}\n"),
    ] {
        let out = oc(name, source);
        let want = if name.ends_with("_bad") { "false" } else { "true" };
        assert_eq!(verdict(&out), want, "{name}: {}", String::from_utf8_lossy(&out.stderr));
        assert_eq!(check(name).status.success(), want == "true", "{name}: check disagrees");
    }
}

/// An element lent while a later argument writes the list through
/// control flow must remain protected; `check` gives E0603.
#[test]
fn index_write_in_later_argument_is_rejected() {
    let name = "index_arr_assign_bad";
    let out = oc(name, "fn f(a: [i64; 2], n: i64) {}\nfn h(mut xs: List[[i64; 2]]) {\n    f(xs[0], { xs[0][0] = 1; 0 })\n}\nfn main() {}\n");
    assert_eq!(verdict(&out), "false");
    assert!(!check(name).status.success());
}

/// Closures (oc_closure): each capture is a name from the definition to
/// the last call, shared or (for a `mut` capture) a writer, and each call
/// is built inline, the writers released around the body. Each program is
/// decided as `check` decides it.
#[test]
fn closure_pairs() {
    for (name, source) in [
        ("closure_arg_ok_good", "fn eat(take s: String) {}\nfn see(s: String) {}\nfn main() {\n    var s = \"a\".to_string()\n    var t = \"b\".to_string()\n    var n = 0\n    const f = (x: String) => { s.push_str(x.as_str()) }\n    f(t)\n    f(t)\n    see(t)\n}\n"),
        ("closure_arg_overlap_bad", "fn eat(take s: String) {}\nfn see(s: String) {}\nfn main() {\n    var s = \"a\".to_string()\n    var t = \"b\".to_string()\n    var n = 0\n    const f = (x: String) => { s.push_str(\"d\") }\n    f(s)\n}\n"),
        ("closure_cond_bad", "fn eat(take s: String) {}\nfn see(s: String) {}\nfn main() {\n    var s = \"a\".to_string()\n    var t = \"b\".to_string()\n    var n = 0\n    const f = () => { s.push_str(\"d\") }\n    if n > 0 {\n        see(s)\n    }\n    f()\n}\n"),
        ("closure_loop_good", "fn eat(take s: String) {}\nfn see(s: String) {}\nfn main() {\n    var s = \"a\".to_string()\n    var t = \"b\".to_string()\n    var n = 0\n    const f = () => { s.push_str(\"d\") }\n    while n < 3 {\n        f()\n        n += 1\n    }\n    println(s)\n}\n"),
        ("closure_nested_good", "fn eat(take s: String) {}\nfn see(s: String) {}\nfn main() {\n    var s = \"a\".to_string()\n    var t = \"b\".to_string()\n    var n = 0\n    const f = () => {\n        var k = 0\n        while k < 2 {\n            s.push_str(\"x\")\n            k += 1\n        }\n        k\n    }\n    n = f()\n    see(s)\n}\n"),
        ("closure_nested_args_good", "fn main() {\n    const f = (x: i64, y: i64) => { x + y }\n    const z = f(1, f(2, 3))\n    println(\"{z}\")\n}\n"),
        ("closure_read_after_good", "fn eat(take s: String) {}\nfn see(s: String) {}\nfn main() {\n    var s = \"a\".to_string()\n    var t = \"b\".to_string()\n    var n = 0\n    const f = () => { s.push_str(\"d\") }\n    f()\n    see(s)\n}\n"),
        ("closure_read_live_bad", "fn eat(take s: String) {}\nfn see(s: String) {}\nfn main() {\n    var s = \"a\".to_string()\n    var t = \"b\".to_string()\n    var n = 0\n    const f = () => { s.push_str(\"d\") }\n    see(s)\n    f()\n}\n"),
        ("closure_shared_read_good", "fn eat(take s: String) {}\nfn see(s: String) {}\nfn main() {\n    var s = \"a\".to_string()\n    var t = \"b\".to_string()\n    var n = 0\n    const f = () => { see(s) }\n    see(s)\n    f()\n    s.push_str(\"x\")\n}\n"),
        ("closure_shared_write_bad", "fn eat(take s: String) {}\nfn see(s: String) {}\nfn main() {\n    var s = \"a\".to_string()\n    var t = \"b\".to_string()\n    var n = 0\n    const f = () => { see(s) }\n    s.push_str(\"x\")\n    f()\n}\n"),
        ("closure_value_good", "fn eat(take s: String) {}\nfn see(s: String) {}\nfn main() {\n    var s = \"a\".to_string()\n    var t = \"b\".to_string()\n    var n = 0\n    const f = (k: i64) => { k + n }\n    const r = f(2)\n    n = r + f(3)\n    println(\"{n}\")\n}\n"),
        ("closure_wlive_bad", "fn main() {\n    var s = \"a\".to_string()\n    const f = () => { s.push_str(\"d\") }\n    s.push_str(\"x\")\n    f()\n}\n"),
    ] {
        let out = oc(name, source);
        let want = if name.ends_with("_bad") { "false" } else { "true" };
        assert_eq!(verdict(&out), want, "{name}: {}", String::from_utf8_lossy(&out.stderr));
        assert_eq!(check(name).status.success(), want == "true", "{name}: check disagrees");
    }
}

/// Moves the source forbids around closures are refused (status 3): of
/// a captured local or a closure's parameter anywhere in the function
/// (the source freezes them once the closure is defined), a closure never
/// called (its body would never be checked), and a lent argument followed
/// by one that does something. Each program is rejected by `check`.
#[test]
fn closure_moves_are_refused() {
    for (name, source) in [
        ("closure_body_move_bad", "fn eat(take s: String) {}\nfn see(s: String) {}\nfn main() {\n    var s = \"a\".to_string()\n    var t = \"b\".to_string()\n    var n = 0\n    const f = () => { eat(take s) }\n    f()\n    f()\n}\n"),
        ("closure_cap_move1_bad", "fn main() {\n    var s = \"a\".to_string()\n    const f = () => { s }\n    s = f()\n}\n"),
        ("closure_cap_restore_bad", "fn main() {\n    var s = \"a\".to_string()\n    const f = () => {\n        const old = s\n        s = old\n    }\n    f()\n    f()\n}\n"),
        ("closure_eat_once_bad", "fn eat(take s: String) {}\nfn main() {\n    var s = \"a\".to_string()\n    const f = () => { eat(take s) }\n    f()\n}\n"),
        ("closure_later_arg_bad", "fn change(mut s: String) -> i64 {\n    s.push_str(\"d\")\n    1\n}\nfn main() {\n    var s = \"a\".to_string()\n    const f = (x: String, n: i64) => { println(x) }\n    f(s, change(mut s))\n}\n"),
        ("closure_move_live_bad", "fn eat(take s: String) {}\nfn see(s: String) {}\nfn main() {\n    var s = \"a\".to_string()\n    var t = \"b\".to_string()\n    var n = 0\n    const f = () => { see(s) }\n    eat(take s)\n    f()\n}\n"),
        ("closure_param_move_bad", "fn main() {\n    var s = \"a\".to_string()\n    const f = (x: String) => { x }\n    const t = f(s)\n}\n"),
        ("closure_post_move_bad", "fn main() {\n    var s = \"a\".to_string()\n    const f = () => { s.push_str(\"d\") }\n    f()\n    const t = s\n}\n"),
        ("closure_uncalled_bad", "fn eat(take s: String) {}\nfn see(s: String) {}\nfn main() {\n    var s = \"a\".to_string()\n    var t = \"b\".to_string()\n    var n = 0\n    const f = () => { eat(take s) }\n    see(s)\n}\n"),
    ] {
        let out = oc(name, source);
        assert_eq!(out.status.code(), Some(3), "{name}: {}", String::from_utf8_lossy(&out.stderr));
        assert!(!check(name).status.success(), "{name}: check accepts it");
    }
}

/// `defer` (oc_defer): a deferred block is built as code on every exit
/// of its block (its end, `break`, `continue`, `return`), after the
/// block's or the returned value is computed, later defers first. Each
/// program is decided as `check` decides it.
#[test]
fn defer_pairs() {
    for (name, source) in [
        ("defer_dc_good", "fn work(mut log: List[String], name: String) -> i64 {\n    defer { log.push(\"done\".to_string()) }\n    const v = name.as_str()\n    log.push(v.to_string())\n    v.len() as! i64\n}\n\nfn main() {\n    var log = List[String].new()\n    const n = \"n\".to_string()\n    const k = work(mut log, n)\n    println(\"{k} {log.len()}\")\n}\n"),
        ("defer_end_good", "fn eat(take s: String) {}\nfn see(s: String) {}\nfn grow(mut s: String) { s.push_str(\"!\") }\nfn main() {\n    var s = \"a\".to_string()\n    defer { see(s) }\n    grow(mut s)\n}\n"),
        ("defer_jump_break_good", "fn main() {\n    var n: i64\n    var k = 0\n    loop {\n        defer { n = 1 }\n        if k == 1 {\n            break\n        }\n        k += 1\n    }\n    println(\"{n}\")\n}\n"),
        ("defer_jump_cont_good", "fn main() {\n    var s = \"a\".to_string()\n    for i in 0..2 {\n        defer { s = \"x\".to_string() }\n        const y = s\n        if i == 0 {\n            continue\n        }\n    }\n}\n"),
        ("defer_jump_move_break_bad", "fn eat(take s: String) {}\nfn main() {\n    var s = \"a\".to_string()\n    var k = 0\n    loop {\n        s = \"b\".to_string()\n        defer { eat(take s) }\n        if k == 1 {\n            break\n        }\n        k += 1\n    }\n    println(s)\n}\n"),
        ("defer_jump_move_cont_bad", "fn eat(take s: String) {}\nfn main() {\n    var s = \"a\".to_string()\n    for i in 0..2 {\n        {\n            defer { eat(take s) }\n            if i == 0 {\n                continue\n            }\n        }\n        s = \"b\".to_string()\n    }\n}\n"),
        ("defer_jump_outer_good", "fn eat(take s: String) {}\nfn main() {\n    var s = \"a\".to_string()\n    var k = 0\n    defer { eat(take s) }\n    loop {\n        defer { println(s) }\n        if k == 1 {\n            break\n        }\n        k += 1\n    }\n    println(s)\n}\n"),
        ("defer_jump_read_moved_bad", "fn eat(take s: String) {}\nfn see(s: String) {}\nfn grow(mut s: String) { s.push_str(\"!\") }\nfn main() {\n    var s = \"a\".to_string()\n    var n = 0\n    while n < 3 {\n        defer { see(s) }\n        if n == 1 {\n            eat(take s)\n            break\n        }\n        n = n + 1\n    }\n}\n"),
        ("defer_moved_bad", "fn eat(take s: String) {}\nfn see(s: String) {}\nfn grow(mut s: String) { s.push_str(\"!\") }\nfn main() {\n    var s = \"a\".to_string()\n    defer { see(s) }\n    eat(take s)\n}\n"),
        ("defer_moved_ret_bad", "fn eat(take s: String) {}\nfn see(s: String) {}\nfn grow(mut s: String) { s.push_str(\"!\") }\nfn f(c: bool) -> i64 {\n    var s = \"a\".to_string()\n    defer { see(s) }\n    if c {\n        eat(take s)\n        return 1\n    }\n    2\n}\nfn main() { println(\"{f(true)}\") }\n"),
        ("defer_nested_good", "fn eat(take s: String) {}\nfn see(s: String) {}\nfn grow(mut s: String) { s.push_str(\"!\") }\nfn main() {\n    var s = \"a\".to_string()\n    {\n        defer { grow(mut s) }\n        see(s)\n    }\n    eat(take s)\n}\n"),
        ("defer_order_bad", "fn eat(take s: String) {}\nfn see(s: String) {}\nfn grow(mut s: String) { s.push_str(\"!\") }\nfn main() {\n    var s = \"a\".to_string()\n    defer { see(s) }\n    defer { eat(take s) }\n}\n"),
        ("defer_order_good", "fn eat(take s: String) {}\nfn see(s: String) {}\nfn grow(mut s: String) { s.push_str(\"!\") }\nfn main() {\n    var s = \"a\".to_string()\n    defer { eat(take s) }\n    defer { see(s) }\n}\n"),
        ("defer_reinit_ret_good", "fn eat(take s: String) {}\nfn see(s: String) {}\nfn grow(mut s: String) { s.push_str(\"!\") }\nfn f(c: bool) -> i64 {\n    var s = \"a\".to_string()\n    defer { see(s) }\n    if c {\n        eat(take s)\n        s = \"b\".to_string()\n        return 1\n    }\n    2\n}\nfn main() { println(\"{f(true)}\") }\n"),
        ("defer_ret_value_bad", "fn eat(take s: String) {}\nfn see(s: String) {}\nfn grow(mut s: String) { s.push_str(\"!\") }\nfn f() -> String {\n    var s = \"a\".to_string()\n    defer { see(s) }\n    s\n}\nfn main() { see(f()) }\n"),
        ("defer_ret_value_good", "fn eat(take s: String) {}\nfn see(s: String) {}\nfn grow(mut s: String) { s.push_str(\"!\") }\nfn f() -> String {\n    var s = \"a\".to_string()\n    defer { see(s) }\n    s.clone()\n}\nfn main() { see(f()) }\n"),
        ("defer_twice_moved_bad", "fn eat(take s: String) {}\nfn see(s: String) {}\nfn grow(mut s: String) { s.push_str(\"!\") }\nfn main() {\n    var s = \"a\".to_string()\n    defer { eat(take s) }\n    var n = 0\n    while n < 2 {\n        n = n + 1\n    }\n    eat(take s)\n}\n"),
        ("defer_value_block_bad", "fn eat(take s: String) {}\nfn see(s: String) {}\nfn grow(mut s: String) { s.push_str(\"!\") }\nfn main() {\n    var x: String\n    x = {\n        defer { see(x) }\n        \"a\".to_string()\n    }\n}\n"),
        ("defer_view_bad", "fn eat(take s: String) {}\nfn see(s: String) {}\nfn grow(mut s: String) { s.push_str(\"!\") }\nfn main() {\n    var s = \"a\".to_string()\n    const v = s.as_str()\n    defer { println(v) }\n    grow(mut s)\n}\n"),
        ("defer_view_good", "fn eat(take s: String) {}\nfn see(s: String) {}\nfn grow(mut s: String) { s.push_str(\"!\") }\nfn main() {\n    var s = \"a\".to_string()\n    grow(mut s)\n    const v = s.as_str()\n    defer { println(v) }\n}\n"),
    ] {
        let out = oc(name, source);
        let want = if name.ends_with("_bad") { "false" } else { "true" };
        assert_eq!(verdict(&out), want, "{name}: {}", String::from_utf8_lossy(&out.stderr));
        assert_eq!(check(name).status.success(), want == "true", "{name}: check disagrees");
    }
}

/// Where a block's end is not reached, its defers are also checked in the
/// state where they were registered, on a path that stops
/// (oc_defer.registered), as well as on every exit that runs them. Each
/// program is decided as `check` decides it.
#[test]
fn defer_unreached_end_pairs() {
    for (name, source) in [
        ("defer_unended_return_good", "fn eat(take s: String) {}\nfn see(s: String) {}\nfn grow(mut s: String) { s.push_str(\"!\") }\nfn f(c: bool) -> i64 {\n    var s = \"a\".to_string()\n    defer { see(s) }\n    grow(mut s)\n    return 1\n}\nfn main() { println(\"{f(true)}\") }\n"),
        ("defer_unended_return_moved_bad", "fn eat(take s: String) {}\nfn see(s: String) {}\nfn grow(mut s: String) { s.push_str(\"!\") }\nfn f(c: bool) -> i64 {\n    var s = \"a\".to_string()\n    defer { see(s) }\n    eat(take s)\n    return 1\n}\nfn main() { println(\"{f(true)}\") }\n"),
        ("defer_unended_return_reinit_good", "fn eat(take s: String) {}\nfn see(s: String) {}\nfn grow(mut s: String) { s.push_str(\"!\") }\nfn f(c: bool) -> i64 {\n    var s = \"a\".to_string()\n    defer { see(s) }\n    eat(take s)\n    s = \"b\".to_string()\n    return 1\n}\nfn main() { println(\"{f(true)}\") }\n"),
        ("defer_unended_return_registered_unset_bad", "fn eat(take s: String) {}\nfn see(s: String) {}\nfn grow(mut s: String) { s.push_str(\"!\") }\nfn f(c: bool) -> i64 {\n    var s: String\n    defer { see(s) }\n    s = \"b\".to_string()\n    return 1\n}\nfn main() { println(\"{f(true)}\") }\n"),
        ("defer_unended_return_both_arms_good", "fn eat(take s: String) {}\nfn see(s: String) {}\nfn grow(mut s: String) { s.push_str(\"!\") }\nfn f(c: bool) -> i64 {\n    var s = \"a\".to_string()\n    defer { see(s) }\n    if c { return 1 } else { return 2 }\n}\nfn main() { println(\"{f(true)}\") }\n"),
        ("defer_unended_return_one_arm_moved_bad", "fn eat(take s: String) {}\nfn see(s: String) {}\nfn grow(mut s: String) { s.push_str(\"!\") }\nfn f(c: bool) -> i64 {\n    var s = \"a\".to_string()\n    defer { see(s) }\n    if c { eat(take s); return 1 } else { return 2 }\n}\nfn main() { println(\"{f(true)}\") }\n"),
        ("defer_unended_return_defer_moves_good", "fn eat(take s: String) {}\nfn see(s: String) {}\nfn grow(mut s: String) { s.push_str(\"!\") }\nfn f(c: bool) -> i64 {\n    var s = \"a\".to_string()\n    defer { eat(take s) }\n    see(s)\n    return 1\n}\nfn main() { println(\"{f(true)}\") }\n"),
        ("defer_unended_return_defers_order_good", "fn eat(take s: String) {}\nfn see(s: String) {}\nfn grow(mut s: String) { s.push_str(\"!\") }\nfn f(c: bool) -> i64 {\n    var s = \"a\".to_string()\n    defer { eat(take s) }\n    defer { see(s) }\n    return 1\n}\nfn main() { println(\"{f(true)}\") }\n"),
        ("defer_unended_return_defers_order_bad", "fn eat(take s: String) {}\nfn see(s: String) {}\nfn grow(mut s: String) { s.push_str(\"!\") }\nfn f(c: bool) -> i64 {\n    var s = \"a\".to_string()\n    defer { see(s) }\n    defer { eat(take s) }\n    return 1\n}\nfn main() { println(\"{f(true)}\") }\n"),
        ("defer_unended_return_view_good", "fn eat(take s: String) {}\nfn see(s: String) {}\nfn grow(mut s: String) { s.push_str(\"!\") }\nfn f(c: bool) -> i64 {\n    var s = \"a\".to_string()\n    grow(mut s)\n    const v = s.as_str()\n    defer { println(v) }\n    return 1\n}\nfn main() { println(\"{f(true)}\") }\n"),
        ("defer_unended_return_view_bad", "fn eat(take s: String) {}\nfn see(s: String) {}\nfn grow(mut s: String) { s.push_str(\"!\") }\nfn f(c: bool) -> i64 {\n    var s = \"a\".to_string()\n    const v = s.as_str()\n    defer { println(v) }\n    grow(mut s)\n    return 1\n}\nfn main() { println(\"{f(true)}\") }\n"),
        ("defer_unended_break_good", "fn eat(take s: String) {}\nfn see(s: String) {}\nfn grow(mut s: String) { s.push_str(\"!\") }\nfn f(c: bool) -> i64 {\n    var s = \"a\".to_string()\n    loop {\n        defer { see(s) }\n        grow(mut s)\n        break\n    }\n    1\n}\nfn main() { println(\"{f(true)}\") }\n"),
        ("defer_unended_break_moved_bad", "fn eat(take s: String) {}\nfn see(s: String) {}\nfn grow(mut s: String) { s.push_str(\"!\") }\nfn f(c: bool) -> i64 {\n    var s = \"a\".to_string()\n    loop {\n        defer { see(s) }\n        eat(take s)\n        break\n    }\n    1\n}\nfn main() { println(\"{f(true)}\") }\n"),
        ("defer_unended_continue_good", "fn eat(take s: String) {}\nfn see(s: String) {}\nfn grow(mut s: String) { s.push_str(\"!\") }\nfn f(c: bool) -> i64 {\n    var s = \"a\".to_string()\n    for i in 0..2 {\n        defer { s = \"x\".to_string() }\n        eat(take s)\n        continue\n    }\n    1\n}\nfn main() { println(\"{f(true)}\") }\n"),
        ("defer_unended_continue_moved_bad", "fn eat(take s: String) {}\nfn see(s: String) {}\nfn grow(mut s: String) { s.push_str(\"!\") }\nfn f(c: bool) -> i64 {\n    var s = \"a\".to_string()\n    for i in 0..2 {\n        defer { eat(take s) }\n        continue\n    }\n    1\n}\nfn main() { println(\"{f(true)}\") }\n"),
        ("defer_unended_panic_good", "fn eat(take s: String) {}\nfn see(s: String) {}\nfn grow(mut s: String) { s.push_str(\"!\") }\nfn f(c: bool) -> i64 {\n    var s = \"a\".to_string()\n    defer { see(s) }\n    panic(\"stop\")\n}\nfn main() { println(\"{f(true)}\") }\n"),
        ("defer_unended_panic_moved_after_good", "fn eat(take s: String) {}\nfn see(s: String) {}\nfn grow(mut s: String) { s.push_str(\"!\") }\nfn f(c: bool) -> i64 {\n    var s = \"a\".to_string()\n    defer { see(s) }\n    eat(take s)\n    panic(\"stop\")\n}\nfn main() { println(\"{f(true)}\") }\n"),
        ("defer_unended_panic_registered_unset_bad", "fn eat(take s: String) {}\nfn see(s: String) {}\nfn grow(mut s: String) { s.push_str(\"!\") }\nfn f(c: bool) -> i64 {\n    var s: String\n    defer { see(s) }\n    s = \"b\".to_string()\n    panic(\"stop\")\n}\nfn main() { println(\"{f(true)}\") }\n"),
        ("defer_unended_panic_registered_moved_bad", "fn eat(take s: String) {}\nfn see(s: String) {}\nfn grow(mut s: String) { s.push_str(\"!\") }\nfn f(c: bool) -> i64 {\n    var s = \"a\".to_string()\n    eat(take s)\n    defer { see(s) }\n    panic(\"stop\")\n}\nfn main() { println(\"{f(true)}\") }\n"),
        ("defer_unended_nested_good", "fn eat(take s: String) {}\nfn see(s: String) {}\nfn grow(mut s: String) { s.push_str(\"!\") }\nfn f(c: bool) -> i64 {\n    var s = \"a\".to_string()\n    defer { see(s) }\n    {\n        defer { grow(mut s) }\n        return 1\n    }\n}\nfn main() { println(\"{f(true)}\") }\n"),
        ("defer_unended_nested_moved_bad", "fn eat(take s: String) {}\nfn see(s: String) {}\nfn grow(mut s: String) { s.push_str(\"!\") }\nfn f(c: bool) -> i64 {\n    var s = \"a\".to_string()\n    defer { see(s) }\n    {\n        defer { eat(take s) }\n        return 1\n    }\n}\nfn main() { println(\"{f(true)}\") }\n"),
        ("defer_unended_in_defer_good", "fn eat(take s: String) {}\nfn see(s: String) {}\nfn grow(mut s: String) { s.push_str(\"!\") }\nfn f(c: bool) -> i64 {\n    var s = \"a\".to_string()\n    defer {\n        loop {\n            defer { see(s) }\n            break\n        }\n    }\n    return 1\n}\nfn main() { println(\"{f(true)}\") }\n"),
        ("defer_unended_in_defer_unset_bad", "fn eat(take s: String) {}\nfn see(s: String) {}\nfn grow(mut s: String) { s.push_str(\"!\") }\nfn f(c: bool) -> i64 {\n    var s = \"a\".to_string()\n    defer {\n        var t: String\n        loop {\n            defer { see(t) }\n            t = \"b\".to_string()\n            break\n        }\n    }\n    return 1\n}\nfn main() { println(\"{f(true)}\") }\n"),
        ("defer_unended_main_loop_bad", "fn main() {\n    var s: String\n    defer { println(s) }\n    loop {};\n}\n"),
        ("defer_unended_main_return_bad", "fn main() {\n    var s: String\n    defer { println(s) }\n    s = \"b\".to_string()\n    return;\n}\n"),
    ] {
        let out = oc(name, source);
        let want = if name.ends_with("_bad") { "false" } else { "true" };
        assert_eq!(verdict(&out), want, "{name}: {}", String::from_utf8_lossy(&out.stderr));
        assert_eq!(check(name).status.success(), want == "true", "{name}: check disagrees");
    }
}

/// Where the source checks a defer in more states than the runs the MIR
/// builds, the MIR refuses (status 3): a defer that does not finish, one
/// registered where no path reaches, code after a call that never returns, a closure body
/// that never finishes, a `&&` or `||` whose right side never finishes,
/// a deferred `match` whose guard moves a value ([own.move]),
/// and an expression of type `Never` whose lowering finishes (an empty
/// `match`). Each program is rejected by `check`.
#[test]
fn defer_unbuilt_checks_are_refused() {
    for (name, source) in [
        ("defer_jump_guard_bad", "fn eat(take s: String) { println(\"ate {s}\") }\nfn main() {\n    var s = \"original long enough string for heap storage\".to_string()\n    var k = 0\n    loop {\n        defer {\n            s = \"replacement long enough string for heap storage\".to_string()\n            match 1 {\n                1 if { eat(take s); false } => { s = \"guard true\".to_string() },\n                _ => {},\n            }\n        }\n        eat(take s)\n        if k == 0 { break }\n        k += 1\n    }\n    println(s)\n}\n"),
        ("defer_ref_and_return", "fn test(c: bool) {\n    var n: i64\n    defer { println(\"{n}\") }\n    n = 1\n    if c && { return } {} else { return };\n}\nfn main() { test(false) }\n"),
        ("defer_ref_clo_loop", "fn main() {\n    var s = \"a\".to_string()\n    defer { println(s) }\n    const f: fn() = () => loop {}\n    if true { const y = s; f(); }\n}\n"),
        ("defer_ref_clo_never", "fn stop() -> Never { loop {} }\nfn main() {\n    var n: i64\n    defer { println(\"{n}\") }\n    const f: fn() = () => stop()\n    if true { f(); return; } else { n = 1 }\n}\n"),
        ("defer_ref_dead_defer", "fn eat(take s: String) {}\nfn main() {\n    var s = \"a\".to_string()\n    const f = () => { eat(take s) }\n    return\n    defer { f() }\n}\n"),
        ("defer_ref_defer_loop", "fn main() {\n    var s: String\n    defer { println(s) }\n    defer { loop {} }\n}\n"),
        ("defer_ref_empty_match", "enum Void {}\n\nfn f(x: Void) {\n    var n: i64\n    defer { println(\"{n}\") }\n    n = 1\n    match x {};\n}\n\nfn main() {}\n"),
        ("defer_ref_empty_match_defer", "enum Void {}\n\nfn f(x: Void) {\n    var n: i64\n    defer { println(\"{n}\") }\n    defer { n = 1; match x {}; }\n}\n\nfn main() {}\n"),
        ("defer_ref_empty_match_or", "enum Void {}\n\nfn f(x: Void, c: bool) {\n    var n: i64\n    defer { println(\"{n}\") }\n    n = 1\n    while c || (match x {}) {};\n}\n\nfn main() {}\n"),
        ("defer_ref_empty_view", "enum Void {}\n\nfn f(x: Void) {\n    var n: i64\n    defer { println(\"{n}\") }\n    n = 1\n    const v: str = match x {}\n}\n\nfn main() {}\n"),
        ("defer_ref_empty_view_defer", "enum Void {}\n\nfn f(x: Void) {\n    var n: i64\n    defer { println(\"{n}\") }\n    defer { n = 1; const v: str = match x {} }\n}\n\nfn main() {}\n"),
        ("defer_ref_empty_view_loop", "enum Void {}\n\nfn f(x: Void) {\n    var n: i64\n    defer { println(\"{n}\") }\n    n = 1\n    loop {\n        const v: str = match x {}\n        break\n    };\n}\n\nfn main() {}\n"),
        ("defer_ref_never_call", "fn stop() -> Never { loop {} }\nfn main() {\n    var s: String\n    defer { println(s) }\n    stop();\n    s = \"b\".to_string()\n}\n"),
        ("defer_ref_or_loop", "fn test(c: bool) {\n    var n: i64\n    defer { println(\"{n}\") }\n    defer { n = 1; while c || loop {} {} }\n}\nfn main() { test(true) }\n"),
    ] {
        let out = oc(name, source);
        assert_eq!(out.status.code(), Some(3), "{name}: {}", String::from_utf8_lossy(&out.stderr));
        assert!(!check(name).status.success(), "{name}: check accepts it");
    }
}

/// Parts of the view a call returns, read or lent through the call's loan
/// for the statement (`pick(p, 0).tag`, `see(pick(p, 0).name)`), and
/// assignments to a part of a local, which lend the whole local for a
/// moment between the value and the store, so the local must hold all of
/// its value. Each program is decided as `check` decides it.
#[test]
fn view_part_pairs() {
    for (name, source) in [
        ("vr_later_write_good", "struct Node { tag: i64, name: String }\nstruct Pool { head: Node, other: Node }\nfn pick(p: Pool, i: usize) -> ref Node { p.head }\nfn tag(p: Pool) -> ref i64 { p.head.tag }\nfn bump(mut p: Pool) -> usize { p.head.tag += 1; 0 }\nfn main() {\n    var p = Pool { head: Node { tag: 1, name: \"a\".to_string() }, other: Node { tag: 2, name: \"b\".to_string() } }\n    const n = pick(p, 0).tag + bump(mut p) as! i64\n    println(\"{n}\")\n}\n"),
        ("vr_lend_good", "struct Node { tag: i64, name: String }\nstruct Pool { head: Node, other: Node }\nfn pick(p: Pool, i: usize) -> ref Node { p.head }\nfn tag_of(n: Node) -> i64 { n.tag }\nfn see(s: String, k: i64) {}\nfn bump(mut p: Pool) -> i64 { p.head.tag += 1; 0 }\nfn mkp() -> Pool { Pool { head: Node { tag: 1, name: \"a\".to_string() }, other: Node { tag: 2, name: \"b\".to_string() } } }\nfn main() {\n    var p = mkp()\n    const t = tag_of(pick(p, 1))\n    see(pick(p, 0).name, 1)\n    bump(mut p)\n    println(\"{t}\")\n}\n"),
        ("vr_moved_bad", "struct Node { tag: i64, name: String }\nstruct Pool { head: Node, other: Node }\nfn pick(p: Pool, i: usize) -> ref Node { p.head }\nfn tag(p: Pool) -> ref i64 { p.head.tag }\nfn bump(mut p: Pool) -> usize { p.head.tag += 1; 0 }\nfn eat(take p: Pool) {}\nfn main() {\n    var p = Pool { head: Node { tag: 1, name: \"a\".to_string() }, other: Node { tag: 2, name: \"b\".to_string() } }\n    eat(take p)\n    const t = pick(p, 0).tag\n}\n"),
        ("vr_part_good", "struct P { x: i64, s: String }\nfn eat(take p: P) {}\nfn give(take p: P) -> i64 { 1 }\nfn mk() -> P { P { x: 1, s: \"a\".to_string() } }\nfn main() {\n    var p = mk()\n    p.x = 2\n    p.x += 3\n    p.s = \"b\".to_string()\n    println(\"{p.x}\")\n}\n"),
        ("vr_part_compound_moved_bad", "struct P { x: i64, s: String }\nfn eat(take p: P) {}\nfn give(take p: P) -> i64 { 1 }\nfn mk() -> P { P { x: 1, s: \"a\".to_string() } }\nfn main() {\n    var p = mk()\n    eat(take p)\n    p.x += 2\n}\n"),
        ("vr_part_moved_bad", "struct P { x: i64, s: String }\nfn eat(take p: P) {}\nfn give(take p: P) -> i64 { 1 }\nfn mk() -> P { P { x: 1, s: \"a\".to_string() } }\nfn main() {\n    var p = mk()\n    eat(take p)\n    p.x = 2\n}\n"),
        ("vr_part_uninit_bad", "struct P { x: i64, s: String }\nfn eat(take p: P) {}\nfn give(take p: P) -> i64 { 1 }\nfn mk() -> P { P { x: 1, s: \"a\".to_string() } }\nfn main() {\n    var p: P\n    p.x = 2\n}\n"),
        ("vr_part_value_moves_bad", "struct P { x: i64, s: String }\nfn eat(take p: P) {}\nfn give(take p: P) -> i64 { 1 }\nfn mk() -> P { P { x: 1, s: \"a\".to_string() } }\nfn main() {\n    var p = mk()\n    p.x = give(take p)\n}\n"),
        ("vr_print_deref_good", "struct Node { tag: i64, name: String }\nstruct Pool { head: Node, other: Node }\nfn pick(p: Pool, i: usize) -> ref Node { p.head }\nfn tag(p: Pool) -> ref i64 { p.head.tag }\nfn bump(mut p: Pool) -> usize { p.head.tag += 1; 0 }\nfn main() {\n    const p = Pool { head: Node { tag: 1, name: \"a\".to_string() }, other: Node { tag: 2, name: \"b\".to_string() } }\n    println(\"{tag(p)}\")\n}\n"),
        ("vr_read_good", "struct Node { tag: i64, name: String }\nstruct Pool { head: Node, other: Node }\nfn pick(p: Pool, i: usize) -> ref Node { p.head }\nfn tag(p: Pool) -> ref i64 { p.head.tag }\nfn bump(mut p: Pool) -> usize { p.head.tag += 1; 0 }\nfn main() {\n    var p = Pool { head: Node { tag: 1, name: \"a\".to_string() }, other: Node { tag: 2, name: \"b\".to_string() } }\n    const t = pick(p, 0).tag\n    bump(mut p)\n    println(\"{tag(p)} {pick(p, 1).tag}\")\n}\n"),
        ("vr_temp_arg_good", "struct Node { tag: i64, name: String }\nstruct Pool { head: Node, other: Node }\nfn pick(p: Pool, i: usize) -> ref Node { p.head }\nfn tag(p: Pool) -> ref i64 { p.head.tag }\nfn bump(mut p: Pool) -> usize { p.head.tag += 1; 0 }\nfn mk() -> Pool { Pool { head: Node { tag: 1, name: \"a\".to_string() }, other: Node { tag: 2, name: \"b\".to_string() } } }\nfn main() {\n    const t = pick(mk(), 0).tag\n    println(\"{t}\")\n}\n"),
    ] {
        let out = oc(name, source);
        let want = if name.ends_with("_bad") { "false" } else { "true" };
        assert_eq!(verdict(&out), want, "{name}: {}", String::from_utf8_lossy(&out.stderr));
        assert_eq!(check(name).status.success(), want == "true", "{name}: check disagrees");
    }
}

/// A part of a returned view lent to a call stays borrowed while a later
/// argument runs: a later `mut` loan of the origin is rejected. `check`
/// accepts it (#217).
#[test]
fn view_part_lent_across_a_later_argument_is_rejected() {
    let out = oc("vr_lend_later_bad", "struct Node { tag: i64, name: String }\nstruct Pool { head: Node, other: Node }\nfn pick(p: Pool, i: usize) -> ref Node { p.head }\nfn tag_of(n: Node) -> i64 { n.tag }\nfn see(s: String, k: i64) {}\nfn bump(mut p: Pool) -> i64 { p.head.tag += 1; 0 }\nfn mkp() -> Pool { Pool { head: Node { tag: 1, name: \"a\".to_string() }, other: Node { tag: 2, name: \"b\".to_string() } } }\nfn main() {\n    var p = mkp()\n    see(pick(p, 0).name, bump(mut p))\n}\n");
    assert_eq!(verdict(&out), "false", "{}", String::from_utf8_lossy(&out.stderr));
}

/// The source takes a field of a non-copy field of a returned view, and a
/// non-place `is` scrutinee, as a move out of the view (E0530); the MIR
/// refuses both (status 3). Each program is rejected by `check`.
#[test]
fn view_part_moves_are_refused() {
    for (name, source) in [
        ("vr_ref_if_is_part", "struct N { tag: i64, name: String }\nstruct P { n: N }\nenum E { A(String), B }\nstruct Q { e: E }\nfn get(p: P) -> ref P { p }\nfn getq(q: Q) -> ref Q { q }\nfn see(s: String) {}\nfn main() {\n    const q = Q { e: E.B }\n    if getq(q).e is E.B {\n        println(\"y\")\n    }\n}\n"),
        ("vr_ref_is_part", "struct N { tag: i64, name: String }\nstruct P { n: N }\nenum E { A(String), B }\nstruct Q { e: E }\nfn get(p: P) -> ref P { p }\nfn getq(q: Q) -> ref Q { q }\nfn see(s: String) {}\nfn main() {\n    const q = Q { e: E.B }\n    const t = getq(q).e is E.B\n}\n"),
        ("vr_ref_nested_lend", "struct N { tag: i64, name: String }\nstruct P { n: N }\nenum E { A(String), B }\nstruct Q { e: E }\nfn get(p: P) -> ref P { p }\nfn getq(q: Q) -> ref Q { q }\nfn see(s: String) {}\nfn main() {\n    const p = P { n: N { tag: 1, name: \"a\".to_string() } }\n    see(get(p).n.name)\n}\n"),
        ("vr_ref_nested_read", "struct N { tag: i64, name: String }\nstruct P { n: N }\nenum E { A(String), B }\nstruct Q { e: E }\nfn get(p: P) -> ref P { p }\nfn getq(q: Q) -> ref Q { q }\nfn see(s: String) {}\nfn main() {\n    const p = P { n: N { tag: 1, name: \"a\".to_string() } }\n    const t = get(p).n.tag\n}\n"),
    ] {
        let out = oc(name, source);
        assert_eq!(out.status.code(), Some(3), "{name}: {}", String::from_utf8_lossy(&out.stderr));
        assert!(!check(name).status.success(), "{name}: check accepts it");
    }
}

/// `var` views (oc_var): the source's origins are flow-insensitive, so
/// except on a straight line (`var_view_narrowing_pairs`) a `var` view
/// keeps every place it may ever view from any assignment to its last use,
/// as the MIR's shadow names do. Each program is decided as `check`
/// decides it.
#[test]
fn var_view_pairs() {
    for (name, source) in [
        ("vs_alias_bad", "fn main() {\n    var s = \"abc\".to_string()\n    var v = \"initial\"\n    v = s.as_str()\n    const alias = v\n    v = \"safe\"\n    s.clear()\n    println(alias)\n    println(v)\n}\n"),
        ("vs_alias_good", "fn main() {\n    var s = \"abc\".to_string()\n    var v = \"initial\"\n    v = s.as_str()\n    const alias = v\n    v = \"safe\"\n    println(alias)\n    println(v)\n    s.clear()\n}\n"),
        ("vs_join_bad", "fn show(n: i64) {\n    var s = \"abc\".to_string()\n    var v = \"initial\"\n    v = match n { 0 => s.as_str(), _ => \"literal\" }\n    s.clear()\n    println(v)\n}\nfn main() { show(0) }\n"),
        ("vs_loop_bad", "fn main() {\n    var s = \"ab\".to_string()\n    var held = \"x\"\n    var k = 0\n    while k < 3 {\n        k = k + 1\n        if k == 2 {\n            s.push_str(\"c\")\n            println(\"{held}\")\n        }\n        held = s.as_str()\n    }\n}\n"),
        ("vs_moved_origin_bad", "fn eat(take s: String) {}\nfn main() {\n    var s = \"abc\".to_string()\n    var v = \"a\"\n    v = s.as_str()\n    eat(take s)\n    println(v)\n}\n"),
        ("vs_reassign_bad", "fn main() {\n    var s = \"abc\".to_string()\n    var v = \"literal\"\n    v = s.as_str()\n    s.clear()\n    println(v)\n}\n"),
        ("vs_reassign_good", "fn main() {\n    var s = \"abc\".to_string()\n    var v = \"literal\"\n    v = s.as_str()\n    println(v)\n    s.clear()\n}\n"),
        ("vs_two_bad", "fn main() {\n    var a = \"a\".to_string()\n    var b = \"b\".to_string()\n    var v = a.as_str()\n    v = b.as_str()\n    const w = v\n    b.clear()\n    println(w)\n}\n"),
        ("vs_uninit_bad", "fn main() {\n    var v: str\n    println(v)\n}\n"),
    ] {
        let out = oc(name, source);
        let want = if name.ends_with("_bad") { "false" } else { "true" };
        assert_eq!(verdict(&out), want, "{name}: {}", String::from_utf8_lossy(&out.stderr));
        assert_eq!(check(name).status.success(), want == "true", "{name}: check disagrees");
    }
}

/// On a straight line in one block a `var` view is only of what its nearest
/// assignment views (oc_narrow); where the line ends it may again be of any
/// place assigned to it. In `vs_nr_widen_keeps_bad` that point is between
/// the change and the use, and the view must still be live at the change.
/// Each program is decided as `check` decides it.
#[test]
fn var_view_narrowing_pairs() {
    for (name, source) in [
        ("vs_join_good", "fn show(n: i64) {\n    var s = \"abc\".to_string()\n    var v = \"initial\"\n    v = match n { 0 => s.as_str(), _ => \"literal\" }\n    v = \"safe\"\n    s.clear()\n    println(v)\n}\nfn main() { show(0) }\n"),
        ("vs_loop_good", "fn main() {\n    var s = \"ab\".to_string()\n    var held = \"x\"\n    var k = 0\n    while k < 3 {\n        k = k + 1\n        held = \"y\"\n        s.push_str(\"c\")\n        held = s.as_str()\n        println(held)\n    }\n    held = \"z\"\n    s.clear()\n    println(held)\n}\n"),
        ("vs_two_good", "fn main() {\n    var a = \"a\".to_string()\n    var b = \"b\".to_string()\n    var v = a.as_str()\n    println(v)\n    v = b.as_str()\n    a.clear()\n    println(v)\n    b.clear()\n}\n"),
        ("vs_nr_field_good", "struct P { a: String, b: String }\nfn main() {\n    var p = P { a: \"a\".to_string(), b: \"b\".to_string() }\n    var v = p.b.as_str()\n    println(v)\n    v = p.a.as_str()\n    p.b.clear()\n    println(v)\n}\n"),
        ("vs_nr_field_bad", "struct P { a: String, b: String }\nfn main() {\n    var p = P { a: \"a\".to_string(), b: \"b\".to_string() }\n    var v = p.b.as_str()\n    println(v)\n    v = p.a.as_str()\n    p.a.clear()\n    println(v)\n}\n"),
        ("vs_nr_move_then_if_good", "fn eat(take s: String) {}\nfn f(c: bool) {\n    var s = \"abc\".to_string()\n    var v = s.as_str()\n    v = \"safe\"\n    eat(take s)\n    if c { println(v) }\n}\nfn main() { f(true) }\n"),
        ("vs_nr_inner_good", "fn eat(take s: String) {}\nfn f(c: bool) {\n    var s = \"abc\".to_string()\n    var v = s.as_str()\n    if c {\n        v = \"safe\"\n        s.clear()\n        println(v)\n    }\n}\nfn main() { f(true) }\n"),
        ("vs_nr_inner_after_bad", "fn eat(take s: String) {}\nfn f(c: bool) {\n    var s = \"abc\".to_string()\n    var v = s.as_str()\n    if c {\n        v = \"safe\"\n        s.clear()\n    }\n    println(v)\n}\nfn main() { f(true) }\n"),
        ("vs_nr_if_between_bad", "fn eat(take s: String) {}\nfn f(c: bool) {\n    var s = \"abc\".to_string()\n    var v = s.as_str()\n    v = \"safe\"\n    if c { println(\"x\") }\n    s.clear()\n    println(v)\n}\nfn main() { f(true) }\n"),
        ("vs_nr_change_in_if_bad", "fn eat(take s: String) {}\nfn f(c: bool) {\n    var s = \"abc\".to_string()\n    var v = s.as_str()\n    v = \"safe\"\n    if c { s.clear() }\n    println(v)\n}\nfn main() { f(true) }\n"),
        ("vs_nr_copy_bad", "fn eat(take s: String) {}\nfn f(c: bool) {\n    var s = \"abc\".to_string()\n    var v = s.as_str()\n    v = \"safe\"\n    const w = v\n    s.clear()\n    println(w)\n}\nfn main() { f(true) }\n"),
        ("vs_nr_defer_good", "fn eat(take s: String) {}\nfn f(c: bool) {\n    var s = \"abc\".to_string()\n    var v = s.as_str()\n    v = \"safe\"\n    defer { println(\"d\") }\n    s.clear()\n    println(v)\n}\nfn main() { f(true) }\n"),
        ("vs_nr_widen_keeps_bad", "fn eat(take s: String) {}\nfn f(c: bool) {\n    var t = \"t\".to_string()\n    var s = \"abc\".to_string()\n    var v = s.as_str()\n    v = s.as_str()\n    s.clear()\n    if c { t.clear() }\n    println(v)\n}\nfn main() { f(true) }\n"),
        ("vs_nr_widen_keeps_good", "fn eat(take s: String) {}\nfn f(c: bool) {\n    var t = \"t\".to_string()\n    var s = \"abc\".to_string()\n    var v = s.as_str()\n    v = s.as_str()\n    println(v)\n    if c { t.clear() }\n    println(v)\n    s.clear()\n}\nfn main() { f(true) }\n"),
    ] {
        let out = oc(name, source);
        let want = if name.ends_with("_bad") { "false" } else { "true" };
        assert_eq!(verdict(&out), want, "{name}: {}", String::from_utf8_lossy(&out.stderr));
        assert_eq!(check(name).status.success(), want == "true", "{name}: check disagrees");
    }
}

/// Programs the source rejects because a `var` view may still view a place
/// on some path, or is read before it is bound, or would outlive what it
/// views: the MIR rejects or refuses each, never accepts.
#[test]
fn var_view_unions_never_validate() {
    for (name, source) in [
        ("vs_ref_alias_before", "fn main() {\n    var s = \"abc\".to_string()\n    var v = \"x\"\n    const w = v\n    v = s.as_str()\n    s.clear()\n    println(w)\n}\n"),
        ("vs_ref_both", "fn main() {\n    var s = \"abc\".to_string()\n    var v = s.as_str()\n    if true { v = \"x\" } else { v = \"y\" }\n    s.clear()\n    println(v)\n}\n"),
        ("vs_ref_branch", "fn main() {\n    var s = \"abc\".to_string()\n    var v = s.as_str()\n    if true {\n        v = \"safe\"\n        s.clear()\n    }\n    println(v)\n}\n"),
        ("vs_ref_deferred", "fn main() {\n    var s = \"abc\".to_string()\n    var v = s.as_str()\n    defer { println(v) }\n    v = \"safe\"\n    s.clear()\n}\n"),
        ("vs_ref_escape", "fn main() {\n    var v = \"outer\"\n    if true {\n        var s = \"local\".to_string()\n        var w = s.as_str()\n        v = w\n    }\n}\n"),
        ("vs_ref_escape_later", "fn main() {\n    var v = \"outer\"\n    if true {\n        var s = \"local\".to_string()\n        var w = \"x\"\n        v = w\n        w = s.as_str()\n    }\n    println(v)\n}\n"),
        ("vs_ref_interp", "fn main() {\n    var v: str\n    var w = \"ok\"\n    println(\"{v} { { v = w; 1 } }\")\n}\n"),
        ("vs_ref_loophead", "fn main() {\n    var s = \"abc\".to_string()\n    var v = s.as_str()\n    v = \"safe\"\n    var r = \"r\".to_string()\n    var i = 0\n    while i < 2 {\n        s.clear()\n        println(v)\n        v = r.as_str()\n        i = i + 1\n    }\n}\n"),
        ("vs_ref_mixed_arm", "fn show(p: str) {\n    var s = \"abc\".to_string()\n    var v = s.as_str()\n    const w = if true { v } else { p }\n    s.clear()\n    println(w)\n}\nfn main() {\n    var t = \"t\".to_string()\n    show(t.as_str())\n}\n"),
        ("vs_ref_mixed_arm_rev", "fn show(p: str) {\n    var s = \"abc\".to_string()\n    var v = s.as_str()\n    const w = if true { p } else { v }\n    s.clear()\n    println(w)\n}\nfn main() {\n    var t = \"t\".to_string()\n    show(t.as_str())\n}\n"),
        ("vs_ref_mixed_escape", "fn main() {\n    const w = if true {\n        var s = \"abc\".to_string()\n        var v = s.as_str()\n        v\n    } else { return; }\n}\n"),
        ("vs_ref_mixed_uninit", "fn main() {\n    var v: str\n    const w = if true { v } else { return; }\n}\n"),
        ("vs_ref_selfassign", "fn main() {\n    var s = \"abc\".to_string()\n    var v = s.as_str()\n    v = \"safe\"\n    v = v\n    s.clear()\n    println(v)\n}\n"),
    ] {
        let out = oc(name, source);
        let code = out.status.code();
        assert!(code == Some(3) || verdict(&out) == "false", "{name}: {}", String::from_utf8_lossy(&out.stderr));
        assert!(!check(name).status.success(), "{name}: check accepts it");
    }
}

/// Conditions whose `is` tests bind (`it is .Name(s) && s.len() > 0`),
/// in an `if`, as a value or as a `match` guard, built as jumps: each
/// test commits its bindings where it succeeds, the later conjuncts and
/// the block see them, and a failing guard leaves its arm for the next
/// arm's test. Each program is decided as `check` decides it.
#[test]
fn binding_condition_pairs() {
    for (name, source) in [
        ("ic_chain_good", "enum It { Name(String), Num(i64), Empty }\nfn wipe(mut it: It) -> bool { true }\nfn eat(take it: It) {}\nfn big(n: i64) -> bool { n > 3 }\nfn main() {\n    var it = It.Name(\"ab\".to_string())\n    if it is .Name(s) && s.len() > 0 {\n        println(s)\n    } else {\n        println(\"no\")\n    }\n    wipe(mut it)\n}\n"),
        ("ic_chain_bad_bad", "enum It { Name(String), Num(i64), Empty }\nfn wipe(mut it: It) -> bool { true }\nfn eat(take it: It) {}\nfn big(n: i64) -> bool { n > 3 }\nfn main() {\n    var it = It.Name(\"ab\".to_string())\n    if it is .Name(s) && wipe(mut it) {\n        println(s)\n    }\n}\n"),
        ("ic_guard_bad", "enum It { Name(String), Num(i64), Empty }\nfn wipe(mut it: It) -> bool { true }\nfn eat(take it: It) {}\nfn big(n: i64) -> bool { n > 3 }\nfn main() {\n    var it = It.Name(\"x\".to_string())\n    match it {\n        .Name(s) if wipe(mut it) => println(s),\n        _ => {},\n    }\n}\n"),
        ("ic_guard_good", "enum It { Name(String), Num(i64), Empty }\nfn wipe(mut it: It) -> bool { true }\nfn eat(take it: It) {}\nfn big(n: i64) -> bool { n > 3 }\nfn main() {\n    var it = It.Num(5)\n    const k = match it {\n        .Num(n) if big(n) => n,\n        .Name(s) if s.len() > 1 => 2,\n        _ => 0,\n    }\n    wipe(mut it)\n    println(\"{k}\")\n}\n"),
        ("ic_guard_wild_good", "enum It { Name(String), Num(i64), Empty }\nfn wipe(mut it: It) -> bool { true }\nfn eat(take it: It) {}\nfn big(n: i64) -> bool { n > 3 }\nfn main() {\n    var k = 3\n    const it = It.Num(5)\n    const r = match it {\n        _ if k > 2 => 1,\n        .Num(n) => n,\n        _ => 0,\n    }\n    println(\"{r}\")\n}\n"),
        ("ic_later_conj_good", "enum It { Name(String), Num(i64), Empty }\nfn wipe(mut it: It) -> bool { true }\nfn eat(take it: It) {}\nfn big(n: i64) -> bool { n > 3 }\nfn main() {\n    var it = It.Name(\"ab\".to_string())\n    if it is .Name(s) && s.len() > 0 && { wipe(mut it); true } {\n        println(\"y\")\n    }\n    println(\"{it is .Empty}\")\n}\n"),
        ("ic_moved_after_bad", "enum It { Name(String), Num(i64), Empty }\nfn wipe(mut it: It) -> bool { true }\nfn eat(take it: It) {}\nfn big(n: i64) -> bool { n > 3 }\nfn main() {\n    var it = It.Name(\"ab\".to_string())\n    if it is .Name(s) && s.len() > 0 {\n        eat(take it)\n        println(s)\n    }\n}\n"),
        ("ic_or_good", "enum It { Name(String), Num(i64), Empty }\nfn wipe(mut it: It) -> bool { true }\nfn eat(take it: It) {}\nfn big(n: i64) -> bool { n > 3 }\nfn main() {\n    var it = It.Num(5)\n    if it is .Num(n) && big(n) || it is .Empty {\n        println(\"y\")\n    }\n    wipe(mut it)\n}\n"),
        ("ic_value_bad", "enum It { Name(String), Num(i64), Empty }\nfn wipe(mut it: It) -> bool { true }\nfn eat(take it: It) {}\nfn big(n: i64) -> bool { n > 3 }\nfn main() {\n    var it = It.Name(\"ab\".to_string())\n    const has = it is .Name(s) && wipe(mut it) && s.len() == 2\n}\n"),
        ("ic_value_good", "enum It { Name(String), Num(i64), Empty }\nfn wipe(mut it: It) -> bool { true }\nfn eat(take it: It) {}\nfn big(n: i64) -> bool { n > 3 }\nfn main() {\n    var it = It.Name(\"ab\".to_string())\n    const has = it is .Name(s) && s.len() == 2\n    wipe(mut it)\n    println(\"{has}\")\n}\n"),
    ] {
        let out = oc(name, source);
        let want = if name.ends_with("_bad") { "false" } else { "true" };
        assert_eq!(verdict(&out), want, "{name}: {}", String::from_utf8_lossy(&out.stderr));
        assert_eq!(check(name).status.success(), want == "true", "{name}: check disagrees");
    }
}

/// A guard that moves the scrutinee and fails, then an arm that moves it
/// again, which would free the value twice (#262). The source rejects
/// the guard's move, and the MIR refuses to build it.
#[test]
fn failing_guard_move_is_rejected() {
    let out = oc("ic_guard_move_bad", "enum It { Name(String), Num(i64), Empty }\nfn wipe(mut it: It) -> bool { true }\nfn eat(take it: It) {}\nfn big(n: i64) -> bool { n > 3 }\nfn main() {\n    const it = It.Name(\"x\".to_string())\n    match it {\n        _ if { eat(take it); false } => {},\n        _ => eat(take it),\n    }\n}\n");
    assert_eq!(out.status.code(), Some(3), "{}", String::from_utf8_lossy(&out.stderr));
    let refusal = String::from_utf8_lossy(&out.stderr);
    assert!(refusal.contains("a move, in a `match` guard, of a value declared outside it"), "{refusal}");
    let checked = check("ic_guard_move_bad");
    let text = String::from_utf8_lossy(&checked.stderr);
    assert!(!checked.status.success() && text.contains("error[E0530]"), "check: {text}");
}

/// The source starts each arm from the state before the earlier guards, so
/// a guard's assignment repairs nothing there, and checks a body after its
/// guard's outcomes join. The MIR reaches an arm from the state before a
/// guard and from the one after it fails. These programs, each
/// rejected by `check`, never validate.
#[test]
fn guard_flow_never_validates() {
    for (name, source) in [
        ("ic_ref_assign_guard", "fn main() {\n    var n: i64\n    match 1 {\n        _ if { n = 1; false } => {},\n        _ => println(\"{n}\"),\n    }\n}\n"),
        ("ic_ref_guard_assign_join", "fn main() {\n    var n: i64\n    match 1 {\n        1 if true && { n = 1; true } => println(\"{n}\"),\n        _ => {},\n    }\n}\n"),
        ("ic_ref_guard_bind_join", "enum It { Name(String), Empty }\nfn main() {\n    const it = It.Name(\"x\".to_string())\n    match 1 {\n        1 if true && it is .Name(s) => println(s),\n        _ => {},\n    }\n}\n"),
        ("ic_ref_restore", "fn eat(take s: String) {}\nfn main() {\n    var x = \"old\".to_string()\n    eat(take x)\n    match 1 {\n        _ if { x = \"new\".to_string(); false } => {},\n        _ => println(x),\n    }\n}\n"),
        ("ic_ref_restore_after", "fn eat(take s: String) {}\nfn main() {\n    var x = \"old\".to_string()\n    eat(take x)\n    match 1 {\n        k if { x = \"new\".to_string(); k > 5 } => {},\n        _ => {},\n    }\n    println(x)\n}\n"),
    ] {
        let out = oc(name, source);
        assert!(out.status.code() == Some(3) || verdict(&out) == "false", "{name}: {}", String::from_utf8_lossy(&out.stderr));
        assert!(!check(name).status.success(), "{name}: check accepts it");
    }
}

/// Patterns (oc_pat): alternatives, tuples, structs and nested variants,
/// tested part by part and bound after; an arm whose alternatives bind
/// is built once per alternative; a destructuring binding binds in the
/// current region; a copy aggregate is copied through a stand-in that
/// reads all of it. Each program is decided as `check` decides it.
#[test]
fn sub_pattern_pairs() {
    for (name, source) in [
        ("pt_copy_agg_good", "copy struct Sp { lo: i64, hi: i64 }\nstruct Hold { s: Sp, name: String }\nfn wipe(mut h: Hold) {}\nfn main() {\n    var h = Hold { s: Sp { lo: 1, hi: 2 }, name: \"n\".to_string() }\n    const c = h.s\n    wipe(mut h)\n    println(\"{c.lo}\")\n}\n"),
        ("pt_copy_agg_moved_bad", "copy struct Sp { lo: i64, hi: i64 }\nstruct Hold { s: Sp, name: String }\nfn eat(take h: Hold) {}\nfn main() {\n    const h = Hold { s: Sp { lo: 1, hi: 2 }, name: \"n\".to_string() }\n    eat(take h)\n    const c = h.s\n}\n"),
        ("pt_copy_agg_uninit_bad", "copy struct Sp { lo: i64, hi: i64 }\nfn main() {\n    var s: Sp\n    const c = s\n}\n"),
        ("pt_int_tuple_good", "enum Sh { Dot, Line(i64), Box(String), Pair(String, String) }\ncopy struct Sp { lo: i64, hi: i64 }\nenum Arg { B(i64), T(i64), P(i64, Sp), M(String) }\nstruct Named { name: String, n: i64 }\nfn grow(mut s: Sh) -> i64 { 0 }\nfn eat(take s: String) {}\nfn mk() -> Sh { Sh.Box(\"b\".to_string()) }\nfn main() {\n    const p = (1, 2)\n    const k = match p {\n        (1, x) => x,\n        (_, 2) => 7,\n        _ => 0,\n    }\n    println(\"{k}\")\n}\n"),
        ("pt_nested_bad", "enum Sh { Dot, Line(i64), Box(String), Pair(String, String) }\ncopy struct Sp { lo: i64, hi: i64 }\nenum Arg { B(i64), T(i64), P(i64, Sp), M(String) }\nstruct Named { name: String, n: i64 }\nfn grow(mut s: Sh) -> i64 { 0 }\nfn eat(take s: String) {}\nfn mk() -> Sh { Sh.Box(\"b\".to_string()) }\nenum O { S(Sh), N }\nfn wipe(mut o: O) {}\nfn main() {\n    var o = O.S(mk())\n    match o {\n        .S(.Box(t)) => {\n            wipe(mut o)\n            println(t)\n        },\n        _ => {},\n    }\n}\n"),
        ("pt_nested_good", "enum Sh { Dot, Line(i64), Box(String), Pair(String, String) }\ncopy struct Sp { lo: i64, hi: i64 }\nenum Arg { B(i64), T(i64), P(i64, Sp), M(String) }\nstruct Named { name: String, n: i64 }\nfn grow(mut s: Sh) -> i64 { 0 }\nfn eat(take s: String) {}\nfn mk() -> Sh { Sh.Box(\"b\".to_string()) }\nenum O { S(Sh), N }\nfn main() {\n    var o = O.S(mk())\n    const k = match o {\n        .S(.Box(t)) => t.len() as! i64,\n        .S(.Line(n)) => n,\n        _ => 0,\n    }\n    println(\"{k}\")\n}\n"),
        ("pt_or_borrow_bad", "enum Sh { Dot, Line(i64), Box(String), Pair(String, String) }\ncopy struct Sp { lo: i64, hi: i64 }\nenum Arg { B(i64), T(i64), P(i64, Sp), M(String) }\nstruct Named { name: String, n: i64 }\nfn grow(mut s: Sh) -> i64 { 0 }\nfn eat(take s: String) {}\nfn mk() -> Sh { Sh.Box(\"b\".to_string()) }\nfn main() {\n    var s = mk()\n    match s {\n        .Box(t) | .Pair(_, t) => {\n            grow(mut s)\n            println(t)\n        },\n        _ => {},\n    }\n}\n"),
        ("pt_or_borrow_good", "enum Sh { Dot, Line(i64), Box(String), Pair(String, String) }\ncopy struct Sp { lo: i64, hi: i64 }\nenum Arg { B(i64), T(i64), P(i64, Sp), M(String) }\nstruct Named { name: String, n: i64 }\nfn grow(mut s: Sh) -> i64 { 0 }\nfn eat(take s: String) {}\nfn mk() -> Sh { Sh.Box(\"b\".to_string()) }\nfn main() {\n    var s = mk()\n    match s {\n        .Box(t) | .Pair(t, _) => println(t),\n        _ => {},\n    }\n    grow(mut s)\n}\n"),
        ("pt_or_copy_good", "enum Sh { Dot, Line(i64), Box(String), Pair(String, String) }\ncopy struct Sp { lo: i64, hi: i64 }\nenum Arg { B(i64), T(i64), P(i64, Sp), M(String) }\nstruct Named { name: String, n: i64 }\nfn grow(mut s: Sh) -> i64 { 0 }\nfn eat(take s: String) {}\nfn mk() -> Sh { Sh.Box(\"b\".to_string()) }\nfn root(a: Arg) -> i64 {\n    match a {\n        .B(v) | .T(v) => v,\n        .P(v, s) => v + s.hi,\n        .M(_) => 0,\n    }\n}\nfn main() {\n    const a = Arg.P(1, Sp { lo: 0, hi: 5 })\n    var n = 0\n    if a is .B(x) | .T(x) {\n        n = x\n    }\n    println(\"{root(a)} {n}\")\n}\n"),
        ("pt_or_nobind_good", "enum Sh { Dot, Line(i64), Box(String), Pair(String, String) }\ncopy struct Sp { lo: i64, hi: i64 }\nenum Arg { B(i64), T(i64), P(i64, Sp), M(String) }\nstruct Named { name: String, n: i64 }\nfn grow(mut s: Sh) -> i64 { 0 }\nfn eat(take s: String) {}\nfn mk() -> Sh { Sh.Box(\"b\".to_string()) }\nfn main() {\n    var s = mk()\n    const k = match s {\n        .Dot | .Line(_) => 1,\n        .Box(_) | .Pair(_, _) => 2,\n    }\n    if s is .Dot | .Line(_) {\n        grow(mut s)\n    }\n    println(\"{k}\")\n}\n"),
        ("pt_or_view_bad", "enum Sh { Dot, Line(i64), Box(String), Pair(String, String) }\ncopy struct Sp { lo: i64, hi: i64 }\nenum Arg { B(i64), T(i64), P(i64, Sp), M(String) }\nstruct Named { name: String, n: i64 }\nfn grow(mut s: Sh) -> i64 { 0 }\nfn eat(take s: String) {}\nfn mk() -> Sh { Sh.Box(\"b\".to_string()) }\nfn main() {\n    var s = mk()\n    const v = match s {\n        .Box(t) => t.as_str(),\n        _ => \"none\",\n    }\n    match s {\n        .Dot | .Box(_) => grow(mut s),\n        _ => 0,\n    }\n    println(v)\n}\n"),
        ("pt_or_view_good", "enum Sh { Dot, Line(i64), Box(String), Pair(String, String) }\ncopy struct Sp { lo: i64, hi: i64 }\nenum Arg { B(i64), T(i64), P(i64, Sp), M(String) }\nstruct Named { name: String, n: i64 }\nfn grow(mut s: Sh) -> i64 { 0 }\nfn eat(take s: String) {}\nfn mk() -> Sh { Sh.Box(\"b\".to_string()) }\nfn main() {\n    var s = mk()\n    const v = match s {\n        .Box(t) => t.as_str(),\n        _ => \"none\",\n    }\n    println(v)\n    match s {\n        .Dot | .Box(_) => grow(mut s),\n        _ => 0,\n    }\n}\n"),
        ("pt_struct_pat_good", "enum Sh { Dot, Line(i64), Box(String), Pair(String, String) }\ncopy struct Sp { lo: i64, hi: i64 }\nenum Arg { B(i64), T(i64), P(i64, Sp), M(String) }\nstruct Named { name: String, n: i64 }\nfn grow(mut s: Sh) -> i64 { 0 }\nfn eat(take s: String) {}\nfn mk() -> Sh { Sh.Box(\"b\".to_string()) }\nfn split(take x: Named) -> i64 {\n    const Named { name, n } = x\n    name.len() as! i64 + n\n}\nfn main() {\n    const k = split(Named { name: \"a\".to_string(), n: 2 })\n    println(\"{k}\")\n}\n"),
        ("pt_tuple_good", "enum Sh { Dot, Line(i64), Box(String), Pair(String, String) }\ncopy struct Sp { lo: i64, hi: i64 }\nenum Arg { B(i64), T(i64), P(i64, Sp), M(String) }\nstruct Named { name: String, n: i64 }\nfn grow(mut s: Sh) -> i64 { 0 }\nfn eat(take s: String) {}\nfn mk() -> Sh { Sh.Box(\"b\".to_string()) }\nfn wide(s: i64) -> (Sp, Sp) { (Sp { lo: 0 - s, hi: s }, Sp { lo: 0, hi: 1 }) }\nfn main() {\n    const (lo, hi) = wide(2)\n    var pair = (\"ab\".to_string(), 3)\n    const (s, k) = take pair\n    println(\"{lo.lo} {hi.hi} {k}\")\n    eat(take s)\n}\n"),
        ("pt_tuple_reuse_bad", "enum Sh { Dot, Line(i64), Box(String), Pair(String, String) }\ncopy struct Sp { lo: i64, hi: i64 }\nenum Arg { B(i64), T(i64), P(i64, Sp), M(String) }\nstruct Named { name: String, n: i64 }\nfn grow(mut s: Sh) -> i64 { 0 }\nfn eat(take s: String) {}\nfn mk() -> Sh { Sh.Box(\"b\".to_string()) }\nfn main() {\n    var pair = (\"ab\".to_string(), 3)\n    const (s, k) = take pair\n    eat(take s)\n    eat(take pair.0)\n}\n"),
    ] {
        let out = oc(name, source);
        let want = if name.ends_with("_bad") { "false" } else { "true" };
        assert_eq!(verdict(&out), want, "{name}: {}", String::from_utf8_lossy(&out.stderr));
        assert_eq!(check(name).status.success(), want == "true", "{name}: check disagrees");
    }
}

/// Alternatives that move their bindings: the matched value and each
/// binding are moved once, and `check` agrees with every verdict.
#[test]
fn alternatives_move_their_bindings_once() {
    for (name, source, expected) in [
        ("pt_or_moved_bad", "enum Sh { Dot, Line(i64), Box(String), Pair(String, String) }\ncopy struct Sp { lo: i64, hi: i64 }\nenum Arg { B(i64), T(i64), P(i64, Sp), M(String) }\nstruct Named { name: String, n: i64 }\nfn grow(mut s: Sh) -> i64 { 0 }\nfn eat(take s: String) {}\nfn mk() -> Sh { Sh.Box(\"b\".to_string()) }\nfn main() {\n    const s = mk()\n    match take s {\n        .Box(t) | .Pair(t, _) => eat(take t),\n        _ => {},\n    }\n    match s {\n        _ => {},\n    }\n}\n", "false"),
        ("f_or_moved_eaten_twice", "enum Sh { Dot, Line(i64), Box(String), Pair(String, String) }\ncopy struct Sp { lo: i64, hi: i64 }\nenum Arg { B(i64), T(i64), P(i64, Sp), M(String) }\nstruct Named { name: String, n: i64 }\nfn grow(mut s: Sh) -> i64 { 0 }\nfn eat(take s: String) {}\nfn mk() -> Sh { Sh.Box(\"b\".to_string()) }\nfn main() {\n    const s = mk()\n    match take s {\n        .Box(t) | .Pair(t, _) => { eat(take t); eat(take t) },\n        _ => {},\n    }\n}\n", "false"),
        ("t_or_moved_once", "enum Sh { Dot, Line(i64), Box(String), Pair(String, String) }\ncopy struct Sp { lo: i64, hi: i64 }\nenum Arg { B(i64), T(i64), P(i64, Sp), M(String) }\nstruct Named { name: String, n: i64 }\nfn grow(mut s: Sh) -> i64 { 0 }\nfn eat(take s: String) {}\nfn mk() -> Sh { Sh.Box(\"b\".to_string()) }\nfn main() {\n    const s = mk()\n    match take s {\n        .Box(t) | .Pair(t, _) => eat(take t),\n        _ => {},\n    }\n}\n", "true"),
        ("t_or_moved_reset", "enum Sh { Dot, Line(i64), Box(String), Pair(String, String) }\ncopy struct Sp { lo: i64, hi: i64 }\nenum Arg { B(i64), T(i64), P(i64, Sp), M(String) }\nstruct Named { name: String, n: i64 }\nfn grow(mut s: Sh) -> i64 { 0 }\nfn eat(take s: String) {}\nfn mk() -> Sh { Sh.Box(\"b\".to_string()) }\nfn main() {\n    var s = mk()\n    match take s {\n        .Box(t) | .Pair(t, _) => eat(take t),\n        _ => {},\n    }\n    s = mk()\n    match s {\n        _ => {},\n    }\n}\n", "true"),
    ] {
        let out = oc(name, source);
        assert_eq!(verdict(&out), expected, "{name}: {}", String::from_utf8_lossy(&out.stderr));
        assert_eq!(check(name).status.success(), expected == "true", "{name}");
    }
}

/// The source keeps both outcomes of an `is` test even where the pattern
/// cannot fail (a struct or tuple of bindings), so what the block assigns
/// is not assigned after it, and a guarded arm of such alternatives still
/// leaves the next arm reachable without its guard. The MIR explores both
/// outcomes too; these programs, each rejected by `check`, never validate.
#[test]
fn tests_that_cannot_fail_keep_both_outcomes() {
    for (name, source) in [
        ("pt_ref_or_guard", "struct S { x: i64 }\nfn main() {\n    const s = S { x: 1 }\n    var n: i64\n    match s {\n        S { x: 1 } | S { x: _ } if { n = 1; false } => {},\n        _ => println(\"{n}\"),\n    }\n}\n"),
        ("pt_ref_struct_chain", "struct S { x: i64 }\nfn main() {\n    const s = S { x: 1 }\n    var n: i64\n    if (s is S { x }) && { n = x; true } {}\n    println(\"{n}\")\n}\n"),
        ("pt_ref_struct_init", "struct S { x: i64 }\nfn main() {\n    const s = S { x: 1 }\n    var n: i64\n    if (s is S { x }) {\n        n = x\n    }\n    println(\"{n}\")\n}\n"),
        ("pt_ref_struct_move", "struct S { x: i64 }\nfn main() {\n    var t = \"x\".to_string()\n    const old = take t\n    const s = S { x: 1 }\n    if (s is S { x }) {\n        t = \"y\".to_string()\n    }\n    println(t)\n}\n"),
    ] {
        let out = oc(name, source);
        assert_eq!(verdict(&out), "false", "{name}: {}", String::from_utf8_lossy(&out.stderr));
        assert!(!check(name).status.success(), "{name}: check accepts it");
    }
}

/// A view of a local that ends before the name viewing it is refused
/// (status 3) whether or not the view is used later: the source rejects
/// it (E0614), while liveness alone would end the name first.
#[test]
fn escaping_views_are_refused() {
    for (name, source) in [
        ("view_escapes_block", "fn main() {\n    const c = 1\n    const v = {\n        const s = \"a\".to_string()\n        s.as_str()\n    }\n    println(v)\n}\n"),
        ("unused_view_escapes", "fn main() {\n    const v = {\n        const s = \"a\".to_string()\n        s.as_str()\n    }\n}\n"),
        ("unused_alias_escapes", "fn main() {\n    const v = {\n        const s = \"a\".to_string()\n        const w = s.as_str()\n        w\n    }\n}\n"),
        ("unused_conditional_escapes", "fn main() {\n    const c = 1\n    const v = if c > 0 { \"lit\" } else {\n        const s = \"a\".to_string()\n        s.as_str()\n    }\n}\n"),
    ] {
        let out = oc(name, source);
        assert_eq!(out.status.code(), Some(3), "{name}: {}", String::from_utf8_lossy(&out.stderr));
        assert!(!check(name).status.success(), "{name}: check accepts it");
    }
}

/// `"{s} {eat(take s)}"` formats `s` after `eat` freed it: both source
/// checkers accept it and the program prints freed memory (#217). The
/// MIR holds the printed place until the text is formatted, so the move
/// is rejected.
#[test]
fn printed_string_moved_before_formatting() {
    let out = oc("fmt_string_move", "fn eat(take s: String) -> usize { 1 }\nfn bump(mut s: String) -> usize {\n    s.push_str(\"x\")\n    1\n}\nfn main() {\n    var s = \"a\".to_string()\n    println(\"{s} {eat(take s)}\")\n}\n");
    assert_eq!(verdict(&out), "false", "{}", String::from_utf8_lossy(&out.stderr));
}

/// Jumps the graph cannot follow faithfully are refused (status 3): one
/// in a `while` condition, which the source evaluates outside the loop
/// but the graph inside its region, and source code no path reaches,
/// which the graph would never check. Each program is rejected by the
/// self-hosted `check`.
#[test]
fn unfaithful_jumps_are_refused() {
    for (name, source) in [
        ("cond_break_bad", "fn eat(take s: String) {}\nfn main() {\n    const s = \"a\".to_string()\n    loop {\n        eat(take s)\n        while { if true { break }; false } {}\n        return\n    }\n    eat(take s)\n}\n"),
        ("cond_cont_bad", "fn eat(take s: String) {}\nfn main() {\n    const s = \"a\".to_string()\n    loop {\n        eat(take s)\n        while { if true { continue }; false } {}\n        return\n    }\n}\n"),
        ("dead_bad", "fn see(s: String, b: bool) {}\nfn reset(mut s: String) -> bool { true }\nfn main() {\n    var s = \"a\".to_string()\n    return\n    see(s, reset(mut s))\n}\n"),
    ] {
        let out = oc(name, source);
        assert_eq!(out.status.code(), Some(3), "{name}: {}", String::from_utf8_lossy(&out.stderr));
        assert!(!check(name).status.success(), "{name}: check accepts it");
    }
}

/// A form the pilot does not build yet is refused with status 3.
#[test]
fn unbuilt_forms_are_refused() {
    let out = oc(
        "bound_pattern",
        "fn main() {\n    const n = 1\n    match n {\n        k @ 1..=3 => {},\n        _ => {},\n    }\n}\n",
    );
    assert_eq!(out.status.code(), Some(3), "{}", String::from_utf8_lossy(&out.stderr));
    assert!(String::from_utf8_lossy(&out.stderr).contains("not yet ported: oc: "));
}
