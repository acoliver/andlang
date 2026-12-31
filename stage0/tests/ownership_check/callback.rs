//! Function values and closures given to calls (oc_fnval, oc_callback).
use super::check;

const RUN: &str = "fn run(f: fn() -> usize) -> usize { f() }\n";

fn accepted(name: &str, source: &str) {
    let (status, text) = check(name, source);
    assert_eq!(status, Some(0), "{name}: {text}");
    assert!(text.contains("GATE3\taccept\t"), "{name}: {text}");
}

/// Rejected by the graph itself, at `at` (`line:column`), with `code`.
fn rejected(name: &str, source: &str, at: &str, code: &str) {
    let (status, text) = check(name, source);
    assert_eq!(status, Some(1), "{name}: {text}");
    let line = text.lines().last().unwrap_or_default();
    assert!(line.starts_with("GATE3\treject\tPC "), "{name}: {text}");
    assert!(line.ends_with(&format!(":{at}\t{code}")), "{name}: {text}");
}

fn refused(name: &str, source: &str, why: &str) {
    let (status, text) = check(name, source);
    assert_eq!(status, Some(3), "{name}: {text}");
    assert!(text.contains(why), "{name}: {text}");
}

#[test]
fn a_capture_is_held_until_the_receiving_call_ends() {
    // The source checker accepts both.
    let view = r#"fn both(v: str, f: fn()) -> usize { f()
    v.len() }
fn main() {
    var s = "x".to_string()
    const v = s.as_str()
    const n = both(v, () => { s.clear() })
    println("{n}")
}
"#;
    rejected("callback_view", view, "6:15", "E0601");
    let later = r#"fn both(f: fn() -> usize, n: usize) -> usize { f() + n }
fn main() {
    var s = "x".to_string()
    const n = both(() => s.len(), { s.clear()
        1 })
    println("{n}")
}
"#;
    rejected("callback_later", later, "4:37", "E0601");
    accepted("callback_later_other", &later.replace("{ s.clear()\n        1 }", "1"));
    let after = "fn main() {\n    var s = \"x\".to_string()\n    const n = run(() => { s.push_str(\"y\")\n        s.len() })\n    s.clear()\n    println(\"{n}\")\n}\n";
    accepted("callback_after", &format!("{RUN}{after}"));
}

#[test]
fn a_captured_local_is_not_given_away_beside_its_closure() {
    let source = r#"fn both(f: fn() -> usize, take s: String) -> usize { f() + s.len() }
fn main() {
    const s = "x".to_string()
    const n = both(() => s.len(), take s)
    println("{n}")
}
"#;
    refused("callback_take", source, "a move of a local a closure captures");
}

#[test]
fn a_callback_body_is_checked() {
    let moved = "fn main() {\n    const n = run(() => { const a = \"x\".to_string()\n        const t = a\n        a.len() + t.len() })\n    println(\"{n}\")\n}\n";
    rejected("callback_moved", &format!("{RUN}{moved}"), "5:9", "E0505");
}

#[test]
fn a_return_in_a_callback_ends_that_run_only() {
    let source = r#"fn main() {
    var n: usize = 0
    const k = run(() => {
        defer { n += 1 }
        const kept = "x".to_string()
        for i in 0..3 {
            const inner = "y".to_string()
            if i > 1 { return inner.len() }
        }
        while n > 5 { return kept.len() }
        const m = run(() => { if n > 3 { return 1 }
            2 })
        m
    })
    println("{k}{n}")
}
"#;
    accepted("callback_return", &format!("{RUN}{source}"));
}

#[test]
fn a_library_callback_is_checked_and_holds_its_captures() {
    let source = "fn order(a: i64, b: i64) -> Ordering { a.cmp(b) }\nfn main() {\n    var xs = List[i64].new()\n    const up = List[i64].new()\n    xs.push(1)\n    xs.sort_by(order)\n    xs.sort_by((a, b) => if up.len() > 1 { b.cmp(a) } else { a.cmp(b) })\n    println(\"{xs.len()}\")\n}\n";
    accepted("callback_sort", source);
}

#[test]
fn a_stored_function_value_is_called_with_ordinary_loans() {
    let moved = "fn eat(take s: String) {}\nfn call(f: fn(take String)) {\n    const s = \"x\".to_string()\n    f(take s)\n    f(take s)\n}\nfn main() { call(eat) }\n";
    rejected("fnval_moved", moved, "5:5", "E0505");
    accepted("fnval_once", &moved.replacen("    f(take s)\n", "", 1));
    let never = "fn die(take s: String) -> Never { std.process.exit(3) }\nfn call(f: fn(take String) -> Never) {\n    const s = \"x\".to_string()\n    f(take s)\n}\nfn main() { call(die) }\n";
    accepted("fnval_never", never);
    let view = "fn call(f: fn(String) -> str) -> usize {\n    const s = \"x\".to_string()\n    const v = f(s)\n    v.len()\n}\nfn main() {}\n";
    refused("fnval_view", view, "(not yet)");
}
