//! Loops: library iteration protocols, consuming iteration and range loops.

use super::{pin::Pin::*, pins};

/// Library iteration (oc_proto, batch 29): a shared `for` over a place
/// through the iteration protocol, with a library iterator and `next`
/// (check_protofact), is a loop over the source. The iterator is never built;
/// an owned source is lent shared for the whole loop, and a `ref` item is a
/// view of all of the source as one leaf, held until the item's last use. A
/// write to the source in the body is rejected, which the source checker
/// accepts (#217), and so are a write under a loop over the item and a `mut`
/// lend of the source beside the item in one call. An item stored past the
/// loop is refused (a scoped `Option`). A user `Iterator`, or a program's own
/// type with a library `Iterable` impl, records no fact and is unchanged.
#[test]
fn library_iteration_protocol() {
    pins(&[
        ("b29_t_arena_param_sum", "fn f(a: Arena[i64]) -> i64 { var s = 0; for (_, x) in a { s += x } s }\nfn main() { var a = Arena[i64].new(); const _ = a.add(3); println(\"{f(a)}\") }\n", Legal, "f"),
        ("b29_t_map_keys_local", "fn f() -> usize { var m = Map[u32, u32].new(); m.insert(1, 2); var s = 0usize; for k in m.keys() { s += k as usize } s }\nfn main() { println(\"{f()}\") }\n", Legal, "f"),
        ("b29_f_arena_add_in_loop", "fn f() -> i64 { var a = Arena[i64].new(); const _ = a.add(1); var s = 0; for (_, x) in a { s += x; const _ = a.add(2) } s }\nfn main() { println(\"{f()}\") }\n", IllegalHole, "f"),
        ("b29_f_map_insert_in_keys", "fn f() -> usize { var m = Map[u32, u32].new(); m.insert(1, 2); var s = 0usize; for k in m.keys() { s += k as usize; const _ = m.insert(3, 4) } s }\nfn main() { println(\"{f()}\") }\n", IllegalHole, "f"),
        ("b29_r_item_stored_outside", "fn f() -> i64 { var a = Arena[i64].new(); const _ = a.add(1); var last: ref i64? = None; for (_, x) in a { last = Some(x) } a = Arena[i64].new(); if last is Some(v) { v } else { 0 } }\nfn main() { println(\"{f()}\") }\n", IllegalUnbuilt, "f"),
        ("b29_f_item_loop_write", "fn f() -> i64 { var o = Arena[List[i64]].new(); var l = List[i64].new(); l.push(1); l.push(2); const _ = o.add(take l); var s = 0; for (_, inner) in o { for x in inner { s += x; if s == 1 { o = Arena[List[i64]].new() } } return s } s }\nfn main() { println(\"{f()}\") }\n", Illegal, "f"),
        ("b29_f_item_protocol_loop_write", "fn f() -> i64 { var o = Arena[Arena[i64]].new(); var l = Arena[i64].new(); const _ = l.add(1000); const _ = o.add(take l); var s = 0; for (_, inner) in o { for (_, x) in inner { s += x; if x == 1000 { o = Arena[Arena[i64]].new() } } return s } s }\nfn main() { println(\"{f()}\") }\n", IllegalHole, "f"),
        ("b29_f_item_beside_mut_source", "fn g(s: String, mut a: Arena[String]) -> String { a = Arena[String].new(); s.clone() }\nfn f() -> String { var a = Arena[String].new(); const _ = a.add(\"x\".to_string()); for (_, x) in a { return g(x, mut a) } String.new() }\nfn main() { println(\"{f()}\") }\n", IllegalHole, "f"),
        ("b29_t_user_arena", "struct Arena { n: u32 }\nstruct It { n: u32 }\nimpl Iterator for It { type Item = u32\n    fn next(mut self) -> u32? { if self.n == 0 { None } else { self.n -= 1; Some(self.n) } } }\nimpl Iterable for Arena { type Item = u32\n    type Iter = It\n    fn iter(self) -> It { It { n: self.n } } }\nfn f() -> u32 { var a = Arena { n: 3 }; var s = 0u32; for x in a { s += x } s }\nfn main() { println(\"{f()}\") }\n", Legal, "f"),
        ("b29_t_user_iterator", "struct C { n: u32 }\nimpl Iterator for C { type Item = u32\n    fn next(mut self) -> u32? { if self.n == 0 { None } else { self.n -= 1; Some(self.n) } } }\nfn f() -> u32 { var c = C { n: 3 }; var s = 0u32; for x in c { s += x } s }\nfn main() { println(\"{f()}\") }\n", Legal, "f"),
    ]);
}

/// Protocol loops (batch 30): a copy aggregate read through a `ref` item,
/// itself one collapsed leaf, is copied leaf by leaf from that leaf; lending
/// the source `mut` beside it is still rejected. A loop over an element of a
/// list (`v[i].keys()`) views the list's one leaf, so a push to the list in
/// the body is rejected.
#[test]
fn protocol_loop_copy_parts() {
    pins(&[
        ("b30_t_item_copy_field_arg", "copy struct Span { a: u32, b: u32 }\nstruct E { span: Span, n: u32 }\nfn k(mut c: List[u32], s: Span) { c.push(s.a + s.b) }\nfn f() -> usize { var a = Arena[E].new(); const _ = a.add(E { span: Span { a: 1, b: 2 }, n: 3 }); var c = List[u32].new(); for (_, e) in a { k(mut c, e.span) } c.len() }\nfn main() { println(\"{f()}\") }\n", Legal, "f"),
        ("b30_f_item_copy_field_beside_mut_source", "copy struct Span { a: u32, b: u32 }\nstruct E { span: Span, n: u32 }\nfn k(mut c: Arena[E], s: Span) { c = Arena[E].new() }\nfn f() -> usize { var a = Arena[E].new(); const _ = a.add(E { span: Span { a: 1, b: 2 }, n: 3 }); for (_, e) in a { k(mut a, e.span) } 0 }\nfn main() { println(\"{f()}\") }\n", IllegalHole, "f"),
        ("b30_t_indexed_map_keys", "fn f() -> usize { var v = List[Map[String, u32]].new(); v.push(Map[String, u32].new()); const i = 0usize; var s = 0usize; for k in v[i].keys() { s += k.len() } s }\nfn main() { println(\"{f()}\") }\n", Legal, "f"),
        ("b30_f_indexed_map_keys_push", "fn f() -> usize { var v = List[Map[String, u32]].new(); v.push(Map[String, u32].new()); const i = 0usize; var s = 0usize; for k in v[i].keys() { s += k.len(); v.push(Map[String, u32].new()) } s }\nfn main() { println(\"{f()}\") }\n", IllegalHole, "f"),
        ("b30_t_arena_id_and_item", "fn f() -> i64 { var a = Arena[i64].new(); const _ = a.add(3); var s = 0; var ids = List[Id[i64]].new(); for (id, x) in a { s += x; ids.push(id) } s }\nfn main() { println(\"{f()}\") }\n", Legal, "f"),
        ("b30_f_arena_id_and_item_add", "fn f() -> i64 { var a = Arena[i64].new(); const _ = a.add(3); var s = 0; var ids = List[Id[i64]].new(); for (id, x) in a { s += x; ids.push(id); const _ = a.add(4) } s }\nfn main() { println(\"{f()}\") }\n", IllegalHole, "f"),
    ]);
}

/// Protocol loops (batch 31): a copy part bound beside a `ref` item, or
/// alone (`(id, _)`), is a fresh owned value of its own shape, read by a
/// stand-in from the source under the loop's hold each iteration: no view, so
/// it may outlive the loop, while adding to an owned arena in the body is
/// still rejected. Two views (`(k, v)` of `Map.iter()`) are still refused.
#[test]
fn protocol_loop_ids_beside_items() {
    pins(&[
        ("b31_t_arena_param_id_and_item", "fn f(a: Arena[i64]) -> i64 { var s = 0; var ids = List[Id[i64]].new(); for (id, x) in a { s += x; ids.push(id) } s }\nfn main() { var a = Arena[i64].new(); const _ = a.add(3); println(\"{f(a)}\") }\n", Legal, "f"),
        ("b31_f_arena_id_only_add", "fn f() -> usize { var a = Arena[i64].new(); const _ = a.add(3); var ids = List[Id[i64]].new(); for (id, _) in a { ids.push(id); const _ = a.add(4) } ids.len() }\nfn main() { println(\"{f()}\") }\n", IllegalHole, "f"),
        ("b31_t_arena_id_kept_after_loop", "fn f(a: Arena[i64]) -> usize { var s = 0; var ids = List[Id[i64]].new(); var last: Id[i64]? = None; for (id, x) in a { s += x; last = Some(id) } if last is Some(i) { ids.push(i) } ids.len() }\nfn main() { var a = Arena[i64].new(); const _ = a.add(3); println(\"{f(a)}\") }\n", Legal, "f"),
        ("b31_t_arena_id_only_then_add", "fn f() -> usize { var a = Arena[i64].new(); const _ = a.add(3); var ids = List[Id[i64]].new(); for (id, _) in a { ids.push(id) } const _ = a.add(4); ids.len() }\nfn main() { println(\"{f()}\") }\n", Legal, "f"),
        ("b31_t_field_arenas_id_and_item", "struct B { exprs: Arena[i64], blocks: Arena[String] }\nfn f(b: B) -> usize { var n = 0usize; for (e, x) in b.exprs { if x > 0 { n += e.index() } } for (k, _) in b.blocks { n += k.index() } n }\nfn main() { var b = B { exprs: Arena[i64].new(), blocks: Arena[String].new() }; const _ = b.exprs.add(3); println(\"{f(b)}\") }\n", Legal, "f"),
        ("b31_r_map_key_and_value", "fn f(m: Map[String, u32]) -> usize { var s = 0usize; for (k, v) in m.iter() { s += k.len() + v as usize } s }\nfn main() { var m = Map[String, u32].new(); m.insert(\"a\".to_string(), 1); println(\"{f(m)}\") }\n", LegalPending, "f"),
    ]);
}

/// Consuming library iteration (`for x in take xs`, oc_each.owned_elements,
/// batch 40) moves the owned source into a hidden holder before the loop,
/// catching a use of the source after the move and a live borrow of it, and
/// yields a fresh owned item each turn.
#[test]
fn consuming_library_iteration() {
    pins(&[
        ("b40_t_take_list_loop", "struct S { n: i64 }\nimpl S {\n    fn f(self, take xs: List[String]) -> usize {\n        var out = List[String].new()\n        for x in take xs { out.push(take x) }\n        out.len()\n    }\n}\nfn main() { const s = S { n: 0 }; println(\"{s.f(List.new())}\") }\n", Legal, "S.f"),
        ("b40_t_take_list_reassigned_after", "struct S { n: i64 }\nimpl S {\n    fn f(self) -> usize {\n        var xs = List[String].new()\n        xs.push(\"a\".to_string())\n        var n: usize = 0\n        for x in take xs { n += x.len() }\n        xs = List.new()\n        n + xs.len()\n    }\n}\nfn main() { const s = S { n: 0 }; println(\"{s.f()}\") }\n", Legal, "S.f"),
        ("b40_f_take_list_use_after_move", "struct S { n: i64 }\nimpl S {\n    fn f(self) -> usize {\n        var xs = List[String].new()\n        xs.push(\"a\".to_string())\n        var n: usize = 0\n        for x in take xs { n += x.len() }\n        n + xs.len()\n    }\n}\nfn main() { const s = S { n: 0 }; println(\"{s.f()}\") }\n", Illegal, "S.f"),
        ("b40_f_take_list_double_move_item", "struct S { n: i64 }\nimpl S {\n    fn f(self, take xs: List[String]) -> usize {\n        var out = List[String].new()\n        for x in take xs {\n            out.push(take x)\n            out.push(take x)\n        }\n        out.len()\n    }\n}\nfn main() { const s = S { n: 0 }; println(\"{s.f(List.new())}\") }\n", Illegal, "S.f"),
        ("b40_f_take_list_while_borrowed", "struct S { n: i64 }\nimpl S {\n    fn f(self) -> usize {\n        var xs = List[String].new()\n        xs.push(\"a\".to_string())\n        const s = xs[0].as_str()\n        for x in take xs { const _ = x.len() }\n        s.len()\n    }\n}\nfn main() { const s = S { n: 0 }; println(\"{s.f()}\") }\n", Illegal, "S.f"),
    ]);
}

/// `for k in lo..hi` under a held view (oc_flow.range_loop, batch 43)
/// declares `k` at the start of the enclosing scope, as `oc_build.stmt`
/// does.
#[test]
fn range_loop_under_held_view() {
    pins(&[
        ("b43_t_range_loop_under_held_ref", "struct S { xs: List[List[usize]] }\nimpl S {\n    fn f(mut self, i: usize, at: usize) -> usize {\n        ref starts = self.xs[i]\n        var col: usize = 0\n        for k in starts[0]..at { col += k }\n        col\n    }\n}\nfn main() { var s = S { xs: List.new() }; println(\"{s.xs.len()}\") }\n", Legal, "S.f"),
    ]);
}

/// A `for` over a list of a parameter passed `mut` iterates it as an owned
/// local's list, through the grant: the item is a name on the list
/// (`WatchAt`), used at each head (`TouchAt`), not a held region over the
/// loop (oc_each.elements). The list may change once the loop cannot run
/// again (batch 59, S4).
#[test]
fn for_over_mut_param_list_is_named() {
    pins(&[
        ("b59_t_for_param_list_body_writes_other_field", "struct Q { ys: List[String] }\nstruct P { ss: List[String], qs: List[Q], n: usize }\nfn bump(mut p: P) { p.n += 1 }\nfn f(mut p: P) -> usize {\n    for e in p.ss {\n        p.n += e.len()\n    }\n    p.n\n}\nfn main() {\n    var p = P { ss: List.new(), qs: List.new(), n: 0 }\n    p.ss.push(\"ssssssssssssssssssssssss\".to_string()); p.ss.push(\"tttttttttttttttttttttttt\".to_string())\n    var q = Q { ys: List.new() }\n    q.ys.push(\"yyyyyyyyyyyyyyyyyyyyyyyy\".to_string())\n    p.qs.push(take q)\n    println(\"{f(mut p)}\")\n}\n", Legal, "f"),
        ("b59_t_for_param_list_mut_call_after_loop", "struct Q { ys: List[String] }\nstruct P { ss: List[String], qs: List[Q], n: usize }\nfn bump(mut p: P) { p.n += 1 }\nfn f(mut p: P) -> usize {\n    var k: usize = 0\n    for e in p.ss {\n        k += e.len()\n        p.n = k\n    }\n    bump(mut p)\n    k + p.n\n}\nfn main() {\n    var p = P { ss: List.new(), qs: List.new(), n: 0 }\n    p.ss.push(\"ssssssssssssssssssssssss\".to_string()); p.ss.push(\"tttttttttttttttttttttttt\".to_string())\n    var q = Q { ys: List.new() }\n    q.ys.push(\"yyyyyyyyyyyyyyyyyyyyyyyy\".to_string())\n    p.qs.push(take q)\n    println(\"{f(mut p)}\")\n}\n", Legal, "f"),
        ("b59_f_for_param_list_pushed_in_body", "struct Q { ys: List[String] }\nstruct P { ss: List[String], qs: List[Q], n: usize }\nfn bump(mut p: P) { p.n += 1 }\nfn f(mut p: P) -> usize {\n    var k: usize = 0\n    for e in p.ss {\n        k += e.len()\n        p.ss.push(\"x\".to_string())\n        if k > 30 {\n            break\n        }\n    }\n    k\n}\nfn main() {\n    var p = P { ss: List.new(), qs: List.new(), n: 0 }\n    p.ss.push(\"ssssssssssssssssssssssss\".to_string()); p.ss.push(\"tttttttttttttttttttttttt\".to_string())\n    var q = Q { ys: List.new() }\n    q.ys.push(\"yyyyyyyyyyyyyyyyyyyyyyyy\".to_string())\n    p.qs.push(take q)\n    println(\"{f(mut p)}\")\n}\n", IllegalHole, "f"),
        ("b59_f_for_param_list_reassigned_in_body", "struct Q { ys: List[String] }\nstruct P { ss: List[String], qs: List[Q], n: usize }\nfn bump(mut p: P) { p.n += 1 }\nfn f(mut p: P) -> usize {\n    var k: usize = 0\n    for e in p.ss {\n        p.ss = List.new()\n        k += e.len()\n    }\n    k\n}\nfn main() {\n    var p = P { ss: List.new(), qs: List.new(), n: 0 }\n    p.ss.push(\"ssssssssssssssssssssssss\".to_string()); p.ss.push(\"tttttttttttttttttttttttt\".to_string())\n    var q = Q { ys: List.new() }\n    q.ys.push(\"yyyyyyyyyyyyyyyyyyyyyyyy\".to_string())\n    p.qs.push(take q)\n    println(\"{f(mut p)}\")\n}\n", IllegalHole, "f"),
        ("b59_t_for_param_list_cleared_then_break", "struct Q { ys: List[String] }\nstruct P { ss: List[String], qs: List[Q], n: usize }\nfn bump(mut p: P) { p.n += 1 }\nfn f(mut p: P) -> usize {\n    var k: usize = 0\n    for e in p.ss {\n        k += e.len()\n        if k > 3 {\n            p.ss.clear()\n            break\n        }\n    }\n    k\n}\nfn main() {\n    var p = P { ss: List.new(), qs: List.new(), n: 0 }\n    p.ss.push(\"ssssssssssssssssssssssss\".to_string()); p.ss.push(\"tttttttttttttttttttttttt\".to_string())\n    var q = Q { ys: List.new() }\n    q.ys.push(\"yyyyyyyyyyyyyyyyyyyyyyyy\".to_string())\n    p.qs.push(take q)\n    println(\"{f(mut p)}\")\n}\n", Legal, "f"),
        ("b59_f_for_param_list_cleared_then_continue", "struct Q { ys: List[String] }\nstruct P { ss: List[String], qs: List[Q], n: usize }\nfn bump(mut p: P) { p.n += 1 }\nfn f(mut p: P) -> usize {\n    var k: usize = 0\n    for e in p.ss {\n        k += e.len()\n        if k > 3 {\n            p.ss.clear()\n            continue\n        }\n    }\n    k\n}\nfn main() {\n    var p = P { ss: List.new(), qs: List.new(), n: 0 }\n    p.ss.push(\"ssssssssssssssssssssssss\".to_string()); p.ss.push(\"tttttttttttttttttttttttt\".to_string())\n    var q = Q { ys: List.new() }\n    q.ys.push(\"yyyyyyyyyyyyyyyyyyyyyyyy\".to_string())\n    p.qs.push(take q)\n    println(\"{f(mut p)}\")\n}\n", IllegalHole, "f"),
        ("b59_t_for_param_list_cleared_after_loop", "struct Q { ys: List[String] }\nstruct P { ss: List[String], qs: List[Q], n: usize }\nfn bump(mut p: P) { p.n += 1 }\nfn f(mut p: P) -> usize {\n    var k: usize = 0\n    for e in p.ss {\n        k += e.len()\n    }\n    p.ss.clear()\n    k\n}\nfn main() {\n    var p = P { ss: List.new(), qs: List.new(), n: 0 }\n    p.ss.push(\"ssssssssssssssssssssssss\".to_string()); p.ss.push(\"tttttttttttttttttttttttt\".to_string())\n    var q = Q { ys: List.new() }\n    q.ys.push(\"yyyyyyyyyyyyyyyyyyyyyyyy\".to_string())\n    p.qs.push(take q)\n    println(\"{f(mut p)}\")\n}\n", Legal, "f"),
        ("b59_t_for_param_elem_list", "struct Q { ys: List[String] }\nstruct P { ss: List[String], qs: List[Q], n: usize }\nfn bump(mut p: P) { p.n += 1 }\nfn f(mut p: P) -> usize {\n    var k: usize = 0\n    for y in p.qs[0].ys {\n        k += y.len()\n        p.n = k\n    }\n    k\n}\nfn main() {\n    var p = P { ss: List.new(), qs: List.new(), n: 0 }\n    p.ss.push(\"ssssssssssssssssssssssss\".to_string()); p.ss.push(\"tttttttttttttttttttttttt\".to_string())\n    var q = Q { ys: List.new() }\n    q.ys.push(\"yyyyyyyyyyyyyyyyyyyyyyyy\".to_string())\n    p.qs.push(take q)\n    println(\"{f(mut p)}\")\n}\n", Legal, "f"),
        ("b59_f_for_param_elem_list_outer_cleared", "struct Q { ys: List[String] }\nstruct P { ss: List[String], qs: List[Q], n: usize }\nfn bump(mut p: P) { p.n += 1 }\nfn f(mut p: P) -> usize {\n    var k: usize = 0\n    for y in p.qs[0].ys {\n        p.qs.clear()\n        k += y.len()\n    }\n    k\n}\nfn main() {\n    var p = P { ss: List.new(), qs: List.new(), n: 0 }\n    p.ss.push(\"ssssssssssssssssssssssss\".to_string()); p.ss.push(\"tttttttttttttttttttttttt\".to_string())\n    var q = Q { ys: List.new() }\n    q.ys.push(\"yyyyyyyyyyyyyyyyyyyyyyyy\".to_string())\n    p.qs.push(take q)\n    println(\"{f(mut p)}\")\n}\n", IllegalHole, "f"),
    ]);
}

/// `for v in mut list` over an owned local or a `mut` parameter's list
/// lends the list exclusively around the whole loop; `v` is an alias of
/// that loan (gate 3 b75).
#[test]
fn b75_for_mut_elements() {
    pins(&[
        ("b75_t_break_then_use", "struct F { cfg: usize, name: String }\nfn mk() -> List[F] { var v = List[F].new(); v.push(F { cfg: 0, name: \"a\".to_string() }); v.push(F { cfg: 5, name: \"b\".to_string() }); v }\nfn eat(take v: List[F]) {}\nfn f() -> usize {\n    var fs = mk()\n    for x in mut fs {\n        if x.cfg == 5 { break }\n        x.cfg = 9\n    }\n    fs[0].cfg\n}\nfn main() { const r = f(); println(\"{r}\") }\n", Legal, "f"),
        ("b75_t_enumerated", "struct F { cfg: usize, name: String }\nfn mk() -> List[F] { var v = List[F].new(); v.push(F { cfg: 0, name: \"a\".to_string() }); v.push(F { cfg: 5, name: \"b\".to_string() }); v }\nfn eat(take v: List[F]) {}\nfn f() -> usize {\n    var fs = mk()\n    for (i, x) in mut fs.enumerate() {\n        x.cfg = i\n    }\n    fs[1].cfg\n}\nfn main() { const r = f(); println(\"{r}\") }\n", Legal, "f"),
        ("b75_t_field_list", "struct F { cfg: usize, name: String }\nfn mk() -> List[F] { var v = List[F].new(); v.push(F { cfg: 0, name: \"a\".to_string() }); v.push(F { cfg: 5, name: \"b\".to_string() }); v }\nfn eat(take v: List[F]) {}\nstruct H { fs: List[F] }\nfn f() -> usize {\n    var h = H { fs: mk() }\n    for x in mut h.fs {\n        x.cfg = 4\n    }\n    h.fs[0].cfg\n}\nfn main() { const r = f(); println(\"{r}\") }\n", Legal, "f"),
        ("b75_t_mut_param", "struct F { cfg: usize, name: String }\nfn mk() -> List[F] { var v = List[F].new(); v.push(F { cfg: 0, name: \"a\".to_string() }); v.push(F { cfg: 5, name: \"b\".to_string() }); v }\nfn eat(take v: List[F]) {}\nfn g(mut fs: List[F]) { for x in mut fs { x.cfg = 7 } }\nfn f() -> usize {\n    var fs = mk()\n    g(mut fs)\n    fs[1].cfg\n}\nfn main() { const r = f(); println(\"{r}\") }\n", Legal, "f"),
        ("b75_t_nested_mut", "struct F { cfg: usize, name: String }\nfn mk() -> List[F] { var v = List[F].new(); v.push(F { cfg: 0, name: \"a\".to_string() }); v.push(F { cfg: 5, name: \"b\".to_string() }); v }\nfn eat(take v: List[F]) {}\nfn f() -> usize {\n    var fs = mk()\n    var gs = mk()\n    for x in mut fs {\n        for y in mut gs {\n            y.cfg += x.cfg\n        }\n        x.cfg = 3\n    }\n    fs[0].cfg + gs[1].cfg\n}\nfn main() { const r = f(); println(\"{r}\") }\n", Legal, "f"),
        ("b75_t_replace_string", "struct F { cfg: usize, name: String }\nfn mk() -> List[F] { var v = List[F].new(); v.push(F { cfg: 0, name: \"a\".to_string() }); v.push(F { cfg: 5, name: \"b\".to_string() }); v }\nfn eat(take v: List[F]) {}\nfn f() -> usize {\n    var fs = mk()\n    for x in mut fs {\n        x.name = \"replaced long text\".to_string()\n    }\n    fs[1].name.len()\n}\nfn main() { const r = f(); println(\"{r}\") }\n", Legal, "f"),
        ("b75_t_return_in_loop", "struct F { cfg: usize, name: String }\nfn mk() -> List[F] { var v = List[F].new(); v.push(F { cfg: 0, name: \"a\".to_string() }); v.push(F { cfg: 5, name: \"b\".to_string() }); v }\nfn eat(take v: List[F]) {}\nfn f() -> usize {\n    var fs = mk()\n    for x in mut fs {\n        if x.cfg == 5 { return x.cfg }\n        x.cfg += 2\n    }\n    fs[0].cfg\n}\nfn main() { const r = f(); println(\"{r}\") }\n", Legal, "f"),
        ("b75_l_field_list_other_used", "struct F { cfg: usize, name: String }\nfn mk() -> List[F] { var v = List[F].new(); v.push(F { cfg: 0, name: \"a\".to_string() }); v.push(F { cfg: 5, name: \"b\".to_string() }); v }\nfn eat(take v: List[F]) {}\nstruct H { fs: List[F], n: usize }\nfn f() -> usize {\n    var h = H { fs: mk(), n: 1 }\n    for x in mut h.fs {\n        x.cfg = h.n\n        h.n += 1\n    }\n    h.fs[1].cfg\n}\nfn main() { const r = f(); println(\"{r}\") }\n", LegalPending, "f"),
        ("b75_l_list_cleared_after", "struct F { cfg: usize, name: String }\nfn mk() -> List[F] { var v = List[F].new(); v.push(F { cfg: 0, name: \"a\".to_string() }); v.push(F { cfg: 5, name: \"b\".to_string() }); v }\nfn eat(take v: List[F]) {}\nfn f() -> usize {\n    var fs = mk()\n    var s = \"\".to_string()\n    for x in mut fs {\n        x.name = \"z\".to_string()\n    }\n    fs.clear()\n    fs.len()\n}\nfn main() { const r = f(); println(\"{r}\") }\n", Legal, "f"),
        ("b75_l_move_then_return", "struct F { cfg: usize, name: String }\nfn mk() -> List[F] { var v = List[F].new(); v.push(F { cfg: 0, name: \"a\".to_string() }); v.push(F { cfg: 5, name: \"b\".to_string() }); v }\nfn eat(take v: List[F]) {}\nfn f() -> usize {\n    var fs = mk()\n    for x in mut fs {\n        eat(take fs)\n        return 0\n    }\n    fs.len()\n}\nfn main() { const r = f(); println(\"{r}\") }\n", LegalPending, "f"),
        ("b75_f_nested_same", "struct F { cfg: usize, name: String }\nfn mk() -> List[F] { var v = List[F].new(); v.push(F { cfg: 0, name: \"a\".to_string() }); v.push(F { cfg: 5, name: \"b\".to_string() }); v }\nfn eat(take v: List[F]) {}\nfn f() -> usize {\n    var fs = mk()\n    for x in mut fs {\n        for y in mut fs {\n            y.cfg += 1\n        }\n        x.cfg = 3\n    }\n    fs[0].cfg\n}\nfn main() { const r = f(); println(\"{r}\") }\n", IllegalHole, "f"),
        ("b75_f_read_list_in_body", "struct F { cfg: usize, name: String }\nfn mk() -> List[F] { var v = List[F].new(); v.push(F { cfg: 0, name: \"a\".to_string() }); v.push(F { cfg: 5, name: \"b\".to_string() }); v }\nfn eat(take v: List[F]) {}\nfn f() -> usize {\n    var fs = mk()\n    var n = 0\n    for x in mut fs {\n        n += fs.len()\n        x.cfg = 1\n    }\n    n\n}\nfn main() { const r = f(); println(\"{r}\") }\n", IllegalHole, "f"),
        ("b75_f_whole_used_while_field_lent", "struct F { cfg: usize, name: String }\nfn mk() -> List[F] { var v = List[F].new(); v.push(F { cfg: 0, name: \"a\".to_string() }); v.push(F { cfg: 5, name: \"b\".to_string() }); v }\nfn eat(take v: List[F]) {}\nstruct H { fs: List[F], n: usize }\nfn see(h: H) -> usize { h.n }\nfn f() -> usize {\n    var h = H { fs: mk(), n: 1 }\n    for x in mut h.fs {\n        x.cfg = see(h)\n    }\n    h.fs[1].cfg\n}\nfn main() { const r = f(); println(\"{r}\") }\n", IllegalHole, "f"),
        ("b75_f_item_escapes", "struct F { cfg: usize, name: String }\nfn mk() -> List[F] { var v = List[F].new(); v.push(F { cfg: 0, name: \"a\".to_string() }); v.push(F { cfg: 5, name: \"b\".to_string() }); v }\nfn eat(take v: List[F]) {}\nfn f() -> usize {\n    var fs = mk()\n    var k = 0\n    for x in mut fs {\n        const n = x.name.as_str()\n        fs.clear()\n        k = n.len()\n    }\n    k\n}\nfn main() { const r = f(); println(\"{r}\") }\n", IllegalUnbuilt, "f"),
        ("b75_f_moved_list", "struct F { cfg: usize, name: String }\nfn mk() -> List[F] { var v = List[F].new(); v.push(F { cfg: 0, name: \"a\".to_string() }); v.push(F { cfg: 5, name: \"b\".to_string() }); v }\nfn eat(take v: List[F]) {}\nfn f() -> usize {\n    var fs = mk()\n    eat(take fs)\n    for x in mut fs { x.cfg = 1 }\n    0\n}\nfn main() { const r = f(); println(\"{r}\") }\n", Illegal, "f"),
        ("b75_f_push_in_body", "struct F { cfg: usize, name: String }\nfn mk() -> List[F] { var v = List[F].new(); v.push(F { cfg: 0, name: \"a\".to_string() }); v.push(F { cfg: 5, name: \"b\".to_string() }); v }\nfn eat(take v: List[F]) {}\nfn f() -> usize {\n    var fs = mk()\n    for x in mut fs {\n        fs.push(F { cfg: 1, name: \"c\".to_string() })\n        x.cfg = 1\n    }\n    fs.len()\n}\nfn main() { const r = f(); println(\"{r}\") }\n", Illegal, "f"),
    ]);
}
