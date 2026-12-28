use super::{check, decide, drops};

const EMPTY_REPEAT: &str = include_str!("../../../tests/run/array/empty_repeat_origin.and");

#[test]
fn empty_repeat_keeps_the_owner_until_scope_exit() {
    let (code, text) = check("empty_repeat_origin", EMPTY_REPEAT);
    assert_eq!(code, Some(0), "{text}");
    assert!(text.contains("GATE3\taccept\t"), "{text}");
    let (code, text) = drops("empty_repeat_origin", EMPTY_REPEAT);
    assert_eq!(code, Some(0), "{text}");
    assert!(text.contains("DROPS\t1 same\t0 graph-only\t0 core-only\t0 skipped"), "{text}");
}

#[test]
fn empty_repeat_evaluates_its_operand_once_in_order() {
    let source = r#"fn before() {}
fn mark() {}
fn after() {}
fn main() {
    var text = String.from("local")
    before()
    const xs = [{ mark(); text.as_str() }; 0]
    after()
    text.push_str("!")
    println("{xs.len()}")
}
"#;
    let (code, mir) = decide("oc-mir", "empty_repeat_order", source);
    assert_eq!(code, Some(0), "{mir}");
    let calls: Vec<_> = mir.lines().filter_map(|l| l.split_once("call f").map(|(_, call)| call)).collect();
    assert_eq!(calls, ["0()", "1()", "2()"], "{mir}");
    let (code, text) = check("empty_repeat_order", source);
    assert_eq!(code, Some(0), "{text}");
}

#[test]
fn empty_repeat_checks_mutation_in_the_operand_and_its_defers() {
    let live = r#"fn main() {
    var text = String.from("local")
    const prior = text.as_str()
    const xs = [{ text.push_str("!"); text.as_str() }; 0]
    println(prior)
    println("{xs.len()}")
}
"#;
    let dead =
        live.replace("    println(prior)\n", "").replace("    const xs", "    println(prior)\n    const xs");
    let deferred = dead.replace("[{ text.push_str", "[{ defer text.push_str");
    let read = deferred.replace("defer text.push_str(\"!\")", "defer println(text)");
    let break_view =
        |s: &str| s.replace("[{ defer", "[loop { defer").replace("; text.as_str()", "; break text.as_str()");
    let trim = |s: &str| s.replace("; text.as_str()", "; text.as_str().trim()");
    // Both normal exit and break carry the view through the deferred call.
    for (name, source, site) in [
        ("repeat_live", live, ":4:19\tE0601"),
        ("repeat_defer", &deferred, ":5:25\tE0601"),
        ("repeat_break", &break_view(&deferred), ":5:30\tE0601"),
        ("repeat_trim", &trim(&deferred), ":5:25\tE0601"),
    ] {
        let (code, text) = check(name, source);
        assert_eq!(code, Some(1), "{text}");
        let line = text.lines().last().unwrap();
        assert!(line.starts_with("GATE3\treject\tPC ") && line.ends_with(site), "{text}");
    }
    for (name, source) in [
        ("repeat_dead", dead),
        ("repeat_break_read", break_view(&read)),
        ("repeat_trim_read", trim(&read)),
        ("repeat_read", read),
    ] {
        let (code, text) = check(name, &source);
        assert_eq!(code, Some(0), "{text}");
    }
}

fn must_not_accept_repeat(name: &str, source: &str) {
    let (code, text) = check(name, source);
    let line = text.lines().last().unwrap();
    assert!(
        matches!(code, Some(1) if line.starts_with("GATE3\treject\tPC "))
            || matches!(code, Some(3) if line.starts_with("GATE3\trefused\t")),
        "{name}: {text}"
    );
}

#[test]
fn empty_repeat_exception_does_not_let_nonempty_views_escape() {
    for count in [1, 2] {
        let source = EMPTY_REPEAT.replace("; 0]", &format!("; {count}]"));
        must_not_accept_repeat(&format!("repeat_escape_{count}"), &source);
    }
}

#[test]
fn empty_repeat_calls_still_borrow_by_signature() {
    let callee = "fn empty(s: String) -> [str; 0] { [\"\"; 0] }\n";
    let live = r#"fn main() {
    var s = String.from("local")
    const xs = empty(s)
    s.push_str("!")
    println("{xs.len()}")
}
"#;
    let escape = "fn escape() -> [str; 0] { const s = String.from(\"s\"); empty(s) }\nfn main() { const xs = escape() }\n";
    must_not_accept_repeat("repeat_call_live", &format!("{callee}{live}"));
    must_not_accept_repeat("repeat_call_escape", &format!("{callee}{escape}"));
    let closure = r#"const f = (x: String) => [""; 0]"#;
    let live = live.replace("const xs = empty(s)", &format!("{closure}\n    const xs = f(s)"));
    let escape = escape.replace("empty(s)", &format!("{closure}; f(s)"));
    must_not_accept_repeat("repeat_closure_live", &live);
    must_not_accept_repeat("repeat_closure_escape", &escape);
}

#[test]
fn empty_repeat_iteration_reads_the_array_even_on_exhaustion() {
    let moved =
        "fn main() {\n    const xs = [\"\"; 0]\n    const ys = take xs\n    for v in xs { println(v) }\n}\n";
    let deferred = moved.replace(
        "    const ys = take xs\n    for v in xs { println(v) }",
        "    defer { for v in xs { println(v) } }\n    const ys = take xs",
    );
    for (name, source) in [("repeat_moved", moved), ("repeat_deferred_move", &deferred)] {
        let (code, text) = check(name, source);
        assert_eq!(code, Some(1), "{text}");
        assert!(text.contains("GATE3\treject\tPC ") && text.trim_end().ends_with("\tE0505"), "{text}");
    }
    let (code, text) = check("repeat_new_owner", &moved.replace("in xs", "in ys"));
    assert_eq!(code, Some(0), "{text}");
}

#[test]
fn empty_repeat_preserves_text_iteration_and_element_stores() {
    let each = "fn main() { const xs: [str; 0] = []; for v in xs { println(v) } }\n";
    let store = "fn main() { var xs = [\"\"; 0]; xs[0] = \"a\"; println(xs[0]) }\n";
    for (name, source) in [("repeat_each", each), ("repeat_store", store)] {
        let (code, text) = check(name, source);
        assert_eq!(code, Some(0), "{name}: {text}");
    }
}
