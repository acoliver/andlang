//! Elements of lists in the ownership MIR pilot (`andlang oc`,
//! compiler/src/oc_elem.and), in shadow: production admission is
//! unchanged. The graph keeps a list as one leaf, so an element lent,
//! copied or matched is the whole list.

mod fixtures;

use std::path::{Path, PathBuf};
use std::process::{Command, Output};
use std::sync::OnceLock;

fn compiler() -> &'static Path {
    static EXE: OnceLock<PathBuf> = OnceLock::new();
    EXE.get_or_init(|| fixtures::build_stage1("andlang-oc-elements-stage1"))
}

fn run(command: &str, name: &str, source: &str) -> Output {
    let file = Path::new(env!("CARGO_TARGET_TMPDIR")).join(format!("oce_{name}.and"));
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

/// An element, a `for` binding or a pattern binding of an element, lent
/// to a function taking the element whole, copied, or matched: each
/// program is decided as `check` decides it. The list stays borrowed
/// while the element is used.
#[test]
fn element_pairs() {
    for (name, source) in [
        ("clone_loop", "struct Item { kind: i64, name: String }\ncopy struct Pt { x: i64, y: i64 }\nenum Tok { Num(i64), Word(String), End }\nfn weigh(it: Item) -> i64 { it.kind }\nfn rename(mut it: Item) { it.name = \"z\".to_string() }\nfn norm(p: Pt) -> i64 { p.x + p.y }\nfn eat(take v: List[Item]) -> i64 { 0 }\nfn grow(mut v: List[Item]) -> i64 { v.push(Item { kind: 9, name: \"n\".to_string() }); 0 }\nfn mk() -> List[Item] {\n    var v = List[Item].new()\n    v.push(Item { kind: 1, name: \"a\".to_string() })\n    v\n}\nfn clone_item(it: Item) -> Item { Item { kind: it.kind, name: it.name.clone() } }\nfn clone_all(xs: [Item]) -> List[Item] {\n    var out = List[Item].new()\n    for x in xs {\n        out.push(clone_item(x))\n    }\n    out\n}\nfn main() {\n    const v = mk()\n    println(\"{clone_all(v[..]).len()}\")\n}\n"),
        ("copy_elem", "struct Item { kind: i64, name: String }\ncopy struct Pt { x: i64, y: i64 }\nenum Tok { Num(i64), Word(String), End }\nfn weigh(it: Item) -> i64 { it.kind }\nfn rename(mut it: Item) { it.name = \"z\".to_string() }\nfn norm(p: Pt) -> i64 { p.x + p.y }\nfn eat(take v: List[Item]) -> i64 { 0 }\nfn grow(mut v: List[Item]) -> i64 { v.push(Item { kind: 9, name: \"n\".to_string() }); 0 }\nfn mk() -> List[Item] {\n    var v = List[Item].new()\n    v.push(Item { kind: 1, name: \"a\".to_string() })\n    v\n}\nfn main() {\n    var ps = List[Pt].new()\n    ps.push(Pt { x: 1, y: 2 })\n    var n = 0\n    for p in ps {\n        n = n + norm(p)\n        const q = p\n        n = n + q.x\n    }\n    const r = ps[0]\n    println(\"{n + norm(ps[0]) + r.y}\")\n}\n"),
        ("field_of_elem", "struct Item { kind: i64, name: String }\ncopy struct Pt { x: i64, y: i64 }\nenum Tok { Num(i64), Word(String), End }\nfn weigh(it: Item) -> i64 { it.kind }\nfn rename(mut it: Item) { it.name = \"z\".to_string() }\nfn norm(p: Pt) -> i64 { p.x + p.y }\nfn eat(take v: List[Item]) -> i64 { 0 }\nfn grow(mut v: List[Item]) -> i64 { v.push(Item { kind: 9, name: \"n\".to_string() }); 0 }\nfn mk() -> List[Item] {\n    var v = List[Item].new()\n    v.push(Item { kind: 1, name: \"a\".to_string() })\n    v\n}\nfn len(s: String) -> usize { s.len() }\nfn main() {\n    const v = mk()\n    var n = 0\n    for it in v {\n        n = n + len(it.name)\n    }\n    println(\"{n + len(v[0].name)}\")\n}\n"),
        ("for_call", "struct Item { kind: i64, name: String }\ncopy struct Pt { x: i64, y: i64 }\nenum Tok { Num(i64), Word(String), End }\nfn weigh(it: Item) -> i64 { it.kind }\nfn rename(mut it: Item) { it.name = \"z\".to_string() }\nfn norm(p: Pt) -> i64 { p.x + p.y }\nfn eat(take v: List[Item]) -> i64 { 0 }\nfn grow(mut v: List[Item]) -> i64 { v.push(Item { kind: 9, name: \"n\".to_string() }); 0 }\nfn mk() -> List[Item] {\n    var v = List[Item].new()\n    v.push(Item { kind: 1, name: \"a\".to_string() })\n    v\n}\nfn main() {\n    const v = mk()\n    var n = 0\n    for it in v {\n        n = n + weigh(it)\n    }\n    println(\"{n}\")\n}\n"),
        ("for_slice_call", "struct Item { kind: i64, name: String }\ncopy struct Pt { x: i64, y: i64 }\nenum Tok { Num(i64), Word(String), End }\nfn weigh(it: Item) -> i64 { it.kind }\nfn rename(mut it: Item) { it.name = \"z\".to_string() }\nfn norm(p: Pt) -> i64 { p.x + p.y }\nfn eat(take v: List[Item]) -> i64 { 0 }\nfn grow(mut v: List[Item]) -> i64 { v.push(Item { kind: 9, name: \"n\".to_string() }); 0 }\nfn mk() -> List[Item] {\n    var v = List[Item].new()\n    v.push(Item { kind: 1, name: \"a\".to_string() })\n    v\n}\nfn all(ts: [Item]) -> i64 {\n    var n = 0\n    for t in ts {\n        n = n + weigh(t)\n    }\n    n\n}\nfn main() {\n    const v = mk()\n    println(\"{all(v[..])}\")\n}\n"),
        ("guard_reads_list", "fn long(xs: List[i64]) -> bool { xs.len() > 3 }\nfn classify(xs: List[i64]) -> i64 {\n    match xs[0] {\n        _ if long(xs) => 0,\n        1 => 1,\n        _ => 2,\n    }\n}\nfn main() {\n    var xs = List[i64].new()\n    xs.push(1)\n    println(\"{classify(xs)}\")\n}\n"),
        ("guard_reads_then_bind", "fn long(xs: List[String]) -> bool { xs.len() > 3 }\nfn main() {\n    var xs = List[String].new()\n    xs.push(\"hi\".to_string())\n    match xs[0] {\n        _ if long(xs) => {},\n        s => println(s),\n    }\n    xs.push(\"more\".to_string())\n}\n"),
        ("guard_then_wild", "enum T { A(String), B(String) }\nfn replace(mut xs: List[T]) -> bool {\n    xs = List[T].new()\n    false\n}\nfn grow(mut xs: List[T]) -> bool {\n    xs.push(T.B(\"b\".to_string()))\n    true\n}\nfn any(xs: List[T]) -> bool { xs.len() > 0 }\nfn mk() -> List[T] {\n    var xs = List[T].new()\n    xs.push(T.A(\"text\".to_string()))\n    xs\n}\nfn main() {\n    var xs = mk()\n    match xs[0] {\n        .B(_) => {},\n        _ if replace(mut xs) => {},\n        _ => println(\"other\"),\n    }\n}\n"),
        ("index_call", "struct Item { kind: i64, name: String }\ncopy struct Pt { x: i64, y: i64 }\nenum Tok { Num(i64), Word(String), End }\nfn weigh(it: Item) -> i64 { it.kind }\nfn rename(mut it: Item) { it.name = \"z\".to_string() }\nfn norm(p: Pt) -> i64 { p.x + p.y }\nfn eat(take v: List[Item]) -> i64 { 0 }\nfn grow(mut v: List[Item]) -> i64 { v.push(Item { kind: 9, name: \"n\".to_string() }); 0 }\nfn mk() -> List[Item] {\n    var v = List[Item].new()\n    v.push(Item { kind: 1, name: \"a\".to_string() })\n    v\n}\nfn main() {\n    var v = mk()\n    const a = weigh(v[0])\n    rename(mut v[0])\n    println(\"{a}\")\n}\n"),
        ("inner_index_reads", "fn len(s: String) -> usize { s.len() }\nfn main() {\n    var vs = List[List[String]].new()\n    var row = List[String].new()\n    row.push(\"s\".to_string())\n    vs.push(take row)\n    const j: usize = 0\n    println(\"{len(vs[0][j])} {len(vs[0][vs[0].len() - 1])}\")\n}\n"),
        ("inner_index_write", "fn pos(mut n: usize) -> usize {\n    n = n + 1\n    0\n}\nfn main() {\n    var vs = List[List[i64]].new()\n    var row = List[i64].new()\n    row.push(1)\n    vs.push(take row)\n    var calls: usize = 0\n    vs[0][pos(mut calls)] = 5\n    println(\"{vs[0][pos(mut calls)]} {calls}\")\n}\n"),
        ("lib_elem", "struct Item { kind: i64, name: String }\nenum Tok { Num(i64), Word(String), End }\nfn weigh(it: Item) -> i64 { it.kind }\nfn eat_item(take it: Item) -> i64 { it.kind }\nfn mk() -> List[Item] {\n    var v = List[Item].new()\n    v.push(Item { kind: 1, name: \"a\".to_string() })\n    v\n}\nfn main() {\n    var vs = List[List[i64]].new()\n    vs.push(List[i64].new())\n    var n: usize = 0\n    for xs in vs {\n        n = n + xs.len()\n    }\n    println(\"{n + vs[0].len()}\")\n}\n"),
        ("logic_copy_binding", "enum T { A(String), N(i64), B }\nfn g(mut o: T) -> bool {\n    o = T.B\n    true\n}\nfn main() {\n    var o = T.N(1)\n    o = T.N(2)\n    if g(mut o) && o is .N(k) {\n        println(\"{k}\")\n    }\n    o = T.B\n}\n"),
        ("logic_or_then_is", "enum T { A(String), B(String) }\nfn replace(mut xs: List[T]) -> bool {\n    xs = List[T].new()\n    false\n}\nfn grow(mut xs: List[T]) -> bool {\n    xs.push(T.B(\"b\".to_string()))\n    true\n}\nfn any(xs: List[T]) -> bool { xs.len() > 0 }\nfn mk() -> List[T] {\n    var xs = List[T].new()\n    xs.push(T.A(\"text\".to_string()))\n    xs\n}\nfn main() {\n    var o = T.A(\"text\".to_string())\n    const k = 3\n    if k > 5 || o is .A(_) {\n        println(\"yes\")\n    }\n    o = T.B(\"n\".to_string())\n}\n"),
        ("logic_value_put_back", "enum T { N(i64), B }\nfn eat(take s: String) {}\nfn show(s: String) {}\nfn main() {\n    const o = T.N(1)\n    var t = \"a\".to_string()\n    eat(take t)\n    if o is .N(k) && { t = \"b\".to_string(); true } {\n        show(t)\n    }\n}\n"),
        ("match_elem", "struct Item { kind: i64, name: String }\ncopy struct Pt { x: i64, y: i64 }\nenum Tok { Num(i64), Word(String), End }\nfn weigh(it: Item) -> i64 { it.kind }\nfn rename(mut it: Item) { it.name = \"z\".to_string() }\nfn norm(p: Pt) -> i64 { p.x + p.y }\nfn eat(take v: List[Item]) -> i64 { 0 }\nfn grow(mut v: List[Item]) -> i64 { v.push(Item { kind: 9, name: \"n\".to_string() }); 0 }\nfn mk() -> List[Item] {\n    var v = List[Item].new()\n    v.push(Item { kind: 1, name: \"a\".to_string() })\n    v\n}\nfn main() {\n    var ts = List[Tok].new()\n    ts.push(Tok.Num(1))\n    ts.push(Tok.Word(\"w\".to_string()))\n    var n = 0\n    for t in ts {\n        match t {\n            .Num(k) => { n = n + k },\n            .Word(s) => { n = n + (s.len() as! i64) },\n            .End => {},\n        }\n        if t is .Num(k) {\n            n = n + k\n        }\n    }\n    println(\"{n}\")\n}\n"),
        ("match_index", "struct Item { kind: i64, name: String }\ncopy struct Pt { x: i64, y: i64 }\nenum Tok { Num(i64), Word(String), End }\nfn weigh(it: Item) -> i64 { it.kind }\nfn rename(mut it: Item) { it.name = \"z\".to_string() }\nfn norm(p: Pt) -> i64 { p.x + p.y }\nfn eat(take v: List[Item]) -> i64 { 0 }\nfn grow(mut v: List[Item]) -> i64 { v.push(Item { kind: 9, name: \"n\".to_string() }); 0 }\nfn mk() -> List[Item] {\n    var v = List[Item].new()\n    v.push(Item { kind: 1, name: \"a\".to_string() })\n    v\n}\nfn main() {\n    var ts = List[Tok].new()\n    ts.push(Tok.Word(\"w\".to_string()))\n    match ts[0] {\n        .Word(s) => println(s),\n        _ => {},\n    }\n    ts.push(Tok.End)\n}\n"),
        ("match_then_write", "enum Tok { Num(i64), Word(String), End }\nfn main() {\n    var ts = List[Tok].new()\n    ts.push(Tok.Num(1))\n    var n = 0\n    match ts[0] {\n        .Num(k) => { n = k },\n        .Word(_) => { n = 2 },\n        .End => {},\n    }\n    ts.push(Tok.End)\n    match ts[0] {\n        .Num(_) => { ts.push(Tok.End) },\n        _ => {},\n    }\n    println(\"{n}\")\n}\n"),
        ("tuple_elem", "fn main() {\n    var ps = List[(String, i64)].new()\n    ps.push((\"a\".to_string(), 1))\n    var n = 0\n    for p in ps {\n        match p {\n            (s, k) => { n = n + k + (s.len() as! i64) },\n        }\n    }\n    println(\"{n}\")\n}\n"),
    ] {
        assert_eq!(verdict(name, source), "true", "{name}");
        assert!(check_accepts(name, source), "{name}: check rejects it");
    }
    for (name, source) in [
        ("for_call_moved", "struct Item { kind: i64, name: String }\ncopy struct Pt { x: i64, y: i64 }\nenum Tok { Num(i64), Word(String), End }\nfn weigh(it: Item) -> i64 { it.kind }\nfn rename(mut it: Item) { it.name = \"z\".to_string() }\nfn norm(p: Pt) -> i64 { p.x + p.y }\nfn eat(take v: List[Item]) -> i64 { 0 }\nfn grow(mut v: List[Item]) -> i64 { v.push(Item { kind: 9, name: \"n\".to_string() }); 0 }\nfn mk() -> List[Item] {\n    var v = List[Item].new()\n    v.push(Item { kind: 1, name: \"a\".to_string() })\n    v\n}\nfn main() {\n    const v = mk()\n    const k = eat(take v)\n    for it in v {\n        println(\"{weigh(it) + k}\")\n    }\n}\n"),
        ("for_grow_arg", "struct Item { kind: i64, name: String }\ncopy struct Pt { x: i64, y: i64 }\nenum Tok { Num(i64), Word(String), End }\nfn weigh(it: Item) -> i64 { it.kind }\nfn rename(mut it: Item) { it.name = \"z\".to_string() }\nfn norm(p: Pt) -> i64 { p.x + p.y }\nfn eat(take v: List[Item]) -> i64 { 0 }\nfn grow(mut v: List[Item]) -> i64 { v.push(Item { kind: 9, name: \"n\".to_string() }); 0 }\nfn mk() -> List[Item] {\n    var v = List[Item].new()\n    v.push(Item { kind: 1, name: \"a\".to_string() })\n    v\n}\nfn two(it: Item, k: i64) -> i64 { it.kind + k }\nfn main() {\n    var v = mk()\n    for it in v {\n        println(\"{two(it, grow(mut v))}\")\n    }\n}\n"),
        ("for_push", "struct Item { kind: i64, name: String }\ncopy struct Pt { x: i64, y: i64 }\nenum Tok { Num(i64), Word(String), End }\nfn weigh(it: Item) -> i64 { it.kind }\nfn rename(mut it: Item) { it.name = \"z\".to_string() }\nfn norm(p: Pt) -> i64 { p.x + p.y }\nfn eat(take v: List[Item]) -> i64 { 0 }\nfn grow(mut v: List[Item]) -> i64 { v.push(Item { kind: 9, name: \"n\".to_string() }); 0 }\nfn mk() -> List[Item] {\n    var v = List[Item].new()\n    v.push(Item { kind: 1, name: \"a\".to_string() })\n    v\n}\nfn main() {\n    var v = mk()\n    for it in v {\n        const k = weigh(it)\n        v.push(Item { kind: k, name: \"b\".to_string() })\n    }\n}\n"),
        ("index_call_later_mut", "struct Item { kind: i64, name: String }\ncopy struct Pt { x: i64, y: i64 }\nenum Tok { Num(i64), Word(String), End }\nfn weigh(it: Item) -> i64 { it.kind }\nfn rename(mut it: Item) { it.name = \"z\".to_string() }\nfn norm(p: Pt) -> i64 { p.x + p.y }\nfn eat(take v: List[Item]) -> i64 { 0 }\nfn grow(mut v: List[Item]) -> i64 { v.push(Item { kind: 9, name: \"n\".to_string() }); 0 }\nfn mk() -> List[Item] {\n    var v = List[Item].new()\n    v.push(Item { kind: 1, name: \"a\".to_string() })\n    v\n}\nfn two(it: Item, k: i64) -> i64 { it.kind + k }\nfn main() {\n    var v = mk()\n    println(\"{two(v[0], grow(mut v))}\")\n}\n"),
        ("is_elem_write", "struct Item { kind: i64, name: String }\nenum Tok { Num(i64), Word(String), End }\nfn weigh(it: Item) -> i64 { it.kind }\nfn eat_item(take it: Item) -> i64 { it.kind }\nfn mk() -> List[Item] {\n    var v = List[Item].new()\n    v.push(Item { kind: 1, name: \"a\".to_string() })\n    v\n}\nfn main() {\n    var ts = List[Tok].new()\n    ts.push(Tok.Word(\"w\".to_string()))\n    if ts[0] is .Word(s) {\n        ts[0] = Tok.End\n        println(s)\n    }\n}\n"),
        ("logic_value_moved", "enum T { N(i64), B }\nfn eat(take s: String) {}\nfn show(s: String) {}\nfn gone(take s: String) -> bool { true }\nfn main() {\n    const o = T.N(1)\n    var t = \"a\".to_string()\n    if o is .N(k) && gone(take t) {\n        println(\"{k}\")\n    } else {\n        show(t)\n    }\n}\n"),
        ("match_elem_push", "struct Item { kind: i64, name: String }\ncopy struct Pt { x: i64, y: i64 }\nenum Tok { Num(i64), Word(String), End }\nfn weigh(it: Item) -> i64 { it.kind }\nfn rename(mut it: Item) { it.name = \"z\".to_string() }\nfn norm(p: Pt) -> i64 { p.x + p.y }\nfn eat(take v: List[Item]) -> i64 { 0 }\nfn grow(mut v: List[Item]) -> i64 { v.push(Item { kind: 9, name: \"n\".to_string() }); 0 }\nfn mk() -> List[Item] {\n    var v = List[Item].new()\n    v.push(Item { kind: 1, name: \"a\".to_string() })\n    v\n}\nfn main() {\n    var ts = List[Tok].new()\n    ts.push(Tok.Word(\"w\".to_string()))\n    match ts[0] {\n        .Word(s) => {\n            ts.push(Tok.End)\n            println(s)\n        },\n        _ => {},\n    }\n}\n"),
    ] {
        assert_eq!(verdict(name, source), "false", "{name}");
        assert!(!check_accepts(name, source), "{name}: check accepts it");
    }
}

/// Once an element has been found, its list may not change while the
/// element is still to be used where it was found. `check` accepts each
/// of these (#217) and the MIR rejects them:
/// - `match xs[z] { _ if reset(mut xs) => .., 1 => .., .. }`: the element
///   is found once, and a later arm tests it, binds it or takes it apart
///   after a guard replaced the list. The list is watched from the
///   scrutinee to the last arm that looks at the element; an arm that is
///   only `_` does not.
/// - `vs[0][wipe(mut vs)]`: the first index has selected a row, which the
///   second index is looked up in after it replaced the list. The list
///   is held shared while a later index computes. Built and run, the
///   program fails with an index out of bounds.
#[test]
fn a_found_element_keeps_its_list() {
    for (name, source) in [
        ("guard_replaces_list", "fn reset(mut xs: List[i64]) -> bool {\n    xs = List[i64].new()\n    false\n}\nfn classify(take xs0: List[i64]) -> i64 {\n    var xs = xs0\n    const z: usize = 0\n    match xs[z] {\n        _ if reset(mut xs) => 0,\n        1 => 1,\n        _ => 2,\n    }\n}\nfn main() {\n    var xs = List[i64].new()\n    xs.push(1)\n    println(\"{classify(take xs)}\")\n}\n"),
        ("guard_then_bind", "fn reset(mut xs: List[String]) -> bool {\n    xs = List[String].new()\n    false\n}\nfn main() {\n    var xs = List[String].new()\n    xs.push(\"hi, a string long enough to live on the heap\".to_string())\n    match xs[0] {\n        _ if reset(mut xs) => {},\n        s => println(s),\n    }\n}\n"),
        ("guard_then_guarded_bind", "fn reset(mut xs: List[String]) -> bool {\n    xs = List[String].new()\n    false\n}\nfn main() {\n    var xs = List[String].new()\n    xs.push(\"hi\".to_string())\n    match xs[0] {\n        _ if reset(mut xs) => {},\n        s if s.len() > 0 => println(s),\n        _ => {},\n    }\n}\n"),
        ("guard_then_last_test", "enum T { A(String), B(String) }\nfn replace(mut xs: List[T]) -> bool {\n    xs = List[T].new()\n    false\n}\nfn grow(mut xs: List[T]) -> bool {\n    xs.push(T.B(\"b\".to_string()))\n    true\n}\nfn any(xs: List[T]) -> bool { xs.len() > 0 }\nfn mk() -> List[T] {\n    var xs = List[T].new()\n    xs.push(T.A(\"text\".to_string()))\n    xs\n}\nfn main() {\n    var xs = mk()\n    match xs[0] {\n        .B(_) => {},\n        _ if replace(mut xs) => {},\n        .A(_) => println(\"yes\"),\n    }\n}\n"),
        ("guard_then_unbound_tuple", "fn clear(mut xs: List[(String, i64)]) -> bool {\n    xs = List[(String, i64)].new()\n    false\n}\nfn main() {\n    var xs = List[(String, i64)].new()\n    xs.push((\"text\".to_string(), 1))\n    match xs[0] {\n        _ if clear(mut xs) => {},\n        (_, _) if true => println(\"yes\"),\n        _ => {},\n    }\n}\n"),
        ("inner_index_replaces", "struct I { n: usize, s: String }\nfn read(i: I) -> usize { i.n }\nfn wipe(mut vs: List[List[I]]) -> usize {\n    vs = List[List[I]].new()\n    0\n}\nfn main() {\n    var vs = List[List[I]].new()\n    var row = List[I].new()\n    row.push(I { n: 0, s: \"s\".to_string() })\n    vs.push(take row)\n    println(\"{read(vs[0][wipe(mut vs)])}\")\n}\n"),
        ("inner_index_replaces_leaf", "fn len(s: String) -> usize { s.len() }\nfn wipe(mut vs: List[List[String]]) -> usize {\n    vs = List[List[String]].new()\n    0\n}\nfn main() {\n    var vs = List[List[String]].new()\n    var row = List[String].new()\n    row.push(\"s\".to_string())\n    vs.push(take row)\n    println(\"{len(vs[0][wipe(mut vs)])}\")\n}\n"),
    ] {
        assert_eq!(verdict(name, source), "false", "{name}");
        assert!(check_accepts(name, source), "{name}: check now rejects it; move it to `element_pairs`");
    }
}

/// Refused, never approximated. A call is lent by the parameter modes of
/// the function it resolves to. A trait's method may be implemented with
/// another mode than the trait declares (#219), and `check` decides the
/// call by the trait's: `s.poke()` declared `mut self` and implemented
/// `self` is rejected by `check` while a view of `s` is live, and was
/// accepted by the MIR as a shared loan. Such a call is now refused,
/// whichever way the modes differ. So is an element lent to a function
/// returning a view, which would be of the element.
///
/// And `c && x is .A(s)`, where `s` borrows: the source checks `s` as
/// live before the whole condition, so a write of `x` in `c`
/// (`logic_then_is`), in an earlier statement (`logic_before_stmt`) or
/// in an earlier turn of a loop (`logic_before_loop`) is rejected,
/// though `x` is matched after it. The MIR builds the test where it runs
/// and accepted all three, the first two already before this change. A
/// function with such a test is now refused. A binding that is a copy
/// borrows nothing and is built (`logic_copy_binding`).
///
/// The other side of the same rule: `c && { v = "text"; true }`, where
/// `v` is a view. The source checks `v` as still viewing what it did,
/// since the assignment may not have run, and rejects an earlier write
/// of that place (`logic_view_assigned`, in a guard, in a `defer`). The
/// MIR, which knows the assignment ran on the path that reads `v`,
/// accepted them. A function assigning a view on the right of `&&` or
/// `||` is refused. A value moved or put back there is not a view: the
/// two agree (`logic_value_moved`, `logic_value_put_back`).
#[test]
fn unbuilt_element_forms_are_refused() {
    // With whether `check` accepts the program.
    for (name, source, accepted) in [
        ("logic_before_loop", "enum T { A(String), N(i64), B }\nfn g(mut o: T) -> bool {\n    o = T.B\n    true\n}\nfn main() {\n    var o = T.A(\"hi\".to_string())\n    loop {\n        if true && o is .A(s) {\n            println(s)\n        } else {\n            break\n        }\n        o = T.B\n    }\n}\n", false),
        ("logic_before_stmt", "enum T { A(String), N(i64), B }\nfn g(mut o: T) -> bool {\n    o = T.B\n    true\n}\nfn main() {\n    var o = T.A(\"hi\".to_string())\n    o = T.A(\"ok\".to_string())\n    if true && o is .A(s) {\n        println(s)\n    }\n}\n", false),
        ("logic_then_is", "enum T { A(String), B(String) }\n\nfn g(mut o: T) -> bool {\n    o = T.B(\"b\".to_string())\n    true\n}\n\nfn main() {\n    var o = T.A(\"text\".to_string())\n    if g(mut o) && o is .A(s) {\n        println(s)\n    }\n}\n", false),
        ("logic_then_is_elem", "enum T { A(String), B(String) }\nfn replace(mut xs: List[T]) -> bool {\n    xs = List[T].new()\n    false\n}\nfn grow(mut xs: List[T]) -> bool {\n    xs.push(T.B(\"b\".to_string()))\n    true\n}\nfn any(xs: List[T]) -> bool { xs.len() > 0 }\nfn mk() -> List[T] {\n    var xs = List[T].new()\n    xs.push(T.A(\"text\".to_string()))\n    xs\n}\nfn main() {\n    var xs = mk()\n    if grow(mut xs) && xs[0] is .A(s) {\n        println(s)\n    }\n}\n", false),
        ("logic_view_assigned", "enum T { N(i64), B }\nfn main() {\n    const o = T.N(1)\n    var x = \"old\".to_string()\n    var v = x.as_str()\n    x = \"new\".to_string()\n    if o is .N(k) && { v = \"static\"; true } {\n        println(v)\n    }\n}\n", false),
        ("logic_view_assigned_defer", "fn main() {\n    var x = \"old\".to_string()\n    var v = x.as_str()\n    x = \"new\".to_string()\n    if true && { defer { v = \"a\" }; true } {\n        println(v)\n    }\n}\n", false),
        ("logic_view_assigned_guard", "fn main() {\n    var x = \"old\".to_string()\n    var v = x.as_str()\n    x = \"new\".to_string()\n    match true {\n        _ if true && { v = \"static\"; true } && { println(v); true } => {},\n        _ => {},\n    }\n}\n", false),
        ("trait_mode", "trait Poke {\n    fn poke(mut self)\n}\nstruct S { name: String, n: i64 }\nimpl Poke for S {\n    fn poke(self) {\n    }\n}\nfn main() {\n    var s = S { name: \"a\".to_string(), n: 1 }\n    const v = s.name.as_str()\n    s.poke()\n    println(v)\n}\n", false),
        ("elem_trait_mode", "trait Poke {\n    fn poke(self)\n}\nstruct S { name: String, n: i64 }\nimpl Poke for S {\n    fn poke(mut self) {\n        self.n = 2\n    }\n}\nfn main() {\n    var s = S { name: \"a\".to_string(), n: 1 }\n    s.poke()\n    println(\"{s.n}\")\n}\n", true),
        ("elem_view_result", "struct Item { kind: i64, name: String }\ncopy struct Pt { x: i64, y: i64 }\nenum Tok { Num(i64), Word(String), End }\nfn weigh(it: Item) -> i64 { it.kind }\nfn rename(mut it: Item) { it.name = \"z\".to_string() }\nfn norm(p: Pt) -> i64 { p.x + p.y }\nfn eat(take v: List[Item]) -> i64 { 0 }\nfn grow(mut v: List[Item]) -> i64 { v.push(Item { kind: 9, name: \"n\".to_string() }); 0 }\nfn mk() -> List[Item] {\n    var v = List[Item].new()\n    v.push(Item { kind: 1, name: \"a\".to_string() })\n    v\n}\nfn name_of(it: Item) -> str { it.name.as_str() }\nfn main() {\n    const v = mk()\n    for it in v {\n        const s = name_of(it)\n        println(s)\n    }\n}\n", true),
    ] {
        assert_eq!(verdict(name, source), "refused", "{name}");
        assert_eq!(check_accepts(name, source), accepted, "{name}: check");
    }
}

/// A write after a condition whose right operand binds a borrow is
/// checked against the binding by both the source and the MIR (batch 36,
/// oc_unwritten.written_before): the function is built.
#[test]
fn logic_reads_then_is_is_built() {
    let source = "enum T { A(String), B(String) }\nfn replace(mut xs: List[T]) -> bool {\n    xs = List[T].new()\n    false\n}\nfn grow(mut xs: List[T]) -> bool {\n    xs.push(T.B(\"b\".to_string()))\n    true\n}\nfn any(xs: List[T]) -> bool { xs.len() > 0 }\nfn mk() -> List[T] {\n    var xs = List[T].new()\n    xs.push(T.A(\"text\".to_string()))\n    xs\n}\nfn main() {\n    var xs = mk()\n    if any(xs) && xs[0] is .A(s) {\n        println(s)\n    }\n    xs.push(T.B(\"z\".to_string()))\n}\n";
    assert_eq!(verdict("logic_reads_then_is", source), "true");
    assert!(check_accepts("logic_reads_then_is", source));
}

/// A shared loop child protects just the iterated place until the common
/// exit. Inner jumps must neither drop the outer child nor retain the inner.
#[test]
fn shared_iteration_through_a_mut_parameter() {
    for (name, source, want) in [
        ("iter_param", include_str!("../../formal/oracle/og_for_mut_param.and"), true),
        ("iter_param_push", include_str!("../../formal/oracle/og_for_mut_param_bad.and"), false),
    ] {
        assert_eq!(check_accepts(name, source), want, "{name}");
        assert_eq!(verdict(name, source), want.to_string(), "{name}");
    }
    // `check` misses changes to the list field itself (#217). Require
    // the graph to reject those too, not just changes to the whole pair.
    for (name, body, checked, want) in [
        ("iter_nested", "for y in p.b { use_pair(x, y); break }; p.b.clear()", true, true),
        ("iter_inner_released", "for y in p.b { use_pair(y, x); continue }; p.a.clear()", true, false),
        ("iter_outer_conflict", "for y in p.b { p.a.clear(); use_pair(x, y) }", true, false),
        ("iter_nested_read", "for y in p.a { use_pair(x, y) }", true, true),
        ("iter_defer", "defer { use_pair(x, x) }; p.b.clear()", true, true),
        ("iter_return", "if x.len() == 0 { return }; break", true, true),
        ("iter_overwrite", "p.a = List[String].new()", true, false),
        ("iter_whole", "reset(mut p)", false, false),
        ("iter_argument", "consume(x, clear(mut p.a))", true, false),
        ("iter_disjoint", "consume(x, clear(mut p.b))", true, true),
    ] {
        let source = format!(
            "struct Pair {{ a: List[String], b: List[String] }}\n\
             fn use_pair(x: String, y: String) {{}}\n\
             fn clear(mut xs: List[String]) -> usize {{ xs.clear(); 0 }}\n\
             fn reset(mut p: Pair) {{ p.a.clear() }}\n\
             fn consume(x: String, n: usize) {{}}\n\
             fn f(mut p: Pair) {{ for x in p.a {{ {body} }}; p.a.clear() }}\n\
             fn main() {{}}\n"
        );
        assert_eq!(check_accepts(name, &source), checked, "{name}");
        assert_eq!(verdict(name, &source), want.to_string(), "{name}");
    }
}

/// The entire selection remains borrowed across guard failure. An arm
/// leaving a loop must unwind its child, not the enclosing loop's loan.
#[test]
fn mutable_root_patterns() {
    let prelude = r#"struct Pair { field: String?, other: String, items: List[String?] }
fn see(s: String) {}
fn reset(mut p: Pair) { p.field = None }
fn clear(mut items: List[String?]) -> bool { items.clear(); false }
fn step(mut s: String) -> usize { s.clear(); 0 }
"#;
    for (name, body, want, checked) in [
        ("mp_direct", "if p.field is Some(s) { see(s); p.other.clear() }; p.field = None", "true", true),
        ("mp_nested", "if p.field is Some(s) { if p.items[0] is Some(x) { see(s); see(x); p.other.clear() }; p.items.clear() }", "true", true),
        ("mp_overlap", "if p.field is Some(s) { p.field = None; see(s) }", "false", false),
        ("mp_whole", "if p.field is Some(s) { reset(mut p); see(s) }", "false", false),
        ("mp_indexed", "match p.items[0] { Some(x) => see(x), None => () }; p.items.clear()", "true", true),
        ("mp_guard", "match p.items[0] { Some(_) if clear(mut p.items) => (), Some(x) => see(x), None => () }", "false", true),
        ("mp_arms", "match p.items[0] { Some(s) if s.is_empty() => p.other.clear(), Some(x) => see(x), None => () }; p.items.clear()", "true", true),
        ("mp_jumps", "for k in 0..p.items.len() { match p.items[k] { Some(x) if x.is_empty() => break, _ => continue } }; p.items.clear()", "true", true),
        ("mp_repeat", "for k in 0..p.items.len() { if p.items[k] is Some(x) { if x.is_empty() { continue }; see(x) }; p.items.clear() }", "true", true),
        ("mp_return", "match p.field { Some(x) => { see(x); return }, None => return }", "true", true),
        ("mp_defer", "if p.field is Some(s) { defer { see(s) }; p.other.clear() }", "true", true),
        ("mp_defer_bad", "if p.field is Some(s) { defer { see(s) }; p.field = None }", "false", false),
        ("mp_derive", "const v = match p.field { Some(s) => s.as_str(), None => \"\" }; p.field = None; println(v)", "refused", true),
        ("mp_alias", "if p.field is Some(x) { ref a = x; see(a) }", "true", true),
        ("mp_chain", "if p.field is Some(s) && s.is_empty() { see(s) }", "true", true),
        ("mp_chain_bad", "if p.field is Some(s) && s.is_empty() { p.field = None; see(s) }", "false", false),
        ("mp_mutref", "ref f = p.field; match f { Some(s) => see(s), _ => () }", "true", true),
        ("mp_index_effect", "match p.items[step(mut p.other)] { Some(s) => see(s), None => () }", "true", true),
        ("mp_outer", "for x in p.items { if p.field is Some(s) { see(s); continue }; p.items.clear() }", "false", true),
    ] {
        let source = format!("{prelude}fn f(mut p: Pair) {{ {body} }}\nfn main() {{}}\n");
        assert_eq!(verdict(name, &source), want, "{name}");
        assert_eq!(check_accepts(name, &source), checked, "{name}: check");
    }
}

/// A copied field survives replacing the original. Neither a mixed
/// pattern nor a guard that can invalidate a later test is copy-only.
#[test]
fn copied_mutable_root_bindings() {
    let prelude = r#"copy struct Span { lo: i64, hi: i64 }
struct Row { at: Span?, spans: List[Span?], pair: (String, Span)? }
fn clear(mut xs: List[Span?]) -> bool { xs.clear(); false }
fn see(x: String) {}
"#;
    for (name, body, want) in [
        ("mc_field", "if r.at is Some(x) { r.at = None; return x.lo }; 0", true),
        ("mc_index", "if r.spans[0] is Some(x) { r.spans[0] = None; return x.hi }; 0", true),
        ("mc_miss", "if r.at is Some(x) { x.lo } else { r.at = None; 0 }", true),
        ("mc_wild", "if r.pair is Some((_, x)) { r.pair = None; return x.lo }; 0", true),
        ("mc_mixed", "if r.pair is Some((s, x)) { r.pair = None; see(s); return x.lo }; 0", false),
        (
            "mc_guard",
            "match r.spans[0] { Some(_) if clear(mut r.spans) => 1, Some(x) => x.lo, None => 0 }",
            false,
        ),
        (
            "mc_outer",
            "for v in r.spans { if r.spans[0] is Some(x) { r.spans.clear(); return x.lo } }; 0",
            false,
        ),
    ] {
        let source = format!("{prelude}fn f(mut r: Row) -> i64 {{ {body} }}\nfn main() {{}}\n");
        assert_eq!(verdict(name, &source), want.to_string(), "{name}");
        // Only the self-hosted checker catches the mixed binding. Both
        // source checkers accept the guard and enclosing-loop cases.
        assert_eq!(check_accepts(name, &source), name != "mc_mixed", "{name}: check");
    }
}

#[test]
fn copy_selection_checks_indices_before_binding() {
    let inner = "fn reset(mut xs: List[List[i64?]]) -> usize { xs.clear(); 0 }\n\
                 fn f(mut xs: List[List[i64?]]) -> i64 {\n\
                     if xs[0][reset(mut xs)] is Some(n) { return n }\n\
                     0\n}\nfn main() {}\n";
    let alternatives = "enum E { A(i64), B(i64), End }\n\
                        fn f(mut e: E) -> i64 {\n\
                            if e is .A(n) | .B(n) { e = E.End; return n }\n\
                            0\n}\nfn main() {}\n";
    for (name, source, want) in [("mc_inner", inner, "false"), ("mc_alt", alternatives, "true")] {
        assert!(check_accepts(name, source), "{name}");
        assert_eq!(verdict(name, source), want, "{name}");
    }
}

/// The right operand can be skipped. Only a grant already in force or
/// an independent owned value avoids needing a new watch before the left.
#[test]
fn rhs_pattern_origins() {
    let prelude = r#"struct Row { item: String? }
fn wrap(take x: String) -> String? { Some(take x) }
fn see(x: String) {}
fn eat(take x: String) {}
"#;
    for (name, body, want, checked) in [
        ("rhs_field", "if flag && row.item is Some(s) { see(s) }", "true", true),
        ("rhs_later", "if flag && row.item is Some(s) && !s.is_empty() { see(s) }", "true", true),
        ("rhs_or", "if flag || (row.item is Some(s) && !s.is_empty()) { see(x) }", "true", true),
        ("rhs_own", "if flag && wrap(take x) is Some(s) { eat(take s) }", "true", true),
        ("rhs_prior_move", "eat(take x); if flag && wrap(take x) is Some(s) { see(s) }", "false", false),
        ("rhs_after_move", "if flag && wrap(take x) is Some(s) { see(s) }; see(x)", "false", false),
        ("rhs_shared_move", "if flag && row.item is Some(s) { eat(take s) }", "refused", false),
        ("rhs_mutable", "if flag && m.item is Some(s) { see(s) }", "true", true),
        ("rhs_local", "const v = wrap(take x); if flag && v is Some(s) { see(s) }", "true", true),
        ("rhs_alias", "ref r = row; if flag && r.item is Some(s) { see(s) }", "true", true),
        ("rhs_mixed", "if flag && row.item is Some(s) { see(s) }; if flag && m.item is Some(t) { see(t) }", "true", true),
        ("rhs_guard", "match flag { true if flag && row.item is Some(s) => see(s), _ => () }", "refused", false),
        ("rhs_reassign", "var v = x.as_str(); if flag && row.item is Some(s) && { v = \"ok\"; true } { see(s) }; println(v)", "refused", true),
        ("rhs_owned_loop", "while flag && wrap(take x) is Some(s) { see(s) }", "false", false),
        ("rhs_defer", "if flag && row.item is Some(s) { defer { see(s) }; see(x) }", "true", true),
    ] {
        let source = format!("{prelude}fn f(flag: bool, row: Row, mut m: Row, take x: String) {{ {body} }}\nfn main() {{}}\n");
        assert_eq!(verdict(name, &source), want, "{name}");
        assert_eq!(check_accepts(name, &source), checked, "{name}: check");
    }
}

/// Select once, before the loop. The selected elements depend on the
/// enclosing list through later indices, back edges and deferred reads.
#[test]
fn indexed_iteration_through_mut_parameter() {
    let prelude = r#"struct Row { items: List[String], groups: List[List[String]] }
struct Data { rows: List[Row], other: List[String] }
fn see(x: String) {}
fn choose(take key: String) -> usize { key.len() }
fn reset(mut rows: List[Row]) -> usize { rows.clear(); 0 }
fn touch(mut data: Data) { data.other.clear() }
"#;
    for (name, body, want, checked) in [
        ("each_idx_select", "for x in d.rows[k].items { see(x) }; d.rows.clear()", "true", true),
        ("each_idx_once", "for x in d.rows[choose(take key)].items { see(x); continue }", "true", true),
        ("each_idx_moved", "for x in d.rows[choose(take key)].items { see(x) }; see(key)", "false", false),
        (
            "each_idx_moved_before",
            "see(key); const _ = choose(take key); for x in d.rows[choose(take key)].items { see(x) }",
            "false",
            false,
        ),
        ("each_idx_overwrite", "for x in d.rows[k].items { d.rows[k].items.clear(); see(x) }", "false", true),
        ("each_idx_whole", "for x in d.rows[k].items { touch(mut d); see(x) }", "false", false),
        ("each_idx_back", "for x in d.rows[k].items { see(x); d.rows.clear(); continue }", "false", true),
        ("each_idx_inner", "for x in d.rows[k].groups[reset(mut d.rows)] { see(x) }", "false", true),
        ("each_idx_inner_ok", "for x in d.rows[k].groups[choose(take key)] { see(x) }", "true", true),
        ("each_idx_disjoint", "for x in d.rows[k].items { d.other.clear(); see(x) }", "true", true),
        (
            "each_idx_enumerate",
            "for (i, x) in d.rows[k].items.enumerate() { if i == k { break }; see(x) }; d.rows.clear()",
            "true",
            true,
        ),
        (
            "each_idx_nested",
            "for x in d.rows[k].items { for y in d.other { see(y); break }; d.other.clear(); see(x) }",
            "true",
            true,
        ),
        (
            "each_idx_nested_bad",
            "for x in d.rows[k].items { for y in d.other { see(y); break }; d.rows.clear(); see(x) }",
            "false",
            true,
        ),
        ("each_idx_deferred", "for x in d.rows[k].items { defer { see(x) }; d.rows.clear() }", "false", true),
        ("each_idx_mutable", "for x in mut d.rows[k].items { x.clear() }", "refused", true),
        (
            "each_idx_return",
            "for x in d.rows[k].items { if x.is_empty() { return }; see(x) }; d.rows.clear()",
            "true",
            true,
        ),
    ] {
        let source =
            format!("{prelude}fn f(mut d: Data, k: usize, take key: String) {{ {body} }}\nfn main() {{}}\n");
        assert_eq!(verdict(name, &source), want, "{name}");
        assert_eq!(check_accepts(name, &source), checked, "{name}: check");
    }
}

/// Text lends its parameter grant, but each character or byte is a new
/// scalar. Check both the empty path and the path back to the head.
#[test]
fn shared_text_iteration() {
    let prelude = r#"fn eat(take x: String) {}
fn consume(take x: String) -> char { 'a' }
fn use_char(c: char) {}
"#;
    for (name, body, want) in [
        ("text_iter_count", "var n: u32 = 0; for c in s.chars() { use_char(c); n += c as u32 }; n", "true"),
        ("text_iter_bytes", "var n: u32 = 0; for b in s.bytes() { n += b as u32 }; n", "true"),
        ("text_iter_early", "for c in s.chars() { if c == '!' { continue }; return c as u32 }; 0", "true"),
        ("text_iter_once", "for c in s.chars() { eat(take x); break }; 0", "true"),
        ("text_iter_repeat", "for c in s.chars() { eat(take x) }; 0", "false"),
        ("text_iter_join", "for c in s.chars() { eat(take x); break }; x.len() as! u32", "false"),
        ("text_iter_empty", "var n: u32; for b in s.bytes() { n = b as u32 }; n", "false"),
        ("text_iter_defer", "for c in s.chars() { defer { use_char(c) }; use_char(c) }; 0", "true"),
        ("text_iter_defer_bad", "for c in s.chars() { defer { println(x) }; eat(take x) }; 0", "false"),
        (
            "text_iter_nested",
            "for b in s.bytes() { for c in s.chars() { if b != 0 { return c as u32 } } }; 0",
            "true",
        ),
        ("text_iter_convert", "consume(take x) as u32", "true"),
        ("text_iter_convert_bad", "const n = consume(take x) as u32; x.len() as! u32 + n", "false"),
        ("text_iter_uninit", "var c: char; c as u32", "false"),
        ("text_iter_local", "const t = s; for c in t.chars() { use_char(c) }; 0", "refused"),
        ("text_iter_owned", "for c in x.chars() { use_char(c) }; 0", "true"),
        ("text_iter_slice", "for b in s[..].bytes() { return b as u32 }; 0", "true"),
        ("text_iter_enum", "for (i, c) in s.chars().enumerate() { use_char(c) }; 0", "true"),
        ("text_iter_lines", "for line in s.lines() { println(line) }; 0", "refused"),
        ("text_iter_wide", "for c in s.chars() { const _ = c as u64 }; 0", "true"),
        (
            "text_iter_cross",
            "const n = top: loop { for c in s.chars() { break top c as u32 }; break 0 }; n",
            "refused",
        ),
    ] {
        let source = format!("{prelude}fn f(take x: String, s: str) -> u32 {{ {body} }}\nfn main() {{}}\n");
        assert_eq!(check_accepts(name, &source), want != "false", "{name}: check");
        assert_eq!(verdict(name, &source), want, "{name}");
        if name == "text_iter_count" {
            let out = run("oc-mir", name, &source);
            assert!(out.status.success());
            let mir = String::from_utf8(out.stdout).unwrap();
            let (_, trip) = mir.split_once("declare s3\n  s3 = stand 0(lend p1)").unwrap();
            assert!(trip.contains("copy s3"));
        }
    }
}

/// The iterator, not the copied character, borrows the text. A path
/// that exits need not preserve the iterator, but other live views and
/// enclosing loops still constrain writes to the same owner.
#[test]
fn owned_text_iteration() {
    for (name, source, ok) in [
        ("text_ok", include_str!("../../formal/oracle/og_text_iter.and"), true),
        ("text_bad", include_str!("../../formal/oracle/og_text_iter_bad.and"), false),
    ] {
        assert_eq!(check_accepts(name, source), ok, "{name}: check");
        assert_eq!(verdict(name, source), ok.to_string(), "{name}");
    }
    let prelude = r#"struct Pair { a: String, b: String }
fn eat(take s: String) {}
fn use_char(c: char) {}
fn main() {
    var t = "abc".to_string()
    var p = Pair { a: "a".to_string(), b: "b".to_string() }
"#;
    for (name, body, want, checked) in [
        ("owner_implicit", "for c in t.chars() { use_char(c) }; t.clear()", "true", true),
        ("owner_branch", "for c in t.chars() { if c == 'a' { t.clear(); break }; use_char(c) }", "true", true),
        ("owner_break", "for c in t.chars() { t.clear(); use_char(c); break }", "true", true),
        ("owner_back", "for c in t.chars() { t.clear(); continue }", "false", false),
        ("owner_move", "for b in t.bytes() { eat(take t) }", "false", false),
        ("owner_prior_move", "eat(take t); for c in t.chars() { use_char(c) }", "false", false),
        ("owner_replace", "for b in t.bytes() { t = \"next\".to_string() }", "false", false),
        ("owner_nested", "for c in t.chars() { for b in t.bytes() { break }; t.clear() }", "false", false),
        ("owner_nested_ok", "for c in t.chars() { for b in p.a.bytes() { break }; p.a.clear() }", "true", true),
        ("owner_defer", "for c in t.chars() { defer { t.clear() }; use_char(c) }", "false", false),
        ("owner_named_prior", "const s = t.as_str(); t.clear(); for c in s.chars() { use_char(c) }", "false", false),
        ("owner_named_after", "const s = t.as_str(); for c in s.chars() { t.clear(); break }; println(s)", "false", false),
        ("owner_named_back", "const s = t.as_str(); for b in s.bytes() { t.clear() }", "false", false),
        ("owner_named_ok", "const s = t.as_str(); for b in s.bytes() { println(\"{b}\") }; t.clear()", "true", true),
        ("owner_named_copy", "const s = t.as_str(); const v = s; for c in v.chars() { t.clear() }", "false", false),
        ("owner_field_mut", "for c in p.a.chars() { p.a.clear(); use_char(c) }", "false", true),
        ("owner_field_sibling", "for c in p.a.chars() { p.b.clear(); use_char(c) }", "true", true),
        ("owner_field_whole", "for c in p.a.chars() { p = Pair { a: \"a\".to_string(), b: \"b\".to_string() } }", "false", false),
        ("owner_offset", "for (i, c) in t.char_indices() { if i == 0 { use_char(c) } }; t.clear()", "true", true),
        ("owner_offset_bad", "for (i, c) in t.char_indices() { if i == 0 { t.clear() }; use_char(c) }", "false", false),
        ("owner_enum_bytes", "for (i, b) in t.bytes().enumerate() { if i == 0 && b == 0 { break } }; t.clear()", "true", true),
        ("owner_enum_bad", "for (i, c) in t.chars().enumerate() { t.clear(); continue }", "false", false),
        ("owner_dynamic", "var s = t.as_str(); for c in s.chars() { s = \"other\"; use_char(c) }", "refused", true),
        ("owner_named_dynamic", "var s = t.as_str(); const z = s; for c in z.chars() { use_char(c) }", "refused", true),
        ("owner_named_many", "const s = if t.is_empty() { t.as_str() } else { p.a.as_str() }; for c in s.chars() { use_char(c) }", "refused", true),
        ("owner_alias", "ref r = p; for c in r.a.chars() { p.b.clear() }", "refused", true),
        ("owner_computed", "for c in \"abc\".to_string().chars() { use_char(c) }", "refused", true),
    ] {
        let source = format!("{prelude}    {body}\n}}\n");
        assert_eq!(check_accepts(name, &source), checked, "{name}: check");
        assert_eq!(verdict(name, &source), want, "{name}");
    }
}

/// Both bounds run before the first iteration, even if the slice is
/// empty. Only the original shared parameter protects the base here.
#[test]
fn shared_text_slice_bounds() {
    let prelude = r#"fn low(x: String) -> usize { x.len() }
fn high(take x: String) -> usize { x.len() }
fn space(take x: String) -> char { ' ' }
"#;
    for (name, body, want, checked) in [
        (
            "bounds_order",
            "for c in s[low(x)..high(take x)].chars() { if c.is_whitespace() { continue } }",
            "true",
            true,
        ),
        ("bounds_reverse", "for b in s[high(take x)..low(x)].bytes() { break }", "false", false),
        ("bounds_before", "const _ = high(take x); for c in s[..low(x)].chars() {}", "false", false),
        ("bounds_after", "for c in s[high(take x)..].chars() {}; println(x)", "false", false),
        (
            "bounds_once",
            "for (i, c) in s[high(take x)..s.len()].char_indices() { if i == 0 { continue } }",
            "true",
            true,
        ),
        ("bounds_lower", "for b in s[1..s.len()].bytes() { if b == 0 { break } }", "true", true),
        ("bounds_upper", "for c in s[..2].chars() { if c.is_whitespace() { break } }", "true", true),
        ("bounds_defer", "defer { println(x) }; for c in s[..high(take x)].chars() {}", "false", false),
        ("bounds_white", "const _ = space(take x).is_whitespace(); println(x)", "false", false),
        ("bounds_uninit", "var c: char; const _ = c.is_whitespace()", "false", false),
        ("bounds_owner", "for c in x[..].chars() {}", "refused", true),
        ("bounds_local", "const v = s; for c in v[..].chars() {}", "refused", true),
        ("bounds_nested", "for c in s[..][..].chars() {}", "refused", true),
        ("bounds_named_owner", "const v = x.as_str(); for c in v[..].chars() {}", "refused", true),
        ("bounds_computed", "for b in x.as_str()[..high(take x)].bytes() {}", "refused", false),
    ] {
        let source = format!("{prelude}fn f(s: str, take x: String) {{ {body} }}\nfn main() {{}}\n");
        assert_eq!(check_accepts(name, &source), checked, "{name}: check");
        assert_eq!(verdict(name, &source), want, "{name}");
        if name == "bounds_order" {
            let out = run("oc-mir", name, &source);
            assert!(out.status.success());
            let mir = String::from_utf8(out.stdout).unwrap();
            let (setup, body) = mir.split_once("open loop").unwrap();
            let (_, high) = setup.split_once("call f0(lend s1)").unwrap();
            assert!(high.contains("call f1(move s1)"));
            assert_eq!(mir.matches("call f0(").count(), 1);
            assert_eq!(mir.matches("call f1(").count(), 1);
            assert!(body.contains("lend p0"));
        }
    }
}

/// `b.get()` lent to a graph function lends the box's leaf through the
/// checked reference path: indices run once, a wider alias stays held,
/// and a later argument may not replace or move the box. Both source
/// checkers accept several of the `false` rows (#217).
#[test]
fn boxed_contents_lent() {
    let prelude = r#"struct Item { tag: i64, text: String }
struct Pair { left: Box[Item], right: Box[Item] }
fn read(x: Item, n: i64) -> i64 { x.tag + n }
fn replace(mut x: Box[Item]) -> i64 { x = Box.new(Item { tag: 1, text: "a".to_string() }); 0 }
fn drop_box(take x: Box[Item]) -> i64 { 0 }
fn choose(take key: String) -> usize { key.len() }
"#;
    for (name, function, want, checked) in [
        ("box_direct", "fn f(x: Box[Item]) -> i64 { read(x.get(), 0) }", "true", true),
        ("box_post", "fn f(mut x: Box[Item]) -> i64 { const v = read(x.get(), 0); replace(mut x) + v }", "true", true),
        ("box_siblings", "fn f(mut p: Pair) -> i64 { read(p.left.get(), replace(mut p.right)) }", "true", true),
        ("box_alias_ok", "fn f(take p: Pair) -> i64 { ref a = p; const n = read(a.left.get(), 0); drop_box(take p.right) + n }", "true", true),
        ("box_index", "fn f(xs: List[Box[Item]], take key: String) -> i64 { read(xs[choose(take key)].get(), 0) }", "true", true),
        ("box_twice", "fn f(x: Box[Item]) -> i64 { read(x.get(), read(x.get(), 0)) }", "true", true),
        ("box_leaf", "fn size(x: String) -> usize { x.len() }\nfn f(x: Box[String]) -> usize { size(x.get()) }", "true", true),
        ("box_unit", "struct Empty {}\nfn use_it(x: Empty) {}\nfn f(x: Box[Empty]) { use_it(x.get()) }", "true", true),
        ("box_replace", "fn f(mut x: Box[Item]) -> i64 { read(x.get(), replace(mut x)) }", "false", true),
        ("box_move", "fn f(take x: Box[Item]) -> i64 { read(x.get(), drop_box(take x)) }", "false", true),
        ("box_alias", "fn f(take p: Pair) -> i64 { ref a = p; read(a.left.get(), drop_box(take p.right)) }", "false", true),
        ("box_alias_mut", "fn f() -> i64 { var p = Pair { left: Box.new(Item { tag: 1, text: \"a\".to_string() }), right: Box.new(Item { tag: 2, text: \"b\".to_string() }) }; ref a = p; read(a.left.get(), replace(mut p.right)) }", "false", true),
        ("box_index_clear", "fn f(mut xs: List[Box[Item]]) -> i64 { read(xs[0].get(), { xs.clear(); 0 }) }", "false", true),
        ("box_prior", "fn f(take x: Box[Item]) -> i64 { const _ = drop_box(take x); read(x.get(), 0) }", "false", false),
        ("box_earlier", "fn both(n: i64, x: Item) -> i64 { x.tag + n }\nfn f(take x: Box[Item]) -> i64 { both(drop_box(take x), x.get()) }", "false", false),
        ("box_deferred", "fn f(take x: Box[Item]) { defer { const _ = read(x.get(), 0) }; const _ = drop_box(take x) }", "false", false),
        ("box_index_bad", "fn f(xs: List[Box[Item]], take key: String) -> usize { const _ = read(xs[choose(take key)].get(), 0); key.len() }", "false", false),
        ("box_callee_bad", "fn bad(x: Item) -> i64 { var n: i64; n + x.tag }\nfn f(x: Box[Item]) -> i64 { bad(x.get()) }", "false", false),
        ("box_copy", "fn same(n: i64) -> i64 { n }\nfn f(x: Box[i64]) -> i64 { same(x.get()) }", "refused", true),
        ("box_mutable", "fn f(mut x: Box[Item]) -> i64 { read(x.get_mut(), 0) }", "refused", true),
        ("box_take", "fn eat(take x: Item) {}\nfn f(x: Box[Item]) { eat(x.get()) }", "refused", false),
        ("box_view", "fn label(x: Item) -> str { x.text.as_str() }\nfn f(x: Box[Item]) -> str { label(x.get()) }", "refused", false),
        ("box_view_use", "fn first(x: Item) -> str { x.text.as_str() }\nfn f(x: Box[Item]) -> usize { first(x.get()).len() }", "refused", true),
    ] {
        let source = format!("{prelude}{function}\nfn main() {{}}\n");
        assert_eq!(check_accepts(name, &source), checked, "{name}: check");
        assert_eq!(verdict(name, &source), want, "{name}");
    }
}

/// A shared `ref` result no part of a parameter can hold whole is a view
/// of the collapsed list or box leaf it lies in (og_types.leaf_result):
/// accessors into parameter-owned lists, library views such as
/// `Arena.get`, and accessors forwarding one. The caller protects every
/// origin argument whole, so a later change to it is rejected. Both
/// source checkers accept several of the `false` rows (#217). A scoped
/// result such as `List.get`'s is bound by its `is` test (oc_bind).
#[test]
fn leaf_views() {
    for (name, source, want, checked) in [
        ("acc_arg_order", "struct Decl { name: String, n: i64 }\nenum Item { D(Decl), Other(i64) }\nstruct File { items: List[Item] }\nstruct Src { files: List[File] }\nstruct Token { kind: i64, text: String }\nstruct Parser { toks: List[Token], pos: usize }\nfn decl(s: Src, f: usize, i: usize) -> ref Decl {\n    match s.files[f].items[i] {\n        .D(d) => d,\n        _ => panic(\"no\"),\n    }\n}\nfn eat(take s: Src) {}\nfn len(x: String) -> usize { x.len() }\nfn weigh(d: Decl) -> i64 { d.n }\nimpl Parser {\n    fn tok(self) -> ref Token { self.toks[self.pos] }\n}\nfn both(d: Decl, n: usize) -> i64 { d.n }\nfn f(mut s: Src) -> i64 { both(decl(s, 0, 0), { s.files.clear(); 0 }) }\nfn main() {}\n", "false", true),
        ("acc_bound", "struct Decl { name: String, n: i64 }\nenum Item { D(Decl), Other(i64) }\nstruct File { items: List[Item] }\nstruct Src { files: List[File] }\nstruct Token { kind: i64, text: String }\nstruct Parser { toks: List[Token], pos: usize }\nfn decl(s: Src, f: usize, i: usize) -> ref Decl {\n    match s.files[f].items[i] {\n        .D(d) => d,\n        _ => panic(\"no\"),\n    }\n}\nfn eat(take s: Src) {}\nfn len(x: String) -> usize { x.len() }\nfn weigh(d: Decl) -> i64 { d.n }\nimpl Parser {\n    fn tok(self) -> ref Token { self.toks[self.pos] }\n}\nfn f(s: Src) -> usize { ref d = decl(s, 0, 0); len(d.name) + 1 }\nfn main() {}\n", "true", true),
        ("acc_clone", "struct Decl { name: String, n: i64 }\nenum Item { D(Decl), Other(i64) }\nstruct File { items: List[Item] }\nstruct Src { files: List[File] }\nstruct Token { kind: i64, text: String }\nstruct Parser { toks: List[Token], pos: usize }\nfn decl(s: Src, f: usize, i: usize) -> ref Decl {\n    match s.files[f].items[i] {\n        .D(d) => d,\n        _ => panic(\"no\"),\n    }\n}\nfn eat(take s: Src) {}\nfn len(x: String) -> usize { x.len() }\nfn weigh(d: Decl) -> i64 { d.n }\nimpl Parser {\n    fn tok(self) -> ref Token { self.toks[self.pos] }\n}\nfn f(s: Src) -> String { decl(s, 0, 0).name.clone() }\nfn main() {}\n", "true", true),
        ("acc_copy_n", "struct Decl { name: String, n: i64 }\nenum Item { D(Decl), Other(i64) }\nstruct File { items: List[Item] }\nstruct Src { files: List[File] }\nstruct Token { kind: i64, text: String }\nstruct Parser { toks: List[Token], pos: usize }\nfn decl(s: Src, f: usize, i: usize) -> ref Decl {\n    match s.files[f].items[i] {\n        .D(d) => d,\n        _ => panic(\"no\"),\n    }\n}\nfn eat(take s: Src) {}\nfn len(x: String) -> usize { x.len() }\nfn weigh(d: Decl) -> i64 { d.n }\nimpl Parser {\n    fn tok(self) -> ref Token { self.toks[self.pos] }\n}\nfn f(s: Src) -> i64 { decl(s, 0, 0).n }\nfn main() {}\n", "true", true),
        ("acc_field", "struct Decl { name: String, n: i64 }\nenum Item { D(Decl), Other(i64) }\nstruct File { items: List[Item] }\nstruct Src { files: List[File] }\nstruct Token { kind: i64, text: String }\nstruct Parser { toks: List[Token], pos: usize }\nfn decl(s: Src, f: usize, i: usize) -> ref Decl {\n    match s.files[f].items[i] {\n        .D(d) => d,\n        _ => panic(\"no\"),\n    }\n}\nfn eat(take s: Src) {}\nfn len(x: String) -> usize { x.len() }\nfn weigh(d: Decl) -> i64 { d.n }\nimpl Parser {\n    fn tok(self) -> ref Token { self.toks[self.pos] }\n}\nfn f(s: Src) -> usize { decl(s, 0, 0).name.len() }\nfn main() {}\n", "refused", true),
        ("acc_lend", "struct Decl { name: String, n: i64 }\nenum Item { D(Decl), Other(i64) }\nstruct File { items: List[Item] }\nstruct Src { files: List[File] }\nstruct Token { kind: i64, text: String }\nstruct Parser { toks: List[Token], pos: usize }\nfn decl(s: Src, f: usize, i: usize) -> ref Decl {\n    match s.files[f].items[i] {\n        .D(d) => d,\n        _ => panic(\"no\"),\n    }\n}\nfn eat(take s: Src) {}\nfn len(x: String) -> usize { x.len() }\nfn weigh(d: Decl) -> i64 { d.n }\nimpl Parser {\n    fn tok(self) -> ref Token { self.toks[self.pos] }\n}\nfn f(s: Src) -> i64 { weigh(decl(s, 0, 0)) }\nfn main() {}\n", "true", true),
        ("acc_move_after", "struct Decl { name: String, n: i64 }\nenum Item { D(Decl), Other(i64) }\nstruct File { items: List[Item] }\nstruct Src { files: List[File] }\nstruct Token { kind: i64, text: String }\nstruct Parser { toks: List[Token], pos: usize }\nfn decl(s: Src, f: usize, i: usize) -> ref Decl {\n    match s.files[f].items[i] {\n        .D(d) => d,\n        _ => panic(\"no\"),\n    }\n}\nfn eat(take s: Src) {}\nfn len(x: String) -> usize { x.len() }\nfn weigh(d: Decl) -> i64 { d.n }\nimpl Parser {\n    fn tok(self) -> ref Token { self.toks[self.pos] }\n}\nfn f(take s: Src) -> i64 { const n = decl(s, 0, 0).n; eat(take s); n }\nfn main() {}\n", "true", true),
        ("acc_move_while", "struct Decl { name: String, n: i64 }\nenum Item { D(Decl), Other(i64) }\nstruct File { items: List[Item] }\nstruct Src { files: List[File] }\nstruct Token { kind: i64, text: String }\nstruct Parser { toks: List[Token], pos: usize }\nfn decl(s: Src, f: usize, i: usize) -> ref Decl {\n    match s.files[f].items[i] {\n        .D(d) => d,\n        _ => panic(\"no\"),\n    }\n}\nfn eat(take s: Src) {}\nfn len(x: String) -> usize { x.len() }\nfn weigh(d: Decl) -> i64 { d.n }\nimpl Parser {\n    fn tok(self) -> ref Token { self.toks[self.pos] }\n}\nfn f(take s: Src) -> usize { ref d = decl(s, 0, 0); eat(take s); d.name.len() }\nfn main() {}\n", "false", false),
        ("acc_mut_while", "struct Decl { name: String, n: i64 }\nenum Item { D(Decl), Other(i64) }\nstruct File { items: List[Item] }\nstruct Src { files: List[File] }\nstruct Token { kind: i64, text: String }\nstruct Parser { toks: List[Token], pos: usize }\nfn decl(s: Src, f: usize, i: usize) -> ref Decl {\n    match s.files[f].items[i] {\n        .D(d) => d,\n        _ => panic(\"no\"),\n    }\n}\nfn eat(take s: Src) {}\nfn len(x: String) -> usize { x.len() }\nfn weigh(d: Decl) -> i64 { d.n }\nimpl Parser {\n    fn tok(self) -> ref Token { self.toks[self.pos] }\n}\nfn f(mut s: Src) -> usize { ref d = decl(s, 0, 0); s.files.clear(); d.name.len() }\nfn main() {}\n", "false", true),
        ("acc_tok_hold", "struct Decl { name: String, n: i64 }\nenum Item { D(Decl), Other(i64) }\nstruct File { items: List[Item] }\nstruct Src { files: List[File] }\nstruct Token { kind: i64, text: String }\nstruct Parser { toks: List[Token], pos: usize }\nfn decl(s: Src, f: usize, i: usize) -> ref Decl {\n    match s.files[f].items[i] {\n        .D(d) => d,\n        _ => panic(\"no\"),\n    }\n}\nfn eat(take s: Src) {}\nfn len(x: String) -> usize { x.len() }\nfn weigh(d: Decl) -> i64 { d.n }\nimpl Parser {\n    fn tok(self) -> ref Token { self.toks[self.pos] }\n}\nimpl Parser { fn bad(mut self) -> usize { ref t = self.tok(); self.toks.clear(); t.text.len() } }\nfn main() {}\n", "false", true),
        ("acc_tok_kind", "struct Decl { name: String, n: i64 }\nenum Item { D(Decl), Other(i64) }\nstruct File { items: List[Item] }\nstruct Src { files: List[File] }\nstruct Token { kind: i64, text: String }\nstruct Parser { toks: List[Token], pos: usize }\nfn decl(s: Src, f: usize, i: usize) -> ref Decl {\n    match s.files[f].items[i] {\n        .D(d) => d,\n        _ => panic(\"no\"),\n    }\n}\nfn eat(take s: Src) {}\nfn len(x: String) -> usize { x.len() }\nfn weigh(d: Decl) -> i64 { d.n }\nimpl Parser {\n    fn tok(self) -> ref Token { self.toks[self.pos] }\n}\nfn f(p: Parser) -> i64 { p.tok().kind }\nfn main() {}\n", "true", true),
        ("acc_tok_mut", "struct Decl { name: String, n: i64 }\nenum Item { D(Decl), Other(i64) }\nstruct File { items: List[Item] }\nstruct Src { files: List[File] }\nstruct Token { kind: i64, text: String }\nstruct Parser { toks: List[Token], pos: usize }\nfn decl(s: Src, f: usize, i: usize) -> ref Decl {\n    match s.files[f].items[i] {\n        .D(d) => d,\n        _ => panic(\"no\"),\n    }\n}\nfn eat(take s: Src) {}\nfn len(x: String) -> usize { x.len() }\nfn weigh(d: Decl) -> i64 { d.n }\nimpl Parser {\n    fn tok(self) -> ref Token { self.toks[self.pos] }\n}\nimpl Parser { fn next(mut self) -> i64 { const k = self.tok().kind; self.pos += 1; k } }\nfn main() {}\n", "true", true),
        ("lib_add_after", "struct Node { name: String, n: i64 }\nstruct Body { exprs: Arena[Node] }\nfn len(x: String) -> usize { x.len() }\nfn weigh(d: Node) -> i64 { d.n }\nfn mk() -> Node { Node { name: \"a\".to_string(), n: 1 } }\nfn f(mut b: Body, e: Id[Node]) -> i64 { const n = b.exprs.get(e).n; const _ = b.exprs.add(mk()); n }\nfn main() {}\n", "true", true),
        ("lib_add_while", "struct Node { name: String, n: i64 }\nstruct Body { exprs: Arena[Node] }\nfn len(x: String) -> usize { x.len() }\nfn weigh(d: Node) -> i64 { d.n }\nfn mk() -> Node { Node { name: \"a\".to_string(), n: 1 } }\nfn f(mut b: Body, e: Id[Node]) -> usize { ref x = b.exprs.get(e); const _ = b.exprs.add(mk()); len(x.name) }\nfn main() {}\n", "false", true),
        ("lib_arg_mut", "struct Node { name: String, n: i64 }\nstruct Body { exprs: Arena[Node] }\nfn len(x: String) -> usize { x.len() }\nfn weigh(d: Node) -> i64 { d.n }\nfn mk() -> Node { Node { name: \"a\".to_string(), n: 1 } }\nfn both(d: Node, m: Id[Node]) -> i64 { d.n }\nfn f(mut b: Body, e: Id[Node]) -> i64 { both(b.exprs.get(e), b.exprs.add(mk())) }\nfn main() {}\n", "false", true),
        ("lib_bound", "struct Node { name: String, n: i64 }\nstruct Body { exprs: Arena[Node] }\nfn len(x: String) -> usize { x.len() }\nfn weigh(d: Node) -> i64 { d.n }\nfn mk() -> Node { Node { name: \"a\".to_string(), n: 1 } }\nfn f(b: Body, e: Id[Node]) -> usize { ref x = b.exprs.get(e); len(x.name) }\nfn main() {}\n", "true", true),
        ("lib_clone", "struct Node { name: String, n: i64 }\nstruct Body { exprs: Arena[Node] }\nfn len(x: String) -> usize { x.len() }\nfn weigh(d: Node) -> i64 { d.n }\nfn mk() -> Node { Node { name: \"a\".to_string(), n: 1 } }\nfn f(b: Body, e: Id[Node]) -> String { b.exprs.get(e).name.clone() }\nfn main() {}\n", "true", true),
        ("lib_fw_add_after", "struct Node { name: String, n: i64 }\nstruct Body { exprs: Arena[Node], tag: i64 }\nfn len(x: String) -> usize { x.len() }\nfn mk() -> Node { Node { name: \"a\".to_string(), n: 1 } }\nfn get(b: Body, e: Id[Node]) -> ref Node { b.exprs.get(e) }\nfn f(mut b: Body, e: Id[Node]) -> i64 { const n = get(b, e).n; const _ = b.exprs.add(mk()); n }\nfn main() {}\n", "true", true),
        ("lib_fw_add_while", "struct Node { name: String, n: i64 }\nstruct Body { exprs: Arena[Node], tag: i64 }\nfn len(x: String) -> usize { x.len() }\nfn mk() -> Node { Node { name: \"a\".to_string(), n: 1 } }\nfn get(b: Body, e: Id[Node]) -> ref Node { b.exprs.get(e) }\nfn f(mut b: Body, e: Id[Node]) -> usize { ref x = get(b, e); const _ = b.exprs.add(mk()); len(x.name) }\nfn main() {}\n", "false", true),
        ("lib_fw_bound", "struct Node { name: String, n: i64 }\nstruct Body { exprs: Arena[Node], tag: i64 }\nfn len(x: String) -> usize { x.len() }\nfn mk() -> Node { Node { name: \"a\".to_string(), n: 1 } }\nfn get(b: Body, e: Id[Node]) -> ref Node { b.exprs.get(e) }\nfn f(b: Body, e: Id[Node]) -> usize { ref x = get(b, e); len(x.name) }\nfn main() {}\n", "true", true),
        ("lib_fw_chain", "struct Node { name: String, n: i64 }\nstruct Body { exprs: Arena[Node], tag: i64 }\nfn len(x: String) -> usize { x.len() }\nfn mk() -> Node { Node { name: \"a\".to_string(), n: 1 } }\nfn get(b: Body, e: Id[Node]) -> ref Node { b.exprs.get(e) }\nfn get2(b: Body, e: Id[Node]) -> ref Node { get(b, e) }\nfn f(b: Body, e: Id[Node]) -> i64 { get2(b, e).n }\nfn main() {}\n", "refused", true),
        ("lib_fw_effect", "struct Node { name: String, n: i64 }\nstruct Body { exprs: Arena[Node], tag: i64 }\nfn len(x: String) -> usize { x.len() }\nfn mk() -> Node { Node { name: \"a\".to_string(), n: 1 } }\nfn get(b: Body, e: Id[Node]) -> ref Node { b.exprs.get(e) }\nfn idx(mut c: usize) -> usize { c += 1; c }\nfn at(xs: List[Node], mut c: usize) -> ref Node { xs.get(idx(mut c)).unwrap() }\nfn main() {}\n", "refused", true),
        ("lib_fw_read", "struct Node { name: String, n: i64 }\nstruct Body { exprs: Arena[Node], tag: i64 }\nfn len(x: String) -> usize { x.len() }\nfn mk() -> Node { Node { name: \"a\".to_string(), n: 1 } }\nfn get(b: Body, e: Id[Node]) -> ref Node { b.exprs.get(e) }\nfn f(b: Body, e: Id[Node]) -> i64 { get(b, e).n }\nfn main() {}\n", "true", true),
        ("lib_fw_tag_while", "struct Node { name: String, n: i64 }\nstruct Body { exprs: Arena[Node], tag: i64 }\nfn len(x: String) -> usize { x.len() }\nfn mk() -> Node { Node { name: \"a\".to_string(), n: 1 } }\nfn get(b: Body, e: Id[Node]) -> ref Node { b.exprs.get(e) }\nfn f(mut b: Body, e: Id[Node]) -> usize { ref x = get(b, e); b.tag = 3; len(x.name) }\nfn main() {}\n", "false", true),
        ("lib_fw_two", "struct Node { name: String, n: i64 }\nstruct Body { exprs: Arena[Node], tag: i64 }\nfn len(x: String) -> usize { x.len() }\nfn mk() -> Node { Node { name: \"a\".to_string(), n: 1 } }\nfn get(b: Body, e: Id[Node]) -> ref Node { b.exprs.get(e) }\nfn pick(a: Body, b: Body, e: Id[Node]) -> ref Node { b.exprs.get(e) }\nfn f(mut a: Body, b: Body, e: Id[Node]) -> usize { ref x = pick(a, b, e); a.tag = 2; len(x.name) }\nfn main() {}\n", "false", true),
        ("lib_fw_two_bad", "struct Node { name: String, n: i64 }\nstruct Body { exprs: Arena[Node], tag: i64 }\nfn len(x: String) -> usize { x.len() }\nfn mk() -> Node { Node { name: \"a\".to_string(), n: 1 } }\nfn get(b: Body, e: Id[Node]) -> ref Node { b.exprs.get(e) }\nfn pick(a: Body, b: Body, e: Id[Node]) -> ref Node { b.exprs.get(e) }\nfn f(a: Body, mut b: Body, e: Id[Node]) -> usize { ref x = pick(a, b, e); const _ = b.exprs.add(mk()); len(x.name) }\nfn main() {}\n", "false", true),
        ("lib_lend", "struct Node { name: String, n: i64 }\nstruct Body { exprs: Arena[Node] }\nfn len(x: String) -> usize { x.len() }\nfn weigh(d: Node) -> i64 { d.n }\nfn mk() -> Node { Node { name: \"a\".to_string(), n: 1 } }\nfn f(b: Body, e: Id[Node]) -> i64 { weigh(b.exprs.get(e)) }\nfn main() {}\n", "true", true),
        ("lib_list_get", "struct Node { name: String, n: i64 }\nstruct Body { exprs: Arena[Node] }\nfn len(x: String) -> usize { x.len() }\nfn weigh(d: Node) -> i64 { d.n }\nfn mk() -> Node { Node { name: \"a\".to_string(), n: 1 } }\nfn f(xs: List[Node]) -> i64 { if xs.get(0) is Some(x) { x.n } else { 0 } }\nfn main() {}\n", "true", true),
        ("lib_move_while", "struct Node { name: String, n: i64 }\nstruct Body { exprs: Arena[Node] }\nfn len(x: String) -> usize { x.len() }\nfn weigh(d: Node) -> i64 { d.n }\nfn mk() -> Node { Node { name: \"a\".to_string(), n: 1 } }\nfn eat(take b: Body) {}\nfn f(take b: Body, e: Id[Node]) -> usize { ref x = b.exprs.get(e); eat(take b); len(x.name) }\nfn main() {}\n", "false", false),
        ("lib_read", "struct Node { name: String, n: i64 }\nstruct Body { exprs: Arena[Node] }\nfn len(x: String) -> usize { x.len() }\nfn weigh(d: Node) -> i64 { d.n }\nfn mk() -> Node { Node { name: \"a\".to_string(), n: 1 } }\nfn f(b: Body, e: Id[Node]) -> i64 { b.exprs.get(e).n }\nfn main() {}\n", "true", true),
        ("lib_replace_while", "struct Node { name: String, n: i64 }\nstruct Body { exprs: Arena[Node] }\nfn len(x: String) -> usize { x.len() }\nfn weigh(d: Node) -> i64 { d.n }\nfn mk() -> Node { Node { name: \"a\".to_string(), n: 1 } }\nfn f(mut b: Body, e: Id[Node]) -> usize { ref x = b.exprs.get(e); b.exprs = Arena[Node].new(); len(x.name) }\nfn main() {}\n", "false", true),
        ("lib_two", "struct Node { name: String, n: i64 }\nstruct Body { exprs: Arena[Node] }\nfn len(x: String) -> usize { x.len() }\nfn weigh(d: Node) -> i64 { d.n }\nfn mk() -> Node { Node { name: \"a\".to_string(), n: 1 } }\nfn f(b: Body, e: Id[Node], g: Id[Node]) -> i64 { b.exprs.get(e).n + b.exprs.get(g).n }\nfn main() {}\n", "true", true),
    ] {
        assert_eq!(check_accepts(name, source), checked, "{name}: check");
        assert_eq!(verdict(name, source), want, "{name}");
    }
}

/// Review cases (7yodv0): a `ref` local bound to a leaf-declared view
/// lends the leaf, and a text literal in a function returning a view is
/// declared in the block the return leaves, not the function's own.
#[test]
fn leaf_view_review_cases() {
    for (name, source, want) in [
        ("lv_ref_lend", "struct Decl { name: String, n: i64 }\nstruct Src { files: List[List[Decl]] }\nfn decl(s: Src, f: usize, i: usize) -> ref Decl { s.files[f][i] }\nfn weigh(d: Decl) -> i64 { d.n }\nfn f(mut s: Src) -> i64 { ref d = decl(s, 0, 0); weigh(d) }\nfn main() {}\n", "true"),
        ("lv_lit_slot", "struct Token { k: i64 }\nstruct Parser { toks: List[Token] }\nfn show(t: str) -> usize { t.len() }\nfn tok2(p: Parser) -> ref Token { const n = show(\"hi\"); p.toks[n] }\nfn main() {}\n", "true"),
    ] {
        assert!(check_accepts(name, source), "{name}: check");
        assert_eq!(verdict(name, source), want, "{name}");
    }
}
