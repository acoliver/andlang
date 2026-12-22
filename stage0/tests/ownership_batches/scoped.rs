//! Scoped values: fixed and handed scoped structs, scoped call results in
//! conditions and their payloads.

use super::{pin::Pin::*, pins};

/// A fixed scoped struct local (oc_fixlocal, batch 25): `var l = mk(s)` of a
/// scoped struct whose scoped fields are all `str`, from a call whose scoped
/// arguments are shared `str` parameters or literals, is a slot with its `str`
/// fields integer leaves. Owned fields may be written and moved and the local
/// lent whole to graph functions; writing a `str` field, replacing, returning
/// or storing it, or an origin that is a local, is refused. `mk` itself is
/// refused (a handed value other than static text), so `oc` refuses every
/// program and `f`'s census fate is pinned.
#[test]
fn fixed_scoped_struct_local() {
    pins(&[
        ("b25_t_fixed_local_basic", "scoped struct L { src: str, pos: usize, toks: List[u32] }\nfn mk(src: str) -> L { L { src, pos: 0, toks: List.new() } }\nimpl L { fn step(mut self) { self.pos += 1; self.toks.push(self.pos as! u32) } fn peek(self) -> usize { self.src.len() - self.pos } }\nfn f(s: str) -> usize { var l = mk(s); l.pos += 1; l.step(); l.peek() }\nfn main() { const n = f(\"abc\"); println(\"{n}\") }\n", Legal, "f"),
        ("b25_t_fixed_local_take_owned_field", "scoped struct L { src: str, pos: usize, toks: List[u32] }\nfn mk(src: str) -> L { L { src, pos: 0, toks: List.new() } }\nimpl L { fn step(mut self) { self.pos += 1; self.toks.push(self.pos as! u32) } fn peek(self) -> usize { self.src.len() - self.pos } }\nfn f(s: str) -> List[u32] { var l = mk(s); l.step(); take l.toks }\nfn main() { const v = f(\"abc\"); println(\"{v.len()}\") }\n", Legal, "f"),
        ("b25_r_fixed_local_str_field_write", "scoped struct L { src: str, pos: usize, toks: List[u32] }\nfn mk(src: str) -> L { L { src, pos: 0, toks: List.new() } }\nimpl L { fn step(mut self) { self.pos += 1; self.toks.push(self.pos as! u32) } fn peek(self) -> usize { self.src.len() - self.pos } }\nfn f(s: str) -> usize { var l = mk(s); l.src = \"x\"; l.peek() }\nfn main() { const n = f(\"abc\"); println(\"{n}\") }\n", LegalPending, "f"),
        ("b25_r_fixed_local_reassigned", "scoped struct L { src: str, pos: usize, toks: List[u32] }\nfn mk(src: str) -> L { L { src, pos: 0, toks: List.new() } }\nimpl L { fn step(mut self) { self.pos += 1; self.toks.push(self.pos as! u32) } fn peek(self) -> usize { self.src.len() - self.pos } }\nfn f(s: str) -> usize { var l = mk(s); l.step(); l = mk(s); l.peek() }\nfn main() { const n = f(\"abc\"); println(\"{n}\") }\n", LegalPending, "f"),
        ("b25_r_fixed_local_returned", "scoped struct L { src: str, pos: usize, toks: List[u32] }\nfn mk(src: str) -> L { L { src, pos: 0, toks: List.new() } }\nimpl L { fn step(mut self) { self.pos += 1; self.toks.push(self.pos as! u32) } fn peek(self) -> usize { self.src.len() - self.pos } }\nfn f(s: str) -> L { var l = mk(s); l.step(); return l }\nfn main() { const l = f(\"abc\"); println(\"{l.peek()}\") }\n", LegalPending, "f"),
        ("b25_r_fixed_local_stored", "scoped struct L { src: str, pos: usize, toks: List[u32] }\nfn mk(src: str) -> L { L { src, pos: 0, toks: List.new() } }\nimpl L { fn step(mut self) { self.pos += 1; self.toks.push(self.pos as! u32) } fn peek(self) -> usize { self.src.len() - self.pos } }\nscoped struct W { l: L, n: u32 }\nfn f(s: str) -> usize { var l = mk(s); l.step(); const w = W { l: take l, n: 1 }; w.l.peek() }\nfn main() { const n = f(\"abc\"); println(\"{n}\") }\n", LegalPending, "f"),
        ("b25_r_fixed_local_origin_local_live", "scoped struct L { src: str, pos: usize, toks: List[u32] }\nfn mk(src: str) -> L { L { src, pos: 0, toks: List.new() } }\nimpl L { fn step(mut self) { self.pos += 1; self.toks.push(self.pos as! u32) } fn peek(self) -> usize { self.src.len() - self.pos } }\nfn f(s: str) -> usize { var t = s.to_string(); var l = mk(t.as_str()); t.push_str(\"c\"); l.peek() }\nfn main() { const n = f(\"abc\"); println(\"{n}\") }\n", IllegalUnbuiltHole, "f"),
        ("b25_r_fixed_local_origin_local_dead", "scoped struct L { src: str, pos: usize, toks: List[u32] }\nfn mk(src: str) -> L { L { src, pos: 0, toks: List.new() } }\nimpl L { fn step(mut self) { self.pos += 1; self.toks.push(self.pos as! u32) } fn peek(self) -> usize { self.src.len() - self.pos } }\nfn f(s: str) -> usize { var t = s.to_string(); var l = mk(t.as_str()); const n = l.peek(); t.push_str(\"c\"); n }\nfn main() { const n = f(\"abc\"); println(\"{n}\") }\n", LegalPending, "f"),
        ("b25_t_fixed_local_literal_origin", "scoped struct L { src: str, pos: usize, toks: List[u32] }\nfn mk(src: str) -> L { L { src, pos: 0, toks: List.new() } }\nimpl L { fn step(mut self) { self.pos += 1; self.toks.push(self.pos as! u32) } fn peek(self) -> usize { self.src.len() - self.pos } }\nfn f(s: str) -> usize { var l = mk(\"lit\"); l.step(); l.peek() + s.len() }\nfn main() { const n = f(\"abc\"); println(\"{n}\") }\n", Legal, "f"),
        ("b25_t_fixed_local_lent_mut_graph", "scoped struct L { src: str, pos: usize, toks: List[u32] }\nfn mk(src: str) -> L { L { src, pos: 0, toks: List.new() } }\nimpl L { fn step(mut self) { self.pos += 1; self.toks.push(self.pos as! u32) } fn peek(self) -> usize { self.src.len() - self.pos } }\nfn g(mut l: L) { l.pos += 1; l.step() }\nfn f(s: str) -> usize { var l = mk(s); g(mut l); l.peek() }\nfn main() { const n = f(\"abc\"); println(\"{n}\") }\n", Legal, "f"),
    ]);
}

/// A scoped struct result built by a struct literal (oc_hand.built, batch
/// 26): each `str` field text or a shared `str` parameter among the declared
/// origins, the owned fields moved in, in order, and the fresh value of the
/// result's shape handed. A view of a local, a `mut` parameter and struct
/// update stay refused.
#[test]
fn scoped_struct_literal_handed() {
    pins(&[
        ("b26_t_hand_param", "scoped struct L { src: str, pos: usize, toks: List[u32] }\nfn mk(src: str) -> L { L { src, pos: 0, toks: List.new() } }\nfn main() { var l = mk(\"abc\"); l.pos += 1; println(\"{l.pos}\") }\n", Legal, "mk"),
        ("b26_t_hand_literal", "scoped struct L { src: str, pos: usize, toks: List[u32] }\nfn mk(src: str) -> L { L { src: \"lit\", pos: 0, toks: List.new() } }\nfn main() { var l = mk(\"abc\"); l.pos += 1; println(\"{l.pos}\") }\n", Legal, "mk"),
        ("b26_r_hand_local_view", "scoped struct L { src: str, pos: usize, toks: List[u32] }\nfn mk(src: str) -> L { const t = \"x\".to_string(); L { src: t.as_str(), pos: 0, toks: List.new() } }\nfn main() { var l = mk(\"abc\"); l.pos += 1; println(\"{l.pos}\") }\n", IllegalUnbuilt, "mk"),
        ("b26_t_hand_second_param", "scoped struct L { src: str, pos: usize, toks: List[u32] }\nfn mk(a: str, src: str) -> L { L { src, pos: a.len(), toks: List.new() } }\nfn main() { var l = mk(\"x\", \"abc\"); l.pos += 1; println(\"{l.pos}\") }\n", Legal, "mk"),
        ("b26_t_hand_owned_moved", "scoped struct L { src: str, pos: usize, toks: List[u32] }\nfn mk(src: str, take v: List[u32]) -> L { L { src, pos: v.len(), toks: v } }\nfn main() { var l = mk(\"abc\", List.new()); l.pos += 1; println(\"{l.pos}\") }\n", Legal, "mk"),
        ("b26_r_hand_update", "scoped struct L { src: str, pos: usize, toks: List[u32] }\nfn mk(src: str) -> L { const base = L { src, pos: 0, toks: List.new() }; L { pos: 1, ..base } }\nfn main() { var l = mk(\"abc\"); l.pos += 1; println(\"{l.pos}\") }\n", LegalPending, "mk"),
        ("b26_r_hand_mut_param", "scoped struct L { src: str, pos: usize, toks: List[u32] }\nfn mk(mut src: str) -> L { L { src, pos: 0, toks: List.new() } }\nfn main() { var s = \"abc\"; var l = mk(mut s); l.pos += 1; println(\"{l.pos}\") }\n", LegalPending, "mk"),
    ]);
}

/// An `is` test of a scoped call inside `&&`/`||` or `const ... else` whose
/// bindings are owned copies (oc_bind.scoped_branch, batch 37) reads them
/// through the grant into temporaries and releases the binding at once, so
/// the origin is free afterwards.
#[test]
fn scoped_call_tested_in_condition() {
    pins(&[
        ("b37_t_scoped_and_copy", "copy enum Entry { Fn(u32), Other }\nstruct S { lang: Map[String, Entry] }\nimpl S {\n    fn f(self, k: String) -> bool {\n        if self.lang.get(k) is Some(.Fn(n)) && n == 1 { return true }\n        false\n    }\n}\nfn main() { const s = S { lang: Map.new() }; const k = \"a\".to_string(); println(\"{s.f(k)}\") }\n", Legal, "S.f"),
        ("b37_t_scoped_or_copy", "copy enum Entry { Fn(u32), Other }\nstruct S { lang: Map[String, Entry] }\nimpl S {\n    fn f(self, x: u32) -> bool {\n        (self.lang.get(\"a\") is Some(.Fn(a)) && a == x) || (self.lang.get(\"b\") is Some(.Fn(b)) && b == x)\n    }\n}\nfn main() { const s = S { lang: Map.new() }; println(\"{s.f(1)}\") }\n", Legal, "S.f"),
        ("b37_t_scoped_and_write_after", "copy enum Entry { Fn(u32), Other }\nstruct S { lang: Map[String, Entry] }\nimpl S {\n    fn f(mut self, k: String) -> u32 {\n        if self.lang.get(k) is Some(.Fn(n)) && n > 0 {\n            self.lang.clear()\n            return n\n        }\n        0\n    }\n}\nfn main() { var s = S { lang: Map.new() }; const k = \"a\".to_string(); println(\"{s.f(k)}\") }\n", Legal, "S.f"),
        ("b37_r_scoped_and_write_left", "copy enum Entry { Fn(u32), Other }\nstruct S { m: Map[i64, Entry] }\nimpl S {\n    fn clear_m(mut self) -> bool { self.m.clear(); true }\n    fn f(mut self) -> bool { self.clear_m() && self.m.get(1) is Some(.Fn(n)) && n == 1 }\n}\nfn main() { var s = S { m: Map.new() }; println(\"{s.f()}\") }\n", LegalPending, "S.f"),
        ("b37_r_scoped_and_or_binding", "copy enum Entry { A(u32), B(u32) }\nstruct S { m: Map[i64, Entry] }\nimpl S {\n    fn f(self) -> bool { self.m.get(1) is (Some(.A(n)) | Some(.B(n))) && n == 1 }\n}\nfn main() { const s = S { m: Map.new() }; println(\"{s.f()}\") }\n", LegalPending, "S.f"),
        ("b37_r_scoped_and_ref_copy", "struct S { m: Map[i64, u32] }\nimpl S {\n    fn f(mut self, c: bool) -> u32 {\n        if self.m.get(1) is Some(v) && c {\n            self.m.clear()\n            return v + 0\n        }\n        0\n    }\n}\nfn main() { var s = S { m: Map.new() }; println(\"{s.f(true)}\") }\n", IllegalHole, "S.f"),
        ("b37_r_scoped_and_ref_binding", "struct Val { s: String }\nstruct S { m: Map[i64, Val] }\nimpl S {\n    fn f(self, k: i64, c: bool) -> usize {\n        if self.m.get(k) is Some(v) && c { return v.s.len() }\n        0\n    }\n}\nfn main() { const s = S { m: Map.new() }; println(\"{s.f(1, true)}\") }\n", Legal, "S.f"),
    ]);
}

/// A `ref` payload bound from a scoped call result whose origin is a record,
/// not a leaf (oc_bind.alias_grant, batch 37), aliases the grant and reads or
/// lends through `grant_shape`; a write to the origin while it lives is
/// rejected.
#[test]
fn ref_payload_of_record_origin() {
    pins(&[
        ("b37_t_scoped_record_origin_ref_copy", "struct S { m: Map[i64, u32], n: i64 }\nimpl S {\n    fn f(mut self, k: i64) -> u32 {\n        if self.m.get(k) is Some(id) {\n            return id\n        }\n        const _ = self.m.insert(k, 1)\n        1\n    }\n}\nfn main() { var s = S { m: Map.new(), n: 0 }; println(\"{s.f(1)}\") }\n", Legal, "S.f"),
        ("b37_f_scoped_record_origin_write_while_live", "struct Val { s: String }\nstruct S { m: Map[i64, Val], n: i64 }\nimpl S {\n    fn f(mut self, k: i64) -> usize {\n        if self.m.get(k) is Some(v) {\n            self.m.clear()\n            return v.s.len()\n        }\n        0\n    }\n}\nfn main() { var s = S { m: Map.new(), n: 0 }; println(\"{s.f(1)}\") }\n", IllegalHole, "S.f"),
        ("b37_t_scoped_record_origin_lend", "struct Val { s: String }\nfn take_v(v: Val) -> usize { v.s.len() }\nstruct S { m: Map[i64, Val], n: i64 }\nimpl S {\n    fn f(self, k: i64) -> usize {\n        if self.m.get(k) is Some(v) {\n            return take_v(v)\n        }\n        0\n    }\n}\nfn main() { const s = S { m: Map.new(), n: 0 }; println(\"{s.f(1)}\") }\n", Legal, "S.f"),
    ]);
}

/// Scoped `ref` bindings in `if ... &&` and `const ... else` (batch 41,
/// oc_flow.if_scoped_and, oc_match.scoped_let_else, oc_release): the binding
/// opens inside the branch and is tracked in `cx.views`, so its loan ends
/// right before a `mut self` call whose arguments finished copying out of it,
/// or after its last statement before a following loop.
#[test]
fn scoped_ref_in_if_and_let_else() {
    pins(&[
        ("b41_t_if_and_scoped_ref_mut_self", "copy struct CC { n: i64 }\nstruct S { m: Map[i64, CC], x: i64 }\nimpl S {\n    fn bump(mut self, c: CC) -> i64 { self.x += c.n; self.x }\n    fn f(mut self, k: i64) -> i64 {\n        if !self.m.is_empty() && self.m.get(k) is Some(c) {\n            return self.bump(c)\n        }\n        0\n    }\n}\nfn main() { var s = S { m: Map.new(), x: 0 }; const _ = s.m.insert(1, CC { n: 5 }); println(\"{s.f(1)}\") }\n", Legal, "S.f"),
        ("b41_f_if_and_scoped_ref_clear_before_use", "copy struct CC { n: i64 }\nstruct S { m: Map[i64, CC], x: i64 }\nimpl S {\n    fn bump(mut self, c: CC) -> i64 { self.x += c.n; self.x }\n    fn f(mut self, k: i64) -> i64 {\n        if !self.m.is_empty() && self.m.get(k) is Some(c) {\n            self.m.clear()\n            return self.bump(c)\n        }\n        0\n    }\n}\nfn main() { var s = S { m: Map.new(), x: 0 }; const _ = s.m.insert(1, CC { n: 5 }); println(\"{s.f(1)}\") }\n", IllegalHole, "S.f"),
        ("b41_t_if_scoped_ref_and_guard", "copy struct O { closer: u8 }\nstruct S { stack: List[O] }\nimpl S {\n    fn f(self) -> bool {\n        if self.stack.last() is Some(o) && o.closer != b'x' { return false }\n        true\n    }\n}\nfn main() { const s = S { stack: List.new() }; println(\"{s.f()}\") }\n", Legal, "S.f"),
        ("b41_t_let_else_scoped_ref_before_loop", "struct S { heads: Map[usize, usize] }\nimpl S {\n    fn f(self, k: usize) -> usize {\n        const Some(head) = self.heads.get(k) else { return 0 }\n        var i: usize = head\n        loop {\n            if i == 0 { return 1 }\n            i -= 1\n        }\n    }\n}\nfn main() { const s = S { heads: Map.new() }; println(\"{s.f(0)}\") }\n", Legal, "S.f"),
        ("b41_f_let_else_scoped_ref_clear_before_use", "struct S { heads: Map[usize, usize] }\nimpl S {\n    fn f(mut self, k: usize) -> usize {\n        const Some(head) = self.heads.get(k) else { return 0 }\n        self.heads.clear()\n        var i: usize = head\n        i\n    }\n}\nfn main() { var s = S { heads: Map.new() }; println(\"{s.f(0)}\") }\n", IllegalHole, "S.f"),
    ]);
}

/// A scoped call whose argument for one of its result's origins is lent
/// from a temporary is refused (oc_bind.lends_temporary, batch 52): the
/// graph kept the loan on the temporary until the binding ended, while the
/// program retires it with the `is` test's condition, so `mm().get(1) is
/// Some(v)` was certified though `v` reads freed memory. A receiver that
/// is a place, and a computed argument that is no origin, stay accepted.
#[test]
fn scoped_call_on_a_temporary() {
    pins(&[
        ("b52_r_scoped_call_on_temporary_receiver", "fn mm() -> Map[i64, String] { var m = Map[i64, String].new(); m.insert(1, \"a long value string here\".to_string()); m }\nfn main() {\n    if mm().get(1) is Some(v) {\n        var junk = List[String].new(); junk.push(\"zzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzz\".to_string())\n        println(v.as_str())\n    }\n}\n", IllegalUnbuiltHole, "main"),
        ("b52_r_scoped_match_on_temporary_receiver", "fn mm() -> Map[i64, String] { var m = Map[i64, String].new(); m.insert(1, \"a long value string here\".to_string()); m }\nfn main() {\n    match mm().get(1) {\n        Some(v) => { var junk = List[String].new(); junk.push(\"zzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzz\".to_string()); println(v.as_str()) },\n        None => {},\n    }\n}\n", LegalPending, "main"),
        ("b52_t_scoped_call_on_local_receiver", "fn main() {\n    var m = Map[i64, String].new(); m.insert(1, \"a long value string here\".to_string())\n    if m.get(1) is Some(v) { println(v.as_str()) }\n}\n", Legal, "main"),
        ("b52_t_computed_key_is_not_an_origin", "fn main() {\n    var m = Map[i64, String].new(); m.insert(1, \"a long value string here\".to_string())\n    const k: i64 = 1\n    if m.get(k + 0) is Some(v) { println(v.as_str()) }\n}\n", Legal, "main"),
    ]);
}

/// A scoped result handed as a variant literal (oc_hand.built/payload,
/// batch 51), such as `Some(self.entries[e].value)` in `Map.get`: the
/// value is the scoped skeleton with the variant's tag. Each view payload
/// is `&p` of a place, by fields and indices, of a parameter among the
/// result's declared origins, with its indices evaluated, or a `str` as for
/// a struct's `str` field. The caller keeps its loan on the whole origin.
/// A view of a local, of a `mut` parameter, of a parameter not among the
/// origins, or of a parameter of a copy type (lent as a fresh copy but
/// passed by address, #217 7873817773) is refused. A caller changing the
/// origin while the payload lives is rejected, which both checkers accept
/// (#217 7873522582). A caller lending a `str` temporary is refused
/// (`scoped_call_on_a_temporary`).
#[test]
fn handed_variant_literal() {
    pins(&[
        ("b51_t_some_view_of_self_element", "struct Ent { key: i64, value: String }\nstruct M { entries: List[Ent] }\nimpl M {\n    fn find(self, k: i64) -> usize? {\n        for i in 0..self.entries.len() {\n            if self.entries[i].key == k { return Some(i) }\n        }\n        None\n    }\n    fn get(self, k: i64) -> ref String? {\n        if self.find(k) is Some(e) {\n            return Some(self.entries[e].value)\n        }\n        None\n    }\n}\nfn main() {\n    var m = M { entries: List.new() }\n    m.entries.push(Ent { key: 1, value: \"one\".to_string() })\n    if m.get(1) is Some(v) { println(v.as_str()) }\n}\n", Legal, "M.get"),
        ("b51_t_view_read_before_clear", "struct Ent { key: i64, value: String }\nstruct M { entries: List[Ent] }\nfn mk() -> M { var m = M { entries: List.new() }; m.entries.push(Ent { key: 1, value: \"a long value string here\".to_string() }); m }\nimpl M { fn get(self, k: i64) -> ref String? { if k == 1 { return Some(self.entries[0].value) }; None } }\nfn main() { var m = mk(); var n: usize = 0; if m.get(1) is Some(v) { n = v.len() }; m.entries.clear(); println(\"{n}\") }\n", Legal, "main"),
        ("b51_t_view_found_in_loop", "struct Ent { key: i64, value: String }\nstruct M { entries: List[Ent] }\nfn mk() -> M { var m = M { entries: List.new() }; m.entries.push(Ent { key: 1, value: \"a long value string here\".to_string() }); m }\nimpl M { fn get(self, k: i64) -> ref String? { for i in 0..self.entries.len() { if self.entries[i].key == k { return Some(self.entries[i].value) } }; None } }\nfn main() { var m = mk(); if m.get(1) is Some(v) { const n = v.len(); m.entries.push(Ent { key: 2, value: \"b\".to_string() }); println(\"{n}\") } }\n", Legal, "M.get"),
        ("b51_t_view_at_computed_index", "struct Ent { key: i64, value: String }\nstruct M { entries: List[Ent] }\nfn mk() -> M { var m = M { entries: List.new() }; m.entries.push(Ent { key: 1, value: \"a long value string here\".to_string() }); m }\nimpl M { fn get(self, k: i64) -> ref String? { if k == 1 { return Some(self.entries[k as! usize - 1].value) }; None } }\nfn main() { const m = mk(); if m.get(1) is Some(v) { println(v.as_str()) } }\n", Legal, "M.get"),
        ("b51_t_some_of_str_param", "struct Ent { key: i64, value: String }\nstruct M { entries: List[Ent] }\nfn mk() -> M { var m = M { entries: List.new() }; m.entries.push(Ent { key: 1, value: \"a long value string here\".to_string() }); m }\nfn first(s: str, k: i64) -> str? { if k == 1 { return Some(s) }; None }\nfn main() { const t = \"abc\".to_string(); if first(t.as_str(), 1) is Some(v) { println(v) } }\n", LegalPending, "first"),
        ("b51_r_view_of_local", "struct Ent { key: i64, value: String }\nstruct M { entries: List[Ent] }\nfn mk() -> M { var m = M { entries: List.new() }; m.entries.push(Ent { key: 1, value: \"a long value string here\".to_string() }); m }\nimpl M { fn get(self, k: i64) -> ref String? { const loc = mk(); if k == 1 { return Some(loc.entries[0].value) }; None } }\nfn main() { const m = mk(); if m.get(1) is Some(v) { println(v.as_str()) } }\n", IllegalUnbuilt, "M.get"),
        ("b51_r_view_of_mut_param", "struct Ent { key: i64, value: String }\nstruct M { entries: List[Ent] }\nfn mk() -> M { var m = M { entries: List.new() }; m.entries.push(Ent { key: 1, value: \"a long value string here\".to_string() }); m }\nfn get(mut m: M, k: i64) -> ref String? { if k == 1 { return Some(m.entries[0].value) }; None }\nfn main() { var m = mk(); if get(mut m, 1) is Some(v) { println(v.as_str()) } }\n", LegalPending, "get"),
        ("b51_r_view_of_param_not_origin", "struct Ent { key: i64, value: String }\nstruct M { entries: List[Ent] }\nfn mk() -> M { var m = M { entries: List.new() }; m.entries.push(Ent { key: 1, value: \"a long value string here\".to_string() }); m }\nimpl M { fn get(self, other: M, k: i64) -> ref String? { if k == 1 { return Some(other.entries[0].value) }; None } }\nfn main() { const m = mk(); const o = mk(); if m.get(o, 1) is Some(v) { println(v.as_str()) } }\n", IllegalUnbuilt, "M.get"),
        ("b51_f_index_uninitialised", "struct Ent { key: i64, value: String }\nstruct M { entries: List[Ent] }\nfn mk() -> M { var m = M { entries: List.new() }; m.entries.push(Ent { key: 1, value: \"a long value string here\".to_string() }); m }\nimpl M { fn get(self, k: i64) -> ref String? { var i: usize; if k == 1 { return Some(self.entries[i].value) }; None } }\nfn main() { const m = mk(); if m.get(1) is Some(v) { println(v.as_str()) } }\n", Illegal, "M.get"),
        ("b51_f_clear_while_view_live", "struct Ent { key: i64, value: String }\nstruct M { entries: List[Ent] }\nfn mk() -> M { var m = M { entries: List.new() }; m.entries.push(Ent { key: 1, value: \"a long value string here\".to_string() }); m }\nimpl M { fn get(self, k: i64) -> ref String? { if k == 1 { return Some(self.entries[0].value) }; None } }\nfn main() { var m = mk(); if m.get(1) is Some(v) { m.entries.clear(); println(v.as_str()) } }\n", IllegalHole, "main"),
        ("b51_f_reassign_while_view_live", "struct Ent { key: i64, value: String }\nstruct M { entries: List[Ent] }\nfn mk() -> M { var m = M { entries: List.new() }; m.entries.push(Ent { key: 1, value: \"a long value string here\".to_string() }); m }\nimpl M { fn get(self, k: i64) -> ref String? { if k == 1 { return Some(self.entries[0].value) }; None } }\nfn main() { var m = mk(); if m.get(1) is Some(v) { m = mk(); println(v.as_str()) } }\n", Illegal, "main"),
        ("b51_r_view_of_scalar_param_then_free", "struct Ent { key: i64, value: String }\nfn pick(a: i64, b: i64) -> ref i64? { if b > 0 { return Some(b) }; None }\nfn main() {\n    var l = List[Ent].new()\n    l.push(Ent { key: 123456, value: \"a long value string here\".to_string() })\n    if pick(1, l[0].key) is Some(v) {\n        l = List[Ent].new()\n        var junk = List[i64].new(); junk.push(777); junk.push(888); junk.push(999)\n        println(\"{v}\")\n    }\n}\n", IllegalUnbuiltHole, "pick"),
        ("b51_r_view_of_scalar_param_then_write", "fn pick(a: i64, b: i64) -> ref i64? { if b > 0 { return Some(b) }; None }\nfn main() {\n    var y: i64 = 5\n    if pick(1, y) is Some(v) { y = 7; println(\"{v}\") }\n}\n", IllegalUnbuiltHole, "pick"),
        ("b51_r_view_of_copy_struct_param_then_write", "copy struct P { x: i64, y: i64 }\nfn gy(p: P) -> ref i64? { if p.x > 0 { return Some(p.y) }; None }\nfn main() {\n    var p = P { x: 1, y: 123456 }\n    if gy(p) is Some(v) { p.y = 7; println(\"{v}\") }\n}\n", IllegalUnbuiltHole, "gy"),
        ("b51_r_view_of_copy_struct_param_then_free", "struct Ent { key: i64, value: String }\ncopy struct K { a: i64 }\nfn pick(k: K) -> ref i64? { return Some(k.a) }\nfn main() {\n    var l = List[K].new()\n    l.push(K { a: 123456 })\n    if pick(l[0]) is Some(v) {\n        l = List[K].new()\n        var junk = List[i64].new(); junk.push(777); junk.push(888)\n        println(\"{v}\")\n    }\n}\n", IllegalUnbuiltHole, "pick"),
    ]);
}

/// An arm of an `if is` or `match` on a scoped value or a view a call
/// returned, with no guard, whose bindings are all plain copies, takes them
/// through the loan into temporaries and ends the loan before its region
/// opens; the bindings get the copies there (oc_pat.stage). Nothing the
/// arm runs reads through the loan after. A binding of a view or a part
/// the loan still lends keeps the loan to the arm's end, as before
/// (batch 63).
#[test]
fn copy_bindings_end_their_loan() {
    pins(&[
        ("b63_t_copy_then_mut_self", "enum E { Fn(u32), Name(String), Pair(u32, u32), Other }\nstruct G { lang: Map[String, E], n: usize, names: List[String] }\nimpl G {\n    fn bump(mut self, t: u32) -> usize { self.n += t as! usize; self.n }\n    fn wipe(mut self) -> usize { self.lang = Map.new(); self.names = List.new(); 0 }\n    fn f(mut self) -> usize {\n        if self.lang.get(\"x\".to_string()) is Some(.Fn(t)) {\n            return self.bump(t)\n        }\n        0\n    }\n}\nfn main() {\n    var g = G { lang: Map.new(), n: 0, names: List.new() }\n    g.lang.insert(\"x\".to_string(), E.Fn(3))\n    g.lang.insert(\"y\".to_string(), E.Name(\"nnnnnnnnnnnnnnnnnnnn\".to_string()))\n    g.lang.insert(\"p\".to_string(), E.Pair(4, 5))\n    println(\"{g.f()}\")\n}\n", Legal, "G.f"),
        ("b63_t_copy_then_wipe_owner", "enum E { Fn(u32), Name(String), Pair(u32, u32), Other }\nstruct G { lang: Map[String, E], n: usize, names: List[String] }\nimpl G {\n    fn bump(mut self, t: u32) -> usize { self.n += t as! usize; self.n }\n    fn wipe(mut self) -> usize { self.lang = Map.new(); self.names = List.new(); 0 }\n    fn f(mut self) -> usize {\n        if self.lang.get(\"x\".to_string()) is Some(.Fn(t)) {\n            const k = self.wipe()\n            return k + t as! usize\n        }\n        0\n    }\n}\nfn main() {\n    var g = G { lang: Map.new(), n: 0, names: List.new() }\n    g.lang.insert(\"x\".to_string(), E.Fn(3))\n    g.lang.insert(\"y\".to_string(), E.Name(\"nnnnnnnnnnnnnnnnnnnn\".to_string()))\n    g.lang.insert(\"p\".to_string(), E.Pair(4, 5))\n    println(\"{g.f()}\")\n}\n", Legal, "G.f"),
        ("b63_t_two_copies_then_wipe_owner", "enum E { Fn(u32), Name(String), Pair(u32, u32), Other }\nstruct G { lang: Map[String, E], n: usize, names: List[String] }\nimpl G {\n    fn bump(mut self, t: u32) -> usize { self.n += t as! usize; self.n }\n    fn wipe(mut self) -> usize { self.lang = Map.new(); self.names = List.new(); 0 }\n    fn f(mut self) -> usize {\n        if self.lang.get(\"p\".to_string()) is Some(.Pair(a, b)) {\n            const k = self.wipe()\n            return k + a as! usize + b as! usize\n        }\n        0\n    }\n}\nfn main() {\n    var g = G { lang: Map.new(), n: 0, names: List.new() }\n    g.lang.insert(\"x\".to_string(), E.Fn(3))\n    g.lang.insert(\"y\".to_string(), E.Name(\"nnnnnnnnnnnnnnnnnnnn\".to_string()))\n    g.lang.insert(\"p\".to_string(), E.Pair(4, 5))\n    println(\"{g.f()}\")\n}\n", Legal, "G.f"),
        ("b63_f_view_binding_then_wipe_owner", "enum E { Fn(u32), Name(String), Pair(u32, u32), Other }\nstruct G { lang: Map[String, E], n: usize, names: List[String] }\nimpl G {\n    fn bump(mut self, t: u32) -> usize { self.n += t as! usize; self.n }\n    fn wipe(mut self) -> usize { self.lang = Map.new(); self.names = List.new(); 0 }\n    fn f(mut self) -> usize {\n        if self.lang.get(\"y\".to_string()) is Some(.Name(s)) {\n            const k = self.wipe()\n            return k + s.len()\n        }\n        0\n    }\n}\nfn main() {\n    var g = G { lang: Map.new(), n: 0, names: List.new() }\n    g.lang.insert(\"x\".to_string(), E.Fn(3))\n    g.lang.insert(\"y\".to_string(), E.Name(\"nnnnnnnnnnnnnnnnnnnn\".to_string()))\n    g.lang.insert(\"p\".to_string(), E.Pair(4, 5))\n    println(\"{g.f()}\")\n}\n", IllegalHole, "G.f"),
        ("b63_f_view_binding_dead_then_wipe_owner", "enum E { Fn(u32), Name(String), Pair(u32, u32), Other }\nstruct G { lang: Map[String, E], n: usize, names: List[String] }\nimpl G {\n    fn bump(mut self, t: u32) -> usize { self.n += t as! usize; self.n }\n    fn wipe(mut self) -> usize { self.lang = Map.new(); self.names = List.new(); 0 }\n    fn f(mut self) -> usize {\n        if self.lang.get(\"y\".to_string()) is Some(.Name(s)) {\n            const n = s.len()\n            const k = self.wipe()\n            return k + n\n        }\n        0\n    }\n}\nfn main() {\n    var g = G { lang: Map.new(), n: 0, names: List.new() }\n    g.lang.insert(\"x\".to_string(), E.Fn(3))\n    g.lang.insert(\"y\".to_string(), E.Name(\"nnnnnnnnnnnnnnnnnnnn\".to_string()))\n    g.lang.insert(\"p\".to_string(), E.Pair(4, 5))\n    println(\"{g.f()}\")\n}\n", LegalPending, "G.f"),
        ("b63_t_match_copy_arms_then_mut", "enum E { Fn(u32), Name(String), Pair(u32, u32), Other }\nstruct G { lang: Map[String, E], n: usize, names: List[String] }\nimpl G {\n    fn bump(mut self, t: u32) -> usize { self.n += t as! usize; self.n }\n    fn wipe(mut self) -> usize { self.lang = Map.new(); self.names = List.new(); 0 }\n    fn f(mut self) -> usize {\n        match self.lang.get(\"p\".to_string()) {\n            Some(.Fn(t)) => self.bump(t),\n            Some(.Pair(a, b)) => self.bump(a + b),\n            _ => 0,\n        }\n    }\n}\nfn main() {\n    var g = G { lang: Map.new(), n: 0, names: List.new() }\n    g.lang.insert(\"x\".to_string(), E.Fn(3))\n    g.lang.insert(\"y\".to_string(), E.Name(\"nnnnnnnnnnnnnnnnnnnn\".to_string()))\n    g.lang.insert(\"p\".to_string(), E.Pair(4, 5))\n    println(\"{g.f()}\")\n}\n", Legal, "G.f"),
        ("b63_f_match_mixed_arms_then_wipe", "enum E { Fn(u32), Name(String), Pair(u32, u32), Other }\nstruct G { lang: Map[String, E], n: usize, names: List[String] }\nimpl G {\n    fn bump(mut self, t: u32) -> usize { self.n += t as! usize; self.n }\n    fn wipe(mut self) -> usize { self.lang = Map.new(); self.names = List.new(); 0 }\n    fn f(mut self) -> usize {\n        match self.lang.get(\"y\".to_string()) {\n            Some(.Fn(t)) => self.bump(t),\n            Some(.Name(s)) => {\n                const k = self.wipe()\n                k + s.len()\n            },\n            _ => 0,\n        }\n    }\n}\nfn main() {\n    var g = G { lang: Map.new(), n: 0, names: List.new() }\n    g.lang.insert(\"x\".to_string(), E.Fn(3))\n    g.lang.insert(\"y\".to_string(), E.Name(\"nnnnnnnnnnnnnnnnnnnn\".to_string()))\n    g.lang.insert(\"p\".to_string(), E.Pair(4, 5))\n    println(\"{g.f()}\")\n}\n", IllegalHole, "G.f"),
        ("b63_t_else_after_copy_arm", "enum E { Fn(u32), Name(String), Pair(u32, u32), Other }\nstruct G { lang: Map[String, E], n: usize, names: List[String] }\nimpl G {\n    fn bump(mut self, t: u32) -> usize { self.n += t as! usize; self.n }\n    fn wipe(mut self) -> usize { self.lang = Map.new(); self.names = List.new(); 0 }\n    fn f(mut self) -> usize {\n        if self.lang.get(\"z\".to_string()) is Some(.Fn(t)) {\n            return self.bump(t)\n        } else {\n            self.wipe()\n        }\n    }\n}\nfn main() {\n    var g = G { lang: Map.new(), n: 0, names: List.new() }\n    g.lang.insert(\"x\".to_string(), E.Fn(3))\n    g.lang.insert(\"y\".to_string(), E.Name(\"nnnnnnnnnnnnnnnnnnnn\".to_string()))\n    g.lang.insert(\"p\".to_string(), E.Pair(4, 5))\n    println(\"{g.f()}\")\n}\n", Legal, "G.f"),
        ("b63_f_guarded_copy_arm", "enum E { Fn(u32), Name(String), Pair(u32, u32), Other }\nstruct G { lang: Map[String, E], n: usize, names: List[String] }\nimpl G {\n    fn bump(mut self, t: u32) -> usize { self.n += t as! usize; self.n }\n    fn wipe(mut self) -> usize { self.lang = Map.new(); self.names = List.new(); 0 }\n    fn f(mut self) -> usize {\n        match self.lang.get(\"x\".to_string()) {\n            Some(.Fn(t)) if t > 1 => self.bump(t),\n            _ => 0,\n        }\n    }\n}\nfn main() {\n    var g = G { lang: Map.new(), n: 0, names: List.new() }\n    g.lang.insert(\"x\".to_string(), E.Fn(3))\n    g.lang.insert(\"y\".to_string(), E.Name(\"nnnnnnnnnnnnnnnnnnnn\".to_string()))\n    g.lang.insert(\"p\".to_string(), E.Pair(4, 5))\n    println(\"{g.f()}\")\n}\n", LegalPending, "G.f"),
        ("b63_t_copy_arm_in_loop", "enum E { Fn(u32), Name(String), Pair(u32, u32), Other }\nstruct G { lang: Map[String, E], n: usize, names: List[String] }\nimpl G {\n    fn bump(mut self, t: u32) -> usize { self.n += t as! usize; self.n }\n    fn wipe(mut self) -> usize { self.lang = Map.new(); self.names = List.new(); 0 }\n    fn f(mut self) -> usize {\n        var k: usize = 0\n        for i in 0..3 {\n            if self.lang.get(\"x\".to_string()) is Some(.Fn(t)) {\n                k += self.bump(t)\n            }\n        }\n        k\n    }\n}\nfn main() {\n    var g = G { lang: Map.new(), n: 0, names: List.new() }\n    g.lang.insert(\"x\".to_string(), E.Fn(3))\n    g.lang.insert(\"y\".to_string(), E.Name(\"nnnnnnnnnnnnnnnnnnnn\".to_string()))\n    g.lang.insert(\"p\".to_string(), E.Pair(4, 5))\n    println(\"{g.f()}\")\n}\n", Legal, "G.f"),
        ("b63_t_var_copy_binding", "enum E { Fn(u32), Name(String), Pair(u32, u32), Other }\nstruct G { lang: Map[String, E], n: usize, names: List[String] }\nimpl G {\n    fn bump(mut self, t: u32) -> usize { self.n += t as! usize; self.n }\n    fn wipe(mut self) -> usize { self.lang = Map.new(); self.names = List.new(); 0 }\n    fn f(mut self) -> usize {\n        if self.lang.get(\"x\".to_string()) is Some(.Fn(var t)) {\n            t += 1\n            return self.bump(t)\n        }\n        0\n    }\n}\nfn main() {\n    var g = G { lang: Map.new(), n: 0, names: List.new() }\n    g.lang.insert(\"x\".to_string(), E.Fn(3))\n    g.lang.insert(\"y\".to_string(), E.Name(\"nnnnnnnnnnnnnnnnnnnn\".to_string()))\n    g.lang.insert(\"p\".to_string(), E.Pair(4, 5))\n    println(\"{g.f()}\")\n}\n", Legal, "G.f"),
    ]);
}

/// `const (x, y) = (a, b)`, a tuple literal destructured into plain
/// bindings, binds each element in turn (oc_pat.spread) when every element
/// reads only literals and parameters passed shared, lending them only
/// shared, and every view element has the same one origin: one such
/// parameter, or static text. The source gives each binding every loan of
/// the tuple; with one origin that is each binding's own, for any rule on
/// what a view may be of, a returned view's (E0613) included (review
/// 284q8l). Any other tuple stays whole, as before (batch 64).
#[test]
fn tuple_of_settled_parts_is_split() {
    pins(&[
        ("b64_t_param_elem_views", "fn see(s: str) -> usize { s.len() }\nfn first(xs: [String]) -> str { xs[0].as_str() }\nfn wipe(mut s: List[String]) -> usize { s.clear(); 0 }\nfn f(p: [String], mut q: List[String]) -> usize {\n    const (a, b) = (p[0].as_str(), p[1].as_str())\n    see(a) + see(b)\n}\nfn main() { var xs = List[String].new(); xs.push(\"hello\".to_string()); xs.push(\"wo\".to_string()); var ys = List[String].new(); ys.push(\"q\".to_string()); println(\"{f(xs[..], mut ys)}\") }\n", Legal, "f"),
        ("b64_t_param_views_then_write_other", "fn see(s: str) -> usize { s.len() }\nfn first(xs: [String]) -> str { xs[0].as_str() }\nfn wipe(mut s: List[String]) -> usize { s.clear(); 0 }\nfn f(p: [String], mut q: List[String]) -> usize {\n    const (a, b) = (p[0].as_str(), first(p))\n    const k = wipe(mut q)\n    see(a) + see(b) + k\n}\nfn main() { var xs = List[String].new(); xs.push(\"hello\".to_string()); xs.push(\"wo\".to_string()); var ys = List[String].new(); ys.push(\"q\".to_string()); println(\"{f(xs[..], mut ys)}\") }\n", Legal, "f"),
        ("b64_r_mixed_mut_view_then_write", "fn see(s: str) -> usize { s.len() }\nfn first(xs: [String]) -> str { xs[0].as_str() }\nfn wipe(mut s: List[String]) -> usize { s.clear(); 0 }\nfn f(p: [String], mut q: List[String]) -> usize {\n    const (a, b) = (p[0].as_str(), q[0].as_str())\n    q.clear()\n    see(a)\n}\nfn main() { var xs = List[String].new(); xs.push(\"hello\".to_string()); xs.push(\"wo\".to_string()); var ys = List[String].new(); ys.push(\"q\".to_string()); println(\"{f(xs[..], mut ys)}\") }\n", IllegalUnbuilt, "f"),
        ("b64_t_mut_arg_part_kept_whole", "fn see(s: str) -> usize { s.len() }\nfn first(xs: [String]) -> str { xs[0].as_str() }\nfn wipe(mut s: List[String]) -> usize { s.clear(); 0 }\nfn f(p: [String], mut q: List[String]) -> usize {\n    const (a, k) = (p[0].as_str(), wipe(mut q))\n    see(a) + k\n}\nfn main() { var xs = List[String].new(); xs.push(\"hello\".to_string()); xs.push(\"wo\".to_string()); var ys = List[String].new(); ys.push(\"q\".to_string()); println(\"{f(xs[..], mut ys)}\") }\n", Legal, "f"),
        ("b64_t_copies_and_views", "fn see(s: str) -> usize { s.len() }\nfn first(xs: [String]) -> str { xs[0].as_str() }\nfn wipe(mut s: List[String]) -> usize { s.clear(); 0 }\nfn f(p: [String], mut q: List[String]) -> usize {\n    const (a, n) = (p[1].as_str(), p.len())\n    see(a) + n\n}\nfn main() { var xs = List[String].new(); xs.push(\"hello\".to_string()); xs.push(\"wo\".to_string()); var ys = List[String].new(); ys.push(\"q\".to_string()); println(\"{f(xs[..], mut ys)}\") }\n", Legal, "f"),
        ("b64_r_literal_and_param_view", "fn see(s: str) -> usize { s.len() }\nfn first(xs: [String]) -> str { xs[0].as_str() }\nfn wipe(mut s: List[String]) -> usize { s.clear(); 0 }\nfn f(p: [String], mut q: List[String]) -> usize {\n    const (a, b) = (\"lit\", p[0].as_str())\n    see(a) + see(b)\n}\nfn main() { var xs = List[String].new(); xs.push(\"hello\".to_string()); xs.push(\"wo\".to_string()); var ys = List[String].new(); ys.push(\"q\".to_string()); println(\"{f(xs[..], mut ys)}\") }\n", LegalPending, "f"),
        ("b64_r_var_bindings", "fn see(s: str) -> usize { s.len() }\nfn first(xs: [String]) -> str { xs[0].as_str() }\nfn wipe(mut s: List[String]) -> usize { s.clear(); 0 }\nfn f(p: [String], mut q: List[String]) -> usize {\n    var (a, n) = (p[0].as_str(), 1)\n    n += 1\n    see(a) + n\n}\nfn main() { var xs = List[String].new(); xs.push(\"hello\".to_string()); xs.push(\"wo\".to_string()); var ys = List[String].new(); ys.push(\"q\".to_string()); println(\"{f(xs[..], mut ys)}\") }\n", LegalPending, "f"),
        ("b64_r_returned_view_of_other_origin", "struct S { name: String }\nimpl S {\n    fn pick(self, q: [String]) -> str {\n        const (a, b) = (q[0].as_str(), self.name.as_str())\n        b\n    }\n}\nfn main() {\n    var xs = List[String].new()\n    xs.push(\"hello\".to_string())\n    const s = S { name: \"nn\".to_string() }\n    println(s.pick(xs[..]))\n}\n", IllegalUnbuilt, "S.pick"),
        ("b64_r_returned_literal_beside_param_view", "struct S { name: String }\nimpl S {\n    fn pick(self, q: [String]) -> str {\n        const (a, b) = (\"lit\", q[0].as_str())\n        a\n    }\n}\nfn main() {\n    var xs = List[String].new()\n    xs.push(\"hello\".to_string())\n    const s = S { name: \"nn\".to_string() }\n    println(s.pick(xs[..]))\n}\n", IllegalUnbuilt, "S.pick"),
    ]);
}

/// A fixed scoped value stands for no loan, but producing it must keep
/// its effects: a fixed local's call evaluates every argument (a moved
/// place read by a choice is caught), and a borrowed value with a
/// non-copy part is never matched from an owned temporary (E0530 is not
/// lost). From an external review of the pilot (#246).
#[test]
fn fixed_values_keep_effects() {
    pins(&[
        ("fx_choice_reads_moved", "copy scoped struct V { data: str, n: usize }\nstruct R { flag: bool, s: String }\nfn consume(take r: R) {}\nfn mk(p: str) -> V { V { data: p, n: 1 } }\nfn f() -> usize {\n    const r = R { flag: true, s: String.new() }\n    consume(take r)\n    const v = mk(if r.flag { \"a\" } else { \"b\" })\n    v.n\n}\nfn main() { println(\"{f()}\") }\n", Illegal, "f"),
        ("fx_borrowed_tuple_part_moved", "fn eat(take s: String) -> usize { s.len() }\nfn f(p: (str, String)) -> usize {\n    const (_, s) = p\n    eat(take s)\n}\nfn main() { const n = f((\"a\", \"b\".to_string())); println(\"{n}\") }\n", IllegalUnbuilt, "f"),
        ("fx_borrowed_result_err_moved", "fn eat(take s: String) -> usize { s.len() }\nfn f(p: Result[str, String]) -> usize {\n    if p is Err(s) { eat(take s) } else { 0 }\n}\nfn main() { const n = f(Err(\"abc\".to_string())); println(\"{n}\") }\n", IllegalUnbuilt, "f"),
        ("fx_borrowed_result_forwarded", "fn eat(take s: String) -> usize { s.len() }\nfn f(p: Result[str, String]) -> usize {\n    match p { Err(s) => eat(take s), Ok(_) => 0, }\n}\nfn main() { const n = f(Ok(\"abc\")); println(\"{n}\") }\n", IllegalUnbuilt, "f"),
        ("fx_borrowed_result_uncalled", "fn eat(take s: String) -> usize { s.len() }\nfn f(p: Result[str, String]) -> usize {\n    match p { Err(s) => eat(take s), Ok(_) => 0, }\n}\nfn main() { println(\"done\") }\n", IllegalUnbuilt, "f"),
        ("fx_borrowed_slice_pair_moved", "fn eat(take s: String) -> usize { s.len() }\nfn f(p: ([u32], String)) -> usize {\n    match p { (xs, s) => eat(take s) + xs.len(), }\n}\nfn main() { var v = List[u32].new(); const n = f((v[..], \"b\".to_string())); println(\"{n}\") }\n", IllegalUnbuilt, "f"),
        ("fx_borrowed_result_local", "fn eat(take s: String) -> usize { s.len() }\nfn f(p: Result[str, String]) -> usize {\n    match p { Err(s) => eat(take s), Ok(_) => 0, }\n}\nfn main() { const r: Result[str, String] = Err(\"abc\".to_string()); println(\"{f(r)}\") }\n", IllegalUnbuilt, "f"),
    ]);
}

/// A value made from a borrowed parameter copies it. Where that
/// parameter has a non-copy, non-view part (`(str, String)`,
/// `Result[str, String]`), wrapping, choosing, testing or passing it in a
/// fixed value would move that part out of the caller's storage (E0530);
/// no fixed value stands for that. Forwarding the parameter itself lends
/// its grant. From an external review of the pilot (#246).
#[test]
fn fixed_values_own_nothing() {
    pins(&[
        ("fx_pack_moves_part", "fn see(q: ((str, String), bool)) -> usize { 1 }\nfn f(p: (str, String)) -> usize { see((p,true)) }\nfn main() { const r = f((\"key\", \"word\".to_string())); println(\"{r}\") }\n", IllegalUnbuilt, "f"),
        ("fx_choice_moves_part", "fn see(q: (str, String)) -> usize { 1 }\nfn f(p: (str, String)) -> usize { see(if true { p } else { p }) }\nfn main() { const r = f((\"key\", \"word\".to_string())); println(\"{r}\") }\n", IllegalUnbuilt, "f"),
        ("fx_option_moves_part", "fn see(q: Option[(str, String)]) -> usize { 1 }\nfn f(p: (str, String)) -> usize { see(Some(p)) }\nfn main() { const r = f((\"key\", \"word\".to_string())); println(\"{r}\") }\n", IllegalUnbuilt, "f"),
        ("fx_block_moves_part", "fn see(q: (str, String)) -> usize { 1 }\nfn f(p: (str, String)) -> usize { see({ p }) }\nfn main() { const r = f((\"key\", \"word\".to_string())); println(\"{r}\") }\n", IllegalUnbuilt, "f"),
        ("fx_match_moves_result", "fn see(x: Result[str, String]) -> usize { 1 }\nfn f(p: Result[str, String]) -> usize { see(match true { true => p, false => p, }) }\nfn main() { const r = f(Err(\"hi\".to_string())); println(\"{r}\") }\n", IllegalUnbuilt, "f"),
        ("fx_slice_pair_option", "fn see(q: ([u32], List[u32])?) -> usize { 5 }\nfn f(p: ([u32], List[u32])) -> usize { see(Some(p)) }\nfn main() { var a = List[u32].new(); a.push(3); const r = f((a[..], List[u32].new())); println(\"{r}\") }\n", IllegalUnbuilt, "f"),
        ("fx_is_test_moves", "fn f(p: Result[str, String]) -> usize { if Some(p) is Some(_) { 1 } else { 0 } }\nfn main() { const r = f(Err(\"hi\".to_string())); println(\"{r}\") }\n", IllegalUnbuilt, "f"),
        ("fx_is_test_slice_pair", "fn f(p: ([u32], String)) -> usize { if Some(p) is Some(_) { 1 } else { 0 } }\nfn main() { var a = List[u32].new(); const r = f((a[..], \"dog\".to_string())); println(\"{r}\") }\n", IllegalUnbuilt, "f"),
        ("fx_local_arg_option", "copy scoped struct V { data: str, n: usize }\nfn mk(q: (str, String)?) -> V { V { data: \"fixed\", n: 1 } }\nfn f(p: (str, String)) -> usize { const v = mk(Some(p)); v.n }\nfn main() { const r = f((\"hi\",String.new())); println(\"{r}\") }\n", IllegalUnbuilt, "f"),
        ("fx_local_arg_choice", "copy scoped struct V { data: str, n: usize }\nfn mk(q: (str, String)) -> V { V { data: \"fixed\", n: 1 } }\nfn f(p: (str, String)) -> usize { const v = mk(if true { p } else { p }); v.n }\nfn main() { const r = f((\"hi\",String.new())); println(\"{r}\") }\n", IllegalUnbuilt, "f"),
        ("fx_local_arg_slice_pair", "copy scoped struct V { data: str, n: usize }\nfn mk(q: ([u32], String)?) -> V { V { data: \"fixed\", n: 1 } }\nfn f(p: ([u32], String)) -> usize { const v = mk(Some(p)); v.n }\nfn main() { var a = List[u32].new(); const r = f((a[..], String.new())); println(\"{r}\") }\n", IllegalUnbuilt, "f"),
        ("fx_forward_whole_param", "fn see(q: (str, String)) -> usize { 1 }\nfn f(p: (str, String)) -> usize { see(p) }\nfn main() { const r = f((\"key\", \"word\".to_string())); println(\"{r}\") }\n", LegalPending, "f"),
        ("fx_copy_parts_wrapped", "fn see(q: Option[(str, usize)]) -> usize { if q is Some((s, n)) { s.len() + n } else { 0 } }\nfn f(p: (str, usize)) -> usize { see(Some(p)) }\nfn main() { const r = f((\"keyword\", 5)); println(\"{r}\") }\n", LegalPending, "f"),
    ]);
}

/// An enum is a copy only as declared (`copy enum`), whatever its
/// payloads (7.2). A borrowed parameter holding an ordinary enum beside a
/// view is not a fixed value: wrapping, choosing, testing, destructuring
/// or passing it to a fixed struct's constructor would move the enum out
/// of the caller's storage (E0530). The `copy enum` control is decided.
/// From an external review of the pilot (#246).
#[test]
fn fixed_values_nominal_enums() {
    pins(&[
        ("fx_enum_wrapped", "enum E { A(usize), Z }\nfn see(x: Option[(str, E)]) -> usize { 9 }\nfn f(p: (str, E)) -> usize { see(Some(p)) }\nfn main() { const r = f((\"e\", E.A(2))); println(\"{r}\") }\n", IllegalUnbuilt, "f"),
        ("fx_enum_chosen", "enum E { A(usize), Z }\nfn see(x: (str, E)) -> usize { 9 }\nfn f(p: (str, E)) -> usize { see(if false { p } else { p }) }\nfn main() { const r = f((\"e\", E.Z)); println(\"{r}\") }\n", IllegalUnbuilt, "f"),
        ("fx_enum_is_test", "enum E { A(usize), Z }\n\nfn f(p: (str, E)) -> usize { if Some(p) is Some(_) { 1 } else { 0 } }\nfn main() { const r = f((\"x\", E.Z)); println(\"{r}\") }\n", IllegalUnbuilt, "f"),
        ("fx_enum_destructured", "enum E { A(usize), Z }\nfn use_e(take e: E) -> usize { 1 }\nfn f(p: (str, E)) -> usize { const (_, e) = p; use_e(take e) }\nfn main() { const r = f((\"a\", E.A(4))); println(\"{r}\") }\n", IllegalUnbuilt, "f"),
        ("fx_enum_fixed_local", "copy scoped struct V { data: str, n: usize }\nenum E { A(usize), Z }\nfn mk(x: (str, E)?) -> V { V { data: \"x\", n: 1 } }\nfn f(p: (str, E)) -> usize { const a = mk(Some(p)); a.n }\nfn main() { const r = f((\"a\", E.Z)); println(\"{r}\") }\n", IllegalUnbuilt, "f"),
        ("fx_enum_nested_is", "enum E { A(usize), Z }\n\nfn f(p: ([u32], E?)) -> usize { if Some(p) is Some(_) { 2 } else { 0 } }\nfn main() { var xs = List[u32].new(); xs.push(3); const r = f((xs[..], Some(E.Z))); println(\"{r}\") }\n", IllegalUnbuilt, "f"),
        ("fx_copy_enum_wrapped", "copy enum E { A(usize), Z }\nfn see(x: Option[(str, E)]) -> usize { 9 }\nfn f(p: (str, E)) -> usize { see(Some(p)) }\nfn main() { const r = f((\"e\", E.A(2))); println(\"{r}\") }\n", Legal, "f"),
    ]);
}

/// An array argument is lent by address and stays borrowed through the
/// later arguments. A fixed scoped local set by a call stands for no
/// loan, so it may not take one: moving or growing the array's owner in a
/// later argument reads freed storage, which both checkers allow (#217;
/// the compiled run differs from the interpreter). From an external
/// review of the pilot (#246).
#[test]
fn fixed_locals_keep_array_loans() {
    pins(&[
        ("fx_array_arg_owner_moved", "copy scoped struct V { data: str, n: usize }\nstruct A { a: [usize; 2], s: String }\nfn mk(p: str, a: [usize; 2], take y: String) -> V { V { data: p, n: a[0] } }\nfn change(take x: A) -> String { x.s }\nfn f() -> usize { const x = A { a: [3, 4], s: String.new() }; const v = mk(\"p\", x.a, change(take x)); v.n }\nfn main() { const n = f(); println(\"{n}\") }\n", IllegalUnbuiltHole, "f"),
        ("fx_array_arg_list_grown", "copy scoped struct V { data: str, n: usize }\nstruct A { a: [usize; 2], s: String }\nfn mk(p: str, a: [usize; 2], take y: String) -> V { V { data: p, n: a[0] } }\nfn change(mut x: List[A]) -> String { x.clear(); for i in 0..512 { x.push(A { a: [9, 8], s: String.new() }) }; String.new() }\nfn f() -> usize { var x = List[A].new(); x.push(A { a: [3, 4], s: String.new() }); ref t = x[0]; const v = mk(\"p\", t.a, change(mut x)); v.n }\nfn main() { const n = f(); println(\"{n}\") }\n", IllegalUnbuiltHole, "f"),
        ("fx_array_arg_returned_ref", "copy scoped struct V { data: str, n: usize }\nstruct A { a: [usize; 2], s: String }\nfn mk(p: str, a: [usize; 2], take y: String) -> V { V { data: p, n: a[0] } }\nfn change(mut x: List[A]) -> String { x.clear(); for i in 0..512 { x.push(A { a: [9, 8], s: String.new() }) }; String.new() }\nfn top(x: List[A]) -> ref A { x[0] }\nfn f() -> usize { var x = List[A].new(); x.push(A { a: [3, 4], s: String.new() }); ref t = top(x); const v = mk(\"p\", t.a, change(mut x)); v.n }\nfn main() { const n = f(); println(\"{n}\") }\n", IllegalUnbuiltHole, "f"),
    ]);
}

/// A scoped value whose views are all text literals is built into a
/// temporary with no loans; arms, statements and early exits are lowered
/// as usual (gate 3 S5b).
#[test]
fn s5b_static_scoped_values() {
    pins(&[
        ("s5b_t_arm_with_statements", "copy enum Op { Eq, Ne, Lt }\nfn eat(take s: String) {}\nfn f(op: Op) -> usize {\n    var n = 0\n    const (a, b) = match op {\n        .Eq => {\n            n += 1\n            (\"lit\", \"z\")\n        },\n        _ => (\"x\", \"y\"),\n    }\n    a.len() + b.len() + n\n}\nfn main() { println(\"{f(Op.Eq)} {f(Op.Ne)}\") }\n", Legal, "f"),
        ("s5b_t_early_return_arm", "copy enum Op { Eq, Ne, Lt }\nfn eat(take s: String) {}\nfn f(op: Op) -> usize {\n    const (a, b) = match op {\n        .Eq => (\"lit\", \"z\"),\n        _ => return 7,\n    }\n    a.len() + b.len()\n}\nfn main() { println(\"{f(Op.Eq)} {f(Op.Ne)}\") }\n", Legal, "f"),
        ("s5b_t_owned_part_moved_out", "copy enum Op { Eq, Ne, Lt }\nfn eat(take s: String) {}\nfn f(op: Op) -> usize {\n    const (a, s) = match op {\n        .Eq => (\"lit\", \"own\".to_string()),\n        _ => (\"x\", \"yy\".to_string()),\n    }\n    eat(take s)\n    a.len()\n}\nfn main() { println(\"{f(Op.Eq)} {f(Op.Ne)}\") }\n", Legal, "f"),
        ("s5b_t_option_literal", "copy enum Op { Eq, Ne, Lt }\nfn eat(take s: String) {}\nfn f(op: Op) -> usize {\n    const o: str? = match op {\n        .Eq => Some(\"a\"),\n        _ => None,\n    }\n    if o is Some(t) { t.len() } else { 0 }\n}\nfn main() { println(\"{f(Op.Eq)} {f(Op.Ne)}\") }\n", LegalPending, "f"),
        ("s5b_f_arm_moves_then_used", "copy enum Op { Eq, Ne, Lt }\nfn eat(take s: String) {}\nfn f(op: Op) -> usize {\n    var s = \"q\".to_string()\n    const (a, b) = match op {\n        .Eq => {\n            eat(take s)\n            (\"lit\", \"z\")\n        },\n        _ => (\"x\", \"y\"),\n    }\n    a.len() + b.len() + s.len()\n}\nfn main() { println(\"{f(Op.Eq)} {f(Op.Ne)}\") }\n", Illegal, "f"),
        ("s5b_f_mixed_view_of_local", "copy enum Op { Eq, Ne, Lt }\nfn eat(take s: String) {}\nfn f(op: Op) -> usize {\n    var s = \"hello\".to_string()\n    const (a, b) = match op {\n        .Eq => (\"lit\", s.as_str()),\n        _ => (\"x\", \"y\"),\n    }\n    s.clear()\n    a.len() + b.len()\n}\nfn main() { println(\"{f(Op.Eq)} {f(Op.Ne)}\") }\n", IllegalUnbuilt, "f"),
        ("s5b_f_owned_part_used_after_move", "copy enum Op { Eq, Ne, Lt }\nfn eat(take s: String) {}\nfn f(op: Op) -> usize {\n    const (a, s) = match op {\n        .Eq => (\"lit\", \"own\".to_string()),\n        _ => (\"x\", \"yy\".to_string()),\n    }\n    eat(take s)\n    a.len() + s.len()\n}\nfn main() { println(\"{f(Op.Eq)} {f(Op.Ne)}\") }\n", Illegal, "f"),
        ("s5b_f_view_of_param_string_mut", "copy enum Op { Eq, Ne, Lt }\nfn eat(take s: String) {}\nfn g(mut s: String, op: Op) -> usize {\n    const (a, b) = match op {\n        .Eq => (\"lit\", s.as_str()),\n        _ => (\"x\", \"y\"),\n    }\n    s.clear()\n    a.len() + b.len()\n}\nfn f(op: Op) -> usize {\n    var s = \"abc\".to_string()\n    g(mut s, op)\n}\nfn main() { println(\"{f(Op.Eq)} {f(Op.Ne)}\") }\n", IllegalUnbuilt, "g"),
    ]);
}

/// Programs from an external review of the S5 series (#246). A fixed
/// scoped call result must not let its arguments go unevaluated (a move
/// erased, a callee dependency lost from the census); a borrowed non-copy
/// aggregate must not be moved by value; a callee declared later must not
/// crash the build; a carried view must not stand for a result its origin
/// cannot hold. Each was accepted or crashed by a draft and is refused or
/// rejected here.
#[test]
fn s5_review_regressions() {
    pins(&[
        ("rv_move_erased", "fn pick(a: str, take s: String) -> str? { if s.len() > 0 { Some(a) } else { None } }\ncopy scoped struct V { data: str, n: usize }\nfn mk(t: str?) -> V { V { data: \"x\", n: 1 } }\nfn f(p: str) -> usize {\n    var s = \"abc\".to_string()\n    const x = s.as_str()\n    const v = mk(pick(p, take s))\n    x.len() + v.n\n}\nfn main() {\n    const a = \"zz\"\n    println(\"{f(a)}\")\n}\n", IllegalUnbuilt, "f"),
        ("rv_move_erased_use_after", "fn pick(a: str, take s: String) -> str? { if s.len() > 0 { Some(a) } else { None } }\ncopy scoped struct V { data: str, n: usize }\nfn mk(t: str?) -> V { V { data: \"x\", n: 1 } }\nfn f(p: str) -> usize {\n    var s = \"abc\".to_string()\n    const v = mk(pick(p, take s))\n    s.len() + v.n\n}\nfn main() {\n    const a = \"zz\"\n    println(\"{f(a)}\")\n}\n", IllegalUnbuilt, "f"),
        ("rv_borrowed_result_moved", "fn f(p: Result[str, String]) -> usize {\n    const q = p\n    1\n}\nfn main() { const r: Result[str, String] = Ok(\"a\"); println(\"{f(r)}\") }\n", IllegalUnbuilt, "f"),
        ("rv_borrowed_tuple_moved", "fn f(p: (str, String?)) -> usize {\n    const q = p\n    1\n}\nfn main() { const r = (\"a\", Some(\"b\".to_string())); println(\"{f(r)}\") }\n", IllegalUnbuilt, "f"),
        ("rv_order_panic", "fn f(a: str) -> usize {\n    const t = pick(a, 1)\n    if t is Some(u) { u.len() } else { 0 }\n}\nfn pick(a: str, n: usize) -> str? { if n > 0 { Some(a) } else { None } }\n\nfn main() {\n    const a = \"zz\"\n    println(\"{f(a)}\")\n}\n", LegalPending, "f"),
        ("rv_carried_unit_origin", "copy struct U {}\nfn view(u: U) -> str? { None }\nfn f(u: U) -> usize { view(u).unwrap_or(\"x\").len() }\nfn main() { println(\"{f(U {})}\") }\n", LegalPending, "f"),
        ("rv_census_refused_callee", "fn pick(a: str, take s: String) -> str? { if s.len() > 0 { Some(a) } else { None } }\ncopy scoped struct V { data: str, n: usize }\nfn mk(t: str?) -> V { V { data: \"x\", n: 1 } }\nfn made() -> String {\n    var s = String.new()\n    for c in \"abc\".chars() { s.push(c) }\n    s\n}\nfn f(p: str) -> usize {\n    const v = mk(pick(p, made()))\n    v.n\n}\nfn main() {\n    const a = \"zz\"\n    println(\"{f(a)}\")\n}\n", LegalPending, "f"),
    ]);
}

/// A handed `str` field or payload chosen among text literals by
/// `if`, `match` or a block views nothing. The choice is evaluated for
/// its conditions, statements and early exits.
#[test]
fn handed_str_field_chosen_among_literals() {
    pins(&[
        ("hf_block_statements", "fn f(xs: List[usize]) -> str? {\n    Some({\n        var n: usize = 0\n        for x in xs { n += x }\n        if n > 2 { \"big\" } else { \"small\" }\n    })\n}\nfn main() {\n    var xs = List[usize].new()\n    xs.push(5)\n    match f(xs) {\n        Some(_) => println(\"some\"),\n        None => println(\"none\"),\n    }\n}\n", Legal, "f"),
        ("hf_cond_lends_mut", "fn bump(mut n: usize) -> bool { n += 1\n    n > 1 }\nfn f(mut n: usize) -> str? {\n    Some(if bump(mut n) { \"high\" } else { \"low\" })\n}\nfn main() {\n    var n: usize = 1\n    match f(mut n) {\n        Some(_) => println(\"some\"),\n        None => println(\"none\"),\n    }\n    println(\"{n}\")\n}\n", Legal, "f"),
        ("hf_cond_reads_list", "fn f(xs: List[usize]) -> str? {\n    Some(if xs.len() > 1 { \"many\" } else { \"few\" })\n}\nfn main() {\n    var xs = List[usize].new()\n    xs.push(1)\n    match f(xs) {\n        Some(_) => println(\"some\"),\n        None => println(\"none\"),\n    }\n}\n", Legal, "f"),
        ("hf_struct_field_if", "copy scoped struct V { data: str, n: usize }\nfn mk(p: str, big: bool) -> V {\n    V { data: if big { \"big\" } else { \"small\" }, n: p.len() }\n}\nfn main() {\n    const v = mk(\"abc\", true)\n    println(\"{v.n}\")\n}\n", Legal, "mk"),
        ("hf_written_order_read_then_move", "copy scoped struct V { data: str, n: usize }\nfn eat(take xs: List[usize]) -> bool { xs.len() > 1 }\nfn mk(p: str) -> V {\n    var xs = List[usize].new()\n    xs.push(p.len())\n    V { n: xs.len(), data: if eat(take xs) { \"many\" } else { \"few\" } }\n}\nfn main() {\n    const v = mk(\"abc\")\n    println(\"{v.n}\")\n}\n", Legal, "mk"),
    ]);
}

/// The same, where the function is valid and its caller is still
/// refused: the scoped call borrows a temporary.
#[test]
fn handed_str_field_chosen_callers_pending() {
    pins(&[
        ("hf_option_if", "fn f(wide: bool, denied: bool) -> str? {\n    if !denied {\n        return None\n    }\n    Some(if wide { \"outside\" } else { \"private\" })\n}\nfn main() {\n    match f(true, true) {\n        Some(_) => println(\"some\"),\n        None => println(\"none\"),\n    }\n}\n", LegalPending, "f"),
        ("hf_option_match", "fn f(k: usize) -> str? {\n    Some(match k {\n        0 => \"zero\",\n        1 => \"one\",\n        _ => \"many\",\n    })\n}\nfn main() {\n    match f(7) {\n        Some(_) => println(\"some\"),\n        None => println(\"none\"),\n    }\n}\n", LegalPending, "f"),
        ("hf_arm_returns", "fn f(k: usize) -> str? {\n    Some(match k {\n        0 => \"zero\",\n        1 => return None,\n        _ => \"many\",\n    })\n}\nfn main() {\n    match f(1) {\n        Some(_) => println(\"some\"),\n        None => println(\"none\"),\n    }\n}\n", LegalPending, "f"),
        ("hf_nested_choice", "fn f(a: bool, b: bool) -> str? {\n    Some(if a { if b { \"x\" } else { return None } } else { \"y\" })\n}\nfn main() {\n    match f(true, false) {\n        Some(_) => println(\"some\"),\n        None => println(\"none\"),\n    }\n}\n", LegalPending, "f"),
    ]);
}

/// The choice's effects still count, in the order the fields are
/// written: a move in its condition before a later field or choice reads
/// the value, a second move in an arm, a view of a local in an arm. Both
/// checkers reject each one.
#[test]
fn handed_str_field_chosen_rejected() {
    pins(&[
        ("hf_cond_moves_then_field_reads", "copy scoped struct V { data: str, n: usize }\nfn eat(take xs: List[usize]) -> bool { xs.len() > 1 }\nfn mk(p: str) -> V {\n    var xs = List[usize].new()\n    xs.push(p.len())\n    V { data: if eat(take xs) { \"many\" } else { \"few\" }, n: xs.len() }\n}\nfn main() {\n    const v = mk(\"abc\")\n    println(\"{v.n}\")\n}\n", Illegal, "mk"),
        ("hf_arm_moves_twice", "fn eat(take xs: List[usize]) -> bool { xs.len() > 1 }\nfn f(k: bool) -> str? {\n    var xs = List[usize].new()\n    xs.push(1)\n    Some(if eat(take xs) { if eat(take xs) { \"a\" } else { \"b\" } } else { \"c\" })\n}\nfn main() {\n    match f(true) {\n        Some(_) => println(\"some\"),\n        None => println(\"none\"),\n    }\n}\n", IllegalUnbuilt, "f"),
        ("hf_arm_views_local", "fn f(k: bool) -> str? {\n    const s = \"local\".to_string()\n    Some(if k { s.as_str() } else { \"lit\" })\n}\nfn main() {\n    match f(true) {\n        Some(_) => println(\"some\"),\n        None => println(\"none\"),\n    }\n}\n", IllegalUnbuilt, "f"),
        ("hf_written_order_move_then_read", "copy scoped struct V { n: usize, data: str }\nfn eat(take xs: List[usize]) -> bool { xs.len() > 1 }\nfn mk(p: str) -> V {\n    var xs = List[usize].new()\n    xs.push(p.len())\n    V { data: if eat(take xs) { \"many\" } else { \"few\" }, n: xs.len() }\n}\nfn main() {\n    const v = mk(\"abc\")\n    println(\"{v.n}\")\n}\n", Illegal, "mk"),
        ("hf_second_choice_reads_moved", "copy scoped struct W { a: str, b: str }\nfn eat(take xs: List[usize]) -> bool { xs.len() > 1 }\nfn mk(p: str) -> W {\n    var xs = List[usize].new()\n    xs.push(p.len())\n    W { a: if eat(take xs) { \"many\" } else { \"few\" }, b: if xs.len() > 0 { \"some\" } else { \"none\" } }\n}\nfn main() {\n    const w = mk(\"abc\")\n    println(\"{w.a.len()}\")\n}\n", IllegalUnbuilt, "mk"),
    ]);
}

/// A guard inside the choice changes the list between two tests of an
/// element reached through a slice local. Both checkers accept each
/// program and the compiled run panics with no arm matched (#217).
#[test]
fn handed_str_field_chosen_guard_changes_list() {
    pins(&[
        ("hf_guard_changes_list_in_struct", "copy scoped struct V { data: str, n: usize }\ncopy enum A { B(usize), T(usize) }\nfn wipe(mut xs: List[A]) -> bool { xs.clear()\n    for j in 0..512 { xs.push(A.T(9)) }\n    false }\nfn mk(p: str) -> V {\n    var xs = List[A].new()\n    xs.push(A.B(4))\n    const s = xs[..]\n    V { data: match s[0] {\n        .B(e) if wipe(mut xs) => \"first\",\n        .B(e) => \"second\",\n        .T(e) => \"third\",\n    }, n: p.len() }\n}\nfn main() {\n    const v = mk(\"abc\")\n    println(\"{v.n}\")\n}\n", IllegalHole, "mk"),
        ("hf_guard_changes_list_in_option", "copy enum A { B(usize), T(usize) }\nfn wipe(mut xs: List[A]) -> bool { xs.clear()\n    for j in 0..512 { xs.push(A.T(9)) }\n    false }\nfn f() -> str? {\n    var xs = List[A].new()\n    xs.push(A.B(4))\n    const s = xs[..]\n    Some(match s[0] {\n        .B(e) if wipe(mut xs) => \"first\",\n        .B(e) => \"second\",\n        .T(e) => \"third\",\n    })\n}\nfn main() {\n    match f() {\n        Some(_) => println(\"some\"),\n        None => println(\"none\"),\n    }\n}\n", IllegalUnbuiltHole, "f"),
    ]);
}

/// A literal scoped value a function hands back may carry an integer
/// part above the largest i64 too. The function is valid; its caller is
/// still refused, because the scoped call borrows a temporary. A use
/// after a move before the literal is handed is still rejected.
#[test]
fn wide_integer_part_in_a_handed_literal() {
    pins(&[
        ("il_handed_wide_literal", "fn f(k: bool) -> (str, u64)? {\n    if k {\n        return None\n    }\n    Some((\"top\", 18446744073709551615))\n}\nfn main() {\n    match f(false) {\n        Some(_) => println(\"some\"),\n        None => println(\"none\"),\n    }\n}\n", LegalPending, "f"),
        ("il_handed_wide_after_move", "fn eat(take xs: List[u64]) -> usize { xs.len() }\nfn f(k: bool) -> (str, u64)? {\n    var xs = List[u64].new()\n    xs.push(1)\n    const n = eat(take xs)\n    if k {\n        return None\n    }\n    println(\"{xs.len() + n}\")\n    Some((\"top\", 9223372036854775808))\n}\nfn main() {\n    match f(false) {\n        Some(_) => println(\"some\"),\n        None => println(\"none\"),\n    }\n}\n", IllegalUnbuilt, "f"),
    ]);
}

/// `const (g, n) = match m { .. }` whose every view is static text is
/// built by the ordinary lowering, each arm on its own path, also where
/// the choice has no effects. Moves in an arm or before the scrutinee are
/// still caught, and so is a guard that clears a slice's list (#217).
#[test]
fn static_text_tuples_taken_apart() {
    pins(&[
        ("tp_match", "fn f(m: str) -> usize {\n    const (g, n) = match m {\n        \"len\" => (\"Len\", 0),\n        _ => (\"ByteAt\", 1),\n    }\n    g.len() + n\n}\nfn main() {\n    const n = f(\"len\")\n    println(\"{n}\")\n}\n", Legal, "f"),
        ("tp_match_three_parts", "copy enum T { I(usize), B }\nfn w(t: T) -> usize { match t { .I(n) => n, .B => 9 } }\nfn f(m: str) -> usize {\n    const (g, n, t) = match m {\n        \"len\" => (\"Len\", 0, T.I(4)),\n        \"is\" => (\"Is\", 0, T.B),\n        _ => (\"ByteAt\", 1, T.I(8)),\n    }\n    g.len() + n + w(t)\n}\nfn main() {\n    const n = f(\"len\")\n    println(\"{n}\")\n}\n", Legal, "f"),
        ("tp_passed_on", "fn w(a: str, n: usize) -> usize { a.len() + n }\nfn f(m: str) -> usize {\n    const (g, n) = match m {\n        \"len\" => (\"Len\", 0),\n        _ => (\"ByteAt\", 1),\n    }\n    w(g, n)\n}\nfn main() {\n    const n = f(\"len\")\n    println(\"{n}\")\n}\n", Legal, "f"),
        ("tp_if", "fn f(k: usize) -> usize {\n    const (g, n) = if k == 0 { (\"zero\", 1) } else { (\"other\", 2) }\n    g.len() + n\n}\nfn main() {\n    const n = f(0)\n    println(\"{n}\")\n}\n", Legal, "f"),
        ("tp_early_return", "fn f(m: str) -> usize {\n    const (g, n) = match m {\n        \"len\" => (\"Len\", 0),\n        \"no\" => return 7,\n        _ => (\"ByteAt\", 1),\n    }\n    g.len() + n\n}\nfn main() {\n    const n = f(\"no\")\n    println(\"{n}\")\n}\n", Legal, "f"),
        ("tp_moved_in_an_arm", "fn eat(take s: String) -> usize { s.len() }\nfn f(m: str) -> usize {\n    const s = \"ab\".to_string()\n    const (g, n) = match m {\n        \"len\" => (\"Len\", eat(take s)),\n        _ => (\"ByteAt\", 1),\n    }\n    g.len() + n + s.len()\n}\nfn main() {\n    const n = f(\"len\")\n    println(\"{n}\")\n}\n", Illegal, "f"),
        ("tp_moved_before_the_scrutinee", "fn eat(take s: String) -> usize { s.len() }\nfn f() -> usize {\n    const s = \"len\".to_string()\n    const k = eat(take s)\n    const (g, n) = match s.as_str() {\n        \"len\" => (\"Len\", 0),\n        _ => (\"ByteAt\", 1),\n    }\n    g.len() + n + k\n}\nfn main() {\n    const n = f()\n    println(\"{n}\")\n}\n", Illegal, "f"),
        ("tp_guard_clears_the_slices_list", "copy enum K { B(usize), D(usize) }\nfn wipe(mut xs: List[K]) -> bool { xs.clear()\n    for j in 0..512 { xs.push(K.D(9)) }\n    false }\nfn f() -> usize {\n    var l = List[K].new()\n    l.push(K.B(4))\n    const v = l[..]\n    const (g, n) = match v[0] {\n        .B(e) if wipe(mut l) => (\"a\", 1),\n        .B(e) => (\"bb\", e),\n        .D(e) => (\"ccc\", 3),\n    }\n    g.len() + n\n}\nfn main() {\n    const n = f()\n    println(\"{n}\")\n}\n", IllegalHole, "f"),
    ]);
}

/// `const v = match s { Some(y) => Some(y.as_str()), None => None }`: a
/// `const` option has a slot of its own, set through the ordinary branches.
/// Every view put in it must be fixed where it is made, so the slot holds
/// no loan, and it may not outlive a `ref` a view was made through
/// (E0614). A name bound to a view in it borrows from the `const` too
/// (E0613, E0614), which is not recorded, so such a name is still refused,
/// as are options of a local's or a `mut` parameter's part.
#[test]
fn const_options_of_fixed_views() {
    pins(&[
        ("ip_literal", "fn g(t: str?) -> usize { if t is Some(x) { x.len() } else { 0 } }\nfn f(s: String?) -> usize {\n    const v = if s is Some(_) { Some(\"lit\") } else { None }\n    g(v)\n}\nfn go(s: String) -> usize { f(Some(s.clone())) }\nfn main() {\n    const n = go(\"ab\".to_string())\n    println(\"{n}\")\n}\n", Legal, "f"),
        ("ip_none", "fn g(t: str?) -> usize { if t is Some(x) { x.len() } else { 0 } }\nfn f(s: String?) -> usize {\n    const v: str? = None\n    g(v)\n}\nfn go(s: String) -> usize { f(Some(s.clone())) }\nfn main() {\n    const n = go(\"ab\".to_string())\n    println(\"{n}\")\n}\n", Legal, "f"),
        ("ip_param_text", "fn g(t: str?) -> usize { if t is Some(x) { x.len() } else { 0 } }\nfn f(s: String) -> usize {\n    const v = Some(s.as_str())\n    g(v)\n}\nfn main() {\n    const n = f(\"ab\".to_string())\n    println(\"{n}\")\n}\n", Legal, "f"),
        ("ip_from_match", "fn g(t: str?) -> usize { if t is Some(x) { x.len() } else { 0 } }\nfn f(s: String?) -> usize {\n    const v = match s {\n        Some(y) => Some(y.as_str()),\n        None => None,\n    }\n    g(v)\n}\nfn go(s: String) -> usize { f(Some(s.clone())) }\nfn main() {\n    const n = go(\"ab\".to_string())\n    println(\"{n}\")\n}\n", Legal, "f"),
        ("ip_in_a_loop", "enum Pc { Text(String), Interp(usize, String?) }\nfn mk() -> List[Pc] {\n    var ps = List[Pc].new()\n    ps.push(Pc.Text(\"t\".to_string()))\n    ps.push(Pc.Interp(1, Some(\"abc\".to_string())))\n    ps.push(Pc.Interp(2, None))\n    ps\n}\nfn g(t: str?) -> usize { if t is Some(x) { x.len() } else { 0 } }\nfn f(ps: [Pc]) -> usize {\n    var k: usize = 0\n    for p in ps {\n        match p {\n            .Text(t) => { k += t.len() },\n            .Interp(x, spec) => {\n                const sp = match spec {\n                    Some(y) => Some(y.as_str()),\n                    None => None,\n                }\n                k += x + g(sp)\n            },\n        }\n    }\n    k\n}\nfn go() -> usize {\n    const ps = mk()\n    f(ps[..])\n}\nfn main() {\n    const n = go()\n    println(\"{n}\")\n}\n", Legal, "f"),
        ("ip_used_twice", "fn g(t: str?) -> usize { if t is Some(x) { x.len() } else { 0 } }\nfn f(s: String?) -> usize {\n    const v = match s {\n        Some(y) => Some(y.as_str()),\n        None => None,\n    }\n    g(v) + g(v)\n}\nfn go(s: String) -> usize { f(Some(s.clone())) }\nfn main() {\n    const n = go(\"ab\".to_string())\n    println(\"{n}\")\n}\n", Legal, "f"),
        ("ip_matched", "fn g(t: str?) -> usize { if t is Some(x) { x.len() } else { 0 } }\nfn f(s: String?) -> usize {\n    const v = match s {\n        Some(y) => Some(y.as_str()),\n        None => None,\n    }\n    if v is Some(x) { x.len() } else { 9 }\n}\nfn go(s: String) -> usize { f(Some(s.clone())) }\nfn main() {\n    const n = go(\"ab\".to_string())\n    println(\"{n}\")\n}\n", LegalPending, "f"),
        ("ip_copied", "fn g(t: str?) -> usize { if t is Some(x) { x.len() } else { 0 } }\nfn f(s: String?) -> usize {\n    const v = match s {\n        Some(y) => Some(y.as_str()),\n        None => None,\n    }\n    const w = v\n    g(w) + g(v)\n}\nfn go(s: String) -> usize { f(Some(s.clone())) }\nfn main() {\n    const n = go(\"ab\".to_string())\n    println(\"{n}\")\n}\n", Legal, "f"),
        ("ip_param_copied", "fn g(t: str?) -> usize { if t is Some(x) { x.len() } else { 0 } }\nfn f(t: str?) -> usize {\n    const v = t\n    g(v)\n}\nfn main() {\n    const n = f(Some(\"abc\"))\n    println(\"{n}\")\n}\n", Legal, "f"),
        ("ip_compared", "fn f(s: String?) -> bool {\n    const v = match s {\n        Some(y) => Some(y.as_str()),\n        None => None,\n    }\n    v == Some(\"ab\")\n}\nfn go(s: String) -> bool { f(Some(s.clone())) }\nfn main() {\n    const n = go(\"ab\".to_string())\n    println(\"{n}\")\n}\n", Legal, "f"),
        ("ip_nested_if", "fn g(t: str?) -> usize { if t is Some(x) { x.len() } else { 0 } }\nfn f(s: String?) -> usize {\n    const v = match s {\n        Some(y) => if y.len() == 2 { Some(y.as_str()) } else { Some(\"x\") },\n        None => None,\n    }\n    g(v)\n}\nfn go(s: String) -> usize { f(Some(s.clone())) }\nfn main() {\n    const n = go(\"ab\".to_string())\n    println(\"{n}\")\n}\n", Legal, "f"),
        ("ip_arm_returns", "fn g(t: str?) -> usize { if t is Some(x) { x.len() } else { 0 } }\nfn f(s: String?) -> usize {\n    const v = match s {\n        Some(y) => Some(y.as_str()),\n        None => return 7,\n    }\n    g(v)\n}\nfn go(s: String) -> usize { f(Some(s.clone())) }\nfn main() {\n    const n = go(\"ab\".to_string())\n    println(\"{n}\")\n}\n", Legal, "f"),
        ("ip_closure", "fn g(t: str?) -> usize { if t is Some(x) { x.len() } else { 0 } }\nfn f(s: String?) -> usize {\n    const v = match s {\n        Some(y) => Some(y.as_str()),\n        None => None,\n    }\n    const k = () => g(v)\n    k()\n}\nfn go(s: String) -> usize { f(Some(s.clone())) }\nfn main() {\n    const n = go(\"ab\".to_string())\n    println(\"{n}\")\n}\n", Legal, "f"),
        ("ip_loop_const", "fn g(t: str?) -> usize { if t is Some(x) { x.len() } else { 0 } }\nfn f(xs: List[String]) -> usize {\n    var k: usize = 0\n    for x in xs {\n        const v = if x.len() > 2 { Some(x.as_str()) } else { None }\n        if v is None { continue }\n        k += g(v)\n    }\n    k\n}\nfn go() -> usize {\n    var l = List[String].new()\n    l.push(\"abc\".to_string())\n    l.push(\"d\".to_string())\n    f(l)\n}\nfn main() {\n    const n = go()\n    println(\"{n}\")\n}\n", Legal, "f"),
        ("ip_name_in_block", "fn g(t: str?) -> usize { if t is Some(x) { x.len() } else { 0 } }\nfn f(s: String) -> usize {\n    const v = {\n        const n = s.as_str()\n        Some(n)\n    }\n    g(v)\n}\nfn main() {\n    const n = f(\"ab\".to_string())\n    println(\"{n}\")\n}\n", Legal, "f"),
        ("ip_within_ref", "struct A { v: usize }\nfn h(xs: [A]?) -> usize { if xs is Some(ys) { ys.len() } else { 0 } }\nenum N { Call(usize, List[A]), Other }\nstruct Src { ns: List[N] }\nfn mk() -> Src {\n    var a = List[A].new()\n    a.push(A { v: 4 })\n    var ns = List[N].new()\n    ns.push(N.Call(1, a))\n    Src { ns: ns }\n}\nfn at(s: Src, i: usize) -> ref N { s.ns[i] }\nfn f(s: Src) -> usize {\n    const e = at(s, 0)\n    const v = match e {\n        .Call(k, args) => Some(args[..]),\n        .Other => None,\n    }\n    h(v)\n}\nfn main() {\n    const n = f(mk())\n    println(\"{n}\")\n}\n", Legal, "f"),
        ("ip_ref_outside_block", "struct A { v: usize }\nfn h(xs: [A]?) -> usize { if xs is Some(ys) { ys.len() } else { 0 } }\nenum N { Call(usize, List[A]), Other }\nstruct Src { ns: List[N] }\nfn mk() -> Src {\n    var a = List[A].new()\n    a.push(A { v: 4 })\n    var ns = List[N].new()\n    ns.push(N.Call(1, a))\n    Src { ns: ns }\n}\nfn at(s: Src, i: usize) -> ref N { s.ns[i] }\nfn f(s: Src) -> usize {\n    const e = at(s, 0)\n    const v = {\n        const w = match e {\n            .Call(k, args) => Some(args[..]),\n            .Other => None,\n        }\n        w\n    }\n    h(v)\n}\nfn main() {\n    const n = f(mk())\n    println(\"{n}\")\n}\n", Legal, "f"),
        ("ip_match_lent", "fn g(t: str?) -> usize { if t is Some(x) { x.len() } else { 0 } }\nfn f(s: String?) -> usize {\n    g(match s {\n        Some(y) => Some(y.as_str()),\n        None => None,\n    })\n}\nfn go(s: String) -> usize { f(Some(s.clone())) }\nfn main() {\n    const n = go(\"ab\".to_string())\n    println(\"{n}\")\n}\n", LegalPending, "f"),
        ("ip_moved_in_one_arm", "fn g(t: str?) -> usize { if t is Some(x) { x.len() } else { 0 } }\nfn eat(take s: String) -> usize { s.len() }\nfn f(s: String?) -> usize {\n    const o = \"zz\".to_string()\n    const v = match s {\n        Some(y) => Some(y.as_str()),\n        None => { const n = eat(take o)\n            None },\n    }\n    g(v) + o.len()\n}\nfn go(s: String) -> usize { f(Some(s.clone())) }\nfn main() {\n    const n = go(\"ab\".to_string())\n    println(\"{n}\")\n}\n", Illegal, "f"),
        ("ip_moved_in_arm", "fn g(t: str?) -> usize { if t is Some(x) { x.len() } else { 0 } }\nfn eat(take s: String) -> usize { s.len() }\nfn f(s: String?) -> usize {\n    const o = \"zz\".to_string()\n    const v = match s {\n        Some(y) => if eat(take o) == 2 { Some(y.as_str()) } else { None },\n        None => None,\n    }\n    g(v) + o.len()\n}\nfn go(s: String) -> usize { f(Some(s.clone())) }\nfn main() {\n    const n = go(\"ab\".to_string())\n    println(\"{n}\")\n}\n", Illegal, "f"),
        ("ip_alternatives_move", "fn g(t: str?) -> usize { if t is Some(x) { x.len() } else { 0 } }\nfn eat(take s: String) -> usize { s.len() }\nfn f(t: str?) -> usize {\n    const o = \"zz\".to_string()\n    const v = match t {\n        Some(\"a\") | Some(\"b\") => { const n = eat(take o)\n            Some(\"q\") },\n        _ => None,\n    }\n    g(v) + o.len()\n}\nfn main() {\n    const n = f(Some(\"a\"))\n    println(\"{n}\")\n}\n", Illegal, "f"),
        ("ip_returned_other", "struct Q { s: String? }\nstruct W { name: String }\nimpl W {\n    fn pick(self, q: Q) -> str {\n        const v = match q.s {\n            Some(y) => Some(y.as_str()),\n            None => None,\n        }\n        if v is Some(x) { return x }\n        self.name.as_str()\n    }\n}\nfn main() {\n    const q = Q { s: Some(\"hello\".to_string()) }\n    const w = W { name: \"nn\".to_string() }\n    println(w.pick(q))\n}\n", IllegalUnbuilt, "W.pick"),
        ("ip_returned_mixed", "struct Q { s: String? }\nstruct W { name: String }\nimpl W {\n    fn pick(self, q: Q) -> str {\n        const v = match q.s {\n            Some(y) => Some(y.as_str()),\n            None => Some(self.name.as_str()),\n        }\n        if v is Some(x) { return x }\n        \"z\"\n    }\n}\nfn main() {\n    const q = Q { s: Some(\"hello\".to_string()) }\n    const w = W { name: \"nn\".to_string() }\n    println(w.pick(q))\n}\n", IllegalUnbuilt, "W.pick"),
        ("ip_local_written", "fn g(t: str?) -> usize { if t is Some(x) { x.len() } else { 0 } }\nfn f() -> usize {\n    var s: String? = Some(\"ab\".to_string())\n    const v = match s {\n        Some(y) => Some(y.as_str()),\n        None => None,\n    }\n    s = None\n    g(v)\n}\nfn main() {\n    const n = f()\n    println(\"{n}\")\n}\n", IllegalUnbuilt, "f"),
        ("ip_mut_param_written", "fn g(t: str?) -> usize { if t is Some(x) { x.len() } else { 0 } }\nfn f(mut s: String?) -> usize {\n    const v = match s {\n        Some(y) => Some(y.as_str()),\n        None => None,\n    }\n    s = None\n    g(v)\n}\nfn go() -> usize {\n    var s: String? = Some(\"ab\".to_string())\n    f(mut s)\n}\nfn main() {\n    const n = go()\n    println(\"{n}\")\n}\n", IllegalUnbuilt, "f"),
        ("ip_local_slice_wiped", "copy enum K { B(usize), D(usize) }\nfn wipe(mut xs: List[K]) -> bool { xs.clear()\n    for j in 0..512 { xs.push(K.D(9)) }\n    false }\nfn first(xs: [K]?, w: bool) -> usize {\n    if xs is Some(ys) {\n        return match ys[0] {\n            .B(e) => e,\n            .D(e) => e + 100,\n        }\n    }\n    0\n}\nfn f() -> usize {\n    var l = List[K].new()\n    l.push(K.B(4))\n    const v = Some(l[..])\n    first(v, wipe(mut l))\n}\nfn main() {\n    const n = f()\n    println(\"{n}\")\n}\n", IllegalUnbuilt, "f"),
        ("ip_mut_param_wiped", "copy enum K { B(usize), D(usize) }\nfn wipe(mut xs: List[K]) -> bool { xs.clear()\n    for j in 0..512 { xs.push(K.D(9)) }\n    false }\nfn first(xs: [K]?, w: bool) -> usize {\n    if xs is Some(ys) {\n        return match ys[0] {\n            .B(e) => e,\n            .D(e) => e + 100,\n        }\n    }\n    0\n}\nfn f(mut l: List[K]) -> usize {\n    const v = Some(l[..])\n    first(v, wipe(mut l))\n}\nfn go() -> usize {\n    var l = List[K].new()\n    l.push(K.B(4))\n    f(mut l)\n}\nfn main() {\n    const n = go()\n    println(\"{n}\")\n}\n", IllegalUnbuilt, "f"),
        ("ip_local_in_block", "fn g(t: str?) -> usize { if t is Some(x) { x.len() } else { 0 } }\nfn f(s: String) -> usize {\n    const v = {\n        const n = s.clone()\n        Some(n.as_str())\n    }\n    g(v)\n}\nfn main() {\n    const n = f(\"ab\".to_string())\n    println(\"{n}\")\n}\n", IllegalUnbuilt, "f"),
        ("ip_outlives_ref", "struct A { v: usize }\nfn h(xs: [A]?) -> usize { if xs is Some(ys) { ys.len() } else { 0 } }\nenum N { Call(usize, List[A]), Other }\nstruct Src { ns: List[N] }\nfn mk() -> Src {\n    var a = List[A].new()\n    a.push(A { v: 4 })\n    var ns = List[N].new()\n    ns.push(N.Call(1, a))\n    Src { ns: ns }\n}\nfn at(s: Src, i: usize) -> ref N { s.ns[i] }\nfn f(s: Src) -> usize {\n    const v = {\n        const e = at(s, 0)\n        match e {\n            .Call(k, args) => Some(args[..]),\n            .Other => None,\n        }\n    }\n    h(v)\n}\nfn main() {\n    const n = f(mk())\n    println(\"{n}\")\n}\n", IllegalUnbuilt, "f"),
        ("ip_outlives_ref_by_const", "struct A { v: usize }\nfn h(xs: [A]?) -> usize { if xs is Some(ys) { ys.len() } else { 0 } }\nenum N { Call(usize, List[A]), Other }\nstruct Src { ns: List[N] }\nfn mk() -> Src {\n    var a = List[A].new()\n    a.push(A { v: 4 })\n    var ns = List[N].new()\n    ns.push(N.Call(1, a))\n    Src { ns: ns }\n}\nfn at(s: Src, i: usize) -> ref N { s.ns[i] }\nfn f(s: Src) -> usize {\n    const v = {\n        const e = at(s, 0)\n        const w = match e {\n            .Call(k, args) => Some(args[..]),\n            .Other => None,\n        }\n        w\n    }\n    h(v)\n}\nfn main() {\n    const n = f(mk())\n    println(\"{n}\")\n}\n", IllegalUnbuilt, "f"),
        ("ip_outlives_ref_in_if", "struct A { v: usize }\nfn h(xs: [A]?) -> usize { if xs is Some(ys) { ys.len() } else { 0 } }\nenum N { Call(usize, List[A]), Other }\nstruct Src { ns: List[N] }\nfn mk() -> Src {\n    var a = List[A].new()\n    a.push(A { v: 4 })\n    var ns = List[N].new()\n    ns.push(N.Call(1, a))\n    Src { ns: ns }\n}\nfn at(s: Src, i: usize) -> ref N { s.ns[i] }\nfn f(s: Src) -> usize {\n    const v = if s.ns.len() > 0 {\n        const e = at(s, 0)\n        match e {\n            .Call(k, args) => Some(args[..]),\n            .Other => None,\n        }\n    } else { None }\n    h(v)\n}\nfn main() {\n    const n = f(mk())\n    println(\"{n}\")\n}\n", IllegalUnbuilt, "f"),
        ("ip_outlives_slice_item", "fn g(t: str?) -> usize { if t is Some(x) { x.len() } else { 0 } }\nfn f(xs: List[String]) -> usize {\n    const v = {\n        const s = xs[..]\n        var r = 0\n        for x in s { r += x.len() }\n        Some(s[0].as_str())\n    }\n    g(v)\n}\nfn go() -> usize {\n    var l = List[String].new()\n    l.push(\"ab\".to_string())\n    f(l)\n}\nfn main() {\n    const n = go()\n    println(\"{n}\")\n}\n", IllegalUnbuilt, "f"),
        ("ip_returned_whole", "fn f(s: String, q: String) -> str? {\n    const v = Some(s.as_str())\n    v\n}\nfn go() -> usize {\n    var a = \"ab\".to_string()\n    const b = \"c\".to_string()\n    const r = f(a, b)\n    a.clear()\n    if r is Some(x) { x.len() } else { 0 }\n}\nfn main() {\n    const n = go()\n    println(\"{n}\")\n}\n", IllegalUnbuilt, "f"),
        ("ip_name_returned", "fn f(s: String?) -> str {\n    const v = match s {\n        Some(y) => Some(y.as_str()),\n        None => None,\n    }\n    if v is Some(x) { return x }\n    \"z\"\n}\nfn go(s: String) -> usize { f(Some(s.clone())).len() }\nfn main() {\n    const n = go(\"ab\".to_string())\n    println(\"{n}\")\n}\n", IllegalUnbuilt, "f"),
        ("ip_name_renamed_returned", "fn f(s: String?) -> str {\n    const v = match s {\n        Some(y) => Some(y.as_str()),\n        None => None,\n    }\n    if v is Some(x) {\n        const z = x\n        return z\n    }\n    \"z\"\n}\nfn go(s: String) -> usize { f(Some(s.clone())).len() }\nfn main() {\n    const n = go(\"ab\".to_string())\n    println(\"{n}\")\n}\n", IllegalUnbuilt, "f"),
        ("ip_literal_name_returned", "fn f(s: String?) -> str {\n    const v = if s is Some(_) { Some(\"lit\") } else { None }\n    if v is Some(x) { return x }\n    \"z\"\n}\nfn go(s: String) -> usize { f(Some(s.clone())).len() }\nfn main() {\n    const n = go(\"ab\".to_string())\n    println(\"{n}\")\n}\n", IllegalUnbuilt, "f"),
        ("ip_name_as_block_value", "fn f(s: String?) -> usize {\n    const k = {\n    const v = match s {\n        Some(y) => Some(y.as_str()),\n        None => None,\n    }\n        if v is Some(x) { x } else { \"z\" }\n    }\n    k.len()\n}\nfn go(s: String) -> usize { f(Some(s.clone())) }\nfn main() {\n    const n = go(\"ab\".to_string())\n    println(\"{n}\")\n}\n", IllegalUnbuilt, "f"),
        ("ip_option_of_name_outlives", "fn g(t: str?) -> usize { if t is Some(x) { x.len() } else { 0 } }\nfn f(s: String?) -> usize {\n    const w = {\n    const v = match s {\n        Some(y) => Some(y.as_str()),\n        None => None,\n    }\n        if v is Some(x) { Some(x) } else { None }\n    }\n    g(w)\n}\nfn go(s: String) -> usize { f(Some(s.clone())) }\nfn main() {\n    const n = go(\"ab\".to_string())\n    println(\"{n}\")\n}\n", IllegalUnbuilt, "f"),
        ("ip_second_const_name_returned", "fn f(s: String?) -> str {\n    const v = match s {\n        Some(y) => Some(y.as_str()),\n        None => None,\n    }\n    const w = v\n    if w is Some(x) { return x }\n    \"z\"\n}\nfn go(s: String) -> usize { f(Some(s.clone())).len() }\nfn main() {\n    const n = go(\"ab\".to_string())\n    println(\"{n}\")\n}\n", IllegalUnbuilt, "f"),
        ("ip_method_name_returned", "struct W { name: String? }\nimpl W {\n    fn pick(self) -> str {\n        const v = match self.name {\n            Some(y) => Some(y.as_str()),\n            None => None,\n        }\n        if v is Some(x) { return x }\n        \"z\"\n    }\n}\nfn main() {\n    const n = W { name: Some(\"abc\".to_string()) }.pick().len()\n    println(\"{n}\")\n}\n", IllegalUnbuilt, "W.pick"),
        ("ip_copied_out", "fn g(t: str?) -> usize { if t is Some(x) { x.len() } else { 0 } }\nfn f(s: String?) -> usize {\n    const w = {\n    const v = match s {\n        Some(y) => Some(y.as_str()),\n        None => None,\n    }\n        v\n    }\n    g(w)\n}\nfn go(s: String) -> usize { f(Some(s.clone())) }\nfn main() {\n    const n = go(\"ab\".to_string())\n    println(\"{n}\")\n}\n", Legal, "f"),
        ("ip_slice_name_out", "fn h(xs: [usize]?) -> usize { if xs is Some(ys) { ys.len() } else { 0 } }\nfn f(xs: List[usize]) -> usize {\n    const v = {\n        const s = xs[..]\n        const n = s[..]\n        Some(n)\n    }\n    h(v)\n}\nfn go() -> usize {\n    var l = List[usize].new()\n    l.push(4)\n    f(l)\n}\nfn main() {\n    const n = go()\n    println(\"{n}\")\n}\n", Legal, "f"),
        ("ip_slice_beside_wiped", "copy enum K { B(usize), D(usize) }\nfn wipe(mut xs: List[K]) -> bool { xs.clear()\n    for j in 0..512 { xs.push(K.D(9)) }\n    false }\nfn first(xs: [K]?, w: bool) -> usize {\n    if xs is Some(ys) {\n        return match ys[0] {\n            .B(e) => e,\n            .D(e) => e + 100,\n        }\n    }\n    0\n}\nfn f(xs: List[K]) -> usize {\n    var l = List[K].new()\n    l.push(K.B(4))\n    const s = l[..]\n    const v = Some(xs[..])\n    first(v, true) + match s[0] {\n        .B(e) if wipe(mut l) => 1,\n        .B(e) => e,\n        .D(e) => 3,\n    }\n}\nfn go() -> usize {\n    var m = List[K].new()\n    m.push(K.B(7))\n    f(m)\n}\nfn main() {\n    const n = go()\n    println(\"{n}\")\n}\n", IllegalHole, "f"),
        ("ip_arm_wipes", "copy enum K { B(usize), D(usize) }\nfn wipe(mut xs: List[K]) -> bool { xs.clear()\n    for j in 0..512 { xs.push(K.D(9)) }\n    false }\nfn first(xs: [K]?, w: bool) -> usize {\n    if xs is Some(ys) {\n        return match ys[0] {\n            .B(e) => e,\n            .D(e) => e + 100,\n        }\n    }\n    0\n}\nfn f(xs: List[K]) -> usize {\n    var l = List[K].new()\n    l.push(K.B(4))\n    const s = l[..]\n    const v = match s[0] {\n        .B(e) if wipe(mut l) => None,\n        .B(e) => Some(xs[..]),\n        .D(e) => None,\n    }\n    first(v, true)\n}\nfn go() -> usize {\n    var m = List[K].new()\n    m.push(K.B(7))\n    f(m)\n}\nfn main() {\n    const n = go()\n    println(\"{n}\")\n}\n", IllegalHole, "f"),
        ("ip_two_steps_wiped", "copy enum K { B(usize), D(usize) }\nfn wipe(mut xs: List[K]) -> bool { xs.clear()\n    for j in 0..512 { xs.push(K.D(9)) }\n    false }\nfn f() -> usize {\n    var l = List[K].new()\n    l.push(K.B(4))\n    const s = l[..]\n    const v = Some(s)\n    match s[0] {\n        .B(e) if wipe(mut l) => 1,\n        .B(e) => e,\n        .D(e) => 3,\n    }\n}\nfn main() {\n    const n = f()\n    println(\"{n}\")\n}\n", IllegalUnbuiltHole, "f"),
    ]);
}
