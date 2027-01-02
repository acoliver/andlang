//! Borrow lifetimes and temporary destruction at closure calls.
use super::{check, drops};

#[test]
fn a_closure_slice_borrows_its_argument_until_last_use() {
    let original = include_str!("../../../tests/run/closure/slice_result.and");
    let mutable = original.replace("const w =", "var w =");
    let write = "    w.a = [4, 3, 2, 1]\n";
    let after = mutable.replace("    const u =", &format!("{write}    const u ="));
    assert!(after.contains(write));
    for (name, source) in [("slice_original", original), ("slice_after", after.as_str())] {
        let (code, text) = check(name, source);
        assert_eq!(code, Some(0), "{name}: {text}");
        assert!(text.lines().last().unwrap_or_default().starts_with("GATE3\taccept\t"), "{name}: {text}");
    }
    let conflict = mutable.replacen("    println", &format!("{write}    println"), 1);
    let alias =
        conflict.replace("    w.a =", "    const other = t\n    w.a =").replace("t.len()", "other.len()");
    for (name, source, line) in [("slice_live", conflict, 12), ("slice_alias", alias, 13)] {
        let (code, text) = check(name, &source);
        assert_eq!(code, Some(1), "{name}: {text}");
        let last = text.lines().last().unwrap_or_default();
        assert!(
            last.starts_with("GATE3\treject\tPC ") && last.ends_with(&format!(":{line}:11\tE0603")),
            "{text}"
        );
    }
}

#[test]
fn moving_a_noncopy_field_conflicts_with_the_slice() {
    let source = r#"struct Wrap { a: [String; 2] }
fn consume(take xs: [String; 2]) {}
fn main() {
    const w = Wrap { a: ["abc".to_string(), "a string long enough to need heap storage".to_string()] }
    const tail = (x: Wrap) => x.a[1..]
    const t = tail(w)
    consume(take w.a)
    println("{t[0].len()}")
}
"#;
    let (code, text) = check("slice_projected_move", source);
    assert_eq!(code, Some(1), "{text}");
    let last = text.lines().last().unwrap_or_default();
    assert!(last.starts_with("GATE3\treject\tPC ") && last.ends_with(":7:5\tE0603"), "{text}");
    let after = source.replace(
        "    consume(take w.a)\n    println(\"{t[0].len()}\")",
        "    println(\"{t[0].len()}\")\n    consume(take w.a)",
    );
    let (code, text) = check("slice_projected_after", &after);
    assert_eq!(code, Some(0), "{text}");
}

#[test]
fn a_closure_slice_cannot_escape_its_owner_or_skip_a_conflict() {
    let source = r#"struct Wrap { a: [i32; 4] }
fn offset() -> usize { 1 }
fn main() {
    const tail = (x: Wrap) => x.a[1..]
    var w = Wrap { a: [1, 2, 3, 4] }
    BODY
}
"#;
    let cases = [
        ("temporary", "const v = tail(Wrap { a: [1, 2, 3, 4] })\n    println(\"{v.len()}\")"),
        ("inner", "const v = { const z = Wrap { a: [1, 2, 3, 4] }; tail(z) }\n    println(\"{v.len()}\")"),
        ("discard", "const gone = take w\n    const _ = tail(w)"),
        ("computed", "const v = tail(w)\n    w.a = [4, 3, 2, 1]\n    println(\"{v.len()}\")"),
    ];
    for (name, body) in cases {
        let mut program = source.replace("BODY", body);
        if name == "computed" {
            program = program.replace("x.a[1..]", "x.a[offset()..]");
        }
        let (code, text) = check(&format!("closure_slice_{name}"), &program);
        let last = text.lines().last().unwrap_or_default();
        let refused = code == Some(3) && last.starts_with("GATE3\trefused\t");
        let rejected = code == Some(1) && last.starts_with("GATE3\treject\tPC ");
        assert!(refused || rejected, "{name}: {text}");
    }
}

#[test]
fn a_closure_call_destroys_its_borrowed_computed_string_temporary() {
    let source = r#"fn probe(c: bool) -> usize {
    const size = (s: String) => s.len()
    size(if c { "first".to_string() } else { "second".to_string() })
}
fn main() {}
"#;
    let (code, text) = drops("closure-computed-borrow", source);
    assert_eq!(code, Some(0), "{text}");
    assert_eq!(
        text,
        "TEMPS\t1 same\t0 graph-only\t0 core-only\nDROPS\t0 same\t0 graph-only\t0 core-only\t0 skipped\n"
    );
}

#[test]
fn a_closure_call_borrows_a_place_that_survives_for_reuse() {
    let source = r#"fn probe(take value: String) -> usize {
    const size = (s: String) => s.len()
    const first = size(value)
    first + value.len()
}
fn main() {}
"#;
    let (code, text) = drops("closure-place-borrow", source);
    assert_eq!(code, Some(0), "{text}");
    assert_eq!(
        text,
        "TEMPS\t0 same\t0 graph-only\t0 core-only\nDROPS\t1 same\t0 graph-only\t0 core-only\t0 skipped\n"
    );
}

#[test]
fn a_later_question_mark_can_jump_before_the_closure_runs() {
    let source = r#"fn probe(take s: String, y: usize?) -> usize? {
    const size = (x: String, n: usize) => x.len() + n
    const a = size(take s, y?)
    Some(a)
}
fn main() {}
"#;
    let (code, text) = drops("closure-take-question", source);
    assert_eq!(code, Some(0), "{text}");
    assert_eq!(
        text,
        "TEMPS\t2 same\t0 graph-only\t0 core-only\nDROPS\t0 same\t0 graph-only\t0 core-only\t0 skipped\n"
    );
}

#[test]
fn a_conditional_closure_operand_has_one_producer_on_each_exit() {
    let source = r#"fn make() -> String { "hi".to_string() }
fn probe(c: bool, y: usize?) -> usize? {
    const f = (x: String, n: usize) => x.len() + n
    const a = f(if c { make() } else { make() }, y?)
    Some(a)
}
fn main() {}
"#;
    let (code, text) = drops("closure-choice-question", source);
    assert_eq!(code, Some(0), "{text}");
    assert_eq!(
        text,
        "TEMPS\t2 same\t0 graph-only\t0 core-only\nDROPS\t0 same\t0 graph-only\t0 core-only\t0 skipped\n"
    );
}

#[test]
fn a_closure_operand_survives_until_the_enclosing_named_call_ends() {
    let source = r#"fn add(a: usize, b: usize) -> usize { a + b }
fn probe(take s: String, y: usize?) -> usize? {
    const size = (x: String) => x.len()
    const a = add(size(take s), y?)
    Some(a)
}
fn main() {}
"#;
    let (code, text) = drops("closure-in-named-call", source);
    assert_eq!(code, Some(0), "{text}");
    assert_eq!(
        text,
        "TEMPS\t2 same\t0 graph-only\t0 core-only\nDROPS\t0 same\t0 graph-only\t0 core-only\t0 skipped\n"
    );
}

#[test]
fn a_closure_statement_drops_the_projected_owner_and_unused_result() {
    let source = r#"struct Pair { v: String, w: String }
fn pair() -> Pair { Pair { v: make(), w: make() } }
fn make() -> String { "hi".to_string() }
fn main() {
    const f = (s: String) => make()
    f(pair().v);
}
"#;
    let (code, text) = drops("closure-projection-result", source);
    assert_eq!(code, Some(0), "{text}");
    assert_eq!(
        text,
        "TEMPS\t2 same\t0 graph-only\t0 core-only\nDROPS\t0 same\t0 graph-only\t0 core-only\t0 skipped\n"
    );
}

#[test]
fn a_discarded_closure_result_retires_before_both_borrowed_arguments() {
    let source = r#"fn left() -> String { "left".to_string() }
fn right() -> String { "right".to_string() }
fn main() {
    const f = (a: String, b: String) => "result".to_string()
    f(left(), right());
}
"#;
    let (code, text) = drops("closure-result-order", source);
    assert_eq!(code, Some(0), "{text}");
    assert_eq!(
        text,
        "TEMPS\t3 same\t0 graph-only\t0 core-only\nDROPS\t0 same\t0 graph-only\t0 core-only\t0 skipped\n"
    );
}

#[test]
fn a_borrowed_call_result_retires_before_its_own_operands() {
    let source = r#"fn make() -> String { "part".to_string() }
fn named(a: String, b: String) -> String { make() }
fn main() {
    const produce = (a: String, b: String) => make()
    const size = (v: String) => v.len()
    size(produce(make(), make()));
    size(named(make(), make()));
}
"#;
    let (code, text) = drops("closure-nested-order", source);
    assert_eq!(code, Some(0), "{text}");
    assert_eq!(
        text,
        "TEMPS\t6 same\t0 graph-only\t0 core-only\nDROPS\t0 same\t0 graph-only\t0 core-only\t0 skipped\n"
    );
}

#[test]
fn two_incoming_ownership_states_observe_the_same_closure_cleanup() {
    let source = r#"struct Pair { v: String, w: String }
fn pair() -> Pair { Pair { v: make(), w: make() } }
fn make() -> String { "hi".to_string() }
fn probe(take s: String, flag: bool) {
    const f = (a: String, b: String) => make()
    if flag { const z = take s; }
    f(pair().v, make());
}
fn main() { probe(make(), true); }
"#;
    let (code, text) = drops("closure-order-visits", source);
    assert_eq!(code, Some(0), "{text}");
    assert_eq!(
        text,
        "TEMPS\t3 same\t0 graph-only\t0 core-only\nDROPS\t2 same\t0 graph-only\t0 core-only\t0 skipped\n"
    );
}

#[test]
fn two_borrowed_operands_retire_separately_on_success_and_question_mark() {
    let source = r#"fn make() -> String { "hi".to_string() }
fn probe(y: usize?) -> usize? {
    const f = (a: String, b: String, n: usize) => a.len() + b.len() + n
    const x = f(make(), make(), y?)
    Some(x)
}
fn main() { const a = probe(None); }
"#;
    let (code, text) = drops("closure-order-jump", source);
    assert_eq!(code, Some(0), "{text}");
    assert_eq!(
        text,
        "TEMPS\t4 same\t0 graph-only\t0 core-only\nDROPS\t0 same\t0 graph-only\t0 core-only\t0 skipped\n"
    );
}
