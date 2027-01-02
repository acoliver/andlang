use super::{check, decide};

fn accepted(name: &str, source: &str) {
    let (status, text) = check(name, source);
    assert_eq!(status, Some(0), "{name}: {text}");
    assert!(text.contains("GATE3\taccept\t"), "{name}: {text}");
}

fn conflict(name: &str, source: &str, site: &str) {
    let (status, text) = check(name, source);
    assert_eq!(status, Some(1), "{name}: {text}");
    let line = text.lines().last().unwrap();
    assert!(line.starts_with("GATE3\treject\tPC ") && line.ends_with(site), "{name}: {text}");
}

#[test]
fn closure_return_rejoins_the_caller() {
    let original = include_str!("../../../tests/run/contract/contracts_hold.and");
    accepted("closure_return_original", original);
    // In apply_twice, both calls must leave the body and parameter blocks.
    let implicit = original.replace("return v * 2", "v * 2");
    assert_ne!(original, implicit);
    let (status, mir) = decide("oc-mir", "closure_return_explicit", original);
    assert_eq!(status, Some(0), "{mir}");
    assert_eq!(decide("oc-mir", "closure_return_implicit", &implicit), (status, mir));
}

#[test]
fn closure_return_drops_locals_at_the_jump() {
    let source = r#"fn main() {
    const run = () -> () => {
        const text = String.from("ok")
        defer println(text)
        return;
    }
    run()
}
"#;
    accepted("closure_return_unit", source);
    let (status, text) = super::drops("closure_return_unit", source);
    assert_eq!(status, Some(0), "{text}");
    assert!(text.ends_with("DROPS\t1 same\t0 graph-only\t0 core-only\t0 skipped\n"), "{text}");
}

const CAPTURE: &str = r#"fn bump(mut x: i64) -> i64 { x = x + 1; x }
fn f() -> i64 {
    var x = 1
    const use = (v: i64) -> i64 => { return x + v }
    use(bump(mut x))
}
fn main() {}
"#;

#[test]
fn closure_return_keeps_the_capture_through_arguments() {
    conflict("closure_return_effect_conflict", CAPTURE, ":5:9\tE0601");
    let two = CAPTURE.replace("var x = 1", "var x = 1; var y = 2");
    conflict("closure_return_same", &two, ":5:9\tE0601");
    accepted("closure_return_other", &two.replace("bump(mut x))", "bump(mut y))"));
    let after = CAPTURE.replace("use(bump(mut x))", "const n = use(0)\n    bump(mut x) + n");
    accepted("closure_return_after", &after);
}

#[test]
fn closure_return_evaluates_once_before_cleanup() {
    let source = r#"fn before() -> i64 { 1 }
fn first() {}
fn last() {}
fn after() {}
fn main() {
    const run = () -> i64 => { defer first(); defer last(); return before(); }
    const n = run()
    after()
    println("{n}")
}
"#;
    accepted("closure_return_order", source);
    let (status, mir) = decide("oc-mir", "closure_return_order", source);
    assert_eq!(status, Some(0), "{mir}");
    // Each registration has a check-only path ending in stop. On the
    // continuing path the last defer runs first, before the caller resumes.
    assert_eq!(mir.matches("call f0(").count(), 1, "{mir}");
    let calls: Vec<_> = mir
        .rsplit("  stop")
        .next()
        .unwrap()
        .lines()
        .filter_map(|s| s.split_once("call ").map(|p| p.1))
        .collect();
    assert_eq!(calls, ["f0()", "f2()", "f1()", "f3()"], "{mir}");
}

#[test]
fn closure_return_checks_deferred_reads() {
    let source = r#"fn main() {
    const run = () -> usize => {
        var text = String.from("ok")
        const s = text.as_str()
        defer println(s)
        return { text.push_str("!"); text.len() }
    }
    println("{run()}")
}
"#;
    conflict("closure_return_live", source, ":6:18\tE0601");
    accepted("closure_return_dead", &source.replace("defer println(s)", "println(s)"));
    let moved = r#"fn main() {
    const run = () -> String => {
        const text = String.from("ok")
        defer println(text)
        return text
    }
    println(run())
}
"#;
    conflict("closure_return_moved", moved, ":4:15\tE0505");
}

#[test]
fn closure_return_effect_legal() {
    let source = r#"fn bump(mut x: i64) -> i64 { x = x + 1; x }
fn f() -> i64 {
    var y = 2
    const use = (v: i64) -> i64 => {
        defer { println("{v}") }
        return v * 2
    }
    use(bump(mut y))
}
fn main() {}
"#;
    accepted("closure_return_effect_legal", source);
}
