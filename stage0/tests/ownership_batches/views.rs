//! Views returned by calls and where their loans end.

use super::pins;

/// Held views end in the arms of the `match` that mentions them last
/// (oc_view.arm_view, oc_bind.end_in_arm, batch 32): an arm that does not use
/// the view ends its hold at its start, one that does at its end, and the
/// last arm releases it. A view used after the statement or declared outside
/// the enclosing loop stays held.
#[test]
fn view_ends_in_match_arms() {
    pins(&[
        ("b32_t_view_match_arm_returns_add", "enum K { L(i64), F(i64, i64), S(String), N }\nstruct E { kind: K, n: i64 }\nstruct P { es: List[E], pos: usize }\nimpl P {\n    fn get(self) -> ref E { self.es[self.pos] }\n    fn add(mut self, n: i64) -> i64 { self.pos += 1; n }\n    fn f(mut self) -> i64 {\n        const x = self.get()\n        const k = match x.kind {\n            .L(l) => l,\n            _ => return self.add(0),\n        }\n        k\n    }\n}\nfn main() {}\n", "true", "valid", true, "P.f"),
        ("b32_f_view_if_chain_copy_add_not_yet", "enum K { L(i64), F(i64, i64), S(String), N }\nstruct E { kind: K, n: i64 }\nstruct P { es: List[E], pos: usize }\nimpl P {\n    fn get(self) -> ref E { self.es[self.pos] }\n    fn add(mut self, n: i64) -> i64 { self.pos += 1; n }\n    fn f(mut self) -> i64 {\n        const x = self.get()\n        if x.kind is .F(a, _) && a > 1 {\n            return self.add(a)\n        }\n        0\n    }\n}\nfn main() {}\n", "false", "rejected", true, "P.f"),
        ("b32_f_view_binding_used_after_add", "enum K { L(i64), F(i64, i64), S(String), N }\nstruct E { kind: K, n: i64 }\nstruct P { es: List[E], pos: usize }\nimpl P {\n    fn get(self) -> ref E { self.es[self.pos] }\n    fn add(mut self, n: i64) -> i64 { self.pos += 1; n }\n    fn f(mut self) -> i64 {\n        const x = self.get()\n        const k = match x.kind {\n            .S(s) => {\n                self.add(0)\n                s.len() as! i64\n            },\n            _ => 0,\n        }\n        k\n    }\n}\nfn main() {}\n", "false", "rejected", true, "P.f"),
        ("b32_f_view_used_after_match", "enum K { L(i64), F(i64, i64), S(String), N }\nstruct E { kind: K, n: i64 }\nstruct P { es: List[E], pos: usize }\nimpl P {\n    fn get(self) -> ref E { self.es[self.pos] }\n    fn add(mut self, n: i64) -> i64 { self.pos += 1; n }\n    fn f(mut self) -> i64 {\n        const x = self.get()\n        const k = match x.kind {\n            .L(l) => l,\n            _ => self.add(0),\n        }\n        k + x.n\n    }\n}\nfn main() {}\n", "false", "rejected", false, "P.f"),
        ("b32_r_view_match_in_loop", "enum K { L(i64), F(i64, i64), S(String), N }\nstruct E { kind: K, n: i64 }\nstruct P { es: List[E], pos: usize }\nimpl P {\n    fn get(self) -> ref E { self.es[self.pos] }\n    fn add(mut self, n: i64) -> i64 { self.pos += 1; n }\n    fn f(mut self) -> i64 {\n        const x = self.get()\n        var t = 0\n        for _ in 0..3 {\n            t += match x.kind {\n                .L(l) => l,\n                _ => self.add(0),\n            }\n        }\n        t\n    }\n}\nfn main() {}\n", "false", "rejected", false, "P.f"),
        ("b32_t_view_if_not_used_after", "enum K { L(i64), F(i64, i64), S(String), N }\nstruct E { kind: K, n: i64 }\nstruct P { es: List[E], pos: usize }\nimpl P {\n    fn get(self) -> ref E { self.es[self.pos] }\n    fn add(mut self, n: i64) -> i64 { self.pos += 1; n }\n    fn f(mut self) -> i64 {\n        const x = self.get()\n        if x.n > 0 {\n            self.add(1)\n        }\n        0\n    }\n}\nfn main() {}\n", "true", "valid", true, "P.f"),
    ]);
}

/// Forwarding a trusted library view from an indexed parameter place
/// (`self.files[i].items.get(e)`, oc_leaf.forwarded, batch 38) returns a view
/// of the enclosing parameter.
#[test]
fn forwarded_view_from_indexed_param() {
    pins(&[
        ("b38_t_forward_indexed_arena", "struct Item { name: String }\nstruct File { items: Arena[Item] }\nstruct S { files: List[File] }\nimpl S { fn f(self, file: usize, id: Id[Item]) -> ref Item { self.files[file].items.get(id) } }\nfn main() {}\n", "true", "valid", true, "S.f"),
        ("b38_t_forward_indexed_move_index", "struct Item { name: String }\nstruct File { items: Arena[Item] }\nstruct S { files: List[File] }\nfn consume(take x: String) -> usize { x.len() }\nimpl S { fn f(self, take k: String, id: Id[Item]) -> ref Item { self.files[consume(take k)].items.get(id) } }\nfn main() {}\n", "true", "valid", true, "S.f"),
    ]);
}

/// `view_call() is .Pat` with no bindings (oc_leaf.copied_test, batch 42)
/// tests a non-copy returned view through its loan without moving out of it;
/// a test of a field of the view is refused (E0530 in the checker).
#[test]
fn is_test_of_returned_view() {
    pins(&[
        ("b42_t_noncopy_view_is_test", "enum T { A(String), B(i64) }\nstruct S { items: Arena[T] }\nimpl S {\n    fn f(self, id: Id[T]) -> bool {\n        self.items.get(id) is .A(_)\n    }\n}\nfn main() { const s = S { items: Arena.new() }; println(\"{s.items.len()}\") }\n", "true", "valid", true, "S.f"),
        ("b42_r_noncopy_view_field_is_test", "enum E { A(String), B }\nstruct Q { e: E }\nstruct S { q: Q }\nimpl S {\n    fn getq(self) -> ref Q { self.q }\n    fn f(self) -> bool { self.getq().e is .B }\n}\nfn main() { const s = S { q: Q { e: E.B } }; println(\"{s.f()}\") }\n", "refused", "refused", false, "S.f"),
    ]);
}

/// A view call borrowing a still `ref` slot (oc_view.still_slot, batch 44)
/// whose lexical depth encloses the new view is not refused as borrowing a
/// temporary.
#[test]
fn view_call_from_still_ref() {
    pins(&[
        ("b44_t_view_call_from_still_ref", "enum K { A(String), B }\nstruct Item { k: K }\nfn tag_name(k: K) -> str { match k { .A(_) => \"a\", .B => \"b\" } }\nstruct S { items: Arena[Item] }\nimpl S {\n    fn f(self, id: Id[Item]) -> usize {\n        ref x = self.items.get(id)\n        const name = tag_name(x.k)\n        name.len()\n    }\n}\nfn main() { const s = S { items: Arena.new() }; println(\"{s.items.len()}\") }\n", "true", "valid", true, "S.f"),
    ]);
}

/// Functions returning a shared slice `[T]` (og_types.mir_result,
/// oc_view.give_slice, batch 44) return slices of shared parameters, and a
/// returned-slice argument is held until the call ends; a slice of a local is
/// refused.
#[test]
fn returned_shared_slice() {
    pins(&[
        ("b44_t_return_slice_and_pass", "struct S { xs: List[i64] }\nfn view_slice(s: S) -> [i64] { s.xs[..] }\nfn count(xs: [i64]) -> usize { xs.len() }\nimpl S {\n    fn f(self) -> usize { count(view_slice(self)) }\n}\nfn main() { const s = S { xs: List.new() }; println(\"{s.f()}\") }\n", "true", "valid", true, "S.f"),
        ("b44_f_return_slice_mutated_arg", "struct S { xs: List[i64] }\nfn view_slice(s: S) -> [i64] { s.xs[..] }\nimpl S {\n    fn f(mut self) -> usize {\n        const sl = view_slice(self)\n        self.xs.clear()\n        sl.len()\n    }\n}\nfn main() { var s = S { xs: List.new() }; println(\"{s.f()}\") }\n", "false", "rejected", true, "S.f"),
        ("b44_r_return_slice_of_local", "struct S { n: i64 }\nimpl S {\n    fn f(self) -> [i64] {\n        const xs = List[i64].new()\n        xs[..]\n    }\n}\nfn main() { const s = S { n: 0 }; println(\"{s.n}\") }\n", "refused", "refused", false, "S.f"),
    ]);
}

/// Lending an element (list, array or box leaf) to a graph function that
/// returns a shared leaf view (`str`, `[T]`, `ref` scalar; oc_elem.adapted,
/// batch 45) adapts the parameter to the leaf; the whole list stays borrowed
/// while the view lives.
#[test]
fn element_lent_to_leaf_view_call() {
    pins(&[
        ("b45_t_elem_lent_to_str_view", "struct Tok { s: String }\nfn text_of(t: Tok) -> str { t.s.as_str() }\nstruct S { toks: List[Tok] }\nimpl S {\n    fn f(self, i: usize) -> usize {\n        const p = text_of(self.toks[i])\n        p.len()\n    }\n}\nfn main() { const s = S { toks: List.new() }; println(\"{s.toks.len()}\") }\n", "true", "valid", true, "S.f"),
        ("b45_f_elem_lent_to_str_view_mutated", "struct Tok { s: String }\nfn text_of(t: Tok) -> str { t.s.as_str() }\nstruct S { toks: List[Tok] }\nimpl S {\n    fn f(mut self, i: usize) -> usize {\n        const p = text_of(self.toks[i])\n        self.toks.clear()\n        p.len()\n    }\n}\nfn main() { var s = S { toks: List.new() }; println(\"{s.toks.len()}\") }\n", "false", "rejected", true, "S.f"),
    ]);
}

/// A view call whose arguments hold loans stays refused (oc_build.view_part).
/// Batch 45 accepted it, which made oracle `og_copy_view_bad` UNSAFE; the
/// refusal was restored in 62bbbd89.
#[test]
fn view_call_with_held_arguments_refused() {
    pins(&[
        ("b45_r_view_part_held_arg", "struct Item { n: i64 }\nstruct File { items: Arena[Item] }\nstruct S { files: List[File], idx: usize }\nimpl S {\n    fn pick(self, id: Id[Item]) -> Id[Item] { id }\n    fn f(self, i: usize, id: Id[Item]) -> i64 {\n        self.files[i].items.get(self.pick(id)).n\n    }\n}\nfn main() { const s = S { files: List.new(), idx: 0 }; println(\"{s.files.len()}\") }\n", "refused", "refused", true, "S.f"),
        ("b45_r_view_part_held_arg_mutates_origin", "struct Item { n: i64 }\nstruct File { items: Arena[Item] }\nstruct S { files: List[File], idx: usize }\nimpl S {\n    fn bump(mut self, id: Id[Item]) -> Id[Item] { self.files.clear(); id }\n    fn f(mut self, i: usize, id: Id[Item]) -> i64 {\n        self.files[i].items.get(self.bump(id)).n\n    }\n}\nfn main() { var s = S { files: List.new(), idx: 0 }; println(\"{s.files.len()}\") }\n", "refused", "refused", true, "S.f"),
    ]);
}

/// `const u: ref T = &p`, as `Box.get()` lowers to `addrof (p.*)`
/// (oc_match.bind_addr, batch 39), aliases `p`, so a write to `p` while `u`
/// lives is rejected; `Box.get().field` reads `p.f` directly.
#[test]
fn box_get_address_alias() {
    pins(&[
        ("b39_t_box_get_is", "enum E { A(i64), B }\nstruct S { r: Box[E] }\nimpl S { fn f(self) -> bool { self.r.get() is .A(_) } }\nfn main() { const s = S { r: Box.new(E.A(1)) }; println(\"{s.f()}\") }\n", "true", "valid", true, "S.f"),
        ("b39_t_box_get_field", "struct Inner { n: i64 }\nstruct S { r: Box[Inner] }\nimpl S { fn f(self) -> i64 { self.r.get().n } }\nfn main() { const s = S { r: Box.new(Inner { n: 7 }) }; println(\"{s.f()}\") }\n", "true", "valid", true, "S.f"),
        ("b39_f_box_get_mutated_while_live", "struct Inner { n: i64 }\nstruct S { r: Box[Inner] }\nimpl S {\n    fn f(mut self) -> i64 {\n        ref x = self.r.get()\n        self.r = Box.new(Inner { n: 2 })\n        x.n\n    }\n}\nfn main() { var s = S { r: Box.new(Inner { n: 1 }) }; println(\"{s.f()}\") }\n", "false", "rejected", false, "S.f"),
        ("b39_f_box_local_mutated_while_live", "struct Inner { n: i64 }\nstruct S { n: i64 }\nimpl S {\n    fn f(self) -> i64 {\n        var b = Box.new(Inner { n: 1 })\n        ref x = b.get()\n        b = Box.new(Inner { n: 2 })\n        x.n\n    }\n}\nfn main() { const s = S { n: 0 }; println(\"{s.f()}\") }\n", "false", "rejected", false, "S.f"),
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
        ("b50_t_if_of_still_call_or_param", "enum Pat { Deref(usize), Wild, Lit(String) }\nstruct Pats { xs: List[Pat] }\nimpl Pats { fn get(self, i: usize) -> ref Pat { self.xs[i] } }\nstruct Body { pats: Pats }\nfn refutable(p: Pat) -> bool { p is .Lit(_) }\nfn mk() -> Body { var b = Body { pats: Pats { xs: List.new() } }; b.pats.xs.push(Pat.Lit(\"abc\".to_string())); b }\nfn t(b: Body, p: Pat) -> bool { const q = if p is .Deref(d) { b.pats.get(d) } else { p }; if !refutable(q) { return false }; q is .Lit(_) }\nfn main() { var b = mk(); println(\"{t(b, Pat.Deref(0))} {t(b, Pat.Wild)}\") }\n", "true", "valid", true, "t"),
        ("b50_t_still_if_read_in_loop", "enum Pat { Deref(usize), Wild, Lit(String) }\nstruct Pats { xs: List[Pat] }\nimpl Pats { fn get(self, i: usize) -> ref Pat { self.xs[i] } }\nstruct Body { pats: Pats }\nfn refutable(p: Pat) -> bool { p is .Lit(_) }\nfn mk() -> Body { var b = Body { pats: Pats { xs: List.new() } }; b.pats.xs.push(Pat.Lit(\"abc\".to_string())); b }\nfn t(b: Body, p: Pat) -> bool { var n: usize = 0; const q = if p is .Deref(d) { b.pats.get(d) } else { p }; for _ in 0..3 { if refutable(q) { n += 1 } }; n == 3 }\nfn main() { var b = mk(); println(\"{t(b, Pat.Deref(0))} {t(b, Pat.Wild)}\") }\n", "true", "valid", true, "t"),
        ("b50_t_still_if_matched", "enum Pat { Deref(usize), Wild, Lit(String) }\nstruct Pats { xs: List[Pat] }\nimpl Pats { fn get(self, i: usize) -> ref Pat { self.xs[i] } }\nstruct Body { pats: Pats }\nfn refutable(p: Pat) -> bool { p is .Lit(_) }\nfn mk() -> Body { var b = Body { pats: Pats { xs: List.new() } }; b.pats.xs.push(Pat.Lit(\"abc\".to_string())); b }\nfn t(b: Body, p: Pat) -> bool { const q = if p is .Deref(d) { b.pats.get(d) } else { p }; match q { .Lit(s) => s.len() == 3, _ => false } }\nfn main() { var b = mk(); println(\"{t(b, Pat.Deref(0))} {t(b, Pat.Wild)}\") }\n", "true", "valid", true, "t"),
        ("b50_t_still_if_lent", "enum Pat { Deref(usize), Wild, Lit(String) }\nstruct Pats { xs: List[Pat] }\nimpl Pats { fn get(self, i: usize) -> ref Pat { self.xs[i] } }\nstruct Body { pats: Pats }\nfn refutable(p: Pat) -> bool { p is .Lit(_) }\nfn mk() -> Body { var b = Body { pats: Pats { xs: List.new() } }; b.pats.xs.push(Pat.Lit(\"abc\".to_string())); b }\nfn t(b: Body, p: Pat) -> bool { const q = if p is .Deref(d) { b.pats.get(d) } else { p }; const s = take_pat(q); s }\nfn take_pat(p: Pat) -> bool { p is .Wild }\nfn main() { var b = mk(); println(\"{t(b, Pat.Deref(0))} {t(b, Pat.Wild)}\") }\n", "true", "valid", true, "t"),
        ("b50_r_branch_views_local", "enum Pat { Deref(usize), Wild, Lit(String) }\nstruct Pats { xs: List[Pat] }\nimpl Pats { fn get(self, i: usize) -> ref Pat { self.xs[i] } }\nstruct Body { pats: Pats }\nfn refutable(p: Pat) -> bool { p is .Lit(_) }\nfn mk() -> Body { var b = Body { pats: Pats { xs: List.new() } }; b.pats.xs.push(Pat.Lit(\"abc\".to_string())); b }\nfn t(b: Body, p: Pat) -> bool { var loc = mk(); const q = if p is .Deref(d) { loc.pats.get(d) } else { p }; loc.pats.xs.clear(); refutable(q) }\nfn main() { var b = mk(); println(\"{t(b, Pat.Deref(0))} {t(b, Pat.Wild)}\") }\n", "refused", "refused", true, "t"),
        ("b50_r_branch_views_mut_param", "enum Pat { Deref(usize), Wild, Lit(String) }\nstruct Pats { xs: List[Pat] }\nimpl Pats { fn get(self, i: usize) -> ref Pat { self.xs[i] } }\nstruct Body { pats: Pats }\nfn refutable(p: Pat) -> bool { p is .Lit(_) }\nfn mk() -> Body { var b = Body { pats: Pats { xs: List.new() } }; b.pats.xs.push(Pat.Lit(\"abc\".to_string())); b }\nfn t(b: Body, p: Pat) -> bool { var m = mk(); return u(mut m, p) }\nfn u(mut m: Body, p: Pat) -> bool { const q = if p is .Deref(d) { m.pats.get(d) } else { p }; m.pats.xs.clear(); refutable(q) }\nfn main() { var b = mk(); println(\"{t(b, Pat.Deref(0))} {t(b, Pat.Wild)}\") }\n", "refused", "refused", true, "u"),
        ("b50_r_branch_with_statements", "enum Pat { Deref(usize), Wild, Lit(String) }\nstruct Pats { xs: List[Pat] }\nimpl Pats { fn get(self, i: usize) -> ref Pat { self.xs[i] } }\nstruct Body { pats: Pats }\nfn refutable(p: Pat) -> bool { p is .Lit(_) }\nfn mk() -> Body { var b = Body { pats: Pats { xs: List.new() } }; b.pats.xs.push(Pat.Lit(\"abc\".to_string())); b }\nfn t(b: Body, p: Pat) -> bool { const q = if p is .Deref(d) { const k = d; b.pats.get(k) } else { p }; refutable(q) }\nfn main() { var b = mk(); println(\"{t(b, Pat.Deref(0))} {t(b, Pat.Wild)}\") }\n", "refused", "refused", true, "t"),
        ("b50_r_still_if_returned", "enum Pat { Deref(usize), Wild, Lit(String) }\nstruct Pats { xs: List[Pat] }\nimpl Pats { fn get(self, i: usize) -> ref Pat { self.xs[i] } }\nstruct Body { pats: Pats }\nfn refutable(p: Pat) -> bool { p is .Lit(_) }\nfn mk() -> Body { var b = Body { pats: Pats { xs: List.new() } }; b.pats.xs.push(Pat.Lit(\"abc\".to_string())); b }\nfn t(b: Body, p: Pat) -> bool { refutable(pick(b, p)) }\nfn pick(b: Body, p: Pat) -> ref Pat { const q = if p is .Deref(d) { b.pats.get(d) } else { p }; q }\nfn main() { var b = mk(); println(\"{t(b, Pat.Deref(0))} {t(b, Pat.Wild)}\") }\n", "refused", "refused", true, "pick"),
        ("b50_r_branch_views_reassigned_local", "enum Pat { Deref(usize), Wild, Lit(String) }\nstruct Pats { xs: List[Pat] }\nimpl Pats { fn get(self, i: usize) -> ref Pat { self.xs[i] } }\nstruct Body { pats: Pats }\nfn refutable(p: Pat) -> bool { p is .Lit(_) }\nfn mk() -> Body { var b = Body { pats: Pats { xs: List.new() } }; b.pats.xs.push(Pat.Lit(\"abc\".to_string())); b }\nfn t(b: Body, p: Pat) -> bool { var loc = mk(); const q = if p is .Deref(d) { b.pats.get(d) } else { loc.pats.get(0) }; loc = mk(); refutable(q) }\nfn main() { var b = mk(); println(\"{t(b, Pat.Deref(0))} {t(b, Pat.Wild)}\") }\n", "refused", "refused", false, "t"),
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
        ("b67_t_elem_of_returned_slice", "enum V { Agg(List[V]), Int(i64) }\nfn members(v: V) -> [V] {\n    match v {\n        .Agg(items) => items[..],\n        _ => panic(\"not an aggregate\"),\n    }\n}\nfn val(v: V) -> i64 { if v is .Int(n) { n } else { 0 } }\nfn see(s: String) -> usize { s.len() }\nfn wipe(mut xs: List[String]) -> usize { xs.clear(); 0 }\nfn f(v: V, mut xs: List[String]) -> i64 {\n    const items = members(v)\n    val(items[1]) + val(items[0])\n}\nfn main() {\n    var inner = List[V].new()\n    inner.push(V.Int(7))\n    inner.push(V.Int(9))\n    const v = V.Agg(inner)\n    var xs = List[String].new()\n    xs.push(\"hello\".to_string())\n    println(\"{f(v, mut xs)}\")\n}\n", "true", "valid", true, "f"),
        ("b67_t_recursive_part", "enum V { Agg(List[V]), Int(i64) }\nfn members(v: V) -> [V] {\n    match v {\n        .Agg(items) => items[..],\n        _ => panic(\"not an aggregate\"),\n    }\n}\nfn val(v: V) -> i64 { if v is .Int(n) { n } else { 0 } }\nfn see(s: String) -> usize { s.len() }\nfn wipe(mut xs: List[String]) -> usize { xs.clear(); 0 }\nfn part(v: V, k: usize) -> i64 {\n    if k == 0 { return val(v) }\n    const items = members(v)\n    part(items[k % items.len()], k - 1)\n}\nfn f(v: V, mut xs: List[String]) -> i64 {\n    part(v, 1)\n}\nfn main() {\n    var inner = List[V].new()\n    inner.push(V.Int(7))\n    inner.push(V.Int(9))\n    const v = V.Agg(inner)\n    var xs = List[String].new()\n    xs.push(\"hello\".to_string())\n    println(\"{f(v, mut xs)}\")\n}\n", "true", "valid", true, "part"),
        ("b67_t_elem_then_write_other", "enum V { Agg(List[V]), Int(i64) }\nfn members(v: V) -> [V] {\n    match v {\n        .Agg(items) => items[..],\n        _ => panic(\"not an aggregate\"),\n    }\n}\nfn val(v: V) -> i64 { if v is .Int(n) { n } else { 0 } }\nfn see(s: String) -> usize { s.len() }\nfn wipe(mut xs: List[String]) -> usize { xs.clear(); 0 }\nfn f(v: V, mut xs: List[String]) -> i64 {\n    const items = members(v)\n    const n = val(items[0])\n    wipe(mut xs)\n    n\n}\nfn main() {\n    var inner = List[V].new()\n    inner.push(V.Int(7))\n    inner.push(V.Int(9))\n    const v = V.Agg(inner)\n    var xs = List[String].new()\n    xs.push(\"hello\".to_string())\n    println(\"{f(v, mut xs)}\")\n}\n", "true", "valid", true, "f"),
        ("b67_r_mut_slice_elem_then_wipe", "enum V { Agg(List[V]), Int(i64) }\nfn members(v: V) -> [V] {\n    match v {\n        .Agg(items) => items[..],\n        _ => panic(\"not an aggregate\"),\n    }\n}\nfn val(v: V) -> i64 { if v is .Int(n) { n } else { 0 } }\nfn kids(mut xs: List[String]) -> [String] { xs[..] }\nfn see(s: String) -> usize { s.len() }\nfn wipe(mut xs: List[String]) -> usize { xs.clear(); 0 }\nfn f(v: V, mut xs: List[String]) -> i64 {\n    const ks = kids(mut xs)\n    const a = ks[0].clone()\n    wipe(mut xs)\n    see(ks[0]) as! i64\n}\nfn main() {\n    var inner = List[V].new()\n    inner.push(V.Int(7))\n    inner.push(V.Int(9))\n    const v = V.Agg(inner)\n    var xs = List[String].new()\n    xs.push(\"hello\".to_string())\n    println(\"{f(v, mut xs)}\")\n}\n", "refused", "rejected", false, "f"),
        ("b67_r_mut_slice_elem_dead_then_wipe", "enum V { Agg(List[V]), Int(i64) }\nfn members(v: V) -> [V] {\n    match v {\n        .Agg(items) => items[..],\n        _ => panic(\"not an aggregate\"),\n    }\n}\nfn val(v: V) -> i64 { if v is .Int(n) { n } else { 0 } }\nfn kids(mut xs: List[String]) -> [String] { xs[..] }\nfn see(s: String) -> usize { s.len() }\nfn wipe(mut xs: List[String]) -> usize { xs.clear(); 0 }\nfn f(v: V, mut xs: List[String]) -> i64 {\n    const ks = kids(mut xs)\n    const n = see(ks[0])\n    wipe(mut xs)\n    n as! i64\n}\nfn main() {\n    var inner = List[V].new()\n    inner.push(V.Int(7))\n    inner.push(V.Int(9))\n    const v = V.Agg(inner)\n    var xs = List[String].new()\n    xs.push(\"hello\".to_string())\n    println(\"{f(v, mut xs)}\")\n}\n", "refused", "valid", true, "f"),
        ("b67_r_wipe_while_slice_live", "enum V { Agg(List[V]), Int(i64) }\nfn members(v: V) -> [V] {\n    match v {\n        .Agg(items) => items[..],\n        _ => panic(\"not an aggregate\"),\n    }\n}\nfn val(v: V) -> i64 { if v is .Int(n) { n } else { 0 } }\nfn kids(mut xs: List[String]) -> [String] { xs[..] }\nfn see(s: String) -> usize { s.len() }\nfn wipe(mut xs: List[String]) -> usize { xs.clear(); 0 }\nfn f(v: V, mut xs: List[String]) -> i64 {\n    const ks = kids(mut xs)\n    const n = wipe(mut xs)\n    see(ks[0]) as! i64 + n as! i64\n}\nfn main() {\n    var inner = List[V].new()\n    inner.push(V.Int(7))\n    inner.push(V.Int(9))\n    const v = V.Agg(inner)\n    var xs = List[String].new()\n    xs.push(\"hello\".to_string())\n    println(\"{f(v, mut xs)}\")\n}\n", "refused", "rejected", false, "f"),
    ]);
}
