//! Slices in the ownership MIR pilot (`andlang oc`, compiler/src/oc_slice.and),
//! in shadow: production admission is unchanged. A slice is a view of the
//! whole list, array or text it is of.

mod fixtures;

#[path = "ownership_batches/pin.rs"]
pub mod pin;
use pin::{pin, Pin::*};

fn method_decision(name: &str, source: &str, conflict: Option<&str>) {
    let out = pin::run("oc-check", name, source);
    let text = String::from_utf8_lossy(&out.stdout);
    let last = text.lines().last().unwrap_or_default();
    if let Some(site) = conflict {
        assert_eq!(out.status.code(), Some(1), "{name}: {text}");
        assert!(last.starts_with("GATE3\treject\tPC ") && last.ends_with(site), "{name}: {text}");
    } else {
        assert_eq!(out.status.code(), Some(0), "{name}: {text}");
        assert!(last.starts_with("GATE3\taccept\t"), "{name}: {text}");
    }
}

#[test]
fn view_methods_borrow_the_array_until_the_last_method() {
    let methods = include_str!("../../tests/run/array/view_methods.and");
    let arrays = include_str!("../../tests/run/array/arrays.and");
    method_decision("view_methods", methods, None);
    method_decision("array_methods", arrays, None);
    let before = methods.replace("    mid.reverse()", "    a.reverse()\n    mid.reverse()");
    method_decision("before_reverse", &before, Some(":22:5\tE0601"));
    let between = arrays.replace("    tail.swap", "    b.reverse()\n    tail.swap");
    method_decision("before_swap", &between, Some(":52:5\tE0601"));
    let after = arrays.replace("mid.fill(0)", "mid.fill(0)\n    f.reverse()");
    assert_ne!(after, arrays);
    method_decision("after_fill", &after, None);
    let argument = methods.replace("mid.reverse()", "mid.swap({ a.reverse(); 0 }, 1)");
    method_decision("during_swap", &argument, Some(":22:16\tE0601"));
}

#[test]
fn view_methods_keep_the_search_key_live() {
    let source = r#"fn main() {
    var a = ["x", "y"]
    var s = String.from("a")
    const key = s.as_str()
    a.reverse()
    println("{a[..].contains(key)}")
    s.clear()
}
"#;
    method_decision("search_after", source, None);
    let conflict = source.replace("    println", "    s.clear()\n    println");
    method_decision("search_range", &conflict, Some(":6:5\tE0601"));
    method_decision("search_whole", &conflict.replace("a[..]", "a"), Some(":6:5\tE0601"));
}

#[test]
fn view_methods_respect_the_grant_stack() {
    let prefix = "var a = [1,2,3]; mut ref m = a[..]; var b = [4,5,6]; mut ref n = b[..]";
    let nested = format!("fn main() {{ {prefix}; n.reverse(); b.reverse(); m.reverse() }}\n");
    method_decision("nested_methods", &nested, None);
    let crossing = format!("fn main() {{ {prefix}; m.reverse(); a.reverse(); n.reverse() }}\n");
    let branch = "fn main() { var a = [4,5]; mut ref m = a[..]; if true { m.reverse(); a.reverse() } }\n";
    let live = branch.replace("a.reverse()", "a.reverse(); m.swap(0,1)");
    let twice =
        "fn main() { const f: fn() = () => { var a = [1,2]; mut ref m = a[..]; m.reverse() }; f(); f() }\n";
    let cleanup =
        "fn main() { var a = [1,2]; defer { mut ref m = a[..]; m.reverse() }; if a[0] == 2 { return } }\n";
    for (name, source, reason) in [
        ("crossing_methods", crossing.as_str(), "crossing mutable slice"),
        ("branch_methods", branch, "outside its binding block"),
        ("branch_live", live.as_str(), "outside its binding block"),
        ("closure_methods", twice, "bound in a closure or defer"),
        ("cleanup_methods", cleanup, "bound in a closure or defer"),
    ] {
        let out = pin::run("oc", name, source);
        let err = String::from_utf8_lossy(&out.stderr);
        assert_eq!(out.status.code(), Some(3), "{name}: {err}");
        assert!(out.stdout.is_empty() && err.contains(reason), "{name}: {err}");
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

/// The candidate must report an ownership decision, not just a refusal
/// or a failure of the source checker.
fn slice_decision(name: &str, source: &str, conflict: Option<&str>) {
    let out = pin::run("oc-check", name, source);
    let text = String::from_utf8_lossy(&out.stdout);
    let last = text.lines().last().unwrap_or_default();
    let err = String::from_utf8_lossy(&out.stderr);
    if let Some(site) = conflict {
        assert_eq!(out.status.code(), Some(1), "{name}: {text}{err}");
        assert!(last.starts_with("GATE3\treject\tPC ") && last.ends_with(site), "{name}: {text}");
    } else {
        assert_eq!(out.status.code(), Some(0), "{name}: {text}{err}");
        assert!(last.starts_with("GATE3\taccept\t"), "{name}: {text}");
    }
}

#[test]
fn named_subslice_cannot_escape_a_local_reference() {
    let block = r#"fn main() {
    const s = [1, 2, 3, 4]
    const tail = {
        const r: ref [i32; 4] = s
        r[..][1..]
    }
    println("{tail.len()}")
}
"#;
    let returned = r#"fn test(s: [i32; 4]) -> [i32] {
    const r: ref [i32; 4] = s
    const tail = r[..][1..]
    tail
}
fn main() {
    const s = [1, 2, 3, 4]
    println("{test(s).len()}")
}
"#;
    let direct = returned.replace("    const r: ref [i32; 4] = s\n", "").replace("r[..]", "s[..]");
    slice_decision("subslice_parameter", &direct, None);
    let copy = block.replace("r[..][1..]", "const tmp = r[..][1..]\n        tmp");
    let ret_copy = returned.replace("    tail\n", "    const tmp = tail\n    tmp\n");
    let via = |source: &str| {
        source.replace("r[..][1..]", "v[..][1..]").replace(" = s\n", " = s\n    const v = r[..]\n")
    };
    for (name, source) in [
        ("subslice_block", block),
        ("subslice_copy", copy.as_str()),
        ("subslice_return", returned),
        ("subslice_return_copy", ret_copy.as_str()),
        ("subslice_block_via", via(block).as_str()),
        ("subslice_return_via", via(returned).as_str()),
    ] {
        let out = pin::run("oc", name, source);
        assert!(matches!(pin::verdict(name, &out), "refused" | "false"), "{name}");
    }
}

#[test]
fn slice_index_preserves_the_parent_loan() {
    let typed = include_str!("../../tests/run/ref/disjoint_field_during_indexed_slice_from_reference.and");
    let owner = typed.replace("const source: ref Data =", "ref source =");
    slice_decision("index_alias_owner", &owner, Some(":9:31\tE0601"));
    let bound = typed.replace("[..][reset(mut data.right)]", "[reset(mut data.right)..][0]");
    let param = r#"struct Data { left: [i64; 2], right: [i64; 2] }
fn reset(mut values: [i64; 2]) -> usize { values = [30, 31]; 0 }
fn test(mut data: Data) {
    ref source = data
    println("{source.left[..][reset(mut data.right)]}")
}
fn main() {
    var data = Data { left: [10, 11], right: [20, 21] }
    test(mut data)
}
"#;
    let nested = param.replace("left[..]", "left[..][..]");
    let partial = param.replace("left[..]", "left[..1][..]");
    let outer = bound.replace("][0]", "][..][0]");
    let upper = outer.replace("[reset(mut data.right)..]", "[..reset(mut data.right)]");
    let subview = bound.replace("left[", "left[..][");
    slice_decision("index_ref_subview", &subview, None);
    // Require both halves of every slice pair from the base projection guard.
    for depth in 1..=4 {
        let suffix = "[..]".repeat(depth - 1);
        let indexed = param.replace("left[..]", &format!("left[..]{suffix}"));
        let first = bound.replace("][0]", &format!("]{suffix}[0]"));
        for (kind, src, line, column) in [("alias", indexed, 5, 31 + suffix.len()), ("typed", first, 9, 27)] {
            let name = format!("slice_{kind}_{depth}");
            slice_decision(&name, &src, Some(&format!(":{line}:{column}	E0601")));
            let legal = src
                .replace("ref source =", "var spare = [7, 8]; ref source =")
                .replace("const source:", "var spare = [7, 8]; const source:")
                .replace("reset(mut data.right)", "reset(mut spare)");
            slice_decision(&format!("{name}_spare"), &legal, None);
        }
    }
    for (name, source, site) in [
        ("index_ref_upper", upper.as_str(), ":9:29\tE0601"),
        ("index_alias_param", param, ":5:31\tE0601"),
        ("index_ref_bound", bound.as_str(), ":9:27\tE0601"),
        ("index_alias_nested", nested.as_str(), ":5:35\tE0601"),
        ("index_alias_partial", partial.as_str(), ":5:36\tE0601"),
        ("index_ref_inner_bound", outer.as_str(), ":9:27\tE0601"),
    ] {
        slice_decision(name, source, Some(site));
    }
}

#[test]
fn temporary_slice_consumers() {
    let indexed = include_str!("../../tests/run/ref/disjoint_field_during_indexed_slice_from_reference.and");
    let sub = include_str!("../../tests/run/ref/disjoint_field_during_subview_bounds_from_reference.and");
    let both = include_str!("../../tests/run/ref/disjoint_field_during_slice_consumers.and");
    for (name, source, sibling, backing, site) in [
        ("indexed", indexed, "data.right", "data.left", ":9:31\tE0601"),
        ("sub", sub, "data.right", "data.left", ":9:33\tE0601"),
        ("both", both, "data.other", "data.values", ":11:34\tE0601"),
    ] {
        slice_decision(name, source, None);
        let bad = source.replacen(sibling, backing, 1);
        slice_decision(&format!("{name}_conflict"), &bad, Some(site));
    }
    let later = sub.replace("    println", "    data.left = [44, 55]\n    println");
    slice_decision("sub_live", &later, Some(":10:17\tE0603"));
}

/// Both bounds run under the loan, before the index. A scalar copy
/// ends that loan before the next write, even if the copy is still live.
#[test]
fn scalar_index_of_temporary_slice() {
    let source = r#"fn eat(take values: List[i64]) -> usize { 0 }
fn grow(mut values: List[i64]) -> usize { values.push(3); 0 }
fn main() {
    var values = List[i64].new()
    values.push(10)
    const n = EXPR
    values.push(12)
    println("{n}")
}
"#;
    for (name, expr, conflict) in [
        ("after", "values[0..values.len()][0]", None),
        ("shared", "values[..][values.len() - 1]", None),
        ("lower", "values[grow(mut values)..][0]", Some(":6:22\tE0601")),
        ("upper", "values[..grow(mut values)][0]", Some(":6:24\tE0601")),
        ("index_grow", "values[..][grow(mut values)]", Some(":6:26\tE0601")),
        ("index_move", "values[..][eat(take values)]", Some(":6:26\tE0603")),
    ] {
        slice_decision(name, &source.replace("EXPR", expr), conflict);
    }
}

#[test]
fn slice_bound_evaluation_order() {
    let source = r#"fn size(xs: [i64]) -> usize { xs.len() }
fn eat(take ys: List[i64]) -> usize { 0 }
fn main() {
    var xs = List[i64].new()
    xs.push(10)
    var ys = List[i64].new()
    ys.push(20)
    const n = EXPR
}
"#;
    for (name, expr, conflict) in [
        ("lower_before_upper", "xs[size(ys[..]) - 1..eat(take ys) + 1][0]", None),
        ("upper_before_index", "xs[..size(ys[..])][eat(take ys)]", None),
        ("lower_before_index", "xs[size(ys[..]) - 1..][eat(take ys)]", None),
        ("lower_move_before_upper_read", "xs[eat(take ys)..size(ys[..])][0]", Some(":8:32\tE0505")),
        ("upper_move_before_index_read", "xs[..eat(take ys)][size(ys[..]) - 1]", Some(":8:34\tE0505")),
        ("lower_move_before_index_read", "xs[eat(take ys)..][size(ys[..]) - 1]", Some(":8:34\tE0505")),
    ] {
        slice_decision(name, &source.replace("EXPR", expr), conflict);
    }
}

#[test]
fn first_array_bounds_need_the_parent_even_when_the_slice_is_named() {
    let src = r#"struct Data { left: [i64; 2], right: [i64; 2] }
fn reset(mut xs: [i64; 2]) -> usize { xs = [5, 6]; 0 }
fn main() {
 var d = Data { left: [1, 2], right: [3, 4] }
 const r: ref Data = d
 const v = r.left[reset(mut d.right)..]
 println("{v[0]}")
}
"#;
    let direct = src.replace("..]", "..][0]").replace("v[0]", "v");
    let alias = src.replace("const r: ref Data", "ref r");
    let upper = src.replace("reset(mut d.right)..", "..reset(mut d.right)");
    let sub = src.replace("left[", "left[..][");
    let spare = src.replace("const v", "var spare = [5, 6]; const v").replace("mut d.right", "mut spare");
    slice_decision("named_subview", &sub, None);
    slice_decision("named_spare", &spare, None);
    for (name, expr) in
        [("direct_bound", direct.as_str()), ("named_bound", src), ("alias_bound", alias.as_str())]
    {
        slice_decision(name, expr, Some(":6:19\tE0601"));
    }
    slice_decision("named_upper", &upper, Some(":6:21\tE0601"));
}

const CHAINED_TEXT: &str = include_str!("../../tests/run/ref/disjoint_field_during_chained_view_cleanup.and");

#[test]
fn chained_text_slice_keeps_its_origin_through_cleanup() {
    let single = CHAINED_TEXT.replace("[1..][1..]", "[2..]");
    let write = "    data.text = String.from(\"change\")\n";
    let after = CHAINED_TEXT.replace("\n}", &format!("\n{write}}}"));
    assert!(after.contains(write));
    for (name, source) in
        [("chain", CHAINED_TEXT), ("chain_single", single.as_str()), ("chain_after", after.as_str())]
    {
        let out = pin::run("oc-check", name, source);
        let text = String::from_utf8_lossy(&out.stdout);
        assert_eq!(out.status.code(), Some(0), "{name}: {text}");
        assert!(text.lines().last().unwrap_or_default().starts_with("GATE3\taccept\t"), "{name}: {text}");
    }

    let cleanup = CHAINED_TEXT.replace("defer { data.other =", "defer { data.text =");
    let before = CHAINED_TEXT.replace("    println", &format!("{write}    println"));
    for (name, source, site) in [("chain_defer", cleanup, ":9:29"), ("chain_live", before, ":12:17")] {
        let out = pin::run("oc-check", name, &source);
        let text = String::from_utf8_lossy(&out.stdout);
        assert_eq!(out.status.code(), Some(1), "{name}: {text}");
        let last = text.lines().last().unwrap_or_default();
        assert!(
            last.starts_with("GATE3\treject\tPC ") && last.ends_with(&format!("{site}\tE0603")),
            "{name}: {text}"
        );
    }
}

#[test]
fn chained_text_bounds_cannot_hide_a_write() {
    let write = r#"{ data.text = String.from("change"); 1 }"#;
    for (name, bounds) in [
        ("chain_inner", format!("[{write}..][1..]")),
        ("chain_inner_upper", format!("[..{write}][..]")),
        ("chain_lower", format!("[1..][{write}..]")),
        ("chain_upper", format!("[1..][..{write}]")),
    ] {
        let source = CHAINED_TEXT.replace("[1..][1..]", &bounds);
        let out = pin::run("oc", name, &source);
        assert!(matches!(pin::verdict(name, &out), "refused" | "false"), "{name}");
    }
}

#[test]
fn chained_text_cannot_outlive_an_intermediate_reference() {
    let program = r#"fn main() {
    const s = String.from("abcde")
    const tail = {
        const r: ref String = s
        r.as_str()[1..][1..]
    }
    println("{tail}")
}
"#;
    let copied = program.replace("r.as_str()[1..][1..]", "const tmp = r.as_str()[1..][1..]\n        tmp");
    for (name, source) in [("chain_escape", program), ("chain_copy_escape", copied.as_str())] {
        let out = pin::run("oc", name, source);
        assert!(matches!(pin::verdict(name, &out), "refused" | "false"), "{name}");
    }
}

/// The view borrows only `data.text`, so a write to `data.other` after the
/// alias's last use is legal ([own.excl]), and one to `data.text` is not.
#[test]
fn chained_text_through_a_binding_alias_borrows_one_field() {
    let alias = CHAINED_TEXT.replace("const source: ref Data =", "ref source =");
    assert_ne!(alias, CHAINED_TEXT);
    let out = pin::run("oc", "chain_binding_alias", &alias);
    assert_eq!(pin::verdict("chain_binding_alias", &out), "true");

    let cleanup = alias.replace("defer { data.other =", "defer { data.text =");
    let live = alias.replace("    println", "    data.text = String.from(\"change\")\n    println");
    for (name, source, site) in [("chain_alias_defer", cleanup, ":9:29"), ("chain_alias_live", live, ":12:17")] {
        let out = pin::run("oc-check", name, &source);
        let text = String::from_utf8_lossy(&out.stdout);
        assert_eq!(out.status.code(), Some(1), "{name}: {text}");
        let last = text.lines().last().unwrap_or_default();
        assert!(
            last.starts_with("GATE3\treject\tPC ") && last.ends_with(&format!("{site}\tE0603")),
            "{name}: {text}"
        );
    }
}

#[test]
fn chained_text_return_distinguishes_a_parameter_from_a_local_reference() {
    let direct = r#"fn tail(s: String) -> str {
    const part = s.as_str()[1..][1..]
    part
}
fn main() {
    const s = String.from("abcde")
    println("{tail(s)}")
}
"#;
    let out = pin::run("oc", "chain_param", direct);
    assert_eq!(pin::verdict("chain_param", &out), "true");
    let local = direct.replace("const part = s.", "const r: ref String = s\n    const part = r.");
    let copied = local.replace("    part\n", "    const tmp = part\n    tmp\n");
    for (name, source) in [("chain_return", local), ("chain_return_copy", copied)] {
        let out = pin::run("oc", name, &source);
        assert!(matches!(pin::verdict(name, &out), "refused" | "false"), "{name}");
    }
}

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

const NODE: &str = r#"struct Node { name: String, kids: List[i64], kind: Kind }
enum Kind { Word(String), Empty }
fn part(n: Node) -> str { n.name.as_str() }
fn node() -> Node {
    Node { name: "abc".to_string(), kids: List[i64].new(), kind: Kind.Word("w".to_string()) }
}
"#;

/// A view read in a block through its `const r: ref Node`, and used after
/// the block.
fn view_out(tail: &str, used: &str) -> String {
    format!(
        "{NODE}fn main() {{\n    const s = node()\n    const v = {{\n        const r: ref Node = s\n        {tail}\n    }}\n    println(\"{{{used}}}\")\n}}\n"
    )
}

/// The same local in a function that returns `ret`.
fn view_returned(ret: &str, body: &str) -> String {
    format!(
        "{NODE}fn get(n: Node) -> {ret} {{\n    const r: ref Node = n\n    {body}\n}}\nfn main() {{\n    const s = node()\n    println(\"{{get(s).len()}}\")\n}}\n"
    )
}

/// A view read through a `ref` local borrows from the local as well as
/// from what it refers to, so it may not outlive the local
/// ([own.ref.where], [own.ref.return]).
#[test]
fn views_do_not_outlive_the_reference_they_are_read_through() {
    for (name, source) in [
        ("scope_field_text", view_out("r.name.as_str()", "v")),
        ("scope_field_slice", view_out("r.kids[..]", "v.len()")),
        ("scope_nested_slice", view_out("r.kids[..][..]", "v.len()")),
        ("scope_alias_of_field", view_out("ref q = r.name\n        q.as_str()", "v")),
        ("scope_match", view_out("match r.kind { .Word(w) => w.as_str(), .Empty => \"\" }", "v")),
        ("scope_is", view_out("if r.kind is .Word(w) { w.as_str() } else { \"\" }", "v")),
        ("scope_call", view_out("part(r)", "v")),
        ("scope_tuple", view_out("(r.name.as_str(), 1)", "v.0")),
        ("scope_named_tuple", view_out("const t = r.name.as_str()\n        (t, 1)", "v.0")),
        ("scope_break", view_out("loop { break r.name.as_str() }", "v")),
        ("scope_return", view_returned("str", "r.name.as_str()")),
        ("scope_return_slice", view_returned("[i64]", "r.kids[..]")),
        (
            "scope_return_early",
            view_returned("str", "if r.kids.is_empty() { return r.name.as_str() }\n    n.name.as_str()"),
        ),
        (
            "scope_method",
            format!("{NODE}impl Node {{\n    fn text(self) -> str {{\n        const r: ref Node = self\n        r.name.as_str()\n    }}\n}}\nfn main() {{\n    const s = node()\n    println(\"{{s.text()}}\")\n}}\n"),
        ),
        (
            "scope_generic",
            "fn cut[T](xs: [T; 3]) -> usize {\n    const v = {\n        const r: ref [T; 3] = xs\n        r[1..]\n    }\n    v.len()\n}\nfn main() {\n    println(\"{cut([1, 2, 3])}\")\n}\n".to_string(),
        ),
    ] {
        let out = pin::run("check", name, &source);
        let err = String::from_utf8_lossy(&out.stderr);
        assert!(err.contains("error[E0613]") || err.contains("error[E0614]"), "{name}: {err}");
        pin(name, &source, IllegalUnbuilt);
    }
}

/// What leaves the block borrows from the owner, or from nothing.
#[test]
fn values_that_do_not_borrow_from_an_inner_reference_leave_its_scope() {
    let outer = "    const s = node()\n    const r: ref Node = s\n";
    for (name, source) in [
        ("scope_owner_after_use", view_out("println(\"{r.name}\")\n        s.name.as_str()", "v")),
        ("scope_only_tested", view_out("if r.kids.is_empty() { \"a\" } else { \"b\" }", "v")),
        ("scope_copy", view_out("r.kids.len()", "v")),
        ("scope_clone", view_out("r.name.clone()", "v")),
        ("scope_place_name", view_out("r.name.as_str()", "v").replace("const r: ref Node", "ref r")),
        (
            "scope_same_block",
            format!("{NODE}fn main() {{\n{outer}    const v = r.name.as_str()\n    println(\"{{v}}\")\n}}\n"),
        ),
        (
            "scope_outer_reference",
            format!("{NODE}fn main() {{\n{outer}    const v = {{\n        ref q = r.name\n        q.as_str()\n    }}\n    println(\"{{v}}\")\n}}\n"),
        ),
        (
            "scope_return_owner",
            view_returned("str", "println(\"{r.name}\")\n    n.name.as_str()"),
        ),
        (
            "scope_generic_owner",
            "fn cut[T](xs: [T; 3]) -> usize {\n    const v = {\n        const r: ref [T; 3] = xs\n        println(\"{r.len()}\")\n        xs[1..]\n    }\n    v.len()\n}\nfn main() {\n    println(\"{cut([1, 2, 3])}\")\n}\n".to_string(),
        ),
    ] {
        pin(name, &source, Legal);
    }
}
