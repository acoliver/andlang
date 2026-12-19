//! Scoped values: fixed and handed scoped structs, scoped call results in
//! conditions and their payloads.

use super::pins;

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
        ("b25_t_fixed_local_basic", "scoped struct L { src: str, pos: usize, toks: List[u32] }\nfn mk(src: str) -> L { L { src, pos: 0, toks: List.new() } }\nimpl L { fn step(mut self) { self.pos += 1; self.toks.push(self.pos as! u32) } fn peek(self) -> usize { self.src.len() - self.pos } }\nfn f(s: str) -> usize { var l = mk(s); l.pos += 1; l.step(); l.peek() }\nfn main() { const n = f(\"abc\"); println(\"{n}\") }\n", "true", "valid", true, "f"),
        ("b25_t_fixed_local_take_owned_field", "scoped struct L { src: str, pos: usize, toks: List[u32] }\nfn mk(src: str) -> L { L { src, pos: 0, toks: List.new() } }\nimpl L { fn step(mut self) { self.pos += 1; self.toks.push(self.pos as! u32) } fn peek(self) -> usize { self.src.len() - self.pos } }\nfn f(s: str) -> List[u32] { var l = mk(s); l.step(); take l.toks }\nfn main() { const v = f(\"abc\"); println(\"{v.len()}\") }\n", "true", "valid", true, "f"),
        ("b25_r_fixed_local_str_field_write", "scoped struct L { src: str, pos: usize, toks: List[u32] }\nfn mk(src: str) -> L { L { src, pos: 0, toks: List.new() } }\nimpl L { fn step(mut self) { self.pos += 1; self.toks.push(self.pos as! u32) } fn peek(self) -> usize { self.src.len() - self.pos } }\nfn f(s: str) -> usize { var l = mk(s); l.src = \"x\"; l.peek() }\nfn main() { const n = f(\"abc\"); println(\"{n}\") }\n", "refused", "refused", true, "f"),
        ("b25_r_fixed_local_reassigned", "scoped struct L { src: str, pos: usize, toks: List[u32] }\nfn mk(src: str) -> L { L { src, pos: 0, toks: List.new() } }\nimpl L { fn step(mut self) { self.pos += 1; self.toks.push(self.pos as! u32) } fn peek(self) -> usize { self.src.len() - self.pos } }\nfn f(s: str) -> usize { var l = mk(s); l.step(); l = mk(s); l.peek() }\nfn main() { const n = f(\"abc\"); println(\"{n}\") }\n", "refused", "refused", true, "f"),
        ("b25_r_fixed_local_returned", "scoped struct L { src: str, pos: usize, toks: List[u32] }\nfn mk(src: str) -> L { L { src, pos: 0, toks: List.new() } }\nimpl L { fn step(mut self) { self.pos += 1; self.toks.push(self.pos as! u32) } fn peek(self) -> usize { self.src.len() - self.pos } }\nfn f(s: str) -> L { var l = mk(s); l.step(); return l }\nfn main() { const l = f(\"abc\"); println(\"{l.peek()}\") }\n", "refused", "refused", true, "f"),
        ("b25_r_fixed_local_stored", "scoped struct L { src: str, pos: usize, toks: List[u32] }\nfn mk(src: str) -> L { L { src, pos: 0, toks: List.new() } }\nimpl L { fn step(mut self) { self.pos += 1; self.toks.push(self.pos as! u32) } fn peek(self) -> usize { self.src.len() - self.pos } }\nscoped struct W { l: L, n: u32 }\nfn f(s: str) -> usize { var l = mk(s); l.step(); const w = W { l: take l, n: 1 }; w.l.peek() }\nfn main() { const n = f(\"abc\"); println(\"{n}\") }\n", "refused", "refused", true, "f"),
        ("b25_r_fixed_local_origin_local_live", "scoped struct L { src: str, pos: usize, toks: List[u32] }\nfn mk(src: str) -> L { L { src, pos: 0, toks: List.new() } }\nimpl L { fn step(mut self) { self.pos += 1; self.toks.push(self.pos as! u32) } fn peek(self) -> usize { self.src.len() - self.pos } }\nfn f(s: str) -> usize { var t = s.to_string(); var l = mk(t.as_str()); t.push_str(\"c\"); l.peek() }\nfn main() { const n = f(\"abc\"); println(\"{n}\") }\n", "refused", "refused", true, "f"),
        ("b25_r_fixed_local_origin_local_dead", "scoped struct L { src: str, pos: usize, toks: List[u32] }\nfn mk(src: str) -> L { L { src, pos: 0, toks: List.new() } }\nimpl L { fn step(mut self) { self.pos += 1; self.toks.push(self.pos as! u32) } fn peek(self) -> usize { self.src.len() - self.pos } }\nfn f(s: str) -> usize { var t = s.to_string(); var l = mk(t.as_str()); const n = l.peek(); t.push_str(\"c\"); n }\nfn main() { const n = f(\"abc\"); println(\"{n}\") }\n", "refused", "refused", true, "f"),
        ("b25_t_fixed_local_literal_origin", "scoped struct L { src: str, pos: usize, toks: List[u32] }\nfn mk(src: str) -> L { L { src, pos: 0, toks: List.new() } }\nimpl L { fn step(mut self) { self.pos += 1; self.toks.push(self.pos as! u32) } fn peek(self) -> usize { self.src.len() - self.pos } }\nfn f(s: str) -> usize { var l = mk(\"lit\"); l.step(); l.peek() + s.len() }\nfn main() { const n = f(\"abc\"); println(\"{n}\") }\n", "true", "valid", true, "f"),
        ("b25_t_fixed_local_lent_mut_graph", "scoped struct L { src: str, pos: usize, toks: List[u32] }\nfn mk(src: str) -> L { L { src, pos: 0, toks: List.new() } }\nimpl L { fn step(mut self) { self.pos += 1; self.toks.push(self.pos as! u32) } fn peek(self) -> usize { self.src.len() - self.pos } }\nfn g(mut l: L) { l.pos += 1; l.step() }\nfn f(s: str) -> usize { var l = mk(s); g(mut l); l.peek() }\nfn main() { const n = f(\"abc\"); println(\"{n}\") }\n", "true", "valid", true, "f"),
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
        ("b26_t_hand_param", "scoped struct L { src: str, pos: usize, toks: List[u32] }\nfn mk(src: str) -> L { L { src, pos: 0, toks: List.new() } }\nfn main() { var l = mk(\"abc\"); l.pos += 1; println(\"{l.pos}\") }\n", "true", "valid", true, "mk"),
        ("b26_t_hand_literal", "scoped struct L { src: str, pos: usize, toks: List[u32] }\nfn mk(src: str) -> L { L { src: \"lit\", pos: 0, toks: List.new() } }\nfn main() { var l = mk(\"abc\"); l.pos += 1; println(\"{l.pos}\") }\n", "true", "valid", true, "mk"),
        ("b26_r_hand_local_view", "scoped struct L { src: str, pos: usize, toks: List[u32] }\nfn mk(src: str) -> L { const t = \"x\".to_string(); L { src: t.as_str(), pos: 0, toks: List.new() } }\nfn main() { var l = mk(\"abc\"); l.pos += 1; println(\"{l.pos}\") }\n", "refused", "refused", false, "mk"),
        ("b26_t_hand_second_param", "scoped struct L { src: str, pos: usize, toks: List[u32] }\nfn mk(a: str, src: str) -> L { L { src, pos: a.len(), toks: List.new() } }\nfn main() { var l = mk(\"x\", \"abc\"); l.pos += 1; println(\"{l.pos}\") }\n", "true", "valid", true, "mk"),
        ("b26_t_hand_owned_moved", "scoped struct L { src: str, pos: usize, toks: List[u32] }\nfn mk(src: str, take v: List[u32]) -> L { L { src, pos: v.len(), toks: v } }\nfn main() { var l = mk(\"abc\", List.new()); l.pos += 1; println(\"{l.pos}\") }\n", "true", "valid", true, "mk"),
        ("b26_r_hand_update", "scoped struct L { src: str, pos: usize, toks: List[u32] }\nfn mk(src: str) -> L { const base = L { src, pos: 0, toks: List.new() }; L { pos: 1, ..base } }\nfn main() { var l = mk(\"abc\"); l.pos += 1; println(\"{l.pos}\") }\n", "refused", "refused", true, "mk"),
        ("b26_r_hand_mut_param", "scoped struct L { src: str, pos: usize, toks: List[u32] }\nfn mk(mut src: str) -> L { L { src, pos: 0, toks: List.new() } }\nfn main() { var s = \"abc\"; var l = mk(mut s); l.pos += 1; println(\"{l.pos}\") }\n", "refused", "refused", true, "mk"),
    ]);
}

/// An `is` test of a scoped call inside `&&`/`||` or `const ... else` whose
/// bindings are owned copies (oc_bind.scoped_branch, batch 37) reads them
/// through the grant into temporaries and releases the binding at once, so
/// the origin is free afterwards.
#[test]
fn scoped_call_tested_in_condition() {
    pins(&[
        ("b37_t_scoped_and_copy", "copy enum Entry { Fn(u32), Other }\nstruct S { lang: Map[String, Entry] }\nimpl S {\n    fn f(self, k: String) -> bool {\n        if self.lang.get(k) is Some(.Fn(n)) && n == 1 { return true }\n        false\n    }\n}\nfn main() { const s = S { lang: Map.new() }; const k = \"a\".to_string(); println(\"{s.f(k)}\") }\n", "true", "valid", true, "S.f"),
        ("b37_t_scoped_or_copy", "copy enum Entry { Fn(u32), Other }\nstruct S { lang: Map[String, Entry] }\nimpl S {\n    fn f(self, x: u32) -> bool {\n        (self.lang.get(\"a\") is Some(.Fn(a)) && a == x) || (self.lang.get(\"b\") is Some(.Fn(b)) && b == x)\n    }\n}\nfn main() { const s = S { lang: Map.new() }; println(\"{s.f(1)}\") }\n", "true", "valid", true, "S.f"),
        ("b37_t_scoped_and_write_after", "copy enum Entry { Fn(u32), Other }\nstruct S { lang: Map[String, Entry] }\nimpl S {\n    fn f(mut self, k: String) -> u32 {\n        if self.lang.get(k) is Some(.Fn(n)) && n > 0 {\n            self.lang.clear()\n            return n\n        }\n        0\n    }\n}\nfn main() { var s = S { lang: Map.new() }; const k = \"a\".to_string(); println(\"{s.f(k)}\") }\n", "true", "valid", true, "S.f"),
        ("b37_r_scoped_and_write_left", "copy enum Entry { Fn(u32), Other }\nstruct S { m: Map[i64, Entry] }\nimpl S {\n    fn clear_m(mut self) -> bool { self.m.clear(); true }\n    fn f(mut self) -> bool { self.clear_m() && self.m.get(1) is Some(.Fn(n)) && n == 1 }\n}\nfn main() { var s = S { m: Map.new() }; println(\"{s.f()}\") }\n", "refused", "refused", true, "S.f"),
        ("b37_r_scoped_and_or_binding", "copy enum Entry { A(u32), B(u32) }\nstruct S { m: Map[i64, Entry] }\nimpl S {\n    fn f(self) -> bool { self.m.get(1) is (Some(.A(n)) | Some(.B(n))) && n == 1 }\n}\nfn main() { const s = S { m: Map.new() }; println(\"{s.f()}\") }\n", "refused", "refused", true, "S.f"),
        ("b37_r_scoped_and_ref_copy", "struct S { m: Map[i64, u32] }\nimpl S {\n    fn f(mut self, c: bool) -> u32 {\n        if self.m.get(1) is Some(v) && c {\n            self.m.clear()\n            return v + 0\n        }\n        0\n    }\n}\nfn main() { var s = S { m: Map.new() }; println(\"{s.f(true)}\") }\n", "false", "rejected", true, "S.f"),
        ("b37_r_scoped_and_ref_binding", "struct Val { s: String }\nstruct S { m: Map[i64, Val] }\nimpl S {\n    fn f(self, k: i64, c: bool) -> usize {\n        if self.m.get(k) is Some(v) && c { return v.s.len() }\n        0\n    }\n}\nfn main() { const s = S { m: Map.new() }; println(\"{s.f(1, true)}\") }\n", "true", "valid", true, "S.f"),
    ]);
}

/// A `ref` payload bound from a scoped call result whose origin is a record,
/// not a leaf (oc_bind.alias_grant, batch 37), aliases the grant and reads or
/// lends through `grant_shape`; a write to the origin while it lives is
/// rejected.
#[test]
fn ref_payload_of_record_origin() {
    pins(&[
        ("b37_t_scoped_record_origin_ref_copy", "struct S { m: Map[i64, u32], n: i64 }\nimpl S {\n    fn f(mut self, k: i64) -> u32 {\n        if self.m.get(k) is Some(id) {\n            return id\n        }\n        const _ = self.m.insert(k, 1)\n        1\n    }\n}\nfn main() { var s = S { m: Map.new(), n: 0 }; println(\"{s.f(1)}\") }\n", "true", "valid", true, "S.f"),
        ("b37_f_scoped_record_origin_write_while_live", "struct Val { s: String }\nstruct S { m: Map[i64, Val], n: i64 }\nimpl S {\n    fn f(mut self, k: i64) -> usize {\n        if self.m.get(k) is Some(v) {\n            self.m.clear()\n            return v.s.len()\n        }\n        0\n    }\n}\nfn main() { var s = S { m: Map.new(), n: 0 }; println(\"{s.f(1)}\") }\n", "false", "rejected", true, "S.f"),
        ("b37_t_scoped_record_origin_lend", "struct Val { s: String }\nfn take_v(v: Val) -> usize { v.s.len() }\nstruct S { m: Map[i64, Val], n: i64 }\nimpl S {\n    fn f(self, k: i64) -> usize {\n        if self.m.get(k) is Some(v) {\n            return take_v(v)\n        }\n        0\n    }\n}\nfn main() { const s = S { m: Map.new(), n: 0 }; println(\"{s.f(1)}\") }\n", "true", "valid", true, "S.f"),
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
        ("b41_t_if_and_scoped_ref_mut_self", "copy struct CC { n: i64 }\nstruct S { m: Map[i64, CC], x: i64 }\nimpl S {\n    fn bump(mut self, c: CC) -> i64 { self.x += c.n; self.x }\n    fn f(mut self, k: i64) -> i64 {\n        if !self.m.is_empty() && self.m.get(k) is Some(c) {\n            return self.bump(c)\n        }\n        0\n    }\n}\nfn main() { var s = S { m: Map.new(), x: 0 }; const _ = s.m.insert(1, CC { n: 5 }); println(\"{s.f(1)}\") }\n", "true", "valid", true, "S.f"),
        ("b41_f_if_and_scoped_ref_clear_before_use", "copy struct CC { n: i64 }\nstruct S { m: Map[i64, CC], x: i64 }\nimpl S {\n    fn bump(mut self, c: CC) -> i64 { self.x += c.n; self.x }\n    fn f(mut self, k: i64) -> i64 {\n        if !self.m.is_empty() && self.m.get(k) is Some(c) {\n            self.m.clear()\n            return self.bump(c)\n        }\n        0\n    }\n}\nfn main() { var s = S { m: Map.new(), x: 0 }; const _ = s.m.insert(1, CC { n: 5 }); println(\"{s.f(1)}\") }\n", "false", "rejected", true, "S.f"),
        ("b41_t_if_scoped_ref_and_guard", "copy struct O { closer: u8 }\nstruct S { stack: List[O] }\nimpl S {\n    fn f(self) -> bool {\n        if self.stack.last() is Some(o) && o.closer != b'x' { return false }\n        true\n    }\n}\nfn main() { const s = S { stack: List.new() }; println(\"{s.f()}\") }\n", "true", "valid", true, "S.f"),
        ("b41_t_let_else_scoped_ref_before_loop", "struct S { heads: Map[usize, usize] }\nimpl S {\n    fn f(self, k: usize) -> usize {\n        const Some(head) = self.heads.get(k) else { return 0 }\n        var i: usize = head\n        loop {\n            if i == 0 { return 1 }\n            i -= 1\n        }\n    }\n}\nfn main() { const s = S { heads: Map.new() }; println(\"{s.f(0)}\") }\n", "true", "valid", true, "S.f"),
        ("b41_f_let_else_scoped_ref_clear_before_use", "struct S { heads: Map[usize, usize] }\nimpl S {\n    fn f(mut self, k: usize) -> usize {\n        const Some(head) = self.heads.get(k) else { return 0 }\n        self.heads.clear()\n        var i: usize = head\n        i\n    }\n}\nfn main() { var s = S { heads: Map.new() }; println(\"{s.f(0)}\") }\n", "false", "rejected", true, "S.f"),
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
        ("b52_r_scoped_call_on_temporary_receiver", "fn mm() -> Map[i64, String] { var m = Map[i64, String].new(); m.insert(1, \"a long value string here\".to_string()); m }\nfn main() {\n    if mm().get(1) is Some(v) {\n        var junk = List[String].new(); junk.push(\"zzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzz\".to_string())\n        println(v.as_str())\n    }\n}\n", "refused", "refused", true, "main"),
        ("b52_r_scoped_match_on_temporary_receiver", "fn mm() -> Map[i64, String] { var m = Map[i64, String].new(); m.insert(1, \"a long value string here\".to_string()); m }\nfn main() {\n    match mm().get(1) {\n        Some(v) => { var junk = List[String].new(); junk.push(\"zzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzz\".to_string()); println(v.as_str()) },\n        None => {},\n    }\n}\n", "refused", "refused", true, "main"),
        ("b52_t_scoped_call_on_local_receiver", "fn main() {\n    var m = Map[i64, String].new(); m.insert(1, \"a long value string here\".to_string())\n    if m.get(1) is Some(v) { println(v.as_str()) }\n}\n", "true", "valid", true, "main"),
        ("b52_t_computed_key_is_not_an_origin", "fn main() {\n    var m = Map[i64, String].new(); m.insert(1, \"a long value string here\".to_string())\n    const k: i64 = 1\n    if m.get(k + 0) is Some(v) { println(v.as_str()) }\n}\n", "true", "valid", true, "main"),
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
        ("b51_t_some_view_of_self_element", "struct Ent { key: i64, value: String }\nstruct M { entries: List[Ent] }\nimpl M {\n    fn find(self, k: i64) -> usize? {\n        for i in 0..self.entries.len() {\n            if self.entries[i].key == k { return Some(i) }\n        }\n        None\n    }\n    fn get(self, k: i64) -> ref String? {\n        if self.find(k) is Some(e) {\n            return Some(self.entries[e].value)\n        }\n        None\n    }\n}\nfn main() {\n    var m = M { entries: List.new() }\n    m.entries.push(Ent { key: 1, value: \"one\".to_string() })\n    if m.get(1) is Some(v) { println(v.as_str()) }\n}\n", "true", "valid", true, "M.get"),
        ("b51_t_view_read_before_clear", "struct Ent { key: i64, value: String }\nstruct M { entries: List[Ent] }\nfn mk() -> M { var m = M { entries: List.new() }; m.entries.push(Ent { key: 1, value: \"a long value string here\".to_string() }); m }\nimpl M { fn get(self, k: i64) -> ref String? { if k == 1 { return Some(self.entries[0].value) }; None } }\nfn main() { var m = mk(); var n: usize = 0; if m.get(1) is Some(v) { n = v.len() }; m.entries.clear(); println(\"{n}\") }\n", "true", "valid", true, "main"),
        ("b51_t_view_found_in_loop", "struct Ent { key: i64, value: String }\nstruct M { entries: List[Ent] }\nfn mk() -> M { var m = M { entries: List.new() }; m.entries.push(Ent { key: 1, value: \"a long value string here\".to_string() }); m }\nimpl M { fn get(self, k: i64) -> ref String? { for i in 0..self.entries.len() { if self.entries[i].key == k { return Some(self.entries[i].value) } }; None } }\nfn main() { var m = mk(); if m.get(1) is Some(v) { const n = v.len(); m.entries.push(Ent { key: 2, value: \"b\".to_string() }); println(\"{n}\") } }\n", "true", "valid", true, "M.get"),
        ("b51_t_view_at_computed_index", "struct Ent { key: i64, value: String }\nstruct M { entries: List[Ent] }\nfn mk() -> M { var m = M { entries: List.new() }; m.entries.push(Ent { key: 1, value: \"a long value string here\".to_string() }); m }\nimpl M { fn get(self, k: i64) -> ref String? { if k == 1 { return Some(self.entries[k as! usize - 1].value) }; None } }\nfn main() { const m = mk(); if m.get(1) is Some(v) { println(v.as_str()) } }\n", "true", "valid", true, "M.get"),
        ("b51_t_some_of_str_param", "struct Ent { key: i64, value: String }\nstruct M { entries: List[Ent] }\nfn mk() -> M { var m = M { entries: List.new() }; m.entries.push(Ent { key: 1, value: \"a long value string here\".to_string() }); m }\nfn first(s: str, k: i64) -> str? { if k == 1 { return Some(s) }; None }\nfn main() { const t = \"abc\".to_string(); if first(t.as_str(), 1) is Some(v) { println(v) } }\n", "refused", "valid", true, "first"),
        ("b51_r_view_of_local", "struct Ent { key: i64, value: String }\nstruct M { entries: List[Ent] }\nfn mk() -> M { var m = M { entries: List.new() }; m.entries.push(Ent { key: 1, value: \"a long value string here\".to_string() }); m }\nimpl M { fn get(self, k: i64) -> ref String? { const loc = mk(); if k == 1 { return Some(loc.entries[0].value) }; None } }\nfn main() { const m = mk(); if m.get(1) is Some(v) { println(v.as_str()) } }\n", "refused", "refused", false, "M.get"),
        ("b51_r_view_of_mut_param", "struct Ent { key: i64, value: String }\nstruct M { entries: List[Ent] }\nfn mk() -> M { var m = M { entries: List.new() }; m.entries.push(Ent { key: 1, value: \"a long value string here\".to_string() }); m }\nfn get(mut m: M, k: i64) -> ref String? { if k == 1 { return Some(m.entries[0].value) }; None }\nfn main() { var m = mk(); if get(mut m, 1) is Some(v) { println(v.as_str()) } }\n", "refused", "refused", true, "get"),
        ("b51_r_view_of_param_not_origin", "struct Ent { key: i64, value: String }\nstruct M { entries: List[Ent] }\nfn mk() -> M { var m = M { entries: List.new() }; m.entries.push(Ent { key: 1, value: \"a long value string here\".to_string() }); m }\nimpl M { fn get(self, other: M, k: i64) -> ref String? { if k == 1 { return Some(other.entries[0].value) }; None } }\nfn main() { const m = mk(); const o = mk(); if m.get(o, 1) is Some(v) { println(v.as_str()) } }\n", "refused", "refused", false, "M.get"),
        ("b51_f_index_uninitialised", "struct Ent { key: i64, value: String }\nstruct M { entries: List[Ent] }\nfn mk() -> M { var m = M { entries: List.new() }; m.entries.push(Ent { key: 1, value: \"a long value string here\".to_string() }); m }\nimpl M { fn get(self, k: i64) -> ref String? { var i: usize; if k == 1 { return Some(self.entries[i].value) }; None } }\nfn main() { const m = mk(); if m.get(1) is Some(v) { println(v.as_str()) } }\n", "false", "rejected", false, "M.get"),
        ("b51_f_clear_while_view_live", "struct Ent { key: i64, value: String }\nstruct M { entries: List[Ent] }\nfn mk() -> M { var m = M { entries: List.new() }; m.entries.push(Ent { key: 1, value: \"a long value string here\".to_string() }); m }\nimpl M { fn get(self, k: i64) -> ref String? { if k == 1 { return Some(self.entries[0].value) }; None } }\nfn main() { var m = mk(); if m.get(1) is Some(v) { m.entries.clear(); println(v.as_str()) } }\n", "false", "rejected", true, "main"),
        ("b51_f_reassign_while_view_live", "struct Ent { key: i64, value: String }\nstruct M { entries: List[Ent] }\nfn mk() -> M { var m = M { entries: List.new() }; m.entries.push(Ent { key: 1, value: \"a long value string here\".to_string() }); m }\nimpl M { fn get(self, k: i64) -> ref String? { if k == 1 { return Some(self.entries[0].value) }; None } }\nfn main() { var m = mk(); if m.get(1) is Some(v) { m = mk(); println(v.as_str()) } }\n", "false", "rejected", false, "main"),
        ("b51_r_view_of_scalar_param_then_free", "struct Ent { key: i64, value: String }\nfn pick(a: i64, b: i64) -> ref i64? { if b > 0 { return Some(b) }; None }\nfn main() {\n    var l = List[Ent].new()\n    l.push(Ent { key: 123456, value: \"a long value string here\".to_string() })\n    if pick(1, l[0].key) is Some(v) {\n        l = List[Ent].new()\n        var junk = List[i64].new(); junk.push(777); junk.push(888); junk.push(999)\n        println(\"{v}\")\n    }\n}\n", "refused", "refused", true, "pick"),
        ("b51_r_view_of_scalar_param_then_write", "fn pick(a: i64, b: i64) -> ref i64? { if b > 0 { return Some(b) }; None }\nfn main() {\n    var y: i64 = 5\n    if pick(1, y) is Some(v) { y = 7; println(\"{v}\") }\n}\n", "refused", "refused", true, "pick"),
        ("b51_r_view_of_copy_struct_param_then_write", "copy struct P { x: i64, y: i64 }\nfn gy(p: P) -> ref i64? { if p.x > 0 { return Some(p.y) }; None }\nfn main() {\n    var p = P { x: 1, y: 123456 }\n    if gy(p) is Some(v) { p.y = 7; println(\"{v}\") }\n}\n", "refused", "refused", true, "gy"),
        ("b51_r_view_of_copy_struct_param_then_free", "struct Ent { key: i64, value: String }\ncopy struct K { a: i64 }\nfn pick(k: K) -> ref i64? { return Some(k.a) }\nfn main() {\n    var l = List[K].new()\n    l.push(K { a: 123456 })\n    if pick(l[0]) is Some(v) {\n        l = List[K].new()\n        var junk = List[i64].new(); junk.push(777); junk.push(888)\n        println(\"{v}\")\n    }\n}\n", "refused", "refused", true, "pick"),
    ]);
}
