//! Regression for check-only move correspondence with overlapping source spans.
mod fixtures;

use std::path::{Path, PathBuf};
use std::process::Command;
use std::sync::OnceLock;

fn compiler() -> &'static Path {
    static EXE: OnceLock<PathBuf> = OnceLock::new();
    EXE.get_or_init(|| fixtures::build_stage1("andlang-moves-233"))
}

fn assert_move_counts(name: &str, source: &str, expected: &str) {
    let file = Path::new(env!("CARGO_TARGET_TMPDIR")).join(format!("moves-233-{name}.and"));
    std::fs::write(&file, source).unwrap();
    let out = Command::new(compiler()).args(["oc-moves", file.to_str().unwrap()]).output().unwrap();
    let text = String::from_utf8_lossy(&out.stdout);
    assert_eq!(out.status.code(), Some(0), "{text}{}", String::from_utf8_lossy(&out.stderr));
    assert_eq!(text, expected);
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
    );
}
