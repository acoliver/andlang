use std::path::PathBuf;
use std::process::Command;

fn check(name: &str, source: &str) -> (String, i32) {
    let dir = PathBuf::from(env!("CARGO_TARGET_TMPDIR")).join("discard-function");
    std::fs::create_dir_all(&dir).unwrap();
    let path = dir.join(format!("{name}.and"));
    std::fs::write(&path, source).unwrap();
    let output = Command::new(env!("CARGO_BIN_EXE_andlang"))
        .args(["check", "--error-format=short"])
        .arg(path)
        .output()
        .expect("runs andlang");
    (String::from_utf8(output.stderr).unwrap(), output.status.code().unwrap_or(-1))
}

#[test]
fn unit_function_discards_its_tail_and_warns_only_for_implicit_plain_values() {
    let (stderr, status) =
        check("unit-tail", "fn explicit() -> () { 7 }\nfn implicit() { 8 }\nfn contracted() -> ()\n    ensures true\n{ 9 }\nfn main() {}\n");
    assert_eq!(status, 0, "{stderr}");
    assert!(!stderr.contains("E0401"), "{stderr}");
    assert_eq!(stderr.matches("W0501").count(), 1, "{stderr}");
}

#[test]
fn non_unit_and_generic_results_keep_their_body_errors() {
    let (stderr, status) =
        check("non-unit-generic", "fn non_unit() -> i32 {}\nfn generic() -> Option[()] {}\nfn main() {}\n");
    assert_eq!(status, 1, "{stderr}");
    assert_eq!(stderr.matches("E0401").count(), 2, "{stderr}");
    assert!(!stderr.contains("W0501"), "{stderr}");
}

#[test]
fn discarded_call_values_only_warn_for_results() {
    let (stderr, status) = check(
        "effects",
        r#"fn record(mut seen: Set[i64], x: i64) { seen.insert(x) }
fn fallible() -> Result[i64, i64] { Ok(1) }
fn main() { var seen = Set[i64].new(); record(mut seen, 1); fallible() }
"#,
    );
    assert_eq!(status, 0, "{stderr}");
    assert_eq!(stderr.matches("W1001").count(), 1, "{stderr}");
    assert!(!stderr.contains("W0501"), "{stderr}");
}

#[test]
fn a_type_parameter_instantiated_as_unit_is_not_a_discard_boundary() {
    let (stderr, status) =
        check("instantiated", "fn wrong[T](take value: T) -> T { 9 }\nfn main() { wrong[()](()) }\n");
    assert_eq!(status, 1, "{stderr}");
    assert!(stderr.contains("E0401"), "{stderr}");
}

#[test]
fn loop_discards_the_complete_tail_but_not_its_branch_types_or_loans() {
    let (stderr, status) = check(
        "loop-tail",
        r#"fn fallible() -> Result[i64, i64] { Ok(1) }
fn main() {
    var i = 0
    while i < 2 { i += 1; 13 }
    for j in 0..2 { fallible() }
}
"#,
    );
    assert_eq!(status, 0, "{stderr}");
    assert_eq!(stderr.matches("W1001").count(), 1, "{stderr}");
    assert!(!stderr.contains("W0501"), "{stderr}");
    let (stderr, status) = check("loop-branches", "fn main() { loop { if true { 1 } else { false } } }");
    assert_eq!(status, 1, "{stderr}");
    assert!(stderr.contains("E0401"), "{stderr}");
    let (stderr, status) = check(
        "loop-loan",
        r#"fn pin(s: String) -> ref String { s }
fn main() {
    var s = "payload".to_string()
    while s.len() > 0 { const v = pin(s); s.clear(); v.len() }
}
"#,
    );
    assert_eq!(status, 1, "{stderr}");
    assert!(stderr.contains("E0601") && !stderr.contains("E0401"), "{stderr}");
}

#[test]
fn one_armed_if_discards_after_type_checking() {
    let (stderr, status) = check("guard-value", "fn main() { if true { 3 } }");
    assert_eq!(status, 0, "{stderr}");
    assert!(stderr.is_empty(), "{stderr}");
    let (stderr, status) = check(
        "guard-loan",
        r#"fn text(x: String) -> str { x.as_str() }
fn show(s: str, n: i64) -> usize { s.len() }
fn main() { var x = String.new(); if true { show(text(x), { x = String.new(); 0 }) } }
"#,
    );
    assert_eq!(status, 1, "{stderr}");
    assert!(stderr.contains("E0603") && !stderr.contains("E0401"), "{stderr}");
}
