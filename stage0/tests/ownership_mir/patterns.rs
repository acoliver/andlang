//! Destructuring a place the function owns (oc_cond.split_scrutinee): each
//! binding moves its own part and the rest stays ([own.move]).
use super::{check, oc, verdict};

const TYPES: &str = "struct S { a: String, b: String }\nstruct T { s: S, n: i64, c: String }\nstruct G { a: String, b: String }\nimpl Drop for G { fn drop(mut self) { println(\"g\") } }\nfn see(s: String) { println(s) }\nfn eat(take s: String) { println(s) }\nfn whole(p: S) { println(p.a) }\n";

fn program(body: &str) -> String {
    format!("{TYPES}{body}\nfn main() {{}}\n")
}

/// Each program is decided as `check` decides it.
#[test]
fn destructured_place_pairs() {
    for (name, body) in [
        ("split_rest_good", "fn f(take p: S) {\n    const S { a, .. } = p\n    see(p.b)\n    see(a)\n}"),
        ("split_part_bad", "fn f(take p: S) {\n    const S { a, .. } = p\n    see(p.a)\n    see(a)\n}"),
        ("split_whole_bad", "fn f(take p: S) {\n    const S { a, .. } = p\n    see(a)\n    whole(p)\n}"),
        ("split_take_bad", "fn f(take p: S) {\n    const S { a, .. } = take p\n    see(p.b)\n    see(a)\n}"),
        ("split_twice_good", "fn f(take p: S) {\n    const S { a, .. } = p\n    const S { b, .. } = p\n    see(a)\n    see(b)\n}"),
        ("split_twice_bad", "fn f(take p: S) {\n    const S { a, .. } = p\n    const S { a: c, .. } = p\n    see(a)\n    see(c)\n}"),
        ("split_after_move_good", "fn f(take p: S) {\n    eat(take p.b)\n    const S { a, .. } = p\n    see(a)\n}"),
        ("split_nested_good", "fn f(take p: T) {\n    const T { s: S { a, .. }, n, .. } = p\n    see(p.s.b)\n    see(p.c)\n    see(a)\n    println(\"{n} {p.n}\")\n}"),
        ("split_lent_rest_good", "fn f(take p: S) {\n    const v = p.b.as_str()\n    const S { a, .. } = p\n    eat(take a)\n    println(v)\n}"),
        ("split_tuple_good", "fn f(take p: (String, String)) {\n    const (a, _) = p\n    see(p.1)\n    see(a)\n}"),
        ("split_loop_bad", "fn f(take p: S) {\n    for i in 0..2 {\n        const S { a, .. } = p\n        see(a)\n    }\n}"),
        ("split_branch_bad", "fn f(take p: S, c: bool) {\n    if c {\n        const S { a, .. } = p\n        see(a)\n    }\n    see(p.a)\n}"),
        ("split_drop_bad", "fn f(take p: G) {\n    const G { a, .. } = p\n    see(a)\n}"),
        ("split_else_good", "fn f(take p: (String?, String)) {\n    const (Some(a), _) = p else { see(p.1)\n    return }\n    see(p.1)\n    see(a)\n}"),
        ("split_else_bad", "fn see_opt(o: String?) {}\nfn f(take o: String?) {\n    const Some(a) = o else { return }\n    see(a)\n    see_opt(o)\n}"),
    ] {
        let out = oc(name, &program(body));
        let want = if name.ends_with("_bad") { "false" } else { "true" };
        assert_eq!(verdict(&out), want, "{name}: {}", String::from_utf8_lossy(&out.stderr));
        assert_eq!(check(name).status.success(), want == "true", "{name}: check disagrees");
    }
}

/// `check` misses a destructuring that moves a part still borrowed (issue
/// #313). The graph rejects each.
#[test]
fn a_borrowed_part_destructured_is_rejected() {
    for (name, body) in [
        ("split_lent_bad", "fn f(take p: S) {\n    ref r = p.a\n    const S { a, .. } = p\n    eat(take a)\n    println(r)\n}"),
        ("split_lent_tuple_bad", "fn f(take p: (String, String)) {\n    ref r = p.0\n    const (a, _) = p\n    eat(take a)\n    println(r)\n}"),
        ("split_lent_view_bad", "fn f(take p: S) {\n    const v = p.a.as_str()\n    const S { a, .. } = p\n    eat(take a)\n    println(v)\n}"),
    ] {
        let out = oc(name, &program(body));
        assert_eq!(verdict(&out), "false", "{name}: {}", String::from_utf8_lossy(&out.stderr));
    }
}
