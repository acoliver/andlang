use super::{decide, drops};

fn check(name: &str, source: &str, temps: usize, locals: usize) {
    let (status, text) = drops(&format!("condition-{name}"), source);
    assert_eq!(status, Some(0), "{name}: {text}");
    assert_eq!(
        text,
        format!(
            "TEMPS\t{temps} same\t0 graph-only\t0 core-only\nDROPS\t{locals} same\t0 graph-only\t0 core-only\t0 skipped\n"
        ),
        "{name}"
    );
}

#[test]
fn a_later_place_test_keeps_the_first_scrutinee_in_the_condition_frame() {
    let source = r#"enum Decision { Budget(usize), Damaged(String) }
fn decide(ok: bool) -> Decision {
    if ok { Decision.Budget(1) } else { Decision.Damaged("bad".to_string()) }
}
fn probe(ok: bool, each: Decision) -> bool {
    if decide(ok) is .Budget(i) && each is .Budget(k) && i == k { return true }
    false
}
fn main() {}
"#;
    check("mixed-place", source, 1, 0);
}

#[test]
fn const_else_ends_arguments_before_either_arm() {
    let source = r#"fn make() -> String { "a".to_string() }
fn choose(s: String) -> usize? { Some(s.len()) }
fn maybe(s: String) -> String? { if s.len() == 0 { None } else { Some(make()) } }
fn probe() -> usize {
    const Some(a) = CALL else { return 0 }; VALUE
}
fn main() { const n = probe() }
"#;
    check("ordinary", &source.replace("CALL", "choose(make())").replace("VALUE", "a"), 1, 0);
    check("moving", &source.replace("CALL", "maybe(make())").replace("VALUE", "a.len()"), 1, 1);
}

/// A failed test leaves the bindings of a place's parts empty, and the
/// jump in `else` retires them as it does for a value of its own.
#[test]
fn const_else_of_a_place_retires_its_empty_bindings() {
    let source = r#"struct N { id: i32 }
impl Drop for N { fn drop(mut self) { println("drop {self.id}") } }
fn f(take o: N?) {
    const Some(v) = o else { return }
    println("took {v.id}")
}
fn main() { f(Some(N { id: 1 })); f(None) }
"#;
    check("place-else", source, 0, 3);
    for file in ["tests/run/drop/drop_paths.and", "tests/run/own/let_else_unmatched.and"] {
        let out = super::run(super::compiler(), &["oc-drops", file]);
        let text = String::from_utf8_lossy(&out.stdout);
        assert_eq!(out.status.code(), Some(0), "{file}: {text}");
        let drops = text.lines().find(|l| l.starts_with("DROPS\t")).unwrap_or_default();
        assert!(drops.ends_with("\t0 graph-only\t0 core-only\t0 skipped"), "{file}: {drops}");
    }
}

#[test]
fn variant_without_payload_leaves_just_the_arguments() {
    let source = r#"fn make() -> String { "a".to_string() }
fn wrap(s: String) -> String { if s.len() == 0 { make() } else { make() } }
fn maybe(s: String) -> String? { if s.len() == 0 { None } else { Some(make()) } }
fn probe() -> usize {
    if maybe(wrap(make())) is PAT { return 0 }
    1
}
fn main() { const n = probe() }
"#;
    check("none", &source.replace("PAT", "None"), 3, 0);
    check("wild", &source.replace("PAT", "Some(_)"), 3, 0);
}

fn map(name: &str, ty: &str, body: &str, temps: usize) {
    let source = r#"copy enum Entry { Value(usize), Other }
fn make() -> String { "a".to_string() }
fn probe(m: Map[String, TYPE]) -> usize {
    BODY
    0
}
fn main() { const n = probe(Map[String, TYPE].new()) }
"#;
    check(name, &source.replace("TYPE", ty).replace("BODY", body), temps, 0);
}

#[test]
fn the_entry_grant_can_outlive_the_key() {
    // Map.new is the other temporary, owned by main.
    map("direct", "usize", "if m.get(make()) is Some(a) { return a }", 2);
    map("named", "usize", "const n = m.get(make()); if n is Some(a) { return a }", 2);
    map("right", "usize", "if make().len() > 0 && m.get(make()) is Some(a) { return a }", 3);
    map("direct-else", "usize", "const Some(a) = m.get(make()) else { return 0 }; if a == 1 { return a }", 2);
}

#[test]
fn deferred_and_ordinary_scoped_else_retire_the_key_at_the_condition() {
    let body = "const Some(.Value(a)) = m.get(make()) else { return 0 }; if a == 1 { return a }";
    map("copy-else", "Entry", body, 2);
    map("copy-defer", "Entry", &format!("defer {{ const n = 1 }}; {body}"), 2);
}

#[test]
fn a_jump_in_the_guard_still_owes_the_key() {
    for (name, ty, pat) in [("entry", "Entry", "Some(.Value(a))"), ("loan", "usize", "Some(a)")] {
        let body =
            format!("if m.get(make()) is {pat} && {{ if a == 1 {{ return a }}; true }} {{ return a }}");
        map(name, ty, &body, 3);
    }
}

#[test]
fn parentheses_determine_whether_the_jump_owes_both_keys() {
    let first = "m.get(make()) is Some(.Value(a))";
    let second = "m.get(make()) is Some(.Value(b))";
    let jump = "{ if a == b { return b }; true }";
    map("left-group", "Entry", &format!("if ({first} && {second}) && {jump} {{ return a }}"), 4);
    map("right-group", "Entry", &format!("if {first} && ({second} && {jump}) {{ return a }}"), 5);
}

#[test]
fn a_diverging_guard_operand_ends_its_path() {
    let source = r#"fn probe(flag: bool) -> usize? {
    var n: usize = 0
    const v = match n { _ if GUARD => 1, _ => 2 }
    Some(n)
}
fn main() { const v = probe(true) }
"#;
    // The arm after a guard that cannot fail is still checked, from the
    // state before the guard.
    for (i, (guard, want)) in [
        ("flag && { return None }", 0),
        ("flag || { return None }", 0),
        ("flag && (flag || { return None })", 0),
    ]
    .iter()
    .enumerate()
    {
        for cmd in ["oc-check", "oc-drops"] {
            let (code, text) =
                decide(cmd, &format!("guard-never-{i}-{cmd}"), &source.replace("GUARD", guard));
            assert_eq!(code, Some(*want), "{text}");
        }
    }
}

/// A tested value whose rest is not bound is destroyed with the
/// condition's temporaries, wherever the chain stands.
#[test]
fn a_chain_keeps_the_rest_of_a_tested_value_until_it_is_decided() {
    let source = r#"struct N { id: i64 }
impl Drop for N { fn drop(mut self) { println("drop {self.id}") } }
fn n(k: i64) -> N { N { id: k } }
fn two(k: i64) -> (N, N) { (n(k), n(k + 1)) }
fn say(k: i64) -> bool { println("say {k}"); true }
fn probe(flag: bool) -> i64 {
    BODY
    0
}
fn main() { const n = probe(true) }
"#;
    // Each way out of the body that owes a binding is a drop of its own.
    for (name, body, temps, locals) in [
        ("literal", "if (n(1), n(2)) is (x, _) { return x.id }", 1, 1),
        ("call", "if two(1) is (x, _) && say(x.id) { return x.id }", 1, 2),
        ("copy", "if (n(1), 5) is (_, k) && say(k) { return k }", 1, 0),
        ("left", "if two(1) is (x, _) && two(3) is (y, _) && say(y.id) { return x.id }", 2, 4),
        ("right", "if two(1) is (x, _) && (two(3) is (y, _) && say(y.id)) { return x.id }", 2, 4),
        ("or", "if (two(1) is (x, _) && say(x.id)) || say(7) { return 1 }", 1, 2),
        ("guard", "const v = match 4 { k if two(k) is (x, _) && say(x.id) => k, _ => 0 }", 1, 1),
        ("jump", "if two(1) is (x, _) && (flag || { return 2 }) { say(x.id); }", 2, 2),
        ("left-jump", "if two(1) is (x, _) && (flag || { return 2 }) { return x.id }", 2, 2),
    ] {
        check(&format!("rest-{name}"), &source.replace("BODY", body), temps, locals);
    }
}
