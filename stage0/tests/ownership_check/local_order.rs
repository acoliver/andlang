//! The order in which source locals are destroyed ([own.drop]): for every
//! two of a scope, or of all the scopes a jump leaves, which goes first.
use super::decide;
use std::collections::HashSet;

fn cleanup_counts(rest: &str) -> (usize, usize, usize, usize) {
    let fields: Vec<_> = rest.split('\t').collect();
    let number = |s: &str| {
        assert!(!s.is_empty() && s.bytes().all(|b| b.is_ascii_digit()), "{rest}");
        s.parse::<usize>().unwrap()
    };
    assert_eq!(fields.len(), 3, "{rest}");
    let graph = number(fields[0].strip_suffix(" graph").unwrap());
    let core = number(fields[1].strip_suffix(" core").unwrap());
    let counts = fields[2].strip_suffix(" noticed").unwrap();
    let (noticed, tried) = counts.split_once(" of ").unwrap();
    (graph, core, number(noticed), number(tried))
}

fn balance_counts(rest: &str) -> (usize, usize, usize, usize, usize) {
    let fields: Vec<_> = rest.split('\t').collect();
    let number = |s: &str| {
        assert!(!s.is_empty() && s.bytes().all(|b| b.is_ascii_digit()), "{rest}");
        s.parse::<usize>().unwrap()
    };
    assert_eq!(fields.len(), 4, "{rest}");
    let graph = number(fields[0].strip_suffix(" graph").unwrap());
    let core = number(fields[1].strip_suffix(" core").unwrap());
    let joint = number(fields[2].strip_suffix(" joint").unwrap());
    let counts = fields[3].strip_suffix(" noticed").unwrap();
    let (noticed, tried) = counts.split_once(" of ").unwrap();
    (graph, core, joint, number(noticed), number(tried))
}

fn check_balance(counts: (usize, usize, usize, usize, usize), empty: usize, text: &str) {
    let (graph, core, joint, noticed, tried) = counts;
    assert_eq!(joint, empty, "{text}");
    assert_eq!(noticed, 2 * (graph + core + joint), "{text}");
    assert_eq!(tried, noticed, "{text}");
}

fn retired_count(rest: &str) -> usize {
    let (n, _) = rest.split_once(" same\t").unwrap();
    let count = n.parse::<usize>().unwrap();
    let tried = 4 * count;
    assert_eq!(rest, format!("{count} same\t{tried} of {tried} noticed"));
    count
}

fn retirement_fields(rest: &str) -> [&str; 4] {
    let fields: [&str; 4] = rest.split('\t').collect::<Vec<_>>().try_into().unwrap();
    for field in &fields[..3] {
        assert!(!field.is_empty() && field.bytes().all(|b| b.is_ascii_digit()), "{rest}");
    }
    assert!(!fields[3].is_empty() && fields[3].bytes().all(|b| b == b'0' || b == b'1'), "{rest}");
    fields
}

/// Check retirement evidence before removing it from the historical drop output.
pub(super) fn retirement_evidence(text: &str) -> String {
    let mut count = None;
    let mut held = 0;
    let mut remaining = Vec::new();
    let mut detail_rows = HashSet::new();
    let mut core = 0;
    let mut cleanup = None;
    let mut balance = None;
    for line in text.lines() {
        if let Some(rest) = line.strip_prefix("RETIRE\t") {
            let fields = retirement_fields(rest);
            assert!(detail_rows.insert(fields), "duplicate RETIRE detail: {line}");
            held += usize::from(fields[3].contains('1'));
        } else if line.starts_with("COREEDGE\t") {
            assert!(line.ends_with("\t1\t1"), "{text}");
        } else if line.starts_with("COREMOVES\t") {
            core += 1;
            assert!(line.contains("\t0 core-only\t0 graph-only\t"), "{text}");
        } else if let Some(rest) = line.strip_prefix("RETIRED\t") {
            assert!(count.is_none(), "duplicate RETIRED line: {line}");
            count = Some(retired_count(rest));
        } else if let Some(rest) = line.strip_prefix("CLEANUP\t") {
            assert!(cleanup.is_none(), "duplicate CLEANUP line: {line}");
            cleanup = Some(cleanup_counts(rest));
        } else if let Some(rest) = line.strip_prefix("BALANCE\t") {
            assert!(balance.is_none(), "duplicate BALANCE line: {line}");
            balance = Some(balance_counts(rest));
        } else {
            remaining.push(line);
        }
    }
    assert_eq!(core, 1, "{text}");
    let count = count.expect("missing RETIRED line");
    assert_eq!(detail_rows.len(), count, "{text}");
    let (graph, cleanup_core, cleanup_noticed, cleanup_tried) = cleanup.expect("missing CLEANUP line");
    assert!(graph >= count, "{text}");
    assert!(cleanup_core >= count, "{text}");
    assert_eq!(cleanup_noticed, 3 * (graph + cleanup_core), "{text}");
    assert_eq!(cleanup_tried, cleanup_noticed, "{text}");
    check_balance(balance.expect("missing BALANCE line"), count - held, text);
    let drops = remaining.iter().find_map(|line| {
        line.strip_prefix("DROPS\t")
            .and_then(|rest| rest.split_whitespace().next())
            .and_then(|n| n.parse::<usize>().ok())
    });
    assert_eq!(Some(held), drops, "{text}");
    format!("{}\n", remaining.join("\n"))
}

/// Both paths reach the same return. x is empty on both visits, while
/// y differs. The four distinct states require five executions per side.
#[test]
fn an_empty_local_retires_once_on_each_visit_to_the_same_return() {
    let source = r#"fn probe(flag: bool) -> String {
    const x = "retired".to_string()
    const y = "branch".to_string()
    if flag { const z = take y; }
    return take x
}
fn main() {}
"#;
    let (code, text) = decide("oc-drops", "repeated-empty", source);
    assert_eq!(code, Some(0), "{text}");
    let rest = retirement_evidence(&text);
    for expected in [
        "RETIRE\t0\t1\t1\t0",
        "RETIRE\t0\t2\t1\t0",
        "RETIRE\t0\t2\t1\t1",
        "RETIRE\t0\t3\t0\t1",
        "RETIRED\t4 same\t16 of 16 noticed",
        "CLEANUP\t5 graph\t5 core\t30 of 30 noticed",
        "BALANCE\t1 graph\t1 core\t2 joint\t8 of 8 noticed",
    ] {
        assert!(text.lines().any(|line| line == expected), "expected {expected}: {text}");
    }
    assert!(rest.contains("DROPS\t2 same\t0 graph-only\t0 core-only\t0 skipped\n"), "{rest}");
}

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

#[test]
fn an_aborted_tuple_initializer_does_not_register_its_bindings() {
    let source = r#"fn f(flag: bool) -> usize {
    const (x, y) = if flag { return 0 } else { ("a".to_string(), "b".to_string()) }
    x.len() + y.len()
}
fn main() {}
"#;
    let (code, text) = decide("oc-drops", "aborted-tuple-binding", source);
    assert_eq!(code, Some(0), "{text}");
    let rest = retirement_evidence(&text);
    let states: Vec<_> = text.lines().filter(|line| line.starts_with("RETIRE\t")).collect();
    assert_eq!(states.len(), 2, "{text}");
    assert!(
        states.iter().all(|line| {
            let fields: Vec<_> = line.split('\t').collect();
            fields[1] == "0" && fields[3] == "0" && fields[4] == "1"
        }),
        "expected only held states at normal exit 0: {text}"
    );
    assert!(text.contains("RETIRED\t2 same\t8 of 8 noticed\n"), "{text}");
    assert!(text.contains("LOCALS\t1 same\t0 graph-only\t0 core-only\n"), "{text}");
    assert!(rest.contains("DROPS\t2 same\t0 graph-only\t0 core-only\t0 skipped\n"), "{rest}");
}
