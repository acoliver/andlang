//! Secondary spans and suggested fixes ([tooling]): in JSON as `related`
//! and `fixes`, in human output as `note:` and `fix:` lines, and
//! `andlang check --fix`, which applies the machine-applicable fixes.
//!
//! The diagnostic-shape and `check --fix` application cases run on the
//! shared test compiler, so both compilers apply the fixes.

mod fixtures;

use fixtures::compiler::{command_for, selected};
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
    let sel = selected();
    let out = command_for(&sel).arg("check").args(args).arg(path).output().expect("runs andlang");
    (String::from_utf8(out.stderr).unwrap(), out.status.code().unwrap_or(-1))
}

fn check_rust(args: &[&str], path: &PathBuf) -> (String, i32) {
    let out = Command::new(env!("CARGO_BIN_EXE_andlang"))
        .arg("check")
        .args(args)
        .arg(path)
        .output()
        .expect("runs andlang");
    (String::from_utf8(out.stderr).unwrap(), out.status.code().unwrap_or(-1))
}

#[test]
fn an_unknown_method_receiver_points_at_the_name() {
    let path = scratch("receiver.and", r#"fn main() { const n = missing.len(); println("{n}") }"#);
    let args = &["--format=json"];
    for (json, status) in [check_rust(args, &path), check(args, &path)] {
        assert_eq!(status, 1, "{json}");
        assert_eq!(json.lines().count(), 1, "{json}");
        assert!(json.contains(r#""code":"E0305","message":"unknown name `missing`""#), "{json}");
        assert!(json.contains(r#""span":{"start":22,"end":29,"line":1,"column":23}"#), "{json}");
    }
}

#[test]
fn module_and_type_paths_are_not_method_receivers() {
    let path = scratch(
        "paths.and",
        r#"import std.path
struct S { n: i64 }
impl S { fn new() -> S { S { n: 1 } } }
fn main() {
    const p = path.join("a", "b")
    const s = S.new()
    const t = String.from("hi")
    println("{p} {s.n} {t.len()}")
}
"#,
    );
    assert_eq!(check_rust(&[], &path), (String::new(), 0));
    assert_eq!(check(&[], &path), (String::new(), 0));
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
    // The Rust oracle applies the same fixes and then checks clean.
    let rust_path = scratch("let-rust-oracle.and", text);
    assert_eq!(check_rust(&["--fix"], &rust_path).1, 1);
    assert_eq!(
        std::fs::read_to_string(&rust_path).unwrap(),
        "fn main() {\n    const x = 1\n    var y = 2\n    y += x\n}\n"
    );
    assert_eq!(check_rust(&[], &rust_path), (String::new(), 0));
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
    let rust_path = scratch("let_interpolated-rust-oracle.and", text);
    assert_eq!(check_rust(&["--fix"], &rust_path).1, 1);
    assert_eq!(std::fs::read_to_string(&rust_path).unwrap(), "fn main() {\n    println(\"{const}\")\n}\n");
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
    let rust_path = scratch("let_multiline-rust-oracle.and", text);
    assert_eq!(check_rust(&["--fix"], &rust_path).1, 1);
    assert_eq!(std::fs::read_to_string(&rust_path).unwrap(), text);
}

#[test]
fn fix_is_only_for_check() {
    let path = scratch("hello.and", "fn main() {}\n");
    let sel = selected();
    let out = command_for(&sel).args(["run", "--fix"]).arg(&path).output().unwrap();
    assert_eq!(out.status.code(), Some(2));
}

/// Compare the actual receiver span as well as the method name. The shared
/// JSON fixture harness compares this entire stream with the self-host.
#[test]
fn moved_receiver_points_to_the_consuming_method() {
    let path =
        PathBuf::from(env!("CARGO_MANIFEST_DIR")).join("../tests/compile_fail/own/consuming_receiver.and");
    let text = std::fs::read_to_string(&path).unwrap();
    let (json, status) = check(&["--format=json"], &path);
    assert_eq!(status, 1);
    let lines: Vec<_> = json.lines().collect();
    assert_eq!(lines.len(), 4, "{json}");
    for (line, receiver, method, number) in
        [(lines[0], "h.item", "finish", 17), (lines[1], "b", "finish", 21), (lines[2], "v", "expect", 25)]
    {
        let start = text.find(&format!("{receiver}.{method}(")).unwrap();
        let end = start + receiver.len();
        let note = format!("receiver consumed by `{method}` here");
        assert!(
            line.contains(&format!(
                "`{receiver}` was moved by `{method}` (which takes `self`) on line {number}"
            )),
            "{line}"
        );
        assert!(
            line.contains(&format!(
                r#""start":{start},"end":{end},"line":{number},"column":15,"message":"{note}""#
            )),
            "{line}"
        );
    }
    // Reinitialization ended the earlier move. The explicit take is the cause.
    assert!(lines[3].contains(r#""line":31,"column":15,"message":"moved here""#), "{json}");
    assert!(!lines[3].contains("finish"), "{json}");
    let (human, _) = check(&[], &path);
    assert!(human.contains("consuming_receiver.and:17:15: receiver consumed by `finish` here"), "{human}");
}
