//! Regression for check-only move correspondence with overlapping source spans.
mod fixtures;

use std::path::{Path, PathBuf};
use std::process::Command;
use std::sync::OnceLock;

fn compiler() -> &'static Path {
    static EXE: OnceLock<PathBuf> = OnceLock::new();
    EXE.get_or_init(|| fixtures::build_stage1("andlang-moves-233"))
}

fn assert_coreedges(text: &str, jumps: usize, projected: bool) {
    use std::collections::HashSet;
    let mut operations = HashSet::new();
    let mut pairs = HashSet::new();
    let mut edges = HashSet::new();
    for line in text.lines().filter(|line| line.starts_with("COREEDGE\t")) {
        let fields: Vec<_> = line.split('\t').collect();
        assert_eq!(fields.len(), 11, "{line}");
        operations.insert((fields[1], fields[2], fields[3], fields[4]));
        assert_eq!(fields[3], if projected { "0" } else { "root" }, "{line}");
        let missing = fields[5].parse::<usize>().unwrap();
        let excess = fields[6].parse::<usize>().unwrap();
        assert!(missing != excess && missing != 0 && excess != 0, "{line}");
        assert!(pairs.insert((missing, excess)), "duplicate substitution: {line}");
        edges.extend([missing, excess]);
        assert_eq!(&fields[7..], ["4", "3", "1", "1"], "{line}");
    }
    assert_eq!(operations.len(), 1, "{text}");
    assert_eq!(edges.len(), 3, "{text}");
    assert_eq!(edges.iter().filter(|&&edge| edge % 2 == 1).count(), jumps, "{text}");
    assert_eq!(pairs.len(), 6, "{text}");
}

fn assert_move_counts(
    name: &str,
    source: &str,
    expected: &str,
    expected_coremoves: &str,
    jumps: usize,
    projected: bool,
) {
    let file = Path::new(env!("CARGO_TARGET_TMPDIR")).join(format!("moves-233-{name}.and"));
    std::fs::write(&file, source).unwrap();
    let out = Command::new(compiler())
        .current_dir(fixtures::root())
        .args(["oc-moves", file.to_str().unwrap()])
        .output()
        .unwrap();
    let text = String::from_utf8_lossy(&out.stdout);
    assert_eq!(out.status.code(), Some(0), "{text}{}", String::from_utf8_lossy(&out.stderr));
    assert_eq!(text, expected);

    let out = Command::new(compiler())
        .current_dir(fixtures::root())
        .args(["oc-drops", file.to_str().unwrap()])
        .output()
        .unwrap();
    let drops_text = String::from_utf8_lossy(&out.stdout);
    assert_eq!(out.status.code(), Some(0), "{drops_text}{}", String::from_utf8_lossy(&out.stderr));
    let drops: Vec<_> = drops_text.lines().filter(|line| line.starts_with("DROPS\t")).collect();
    assert_eq!(drops.len(), 1, "{drops_text}");
    assert!(drops[0].ends_with("\t0 graph-only\t0 core-only\t0 skipped"), "{drops_text}");
    let coremoves: Vec<_> = drops_text.lines().filter(|line| line.starts_with("COREMOVES\t")).collect();
    assert_eq!(coremoves, [expected_coremoves]);
    if jumps == 0 {
        assert!(!drops_text.lines().any(|line| line.starts_with("COREEDGE\t")), "{drops_text}");
    } else {
        assert_coreedges(&drops_text, jumps, projected);
    }
}

#[test]
fn overlapping_move_spans_keep_one_to_one_removal_controls() {
    assert_move_counts(
        "overlapping-spans",
        r#"fn join(take a: String, take b: String) { println("{a}{b}") }
fn main() {
    var s = "red".to_string()
    join(take s, { s = "blue".to_string()
    s })
}
"#,
        "CONTROL\tmove removed\t4 of 4 noticed\nEDGES\t0 of 0 noticed\nMOVES\t2 same\t0 flow-only\t0 graph-only\t0 skipped\n",
        "COREMOVES\t2 same\t0 core-only\t0 graph-only\t4 of 4 removed\t0 of 0 relabelled",
        0,
        false,
    );
}

#[test]
fn prebranch_and_deferred_moves_match_on_two_breaks() {
    assert_move_counts(
        "two-breaks",
        r#"fn consume(take value: String) {}
fn test(a: bool, b: bool) {
    const before = "before".to_string()
    consume(take before)
    loop {
        const last = "last".to_string()
        defer { consume(take last) }
        if a { break }
        if b { break }
    }
}
fn main() {}
"#,
        "CONTROL\tmove removed\t8 of 8 noticed\nEDGES\t6 of 6 noticed\nMOVES\t4 same\t0 flow-only\t0 graph-only\t0 skipped\n",
        "COREMOVES\t4 same\t0 core-only\t0 graph-only\t8 of 8 removed\t6 of 6 relabelled",
        2,
        false,
    );
}

#[test]
fn projected_deferred_move_after_nested_break_matches_three_exits() {
    assert_move_counts(
        "projected-three-exits",
        r#"struct Pair { first: String, second: String }
fn consume(take value: String) {}
fn test(a: bool, b: bool) {
    const before = "before".to_string()
    consume(take before)
    loop {
        const last = Pair { first: "first".to_string(), second: "second".to_string() }
        defer {
            while a { break }
            consume(take last.first)
        }
        if a { break }
        if b { break }
    }
}
fn main() {}
"#,
        "CONTROL\tmove removed\t8 of 8 noticed\nEDGES\t6 of 6 noticed\nMOVES\t4 same\t0 flow-only\t0 graph-only\t0 skipped\n",
        "COREMOVES\t4 same\t0 core-only\t0 graph-only\t8 of 8 removed\t6 of 6 relabelled",
        2,
        true,
    );
}

#[test]
fn forced_return_break_and_continue_moves_match_without_fallthrough() {
    assert_move_counts(
        "forced-exits",
        r#"fn consume(take value: String) {}
fn test(a: bool, b: bool) {
    const before = "before".to_string()
    consume(take before)
    loop {
        const last = "last".to_string()
        defer { consume(take last) }
        if a { return }
        if b { break }
        continue
    }
}
fn main() {}
"#,
        "CONTROL\tmove removed\t8 of 8 noticed\nEDGES\t6 of 6 noticed\nMOVES\t4 same\t0 flow-only\t0 graph-only\t0 skipped\n",
        "COREMOVES\t4 same\t0 core-only\t0 graph-only\t8 of 8 removed\t6 of 6 relabelled",
        3,
        false,
    );
}

#[test]
fn explicit_take_keeps_the_move_witness_on_a_copy_read() {
    let source = r#"struct Pair { n: i32, text: String }
fn consume(take n: i32, take text: String) {}
fn main() {
    const p = Pair { n: 3, text: "one".to_string() }
    const first = take p.n
    consume(take first, take p.text)
}
"#;
    assert_move_counts(
        "copy-field",
        source,
        "CONTROL\tmove removed\t6 of 6 noticed\nEDGES\t0 of 0 noticed\nMOVES\t3 same\t0 flow-only\t0 graph-only\t0 skipped\n",
        "COREMOVES\t3 same\t0 core-only\t0 graph-only\t6 of 6 removed\t0 of 0 relabelled",
        0,
        true,
    );
    let file = Path::new(env!("CARGO_TARGET_TMPDIR")).join("moves-233-copy-reuse.and");
    std::fs::write(&file, source.replace("take first", "take p.n")).unwrap();
    let out = Command::new(compiler())
        .current_dir(fixtures::root())
        .args(["check", "--error-format=short", file.to_str().unwrap()])
        .output()
        .unwrap();
    let diagnostic = String::from_utf8_lossy(&out.stderr);
    assert_eq!(out.status.code(), Some(1), "{diagnostic}");
    assert!(diagnostic.contains(":6:13: error[E0505]"), "{diagnostic}");
}

#[test]
fn binding_alternatives_sharing_one_body_match_one_removal() {
    assert_move_counts(
        "binding-or-pattern",
        r#"enum Choice { A(i32), B(i32) }
fn consume(take value: String) {}
fn probe(c: Choice, take s: String) -> i32 {
    match c {
        .A(n) | .B(n) => { consume(take s); n },
    }
}
fn main() {}"#,
        "CONTROL\tmove removed\t2 of 2 noticed\nEDGES\t0 of 0 noticed\nMOVES\t1 same\t0 flow-only\t0 graph-only\t0 skipped\n",
        "COREMOVES\t1 same\t0 core-only\t0 graph-only\t2 of 2 removed\t0 of 0 relabelled",
        0,
        false,
    );
}

#[test]
fn nested_binding_alternatives_match_one_removal() {
    assert_move_counts(
        "nested-binding-or-pattern",
        r#"enum Choice { A(i32), B(i32) }
fn consume(take value: String) {}
fn probe(outer: Choice, inner: Choice, take s: String) -> i32 {
    match outer {
        .A(outer_n) | .B(outer_n) => match inner {
            .A(inner_n) | .B(inner_n) => { consume(take s); outer_n + inner_n },
        },
    }
}
fn main() {}"#,
        "CONTROL\tmove removed\t2 of 2 noticed\nEDGES\t0 of 0 noticed\nMOVES\t1 same\t0 flow-only\t0 graph-only\t0 skipped\n",
        "COREMOVES\t1 same\t0 core-only\t0 graph-only\t2 of 2 removed\t0 of 0 relabelled",
        0,
        false,
    );
}

#[test]
fn a_take_under_a_projection_is_a_move() {
    let one = "CONTROL\tmove removed\t2 of 2 noticed\nEDGES\t0 of 0 noticed\nMOVES\t1 same\t0 flow-only\t0 graph-only\t0 skipped\n";
    let core = "COREMOVES\t1 same\t0 core-only\t0 graph-only\t2 of 2 removed\t0 of 0 relabelled";
    for (name, place) in [("projected-take", "(take f).n"), ("projected-take-nested", "(take f).p.n")] {
        let source = format!(
            r#"struct P {{ n: i64 }}
struct F {{ text: String, n: i64, p: P }}
fn main() {{
    const f = F {{ text: "red".to_string(), n: 5, p: P {{ n: 6 }} }}
    const n = {place}
    println("{{n}}")
}}
"#
        );
        assert_move_counts(name, &source, one, core, 0, false);
    }
}

#[test]
fn a_binding_else_moves_its_parts_once_on_every_side() {
    let root = fixtures::root();
    let run = root.join("tests/run");
    for (file, moves) in [("own/let_else_unmatched.and", 7), ("drop/drop_paths.and", 2)] {
        let path = run.join(file);
        let out = Command::new(compiler())
            .args(["oc-moves", path.to_str().unwrap()])
            .current_dir(&root)
            .output()
            .unwrap();
        let text = String::from_utf8_lossy(&out.stdout);
        assert_eq!(out.status.code(), Some(0), "{file}: {text}");
        let want = format!("MOVES\t{moves} same\t0 flow-only\t0 graph-only\t0 skipped");
        assert_eq!(text.lines().last(), Some(want.as_str()), "{file}");

        let out = Command::new(compiler())
            .args(["oc-drops", path.to_str().unwrap()])
            .current_dir(&root)
            .output()
            .unwrap();
        let text = String::from_utf8_lossy(&out.stdout);
        let want = format!("COREMOVES\t{moves} same\t0 core-only\t0 graph-only\t");
        assert!(text.lines().any(|line| line.starts_with(&want)), "{file}: {text}");
    }
}
