//! The two premises formal/theories/GraphHandoff.v leaves to the MIR
//! builder. Callee: a scoped result's views come from its declared origins.
//! Caller: a scoped result's view parts are read through the binding's
//! grant, so a part that goes elsewhere keeps its owner borrowed. Each
//! program is illegal with one text at `HERE` and legal with the other.
use super::decide;

/// Whether `oc-check` accepts the legal program yet. A pending pair tells
/// nothing apart today; its illegal half counts once the form is built.
#[derive(Clone, Copy, PartialEq)]
pub(super) enum Built {
    Decided,
    Pending,
}
use Built::*;

/// Name, program, illegal text, legal text, coverage of the legal program.
pub(super) type Pair = (&'static str, &'static str, &'static str, &'static str, Built);

const SHARED: &str = r#"scoped struct L { src: str, n: i64 }
struct Q { s: String }
struct W { name: String, other: String }
fn heap() -> String { String.from("a text long enough for the heap") }
fn s(t: String) -> (str, i64) { (t.as_str(), 2) }
fn o(t: String) -> str? { Some(t.as_str()) }
fn mk(t: str) -> L { L { src: t, n: 1 } }
fn id(t: str) -> str { t }
fn size(t: str, n: i64) -> i64 { t.len() as! i64 + n }
fn wipe(mut t: String) -> i64 { t.clear(); t.push_str("other"); 1 }
fn z(t: str) -> (str, i64) { (t, 3) }
fn zo(t: str) -> str? { Some(t) }
"#;

/// `check` accepts every legal program. `oc-check` must decide or refuse an
/// illegal one, never accept it, whether or not `check` reports it (#217).
pub(super) fn hold(pairs: &[Pair]) {
    let mut wrong = Vec::new();
    for &(name, body, illegal, legal, built) in pairs {
        let program = |text: &str| format!("{SHARED}{}", body.replace("HERE", text));
        let (bad, good) = (format!("{name}_bad"), format!("{name}_good"));
        let (status, text) = decide("oc-check", &bad, &program(illegal));
        let stopped = text.contains("GATE3\treject\t") || text.contains("GATE3\trefused\t");
        if !matches!(status, Some(1 | 3)) || !stopped {
            wrong.push(format!("{bad}: {status:?} {text}"));
        }
        let (status, text) = decide("check", &good, &program(legal));
        if status != Some(0) {
            wrong.push(format!("{good}: check {status:?} {text}"));
        }
        let (status, text) = decide("oc-check", &good, &program(legal));
        let refused = built == Pending && status == Some(3);
        if status != Some(0) && !refused {
            wrong.push(format!("{good}: {status:?} {text}"));
        }
    }
    assert!(wrong.is_empty(), "{}", wrong.join("\n"));
}

/// The callee stores the view in a local it returns or in a `mut` parameter.
const A_STORED_VIEW: &[Pair] = &[
    (
        "origin_store_field_of_local",
        r#"fn f(t: str) -> L {
    const u = heap()
    var l = mk(t)
    l.src = HERE
    l
}
fn main() { const t = heap(); const l = f(t.as_str()); println("{l.src}") }
"#,
        "u.as_str()",
        "t",
        Pending,
    ),
    (
        "origin_store_list_of_local",
        r#"fn f(t: str) -> List[str] {
    const u = heap()
    var xs = List[str].new()
    xs.push(HERE)
    xs
}
fn main() { const t = heap(); const xs = f(t.as_str()); println("{xs[0]}") }
"#,
        "u.as_str()",
        "t",
        Pending,
    ),
    (
        "origin_store_var_tuple",
        r#"fn f(t: str) -> (str, i64) {
    const u = heap()
    var p = (t, 1)
    p.0 = HERE
    p
}
fn main() { const t = heap(); const (a, n) = f(t.as_str()); println("{a} {n}") }
"#,
        "u.as_str()",
        "t",
        Pending,
    ),
    (
        "origin_store_other_param_in_field",
        r#"impl W {
    fn f(self, q: Q) -> L {
        var l = mk(self.name.as_str())
        l.src = HERE
        l
    }
}
fn main() {
    const q = Q { s: heap() }
    const w = W { name: heap(), other: heap() }
    const l = w.f(q); println("{l.src}")
}
"#,
        "q.s.as_str()",
        "self.other.as_str()",
        Pending,
    ),
    (
        "origin_store_in_mut_param",
        r#"fn f(mut l: L, t: str) { l.src = HERE; l.n = t.len() as! i64 }
fn main() {
    const a = heap()
    var l = mk(a.as_str())
    { const b = heap(); f(mut l, b.as_str()) }
    println("{l.src} {l.n}")
}
"#,
        "t",
        r#""static""#,
        Pending,
    ),
    (
        "origin_store_in_mut_list",
        r#"fn f(mut xs: List[str], t: str) { xs.push(HERE) }
fn main() {
    var xs = List[str].new()
    { const b = heap(); f(mut xs, b.as_str()) }
    println("{xs[0]}")
}
"#,
        "t",
        r#""static""#,
        Pending,
    ),
];

#[test]
fn a_callee_stores_only_views_of_its_origins() {
    hold(A_STORED_VIEW);
}

/// The callee returns the view as a part of a new scoped value.
const A_RETURNED_VIEW: &[Pair] = &[
    (
        "origin_return_tuple_other_param",
        r#"impl W {
    fn f(self, q: Q) -> (str, i64) { (HERE, 1) }
}
fn main() {
    const q = Q { s: heap() }
    const w = W { name: heap(), other: heap() }
    const (a, n) = w.f(q); println("{a} {n}")
}
"#,
        "q.s.as_str()",
        "self.name.as_str()",
        Decided,
    ),
    (
        "origin_return_struct_other_param",
        r#"impl W {
    fn f(self, q: Q) -> L { L { src: HERE, n: 1 } }
}
fn main() {
    const q = Q { s: heap() }
    const w = W { name: heap(), other: heap() }
    const l = w.f(q); println("{l.src}")
}
"#,
        "q.s.as_str()",
        "self.name.as_str()",
        Pending,
    ),
    (
        "origin_return_forwarded_call",
        r#"impl W {
    fn f(self, q: Q) -> (str, i64) { s(HERE) }
}
fn main() {
    const q = Q { s: heap() }
    const w = W { name: heap(), other: heap() }
    const (a, n) = w.f(q); println("{a} {n}")
}
"#,
        "q.s",
        "self.name",
        Pending,
    ),
    (
        "origin_return_option_of_call_part",
        r#"impl W {
    fn f(self, q: Q) -> str? {
        const (a, n) = s(HERE)
        if n > 1 { Some(a) } else { None }
    }
}
fn main() {
    const q = Q { s: heap() }
    const w = W { name: heap(), other: heap() }
    if w.f(q) is Some(a) { println("{a}") }
}
"#,
        "q.s",
        "self.name",
        Pending,
    ),
    (
        "origin_return_one_arm",
        r#"impl W {
    fn f(self, q: Q, c: bool) -> (str, i64) {
        if c { (self.name.as_str(), 1) } else { (HERE, 2) }
    }
}
fn main() {
    const q = Q { s: heap() }
    const w = W { name: heap(), other: heap() }
    const (a, n) = w.f(q, false); println("{a} {n}")
}
"#,
        "q.s.as_str()",
        "self.other.as_str()",
        Decided,
    ),
    (
        "origin_return_err_payload",
        r#"fn f(t: str) -> Result[i64, str] {
    const u = heap()
    if t.len() > 3 { Err(HERE) } else { Ok(u.len() as! i64) }
}
fn main() { const t = heap(); if f(t.as_str()) is Err(e) { println("{e}") } }
"#,
        "u.as_str()",
        "t",
        Decided,
    ),
    (
        "origin_return_take_param",
        r#"fn f(take u: String, t: str) -> (str, usize) { (HERE, u.len()) }
fn main() { const t = heap(); const (a, n) = f(heap(), t.as_str()); println("{a} {n}") }
"#,
        "u.as_str()",
        "t",
        Decided,
    ),
    (
        "origin_return_nested_tuple",
        r#"fn f(t: str) -> ((str, i64), (str, i64)) {
    const u = heap()
    ((t, u.len() as! i64), (HERE, 2))
}
fn main() { const t = heap(); const p = f(t.as_str()); println("{p.0.0} {p.1.0}") }
"#,
        "u.as_str()",
        "t",
        Pending,
    ),
    (
        "origin_return_slice",
        r#"impl W {
    fn f(self, q: Q) -> (str, i64) {
        (HERE[1..], 1)
    }
}
fn main() {
    const q = Q { s: heap() }
    const w = W { name: heap(), other: heap() }
    const (a, n) = w.f(q); println("{a} {n}")
}
"#,
        "q.s.as_str()",
        "self.name.as_str()",
        Decided,
    ),
    (
        "origin_return_through_ref",
        r#"impl W {
    fn f(self, q: Q) -> (str, i64) {
        ref r = HERE
        (r.as_str(), 1)
    }
}
fn main() {
    const q = Q { s: heap() }
    const w = W { name: heap(), other: heap() }
    const (a, n) = w.f(q); println("{a} {n}")
}
"#,
        "q.s",
        "self.name",
        Decided,
    ),
    (
        "origin_return_past_defer",
        r#"impl W {
    fn f(self, q: Q) -> (str, i64) {
        defer { println("d") }
        (HERE, 1)
    }
}
fn main() {
    const q = Q { s: heap() }
    const w = W { name: heap(), other: heap() }
    const (a, n) = w.f(q); println("{a} {n}")
}
"#,
        "q.s.as_str()",
        "self.name.as_str()",
        Decided,
    ),
    (
        "origin_return_ref_payload",
        r#"fn f(xs: List[String], t: str) -> ref String? {
    const ys = [heap()]
    if t.len() > 99 { return None }
    Some(HERE)
}
fn main() { var xs = List[String].new(); xs.push(heap()); if f(xs, "k") is Some(a) { println("{a}") } }
"#,
        "ys[0]",
        "xs[0]",
        Decided,
    ),
];

#[test]
fn a_callee_returns_only_views_of_its_origins() {
    hold(A_RETURNED_VIEW);
}

/// The view is a part of a scoped value the callee was given.
const A_RECEIVED_VIEW: &[Pair] = &[
    (
        "origin_receive_tuple_part",
        r#"impl W {
    fn f(self, p: (str, i64)) -> str { if p.1 > 5 { "x" } else { HERE } }
}
fn main() {
    const q = Q { s: heap() }
    const w = W { name: heap(), other: heap() }
    const a = w.f((q.s.as_str(), 1)); println("{a}")
}
"#,
        "p.0",
        "self.name.as_str()",
        Pending,
    ),
    (
        "origin_receive_struct_part",
        r#"impl W {
    fn f(self, l: L) -> (str, i64) { (HERE, l.n) }
}
fn main() {
    const q = Q { s: heap() }
    const w = W { name: heap(), other: heap() }
    const l = mk(q.s.as_str()); const (a, n) = w.f(l); println("{a} {n}")
}
"#,
        "l.src",
        "self.name.as_str()",
        Pending,
    ),
    (
        "origin_receive_option_part",
        r#"impl W {
    fn f(self, p: str?) -> str? { if p is Some(x) { Some(HERE) } else { None } }
}
fn main() {
    const q = Q { s: heap() }
    const w = W { name: heap(), other: heap() }
    if w.f(o(q.s)) is Some(a) { println("{a}") }
}
"#,
        "x",
        "self.name.as_str()",
        Pending,
    ),
    (
        "origin_receive_slice_element",
        r#"impl W {
    fn f(self, xs: [str]) -> (str, usize) { (HERE, xs.len()) }
}
fn main() {
    const q = Q { s: heap() }
    const w = W { name: heap(), other: heap() }
    const xs = [q.s.as_str()]; const (a, n) = w.f(xs[..]); println("{a} {n}")
}
"#,
        "xs[0]",
        "self.name.as_str()",
        Pending,
    ),
];

#[test]
fn a_received_view_is_returned_only_from_an_origin() {
    hold(A_RECEIVED_VIEW);
}

/// The caller stores a part of a scoped result outside its binding.
const A_STORED_PART: &[Pair] = &[
    (
        "grant_store_outer_var",
        r#"fn main() {
    var t = heap()
    var out = "none"
    { const (a, n) = s(t); out = a; println("{n}") }
    HERE
}
"#,
        r#"t.push_str("!"); println("{out}")"#,
        r#"println("{out}"); t.push_str("!")"#,
        Pending,
    ),
    (
        "grant_store_outer_var_from_option",
        r#"fn main() {
    var t = heap()
    var out = "none"
    if o(t) is Some(a) { out = a }
    HERE
}
"#,
        r#"t.clear(); println("{out}")"#,
        r#"println("{out}"); t.clear()"#,
        Pending,
    ),
    (
        "grant_store_list",
        r#"fn main() {
    var t = heap()
    var xs = List[str].new()
    const p = s(t)
    xs.push(p.0)
    HERE
}
"#,
        r#"t.clear(); println("{xs[0]}")"#,
        r#"println("{xs[0]}"); t.clear()"#,
        Pending,
    ),
    (
        "grant_store_array_element",
        r#"fn main() {
    var t = heap()
    var xs: [str; 2] = ["", ""]
    const (a, n) = s(t)
    xs[1] = a
    HERE
    println("{n}")
}
"#,
        r#"t.clear(); println("{xs[1]}")"#,
        r#"println("{xs[1]}"); t.clear()"#,
        Decided,
    ),
    (
        "grant_store_struct_field",
        r#"fn main() {
    var t = heap()
    var l = mk("static")
    const (a, n) = s(t)
    l.src = a
    l.n = n
    HERE
}
"#,
        r#"t.clear(); println("{l.src}")"#,
        r#"println("{l.src}"); t.clear()"#,
        Pending,
    ),
    (
        "grant_store_new_tuple",
        r#"fn main() {
    var t = heap()
    const (a, n) = s(t)
    const p = (n, a)
    HERE
}
"#,
        r#"t.clear(); println("{p.1}")"#,
        r#"println("{p.1}"); t.clear()"#,
        Pending,
    ),
    (
        "grant_store_across_loop",
        r#"fn main() {
    var t = heap()
    var out = "none"
    for i in 0..2 {
        HERE
        const (a, n) = s(t)
        out = a
        println("{n} {i}")
    }
}
"#,
        r#"wipe(mut t); println("{out}")"#,
        r#"println("{out}"); out = "none"; wipe(mut t)"#,
        Pending,
    ),
    (
        "grant_store_second_name",
        r#"fn main() {
    var t = heap()
    const (a, n) = s(t)
    const b = a
    println("{n}")
    HERE
}
"#,
        r#"t.clear(); println("{b}")"#,
        r#"println("{b}"); t.clear()"#,
        Decided,
    ),
    (
        "grant_store_slice_name",
        r#"fn main() {
    var t = heap()
    const (a, n) = s(t)
    const b = a[1..]
    println("{n}")
    HERE
}
"#,
        r#"t.clear(); println("{b}")"#,
        r#"println("{b}"); t.clear()"#,
        Decided,
    ),
    (
        "grant_store_chosen_name",
        r#"fn main() {
    var t = heap()
    const (a, n) = s(t)
    const b = if n > 1 { a } else { "x" }
    HERE
}
"#,
        r#"t.clear(); println("{b}")"#,
        r#"println("{b}"); t.clear()"#,
        Decided,
    ),
    (
        "grant_store_var_copy",
        r#"fn main() {
    var t = heap()
    var p = s(t)
    var q = p
    p = ("x", 1)
    println("{p.0}")
    HERE
}
"#,
        r#"t.clear(); println("{q.0}")"#,
        r#"println("{q.0}"); t.clear()"#,
        Decided,
    ),
];

#[test]
fn a_part_stored_elsewhere_keeps_the_owner_borrowed() {
    hold(A_STORED_PART);
}

/// The caller returns a part, or a value made from one.
const A_PART_RETURNED: &[Pair] = &[
    (
        "grant_return_part_of_local",
        r#"fn f(t: String) -> str {
    const u = heap()
    const (a, n) = s(HERE)
    println("{n} {u}")
    a
}
fn main() { const t = heap(); println("{f(t)}") }
"#,
        "u",
        "t",
        Decided,
    ),
    (
        "grant_return_option_part",
        r#"fn f(t: String) -> str {
    const u = heap()
    if o(HERE) is Some(a) { return a }
    println("{u}")
    "none"
}
fn main() { const t = heap(); println("{f(t)}") }
"#,
        "u",
        "t",
        Pending,
    ),
    (
        "grant_return_rebuilt",
        r#"fn f(t: String) -> L {
    const u = heap()
    const (a, n) = s(HERE)
    println("{u}")
    L { src: a, n }
}
fn main() { const t = heap(); const l = f(t); println("{l.src}") }
"#,
        "u",
        "t",
        Pending,
    ),
    (
        "grant_return_from_block",
        r#"fn main() {
    const t = heap()
    const a = { const u = heap(); const p = s(HERE); println("{u}"); p.0 }
    println("{a} {t}")
}
"#,
        "u",
        "t",
        Pending,
    ),
];

#[test]
fn a_part_leaves_its_function_or_block_only_with_its_owner() {
    hold(A_PART_RETURNED);
}

/// The caller gives a part to another call, whose result may view it.
const A_PART_LENT: &[Pair] = &[
    (
        "grant_receive_part_and_mut",
        r#"fn main() {
    var t = heap()
    var v = heap()
    const (a, n) = s(t)
    println("{size(a, wipe(mut HERE))} {n} {v}")
}
"#,
        "t",
        "v",
        Decided,
    ),
    (
        "grant_receive_part_in_place",
        r#"fn main() {
    var t = heap()
    var v = heap()
    println("{size(s(t).0, wipe(mut HERE))} {v}")
}
"#,
        "t",
        "v",
        Pending,
    ),
    (
        "grant_receive_option_part_and_mut",
        r#"fn main() {
    var t = heap()
    var v = heap()
    if o(t) is Some(a) { println("{size(a, wipe(mut HERE))} {v}") }
}
"#,
        "t",
        "v",
        Decided,
    ),
    (
        "grant_receive_returned_again",
        r#"fn main() {
    var t = heap()
    const (a, n) = s(t)
    const b = id(a)
    HERE
    println("{n}")
}
"#,
        r#"t.clear(); println("{b}")"#,
        r#"println("{b}"); t.clear()"#,
        Decided,
    ),
    (
        "grant_receive_rewrapped",
        r#"fn main() {
    var t = heap()
    const (a, n) = s(t)
    const l = mk(a)
    HERE
    println("{n}")
}
"#,
        r#"t.clear(); println("{l.src}")"#,
        r#"println("{l.src}"); t.clear()"#,
        Pending,
    ),
    (
        "grant_receive_closure",
        r#"fn apply(f: fn(i64) -> i64) -> i64 { f(1) }
fn main() {
    var t = heap()
    const (a, n) = s(t)
    const g = (k: i64) => size(a, k)
    HERE
    println("{n}")
}
"#,
        r#"t.clear(); println("{apply(g)}")"#,
        r#"println("{apply(g)}"); t.clear()"#,
        Pending,
    ),
    (
        "grant_receive_stored_by_callee",
        r#"fn put(take xs: List[str], t: str) -> List[str] { var ys = xs; ys.push(t); ys }
fn main() {
    var t = heap()
    const (a, n) = s(t)
    const xs = put(List[str].new(), a)
    HERE
    println("{n}")
}
"#,
        r#"t.clear(); println("{xs.len()} {xs[0]}")"#,
        r#"println("{xs.len()}"); t.clear()"#,
        Pending,
    ),
    (
        "grant_receive_rewrapped_tuple",
        r#"fn main() {
    var t = heap()
    const (a, n) = s(t)
    const (b, m) = z(a)
    println("{n} {m}")
    HERE
}
"#,
        r#"t.clear(); println("{b}")"#,
        r#"println("{b}"); t.clear()"#,
        Decided,
    ),
    (
        "grant_receive_rewrapped_option",
        r#"fn main() {
    var t = heap()
    const (a, n) = s(t)
    const b = zo(a)
    println("{n}")
    HERE
}
"#,
        r#"t.clear(); if b is Some(x) { println("{x}") }"#,
        r#"if b is Some(x) { println("{x}") }; t.clear()"#,
        Decided,
    ),
];

#[test]
fn a_part_given_to_a_call_keeps_the_owner_borrowed() {
    hold(A_PART_LENT);
}
