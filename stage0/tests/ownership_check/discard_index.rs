use super::{check, decide, drops};

const HEADER: &str = r#"struct D { text: String, n: i64 }
fn make() -> D { D { text: String.from("ok"), n: 4 } }
fn first() -> usize { println("first"); 0 }
fn second() -> usize { println("second"); 0 }
fn after() { println("after") }
"#;

fn program(init: &str, body: &str) -> String {
    format!("{HEADER}fn main() {{\n    var a = {init}\n    {body}\n}}\n")
}

fn accepted(name: &str, source: &str) {
    let (status, text) = check(name, source);
    assert_eq!(status, Some(0), "{name}: {text}");
    assert!(text.contains("GATE3\taccept\t"), "{text}");
}

fn rejects(name: &str, source: &str, site: &str) {
    let (status, text) = check(name, source);
    assert_eq!(status, Some(1), "{name}: {text}");
    let line = text.lines().last().unwrap();
    assert!(line.starts_with("GATE3\treject\tPC ") && line.ends_with(site), "{name}: {text}");
}

#[test]
fn indices_run_once_in_order_before_reuse() {
    for (name, prefix) in [("idx_plain", ""), ("idx_ignore", "const _ = ")] {
        let source = program(
            "[[make()]]",
            &format!("{prefix}a[first()][second()]\n    after()\n    println(a[0][0].text)"),
        );
        accepted(name, &source);
        let (status, mir) = decide("oc-mir", name, &source);
        assert_eq!(status, Some(0), "{mir}");
        let calls: Vec<_> =
            mir.lines().filter_map(|line| line.split_once("call ").map(|(_, call)| call)).collect();
        assert_eq!(calls, ["f0()", "f1()", "f2()", "f3()"], "{mir}");
        let (status, moves) = decide("oc-moves", name, &source);
        assert_eq!(status, Some(0), "{moves}");
        assert!(moves.ends_with("MOVES\t0 same\t0 flow-only\t0 graph-only\t0 skipped\n"), "{moves}");
        let (status, text) = drops(name, &source);
        assert_eq!(status, Some(0), "{text}");
        assert!(text.ends_with("DROPS\t1 same\t0 graph-only\t0 core-only\t0 skipped\n"), "{text}");
    }
}

#[test]
fn indexed_discard_checks_the_owner_after_the_index() {
    let source = program("[make()]", "const _ = a[{ const old = take a; first() }]");
    rejects("idx_move", &source, ":8:15\tE0505");
    let source = program("[make()]", "const _ = a[{ a = [make()]; first() }]\n    println(a[0].text)");
    accepted("idx_replace", &source);
}

#[test]
fn indexed_discard_keeps_the_existing_loan() {
    let init = "[make(), make()]";
    let before = "ref r = a[0]\n    const _ = a[first()]";
    let live = program(init, &format!("{before}\n    a[1] = make()\n    println(r.text)"));
    rejects("idx_live", &live, ":10:12\tE0603");
    let dead = program(init, &format!("{before}\n    println(r.text)\n    a[1] = make()"));
    accepted("idx_dead", &dead);
}

#[test]
fn discarded_list_element_leaves_the_list_for_a_defer() {
    let source =
        program("List[D].new()", "a.push(make())\n    defer println(a[0].text)\n    const _ = a[first()]");
    accepted("idx_defer", &source);
    let (status, text) = drops("idx_defer", &source);
    assert_eq!(status, Some(0), "{text}");
    assert!(text.ends_with("DROPS\t1 same\t0 graph-only\t0 core-only\t0 skipped\n"), "{text}");
}

#[test]
fn only_later_indices_hold_the_selected_array() {
    let init = "[[make()]]";
    let outer = program(init, "const _ = a[{ a = [[make()]]; first() }][second()]");
    accepted("idx_outer", &outer);
    let inner = program(init, "const _ = a[first()][{ a = [[make()]]; second() }]");
    rejects("idx_inner", &inner, ":8:32\tE0603");
}

#[test]
fn index_local_and_container_have_separate_cleanup() {
    let source = program(
        "[make()]",
        "const _ = a[{ const s = String.from(\"hi\"); defer println(s); first() }]\n    after()",
    );
    accepted("idx_cleanup", &source);
    let (status, text) = drops("idx_cleanup", &source);
    assert_eq!(status, Some(0), "{text}");
    assert_eq!(
        text,
        "TEMPS\t0 same\t0 graph-only\t0 core-only\nDROPS\t2 same\t0 graph-only\t0 core-only\t0 skipped\n"
    );
}

#[test]
fn discarded_elements_include_enums_tuples_and_their_fields() {
    let enumeration = format!(
        "enum E {{ A(D), B }}\n{}",
        program("[E.A(make())]", "const _ = a[first()]\n    const _ = a[0]")
    );
    accepted("idx_enum", &enumeration);
    let tuple = program("[(make(), 1)]", "a[first()]\n    const _ = a[first()].0\n    println(a[0].0.text)");
    accepted("idx_tuple", &tuple);
}

#[test]
fn discarded_element_of_an_owned_parameter_stays_in_the_array() {
    let source = format!("{HEADER}fn f(take a: [D; 1]) {{ const _ = a[first()]; println(a[0].text) }}\nfn main() {{ const a = [make()]; f(take a) }}\n");
    accepted("idx_owned", &source);
    let (status, text) = drops("idx_owned", &source);
    assert_eq!(status, Some(0), "{text}");
    assert!(text.ends_with("DROPS\t1 same\t0 graph-only\t0 core-only\t0 skipped\n"), "{text}");
}

#[test]
fn discard_itself_conflicts_with_an_exclusive_capture() {
    let source =
        program("[make()]", "const edit = () => { a[0] = make() }\n    const _ = a[first()]\n    edit()");
    rejects("idx_writer", &source, ":9:15\tE0602");
}
