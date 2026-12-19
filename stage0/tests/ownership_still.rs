//! Views that stand still in the ownership MIR pilot (`andlang oc`,
//! compiler/src/oc_still.and), in shadow: production admission is
//! unchanged. A `ref` a call returns from parameters lent shared views
//! what the function cannot change, so it is a slot holding the value and
//! no loan.

mod fixtures;

use std::path::{Path, PathBuf};
use std::process::{Command, Output};
use std::sync::OnceLock;

fn compiler() -> &'static Path {
    static EXE: OnceLock<PathBuf> = OnceLock::new();
    EXE.get_or_init(|| fixtures::build_stage1("andlang-oc-still-stage1"))
}

fn run(command: &str, name: &str, source: &str) -> Output {
    let file = Path::new(env!("CARGO_TARGET_TMPDIR")).join(format!("ocs_{name}.and"));
    std::fs::write(&file, source).unwrap();
    Command::new(compiler())
        .args([command, "--error-format=short"])
        .arg(&file)
        .current_dir(fixtures::root())
        .output()
        .unwrap()
}

/// The validator's verdict on the graph the MIR emits: "true", "false",
/// or "refused" where the pilot does not build the program (status 3).
fn verdict(name: &str, source: &str) -> String {
    let out = run("oc", name, source);
    let graph = String::from_utf8_lossy(&out.stdout);
    if graph.contains("main_rows result after = true.") {
        "true".to_string()
    } else if graph.contains("main_rows result after = false.") {
        "false".to_string()
    } else if out.status.code() == Some(3) {
        "refused".to_string()
    } else {
        panic!("{name}: no verdict: {}", String::from_utf8_lossy(&out.stderr))
    }
}

fn check_accepts(name: &str, source: &str) -> bool {
    run("check", name, source).status.success()
}

/// Each program is decided as the self-hosted `check` decides it.
/// `ref x = t.nodes.get(id)` with `t` lent shared, from a library
/// function or one of the program: `x` is read, lent, matched, indexed
/// and viewed under control flow that a held loan would forbid. A view
/// from an argument that may change (a local, a `take` parameter) is
/// still a loan.
#[test]
fn still_pairs() {
    for (name, source) in [
        ("depth_control", "struct N { name: String, kids: List[i64] }\nfn get(n: N) -> ref String { n.name }\nfn f(a: Arena[N], i: Id[N]) { ref x = a.get(i); const s = { x.name.as_str() }; println(s) }\nfn main() {}\n"),
        ("depth_inner_alias", "struct N { name: String, kids: List[i64] }\nfn get(n: N) -> ref String { n.name }\nenum E { A(String), B }\nfn f(a: Arena[E], i: Id[E]) { ref x = a.get(i); const s = match x { .A(w) => w.as_str(), .B => \"\" } }\nfn main() {}\n"),
        ("arena_direct", "enum Kind { Num(i64), Word(String), End }\nstruct Node { kind: Kind, name: String, n: i64, kids: List[i64] }\nstruct Tree { nodes: Arena[Node], head: Node, count: i64 }\nfn pick(t: Tree, k: i64) -> ref Node { t.head }\nfn weigh(n: Node) -> i64 { n.n }\nfn show(s: String) {}\nfn eat(take n: Node) {}\nfn bump(mut n: Node) { n.n = n.n + 1 }\nfn f(t: Tree, id: Id[Node]) -> i64 {\n    t.nodes.get(id).n + weigh(t.nodes.get(id))\n}\nfn main() {}\n"),
        ("arena_ref", "enum Kind { Num(i64), Word(String), End }\nstruct Node { kind: Kind, name: String, n: i64, kids: List[i64] }\nstruct Tree { nodes: Arena[Node], head: Node, count: i64 }\nfn pick(t: Tree, k: i64) -> ref Node { t.head }\nfn weigh(n: Node) -> i64 { n.n }\nfn show(s: String) {}\nfn eat(take n: Node) {}\nfn bump(mut n: Node) { n.n = n.n + 1 }\nfn kind_of(t: Tree, id: Id[Node]) -> i64 {\n    ref x = t.nodes.get(id)\n    x.n + weigh(x) + (x.name.len() as! i64)\n}\nfn main() {}\n"),
        ("other_param_written", "enum Kind { Num(i64), Word(String), End }\nstruct Node { kind: Kind, name: String, n: i64, kids: List[i64] }\nstruct Tree { nodes: Arena[Node], head: Node, count: i64 }\nfn pick(t: Tree, k: i64) -> ref Node { t.head }\nfn either(a: Tree, b: Tree) -> ref Node { a.head }\nfn weigh(n: Node) -> i64 { n.n }\nfn show(s: String) {}\nfn eat_tree(take t: Tree) {}\nfn mk() -> Tree { Tree { nodes: Arena[Node].new(), head: Node { kind: Kind.End, name: \"a\".to_string(), n: 1, kids: List[i64].new() }, count: 0 } }\nfn f(t: Tree, mut o: Tree) -> i64 {\n    ref x = pick(t, 0)\n    o.head.n = 3\n    o.head.name.push_str(\"x\")\n    x.n + (x.name.len() as! i64)\n}\nfn main() {}\n"),
        ("ref_inner", "enum Kind { Num(i64), Word(String), End }\nstruct Node { kind: Kind, name: String, n: i64, kids: List[i64] }\nstruct Tree { nodes: Arena[Node], head: Node, count: i64 }\nfn pick(t: Tree, k: i64) -> ref Node { t.head }\nfn weigh(n: Node) -> i64 { n.n }\nfn show(s: String) {}\nfn eat(take n: Node) {}\nfn bump(mut n: Node) { n.n = n.n + 1 }\nfn f(t: Tree, ids: List[Id[Node]]) -> i64 {\n    var n = 0\n    for id in ids {\n        ref x = t.nodes.get(id)\n        n = n + x.n\n    }\n    n\n}\nfn main() {}\n"),
        ("ref_of_ref", "enum Kind { Num(i64), Word(String), End }\nstruct Node { kind: Kind, name: String, n: i64, kids: List[i64] }\nstruct Tree { nodes: Arena[Node], head: Node, count: i64 }\nfn pick(t: Tree, k: i64) -> ref Node { t.head }\nfn weigh(n: Node) -> i64 { n.n }\nfn show(s: String) {}\nfn eat(take n: Node) {}\nfn bump(mut n: Node) { n.n = n.n + 1 }\nstruct Forest { tree: Tree, n: i64 }\nfn tree_of(f: Forest) -> ref Tree { f.tree }\nfn f(fo: Forest, id: Id[Node]) -> i64 {\n    ref t = tree_of(fo)\n    ref x = t.nodes.get(id)\n    ref y = pick(t, 1)\n    x.n + y.n + x.kids[0] + (x.kids.len() as! i64)\n}\nfn main() {}\n"),
        ("ref_try", "enum Kind { Num(i64), Word(String), End }\nstruct Node { kind: Kind, name: String, n: i64, kids: List[i64] }\nstruct Tree { nodes: Arena[Node], head: Node, count: i64 }\nfn pick(t: Tree, k: i64) -> ref Node { t.head }\nfn weigh(n: Node) -> i64 { n.n }\nfn show(s: String) {}\nfn eat(take n: Node) {}\nfn bump(mut n: Node) { n.n = n.n + 1 }\nfn g(n: Node) -> Result[i64, String] { Ok(n.n) }\nfn f(t: Tree, id: Id[Node]) -> Result[i64, String] {\n    ref x = t.nodes.get(id)\n    const a = g(x)?\n    Ok(a + x.n)\n}\nfn main() {}\n"),
        ("second_origin_local", "enum Kind { Num(i64), Word(String), End }\nstruct Node { kind: Kind, name: String, n: i64, kids: List[i64] }\nstruct Tree { nodes: Arena[Node], head: Node, count: i64 }\nfn pick(t: Tree, k: i64) -> ref Node { t.head }\nfn either(a: Tree, b: Tree) -> ref Node { a.head }\nfn weigh(n: Node) -> i64 { n.n }\nfn show(s: String) {}\nfn eat_tree(take t: Tree) {}\nfn mk() -> Tree { Tree { nodes: Arena[Node].new(), head: Node { kind: Kind.End, name: \"a\".to_string(), n: 1, kids: List[i64].new() }, count: 0 } }\nfn f(t: Tree) -> i64 {\n    const o = mk()\n    ref x = either(t, o)\n    const k = x.n\n    eat_tree(take o)\n    k\n}\nfn main() {}\n"),
        ("still_arg_side_effect", "enum Kind { Num(i64), Word(String), End }\nstruct Node { kind: Kind, name: String, n: i64, kids: List[i64] }\nstruct Tree { nodes: Arena[Node], head: Node, count: i64 }\nfn pick(t: Tree, k: i64) -> ref Node { t.head }\nfn either(a: Tree, b: Tree) -> ref Node { a.head }\nfn weigh(n: Node) -> i64 { n.n }\nfn show(s: String) {}\nfn eat_tree(take t: Tree) {}\nfn mk() -> Tree { Tree { nodes: Arena[Node].new(), head: Node { kind: Kind.End, name: \"a\".to_string(), n: 1, kids: List[i64].new() }, count: 0 } }\nfn next(mut c: i64) -> i64 { c = c + 1; c }\nfn f(t: Tree) -> i64 {\n    var c = 0\n    ref x = pick(t, next(mut c))\n    ref y = pick(t, next(mut c))\n    x.n + y.n + c\n}\nfn main() {}\n"),
        ("still_match_binding", "enum Kind { Num(i64), Word(String), End }\nstruct Node { kind: Kind, name: String, n: i64, kids: List[i64] }\nstruct Tree { nodes: Arena[Node], head: Node, count: i64 }\nfn pick(t: Tree, k: i64) -> ref Node { t.head }\nfn either(a: Tree, b: Tree) -> ref Node { a.head }\nfn weigh(n: Node) -> i64 { n.n }\nfn show(s: String) {}\nfn eat_tree(take t: Tree) {}\nfn mk() -> Tree { Tree { nodes: Arena[Node].new(), head: Node { kind: Kind.End, name: \"a\".to_string(), n: 1, kids: List[i64].new() }, count: 0 } }\nfn f(t: Tree, id: Id[Node]) -> i64 {\n    ref x = t.nodes.get(id)\n    var n = 0\n    if x.kind is .Word(s) {\n        show(s)\n        n = 1\n    }\n    for k in x.kids {\n        n = n + k\n    }\n    while x.kind is .Num(v) {\n        n = n + v\n        break\n    }\n    n\n}\nfn main() {}\n"),
        ("user_ref_control", "enum Kind { Num(i64), Word(String), End }\nstruct Node { kind: Kind, name: String, n: i64, kids: List[i64] }\nstruct Tree { nodes: Arena[Node], head: Node, count: i64 }\nfn pick(t: Tree, k: i64) -> ref Node { t.head }\nfn weigh(n: Node) -> i64 { n.n }\nfn show(s: String) {}\nfn eat(take n: Node) {}\nfn bump(mut n: Node) { n.n = n.n + 1 }\nfn f(t: Tree) -> i64 {\n    ref x = pick(t, 0)\n    if x.n > 3 {\n        return 1\n    }\n    var n = 0\n    for i in 0..3 {\n        if x.n > i {\n            continue\n        }\n        n = n + weigh(x)\n    }\n    match x.kind {\n        .Num(k) => n + k,\n        .Word(s) => { show(s); n },\n        .End => 0,\n    }\n}\nfn main() {}\n"),
        ("view_of_still", "enum Kind { Num(i64), Word(String), End }\nstruct Node { kind: Kind, name: String, n: i64, kids: List[i64] }\nstruct Tree { nodes: Arena[Node], head: Node, count: i64 }\nfn pick(t: Tree, k: i64) -> ref Node { t.head }\nfn either(a: Tree, b: Tree) -> ref Node { a.head }\nfn weigh(n: Node) -> i64 { n.n }\nfn show(s: String) {}\nfn eat_tree(take t: Tree) {}\nfn mk() -> Tree { Tree { nodes: Arena[Node].new(), head: Node { kind: Kind.End, name: \"a\".to_string(), n: 1, kids: List[i64].new() }, count: 0 } }\nfn f(t: Tree, id: Id[Node]) -> usize {\n    ref x = t.nodes.get(id)\n    const s = x.name.as_str()\n    const ks = x.kids[..]\n    show(x.name)\n    s.len() + ks.len()\n}\nfn main() {}\n"),
    ] {
        assert_eq!(verdict(name, source), "true", "{name}");
        assert!(check_accepts(name, source), "{name}: check rejects it");
    }
    for (name, source) in [
        ("second_origin_local_moved", "enum Kind { Num(i64), Word(String), End }\nstruct Node { kind: Kind, name: String, n: i64, kids: List[i64] }\nstruct Tree { nodes: Arena[Node], head: Node, count: i64 }\nfn pick(t: Tree, k: i64) -> ref Node { t.head }\nfn either(a: Tree, b: Tree) -> ref Node { a.head }\nfn weigh(n: Node) -> i64 { n.n }\nfn show(s: String) {}\nfn eat_tree(take t: Tree) {}\nfn mk() -> Tree { Tree { nodes: Arena[Node].new(), head: Node { kind: Kind.End, name: \"a\".to_string(), n: 1, kids: List[i64].new() }, count: 0 } }\nfn f(t: Tree) {\n    const o = mk()\n    ref x = either(t, o)\n    eat_tree(take o)\n    show(x.name)\n}\nfn main() {}\n"),
        ("take_param_moved", "enum Kind { Num(i64), Word(String), End }\nstruct Node { kind: Kind, name: String, n: i64, kids: List[i64] }\nstruct Tree { nodes: Arena[Node], head: Node, count: i64 }\nfn pick(t: Tree, k: i64) -> ref Node { t.head }\nfn either(a: Tree, b: Tree) -> ref Node { a.head }\nfn weigh(n: Node) -> i64 { n.n }\nfn show(s: String) {}\nfn eat_tree(take t: Tree) {}\nfn mk() -> Tree { Tree { nodes: Arena[Node].new(), head: Node { kind: Kind.End, name: \"a\".to_string(), n: 1, kids: List[i64].new() }, count: 0 } }\nfn f(take t: Tree) {\n    ref x = pick(t, 0)\n    eat_tree(take t)\n    show(x.name)\n}\nfn main() {}\n"),
    ] {
        assert_eq!(verdict(name, source), "false", "{name}");
        assert!(!check_accepts(name, source), "{name}: check accepts it");
    }
}

/// A temporary holding a still referent belongs to its binding's block.
/// Check that at the store, before liveness ends an unused view's watch.
#[test]
fn still_slot_depth_is_checked_even_without_a_use() {
    for (name, source) in [
        ("depth_alias", "struct N { name: String, kids: List[i64] }\nfn get(n: N) -> ref String { n.name }\nenum E { A(String), B }\nfn f(a: Arena[E], i: Id[E]) { const s = { ref x = a.get(i); match x { .A(w) => w.as_str(), .B => \"\" } } }\nfn main() {}\n"),
        ("depth_arena", "struct N { name: String, kids: List[i64] }\nfn get(n: N) -> ref String { n.name }\nfn f(a: Arena[N], i: Id[N]) { const s = { ref x = a.get(i); x.name.as_str() } }\nfn main() {}\n"),
        ("depth_copies", "struct N { name: String, kids: List[i64] }\nfn get(n: N) -> ref String { n.name }\nfn f(n: N) { const s = { const x = get(n); const a = x.as_str(); const b = a; b } }\nfn main() {}\n"),
        ("depth_graph", "struct N { name: String, kids: List[i64] }\nfn get(n: N) -> ref String { n.name }\nfn f(n: N) { const s = { ref x = get(n); x.as_str() } }\nfn main() {}\n"),
        ("depth_slice", "struct N { name: String, kids: List[i64] }\nfn get(n: N) -> ref String { n.name }\nfn f(a: Arena[N], i: Id[N]) { const s = { ref x = a.get(i); x.kids[..] } }\nfn main() {}\n"),
    ] {
        let reference = run("check", name, source);
        assert!(String::from_utf8_lossy(&reference.stderr).contains("E0614"), "{name}");
        let pilot = run("oc", name, source);
        assert_eq!(pilot.status.code(), Some(3), "{name}");
        assert!(String::from_utf8_lossy(&pilot.stderr).contains("ends before the view"), "{name}");
    }
}

/// A view a call returned whose origin is then written: [own.ref.return]
/// keeps the origin borrowed while the view is used, `check` accepts
/// these (#217), and the MIR rejects them. None is a still view: the
/// origin is a local or a `mut` parameter.
#[test]
fn a_view_of_what_may_change_is_a_loan() {
    for (name, source) in [
        ("local_origin_write", "enum Kind { Num(i64), Word(String), End }\nstruct Node { kind: Kind, name: String, n: i64, kids: List[i64] }\nstruct Tree { nodes: Arena[Node], head: Node, count: i64 }\nfn pick(t: Tree, k: i64) -> ref Node { t.head }\nfn either(a: Tree, b: Tree) -> ref Node { a.head }\nfn weigh(n: Node) -> i64 { n.n }\nfn show(s: String) {}\nfn eat_tree(take t: Tree) {}\nfn mk() -> Tree { Tree { nodes: Arena[Node].new(), head: Node { kind: Kind.End, name: \"a\".to_string(), n: 1, kids: List[i64].new() }, count: 0 } }\nfn f(t: Tree) {\n    var t2 = mk()\n    ref x = pick(t2, 0)\n    t2.head.name.push_str(\"x\")\n    show(x.name)\n    show(t.head.name)\n}\nfn main() {}\n"),
        ("mut_param_origin_write", "enum Kind { Num(i64), Word(String), End }\nstruct Node { kind: Kind, name: String, n: i64, kids: List[i64] }\nstruct Tree { nodes: Arena[Node], head: Node, count: i64 }\nfn pick(t: Tree, k: i64) -> ref Node { t.head }\nfn weigh(n: Node) -> i64 { n.n }\nfn show(s: String) {}\nfn eat(take n: Node) {}\nfn bump(mut n: Node) { n.n = n.n + 1 }\nfn f(mut t: Tree) {\n    ref x = pick(t, 0)\n    t.head.name.push_str(\"x\")\n    show(x.name)\n}\nfn main() {}\n"),
        ("owned_origin_write", "enum Kind { Num(i64), Word(String), End }\nstruct Node { kind: Kind, name: String, n: i64, kids: List[i64] }\nstruct Tree { nodes: Arena[Node], head: Node, count: i64 }\nfn pick(t: Tree, k: i64) -> ref Node { t.head }\nfn weigh(n: Node) -> i64 { n.n }\nfn show(s: String) {}\nfn eat(take n: Node) {}\nfn bump(mut n: Node) { n.n = n.n + 1 }\nfn mk() -> Tree { Tree { nodes: Arena[Node].new(), head: Node { kind: Kind.End, name: \"a\".to_string(), n: 1, kids: List[i64].new() }, count: 0 } }\nfn main() {\n    var t = mk()\n    ref x = pick(t, 0)\n    t.head.name.push_str(\"x\")\n    show(x.name)\n}\n"),
    ] {
        assert_eq!(verdict(name, source), "false", "{name}");
        assert!(check_accepts(name, source), "{name}: check now rejects it; move it to `still_pairs`");
    }
}

/// Refused, never approximated: a move out of what a `ref` views, a view
/// of a temporary, a still `ref` or a view of one returned, and a view of
/// one carried out of its block.
#[test]
fn unbuilt_still_forms_are_refused() {
    // With whether `check` accepts the program.
    for (name, source, accepted) in [
        ("esc_binding", "enum Kind { Num(i64), Word(String), End }\nstruct Node { kind: Kind, name: String, n: i64, kids: List[i64] }\nstruct Tree { nodes: Arena[Node], head: Node, count: i64 }\nfn pick(t: Tree, k: i64) -> ref Node { t.head }\nfn show(s: str) {}\nfn n(xs: [i64]) -> usize { xs.len() }\nfn f(t: Tree, id: Id[Node]) {\n    var s = \"none\"\n    {\n        ref x = t.nodes.get(id)\n        if x.kind is .Word(w) {\n            s = w.as_str()\n        }\n    }\n    show(s)\n}\nfn main() {}\n", false),
        ("esc_block_value", "enum Kind { Num(i64), Word(String), End }\nstruct Node { kind: Kind, name: String, n: i64, kids: List[i64] }\nstruct Tree { nodes: Arena[Node], head: Node, count: i64 }\nfn pick(t: Tree, k: i64) -> ref Node { t.head }\nfn show(s: str) {}\nfn n(xs: [i64]) -> usize { xs.len() }\nfn f(t: Tree, id: Id[Node]) {\n    const s = {\n        ref x = t.nodes.get(id)\n        x.name.as_str()\n    }\n    show(s)\n}\nfn main() {}\n", false),
        ("esc_slice", "enum Kind { Num(i64), Word(String), End }\nstruct Node { kind: Kind, name: String, n: i64, kids: List[i64] }\nstruct Tree { nodes: Arena[Node], head: Node, count: i64 }\nfn pick(t: Tree, k: i64) -> ref Node { t.head }\nfn show(s: str) {}\nfn n(xs: [i64]) -> usize { xs.len() }\nfn f(t: Tree, id: Id[Node]) -> usize {\n    const ks = {\n        ref x = pick(t, 0)\n        x.kids[..]\n    }\n    n(ks)\n}\nfn main() {}\n", false),
        ("esc_direct", "enum Kind { Num(i64), Word(String), End }\nstruct Node { kind: Kind, name: String, n: i64, kids: List[i64] }\nstruct Tree { nodes: Arena[Node], head: Node, count: i64 }\nfn pick(t: Tree, k: i64) -> ref Node { t.head }\nfn show(s: str) {}\nfn n(xs: [i64]) -> usize { xs.len() }\nfn f(t: Tree, id: Id[Node]) {\n    const s = t.nodes.get(id).name.as_str()\n    show(s)\n    const ks = pick(t, 0).kids[..]\n    show(s)\n    const k = n(ks)\n}\nfn main() {}\n", false),
        ("esc_if_value", "enum Kind { Num(i64), Word(String), End }\nstruct Node { kind: Kind, name: String, n: i64, kids: List[i64] }\nstruct Tree { nodes: Arena[Node], head: Node, count: i64 }\nfn pick(t: Tree, k: i64) -> ref Node { t.head }\nfn show(s: str) {}\nfn n(xs: [i64]) -> usize { xs.len() }\nfn f(t: Tree, id: Id[Node], c: bool) {\n    const s = if c {\n        ref x = t.nodes.get(id)\n        x.name.as_str()\n    } else {\n        \"none\"\n    }\n    show(s)\n}\nfn main() {}\n", false),
        ("esc_loop_carry", "enum Kind { Num(i64), Word(String), End }\nstruct Node { kind: Kind, name: String, n: i64, kids: List[i64] }\nstruct Tree { nodes: Arena[Node], head: Node, count: i64 }\nfn pick(t: Tree, k: i64) -> ref Node { t.head }\nfn show(s: str) {}\nfn n(xs: [i64]) -> usize { xs.len() }\nfn f(t: Tree, ids: List[Id[Node]]) {\n    var s = \"none\"\n    for id in ids {\n        show(s)\n        ref x = t.nodes.get(id)\n        s = x.name.as_str()\n    }\n    show(s)\n}\nfn main() {}\n", false),
        ("esc_var_view", "enum Kind { Num(i64), Word(String), End }\nstruct Node { kind: Kind, name: String, n: i64, kids: List[i64] }\nstruct Tree { nodes: Arena[Node], head: Node, count: i64 }\nfn pick(t: Tree, k: i64) -> ref Node { t.head }\nfn show(s: str) {}\nfn n(xs: [i64]) -> usize { xs.len() }\nfn f(t: Tree, id: Id[Node]) {\n    var s = \"none\"\n    {\n        ref x = t.nodes.get(id)\n        s = x.name.as_str()\n    }\n    show(s)\n}\nfn main() {}\n", false),
        ("ref_move_out", "enum Kind { Num(i64), Word(String), End }\nstruct Node { kind: Kind, name: String, n: i64, kids: List[i64] }\nstruct Tree { nodes: Arena[Node], head: Node, count: i64 }\nfn pick(t: Tree, k: i64) -> ref Node { t.head }\nfn weigh(n: Node) -> i64 { n.n }\nfn show(s: String) {}\nfn eat(take n: Node) {}\nfn bump(mut n: Node) { n.n = n.n + 1 }\nfn f(t: Tree, id: Id[Node]) {\n    ref x = t.nodes.get(id)\n    show(take x.name)\n}\nfn main() {}\n", false),
        ("ref_take_whole", "enum Kind { Num(i64), Word(String), End }\nstruct Node { kind: Kind, name: String, n: i64, kids: List[i64] }\nstruct Tree { nodes: Arena[Node], head: Node, count: i64 }\nfn pick(t: Tree, k: i64) -> ref Node { t.head }\nfn weigh(n: Node) -> i64 { n.n }\nfn show(s: String) {}\nfn eat(take n: Node) {}\nfn bump(mut n: Node) { n.n = n.n + 1 }\nfn f(t: Tree) {\n    ref x = pick(t, 0)\n    eat(take x)\n}\nfn main() {}\n", false),
        ("still_part_returned", "enum Kind { Num(i64), Word(String), End }\nstruct Node { kind: Kind, name: String, n: i64, kids: List[i64] }\nstruct Tree { nodes: Arena[Node], head: Node, count: i64 }\nfn pick(t: Tree, k: i64) -> ref Node { t.head }\nfn either(a: Tree, b: Tree) -> ref Node { a.head }\nfn weigh(n: Node) -> i64 { n.n }\nfn show(s: String) {}\nfn eat_tree(take t: Tree) {}\nfn mk() -> Tree { Tree { nodes: Arena[Node].new(), head: Node { kind: Kind.End, name: \"a\".to_string(), n: 1, kids: List[i64].new() }, count: 0 } }\nfn f(t: Tree, id: Id[Node]) -> str {\n    ref x = t.nodes.get(id)\n    x.name.as_str()\n}\nfn main() {}\n", false),
        ("temp_origin", "enum Kind { Num(i64), Word(String), End }\nstruct Node { kind: Kind, name: String, n: i64, kids: List[i64] }\nstruct Tree { nodes: Arena[Node], head: Node, count: i64 }\nfn pick(t: Tree, k: i64) -> ref Node { t.head }\nfn weigh(n: Node) -> i64 { n.n }\nfn show(s: String) {}\nfn eat(take n: Node) {}\nfn bump(mut n: Node) { n.n = n.n + 1 }\nfn mk() -> Tree { Tree { nodes: Arena[Node].new(), head: Node { kind: Kind.End, name: \"a\".to_string(), n: 1, kids: List[i64].new() }, count: 0 } }\nfn main() {\n    ref x = pick(mk(), 0)\n    show(x.name)\n}\n", false),
        ("still_returned", "enum Kind { Num(i64), Word(String), End }\nstruct Node { kind: Kind, name: String, n: i64, kids: List[i64] }\nstruct Tree { nodes: Arena[Node], head: Node, count: i64 }\nfn pick(t: Tree, k: i64) -> ref Node { t.head }\nfn either(a: Tree, b: Tree) -> ref Node { a.head }\nfn weigh(n: Node) -> i64 { n.n }\nfn show(s: String) {}\nfn eat_tree(take t: Tree) {}\nfn mk() -> Tree { Tree { nodes: Arena[Node].new(), head: Node { kind: Kind.End, name: \"a\".to_string(), n: 1, kids: List[i64].new() }, count: 0 } }\nfn f(t: Tree, id: Id[Node]) -> ref Node {\n    ref x = t.nodes.get(id)\n    x\n}\nfn main() {}\n", true),
    ] {
        assert_eq!(verdict(name, source), "refused", "{name}");
        assert_eq!(check_accepts(name, source), accepted, "{name}: check");
    }
}

/// A copied field is independent of the view, but copying it must read
/// the owner before the view loan is released. Earlier holds stay live.
#[test]
fn copy_through_returned_view() {
    let prelude = r#"copy struct Span { lo: i64, hi: i64 }
copy enum Mark { At(Span), End }
struct Row { span: Span, mark: Mark, text: String }
fn pick(r: Row) -> ref Row { r }
fn either(a: Row, b: Row) -> ref Row { a }
fn eat(take r: Row) {}
fn change(mut r: Row) -> i64 { r.text.clear(); 1 }
fn both(s: Span, k: i64) -> i64 { s.lo + k }
fn held(a: Row, s: Span, k: i64) -> i64 { a.span.hi + s.hi + k }
"#;
    for (name, params, body, want) in [
        ("vc_arg", "mut r: Row", "both(pick(r).span, change(mut r))", "true"),
        ("vc_outer", "mut r: Row, mut a: Row", "held(a, pick(r).span, change(mut a))", "false"),
        ("vc_release", "mut r: Row, mut a: Row", "held(a, pick(r).span, change(mut r))", "true"),
        ("vc_still", "r: Row", "const s = pick(r).span; s.lo", "true"),
        ("vc_copy", "take r: Row", "const s = pick(r).span; eat(take r); s.hi", "true"),
        ("vc_moved", "take r: Row", "eat(take r); const s = pick(r).span; s.hi", "false"),
        ("vc_after", "take r: Row", "const s = pick(r).span; eat(take r); eat(take r); s.lo", "false"),
        ("vc_enum", "r: Row", "match pick(r).mark { .At(s) => s.lo, .End => 0 }", "true"),
        (
            "vc_origins",
            "take a: Row, take b: Row",
            "const s = either(a, b).span; eat(take a); eat(take b); s.lo",
            "true",
        ),
        (
            "vc_bad_origin",
            "take a: Row, take b: Row",
            "eat(take b); const s = either(a, b).span; s.lo",
            "false",
        ),
        ("vc_noncopy", "take r: Row", "const t = pick(r).text; t.len() as! i64", "refused"),
    ] {
        let source = format!("{prelude}fn f({params}) -> i64 {{ {body} }}\nfn main() {{}}\n");
        assert_eq!(verdict(name, &source), want, "{name}");
        // `check` releases the first argument of held too soon (#217).
        assert_eq!(check_accepts(name, &source), want == "true" || name == "vc_outer", "{name}");
    }
}

#[test]
fn returned_view_copy_boundaries() {
    let unit = "struct Row { marker: (), text: String }\n\
                fn pick(r: Row) -> ref Row { r }\n\
                fn f(take r: Row) { const u = pick(r).marker; u }\nfn main() {}\n";
    let scoped = "fn pick(r: Option[str]) -> ref Option[str] { r }\n\
                  fn f(r: Option[str]) { const u = pick(r); println(\"ok\") }\nfn main() {}\n";
    assert_eq!(verdict("vc_unit", unit), "true");
    assert_eq!(verdict("vc_scoped", scoped), "refused");
}

/// The grant names the referent. An index still runs, and a returned
/// reference selects a real part of the parameter: an element, its list.
#[test]
fn shared_reference_parameter_places() {
    let prelude = r#"enum Item { Num(i64), Text(String), End }
struct Row { count: i64, name: String, names: List[String], item: Item }
fn see(s: String) -> usize { s.len() }
fn consume(take s: String) -> usize { 0 }
fn count(xs: [String]) -> usize { xs.len() }
"#;
    for (name, function, want, checked) in [
        ("rp_copy", "fn f(r: ref Row) -> i64 { r.count }", "true", true),
        ("rp_lend", "fn f(r: ref Row) -> usize { see(r.name) }", "true", true),
        ("rp_slice", "fn f(r: ref Row) -> usize { count(r.names[..]) }", "true", true),
        ("rp_match", "fn f(i: ref Item) -> usize { match i { .Text(x) => see(x), _ => 0 } }", "true", true),
        (
            "rp_part",
            "fn f(r: ref Row) -> usize { match r.item { .Text(x) => see(x), _ => 0 } }",
            "true",
            true,
        ),
        ("rp_project", "fn f(r: ref Row) -> ref String { r.name }", "true", true),
        (
            "rp_index",
            "fn f(r: ref Row, take x: String) -> usize { ref a = r.names[consume(take x)]; see(a) }",
            "true",
            true,
        ),
        (
            "rp_index_move",
            "fn f(r: ref Row, take x: String) -> usize { ref a = r.names[consume(take x)]; see(x) + see(a) }",
            "false",
            false,
        ),
        // An element is returned as the list's leaf, a real part of `r`.
        ("rp_escape", "fn f(r: ref Row) -> ref String { r.names[0] }", "true", true),
        ("rp_move", "fn f(r: ref Row) -> String { r.name }", "refused", false),
        ("rp_mut", "fn f(r: mut ref Row) -> usize { r.name.len() }", "refused", true),
        ("rp_take", "fn f(take r: ref Row) -> usize { r.name.len() }", "refused", true),
        (
            "rp_caller",
            "fn f(r: ref Row) -> usize { r.name.len() }\nfn g(r: Row) -> usize { f(r) }",
            "true",
            true,
        ),
    ] {
        let source = format!("{prelude}{function}\nfn main() {{}}\n");
        assert_eq!(verdict(name, &source), want, "{name}");
        assert_eq!(check_accepts(name, &source), checked, "{name}: check");
    }
}

/// Even a copy referent is lent in place. Forwarding that loan does not
/// copy the referent or shorten the caller's obligation to keep it live.
#[test]
fn shared_reference_inputs() {
    let prelude = r#"struct Pair { a: i64, b: String }
fn pick(n: ref i64, x: i64) -> i64 { n + x }
fn before(x: i64, n: ref i64) -> i64 { pick(n, x) }
fn get(p: ref Pair, x: i64) -> i64 { p.a + x }
fn bump(mut n: i64) -> i64 { n += 1; n }
fn edit(mut s: String) -> i64 { s.clear(); 0 }
fn consume(take s: String) -> usize { s.len() }
fn clear(mut xs: List[Pair]) -> i64 { xs.clear(); 0 }
fn view(p: ref Pair) -> ref String { p.b }
fn alias(p: Pair) -> ref Pair { p }
impl Pair { fn add(mut self, n: ref i64, x: i64) { self.a += pick(n, x) } }
"#;
    for (name, body, want) in [
        ("ri_copy", "pick(p.a, bump(mut p.a))", "false"),
        ("ri_before", "before(bump(mut p.a), p.a)", "true"),
        ("ri_release", "const _ = pick(p.a, 1); bump(mut p.a)", "true"),
        ("ri_disjoint", "pick(p.a, edit(mut p.b))", "true"),
        ("ri_overlap", "get(p, edit(mut p.b))", "false"),
        ("ri_index", "get(xs[consume(take s)], 0)", "true"),
        ("ri_move", "const _ = get(xs[consume(take s)], 0); s.len() as! i64", "false"),
        ("ri_clear", "get(xs[0], clear(mut xs))", "false"),
        ("ri_element", "for x in xs { const _ = get(x, 0) }; 0", "true"),
        ("ri_receiver", "q.add(p.a, q.a); 0", "true"),
        ("ri_later", "q.add(p.a, bump(mut p.a)); 0", "false"),
        ("ri_uninit", "var n: i64; pick(n, 0)", "false"),
        ("ri_local", "const v = alias(p); get(v, 0)", "refused"),
        ("ri_computed", "get(alias(p), 0)", "refused"),
        ("ri_view", "view(p).len() as! i64", "refused"),
    ] {
        let source = format!("{prelude}fn f(mut p: Pair, mut q: Pair, mut xs: List[Pair], take s: String) -> i64 {{ {body} }}\nfn main() {{}}\n");
        assert_eq!(verdict(name, &source), want, "{name}");
        assert_eq!(check_accepts(name, &source), want != "false", "{name}: check");
    }
    for (name, body, ok) in [
        ("ri_parent", "ref r = p; pick(r.a, edit(mut p.b))", false),
        ("ri_parent_ok", "ref r = p; pick(r.a, edit(mut q.b))", true),
        ("ri_parent_move", "ref r = p; pick(r.a, consume(take p.b) as! i64)", false),
        ("ri_parent_end", "ref r = p; const _ = pick(r.a, 1); edit(mut p.b)", true),
        ("ri_parent_receiver", "ref r = p; q.add(r.a, edit(mut p.b)); 0", false),
        ("ri_index_effect", "get(p, get(xs[consume(take p.b)], 0))", false),
    ] {
        let source = format!("{prelude}fn f(mut q: Pair, mut xs: List[Pair]) -> i64 {{ var p = Pair {{ a: 1, b: \"s\".to_string() }}; {body} }}\nfn main() {{}}\n");
        assert_eq!(verdict(name, &source), ok.to_string(), "{name}");
        assert_eq!(check_accepts(name, &source), ok, "{name}: check");
    }
}

/// Forward the shared parameter's grant, not a frozen copy of the
/// returned storage. The continuation must still check later moves.
#[test]
fn forwarded_reference_views() {
    let good = include_str!("../../formal/oracle/og_ref_param.and");
    let bad = include_str!("../../formal/oracle/og_ref_param_bad.and");
    assert_eq!(verdict("rf_good", good), "true");
    assert_eq!(verdict("rf_bad", bad), "false");
    let prelude = r#"struct Pair { a: i64, b: String }
fn text(p: ref Pair) -> ref String { p.b }
fn number(p: ref Pair) -> ref i64 { p.a }
fn either(p: ref Pair, q: ref Pair) -> ref String { p.b }
fn alias(p: Pair) -> ref Pair { p }
fn eat(take x: String) {}
"#;
    for (name, body, want) in [
        ("rf_named", "const v = text(p); v.len()", "true"),
        ("rf_copy", "const n = number(p) as! usize; eat(take s); n", "true"),
        ("rf_after", "const v = text(p); const n = v.len(); eat(take s); n + s.len()", "false"),
        ("rf_copy_after", "const n = number(p) as! usize; eat(take s); n + s.len()", "false"),
        ("rf_other", "const v = text(q); q.b.clear(); v.len()", "refused"),
        ("rf_two", "const v = either(p, p); v.len()", "refused"),
        ("rf_held", "const v = alias(q); const r = text(v); r.len()", "refused"),
    ] {
        let source = format!(
            "{prelude}fn f(p: ref Pair, mut q: Pair, take s: String) -> usize {{ {body} }}\nfn main() {{}}\n"
        );
        assert_eq!(verdict(name, &source), want, "{name}");
        assert_eq!(check_accepts(name, &source), want != "false", "{name}: check");
        if name == "rf_named" {
            let out = run("oc-mir", name, &source);
            assert!(out.status.success());
            assert!(String::from_utf8_lossy(&out.stdout).contains("view #0 = call f0(lend p0)"));
        }
    }
}

/// A text read can borrow the projected parameter grant. It cannot
/// materialize a view or skip the evaluation of a byte index.
#[test]
fn shared_text_receiver() {
    let prelude = r#"scoped struct Reader { pos: usize, src: str }
fn index(take s: String) -> usize { s.len() }
fn size(t: str) -> usize { t.len() }
fn pass(t: str) -> str { t }
"#;
    for (name, function, want) in [
        ("text_field_len", "fn f(r: Reader) -> usize { r.src.len() }", "true"),
        ("text_field_computed", "fn f(r: Reader, take s: String) -> u8 { r.src.byte_at(index(take s)) }", "true"),
        ("text_field_moved", "fn f(r: Reader, take s: String) -> usize { const _ = r.src.byte_at(index(take s)); s.len() }", "false"),
        ("text_field_bad_before", "fn f(r: Reader, take s: String) -> u8 { const _ = index(take s); r.src.byte_at(index(take s)) }", "false"),
        ("text_field_mut", "fn f(mut r: Reader) -> usize { r.src.len() }", "true"),
        ("text_field_take", "fn f(take r: Reader) -> usize { r.src.len() }", "refused"),
        ("text_field_name", "fn f(r: Reader) -> usize { const v = r.src; v.len() }", "refused"),
        ("text_field_return", "fn f(r: Reader) -> str { r.src }", "refused"),
        ("text_field_view", "fn f(r: Reader) -> usize { pass(r.src).len() }", "refused"),
        ("text_field_call", "fn f(r: Reader) -> usize { size(r.src) }", "refused"),
        ("text_field_compare", "fn f(r: Reader) -> bool { r.src == \"x\" }", "refused"),
        ("text_field_format", "fn f(r: Reader) { println(r.src) }", "refused"),
        ("text_field_local", "fn f(t: str) -> usize { const r = Reader { pos: 0, src: t }; r.src.len() }", "refused"),
        ("text_field_write", "fn f(mut r: Reader) -> usize { r.src = \"x\"; r.src.len() }", "refused"),
        ("text_field_byte", "fn f(r: Reader, i: usize, b: u8) -> bool ensures result == (i < r.src.len() && r.src.byte_at(i) == b) { i < r.src.len() && r.src.byte_at(i) == b }", "true"),
    ] {
        let source = format!("{prelude}{function}\nfn main() {{}}\n");
        assert_eq!(check_accepts(name, &source), want != "false", "{name}: check");
        assert_eq!(verdict(name, &source), want, "{name}");
        if name == "text_field_computed" {
            let out = run("oc-mir", name, &source);
            assert!(out.status.success());
            let mir = String::from_utf8(out.stdout).unwrap();
            let (_, held) = mir.split_once("hold #0 shared p0.1").unwrap();
            let (index, _) = held.split_once("release #0").unwrap();
            assert_eq!(index.matches("call f0(move s1)").count(), 1);
        }
    }
}

/// A predicate reads the existing field grant, even when a later
/// argument has to run first. The graph must still call its real body.
#[test]
fn projected_text_predicate() {
    let prelude = r#"scoped struct Reader { pos: usize, src: str }
pure fn fits(s: str, n: usize) -> bool { s.len() >= n }
fn other(s: str) -> bool { s.len() == 0 }
fn index(take s: String) -> usize { s.len() }
"#;
    for (name, function, want) in [
        ("pred_field", "fn f(r: Reader) -> bool { fits(r.src, r.pos) }", "true"),
        ("pred_index", "fn f(r: Reader, take s: String) -> bool { fits(r.src, index(take s)) }", "true"),
        (
            "pred_index_bad",
            "fn f(r: Reader, take s: String) -> bool { const _ = fits(r.src, index(take s)); s.len() > 0 }",
            "false",
        ),
        ("pred_mut", "fn f(mut r: Reader) -> bool { fits(r.src, r.pos) }", "true"),
        ("pred_impure", "fn f(r: Reader) -> bool { other(r.src) }", "refused"),
        (
            "pred_local",
            "fn f(t: str) -> bool { const r = Reader { pos: 0, src: t }; fits(r.src, 0) }",
            "refused",
        ),
    ] {
        let source = format!("{prelude}{function}\nfn main() {{}}\n");
        assert_eq!(check_accepts(name, &source), want != "false", "{name}: check");
        assert_eq!(verdict(name, &source), want, "{name}");
        if name == "pred_index" {
            let out = run("oc-mir", name, &source);
            assert!(out.status.success());
            let mir = String::from_utf8(out.stdout).unwrap();
            let (_, held) = mir.split_once("hold #0 shared p0.1").unwrap();
            let (args, after) = held.split_once("call f0(held #0,").unwrap();
            assert_eq!(args.matches("call f2(move s1)").count(), 1);
            assert!(after.contains("release #0"));
        }
    }
}

/// Lend only the original parameter grant. The caller neither copies
/// the scoped struct into a slot nor substitutes a stand-in for the callee.
#[test]
fn shared_scoped_grants() {
    let prelude = r#"scoped struct Reader { pos: usize, src: str }
fn read(r: Reader, i: usize) -> u8 { r.src.byte_at(i) }
fn index(take s: String) -> usize { s.len() }
"#;
    for (name, function, want, checked) in [
        ("grant_direct", "fn f(r: Reader) -> u8 { read(r, r.pos) }", "true", true),
        ("grant_nonzero", "fn f(i: usize, r: Reader) -> u8 { read(r, i) }", "true", true),
        ("grant_next", "fn f(r: Reader, take s: String) -> u8 { read(r, index(take s)) }", "true", true),
        ("grant_after", "fn f(r: Reader, take s: String) -> usize { const _ = read(r, index(take s)); s.len() }", "false", false),
        ("grant_prior", "fn f(r: Reader, take s: String) -> u8 { const _ = index(take s); read(r, index(take s)) }", "false", false),
        ("grant_callee_bad", "fn broken(r: Reader) -> usize { var i: usize; i + r.pos }\nfn f(r: Reader) -> usize { broken(r) }", "false", false),
        ("grant_chain", "impl Reader { fn one(self) -> u8? { Some(read(self, self.pos)) } fn first(self) -> u8? { self.one() } }", "true", true),
        ("grant_arg2", "fn pick(i: usize, r: Reader) -> u8 { read(r, i) }\nfn f(r: Reader) -> u8 { pick(0, r) }", "true", true),
        ("grant_double", "fn both(r: Reader, q: Reader) -> bool { r.pos == q.pos }\nfn f(r: Reader) -> bool { both(r, r) }", "true", true),
        ("grant_mut", "fn f(mut r: Reader) -> u8 { read(r, r.pos) }", "true", true),
        ("grant_local", "fn f(s: str) -> u8 { const r = Reader { pos: 0, src: s }; read(r, 0) }", "refused", true),
        ("grant_alias", "fn f(r: Reader) -> u8 { ref q = r; read(q, 0) }", "refused", true),
        ("grant_take", "fn f(take r: Reader) -> u8 { read(r, 0) }", "refused", true),
        ("grant_view", "fn label(r: Reader) -> str { r.src }\nfn f(r: Reader) -> str { label(r) }", "refused", true),
        ("grant_returned", "fn id(r: Reader) -> Reader { r }\nfn f(r: Reader) -> Reader { id(r) }", "refused", false),
        ("grant_adapter", "struct Pair { x: usize, y: usize }\nfn by(r: Reader, p: Pair) -> u8 { read(r, p.x) }\nfn f(r: Reader, xs: List[Pair]) -> u8 { by(r, xs[0]) }", "refused", true),
        ("grant_whole", "struct Pair { x: usize, y: usize }\nfn by(r: Reader, p: Pair) -> u8 { read(r, p.x) }\nfn f(r: Reader, p: Pair) -> u8 { by(r, p) }", "true", true),
        ("grant_write", "fn edit(mut r: Reader) { r.pos = 1 }\nfn f(mut r: Reader) { edit(mut r) }", "true", true),
        ("grant_write_src", "fn edit(mut r: Reader) { r.src = \"x\" }\nfn f(mut r: Reader) { edit(mut r) }", "refused", true),
        ("grant_project", "scoped struct Outer { r: Reader }\nfn f(o: Outer) -> u8 { read(o.r, 0) }", "refused", true),
    ] {
        let source = format!("{prelude}{function}\nfn main() {{}}\n");
        assert_eq!(check_accepts(name, &source), checked, "{name}: check");
        assert_eq!(verdict(name, &source), want, "{name}");
        if name == "grant_next" {
            let out = run("oc-mir", name, &source);
            assert!(out.status.success());
            let mir = String::from_utf8(out.stdout).unwrap();
            let (_, held) = mir.split_once("hold #0 shared p0\n").unwrap();
            let (setup, rest) = held.split_once("call f0(held #0,").unwrap();
            assert!(setup.contains("call f1(move s1)"));
            assert_eq!(mir.matches("call f1(").count(), 1);
            assert!(!setup.contains("release #0"));
            assert!(rest.contains("release #0"));
        }
    }
}

/// The callee borrows the entire parameter shared. A later argument
/// cannot change even an ordinary field, but the caller may do so once
/// the call returns. Check the hold with a nonzero parameter index.
#[test]
fn shared_read_from_mutable_grant() {
    let prelude = r#"scoped struct Reader { pos: usize, src: str }
fn read(r: Reader, i: usize) -> u8 { r.src.byte_at(i) }
fn index(take s: String) -> usize { s.len() }
fn change(mut i: usize) -> usize { i += 1; i }
"#;
    for (name, function, want, checked) in [
        ("mut_grant_after", "fn f(mut r: Reader) -> u8 { const b = read(r, r.pos); r.pos += 1; b }", "true", true),
        ("mut_grant_nonzero", "fn f(take s: String, mut r: Reader) -> u8 { const b = read(r, index(take s)); r.pos += 1; b }", "true", true),
        ("mut_grant_moved", "fn f(take s: String, mut r: Reader) -> usize { const _ = read(r, index(take s)); s.len() }", "false", false),
        ("mut_grant_conflict", "fn f(mut r: Reader) -> u8 { read(r, change(mut r.pos)) }", "false", true),
        ("mut_grant_assign", "fn f(mut r: Reader) -> u8 { read(r, { r.pos += 1; r.pos }) }", "false", true),
        ("mut_grant_disjoint", "fn f(mut r: Reader, mut i: usize) -> u8 { read(r, change(mut i)) }", "true", true),
        ("mut_grant_double", "fn both(r: Reader, q: Reader) -> bool { r.pos == q.pos }\nfn f(mut r: Reader) -> bool { both(r, r) }", "true", true),
        ("mut_grant_nested", "fn f(mut r: Reader) -> u8 { read(r, read(r, 0) as usize) }", "true", true),
        ("mut_grant_field", "fn f(mut r: Reader) -> u8 { r.src = \"x\"; read(r, 0) }", "refused", true),
        ("mut_grant_many", "scoped struct Two { first: str, second: str }\nfn size(x: Two) -> usize { x.first.len() + x.second.len() }\nfn f(mut x: Two) -> usize { size(x) }", "true", true),
        ("mut_grant_many_bad", "scoped struct Two { first: str, second: str }\nfn size(x: Two) -> usize { x.first.len() + x.second.len() }\nfn f(mut x: Two) -> usize { x.second = \"x\"; size(x) }", "refused", true),
        ("mut_grant_alias", "fn f(mut r: Reader) -> u8 { ref q = r; read(q, 0) }", "refused", true),
        ("mut_grant_adapter", "struct Pair { x: usize, y: usize }\nfn by(r: Reader, p: Pair) -> u8 { read(r, p.x) }\nfn f(mut r: Reader, xs: List[Pair]) -> u8 { by(r, xs[0]) }", "refused", true),
        ("mut_grant_view", "fn label(r: Reader) -> str { r.src }\nfn f(mut r: Reader) -> str { label(r) }", "refused", true),
    ] {
        let source = format!("{prelude}{function}\nfn main() {{}}\n");
        assert_eq!(check_accepts(name, &source), checked, "{name}: check");
        assert_eq!(verdict(name, &source), want, "{name}");
        if name == "mut_grant_nonzero" {
            let out = run("oc-mir", name, &source);
            assert!(out.status.success());
            let mir = String::from_utf8(out.stdout).unwrap();
            let (_, held) = mir.split_once("hold #0 shared p1\n").unwrap();
            let (during, after) = held.split_once("release #0").unwrap();
            let (setup, _) = during.split_once("call f0(held #0,").unwrap();
            assert!(setup.contains("call f1(move s0)"));
            assert_eq!(mir.matches("call f1(").count(), 1);
            assert!(after.contains("p1.0 ="));
        }
    }
}
