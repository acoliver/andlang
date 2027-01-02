use super::{check, decide};

#[test]
fn deferred_closures_watch_the_parameter_on_both_exits() {
    let source = include_str!("../../../tests/run/closure/deferred_closures.and");
    let (status, text) = check("closure_parameter_defer", source);
    assert_eq!(status, Some(0), "{text}");
    assert!(text.contains("GATE3\taccept\t"), "{text}");
    let (status, mir) = decide("oc-mir", "closure_parameter_defer", source);
    assert_eq!(status, Some(0), "{mir}");
    let mut visits = 0;
    for visit in mir.split("fn ").filter(|f| f.lines().next().is_some_and(|l| l.ends_with(" visit"))) {
        visits += 1;
        // Each exit builds add and sub. Both read n through its grant.
        let mut paths = visit.split("return =");
        for _ in 0..2 {
            let path = paths.next().unwrap();
            let names: Vec<_> =
                path.lines().filter_map(|l| l.trim().strip_prefix("watch ")?.strip_suffix(" p0")).collect();
            assert_eq!(names.len(), 2, "{path}");
            assert_ne!(names[0], names[1], "{path}");
            for name in names {
                let (used, rest) = path.split_once(&format!("use {name}\n")).unwrap();
                assert!(used.contains(&format!("watch {name} p0\n")), "{path}");
                assert!(rest.contains(&format!("end {name}\n")), "{path}");
            }
        }
        assert_eq!(paths.count(), 1, "{visit}");
    }
    assert!(visits >= 2, "{mir}");
}

#[test]
fn a_shared_capture_uses_the_selected_parameter() {
    let source = "fn pick(v: i64, n: i64) -> i64 { const read = () => n; read() + v }\nfn main() {}\n";
    let (status, text) = check("closure_parameter_second", source);
    assert_eq!(status, Some(0), "{text}");
    let (status, mir) = decide("oc-mir", "closure_parameter_second", source);
    assert_eq!(status, Some(0), "{mir}");
    assert!(mir.lines().any(|l| l.trim().starts_with("watch n") && l.ends_with(" p1")), "{mir}");
}

#[test]
fn a_parameter_capture_does_not_hide_a_local_conflict() {
    let source = r#"fn probe(n: i64) -> i64 {
    var x = 1
    const read = () => n + x
    const write = () => { x = 2; x }
    read() + write()
}
fn main() { println("{probe(1)}") }
"#;
    let (status, text) = check("closure_parameter_conflict", source);
    assert_eq!(status, Some(1), "{text}");
    let line = text.lines().last().unwrap();
    assert!(line.starts_with("GATE3\treject\tPC ") && line.ends_with(":4:19\tE0601"), "{text}");
    let after = source
        .replace("    const write", "    const y = read()\n    const write")
        .replace("read() + write()", "y + write()");
    let (status, text) = check("closure_parameter_after", &after);
    assert_eq!(status, Some(0), "{text}");
}
