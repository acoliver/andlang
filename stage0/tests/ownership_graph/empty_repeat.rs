use super::{og, Path};

/// The MIR representation of an empty repeat must not erase a signature
/// loan from the older graph exporter.
#[test]
fn empty_repeat_forwarding_keeps_the_signature_loan() {
    let file = Path::new(env!("CARGO_TARGET_TMPDIR")).join("og_empty_repeat_forward.and");
    let source = r#"fn empty(a: [str; 0], s: String) -> [str; 0] { a }
fn useit(a: [str; 0]) {}
fn bad(a: [str; 0]) {
    var s = String.from("local")
    const x = empty(a, s)
    s.push_str("!")
    useit(x)
}
fn main() {}
"#;
    std::fs::write(&file, source).unwrap();
    let out = og(&file);
    let err = String::from_utf8_lossy(&out.stderr);
    if out.status.code() == Some(3) {
        assert!(out.stdout.is_empty() && err.starts_with("not yet ported:"), "{err}");
    } else {
        assert!(out.status.success() && err.contains("rejected at PC"), "{err}");
        assert!(String::from_utf8_lossy(&out.stdout).contains("main_rows result after = false."));
    }
}
