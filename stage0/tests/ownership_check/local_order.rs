//! The order in which source locals are destroyed ([own.drop]): for every
//! two of a scope, or of all the scopes a jump leaves, which goes first.
use super::decide;

const HEAD: &str = r#"struct N { id: i64 }
impl Drop for N { fn drop(mut self) { println("drop {self.id}") } }
fn n(k: i64) -> N { N { id: k } }
fn maybe(k: i64) -> N? { if k > 0 { Some(n(k)) } else { None } }
fn see(x: N) {}
fn part(x: N) -> ref N { x }
fn main() {}
"#;

fn check(name: &str, body: &str, pairs: usize) {
    let (code, text) = decide("oc-drops", &format!("locals-{name}"), &format!("{HEAD}{body}"));
    assert_eq!(code, Some(0), "{text}");
    let line = format!("LOCALS\t{pairs} same\t0 graph-only\t0 core-only\n");
    assert!(text.contains(&line), "expected {line}{text}");
}

#[test]
fn a_block_destroys_its_locals_in_reverse() {
    check("block", "fn f() { const a = n(1); const b = n(2); const c = n(3); }", 3);
}

#[test]
fn a_return_destroys_the_locals_of_every_scope_it_leaves() {
    let body = r#"fn f(k: bool) {
    const a = n(1)
    {
        const b = n(2)
        const c = n(3)
        if k { return }
        see(c)
    }
}"#;
    check("return", body, 4);
}

#[test]
fn a_local_declared_under_a_view_goes_before_the_one_viewed() {
    let body = r#"fn f() {
    const a = n(1)
    const v = part(a)
    const b = n(2)
    const c = n(3)
    see(v)
}"#;
    check("view", body, 3);
}

#[test]
fn a_second_view_keeps_the_order_across_both() {
    let body = r#"fn f() {
    const a = n(1)
    const v = part(a)
    const b = n(2)
    see(v)
    const c = n(3)
    const w = part(c)
    const d = n(4)
    see(w)
}"#;
    check("two-views", body, 6);
}

#[test]
fn a_jump_under_a_view_keeps_the_order() {
    let body = r#"fn f(k: bool) -> i64 {
    const a = n(1)
    const v = part(a)
    const b = n(2)
    if k { return 1 }
    see(v)
    const c = n(3)
    2
}"#;
    check("view-return", body, 4);
}

#[test]
fn a_guard_binding_is_not_ordered_against_itself() {
    let body = r#"fn f(k: i64) -> i64 {
    match k {
        _ if maybe(k) is Some(d) && d.id > 2 => d.id,
        _ => 0,
    }
}"#;
    check("guard", body, 0);
}
