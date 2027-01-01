//! Stores into a field of a local another field of which was moved
//! (oc_store.settle_stores): only a move of a value the field is in stops
//! the store ([own.init]).
use super::check;

const TYPES: &str = "struct Pair { a: String, b: String }\nstruct Deep { p: Pair, c: String }\nfn pair() -> Pair { Pair { a: \"a\".to_string(), b: \"b\".to_string() } }\nfn eat(take s: String) { println(s) }\nfn eatp(take p: Pair) { println(p.a) }\n";

fn last(name: &str, rest: &str) -> String {
    let (_, text) = check(name, &format!("{TYPES}{rest}"));
    text.trim_end().lines().last().unwrap_or_default().to_string()
}

#[test]
fn a_field_may_be_stored_after_its_sibling_is_moved() {
    for (name, rest) in [
        ("sib_good", "fn main() {\n    var p = pair()\n    eat(take p.a)\n    p.b = \"x\".to_string()\n    println(p.b)\n}\n"),
        ("sib_deep_good", "fn main() {\n    var d = Deep { p: pair(), c: \"c\".to_string() }\n    eatp(take d.p)\n    d.c = \"x\".to_string()\n    println(d.c)\n}\n"),
        ("sib_both_good", "fn main() {\n    var p = pair()\n    eat(take p.a)\n    eat(take p.b)\n    p.b = \"x\".to_string()\n    p.a = \"y\".to_string()\n    println(\"{p.a} {p.b}\")\n}\n"),
        ("sib_only_good", "struct One { a: String }\nfn main() {\n    var o = One { a: \"a\".to_string() }\n    eat(take o.a)\n    o.a = \"x\".to_string()\n    println(o.a)\n}\n"),
    ] {
        let line = last(name, rest);
        assert!(line.starts_with("GATE3\taccept"), "{name}: {line}");
    }
}

#[test]
fn a_store_needs_the_values_it_is_in() {
    for (name, rest, code) in [
        ("sib_whole_bad", "fn main() {\n    var p = pair()\n    eatp(take p)\n    p.b = \"x\".to_string()\n}\n", "E0505"),
        ("sib_branch_bad", "fn f(c: bool) {\n    var p = pair()\n    if c { eatp(take p) }\n    p.b = \"x\".to_string()\n}\nfn main() { f(true) }\n", "E0505"),
        ("sib_loop_bad", "fn main() {\n    var p = pair()\n    for i in 0..2 {\n        p.b = \"x\".to_string()\n        eatp(take p)\n    }\n}\n", "E0505"),
        ("sib_parent_bad", "fn main() {\n    var d = Deep { p: pair(), c: \"c\".to_string() }\n    eatp(take d.p)\n    d.p.b = \"x\".to_string()\n}\n", "E0505"),
        ("sib_read_bad", "fn main() {\n    var p = pair()\n    eat(take p.a)\n    p.b = \"x\".to_string()\n    println(p.a)\n}\n", "E0505"),
        ("sib_unset_bad", "fn main() {\n    var p: Pair\n    p.b = \"x\".to_string()\n}\n", "E0510"),
        ("sib_only_bad", "struct One { a: String }\nfn eato(take o: One) { println(o.a) }\nfn main() {\n    var o = One { a: \"a\".to_string() }\n    eato(take o)\n    o.a = \"x\".to_string()\n}\n", "E0505"),
    ] {
        let line = last(name, rest);
        assert!(line.starts_with("GATE3\treject") && line.ends_with(code), "{name}: {line}");
    }
}

/// A local may be moved whole elsewhere, as long as it holds all its
/// values at the store.
#[test]
fn a_whole_move_after_the_store_does_not_stop_it() {
    for (name, rest) in [
        ("sib_put_back_good", "fn main() {\n    var p = pair()\n    eat(take p.a)\n    p.a = \"y\".to_string()\n    p.b = \"x\".to_string()\n    eatp(take p)\n}\n"),
        ("sib_part_later_good", "fn main() {\n    var p = pair()\n    p.b = \"x\".to_string()\n    eat(take p.a)\n    p = pair()\n    eatp(take p)\n}\n"),
    ] {
        let line = last(name, rest);
        assert!(line.starts_with("GATE3\taccept"), "{name}: {line}");
    }
}

/// The graph cannot tell a local moved whole on one path from one moved in
/// part on another, so where the local may lack a value at the store the
/// program is refused, valid or not.
#[test]
fn a_store_after_both_kinds_of_move_is_refused() {
    for (name, rest) in [
        ("sib_mixed_bad", "fn f(c: bool) {\n    var p = pair()\n    if c { eatp(take p) } else { eat(take p.a) }\n    p.b = \"x\".to_string()\n}\nfn main() { f(true) }\n"),
        ("sib_restored_good", "fn main() {\n    var p = pair()\n    eat(take p.a)\n    p.b = \"x\".to_string()\n    p.a = \"y\".to_string()\n    eatp(take p)\n}\n"),
    ] {
        let line = last(name, rest);
        assert!(line.starts_with("GATE3\trefused\toc: a store into a part of a local moved both"), "{name}: {line}");
    }
}
