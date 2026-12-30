//! Regression for check-only move correspondence with overlapping source spans.
mod fixtures;

use std::path::{Path, PathBuf};
use std::process::Command;
use std::sync::OnceLock;

fn compiler() -> &'static Path {
    static EXE: OnceLock<PathBuf> = OnceLock::new();
    EXE.get_or_init(|| fixtures::build_stage1("andlang-moves-233"))
}

#[test]
fn overlapping_move_spans_keep_one_to_one_removal_controls() {
    let source = Path::new(env!("CARGO_TARGET_TMPDIR")).join("moves-233.and");
    std::fs::write(
        &source,
        r#"fn join(take a: String, take b: String) { println("{a}{b}") }
fn main() {
var s = "red".to_string()
join(take s, { s = "blue".to_string()
s })
}
"#,
    )
    .unwrap();
    let out = Command::new(compiler()).args(["oc-moves", source.to_str().unwrap()]).output().unwrap();
    let text = String::from_utf8_lossy(&out.stdout);
    assert_eq!(out.status.code(), Some(0), "{text}{}", String::from_utf8_lossy(&out.stderr));
    assert_eq!(text, "CONTROL\tmove removed\t4 of 4 noticed\nMOVES\t2 same\t0 flow-only\t0 graph-only\n");
}
