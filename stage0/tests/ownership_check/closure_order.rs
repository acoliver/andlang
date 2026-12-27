//! Temporary destruction at closure calls.
use super::decide;

#[test]
fn a_closure_call_destroys_its_borrowed_computed_string_temporary() {
    let source = r#"fn probe(c: bool) -> usize {
    const size = (s: String) => s.len()
    size(if c { "first".to_string() } else { "second".to_string() })
}
fn main() {}
"#;
    let (code, text) = decide("oc-drops", "closure-computed-borrow", source);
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
    let (code, text) = decide("oc-drops", "closure-place-borrow", source);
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
    let (code, text) = decide("oc-drops", "closure-take-question", source);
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
    let (code, text) = decide("oc-drops", "closure-choice-question", source);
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
    let (code, text) = decide("oc-drops", "closure-in-named-call", source);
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
    let (code, text) = decide("oc-drops", "closure-projection-result", source);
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
    let (code, text) = decide("oc-drops", "closure-result-order", source);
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
    let (code, text) = decide("oc-drops", "closure-nested-order", source);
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
    let (code, text) = decide("oc-drops", "closure-order-visits", source);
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
    let (code, text) = decide("oc-drops", "closure-order-jump", source);
    assert_eq!(code, Some(0), "{text}");
    assert_eq!(
        text,
        "TEMPS\t4 same\t0 graph-only\t0 core-only\nDROPS\t0 same\t0 graph-only\t0 core-only\t0 skipped\n"
    );
}
