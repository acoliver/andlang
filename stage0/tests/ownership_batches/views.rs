//! Views returned by calls and where their loans end.

use super::{pin::Pin::*, pins};

/// Held views end in the arms of the `match` that mentions them last
/// (oc_view.arm_view, oc_bind.end_in_arm, batch 32): an arm that does not use
/// the view ends its hold at its start, one that does at its end, and the
/// last arm releases it. A view used after the statement or declared outside
/// the enclosing loop stays held.
#[test]
fn view_ends_in_match_arms() {
    pins(&[
        ("b32_t_view_match_arm_returns_add", "enum K { L(i64), F(i64, i64), S(String), N }\nstruct E { kind: K, n: i64 }\nstruct P { es: List[E], pos: usize }\nimpl P {\n    fn get(self) -> ref E { self.es[self.pos] }\n    fn add(mut self, n: i64) -> i64 { self.pos += 1; n }\n    fn f(mut self) -> i64 {\n        const x = self.get()\n        const k = match x.kind {\n            .L(l) => l,\n            _ => return self.add(0),\n        }\n        k\n    }\n}\nfn main() {}\n", Legal, "P.f"),
        ("b32_f_view_if_chain_copy_add_not_yet", "enum K { L(i64), F(i64, i64), S(String), N }\nstruct E { kind: K, n: i64 }\nstruct P { es: List[E], pos: usize }\nimpl P {\n    fn get(self) -> ref E { self.es[self.pos] }\n    fn add(mut self, n: i64) -> i64 { self.pos += 1; n }\n    fn f(mut self) -> i64 {\n        const x = self.get()\n        if x.kind is .F(a, _) && a > 1 {\n            return self.add(a)\n        }\n        0\n    }\n}\nfn main() {}\n", LegalPending, "P.f"),
        ("b32_f_view_binding_used_after_add", "enum K { L(i64), F(i64, i64), S(String), N }\nstruct E { kind: K, n: i64 }\nstruct P { es: List[E], pos: usize }\nimpl P {\n    fn get(self) -> ref E { self.es[self.pos] }\n    fn add(mut self, n: i64) -> i64 { self.pos += 1; n }\n    fn f(mut self) -> i64 {\n        const x = self.get()\n        const k = match x.kind {\n            .S(s) => {\n                self.add(0)\n                s.len() as! i64\n            },\n            _ => 0,\n        }\n        k\n    }\n}\nfn main() {}\n", IllegalHole, "P.f"),
        ("b32_f_view_used_after_match", "enum K { L(i64), F(i64, i64), S(String), N }\nstruct E { kind: K, n: i64 }\nstruct P { es: List[E], pos: usize }\nimpl P {\n    fn get(self) -> ref E { self.es[self.pos] }\n    fn add(mut self, n: i64) -> i64 { self.pos += 1; n }\n    fn f(mut self) -> i64 {\n        const x = self.get()\n        const k = match x.kind {\n            .L(l) => l,\n            _ => self.add(0),\n        }\n        k + x.n\n    }\n}\nfn main() {}\n", Illegal, "P.f"),
        ("b32_r_view_match_in_loop", "enum K { L(i64), F(i64, i64), S(String), N }\nstruct E { kind: K, n: i64 }\nstruct P { es: List[E], pos: usize }\nimpl P {\n    fn get(self) -> ref E { self.es[self.pos] }\n    fn add(mut self, n: i64) -> i64 { self.pos += 1; n }\n    fn f(mut self) -> i64 {\n        const x = self.get()\n        var t = 0\n        for _ in 0..3 {\n            t += match x.kind {\n                .L(l) => l,\n                _ => self.add(0),\n            }\n        }\n        t\n    }\n}\nfn main() {}\n", Illegal, "P.f"),
        ("b32_t_view_if_not_used_after", "enum K { L(i64), F(i64, i64), S(String), N }\nstruct E { kind: K, n: i64 }\nstruct P { es: List[E], pos: usize }\nimpl P {\n    fn get(self) -> ref E { self.es[self.pos] }\n    fn add(mut self, n: i64) -> i64 { self.pos += 1; n }\n    fn f(mut self) -> i64 {\n        const x = self.get()\n        if x.n > 0 {\n            const _ = self.add(1)\n        }\n        0\n    }\n}\nfn main() {}\n", Legal, "P.f"),
    ]);
}

/// Forwarding a trusted library view from an indexed parameter place
/// (`self.files[i].items.get(e)`, oc_leaf.forwarded, batch 38) returns a view
/// of the enclosing parameter.
#[test]
fn forwarded_view_from_indexed_param() {
    pins(&[
        ("b38_t_forward_indexed_arena", "struct Item { name: String }\nstruct File { items: Arena[Item] }\nstruct S { files: List[File] }\nimpl S { fn f(self, file: usize, id: Id[Item]) -> ref Item { self.files[file].items.get(id) } }\nfn main() {}\n", Legal, "S.f"),
        ("b38_t_forward_indexed_move_index", "struct Item { name: String }\nstruct File { items: Arena[Item] }\nstruct S { files: List[File] }\nfn consume(take x: String) -> usize { x.len() }\nimpl S { fn f(self, take k: String, id: Id[Item]) -> ref Item { self.files[consume(take k)].items.get(id) } }\nfn main() {}\n", Legal, "S.f"),
    ]);
}

/// `view_call() is .Pat` with no bindings (oc_leaf.copied_test, batch 42)
/// tests a non-copy returned view through its loan without moving out of it;
/// a test of a field of the view is refused (E0530 in the checker).
#[test]
fn is_test_of_returned_view() {
    pins(&[
        ("b42_t_noncopy_view_is_test", "enum T { A(String), B(i64) }\nstruct S { items: Arena[T] }\nimpl S {\n    fn f(self, id: Id[T]) -> bool {\n        self.items.get(id) is .A(_)\n    }\n}\nfn main() { const s = S { items: Arena.new() }; println(\"{s.items.len()}\") }\n", Legal, "S.f"),
        ("b42_r_noncopy_view_field_is_test", "enum E { A(String), B }\nstruct Q { e: E }\nstruct S { q: Q }\nimpl S {\n    fn getq(self) -> ref Q { self.q }\n    fn f(self) -> bool { self.getq().e is .B }\n}\nfn main() { const s = S { q: Q { e: E.B } }; println(\"{s.f()}\") }\n", IllegalUnbuilt, "S.f"),
    ]);
}

/// A view call borrowing a still `ref` slot (oc_view.still_slot, batch 44)
/// whose lexical depth encloses the new view is not refused as borrowing a
/// temporary.
#[test]
fn view_call_from_still_ref() {
    pins(&[
        ("b44_t_view_call_from_still_ref", "enum K { A(String), B }\nstruct Item { k: K }\nfn tag_name(k: K) -> str { match k { .A(_) => \"a\", .B => \"b\" } }\nstruct S { items: Arena[Item] }\nimpl S {\n    fn f(self, id: Id[Item]) -> usize {\n        ref x = self.items.get(id)\n        const name = tag_name(x.k)\n        name.len()\n    }\n}\nfn main() { const s = S { items: Arena.new() }; println(\"{s.items.len()}\") }\n", Legal, "S.f"),
    ]);
}

/// Functions returning a shared slice `[T]` (og_types.mir_result,
/// oc_view.give_slice, batch 44) return slices of shared parameters, and a
/// returned-slice argument is held until the call ends; a slice of a local is
/// refused.
#[test]
fn returned_shared_slice() {
    pins(&[
        ("b44_t_return_slice_and_pass", "struct S { xs: List[i64] }\nfn view_slice(s: S) -> [i64] { s.xs[..] }\nfn count(xs: [i64]) -> usize { xs.len() }\nimpl S {\n    fn f(self) -> usize { count(view_slice(self)) }\n}\nfn main() { const s = S { xs: List.new() }; println(\"{s.f()}\") }\n", Legal, "S.f"),
        ("b44_f_return_slice_mutated_arg", "struct S { xs: List[i64] }\nfn view_slice(s: S) -> [i64] { s.xs[..] }\nimpl S {\n    fn f(mut self) -> usize {\n        const sl = view_slice(self)\n        self.xs.clear()\n        sl.len()\n    }\n}\nfn main() { var s = S { xs: List.new() }; println(\"{s.f()}\") }\n", IllegalHole, "S.f"),
        ("b44_r_return_slice_of_local", "struct S { n: i64 }\nimpl S {\n    fn f(self) -> [i64] {\n        const xs = List[i64].new()\n        xs[..]\n    }\n}\nfn main() { const s = S { n: 0 }; println(\"{s.n}\") }\n", IllegalUnbuilt, "S.f"),
    ]);
}

/// Lending an element (list, array or box leaf) to a graph function that
/// returns a shared leaf view (`str`, `[T]`, `ref` scalar; oc_elem.adapted,
/// batch 45) adapts the parameter to the leaf; the whole list stays borrowed
/// while the view lives.
#[test]
fn element_lent_to_leaf_view_call() {
    pins(&[
        ("b45_t_elem_lent_to_str_view", "struct Tok { s: String }\nfn text_of(t: Tok) -> str { t.s.as_str() }\nstruct S { toks: List[Tok] }\nimpl S {\n    fn f(self, i: usize) -> usize {\n        const p = text_of(self.toks[i])\n        p.len()\n    }\n}\nfn main() { const s = S { toks: List.new() }; println(\"{s.toks.len()}\") }\n", Legal, "S.f"),
        ("b45_f_elem_lent_to_str_view_mutated", "struct Tok { s: String }\nfn text_of(t: Tok) -> str { t.s.as_str() }\nstruct S { toks: List[Tok] }\nimpl S {\n    fn f(mut self, i: usize) -> usize {\n        const p = text_of(self.toks[i])\n        self.toks.clear()\n        p.len()\n    }\n}\nfn main() { var s = S { toks: List.new() }; println(\"{s.toks.len()}\") }\n", IllegalHole, "S.f"),
    ]);
}

/// A view call whose arguments hold loans stays refused (oc_build.view_part).
/// Batch 45 accepted it, which made oracle `og_copy_view_bad` UNSAFE; the
/// refusal was restored in 62bbbd89.
#[test]
fn view_call_with_held_arguments_refused() {
    pins(&[
        ("b45_r_view_part_held_arg", "struct Item { n: i64 }\nstruct File { items: Arena[Item] }\nstruct S { files: List[File], idx: usize }\nimpl S {\n    fn pick(self, id: Id[Item]) -> Id[Item] { id }\n    fn f(self, i: usize, id: Id[Item]) -> i64 {\n        self.files[i].items.get(self.pick(id)).n\n    }\n}\nfn main() { const s = S { files: List.new(), idx: 0 }; println(\"{s.files.len()}\") }\n", LegalPending, "S.f"),
        ("b45_r_view_part_held_arg_mutates_origin", "struct Item { n: i64 }\nstruct File { items: Arena[Item] }\nstruct S { files: List[File], idx: usize }\nimpl S {\n    fn bump(mut self, id: Id[Item]) -> Id[Item] { self.files.clear(); id }\n    fn f(mut self, i: usize, id: Id[Item]) -> i64 {\n        self.files[i].items.get(self.bump(id)).n\n    }\n}\nfn main() { var s = S { files: List.new(), idx: 0 }; println(\"{s.files.len()}\") }\n", IllegalUnbuiltHole, "S.f"),
    ]);
}

/// `const u: ref T = &p`, as `Box.get()` lowers to `addrof (p.*)`
/// (oc_match.bind_addr, batch 39), aliases `p`, so a write to `p` while `u`
/// lives is rejected; `Box.get().field` reads `p.f` directly.
#[test]
fn box_get_address_alias() {
    pins(&[
        ("b39_t_box_get_is", "enum E { A(i64), B }\nstruct S { r: Box[E] }\nimpl S { fn f(self) -> bool { self.r.get() is .A(_) } }\nfn main() { const s = S { r: Box.new(E.A(1)) }; println(\"{s.f()}\") }\n", Legal, "S.f"),
        ("b39_t_box_get_field", "struct Inner { n: i64 }\nstruct S { r: Box[Inner] }\nimpl S { fn f(self) -> i64 { self.r.get().n } }\nfn main() { const s = S { r: Box.new(Inner { n: 7 }) }; println(\"{s.f()}\") }\n", Legal, "S.f"),
        ("b39_f_box_get_mutated_while_live", "struct Inner { n: i64 }\nstruct S { r: Box[Inner] }\nimpl S {\n    fn f(mut self) -> i64 {\n        ref x = self.r.get()\n        self.r = Box.new(Inner { n: 2 })\n        x.n\n    }\n}\nfn main() { var s = S { r: Box.new(Inner { n: 1 }) }; println(\"{s.f()}\") }\n", Illegal, "S.f"),
        ("b39_f_box_local_mutated_while_live", "struct Inner { n: i64 }\nstruct S { n: i64 }\nimpl S {\n    fn f(self) -> i64 {\n        var b = Box.new(Inner { n: 1 })\n        ref x = b.get()\n        b = Box.new(Inner { n: 2 })\n        x.n\n    }\n}\nfn main() { const s = S { n: 0 }; println(\"{s.f()}\") }\n", Illegal, "S.f"),
    ]);
}

/// `const u = if c { y } else { z }` where each branch is only a tail that
/// is a still `ref` (oc_still.still_if, batch 50): a call whose borrowed
/// arguments all stand still, or `&p` of a part of a parameter lent
/// shared. Either way `u` views what cannot change during the call, so it
/// is one still slot the branch taken fills, as for a still call. A branch
/// viewing a local or a `mut` parameter, one with statements, and
/// returning the view stay refused.
#[test]
fn still_view_of_either_branch() {
    pins(&[
        ("b50_t_if_of_still_call_or_param", "enum Pat { Deref(usize), Wild, Lit(String) }\nstruct Pats { xs: List[Pat] }\nimpl Pats { fn get(self, i: usize) -> ref Pat { self.xs[i] } }\nstruct Body { pats: Pats }\nfn refutable(p: Pat) -> bool { p is .Lit(_) }\nfn mk() -> Body { var b = Body { pats: Pats { xs: List.new() } }; b.pats.xs.push(Pat.Lit(\"abc\".to_string())); b }\nfn t(b: Body, p: Pat) -> bool { const q = if p is .Deref(d) { b.pats.get(d) } else { p }; if !refutable(q) { return false }; q is .Lit(_) }\nfn main() { var b = mk(); println(\"{t(b, Pat.Deref(0))} {t(b, Pat.Wild)}\") }\n", Legal, "t"),
        ("b50_t_still_if_read_in_loop", "enum Pat { Deref(usize), Wild, Lit(String) }\nstruct Pats { xs: List[Pat] }\nimpl Pats { fn get(self, i: usize) -> ref Pat { self.xs[i] } }\nstruct Body { pats: Pats }\nfn refutable(p: Pat) -> bool { p is .Lit(_) }\nfn mk() -> Body { var b = Body { pats: Pats { xs: List.new() } }; b.pats.xs.push(Pat.Lit(\"abc\".to_string())); b }\nfn t(b: Body, p: Pat) -> bool { var n: usize = 0; const q = if p is .Deref(d) { b.pats.get(d) } else { p }; for _ in 0..3 { if refutable(q) { n += 1 } }; n == 3 }\nfn main() { var b = mk(); println(\"{t(b, Pat.Deref(0))} {t(b, Pat.Wild)}\") }\n", Legal, "t"),
        ("b50_t_still_if_matched", "enum Pat { Deref(usize), Wild, Lit(String) }\nstruct Pats { xs: List[Pat] }\nimpl Pats { fn get(self, i: usize) -> ref Pat { self.xs[i] } }\nstruct Body { pats: Pats }\nfn refutable(p: Pat) -> bool { p is .Lit(_) }\nfn mk() -> Body { var b = Body { pats: Pats { xs: List.new() } }; b.pats.xs.push(Pat.Lit(\"abc\".to_string())); b }\nfn t(b: Body, p: Pat) -> bool { const q = if p is .Deref(d) { b.pats.get(d) } else { p }; match q { .Lit(s) => s.len() == 3, _ => false } }\nfn main() { var b = mk(); println(\"{t(b, Pat.Deref(0))} {t(b, Pat.Wild)}\") }\n", Legal, "t"),
        ("b50_t_still_if_lent", "enum Pat { Deref(usize), Wild, Lit(String) }\nstruct Pats { xs: List[Pat] }\nimpl Pats { fn get(self, i: usize) -> ref Pat { self.xs[i] } }\nstruct Body { pats: Pats }\nfn refutable(p: Pat) -> bool { p is .Lit(_) }\nfn mk() -> Body { var b = Body { pats: Pats { xs: List.new() } }; b.pats.xs.push(Pat.Lit(\"abc\".to_string())); b }\nfn t(b: Body, p: Pat) -> bool { const q = if p is .Deref(d) { b.pats.get(d) } else { p }; const s = take_pat(q); s }\nfn take_pat(p: Pat) -> bool { p is .Wild }\nfn main() { var b = mk(); println(\"{t(b, Pat.Deref(0))} {t(b, Pat.Wild)}\") }\n", Legal, "t"),
        ("b50_r_branch_views_local", "enum Pat { Deref(usize), Wild, Lit(String) }\nstruct Pats { xs: List[Pat] }\nimpl Pats { fn get(self, i: usize) -> ref Pat { self.xs[i] } }\nstruct Body { pats: Pats }\nfn refutable(p: Pat) -> bool { p is .Lit(_) }\nfn mk() -> Body { var b = Body { pats: Pats { xs: List.new() } }; b.pats.xs.push(Pat.Lit(\"abc\".to_string())); b }\nfn t(b: Body, p: Pat) -> bool { var loc = mk(); const q = if p is .Deref(d) { loc.pats.get(d) } else { p }; loc.pats.xs.clear(); refutable(q) }\nfn main() { var b = mk(); println(\"{t(b, Pat.Deref(0))} {t(b, Pat.Wild)}\") }\n", LegalPending, "t"),
        ("b50_r_branch_views_mut_param", "enum Pat { Deref(usize), Wild, Lit(String) }\nstruct Pats { xs: List[Pat] }\nimpl Pats { fn get(self, i: usize) -> ref Pat { self.xs[i] } }\nstruct Body { pats: Pats }\nfn refutable(p: Pat) -> bool { p is .Lit(_) }\nfn mk() -> Body { var b = Body { pats: Pats { xs: List.new() } }; b.pats.xs.push(Pat.Lit(\"abc\".to_string())); b }\nfn t(b: Body, p: Pat) -> bool { var m = mk(); return u(mut m, p) }\nfn u(mut m: Body, p: Pat) -> bool { const q = if p is .Deref(d) { m.pats.get(d) } else { p }; m.pats.xs.clear(); refutable(q) }\nfn main() { var b = mk(); println(\"{t(b, Pat.Deref(0))} {t(b, Pat.Wild)}\") }\n", LegalPending, "u"),
        ("b50_r_branch_with_statements", "enum Pat { Deref(usize), Wild, Lit(String) }\nstruct Pats { xs: List[Pat] }\nimpl Pats { fn get(self, i: usize) -> ref Pat { self.xs[i] } }\nstruct Body { pats: Pats }\nfn refutable(p: Pat) -> bool { p is .Lit(_) }\nfn mk() -> Body { var b = Body { pats: Pats { xs: List.new() } }; b.pats.xs.push(Pat.Lit(\"abc\".to_string())); b }\nfn t(b: Body, p: Pat) -> bool { const q = if p is .Deref(d) { const k = d; b.pats.get(k) } else { p }; refutable(q) }\nfn main() { var b = mk(); println(\"{t(b, Pat.Deref(0))} {t(b, Pat.Wild)}\") }\n", LegalPending, "t"),
        ("b50_r_still_if_returned", "enum Pat { Deref(usize), Wild, Lit(String) }\nstruct Pats { xs: List[Pat] }\nimpl Pats { fn get(self, i: usize) -> ref Pat { self.xs[i] } }\nstruct Body { pats: Pats }\nfn refutable(p: Pat) -> bool { p is .Lit(_) }\nfn mk() -> Body { var b = Body { pats: Pats { xs: List.new() } }; b.pats.xs.push(Pat.Lit(\"abc\".to_string())); b }\nfn t(b: Body, p: Pat) -> bool { refutable(pick(b, p)) }\nfn pick(b: Body, p: Pat) -> ref Pat { const q = if p is .Deref(d) { b.pats.get(d) } else { p }; q }\nfn main() { var b = mk(); println(\"{t(b, Pat.Deref(0))} {t(b, Pat.Wild)}\") }\n", LegalPending, "pick"),
        ("b50_r_branch_views_reassigned_local", "enum Pat { Deref(usize), Wild, Lit(String) }\nstruct Pats { xs: List[Pat] }\nimpl Pats { fn get(self, i: usize) -> ref Pat { self.xs[i] } }\nstruct Body { pats: Pats }\nfn refutable(p: Pat) -> bool { p is .Lit(_) }\nfn mk() -> Body { var b = Body { pats: Pats { xs: List.new() } }; b.pats.xs.push(Pat.Lit(\"abc\".to_string())); b }\nfn t(b: Body, p: Pat) -> bool { var loc = mk(); const q = if p is .Deref(d) { b.pats.get(d) } else { loc.pats.get(0) }; loc = mk(); refutable(q) }\nfn main() { var b = mk(); println(\"{t(b, Pat.Deref(0))} {t(b, Pat.Wild)}\") }\n", IllegalUnbuilt, "t"),
    ]);
}

/// An element of a slice a call returned is read through the call's
/// loan, the slice whole (batch 67): the loan must still be held where the
/// element is read, so a write of what the slice views before that read is
/// rejected, and one after its last read is not. A view a call returns of
/// a `mut` parameter is refused as a whole program, so those rows pin the
/// function's own fate.
#[test]
fn element_of_a_returned_slice() {
    pins(&[
        ("b67_t_elem_of_returned_slice", "enum V { Agg(List[V]), Int(i64) }\nfn members(v: V) -> [V] {\n    match v {\n        .Agg(items) => items[..],\n        _ => panic(\"not an aggregate\"),\n    }\n}\nfn val(v: V) -> i64 { if v is .Int(n) { n } else { 0 } }\nfn see(s: String) -> usize { s.len() }\nfn wipe(mut xs: List[String]) -> usize { xs.clear(); 0 }\nfn f(v: V, mut xs: List[String]) -> i64 {\n    const items = members(v)\n    val(items[1]) + val(items[0])\n}\nfn main() {\n    var inner = List[V].new()\n    inner.push(V.Int(7))\n    inner.push(V.Int(9))\n    const v = V.Agg(inner)\n    var xs = List[String].new()\n    xs.push(\"hello\".to_string())\n    println(\"{f(v, mut xs)}\")\n}\n", Legal, "f"),
        ("b67_t_recursive_part", "enum V { Agg(List[V]), Int(i64) }\nfn members(v: V) -> [V] {\n    match v {\n        .Agg(items) => items[..],\n        _ => panic(\"not an aggregate\"),\n    }\n}\nfn val(v: V) -> i64 { if v is .Int(n) { n } else { 0 } }\nfn see(s: String) -> usize { s.len() }\nfn wipe(mut xs: List[String]) -> usize { xs.clear(); 0 }\nfn part(v: V, k: usize) -> i64 {\n    if k == 0 { return val(v) }\n    const items = members(v)\n    part(items[k % items.len()], k - 1)\n}\nfn f(v: V, mut xs: List[String]) -> i64 {\n    part(v, 1)\n}\nfn main() {\n    var inner = List[V].new()\n    inner.push(V.Int(7))\n    inner.push(V.Int(9))\n    const v = V.Agg(inner)\n    var xs = List[String].new()\n    xs.push(\"hello\".to_string())\n    println(\"{f(v, mut xs)}\")\n}\n", Legal, "part"),
        ("b67_t_elem_then_write_other", "enum V { Agg(List[V]), Int(i64) }\nfn members(v: V) -> [V] {\n    match v {\n        .Agg(items) => items[..],\n        _ => panic(\"not an aggregate\"),\n    }\n}\nfn val(v: V) -> i64 { if v is .Int(n) { n } else { 0 } }\nfn see(s: String) -> usize { s.len() }\nfn wipe(mut xs: List[String]) -> usize { xs.clear(); 0 }\nfn f(v: V, mut xs: List[String]) -> i64 {\n    const items = members(v)\n    const n = val(items[0])\n    wipe(mut xs)\n    n\n}\nfn main() {\n    var inner = List[V].new()\n    inner.push(V.Int(7))\n    inner.push(V.Int(9))\n    const v = V.Agg(inner)\n    var xs = List[String].new()\n    xs.push(\"hello\".to_string())\n    println(\"{f(v, mut xs)}\")\n}\n", Legal, "f"),
        ("b67_r_mut_slice_elem_then_wipe", "enum V { Agg(List[V]), Int(i64) }\nfn members(v: V) -> [V] {\n    match v {\n        .Agg(items) => items[..],\n        _ => panic(\"not an aggregate\"),\n    }\n}\nfn val(v: V) -> i64 { if v is .Int(n) { n } else { 0 } }\nfn kids(mut xs: List[String]) -> [String] { xs[..] }\nfn see(s: String) -> usize { s.len() }\nfn wipe(mut xs: List[String]) -> usize { xs.clear(); 0 }\nfn f(v: V, mut xs: List[String]) -> i64 {\n    const ks = kids(mut xs)\n    const a = ks[0].clone()\n    wipe(mut xs)\n    see(ks[0]) as! i64\n}\nfn main() {\n    var inner = List[V].new()\n    inner.push(V.Int(7))\n    inner.push(V.Int(9))\n    const v = V.Agg(inner)\n    var xs = List[String].new()\n    xs.push(\"hello\".to_string())\n    println(\"{f(v, mut xs)}\")\n}\n", IllegalUnbuilt, "f"),
        ("b67_r_mut_slice_elem_dead_then_wipe", "enum V { Agg(List[V]), Int(i64) }\nfn members(v: V) -> [V] {\n    match v {\n        .Agg(items) => items[..],\n        _ => panic(\"not an aggregate\"),\n    }\n}\nfn val(v: V) -> i64 { if v is .Int(n) { n } else { 0 } }\nfn kids(mut xs: List[String]) -> [String] { xs[..] }\nfn see(s: String) -> usize { s.len() }\nfn wipe(mut xs: List[String]) -> usize { xs.clear(); 0 }\nfn f(v: V, mut xs: List[String]) -> i64 {\n    const ks = kids(mut xs)\n    const n = see(ks[0])\n    wipe(mut xs)\n    n as! i64\n}\nfn main() {\n    var inner = List[V].new()\n    inner.push(V.Int(7))\n    inner.push(V.Int(9))\n    const v = V.Agg(inner)\n    var xs = List[String].new()\n    xs.push(\"hello\".to_string())\n    println(\"{f(v, mut xs)}\")\n}\n", LegalPending, "f"),
        ("b67_r_wipe_while_slice_live", "enum V { Agg(List[V]), Int(i64) }\nfn members(v: V) -> [V] {\n    match v {\n        .Agg(items) => items[..],\n        _ => panic(\"not an aggregate\"),\n    }\n}\nfn val(v: V) -> i64 { if v is .Int(n) { n } else { 0 } }\nfn kids(mut xs: List[String]) -> [String] { xs[..] }\nfn see(s: String) -> usize { s.len() }\nfn wipe(mut xs: List[String]) -> usize { xs.clear(); 0 }\nfn f(v: V, mut xs: List[String]) -> i64 {\n    const ks = kids(mut xs)\n    const n = wipe(mut xs)\n    see(ks[0]) as! i64 + n as! i64\n}\nfn main() {\n    var inner = List[V].new()\n    inner.push(V.Int(7))\n    inner.push(V.Int(9))\n    const v = V.Agg(inner)\n    var xs = List[String].new()\n    xs.push(\"hello\".to_string())\n    println(\"{f(v, mut xs)}\")\n}\n", IllegalUnbuilt, "f"),
    ]);
}

/// A `str`, slice or `ref` local bound to a view a call returns is a
/// name on the whole argument the view derives from ([own.ref.return]),
/// which liveness ends after the local's last use (gate 3 S5).
#[test]
fn s5_named_results() {
    pins(&[
        ("s5_t_two_results_first_ends", "fn head(s: str) -> str { s[0..1] }\nfn mk(t: str) -> String { t.to_string() }\nfn f() -> usize {\n    var a = mk(\"xyz\")\n    var b = mk(\"pqr\")\n    const x = head(a.as_str())\n    const y = head(b.as_str())\n    const n = x.len()\n    a.push_str(\"more\")\n    n + y.len() + a.len()\n}\nfn main() { println(\"{f()}\") }\n", Legal, "f"),
        ("s5_t_two_results_second_ends", "fn head(s: str) -> str { s[0..1] }\nfn mk(t: str) -> String { t.to_string() }\nfn f() -> usize {\n    var a = mk(\"xyz\")\n    var b = mk(\"pqr\")\n    const x = head(a.as_str())\n    const y = head(b.as_str())\n    const n = y.len()\n    b.push_str(\"more\")\n    n + x.len() + b.len()\n}\nfn main() { println(\"{f()}\") }\n", Legal, "f"),
        ("s5_t_alias_ends_before_write", "fn head(s: str) -> str { s[0..1] }\nfn mk(t: str) -> String { t.to_string() }\nfn f() -> usize {\n    var a = mk(\"xyz\")\n    const x = head(a.as_str())\n    const z = x\n    const n = z.len()\n    a.clear()\n    n\n}\nfn main() { println(\"{f()}\") }\n", Legal, "f"),
        ("s5_t_use_on_early_exit", "fn head(s: str) -> str { s[0..1] }\nfn mk(t: str) -> String { t.to_string() }\nfn f(c: bool) -> usize {\n    var a = mk(\"xyz\")\n    const x = head(a.as_str())\n    if c {\n        return x.len()\n    }\n    a.push_str(\"q\")\n    a.len()\n}\nfn main() { println(\"{f(true)}\") }\n", Legal, "f"),
        ("s5_t_arena_ref_ends_before_add", "fn first(s: str) -> str { s[0..1] }\nstruct E { name: String, n: usize }\nstruct G { es: Arena[E], stamp: u64, log: List[String] }\nfn mkg() -> (G, Id[E]) { var es = Arena[E].new(); const id = es.add(E { name: \"abc\".to_string(), n: 2 }); (G { es, stamp: 0, log: List.new() }, id) }\nimpl G {\n    fn f(mut self, id: Id[E]) -> usize {\n        ref x = self.es.get(id)\n        const n = x.name.len()\n        const _ = self.es.add(E { name: \"z\".to_string(), n: 0 })\n        n\n    }\n}\nfn main() {\n    var (g, id) = mkg()\n    const r = g.f(id)\n    println(\"{r}\")\n}\n", Legal, "G.f"),
        ("s5_t_arena_ref_per_iteration", "fn first(s: str) -> str { s[0..1] }\nstruct E { name: String, n: usize }\nstruct G { es: Arena[E], stamp: u64, log: List[String] }\nfn mkg() -> (G, Id[E]) { var es = Arena[E].new(); const id = es.add(E { name: \"abc\".to_string(), n: 2 }); (G { es, stamp: 0, log: List.new() }, id) }\nimpl G {\n    fn f(mut self, id: Id[E]) -> usize {\n        var t = 0\n        for _ in 0..3 {\n            ref x = self.es.get(id)\n            t += x.n\n            const _ = self.es.add(E { name: \"z\".to_string(), n: 0 })\n        }\n        t\n    }\n}\nfn main() {\n    var (g, id) = mkg()\n    const r = g.f(id)\n    println(\"{r}\")\n}\n", Legal, "G.f"),
        ("s5_t_arena_ref_sibling_written", "fn first(s: str) -> str { s[0..1] }\nstruct E { name: String, n: usize }\nstruct G { es: Arena[E], stamp: u64, log: List[String] }\nfn mkg() -> (G, Id[E]) { var es = Arena[E].new(); const id = es.add(E { name: \"abc\".to_string(), n: 2 }); (G { es, stamp: 0, log: List.new() }, id) }\nimpl G {\n    fn f(mut self, id: Id[E]) -> usize {\n        ref x = self.es.get(id)\n        self.log.push(\"q\".to_string())\n        self.stamp += 1\n        x.name.len()\n    }\n}\nfn main() {\n    var (g, id) = mkg()\n    const r = g.f(id)\n    println(\"{r}\")\n}\n", Legal, "G.f"),
        ("s5_l_arena_ref_destructured", "enum K { Clo(List[(u32, bool)]), Other }\nstruct E { kind: K, n: usize }\nstruct B { exprs: Arena[E] }\nstruct G { body: B, frozen: List[u32] }\nimpl G {\n    fn freeze(mut self, e: Id[E]) {\n        var caps = List[u32].new()\n        ref x = self.body.exprs.get(e)\n        if x.kind is .Clo(cs) {\n            for (c, _) in cs {\n                caps.push(c)\n            }\n        }\n        for c in caps {\n            self.frozen.push(c)\n        }\n    }\n    fn freeze2(mut self, e: Id[E]) {\n        var caps = List[u32].new()\n        ref x = self.body.exprs.get(e)\n        if x.kind is .Clo(cs) {\n            for (c, _) in cs {\n                caps.push(c)\n            }\n        }\n        self.frozen.push(caps.len() as! u32)\n    }\n}\nfn main() {\n    var l = List[(u32, bool)].new()\n    l.push((3, true))\n    var es = Arena[E].new()\n    const id = es.add(E { kind: K.Clo(l), n: 1 })\n    var g = G { body: B { exprs: es }, frozen: List.new() }\n    g.freeze(id)\n    g.freeze2(id)\n    println(\"{g.frozen.len()}\")\n}\n", LegalPending, "G.freeze"),
        ("s5_f_write_before_last_read", "fn head(s: str) -> str { s[0..1] }\nfn mk(t: str) -> String { t.to_string() }\nfn f() -> usize {\n    var a = mk(\"xyz\")\n    var b = mk(\"pqr\")\n    const x = head(a.as_str())\n    const y = head(b.as_str())\n    a.push_str(\"more more more more more more\")\n    x.len() + y.len()\n}\nfn main() { println(\"{f()}\") }\n", Illegal, "f"),
        ("s5_f_write_on_early_exit", "fn head(s: str) -> str { s[0..1] }\nfn mk(t: str) -> String { t.to_string() }\nfn f(c: bool) -> usize {\n    var a = mk(\"xyz\")\n    const x = head(a.as_str())\n    if c {\n        a.clear()\n        return 0\n    }\n    a.push_str(\"q\")\n    x.len()\n}\nfn main() { println(\"{f(true)}\") }\n", Illegal, "f"),
        ("s5_f_write_in_loop_while_used", "fn head(s: str) -> str { s[0..1] }\nfn mk(t: str) -> String { t.to_string() }\nfn f() -> usize {\n    var a = mk(\"xyz\")\n    var n = 0\n    const x = head(a.as_str())\n    for i in 0..3 {\n        n += x.len()\n        a.push_str(\"abcdefghijklmnopqrstuvwxyz\")\n    }\n    n\n}\nfn main() { println(\"{f()}\") }\n", Illegal, "f"),
        ("s5_f_defer_reads_after_write", "fn head(s: str) -> str { s[0..1] }\nfn mk(t: str) -> String { t.to_string() }\nfn f() -> usize {\n    var a = mk(\"xyz\")\n    const x = head(a.as_str())\n    defer { println(\"{x}\") }\n    a.clear()\n    0\n}\nfn main() { println(\"{f()}\") }\n", Illegal, "f"),
        ("s5_f_origin_lent_mut", "fn head(s: str) -> str { s[0..1] }\nfn mk(t: str) -> String { t.to_string() }\nfn grow(mut s: String) { s.push_str(\"abcdefghijklmnopqrstuvwxyz0123456789\") }\nfn f() -> usize {\n    var a = mk(\"xyz\")\n    const x = head(a.as_str())\n    grow(mut a)\n    x.len()\n}\nfn main() { println(\"{f()}\") }\n", Illegal, "f"),
        ("s5_f_origin_moved", "fn head(s: str) -> str { s[0..1] }\nfn mk(t: str) -> String { t.to_string() }\nfn eat(take s: String) {}\nfn f() -> usize {\n    var a = mk(\"xyz\")\n    const x = head(a.as_str())\n    eat(take a)\n    x.len()\n}\nfn main() { println(\"{f()}\") }\n", Illegal, "f"),
        ("s5_f_alias_used_after_write", "fn head(s: str) -> str { s[0..1] }\nfn mk(t: str) -> String { t.to_string() }\nfn f() -> usize {\n    var a = mk(\"xyz\")\n    const x = head(a.as_str())\n    const z = x\n    a.clear()\n    z.len()\n}\nfn main() { println(\"{f()}\") }\n", Illegal, "f"),
        ("s5_f_arena_ref_across_add", "fn first(s: str) -> str { s[0..1] }\nstruct E { name: String, n: usize }\nstruct G { es: Arena[E], stamp: u64, log: List[String] }\nfn mkg() -> (G, Id[E]) { var es = Arena[E].new(); const id = es.add(E { name: \"abc\".to_string(), n: 2 }); (G { es, stamp: 0, log: List.new() }, id) }\nimpl G {\n    fn f(mut self, id: Id[E]) -> usize {\n        ref x = self.es.get(id)\n        const _ = self.es.add(E { name: \"z\".to_string(), n: 0 })\n        x.name.len()\n    }\n}\nfn main() {\n    var (g, id) = mkg()\n    const r = g.f(id)\n    println(\"{r}\")\n}\n", IllegalHole, "G.f"),
        ("s5_f_arena_ref_across_loop_add", "fn first(s: str) -> str { s[0..1] }\nstruct E { name: String, n: usize }\nstruct G { es: Arena[E], stamp: u64, log: List[String] }\nfn mkg() -> (G, Id[E]) { var es = Arena[E].new(); const id = es.add(E { name: \"abc\".to_string(), n: 2 }); (G { es, stamp: 0, log: List.new() }, id) }\nimpl G {\n    fn f(mut self, id: Id[E]) -> usize {\n        var t = 0\n        ref x = self.es.get(id)\n        for _ in 0..3 {\n            t += x.n\n            const _ = self.es.add(E { name: \"z\".to_string(), n: 0 })\n        }\n        t\n    }\n}\nfn main() {\n    var (g, id) = mkg()\n    const r = g.f(id)\n    println(\"{r}\")\n}\n", IllegalHole, "G.f"),
        ("s5_f_arena_ref_used_after_branch_add", "fn first(s: str) -> str { s[0..1] }\nstruct E { name: String, n: usize }\nstruct G { es: Arena[E], stamp: u64, log: List[String] }\nfn mkg() -> (G, Id[E]) { var es = Arena[E].new(); const id = es.add(E { name: \"abc\".to_string(), n: 2 }); (G { es, stamp: 0, log: List.new() }, id) }\nimpl G {\n    fn f(mut self, id: Id[E]) -> usize {\n        ref x = self.es.get(id)\n        if x.n > 1 {\n            const _ = self.es.add(E { name: \"z\".to_string(), n: 0 })\n        }\n        x.name.len()\n    }\n}\nfn main() {\n    var (g, id) = mkg()\n    const r = g.f(id)\n    println(\"{r}\")\n}\n", IllegalHole, "G.f"),
        ("s5_h_arena_ref_across_many_adds", "fn first(s: str) -> str { s[0..1] }\nstruct E { name: String, n: usize }\nstruct G { es: Arena[E], stamp: u64, log: List[String] }\nfn mkg() -> (G, Id[E]) { var es = Arena[E].new(); const id = es.add(E { name: \"abc\".to_string(), n: 2 }); (G { es, stamp: 0, log: List.new() }, id) }\nimpl G {\n    fn f(mut self, id: Id[E]) -> usize {\n        ref x = self.es.get(id)\n        for _ in 0..1000 {\n            const _ = self.es.add(E { name: \"zzzzzzzzzzzzzzzzzzzzzzzzz\".to_string(), n: 0 })\n        }\n        println(\"{x.name}\")\n        x.name.len()\n    }\n}\nfn main() {\n    var (g, id) = mkg()\n    const r = g.f(id)\n    println(\"{r}\")\n}\n", IllegalHole, "G.f"),
    ]);
}

/// A view a call returns, used in place, keeps the holds its own
/// arguments opened until the consuming call ends (gate 3 S5c).
#[test]
fn s5c_view_in_place_held_args() {
    pins(&[
        ("s5c_t_copy_read_before_clearing_call", "struct T { span: usize, name: String }\nstruct F { types: Arena[T], ids: List[Id[T]] }\nstruct G { files: List[F], log: List[String] }\nfn first(s: str) -> str { s[0..1] }\nfn mk() -> G {\n    var a = Arena[T].new()\n    const i = a.add(T { span: 4, name: \"abc\".to_string() })\n    var ids = List[Id[T]].new()\n    ids.push(i)\n    var fs = List[F].new()\n    fs.push(F { types: a, ids })\n    G { files: fs, log: List.new() }\n}\nfn eat(take g: List[F]) -> usize { g.len() }\nimpl G {\n    fn report(mut self, n: usize) -> usize { self.log.push(\"e\".to_string()); n }\n    fn clear_then(mut self, n: usize) -> usize { self.files.clear(); n }\n    fn f(mut self, k: usize) -> usize {\n        self.clear_then(self.files[0].types.get(self.files[0].ids[k]).span)\n    }\n}\nfn main() {\n    var g = mk()\n    println(\"{g.f(0)}\")\n}\n", Legal, "G.f"),
        ("s5c_t_span_of_indexed_arg", "struct T { span: usize, name: String }\nstruct F { types: Arena[T], ids: List[Id[T]] }\nstruct G { files: List[F], log: List[String] }\nfn first(s: str) -> str { s[0..1] }\nfn mk() -> G {\n    var a = Arena[T].new()\n    const i = a.add(T { span: 4, name: \"abc\".to_string() })\n    var ids = List[Id[T]].new()\n    ids.push(i)\n    var fs = List[F].new()\n    fs.push(F { types: a, ids })\n    G { files: fs, log: List.new() }\n}\nfn eat(take g: List[F]) -> usize { g.len() }\nimpl G {\n    fn report(mut self, n: usize) -> usize { self.log.push(\"e\".to_string()); n }\n    fn clear_then(mut self, n: usize) -> usize { self.files.clear(); n }\n    fn f(mut self, k: usize) -> usize {\n        self.report(self.files[0].types.get(self.files[0].ids[k]).span)\n    }\n}\nfn main() {\n    var g = mk()\n    println(\"{g.f(0)}\")\n}\n", Legal, "G.f"),
        ("s5c_t_view_text_arg_then_report", "struct T { span: usize, name: String }\nstruct F { types: Arena[T], ids: List[Id[T]] }\nstruct G { files: List[F], log: List[String] }\nfn first(s: str) -> str { s[0..1] }\nfn mk() -> G {\n    var a = Arena[T].new()\n    const i = a.add(T { span: 4, name: \"abc\".to_string() })\n    var ids = List[Id[T]].new()\n    ids.push(i)\n    var fs = List[F].new()\n    fs.push(F { types: a, ids })\n    G { files: fs, log: List.new() }\n}\nfn eat(take g: List[F]) -> usize { g.len() }\nimpl G {\n    fn report(mut self, n: usize) -> usize { self.log.push(\"e\".to_string()); n }\n    fn clear_then(mut self, n: usize) -> usize { self.files.clear(); n }\n    fn f(mut self, k: usize) -> usize {\n        const n = first(self.files[0].types.get(self.files[0].ids[k]).name.as_str()).len()\n        self.report(n)\n    }\n}\nfn main() {\n    var g = mk()\n    println(\"{g.f(0)}\")\n}\n", LegalPending, "G.f"),
    ]);
}
