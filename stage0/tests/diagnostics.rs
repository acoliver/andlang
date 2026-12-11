//! Secondary spans and suggested fixes ([tooling]): in JSON as `related`
//! and `fixes`, in human output as `note:` and `fix:` lines, and
//! `andlang check --fix`, which applies the machine-applicable fixes.

use std::path::PathBuf;
use std::process::Command;

fn scratch(name: &str, text: &str) -> PathBuf {
    let dir = PathBuf::from(env!("CARGO_TARGET_TMPDIR")).join("diagnostics");
    std::fs::create_dir_all(&dir).unwrap();
    let path = dir.join(name);
    std::fs::write(&path, text).unwrap();
    path
}

fn check(args: &[&str], path: &PathBuf) -> (String, i32) {
    let out = Command::new(env!("CARGO_BIN_EXE_andlang"))
        .arg("check")
        .args(args)
        .arg(path)
        .output()
        .expect("runs andlang");
    (String::from_utf8(out.stderr).unwrap(), out.status.code().unwrap_or(-1))
}

#[test]
fn a_use_after_move_points_at_the_move() {
    let path = scratch(
        "moved.and",
        "fn main() {\n    const s = String.new()\n    const t = s\n    println(\"{s}\")\n}\n",
    );
    let (json, _) = check(&["--format=json"], &path);
    assert!(json.contains(r#""code":"E0505""#), "{json}");
    assert!(json.contains(r#""related":[{"path":"#), "{json}");
    assert!(json.contains(r#""line":3,"column":15,"message":"moved here"}]"#), "{json}");
    let (human, _) = check(&[], &path);
    assert!(human.contains("= note: ") && human.contains("moved.and:3:15: moved here"), "{human}");
}

#[test]
fn a_duplicate_item_points_at_the_first_definition() {
    let path = scratch("duplicate.and", "fn f() {}\nfn f() {}\nfn main() {}\n");
    let (json, _) = check(&["--format=json"], &path);
    assert!(json.contains(r#""line":1,"column":4,"message":"first defined here""#), "{json}");
}

#[test]
fn let_has_a_machine_applicable_fix() {
    let text = "fn main() {\n    let x = 1\n    let mut y = 2\n    y += x\n}\n";
    let path = scratch("let.and", text);
    let (json, code) = check(&["--format=json"], &path);
    assert_eq!(code, 1);
    assert!(json.contains(r#""replacement":"const","applicability":"machine-applicable""#), "{json}");
    assert!(json.contains(r#""replacement":"var","applicability":"machine-applicable""#), "{json}");
    let (human, _) = check(&[], &path);
    assert!(human.contains("= fix: replace `let mut` with `var`"), "{human}");

    let (_, code) = check(&["--fix"], &path);
    assert_eq!(code, 1, "the first check still reports the errors");
    let fixed = std::fs::read_to_string(&path).unwrap();
    assert_eq!(fixed, "fn main() {\n    const x = 1\n    var y = 2\n    y += x\n}\n");
    assert_eq!(check(&[], &path), (String::new(), 0));
}

#[test]
fn a_fix_inside_an_interpolation_is_applied_there() {
    let text = "fn main() {\n    println(\"{let}\")\n}\n";
    let path = scratch("let_interpolated.and", text);
    let (json, code) = check(&["--format=json"], &path);
    assert_eq!(code, 1);
    assert!(json.contains(r#""start":26,"end":29,"line":2,"column":15,"replacement":"const""#), "{json}");
    let (_, code) = check(&["--fix"], &path);
    assert_eq!(code, 1);
    let fixed = std::fs::read_to_string(&path).unwrap();
    assert_eq!(fixed, "fn main() {\n    println(\"{const}\")\n}\n");
}

#[test]
fn a_fix_inside_a_multiline_string_is_not_offered() {
    let text = "fn main() {\n    const s = \"\"\"\n        {let}\n        \"\"\"\n    println(s)\n}\n";
    let path = scratch("let_multiline.and", text);
    let (json, code) = check(&["--format=json"], &path);
    assert_eq!(code, 1);
    assert!(json.contains(r#""code":"E0108""#) && !json.contains("fixes"), "{json}");
    let (_, code) = check(&["--fix"], &path);
    assert_eq!(code, 1);
    assert_eq!(std::fs::read_to_string(&path).unwrap(), text);
}

#[test]
fn fix_is_only_for_check() {
    let path = scratch("hello.and", "fn main() {}\n");
    let out = Command::new(env!("CARGO_BIN_EXE_andlang")).args(["run", "--fix"]).arg(&path).output().unwrap();
    assert_eq!(out.status.code(), Some(2));
}
