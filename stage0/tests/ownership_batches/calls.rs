//! Built-in and call results: plain temporaries, floats, static text, exit.

use super::{pin::Pin::*, pins};

/// A `str`-returning call may borrow a temporary whose type carries no view
/// and owns no storage (oc_view.beside, batch 38), such as a copy enum or an
/// integer; a temporary owning storage (`String`) is still refused.
#[test]
fn str_call_borrowing_plain_temporary() {
    pins(&[
        ("b38_t_str_call_plain_temp", "copy enum Kind { A, B }\nfn label(k: Kind) -> str { match k { .A => \"a\", .B => \"b\" } }\nstruct S { k: Kind }\nimpl S { fn f(self) -> usize { const s = label(self.k); s.len() } }\nfn main() { const s = S { k: Kind.A }; println(\"{s.f()}\") }\n", Legal, "S.f"),
        ("b38_r_str_call_owned_temp", "fn view(s: String) -> str { s.as_str() }\nfn mk() -> String { \"hi\".to_string() }\nstruct S { n: i64 }\nimpl S { fn f(self) -> usize { const s = view(mk()); s.len() } }\nfn main() { const s = S { n: 0 }; println(\"{s.f()}\") }\n", IllegalUnbuilt, "S.f"),
    ]);
}

/// `FloatCall` (oc_build.float_op, batch 39) evaluates its copy arguments
/// and returns an owned float.
#[test]
fn float_call() {
    pins(&[
        ("b39_t_float_call", "struct S { x: f64 }\nimpl S { fn f(self) -> bool { self.x.is_nan() || !self.x.is_finite() } }\nfn main() { const s = S { x: 1.0 }; println(\"{s.f()}\") }\n", Legal, "S.f"),
    ]);
}

/// Returning a `str` from a call whose lent arguments all carry no storage
/// (oc_view.all_beside, batch 39) stands for static text; a local `str`
/// argument is refused.
#[test]
fn str_from_storage_free_arguments() {
    pins(&[
        ("b39_r_give_call_local_str", "fn id(s: str) -> str { s }\nstruct S { n: i64 }\nimpl S { fn f(self) -> str { const local = \"hi\".to_string(); id(local.as_str()) } }\nfn main() { const s = S { n: 0 }; println(\"{s.f()}\") }\n", IllegalUnbuilt, "S.f"),
        ("b39_t_give_call_static_str", "copy enum K { A, B }\nfn base_name(k: K) -> str { match k { .A => \"a\", .B => \"b\" } }\nstruct S { k: K }\nimpl S { fn f(self) -> str { match self.k { .A => \"x\", _ => base_name(self.k) } } }\nfn main() { const s = S { k: K.B }; println(\"{s.f()}\") }\n", Legal, "S.f"),
    ]);
}

/// `std.process.exit(code)` (oc_build, batch 40) evaluates `code` and ends
/// the path (`Op.Stop`).
#[test]
fn process_exit_ends_path() {
    pins(&[
        ("b40_t_process_exit", "struct S { n: i64 }\nimpl S {\n    fn f(self, fail: bool) -> i64 {\n        if fail { std.process.exit(1) }\n        self.n\n    }\n}\nfn main() { const s = S { n: 3 }; println(\"{s.f(false)}\") }\n", Legal, "S.f"),
    ]);
}

/// A condition, and each operand of `&&` or `||`, runs in a region of its
/// own whose temporaries retire where it ends (oc_flow.full_expression,
/// batch 56), as the source's temporaries end with their full-expression.
/// Built in the enclosing region, a temporary that only some paths wrote
/// told those paths apart, so a chain of k operands gave up to 2^k rows and
/// long chains went over the census budget. A move, or a mutation under a
/// live view, inside an operand is still rejected.
#[test]
fn condition_temporaries_end_with_the_operand() {
    pins(&[
        ("b56_t_long_or_chain_of_comparisons", "@derive(PartialEq)\ncopy enum Kw { A, B, C, D, E, F, G, H, I, J, K, L, M, N, O, P }\nfn start(k: Kw) -> bool {\n    k == Kw.A || k == Kw.B || k == Kw.C || k == Kw.D || k == Kw.E || k == Kw.F || k == Kw.G || k == Kw.H || k == Kw.I || k == Kw.J || k == Kw.K || k == Kw.L || k == Kw.M || k == Kw.N || k == Kw.O\n}\nfn main() { if start(Kw.C) { println(\"y\") } }\n", Legal, "start"),
        ("b56_t_two_or_chains_of_is_tests", "copy enum T { A(i64), B, C, D, E, F, G, H }\nfn many(t: T, u: T) -> i64 {\n    var n = 0\n    const x = t\n    const y = u\n    if x is .A(_) || x is .B || x is .C || x is .D || x is .E || x is .F || x is .G { n += 1 }\n    if y is .A(_) || y is .B || y is .C || y is .D || y is .E || y is .F || y is .G { n += 2 }\n    n\n}\nfn main() { println(\"{many(T.B, T.H)}\") }\n", Legal, "many"),
        ("b56_t_or_chain_of_owned_temporaries", "fn mk(n: i64) -> String { \"x{n}\" }\nfn f(n: i64) -> bool {\n    mk(n).len() > 3 || mk(n + 1).len() > 3 || mk(n + 2).len() > 3 || mk(n + 3).len() > 3\n}\nfn main() { println(\"{f(1)}\") }\n", Legal, "f"),
        ("b56_t_operand_mutates_then_reads", "struct S { xs: List[String] }\nfn f(mut s: S) -> bool {\n    s.xs.len() > 2 || { s.xs.clear(); true } || s.xs[0].len() > 1\n}\nfn main() { var s = S { xs: List.new() }; println(\"{f(mut s)}\") }\n", Legal, "f"),
        ("b56_t_while_condition_and_or", "fn f(xs: List[String], ys: List[String]) -> bool {\n    var ok = false\n    while xs.len() > 1 && ys.len() > 1 || xs.is_empty() && !ok { ok = true }\n    ok\n}\nfn main() { println(\"{f(List.new(), List.new())}\") }\n", Legal, "f"),
        ("b56_f_use_after_take_in_operand", "fn eat(take s: String) -> bool { s.len() > 1 }\nfn f(take s: String, k: bool) -> bool {\n    if k || eat(take s) { return true }\n    s.len() > 0\n}\nfn main() { const s = String.from(\"ab\"); const r = f(take s, false); println(\"{r}\") }\n", Illegal, "f"),
        ("b56_f_use_after_take_in_chain", "fn eat(take s: String) -> bool { s.len() > 1 }\nfn f(take s: String, k: bool) -> bool {\n    k || eat(take s) || s.len() > 0\n}\nfn main() { const s = String.from(\"ab\"); const r = f(take s, false); println(\"{r}\") }\n", Illegal, "f"),
        ("b56_f_view_across_mutating_operand", "struct S { xs: List[String] }\nfn f(mut s: S) -> bool {\n    ref first = s.xs[0]\n    s.xs.len() > 2 || { s.xs.clear(); true } || first.len() > 1\n}\nfn main() { var s = S { xs: List.new() }; s.xs.push(\"ab\".to_string()); println(\"{f(mut s)}\") }\n", Illegal, "f"),
    ]);
}

/// A field of an owned value that is neither a place nor a call (`(f()?).1`,
/// a block's, an `if`'s or a `match`'s value) is read as a call's value is
/// (oc_build.owned_part): the value is evaluated into a temporary retired
/// with the statement, and only a copy part is read from it; a non-copy
/// part stays refused (batch 61).
#[test]
fn part_of_owned_value_expression() {
    pins(&[
        ("b61_t_try_value_copy_field", "struct P { s: String, n: i64 }\nfn pair(k: i64) -> (String, i64)? { if k > 0 { Some((\"abcdefghijklmnop\".to_string(), k)) } else { None } }\nfn mk(k: i64) -> P { P { s: \"zzzzzzzzzzzzzzzz\".to_string(), n: k } }\nfn g(k: i64) -> i64? {\n    const n = (pair(k)?).1\n    Some(n + 1)\n}\nfn main() { const r = g(3)\n if r is Some(v) { println(\"{v}\") } }\n", Legal, "g"),
        ("b61_r_try_value_noncopy_field", "struct P { s: String, n: i64 }\nfn pair(k: i64) -> (String, i64)? { if k > 0 { Some((\"abcdefghijklmnop\".to_string(), k)) } else { None } }\nfn mk(k: i64) -> P { P { s: \"zzzzzzzzzzzzzzzz\".to_string(), n: k } }\nfn g(k: i64) -> i64? {\n    const s = (pair(k)?).0\n    Some(s.len() as! i64)\n}\nfn main() { const r = g(3)\n if r is Some(v) { println(\"{v}\") } }\n", LegalPending, "g"),
        ("b61_t_block_value_field", "struct P { s: String, n: i64 }\nfn pair(k: i64) -> (String, i64)? { if k > 0 { Some((\"abcdefghijklmnop\".to_string(), k)) } else { None } }\nfn mk(k: i64) -> P { P { s: \"zzzzzzzzzzzzzzzz\".to_string(), n: k } }\nfn g(k: i64) -> i64 {\n    const n = { const p = mk(k)\n p }.n\n    n\n}\nfn main() { println(\"{g(3)}\") }\n", Legal, "g"),
        ("b61_t_if_value_field", "struct P { s: String, n: i64 }\nfn pair(k: i64) -> (String, i64)? { if k > 0 { Some((\"abcdefghijklmnop\".to_string(), k)) } else { None } }\nfn mk(k: i64) -> P { P { s: \"zzzzzzzzzzzzzzzz\".to_string(), n: k } }\nfn g(k: i64) -> i64 {\n    const n = (if k > 1 { mk(k) } else { mk(0) }).n\n    n\n}\nfn main() { println(\"{g(3)}\") }\n", Legal, "g"),
        ("b61_t_match_value_field", "struct P { s: String, n: i64 }\nfn pair(k: i64) -> (String, i64)? { if k > 0 { Some((\"abcdefghijklmnop\".to_string(), k)) } else { None } }\nfn mk(k: i64) -> P { P { s: \"zzzzzzzzzzzzzzzz\".to_string(), n: k } }\nfn g(k: i64) -> i64 {\n    const n = (match k { 1 => mk(1), _ => mk(k) }).n * 2\n    n\n}\nfn main() { println(\"{g(3)}\") }\n", Legal, "g"),
        ("b61_t_try_value_field_in_loop", "struct P { s: String, n: i64 }\nfn pair(k: i64) -> (String, i64)? { if k > 0 { Some((\"abcdefghijklmnop\".to_string(), k)) } else { None } }\nfn mk(k: i64) -> P { P { s: \"zzzzzzzzzzzzzzzz\".to_string(), n: k } }\nfn g(k: i64) -> i64? {\n    var t: i64 = 0\n    for i in 0..3 {\n        t += (pair(k + i)?).1\n    }\n    Some(t)\n}\nfn main() { const r = g(3)\n if r is Some(v) { println(\"{v}\") } }\n", Legal, "g"),
    ]);
}

/// A generic definition that holds no value of a type parameter (no local
/// of such a type, and no expression of one but a variant with no payload,
/// or a block or choice yielding one, as `None` of `T?`) has the same
/// ownership graph for every type, so an instance of it checks it
/// (oc_emit.unchecked_instance): it is left out of the graph rather than
/// refusing the program, and its callers are decided. With no instance
/// nothing checks it, so it is refused (review uyf1d0). A definition
/// holding a value of a type parameter is refused where the program has no
/// instance of it at `String`, even where another instance is valid and
/// the source rejects the definition (`dup`) (batch 65).
#[test]
fn param_free_template_checked_by_instances() {
    pins(&[
        ("b65_t_none_of_t", "struct P { n: usize }\nimpl P {\n    fn fail[T](mut self, what: str) -> T? {\n        self.n += what.len()\n        None\n    }\n    fn word(mut self) -> String? {\n        if self.n > 3 { return self.fail(\"w\") }\n        Some(\"ok\".to_string())\n    }\n    fn num(mut self) -> i64? {\n        self.fail(\"n\")\n    }\n}\nfn main() { var p = P { n: 0 }; const a = p.word(); const b = p.num(); println(\"{p.n}\") }\n", Legal, "P.word"),
        ("b65_t_branchy_none", "fn none_if[T](c: bool) -> T? {\n    if c { None } else { return None }\n}\nfn main() { const a: String? = none_if(true); const b: i64? = none_if(false); println(\"{a is None}\") }\n", Legal, "main"),
        ("b65_r_holds_t", "fn keep[T](take x: T) -> T? {\n    Some(take x)\n}\nfn main() { const a = keep(1); const b = keep(\"s\".to_string()); println(\"{a is Some(_)}\") }\n", Legal, "main"),
        ("b65_r_template_source_rejects", "fn dup[T](x: T) -> (T, T) { (x, x) }\nfn main() { const p = dup(3); println(\"{p.0 + p.1}\") }\n", IllegalUnbuilt, "dup"),
        ("b65_r_t_param_unused", "fn count[T](xs: List[T]) -> usize { xs.len() }\nfn main() { var a = List[i64].new(); a.push(1); println(\"{count(a)}\") }\n", LegalPending, "main"),
        ("b65_r_local_of_t_option", "fn mk[T]() -> T? {\n    const r: T? = None\n    r\n}\nfn main() { const a: String? = mk(); println(\"{a is None}\") }\n", LegalPending, "main"),
        ("b65_r_uninstantiated_bad", "fn bad[T](n: i64) -> T? {\n    const s = \"abc\".to_string()\n    const t = take s\n    const u = take s\n    None\n}\nfn main() { println(\"hi\") }\n", IllegalUnbuilt, "bad"),
        ("b65_r_uninstantiated_impl_bad", "struct Box2[T] { v: T? }\nimpl[T] Box2[T] {\n    fn bad(n: i64) -> i64 {\n        const s = \"abc\".to_string()\n        const t = take s\n        const u = take s\n        n\n    }\n}\nfn main() { println(\"hi\") }\n", IllegalUnbuilt, "Box2.bad"),
        ("b65_r_uninstantiated_clean", "fn fine[T](n: i64) -> T? {\n    None\n}\nfn main() { println(\"hi\") }\n", LegalPending, "main"),
    ]);
}

/// A store into a part of an owned local lends the rest of the local for a
/// moment first, so the graph knows it holds a value (batch 70). It lends
/// each sibling on the path to the part, not the whole, so a part moved
/// out may be put back. Where a struct of one field is its field in the
/// graph, a field step adds no sibling and the whole is lent as before:
/// a move of the outer part must still be seen.
#[test]
fn put_back_lends_siblings() {
    pins(&[
        ("b70_t_take_then_put_back", "struct K { s: String }\nstruct S { a: String, k: K, n: usize }\nfn eat(take x: String) -> usize { x.len() }\nfn mk() -> S { S { a: \"aaaa\".to_string(), k: K { s: \"kk\".to_string() }, n: 1 } }\nfn f() -> usize {\n    var x = mk()\n    const n = eat(take x.a)\n    x.a = \"b\".to_string()\n    n + x.a.len()\n}\nfn main() { const r = f(); println(\"{r}\") }\n", Legal, "f"),
        ("b70_f_moved_whole_then_store", "struct K { s: String }\nstruct S { a: String, k: K, n: usize }\nfn eat(take x: String) -> usize { x.len() }\nfn mk() -> S { S { a: \"aaaa\".to_string(), k: K { s: \"kk\".to_string() }, n: 1 } }\nfn g(take s: S) -> usize { s.n }\nfn f() -> usize {\n    var x = mk()\n    const n = g(take x)\n    x.a = \"b\".to_string()\n    n + x.a.len()\n}\nfn main() { const r = f(); println(\"{r}\") }\n", Illegal, "f"),
        ("b70_f_parent_moved_nested_store", "struct K { s: String }\nstruct S { a: String, k: K, n: usize }\nfn eat(take x: String) -> usize { x.len() }\nfn mk() -> S { S { a: \"aaaa\".to_string(), k: K { s: \"kk\".to_string() }, n: 1 } }\nfn h(take k: K) -> usize { k.s.len() }\nfn f() -> usize {\n    var x = mk()\n    const n = h(take x.k)\n    x.k.s = \"z\".to_string()\n    n + x.k.s.len()\n}\nfn main() { const r = f(); println(\"{r}\") }\n", Illegal, "f"),
        ("b70_f_store_under_shared_view", "struct K { s: String }\nstruct S { a: String, k: K, n: usize }\nfn eat(take x: String) -> usize { x.len() }\nfn mk() -> S { S { a: \"aaaa\".to_string(), k: K { s: \"kk\".to_string() }, n: 1 } }\nfn f() -> usize {\n    var x = mk()\n    ref r = x\n    x.a = \"b\".to_string()\n    r.n\n}\nfn main() { const r = f(); println(\"{r}\") }\n", Illegal, "f"),
        ("b70_f_sibling_moved_then_store", "struct K { s: String }\nstruct S { a: String, k: K, n: usize }\nfn eat(take x: String) -> usize { x.len() }\nfn mk() -> S { S { a: \"aaaa\".to_string(), k: K { s: \"kk\".to_string() }, n: 1 } }\nfn f() -> usize {\n    var x = mk()\n    const n = eat(take x.a)\n    x.n = 3\n    x.a = \"c\".to_string()\n    n + x.n\n}\nfn main() { const r = f(); println(\"{r}\") }\n", LegalPending, "f"),
        ("b70_f_nested_put_back_one_field", "struct K { s: String }\nstruct S { a: String, k: K, n: usize }\nfn eat(take x: String) -> usize { x.len() }\nfn mk() -> S { S { a: \"aaaa\".to_string(), k: K { s: \"kk\".to_string() }, n: 1 } }\nfn f() -> usize {\n    var x = mk()\n    const n = eat(take x.k.s)\n    x.k.s = \"z\".to_string()\n    n + x.k.s.len()\n}\nfn main() { const r = f(); println(\"{r}\") }\n", LegalPending, "f"),
        ("b70_f_compound_after_put_back", "struct K { s: String }\nstruct S { a: String, k: K, n: usize }\nfn eat(take x: String) -> usize { x.len() }\nfn mk() -> S { S { a: \"aaaa\".to_string(), k: K { s: \"kk\".to_string() }, n: 1 } }\nfn f() -> usize {\n    var x = mk()\n    const n = eat(take x.a)\n    x.n += 2\n    x.a = \"c\".to_string()\n    n + x.n\n}\nfn main() { const r = f(); println(\"{r}\") }\n", LegalPending, "f"),
    ]);
}

/// A copy-type argument that a call's `ref` result may view is passed
/// by address. Lent as a copy in a temporary, the view seemed to be of
/// the temporary, so moving the list the element lies in, in a later
/// argument, went unseen (the compiled run reads freed memory; both
/// checkers accept it, #217). It is now lent where it is. An argument
/// whose type cannot hold the referent, such as an index beside a list,
/// is still copied (#246).
#[test]
fn copy_args_viewed_in_place() {
    pins(&[
        ("cv_element_then_list_taken", "fn pick(x: i64, take xs: List[i64]) -> ref i64 {\n    x\n}\nfn main() {\n    var xs = List[i64].new()\n    xs.push(42)\n    println(\"{pick(xs[0], take xs)}\")\n}\n", IllegalHole, "main"),
        ("cv_named_element_then_list_taken", "fn pick(x: i64, take xs: List[i64]) -> ref i64 {\n    x\n}\nfn main() {\n    var xs = List[i64].new()\n    xs.push(42)\n    ref r = pick(xs[0], take xs)\n    println(\"{r}\")\n}\n", IllegalHole, "main"),
    ]);
}

/// An index lent beside the list a `ref` result views is not what it
/// views, and may be written while the view lives.
#[test]
fn copy_args_of_other_types() {
    pins(&[
        ("cv_index_written_while_viewed", "fn get(xs: List[String], i: usize) -> ref String { xs[i] }\nfn main() {\n    var v = List[String].new()\n    v.push(\"a\".to_string())\n    v.push(\"bb\".to_string())\n    var k: usize = 1\n    ref r = get(v, k)\n    k = 0\n    println(\"{r} {k}\")\n}\n", Legal, "main"),
    ]);
}

/// Pure scalar built-ins (ASCII case, powers) and String.pop are known
/// built-ins: their operands are read, a popped String lent mut (gate 3 b72).
#[test]
fn b72_pure_scalar_builtins() {
    pins(&[
        ("b72_t_pop_scalar", "fn f(mut s: String, base: f64) -> usize {\n    const c = s.pop()\n    const d = if c is Some(x) { x.to_ascii_lowercase() } else { 'a' }\n    const p = base.powf(3.0)\n    s.len() + if p > 7.0 { 1 } else { 0 } + if d == 'c' { 1 } else { 0 }\n}\nfn main() { var s = \"abC\".to_string(); const n = f(mut s, 2.0); println(\"{n}\") }\n", Legal, "f"),
        ("b72_f_pop_under_view", "fn see(s: str) -> usize { s.len() }\nfn f(mut s: String) -> usize {\n    const v = s.as_str()\n    const c = s.pop()\n    see(v) + if c is Some(_) { 1 } else { 0 }\n}\nfn main() { var s = \"abc\".to_string(); const n = f(mut s); println(\"{n}\") }\n", Illegal, "f"),
    ]);
}

/// A non-copy part of a call's owned result is moved out of its
/// temporary (gate 3 S5f).
#[test]
fn s5f_owned_call_parts() {
    pins(&[
        ("s5f_t_move_field", "struct Ctx { olds: List[String], n: usize }\nfn mk() -> Ctx? {\n    var v = List[String].new()\n    v.push(\"a\".to_string())\n    Some(Ctx { olds: v, n: 2 })\n}\nfn pair() -> (String, usize) { (\"xy\".to_string(), 3) }\nfn eat(take v: List[String]) -> usize { v.len() }\nfn t_move_field() -> usize {\n    const c = mk()\n    const olds = c.unwrap().olds\n    eat(take olds)\n}\nfn t_move_tuple_part() -> usize {\n    const s = pair().0\n    s.len()\n}\nfn main() {\n    const a = t_move_field()\n    const b = t_move_tuple_part()\n    println(\"{a} {b}\")\n}\n", Legal, "t_move_field"),
        ("s5f_t_move_tuple_part", "struct Ctx { olds: List[String], n: usize }\nfn mk() -> Ctx? {\n    var v = List[String].new()\n    v.push(\"a\".to_string())\n    Some(Ctx { olds: v, n: 2 })\n}\nfn pair() -> (String, usize) { (\"xy\".to_string(), 3) }\nfn eat(take v: List[String]) -> usize { v.len() }\nfn t_move_field() -> usize {\n    const c = mk()\n    const olds = c.unwrap().olds\n    eat(take olds)\n}\nfn t_move_tuple_part() -> usize {\n    const s = pair().0\n    s.len()\n}\nfn main() {\n    const a = t_move_field()\n    const b = t_move_tuple_part()\n    println(\"{a} {b}\")\n}\n", Legal, "t_move_tuple_part"),
    ]);
}

/// The same hole through the other ways a copy-type argument reaches a
/// call whose `ref` result may view it: a field of a copy struct element,
/// a tuple element, a method receiver, a view passed on by a second call,
/// and a field of a local a later argument moves. Both checkers accept
/// each one and the compiled run differs from the interpreter (#217).
#[test]
fn copy_args_viewed_in_place_shapes() {
    pins(&[
        ("cv_copy_struct_field", "copy struct P { a: i64, b: bool }\nfn field(p: P, take xs: List[P]) -> ref i64 { p.a }\nfn main() {\n    var xs = List[P].new()\n    xs.push(P { a: 42, b: true })\n    println(\"{field(xs[0], take xs)}\")\n}\n", IllegalHole, "main"),
        ("cv_tuple_part", "fn first(t: (i64, bool), take xs: List[(i64, bool)]) -> ref i64 { t.0 }\nfn main() {\n    var xs = List[(i64, bool)].new()\n    xs.push((42, true))\n    println(\"{first(xs[0], take xs)}\")\n}\n", IllegalHole, "main"),
        ("cv_method_receiver", "copy struct P { a: i64 }\nimpl P {\n    fn part(self, take xs: List[P]) -> ref i64 { self.a }\n}\nfn main() {\n    var xs = List[P].new()\n    xs.push(P { a: 42 })\n    println(\"{xs[0].part(take xs)}\")\n}\n", IllegalHole, "main"),
        ("cv_view_passed_on", "fn pick(x: i64, take xs: List[i64]) -> ref i64 { x }\nfn same(x: i64) -> ref i64 { x }\nfn main() {\n    var xs = List[i64].new()\n    xs.push(42)\n    println(\"{same(pick(xs[0], take xs))}\")\n}\n", IllegalHole, "main"),
        ("cv_local_field_owner_moved", "struct B { n: i64, s: String }\nfn eat(take b: B) -> usize { b.s.len() }\nfn pick(x: i64, n: usize) -> ref i64 { x }\nfn main() {\n    const b = B { n: 42, s: \"hello\".to_string() }\n    println(\"{pick(b.n, eat(take b))}\")\n}\n", IllegalHole, "main"),
    ]);
}

/// A function whose result may borrow receives every borrowed argument by
/// address, so the call itself reads a copy-type argument's place. A later
/// argument that frees the place's owner leaves the call reading freed
/// storage: an index read from a list that the next argument takes, and a
/// slice of a copy struct element whose list the next argument takes. Both
/// checkers accept each one and the compiled run differs from the
/// interpreter (#217, #246).
#[test]
fn copy_args_read_by_address() {
    pins(&[
        ("ca_index_owner_taken", "fn at(v: List[String], k: usize, n: i64) -> ref String { v[k] }\nfn gone(take keys: List[usize]) -> i64 { 0 }\nfn main() {\n    var v = List[String].new()\n    v.push(\"yes\".to_string())\n    v.push(\"no\".to_string())\n    var keys = List[usize].new()\n    keys.push(0)\n    println(\"{at(v,keys[0],gone(take keys))}\")\n}\n", IllegalUnbuiltHole, "main"),
        ("ca_index_owner_taken_branch", "fn at(v: List[String], k: usize, n: i64) -> ref String { if k == 0 { v[0] } else { v[1] } }\nfn gone(take keys: List[usize]) -> i64 { 0 }\nfn main() {\n    var v = List[String].new()\n    v.push(\"yes\".to_string())\n    v.push(\"no\".to_string())\n    var keys = List[usize].new()\n    keys.push(0)\n    println(\"{at(v,keys[0],gone(take keys))}\")\n}\n", IllegalUnbuiltHole, "main"),
        ("ca_slice_of_element_owner_taken", "copy struct A { data: [i64; 2] }\nfn get(a: A, take v: List[A]) -> [i64] { a.data[..] }\nfn use(s: [i64]) -> i64 { s[0] }\nfn main() {\n    var v = List[A].new()\n    v.push(A { data: [73, 5] })\n    println(\"{use(get(v[0], take v))}\")\n}\n", IllegalHole, "main"),
    ]);
}

/// The same hole when the callee itself frees the owner before it reads
/// the argument through its address, or the owner is taken by the same
/// call. Both checkers accept each one and the compiled run differs from
/// the interpreter (#217, #246).
#[test]
fn copy_args_read_by_address_callee() {
    pins(&[
        ("ca_callee_frees_index_owner", "fn eat(take keys: List[usize]) -> i64 { 0 }\nfn at(v: List[String], k: usize, take keys: List[usize]) -> ref String {\n    const n = eat(take keys)\n    v[k]\n}\nfn main() {\n    var v = List[String].new()\n    v.push(\"yes\".to_string())\n    v.push(\"no\".to_string())\n    var keys = List[usize].new()\n    keys.push(0)\n    println(\"{at(v, keys[0], take keys)}\")\n}\n", IllegalUnbuiltHole, "main"),
        ("ca_callee_frees_field_owner", "copy struct K { i: usize, pad: usize }\nfn eat(take ks: List[K]) -> i64 { 0 }\nfn at(v: List[String], k: usize, take ks: List[K]) -> ref String {\n    const n = eat(take ks)\n    v[k]\n}\nfn main() {\n    var v = List[String].new()\n    v.push(\"yes\".to_string())\n    v.push(\"no\".to_string())\n    var ks = List[K].new()\n    ks.push(K { i: 0, pad: 7 })\n    println(\"{at(v, ks[0].i, take ks)}\")\n}\n", IllegalUnbuiltHole, "main"),
        ("ca_field_owner_taken_same_call", "struct K { i: usize, s: String }\nfn at(v: List[String], k: usize, take b: K) -> ref String { v[k] }\nfn main() {\n    var v = List[String].new()\n    v.push(\"yes\".to_string())\n    const b = K { i: 0, s: String.new() }\n    println(\"{at(v, b.i, take b)}\")\n}\n", IllegalUnbuiltHole, "main"),
    ]);
}

/// The same calls with nothing freed between the argument and the call.
#[test]
fn copy_args_read_by_address_legal() {
    pins(&[
        ("ca_index_then_literal", "fn at(v: List[String], k: usize, n: usize) -> ref String { v[k] }\nfn main() {\n    var v = List[String].new()\n    v.push(\"yes\".to_string())\n    var keys = List[usize].new()\n    keys.push(0)\n    const n = keys.len()\n    println(\"{at(v, keys[0], n)}\")\n}\n", Legal, "main"),
        ("ca_effect_before_index", "fn at(v: List[String], n: i64, k: usize) -> ref String { v[k] }\nfn count(xs: List[usize]) -> i64 { 0 }\nfn main() {\n    var v = List[String].new()\n    v.push(\"yes\".to_string())\n    var keys = List[usize].new()\n    keys.push(0)\n    println(\"{at(v, count(keys), keys[0])}\")\n}\n", Legal, "main"),
        ("ca_slice_of_element_live", "copy struct A { data: [i64; 2] }\nfn get(a: A) -> [i64] { a.data[..] }\nfn use(s: [i64]) -> i64 { s[0] }\nfn main() {\n    var v = List[A].new()\n    v.push(A { data: [73, 5] })\n    println(\"{use(get(v[0]))}\")\n}\n", Legal, "main"),
    ]);
}

/// A copy-type local owns no storage a later argument could free.
#[test]
fn copy_args_read_by_address_local() {
    pins(&[
        ("ca_local_index_other_list_taken", "fn at(v: List[String], k: usize, take keys: List[usize]) -> ref String { v[k] }\nfn main() {\n    var v = List[String].new()\n    v.push(\"yes\".to_string())\n    v.push(\"no\".to_string())\n    var keys = List[usize].new()\n    keys.push(0)\n    const k: usize = 1\n    println(\"{at(v, k, take keys)}\")\n}\n", Legal, "main"),
    ]);
}

/// A loop variable over a local list points into the list. Read by
/// address while a later argument regrows or takes the list, it is read
/// from freed storage. Both checkers accept each one and the compiled run
/// differs from the interpreter (#217, #246).
#[test]
fn copy_args_read_by_address_loop_var() {
    pins(&[
        ("ca_loop_var_list_regrown", "fn at(v: List[String], k: usize, n: i64) -> ref String { v[k] }\nfn wipe(mut ks: List[usize]) -> i64 { ks.clear()\n    for j in 0..512 { ks.push(1) }\n    0 }\nfn main() {\n    var v = List[String].new()\n    v.push(\"yes\".to_string())\n    v.push(\"no\".to_string())\n    var ks = List[usize].new()\n    ks.push(0)\n    for k in ks {\n        println(\"{at(v, k, wipe(mut ks))}\")\n        break\n    }\n}\n", IllegalUnbuiltHole, "main"),
        ("ca_loop_var_list_taken", "fn at(v: List[String], k: usize, n: i64) -> ref String { v[k] }\nfn gone(take ks: List[usize]) -> i64 { 0 }\nfn main() {\n    var v = List[String].new()\n    v.push(\"yes\".to_string())\n    v.push(\"no\".to_string())\n    var ks = List[usize].new()\n    ks.push(0)\n    for k in ks {\n        println(\"{at(v, k, gone(take ks))}\")\n        break\n    }\n}\n", IllegalUnbuiltHole, "main"),
    ]);
}

/// A `var` copy local passed where the result cannot view it, while a
/// later argument lends it `mut`. For copy types borrow and take are
/// observably the same (7.5), so the call should see the value from before
/// that argument ran. Compiled code and the interpreter pass the local's
/// address and the call sees the later value (#217). Legal. The pilot
/// refuses it for now: its graph takes the copy in order, which is not
/// what the program does.
#[test]
fn copy_args_read_by_address_written() {
    pins(&[
        ("ca_var_written_by_later_arg", "fn bump(mut k: usize) -> i64 { k = 1\n    0 }\nfn at(v: List[String], k: usize, n: i64) -> ref String { v[k] }\nfn main() {\n    var v = List[String].new()\n    v.push(\"yes\".to_string())\n    v.push(\"no\".to_string())\n    var k: usize = 0\n    println(\"{at(v, k, bump(mut k))}\")\n}\n", LegalPending, "main"),
        ("ca_var_struct_rewritten_by_later_arg", "copy struct K { i: usize, pad: usize }\nfn at(v: List[String], k: usize, n: i64) -> ref String { v[k] }\nfn bump(mut k: K) -> i64 { k = K { i: 1, pad: 9 }\n    0 }\nfn main() {\n    var v = List[String].new()\n    v.push(\"yes\".to_string())\n    v.push(\"no\".to_string())\n    var k = K { i: 0, pad: 7 }\n    println(\"{at(v, k.i, bump(mut k))}\")\n}\n", LegalPending, "main"),
    ]);
}

/// A `mut` argument in another local reaches no part of the copy local
/// the call reads, and an owned result takes its copy in order.
#[test]
fn copy_args_read_by_address_apart() {
    pins(&[
        ("ca_mut_receiver_other_local", "struct S { items: List[String], n: usize }\nimpl S {\n    fn slot(mut self, k: usize) -> ref String { self.n = self.n + 1\n        self.items[k] }\n}\nfn main() {\n    var s = S { items: List[String].new(), n: 0 }\n    s.items.push(\"yes\".to_string())\n    var k: usize = 0\n    println(\"{s.slot(k)}\")\n    k = 1\n    println(\"{k}\")\n}\n", Legal, "main"),
        ("ca_owned_result_copies_in_order", "fn bump(mut k: usize) -> i64 { k = 1\n    0 }\nfn at(v: List[String], k: usize, n: i64) -> String { v[k].clone() }\nfn main() {\n    var v = List[String].new()\n    v.push(\"yes\".to_string())\n    v.push(\"no\".to_string())\n    var k: usize = 0\n    println(\"{at(v, k, bump(mut k))}\")\n}\n", Legal, "main"),
    ]);
}

/// `f(..)[i]`, a copy element of the list a call returns: the call's
/// value is evaluated into a fresh temporary, then the index, and the
/// element is read from it (gate 3 S5l).
#[test]
fn s5l_call_element() {
    pins(&[
        ("s5l_t_index_mutates_base_arg", "fn mk(xs: [u32]) -> List[u32] {\n    var out = List[u32].new()\n    for t in xs { out.push(t) }\n    out\n}\nfn grow(mut xs: List[u32]) -> usize { xs.push(1); 0 }\nfn eat(take xs: List[u32]) -> usize { xs.len() - 1 }\nfn f() -> u32 {\n    var xs = List[u32].new()\n    xs.push(5)\n    mk(xs[..])[grow(mut xs)]\n}\nfn main() { println(\"{f()}\") }\n", Legal, "f"),
        ("s5l_t_option_elements", "fn mk(xs: [u32]) -> List[u32] {\n    var out = List[u32].new()\n    for t in xs { out.push(t) }\n    out\n}\nfn grow(mut xs: List[u32]) -> usize { xs.push(1); 0 }\nfn eat(take xs: List[u32]) -> usize { xs.len() - 1 }\nfn opt(n: u32) -> List[u32?] {\n    var out = List[u32?].new()\n    out.push(Some(n))\n    out\n}\nfn f() -> u32 {\n    opt(7)[0].unwrap()\n}\nfn main() { println(\"{f()}\") }\n", Legal, "f"),
        ("s5l_f_base_arg_moved_before", "fn mk(xs: [u32]) -> List[u32] {\n    var out = List[u32].new()\n    for t in xs { out.push(t) }\n    out\n}\nfn grow(mut xs: List[u32]) -> usize { xs.push(1); 0 }\nfn eat(take xs: List[u32]) -> usize { xs.len() - 1 }\nfn f() -> u32 {\n    var xs = List[u32].new()\n    xs.push(5)\n    const n = eat(take xs)\n    mk(xs[..])[n]\n}\nfn main() { println(\"{f()}\") }\n", Illegal, "f"),
        ("s5l_f_index_into_freed", "fn mk(xs: [u32]) -> List[u32] {\n    var out = List[u32].new()\n    for t in xs { out.push(t) }\n    out\n}\nfn grow(mut xs: List[u32]) -> usize { xs.push(1); 0 }\nfn eat(take xs: List[u32]) -> usize { xs.len() - 1 }\nfn f() -> u32 {\n    var xs = List[u32].new()\n    xs.push(5)\n    const v = mk(xs[..])[0]\n    eat(take xs)\n    v + xs.len() as! u32\n}\nfn main() { println(\"{f()}\") }\n", Illegal, "f"),
        ("s5l_f_index_uses_moved", "fn mk(xs: [u32]) -> List[u32] {\n    var out = List[u32].new()\n    for t in xs { out.push(t) }\n    out\n}\nfn grow(mut xs: List[u32]) -> usize { xs.push(1); 0 }\nfn eat(take xs: List[u32]) -> usize { xs.len() - 1 }\nfn f() -> u32 {\n    var xs = List[u32].new()\n    xs.push(5)\n    const y = take xs\n    mk(y[..])[eat(take y)] + mk(y[..])[0]\n}\nfn main() { println(\"{f()}\") }\n", Illegal, "f"),
    ]);
}

/// An element of a slice a call returns, where the index expression
/// moves the list the slice was lent from. Both checkers accept each
/// program; the compiled run reads freed storage and the interpreter
/// panics (#217). From review t0m97t.
#[test]
fn call_slice_result_index_moves_origin() {
    pins(&[
        ("cs_index_moves_origin", "\nfn eat(take xs: List[u32]) -> usize { xs.len() - 1 }\nfn sub(xs: [u32]) -> [u32] { xs }\nfn main() {\n    var xs = List[u32].new()\n    xs.push(5)\n    xs.push(6)\n    println(\"{sub(xs[..])[eat(take xs)]}\")\n}\n", IllegalUnbuiltHole, "main"),
        ("cs_as_argument", "\nfn sub(xs: [u32]) -> [u32] { xs }\nfn eat(take xs: List[u32]) -> usize { xs.len() - 1 }\nfn dbl(n: u32) -> u32 { n * 2 }\nfn main() {\n    var xs = List[u32].new()\n    xs.push(5)\n    xs.push(6)\n    println(\"{dbl(sub(xs[..])[eat(take xs)] as u32)}\")\n}\n", IllegalUnbuiltHole, "main"),
        ("cs_var_initialiser", "\nfn sub(xs: [u32]) -> [u32] { xs }\nfn eat(take xs: List[u32]) -> usize { xs.len() - 1 }\nfn main() {\n    var xs = List[u32].new()\n    xs.push(5)\n    xs.push(6)\n    var v = sub(xs[..])[eat(take xs)]\n    println(\"{v}\")\n}\n", IllegalUnbuiltHole, "main"),
        ("cs_condition", "\nfn sub(xs: [u32]) -> [u32] { xs }\nfn eat(take xs: List[u32]) -> usize { xs.len() - 1 }\nfn main() {\n    var xs = List[u32].new()\n    xs.push(5)\n    xs.push(6)\n    if sub(xs[..])[eat(take xs)] == 6 {\n        println(\"six\")\n    }\n}\n", IllegalUnbuiltHole, "main"),
    ]);
}

/// An integer above the largest i64 as a part of an aggregate literal
/// (an option payload, a tuple part, an enum payload) keeps its 64 bits,
/// as a scalar literal already does. The only property of an integer the
/// validator's verdict depends on is whether it is zero.
#[test]
fn wide_integer_parts_keep_their_bits() {
    pins(&[
        ("il_compare_some_max", "fn top(v: u64) -> bool {\n    v.checked_add(1) == Some(18446744073709551615)\n}\nfn main() {\n    println(\"{top(18446744073709551614)} {top(3)}\")\n}\n", Legal, "top"),
        ("il_compare_half", "fn half(v: u64) -> bool {\n    v.checked_mul(2) == Some(9223372036854775808)\n}\nfn main() {\n    println(\"{half(4611686018427387904)} {half(3)}\")\n}\n", Legal, "half"),
        ("il_option_wide_is", "fn main() {\n    const o: u64? = Some(18446744073709551615)\n    if o is Some(v) {\n        println(\"{v}\")\n    } else {\n        println(\"none\")\n    }\n}\n", Legal, "main"),
        ("il_enum_wide_payload", "copy enum A { B(u64), T(u64) }\nfn main() {\n    var xs = List[A].new()\n    xs.push(A.B(18446744073709551615))\n    const n = match xs[0] {\n        .B(e) => e,\n        .T(e) => e + 1,\n    }\n    println(\"{n}\")\n}\n", Legal, "main"),
        ("il_tuple_part_as_index", "fn main() {\n    var xs = List[usize].new()\n    xs.push(4)\n    const t: (usize, usize) = (9223372036854775808, 0)\n    if t.0 < xs.len() {\n        println(\"{xs[t.0]}\")\n    } else {\n        println(\"out {xs[t.1]}\")\n    }\n}\n", Legal, "main"),
        ("il_wide_and_minus_one", "fn main() {\n    const a: (u64, i64) = (18446744073709551615, -1)\n    const same = a.0 == 18446744073709551615 && a.1 == -1\n    println(\"{same} {a.0} {a.1}\")\n}\n", Legal, "main"),
    ]);
}

/// The same literals beside a use after a move: both checkers reject
/// each one.
#[test]
fn wide_integer_parts_rejected() {
    pins(&[
        ("il_wide_option_list_moved", "fn eat(take xs: List[u64]) -> usize { xs.len() }\nfn main() {\n    var xs = List[u64].new()\n    xs.push(1)\n    const o: u64? = Some(18446744073709551615)\n    const n = eat(take xs)\n    if o is Some(v) {\n        println(\"{v} {n} {xs.len()}\")\n    }\n}\n", Illegal, "main"),
        ("il_wide_struct_moved_then_read", "struct S { n: u64, name: String }\nfn eat(take s: S) -> u64 { s.n }\nfn main() {\n    const s = S { n: 18446744073709551615, name: \"x\".to_string() }\n    const k = eat(take s)\n    println(\"{k} {s.name}\")\n}\n", Illegal, "main"),
    ]);
}

/// The same literals where a guard changes the list between two tests
/// of an element reached through a slice local. Both checkers accept each
/// program and the compiled run panics with no arm matched (#217).
#[test]
fn wide_integer_parts_guard_changes_list() {
    pins(&[
        ("il_wide_payload_guard_changes_list", "copy enum A { B(u64), T(u64) }\nfn wipe(mut xs: List[A]) -> bool { xs.clear()\n    for j in 0..512 { xs.push(A.T(9)) }\n    false }\nfn main() {\n    var xs = List[A].new()\n    xs.push(A.B(18446744073709551615))\n    const s = xs[..]\n    const n = match s[0] {\n        .B(e) if wipe(mut xs) => 1,\n        .B(e) => 2,\n        .T(e) => 3,\n    }\n    println(\"{n}\")\n}\n", IllegalHole, "main"),
        ("il_wide_compare_guard_changes_list", "copy enum A { B(u64), T(u64) }\nfn wipe(mut xs: List[A]) -> bool { xs.clear()\n    for j in 0..512 { xs.push(A.T(9)) }\n    false }\nfn main() {\n    var xs = List[A].new()\n    xs.push(A.B(7))\n    const s = xs[..]\n    const top: u64? = Some(18446744073709551615)\n    const n = match s[0] {\n        .B(e) if wipe(mut xs) => 1,\n        .B(e) => if top == Some(18446744073709551615) { 2 } else { 4 },\n        .T(e) => 3,\n    }\n    println(\"{n}\")\n}\n", IllegalHole, "main"),
    ]);
}

/// A definition that holds a value of a type parameter is checked by its
/// instance with `String` for every parameter, associated types included:
/// a parameter is never a copy type in generic code ([gen.decl]), and
/// `String` is an owned type of one opaque leaf (oc_emit.string_instance).
/// With a copy type for any of them the instance shows less than the
/// definition does, so the definition stays refused.
#[test]
fn definition_checked_at_string() {
    pins(&[
        ("gd_t_drain", "fn drain[T](mut xs: List[T]) -> List[T] {\n    xs.reverse()\n    var out = List[T].with_capacity(xs.len())\n    while xs.pop() is Some(x) {\n        out.push(take x)\n    }\n    out\n}\nfn main() {\n    var a = List[String].new()\n    a.push(\"x\".to_string())\n    const b = drain(mut a)\n    println(\"{a.len()} {b.len()}\")\n}\n", Legal, "main"),
        ("gd_t_two_instances", "fn keep[T](take x: T) -> T? { Some(take x) }\nfn main() { const a = keep(\"s\".to_string()); const b = keep(3); println(\"{a is Some(_)} {b is Some(_)}\") }\n", Legal, "main"),
        ("gd_t_nested_generic_calls", "fn keep[T](take x: T) -> T? { Some(take x) }\nfn wrap[T](take x: T) -> T? { keep(take x) }\nfn main() { const a = wrap(\"s\".to_string()); const b = wrap(3); println(\"{a is Some(_)} {b is Some(_)}\") }\n", Legal, "main"),
        ("gd_t_clone_bound", "fn twice[T: Clone](x: T) -> (T, T) { (x.clone(), x.clone()) }\nfn main() { const p = twice(\"s\".to_string()); const q = twice(3); println(\"{p.0} {q.0 + q.1}\") }\n", Legal, "main"),
        ("gd_t_formatted", "fn show[T: Display](x: T) -> String { \"{x}\".to_string() }\nfn main() {\n    const s = \"s\".to_string()\n    const t = \"t\".to_string()\n    const a = show(s)\n    const b = show(3)\n    println(\"{a} {b} {t}\")\n}\n", Legal, "main"),
        ("gd_t_compared", "fn same[T: Eq](x: T, y: T) -> bool { x == y }\nfn main() {\n    const s = \"s\".to_string()\n    const t = \"t\".to_string()\n    const a = same(s, t)\n    const b = same(3, 3)\n    println(\"{a} {b}\")\n}\n", Legal, "main"),
        ("gd_f_moved_twice", "fn dup[T](take x: T) -> (T, T) { (take x, take x) }\nfn main() { const p = dup(\"s\".to_string()); const q = dup(3); println(\"{p.0} {q.0 + q.1}\") }\n", Illegal, "dup"),
        ("gd_f_moved_in_a_loop", "fn rep[T](take x: T, n: usize) -> List[T] {\n    var out = List[T].new()\n    for i in 0..n { out.push(take x) }\n    out\n}\nfn main() { const a = rep(\"s\".to_string(), 2); println(\"{a.len()}\") }\n", Illegal, "rep"),
        ("gd_f_formatted_after_move", "fn show[T: Display](take x: T) -> String {\n    const y = take x\n    \"{x}\".to_string()\n}\nfn main() {\n    const s = \"s\".to_string()\n    const t = \"t\".to_string()\n    const a = show(take s)\n    const b = show(3)\n    println(\"{a} {b} {t}\")\n}\n", Illegal, "show"),
        ("gd_f_compared_after_move", "fn same[T: Eq](take x: T, y: T) -> bool {\n    const z = take x\n    x == y\n}\nfn main() {\n    const s = \"s\".to_string()\n    const t = \"t\".to_string()\n    const a = same(take s, t)\n    const b = same(3, 3)\n    println(\"{a} {b}\")\n}\n", Illegal, "same"),
        ("gd_f_list_pushed_while_lent", "fn grow[T: Clone](mut xs: List[T]) -> usize { ref a = xs[0]; const c = a.clone(); xs.push(take c); const d = a.clone(); xs.push(take d); xs.len() }\nfn main() { var a = List[String].new(); a.push(\"s\".to_string()); var b = List[i64].new(); b.push(3); println(\"{grow(mut a)} {grow(mut b)}\") }\n", IllegalHole, "grow"),
        ("gd_f_element_moved_out", "fn first[T](xs: List[T]) -> T { xs[0] }\nfn main() { var a = List[String].new(); a.push(\"s\".to_string()); var b = List[i64].new(); b.push(3); println(\"{first(a)} {first(b)}\") }\n", IllegalUnbuilt, "first"),
        ("gd_r_only_at_a_copy_type", "fn keep[T](take x: T) -> T? { Some(take x) }\nfn main() { const b = keep(3); println(\"{b is Some(_)}\") }\n", LegalPending, "main"),
        ("gd_r_string_and_a_copy_type", "fn two[A, B](take a: A, take b: B) -> (B, A) { (take b, take a) }\nfn main() { const p = two(\"s\".to_string(), 3); println(\"{p.0} {p.1}\") }\n", LegalPending, "main"),
        ("gd_r_copied_at_the_copy_type", "fn two[A, B](take a: A, b: B) -> (A, B, B) { (take a, b, b) }\nfn main() { const p = two(\"s\".to_string(), 3); println(\"{p.0} {p.1 + p.2}\") }\n", IllegalUnbuilt, "two"),
        ("gd_r_copy_associated_type", "trait Src {\n    type Out\n    fn get(self) -> Self.Out\n}\nstruct W { n: i64 }\nimpl Src for W {\n    type Out = i64\n    fn get(self) -> i64 { self.n }\n}\nfn two[A, T: Src](take a: A, x: T) -> (A, T.Out, T.Out) {\n    const o = x.get()\n    (take a, o, o)\n}\nfn main() {\n    const s = \"s\".to_string()\n    const t = \"t\".to_string()\n    const p = two(take s, W { n: 3 })\n    println(\"{p.0} {p.1 + p.2} {t}\")\n}\n", IllegalUnbuilt, "two"),
    ]);
}

/// A cast from one raw pointer type to another takes a copy scalar and
/// makes one. What the pointer points to is not followed. Casts between a
/// pointer and an integer, and from a borrow, are not built yet.
#[test]
fn raw_pointer_casts() {
    pins(&[
        ("pc_f_cast_moves_in_operand", "fn eat(take s: String) -> *u8 { std.ptr.null[u8]() as *u8 }\nfn f() -> usize {\n    const s = \"a long enough word\".to_string()\n    const p = eat(take s) as *i8\n    if p.is_null() { s.len() } else { 0 }\n}\nfn main() { println(\"{f()}\") }\n", Illegal, "f"),
        ("pc_f_cast_of_moved_owner", "fn eat(take xs: List[u8]) -> usize { xs.len() }\nfn f() -> usize {\n    var xs = List[u8].new()\n    xs.push(1)\n    const n = eat(take xs)\n    const p = xs[..].as_ptr() as *i8\n    if p.is_null() { 0 } else { n }\n}\nfn main() { println(\"{f()}\") }\n", Illegal, "f"),
        ("pc_f_cast_operand_wipes_view", "fn wipe(mut s: String) -> *u8 {\n    s = \"x\".to_string()\n    std.ptr.null[u8]() as *u8\n}\nfn f() -> usize {\n    var s = \"a long enough word\".to_string()\n    const v = s.as_str()\n    const p = wipe(mut s) as *i8\n    if p.is_null() { v.len() } else { 0 }\n}\nfn main() { println(\"{f()}\") }\n", Illegal, "f"),
        ("pc_t_cast_then_owner_moved", "fn eat(take xs: List[u8]) -> usize { xs.len() }\nfn f() -> usize {\n    var xs = List[u8].new()\n    xs.push(1)\n    const p = xs[..].as_ptr() as *i8\n    const n = eat(take xs)\n    if p.is_null() { 0 } else { n }\n}\nfn main() { println(\"{f()}\") }\n", Legal, "f"),
        ("pc_t_cast_twice", "fn f(p: *u8) -> bool {\n    const q = p as *i8 as *u8\n    q.is_null() && p.is_null()\n}\nfn main() {\n    const r = f(std.ptr.null[u8]() as *u8)\n    println(\"{r}\")\n}\n", Legal, "f"),
        ("pc_t_mut_pointer_cast", "fn f(x: u8) -> bool {\n    var y = x\n    const p = std.ptr.addr_of_mut(mut y) as *u8\n    p.is_null()\n}\nfn main() { println(\"{f(3)}\") }\n", Legal, "f"),
        ("pc_t_null_cast", "fn f() -> bool {\n    const p = std.ptr.null[u8]() as *u8\n    p.is_null()\n}\nfn main() { println(\"{f()}\") }\n", Legal, "f"),
        ("pc_t_param_cast", "fn f(p: *u8) -> bool {\n    const q = p as *i8\n    q.is_null()\n}\nfn main() {\n    const r = f(std.ptr.null[u8]() as *u8)\n    println(\"{r}\")\n}\n", Legal, "f"),
        ("pc_t_reassigned_var", "fn f(xs: List[u8]) -> bool {\n    var p = std.ptr.null[u8]() as *u8\n    if xs.len() > 0 { p = xs[..].as_ptr() }\n    p.is_null()\n}\nfn main() {\n    var xs = List[u8].new()\n    xs.push(1)\n    println(\"{f(xs)}\")\n}\n", Legal, "f"),
        ("pc_u_pointer_to_usize", "fn f(p: *u8) -> usize {\n    unsafe { p as usize }\n}\nfn main() {\n    const r = f(std.ptr.null[u8]() as *u8)\n    println(\"{r}\")\n}\n", LegalPending, "f"),
        ("pc_u_ref_to_pointer", "fn f(x: ref u8) -> bool {\n    const p = x as *u8\n    p.is_null()\n}\nfn main() {\n    const y: u8 = 3\n    println(\"{f(y)}\")\n}\n", LegalPending, "f"),
        ("pc_u_usize_to_pointer", "fn f(n: usize) -> bool {\n    const p = unsafe { n as *u8 }\n    p.is_null()\n}\nfn main() { println(\"{f(0)}\") }\n", LegalPending, "f"),
    ]);
}

/// A call lent an element of a list is checked as lent the whole list, and
/// a scoped result (`str?`) keeps that list lent while it is in use.
#[test]
fn scoped_result_of_a_call_lent_an_element() {
    pins(&[
        ("na_f_elem_moved", "struct Item { name: String, n: usize }\nstruct Pick { a: String?, k: usize }\nfn why(items: List[Item], it: Item) -> str? { if it.n > items.len() { Some(\"many\") } else { None } }\nfn nm(items: List[Item], it: Item) -> str { it.name.as_str() }\nfn wipe(mut l: List[Item]) -> usize {\n    l.clear()\n    1\n}\nfn see(s: str) -> usize { s.len() }\nfn make() -> List[Item] {\n    var l = List[Item].new()\n    l.push(Item { name: \"abc\".to_string(), n: 9 })\n    l.push(Item { name: \"de\".to_string(), n: 0 })\n    l\n}\nfn f() -> usize {\n    const l = make()\n    const s = nm(l, l[0])\n    const m = take l\n    m.len() + see(s)\n}\nfn main() {\n    println(\"{f()}\")\n}\n", IllegalUnbuilt, "f"),
        ("na_f_elem_opt_wiped", "struct Item { name: String, n: usize }\nstruct Pick { a: String?, k: usize }\nfn why(items: List[Item], it: Item) -> str? { if it.n > items.len() { Some(\"many\") } else { None } }\nfn nm(items: List[Item], it: Item) -> str { it.name.as_str() }\nfn wipe(mut l: List[Item]) -> usize {\n    l.clear()\n    1\n}\nfn see(s: str) -> usize { s.len() }\nfn make() -> List[Item] {\n    var l = List[Item].new()\n    l.push(Item { name: \"abc\".to_string(), n: 9 })\n    l.push(Item { name: \"de\".to_string(), n: 0 })\n    l\n}\nfn f() -> usize {\n    var l = make()\n    match why(l, l[0]) {\n        Some(s) => {\n            const n = wipe(mut l)\n            n + see(s)\n        },\n        None => 0,\n    }\n}\nfn main() {\n    println(\"{f()}\")\n}\n", Illegal, "f"),
        ("na_f_elem_wiped", "struct Item { name: String, n: usize }\nstruct Pick { a: String?, k: usize }\nfn why(items: List[Item], it: Item) -> str? { if it.n > items.len() { Some(\"many\") } else { None } }\nfn nm(items: List[Item], it: Item) -> str { it.name.as_str() }\nfn wipe(mut l: List[Item]) -> usize {\n    l.clear()\n    1\n}\nfn see(s: str) -> usize { s.len() }\nfn make() -> List[Item] {\n    var l = List[Item].new()\n    l.push(Item { name: \"abc\".to_string(), n: 9 })\n    l.push(Item { name: \"de\".to_string(), n: 0 })\n    l\n}\nfn f() -> usize {\n    var l = make()\n    const s = nm(l, l[0])\n    const n = wipe(mut l)\n    n + see(s)\n}\nfn main() {\n    println(\"{f()}\")\n}\n", IllegalUnbuilt, "f"),
        ("na_f_opt_inner_list", "struct Item { name: String, n: usize }\nstruct Pick { a: String?, k: usize }\nfn why(items: List[Item], it: Item) -> str? { if it.n > items.len() { Some(\"many\") } else { None } }\nfn nm(items: List[Item], it: Item) -> str { it.name.as_str() }\nfn wipe(mut l: List[Item]) -> usize {\n    l.clear()\n    1\n}\nfn see(s: str) -> usize { s.len() }\nfn make() -> List[Item] {\n    var l = List[Item].new()\n    l.push(Item { name: \"abc\".to_string(), n: 9 })\n    l.push(Item { name: \"de\".to_string(), n: 0 })\n    l\n}\nfn of(it: Item) -> str? { if it.n > 5 { Some(it.name.as_str()) } else { None } }\nfn f() -> usize {\n    var r = \"\"\n    if true {\n        const l = make()\n        match of(l[0]) {\n            Some(s) => { r = s },\n            None => {},\n        }\n    }\n    see(r)\n}\nfn main() {\n    println(\"{f()}\")\n}\n", IllegalUnbuilt, "f"),
        ("na_f_opt_loop_wiped", "struct Item { name: String, n: usize }\nstruct Pick { a: String?, k: usize }\nfn why(items: List[Item], it: Item) -> str? { if it.n > items.len() { Some(\"many\") } else { None } }\nfn nm(items: List[Item], it: Item) -> str { it.name.as_str() }\nfn wipe(mut l: List[Item]) -> usize {\n    l.clear()\n    1\n}\nfn see(s: str) -> usize { s.len() }\nfn make() -> List[Item] {\n    var l = List[Item].new()\n    l.push(Item { name: \"abc\".to_string(), n: 9 })\n    l.push(Item { name: \"de\".to_string(), n: 0 })\n    l\n}\nfn of(it: Item) -> str? { if it.n > 5 { Some(it.name.as_str()) } else { None } }\nfn f() -> usize {\n    var l = make()\n    var n: usize = 0\n    for it in l {\n        match of(it) {\n            Some(s) => {\n                n += wipe(mut l)\n                n += see(s)\n            },\n            None => {},\n        }\n    }\n    n\n}\nfn main() {\n    println(\"{f()}\")\n}\n", IllegalUnbuilt, "f"),
        ("na_f_opt_name_wiped", "struct Item { name: String, n: usize }\nstruct Pick { a: String?, k: usize }\nfn why(items: List[Item], it: Item) -> str? { if it.n > items.len() { Some(\"many\") } else { None } }\nfn nm(items: List[Item], it: Item) -> str { it.name.as_str() }\nfn wipe(mut l: List[Item]) -> usize {\n    l.clear()\n    1\n}\nfn see(s: str) -> usize { s.len() }\nfn make() -> List[Item] {\n    var l = List[Item].new()\n    l.push(Item { name: \"abc\".to_string(), n: 9 })\n    l.push(Item { name: \"de\".to_string(), n: 0 })\n    l\n}\nfn of(it: Item) -> str? { if it.n > 5 { Some(it.name.as_str()) } else { None } }\nfn f() -> usize {\n    var l = make()\n    match of(l[0]) {\n        Some(s) => {\n            const n = wipe(mut l)\n            n + see(s)\n        },\n        None => 0,\n    }\n}\nfn main() {\n    println(\"{f()}\")\n}\n", IllegalUnbuilt, "f"),
        ("na_f_opt_out_moved", "struct Item { name: String, n: usize }\nstruct Pick { a: String?, k: usize }\nfn why(items: List[Item], it: Item) -> str? { if it.n > items.len() { Some(\"many\") } else { None } }\nfn nm(items: List[Item], it: Item) -> str { it.name.as_str() }\nfn wipe(mut l: List[Item]) -> usize {\n    l.clear()\n    1\n}\nfn see(s: str) -> usize { s.len() }\nfn make() -> List[Item] {\n    var l = List[Item].new()\n    l.push(Item { name: \"abc\".to_string(), n: 9 })\n    l.push(Item { name: \"de\".to_string(), n: 0 })\n    l\n}\nfn of(it: Item) -> str? { if it.n > 5 { Some(it.name.as_str()) } else { None } }\nfn f() -> usize {\n    const l = make()\n    const r = match of(l[0]) {\n        Some(s) => s,\n        None => return 0,\n    }\n    const m = take l\n    m.len() + see(r)\n}\nfn main() {\n    println(\"{f()}\")\n}\n", IllegalUnbuilt, "f"),
        ("na_f_opt_out_wiped", "struct Item { name: String, n: usize }\nstruct Pick { a: String?, k: usize }\nfn why(items: List[Item], it: Item) -> str? { if it.n > items.len() { Some(\"many\") } else { None } }\nfn nm(items: List[Item], it: Item) -> str { it.name.as_str() }\nfn wipe(mut l: List[Item]) -> usize {\n    l.clear()\n    1\n}\nfn see(s: str) -> usize { s.len() }\nfn make() -> List[Item] {\n    var l = List[Item].new()\n    l.push(Item { name: \"abc\".to_string(), n: 9 })\n    l.push(Item { name: \"de\".to_string(), n: 0 })\n    l\n}\nfn of(it: Item) -> str? { if it.n > 5 { Some(it.name.as_str()) } else { None } }\nfn f() -> usize {\n    var l = make()\n    const r = match of(l[0]) {\n        Some(s) => s,\n        None => return 0,\n    }\n    const n = wipe(mut l)\n    n + see(r)\n}\nfn main() {\n    println(\"{f()}\")\n}\n", IllegalUnbuilt, "f"),
        ("nb_f_flag_loop_wiped", "struct Item { name: String, n: usize }\nstruct Pick { a: String?, k: usize }\nfn why(items: List[Item], it: Item) -> str? { if it.n > items.len() { Some(\"many\") } else { None } }\nfn nm(items: List[Item], it: Item) -> str { it.name.as_str() }\nfn wipe(mut l: List[Item]) -> usize {\n    l.clear()\n    1\n}\nfn see(s: str) -> usize { s.len() }\nfn make() -> List[Item] {\n    var l = List[Item].new()\n    l.push(Item { name: \"abc\".to_string(), n: 9 })\n    l.push(Item { name: \"de\".to_string(), n: 0 })\n    l\n}\nfn flag(it: Item) -> str? { if it.n > 5 { Some(\"many\") } else { None } }\nfn put(mut l: List[Item], s: str) -> usize {\n    l.clear()\n    s.len()\n}\nfn f() -> usize {\n    var l = make()\n    var n: usize = 0\n    for i in 0..l.len() {\n        match flag(l[i]) {\n            Some(s) => {\n                n += wipe(mut l)\n                n += see(s)\n            },\n            None => {},\n        }\n    }\n    n\n}\nfn main() {\n    println(\"{f()}\")\n}\n", Illegal, "f"),
        ("nb_f_flag_out_moved", "struct Item { name: String, n: usize }\nstruct Pick { a: String?, k: usize }\nfn why(items: List[Item], it: Item) -> str? { if it.n > items.len() { Some(\"many\") } else { None } }\nfn nm(items: List[Item], it: Item) -> str { it.name.as_str() }\nfn wipe(mut l: List[Item]) -> usize {\n    l.clear()\n    1\n}\nfn see(s: str) -> usize { s.len() }\nfn make() -> List[Item] {\n    var l = List[Item].new()\n    l.push(Item { name: \"abc\".to_string(), n: 9 })\n    l.push(Item { name: \"de\".to_string(), n: 0 })\n    l\n}\nfn flag(it: Item) -> str? { if it.n > 5 { Some(\"many\") } else { None } }\nfn put(mut l: List[Item], s: str) -> usize {\n    l.clear()\n    s.len()\n}\nfn f() -> usize {\n    const l = make()\n    const r = match flag(l[0]) {\n        Some(s) => s,\n        None => return 0,\n    }\n    const m = take l\n    m.len() + see(r)\n}\nfn main() {\n    println(\"{f()}\")\n}\n", Illegal, "f"),
        ("nb_f_flag_out_twice_wiped", "struct Item { name: String, n: usize }\nstruct Pick { a: String?, k: usize }\nfn why(items: List[Item], it: Item) -> str? { if it.n > items.len() { Some(\"many\") } else { None } }\nfn nm(items: List[Item], it: Item) -> str { it.name.as_str() }\nfn wipe(mut l: List[Item]) -> usize {\n    l.clear()\n    1\n}\nfn see(s: str) -> usize { s.len() }\nfn make() -> List[Item] {\n    var l = List[Item].new()\n    l.push(Item { name: \"abc\".to_string(), n: 9 })\n    l.push(Item { name: \"de\".to_string(), n: 0 })\n    l\n}\nfn flag(it: Item) -> str? { if it.n > 5 { Some(\"many\") } else { None } }\nfn put(mut l: List[Item], s: str) -> usize {\n    l.clear()\n    s.len()\n}\nfn f() -> usize {\n    var l = make()\n    const r = match flag(l[0]) {\n        Some(s) => s,\n        None => return 0,\n    }\n    const q = r\n    const n = wipe(mut l)\n    n + see(q)\n}\nfn main() {\n    println(\"{f()}\")\n}\n", Illegal, "f"),
        ("nb_f_flag_out_wiped", "struct Item { name: String, n: usize }\nstruct Pick { a: String?, k: usize }\nfn why(items: List[Item], it: Item) -> str? { if it.n > items.len() { Some(\"many\") } else { None } }\nfn nm(items: List[Item], it: Item) -> str { it.name.as_str() }\nfn wipe(mut l: List[Item]) -> usize {\n    l.clear()\n    1\n}\nfn see(s: str) -> usize { s.len() }\nfn make() -> List[Item] {\n    var l = List[Item].new()\n    l.push(Item { name: \"abc\".to_string(), n: 9 })\n    l.push(Item { name: \"de\".to_string(), n: 0 })\n    l\n}\nfn flag(it: Item) -> str? { if it.n > 5 { Some(\"many\") } else { None } }\nfn put(mut l: List[Item], s: str) -> usize {\n    l.clear()\n    s.len()\n}\nfn f() -> usize {\n    var l = make()\n    const r = match flag(l[0]) {\n        Some(s) => s,\n        None => return 0,\n    }\n    const n = wipe(mut l)\n    n + see(r)\n}\nfn main() {\n    println(\"{f()}\")\n}\n", Illegal, "f"),
        ("nb_f_flag_same_call", "struct Item { name: String, n: usize }\nstruct Pick { a: String?, k: usize }\nfn why(items: List[Item], it: Item) -> str? { if it.n > items.len() { Some(\"many\") } else { None } }\nfn nm(items: List[Item], it: Item) -> str { it.name.as_str() }\nfn wipe(mut l: List[Item]) -> usize {\n    l.clear()\n    1\n}\nfn see(s: str) -> usize { s.len() }\nfn make() -> List[Item] {\n    var l = List[Item].new()\n    l.push(Item { name: \"abc\".to_string(), n: 9 })\n    l.push(Item { name: \"de\".to_string(), n: 0 })\n    l\n}\nfn flag(it: Item) -> str? { if it.n > 5 { Some(\"many\") } else { None } }\nfn put(mut l: List[Item], s: str) -> usize {\n    l.clear()\n    s.len()\n}\nfn f() -> usize {\n    var l = make()\n    match flag(l[0]) {\n        Some(s) => put(mut l, s),\n        None => 0,\n    }\n}\nfn main() {\n    println(\"{f()}\")\n}\n", Illegal, "f"),
        ("nb_f_flag_wiped", "struct Item { name: String, n: usize }\nstruct Pick { a: String?, k: usize }\nfn why(items: List[Item], it: Item) -> str? { if it.n > items.len() { Some(\"many\") } else { None } }\nfn nm(items: List[Item], it: Item) -> str { it.name.as_str() }\nfn wipe(mut l: List[Item]) -> usize {\n    l.clear()\n    1\n}\nfn see(s: str) -> usize { s.len() }\nfn make() -> List[Item] {\n    var l = List[Item].new()\n    l.push(Item { name: \"abc\".to_string(), n: 9 })\n    l.push(Item { name: \"de\".to_string(), n: 0 })\n    l\n}\nfn flag(it: Item) -> str? { if it.n > 5 { Some(\"many\") } else { None } }\nfn put(mut l: List[Item], s: str) -> usize {\n    l.clear()\n    s.len()\n}\nfn f() -> usize {\n    var l = make()\n    match flag(l[0]) {\n        Some(s) => {\n            const n = wipe(mut l)\n            n + see(s)\n        },\n        None => 0,\n    }\n}\nfn main() {\n    println(\"{f()}\")\n}\n", Illegal, "f"),
        ("nb_f_inner_list", "struct Item { name: String, n: usize }\nstruct Pick { a: String?, k: usize }\nfn why(items: List[Item], it: Item) -> str? { if it.n > items.len() { Some(\"many\") } else { None } }\nfn nm(items: List[Item], it: Item) -> str { it.name.as_str() }\nfn wipe(mut l: List[Item]) -> usize {\n    l.clear()\n    1\n}\nfn see(s: str) -> usize { s.len() }\nfn make() -> List[Item] {\n    var l = List[Item].new()\n    l.push(Item { name: \"abc\".to_string(), n: 9 })\n    l.push(Item { name: \"de\".to_string(), n: 0 })\n    l\n}\nfn flag(it: Item) -> str? { if it.n > 5 { Some(\"many\") } else { None } }\nfn put(mut l: List[Item], s: str) -> usize {\n    l.clear()\n    s.len()\n}\nfn f() -> usize {\n    const r = if true {\n        const l = make()\n        match flag(l[0]) {\n            Some(s) => s,\n            None => \"\",\n        }\n    } else { \"\" }\n    see(r)\n}\nfn main() {\n    println(\"{f()}\")\n}\n", IllegalUnbuilt, "f"),
        ("nb_f_let_out_inner", "struct Item { name: String, n: usize }\nstruct Pick { a: String?, k: usize }\nfn why(items: List[Item], it: Item) -> str? { if it.n > items.len() { Some(\"many\") } else { None } }\nfn nm(items: List[Item], it: Item) -> str { it.name.as_str() }\nfn wipe(mut l: List[Item]) -> usize {\n    l.clear()\n    1\n}\nfn see(s: str) -> usize { s.len() }\nfn make() -> List[Item] {\n    var l = List[Item].new()\n    l.push(Item { name: \"abc\".to_string(), n: 9 })\n    l.push(Item { name: \"de\".to_string(), n: 0 })\n    l\n}\nfn flag(it: Item) -> str? { if it.n > 5 { Some(\"many\") } else { None } }\nfn put(mut l: List[Item], s: str) -> usize {\n    l.clear()\n    s.len()\n}\nfn f() -> usize {\n    var n: usize = 0\n    for i in 0..2 {\n        const r = match flag(make()[0]) {\n            Some(s) => s,\n            None => \"\",\n        }\n        n += see(r) + i\n    }\n    n\n}\nfn main() {\n    println(\"{f()}\")\n}\n", IllegalUnbuilt, "f"),
        ("nb_f_pair_wiped", "struct Item { name: String, n: usize }\nstruct Pick { a: String?, k: usize }\nfn why(items: List[Item], it: Item) -> str? { if it.n > items.len() { Some(\"many\") } else { None } }\nfn nm(items: List[Item], it: Item) -> str { it.name.as_str() }\nfn wipe(mut l: List[Item]) -> usize {\n    l.clear()\n    1\n}\nfn see(s: str) -> usize { s.len() }\nfn make() -> List[Item] {\n    var l = List[Item].new()\n    l.push(Item { name: \"abc\".to_string(), n: 9 })\n    l.push(Item { name: \"de\".to_string(), n: 0 })\n    l\n}\nfn flag(it: Item) -> str? { if it.n > 5 { Some(\"many\") } else { None } }\nfn pair(it: Item, s: str) -> (str, usize) { (s, it.n) }\nfn put(mut l: List[Item], s: str) -> usize {\n    l.clear()\n    s.len()\n}\nfn f() -> usize {\n    var l = make()\n    const (s, k) = pair(l[0], l[1].name.as_str())\n    const n = wipe(mut l)\n    n + k + see(s)\n}\nfn main() {\n    println(\"{f()}\")\n}\n", IllegalUnbuilt, "f"),
        ("nb_f_why_out_wiped", "struct Item { name: String, n: usize }\nstruct Pick { a: String?, k: usize }\nfn why(items: List[Item], it: Item) -> str? { if it.n > items.len() { Some(\"many\") } else { None } }\nfn nm(items: List[Item], it: Item) -> str { it.name.as_str() }\nfn wipe(mut l: List[Item]) -> usize {\n    l.clear()\n    1\n}\nfn see(s: str) -> usize { s.len() }\nfn make() -> List[Item] {\n    var l = List[Item].new()\n    l.push(Item { name: \"abc\".to_string(), n: 9 })\n    l.push(Item { name: \"de\".to_string(), n: 0 })\n    l\n}\nfn flag(it: Item) -> str? { if it.n > 5 { Some(\"many\") } else { None } }\nfn put(mut l: List[Item], s: str) -> usize {\n    l.clear()\n    s.len()\n}\nfn f() -> usize {\n    var l = make()\n    const r = match why(l, l[0]) {\n        Some(s) => s,\n        None => return 0,\n    }\n    const n = wipe(mut l)\n    n + see(r)\n}\nfn main() {\n    println(\"{f()}\")\n}\n", IllegalUnbuilt, "f"),
        ("nb_t_flag", "struct Item { name: String, n: usize }\nstruct Pick { a: String?, k: usize }\nfn why(items: List[Item], it: Item) -> str? { if it.n > items.len() { Some(\"many\") } else { None } }\nfn nm(items: List[Item], it: Item) -> str { it.name.as_str() }\nfn wipe(mut l: List[Item]) -> usize {\n    l.clear()\n    1\n}\nfn see(s: str) -> usize { s.len() }\nfn make() -> List[Item] {\n    var l = List[Item].new()\n    l.push(Item { name: \"abc\".to_string(), n: 9 })\n    l.push(Item { name: \"de\".to_string(), n: 0 })\n    l\n}\nfn flag(it: Item) -> str? { if it.n > 5 { Some(\"many\") } else { None } }\nfn put(mut l: List[Item], s: str) -> usize {\n    l.clear()\n    s.len()\n}\nfn f() -> usize {\n    var l = make()\n    const n = match flag(l[0]) {\n        Some(s) => see(s),\n        None => 0,\n    }\n    n + wipe(mut l)\n}\nfn main() {\n    println(\"{f()}\")\n}\n", Legal, "f"),
        ("nb_t_flag_loop_push", "struct Item { name: String, n: usize }\nstruct Pick { a: String?, k: usize }\nfn why(items: List[Item], it: Item) -> str? { if it.n > items.len() { Some(\"many\") } else { None } }\nfn nm(items: List[Item], it: Item) -> str { it.name.as_str() }\nfn wipe(mut l: List[Item]) -> usize {\n    l.clear()\n    1\n}\nfn see(s: str) -> usize { s.len() }\nfn make() -> List[Item] {\n    var l = List[Item].new()\n    l.push(Item { name: \"abc\".to_string(), n: 9 })\n    l.push(Item { name: \"de\".to_string(), n: 0 })\n    l\n}\nfn flag(it: Item) -> str? { if it.n > 5 { Some(\"many\") } else { None } }\nfn put(mut l: List[Item], s: str) -> usize {\n    l.clear()\n    s.len()\n}\nfn f() -> usize {\n    const l = make()\n    var out = List[String].new()\n    for it in l {\n        match flag(it) {\n            Some(s) => out.push(\"{it.name} {s}\"),\n            None => out.push(it.name.clone()),\n        }\n    }\n    out.len()\n}\nfn main() {\n    println(\"{f()}\")\n}\n", Legal, "f"),
        ("nb_t_flag_out", "struct Item { name: String, n: usize }\nstruct Pick { a: String?, k: usize }\nfn why(items: List[Item], it: Item) -> str? { if it.n > items.len() { Some(\"many\") } else { None } }\nfn nm(items: List[Item], it: Item) -> str { it.name.as_str() }\nfn wipe(mut l: List[Item]) -> usize {\n    l.clear()\n    1\n}\nfn see(s: str) -> usize { s.len() }\nfn make() -> List[Item] {\n    var l = List[Item].new()\n    l.push(Item { name: \"abc\".to_string(), n: 9 })\n    l.push(Item { name: \"de\".to_string(), n: 0 })\n    l\n}\nfn flag(it: Item) -> str? { if it.n > 5 { Some(\"many\") } else { None } }\nfn put(mut l: List[Item], s: str) -> usize {\n    l.clear()\n    s.len()\n}\nfn f() -> usize {\n    var l = make()\n    const r = match flag(l[0]) {\n        Some(s) => s,\n        None => return 0,\n    }\n    const n = see(r)\n    n + wipe(mut l)\n}\nfn main() {\n    println(\"{f()}\")\n}\n", Legal, "f"),
        ("nb_t_pair", "struct Item { name: String, n: usize }\nstruct Pick { a: String?, k: usize }\nfn why(items: List[Item], it: Item) -> str? { if it.n > items.len() { Some(\"many\") } else { None } }\nfn nm(items: List[Item], it: Item) -> str { it.name.as_str() }\nfn wipe(mut l: List[Item]) -> usize {\n    l.clear()\n    1\n}\nfn see(s: str) -> usize { s.len() }\nfn make() -> List[Item] {\n    var l = List[Item].new()\n    l.push(Item { name: \"abc\".to_string(), n: 9 })\n    l.push(Item { name: \"de\".to_string(), n: 0 })\n    l\n}\nfn flag(it: Item) -> str? { if it.n > 5 { Some(\"many\") } else { None } }\nfn pair(it: Item, s: str) -> (str, usize) { (s, it.n) }\nfn put(mut l: List[Item], s: str) -> usize {\n    l.clear()\n    s.len()\n}\nfn f() -> usize {\n    var l = make()\n    const (s, k) = pair(l[0], l[1].name.as_str())\n    const n = k + see(s)\n    n + wipe(mut l)\n}\nfn main() {\n    println(\"{f()}\")\n}\n", LegalPending, "f"),
        ("nb_t_twice", "struct Item { name: String, n: usize }\nstruct Pick { a: String?, k: usize }\nfn why(items: List[Item], it: Item) -> str? { if it.n > items.len() { Some(\"many\") } else { None } }\nfn nm(items: List[Item], it: Item) -> str { it.name.as_str() }\nfn wipe(mut l: List[Item]) -> usize {\n    l.clear()\n    1\n}\nfn see(s: str) -> usize { s.len() }\nfn make() -> List[Item] {\n    var l = List[Item].new()\n    l.push(Item { name: \"abc\".to_string(), n: 9 })\n    l.push(Item { name: \"de\".to_string(), n: 0 })\n    l\n}\nfn flag(it: Item) -> str? { if it.n > 5 { Some(\"many\") } else { None } }\nfn put(mut l: List[Item], s: str) -> usize {\n    l.clear()\n    s.len()\n}\nfn f() -> usize {\n    const l = make()\n    const r = match flag(l[0]) {\n        Some(s) => s,\n        None => return 0,\n    }\n    const q = r\n    see(q) + see(r)\n}\nfn main() {\n    println(\"{f()}\")\n}\n", Legal, "f"),
        ("na_t_elem_index", "struct Item { name: String, n: usize }\nstruct Pick { a: String?, k: usize }\nfn why(items: List[Item], it: Item) -> str? { if it.n > items.len() { Some(\"many\") } else { None } }\nfn nm(items: List[Item], it: Item) -> str { it.name.as_str() }\nfn wipe(mut l: List[Item]) -> usize {\n    l.clear()\n    1\n}\nfn see(s: str) -> usize { s.len() }\nfn make() -> List[Item] {\n    var l = List[Item].new()\n    l.push(Item { name: \"abc\".to_string(), n: 9 })\n    l.push(Item { name: \"de\".to_string(), n: 0 })\n    l\n}\nfn f() -> usize {\n    var l = make()\n    const n = see(nm(l, l[1]))\n    n + wipe(mut l)\n}\nfn main() {\n    println(\"{f()}\")\n}\n", Legal, "f"),
        ("na_t_elem_opt", "struct Item { name: String, n: usize }\nstruct Pick { a: String?, k: usize }\nfn why(items: List[Item], it: Item) -> str? { if it.n > items.len() { Some(\"many\") } else { None } }\nfn nm(items: List[Item], it: Item) -> str { it.name.as_str() }\nfn wipe(mut l: List[Item]) -> usize {\n    l.clear()\n    1\n}\nfn see(s: str) -> usize { s.len() }\nfn make() -> List[Item] {\n    var l = List[Item].new()\n    l.push(Item { name: \"abc\".to_string(), n: 9 })\n    l.push(Item { name: \"de\".to_string(), n: 0 })\n    l\n}\nfn f() -> usize {\n    const l = make()\n    var n: usize = 0\n    for it in l {\n        match why(l, it) {\n            Some(s) => { n += see(s) },\n            None => { n += 100 },\n        }\n    }\n    n\n}\nfn main() {\n    println(\"{f()}\")\n}\n", Legal, "f"),
        ("na_t_elem_text", "struct Item { name: String, n: usize }\nstruct Pick { a: String?, k: usize }\nfn why(items: List[Item], it: Item) -> str? { if it.n > items.len() { Some(\"many\") } else { None } }\nfn nm(items: List[Item], it: Item) -> str { it.name.as_str() }\nfn wipe(mut l: List[Item]) -> usize {\n    l.clear()\n    1\n}\nfn see(s: str) -> usize { s.len() }\nfn make() -> List[Item] {\n    var l = List[Item].new()\n    l.push(Item { name: \"abc\".to_string(), n: 9 })\n    l.push(Item { name: \"de\".to_string(), n: 0 })\n    l\n}\nfn f() -> usize {\n    const l = make()\n    var n: usize = 0\n    for it in l {\n        n += see(nm(l, it))\n    }\n    n\n}\nfn main() {\n    println(\"{f()}\")\n}\n", Legal, "f"),
        ("na_t_opt_name", "struct Item { name: String, n: usize }\nstruct Pick { a: String?, k: usize }\nfn why(items: List[Item], it: Item) -> str? { if it.n > items.len() { Some(\"many\") } else { None } }\nfn nm(items: List[Item], it: Item) -> str { it.name.as_str() }\nfn wipe(mut l: List[Item]) -> usize {\n    l.clear()\n    1\n}\nfn see(s: str) -> usize { s.len() }\nfn make() -> List[Item] {\n    var l = List[Item].new()\n    l.push(Item { name: \"abc\".to_string(), n: 9 })\n    l.push(Item { name: \"de\".to_string(), n: 0 })\n    l\n}\nfn of(it: Item) -> str? { if it.n > 5 { Some(it.name.as_str()) } else { None } }\nfn f() -> usize {\n    const l = make()\n    match of(l[0]) {\n        Some(s) => see(s),\n        None => 0,\n    }\n}\nfn main() {\n    println(\"{f()}\")\n}\n", LegalPending, "f"),
        ("na_t_opt_out", "struct Item { name: String, n: usize }\nstruct Pick { a: String?, k: usize }\nfn why(items: List[Item], it: Item) -> str? { if it.n > items.len() { Some(\"many\") } else { None } }\nfn nm(items: List[Item], it: Item) -> str { it.name.as_str() }\nfn wipe(mut l: List[Item]) -> usize {\n    l.clear()\n    1\n}\nfn see(s: str) -> usize { s.len() }\nfn make() -> List[Item] {\n    var l = List[Item].new()\n    l.push(Item { name: \"abc\".to_string(), n: 9 })\n    l.push(Item { name: \"de\".to_string(), n: 0 })\n    l\n}\nfn of(it: Item) -> str? { if it.n > 5 { Some(it.name.as_str()) } else { None } }\nfn f() -> usize {\n    const l = make()\n    const r = match of(l[0]) {\n        Some(s) => s,\n        None => return 0,\n    }\n    see(r) + l.len()\n}\nfn main() {\n    println(\"{f()}\")\n}\n", LegalPending, "f"),
        ("na_t_opt_then_wipe", "struct Item { name: String, n: usize }\nstruct Pick { a: String?, k: usize }\nfn why(items: List[Item], it: Item) -> str? { if it.n > items.len() { Some(\"many\") } else { None } }\nfn nm(items: List[Item], it: Item) -> str { it.name.as_str() }\nfn wipe(mut l: List[Item]) -> usize {\n    l.clear()\n    1\n}\nfn see(s: str) -> usize { s.len() }\nfn make() -> List[Item] {\n    var l = List[Item].new()\n    l.push(Item { name: \"abc\".to_string(), n: 9 })\n    l.push(Item { name: \"de\".to_string(), n: 0 })\n    l\n}\nfn of(it: Item) -> str? { if it.n > 5 { Some(it.name.as_str()) } else { None } }\nfn f() -> usize {\n    var l = make()\n    const n = match of(l[0]) {\n        Some(s) => see(s),\n        None => 0,\n    }\n    n + wipe(mut l)\n}\nfn main() {\n    println(\"{f()}\")\n}\n", LegalPending, "f"),
    ]);
}

/// A scoped result taken with a text literal as the fallback is read through
/// the result's binding. Any other fallback stays refused: the checkers do
/// not keep its text borrowed.
#[test]
fn scoped_result_taken_with_a_static_fallback() {
    pins(&[
        ("sf_f_or_named_wiped", "fn see(s: str) -> usize { s.len() }\nfn head(s: str) -> str? { if s.len() > 3 { Some(s[0..3]) } else { None } }\nfn wipe(mut s: String) -> usize {\n    s.clear()\n    s.push_str(\"zzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzz\")\n    s.len()\n}\nfn both(mut s: String, v: str) -> usize {\n    s.clear()\n    v.len()\n}\nfn f() -> usize {\n    var t = \"abcdef\".to_string()\n    const v = head(t.as_str()).unwrap_or(\"\")\n    const n = wipe(mut t)\n    n + see(v)\n}\nfn main() {\n    println(\"{f()}\")\n}\n", IllegalUnbuilt, "f"),
        ("sf_f_or_fallback_wiped", "fn see(s: str) -> usize { s.len() }\nfn head(s: str) -> str? { if s.len() > 3 { Some(s[0..3]) } else { None } }\nfn wipe(mut s: String) -> usize {\n    s.clear()\n    s.push_str(\"zzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzz\")\n    s.len()\n}\nfn both(mut s: String, v: str) -> usize {\n    s.clear()\n    v.len()\n}\nfn f() -> usize {\n    var t = \"abcdef\".to_string()\n    var u = \"none\".to_string()\n    const v = head(t.as_str()).unwrap_or(u.as_str())\n    const n = wipe(mut u)\n    n + see(v)\n}\nfn main() {\n    println(\"{f()}\")\n}\n", IllegalUnbuiltHole, "f"),
        ("sf_f_or_fallback_moves", "fn see(s: str) -> usize { s.len() }\nfn head(s: str) -> str? { if s.len() > 3 { Some(s[0..3]) } else { None } }\nfn wipe(mut s: String) -> usize {\n    s.clear()\n    s.push_str(\"zzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzz\")\n    s.len()\n}\nfn both(mut s: String, v: str) -> usize {\n    s.clear()\n    v.len()\n}\nfn f() -> usize {\n    var t = \"abcdef\".to_string()\n    const u = \"none\".to_string()\n    const v = head(t.as_str()).unwrap_or(u.as_str())\n    const w = take u\n    w.len() + see(v)\n}\nfn main() {\n    println(\"{f()}\")\n}\n", IllegalUnbuiltHole, "f"),
        ("sf_f_or_fallback_used_wiped", "fn see(s: str) -> usize { s.len() }\nfn head(s: str) -> str? { if s.len() > 3 { Some(s[0..3]) } else { None } }\nfn wipe(mut s: String) -> usize {\n    s.clear()\n    s.push_str(\"zzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzz\")\n    s.len()\n}\nfn both(mut s: String, v: str) -> usize {\n    s.clear()\n    v.len()\n}\nfn f() -> usize {\n    var t = \"ab\".to_string()\n    var u = \"none\".to_string()\n    const v = head(t.as_str()).unwrap_or(u.as_str())\n    const n = wipe(mut u)\n    println(\"{v}\")\n    n + see(v)\n}\nfn main() {\n    println(\"{f()}\")\n}\n", IllegalUnbuiltHole, "f"),
        ("sf_f_or_fallback_used_moved", "fn see(s: str) -> usize { s.len() }\nfn head(s: str) -> str? { if s.len() > 3 { Some(s[0..3]) } else { None } }\nfn wipe(mut s: String) -> usize {\n    s.clear()\n    s.push_str(\"zzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzz\")\n    s.len()\n}\nfn both(mut s: String, v: str) -> usize {\n    s.clear()\n    v.len()\n}\nfn drop_it(take s: String) {\n    println(\"{s.len()}\")\n}\nfn f() -> usize {\n    var t = \"ab\".to_string()\n    const u = \"none\".to_string()\n    const v = head(t.as_str()).unwrap_or(u.as_str())\n    drop_it(take u)\n    println(\"{v}\")\n    see(v)\n}\nfn main() {\n    println(\"{f()}\")\n}\n", IllegalUnbuiltHole, "f"),
        ("sf_t_or_static", "fn see(s: str) -> usize { s.len() }\nfn head(s: str) -> str? { if s.len() > 3 { Some(s[0..3]) } else { None } }\nfn wipe(mut s: String) -> usize {\n    s.clear()\n    s.push_str(\"zzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzz\")\n    s.len()\n}\nfn both(mut s: String, v: str) -> usize {\n    s.clear()\n    v.len()\n}\nfn f() -> usize {\n    var t = \"abcdef\".to_string()\n    see(head(t.as_str()).unwrap_or(\"\"))\n}\nfn main() {\n    println(\"{f()}\")\n}\n", Legal, "f"),
        ("sf_t_or_then_wipe", "fn see(s: str) -> usize { s.len() }\nfn head(s: str) -> str? { if s.len() > 3 { Some(s[0..3]) } else { None } }\nfn wipe(mut s: String) -> usize {\n    s.clear()\n    s.push_str(\"zzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzz\")\n    s.len()\n}\nfn both(mut s: String, v: str) -> usize {\n    s.clear()\n    v.len()\n}\nfn f() -> usize {\n    var t = \"abcdef\".to_string()\n    const n = see(head(t.as_str()).unwrap_or(\"none\"))\n    n + wipe(mut t)\n}\nfn main() {\n    println(\"{f()}\")\n}\n", Legal, "f"),
        ("sf_t_or_none", "fn see(s: str) -> usize { s.len() }\nfn head(s: str) -> str? { if s.len() > 3 { Some(s[0..3]) } else { None } }\nfn wipe(mut s: String) -> usize {\n    s.clear()\n    s.push_str(\"zzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzz\")\n    s.len()\n}\nfn both(mut s: String, v: str) -> usize {\n    s.clear()\n    v.len()\n}\nfn f() -> usize {\n    const t = \"ab\".to_string()\n    see(head(t.as_str()).unwrap_or(\"none\"))\n}\nfn main() {\n    println(\"{f()}\")\n}\n", Legal, "f"),
        ("sf_f_named_written", "fn see(s: str) -> usize { s.len() }\nfn head(s: str) -> str? { if s.len() > 3 { Some(s[0..3]) } else { None } }\nfn wipe(mut s: String) -> usize {\n    s.clear()\n    s.push_str(\"zzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzz\")\n    s.len()\n}\nfn both(mut s: String, v: str) -> usize {\n    s.clear()\n    v.len()\n}\nfn f() -> usize {\n    var m = Map[usize, usize].new()\n    m.insert(1, 7)\n    const r = m.get(1)\n    m.insert(2, 9)\n    const Some(v) = r else { return 1 }\n    v + 0\n}\nfn main() {\n    println(\"{f()}\")\n}\n", IllegalUnbuilt, "f"),
        ("sf_f_named_moved", "fn see(s: str) -> usize { s.len() }\nfn head(s: str) -> str? { if s.len() > 3 { Some(s[0..3]) } else { None } }\nfn wipe(mut s: String) -> usize {\n    s.clear()\n    s.push_str(\"zzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzz\")\n    s.len()\n}\nfn both(mut s: String, v: str) -> usize {\n    s.clear()\n    v.len()\n}\nfn f() -> usize {\n    var m = Map[usize, usize].new()\n    m.insert(1, 7)\n    const r = m.get(1)\n    const k = take m\n    const Some(v) = r else { return 1 }\n    v + k.len()\n}\nfn main() {\n    println(\"{f()}\")\n}\n", IllegalUnbuilt, "f"),
        ("sf_f_named_loop_written", "fn see(s: str) -> usize { s.len() }\nfn head(s: str) -> str? { if s.len() > 3 { Some(s[0..3]) } else { None } }\nfn wipe(mut s: String) -> usize {\n    s.clear()\n    s.push_str(\"zzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzz\")\n    s.len()\n}\nfn both(mut s: String, v: str) -> usize {\n    s.clear()\n    v.len()\n}\nfn f() -> usize {\n    var m = Map[usize, usize].new()\n    m.insert(1, 7)\n    var n: usize = 0\n    for i in 0..3 {\n        const r = m.get(1)\n        m.insert(i + 5, 9)\n        const Some(v) = r else { return 99 }\n        n += v\n    }\n    n\n}\nfn main() {\n    println(\"{f()}\")\n}\n", IllegalUnbuilt, "f"),
        ("sf_f_named_text_wiped", "fn see(s: str) -> usize { s.len() }\nfn head(s: str) -> str? { if s.len() > 3 { Some(s[0..3]) } else { None } }\nfn wipe(mut s: String) -> usize {\n    s.clear()\n    s.push_str(\"zzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzz\")\n    s.len()\n}\nfn both(mut s: String, v: str) -> usize {\n    s.clear()\n    v.len()\n}\nfn f() -> usize {\n    var t = \"abcdef\".to_string()\n    const r = head(t.as_str())\n    const n = wipe(mut t)\n    const Some(v) = r else { return 1 }\n    n + see(v)\n}\nfn main() {\n    println(\"{f()}\")\n}\n", IllegalUnbuilt, "f"),
        ("sf_t_named_tested", "fn see(s: str) -> usize { s.len() }\nfn head(s: str) -> str? { if s.len() > 3 { Some(s[0..3]) } else { None } }\nfn wipe(mut s: String) -> usize {\n    s.clear()\n    s.push_str(\"zzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzz\")\n    s.len()\n}\nfn both(mut s: String, v: str) -> usize {\n    s.clear()\n    v.len()\n}\nfn f() -> usize {\n    var m = Map[usize, usize].new()\n    m.insert(1, 7)\n    const r = m.get(1)\n    if r is None { return 0 }\n    const Some(v) = r else { return 1 }\n    v + 0\n}\nfn main() {\n    println(\"{f()}\")\n}\n", LegalPending, "f"),
        ("sf_t_named_then_write", "fn see(s: str) -> usize { s.len() }\nfn head(s: str) -> str? { if s.len() > 3 { Some(s[0..3]) } else { None } }\nfn wipe(mut s: String) -> usize {\n    s.clear()\n    s.push_str(\"zzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzz\")\n    s.len()\n}\nfn both(mut s: String, v: str) -> usize {\n    s.clear()\n    v.len()\n}\nfn f() -> usize {\n    var m = Map[usize, usize].new()\n    m.insert(1, 7)\n    const r = m.get(1)\n    const n = if r is None { 0 } else { 5 }\n    m.insert(2, 9)\n    n + m.len()\n}\nfn main() {\n    println(\"{f()}\")\n}\n", LegalPending, "f"),
        ("sf_t_named_in_loop", "fn see(s: str) -> usize { s.len() }\nfn head(s: str) -> str? { if s.len() > 3 { Some(s[0..3]) } else { None } }\nfn wipe(mut s: String) -> usize {\n    s.clear()\n    s.push_str(\"zzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzz\")\n    s.len()\n}\nfn both(mut s: String, v: str) -> usize {\n    s.clear()\n    v.len()\n}\nfn f() -> usize {\n    var m = Map[usize, usize].new()\n    m.insert(1, 7)\n    var n: usize = 0\n    for i in 0..3 {\n        const r = m.get(i)\n        if r is None { continue }\n        const Some(v) = r else { return 99 }\n        n += v\n    }\n    n\n}\nfn main() {\n    println(\"{f()}\")\n}\n", LegalPending, "f"),
    ]);
}
