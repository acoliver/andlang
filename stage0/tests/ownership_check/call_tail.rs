//! Cleanup when a named call is the tail of a function or a block.
use super::drops;

#[test]
fn named_unit_call_tails_match_explicit_and_implicit_unit() {
    let source = r#"fn observe(x: String) {}
fn explicit(take x: String) { observe(take x); }
fn implicit(take x: String) { observe(take x) }
fn main() {}
"#;
    let (code, text) = drops("named-unit-tails", source);
    assert_eq!(code, Some(0), "{text}");
    assert_eq!(
        text,
        "TEMPS\t2 same\t0 graph-only\t0 core-only\nDROPS\t0 same\t0 graph-only\t0 core-only\t0 skipped\n"
    );
}

#[test]
fn named_call_block_tail_runs_defer_cleanup() {
    let source = r#"fn size(x: String) -> usize { x.len() }
fn deferred(take x: String) -> usize {
    defer { println("done") }
    size(take x)
}
fn main() {}
"#;
    let (code, text) = drops("deferred-call-tail", source);
    assert_eq!(code, Some(0), "{text}");
    assert_eq!(
        text,
        "TEMPS\t1 same\t0 graph-only\t0 core-only\nDROPS\t0 same\t0 graph-only\t0 core-only\t0 skipped\n"
    );
}

#[test]
fn a_live_view_loan_survives_the_named_call_tail() {
    let source = r#"fn view(x: String, y: String, c: bool) -> str { if c { x.as_str() } else { y.as_str() } }
fn both(a: str, b: String) -> usize { a.len() + b.len() }
fn probe(take xs: String, take ys: String, take zs: String, c: bool) -> usize {
    const v = view(xs, zs, c)
    both(v, take ys)
}
fn main() {}
"#;
    let (code, text) = drops("live-view-call-tail", source);
    assert_eq!(code, Some(0), "{text}");
    assert_eq!(
        text,
        "TEMPS\t1 same\t0 graph-only\t0 core-only\nDROPS\t2 same\t0 graph-only\t0 core-only\t0 skipped\n"
    );
}

#[test]
fn a_nested_tail_can_release_a_view_before_the_call() {
    let source = r#"fn view(x: String, y: String, c: bool) -> str { if c { x.as_str() } else { y.as_str() } }
fn both(a: usize, b: String) -> usize { a + b.len() }
fn probe(take xs: String, take ys: String, take zs: String, c: bool) -> usize {
    const n = {
        const v = view(xs, zs, c)
        both(v.len(), take ys)
    }
    n
}
fn main() {}
"#;
    let (code, text) = drops("nested-view-tail", source);
    assert_eq!(code, Some(0), "{text}");
    assert_eq!(
        text,
        "TEMPS	1 same	0 graph-only	0 core-only
DROPS	2 same	0 graph-only	0 core-only	0 skipped
"
    );
}

#[test]
fn nested_named_call_tail_is_distinct_from_the_outer_call() {
    let source = r#"fn size(x: String) -> usize { x.len() }
fn both(x: String, y: usize) -> usize? { Some(x.len() + y) }
fn probe(take x: String, take y: String) -> usize? {
    both(take x, { size(take y) })
}
fn main() {}
"#;
    let (code, text) = drops("nested-call-tail", source);
    assert_eq!(code, Some(0), "{text}");
    assert_eq!(
        text,
        "TEMPS\t2 same\t0 graph-only\t0 core-only\nDROPS\t0 same\t0 graph-only\t0 core-only\t0 skipped\n"
    );
}

#[test]
fn named_call_tail_cleans_prior_arguments_on_question_mark_jump() {
    let source = r#"fn both(x: String, y: usize) -> usize? { Some(x.len() + y) }
fn probe(take x: String, y: usize?) -> usize? {
    both(take x, y?)
}
fn main() {}
"#;
    let (code, text) = drops("call-tail-question", source);
    assert_eq!(code, Some(0), "{text}");
    assert_eq!(
        text,
        "TEMPS\t2 same\t0 graph-only\t0 core-only\nDROPS\t0 same\t0 graph-only\t0 core-only\t0 skipped\n"
    );
}

#[test]
fn an_owned_named_call_tail_escapes_its_block() {
    let source = r#"fn make() -> String { "owned".to_string() }
fn keep(take x: String) -> String { x }
fn probe() -> String {
    keep({ make() })
}
fn main() {}
"#;
    let (code, text) = drops("owned-call-tail", source);
    assert_eq!(code, Some(0), "{text}");
    assert_eq!(
        text,
        "TEMPS\t0 same\t0 graph-only\t0 core-only\nDROPS\t0 same\t0 graph-only\t0 core-only\t0 skipped\n"
    );
}
