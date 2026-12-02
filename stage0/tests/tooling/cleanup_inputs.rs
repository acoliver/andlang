//! JSON borrow witnesses for inputs to structured cleanup plans.

use super::cli;

#[test]
fn json_omits_outer_read_when_inner_assignment_cleanup_can_loop() {
    let path = "tests/compile_fail/own/live_view_across_potentially_looping_assignment_cleanup.and";
    let out = cli(&["check", "--format=json", path]);
    assert_eq!(out.status.code(), Some(1));
    let text = std::str::from_utf8(&out.stderr).unwrap();
    assert_eq!(text.lines().count(), 1, "{text}");
    assert!(text.contains(r#""code":"E0601""#), "{text}");
    assert!(text.contains(r#""live_borrow":"`saved`","binding":"saved""#), "{text}");
    assert!(!text.contains(r#""later_use""#), "{text}");
}

#[test]
fn json_cites_outer_read_across_forwarded_assignment_cleanups() {
    let path = "tests/compile_fail/own/live_view_across_forwarded_assignment_cleanups.and";
    let out = cli(&["check", "--format=json", path]);
    assert_eq!(out.status.code(), Some(1));
    let text = std::str::from_utf8(&out.stderr).unwrap();
    assert_eq!(text.lines().count(), 1, "{text}");
    assert!(text.contains(r#""code":"E0601""#), "{text}");
    assert!(text.contains(r#""live_borrow":"`saved`","binding":"saved""#), "{text}");
    let later_use = format!(r#""later_use":{{"path":"{path}","start":332,"end":346,"line":10,"column":17}}"#);
    assert!(text.contains(&later_use), "{text}");
}

#[test]
fn json_identifies_deferred_borrow_after_index_return_discards_rhs() {
    let path = "tests/compile_fail/own/live_deferred_slice_after_discarding_assignment_rhs.and";
    let out = cli(&["check", "--format=json", path]);
    assert_eq!(out.status.code(), Some(1));
    let text = std::str::from_utf8(&out.stderr).unwrap();
    assert_eq!(text.lines().count(), 1, "{text}");
    assert!(text.contains(r#""code":"E0603""#), "{text}");
    assert!(
        text.contains(r#""operation":"assign","owner":"data","live_borrow":"`saved`","binding":"saved""#),
        "{text}"
    );
    let creation = format!(r#""creation":{{"path":"{path}","start":345,"end":353,"line":9,"column":19}}"#);
    assert!(text.contains(&creation), "{text}");
}

#[test]
fn json_identifies_named_aggregate_retained_through_assignment_index() {
    let path = "tests/compile_fail/own/live_named_aggregate_rhs_through_assignment_index.and";
    let out = cli(&["check", "--format=json", path]);
    assert_eq!(out.status.code(), Some(1));
    let text = std::str::from_utf8(&out.stderr).unwrap();
    assert_eq!(text.lines().count(), 1, "{text}");
    assert!(text.contains(r#""code":"E0603""#), "{text}");
    assert!(text
        .contains(r#""operation":"assign","owner":"data","live_borrow":"`captured`","binding":"captured""#));
    let binding =
        format!(r#""binding_decl":{{"path":"{path}","start":546,"end":554,"line":14,"column":15}}"#);
    assert!(text.contains(&binding), "{text}");
}

#[test]
fn json_cites_forwarded_view_needed_for_cleanup_before_index_return() {
    let path = "tests/compile_fail/own/live_forwarded_match_view_before_index_return.and";
    let out = cli(&["check", "--format=json", path]);
    assert_eq!(out.status.code(), Some(1));
    let text = std::str::from_utf8(&out.stderr).unwrap();
    assert_eq!(text.lines().count(), 1, "{text}");
    assert!(text.contains(r#""code":"E0601""#), "{text}");
    assert!(text.contains(r#""live_borrow":"the outgoing result","binding":null"#), "{text}");
    let creation = format!(r#""creation":{{"path":"{path}","start":511,"end":525,"line":14,"column":21}}"#);
    assert!(text.contains(&creation), "{text}");
}

#[test]
fn json_cites_guaranteed_reads_in_direct_input_returns() {
    let path = "tests/compile_fail/own/live_view_before_direct_input_return.and";
    let out = cli(&["check", "--format=json", path]);
    assert_eq!(out.status.code(), Some(1));
    let text = std::str::from_utf8(&out.stderr).unwrap();
    let lines: Vec<_> = text.lines().collect();
    assert_eq!(lines.len(), 3, "{text}");
    assert!(lines.iter().all(|line| line.contains(r#""code":"E0601""#)), "{text}");
    for (diagnostic, (start, end, line, column)) in lines.iter().zip([(389, 399, 12, 33), (622, 632, 22, 29)])
    {
        let operand = format!(
            r#""later_use":{{"path":"{path}","start":{start},"end":{end},"line":{line},"column":{column}}}"#
        );
        assert!(diagnostic.contains(&operand), "{diagnostic}");
    }
    assert!(!lines[2].contains(r#""later_use""#), "{text}");
}

#[test]
fn json_locates_enclosing_defer_read_on_reference_index_guard_return() {
    let path = "tests/compile_fail/own/live_enclosing_defer_on_reference_index_guard_return.and";
    let out = cli(&["check", "--format=json", path]);
    assert_eq!(out.status.code(), Some(1));
    let text = std::str::from_utf8(&out.stderr).unwrap();
    assert_eq!(text.lines().count(), 1, "{text}");
    assert!(text.contains(r#""code":"E0601""#), "{text}");
    assert!(text.contains(r#""live_borrow":"`view`","binding":"view""#), "{text}");
    let later_use = format!(r#""later_use":{{"path":"{path}","start":316,"end":329,"line":9,"column":13}}"#);
    assert!(text.contains(&later_use), "{text}");
}

#[test]
fn json_cites_first_index_before_a_possible_exit_but_not_a_later_read() {
    let path = "tests/compile_fail/own/live_view_before_exiting_reference_index.and";
    let out = cli(&["check", "--format=json", path]);
    assert_eq!(out.status.code(), Some(1));
    let text = std::str::from_utf8(&out.stderr).unwrap();
    let lines: Vec<_> = text.lines().collect();
    assert_eq!(lines.len(), 5, "{text}");
    assert!(lines.iter().all(|line| line.contains(r#""code":"E0601""#)), "{text}");
    let index = format!(r#""later_use":{{"path":"{path}","start":528,"end":542,"line":15,"column":22}}"#);
    assert!(lines[0].contains(&index), "{text}");
    assert!(!lines[1].contains(r#""later_use""#), "{text}");
    let condition =
        format!(r#""later_use":{{"path":"{path}","start":1178,"end":1193,"line":41,"column":25}}"#);
    assert!(lines[2].contains(&condition), "{text}");
    let scrutinee =
        format!(r#""later_use":{{"path":"{path}","start":1469,"end":1484,"line":51,"column":28}}"#);
    assert!(lines[3].contains(&scrutinee), "{text}");
    assert!(!lines[4].contains(r#""later_use""#), "{text}");
}

#[test]
fn json_distinguishes_defer_registration_from_cleanup_in_break_operand() {
    let path = "tests/compile_fail/own/live_view_break_block_defer_input.and";
    let out = cli(&["check", "--format=json", path]);
    assert_eq!(out.status.code(), Some(1));
    let text = std::str::from_utf8(&out.stderr).unwrap();
    let lines: Vec<_> = text.lines().collect();
    assert_eq!(lines.len(), 3, "{text}");
    assert!(lines.iter().all(|line| line.contains(r#""code":"E0601""#)), "{text}");
    let operand = format!(r#""later_use":{{"path":"{path}","start":438,"end":448,"line":15,"column":13}}"#);
    assert!(lines[0].contains(&operand), "{text}");
    assert!(lines[1..].iter().all(|line| !line.contains(r#""later_use""#)), "{text}");
}

#[test]
fn json_locates_read_after_defer_registration_but_not_after_cleanup() {
    let path = "tests/compile_fail/own/live_view_return_block_defer_input.and";
    let out = cli(&["check", "--format=json", path]);
    assert_eq!(out.status.code(), Some(1));
    let text = std::str::from_utf8(&out.stderr).unwrap();
    let lines: Vec<_> = text.lines().collect();
    assert_eq!(lines.len(), 3, "{text}");
    assert!(lines.iter().all(|line| line.contains(r#""code":"E0601""#)), "{text}");
    let operand = format!(r#""later_use":{{"path":"{path}","start":389,"end":399,"line":14,"column":9}}"#);
    assert!(lines[0].contains(&operand), "{text}");
    assert!(lines[1..].iter().all(|line| !line.contains(r#""later_use""#)), "{text}");
}

#[test]
fn json_locates_first_reference_index_in_return_block() {
    let path = "tests/compile_fail/own/live_view_return_block_reference_index.and";
    let out = cli(&["check", "--format=json", path]);
    assert_eq!(out.status.code(), Some(1));
    let text = std::str::from_utf8(&out.stderr).unwrap();
    let lines: Vec<_> = text.lines().collect();
    assert_eq!(lines.len(), 2, "{text}");
    assert!(lines.iter().all(|line| line.contains(r#""code":"E0601""#)), "{text}");
    let index = format!(r#""later_use":{{"path":"{path}","start":396,"end":410,"line":13,"column":26}}"#);
    assert!(lines[0].contains(&index), "{text}");
    assert!(!lines[1].contains(r#""later_use""#), "{text}");
}

#[test]
fn json_locates_first_reference_index_in_same_scope() {
    let path = "tests/compile_fail/own/live_view_same_scope_reference_index.and";
    let out = cli(&["check", "--format=json", path]);
    assert_eq!(out.status.code(), Some(1));
    let text = std::str::from_utf8(&out.stderr).unwrap();
    let lines: Vec<_> = text.lines().collect();
    assert_eq!(lines.len(), 2, "{text}");
    assert!(lines.iter().all(|line| line.contains(r#""code":"E0601""#)), "{text}");
    let index = format!(r#""later_use":{{"path":"{path}","start":367,"end":381,"line":12,"column":22}}"#);
    assert!(lines[0].contains(&index), "{text}");
    assert!(!lines[1].contains(r#""later_use""#), "{text}");
}

#[test]
fn json_locates_break_operand_across_inert_cleanup_scopes() {
    let path = "tests/compile_fail/own/live_view_direct_cleanup_break_input.and";
    let out = cli(&["check", "--format=json", path]);
    assert_eq!(out.status.code(), Some(1));
    let text = std::str::from_utf8(&out.stderr).unwrap();
    assert_eq!(text.lines().count(), 1, "{text}");
    assert!(text.contains(r#""code":"E0601""#), "{text}");
    let operand = format!(r#""later_use":{{"path":"{path}","start":429,"end":439,"line":15,"column":23}}"#);
    assert!(text.contains(&operand), "{text}");
}

#[test]
fn json_locates_first_input_across_direct_cleanup_scopes() {
    let path = "tests/compile_fail/own/live_view_direct_cleanup_entry_input.and";
    let out = cli(&["check", "--format=json", path]);
    assert_eq!(out.status.code(), Some(1));
    let text = std::str::from_utf8(&out.stderr).unwrap();
    let lines: Vec<_> = text.lines().collect();
    assert_eq!(lines.len(), 3, "{text}");
    assert!(lines.iter().all(|line| line.contains(r#""code":"E0601""#)), "{text}");
    let initializer =
        format!(r#""later_use":{{"path":"{path}","start":361,"end":371,"line":13,"column":24}}"#);
    assert!(lines[0].contains(&initializer), "{text}");
    assert!(!lines[1].contains(r#""later_use""#), "{text}");
    let operand = format!(r#""later_use":{{"path":"{path}","start":927,"end":937,"line":39,"column":20}}"#);
    assert!(lines[2].contains(&operand), "{text}");
}

#[test]
fn json_locates_first_index_after_inline_field_but_not_second_index() {
    let path = "tests/compile_fail/own/live_view_across_projected_reference_index.and";
    let out = cli(&["check", "--format=json", path]);
    assert_eq!(out.status.code(), Some(1));
    let text = std::str::from_utf8(&out.stderr).unwrap();
    let lines: Vec<_> = text.lines().collect();
    assert_eq!(lines.len(), 2, "{text}");
    assert!(lines.iter().all(|line| line.contains(r#""code":"E0601""#)), "{text}");
    let index = format!(r#""later_use":{{"path":"{path}","start":618,"end":632,"line":17,"column":36}}"#);
    assert!(lines[0].contains(&index), "{text}");
    assert!(!lines[1].contains(r#""later_use""#), "{text}");
}

#[test]
fn json_locates_first_reference_index_in_forwarded_block() {
    let path = "tests/compile_fail/own/live_view_across_forwarded_reference_index.and";
    let out = cli(&["check", "--format=json", path]);
    assert_eq!(out.status.code(), Some(1));
    let text = std::str::from_utf8(&out.stderr).unwrap();
    assert_eq!(text.lines().count(), 1, "{text}");
    assert!(text.contains(r#""code":"E0601""#), "{text}");
    let index = format!(r#""later_use":{{"path":"{path}","start":560,"end":574,"line":16,"column":34}}"#);
    assert!(text.contains(&index), "{text}");
}

#[test]
fn json_prefers_assignment_rhs_to_target_index_in_forwarded_block() {
    let path = "tests/compile_fail/own/live_view_across_forwarded_indexed_assignment.and";
    let out = cli(&["check", "--format=json", path]);
    assert_eq!(out.status.code(), Some(1));
    let text = std::str::from_utf8(&out.stderr).unwrap();
    let lines: Vec<_> = text.lines().collect();
    assert_eq!(lines.len(), 2, "{text}");
    assert!(lines.iter().all(|line| line.contains(r#""code":"E0601""#)), "{text}");
    let rhs = format!(r#""later_use":{{"path":"{path}","start":563,"end":573,"line":16,"column":43}}"#);
    assert!(lines[0].contains(&rhs), "{text}");
    assert!(!lines[1].contains(r#""later_use""#), "{text}");
}

#[test]
fn json_locates_first_assignment_rhs_in_forwarded_block() {
    let path = "tests/compile_fail/own/live_view_across_forwarded_assignment.and";
    let out = cli(&["check", "--format=json", path]);
    assert_eq!(out.status.code(), Some(1));
    let text = std::str::from_utf8(&out.stderr).unwrap();
    let lines: Vec<_> = text.lines().collect();
    assert_eq!(lines.len(), 4, "{text}");
    assert!(lines.iter().all(|line| line.contains(r#""code":"E0601""#)), "{text}");
    let assignment =
        format!(r#""later_use":{{"path":"{path}","start":605,"end":615,"line":18,"column":26}}"#);
    let compound =
        format!(r#""later_use":{{"path":"{path}","start":2075,"end":2085,"line":75,"column":27}}"#);
    assert!(lines[0].contains(&assignment), "{text}");
    assert!(!lines[1].contains(r#""later_use""#), "{text}");
    assert!(!lines[2].contains(r#""later_use""#), "{text}");
    assert!(lines[3].contains(&compound), "{text}");
}

#[test]
fn json_locates_condition_but_not_branch_read_in_borrowed_break_operand() {
    let path = "tests/compile_fail/own/live_view_borrowed_break_condition.and";
    let out = cli(&["check", "--format=json", path]);
    assert_eq!(out.status.code(), Some(1));
    let text = std::str::from_utf8(&out.stderr).unwrap();
    let lines: Vec<_> = text.lines().collect();
    assert_eq!(lines.len(), 2, "{text}");
    assert!(lines.iter().all(|line| line.contains(r#""code":"E0601""#)), "{text}");
    let condition = format!(r#""later_use":{{"path":"{path}","start":507,"end":522,"line":16,"column":16}}"#);
    assert!(lines[0].contains(&condition), "{text}");
    assert!(!lines[1].contains(r#""later_use""#), "{text}");
}

#[test]
fn json_locates_first_input_of_borrowed_break_operand() {
    let path = "tests/compile_fail/own/live_view_borrowed_break_input.and";
    let out = cli(&["check", "--format=json", path]);
    assert_eq!(out.status.code(), Some(1));
    let text = std::str::from_utf8(&out.stderr).unwrap();
    let lines: Vec<_> = text.lines().collect();
    assert_eq!(lines.len(), 2, "{text}");
    assert!(lines.iter().all(|line| line.contains(r#""code":"E0601""#)), "{text}");
    let initializer =
        format!(r#""later_use":{{"path":"{path}","start":477,"end":487,"line":15,"column":28}}"#);
    assert!(lines[0].contains(&initializer), "{text}");
    assert!(!lines[1].contains(r#""later_use""#), "{text}");
}

#[test]
fn json_locates_first_input_across_borrowed_sequence_wrappers() {
    let path = "tests/compile_fail/own/live_view_across_borrowed_sequence_wrappers.and";
    let out = cli(&["check", "--format=json", path]);
    assert_eq!(out.status.code(), Some(1));
    let text = std::str::from_utf8(&out.stderr).unwrap();
    let lines: Vec<_> = text.lines().collect();
    assert_eq!(lines.len(), 2, "{text}");
    assert!(lines.iter().all(|line| line.contains(r#""code":"E0601""#)), "{text}");
    let initializer =
        format!(r#""later_use":{{"path":"{path}","start":356,"end":366,"line":13,"column":28}}"#);
    assert!(lines[0].contains(&initializer), "{text}");
    assert!(!lines[1].contains(r#""later_use""#), "{text}");
}

#[test]
fn json_locates_first_input_across_jump_sequence_wrappers() {
    let path = "tests/compile_fail/own/live_view_across_jump_sequence_wrappers.and";
    let out = cli(&["check", "--format=json", path]);
    assert_eq!(out.status.code(), Some(1));
    let text = std::str::from_utf8(&out.stderr).unwrap();
    let lines: Vec<_> = text.lines().collect();
    assert_eq!(lines.len(), 2, "{text}");
    assert!(lines.iter().all(|line| line.contains(r#""code":"E0601""#)), "{text}");
    let initializer =
        format!(r#""later_use":{{"path":"{path}","start":434,"end":444,"line":14,"column":32}}"#);
    assert!(lines[0].contains(&initializer), "{text}");
    assert!(!lines[1].contains(r#""later_use""#), "{text}");
}

#[test]
fn json_locates_first_input_across_conditional_jump_prefixes() {
    let path = "tests/compile_fail/own/live_view_across_conditional_jump_prefixes.and";
    let out = cli(&["check", "--format=json", path]);
    assert_eq!(out.status.code(), Some(1));
    let text = std::str::from_utf8(&out.stderr).unwrap();
    let lines: Vec<_> = text.lines().collect();
    assert_eq!(lines.len(), 2, "{text}");
    assert!(lines.iter().all(|line| line.contains(r#""code":"E0601""#)), "{text}");
    let initializer =
        format!(r#""later_use":{{"path":"{path}","start":447,"end":457,"line":14,"column":32}}"#);
    assert!(lines[0].contains(&initializer), "{text}");
    assert!(!lines[1].contains(r#""later_use""#), "{text}");
}

#[test]
fn json_locates_first_input_across_direct_jump_prefixes() {
    let path = "tests/compile_fail/own/live_view_across_direct_jump_prefixes.and";
    let out = cli(&["check", "--format=json", path]);
    assert_eq!(out.status.code(), Some(1));
    let text = std::str::from_utf8(&out.stderr).unwrap();
    let lines: Vec<_> = text.lines().collect();
    assert_eq!(lines.len(), 2, "{text}");
    assert!(lines.iter().all(|line| line.contains(r#""code":"E0601""#)), "{text}");
    let initializer =
        format!(r#""later_use":{{"path":"{path}","start":424,"end":434,"line":14,"column":32}}"#);
    assert!(lines[0].contains(&initializer), "{text}");
    assert!(!lines[1].contains(r#""later_use""#), "{text}");
}

#[test]
fn json_locates_first_input_across_forwarded_prefixes() {
    let path = "tests/compile_fail/own/live_view_across_forwarded_prefixes.and";
    let out = cli(&["check", "--format=json", path]);
    assert_eq!(out.status.code(), Some(1));
    let text = std::str::from_utf8(&out.stderr).unwrap();
    let lines: Vec<_> = text.lines().collect();
    assert_eq!(lines.len(), 2, "{text}");
    assert!(lines.iter().all(|line| line.contains(r#""code":"E0601""#)), "{text}");
    let initializer =
        format!(r#""later_use":{{"path":"{path}","start":482,"end":492,"line":15,"column":32}}"#);
    assert!(lines[0].contains(&initializer), "{text}");
    assert!(!lines[1].contains(r#""later_use""#), "{text}");
}
#[test]
fn json_locates_scrutinee_read_between_structured_exits() {
    let path = "tests/compile_fail/own/live_view_between_structured_exits.and";
    let out = cli(&["check", "--format=json", path]);
    assert_eq!(out.status.code(), Some(1));
    let text = std::str::from_utf8(&out.stderr).unwrap();
    let lines: Vec<_> = text.lines().collect();
    assert_eq!(lines.len(), 2, "{text}");
    assert!(lines.iter().all(|line| line.contains(r#""code":"E0601""#)), "{text}");
    let later_use = format!(r#""later_use":{{"path":"{path}","start":467,"end":477,"line":17,"column":19}}"#);
    assert!(lines[0].contains(&later_use), "{text}");
    assert!(!lines[1].contains(r#""later_use""#), "{text}");
}

#[test]
fn json_locates_single_block_tail_input() {
    let path = "tests/compile_fail/own/live_view_cfg_single_block_tail_input.and";
    let out = cli(&["check", "--format=json", path]);
    assert_eq!(out.status.code(), Some(1));
    let text = std::str::from_utf8(&out.stderr).unwrap();
    assert_eq!(text.lines().count(), 1, "{text}");
    assert!(text.contains(r#""code":"E0601""#), "{text}");
    let later_use = format!(r#""later_use":{{"path":"{path}","start":377,"end":387,"line":13,"column":19}}"#);
    assert!(text.contains(&later_use), "{text}");
}

#[test]
fn json_locates_single_structured_tail_input() {
    let path = "tests/compile_fail/own/live_view_cfg_single_structured_tail_input.and";
    let out = cli(&["check", "--format=json", path]);
    assert_eq!(out.status.code(), Some(1));
    let text = std::str::from_utf8(&out.stderr).unwrap();
    assert_eq!(text.lines().count(), 1, "{text}");
    assert!(text.contains(r#""code":"E0601""#), "{text}");
    let later_use = format!(r#""later_use":{{"path":"{path}","start":351,"end":361,"line":12,"column":15}}"#);
    assert!(text.contains(&later_use), "{text}");
}

#[test]
fn json_locates_mixed_sequence_block_tail_input() {
    let path = "tests/compile_fail/own/live_view_cfg_mixed_block_tail_input.and";
    let out = cli(&["check", "--format=json", path]);
    assert_eq!(out.status.code(), Some(1));
    let text = std::str::from_utf8(&out.stderr).unwrap();
    let lines: Vec<_> = text.lines().collect();
    assert_eq!(lines.len(), 3, "{text}");
    assert!(lines.iter().all(|line| line.contains(r#""code":"E0601""#)), "{text}");
    let later_use = format!(r#""later_use":{{"path":"{path}","start":484,"end":494,"line":16,"column":19}}"#);
    assert!(lines[0].contains(&later_use), "{text}");
    assert!(!lines[1].contains(r#""later_use""#), "{text}");
    let initializer =
        format!(r#""later_use":{{"path":"{path}","start":1349,"end":1359,"line":53,"column":28}}"#);
    assert!(lines[2].contains(&initializer), "{text}");
}

#[test]
fn json_locates_mixed_sequence_match_tail_input() {
    let path = "tests/compile_fail/own/live_view_cfg_mixed_match_tail_input.and";
    let out = cli(&["check", "--format=json", path]);
    assert_eq!(out.status.code(), Some(1));
    let text = std::str::from_utf8(&out.stderr).unwrap();
    assert_eq!(text.lines().count(), 1, "{text}");
    assert!(text.contains(r#""code":"E0601""#), "{text}");
    let later_use = format!(r#""later_use":{{"path":"{path}","start":396,"end":406,"line":13,"column":15}}"#);
    assert!(text.contains(&later_use), "{text}");
}

#[test]
fn json_locates_mixed_sequence_terminal_condition_read() {
    let path = "tests/compile_fail/own/live_view_cfg_mixed_tail_input.and";
    let out = cli(&["check", "--format=json", path]);
    assert_eq!(out.status.code(), Some(1));
    let text = std::str::from_utf8(&out.stderr).unwrap();
    let lines: Vec<_> = text.lines().collect();
    assert_eq!(lines.len(), 2, "{text}");
    assert!(lines.iter().all(|line| line.contains(r#""code":"E0601""#)), "{text}");
    let later_use = format!(r#""later_use":{{"path":"{path}","start":412,"end":427,"line":14,"column":12}}"#);
    assert!(lines[0].contains(&later_use), "{text}");
    assert!(!lines[1].contains(r#""later_use""#), "{text}");
}

#[test]
fn json_identifies_deferred_borrow_after_member_return_discards_tuple() {
    let path = "tests/compile_fail/own/live_deferred_slice_on_tuple_member_return.and";
    let out = cli(&["check", "--format=json", path]);
    assert_eq!(out.status.code(), Some(1));
    let text = std::str::from_utf8(&out.stderr).unwrap();
    assert_eq!(text.lines().count(), 1, "{text}");
    assert!(text.contains(r#""code":"E0603""#), "{text}");
    assert!(
        text.contains(r#""operation":"assign","owner":"first","live_borrow":"`saved`","binding":"saved""#),
        "{text}"
    );
}

#[test]
fn json_identifies_deferred_view_after_referenced_member_return() {
    let path = "tests/compile_fail/own/live_deferred_view_on_referenced_member_return.and";
    let out = cli(&["check", "--format=json", path]);
    assert_eq!(out.status.code(), Some(1));
    let text = std::str::from_utf8(&out.stderr).unwrap();
    assert_eq!(text.lines().count(), 1, "{text}");
    assert!(text.contains(r#""code":"E0603""#), "{text}");
    assert!(
        text.contains(r#""operation":"assign","owner":"data","live_borrow":"`saved`","binding":"saved""#),
        "{text}"
    );
}

#[test]
fn json_distinguishes_deferred_and_destination_views_on_aggregate_jump() {
    let path = "tests/compile_fail/own/live_deferred_and_destination_views_on_aggregate_jump.and";
    let out = cli(&["check", "--format=json", path]);
    assert_eq!(out.status.code(), Some(1));
    let text = std::str::from_utf8(&out.stderr).unwrap();
    let lines: Vec<_> = text.lines().collect();
    assert_eq!(lines.len(), 2, "{text}");
    for (line, binding) in lines.iter().zip(["for_cleanup", "at_outer_head"]) {
        assert!(line.contains(r#""code":"E0603""#), "{line}");
        let borrow = format!(
            r#""operation":"assign","owner":"data","live_borrow":"`{binding}`","binding":"{binding}""#
        );
        assert!(line.contains(&borrow), "{line}");
    }
}
