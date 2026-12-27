//! Temporary destruction sequences on jumps. Check both summaries: a
//! skipped function can otherwise return success with no comparisons.
use super::decide;

fn check(name: &str, source: &str, temps: usize, locals: usize) {
    let (code, text) = decide("oc-drops", name, source);
    assert_eq!(code, Some(0), "{text}");
    assert_eq!(
        text,
        format!(
            "TEMPS\t{temps} same\t0 graph-only\t0 core-only\nDROPS\t{locals} same\t0 graph-only\t0 core-only\t0 skipped\n"
        )
    );
}

#[test]
fn a_jump_counts_each_retirement_once_across_incoming_states() {
    let source = r#"fn choose() -> Result[String, String] { Err("err".to_string()) }
fn probe(take s: String, flag: bool) -> usize {
    if flag { const t = take s; }
    const v = match choose() {
        Ok(x) => x,
        _ => return 1,
    }
    v.len()
}
fn main() { const n = probe("hi".to_string(), true); }
"#;
    check("jump-order-repeat", source, 1, 4);
}

#[test]
fn a_jump_across_a_scoped_binding_retires_inner_then_outer_operands() {
    let source = r#"fn role(name: str) -> str? { match name { "Eq" => Some("eq"), _ => None } }
fn make() -> String { "a".to_string() }
fn both(a: String, b: String, n: usize) -> usize { a.len() + b.len() + n }
fn probe(x: String) -> usize {
    if role(x.as_str()) is Some(s) {
        const z = both(make(), make(), if s.len() > 0 {
            return both(make(), make(), 7)
        } else { 2 })
    }
    0
}
fn main() { const v = probe(make()); }
"#;
    check("jump-order-split", source, 7, 0);
}

#[test]
fn a_branch_in_a_defer_preserves_the_pending_jump_cleanup() {
    let source = r#"fn make() -> String { "a".to_string() }
fn both(a: String, b: String, n: usize) -> usize { a.len() + b.len() + n }
fn probe(x: String) -> usize {
    const s = make()
    if x.len() > 0 {
        const z = both(make(), make(), {
            defer { if s.len() > 1 { println("bye") } }
            both(make(), make(), if s.len() > 0 { return 0 } else { 2 })
        })
    }
    0
}
fn main() { const v = probe(make()); }
"#;
    check("jump-order-branch-defer", source, 9, 2);
}

#[test]
fn a_successful_condition_does_not_add_drops_to_a_later_failure() {
    for (name, condition) in [
        ("if", "if step(make(), n)? { println(\"go\") }"),
        ("while", "while step(make(), n)? { break }"),
        ("guard", "const v = match n { _ if step(make(), n)? => 1, _ => 0 }"),
    ] {
        let source = r#"fn make() -> String { "hi".to_string() }
fn step(x: String, n: usize) -> bool? { if n == 1 { Some(x.len() > 0) } else { None } }
fn probe() -> usize? {
    var n: usize = 0
    while n < 3 {
        n += 1
        CONDITION
    }
    Some(n)
}
fn main() { const v = probe(); }
"#;
        check(&format!("jump-condition-{name}"), &source.replace("CONDITION", condition), 2, 0);
    }
}

#[test]
fn a_later_failure_keeps_one_prefix_across_a_branching_defer() {
    let source = r#"fn make() -> String { "hi".to_string() }
fn step(x: String, n: usize) -> usize? { if n == 1 { Some(x.len()) } else { None } }
fn both(x: String, y: String, z: usize) -> usize { x.len() + y.len() + z }
fn probe(flag: bool) -> usize? {
    var n: usize = 0
    while n < 3 {
        n += 1
        const v = both(make(), make(), {
            defer { if flag { println("x") } }
            both(make(), make(), step(make(), n)?)
        })
    }
    Some(n)
}
fn main() { const v = probe(true); }
"#;
    check("jump-split-later", source, 10, 0);
}

#[test]
fn a_break_inside_a_defer_does_not_end_the_outer_continue() {
    let source = r#"fn make() -> String { "hi".to_string() }
fn both(x: String, y: String, z: usize) -> usize { x.len() + y.len() + z }
fn probe(flag: bool) -> usize? {
    var n: usize = 0
    while n < 3 {
        n += 1
        const v = both(make(), make(), {
            defer { while flag { break } }
            both(make(), make(), if n < 3 { continue } else { 7 })
        })
    }
    Some(n)
}
fn main() { const v = probe(true); }
"#;
    check("jump-nested-continue", source, 8, 0);
}

fn logic(name: &str, body: &str, temps: usize) {
    let source = r#"fn make() -> String { "a".to_string() }
fn test(x: String, y: String) -> bool { x.len() == y.len() }
fn maybe(x: String, y: String, n: usize) -> bool? { if n == 1 { Some(test(x, y)) } else { None } }
fn both(a: bool, b: bool) -> bool { a == b }
fn probe(flag: bool) -> usize? {
    var n: usize = 0
    BODY
    Some(n)
}
fn main() { const v = probe(true); }
"#;
    check(&format!("jump-logic-{name}"), &source.replace("BODY", body), temps, 0);
}

#[test]
fn a_question_mark_on_the_right_retires_both_calls_arguments() {
    for (name, condition) in [
        ("if", "if test(make(), make()) && maybe(make(), make(), n)? { n += 1 }"),
        ("or", "if test(make(), make()) || maybe(make(), make(), n)? { n += 1 }"),
        ("while", "while test(make(), make()) && maybe(make(), make(), n)? { break }"),
        (
            "guard",
            "const v = match n { _ if test(make(), make()) && maybe(make(), make(), n)? => 1, _ => 2 }",
        ),
    ] {
        logic(name, &format!("while n < 3 {{ n += 1; {condition} }}"), 8);
    }
}

#[test]
fn a_later_argument_sees_only_the_unfinished_operands() {
    // The later argument has two sites on each exit. The first call adds
    // two per exit, two at block close, or two where the right operand ends.
    for (name, first, temps) in [
        ("left", "test(make(), make()) && flag", 8),
        ("block", "{ test(make(), make()) } && flag", 6),
        ("right", "flag && test(make(), make())", 6),
    ] {
        logic(name, &format!("const z = both({first}, maybe(make(), make(), n)?)"), temps);
    }
}

#[test]
fn short_circuit_owners_retire_on_loop_jumps() {
    logic("break", "while flag { if test(make(), make()) && { if flag { break }; true } { n += 1 } }", 4);
    logic(
        "continue",
        "while n < 2 { n += 1; if test(make(), make()) || { if flag { continue }; true } { n += 1 } }",
        4,
    );
}

#[test]
fn copies_outlive_the_condition_but_its_temporaries_do_not() {
    logic("copy-body", "if test(make(), make()) && Some(n) is Some(a) { return Some(a) }", 2);
    logic(
        "copy-while",
        "while test(make(), make()) && Some(n) is Some(a) && maybe(make(), make(), a)? { n += a; break }",
        8,
    );
    logic(
        "copy-group",
        "if test(make(), make()) && (Some(n) is Some(a) && maybe(make(), make(), a)?) { return Some(a) }",
        8,
    );
}

#[test]
fn grouping_determines_whether_the_middle_call_is_still_live() {
    for (name, last, temps) in [
        ("chain", "test(make(), make()) && maybe(make(), make(), a)?", 10),
        ("nested", "(test(make(), make()) && maybe(make(), make(), a)?)", 12),
    ] {
        logic(
            name,
            &format!("if test(make(), make()) && Some(n) is Some(a) && {last} {{ return Some(a) }}"),
            temps,
        );
    }
}
