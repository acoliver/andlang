//! JSON borrow witnesses for ordered operands.

use super::cli;

#[test]
fn json_locates_the_first_view_read_in_a_panic_message() {
    let path = "tests/compile_fail/own/live_view_panic_input.and";
    let out = cli(&["check", "--format=json", path]);
    assert_eq!(out.status.code(), Some(1));
    let text = std::str::from_utf8(&out.stderr).unwrap();
    let lines: Vec<_> = text.lines().collect();
    assert_eq!(lines.len(), 4, "{text}");
    assert!(lines.iter().all(|line| line.contains(r#""binding":"view""#)), "{text}");
    for (i, start, end, row, col) in [(0, 436, 450, 15, 29), (2, 794, 804, 29, 21), (3, 962, 966, 36, 17)] {
        let later_use = format!(
            r#""later_use":{{"path":"{path}","start":{start},"end":{end},"line":{row},"column":{col}}}"#
        );
        assert!(lines[i].contains(&later_use), "{text}");
    }
    assert!(!lines[1].contains(r#""later_use":"#), "{text}");
}

#[test]
fn json_retains_index_reads_only_before_a_potentially_looping_index() {
    let path = "tests/compile_fail/own/live_view_element_index_prefix.and";
    let out = cli(&["check", "--format=json", path]);
    assert_eq!(out.status.code(), Some(1));
    let text = std::str::from_utf8(&out.stderr).unwrap();
    let lines: Vec<_> = text.lines().collect();
    assert_eq!(lines.len(), 2, "{text}");
    assert!(lines.iter().all(|line| line.contains(r#""code":"E0601""#)), "{text}");
    let later_use = format!(r#""later_use":{{"path":"{path}","start":392,"end":406,"line":13,"column":22}}"#);
    assert!(lines[0].contains(&later_use), "{text}");
    assert!(!lines[1].contains(r#""later_use":"#), "{text}");
}

#[test]
fn json_retains_rhs_reads_before_a_potentially_looping_assignment_index() {
    let path = "tests/compile_fail/own/live_view_assignment_index_prefix.and";
    let out = cli(&["check", "--format=json", path]);
    assert_eq!(out.status.code(), Some(1));
    let text = std::str::from_utf8(&out.stderr).unwrap();
    let lines: Vec<_> = text.lines().collect();
    assert_eq!(lines.len(), 3, "{text}");
    assert!(lines.iter().all(|line| line.contains(r#""code":"E0601""#)), "{text}");
    let later_use = format!(r#""later_use":{{"path":"{path}","start":450,"end":460,"line":14,"column":49}}"#);
    assert!(lines[0].contains(&later_use), "{text}");
    assert!(lines[1..].iter().all(|line| !line.contains(r#""later_use":"#)), "{text}");
}

#[test]
fn json_locates_interpolation_reads_only_before_a_potentially_looping_field() {
    let path = "tests/compile_fail/own/live_view_interpolation_prefix.and";
    let out = cli(&["check", "--format=json", path]);
    assert_eq!(out.status.code(), Some(1));
    let text = std::str::from_utf8(&out.stderr).unwrap();
    let lines: Vec<_> = text.lines().collect();
    assert_eq!(lines.len(), 2, "{text}");
    assert!(lines.iter().all(|line| line.contains(r#""code":"E0601""#)), "{text}");
    let later_use = format!(r#""later_use":{{"path":"{path}","start":341,"end":351,"line":12,"column":18}}"#);
    assert!(lines[0].contains(&later_use), "{text}");
    assert!(!lines[1].contains(r#""later_use":"#), "{text}");
}

#[test]
fn json_locates_ordered_reads_only_before_a_potentially_looping_operand() {
    for (fixture, start, end, row, column) in [
        ("array", 368, 378, 12, 33),
        ("tuple", 356, 366, 12, 21),
        ("struct", 416, 426, 14, 35),
        ("field", 416, 426, 14, 35),
        ("nested_field", 458, 468, 15, 49),
        ("inline_field", 508, 518, 15, 36),
        ("boxed_field", 578, 588, 16, 41),
        ("variant", 425, 435, 14, 40),
        ("repeat", 368, 378, 12, 33),
        ("binary", 350, 360, 12, 19),
        ("unary", 363, 373, 12, 32),
        ("convert", 362, 372, 12, 31),
        ("scalar_call", 402, 412, 13, 23),
        ("indirect_call", 388, 398, 12, 23),
        ("float_call", 353, 371, 12, 20),
        ("string_query", 371, 375, 12, 36),
        ("byte_at", 452, 462, 14, 45),
        ("contains", 461, 471, 14, 47),
        ("slice_index", 439, 449, 14, 38),
        ("subslice", 427, 441, 14, 26),
        ("string_slice", 402, 416, 13, 26),
        ("array_slice", 436, 450, 14, 26),
        ("array_index", 435, 445, 14, 38),
        ("boxed_index", 502, 512, 15, 41),
        ("boxed_slice", 503, 517, 15, 29),
        ("boxed_slice_base", 523, 537, 15, 29),
        ("temporary_array_index", 354, 369, 12, 19),
    ] {
        let path = format!("tests/compile_fail/own/live_view_{fixture}_prefix.and");
        let out = cli(&["check", "--format=json", &path]);
        assert_eq!(out.status.code(), Some(1));
        let text = std::str::from_utf8(&out.stderr).unwrap();
        let lines: Vec<_> = text.lines().collect();
        assert_eq!(lines.len(), 2, "{text}");
        assert!(lines.iter().all(|line| line.contains(r#""code":"E0601""#)), "{text}");
        let later_use = format!(
            r#""later_use":{{"path":"{path}","start":{start},"end":{end},"line":{row},"column":{column}}}"#
        );
        assert!(lines[0].contains(&later_use), "{text}");
        assert!(!lines[1].contains(r#""later_use":"#), "{text}");
    }
}

#[test]
fn json_preserves_statement_witness_past_fallthrough_interpolation() {
    let path = "tests/compile_fail/own/live_view_after_ordered_print.and";
    let out = cli(&["check", "--format=json", path]);
    assert_eq!(out.status.code(), Some(1));
    let text = std::str::from_utf8(&out.stderr).unwrap();
    let lines: Vec<_> = text.lines().collect();
    assert_eq!(lines.len(), 2, "{text}");
    assert!(lines.iter().all(|line| line.contains(r#""code":"E0601""#)), "{text}");
    let later_use = format!(r#""later_use":{{"path":"{path}","start":343,"end":356,"line":13,"column":5}}"#);
    assert!(lines[0].contains(&later_use), "{text}");
    assert!(!lines[1].contains(r#""later_use":"#), "{text}");
}
