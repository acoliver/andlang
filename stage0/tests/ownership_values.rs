//! Copies of values with a unit part, `while` loops whose condition
//! binds, and two-phase receivers of generic methods, in the ownership
//! MIR pilot (`andlang oc`), in shadow: production admission is unchanged.

mod fixtures;

use std::path::{Path, PathBuf};
use std::process::{Command, Output};
use std::sync::OnceLock;

fn compiler() -> &'static Path {
    static EXE: OnceLock<PathBuf> = OnceLock::new();
    EXE.get_or_init(|| fixtures::build_stage1("andlang-oc-values-stage1"))
}

fn run(command: &str, name: &str, source: &str) -> Output {
    let file = Path::new(env!("CARGO_TARGET_TMPDIR")).join(format!("ocv_{name}.and"));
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
/// - A copy-type value with a unit part (an enum with a variant that
///   carries nothing) passed to a function: it is read whole, so the
///   place must hold a value and be free of exclusive loans.
/// - `while x is P(n) { .. }`: the binding is in scope in the body, and
///   the two are one region each turn of the loop opens.
/// - `xs.remove(xs.len() - 1)`: a generic method with a `mut self`
///   receiver is two-phase like any other, so its arguments may read the
///   receiver.
#[test]
fn value_pairs() {
    for (name, source) in [
        ("copy_arg", "copy enum Dir { Up, Down, Step(i64) }\ncopy struct Mark { d: Dir, n: i64 }\nstruct Holder { d: Dir, name: String }\nfn weight(d: Dir) -> i64 {\n    match d {\n        .Up => 1,\n        .Down => 2,\n        .Step(k) => k,\n    }\n}\nfn score(m: Mark) -> i64 { m.n }\nfn eat(take h: Holder) {}\nfn nothing(u: ()) {}\nfn main() {\n    const d = Dir.Step(3)\n    const m = Mark { d: Dir.Up, n: 4 }\n    var h = Holder { d: Dir.Down, name: \"a\".to_string() }\n    const k = weight(d) + weight(m.d) + score(m) + weight(h.d)\n    h.name = \"b\".to_string()\n    println(\"{k} {weight(d)}\")\n}\n"),
        ("copy_before_mut_arg", "copy enum Dir { Up, Down, Step(i64) }\nstruct Holder { d: Dir, name: String }\nfn weight(d: Dir) -> i64 {\n    match d {\n        .Up => 1,\n        .Down => 2,\n        .Step(k) => k,\n    }\n}\nfn eat_name(take s: String) {}\nfn rename(mut h: Holder) -> i64 { h.d = Dir.Up; 1 }\nfn two(d: Dir, k: i64) -> i64 { weight(d) + k }\nfn main() {\n    var h = Holder { d: Dir.Down, name: \"a\".to_string() }\n    println(\"{two(h.d, rename(mut h))}\")\n}\n"),
        ("copy_field_assign", "copy enum Dir { Up, Down, Step(i64) }\nstruct Holder { d: Dir, name: String }\nfn weight(d: Dir) -> i64 {\n    match d {\n        .Up => 1,\n        .Down => 2,\n        .Step(k) => k,\n    }\n}\nfn eat_name(take s: String) {}\nfn rename(mut h: Holder) -> i64 { h.d = Dir.Up; 1 }\nfn main() {\n    var h = Holder { d: Dir.Down, name: \"a\".to_string() }\n    const d = h.d\n    h.d = Dir.Step(2)\n    println(\"{weight(d) + weight(h.d)}\")\n}\n"),
        ("copy_part_after_sibling_moved", "copy enum Dir { Up, Down, Step(i64) }\nstruct Holder { d: Dir, name: String }\nfn weight(d: Dir) -> i64 {\n    match d {\n        .Up => 1,\n        .Down => 2,\n        .Step(k) => k,\n    }\n}\nfn eat_name(take s: String) {}\nfn rename(mut h: Holder) -> i64 { h.d = Dir.Up; 1 }\nfn main() {\n    const h = Holder { d: Dir.Down, name: \"a\".to_string() }\n    eat_name(take h.name)\n    println(\"{weight(h.d)}\")\n}\n"),
        ("copy_then_mut", "copy enum Dir { Up, Down, Step(i64) }\ncopy struct Mark { d: Dir, n: i64 }\nstruct Holder { d: Dir, name: String }\nfn weight(d: Dir) -> i64 {\n    match d {\n        .Up => 1,\n        .Down => 2,\n        .Step(k) => k,\n    }\n}\nfn score(m: Mark) -> i64 { m.n }\nfn eat(take h: Holder) {}\nfn nothing(u: ()) {}\nfn bump(mut h: Holder) -> i64 { 1 }\nfn two(d: Dir, k: i64) -> i64 { weight(d) + k }\nfn main() {\n    var h = Holder { d: Dir.Down, name: \"a\".to_string() }\n    println(\"{two(h.d, bump(mut h))}\")\n}\n"),
        ("copy_viewed", "copy enum Dir { Up, Down, Step(i64) }\ncopy struct Mark { d: Dir, n: i64 }\nstruct Holder { d: Dir, name: String }\nfn weight(d: Dir) -> i64 {\n    match d {\n        .Up => 1,\n        .Down => 2,\n        .Step(k) => k,\n    }\n}\nfn score(m: Mark) -> i64 { m.n }\nfn eat(take h: Holder) {}\nfn nothing(u: ()) {}\nfn main() {\n    var h = Holder { d: Dir.Down, name: \"a\".to_string() }\n    const v = h.name.as_str()\n    const k = weight(h.d)\n    println(\"{k} {v}\")\n}\n"),
        ("generic_receiver_field", "struct Cx { open: List[usize], n: usize }\nfn pop_last(mut cx: Cx) -> usize {\n    const h = cx.open.remove(cx.open.len() - 1)\n    cx.n = cx.n + h\n    h\n}\nfn main() {\n    var cx = Cx { open: List[usize].new(), n: 0 }\n    cx.open.push(3)\n    println(\"{pop_last(mut cx)}\")\n}\n"),
        ("generic_receiver_reads", "fn pop_last(mut xs: List[usize]) -> usize {\n    xs.remove(xs.len() - 1)\n}\nfn pop_at(mut xs: List[usize], k: usize) -> usize {\n    xs.remove(k)\n}\nfn main() {\n    var v = List[usize].new()\n    v.push(1)\n    const a = v.remove(v.len() - 1)\n    v.push(a)\n    println(\"{pop_last(mut v)}\")\n}\n"),
        ("loop_if_binding", "fn next(k: i64) -> i64? {\n    if k > 3 { None } else { Some(k + 1) }\n}\nfn last(start: i64) -> i64 {\n    var cur = start\n    loop {\n        if next(cur) is Some(n) {\n            cur = n\n        } else {\n            break\n        }\n    }\n    cur\n}\nfn main() {\n    println(\"{last(0)}\")\n}\n"),
        ("unit_arg", "copy enum Dir { Up, Down, Step(i64) }\ncopy struct Mark { d: Dir, n: i64 }\nstruct Holder { d: Dir, name: String }\nfn weight(d: Dir) -> i64 {\n    match d {\n        .Up => 1,\n        .Down => 2,\n        .Step(k) => k,\n    }\n}\nfn score(m: Mark) -> i64 { m.n }\nfn eat(take h: Holder) {}\nfn nothing(u: ()) {}\nfn main() {\n    const u = ()\n    nothing(u)\n    nothing(())\n}\n"),
        ("while_binding_continue_break", "fn next(k: i64) -> i64? {\n    if k > 9 { None } else { Some(k + 1) }\n}\nfn main() {\n    var cur = 0\n    var odd = 0\n    while next(cur) is Some(n) {\n        cur = n\n        if n == 2 {\n            continue\n        }\n        if n > 6 {\n            break\n        }\n        odd = odd + 1\n    }\n    println(\"{cur} {odd}\")\n}\n"),
        ("while_binding_unused", "fn next(k: i64) -> i64? {\n    if k > 3 { None } else { Some(k + 1) }\n}\nfn count(start: i64) -> i64 {\n    var t = 0\n    while next(start + t) is Some(n) {\n        t = t + 1\n    }\n    t\n}\nfn main() {\n    println(\"{count(0)}\")\n}\n"),
        ("while_chain_binding", "fn next(k: i64) -> i64? {\n    if k > 3 { None } else { Some(k + 1) }\n}\nfn main() {\n    var cur = 0\n    var steps = 0\n    while next(cur) is Some(n) && n < 3 {\n        cur = n\n        steps = steps + 1\n    }\n    println(\"{cur} {steps}\")\n}\n"),
        ("while_copy_binding", "fn next(k: i64) -> i64? {\n    if k > 3 { None } else { Some(k + 1) }\n}\nfn last(start: i64) -> i64 {\n    var cur = start\n    while next(cur) is Some(n) {\n        cur = n\n    }\n    cur\n}\nfn main() {\n    println(\"{last(0)}\")\n}\n"),
        ("while_elem_borrow_then_push", "enum E { W(String), C }\nfn show(s: String) {}\nfn main() {\n    var es = List[E].new()\n    es.push(E.W(\"w\".to_string()))\n    var n = 0\n    while es[0] is .W(s) {\n        show(s)\n        es.push(E.C)\n        n = n + 1\n        if n > 2 {\n            break\n        }\n    }\n}\n"),
        ("while_elem_copy_binding_push", "enum E { A(i64), C }\nfn usei(i: i64) {}\nfn main() {\n    var es = List[E].new()\n    es.push(E.A(1))\n    var n = 0\n    while es[0] is .A(i) {\n        usei(i)\n        es.push(E.C)\n        n = n + 1\n        if n > 2 {\n            break\n        }\n    }\n}\n"),
        ("while_place_borrow_then_assign", "enum E { W(String), C }\nfn show(s: String) {}\nfn main() {\n    var e = E.W(\"w\".to_string())\n    while e is .W(s) {\n        show(s)\n        e = E.C\n    }\n}\n"),
    ] {
        assert_eq!(verdict(name, source), "true", "{name}");
        assert!(check_accepts(name, source), "{name}: check rejects it");
    }
    for (name, source) in [
        ("copy_after_move", "copy enum Dir { Up, Down, Step(i64) }\ncopy struct Mark { d: Dir, n: i64 }\nstruct Holder { d: Dir, name: String }\nfn weight(d: Dir) -> i64 {\n    match d {\n        .Up => 1,\n        .Down => 2,\n        .Step(k) => k,\n    }\n}\nfn score(m: Mark) -> i64 { m.n }\nfn eat(take h: Holder) {}\nfn nothing(u: ()) {}\nfn main() {\n    const h = Holder { d: Dir.Down, name: \"a\".to_string() }\n    eat(take h)\n    println(\"{weight(h.d)}\")\n}\n"),
        ("copy_uninit", "copy enum Dir { Up, Down, Step(i64) }\ncopy struct Mark { d: Dir, n: i64 }\nstruct Holder { d: Dir, name: String }\nfn weight(d: Dir) -> i64 {\n    match d {\n        .Up => 1,\n        .Down => 2,\n        .Step(k) => k,\n    }\n}\nfn score(m: Mark) -> i64 { m.n }\nfn eat(take h: Holder) {}\nfn nothing(u: ()) {}\nfn main() {\n    var d: Dir\n    println(\"{weight(d)}\")\n}\n"),
        ("generic_receiver_viewed", "fn grow(mut v: List[usize]) -> usize { v.push(9); 0 }\nfn eat(take v: List[usize]) -> usize { 0 }\nfn mk() -> List[usize] {\n    var v = List[usize].new()\n    v.push(1)\n    v.push(2)\n    v\n}\nfn n(xs: [usize]) -> usize { xs.len() }\nfn main() {\n    var v = mk()\n    const s = v[..]\n    const a = v.remove(v.len() - 1)\n    println(\"{a} {n(s)}\")\n}\n"),
        ("unit_after_move", "struct U { a: (), b: String }\nfn f(a: ()) {}\nfn main() {\n    const x = U { a: (), b: \"hi\".to_string() }\n    const y = take x\n    f(x.a)\n}\n"),
        ("unit_uninit", "fn f(a: ()) {}\nfn main() {\n    var x: ()\n    f(x)\n}\n"),
        ("while_binding_move_in_body", "fn next(k: i64) -> i64? {\n    if k > 3 { None } else { Some(k + 1) }\n}\nfn eat(take s: String) {}\nfn main() {\n    var cur = 0\n    const t = \"t\".to_string()\n    while next(cur) is Some(n) {\n        cur = n\n        eat(take t)\n    }\n}\n"),
        ("while_elem_push_then_borrow", "enum E { W(String), C }\nfn show(s: String) {}\nfn main() {\n    var es = List[E].new()\n    es.push(E.W(\"w\".to_string()))\n    while es[0] is .W(s) {\n        es.push(E.C)\n        show(s)\n        break\n    }\n}\n"),
        ("while_place_borrow_assign", "enum E { W(String), C }\nfn show(s: String) {}\nfn main() {\n    var e = E.W(\"w\".to_string())\n    while e is .W(s) {\n        e = E.C\n        show(s)\n    }\n}\n"),
    ] {
        assert_eq!(verdict(name, source), "false", "{name}");
        assert!(!check_accepts(name, source), "{name}: check accepts it");
    }
}

/// An argument of a two-phase call that writes or moves the receiver:
/// `check` accepts both and the MIR rejects them (#217), for a generic
/// method as for any other.
#[test]
fn a_reserved_generic_receiver_is_not_changed() {
    for (name, source) in [
        ("generic_receiver_arg_moves", "fn grow(mut v: List[usize]) -> usize { v.push(9); 0 }\nfn eat(take v: List[usize]) -> usize { 0 }\nfn mk() -> List[usize] {\n    var v = List[usize].new()\n    v.push(1)\n    v.push(2)\n    v\n}\nfn main() {\n    var v = mk()\n    const a = v.remove(eat(take v))\n    println(\"{a}\")\n}\n"),
        ("generic_receiver_arg_writes", "fn grow(mut v: List[usize]) -> usize { v.push(9); 0 }\nfn eat(take v: List[usize]) -> usize { 0 }\nfn mk() -> List[usize] {\n    var v = List[usize].new()\n    v.push(1)\n    v.push(2)\n    v\n}\nfn main() {\n    var v = mk()\n    const a = v.remove(grow(mut v))\n    println(\"{a}\")\n}\n"),
    ] {
        assert_eq!(verdict(name, source), "false", "{name}");
        assert!(check_accepts(name, source), "{name}: check now rejects it; move it to `value_pairs`");
    }
}

/// A non-copy payload of a temporary belongs to the binding for this
/// iteration. Track moves of both that payload and unrelated locals.
#[test]
fn while_bindings_own_temporary_payloads() {
    for (name, source, accepted) in [
        ("while_binding_after", "fn eat(take s: String) {}\nfn main() {\n    var v = List[String].new()\n    v.push(\"a\".to_string())\n    const t = \"t\".to_string()\n    eat(take t)\n    while v.pop() is Some(s) {\n        eat(take s)\n    }\n    eat(take t)\n}\n", false),
        ("while_binding_twice", "fn eat(take s: String) {}\nfn main() {\n    var v = List[String].new()\n    v.push(\"a\".to_string())\n    while v.pop() is Some(s) {\n        eat(take s)\n        eat(take s)\n    }\n}\n", false),
        ("while_moved_binding", "fn eat(take s: String) {}\nfn main() {\n    var v = List[String].new()\n    v.push(\"a\".to_string())\n    v.push(\"b\".to_string())\n    var n = 0\n    while v.pop() is Some(s) {\n        if s.len() > 5 {\n            continue\n        }\n        n = n + 1\n        eat(take s)\n        if n > 9 {\n            break\n        }\n    }\n    println(\"{n}\")\n}\n", true),
    ] {
        assert_eq!(verdict(name, source), accepted.to_string(), "{name}");
        assert_eq!(check_accepts(name, source), accepted, "{name}: check");
    }
}

/// An owned built-in result does not shorten the loans of earlier
/// arguments. In `computed_later` the validator rejects the write during
/// the second operand, even though the production checker accepts it.
#[test]
fn owned_builtin_arguments() {
    for (name, source, want, accepted) in [
        ("box", "fn main() { const s = String.from(\"hello\"); const b = Box.new(take s); const x = Box.into_inner(take b); println(x) }\n", "true", true),
        ("box_moved", "fn main() { const s = String.from(\"hello\"); const b = Box.new(take s); println(s) }\n", "false", false),
        ("box_twice", "fn main() { const b = Box.new(String.new()); const x = Box.into_inner(take b); const y = Box.into_inner(take b); println(x); println(y) }\n", "false", false),
        ("box_unmarked", "fn main() { const s = String.new(); const b = Box.new(s) }\n", "refused", false),
        ("chars", "fn f(k: u32) -> bool { match char.from_u32(k) { Some(c) => c.is_ascii_digit() || c.is_ascii_alphabetic(), None => false } }\nfn main() { const ok = f(99); println(\"{ok}\") }\n", "true", true),
        ("computed", "fn text() -> String { String.from(\"x\") }\nfn main() { const s = String.from(\"xyz\"); const yes = s.starts_with(text().as_str()); println(\"{yes}\") }\n", "true", true),
        ("computed_escape", "fn id(x: str) -> str { x }\nfn main() { const v = id(String.new().as_str()); println(v) }\n", "refused", false),
        ("computed_later", "fn part(mut s: String) -> String { s.clear(); String.new() }\nfn main() { var s = String.from(\"xyz\"); const yes = s.starts_with(part(mut s).as_str()); println(\"{yes}\") }\n", "false", true),
        ("construct", "fn main() {\n    var s = String.new()\n    s.push('x')\n    s.push_str(String.from(\"yz\").as_str())\n    const v = s.as_str()\n    const ok = v.starts_with(\"x\") && v.ends_with(\"z\") && v.contains(\"y\")\n    const i = v.find(\"z\")\n    println(\"{ok} {i is Some(_)}\")\n}\n", "true", true),
        ("exchange", "fn main() { var a = String.new(); var b = String.from(\"b\"); std.mem.swap(mut a, mut b); const old = std.mem.replace(mut a, take b); println(a); println(old) }\n", "true", true),
        ("exchange_moved", "fn main() { var a = String.new(); const b = String.from(\"b\"); const old = std.mem.replace(mut a, take b); println(b) }\n", "false", false),
        ("exchange_uninit", "fn main() { var a: String; const old = std.mem.replace(mut a, String.new()); println(old) }\n", "false", false),
        ("exchange_view", "fn main() { var a = String.from(\"a\"); const v = a.as_str(); const old = std.mem.replace(mut a, String.new()); println(v); println(old) }\n", "false", false),
        ("int_methods", "fn f(k: usize) -> bool { k.wrapping_mul(2).checked_add(1) is Some(_) }\nfn main() {}\n", "true", true),
        ("moved_text", "fn eat(take s: String) {}\nfn main() { const s = String.from(\"x\"); eat(take s); const b = s.ends_with(\"x\"); println(\"{b}\") }\n", "false", false),
        ("swap_view", "fn main() { var a = String.new(); var b = String.from(\"b\"); const v = b.as_str(); std.mem.swap(mut a, mut b); println(v) }\n", "false", false),
    ] {
        assert_eq!(verdict(name, source), want, "{name}");
        assert_eq!(check_accepts(name, source), accepted, "{name}: check");
    }
}

fn format_case(name: &str, body: &str, want: &str, accepted: bool) {
    let helpers = r#"fn eat(take x: String) -> usize { x.len() }
fn bump(mut s: String) -> usize { s.push_str("!"); s.len() }
fn label(s: String) -> String { "[{s}]" }
fn first(a: str, b: str) -> str { a }
fn both(s: String, v: str) -> usize { s.len() + v.len() }
struct Pair { x: String, y: String }
fn clear(mut v: List[String]) -> usize { v.clear(); 0 }
fn main() {
    var x = "hi".to_string()
    var y = "yo".to_string()
"#;
    let name = format!("format_{name}");
    let source = format!("{helpers}    {body}\n}}\n");
    assert_eq!(verdict(&name, &source), want, "{name}");
    assert_eq!(check_accepts(&name, &source), accepted, "{name}: check");
}

/// The finished string owns its text, independent of the inputs.
#[test]
fn format_values() {
    format_case("computed", r#"const m = "{label(x)} {label(y)}"; println(m)"#, "true", true);
    format_case("computed_then_move", r#"const m = "{label(x)} {eat(take x)}"; println(m)"#, "true", true);
    format_case(
        "cond",
        r#"const v = if x.len() > 1 { x.as_str() } else { y.as_str() }; const m = "v {v}"; x.clear(); y.clear(); println(m)"#,
        "true",
        true,
    );
    format_case("deferred", r#"defer { const m = "deferred {x}"; println(m) }; x = take y"#, "true", true);
    format_case(
        "field",
        r#"var a = Pair { x: take x, y: take y }; const m = "{a.x} {bump(mut a.y)}"; println(m)"#,
        "true",
        true,
    );
    format_case(
        "index",
        r#"var v = List[String].new(); v.push(take x); const m = "{v[0]}"; v.clear(); println(m)"#,
        "true",
        true,
    );
    format_case(
        "loop",
        r#"for i in 0..3 { const m = "item {i}: {x}"; println(m); x.clear() }"#,
        "true",
        true,
    );
    format_case("order", r#"const m = "{bump(mut x)} {x}"; println(m)"#, "true", true);
    format_case("outer_good", r#"const n = both(x, "{bump(mut y)}".as_str()); println("{n}")"#, "true", true);
    format_case("owned", r#"const m = "{x}/{label(y)}"; x.clear(); y.clear(); println(m)"#, "true", true);
    format_case(
        "returned",
        r#"const m = "{first(x.as_str(), y.as_str())} {x}"; y.clear(); println(m)"#,
        "true",
        true,
    );
    format_case("self", r#"x = "[{x}]"; println(x)"#, "true", true);
    format_case("sibling", r#"const m = "{x} {bump(mut y)}"; println(m)"#, "true", true);
    format_case(
        "spec",
        r#"const n = 9; const c = 'x'; const m = "{n:04x} {c} {x:?}"; println(m)"#,
        "true",
        true,
    );
}

/// The source and the pilot both require initialized, live inputs.
#[test]
fn format_conflicts() {
    format_case(
        "bad_view",
        r#"const v = x.as_str(); x.clear(); const m = "{v}"; println(m)"#,
        "false",
        false,
    );
    format_case(
        "cond_bad",
        r#"const v = if x.len() > 1 { x.as_str() } else { y.as_str() }; y.clear(); const m = "v {v}"; println(m)"#,
        "false",
        false,
    );
    format_case("early_move", r#"const m = "{eat(take x)} {x}"; println(m)"#, "false", false);
    format_case("escaped", r#"const v = "label {x}".as_str(); println(v)"#, "refused", false);
    format_case(
        "late_view",
        r#"const v = x.as_str(); const m = "{v} {bump(mut x)}"; println(m)"#,
        "false",
        false,
    );
    format_case(
        "moved_field",
        r#"const a = Pair { x: take x, y: take y }; const k = eat(take a.x); const m = "{a.x}"; println(m)"#,
        "false",
        false,
    );
}

/// A later operand can change earlier text without a source diagnostic
/// (#217). The validator must still reject those calls.
#[test]
fn format_holds() {
    format_case("computed_before", r#"const m = "{x} {label(y)} {bump(mut x)}"; println(m)"#, "false", true);
    format_case(
        "field_bad",
        r#"var a = Pair { x: take x, y: take y }; const m = "{a.x} {bump(mut a.x)}"; println(m)"#,
        "false",
        true,
    );
    format_case(
        "index_bad",
        r#"var v = List[String].new(); v.push(take x); const m = "{v[0]} {clear(mut v)}"; println(m)"#,
        "false",
        true,
    );
    format_case("late", r#"const m = "{x} {bump(mut x)}"; println(m)"#, "false", true);
    format_case("late_move", r#"const m = "{x} {eat(take x)}"; println(m)"#, "false", true);
    format_case("outer", r#"const n = both(x, "{bump(mut x)}".as_str()); println("{n}")"#, "false", true);
    format_case(
        "returned_late",
        r#"const m = "{first(x.as_str(), y.as_str())} {bump(mut y)}"; println(m)"#,
        "false",
        true,
    );
}

/// Rebinding the name is legal. Changing the original owner while the
/// first operand still needs it is not, whether printing or storing.
#[test]
fn format_rebinding() {
    format_case(
        "rebind_after_format",
        r#"var v = x.as_str(); const m = "{v} {({ v = y.as_str(); x.clear(); 0 })}"; println(m)"#,
        "false",
        true,
    );
    format_case(
        "rebind_after_print",
        r#"var v = x.as_str(); println("{v} {({ v = y.as_str(); x.clear(); 0 })}")"#,
        "false",
        true,
    );
    format_case(
        "rebind_before_format",
        r#"var v = x.as_str(); const m = "{v} {({ x = take y; v = x.as_str(); 0 })}"; println(m)"#,
        "false",
        true,
    );
    format_case(
        "rebind_before_print",
        r#"var v = x.as_str(); println("{v} {({ x = take y; v = x.as_str(); 0 })}")"#,
        "false",
        true,
    );
    format_case(
        "rebind_only_format",
        r#"var v = x.as_str(); const m = "{v} {({ v = y.as_str(); 0 })}"; println(m)"#,
        "true",
        true,
    );
    format_case(
        "rebind_only_print",
        r#"var v = x.as_str(); println("{v} {({ v = y.as_str(); 0 })}")"#,
        "true",
        true,
    );
}

fn compare_case(name: &str, body: &str, want: &str, accepted: bool) {
    let helpers = r#"fn eq(a: str, b: str) -> bool { a == b }
fn clear(mut x: String) -> String { x.clear(); String.new() }
fn first(a: str, b: str) -> str { a }
fn eat(take x: String) -> String { String.new() }
fn main() {
    var x = "hi".to_string()
    var y = "yo".to_string()
"#;
    let name = format!("compare_{name}");
    let source = format!("{helpers}    {body}\n}}\n");
    assert_eq!(verdict(&name, &source), want, "{name}");
    assert_eq!(check_accepts(&name, &source), accepted, "{name}: check");
}

/// A comparison reads the original text only after both operands run.
/// In particular, a copied view must not lose its owner to the right
/// operand, even where the source checker allows the change (#217).
#[test]
fn text_comparisons() {
    for (name, body, want, accepted) in [
        (
            "all",
            r#"const a = x.as_str(); const b = y.as_str(); const m = (a == b || a != b) && (a < b || a >= b) && (a > b || a <= b); println("{m}")"#,
            "true",
            true,
        ),
        ("bad_move", r#"const m = x.as_str() >= eat(take x); println("{m}")"#, "false", true),
        (
            "compare",
            r#"const v = x.as_str(); const m = eq(v, "hi") && v != "yo"; x.clear(); println("{m}")"#,
            "true",
            true,
        ),
        (
            "cond_bad",
            r#"const v = if x.len() > 0 { x.as_str() } else { y.as_str() }; y.clear(); const m = "hi" == v; println("{m}")"#,
            "false",
            false,
        ),
        (
            "conditional",
            r#"const v = if x.len() > 0 { x.as_str() } else { y.as_str() }; const m = v == "hi"; x.clear(); println("{m}")"#,
            "true",
            true,
        ),
        (
            "dynamic",
            r#"var v = x.as_str(); const m = v == ({ v = y.as_str(); y.clone() }); println("{m}")"#,
            "true",
            true,
        ),
        (
            "elements",
            r#"var xs = List[String].new(); xs.push(take x); xs.push(take y); const m = xs[0].as_str() < xs[1].as_str(); xs.clear(); println("{m}")"#,
            "true",
            true,
        ),
        ("lhs", r#"const m = x.as_str() == clear(mut x); println("{m}")"#, "false", true),
        ("literals", r#"const m = "a" < "b"; println("{m}")"#, "true", true),
        ("moved_first", r#"const m = eat(take x) <= x.as_str(); println("{m}")"#, "false", false),
        ("other", r#"const m = x.as_str() < clear(mut y); println("{m}")"#, "true", true),
        (
            "rebound",
            r#"var v = x.as_str(); const m = v == ({ x = take y; v = x.as_str(); x.clone() }); println("{m}")"#,
            "false",
            true,
        ),
        (
            "returned",
            r#"const m = first(x.as_str(), y.as_str()) != "yes"; y.clear(); println("{m}")"#,
            "true",
            true,
        ),
        (
            "returned_bad",
            r#"const m = first(x.as_str(), y.as_str()) != clear(mut y); println("{m}")"#,
            "false",
            true,
        ),
        ("rhs", r#"const m = clear(mut x) == x.as_str(); println("{m}")"#, "true", true),
        ("temporary", r#"const m = x.clone().as_str() == clear(mut x); println("{m}")"#, "true", true),
        (
            "view_bad",
            r#"const v = x.as_str(); x.clear(); const m = v == "hi"; println("{m}")"#,
            "false",
            false,
        ),
    ] {
        compare_case(name, body, want, accepted);
    }
}

fn shared_ref_case(name: &str, body: &str, want: &str, accepted: bool) {
    let helpers = r#"fn both(s: String, n: usize) -> usize { read(s) + n }
struct Pair { a: String, b: String }
fn eat(take s: String) {}
fn read(s: String) -> usize { s.len() }
fn grow(mut s: String) -> usize { s.push_str("!"); s.len() }
fn main() {
    var p = Pair { a: "a".to_string(), b: "b".to_string() }
    var xs = List[String].new()
    xs.push("hi".to_string())
"#;
    let name = format!("shared_ref_{name}");
    let source = format!("{helpers}    {body}\n}}\n");
    assert_eq!(verdict(&name, &source), want, "{name}");
    assert_eq!(check_accepts(&name, &source), accepted, "{name}: check");
}

/// Binding reads the place now, even if the binding itself is unused.
#[test]
fn shared_ref_reads() {
    shared_ref_case("uninit", r#"var t: String; ref r = t"#, "false", false);
    shared_ref_case("unit", r#"var x: (); ref q = x"#, "false", false);
    shared_ref_case("moved", r#"eat(take p.a); ref a = p.a"#, "false", false);
    shared_ref_case("partial_whole", r#"eat(take p.b); ref a = p; println(a.a)"#, "false", false);
    shared_ref_case("partial", r#"eat(take p.b); ref a = p.a; println(a)"#, "true", true);
    shared_ref_case("list_bad_index", r#"var k: usize; ref a = xs[k]; println(a)"#, "false", false);
    shared_ref_case(
        "esc",
        r#"const v = { const y = "a".to_string(); ref r = y; r.as_str() }"#,
        "refused",
        false,
    );
    shared_ref_case("varref", r#"mut ref a = p.a; a.clear()"#, "refused", true);
}

/// A shared ref aliases its place, including copy values and reborrows.
#[test]
fn shared_ref_lifetimes() {
    shared_ref_case("field", r#"ref a = p.a; p.b.clear(); println(a); p.a.clear()"#, "true", true);
    shared_ref_case("field_write", r#"ref a = p.a; p.a.clear(); println(a)"#, "false", false);
    shared_ref_case("whole", r#"ref r = p; p.b.clear(); println(r.a)"#, "false", false);
    shared_ref_case("child", r#"ref r = p; ref a = r.a; p.a.clear(); println(a)"#, "false", false);
    shared_ref_case("whole_child", r#"ref r = p; ref a = r.a; p.b.clear(); println(a)"#, "true", true);
    shared_ref_case("copy", r#"var i = 3; ref k = i; i = 5; println("{k}")"#, "false", false);
    shared_ref_case("copy_used", r#"var i = 3; ref k = i; const j = k; i = 5; println("{j}")"#, "true", true);
    shared_ref_case("arg", r#"ref a = p.a; const k = both(a, grow(mut p.a)); println("{k}")"#, "false", true);
    shared_ref_case(
        "arg_ok",
        r#"ref a = p.a; const k = both(a, grow(mut p.b)); println("{k}")"#,
        "true",
        true,
    );
    shared_ref_case(
        "pattern",
        r#"const opt = Some(take p.a); if opt is Some(s) { ref r = s; println(r) }"#,
        "true",
        true,
    );
    shared_ref_case("view", r#"ref a = p.a; const s = a.as_str(); p.a.clear(); println(s)"#, "false", true);
    shared_ref_case("view_ok", r#"ref a = p.a; const s = a.as_str(); println(s); p.a.clear()"#, "true", true);
    shared_ref_case("subview", r#"const v = { ref r = p.a; r.as_str() }; println(v)"#, "true", true);
}

/// A later iteration or deferred block may still need the original place.
#[test]
fn shared_ref_control() {
    shared_ref_case("deferred", r#"ref a = p.a; defer { println(a) }; p.a.clear()"#, "false", false);
    shared_ref_case("list", r#"ref a = xs[0]; println(a); xs.clear()"#, "true", true);
    shared_ref_case("list_changed", r#"ref a = xs[0]; xs.clear(); println(a)"#, "false", false);
    shared_ref_case(
        "list_branch",
        r#"ref a = xs[0]; if p.a.len() > 0 { xs.clear() } else { println(a) }"#,
        "true",
        true,
    );
    shared_ref_case(
        "list_loop",
        r#"ref a = xs[0]; for i in 0..3 { println(a); xs.clear() }"#,
        "false",
        false,
    );
    shared_ref_case(
        "per_turn",
        r#"for i in 0..3 { ref a = xs[0]; println(a); xs.push(p.a.clone()) }"#,
        "true",
        true,
    );
    shared_ref_case(
        "box",
        r#"var b = Box.new(take p); ref a = b.a; b.a.clear(); println(a)"#,
        "false",
        false,
    );
}

/// A projection must not end the parent reference before an inner index
/// runs. Once the element is bound, only the list remains borrowed.
#[test]
fn shared_ref_nested_indices() {
    for ty in ["String", "usize"] {
        for (name, index, after, ok) in [
            ("write", "change(mut p.s)", "", false),
            ("move", "consume(take p.s)", "", false),
            ("apart", "change(mut other)", "", true),
            ("after", "0", "p.s.clear()", true),
        ] {
            let name = format!("ref_nested_{ty}_{name}");
            let source = format!(
                r#"struct T {{ xs: List[List[{ty}]], s: String }}
fn change(mut s: String) -> usize {{ s.clear(); 0 }}
fn consume(take s: String) -> usize {{ 0 }}
fn probe(take input: T) {{
    var p = take input
    var other = String.new()
    ref r = p
    ref a = r.xs[0][{index}]
    {after}
    println("{{a}}")
}}
fn main() {{}}
"#
            );
            assert_eq!(verdict(&name, &source), if ok { "true" } else { "false" }, "{name}");
            assert_eq!(check_accepts(&name, &source), ok, "{name}: check");
        }
    }
}

/// A successful test owns its temporary's payload. A place instead lends
/// its part. Each trip around the loop gets fresh storage for the binding.
#[test]
fn owned_pattern_slots() {
    let prelude = "fn eat(take s: String) {}\n\
                   fn see(s: String) {}\n\
                   fn pair() -> (String, String) { (\"a\".to_string(), \"b\".to_string()) }\n";
    for (name, body, want) in [
        ("pat_pop", "while xs.pop() is Some(x) { out.push(take x) }", true),
        ("pat_continue", "while xs.pop() is Some(x) { eat(take x); continue }", true),
        ("pat_twice", "while xs.pop() is Some(x) { eat(take x); see(x) }", false),
        ("pat_if", "if xs.pop() is Some(x) { out.push(take x) }", true),
        ("pat_nested", "if Some(pair()) is Some((x, y)) { eat(take x); see(y) }", true),
        ("pat_taken_part", "if Some(pair()) is Some((x, y)) { eat(take x); see(x) }", false),
        (
            "pat_guard_read",
            "match xs.pop() { Some(x) if !x.is_empty() => eat(take x), Some(y) => eat(take y), None => () }",
            true,
        ),
        ("pat_guard_mixed", "match (xs.pop(), 1) { (Some(x), n) if n > 0 => eat(take x), _ => () }", true),
        (
            "pat_guard_twice",
            "match xs.pop() { Some(x) if !x.is_empty() => { eat(take x); see(x) }, _ => () }",
            false,
        ),
        ("pat_chain", "if xs.pop() is Some(x) && !x.is_empty() { eat(take x) }", true),
        ("pat_deferred", "if xs.pop() is Some(x) { defer { see(x) }; eat(take x) }", false),
        ("pat_ref", "if xs.pop() is Some(x) { ref r = x; eat(take x); see(r) }", false),
        ("pat_tuple", "match pair() { (x, y) => { eat(take x); eat(take y) } }", true),
        ("pat_whole", "match pair() { p => { eat(take p.0); see(p.1) } }", true),
        ("pat_partial", "match pair() { p => { eat(take p.0); see(p.0) } }", false),
        ("pat_borrowed", "var p = xs.pop(); if p is Some(x) { p = None; see(x) }", false),
    ] {
        let source = format!(
            "{prelude}fn f(mut xs: List[String]) {{\n    var out = List[String].new()\n    {body}\n}}\nfn main() {{}}\n"
        );
        assert_eq!(verdict(name, &source), want.to_string(), "{name}");
        assert_eq!(check_accepts(name, &source), want, "{name}: check");
    }
}

/// A guard may fail after using a binding. Do not transfer its payload
/// before that outcome is known, or retry a different alternative.
#[test]
fn tentative_bindings_are_refused() {
    for (name, arm) in [
        ("pat_guard_move", "Some(x) if consume(take x) => ()"),
        ("pat_guard_alt", "Some(x) | Some(x) if !x.is_empty() => ()"),
    ] {
        let source = format!(
            "fn consume(take x: String) -> bool {{ false }}\n\
             fn f(mut xs: List[String]) {{ match xs.pop() {{ {arm}, _ => (), }} }}\n\
             fn main() {{}}\n"
        );
        assert_eq!(verdict(name, &source), "refused", "{name}");
    }
}

/// The guard consumes s once, whichever alternative matched. Failure
/// reaches the next arm with s gone, even though `check` restarts it.
#[test]
fn guard_failure_skips_remaining_alternatives() {
    for (name, fallback, want) in
        [("pat_guard_once", "()", "true"), ("pat_guard_again", "eat(take s)", "false")]
    {
        let source = format!(
            r#"enum E {{ A(i64), B(i64) }}
fn eat(take s: String) {{}}
fn f(e: E) {{
    const s = "v".to_string()
    match e {{
        .A(n) | .B(n) if {{ eat(take s); n > 0 }} => (),
        _ => {fallback},
    }}
}}
fn main() {{}}
"#
        );
        assert_eq!(verdict(name, &source), want, "{name}");
        assert!(check_accepts(name, &source), "{name}");
    }
}

/// An operand loan outlives every continuing arm and ends at the call.
/// Terminal owned returns unwind instead, without executing the call.
#[test]
fn control_under_operand_loans() {
    let prelude = r#"fn see(x: String, n: usize) -> usize { n }
fn write(mut x: String, n: usize) -> usize { n }
fn edit(mut x: String) -> usize { x.clear(); 0 }
fn text(x: String) -> str { x.as_str() }
"#;
    for (name, body, want, checked) in [
        ("flow_shared", "see(x, if c { x.len() } else { edit(mut y) })", "true", true),
        ("flow_bad", "see(x, if c { edit(mut x) } else { 0 })", "false", false),
        ("flow_exclusive", "write(mut x, if c { y.len() } else { 0 })", "true", true),
        ("flow_match", "see(x, match n { Some(k) => k, None => y.len() })", "true", true),
        ("flow_match_bad", "see(x, match n { Some(k) => k, None => edit(mut x) })", "false", false),
        ("flow_local", "see(x, { const t = y.clone(); t.len() })", "true", true),
        (
            "flow_nested",
            "see(x, if c { write(mut y, if c { x.len() } else { 1 }) } else { 0 })",
            "true",
            true,
        ),
        ("flow_release", "const a = see(x, if c { y.len() } else { 0 }); x.clear(); a", "true", true),
        ("flow_return", "see(x, if c { return y.len() } else { 0 })", "true", true),
        ("flow_return_bad", "see(x, if c { return edit(mut x) } else { 0 })", "false", true),
        ("flow_defer", "see(x, { defer { x.clear() }; 1 })", "refused", false),
        ("flow_view", "const v = text(x); if c { println(v) }; v.len()", "true", true),
        ("flow_view_bad", "const v = text(x); if c { x.clear() }; v.len()", "false", false),
        ("flow_continue", "loop { see(x, if c { continue } else { 0 }); break }; 0", "refused", true),
    ] {
        let source = format!("{prelude}fn f(mut x: String, mut y: String, c: bool, n: usize?) -> usize {{ {body} }}\nfn main() {{}}\n");
        assert_eq!(verdict(name, &source), want, "{name}");
        assert_eq!(check_accepts(name, &source), checked, "{name}");
    }
}

#[test]
fn propagation_under_operand_loans() {
    for (name, ret, body, want) in [
        ("flow_option", "usize?", "Some(see(x, n?))", "true"),
        ("flow_result", "Result[usize, String]", "Ok(see(x, result(y)?))", "true"),
        ("flow_cleanup", "Result[usize, String]", "defer { y.clear() }; Ok(see(x, result(y)?))", "refused"),
    ] {
        let source = format!(
            "fn see(x: String, n: usize) -> usize {{ n }}\n\
             fn result(x: String) -> Result[usize, String] {{ Ok(x.len()) }}\n\
             fn f(mut x: String, mut y: String, n: usize?) -> {ret} {{ {body} }}\nfn main() {{}}\n"
        );
        assert_eq!(verdict(name, &source), want, "{name}");
        assert!(check_accepts(name, &source), "{name}");
    }
}

/// Discard the result, not the receiver mutation, argument transfers,
/// calls in later arguments or their effects on deferred reads.
#[test]
fn discarded_owned_calls() {
    let prelude = r#"struct Pair { s: String, n: usize }
fn wrap(take s: String) -> Pair { Pair { s, n: 0 } }
fn see(s: String) {}
fn inspect(s: String, n: usize) -> Pair { Pair { s: s.clone(), n } }
fn change(mut s: String) -> usize { s.clear(); 0 }
"#;
    for (name, body, want) in [
        ("discard_pop", "const _ = xs.pop(); xs.clear()", "true"),
        ("discard_loop", "while !xs.is_empty() { const _ = xs.pop() }", "true"),
        ("discard_take", "const _ = wrap(take s); see(t)", "true"),
        ("discard_after", "const _ = wrap(take s); see(s)", "false"),
        ("discard_defer", "defer { see(s) }; const _ = wrap(take s)", "false"),
        ("discard_release", "const _ = inspect(s, change(mut t)); s.clear()", "true"),
        ("discard_loan", "const _ = inspect(s, change(mut s))", "false"),
        ("discard_place", "const p = wrap(take s); const _ = p; see(p.s)", "refused"),
    ] {
        let source = format!(
            "{prelude}fn f(mut xs: List[String]) {{\n    var s = \"s\".to_string()\n    var t = \"t\".to_string()\n    {body}\n}}\nfn main() {{}}\n"
        );
        assert_eq!(verdict(name, &source), want, "{name}");

        assert_eq!(check_accepts(name, &source), want != "false", "{name}");
    }
}

/// A panic still reads the completed message, including the original
/// backing of text rebound while evaluating a later operand.
#[test]
fn panic_messages() {
    format_case("panic_literal", r#"panic("bad")"#, "true", true);
    format_case("panic_direct", r#"panic(x.as_str())"#, "true", true);
    format_case("panic_moved", r#"const _ = eat(take x); panic(x.as_str())"#, "false", false);
    format_case("panic_later", r#"panic("{x} {bump(mut x)}")"#, "false", true);
    format_case("panic_other", r#"panic("{x} {bump(mut y)}")"#, "true", true);
    format_case("panic_late_move", r#"panic("{x.as_str()} {eat(take x)}")"#, "false", false);
    format_case("panic_scalar", r#"panic("{x.len()} {bump(mut x)}")"#, "true", true);
    format_case("panic_returned", r#"panic("{first(x.as_str(), y.as_str())} {bump(mut y)}")"#, "false", true);
    format_case(
        "panic_rebind",
        r#"var v = x.as_str(); panic("{v} {({ v = y.as_str(); x.clear(); 0 })}")"#,
        "false",
        true,
    );
    format_case("panic_slice", r#"panic("{x.as_str()[..]} {bump(mut x)}")"#, "false", false);
    format_case("panic_unreached", r#"defer { println(x) }; panic("stop")"#, "refused", true);
    format_case("panic_deferred", r#"defer { panic("stop") }; println(x)"#, "refused", true);
    format_case(
        "panic_branch",
        r#"if x.is_empty() { const _ = eat(take x); panic("stop") }; println(x)"#,
        "true",
        true,
    );
    format_case(
        "panic_join",
        r#"if x.is_empty() { panic("stop") } else { const _ = eat(take x) }; println(x)"#,
        "false",
        false,
    );
    format_case(
        "panic_conditional",
        r#"defer { println(x) }; if y.is_empty() { const _ = eat(take x); panic("stop") }; println(y)"#,
        "true",
        true,
    );
    format_case("panic_unreachable", r#"unreachable()"#, "true", true);
    format_case("panic_todo", r#"todo()"#, "true", true);
}

/// Only the continuing arm reaches the call. The earlier argument is
/// still borrowed while the other arm evaluates the panic message.
#[test]
fn panic_under_operand_loan() {
    for (name, target, want) in [("panic_overlap", "s", "false"), ("panic_disjoint", "t", "true")] {
        let source = format!(
            r#"fn bump(mut s: String) -> usize {{ s.clear(); 0 }}
fn both(x: String, n: usize) -> usize {{ n }}
fn f(mut s: String, mut t: String, c: bool) -> usize {{
    both(s, if c {{ panic("{{bump(mut {target})}}") }} else {{ 1 }})
}}
fn main() {{}}
"#
        );
        assert!(check_accepts(name, &source), "{name}");
        assert_eq!(verdict(name, &source), want, "{name}");
    }
}

/// With no normal exit the source checks the defer at registration,
/// before the assignment. The pilot must not skip that obligation.
#[test]
fn panic_defer_registration() {
    let source = r#"fn main() {
    var x: String
    defer { println(x) }
    x = "ready".to_string()
    panic("stop");
}
"#;
    let check = run("check", "panic_registration", source);
    assert!(!check.status.success());
    assert!(String::from_utf8_lossy(&check.stderr).contains("E0510"));
    let out = run("oc", "panic_registration", source);
    assert_eq!(out.status.code(), Some(3));
    assert!(String::from_utf8_lossy(&out.stderr).contains("whose end is not reached"));
}

/// Contract mode must leave both edges to the validator: a read inside
/// the check and a move that reaches the body are both observable.
#[test]
fn contract_edges() {
    let prelude = "fn eat(take s: String) {}\nfn consume(take s: String) -> bool { true }\n";
    for (name, function, want) in [
        ("requires", "fn f(s: String) -> usize requires s.len() > 0 { s.len() }", "true"),
        ("safety", "unsafe fn f(n: i64) -> i64 requires(safety) n > 0 { n }", "true"),
        (
            "requires_body",
            "fn f(take s: String) -> usize requires s.len() > 0 { eat(take s); s.len() }",
            "false",
        ),
        ("debug_read", "fn f(take s: String) { eat(take s); debug_assert(s.len() > 0) }", "false"),
        ("debug_move", "fn f(take s: String) { debug_assert(consume(take s)); println(s) }", "false"),
        ("debug_then_move", "fn f(take s: String) { debug_assert(s.len() > 0); eat(take s) }", "true"),
        ("ensures_value", "fn f(n: i64) -> i64 ensures result == n { n }", "true"),
        ("ensures_old", "fn f(mut n: i64) ensures n == old(n) + 1 { n += 1 }", "refused"),
    ] {
        let source = format!("{prelude}{function}\nfn main() {{}}\n");
        assert_eq!(verdict(name, &source), want, "{name}");
        assert_eq!(check_accepts(name, &source), want != "false", "{name}: check");
    }
}

/// The predicate is an ordinary graph call on the enabled path, not
/// part of the failure diagnostic or an unchecked stand-in.
#[test]
fn contract_predicate_call() {
    let source = "pure fn ok(s: str) -> bool { s.len() > 0 }\n\
                  fn f(s: str) -> usize requires ok(s) { s.len() }\nfn main() {}\n";
    assert_eq!(verdict("predicate", source), "true");
    let out = run("oc-mir", "predicate", source);
    assert!(out.status.success());
    let mir = String::from_utf8(out.stdout).unwrap();
    let body = mir.split_once("fn 1 f\n").unwrap().1.split_once("fn 2 main").unwrap().0;
    let (gate, check) = body.split_once("call f0(lend p0)").unwrap();
    let (test, continuation) = check.split_once("  stop\n").unwrap();
    assert!(gate.contains("  branch ") && test.contains("  branch ") && continuation.contains("  return = "));
}

/// Scalar literals preserve their bits in the graph's signed carrier.
/// An operand beside one still has its ordinary ownership obligations.
#[test]
fn unsigned_literal_bits() {
    for (name, function, bits, ok) in [
        ("high_bit", "fn f() -> u64 { 9223372036854775808u64 }", "(-9223372036854775808)%Z", true),
        (
            "max_arg",
            "fn f(take x: u64) -> u64 { x }\nfn g() -> u64 { f(18446744073709551615u64) }",
            "(-1)%Z",
            true,
        ),
        ("max_read", "fn room(i: usize, p: str) -> bool { i <= usize.MAX - p.len() }", "(-1)%Z", true),
        (
            "max_moved",
            "fn eat(take s: String) {}\nfn f(take s: String) -> bool { eat(take s); usize.MAX > s.len() }",
            "(-1)%Z",
            false,
        ),
    ] {
        let source = format!("{function}\nfn main() {{}}\n");
        assert_eq!(check_accepts(name, &source), ok, "{name}: check");
        let out = run("oc", name, &source);
        let graph = String::from_utf8_lossy(&out.stdout);
        assert!(out.status.success() && graph.contains(bits), "{name}");
        assert!(graph.contains(&format!("main_rows result after = {ok}.")), "{name}");
    }
}

/// An owned value leaves its iteration before being delivered to the
/// destination. Even a discarded result must consume its operand.
#[test]
fn owned_loop_results() {
    for (name, body, want) in [
        ("lv_taken", "const z = loop { break take x }; z.len()", "true"),
        ("lv_moved", "const z = loop { break take x }; x.len()", "false"),
        ("lv_discard", "const _ = loop { break take x }; x.len()", "false"),
        ("lv_back", "const z = loop { if c { continue }; break take x }; z.len()", "true"),
        ("lv_many", "const z = loop { if c { break take x }; break \"b\".to_string() }; z.len()", "true"),
        (
            "lv_many_bad",
            "const z = loop { if c { break take x }; break \"b\".to_string() }; x.len()",
            "false",
        ),
        ("lv_old_dest", "var y = x.len(); y = loop { break y + 1 }; y", "true"),
        ("lv_nested", "loop { const z = loop { break x.len() }; break z }", "true"),
        ("lv_diverge", "loop { break if c { panic(\"no\") } else { x.len() } }", "true"),
        ("lv_ret", "loop { if c { return 0 }; break x.len() }", "true"),
        ("lv_cross", "loop { defer { println(x) }; break x.len() }", "refused"),
        ("lv_outer", "defer { println(x) }; loop { break x.len() }", "true"),
        ("lv_outer_bad", "defer { println(x) }; const y = loop { break take x }; y.len()", "false"),
        ("lv_view", "const v = loop { break x.as_str() }; v.len()", "refused"),
        ("lv_move_inside", "const z = loop { eat(take x); break x.len() }; z", "false"),
    ] {
        let source = format!("fn eat(take x: String) {{}}\nfn f(take x: String, c: bool) -> usize {{ {body} }}\nfn main() {{}}\n");
        assert_eq!(check_accepts(name, &source), want != "false", "{name}: check");
        assert_eq!(verdict(name, &source), want, "{name}");
    }
}

/// Early returns and the tail converge before the postcondition. A
/// return through a range must leave it before the result loop.
#[test]
fn postcondition_value_loop() {
    for (name, f, want) in [
        ("lv_post", "fn f(n: i64) -> i64 ensures result == n { if n == 0 { return 0 }; n }", "true"),
        (
            "lv_post_move",
            "fn f(take x: String) -> usize ensures result == x.len() { eat(take x); 0 }",
            "false",
        ),
        (
            "lv_cross_return",
            "fn f(n: i64) -> i64 ensures result == n { for k in 0..3 { if n == k { return k } }; n }",
            "true",
        ),
    ] {
        let source = format!("fn eat(take x: String) {{}}\n{f}\nfn main() {{}}\n");
        assert_eq!(check_accepts(name, &source), want != "false", "{name}: check");
        assert_eq!(verdict(name, &source), want, "{name}");
    }
}

/// A valued break must skip the range's normal continuation, not just
/// store the result and leave the nearest iteration. In particular the
/// skipped code must not repair an uninitialized local or read a move.
#[test]
fn range_exit_paths() {
    for (name, function, want) in [
        ("rx_nested", "fn f(n: i64) -> i64 ensures result == n { for i in 0..3 { for j in 0..3 { if n == i + j { return n } } }; n }", "true"),
        ("rx_moved", "fn f(take s: String) -> usize ensures result == s.len() { for i in 0..3 { if s.len() == i { eat(take s); return i } }; s.len() }", "false"),
        ("rx_inner_defer", "fn f(n: i64) -> i64 ensures result == n { for k in 0..3 { defer { println(\"done\") }; if n == k { return k } }; n }", "refused"),
        ("rx_outer_defer", "fn f(n: i64) -> i64 ensures result == n { defer { println(\"done\") }; for k in 0..3 { if n == k { return k } }; n }", "refused"),
        ("rx_while", "fn f(n: i64) -> i64 ensures result == n { while n > 0 { return n }; n }", "refused"),
        ("rx_label", "fn f(take s: String) -> usize { const v = top: loop { for i in 0..3 { if i == 1 { break top take s } }; break \"b\".to_string() }; v.len() }", "true"),
        ("rx_label_bad", "fn f(take s: String) -> usize { const v = top: loop { for i in 0..3 { if i == 1 { break top take s } }; break \"b\".to_string() }; s.len() }", "false"),
        ("rx_continue", "fn f(n: i64) -> i64 ensures result == n { for k in 0..3 { if k == 0 { continue }; if n == k { return k } }; n }", "true"),
        ("rx_skip", "fn f(take s: String) -> usize { const n = top: loop { for i in 0..3 { if i == 1 { eat(take s); break top i } }; break s.len() }; n }", "true"),
        ("rx_uninit", "fn f(c: bool) -> usize { var s: String; const n = top: loop { for i in 0..3 { if c { break top i } }; s = \"s\".to_string(); break 0 }; s.len() + n }", "false"),
    ] {
        let source = format!("fn eat(take s: String) {{}}\n{function}\nfn main() {{}}\n");
        assert_eq!(check_accepts(name, &source), want != "false", "{name}: check");
        assert_eq!(verdict(name, &source), want, "{name}");
    }
}

/// Text and range patterns read the scrutinee; a text matched against
/// literals only is read once; copy-only `is` tests on a `mut` parameter
/// read in place; array literals own their elements; and a named
/// returned view is a child region that branches, loops and jumps may
/// cross (og_check view_sel, unw8). A write to the view's origin while it
/// is held is rejected even inside a nested block, which both source
/// checkers miss (#217). `check` is the self-hosted checker.
#[test]
fn batch_two_rules() {
    for (name, source, want, checked) in [
        ("pat_c1", "struct R { pos: (usize, usize)?, n: usize }\nfn f(mut r: R) -> usize { if r.n > 0 && r.pos is Some((a, b)) { r.n = a; return b }; 0 }\nfn main() {}\n", "true", true),
        ("pat_c2", "struct R { pos: (usize, usize)?, n: usize }\nfn f(mut r: R) -> usize { if r.pos is Some((a, b)) && a == b { r.pos = None; return a }; 0 }\nfn main() {}\n", "true", true),
        ("pat_c4", "struct R { pair: (usize, usize), n: usize }\nfn f(mut r: R) -> usize { const (a, b) = r.pair; r.pair = (0, 0); a + b }\nfn main() {}\n", "true", true),
        ("pat_c5", "struct R { pos: (usize, usize)?, n: usize }\nfn bump(mut r: R) -> bool { r.pos = None; true }\nfn f(mut r: R) -> usize { if r.pos is Some((a, b)) && bump(mut r) { return a + b }; 0 }\nfn main() {}\n", "true", true),
        ("pat_s1", "fn f(m: str) -> i64 { match m { \"a\" => 1, \"bc\" => 2, _ => 0 } }\nfn main() {}\n", "true", true),
        ("pat_s2", "fn f(n: i64) -> i64 { match n { 1..=3 => 1, 4..=9 => 2, _ => 0 } }\nfn main() {}\n", "true", true),
        ("pat_s3", "fn eat(take s: String) {}\nfn f(take s: String) -> i64 { match s.as_str() { \"a\" => { eat(take s); 1 }, _ => 0 } }\nfn main() {}\n", "true", true),
        ("pat_s5", "fn f(mut s: String) -> i64 { match s.as_str() { \"a\" => { s.clear(); 1 }, _ => 0 } }\nfn main() {}\n", "true", true),
        ("pat_t1", "fn f(m: str) -> i64 { match m { \"a\" => 1, \"bc\" | \"d\" => 2, _ => 0 } }\nfn main() {}\n", "true", true),
        ("pat_t2", "fn f(mut s: String) -> i64 { match s.as_str() { \"a\" => { s.clear(); 1 }, _ => 0 } }\nfn main() {}\n", "true", true),
        ("pat_t3", "fn eat(take s: String) {}\nfn f(take s: String) -> i64 { match s.as_str() { \"a\" => { eat(take s); 1 }, _ => 0 } }\nfn main() {}\n", "true", true),
        ("pat_t4", "fn eat(take s: String) {}\nfn f(take s: String) -> i64 { const v = s.as_str(); eat(take s); match v { \"a\" => 1, _ => 0 } }\nfn main() {}\n", "false", false),
        ("hold_arm_clear_then_use", "struct Tok { kind: i64, text: String }\nstruct P { toks: List[Tok], pos: usize, n: i64 }\nfn tok(p: P) -> ref Tok { p.toks[p.pos] }\nfn see(s: String) -> usize { s.len() }\nfn eat(take s: String) {}\nfn f(mut p: P, c: bool) -> usize { ref t = tok(p); if c { p.toks.clear(); see(t.text) } else { 0 } }\nfn main() {}\n", "false", true),
        ("hold_arm_mut_then_use", "struct Tok { kind: i64, text: String }\nstruct P { toks: List[Tok], pos: usize, n: i64 }\nfn tok(p: P) -> ref Tok { p.toks[p.pos] }\nfn see(s: String) -> usize { s.len() }\nfn eat(take s: String) {}\nfn f(mut p: P, c: bool) -> usize { ref t = tok(p); if c { p.n = 2; see(t.text) } else { 0 } }\nfn main() {}\n", "false", true),
        ("hold_arm_use_other_mut", "struct Tok { kind: i64, text: String }\nstruct P { toks: List[Tok], pos: usize, n: i64 }\nfn tok(p: P) -> ref Tok { p.toks[p.pos] }\nfn see(s: String) -> usize { s.len() }\nfn eat(take s: String) {}\nfn f(mut p: P, c: bool) -> usize { ref t = tok(p); if c { see(t.text) } else { p.n = 2; 0 } }\nfn main() {}\n", "false", true),
        ("hold_array_move", "struct Tok { kind: i64, text: String }\nstruct P { toks: List[Tok], pos: usize, n: i64 }\nfn tok(p: P) -> ref Tok { p.toks[p.pos] }\nfn see(s: String) -> usize { s.len() }\nfn eat(take s: String) {}\nfn count(xs: [String]) -> usize { xs.len() }\nfn f(take s: String) -> usize { const n = count([s][..]); see(s) + n }\nfn main() {}\n", "false", false),
        ("hold_array_owned", "struct Tok { kind: i64, text: String }\nstruct P { toks: List[Tok], pos: usize, n: i64 }\nfn tok(p: P) -> ref Tok { p.toks[p.pos] }\nfn see(s: String) -> usize { s.len() }\nfn eat(take s: String) {}\nfn f(take s: String) -> usize { const xs = [s]; xs.len() }\nfn main() {}\n", "true", true),
        ("hold_array_slice", "struct Tok { kind: i64, text: String }\nstruct P { toks: List[Tok], pos: usize, n: i64 }\nfn tok(p: P) -> ref Tok { p.toks[p.pos] }\nfn see(s: String) -> usize { s.len() }\nfn eat(take s: String) {}\nfn count(xs: [i64]) -> usize { xs.len() }\nfn f(a: i64, b: i64) -> usize { count([a, b][..]) }\nfn main() {}\n", "true", true),
        ("hold_early_return", "struct Tok { kind: i64, text: String }\nstruct P { toks: List[Tok], pos: usize, n: i64 }\nfn tok(p: P) -> ref Tok { p.toks[p.pos] }\nfn see(s: String) -> usize { s.len() }\nfn eat(take s: String) {}\nfn f(p: P) -> usize { ref t = tok(p); if t.kind == 0 { return 1 }; see(t.text) }\nfn main() {}\n", "true", true),
        ("hold_is_text", "struct Tok { kind: i64, text: String }\nstruct P { toks: List[Tok], pos: usize, n: i64 }\nfn tok(p: P) -> ref Tok { p.toks[p.pos] }\nfn see(s: String) -> usize { s.len() }\nfn eat(take s: String) {}\nfn f(p: P) -> usize { ref t = tok(p); if t.kind == 1 && t.text.len() > 0 { see(t.text) } else { 0 } }\nfn main() {}\n", "true", true),
        ("hold_loop_bind_break", "struct Tok { kind: i64, text: String }\nstruct P { toks: List[Tok], pos: usize, n: i64 }\nfn tok(p: P) -> ref Tok { p.toks[p.pos] }\nfn see(s: String) -> usize { s.len() }\nfn eat(take s: String) {}\nfn f(p: P) -> usize { var k = 0; loop { ref t = tok(p); if t.kind == 0 { break }; k += 1; if k > 3 { break } }; k }\nfn main() {}\n", "true", true),
        ("hold_loop_bind_continue", "struct Tok { kind: i64, text: String }\nstruct P { toks: List[Tok], pos: usize, n: i64 }\nfn tok(p: P) -> ref Tok { p.toks[p.pos] }\nfn see(s: String) -> usize { s.len() }\nfn eat(take s: String) {}\nfn f(p: P) -> usize { var k = 0; while k < 3 { k += 1; ref t = tok(p); if t.kind == 0 { continue }; k += see(t.text) }; k }\nfn main() {}\n", "true", true),
        ("hold_match_kind", "struct Tok { kind: i64, text: String }\nstruct P { toks: List[Tok], pos: usize, n: i64 }\nfn tok(p: P) -> ref Tok { p.toks[p.pos] }\nfn see(s: String) -> usize { s.len() }\nfn eat(take s: String) {}\nfn f(p: P) -> usize { ref t = tok(p); match t.kind { 0 => see(t.text), _ => 2 } }\nfn main() {}\n", "true", true),
        ("hold_outside_mut_break", "struct Tok { kind: i64, text: String }\nstruct P { toks: List[Tok], pos: usize, n: i64 }\nfn tok(p: P) -> ref Tok { p.toks[p.pos] }\nfn see(s: String) -> usize { s.len() }\nfn eat(take s: String) {}\nfn f(mut p: P) -> usize { ref t = tok(p); loop { p.toks.clear(); break }; see(t.text) }\nfn main() {}\n", "false", true),
        ("hold_static_text", "struct Tok { kind: i64, text: String }\nstruct P { toks: List[Tok], pos: usize, n: i64 }\nfn tok(p: P) -> ref Tok { p.toks[p.pos] }\nfn see(s: String) -> usize { s.len() }\nfn eat(take s: String) {}\nstruct M { name: ref(static) str, n: i64 }\nfn f() -> i64 { const m = M { name: \"x\", n: 2 }; m.n }\nfn main() {}\n", "true", true),
        ("hold_while_mut", "struct Tok { kind: i64, text: String }\nstruct P { toks: List[Tok], pos: usize, n: i64 }\nfn tok(p: P) -> ref Tok { p.toks[p.pos] }\nfn see(s: String) -> usize { s.len() }\nfn eat(take s: String) {}\nfn f(mut p: P) -> usize { ref t = tok(p); var k = 0; while k < 3 { p.toks.clear(); k += see(t.text) }; k }\nfn main() {}\n", "false", true),
        ("hold_while_read", "struct Tok { kind: i64, text: String }\nstruct P { toks: List[Tok], pos: usize, n: i64 }\nfn tok(p: P) -> ref Tok { p.toks[p.pos] }\nfn see(s: String) -> usize { s.len() }\nfn eat(take s: String) {}\nfn f(p: P) -> usize { ref t = tok(p); var k = 0; while k < 3 { k += see(t.text) }; k }\nfn main() {}\n", "true", true),
    ] {
        assert_eq!(check_accepts(name, source), checked, "{name}: check");
        assert_eq!(verdict(name, source), want, "{name}");
    }
}
