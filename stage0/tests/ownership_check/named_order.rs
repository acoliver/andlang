//! Temporary destruction at normal named-call exits.
use super::decide;

fn check(name: &str, body: &str, temps: usize, locals: usize) {
    let source = r#"fn make() -> String { "hi".to_string() }
fn pair(a: String, b: String) -> String { make() }
fn size(a: String, b: String) -> usize { a.len() + b.len() }
fn probe(y: usize?) -> usize? {
    BODY
}
fn main() { const n = probe(None); }
"#;
    let (code, text) = decide("oc-drops", name, &source.replace("BODY", body));
    assert_eq!(code, Some(0), "{text}");
    assert_eq!(
        text,
        format!(
            "TEMPS\t{temps} same\t0 graph-only\t0 core-only\nDROPS\t{locals} same\t0 graph-only\t0 core-only\t0 skipped\n"
        )
    );
}

#[test]
fn a_discarded_named_result_retires_before_its_borrowed_arguments() {
    check("named-discard", "pair(make(), make()); Some(1)", 3, 0);
}

#[test]
fn nested_named_results_retire_before_their_own_arguments() {
    check("named-nested", "pair(pair(make(), make()), make()); Some(1)", 5, 0);
}

#[test]
fn a_later_jump_does_not_destroy_the_unmade_result() {
    check("named-jump", "pair(make(), { const n = y?; make() }); Some(1)", 4, 0);
}

#[test]
fn a_stored_named_result_survives_the_argument_cleanup() {
    check("named-init", "const x = pair(make(), make()); Some(x.len())", 2, 1);
    check("named-assign", "var x = make(); x = pair(make(), make()); Some(x.len())", 2, 1);
    check("named-compound", "var n: usize = 0; n += size(make(), make()); Some(n)", 2, 0);
    check("named-tail", "const n = { size(make(), make()) }; Some(n)", 2, 0);
}
