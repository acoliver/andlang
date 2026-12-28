//! Slices in the ownership MIR pilot (`andlang oc`, compiler/src/oc_slice.and),
//! in shadow: production admission is unchanged. A slice is a view of the
//! whole list, array or text it is of.

mod fixtures;

#[path = "ownership_batches/pin.rs"]
pub mod pin;
use pin::{pin, Pin::*};

const LENT_VIEW: &str = include_str!("../../tests/run/array/view_lent_as_mut.and");

#[test]
fn lent_view_writes_through_the_backing_array() {
    let out = pin::run("oc-mir", "lent_view_mir", LENT_VIEW);
    let mir = String::from_utf8_lossy(&out.stdout);
    assert!(out.status.success(), "{mir}");
    let (set, main) = mir.split_once("fn 1 main").unwrap();
    assert!(set.contains("p0 = move "), "{set}");
    // Only the borrowed integer argument gets a fresh slot. The mutable
    // argument must lend the array that both names read after the call.
    let mut rest = main;
    for step in [
        "watch n1 s0",
        "touch n1",
        "end n1",
        "hold #0 exclusive s0",
        "call f0(held #0,",
        "release #0",
        "watch n1 s0",
        "copy s0",
        "touch n1",
        "end n1",
        "copy s0",
    ] {
        rest = rest.split_once(step).unwrap_or_else(|| panic!("missing {step} in {rest}")).1;
    }
}

#[test]
fn lent_view_keeps_other_borrows_and_resumes_its_own() {
    let call = "    set(mut s, 9)";
    let insert = |line: &str| LENT_VIEW.replace(call, &format!("{call}\n    {line}"));
    let after = format!("{}    a.reverse()\n}}\n", LENT_VIEW.trim_end().strip_suffix('}').unwrap());
    let twice = insert("set(mut s, 8)");
    for (name, source) in [("lent_original", LENT_VIEW), ("lent_after", &after), ("lent_twice", &twice)] {
        let out = pin::run("oc-check", name, source);
        let text = String::from_utf8_lossy(&out.stdout);
        assert_eq!(out.status.code(), Some(0), "{name}: {text}");
        assert!(text.lines().last().unwrap().starts_with("GATE3\taccept\t"), "{name}: {text}");
    }
    let alias = LENT_VIEW.replace(call, &format!("    const t = s\n{call}\n    println(\"{{t[0]}}\")"));
    let before = LENT_VIEW.replace(call, &format!("    a[0] = 7\n{call}"));
    let during = LENT_VIEW.replace("mut s, 9", "mut s, { a.reverse(); 9 }");
    for (name, source, site) in [
        ("lent_before", before, ":13:12\tE0603"),
        ("lent_alias", alias, ":14:5\tE0601"),
        ("lent_argument", during, ":13:18\tE0601"),
        ("lent_reverse", insert("a.reverse()"), ":14:5\tE0601"),
        ("lent_element", insert("a[0] = 7"), ":14:12\tE0603"),
        ("lent_replace", insert("a = [2, 3]"), ":14:9\tE0603"),
    ] {
        let out = pin::run("oc-check", name, &source);
        let text = String::from_utf8_lossy(&out.stdout);
        let last = text.lines().last().unwrap_or_default();
        assert_eq!(out.status.code(), Some(1), "{name}: {text}");
        assert!(last.starts_with("GATE3\treject\tPC ") && last.ends_with(site), "{name}: {text}");
    }
}

#[test]
fn lent_view_protects_projections_and_argument_sources() {
    let project = "fn set(mut s: [i64]) { s[0] = 4 }\nfn main() {\n    var a = [1, 2]\n    var s = a[..]\n    const t = s[{ set(mut s); 0usize }..]\n    println(\"{t[0]}\")\n}\n";
    let high = project.replace("{ set(mut s); 0usize }..", "..{ set(mut s); 1usize }");
    let index = project.replace("}..]", "}]").replace("{t[0]}", "{t}");
    let earlier = "fn set(x: i64, mut s: [i64]) { s[0] = x }\nfn main() {\n    var a = [1, 2]\n    var s = a[..]\n    ref r = a[0]\n    set(r, mut s)\n}\n";
    let later =
        earlier.replace("x: i64, mut s: [i64]", "mut s: [i64], x: i64").replace("r, mut s", "mut s, r");
    for (name, source, site) in [
        ("lent_low", project, ":5:19\tE0601"),
        ("lent_high", &high, ":5:21\tE0601"),
        ("lent_index", &index, ":5:19\tE0601"),
        ("lent_later", &later, ":6:5\tE0601"),
    ] {
        let out = pin::run("oc-check", name, source);
        let text = String::from_utf8_lossy(&out.stdout);
        let last = text.lines().last().unwrap_or_default();
        assert_eq!(out.status.code(), Some(1), "{name}: {text}");
        assert!(last.starts_with("GATE3\treject\tPC ") && last.ends_with(site), "{name}: {text}");
    }
    // A preceding argument can lose its source when copied to a temporary.
    // Either refuse the call or diagnose it. A separate copy is legal.
    let out = pin::run("oc", "lent_earlier", earlier);
    assert_ne!(pin::verdict("lent_earlier", &out), "true");
    let copied = earlier.replace("set(r, mut s)", "const c = r\n    set(c, mut s)");
    let read = project.replace("set(mut s); 0usize", "a.len() - 1");
    let sole = project.replace("const t = s[{ set(mut s); 0usize }..]", "set(mut s)\n    const t = s[..]");
    for (name, source) in [("lent_copied", copied), ("lent_read", read), ("lent_sole", sole)] {
        let out = pin::run("oc", name, &source);
        assert_eq!(pin::verdict(name, &out), "true", "{name}");
    }
}

#[test]
fn lent_view_must_not_reuse_a_stale_origin() {
    let relay = "fn set(mut s: [i64]) { s[0] = 3 }\nfn relay(mut t: [i64]) { set(mut t) }\nfn main() {\n    var a = [1, 2]\n    var s = a[..]\n    relay(mut s)\n    println(\"{s[0]}\")\n}\n";
    let out = pin::run("oc", "lent_relay", relay);
    assert_eq!(pin::verdict("lent_relay", &out), "true");
    let caller = relay
        .replace(
            "    relay(mut s)",
            "    var b = [3, 4]\n    s = b[..]\n    const t = b[..]\n    relay(mut s)",
        )
        .replace("{s[0]}", "{t[0]}");
    let callee = format!("static C: [i64; 2] = [1, 2]\n{}", relay.replace("s[0] = 3", "s = C[..]"));
    for (name, source) in [("lent_rebound", caller), ("lent_replaced", callee)] {
        let out = pin::run("oc", name, &source);
        assert_ne!(pin::verdict(name, &out), "true", "{name}");
    }
    // Reading the backing array as a later argument conflicts with the loan.
    let later = LENT_VIEW.replace("mut s, 9", "mut s, a[0]");
    let out = pin::run("oc", "lent_backing_read", &later);
    assert_eq!(pin::verdict("lent_backing_read", &out), "false");
}

/// Slices lent to calls, named, indexed, iterated and passed on.
/// A slice keeps its whole base borrowed
/// from where it is made to its last use.
#[test]
fn slice_pairs() {
    for (name, source, expected) in [
        ("contains", "fn n(xs: [i64]) -> usize { xs.len() }\nfn grow(mut v: List[i64]) -> usize { v.push(9); 0 }\nfn eat(take v: List[i64]) -> usize { 0 }\nfn mk() -> List[i64] {\n    var v = List[i64].new()\n    v.push(1)\n    v.push(2)\n    v\n}\nfn has(xs: [i64], k: i64) -> bool { xs.contains(k) }\nfn main() {\n    const v = mk()\n    println(\"{has(v[..], 2)}\")\n}\n", Legal),
        ("copy_out", "fn n(xs: [i64]) -> usize { xs.len() }\nfn main() {\n    var v = List[i64].new()\n    v.push(1)\n    const z = {\n        const s = v[..]\n        s\n    }\n    println(\"{n(z)}\")\n}\n", Legal),
        ("each", "fn n(xs: [i64]) -> usize { xs.len() }\nfn grow(mut v: List[i64]) -> usize { v.push(9); 0 }\nfn eat(take v: List[i64]) -> usize { 0 }\nfn mk() -> List[i64] {\n    var v = List[i64].new()\n    v.push(1)\n    v.push(2)\n    v\n}\nfn sum(xs: [i64]) -> i64 {\n    var t = 0\n    for x in xs {\n        t = t + x\n    }\n    t\n}\nfn main() {\n    const v = mk()\n    println(\"{sum(v[..])}\")\n}\n", Legal),
        ("each_local", "fn n(xs: [i64]) -> usize { xs.len() }\nfn grow(mut v: List[i64]) -> usize { v.push(9); 0 }\nfn eat(take v: List[i64]) -> usize { 0 }\nfn mk() -> List[i64] {\n    var v = List[i64].new()\n    v.push(1)\n    v.push(2)\n    v\n}\nfn main() {\n    var v = mk()\n    var t = 0\n    const s = v[..]\n    for x in s {\n        t = t + x\n    }\n    v.push(t)\n    println(\"{t}\")\n}\n", Legal),
        ("each_slice_expr", "fn n(xs: [i64]) -> usize { xs.len() }\nfn mk() -> List[i64] {\n    var v = List[i64].new()\n    v.push(1)\n    v.push(2)\n    v\n}\nfn main() {\n    const v = mk()\n    var t = 0\n    for x in v[1..] {\n        t = t + x\n    }\n    println(\"{t}\")\n}\n", Legal),
        ("elem_string", "fn total(xs: [String]) -> usize {\n    var t = 0\n    for x in xs {\n        t = t + x.len()\n    }\n    t + xs[0].len()\n}\nfn main() {\n    var v = List[String].new()\n    v.push(\"a\".to_string())\n    println(\"{total(v[..])}\")\n}\n", Legal),
        ("elem_view_param", "fn first(xs: [String]) -> usize {\n    const z = {\n        const t = xs[0].as_str()\n        t\n    }\n    z.len()\n}\nfn main() {\n    var v = List[String].new()\n    v.push(\"a\".to_string())\n    println(\"{first(v[..])}\")\n}\n", Legal),
        ("field", "struct Bag { items: List[i64], n: i64 }\nfn n(xs: [i64]) -> usize { xs.len() }\nfn grow(mut v: List[i64]) -> usize { v.push(9); 0 }\nfn eat(take v: List[i64]) -> usize { 0 }\nfn mk() -> List[i64] {\n    var v = List[i64].new()\n    v.push(1)\n    v.push(2)\n    v\n}\nfn main() {\n    var b = Bag { items: mk(), n: 0 }\n    const k = n(b.items[..])\n    b.n = 3\n    println(\"{k} {b.n}\")\n}\n", Legal),
        ("index", "fn n(xs: [i64]) -> usize { xs.len() }\nfn grow(mut v: List[i64]) -> usize { v.push(9); 0 }\nfn eat(take v: List[i64]) -> usize { 0 }\nfn mk() -> List[i64] {\n    var v = List[i64].new()\n    v.push(1)\n    v.push(2)\n    v\n}\nfn first(xs: [i64]) -> i64 {\n    if xs.is_empty() {\n        return 0\n    }\n    xs[0] + xs[xs.len() - 1]\n}\nfn main() {\n    const v = mk()\n    println(\"{first(v[..])}\")\n}\n", Legal),
        ("len", "fn n(xs: [i64]) -> usize { xs.len() }\nfn grow(mut v: List[i64]) -> usize { v.push(9); 0 }\nfn eat(take v: List[i64]) -> usize { 0 }\nfn mk() -> List[i64] {\n    var v = List[i64].new()\n    v.push(1)\n    v.push(2)\n    v\n}\nfn main() {\n    const v = mk()\n    println(\"{n(v[..])} {n(v[1..])} {n(v[0..v.len()])}\")\n}\n", Legal),
        ("local", "fn n(xs: [i64]) -> usize { xs.len() }\nfn grow(mut v: List[i64]) -> usize { v.push(9); 0 }\nfn eat(take v: List[i64]) -> usize { 0 }\nfn mk() -> List[i64] {\n    var v = List[i64].new()\n    v.push(1)\n    v.push(2)\n    v\n}\nfn main() {\n    var v = mk()\n    const s = v[..]\n    const k = n(s)\n    v.push(3)\n    println(\"{k}\")\n}\n", Legal),
        ("mut_param", "fn n(xs: [i64]) -> usize { xs.len() }\nfn grow(mut v: List[i64]) -> usize { v.push(9); 0 }\nfn eat(take v: List[i64]) -> usize { 0 }\nfn mk() -> List[i64] {\n    var v = List[i64].new()\n    v.push(1)\n    v.push(2)\n    v\n}\nfn f(mut v: List[i64]) -> usize {\n    const k = n(v[..])\n    v.push(1)\n    k\n}\nfn main() {\n    var v = mk()\n    println(\"{f(mut v)}\")\n}\n", Legal),
        ("nested_slice_bound", "fn n(xs: [i64]) -> usize { xs.len() }\nfn mk() -> List[i64] {\n    var v = List[i64].new()\n    v.push(1)\n    v.push(2)\n    v\n}\nfn main() {\n    const v = mk()\n    println(\"{n(v[n(v[1..])..])}\")\n}\n", Legal),
        ("param_list", "fn n(xs: [i64]) -> usize { xs.len() }\nfn grow(mut v: List[i64]) -> usize { v.push(9); 0 }\nfn eat(take v: List[i64]) -> usize { 0 }\nfn mk() -> List[i64] {\n    var v = List[i64].new()\n    v.push(1)\n    v.push(2)\n    v\n}\nfn f(v: List[i64]) -> usize {\n    const s = v[..]\n    n(s) + n(v[1..])\n}\nfn main() {\n    const v = mk()\n    println(\"{f(v)}\")\n}\n", Legal),
        ("pass", "fn n(xs: [i64]) -> usize { xs.len() }\nfn grow(mut v: List[i64]) -> usize { v.push(9); 0 }\nfn eat(take v: List[i64]) -> usize { 0 }\nfn mk() -> List[i64] {\n    var v = List[i64].new()\n    v.push(1)\n    v.push(2)\n    v\n}\nfn m(xs: [i64]) -> usize { n(xs) + n(xs[1..]) }\nfn main() {\n    const v = mk()\n    println(\"{m(v[..])}\")\n}\n", Legal),
        ("receiver_lit", "fn n(xs: [i64]) -> usize { xs.len() }\nfn mk() -> List[i64] {\n    var v = List[i64].new()\n    v.push(1)\n    v.push(2)\n    v\n}\nstruct Pad { total: usize }\nimpl Pad {\n    fn add(mut self, xs: [i64]) { self.total = self.total + xs.len() }\n}\nfn main() {\n    const v = mk()\n    var p = Pad { total: 0 }\n    p.add(v[1..])\n    println(\"{p.total}\")\n}\n", Legal),
        ("receiver", "fn n(xs: [i64]) -> usize { xs.len() }\nfn mk() -> List[i64] {\n    var v = List[i64].new()\n    v.push(1)\n    v.push(2)\n    v\n}\nstruct Pad { total: usize }\nimpl Pad {\n    fn add(mut self, xs: [i64]) { self.total = self.total + xs.len() }\n}\nfn main() {\n    const v = mk()\n    var p = Pad { total: 0 }\n    p.add(v[0..v.len()])\n    println(\"{p.total}\")\n}\n", Legal),
        ("str_slice", "fn len(s: str) -> usize { s.len() }\nfn main() {\n    var t = \"hello\".to_string()\n    const k = len(t[1..3])\n    t.push_str(\"!\")\n    println(\"{k}\")\n}\n", Legal),
        ("two_slices", "fn n(xs: [i64]) -> usize { xs.len() }\nfn grow(mut v: List[i64]) -> usize { v.push(9); 0 }\nfn eat(take v: List[i64]) -> usize { 0 }\nfn mk() -> List[i64] {\n    var v = List[i64].new()\n    v.push(1)\n    v.push(2)\n    v\n}\nfn both(a: [i64], b: [i64]) -> usize { a.len() + b.len() }\nfn main() {\n    const v = mk()\n    println(\"{both(v[..1], v[1..])}\")\n}\n", Legal),
    ] {
        pin(name, source, expected);
    }
    for (name, source, expected) in [
        ("alias_write", "fn n(xs: [i64]) -> usize { xs.len() }\nfn grow(mut v: List[i64]) -> usize { v.push(9); 0 }\nfn eat(take v: List[i64]) -> usize { 0 }\nfn mk() -> List[i64] {\n    var v = List[i64].new()\n    v.push(1)\n    v.push(2)\n    v\n}\nfn main() {\n    var v = mk()\n    const s = v[..]\n    const t = s\n    v.push(3)\n    println(\"{n(t)}\")\n}\n", Illegal),
        ("copy_out_write", "fn n(xs: [i64]) -> usize { xs.len() }\nfn main() {\n    var v = List[i64].new()\n    v.push(1)\n    const z = {\n        const s = v[..]\n        s\n    }\n    v.push(2)\n    println(\"{n(z)}\")\n}\n", Illegal),
        ("each_push", "fn n(xs: [i64]) -> usize { xs.len() }\nfn grow(mut v: List[i64]) -> usize { v.push(9); 0 }\nfn eat(take v: List[i64]) -> usize { 0 }\nfn mk() -> List[i64] {\n    var v = List[i64].new()\n    v.push(1)\n    v.push(2)\n    v\n}\nfn main() {\n    var v = mk()\n    const s = v[..]\n    for x in s {\n        v.push(x)\n    }\n}\n", Illegal),
        ("local_assign", "fn n(xs: [i64]) -> usize { xs.len() }\nfn grow(mut v: List[i64]) -> usize { v.push(9); 0 }\nfn eat(take v: List[i64]) -> usize { 0 }\nfn mk() -> List[i64] {\n    var v = List[i64].new()\n    v.push(1)\n    v.push(2)\n    v\n}\nfn main() {\n    var v = mk()\n    const s = v[..]\n    v = mk()\n    println(\"{n(s)}\")\n}\n", Illegal),
        ("local_move", "fn n(xs: [i64]) -> usize { xs.len() }\nfn grow(mut v: List[i64]) -> usize { v.push(9); 0 }\nfn eat(take v: List[i64]) -> usize { 0 }\nfn mk() -> List[i64] {\n    var v = List[i64].new()\n    v.push(1)\n    v.push(2)\n    v\n}\nfn main() {\n    const v = mk()\n    const s = v[..]\n    const k = eat(take v)\n    println(\"{n(s)} {k}\")\n}\n", Illegal),
        ("local_write", "fn n(xs: [i64]) -> usize { xs.len() }\nfn grow(mut v: List[i64]) -> usize { v.push(9); 0 }\nfn eat(take v: List[i64]) -> usize { 0 }\nfn mk() -> List[i64] {\n    var v = List[i64].new()\n    v.push(1)\n    v.push(2)\n    v\n}\nfn main() {\n    var v = mk()\n    const s = v[..]\n    v.push(3)\n    println(\"{n(s)}\")\n}\n", Illegal),
        ("moved_base", "fn n(xs: [i64]) -> usize { xs.len() }\nfn grow(mut v: List[i64]) -> usize { v.push(9); 0 }\nfn eat(take v: List[i64]) -> usize { 0 }\nfn mk() -> List[i64] {\n    var v = List[i64].new()\n    v.push(1)\n    v.push(2)\n    v\n}\nfn main() {\n    const v = mk()\n    const k = eat(take v)\n    println(\"{n(v[..])} {k}\")\n}\n", Illegal),
        ("str_slice_write", "fn len(s: str) -> usize { s.len() }\nfn main() {\n    var t = \"hello\".to_string()\n    const s = t[1..3]\n    t.push_str(\"!\")\n    println(\"{len(s)}\")\n}\n", Illegal),
    ] {
        pin(name, source, expected);
    }
}

/// Programs `check` accepts and the MIR rejects, because the base of a
/// slice is borrowed from before its bounds are computed until the view's
/// last use ([expr.order]): a bound that writes or moves the base, a
/// later argument that lends the base `mut`, and a write of a field's
/// list while a named slice of it is still used. The last frees what the
/// slice views; the built program fails (#217).
#[test]
fn slice_bases_stay_borrowed() {
    for (name, source, expected) in [
        ("bound_move", "fn n(xs: [i64]) -> usize { xs.len() }\nfn grow(mut v: List[i64]) -> usize { v.push(9); 0 }\nfn eat(take v: List[i64]) -> usize { 0 }\nfn mk() -> List[i64] {\n    var v = List[i64].new()\n    v.push(1)\n    v.push(2)\n    v\n}\nfn main() {\n    const v = mk()\n    println(\"{n(v[eat(take v)..])}\")\n}\n", IllegalHole),
        ("bound_write", "fn n(xs: [i64]) -> usize { xs.len() }\nfn grow(mut v: List[i64]) -> usize { v.push(9); 0 }\nfn eat(take v: List[i64]) -> usize { 0 }\nfn mk() -> List[i64] {\n    var v = List[i64].new()\n    v.push(1)\n    v.push(2)\n    v\n}\nfn main() {\n    var v = mk()\n    println(\"{n(v[grow(mut v)..])}\")\n}\n", IllegalHole),
        ("field_write", "struct Bag { items: List[i64], n: i64 }\nfn n(xs: [i64]) -> usize { xs.len() }\nfn grow(mut v: List[i64]) -> usize { v.push(9); 0 }\nfn eat(take v: List[i64]) -> usize { 0 }\nfn mk() -> List[i64] {\n    var v = List[i64].new()\n    v.push(1)\n    v.push(2)\n    v\n}\nfn main() {\n    var b = Bag { items: mk(), n: 0 }\n    const s = b.items[..]\n    b.items.push(3)\n    println(\"{n(s)}\")\n}\n", IllegalHole),
        ("later_mut", "fn n(xs: [i64]) -> usize { xs.len() }\nfn grow(mut v: List[i64]) -> usize { v.push(9); 0 }\nfn eat(take v: List[i64]) -> usize { 0 }\nfn mk() -> List[i64] {\n    var v = List[i64].new()\n    v.push(1)\n    v.push(2)\n    v\n}\nfn two(xs: [i64], k: usize) -> usize { k }\nfn main() {\n    var v = mk()\n    println(\"{two(v[..], grow(mut v))}\")\n}\n", IllegalHole),
    ] {
        pin(name, source, expected);
    }
}

/// Forms the pilot does not build yet are refused, never approximated:
/// first those `check` rejects, then those it accepts. Among the first:
/// a view of an element reached through a slice local borrows from that
/// local as well as from what it views, so it may not outlive the local
/// (E0614). The pilot keeps only what the slice views, and once accepted
/// these; it now refuses to name such a view.
/// A slice named in a `mut` parameter is a shared reborrow held while
/// the name is used: a write to the parameter meanwhile is rejected, as
/// `check` rejects it.
#[test]
fn mut_param_slice_is_held() {
    let source = "fn n(xs: [i64]) -> usize { xs.len() }\nfn grow(mut v: List[i64]) -> usize { v.push(9); 0 }\nfn eat(take v: List[i64]) -> usize { 0 }\nfn mk() -> List[i64] {\n    var v = List[i64].new()\n    v.push(1)\n    v.push(2)\n    v\n}\nfn f(mut v: List[i64]) -> usize {\n    const s = v[..]\n    v.push(1)\n    n(s)\n}\nfn main() {\n    var v = mk()\n    println(\"{f(mut v)}\")\n}\n";
    pin("mut_param_write", source, Illegal);
}

#[test]
fn slice_boundaries() {
    for (name, source, expected) in [
        ("elem_view_slice_asstr", "fn main() {\n    var v = List[String].new()\n    v.push(\"a\".to_string())\n    const z = {\n        const s = v[..]\n        s[0].as_str()\n    }\n    println(\"{z}\")\n}\n", IllegalUnbuilt),
        ("elem_view_slice_copy", "fn main() {\n    var v = List[String].new()\n    v.push(\"a\".to_string())\n    const z = {\n        const s = v[..]\n        const t = s[0][..]\n        t\n    }\n    println(\"{z}\")\n}\n", IllegalUnbuilt),
        ("elem_view_slice_list", "fn main() {\n    var v = List[List[i64]].new()\n    v.push(List[i64].new())\n    const z = {\n        const s = v[..]\n        s[0][..]\n    }\n    println(\"{z.len()}\")\n}\n", IllegalUnbuilt),
        ("elem_view_slice_text", "fn main() {\n    var v = List[String].new()\n    v.push(\"a\".to_string())\n    const z = {\n        const s = v[..]\n        s[0][..]\n    }\n    println(\"{z}\")\n}\n", IllegalUnbuilt),
        ("escape", "fn n(xs: [i64]) -> usize { xs.len() }\nfn grow(mut v: List[i64]) -> usize { v.push(9); 0 }\nfn eat(take v: List[i64]) -> usize { 0 }\nfn mk() -> List[i64] {\n    var v = List[i64].new()\n    v.push(1)\n    v.push(2)\n    v\n}\nfn main() {\n    const s = {\n        const v = mk()\n        v[..]\n    }\n    println(\"{n(s)}\")\n}\n", IllegalUnbuilt),
        ("var_slice_write", "fn n(xs: [i64]) -> usize { xs.len() }\nfn grow(mut v: List[i64]) -> usize { v.push(9); 0 }\nfn eat(take v: List[i64]) -> usize { 0 }\nfn mk() -> List[i64] {\n    var v = List[i64].new()\n    v.push(1)\n    v.push(2)\n    v\n}\nfn main() {\n    var v = mk()\n    var s = v[..]\n    v.push(3)\n    println(\"{n(s)}\")\n}\n", IllegalUnbuilt),
    ] {
        pin(name, source, expected);
    }
    for (name, source, expected) in [
        ("elem_view_same_scope", "fn main() {\n    var v = List[String].new()\n    v.push(\"a\".to_string())\n    const s = v[..]\n    const z = s[0].as_str()\n    println(\"{z}\")\n}\n", LegalPending),
        ("var_slice", "fn n(xs: [i64]) -> usize { xs.len() }\nfn grow(mut v: List[i64]) -> usize { v.push(9); 0 }\nfn eat(take v: List[i64]) -> usize { 0 }\nfn mk() -> List[i64] {\n    var v = List[i64].new()\n    v.push(1)\n    v.push(2)\n    v\n}\nfn main() {\n    var v = mk()\n    const w = mk()\n    var s = v[..]\n    s = w[..]\n    const k = n(s)\n    println(\"{k}\")\n}\n", LegalPending),
        ("write_through", "fn n(xs: [i64]) -> usize { xs.len() }\nfn grow(mut v: List[i64]) -> usize { v.push(9); 0 }\nfn eat(take v: List[i64]) -> usize { 0 }\nfn mk() -> List[i64] {\n    var v = List[i64].new()\n    v.push(1)\n    v.push(2)\n    v\n}\nfn zero(mut xs: [i64]) { xs[0] = 0 }\nfn main() {\n    var v = mk()\n    zero(mut v[..])\n    println(\"{v.len()}\")\n}\n", LegalPending),
    ] {
        pin(name, source, expected);
    }
}

/// Preserve the backing storage and evaluate bounds exactly once, even
/// for a re-slice or a slice of static text. Computed owners cannot escape.
#[test]
fn computed_slice_bases() {
    let prelude = r#"fn count(xs: [String]) -> usize { xs.len() }
fn length(x: str) -> usize { x.len() }
fn both(x: str, n: usize) -> usize { x.len() + n }
fn make(take s: String) -> List[String] {
    var xs = List[String].new()
    xs.push(take s)
    xs
}
fn identity(take s: String) -> String { s }
fn edit(mut s: String) -> usize { s.clear(); 0 }
fn eat(take s: String) -> usize { 0 }
fn clear(mut xs: List[String]) -> usize { xs.clear(); 0 }
fn text_of(x: str) -> str { x }
"#;
    for (name, body, expected) in [
        ("base_asstr", "length(s.as_str()[..s.len()])", Legal),
        ("base_asstr_write", "length(s.as_str()[..edit(mut s)])", Illegal),
        ("base_asstr_move", "length(s.as_str()[..eat(take s)])", Illegal),
        ("base_asstr_later", "both(s.as_str()[..], edit(mut s))", Illegal),
        ("base_sibling", "both(s.as_str()[..], edit(mut t))", Legal),
        ("base_index", "length(xs[0].as_str()[..clear(mut xs)])", Illegal),
        ("base_release", "const k = length(s.as_str()[..]); s.clear(); k", Legal),
        ("base_lit", "length(\"text\"[..edit(mut s)])", Legal),
        ("base_lit_effect", "const k = length(\"text\"[..eat(take s)]); k + s.len()", Illegal),
        ("base_fresh", "count(make(take s)[..])", Legal),
        ("base_fresh_move", "const k = count(make(take s)[..]); s.len() + k", Illegal),
        ("base_fresh_bound", "count(make(take s)[..s.len()])", Illegal),
        ("base_fresh_string", "length(identity(take s).as_str()[..])", Legal),
        ("base_nested", "count(xs[..xs.len()][..1])", Legal),
        ("base_nested_bad", "count(xs[..1][..clear(mut xs)])", IllegalHole),
        ("base_named", "const z = make(take s)[..]; count(z)", IllegalUnbuilt),
        ("base_nested_effect", "const k = count(xs[..eat(take s)][..eat(take s)]); k", Illegal),
        ("base_escape", "const v = text_of(identity(take s).as_str()[..]); length(v)", IllegalUnbuilt),
    ] {
        let source = format!(
            r#"{prelude}fn test(mut xs: List[String]) -> usize {{
    var s = "hello".to_string()
    var t = "other".to_string()
    {body}
}}
fn main() {{}}
"#
        );
        pin(name, &source, expected);
    }
}

/// A slice can expose storage even when its own type owns none.
#[test]
fn returned_reference_cannot_outlive_slice_owner() {
    let source = r#"fn make(take s: String) -> List[String] {
    var xs = List[String].new()
    xs.push(take s)
    xs
}
fn choose(xs: [String], other: String) -> ref String { other }
fn main() {
    const t = "fallback".to_string()
    const r = choose(make("x".to_string())[..], t)
    const _ = r.len()
}
"#;
    pin("base_ref", source, IllegalUnbuilt);
}

/// A slice of r.a must not narrow r's borrow of p while evaluating
/// bounds or later arguments, even when the slice is sliced again.
#[test]
fn projected_slice_keeps_parent_alias() {
    let prelude = r#"struct P { a: String, b: String }
fn n(x: str) -> usize { x.len() }
fn both(x: str, k: usize) -> usize { x.len() + k }
fn edit(mut x: String) -> usize { x.clear(); 0 }
fn eat(take x: String) -> usize { 0 }
fn main() {
    var p = P { a: "a".to_string(), b: "b".to_string() }
    var t = "t".to_string()
    ref r = p
"#;
    for (name, expr, expected) in [
        ("alias_bound", "n(r.a.as_str()[..edit(mut p.b)])", Illegal),
        ("alias_plain", "n(r.a[..edit(mut p.b)])", Illegal),
        ("alias_outer", "n(r.a[..][..edit(mut p.b)])", Illegal),
        ("alias_move", "n(r.a.as_str()[..eat(take p.b)])", Illegal),
        ("alias_later", "both(r.a.as_str()[..], edit(mut p.b))", Illegal),
        ("alias_disjoint", "both(r.a.as_str()[..edit(mut t)], edit(mut t))", Legal),
        ("alias_after", "n(r.a.as_str()[..]); p.b.clear()", Legal),
        ("alias_read", "n(r.a.as_str()[..r.b.len()])", Legal),
    ] {
        let source = format!("{prelude}    const _ = {expr}\n}}\n");
        pin(name, &source, expected);
    }
}

/// A receiver that is a local with field projections only is lent at the
/// call, after the arguments, which may then write it (`t.tick()`); the
/// slice's loan of another parent is unaffected. Activation ends only the
/// receiver's lend, not that loan.
#[test]
fn slice_receiver_order() {
    let prelude = r#"struct Pad { a: String, b: String }
impl Pad {
    fn add(mut self, s: str, k: usize) { self.b.push_str(s) }
    fn tick(mut self) -> usize { self.b.clear(); 0 }
}
fn edit(mut s: String) -> usize { s.clear(); 0 }
fn main() {
    var p = Pad { a: "a".to_string(), b: "b".to_string() }
    var t = Pad { a: "t".to_string(), b: "z".to_string() }
    ref r = p
"#;
    for (name, expr, expected) in [
        ("recv_projected", "t.add(r.a.as_str()[..], 0)", Legal),
        ("recv_bounds", "t.add(r.a.as_str()[..t.b.len()], 0)", Legal),
        ("recv_reslice", "t.add(r.a[..][..r.b.len()], 0)", Legal),
        ("recv_activation", "p.add(r.a.as_str()[..], 0)", Illegal),
        ("recv_bound_mut", "t.add(r.a.as_str()[..t.tick()], 0)", Legal),
        ("recv_later_mut", "t.add(r.a.as_str()[..], edit(mut p.b))", Illegal),
        ("recv_receiver_mut", "t.add(r.a.as_str()[..], t.tick())", Legal),
        ("recv_released", "t.add(r.a.as_str()[..t.b.len()], 0); p.b.clear(); t.b.clear()", Legal),
    ] {
        let source = format!("{prelude}    {expr}\n}}\n");
        pin(name, &source, expected);
    }
}

/// A later slice bound runs before earlier operands are consumed, even
/// when the earlier operand is an ordinary lend or formatted text.
#[test]
fn projected_operand_before_slice() {
    let prelude = r#"struct P { a: String, b: String, xs: List[String] }
fn both(x: str, y: str) -> usize { x.len() + y.len() }
fn strings(x: String, y: str) -> usize { x.len() + y.len() }
fn edit(mut x: String) -> usize { x.clear(); 0 }
fn eat(take x: String) -> usize { 0 }
impl P { fn add(mut self, x: str, y: str) -> usize { both(x, y) } }
fn main() {
    var p = P { a: "a".to_string(), b: "b".to_string(), xs: List[String].new() }
    var t = "t".to_string()
    var q = P { a: "q".to_string(), b: "z".to_string(), xs: List[String].new() }
    ref r = p
"#;
    for (name, expr, expected) in [
        ("prior_plain", "both(r.a.as_str(), t.as_str()[..edit(mut p.b)])", Illegal),
        ("prior_str", "strings(r.a, t.as_str()[..edit(mut p.b)])", LegalPending),
        ("prior_idx", "strings(r.xs[0], t.as_str()[..edit(mut p.b)])", LegalPending),
        ("prior_recv", "q.add(r.a.as_str(), t.as_str()[..edit(mut p.b)])", Illegal),
        ("prior_fmt", "\"{r.a.as_str()}{t.as_str()[..edit(mut p.b)].len()}\"", LegalPending),
        ("prior_move", "both(r.a.as_str(), t.as_str()[..eat(take p.b)])", Illegal),
        ("prior_disjoint", "both(r.a.as_str(), t.as_str()[..edit(mut q.b)])", Legal),
        ("prior_released", "both(r.a.as_str(), t.as_str()[..]); p.b.clear()", Legal),
        ("prior_recv_ok", "q.add(r.a.as_str(), t.as_str()[..p.b.len()])", Legal),
        ("prior_fmt_ok", "\"{r.a.as_str()}{t.as_str()[..edit(mut q.b)].len()}\"", Legal),
    ] {
        let source = format!("{prelude}    const _ = {expr}\n}}\n");
        pin(name, &source, expected);
    }
}
