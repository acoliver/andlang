//! JSON borrow witnesses for ordered operands.

use super::cli;

#[test]
fn json_locates_the_first_view_read_in_a_panic_message() {
    let path = "tests/compile_fail/own/live_view_panic_input.and";
    let out = cli(&["check", "--format=json", path]);
    assert_eq!(out.status.code(), Some(1));
    let text = std::str::from_utf8(&out.stderr).unwrap();
    let lines: Vec<_> = text.lines().collect();
    assert_eq!(lines.len(), 3, "{text}");
    assert!(lines.iter().all(|line| line.contains(r#""binding":"view""#)), "{text}");
    for (i, start, end, row, col) in [(0, 402, 416, 14, 27), (2, 758, 768, 28, 21)] {
        let later_use = format!(
            r#""later_use":{{"path":"{path}","start":{start},"end":{end},"line":{row},"column":{col}}}"#
        );
        assert!(lines[i].contains(&later_use), "{text}");
    }
    assert!(!lines[1].contains(r#""later_use":"#), "{text}");
}
