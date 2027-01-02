//! Values with a destructor (oc_whole): moved whole or not at all
//! ([own.drop], E0532).
use super::{check, oc, verdict};

const TYPES: &str = "struct N { id: i64, name: String }\nimpl Drop for N { fn drop(mut self) { println(\"drop {self.id}\") } }\nstruct Plain { a: N, b: N }\nstruct Pair { a: N, b: N }\nimpl Drop for Pair { fn drop(mut self) { println(\"pair\") } }\nstruct One { name: String }\nimpl Drop for One { fn drop(mut self) { println(self.name) } }\nstruct Wrap { one: One, tag: String }\nenum Slot { Empty, One(N), Two(N, N) }\nenum Loud { Quiet, Say(String) }\nimpl Drop for Loud { fn drop(mut self) { println(\"loud\") } }\nfn n(id: i64) -> N { N { id: id, name: \"n\".to_string() } }\nfn eat(take x: N) { println(\"eat {x.id}\") }\nfn eats(take s: String) { println(s) }\nfn look(x: N) -> i64 { x.id }\nfn bump(mut x: N) { x.id += 1 }\nfn two(mut a: String, mut b: String) { a.clear(); b.clear() }\n";

/// Each program is decided as `check` decides it.
#[test]
fn destructor_pairs() {
    for (name, source) in [
        ("assign_good", format!("{TYPES}{}", "fn main() {\n    var a = n(1)\n    a = n(2)\n    println(\"{a.id}\")\n}\n")),
        ("assign_lent_bad", format!("{TYPES}{}", "fn main() {\n    var a = n(1)\n    const v = a.name.as_str()\n    a = n(2)\n    println(v)\n}\n")),
        ("body_mut_good", "struct A { s: String }\nimpl Drop for A { fn drop(mut self) { self.s.clear(); println(\"{self.s.len()}\") } }\nfn main() { const a = A { s: \"x\".to_string() }; println(a.s) }\n".to_string()),
        ("body_lent_bad", "struct A { s: String }\nimpl Drop for A { fn drop(mut self) { const v = self.s.as_str(); self.s.clear(); println(v) } }\nfn main() { const a = A { s: \"x\".to_string() }; println(a.s) }\n".to_string()),
        ("body_double_move_bad", "struct A { n: i64 }\nimpl Drop for A { fn drop(mut self) { const s = \"x\".to_string(); const t = take s; println(s); println(t) } }\nfn main() { const a = A { n: 1 }; println(\"{a.n}\") }\n".to_string()),
        ("generic_good", "struct G[T] { v: T, n: i64 }\nimpl[T] Drop for G[T] { fn drop(mut self) { println(\"{self.n}\") } }\nfn main() { const g = G { v: \"x\".to_string(), n: 1 }; println(g.v) }\n".to_string()),
        ("generic_part_bad", "struct G[T] { v: T, n: i64 }\nimpl[T] Drop for G[T] { fn drop(mut self) { println(\"{self.n}\") } }\nfn main() { const g = G { v: \"x\".to_string(), n: 1 }; const s = take g.v; println(s) }\n".to_string()),
        ("list_clear_good", format!("{TYPES}{}", "fn main() {\n    var l = List[N].new()\n    l.push(n(1))\n    l.clear()\n    println(\"{l.len()}\")\n}\n")),
        ("list_clear_lent_bad", format!("{TYPES}{}", "fn main() {\n    var l = List[N].new()\n    l.push(n(1))\n    ref r = l[0]\n    l.clear()\n    println(\"{r.id}\")\n}\n")),
        ("maybe_moved_good", format!("{TYPES}{}", "fn main() {\n    const a = n(1)\n    if look(a) > 0 { eat(take a) }\n    println(\"x\")\n}\n")),
        ("maybe_moved_use_bad", format!("{TYPES}{}", "fn main() {\n    const a = n(1)\n    if look(a) > 0 { eat(take a) }\n    println(\"{a.id}\")\n}\n")),
        ("part_plain_good", format!("{TYPES}{}", "fn main() {\n    const p = Plain { a: n(1), b: n(2) }\n    const x = take p.a\n    println(\"{x.id} {p.b.id}\")\n}\n")),
        ("part_drop_bad", format!("{TYPES}{}", "fn main() {\n    const p = Pair { a: n(1), b: n(2) }\n    const x = take p.a\n    println(\"{x.id}\")\n}\n")),
        ("part_deep_bad", format!("{TYPES}{}", "fn main() {\n    const p = Plain { a: n(1), b: n(2) }\n    eats(take p.a.name)\n}\n")),
        ("part_one_field_bad", format!("{TYPES}{}", "fn main() {\n    const o = One { name: \"x\".to_string() }\n    eats(take o.name)\n}\n")),
        ("part_drop_put_back_bad", format!("{TYPES}{}", "fn main() {\n    var p = Pair { a: n(1), b: n(2) }\n    eat(take p.a)\n    p.a = n(3)\n    println(\"{p.b.id}\")\n}\n")),
        ("part_whole_nested_good", format!("{TYPES}{}", "fn main() {\n    const w = Wrap { one: One { name: \"x\".to_string() }, tag: \"t\".to_string() }\n    const o = take w.one\n    println(o.name)\n    println(w.tag)\n}\n")),
        ("temp_part_read_good", format!("{TYPES}{}", "fn main() {\n    println(\"{n(1).id}\")\n}\n")),
        ("temp_part_bad", format!("{TYPES}{}", "fn main() {\n    const s = n(1).name\n    println(s)\n}\n")),
        ("return_good", format!("{TYPES}{}", "fn main() {\n    const a = n(1)\n    if a.id > 5 { return }\n    const b = n(2)\n    println(\"{b.id}\")\n}\n")),
        ("defer_good", format!("{TYPES}{}", "fn main() {\n    const a = n(1)\n    defer { println(\"{a.id}\") }\n    const b = n(2)\n    println(\"{b.id}\")\n}\n")),
        ("defer_moved_bad", format!("{TYPES}{}", "fn main() {\n    const a = n(1)\n    defer { println(\"{a.id}\") }\n    eat(take a)\n}\n")),
        ("loop_good", format!("{TYPES}{}", "fn main() {\n    for i in 0..3 { const a = n(i)\n    if i == 1 { continue }\n    if i == 2 { break }\n    println(\"{a.id}\") }\n}\n")),
        ("loop_move_bad", format!("{TYPES}{}", "fn main() {\n    const a = n(1)\n    for i in 0..2 { println(\"{i}\")\n    eat(take a) }\n}\n")),
        ("list_take_iter_good", format!("{TYPES}{}", "fn main() {\n    var l = List[N].new()\n    l.push(n(1))\n    for x in take l { eat(take x) }\n}\n")),
        ("list_take_iter_part_bad", format!("{TYPES}{}", "fn main() {\n    var l = List[N].new()\n    l.push(n(1))\n    for x in take l { eats(take x.name) }\n}\n")),
        ("take_self_tail_bad", "struct A { s: String }\nimpl Drop for A { fn drop(mut self) { println(\"d\") } }\nfn into(take a: A) -> String { a.s }\nfn main() { const a = A { s: \"x\".to_string() }; println(into(take a)) }\n".to_string()),
        ("tuple_part_good", format!("{TYPES}{}", "fn main() {\n    const t = (n(1), n(2))\n    const x = take t.0\n    println(\"{x.id} {t.1.id}\")\n}\n")),
        ("tuple_inner_bad", format!("{TYPES}{}", "fn main() {\n    const t = (n(1), n(2))\n    eats(take t.0.name)\n}\n")),
        ("empty_drop_good", "struct E {}\nimpl Drop for E { fn drop(mut self) { println(\"d\") } }\nfn pass(take e: E) -> E { take e }\nfn main() { const e = E {}; const f = pass(take e); const _ = take f }\n".to_string()),
        ("empty_twice_bad", "struct E {}\nimpl Drop for E { fn drop(mut self) { println(\"d\") } }\nfn eat(take e: E) { println(\"e\") }\nfn main() { const e = E {}; eat(take e); eat(take e) }\n".to_string()),
        ("pat_drop_ref_good", format!("{TYPES}{}", "fn main() {\n    const p = Pair { a: n(1), b: n(2) }\n    match p { Pair { a, b } => println(\"{a.id} {b.id}\") }\n}\n")),
        ("pat_enum_drop_ref_good", format!("{TYPES}{}", "fn main() {\n    const s = Loud.Say(\"x\".to_string())\n    match s { .Say(t) => println(t), .Quiet => {} }\n}\n")),
        ("pat_copy_part_good", format!("{TYPES}{}", "fn main() {\n    const s = Slot.One(n(1))\n    match take s { .One(N { id, name: _ }) => println(\"{id}\"), _ => {} }\n}\n")),
    ] {
        let out = oc(name, &source);
        let want = if name.ends_with("_bad") { "false" } else { "true" };
        assert_eq!(verdict(&out), want, "{name}: {}", String::from_utf8_lossy(&out.stderr));
        assert_eq!(check(name).status.success(), want == "true", "{name}: check disagrees");
    }
}

/// A pattern that moves a part out of a value with a destructor (issue
/// #307). The graph rejects each, whatever `check` says.
#[test]
fn a_pattern_moving_a_part_out_is_rejected() {
    for (name, source) in [
        ("pat_drop_bad", format!("{TYPES}{}", "fn main() {\n    const p = Pair { a: n(1), b: n(2) }\n    const Pair { a, b } = take p\n    println(\"{a.id} {b.id}\")\n}\n")),
        ("pat_drop_temp_bad", format!("{TYPES}{}", "fn main() {\n    const Pair { a, b } = Pair { a: n(1), b: n(2) }\n    println(\"{a.id} {b.id}\")\n}\n")),
        ("pat_enum_drop_bad", format!("{TYPES}{}", "fn main() {\n    const s = Loud.Say(\"x\".to_string())\n    match take s { .Say(t) => eats(take t), .Quiet => {} }\n}\n")),
        ("pat_enum_drop_temp_bad", format!("{TYPES}{}", "fn main() {\n    match Loud.Say(\"x\".to_string()) { .Say(t) => eats(take t), .Quiet => {} }\n}\n")),
        ("pat_is_drop_bad", format!("{TYPES}{}", "fn main() {\n    const s = Loud.Say(\"x\".to_string())\n    if take s is .Say(t) { eats(take t) }\n}\n")),
        ("pat_nested_drop_bad", format!("{TYPES}{}", "fn main() {\n    const s = Slot.One(n(1))\n    match take s { .One(N { id, name }) => eats(take name), _ => {} }\n}\n")),
        ("enum_single_bad", "enum L { Say(String) }\nimpl Drop for L { fn drop(mut self) { println(\"l\") } }\nfn main() { const l = L.Say(\"x\".to_string()); match take l { .Say(s) => println(s) } }\n".to_string()),
        ("one_pat_bad", format!("{TYPES}{}", "fn main() {\n    const o = One { name: \"x\".to_string() }\n    const One { name } = take o\n    println(name)\n}\n")),
        ("opt_some_pat_bad", format!("{TYPES}{}", "fn main() {\n    const o: N? = Some(n(1))\n    match take o { Some(N { id, name }) => println(\"{id} {name}\"), None => {} }\n}\n")),
    ] {
        let out = oc(name, &source);
        assert_eq!(verdict(&out), "false", "{name}: {}", String::from_utf8_lossy(&out.stderr));
    }
}
