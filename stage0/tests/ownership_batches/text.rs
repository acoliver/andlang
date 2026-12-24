//! Text and slices: `str` views of parameters, fields, locals and static text.

use super::{pin::Pin::*, pins};

/// A slice, with computed bounds, of a `str` field of a scoped parameter
/// passed `mut` (batch 27) views text fixed for the call (views_kept refuses
/// writes and `mut` lends of that field), so it needs no loan: named, copied,
/// compared. A slice of an owned field, a written `str` field and a returned
/// slice stay refused; pure `char` predicates are built-ins with a fresh
/// scalar result.
#[test]
fn slice_of_mut_scoped_param_str_field() {
    pins(&[
        ("b27_t_slice_name", "scoped struct L { src: str, pos: usize, toks: List[String] }\nfn mk(src: str) -> L { L { src, pos: 0, toks: List.new() } }\nimpl L { fn word(mut self) -> usize { const start = self.pos; self.pos += 2; const w = self.src[start..self.pos]; self.toks.push(w.to_string()); w.len() } }\nfn main() { var l = mk(\"abcd\"); println(\"{l.word()}\") }\n", Legal, "L.word"),
        ("b27_t_slice_to_string", "scoped struct L { src: str, pos: usize, toks: List[String] }\nfn mk(src: str) -> L { L { src, pos: 0, toks: List.new() } }\nimpl L { fn word(mut self) -> usize { const start = self.pos; self.pos += 2; self.toks.push(self.src[start..self.pos].to_string()); self.toks.len() } }\nfn main() { var l = mk(\"abcd\"); println(\"{l.word()}\") }\n", Legal, "L.word"),
        ("b27_t_slice_compared", "scoped struct L { src: str, pos: usize, toks: List[String] }\nfn mk(src: str) -> L { L { src, pos: 0, toks: List.new() } }\nimpl L { fn word(mut self) -> bool { const start = self.pos; self.pos += 2; self.src[start..self.pos] == \"ab\" } }\nfn main() { var l = mk(\"abcd\"); println(\"{l.word()}\") }\n", Legal, "L.word"),
        ("b27_r_owned_field", "scoped struct N { src: str, name: String }\nfn mkn(src: str) -> N { N { src, name: \"ab\".to_string() } }\nimpl N { fn word(mut self) -> usize { const w = self.name[0..self.name.len()]; self.name.push_str(\"x\"); w.len() } }\nfn main() { var n = mkn(\"a\"); println(\"{n.word()}\") }\n", LegalPending, "N.word"),
        ("b27_r_src_written", "scoped struct L { src: str, pos: usize, toks: List[String] }\nfn mk(src: str) -> L { L { src, pos: 0, toks: List.new() } }\nimpl L { fn word(mut self) -> usize { const start = self.pos; self.pos += 2; const w = self.src[start..self.pos]; self.src = \"x\"; w.len() } }\nfn main() { var l = mk(\"abcd\"); println(\"{l.word()}\") }\n", LegalPending, "L.word"),
        ("b27_r_slice_returned", "scoped struct L { src: str, pos: usize, toks: List[String] }\nfn mk(src: str) -> L { L { src, pos: 0, toks: List.new() } }\nimpl L { fn word(mut self) -> str { const start = self.pos; self.pos += 2; const w = self.src[start..self.pos]; w } }\nfn main() { var l = mk(\"abcd\"); println(\"{l.word()}\") }\n", LegalPending, "L.word"),
        ("b27_t_char_predicates", "scoped struct L { src: str, pos: usize, toks: List[String] }\nfn mk(src: str) -> L { L { src, pos: 0, toks: List.new() } }\nimpl L { fn word(mut self) -> bool { const c = 'a'; self.pos += 1; c.is_alphabetic() && c.is_alphanumeric() && !c.is_numeric() } }\nfn main() { var l = mk(\"abcd\"); println(\"{l.word()}\") }\n", Legal, "L.word"),
    ]);
}

/// Frozen text pairs and returned parameter slices (batch 28): a pair of
/// fixed views is a frozen local that may be lent; a slice of a parameter may
/// be returned, a slice of a local may not.
#[test]
fn frozen_text_pairs_and_param_slices() {
    pins(&[
        ("b28_t_frozen_pair", "scoped struct L { src: str, pos: usize }\nfn mk(src: str) -> L { L { src, pos: 0 } }\nimpl L { fn pair(mut self) -> usize { const start = self.pos; self.pos += 1; const (n, w) = (self.pos, self.src[start..self.pos]); n + w.len() } }\nfn main() { var l = mk(\"abcd\"); println(\"{l.pair()}\") }\n", Legal, "L.pair"),
        ("b28_t_frozen_pair_lent", "scoped struct L { src: str, pos: usize }\nfn mk(src: str) -> L { L { src, pos: 0 } }\nfn k(t: (usize, str)) -> usize { t.0 + t.1.len() }\nimpl L { fn pair(mut self) -> usize { const start = self.pos; self.pos += 1; k((self.pos, self.src[start..self.pos])) } }\nfn main() { var l = mk(\"abcd\"); println(\"{l.pair()}\") }\n", LegalPending, "L.pair"),
        ("b28_r_frozen_pair_returned", "scoped struct L { src: str, pos: usize }\nfn mk(src: str) -> L { L { src, pos: 0 } }\nimpl L { fn pair(mut self) -> (usize, str) { const start = self.pos; self.pos += 1; (self.pos, self.src[start..self.pos]) } }\nfn main() { var l = mk(\"abcd\"); const p = l.pair(); println(\"{p.0}\") }\n", LegalPending, "L.pair"),
        ("b28_t_param_slice_returned", "fn trim(s: str) -> str { if s.len() > 0 { s[0..s.len() - 1] } else { s } }\nfn main() { const r = trim(\"abc\"); println(\"{r}\") }\n", Legal, "trim"),
        ("b28_r_local_slice_returned", "fn trim(s: str) -> str { const o = s.to_string(); const v = o.as_str(); v[0..1] }\nfn main() { const r = trim(\"abc\"); println(\"{r}\") }\n", IllegalUnbuilt, "trim"),
    ]);
}

/// `s.as_str()[lo..hi]` with computed bounds (oc_view.slice_name, batch 38)
/// unwraps `StringAsStr` to watch `s` while the bounds run; mutating `s`
/// while the slice lives is rejected.
#[test]
fn slice_of_as_str_with_computed_bounds() {
    pins(&[
        ("b38_t_slice_as_str_computed_bounds", "struct S { name: String }\nimpl S { fn f(self, k: usize) -> usize { const sub = self.name.as_str()[k..self.name.len()]; sub.len() } }\nfn main() { const s = S { name: \"abc\".to_string() }; println(\"{s.f(1)}\") }\n", Legal, "S.f"),
        ("b38_f_slice_as_str_mutated_while_live", "struct S { name: String }\nimpl S { fn f(self, k: usize) -> usize { var x = \"abc\".to_string(); const sub = x.as_str()[k..x.len()]; x.push_str(\"d\"); sub.len() } }\nfn main() { const s = S { name: \"a\".to_string() }; println(\"{s.f(1)}\") }\n", Illegal, "S.f"),
    ]);
}

/// `for c in xs[i].chars()` over an indexed or shared-parameter `String`
/// (oc_each.text_source, batch 42) watches the owning list, rejecting a
/// mutation during iteration, or reads through the shared parameter's
/// grant.
#[test]
fn indexed_or_shared_text_iteration() {
    pins(&[
        ("b42_t_chars_indexed_shared", "struct S { names: List[String] }\nimpl S {\n    fn f(self, i: usize) -> usize {\n        var n: usize = 0\n        for c in self.names[i].chars() { if c == 'a' { n += 1 } }\n        n\n    }\n}\nfn main() { const s = S { names: List.new() }; println(\"{s.f(0)}\") }\n", Legal, "S.f"),
        ("b42_f_chars_indexed_mutated", "struct S { n: i64 }\nimpl S {\n    fn f(self, i: usize) -> usize {\n        var xs = List[String].new()\n        xs.push(\"abc\".to_string())\n        var n: usize = 0\n        for c in xs[i].chars() {\n            xs.clear()\n            if c == 'a' { n += 1 }\n        }\n        n\n    }\n}\nfn main() { const s = S { n: 0 }; println(\"{s.f(0)}\") }\n", Illegal, "S.f"),
    ]);
}

/// `xs[i][lo..hi]` with computed base indices (oc_view.slice_name, batch 42)
/// evaluates those indices before holding the base for the bounds.
#[test]
fn slice_with_computed_base_index() {
    pins(&[
        ("b42_t_slice_computed_base_index", "struct S { names: List[String] }\nimpl S {\n    fn f(self, i: usize, k: usize) -> usize {\n        const sub = self.names[i].as_str()[k..self.names[i].len()]\n        sub.len()\n    }\n}\nfn main() { const s = S { names: List.new() }; println(\"{s.f(0, 0)}\") }\n", Legal, "S.f"),
    ]);
}

/// Lending a `str` name whose origins are at most one real origin plus
/// static text (oc_view.single_origin, batch 43) lends that one origin; two
/// distinct real origins stay refused.
#[test]
fn lend_one_origin_beside_static_text() {
    pins(&[
        ("b43_t_lend_param_or_static", "struct S { n: i64 }\nimpl S {\n    fn f(self, what: str) -> String {\n        const op = match what { \"a\" => what, _ => \"other\" }\n        op.to_string()\n    }\n}\nfn main() { const s = S { n: 0 }; println(s.f(\"a\").as_str()) }\n", Legal, "S.f"),
        ("b43_t_lend_place_or_static", "struct S { a: String? }\nimpl S {\n    fn f(self) -> String {\n        const cwd = match self.a { Some(d) => d.as_str(), None => \"\" }\n        cwd.to_string()\n    }\n}\nfn main() { const s = S { a: None }; println(s.f().as_str()) }\n", Legal, "S.f"),
        ("b43_f_lend_local_or_static_mutated", "struct S { n: i64 }\nimpl S {\n    fn f(self, c: bool) -> String {\n        var a = \"hi\".to_string()\n        const v = if c { a.as_str() } else { \"\" }\n        a.push_str(\"!\")\n        v.to_string()\n    }\n}\nfn main() { const s = S { n: 0 }; println(s.f(true).as_str()) }\n", IllegalUnbuilt, "S.f"),
        ("b43_r_lend_two_places", "struct S { n: i64 }\nimpl S {\n    fn f(self, c: bool) -> String {\n        const a = \"a\".to_string()\n        const b = \"b\".to_string()\n        const v = if c { a.as_str() } else { b.as_str() }\n        v.to_string()\n    }\n}\nfn main() { const s = S { n: 0 }; println(s.f(true).as_str()) }\n", LegalPending, "S.f"),
    ]);
}

/// A `var` `str` local set at its declaration, whose every assignment views
/// only static text, or that text and slices or copies of one shared `str`
/// parameter, keeps that parameter's grant as its one origin instead of
/// dynamic shadows (oc_var.shadows, oc_each.named_text, batch 48). A shared
/// parameter cannot change during the call. Two parameters, a local
/// `String`, or a name not set at its declaration (it or one it copies) keep
/// the old refusal.
#[test]
fn var_str_of_one_shared_param() {
    pins(&[
        ("b48_t_var_str_param_slices_and_chars", "struct S { n: i64 }\nimpl S {\n    fn f(self, digits: str) -> usize {\n        var body = digits\n        if digits.starts_with(\"0x\") { body = digits[2..digits.len()] }\n        var count: usize = 0\n        for c in body.chars() { if c != '_' { count += 1 } }\n        count\n    }\n}\nfn main() { const s = S { n: 0 }; println(\"{s.n}\") }\n", Legal, "S.f"),
        ("b48_t_var_str_static_only_lent", "fn accept(s: str) -> usize { s.len() }\nstruct S { n: i64 }\nimpl S {\n    fn f(self, k: i64) -> usize {\n        var code = \"\"\n        if k == 1 { code = \"E0505\" } else if k == 2 { code = \"E0506\" }\n        accept(code)\n    }\n}\nfn main() { const s = S { n: 0 }; println(\"{s.n}\") }\n", Legal, "S.f"),
        ("b48_t_var_str_param_self_slice_loop", "struct S { n: i64 }\nimpl S {\n    fn f(self, t: str) -> usize {\n        var rest = t\n        var n: usize = 0\n        while rest.len() > 1 { rest = rest[1..rest.len()]; n += 1 }\n        n\n    }\n}\nfn main() { const s = S { n: 0 }; println(\"{s.n}\") }\n", Legal, "S.f"),
        ("b48_r_var_str_two_params", "struct S { n: i64 }\nimpl S {\n    fn f(self, a: str, b: str, c: bool) -> usize {\n        var s = a\n        if c { s = b }\n        s.len()\n    }\n}\nfn main() { const s = S { n: 0 }; println(\"{s.n}\") }\n", LegalPending, "S.f"),
        ("b48_r_var_str_param_and_local", "struct S { n: i64 }\nimpl S {\n    fn f(self, digits: str, c: bool) -> usize {\n        var local = \"abc\".to_string()\n        var s = digits\n        if c { s = local.as_str() }\n        local.push_str(\"!\")\n        s.len()\n    }\n}\nfn main() { const s = S { n: 0 }; println(\"{s.n}\") }\n", IllegalUnbuilt, "S.f"),
        ("b48_f_var_str_slice_bound_moved", "fn eat(take x: String) -> usize { 0 }\nstruct S { n: i64 }\nimpl S {\n    fn f(self, digits: str, c: bool) -> usize {\n        var bad = \"x\".to_string()\n        const k = eat(take bad)\n        var body = digits\n        if c { body = digits[bad.len()..1] }\n        body.len() + k\n    }\n}\nfn main() { const s = S { n: 0 }; println(\"{s.n}\") }\n", Illegal, "S.f"),
        ("b48_r_var_str_uninit", "struct S { n: i64 }\nimpl S {\n    fn f(self, digits: str, c: bool) -> usize {\n        var s: str\n        if c { s = digits }\n        s.len()\n    }\n}\nfn main() { const s = S { n: 0 }; println(\"{s.n}\") }\n", IllegalUnbuilt, "S.f"),
    ]);
}

/// A `match` on a text name whose arms are text literals or wildcards may
/// have guards when nothing can reassign the name: a `const` or a
/// parameter passed shared (batch 66). Compiled code compares the text
/// anew at each literal arm, after any guard before it ran, so the graph
/// reads the text anew there too (oc_format.match_text): the name's view
/// is checked at each comparison, and a guard that writes what it views is
/// rejected. A computed text (`s.as_str()`) has no name to check, and a
/// `var` name a guard can reassign makes later arms compare other text
/// than the source's (review lepwy2), so both stay refused. Both checkers
/// accept a guard that changes the text a later arm compares (compiled and
/// interpreted runs differ; #217).
#[test]
fn guarded_text_match_rereads_its_name() {
    pins(&[
        ("b66_t_static_name_guarded", "enum E { Intrinsic(ref(static) str, List[u32]), Other }\nstruct B { exprs: List[E] }\nstruct L { n: usize }\nfn big(s: str) -> bool { s.len() > 3 }\nimpl L {\n    fn bump(mut self, k: usize) -> usize { self.n += k; self.n }\n    fn f(mut self, b: B, e: usize) -> usize {\n        ref x = b.exprs[e]\n        const n = match x {\n            .Intrinsic(n, _) => n,\n            _ => panic(\"other\"),\n        }\n        const args = match x {\n            .Intrinsic(_, args) => args[..],\n            _ => panic(\"other\"),\n        }\n        match n {\n            \"Len\" | \"IsEmpty\" => self.bump(1),\n            \"Box\" if args.len() == 1 => self.bump(2),\n            _ if big(n) => self.bump(3),\n            _ => self.bump(4),\n        }\n    }\n}\nfn main() {\n    var b = B { exprs: List.new() }\n    var xs = List[u32].new()\n    xs.push(1)\n    b.exprs.push(E.Intrinsic(\"Box\", xs))\n    var l = L { n: 0 }\n    println(\"{l.f(b, 0)}\")\n}\n", Legal, "L.f"),
        ("b66_t_guard_reads_named_view", "fn wipe(mut s: String) -> bool { s.clear(); s.push_str(\"zzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzz\"); false }\nfn see(s: str) -> bool { s.len() > 100 }\nfn f(mut s: String) -> usize {\n    const t = s.as_str()\n    match t {\n        \"a\" if see(t) => 1,\n        \"b\" => 2,\n        _ => 3,\n    }\n}\nfn main() { var s = \"bbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbb\".to_string(); println(\"{f(mut s)}\") }\n", Legal, "f"),
        ("b66_t_param_text_guarded", "fn wipe(mut s: String) -> bool { s.clear(); s.push_str(\"zzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzz\"); false }\nfn see(s: str) -> bool { s.len() > 100 }\nfn g(t: str, mut s: String) -> usize {\n    match t {\n        \"a\" if wipe(mut s) => 1,\n        \"b\" => 2,\n        _ => 3,\n    }\n}\nfn f(mut s: String) -> usize {\n    const k = \"b\".to_string()\n    g(k.as_str(), mut s)\n}\nfn main() { var s = \"bbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbb\".to_string(); println(\"{f(mut s)}\") }\n", Legal, "g"),
        ("b66_f_guard_wipes_named_view", "fn wipe(mut s: String) -> bool { s.clear(); s.push_str(\"zzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzz\"); false }\nfn see(s: str) -> bool { s.len() > 100 }\nfn f(mut s: String) -> usize {\n    const t = s.as_str()\n    match t {\n        \"bbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbb\" if wipe(mut s) => 1,\n        \"bbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbb\" => 2,\n        _ => 3,\n    }\n}\nfn main() { var s = \"bbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbb\".to_string(); println(\"{f(mut s)}\") }\n", IllegalHole, "f"),
        ("b66_f_wild_guard_wipes_before_literal", "fn wipe(mut s: String) -> bool { s.clear(); s.push_str(\"zzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzz\"); false }\nfn see(s: str) -> bool { s.len() > 100 }\nfn f(mut s: String) -> usize {\n    const t = s.as_str()\n    match t {\n        _ if wipe(mut s) => 1,\n        \"bbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbb\" => 2,\n        _ => 3,\n    }\n}\nfn main() { var s = \"bbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbb\".to_string(); println(\"{f(mut s)}\") }\n", IllegalHole, "f"),
        ("b66_f_guard_wipes_before_last_wildcard", "fn wipe(mut s: String) -> bool { s.clear(); s.push_str(\"zzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzz\"); false }\nfn see(s: str) -> bool { s.len() > 100 }\nfn f(mut s: String) -> usize {\n    const t = s.as_str()\n    match t {\n        \"a\" => 1,\n        _ if wipe(mut s) => 2,\n        _ => 3,\n    }\n}\nfn main() { var s = \"bbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbb\".to_string(); println(\"{f(mut s)}\") }\n", LegalPending, "f"),
        ("b66_f_guard_wipe_then_use_in_arm", "fn wipe(mut s: String) -> bool { s.clear(); s.push_str(\"zzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzz\"); false }\nfn see(s: str) -> bool { s.len() > 100 }\nfn f(mut s: String) -> usize {\n    const t = s.as_str()\n    match t {\n        \"a\" if wipe(mut s) => 1,\n        _ => t.len(),\n    }\n}\nfn main() { var s = \"bbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbb\".to_string(); println(\"{f(mut s)}\") }\n", Illegal, "f"),
        ("b66_r_guarded_computed_text", "fn wipe(mut s: String) -> bool { s.clear(); s.push_str(\"zzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzz\"); false }\nfn see(s: str) -> bool { s.len() > 100 }\nfn f(mut s: String) -> usize {\n    match s.as_str() {\n        \"bbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbb\" if wipe(mut s) => 1,\n        \"bbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbb\" => 2,\n        _ => 3,\n    }\n}\nfn main() { var s = \"bbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbb\".to_string(); println(\"{f(mut s)}\") }\n", IllegalUnbuiltHole, "f"),
        ("b66_r_var_name_reassigned_in_guard", "fn f(k: usize) -> usize {\n    var t = \"x\"\n    if k > 5 { t = \"q\" }\n    match t {\n        \"x\" if { t = \"y\"; false } => 1,\n        \"y\" => 2,\n        _ => 3,\n    }\n}\nfn main() { println(\"{f(1)}\") }\n", IllegalUnbuiltHole, "f"),
        ("b66_r_var_copy_of_param_reassigned", "fn f(t0: str) -> usize {\n    var t = t0\n    match t {\n        \"x\" if { t = \"y\"; false } => 1,\n        \"y\" => 2,\n        _ => 3,\n    }\n}\nfn main() { const n = f(\"x\"); println(\"{n}\") }\n", IllegalUnbuiltHole, "f"),
        ("b66_r_var_view_reassigned_after_wipe", "fn f(mut s: String) -> usize {\n    var t = s.as_str()\n    match t {\n        \"LLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLL\" if { s.clear(); s.push_str(\"ZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZ\"); t = \"q\"; false } => 1,\n        \"LLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLL\" => 2,\n        _ => 3,\n    }\n}\nfn main() { var s = \"LLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLL\".to_string(); println(\"{f(mut s)}\") }\n", IllegalUnbuiltHole, "f"),
    ]);
}

/// An array of text literals, as a `const [str; N]` table is once inlined,
/// holds only static text (batch 69): lent to a call it is left out of the
/// graph like a literal, and sliced it is lent as the literal slot, which
/// nothing writes. An array mixing literals with views stays refused.
#[test]
fn static_text_tables() {
    pins(&[
        ("b69_t_slice_contains", "fn f(x: str) -> bool { [\"a\", \"bb\"][..].contains(x) }\nfn main() { const r = f(\"bb\"); println(\"{r}\") }\n", Legal, "f"),
        ("b69_t_array_contains", "fn f(x: str) -> bool { [\"a\", \"bb\"].contains(x) }\nfn main() { const r = f(\"bb\"); println(\"{r}\") }\n", Legal, "f"),
        ("b69_r_mixed_literal_and_view", "fn f(x: str, mut s: String) -> bool { const r = [x, s.as_str()][..].contains(\"a\"); s.clear(); r }\nfn main() { var s = \"q\".to_string(); const r = f(\"a\", mut s); println(\"{r}\") }\n", LegalPending, "f"),
        ("b69_r_static_array_to_graph_callee", "fn g(xs: [str; 2], k: usize) -> usize { xs[k].len() }\nfn f(k: usize) -> usize { g([\"a\", \"bb\"], k) }\nfn main() { const r = f(1); println(\"{r}\") }\n", LegalPending, "f"),
        ("b69_r_view_of_mixed_array_kept", "fn g(xs: [str]) -> str { xs[0] }\nfn f(mut s: String) -> usize { const v = g([s.as_str(), \"b\"][..]); s.clear(); v.len() }\nfn main() { var s = \"qqqq\".to_string(); const r = f(mut s); println(\"{r}\") }\n", IllegalUnbuilt, "f"),
    ]);
}

/// A `var` array of text has a name for each view its declaration or a
/// store puts in it, and a read of any element uses them all (#16). Stores
/// that may run again, and elements lent to a call, are refused.
#[test]
fn views_stored_in_a_text_array() {
    pins(&[
        ("ts_f_index_wipes_view", "fn wipe(mut s: String) -> usize {\n    s.clear()\n    s.push_str(\"QQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQ\")\n    0\n}\n\nfn main() {\n    var s = \"abcdefghijklmnopqrstuvwxyz0123456789\".to_string()\n    var n = s.len()\n    var w = [\"x\", \"y\"]\n    w[wipe(mut s)] = s.as_str()\n    println(w[0])\n}\n", Illegal, "main"),
        ("ts_f_index_wipes_name", "fn wipe(mut s: String) -> usize {\n    s.clear()\n    s.push_str(\"QQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQ\")\n    0\n}\n\nfn main() {\n    var s = \"abcdefghijklmnopqrstuvwxyz0123456789\".to_string()\n    var n = s.len()\n    var w = [\"x\", \"y\"]\n    const v = s.as_str()\n    w[wipe(mut s)] = v\n    println(w[0])\n}\n", Illegal, "main"),
        ("ts_f_store_in_branch", "fn wipe(mut s: String) -> usize {\n    s.clear()\n    s.push_str(\"QQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQ\")\n    0\n}\n\nfn main() {\n    var s = \"abcdefghijklmnopqrstuvwxyz0123456789\".to_string()\n    var n = s.len()\n    var w = [\"x\", \"y\"]\n    if n > 3 {\n        w[0] = s.as_str()\n    }\n    const _ = wipe(mut s)\n    println(w[0])\n}\n", IllegalHole, "main"),
        ("ts_f_moved_source", "fn wipe(mut s: String) -> usize {\n    s.clear()\n    s.push_str(\"QQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQ\")\n    0\n}\n\nfn main() {\n    var s = \"abcdefghijklmnopqrstuvwxyz0123456789\".to_string()\n    var n = s.len()\n    var w = [\"x\", \"y\"]\n    w[0] = s.as_str()\n    const t = s\n    println(w[0])\n    println(t)\n}\n", IllegalHole, "main"),
        ("ts_f_replaced_source", "fn wipe(mut s: String) -> usize {\n    s.clear()\n    s.push_str(\"QQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQ\")\n    0\n}\n\nfn main() {\n    var s = \"abcdefghijklmnopqrstuvwxyz0123456789\".to_string()\n    var n = s.len()\n    var w = [\"x\", \"y\"]\n    w[0] = s.as_str()\n    s = \"new\".to_string()\n    println(w[0])\n}\n", IllegalHole, "main"),
        ("ts_f_read_in_defer", "fn wipe(mut s: String) -> usize {\n    s.clear()\n    s.push_str(\"QQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQ\")\n    0\n}\n\nfn main() {\n    var s = \"abcdefghijklmnopqrstuvwxyz0123456789\".to_string()\n    var n = s.len()\n    var w = [\"x\", \"y\"]\n    w[0] = s.as_str()\n    defer { println(w[0]) }\n    const _ = wipe(mut s)\n}\n", IllegalHole, "main"),
        ("ts_f_later_format_part_wipes", "fn wipe(mut s: String) -> usize {\n    s.clear()\n    s.push_str(\"QQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQ\")\n    0\n}\n\nfn main() {\n    var s = \"abcdefghijklmnopqrstuvwxyz0123456789\".to_string()\n    var n = s.len()\n    var w = [\"x\", \"y\"]\n    w[0] = s.as_str()\n    println(\"{w[0]} {wipe(mut s)}\")\n}\n", IllegalHole, "main"),
        ("ts_f_compare_wipes", "fn wipe(mut s: String) -> usize {\n    s.clear()\n    s.push_str(\"QQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQ\")\n    0\n}\n\nfn main() {\n    var s = \"abcdefghijklmnopqrstuvwxyz0123456789\".to_string()\n    var n = s.len()\n    var w = [\"x\", \"y\"]\n    w[0] = s.as_str()\n    if w[0] == \"x\" || wipe(mut s) == 1 {\n        n = 1\n    }\n    println(w[0])\n}\n", IllegalHole, "main"),
        ("ts_f_trimmed", "fn wipe(mut s: String) -> usize {\n    s.clear()\n    s.push_str(\"QQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQ\")\n    0\n}\n\nfn main() {\n    var s = \"abcdefghijklmnopqrstuvwxyz0123456789\".to_string()\n    var n = s.len()\n    var w = [\"x\", \"y\"]\n    w[0] = s.as_str().trim()\n    const _ = wipe(mut s)\n    println(w[0])\n}\n", IllegalHole, "main"),
        ("ts_f_array_in_loop", "fn wipe(mut s: String) -> usize {\n    s.clear()\n    s.push_str(\"QQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQ\")\n    0\n}\n\nfn main() {\n    var s = \"abcdefghijklmnopqrstuvwxyz0123456789\".to_string()\n    var n = s.len()\n    var w = [\"x\", \"y\"]\n    for i in 0..2 {\n        var z = [\"p\", \"q\"]\n        z[i] = s.as_str()\n        const _ = wipe(mut s)\n        println(z[i])\n    }\n}\n", IllegalHole, "main"),
        ("ts_f_match_store", "fn wipe(mut s: String) -> usize {\n    s.clear()\n    s.push_str(\"QQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQ\")\n    0\n}\n\nfn main() {\n    var s = \"abcdefghijklmnopqrstuvwxyz0123456789\".to_string()\n    var n = s.len()\n    var w = [\"x\", \"y\"]\n    w[1] = match n {\n        0 => \"zero\",\n        _ => s.as_str(),\n    }\n    const _ = wipe(mut s)\n    println(w[1])\n}\n", IllegalHole, "main"),
        ("ts_f_overwritten_other", "fn wipe(mut s: String) -> usize {\n    s.clear()\n    s.push_str(\"QQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQ\")\n    0\n}\n\nfn main() {\n    var s = \"abcdefghijklmnopqrstuvwxyz0123456789\".to_string()\n    var n = s.len()\n    var w = [\"x\", \"y\"]\n    w[0] = s.as_str()\n    w[1] = \"k\"\n    const _ = wipe(mut s)\n    println(w[0])\n}\n", IllegalHole, "main"),
        ("ts_f_name_source", "fn wipe(mut s: String) -> usize {\n    s.clear()\n    s.push_str(\"QQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQ\")\n    0\n}\n\nfn main() {\n    var s = \"abcdefghijklmnopqrstuvwxyz0123456789\".to_string()\n    var n = s.len()\n    var w = [\"x\", \"y\"]\n    const v = s.as_str()\n    w[0] = v\n    const _ = wipe(mut s)\n    println(w[0])\n}\n", IllegalHole, "main"),
        ("ts_f_len_after", "fn wipe(mut s: String) -> usize {\n    s.clear()\n    s.push_str(\"QQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQ\")\n    0\n}\n\nfn main() {\n    var s = \"abcdefghijklmnopqrstuvwxyz0123456789\".to_string()\n    var n = s.len()\n    var w = [\"x\", \"y\"]\n    w[0] = s.as_str()\n    const _ = wipe(mut s)\n    println(\"{w[0].len()}\")\n}\n", IllegalHole, "main"),
        ("ts_f_repeat", "fn wipe(mut s: String) -> usize {\n    s.clear()\n    s.push_str(\"QQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQ\")\n    0\n}\n\nfn main() {\n    var s = \"abcdefghijklmnopqrstuvwxyz0123456789\".to_string()\n    var n = s.len()\n    var w = [\"x\", \"y\"]\n    var z = [\"\"; 3]\n    z[1] = s.as_str()\n    const _ = wipe(mut s)\n    println(z[1])\n}\n", IllegalHole, "main"),
        ("ts_f_inner_owner", "fn wipe(mut s: String) -> usize {\n    s.clear()\n    s.push_str(\"QQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQ\")\n    0\n}\n\nfn main() {\n    var s = \"abcdefghijklmnopqrstuvwxyz0123456789\".to_string()\n    var n = s.len()\n    var w = [\"x\", \"y\"]\n    if n > 3 {\n        const t = \"inner text that is long enough to be on the heap\".to_string()\n        w[0] = t.as_str()\n    }\n    println(w[0])\n}\n", IllegalUnbuilt, "main"),
        ("ts_f_named_from_element", "fn wipe(mut s: String) -> usize {\n    s.clear()\n    s.push_str(\"QQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQ\")\n    0\n}\n\nfn main() {\n    var s = \"abcdefghijklmnopqrstuvwxyz0123456789\".to_string()\n    var n = s.len()\n    var w = [\"x\", \"y\"]\n    w[0] = s.as_str()\n    const v = w[0]\n    const _ = wipe(mut s)\n    println(v)\n}\n", IllegalUnbuilt, "main"),
        ("ts_f_loop_store", "fn wipe(mut s: String) -> usize {\n    s.clear()\n    s.push_str(\"QQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQ\")\n    0\n}\n\nfn main() {\n    var s = \"abcdefghijklmnopqrstuvwxyz0123456789\".to_string()\n    var n = s.len()\n    var w = [\"x\", \"y\"]\n    for i in 0..2 {\n        println(w[0])\n        w[i] = s.as_str()\n        const _ = wipe(mut s)\n    }\n}\n", IllegalUnbuiltHole, "main"),
        ("ts_f_while_store", "fn wipe(mut s: String) -> usize {\n    s.clear()\n    s.push_str(\"QQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQ\")\n    0\n}\n\nfn main() {\n    var s = \"abcdefghijklmnopqrstuvwxyz0123456789\".to_string()\n    var n = s.len()\n    var w = [\"x\", \"y\"]\n    var i = 0\n    while i < 2 {\n        println(w[0])\n        w[i as! usize] = s.as_str()\n        const _ = wipe(mut s)\n        i += 1\n    }\n}\n", IllegalUnbuiltHole, "main"),
        ("ts_f_store_in_defer", "fn wipe(mut s: String) -> usize {\n    s.clear()\n    s.push_str(\"QQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQ\")\n    0\n}\n\nfn main() {\n    var s = \"abcdefghijklmnopqrstuvwxyz0123456789\".to_string()\n    var n = s.len()\n    var w = [\"x\", \"y\"]\n    defer { println(w[0]) }\n    defer { w[0] = s.as_str() }\n    const _ = wipe(mut s)\n}\n", IllegalUnbuiltHole, "main"),
        ("ts_f_second_array", "fn wipe(mut s: String) -> usize {\n    s.clear()\n    s.push_str(\"QQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQ\")\n    0\n}\n\nfn main() {\n    var s = \"abcdefghijklmnopqrstuvwxyz0123456789\".to_string()\n    var n = s.len()\n    var w = [\"x\", \"y\"]\n    w[0] = s.as_str()\n    var z = [\"p\", \"q\"]\n    z[1] = w[0]\n    const _ = wipe(mut s)\n    println(z[1])\n}\n", IllegalUnbuiltHole, "main"),
        ("ts_f_sub_slice", "fn wipe(mut s: String) -> usize {\n    s.clear()\n    s.push_str(\"QQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQ\")\n    0\n}\n\nfn main() {\n    var s = \"abcdefghijklmnopqrstuvwxyz0123456789\".to_string()\n    var n = s.len()\n    var w = [\"x\", \"y\"]\n    w[0] = s.as_str()[1..]\n    const _ = wipe(mut s)\n    println(w[0])\n}\n", IllegalUnbuiltHole, "main"),
        ("ts_f_element_argument", "fn show(t: str) -> usize {\n    println(t)\n    t.len()\n}\n\nfn wipe(mut s: String) -> usize {\n    s.clear()\n    s.push_str(\"QQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQ\")\n    0\n}\n\nfn main() {\n    var s = \"abcdefghijklmnopqrstuvwxyz0123456789\".to_string()\n    var n = s.len()\n    var w = [\"x\", \"y\"]\n    w[0] = s.as_str()\n    const _ = wipe(mut s)\n    const k = show(w[0])\n    println(\"{k}\")\n}\n", IllegalUnbuiltHole, "main"),
        ("ts_f_slice_argument", "fn show(t: str) -> usize {\n    println(t)\n    t.len()\n}\nfn all(a: [str]) { println(a[0]) }\n\nfn wipe(mut s: String) -> usize {\n    s.clear()\n    s.push_str(\"QQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQ\")\n    0\n}\n\nfn main() {\n    var s = \"abcdefghijklmnopqrstuvwxyz0123456789\".to_string()\n    var n = s.len()\n    var w = [\"x\", \"y\"]\n    w[0] = s.as_str()\n    const _ = wipe(mut s)\n    all(w[..])\n}\n", IllegalUnbuiltHole, "main"),
        ("ts_f_mut_argument", "fn set(mut a: [str; 2], s: str) { a[0] = \"z\" }\nfn show(t: str) -> usize {\n    println(t)\n    t.len()\n}\nfn all(a: [str]) { println(a[0]) }\n\nfn wipe(mut s: String) -> usize {\n    s.clear()\n    s.push_str(\"QQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQ\")\n    0\n}\n\nfn main() {\n    var s = \"abcdefghijklmnopqrstuvwxyz0123456789\".to_string()\n    var n = s.len()\n    var w = [\"x\", \"y\"]\n    w[1] = s.as_str()\n    set(mut w, \"q\")\n    const _ = wipe(mut s)\n    println(w[1])\n}\n", IllegalUnbuiltHole, "main"),
        ("ts_t_store_in_branch", "fn wipe(mut s: String) -> usize {\n    s.clear()\n    s.push_str(\"QQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQ\")\n    0\n}\n\nfn main() {\n    var s = \"abcdefghijklmnopqrstuvwxyz0123456789\".to_string()\n    var n = s.len()\n    var w = [\"x\", \"y\"]\n    if n > 3 {\n        w[0] = s.as_str()\n    }\n    println(w[0])\n    const _ = wipe(mut s)\n}\n", Legal, "main"),
        ("ts_t_index_before_view", "fn wipe(mut s: String) -> usize {\n    s.clear()\n    s.push_str(\"QQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQ\")\n    0\n}\n\nfn main() {\n    var s = \"abcdefghijklmnopqrstuvwxyz0123456789\".to_string()\n    var n = s.len()\n    var w = [\"x\", \"y\"]\n    const k = wipe(mut s)\n    w[k] = s.as_str()\n    println(w[k])\n}\n", Legal, "main"),
        ("ts_t_match_store", "fn wipe(mut s: String) -> usize {\n    s.clear()\n    s.push_str(\"QQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQ\")\n    0\n}\n\nfn main() {\n    var s = \"abcdefghijklmnopqrstuvwxyz0123456789\".to_string()\n    var n = s.len()\n    var w = [\"x\", \"y\"]\n    w[1] = match n {\n        0 => \"zero\",\n        _ => s.as_str(),\n    }\n    println(w[1])\n    const _ = wipe(mut s)\n}\n", Legal, "main"),
        ("ts_t_read_in_defer", "fn wipe(mut s: String) -> usize {\n    s.clear()\n    s.push_str(\"QQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQ\")\n    0\n}\n\nfn main() {\n    var s = \"abcdefghijklmnopqrstuvwxyz0123456789\".to_string()\n    var n = s.len()\n    var w = [\"x\", \"y\"]\n    w[0] = s.as_str()\n    defer { println(w[0]) }\n    println(s)\n}\n", Legal, "main"),
        ("ts_t_array_in_loop", "fn wipe(mut s: String) -> usize {\n    s.clear()\n    s.push_str(\"QQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQ\")\n    0\n}\n\nfn main() {\n    var s = \"abcdefghijklmnopqrstuvwxyz0123456789\".to_string()\n    var n = s.len()\n    var w = [\"x\", \"y\"]\n    for i in 0..2 {\n        var z = [\"p\", \"q\"]\n        z[i] = s.as_str()\n        println(z[i])\n        const _ = wipe(mut s)\n    }\n}\n", Legal, "main"),
        ("ts_t_repeat", "fn wipe(mut s: String) -> usize {\n    s.clear()\n    s.push_str(\"QQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQ\")\n    0\n}\n\nfn main() {\n    var s = \"abcdefghijklmnopqrstuvwxyz0123456789\".to_string()\n    var n = s.len()\n    var w = [\"x\", \"y\"]\n    var z = [\"\"; 3]\n    z[1] = s.as_str()\n    println(z[1])\n    const _ = wipe(mut s)\n}\n", Legal, "main"),
        ("ts_t_element_argument", "fn show(t: str) -> usize {\n    println(t)\n    t.len()\n}\n\nfn wipe(mut s: String) -> usize {\n    s.clear()\n    s.push_str(\"QQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQ\")\n    0\n}\n\nfn main() {\n    var s = \"abcdefghijklmnopqrstuvwxyz0123456789\".to_string()\n    var n = s.len()\n    var w = [\"x\", \"y\"]\n    w[0] = s.as_str()\n    const k = show(w[0])\n    const _ = wipe(mut s)\n    println(\"{k}\")\n}\n", LegalPending, "main"),
        ("ts_f_len_nonzero_wipes", "fn wipe(mut s: String) {\n    s.clear()\n    s.push_str(\"zzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzz\")\n}\n\nfn main() {\n    var s = \"a long enough text to be on the heap\".to_string()\n    var w = [\"x\", \"y\"]\n    w[0] = s.as_str()\n    if w[0].len() > 3 {\n        wipe(mut s)\n    }\n    println(w[0])\n}\n", IllegalHole, "main"),
        ("ts_f_len_zero_wipes", "fn wipe(mut s: String) {\n    s.clear()\n    s.push_str(\"zzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzz\")\n}\n\nfn main() {\n    var s = \"a long enough text to be on the heap\".to_string()\n    var w = [\"x\", \"y\"]\n    w[0] = s.as_str()\n    if w[0].len() == 0 {\n        wipe(mut s)\n    }\n    println(w[0])\n}\n", IllegalHole, "main"),
        ("ts_f_len_named_wipes", "fn wipe(mut s: String) {\n    s.clear()\n    s.push_str(\"zzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzz\")\n}\n\nfn main() {\n    var s = \"a long enough text to be on the heap\".to_string()\n    var w = [\"x\", \"y\"]\n    w[0] = s.as_str()\n    const n = w[0].len()\n    if n != 0 {\n        wipe(mut s)\n    }\n    println(w[0])\n}\n", IllegalHole, "main"),
        ("ts_f_len_while_wipes", "fn wipe(mut s: String) {\n    s.clear()\n    s.push_str(\"zzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzz\")\n}\n\nfn main() {\n    var s = \"a long enough text to be on the heap\".to_string()\n    var w = [\"x\", \"y\"]\n    w[0] = s.as_str()\n    var k = w[0].len()\n    while k > 30 {\n        wipe(mut s)\n        k -= 30\n    }\n    println(w[0])\n}\n", IllegalHole, "main"),
        ("ts_t_len_branch", "fn wipe(mut s: String) {\n    s.clear()\n    s.push_str(\"zzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzz\")\n}\n\nfn main() {\n    var s = \"a long enough text to be on the heap\".to_string()\n    var w = [\"x\", \"y\"]\n    w[0] = s.as_str()\n    if w[0].len() > 3 {\n        println(w[0])\n    } else {\n        println(\"short\")\n    }\n    wipe(mut s)\n    println(s)\n}\n", Legal, "main"),
    ]);
}
