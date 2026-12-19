//! Batched lowering rules of the ownership MIR pilot (`andlang oc`) from
//! batch 25 on: fixed and handed scoped values, frozen text, and std
//! protocol loops. The earlier batches are in `ownership_rules.rs`. In
//! shadow: production admission is unchanged.

mod fixtures;

use std::path::{Path, PathBuf};
use std::process::{Command, Output};
use std::sync::OnceLock;

fn compiler() -> &'static Path {
    static EXE: OnceLock<PathBuf> = OnceLock::new();
    EXE.get_or_init(|| fixtures::build_stage1("andlang-oc-batches-stage1"))
}

fn run(command: &str, name: &str, source: &str) -> Output {
    let file = Path::new(env!("CARGO_TARGET_TMPDIR")).join(format!("ocb_{name}.and"));
    std::fs::write(&file, source).unwrap();
    Command::new(compiler())
        .args([command, "--error-format=short"])
        .arg(&file)
        .current_dir(fixtures::root())
        .output()
        .unwrap()
}

/// The validator's verdict on the graph the MIR emits: "true", "false",
/// or "refused" where the pilot does not build the program (status 3).
fn verdict(name: &str, source: &str) -> String {
    let out = run("oc", name, source);
    let graph = String::from_utf8_lossy(&out.stdout);
    if graph.contains("main_rows result after = true.") {
        "true".to_string()
    } else if graph.contains("main_rows result after = false.") {
        "false".to_string()
    } else if out.status.code() == Some(3) {
        "refused".to_string()
    } else {
        panic!("{name}: no verdict: {}", String::from_utf8_lossy(&out.stderr))
    }
}

fn check_accepts(name: &str, source: &str) -> bool {
    run("check", name, source).status.success()
}

/// The census fate (`valid`, `refused`, ...) of function `func` of the
/// program, for a function whose program `oc` refuses elsewhere.
fn census_fate(name: &str, source: &str, func: &str) -> String {
    let out = run("oc-census", name, source);
    let census = String::from_utf8_lossy(&out.stdout);
    let suffix = format!(":{func}");
    census
        .lines()
        .map(|l| l.split('\t').collect::<Vec<_>>())
        .find(|c| c.len() > 4 && c[0] == "CENSUS" && c[4].ends_with(&suffix))
        .map(|c| c[1].to_string())
        .unwrap_or_else(|| panic!("{name}: no census line for {func}"))
}

/// A fixed scoped struct local (oc_fixlocal): `var l = mk(s)` of a scoped
/// struct whose scoped fields are all `str`, from a call whose scoped
/// arguments are shared `str` parameters or literals, is a slot with its
/// `str` fields integer leaves. Owned fields may be written and moved and
/// the local lent whole to graph functions; writing a `str` field,
/// replacing, returning or storing it, or an origin that is a local, is
/// refused. `mk` itself is refused (a handed value other than static
/// text), so `oc` refuses every program and `f`'s census fate is pinned.
#[test]
fn batch_twentyfive_rules() {
    for (name, source, want, fate, checked) in [
        ("b25_t_fixed_local_basic", "scoped struct L { src: str, pos: usize, toks: List[u32] }\nfn mk(src: str) -> L { L { src, pos: 0, toks: List.new() } }\nimpl L { fn step(mut self) { self.pos += 1; self.toks.push(self.pos as! u32) } fn peek(self) -> usize { self.src.len() - self.pos } }\nfn f(s: str) -> usize { var l = mk(s); l.pos += 1; l.step(); l.peek() }\nfn main() { const n = f(\"abc\"); println(\"{n}\") }\n", "true", "valid", true),
        ("b25_t_fixed_local_take_owned_field", "scoped struct L { src: str, pos: usize, toks: List[u32] }\nfn mk(src: str) -> L { L { src, pos: 0, toks: List.new() } }\nimpl L { fn step(mut self) { self.pos += 1; self.toks.push(self.pos as! u32) } fn peek(self) -> usize { self.src.len() - self.pos } }\nfn f(s: str) -> List[u32] { var l = mk(s); l.step(); take l.toks }\nfn main() { const v = f(\"abc\"); println(\"{v.len()}\") }\n", "true", "valid", true),
        ("b25_r_fixed_local_str_field_write", "scoped struct L { src: str, pos: usize, toks: List[u32] }\nfn mk(src: str) -> L { L { src, pos: 0, toks: List.new() } }\nimpl L { fn step(mut self) { self.pos += 1; self.toks.push(self.pos as! u32) } fn peek(self) -> usize { self.src.len() - self.pos } }\nfn f(s: str) -> usize { var l = mk(s); l.src = \"x\"; l.peek() }\nfn main() { const n = f(\"abc\"); println(\"{n}\") }\n", "refused", "refused", true),
        ("b25_r_fixed_local_reassigned", "scoped struct L { src: str, pos: usize, toks: List[u32] }\nfn mk(src: str) -> L { L { src, pos: 0, toks: List.new() } }\nimpl L { fn step(mut self) { self.pos += 1; self.toks.push(self.pos as! u32) } fn peek(self) -> usize { self.src.len() - self.pos } }\nfn f(s: str) -> usize { var l = mk(s); l.step(); l = mk(s); l.peek() }\nfn main() { const n = f(\"abc\"); println(\"{n}\") }\n", "refused", "refused", true),
        ("b25_r_fixed_local_returned", "scoped struct L { src: str, pos: usize, toks: List[u32] }\nfn mk(src: str) -> L { L { src, pos: 0, toks: List.new() } }\nimpl L { fn step(mut self) { self.pos += 1; self.toks.push(self.pos as! u32) } fn peek(self) -> usize { self.src.len() - self.pos } }\nfn f(s: str) -> L { var l = mk(s); l.step(); return l }\nfn main() { const l = f(\"abc\"); println(\"{l.peek()}\") }\n", "refused", "refused", true),
        ("b25_r_fixed_local_stored", "scoped struct L { src: str, pos: usize, toks: List[u32] }\nfn mk(src: str) -> L { L { src, pos: 0, toks: List.new() } }\nimpl L { fn step(mut self) { self.pos += 1; self.toks.push(self.pos as! u32) } fn peek(self) -> usize { self.src.len() - self.pos } }\nscoped struct W { l: L, n: u32 }\nfn f(s: str) -> usize { var l = mk(s); l.step(); const w = W { l: take l, n: 1 }; w.l.peek() }\nfn main() { const n = f(\"abc\"); println(\"{n}\") }\n", "refused", "refused", true),
        ("b25_r_fixed_local_origin_local_live", "scoped struct L { src: str, pos: usize, toks: List[u32] }\nfn mk(src: str) -> L { L { src, pos: 0, toks: List.new() } }\nimpl L { fn step(mut self) { self.pos += 1; self.toks.push(self.pos as! u32) } fn peek(self) -> usize { self.src.len() - self.pos } }\nfn f(s: str) -> usize { var t = s.to_string(); var l = mk(t.as_str()); t.push_str(\"c\"); l.peek() }\nfn main() { const n = f(\"abc\"); println(\"{n}\") }\n", "refused", "refused", true),
        ("b25_r_fixed_local_origin_local_dead", "scoped struct L { src: str, pos: usize, toks: List[u32] }\nfn mk(src: str) -> L { L { src, pos: 0, toks: List.new() } }\nimpl L { fn step(mut self) { self.pos += 1; self.toks.push(self.pos as! u32) } fn peek(self) -> usize { self.src.len() - self.pos } }\nfn f(s: str) -> usize { var t = s.to_string(); var l = mk(t.as_str()); const n = l.peek(); t.push_str(\"c\"); n }\nfn main() { const n = f(\"abc\"); println(\"{n}\") }\n", "refused", "refused", true),
        ("b25_t_fixed_local_literal_origin", "scoped struct L { src: str, pos: usize, toks: List[u32] }\nfn mk(src: str) -> L { L { src, pos: 0, toks: List.new() } }\nimpl L { fn step(mut self) { self.pos += 1; self.toks.push(self.pos as! u32) } fn peek(self) -> usize { self.src.len() - self.pos } }\nfn f(s: str) -> usize { var l = mk(\"lit\"); l.step(); l.peek() + s.len() }\nfn main() { const n = f(\"abc\"); println(\"{n}\") }\n", "true", "valid", true),
        ("b25_t_fixed_local_lent_mut_graph", "scoped struct L { src: str, pos: usize, toks: List[u32] }\nfn mk(src: str) -> L { L { src, pos: 0, toks: List.new() } }\nimpl L { fn step(mut self) { self.pos += 1; self.toks.push(self.pos as! u32) } fn peek(self) -> usize { self.src.len() - self.pos } }\nfn g(mut l: L) { l.pos += 1; l.step() }\nfn f(s: str) -> usize { var l = mk(s); g(mut l); l.peek() }\nfn main() { const n = f(\"abc\"); println(\"{n}\") }\n", "true", "valid", true),
    ] {
        assert_eq!(check_accepts(name, source), checked, "{name}: check");
        assert!(checked || want != "true", "{name}: the graph accepts what the checker rejects");
        assert_eq!(verdict(name, source), want, "{name}");
        assert_eq!(census_fate(name, source, "f"), fate, "{name}: census");
    }
}

/// A scoped struct result built by a struct literal (oc_hand.built):
/// each `str` field text or a shared `str` parameter among the declared
/// origins, the owned fields moved in, in order, and the fresh value of
/// the result's shape handed. A view of a local, a `mut` parameter and
/// struct update stay refused.
#[test]
fn batch_twentysix_rules() {
    for (name, source, want, fate, checked) in [
        ("b26_t_hand_param", "scoped struct L { src: str, pos: usize, toks: List[u32] }\nfn mk(src: str) -> L { L { src, pos: 0, toks: List.new() } }\nfn main() { var l = mk(\"abc\"); l.pos += 1; println(\"{l.pos}\") }\n", "true", "valid", true),
        ("b26_t_hand_literal", "scoped struct L { src: str, pos: usize, toks: List[u32] }\nfn mk(src: str) -> L { L { src: \"lit\", pos: 0, toks: List.new() } }\nfn main() { var l = mk(\"abc\"); l.pos += 1; println(\"{l.pos}\") }\n", "true", "valid", true),
        ("b26_r_hand_local_view", "scoped struct L { src: str, pos: usize, toks: List[u32] }\nfn mk(src: str) -> L { const t = \"x\".to_string(); L { src: t.as_str(), pos: 0, toks: List.new() } }\nfn main() { var l = mk(\"abc\"); l.pos += 1; println(\"{l.pos}\") }\n", "refused", "refused", false),
        ("b26_t_hand_second_param", "scoped struct L { src: str, pos: usize, toks: List[u32] }\nfn mk(a: str, src: str) -> L { L { src, pos: a.len(), toks: List.new() } }\nfn main() { var l = mk(\"x\", \"abc\"); l.pos += 1; println(\"{l.pos}\") }\n", "true", "valid", true),
        ("b26_t_hand_owned_moved", "scoped struct L { src: str, pos: usize, toks: List[u32] }\nfn mk(src: str, take v: List[u32]) -> L { L { src, pos: v.len(), toks: v } }\nfn main() { var l = mk(\"abc\", List.new()); l.pos += 1; println(\"{l.pos}\") }\n", "true", "valid", true),
        ("b26_r_hand_update", "scoped struct L { src: str, pos: usize, toks: List[u32] }\nfn mk(src: str) -> L { const base = L { src, pos: 0, toks: List.new() }; L { pos: 1, ..base } }\nfn main() { var l = mk(\"abc\"); l.pos += 1; println(\"{l.pos}\") }\n", "refused", "refused", true),
        ("b26_r_hand_mut_param", "scoped struct L { src: str, pos: usize, toks: List[u32] }\nfn mk(mut src: str) -> L { L { src, pos: 0, toks: List.new() } }\nfn main() { var s = \"abc\"; var l = mk(mut s); l.pos += 1; println(\"{l.pos}\") }\n", "refused", "refused", true),
    ] {
        assert_eq!(check_accepts(name, source), checked, "{name}: check");
        assert!(checked || want != "true", "{name}: the graph accepts what the checker rejects");
        assert_eq!(verdict(name, source), want, "{name}");
        assert_eq!(census_fate(name, source, "mk"), fate, "{name}: census");
    }
}

/// Gate 3 batch 27: a slice, with computed bounds, of a `str` field of a
/// scoped parameter passed `mut` views text fixed for the call (views_kept
/// refuses writes and `mut` lends of that field), so it needs no loan:
/// named, copied, compared. A slice of an owned field, a written `str`
/// field and a returned slice stay refused; pure `char` predicates are
/// built-ins with a fresh scalar result.
#[test]
fn batch_twentyseven_rules() {
    for (name, source, want, fate, checked, func) in [
        ("b27_t_slice_name", "scoped struct L { src: str, pos: usize, toks: List[String] }\nfn mk(src: str) -> L { L { src, pos: 0, toks: List.new() } }\nimpl L { fn word(mut self) -> usize { const start = self.pos; self.pos += 2; const w = self.src[start..self.pos]; self.toks.push(w.to_string()); w.len() } }\nfn main() { var l = mk(\"abcd\"); println(\"{l.word()}\") }\n", "true", "valid", true, "L.word"),
        ("b27_t_slice_to_string", "scoped struct L { src: str, pos: usize, toks: List[String] }\nfn mk(src: str) -> L { L { src, pos: 0, toks: List.new() } }\nimpl L { fn word(mut self) -> usize { const start = self.pos; self.pos += 2; self.toks.push(self.src[start..self.pos].to_string()); self.toks.len() } }\nfn main() { var l = mk(\"abcd\"); println(\"{l.word()}\") }\n", "true", "valid", true, "L.word"),
        ("b27_t_slice_compared", "scoped struct L { src: str, pos: usize, toks: List[String] }\nfn mk(src: str) -> L { L { src, pos: 0, toks: List.new() } }\nimpl L { fn word(mut self) -> bool { const start = self.pos; self.pos += 2; self.src[start..self.pos] == \"ab\" } }\nfn main() { var l = mk(\"abcd\"); println(\"{l.word()}\") }\n", "true", "valid", true, "L.word"),
        ("b27_r_owned_field", "scoped struct N { src: str, name: String }\nfn mkn(src: str) -> N { N { src, name: \"ab\".to_string() } }\nimpl N { fn word(mut self) -> usize { const w = self.name[0..self.name.len()]; self.name.push_str(\"x\"); w.len() } }\nfn main() { var n = mkn(\"a\"); println(\"{n.word()}\") }\n", "refused", "refused", true, "N.word"),
        ("b27_r_src_written", "scoped struct L { src: str, pos: usize, toks: List[String] }\nfn mk(src: str) -> L { L { src, pos: 0, toks: List.new() } }\nimpl L { fn word(mut self) -> usize { const start = self.pos; self.pos += 2; const w = self.src[start..self.pos]; self.src = \"x\"; w.len() } }\nfn main() { var l = mk(\"abcd\"); println(\"{l.word()}\") }\n", "refused", "refused", true, "L.word"),
        ("b27_r_slice_returned", "scoped struct L { src: str, pos: usize, toks: List[String] }\nfn mk(src: str) -> L { L { src, pos: 0, toks: List.new() } }\nimpl L { fn word(mut self) -> str { const start = self.pos; self.pos += 2; const w = self.src[start..self.pos]; w } }\nfn main() { var l = mk(\"abcd\"); println(\"{l.word()}\") }\n", "refused", "refused", true, "L.word"),
        ("b27_t_char_predicates", "scoped struct L { src: str, pos: usize, toks: List[String] }\nfn mk(src: str) -> L { L { src, pos: 0, toks: List.new() } }\nimpl L { fn word(mut self) -> bool { const c = 'a'; self.pos += 1; c.is_alphabetic() && c.is_alphanumeric() && !c.is_numeric() } }\nfn main() { var l = mk(\"abcd\"); println(\"{l.word()}\") }\n", "true", "valid", true, "L.word"),
    ] {
        assert_eq!(check_accepts(name, source), checked, "{name}: check");
        assert!(checked || want != "true", "{name}: the graph accepts what the checker rejects");
        assert_eq!(verdict(name, source), want, "{name}");
        assert_eq!(census_fate(name, source, func), fate, "{name}: census");
    }
}

#[test]
fn batch_twentyeight_rules() {
    for (name, source, want, fate, checked, func) in [
        ("b28_t_frozen_pair", "scoped struct L { src: str, pos: usize }\nfn mk(src: str) -> L { L { src, pos: 0 } }\nimpl L { fn pair(mut self) -> usize { const start = self.pos; self.pos += 1; const (n, w) = (self.pos, self.src[start..self.pos]); n + w.len() } }\nfn main() { var l = mk(\"abcd\"); println(\"{l.pair()}\") }\n", "true", "valid", true, "L.pair"),
        ("b28_t_frozen_pair_lent", "scoped struct L { src: str, pos: usize }\nfn mk(src: str) -> L { L { src, pos: 0 } }\nfn k(t: (usize, str)) -> usize { t.0 + t.1.len() }\nimpl L { fn pair(mut self) -> usize { const start = self.pos; self.pos += 1; k((self.pos, self.src[start..self.pos])) } }\nfn main() { var l = mk(\"abcd\"); println(\"{l.pair()}\") }\n", "refused", "valid", true, "L.pair"),
        ("b28_r_frozen_pair_returned", "scoped struct L { src: str, pos: usize }\nfn mk(src: str) -> L { L { src, pos: 0 } }\nimpl L { fn pair(mut self) -> (usize, str) { const start = self.pos; self.pos += 1; (self.pos, self.src[start..self.pos]) } }\nfn main() { var l = mk(\"abcd\"); const p = l.pair(); println(\"{p.0}\") }\n", "refused", "refused", true, "L.pair"),
        ("b28_t_param_slice_returned", "fn trim(s: str) -> str { if s.len() > 0 { s[0..s.len() - 1] } else { s } }\nfn main() { const r = trim(\"abc\"); println(\"{r}\") }\n", "true", "valid", true, "trim"),
        ("b28_r_local_slice_returned", "fn trim(s: str) -> str { const o = s.to_string(); const v = o.as_str(); v[0..1] }\nfn main() { const r = trim(\"abc\"); println(\"{r}\") }\n", "refused", "refused", false, "trim"),
    ] {
        assert_eq!(check_accepts(name, source), checked, "{name}: check");
        assert!(checked || want != "true", "{name}: the graph accepts what the checker rejects");
        assert_eq!(verdict(name, source), want, "{name}");
        assert_eq!(census_fate(name, source, func), fate, "{name}: census");
    }
}

/// Library iteration (oc_proto): a shared `for` over a place through the
/// iteration protocol, with a library iterator and `next`
/// (check_protofact), is a loop over the source. The iterator is never
/// built; an owned source is lent shared for the whole loop, and a `ref`
/// item, alone or the one name of a tuple pattern of wildcards, is a view
/// of all of the source as one leaf, held until the item's last use. A
/// write to the source in the body is rejected, which the source checker
/// accepts (#217), and so are a write to it under a loop over the item
/// (or an item of the item) and a `mut` lend of it beside the item in one
/// call. An item stored past the loop is refused (a scoped `Option`). A
/// user `Iterator`, or a program's own type with a library `Iterable`
/// impl (even one named `Arena`), records no fact and is unchanged.
#[test]
fn batch_twentynine_rules() {
    for (name, source, want, fate, checked) in [
        ("b29_t_arena_param_sum", "fn f(a: Arena[i64]) -> i64 { var s = 0; for (_, x) in a { s += x } s }\nfn main() { var a = Arena[i64].new(); const _ = a.add(3); println(\"{f(a)}\") }\n", "true", "valid", true),
        ("b29_t_map_keys_local", "fn f() -> usize { var m = Map[u32, u32].new(); m.insert(1, 2); var s = 0usize; for k in m.keys() { s += k as usize } s }\nfn main() { println(\"{f()}\") }\n", "true", "valid", true),
        ("b29_f_arena_add_in_loop", "fn f() -> i64 { var a = Arena[i64].new(); const _ = a.add(1); var s = 0; for (_, x) in a { s += x; const _ = a.add(2) } s }\nfn main() { println(\"{f()}\") }\n", "false", "rejected", true),
        ("b29_f_map_insert_in_keys", "fn f() -> usize { var m = Map[u32, u32].new(); m.insert(1, 2); var s = 0usize; for k in m.keys() { s += k as usize; m.insert(3, 4) } s }\nfn main() { println(\"{f()}\") }\n", "false", "rejected", true),
        ("b29_r_item_stored_outside", "fn f() -> i64 { var a = Arena[i64].new(); const _ = a.add(1); var last: ref i64? = None; for (_, x) in a { last = Some(x) } a = Arena[i64].new(); if last is Some(v) { v } else { 0 } }\nfn main() { println(\"{f()}\") }\n", "refused", "refused", false),
        ("b29_f_item_loop_write", "fn f() -> i64 { var o = Arena[List[i64]].new(); var l = List[i64].new(); l.push(1); l.push(2); const _ = o.add(take l); var s = 0; for (_, inner) in o { for x in inner { s += x; if s == 1 { o = Arena[List[i64]].new() } } return s } s }\nfn main() { println(\"{f()}\") }\n", "false", "rejected", false),
        ("b29_f_item_protocol_loop_write", "fn f() -> i64 { var o = Arena[Arena[i64]].new(); var l = Arena[i64].new(); const _ = l.add(1000); const _ = o.add(take l); var s = 0; for (_, inner) in o { for (_, x) in inner { s += x; if x == 1000 { o = Arena[Arena[i64]].new() } } return s } s }\nfn main() { println(\"{f()}\") }\n", "false", "rejected", true),
        ("b29_f_item_beside_mut_source", "fn g(s: String, mut a: Arena[String]) -> String { a = Arena[String].new(); s.clone() }\nfn f() -> String { var a = Arena[String].new(); const _ = a.add(\"x\".to_string()); for (_, x) in a { return g(x, mut a) } String.new() }\nfn main() { println(\"{f()}\") }\n", "false", "rejected", true),
        ("b29_t_user_arena", "struct Arena { n: u32 }\nstruct It { n: u32 }\nimpl Iterator for It { type Item = u32\n    fn next(mut self) -> u32? { if self.n == 0 { None } else { self.n -= 1; Some(self.n) } } }\nimpl Iterable for Arena { type Item = u32\n    type Iter = It\n    fn iter(self) -> It { It { n: self.n } } }\nfn f() -> u32 { var a = Arena { n: 3 }; var s = 0u32; for x in a { s += x } s }\nfn main() { println(\"{f()}\") }\n", "true", "valid", true),
        ("b29_t_user_iterator", "struct C { n: u32 }\nimpl Iterator for C { type Item = u32\n    fn next(mut self) -> u32? { if self.n == 0 { None } else { self.n -= 1; Some(self.n) } } }\nfn f() -> u32 { var c = C { n: 3 }; var s = 0u32; for x in c { s += x } s }\nfn main() { println(\"{f()}\") }\n", "true", "valid", true),
    ] {
        assert_eq!(check_accepts(name, source), checked, "{name}: check");
        assert!(checked || want != "true", "{name}: the graph accepts what the checker rejects");
        assert_eq!(verdict(name, source), want, "{name}");
        assert_eq!(census_fate(name, source, "f"), fate, "{name}: census");
    }
}

/// Protocol loops (batch 30). A copy aggregate read through a `ref` item,
/// itself one collapsed leaf, is copied leaf by leaf from that leaf
/// rather than from field paths the leaf does not have; lending the
/// source `mut` beside it is still rejected. A protocol loop over an
/// element of a list (`v[i].keys()`) views the list's one leaf, so a
/// push to the list in the body is rejected. An `Id` bound beside the
/// item (`(id, x)`) is a fresh copy since batch 31.
#[test]
fn batch_thirty_rules() {
    for (name, source, want, fate, checked) in [
        ("b30_t_item_copy_field_arg", "copy struct Span { a: u32, b: u32 }\nstruct E { span: Span, n: u32 }\nfn k(mut c: List[u32], s: Span) { c.push(s.a + s.b) }\nfn f() -> usize { var a = Arena[E].new(); const _ = a.add(E { span: Span { a: 1, b: 2 }, n: 3 }); var c = List[u32].new(); for (_, e) in a { k(mut c, e.span) } c.len() }\nfn main() { println(\"{f()}\") }\n", "true", "valid", true),
        ("b30_f_item_copy_field_beside_mut_source", "copy struct Span { a: u32, b: u32 }\nstruct E { span: Span, n: u32 }\nfn k(mut c: Arena[E], s: Span) { c = Arena[E].new() }\nfn f() -> usize { var a = Arena[E].new(); const _ = a.add(E { span: Span { a: 1, b: 2 }, n: 3 }); for (_, e) in a { k(mut a, e.span) } 0 }\nfn main() { println(\"{f()}\") }\n", "false", "rejected", true),
        ("b30_t_indexed_map_keys", "fn f() -> usize { var v = List[Map[String, u32]].new(); v.push(Map[String, u32].new()); const i = 0usize; var s = 0usize; for k in v[i].keys() { s += k.len() } s }\nfn main() { println(\"{f()}\") }\n", "true", "valid", true),
        ("b30_f_indexed_map_keys_push", "fn f() -> usize { var v = List[Map[String, u32]].new(); v.push(Map[String, u32].new()); const i = 0usize; var s = 0usize; for k in v[i].keys() { s += k.len(); v.push(Map[String, u32].new()) } s }\nfn main() { println(\"{f()}\") }\n", "false", "rejected", true),
        ("b30_t_arena_id_and_item", "fn f() -> i64 { var a = Arena[i64].new(); const _ = a.add(3); var s = 0; var ids = List[Id[i64]].new(); for (id, x) in a { s += x; ids.push(id) } s }\nfn main() { println(\"{f()}\") }\n", "true", "valid", true),
        ("b30_f_arena_id_and_item_add", "fn f() -> i64 { var a = Arena[i64].new(); const _ = a.add(3); var s = 0; var ids = List[Id[i64]].new(); for (id, x) in a { s += x; ids.push(id); const _ = a.add(4) } s }\nfn main() { println(\"{f()}\") }\n", "false", "rejected", true),
    ] {
        assert_eq!(check_accepts(name, source), checked, "{name}: check");
        assert!(checked || want != "true", "{name}: the graph accepts what the checker rejects");
        assert_eq!(verdict(name, source), want, "{name}");
        assert_eq!(census_fate(name, source, "f"), fate, "{name}: census");
    }
}

/// Protocol loops (batch 31). A copy part bound beside a `ref` item, or
/// alone (`(id, _)`), is a fresh owned value of its own shape, which a
/// stand-in reads from the source under the loop's hold each iteration:
/// no view, so it may outlive the loop, while adding to an owned arena
/// in the body is still rejected. Two views (`(k, v)` of `Map.iter()`)
/// are still refused.
#[test]
fn batch_thirtyone_rules() {
    for (name, source, want, fate, checked) in [
        ("b31_t_arena_param_id_and_item", "fn f(a: Arena[i64]) -> i64 { var s = 0; var ids = List[Id[i64]].new(); for (id, x) in a { s += x; ids.push(id) } s }\nfn main() { var a = Arena[i64].new(); const _ = a.add(3); println(\"{f(a)}\") }\n", "true", "valid", true),
        ("b31_f_arena_id_only_add", "fn f() -> usize { var a = Arena[i64].new(); const _ = a.add(3); var ids = List[Id[i64]].new(); for (id, _) in a { ids.push(id); const _ = a.add(4) } ids.len() }\nfn main() { println(\"{f()}\") }\n", "false", "rejected", true),
        ("b31_t_arena_id_kept_after_loop", "fn f(a: Arena[i64]) -> usize { var s = 0; var ids = List[Id[i64]].new(); var last: Id[i64]? = None; for (id, x) in a { s += x; last = Some(id) } if last is Some(i) { ids.push(i) } ids.len() }\nfn main() { var a = Arena[i64].new(); const _ = a.add(3); println(\"{f(a)}\") }\n", "true", "valid", true),
        ("b31_t_arena_id_only_then_add", "fn f() -> usize { var a = Arena[i64].new(); const _ = a.add(3); var ids = List[Id[i64]].new(); for (id, _) in a { ids.push(id) } const _ = a.add(4); ids.len() }\nfn main() { println(\"{f()}\") }\n", "true", "valid", true),
        ("b31_t_field_arenas_id_and_item", "struct B { exprs: Arena[i64], blocks: Arena[String] }\nfn f(b: B) -> usize { var n = 0usize; for (e, x) in b.exprs { if x > 0 { n += e.index() } } for (k, _) in b.blocks { n += k.index() } n }\nfn main() { var b = B { exprs: Arena[i64].new(), blocks: Arena[String].new() }; const _ = b.exprs.add(3); println(\"{f(b)}\") }\n", "true", "valid", true),
        ("b31_r_map_key_and_value", "fn f(m: Map[String, u32]) -> usize { var s = 0usize; for (k, v) in m.iter() { s += k.len() + v as usize } s }\nfn main() { var m = Map[String, u32].new(); m.insert(\"a\".to_string(), 1); println(\"{f(m)}\") }\n", "refused", "refused", true),
    ] {
        assert_eq!(check_accepts(name, source), checked, "{name}: check");
        assert!(checked || want != "true", "{name}: the graph accepts what the checker rejects");
        assert_eq!(verdict(name, source), want, "{name}");
        assert_eq!(census_fate(name, source, "f"), fate, "{name}: census");
    }
}

/// Held views end in the arms of the `match` that mentions them last
/// (oc_view.arm_view, oc_bind.end_in_arm): an arm that does not use the
/// view ends its hold at its start (`Leave`, restored by its `Join`), one
/// that does at its end, and the last arm releases it. A view used after
/// the statement or declared outside the enclosing loop stays held.
#[test]
fn batch_thirtytwo_rules() {
    for (name, source, want, fate, checked) in [
        ("b32_t_view_match_arm_returns_add", "enum K { L(i64), F(i64, i64), S(String), N }\nstruct E { kind: K, n: i64 }\nstruct P { es: List[E], pos: usize }\nimpl P {\n    fn get(self) -> ref E { self.es[self.pos] }\n    fn add(mut self, n: i64) -> i64 { self.pos += 1; n }\n    fn f(mut self) -> i64 {\n        const x = self.get()\n        const k = match x.kind {\n            .L(l) => l,\n            _ => return self.add(0),\n        }\n        k\n    }\n}\nfn main() {}\n", "true", "valid", true),
        ("b32_f_view_if_chain_copy_add_not_yet", "enum K { L(i64), F(i64, i64), S(String), N }\nstruct E { kind: K, n: i64 }\nstruct P { es: List[E], pos: usize }\nimpl P {\n    fn get(self) -> ref E { self.es[self.pos] }\n    fn add(mut self, n: i64) -> i64 { self.pos += 1; n }\n    fn f(mut self) -> i64 {\n        const x = self.get()\n        if x.kind is .F(a, _) && a > 1 {\n            return self.add(a)\n        }\n        0\n    }\n}\nfn main() {}\n", "false", "rejected", true),
        ("b32_f_view_binding_used_after_add", "enum K { L(i64), F(i64, i64), S(String), N }\nstruct E { kind: K, n: i64 }\nstruct P { es: List[E], pos: usize }\nimpl P {\n    fn get(self) -> ref E { self.es[self.pos] }\n    fn add(mut self, n: i64) -> i64 { self.pos += 1; n }\n    fn f(mut self) -> i64 {\n        const x = self.get()\n        const k = match x.kind {\n            .S(s) => {\n                self.add(0)\n                s.len() as! i64\n            },\n            _ => 0,\n        }\n        k\n    }\n}\nfn main() {}\n", "false", "rejected", true),
        ("b32_f_view_used_after_match", "enum K { L(i64), F(i64, i64), S(String), N }\nstruct E { kind: K, n: i64 }\nstruct P { es: List[E], pos: usize }\nimpl P {\n    fn get(self) -> ref E { self.es[self.pos] }\n    fn add(mut self, n: i64) -> i64 { self.pos += 1; n }\n    fn f(mut self) -> i64 {\n        const x = self.get()\n        const k = match x.kind {\n            .L(l) => l,\n            _ => self.add(0),\n        }\n        k + x.n\n    }\n}\nfn main() {}\n", "false", "rejected", false),
        ("b32_r_view_match_in_loop", "enum K { L(i64), F(i64, i64), S(String), N }\nstruct E { kind: K, n: i64 }\nstruct P { es: List[E], pos: usize }\nimpl P {\n    fn get(self) -> ref E { self.es[self.pos] }\n    fn add(mut self, n: i64) -> i64 { self.pos += 1; n }\n    fn f(mut self) -> i64 {\n        const x = self.get()\n        var t = 0\n        for _ in 0..3 {\n            t += match x.kind {\n                .L(l) => l,\n                _ => self.add(0),\n            }\n        }\n        t\n    }\n}\nfn main() {}\n", "false", "rejected", false),
        ("b32_t_view_if_not_used_after", "enum K { L(i64), F(i64, i64), S(String), N }\nstruct E { kind: K, n: i64 }\nstruct P { es: List[E], pos: usize }\nimpl P {\n    fn get(self) -> ref E { self.es[self.pos] }\n    fn add(mut self, n: i64) -> i64 { self.pos += 1; n }\n    fn f(mut self) -> i64 {\n        const x = self.get()\n        if x.n > 0 {\n            self.add(1)\n        }\n        0\n    }\n}\nfn main() {}\n", "true", "valid", true),
    ] {
        assert_eq!(check_accepts(name, source), checked, "{name}: check");
        assert!(checked || want != "true", "{name}: the graph accepts what the checker rejects");
        assert_eq!(verdict(name, source), want, "{name}");
        assert_eq!(census_fate(name, source, "P.f"), fate, "{name}: census");
    }
}

/// A two-phase `mut self` receiver that is a local's field path stays
/// pending while the arguments run and is lent `mut` at the call
/// (oc_args `fixed_receiver`): its borrow starts after them, so an
/// argument may use it, even lend it `mut`. An indexed receiver is
/// located first and stays reserved. A shared receiver is still held
/// across an argument that writes it (not yet).
#[test]
fn batch_thirtythree_rules() {
    for (name, source, want, fate, checked) in [
        ("b33_t_mut_receiver_mut_inner_call", "struct S { n: i64 }\nimpl S {\n    fn g(mut self) -> i64 { self.n += 1; self.n }\n    fn h(mut self, x: i64) -> i64 { self.n += x; self.n }\n    fn read(self, x: i64) -> i64 { self.n + x }\n}\nfn f(mut s: S) -> i64 { s.h(s.g()) }\nfn main() {}\n", "true", "valid", true),
        ("b33_t_mut_receiver_two_inner_calls", "struct S { n: i64 }\nimpl S {\n    fn g(mut self) -> i64 { self.n += 1; self.n }\n    fn h(mut self, x: i64) -> i64 { self.n += x; self.n }\n    fn read(self, x: i64) -> i64 { self.n + x }\n}\nfn f(mut s: S) -> i64 { s.h(s.g() + s.g()) }\nfn main() {}\n", "true", "valid", true),
        ("b33_t_field_receiver_mut_inner_call", "struct S { n: i64 }\nimpl S {\n    fn g(mut self) -> i64 { self.n += 1; self.n }\n    fn h(mut self, x: i64) -> i64 { self.n += x; self.n }\n    fn read(self, x: i64) -> i64 { self.n + x }\n}\nstruct W { s: S, m: i64 }\nfn f(mut w: W) -> i64 { w.s.h(w.s.g()) }\nfn main() {}\n", "true", "valid", true),
        ("b33_t_receiver_written_by_argument", "struct S { n: i64 }\nimpl S {\n    fn g(mut self) -> i64 { self.n += 1; self.n }\n    fn h(mut self, x: i64) -> i64 { self.n += x; self.n }\n    fn read(self, x: i64) -> i64 { self.n + x }\n}\nfn f(mut s: S) -> i64 { s.h({ s.n = 5; 1 }) }\nfn main() {}\n", "true", "valid", true),
        ("b33_f_indexed_receiver_reserved", "struct S { n: i64 }\nimpl S {\n    fn g(mut self) -> i64 { self.n += 1; self.n }\n    fn h(mut self, x: i64) -> i64 { self.n += x; self.n }\n    fn read(self, x: i64) -> i64 { self.n + x }\n}\nfn f(mut xs: List[S], i: usize) -> i64 { xs[i].h(xs[i].g()) }\nfn main() {}\n", "false", "rejected", true),
        ("b33_r_indexed_receiver_list_grows", "struct S { n: i64 }\nimpl S {\n    fn g(mut self) -> i64 { self.n += 1; self.n }\n    fn h(mut self, x: i64) -> i64 { self.n += x; self.n }\n    fn read(self, x: i64) -> i64 { self.n + x }\n}\nfn f(mut xs: List[S]) -> i64 { xs[0].h({ for k in 0..100 { xs.push(S { n: k }) }; 1 }) }\nfn main() {}\n", "refused", "refused", true),
        ("b33_f_shared_receiver_mut_inner_call", "struct S { n: i64 }\nimpl S {\n    fn g(mut self) -> i64 { self.n += 1; self.n }\n    fn h(mut self, x: i64) -> i64 { self.n += x; self.n }\n    fn read(self, x: i64) -> i64 { self.n + x }\n}\nfn f(mut s: S) -> i64 { s.read(s.g()) }\nfn main() {}\n", "false", "rejected", false),
    ] {
        assert_eq!(check_accepts(name, source), checked, "{name}: check");
        assert!(checked || want != "true", "{name}: the graph accepts what the checker rejects");
        assert_eq!(verdict(name, source), want, "{name}");
        assert_eq!(census_fate(name, source, "f"), fate, "{name}: census");
    }
}

/// A `const` copy binding of a part of a parameter lent shared (oc_lent):
/// nothing writes that part while the function runs, so a call borrowing
/// the binding borrows the part itself, and a `str` view the call returns
/// of it (one origin) is a view of the parameter, returned at the tail,
/// by `return` or through a name. A binding of a `mut` parameter's part
/// or of a local is still lent as a temporary copy and refused.
#[test]
fn batch_thirtyfour_rules() {
    for (name, source, want, fate, checked) in [
        ("b34_t_copy_binding_view_tail", "copy enum I { A, B }\nimpl I { fn name(self) -> str { match self { .A => \"a\", .B => \"b\" } } }\ncopy enum T { Int(I), Bool }\nimpl T {\n    fn name(self) -> str {\n        match self {\n            .Int(t) => t.name(),\n            .Bool => \"bool\",\n        }\n    }\n}\nfn main() { const t = T.Int(I.A); println(t.name()) }\n", "true", "valid", true),
        ("b34_t_copy_binding_view_named", "copy enum I { A, B }\nimpl I { fn name(self) -> str { match self { .A => \"a\", .B => \"b\" } } }\ncopy enum T { Int(I), Bool }\nimpl T {\n    fn name(self) -> str {\n        match self {\n            .Int(t) => { const v = t.name(); v },\n            .Bool => \"bool\",\n        }\n    }\n}\nfn main() { const t = T.Int(I.A); println(t.name()) }\n", "true", "valid", true),
        ("b34_t_copy_binding_view_return", "copy enum I { A, B }\nimpl I { fn name(self) -> str { match self { .A => \"a\", .B => \"b\" } } }\ncopy enum T { Int(I), Bool }\nimpl T {\n    fn name(self) -> str {\n        match self {\n            .Int(t) => return t.name(),\n            .Bool => \"bool\",\n        }\n    }\n}\nfn main() { const t = T.Int(I.A); println(t.name()) }\n", "true", "valid", true),
        ("b34_r_copy_binding_of_mut_param", "copy enum I { A, B }\nimpl I { fn name(self) -> str { match self { .A => \"a\", .B => \"b\" } } }\ncopy enum T { Int(I), Bool }\nimpl T {\n    fn name(mut self) -> str {\n        match self {\n            .Int(t) => t.name(),\n            .Bool => \"bool\",\n        }\n    }\n}\nfn main() { var t = T.Int(I.A); println(t.name()) }\n", "true", "valid", true),
        ("b34_r_copy_binding_of_local", "copy enum I { A, B }\nimpl I { fn name(self) -> str { match self { .A => \"a\", .B => \"b\" } } }\ncopy enum T { Int(I), Bool }\nimpl T {\n    fn name(self) -> str {\n        const x = T.Int(I.A)\n        match x {\n            .Int(t) => t.name(),\n            .Bool => \"bool\",\n        }\n    }\n}\nfn main() { const t = T.Int(I.B); println(t.name()) }\n", "true", "valid", true),
    ] {
        assert_eq!(check_accepts(name, source), checked, "{name}: check");
        assert!(checked || want != "true", "{name}: the graph accepts what the checker rejects");
        assert_eq!(verdict(name, source), want, "{name}");
        assert_eq!(census_fate(name, source, "T.name"), fate, "{name}: census");
    }
}

/// `mut ref u = p` of a part of a parameter passed `mut` (oc_mutref),
/// an indexed element included: an exclusive loan of the part through
/// the parameter's grant, opened at the binding and ended after the last
/// statement that mentions `u`. Stores, `mut` loans and reads of `u`'s
/// parts go through the loan; a disjoint field of the parameter stays
/// usable, the list itself or the whole parameter does not until `u`'s
/// last use. A `mut ref` of a local's part is still refused.
#[test]
fn batch_thirtyfive_rules() {
    for (name, source, want, fate, checked) in [
        ("b35_t_mut_ref_element_op", "struct Blk { ops: List[u32], sites: List[u32], term: u32 }\nstruct S { blocks: List[Blk], current: u32, other: List[u32], open: List[u32] }\nimpl S {\n    fn f(mut self, op: u32, site: u32) { mut ref blk = self.blocks[self.current as usize]; blk.ops.push(op); blk.sites.push(site) }\n}\nfn main() { var s = S { blocks: List.new(), current: 0, other: List.new(), open: List.new() }; var b = Blk { ops: List.new(), sites: List.new(), term: 0 }; b.sites.push(7); s.blocks.push(take b); s.open.push(0); s.f(1, 2); println(\"{s.blocks[0].ops.len()}\") }\n", "true", "valid", true),
        ("b35_t_mut_ref_element_finish", "struct Blk { ops: List[u32], sites: List[u32], term: u32 }\nstruct S { blocks: List[Blk], current: u32, other: List[u32], open: List[u32] }\nimpl S {\n    fn f(mut self, term: u32, site: u32) { const k = self.current as usize; mut ref blk = self.blocks[k]; blk.term = term; blk.sites.push(site); self.open[k] = 0 }\n}\nfn main() { var s = S { blocks: List.new(), current: 0, other: List.new(), open: List.new() }; var b = Blk { ops: List.new(), sites: List.new(), term: 0 }; b.sites.push(7); s.blocks.push(take b); s.open.push(0); s.f(1, 2); println(\"{s.blocks[0].ops.len()}\") }\n", "true", "valid", true),
        ("b35_t_mut_ref_element_then_mut_call", "struct Blk { ops: List[u32], sites: List[u32], term: u32 }\nstruct S { blocks: List[Blk], current: u32, other: List[u32], open: List[u32] }\nimpl S {\n    fn g(mut self, x: u32) { self.other.push(x) }\n    fn f(mut self, from: u32, x: u32) { mut ref blk = self.blocks[from as usize]; blk.ops.push(x); const at = blk.sites.len() - 1; blk.sites.insert(at, x); self.g(x) }\n}\nfn main() { var s = S { blocks: List.new(), current: 0, other: List.new(), open: List.new() }; var b = Blk { ops: List.new(), sites: List.new(), term: 0 }; b.sites.push(7); s.blocks.push(take b); s.open.push(0); s.f(1, 2); println(\"{s.blocks[0].ops.len()}\") }\n", "true", "valid", true),
        ("b35_t_mut_ref_other_field_pushed_while_live", "struct Blk { ops: List[u32], sites: List[u32], term: u32 }\nstruct S { blocks: List[Blk], current: u32, other: List[u32], open: List[u32] }\nimpl S {\n    fn f(mut self, op: u32, site: u32) { mut ref blk = self.blocks[0]; self.other.push(site); blk.ops.push(op) }\n}\nfn main() { var s = S { blocks: List.new(), current: 0, other: List.new(), open: List.new() }; var b = Blk { ops: List.new(), sites: List.new(), term: 0 }; b.sites.push(7); s.blocks.push(take b); s.open.push(0); s.f(1, 2); println(\"{s.blocks[0].ops.len()}\") }\n", "true", "valid", true),
        ("b35_f_mut_ref_list_pushed_while_live", "struct Blk { ops: List[u32], sites: List[u32], term: u32 }\nstruct S { blocks: List[Blk], current: u32, other: List[u32], open: List[u32] }\nimpl S {\n    fn f(mut self, op: u32, site: u32) { mut ref blk = self.blocks[0]; self.blocks.push(Blk { ops: List.new(), sites: List.new(), term: site }); blk.ops.push(op) }\n}\nfn main() { var s = S { blocks: List.new(), current: 0, other: List.new(), open: List.new() }; var b = Blk { ops: List.new(), sites: List.new(), term: 0 }; b.sites.push(7); s.blocks.push(take b); s.open.push(0); s.f(1, 2); println(\"{s.blocks[0].ops.len()}\") }\n", "false", "rejected", false),
        ("b35_f_mut_ref_param_read_while_live", "struct Blk { ops: List[u32], sites: List[u32], term: u32 }\nstruct S { blocks: List[Blk], current: u32, other: List[u32], open: List[u32] }\nimpl S {\n    fn f(mut self, op: u32, site: u32) { mut ref blk = self.blocks[0]; const n = self.blocks.len(); blk.ops.push(op + n as! u32) }\n}\nfn main() { var s = S { blocks: List.new(), current: 0, other: List.new(), open: List.new() }; var b = Blk { ops: List.new(), sites: List.new(), term: 0 }; b.sites.push(7); s.blocks.push(take b); s.open.push(0); s.f(1, 2); println(\"{s.blocks[0].ops.len()}\") }\n", "false", "rejected", false),
        ("b35_r_mut_ref_of_local_element", "struct Blk { ops: List[u32], sites: List[u32], term: u32 }\nstruct S { blocks: List[Blk], current: u32, other: List[u32], open: List[u32] }\nimpl S {\n    fn f(mut self, op: u32, site: u32) { var l = List[Blk].new(); l.push(Blk { ops: List.new(), sites: List.new(), term: site }); mut ref blk = l[0]; blk.ops.push(op); self.other.push(l.len() as! u32) }\n}\nfn main() { var s = S { blocks: List.new(), current: 0, other: List.new(), open: List.new() }; var b = Blk { ops: List.new(), sites: List.new(), term: 0 }; b.sites.push(7); s.blocks.push(take b); s.open.push(0); s.f(1, 2); println(\"{s.blocks[0].ops.len()}\") }\n", "refused", "refused", true),
    ] {
        assert_eq!(check_accepts(name, source), checked, "{name}: check");
        assert!(checked || want != "true", "{name}: the graph accepts what the checker rejects");
        assert_eq!(verdict(name, source), want, "{name}");
        assert_eq!(census_fate(name, source, "S.f"), fate, "{name}: census");
    }
}

/// Match guards whose `is` tests bind (oc_guard): the body is also
/// reached from a failed guard, where each name the guard binds is given
/// a placeholder of its shape. Allowed for copies and for parts of a
/// fresh value with no view in it; a moving test, alternatives that bind
/// and a binding that borrows a place or a view are refused. An `is` test
/// that binds a borrow on the right of `&&` (oc_unwritten.written_before)
/// is built where nothing before it writes the borrowed place: not the
/// left operand, an earlier statement, or an enclosing loop.
#[test]
fn batch_thirtysix_rules() {
    for (name, source, want, fate, checked) in [
        ("b36_t_guard_binds_copy_call", "copy enum E { A, B }\nfn g(x: i64) -> i64? { if x > 0 { Some(x) } else { None } }\nstruct S { n: i64 }\nimpl S {\n    fn f(self, e: E, x: i64) -> i64 {\n        match e {\n            .A if g(x) is Some(n) => n + self.n,\n            _ => 0,\n        }\n    }\n}\nfn main() { const s = S { n: 1 }; println(\"{s.f(E.A, 2)}\") }\n", "true", "valid", true),
        ("b36_t_guard_binds_copy_param_part", "copy enum K { L(u32), M }\nstruct C { k: K }\nfn h(id: u32) -> bool { id > 1 }\nstruct S { n: i64 }\nimpl S {\n    fn f(self, c: C, s: i64) -> i64 {\n        match s {\n            t if c.k is .L(id) && h(id) => t + id as i64,\n            _ => self.n,\n        }\n    }\n}\nfn main() { const s = S { n: 1 }; println(\"{s.f(C { k: K.L(2) }, 3)}\") }\n", "true", "valid", true),
        ("b36_t_guard_binds_owned_call", "copy enum E { A, B }\nfn mk() -> String? { Some(\"x\".to_string()) }\nstruct S { n: i64 }\nimpl S {\n    fn f(self, e: E) -> String {\n        match e {\n            .A if mk() is Some(s) => s,\n            _ => String.new(),\n        }\n    }\n}\nfn main() { const s = S { n: 1 }; println(s.f(E.A)) }\n", "true", "valid", true),
        ("b36_r_guard_binds_local_view", "copy enum E { A, B }\nstruct S { n: i64 }\nimpl S {\n    fn f(self, e: E) -> usize {\n        var v: str? = Some(\"ab\")\n        match e {\n            .A if v is Some(s) => {\n                v = None\n                s.len()\n            },\n            _ => 0,\n        }\n    }\n}\nfn main() { const s = S { n: 1 }; println(\"{s.f(E.A)}\") }\n", "refused", "refused", true),
        ("b36_r_guard_binds_ref_result", "copy enum E { A, B }\nstruct S { m: Map[i64, String] }\nimpl S {\n    fn f(self, e: E, k: i64) -> i64 {\n        match e {\n            .A if self.m.get(k) is Some(r) => r.len() as! i64,\n            _ => 0,\n        }\n    }\n}\nfn main() { const s = S { m: Map.new() }; println(\"{s.f(E.A, 1)}\") }\n", "refused", "refused", true),
        ("b36_r_guard_binds_right_of_and", "copy enum E { A, B }\nfn g(x: i64) -> i64? { if x > 0 { Some(x) } else { None } }\nfn mk() -> String? { Some(\"x\".to_string()) }\nfn eat(take s: String) -> usize { s.len() }\nstruct S { n: i64 }\nimpl S {\n    fn f(self, e: E, c: bool) -> i64 {\n        match e {\n            .A if c && g(3) is Some(x) => x,\n            _ => 0,\n        }\n    }\n}\nfn main() { const s = S { n: 1 }; println(\"{s.f(E.A, true)}\") }\n", "refused", "refused", false),
        ("b36_r_guard_binds_second_test", "copy enum E { A, B }\nfn g(x: i64) -> i64? { if x > 0 { Some(x) } else { None } }\nfn mk() -> String? { Some(\"x\".to_string()) }\nfn eat(take s: String) -> usize { s.len() }\nstruct S { n: i64 }\nimpl S {\n    fn f(self, e: E, c: bool) -> i64 {\n        match e {\n            .A if g(3) is Some(x) && g(4) is Some(y) => x + y,\n            _ => 0,\n        }\n    }\n}\nfn main() { const s = S { n: 1 }; println(\"{s.f(E.A, true)}\") }\n", "refused", "refused", false),
        ("b36_r_guard_owned_right_of_and", "copy enum E { A, B }\nfn g(x: i64) -> i64? { if x > 0 { Some(x) } else { None } }\nfn mk() -> String? { Some(\"x\".to_string()) }\nfn eat(take s: String) -> usize { s.len() }\nstruct S { n: i64 }\nimpl S {\n    fn f(self, e: E, c: bool) -> usize {\n        match e {\n            .A if c && mk() is Some(s) => eat(take s),\n            _ => 0,\n        }\n    }\n}\nfn main() { const s = S { n: 1 }; println(\"{s.f(E.A, true)}\") }\n", "refused", "refused", false),
        ("b36_t_guard_binds_left_of_and", "copy enum E { A, B }\nfn g(x: i64) -> i64? { if x > 0 { Some(x) } else { None } }\nfn mk() -> String? { Some(\"x\".to_string()) }\nfn eat(take s: String) -> usize { s.len() }\nstruct S { n: i64 }\nimpl S {\n    fn f(self, e: E, c: bool) -> usize {\n        match e {\n            .A if mk() is Some(s) && c => eat(take s),\n            _ => 0,\n        }\n    }\n}\nfn main() { const s = S { n: 1 }; println(\"{s.f(E.A, true)}\") }\n", "true", "valid", true),
        ("b36_r_guard_binds_alternatives", "copy enum E { A, B }\ncopy enum P { X(i64), Y(i64) }\nfn g(x: i64) -> P { if x > 0 { P.X(x) } else { P.Y(x) } }\nstruct S { n: i64 }\nimpl S {\n    fn f(self, e: E, x: i64) -> i64 {\n        match e {\n            .A if g(x) is .X(n) | .Y(n) => n,\n            _ => self.n,\n        }\n    }\n}\nfn main() { const s = S { n: 1 }; println(\"{s.f(E.A, 2)}\") }\n", "refused", "refused", true),
        ("b36_t_right_borrow_written_after", "enum T { Name(String), Num(i64) }\nstruct S { v: List[T], n: i64 }\nimpl S {\n    fn f(mut self) -> usize {\n        var r = 0\n        if !self.v.is_empty() && self.v[0] is .Name(s) {\n            r = s.len()\n        }\n        self.v.clear()\n        r\n    }\n}\nfn main() { var s = S { v: List.new(), n: 0 }; println(\"{s.f()}\") }\n", "true", "valid", true),
        ("b36_t_right_borrow_disjoint_write_before", "enum T { Name(String), Num(i64) }\nstruct S { v: List[T], n: i64 }\nimpl S {\n    fn f(mut self) -> usize {\n        self.n += 1\n        var r = 0\n        if !self.v.is_empty() && self.v[0] is .Name(s) {\n            r = s.len()\n        }\n        r\n    }\n}\nfn main() { var s = S { v: List.new(), n: 0 }; println(\"{s.f()}\") }\n", "true", "valid", true),
        ("b36_r_right_borrow_written_before", "enum T { Name(String), Num(i64) }\nstruct S { v: List[T], n: i64 }\nimpl S {\n    fn f(mut self) -> usize {\n        self.v.push(T.Num(1))\n        var r = 0\n        if !self.v.is_empty() && self.v[0] is .Name(s) {\n            r = s.len()\n        }\n        r\n    }\n}\nfn main() { var s = S { v: List.new(), n: 0 }; println(\"{s.f()}\") }\n", "refused", "refused", false),
        ("b36_r_right_borrow_written_left", "enum T { Name(String), Num(i64) }\nstruct S { v: List[T], n: i64 }\nimpl S {\n    fn clear_v(mut self) -> bool { self.v.clear(); true }\n    fn f(mut self) -> usize {\n        var r = 0\n        if self.clear_v() && self.v[0] is .Name(s) {\n            r = s.len()\n        }\n        r\n    }\n}\nfn main() { var s = S { v: List.new(), n: 0 }; println(\"{s.f()}\") }\n", "refused", "refused", false),
        ("b36_r_right_borrow_written_in_loop", "enum T { Name(String), Num(i64) }\nstruct S { v: List[T], n: i64 }\nimpl S {\n    fn f(mut self) -> usize {\n        var r = 0\n        for _ in 0..2 {\n            if !self.v.is_empty() && self.v[0] is .Name(s) {\n                r = s.len()\n            }\n            self.v.push(T.Num(1))\n        }\n        r\n    }\n}\nfn main() { var s = S { v: List.new(), n: 0 }; println(\"{s.f()}\") }\n", "refused", "refused", false),
    ] {
        assert_eq!(check_accepts(name, source), checked, "{name}: check");
        assert!(checked || want != "true", "{name}: the graph accepts what the checker rejects");
        assert_eq!(verdict(name, source), want, "{name}");
        assert_eq!(census_fate(name, source, "S.f"), fate, "{name}: census");
    }
}

/// Scoped call results in conditions and `ref` payloads of non-leaf origins
/// (oc_bind.scoped_branch, alias_grant):
/// - an `is` test of a scoped call inside `&&`/`||` or `const ... else`
///   whose bindings are owned copies reads them through the grant into
///   temporaries, releases the binding immediately, and declares the locals
///   outside the child; the origin is free afterwards.
/// - a `ref` payload bound from a scoped call result whose origin is a
///   record (not a leaf) aliases the grant and reads/lends through
///   `grant_shape`.
#[test]
fn batch_thirtyseven_rules() {
    for (name, source, want, fate, checked) in [
        ("b37_t_scoped_and_copy", "copy enum Entry { Fn(u32), Other }\nstruct S { lang: Map[String, Entry] }\nimpl S {\n    fn f(self, k: String) -> bool {\n        if self.lang.get(k) is Some(.Fn(n)) && n == 1 { return true }\n        false\n    }\n}\nfn main() { const s = S { lang: Map.new() }; const k = \"a\".to_string(); println(\"{s.f(k)}\") }\n", "true", "valid", true),
        ("b37_t_scoped_or_copy", "copy enum Entry { Fn(u32), Other }\nstruct S { lang: Map[String, Entry] }\nimpl S {\n    fn f(self, x: u32) -> bool {\n        (self.lang.get(\"a\") is Some(.Fn(a)) && a == x) || (self.lang.get(\"b\") is Some(.Fn(b)) && b == x)\n    }\n}\nfn main() { const s = S { lang: Map.new() }; println(\"{s.f(1)}\") }\n", "true", "valid", true),
        ("b37_t_scoped_and_write_after", "copy enum Entry { Fn(u32), Other }\nstruct S { lang: Map[String, Entry] }\nimpl S {\n    fn f(mut self, k: String) -> u32 {\n        if self.lang.get(k) is Some(.Fn(n)) && n > 0 {\n            self.lang.clear()\n            return n\n        }\n        0\n    }\n}\nfn main() { var s = S { lang: Map.new() }; const k = \"a\".to_string(); println(\"{s.f(k)}\") }\n", "true", "valid", true),
        ("b37_r_scoped_and_write_left", "copy enum Entry { Fn(u32), Other }\nstruct S { m: Map[i64, Entry] }\nimpl S {\n    fn clear_m(mut self) -> bool { self.m.clear(); true }\n    fn f(mut self) -> bool { self.clear_m() && self.m.get(1) is Some(.Fn(n)) && n == 1 }\n}\nfn main() { var s = S { m: Map.new() }; println(\"{s.f()}\") }\n", "refused", "refused", true),
        ("b37_r_scoped_and_or_binding", "copy enum Entry { A(u32), B(u32) }\nstruct S { m: Map[i64, Entry] }\nimpl S {\n    fn f(self) -> bool { self.m.get(1) is (Some(.A(n)) | Some(.B(n))) && n == 1 }\n}\nfn main() { const s = S { m: Map.new() }; println(\"{s.f()}\") }\n", "refused", "refused", true),
        ("b37_r_scoped_and_ref_copy", "struct S { m: Map[i64, u32] }\nimpl S {\n    fn f(mut self, c: bool) -> u32 {\n        if self.m.get(1) is Some(v) && c {\n            self.m.clear()\n            return v + 0\n        }\n        0\n    }\n}\nfn main() { var s = S { m: Map.new() }; println(\"{s.f(true)}\") }\n", "false", "rejected", true),
        ("b37_r_scoped_and_ref_binding", "struct Val { s: String }\nstruct S { m: Map[i64, Val] }\nimpl S {\n    fn f(self, k: i64, c: bool) -> usize {\n        if self.m.get(k) is Some(v) && c { return v.s.len() }\n        0\n    }\n}\nfn main() { const s = S { m: Map.new() }; println(\"{s.f(1, true)}\") }\n", "true", "valid", true),
        ("b37_t_scoped_record_origin_ref_copy", "struct S { m: Map[i64, u32], n: i64 }\nimpl S {\n    fn f(mut self, k: i64) -> u32 {\n        if self.m.get(k) is Some(id) {\n            return id\n        }\n        const _ = self.m.insert(k, 1)\n        1\n    }\n}\nfn main() { var s = S { m: Map.new(), n: 0 }; println(\"{s.f(1)}\") }\n", "true", "valid", true),
        ("b37_f_scoped_record_origin_write_while_live", "struct Val { s: String }\nstruct S { m: Map[i64, Val], n: i64 }\nimpl S {\n    fn f(mut self, k: i64) -> usize {\n        if self.m.get(k) is Some(v) {\n            self.m.clear()\n            return v.s.len()\n        }\n        0\n    }\n}\nfn main() { var s = S { m: Map.new(), n: 0 }; println(\"{s.f(1)}\") }\n", "false", "rejected", true),
        ("b37_t_scoped_record_origin_lend", "struct Val { s: String }\nfn take_v(v: Val) -> usize { v.s.len() }\nstruct S { m: Map[i64, Val], n: i64 }\nimpl S {\n    fn f(self, k: i64) -> usize {\n        if self.m.get(k) is Some(v) {\n            return take_v(v)\n        }\n        0\n    }\n}\nfn main() { const s = S { m: Map.new(), n: 0 }; println(\"{s.f(1)}\") }\n", "true", "valid", true),
    ] {
        assert_eq!(check_accepts(name, source), checked, "{name}: check");
        assert!(checked || want != "true", "{name}: the graph accepts what the checker rejects");
        assert_eq!(verdict(name, source), want, "{name}");
        assert_eq!(census_fate(name, source, "S.f"), fate, "{name}: census");
    }
}

/// Three view rules (oc_leaf.forwarded, oc_view.beside, oc_view.slice_name):
/// - forwarding a trusted library view from an indexed parameter place
///   (`self.files[i].items.get(e)`) returns a view of the enclosing parameter;
/// - a `str`-returning call may borrow a temporary whose type carries no
///   view and owns no storage (`!can_lend`), such as a copy enum/integer;
///   a temporary owning storage (`String`) is still refused;
/// - slicing `s.as_str()[lo..hi]` with computed bounds unwraps `StringAsStr`
///   to watch `s` while the bounds run.
#[test]
fn batch_thirtyeight_rules() {
    for (name, source, want, fate, checked) in [
        ("b38_t_forward_indexed_arena", "struct Item { name: String }\nstruct File { items: Arena[Item] }\nstruct S { files: List[File] }\nimpl S { fn f(self, file: usize, id: Id[Item]) -> ref Item { self.files[file].items.get(id) } }\nfn main() {}\n", "true", "valid", true),
        ("b38_t_forward_indexed_move_index", "struct Item { name: String }\nstruct File { items: Arena[Item] }\nstruct S { files: List[File] }\nfn consume(take x: String) -> usize { x.len() }\nimpl S { fn f(self, take k: String, id: Id[Item]) -> ref Item { self.files[consume(take k)].items.get(id) } }\nfn main() {}\n", "true", "valid", true),
        ("b38_t_str_call_plain_temp", "copy enum Kind { A, B }\nfn label(k: Kind) -> str { match k { .A => \"a\", .B => \"b\" } }\nstruct S { k: Kind }\nimpl S { fn f(self) -> usize { const s = label(self.k); s.len() } }\nfn main() { const s = S { k: Kind.A }; println(\"{s.f()}\") }\n", "true", "valid", true),
        ("b38_r_str_call_owned_temp", "fn view(s: String) -> str { s.as_str() }\nfn mk() -> String { \"hi\".to_string() }\nstruct S { n: i64 }\nimpl S { fn f(self) -> usize { const s = view(mk()); s.len() } }\nfn main() { const s = S { n: 0 }; println(\"{s.f()}\") }\n", "refused", "refused", false),
        ("b38_t_slice_as_str_computed_bounds", "struct S { name: String }\nimpl S { fn f(self, k: usize) -> usize { const sub = self.name.as_str()[k..self.name.len()]; sub.len() } }\nfn main() { const s = S { name: \"abc\".to_string() }; println(\"{s.f(1)}\") }\n", "true", "valid", true),
        ("b38_f_slice_as_str_mutated_while_live", "struct S { name: String }\nimpl S { fn f(self, k: usize) -> usize { var x = \"abc\".to_string(); const sub = x.as_str()[k..x.len()]; x.push_str(\"d\"); sub.len() } }\nfn main() { const s = S { name: \"a\".to_string() }; println(\"{s.f(1)}\") }\n", "false", "rejected", false),
    ] {
        assert_eq!(check_accepts(name, source), checked, "{name}: check");
        assert!(checked || want != "true", "{name}: the graph accepts what the checker rejects");
        assert_eq!(verdict(name, source), want, "{name}");
        assert_eq!(census_fate(name, source, "S.f"), fate, "{name}: census");
    }
}

/// Four rules (oc_match.bind_addr/addr_place, oc_build.float_op,
/// oc_view.all_beside):
/// - `const u: ref T = &p` (as `Box.get()` lowers to `addrof (p.*)`)
///   aliases `p` with `stills[u]`, rejecting writes to `p` while `u` is
///   live; `(*(&p)).f` (`Box.get().field`) reads `p.f` directly;
/// - `FloatCall` evaluates its copy arguments and returns an owned float;
/// - returning a `str` from a call whose lent arguments all carry no
///   storage (`beside`, e.g. `c_uint_type` calling `c_int_type`) stands
///   for static text via `first_selector`.
#[test]
fn batch_thirtynine_rules() {
    for (name, source, want, fate, checked) in [
        ("b39_t_box_get_is", "enum E { A(i64), B }\nstruct S { r: Box[E] }\nimpl S { fn f(self) -> bool { self.r.get() is .A(_) } }\nfn main() { const s = S { r: Box.new(E.A(1)) }; println(\"{s.f()}\") }\n", "true", "valid", true),
        ("b39_t_box_get_field", "struct Inner { n: i64 }\nstruct S { r: Box[Inner] }\nimpl S { fn f(self) -> i64 { self.r.get().n } }\nfn main() { const s = S { r: Box.new(Inner { n: 7 }) }; println(\"{s.f()}\") }\n", "true", "valid", true),
        ("b39_f_box_get_mutated_while_live", "struct Inner { n: i64 }\nstruct S { r: Box[Inner] }\nimpl S {\n    fn f(mut self) -> i64 {\n        ref x = self.r.get()\n        self.r = Box.new(Inner { n: 2 })\n        x.n\n    }\n}\nfn main() { var s = S { r: Box.new(Inner { n: 1 }) }; println(\"{s.f()}\") }\n", "false", "rejected", false),
        ("b39_t_float_call", "struct S { x: f64 }\nimpl S { fn f(self) -> bool { self.x.is_nan() || !self.x.is_finite() } }\nfn main() { const s = S { x: 1.0 }; println(\"{s.f()}\") }\n", "true", "valid", true),
        ("b39_r_give_call_local_str", "fn id(s: str) -> str { s }\nstruct S { n: i64 }\nimpl S { fn f(self) -> str { const local = \"hi\".to_string(); id(local.as_str()) } }\nfn main() { const s = S { n: 0 }; println(\"{s.f()}\") }\n", "refused", "refused", false),
        ("b39_f_box_local_mutated_while_live", "struct Inner { n: i64 }\nstruct S { n: i64 }\nimpl S {\n    fn f(self) -> i64 {\n        var b = Box.new(Inner { n: 1 })\n        ref x = b.get()\n        b = Box.new(Inner { n: 2 })\n        x.n\n    }\n}\nfn main() { const s = S { n: 0 }; println(\"{s.f()}\") }\n", "false", "rejected", false),
        ("b39_t_give_call_static_str", "copy enum K { A, B }\nfn base_name(k: K) -> str { match k { .A => \"a\", .B => \"b\" } }\nstruct S { k: K }\nimpl S { fn f(self) -> str { match self.k { .A => \"x\", _ => base_name(self.k) } } }\nfn main() { const s = S { k: K.B }; println(\"{s.f()}\") }\n", "true", "valid", true),
    ] {
        assert_eq!(check_accepts(name, source), checked, "{name}: check");
        assert!(checked || want != "true", "{name}: the graph accepts what the checker rejects");
        assert_eq!(verdict(name, source), want, "{name}");
        assert_eq!(census_fate(name, source, "S.f"), fate, "{name}: census");
    }
}

/// Consuming library iteration (`for x in take xs`, check_protofact,
/// oc_proto, oc_each.owned_elements) and `std.process.exit` (oc_build):
/// - a consuming protocol loop moves its owned source place into a hidden
///   holder before the loop (catching use-after-move of the source and
///   live borrows against it) and yields a fresh owned item each turn;
/// - `std.process.exit(code)` evaluates `code` and terminates (`Op.Stop`).
#[test]
fn batch_forty_rules() {
    for (name, source, want, fate, checked) in [
        ("b40_t_take_list_loop", "struct S { n: i64 }\nimpl S {\n    fn f(self, take xs: List[String]) -> usize {\n        var out = List[String].new()\n        for x in take xs { out.push(take x) }\n        out.len()\n    }\n}\nfn main() { const s = S { n: 0 }; println(\"{s.f(List.new())}\") }\n", "true", "valid", true),
        ("b40_t_take_list_reassigned_after", "struct S { n: i64 }\nimpl S {\n    fn f(self) -> usize {\n        var xs = List[String].new()\n        xs.push(\"a\".to_string())\n        var n: usize = 0\n        for x in take xs { n += x.len() }\n        xs = List.new()\n        n + xs.len()\n    }\n}\nfn main() { const s = S { n: 0 }; println(\"{s.f()}\") }\n", "true", "valid", true),
        ("b40_f_take_list_use_after_move", "struct S { n: i64 }\nimpl S {\n    fn f(self) -> usize {\n        var xs = List[String].new()\n        xs.push(\"a\".to_string())\n        var n: usize = 0\n        for x in take xs { n += x.len() }\n        n + xs.len()\n    }\n}\nfn main() { const s = S { n: 0 }; println(\"{s.f()}\") }\n", "false", "rejected", false),
        ("b40_f_take_list_double_move_item", "struct S { n: i64 }\nimpl S {\n    fn f(self, take xs: List[String]) -> usize {\n        var out = List[String].new()\n        for x in take xs {\n            out.push(take x)\n            out.push(take x)\n        }\n        out.len()\n    }\n}\nfn main() { const s = S { n: 0 }; println(\"{s.f(List.new())}\") }\n", "false", "rejected", false),
        ("b40_f_take_list_while_borrowed", "struct S { n: i64 }\nimpl S {\n    fn f(self) -> usize {\n        var xs = List[String].new()\n        xs.push(\"a\".to_string())\n        const s = xs[0].as_str()\n        for x in take xs { const _ = x.len() }\n        s.len()\n    }\n}\nfn main() { const s = S { n: 0 }; println(\"{s.f()}\") }\n", "false", "rejected", false),
        ("b40_t_process_exit", "struct S { n: i64 }\nimpl S {\n    fn f(self, fail: bool) -> i64 {\n        if fail { std.process.exit(1) }\n        self.n\n    }\n}\nfn main() { const s = S { n: 3 }; println(\"{s.f(false)}\") }\n", "true", "valid", true),
    ] {
        assert_eq!(check_accepts(name, source), checked, "{name}: check");
        assert!(checked || want != "true", "{name}: the graph accepts what the checker rejects");
        assert_eq!(verdict(name, source), want, "{name}");
        assert_eq!(census_fate(name, source, "S.f"), fate, "{name}: census");
    }
}

/// Scoped `ref` bindings in `if ... &&` and `const ... else`, and early
/// release before a call whose arguments finished reading a dead view
/// (oc_flow.if_scoped_and, oc_match.scoped_let_else, oc_release):
/// - `if cond && self.m.get(k) is Some(c)` opens the scoped binding inside
///   the branch; `if_scoped_ref` tracks a single `const` `ref` binding in
///   `cx.views` so `release_before_call` can end its loan right before a
///   `mut self` call whose arguments finished copying out of `c` (and did
///   not lend `h` into the call);
/// - `const Some(head) = self.m.get(k) else { return ... }` tracks `head`
///   in `cx.views` so its loan ends after its last statement, before a
///   following loop with early returns.
#[test]
fn batch_fortyone_rules() {
    for (name, source, want, fate, checked) in [
        ("b41_t_if_and_scoped_ref_mut_self", "copy struct CC { n: i64 }\nstruct S { m: Map[i64, CC], x: i64 }\nimpl S {\n    fn bump(mut self, c: CC) -> i64 { self.x += c.n; self.x }\n    fn f(mut self, k: i64) -> i64 {\n        if !self.m.is_empty() && self.m.get(k) is Some(c) {\n            return self.bump(c)\n        }\n        0\n    }\n}\nfn main() { var s = S { m: Map.new(), x: 0 }; const _ = s.m.insert(1, CC { n: 5 }); println(\"{s.f(1)}\") }\n", "true", "valid", true),
        ("b41_f_if_and_scoped_ref_clear_before_use", "copy struct CC { n: i64 }\nstruct S { m: Map[i64, CC], x: i64 }\nimpl S {\n    fn bump(mut self, c: CC) -> i64 { self.x += c.n; self.x }\n    fn f(mut self, k: i64) -> i64 {\n        if !self.m.is_empty() && self.m.get(k) is Some(c) {\n            self.m.clear()\n            return self.bump(c)\n        }\n        0\n    }\n}\nfn main() { var s = S { m: Map.new(), x: 0 }; const _ = s.m.insert(1, CC { n: 5 }); println(\"{s.f(1)}\") }\n", "false", "rejected", true),
        ("b41_t_if_scoped_ref_and_guard", "copy struct O { closer: u8 }\nstruct S { stack: List[O] }\nimpl S {\n    fn f(self) -> bool {\n        if self.stack.last() is Some(o) && o.closer != b'x' { return false }\n        true\n    }\n}\nfn main() { const s = S { stack: List.new() }; println(\"{s.f()}\") }\n", "true", "valid", true),
        ("b41_t_let_else_scoped_ref_before_loop", "struct S { heads: Map[usize, usize] }\nimpl S {\n    fn f(self, k: usize) -> usize {\n        const Some(head) = self.heads.get(k) else { return 0 }\n        var i: usize = head\n        loop {\n            if i == 0 { return 1 }\n            i -= 1\n        }\n    }\n}\nfn main() { const s = S { heads: Map.new() }; println(\"{s.f(0)}\") }\n", "true", "valid", true),
        ("b41_f_let_else_scoped_ref_clear_before_use", "struct S { heads: Map[usize, usize] }\nimpl S {\n    fn f(mut self, k: usize) -> usize {\n        const Some(head) = self.heads.get(k) else { return 0 }\n        self.heads.clear()\n        var i: usize = head\n        i\n    }\n}\nfn main() { var s = S { heads: Map.new() }; println(\"{s.f(0)}\") }\n", "false", "rejected", true),
    ] {
        assert_eq!(check_accepts(name, source), checked, "{name}: check");
        assert!(checked || want != "true", "{name}: the graph accepts what the checker rejects");
        assert_eq!(verdict(name, source), want, "{name}");
        assert_eq!(census_fate(name, source, "S.f"), fate, "{name}: census");
    }
}

/// Four rules (oc_each.text_source, oc_view.slice_name, oc_leaf.copied_test,
/// oc_match.select_view):
/// - `for c in xs[i].chars()` over an indexed or shared-param `String`
///   watches the owning list (rejecting mutation during iteration) or
///   reads through the shared param's grant;
/// - `const sub = xs[i][lo..hi]` with computed base indices evaluates
///   those indices before holding the base for the bounds;
/// - `view_call() is .Pat` tests a non-copy returned view by borrowing
///   it through its loan without moving out of it;
/// - `if view_call() is .Pat(copy_a, copy_b)` copies copy payloads out
///   under the view's loan (`select_view`).
#[test]
fn batch_fortytwo_rules() {
    for (name, source, want, fate, checked) in [
        ("b42_t_chars_indexed_shared", "struct S { names: List[String] }\nimpl S {\n    fn f(self, i: usize) -> usize {\n        var n: usize = 0\n        for c in self.names[i].chars() { if c == 'a' { n += 1 } }\n        n\n    }\n}\nfn main() { const s = S { names: List.new() }; println(\"{s.f(0)}\") }\n", "true", "valid", true),
        ("b42_f_chars_indexed_mutated", "struct S { n: i64 }\nimpl S {\n    fn f(self, i: usize) -> usize {\n        var xs = List[String].new()\n        xs.push(\"abc\".to_string())\n        var n: usize = 0\n        for c in xs[i].chars() {\n            xs.clear()\n            if c == 'a' { n += 1 }\n        }\n        n\n    }\n}\nfn main() { const s = S { n: 0 }; println(\"{s.f(0)}\") }\n", "false", "rejected", false),
        ("b42_t_slice_computed_base_index", "struct S { names: List[String] }\nimpl S {\n    fn f(self, i: usize, k: usize) -> usize {\n        const sub = self.names[i].as_str()[k..self.names[i].len()]\n        sub.len()\n    }\n}\nfn main() { const s = S { names: List.new() }; println(\"{s.f(0, 0)}\") }\n", "true", "valid", true),
        ("b42_t_noncopy_view_is_test", "enum T { A(String), B(i64) }\nstruct S { items: Arena[T] }\nimpl S {\n    fn f(self, id: Id[T]) -> bool {\n        self.items.get(id) is .A(_)\n    }\n}\nfn main() { const s = S { items: Arena.new() }; println(\"{s.items.len()}\") }\n", "true", "valid", true),
        ("b42_r_noncopy_view_field_is_test", "enum E { A(String), B }\nstruct Q { e: E }\nstruct S { q: Q }\nimpl S {\n    fn getq(self) -> ref Q { self.q }\n    fn f(self) -> bool { self.getq().e is .B }\n}\nfn main() { const s = S { q: Q { e: E.B } }; println(\"{s.f()}\") }\n", "refused", "refused", false),
    ] {
        assert_eq!(check_accepts(name, source), checked, "{name}: check");
        assert!(checked || want != "true", "{name}: the graph accepts what the checker rejects");
        assert_eq!(verdict(name, source), want, "{name}");
        assert_eq!(census_fate(name, source, "S.f"), fate, "{name}: census");
    }
}

/// Two rules (oc_view.single_origin in `lend`, oc_flow.range_loop):
/// - lending a `str` name whose origins are at most one real origin plus
///   static text (e.g. `match x { Some(f) => f.as_str(), None => "" }`)
///   lends that one real origin (conservative on the static branch, exact
///   on the real one); two distinct real origins stay refused;
/// - `for k in lo..hi` under an active `cx.views` loan hoists `k`'s
///   `Op.Declare` to the enclosing scope start, matching `oc_build.stmt`.
#[test]
fn batch_fortythree_rules() {
    for (name, source, want, fate, checked) in [
        ("b43_t_lend_param_or_static", "struct S { n: i64 }\nimpl S {\n    fn f(self, what: str) -> String {\n        const op = match what { \"a\" => what, _ => \"other\" }\n        op.to_string()\n    }\n}\nfn main() { const s = S { n: 0 }; println(s.f(\"a\").as_str()) }\n", "true", "valid", true),
        ("b43_t_lend_place_or_static", "struct S { a: String? }\nimpl S {\n    fn f(self) -> String {\n        const cwd = match self.a { Some(d) => d.as_str(), None => \"\" }\n        cwd.to_string()\n    }\n}\nfn main() { const s = S { a: None }; println(s.f().as_str()) }\n", "true", "valid", true),
        ("b43_f_lend_local_or_static_mutated", "struct S { n: i64 }\nimpl S {\n    fn f(self, c: bool) -> String {\n        var a = \"hi\".to_string()\n        const v = if c { a.as_str() } else { \"\" }\n        a.push_str(\"!\")\n        v.to_string()\n    }\n}\nfn main() { const s = S { n: 0 }; println(s.f(true).as_str()) }\n", "refused", "refused", false),
        ("b43_r_lend_two_places", "struct S { n: i64 }\nimpl S {\n    fn f(self, c: bool) -> String {\n        const a = \"a\".to_string()\n        const b = \"b\".to_string()\n        const v = if c { a.as_str() } else { b.as_str() }\n        v.to_string()\n    }\n}\nfn main() { const s = S { n: 0 }; println(s.f(true).as_str()) }\n", "refused", "refused", true),
        ("b43_t_range_loop_under_held_ref", "struct S { xs: List[List[usize]] }\nimpl S {\n    fn f(mut self, i: usize, at: usize) -> usize {\n        ref starts = self.xs[i]\n        var col: usize = 0\n        for k in starts[0]..at { col += k }\n        col\n    }\n}\nfn main() { var s = S { xs: List.new() }; println(\"{s.xs.len()}\") }\n", "true", "valid", true),
    ] {
        assert_eq!(check_accepts(name, source), checked, "{name}: check");
        assert!(checked || want != "true", "{name}: the graph accepts what the checker rejects");
        assert_eq!(verdict(name, source), want, "{name}");
        assert_eq!(census_fate(name, source, "S.f"), fate, "{name}: census");
    }
}

/// Two rules (oc_view.still_slot, returned slice views `[T]`):
/// - a view call borrowing a still `ref` slot (oc_still, standing in for
///   immutable shared-parameter storage whose lexical depth encloses the
///   new view) is no longer refused as borrowing a temporary;
/// - functions returning a shared slice `[T]` get `Returns.View(Shared,
///   Tree.Int(()), Default)` in `og_types.mir_result` (`cx.base == 2`,
///   `oc_leaf.viewing`, `oc_view.give_slice`, `oc_args.returned_text`),
///   returning slices of shared parameters and holding returned-slice
///   arguments until the call ends.
#[test]
fn batch_fortyfour_rules() {
    for (name, source, want, fate, checked) in [
        ("b44_t_view_call_from_still_ref", "enum K { A(String), B }\nstruct Item { k: K }\nfn tag_name(k: K) -> str { match k { .A(_) => \"a\", .B => \"b\" } }\nstruct S { items: Arena[Item] }\nimpl S {\n    fn f(self, id: Id[Item]) -> usize {\n        ref x = self.items.get(id)\n        const name = tag_name(x.k)\n        name.len()\n    }\n}\nfn main() { const s = S { items: Arena.new() }; println(\"{s.items.len()}\") }\n", "true", "valid", true),
        ("b44_t_return_slice_and_pass", "struct S { xs: List[i64] }\nfn view_slice(s: S) -> [i64] { s.xs[..] }\nfn count(xs: [i64]) -> usize { xs.len() }\nimpl S {\n    fn f(self) -> usize { count(view_slice(self)) }\n}\nfn main() { const s = S { xs: List.new() }; println(\"{s.f()}\") }\n", "true", "valid", true),
        ("b44_f_return_slice_mutated_arg", "struct S { xs: List[i64] }\nfn view_slice(s: S) -> [i64] { s.xs[..] }\nimpl S {\n    fn f(mut self) -> usize {\n        const sl = view_slice(self)\n        self.xs.clear()\n        sl.len()\n    }\n}\nfn main() { var s = S { xs: List.new() }; println(\"{s.f()}\") }\n", "false", "rejected", true),
        ("b44_r_return_slice_of_local", "struct S { n: i64 }\nimpl S {\n    fn f(self) -> [i64] {\n        const xs = List[i64].new()\n        xs[..]\n    }\n}\nfn main() { const s = S { n: 0 }; println(\"{s.n}\") }\n", "refused", "refused", false),
    ] {
        assert_eq!(check_accepts(name, source), checked, "{name}: check");
        assert!(checked || want != "true", "{name}: the graph accepts what the checker rejects");
        assert_eq!(verdict(name, source), want, "{name}");
        assert_eq!(census_fate(name, source, "S.f"), fate, "{name}: census");
    }
}

/// Two rules (oc_elem.adapted for shared leaf views, oc_build.view_part
/// with held arguments):
/// - lending an element (list/array/box leaf) to a graph function that
///   returns a shared leaf view (`str`, `[T]`, `ref scalar`) adapts the
///   parameter to the leaf while keeping `k` in `calls` and checking
///   `selectable(d)`; the whole list stays borrowed while the view lives;
/// - `view_part` no longer refuses view calls whose arguments opened
///   argument holds: every caller releases back to `before` in LIFO order.
#[test]
fn batch_fortyfive_rules() {
    for (name, source, want, fate, checked) in [
        ("b45_t_elem_lent_to_str_view", "struct Tok { s: String }\nfn text_of(t: Tok) -> str { t.s.as_str() }\nstruct S { toks: List[Tok] }\nimpl S {\n    fn f(self, i: usize) -> usize {\n        const p = text_of(self.toks[i])\n        p.len()\n    }\n}\nfn main() { const s = S { toks: List.new() }; println(\"{s.toks.len()}\") }\n", "true", "valid", true),
        ("b45_f_elem_lent_to_str_view_mutated", "struct Tok { s: String }\nfn text_of(t: Tok) -> str { t.s.as_str() }\nstruct S { toks: List[Tok] }\nimpl S {\n    fn f(mut self, i: usize) -> usize {\n        const p = text_of(self.toks[i])\n        self.toks.clear()\n        p.len()\n    }\n}\nfn main() { var s = S { toks: List.new() }; println(\"{s.toks.len()}\") }\n", "false", "rejected", true),
        ("b45_r_view_part_held_arg", "struct Item { n: i64 }\nstruct File { items: Arena[Item] }\nstruct S { files: List[File], idx: usize }\nimpl S {\n    fn pick(self, id: Id[Item]) -> Id[Item] { id }\n    fn f(self, i: usize, id: Id[Item]) -> i64 {\n        self.files[i].items.get(self.pick(id)).n\n    }\n}\nfn main() { const s = S { files: List.new(), idx: 0 }; println(\"{s.files.len()}\") }\n", "refused", "refused", true),
        ("b45_r_view_part_held_arg_mutates_origin", "struct Item { n: i64 }\nstruct File { items: Arena[Item] }\nstruct S { files: List[File], idx: usize }\nimpl S {\n    fn bump(mut self, id: Id[Item]) -> Id[Item] { self.files.clear(); id }\n    fn f(mut self, i: usize, id: Id[Item]) -> i64 {\n        self.files[i].items.get(self.bump(id)).n\n    }\n}\nfn main() { var s = S { files: List.new(), idx: 0 }; println(\"{s.files.len()}\") }\n", "refused", "refused", true),
    ] {
        assert_eq!(check_accepts(name, source), checked, "{name}: check");
        assert!(checked || want != "true", "{name}: the graph accepts what the checker rejects");
        assert_eq!(verdict(name, source), want, "{name}");
        assert_eq!(census_fate(name, source, "S.f"), fate, "{name}: census");
    }
}

/// Two rules (oc_unwritten.rooted_const/proto_source/pattern_source,
/// oc_release.if_mut_param_alias):
/// - `oc_unwritten.rooted` follows `const` `ref` initializers, shared
///   protocol-loop items, and non-moving pattern bindings back to their
///   borrowed places, allowing `c && x is .Pat(s)` when nothing before
///   the test writes those underlying places;
/// - `if self.field is Some(b)` on a `mut` parameter with a single
///   non-copy alias tracks the shared hold in `cx.views`, letting
///   `release_before_call` end it right before a `mut self` call whose
///   arguments finished reading `b`.
#[test]
fn batch_fortysix_rules() {
    for (name, source, want, fate, checked) in [
        ("b46_t_right_of_and_const_ref_init", "enum K { A(String), B }\nstruct Node { k: K }\nstruct S { nodes: Arena[Node] }\nimpl S {\n    fn f(self, id: Id[Node], ok: bool) -> usize {\n        ref n = self.nodes.get(id)\n        if ok && n.k is .A(s) { return s.len() }\n        0\n    }\n}\nfn main() { const s = S { nodes: Arena.new() }; println(\"{s.nodes.len()}\") }\n", "true", "valid", true),
        ("b46_t_right_of_and_pattern_binding", "enum Inner { X(String), Y }\nenum Outer { Wrap(Inner), Empty }\nstruct S { o: Outer }\nimpl S {\n    fn f(self, ok: bool) -> usize {\n        if self.o is .Wrap(inn) {\n            if ok && inn is .X(s) { return s.len() }\n        }\n        0\n    }\n}\nfn main() { const s = S { o: Outer.Empty }; println(\"{s.f(true)}\") }\n", "true", "valid", true),
        ("b46_r_right_of_and_pattern_written_before", "enum Inner { X(String), Y }\nenum Outer { Wrap(Inner), Empty }\nstruct S { o: Outer }\nimpl S {\n    fn f(mut self, ok: bool) -> usize {\n        self.o = Outer.Empty\n        if self.o is .Wrap(inn) {\n            if ok && inn is .X(s) { return s.len() }\n        }\n        0\n    }\n}\nfn main() { var s = S { o: Outer.Empty }; println(\"{s.f(true)}\") }\n", "refused", "refused", false),
        ("b46_t_mut_param_alias_released_before_mut_call", "enum Purity { A, B }\nfn label(p: Purity) -> str { match p { .A => \"a\", .B => \"b\" } }\nstruct S { p: Purity?, msg: String }\nimpl S {\n    fn note(mut self, take m: String) { self.msg = m }\n    fn f(mut self) {\n        if self.p is Some(p) {\n            self.note(\"bad {label(p)}\")\n        }\n    }\n}\nfn main() { var s = S { p: Some(Purity.A), msg: String.new() }; s.f(); println(s.msg.as_str()) }\n", "true", "valid", true),
        ("b46_f_mut_param_alias_used_after_mut_call", "enum Purity { A, B }\nfn label(p: Purity) -> str { match p { .A => \"a\", .B => \"b\" } }\nstruct S { p: Purity?, msg: String }\nimpl S {\n    fn note(mut self, take m: String) { self.msg = m }\n    fn f(mut self) -> usize {\n        if self.p is Some(p) {\n            self.note(\"bad {label(p)}\")\n            return label(p).len()\n        }\n        0\n    }\n}\nfn main() { var s = S { p: Some(Purity.A), msg: String.new() }; println(\"{s.f()}\") }\n", "false", "rejected", false),
    ] {
        assert_eq!(check_accepts(name, source), checked, "{name}: check");
        assert!(checked || want != "true", "{name}: the graph accepts what the checker rejects");
        assert_eq!(verdict(name, source), want, "{name}");
        assert_eq!(census_fate(name, source, "S.f"), fate, "{name}: census");
    }
}

/// A `const` pattern binding or `const ... else` reads a non-`take`
/// scrutinee without moving it when every name it binds is an owned copy
/// (oc_cond.commit_else, oc_match.destructure: `real_move`). The front end
/// marks these tests as moving, but neither checker counts a copy-only
/// pattern as a move. A `take` scrutinee, or a pattern that binds a
/// non-copy part, still moves.
#[test]
fn batch_fortyseven_rules() {
    for (name, source, want, fate, checked) in [
        ("b47_t_let_else_copy_from_loop_elem", "enum A { B(i64), C(String) }\nfn eat(take a: A) {}\nstruct S { xs: List[A] }\nimpl S {\n    fn f(self) -> i64 {\n        var sum: i64 = 0\n        for a in self.xs {\n            const .B(n) = a else { return 0 }\n            sum += n\n        }\n        sum\n    }\n}\nfn main() { const s = S { xs: List.new() }; println(\"{s.f()}\") }\n", "true", "valid", true),
        ("b47_t_destructure_copy_from_noncopy_tuple_elem", "struct S { ms: List[(String, u32)] }\nimpl S {\n    fn f(self) -> u32 {\n        var sum: u32 = 0\n        for (_, m) in self.ms { sum += m }\n        sum\n    }\n}\nfn main() { const s = S { ms: List.new() }; println(\"{s.f()}\") }\n", "true", "valid", true),
        ("b47_t_let_else_copy_then_take", "enum A { B(i64), C(String) }\nfn eat(take a: A) {}\nstruct S { n: i64 }\nimpl S {\n    fn f(self) -> i64 {\n        var a = A.B(1)\n        const .B(n) = a else { return 0 }\n        eat(take a)\n        n\n    }\n}\nfn main() { const s = S { n: 0 }; println(\"{s.f()}\") }\n", "true", "valid", true),
        ("b47_f_let_else_explicit_take_moves", "enum A { B(i64), C(String) }\nfn eat(take a: A) {}\nstruct S { n: i64 }\nimpl S {\n    fn f(self) -> i64 {\n        var a = A.B(1)\n        const .B(n) = take a else { return 0 }\n        eat(take a)\n        n\n    }\n}\nfn main() { const s = S { n: 0 }; println(\"{s.f()}\") }\n", "false", "rejected", false),
        ("b47_f_let_else_noncopy_binding_moves", "enum A { B(i64), C(String) }\nfn eat(take a: A) {}\nstruct S { n: i64 }\nimpl S {\n    fn f(self) -> usize {\n        var a = A.C(\"x\".to_string())\n        const .C(t) = a else { return 0 }\n        eat(take a)\n        t.len()\n    }\n}\nfn main() { const s = S { n: 0 }; println(\"{s.f()}\") }\n", "false", "rejected", false),
        ("b47_f_let_else_copy_after_move", "enum A { B(i64), C(String) }\nfn eat(take a: A) {}\nstruct S { n: i64 }\nimpl S {\n    fn f(self) -> i64 {\n        var a = A.B(1)\n        eat(take a)\n        const .B(n) = a else { return 0 }\n        n\n    }\n}\nfn main() { const s = S { n: 0 }; println(\"{s.f()}\") }\n", "false", "rejected", false),
    ] {
        assert_eq!(check_accepts(name, source), checked, "{name}: check");
        assert!(checked || want != "true", "{name}: the graph accepts what the checker rejects");
        assert_eq!(verdict(name, source), want, "{name}");
        assert_eq!(census_fate(name, source, "S.f"), fate, "{name}: census");
    }
}

/// A `var` `str` local set at its declaration, whose every assignment views
/// only static text, or that text and slices or copies of one shared `str`
/// parameter, keeps that parameter's grant as its one origin instead of
/// dynamic shadows (oc_var.shadows, oc_each.named_text). A shared parameter
/// cannot change during the call. Two parameters, a local `String`, or a
/// name not set at its declaration (it or one it copies) keep the old
/// refusal.
#[test]
fn batch_fortyeight_rules() {
    for (name, source, want, fate, checked) in [
        ("b48_t_var_str_param_slices_and_chars", "struct S { n: i64 }\nimpl S {\n    fn f(self, digits: str) -> usize {\n        var body = digits\n        if digits.starts_with(\"0x\") { body = digits[2..digits.len()] }\n        var count: usize = 0\n        for c in body.chars() { if c != '_' { count += 1 } }\n        count\n    }\n}\nfn main() { const s = S { n: 0 }; println(\"{s.n}\") }\n", "true", "valid", true),
        ("b48_t_var_str_static_only_lent", "fn accept(s: str) -> usize { s.len() }\nstruct S { n: i64 }\nimpl S {\n    fn f(self, k: i64) -> usize {\n        var code = \"\"\n        if k == 1 { code = \"E0505\" } else if k == 2 { code = \"E0506\" }\n        accept(code)\n    }\n}\nfn main() { const s = S { n: 0 }; println(\"{s.n}\") }\n", "true", "valid", true),
        ("b48_t_var_str_param_self_slice_loop", "struct S { n: i64 }\nimpl S {\n    fn f(self, t: str) -> usize {\n        var rest = t\n        var n: usize = 0\n        while rest.len() > 1 { rest = rest[1..rest.len()]; n += 1 }\n        n\n    }\n}\nfn main() { const s = S { n: 0 }; println(\"{s.n}\") }\n", "true", "valid", true),
        ("b48_r_var_str_two_params", "struct S { n: i64 }\nimpl S {\n    fn f(self, a: str, b: str, c: bool) -> usize {\n        var s = a\n        if c { s = b }\n        s.len()\n    }\n}\nfn main() { const s = S { n: 0 }; println(\"{s.n}\") }\n", "refused", "refused", true),
        ("b48_r_var_str_param_and_local", "struct S { n: i64 }\nimpl S {\n    fn f(self, digits: str, c: bool) -> usize {\n        var local = \"abc\".to_string()\n        var s = digits\n        if c { s = local.as_str() }\n        local.push_str(\"!\")\n        s.len()\n    }\n}\nfn main() { const s = S { n: 0 }; println(\"{s.n}\") }\n", "refused", "refused", false),
        ("b48_f_var_str_slice_bound_moved", "fn eat(take x: String) -> usize { 0 }\nstruct S { n: i64 }\nimpl S {\n    fn f(self, digits: str, c: bool) -> usize {\n        var bad = \"x\".to_string()\n        const k = eat(take bad)\n        var body = digits\n        if c { body = digits[bad.len()..1] }\n        body.len() + k\n    }\n}\nfn main() { const s = S { n: 0 }; println(\"{s.n}\") }\n", "false", "rejected", false),
        ("b48_r_var_str_uninit", "struct S { n: i64 }\nimpl S {\n    fn f(self, digits: str, c: bool) -> usize {\n        var s: str\n        if c { s = digits }\n        s.len()\n    }\n}\nfn main() { const s = S { n: 0 }; println(\"{s.n}\") }\n", "refused", "refused", false),
    ] {
        assert_eq!(check_accepts(name, source), checked, "{name}: check");
        assert!(checked || want != "true", "{name}: the graph accepts what the checker rejects");
        assert_eq!(verdict(name, source), want, "{name}");
        assert_eq!(census_fate(name, source, "S.f"), fate, "{name}: census");
    }
}
