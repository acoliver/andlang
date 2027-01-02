//! What `oc-drops` says is held where a foreign function is called or a
//! pointer to the bytes of text is taken.
use super::decide;
use std::collections::HashSet;

/// Every state is reported once, both sides have it, and the count agrees.
pub(super) fn check_boundaries(text: &str) {
    let held: Vec<_> = text.lines().filter(|line| line.starts_with("HELD\t")).collect();
    assert_eq!(held.iter().collect::<HashSet<_>>().len(), held.len(), "{text}");
    let summary = format!("BOUNDARIES\t{} same\t0 graph-only\t0 core-only", held.len());
    assert_eq!(
        text.lines().filter(|line| line.starts_with("BOUNDARIES\t")).collect::<Vec<_>>(),
        [summary],
        "{text}"
    );
}

/// The held parts at each boundary, without the checked expression IDs.
fn held(name: &str, source: &str) -> Vec<String> {
    let (code, text) = decide("oc-drops", name, source);
    assert_eq!(code, Some(0), "{text}");
    check_boundaries(&text);
    assert!(text.contains("\t0 skipped\n"), "{text}");
    let mut states: Vec<_> = text
        .lines()
        .filter_map(|line| line.strip_prefix("HELD\t"))
        .map(|rest| {
            let fields: Vec<_> = rest.split('\t').collect();
            format!("{} {}", fields[0], fields[3])
        })
        .collect();
    states.sort();
    states
}

const FOREIGN: &str = r#"extern "C" {
    fn atof(s: *u8) -> f64
    fn use_bytes(s: *u8, n: usize)
}
"#;

#[test]
fn backing_storage_is_held_at_each_foreign_call() {
    let source = r#"fn part(text: str) -> (*u8, usize) { (text.as_ptr(), text.len()) }
fn parse(text: str) -> f64 {
    const c = CString.new(text).unwrap()
    unsafe { atof(c.as_ptr()) }
}
fn main() {
    const s = "42".to_string()
    const (ptr, n) = part(s.as_str())
    unsafe { use_bytes(ptr, n) }
    const x = parse(s.as_str())
}
"#;
    assert_eq!(held("boundary-held", &format!("{FOREIGN}{source}")), ["0 -", "1 1:1", "2 0:1"]);
}

/// The checker accepts both, as it follows no raw pointer. Only the state
/// at the call tells them apart: every retirement is matched either way.
#[test]
fn storage_destroyed_before_a_foreign_call_is_reported_empty() {
    let program = |before: &str, after: &str| {
        format!(
            "{FOREIGN}fn eat(take s: String) {{}}\nfn main() {{\n    const s = \"42\".to_string()\n    const p = s.as_ptr()\n    {before}\n    unsafe {{ use_bytes(p, 2) }}\n    {after}\n}}\n"
        )
    };
    assert_eq!(held("boundary-late", &program("", "eat(take s)")), ["1 0:1", "1 0:1"]);
    assert_eq!(held("boundary-early", &program("eat(take s)", "")), ["1 0:0", "1 0:1"]);
}
