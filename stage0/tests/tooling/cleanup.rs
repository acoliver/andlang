//! JSON borrow witnesses for deferred cleanup.

use super::cli;

#[test]
fn json_locates_iteration_defer_read_on_reference_index_exit() {
    for jump in ["break", "continue"] {
        let path = format!("tests/compile_fail/own/live_enclosing_defer_on_{jump}_in_reference_index.and");
        let out = cli(&["check", "--format=json", &path]);
        assert_eq!(out.status.code(), Some(1));
        let text = std::str::from_utf8(&out.stderr).unwrap();
        assert_eq!(text.lines().count(), 1, "{text}");
        assert!(text.contains(r#""code":"E0601""#), "{text}");
        assert!(text.contains(r#""live_borrow":"`view`","binding":"view""#), "{text}");
        let later_use =
            format!(r#""later_use":{{"path":"{path}","start":347,"end":360,"line":10,"column":17}}"#);
        assert!(text.contains(&later_use), "{text}");
    }
}

#[test]
fn json_identifies_enclosing_defer_borrow_on_either_reference_index_return() {
    let path = "tests/compile_fail/own/live_enclosing_defer_on_return_in_reference_index.and";
    let out = cli(&["check", "--format=json", path]);
    assert_eq!(out.status.code(), Some(1));
    let text = std::str::from_utf8(&out.stderr).unwrap();
    let lines: Vec<_> = text.lines().collect();
    assert_eq!(lines.len(), 2, "{text}");
    for (diagnostic, (start, end, line)) in lines.into_iter().zip([(273, 286, 8), (708, 721, 26)]) {
        assert!(diagnostic.contains(r#""code":"E0601"#), "{diagnostic}");
        assert!(diagnostic.contains(r#""live_borrow":"`view`","binding":"view""#), "{diagnostic}");
        let creation = format!(
            r#""creation":{{"path":"{path}","start":{start},"end":{end},"line":{line},"column":18}}"#
        );
        assert!(diagnostic.contains(&creation), "{diagnostic}");
    }
}

#[test]
fn json_identifies_loop_head_view_on_reference_index_continue() {
    let path = "tests/compile_fail/own/live_defer_on_continue_in_reference_index.and";
    let out = cli(&["check", "--format=json", path]);
    assert_eq!(out.status.code(), Some(1));
    let text = std::str::from_utf8(&out.stderr).unwrap();
    let lines: Vec<_> = text.lines().collect();
    assert_eq!(lines.len(), 2, "{text}");
    for (diagnostic, (start, end, line)) in lines.into_iter().zip([(285, 298, 8), (764, 777, 28)]) {
        assert!(diagnostic.contains(r#""code":"E0601""#), "{diagnostic}");
        assert!(diagnostic.contains(r#""live_borrow":"`view`","binding":"view""#), "{diagnostic}");
        let creation = format!(
            r#""creation":{{"path":"{path}","start":{start},"end":{end},"line":{line},"column":18}}"#
        );
        assert!(diagnostic.contains(&creation), "{diagnostic}");
        assert!(!diagnostic.contains(r#""later_use""#), "{diagnostic}");
    }
}

#[test]
fn json_reports_loop_head_borrow_on_continue_inside_break_operand() {
    let path = "tests/compile_fail/own/live_defer_on_continue_inside_borrowed_break.and";
    let out = cli(&["check", "--format=json", path]);
    assert_eq!(out.status.code(), Some(1));
    let text = std::str::from_utf8(&out.stderr).unwrap();
    assert_eq!(text.lines().count(), 1, "{text}");
    assert!(text.contains(r#""code":"E0601""#), "{text}");
    assert!(text.contains(r#""live_borrow":"`view`","binding":"view""#), "{text}");
}

#[test]
fn json_locates_outgoing_break_borrow_during_iteration_cleanup() {
    let path = "tests/compile_fail/own/live_defer_on_borrowed_break_after_continue.and";
    let out = cli(&["check", "--format=json", path]);
    assert_eq!(out.status.code(), Some(1));
    let text = std::str::from_utf8(&out.stderr).unwrap();
    assert_eq!(text.lines().count(), 1, "{text}");
    assert!(text.contains(r#""code":"E0601""#), "{text}");
    assert!(text.contains(r#""live_borrow":"the outgoing result""#), "{text}");
    let creation = format!(r#""creation":{{"path":"{path}","start":445,"end":458,"line":13,"column":25}}"#);
    assert!(text.contains(&creation), "{text}");
}

#[test]
fn json_locates_nested_terminal_operand_read_after_prefix_exit() {
    let path = "tests/compile_fail/own/live_view_nested_terminal_operand_after_exit.and";
    let out = cli(&["check", "--format=json", path]);
    assert_eq!(out.status.code(), Some(1));
    let text = std::str::from_utf8(&out.stderr).unwrap();
    let lines: Vec<_> = text.lines().collect();
    assert_eq!(lines.len(), 3, "{text}");
    assert!(lines.iter().all(|line| line.contains(r#""code":"E0601""#)), "{text}");
    let later_use = format!(r#""later_use":{{"path":"{path}","start":458,"end":468,"line":15,"column":36}}"#);
    assert!(lines[0].contains(&later_use), "{text}");
    assert!(!lines[1].contains(r#""later_use""#), "{text}");
    let initializer =
        format!(r#""later_use":{{"path":"{path}","start":983,"end":993,"line":38,"column":24}}"#);
    assert!(lines[2].contains(&initializer), "{text}");
}

#[test]
fn json_locates_deferred_read_after_forwarded_match_without_active_defer() {
    let path = "tests/compile_fail/own/live_defer_after_forwarded_match_without_active_defer.and";
    let out = cli(&["check", "--format=json", path]);
    assert_eq!(out.status.code(), Some(1));
    let text = std::str::from_utf8(&out.stderr).unwrap();
    assert_eq!(text.lines().count(), 1, "{text}");
    assert!(text.contains(r#""code":"E0601""#), "{text}");
    let later_use = format!(r#""later_use":{{"path":"{path}","start":428,"end":441,"line":17,"column":13}}"#);
    assert!(text.contains(&later_use), "{text}");
}

#[test]
fn json_locates_deferred_read_after_direct_match_guard() {
    let path = "tests/compile_fail/own/live_defer_after_direct_match_guard.and";
    let out = cli(&["check", "--format=json", path]);
    assert_eq!(out.status.code(), Some(1));
    let text = std::str::from_utf8(&out.stderr).unwrap();
    assert_eq!(text.lines().count(), 1, "{text}");
    assert!(text.contains(r#""code":"E0601""#), "{text}");
    let later_use = format!(r#""later_use":{{"path":"{path}","start":392,"end":405,"line":15,"column":13}}"#);
    assert!(text.contains(&later_use), "{text}");
}

#[test]
fn json_locates_deferred_read_after_conditional_guard_match_tail() {
    let path = "tests/compile_fail/own/live_defer_after_conditional_guard_match_tail.and";
    let out = cli(&["check", "--format=json", path]);
    assert_eq!(out.status.code(), Some(1));
    let text = std::str::from_utf8(&out.stderr).unwrap();
    assert_eq!(text.lines().count(), 1, "{text}");
    assert!(text.contains(r#""code":"E0601""#), "{text}");
    let later_use = format!(r#""later_use":{{"path":"{path}","start":483,"end":496,"line":19,"column":13}}"#);
    assert!(text.contains(&later_use), "{text}");
}

#[test]
fn json_locates_deferred_read_after_guard_without_active_defer() {
    let path = "tests/compile_fail/own/live_defer_after_guard_without_active_defer.and";
    let out = cli(&["check", "--format=json", path]);
    assert_eq!(out.status.code(), Some(1));
    let text = std::str::from_utf8(&out.stderr).unwrap();
    assert_eq!(text.lines().count(), 1, "{text}");
    assert!(text.contains(r#""code":"E0601""#), "{text}");
    let later_use = format!(r#""later_use":{{"path":"{path}","start":432,"end":445,"line":18,"column":13}}"#);
    assert!(text.contains(&later_use), "{text}");
}

#[test]
fn json_locates_deferred_read_after_nested_if_with_wrapped_match() {
    let path = "tests/compile_fail/own/live_defer_after_nested_if_with_wrapped_match.and";
    let out = cli(&["check", "--format=json", path]);
    assert_eq!(out.status.code(), Some(1));
    let text = std::str::from_utf8(&out.stderr).unwrap();
    assert_eq!(text.lines().count(), 1, "{text}");
    assert!(text.contains(r#""code":"E0601""#), "{text}");
    let later_use = format!(r#""later_use":{{"path":"{path}","start":634,"end":647,"line":25,"column":13}}"#);
    assert!(text.contains(&later_use), "{text}");
}

#[test]
fn json_locates_conflicting_member_of_borrowed_branch_aggregate() {
    let path = "tests/compile_fail/own/live_defer_borrowed_aggregate_after_branch_match.and";
    let out = cli(&["check", "--format=json", path]);
    assert_eq!(out.status.code(), Some(1));
    let text = std::str::from_utf8(&out.stderr).unwrap();
    assert_eq!(text.lines().count(), 1, "{text}");
    assert!(text.contains(r#""code":"E0601""#), "{text}");
    assert!(text.contains(r#""live_borrow":"the outgoing result""#), "{text}");
    let creation = format!(r#""creation":{{"path":"{path}","start":485,"end":498,"line":14,"column":31}}"#);
    assert!(text.contains(&creation), "{text}");
}

#[test]
fn json_reports_borrowed_branch_tail_live_during_cleanup() {
    let path = "tests/compile_fail/own/live_defer_borrowed_tail_after_branch_match.and";
    let out = cli(&["check", "--format=json", path]);
    assert_eq!(out.status.code(), Some(1));
    let text = std::str::from_utf8(&out.stderr).unwrap();
    assert_eq!(text.lines().count(), 1, "{text}");
    assert!(text.contains(r#""code":"E0601""#), "{text}");
    assert!(text.contains(r#""live_borrow":"the outgoing result""#), "{text}");
    let creation = format!(r#""creation":{{"path":"{path}","start":430,"end":443,"line":13,"column":13}}"#);
    assert!(text.contains(&creation), "{text}");
}

#[test]
fn json_locates_deferred_read_after_branch_match_with_scalar_tail() {
    let path = "tests/compile_fail/own/live_defer_after_branch_match_statement_with_scalar_tail.and";
    let out = cli(&["check", "--format=json", path]);
    assert_eq!(out.status.code(), Some(1));
    let text = std::str::from_utf8(&out.stderr).unwrap();
    assert_eq!(text.lines().count(), 1, "{text}");
    assert!(text.contains(r#""code":"E0601""#), "{text}");
    let later_use = format!(r#""later_use":{{"path":"{path}","start":524,"end":537,"line":21,"column":13}}"#);
    assert!(text.contains(&later_use), "{text}");
}

#[test]
fn json_locates_deferred_read_after_branch_match_statement() {
    let path = "tests/compile_fail/own/live_defer_after_branch_match_statement.and";
    let out = cli(&["check", "--format=json", path]);
    assert_eq!(out.status.code(), Some(1));
    let text = std::str::from_utf8(&out.stderr).unwrap();
    assert_eq!(text.lines().count(), 1, "{text}");
    assert!(text.contains(r#""code":"E0601""#), "{text}");
    let later_use = format!(r#""later_use":{{"path":"{path}","start":511,"end":524,"line":20,"column":13}}"#);
    assert!(text.contains(&later_use), "{text}");
}

#[test]
fn json_locates_deferred_read_after_wrapped_match_without_active_defer() {
    let path = "tests/compile_fail/own/live_defer_after_wrapped_match_without_active_defer.and";
    let out = cli(&["check", "--format=json", path]);
    assert_eq!(out.status.code(), Some(1));
    let text = std::str::from_utf8(&out.stderr).unwrap();
    assert_eq!(text.lines().count(), 1, "{text}");
    assert!(text.contains(r#""code":"E0601""#), "{text}");
    let later_use = format!(r#""later_use":{{"path":"{path}","start":518,"end":531,"line":21,"column":13}}"#);
    assert!(text.contains(&later_use), "{text}");
}

#[test]
fn json_locates_deferred_read_after_match_arm_without_active_defer() {
    let path = "tests/compile_fail/own/live_defer_after_match_arm_without_active_defer.and";
    let out = cli(&["check", "--format=json", path]);
    assert_eq!(out.status.code(), Some(1));
    let text = std::str::from_utf8(&out.stderr).unwrap();
    assert_eq!(text.lines().count(), 1, "{text}");
    assert!(text.contains(r#""code":"E0601""#), "{text}");
    let later_use = format!(r#""later_use":{{"path":"{path}","start":474,"end":487,"line":19,"column":13}}"#);
    assert!(text.contains(&later_use), "{text}");
}

#[test]
fn json_locates_forwarded_break_operand_read() {
    let path = "tests/compile_fail/own/live_view_forwarded_break_operand.and";
    let out = cli(&["check", "--format=json", path]);
    assert_eq!(out.status.code(), Some(1));
    let text = std::str::from_utf8(&out.stderr).unwrap();
    assert_eq!(text.lines().count(), 1, "{text}");
    assert!(text.contains(r#""code":"E0601""#), "{text}");
    let later_use = format!(r#""later_use":{{"path":"{path}","start":421,"end":431,"line":14,"column":23}}"#);
    assert!(text.contains(&later_use), "{text}");
}

#[test]
fn json_locates_only_the_guaranteed_input_of_a_discarded_block() {
    let path = "tests/compile_fail/own/live_view_cfg_discarded_block_input.and";
    let out = cli(&["check", "--format=json", path]);
    assert_eq!(out.status.code(), Some(1));
    let text = std::str::from_utf8(&out.stderr).unwrap();
    let lines: Vec<_> = text.lines().collect();
    assert_eq!(lines.len(), 3, "{text}");
    assert!(lines.iter().all(|line| line.contains(r#""code":"E0601""#)), "{text}");
    let later_use = format!(r#""later_use":{{"path":"{path}","start":355,"end":370,"line":14,"column":12}}"#);
    assert!(lines[0].contains(&later_use), "{text}");
    assert!(!lines[1].contains(r#""later_use""#), "{text}");
    let nonterminal =
        format!(r#""later_use":{{"path":"{path}","start":813,"end":828,"line":37,"column":12}}"#);
    assert!(lines[2].contains(&nonterminal), "{text}");
}

#[test]
fn json_locates_forwarded_terminal_operand_read() {
    let path = "tests/compile_fail/own/live_view_forwarded_terminal_operand.and";
    let out = cli(&["check", "--format=json", path]);
    assert_eq!(out.status.code(), Some(1));
    let text = std::str::from_utf8(&out.stderr).unwrap();
    assert_eq!(text.lines().count(), 1, "{text}");
    assert!(text.contains(r#""code":"E0601""#), "{text}");
    let later_use = format!(r#""later_use":{{"path":"{path}","start":367,"end":377,"line":13,"column":20}}"#);
    assert!(text.contains(&later_use), "{text}");
}

#[test]
fn json_reports_live_borrow_on_exit_before_terminal_block_defer() {
    let path = "tests/compile_fail/own/live_defer_terminal_block_ending_in_defer.and";
    let out = cli(&["check", "--format=json", path]);
    assert_eq!(out.status.code(), Some(1));
    let text = std::str::from_utf8(&out.stderr).unwrap();
    assert_eq!(text.lines().count(), 1, "{text}");
    assert!(text.contains(r#""code":"E0601""#), "{text}");
    assert!(text.contains(r#""binding":"view""#), "{text}");
}

#[test]
fn json_reports_live_borrow_on_exit_from_terminal_discarded_match() {
    let path = "tests/compile_fail/own/live_defer_terminal_block_with_discarded_match.and";
    let out = cli(&["check", "--format=json", path]);
    assert_eq!(out.status.code(), Some(1));
    let text = std::str::from_utf8(&out.stderr).unwrap();
    assert_eq!(text.lines().count(), 1, "{text}");
    assert!(text.contains(r#""code":"E0601""#), "{text}");
    assert!(text.contains(r#""binding":"view""#), "{text}");
}

#[test]
fn json_locates_deferred_read_after_if_with_wrapped_match_branch() {
    let path = "tests/compile_fail/own/live_defer_after_if_with_wrapped_match_branch.and";
    let out = cli(&["check", "--format=json", path]);
    assert_eq!(out.status.code(), Some(1));
    let text = std::str::from_utf8(&out.stderr).unwrap();
    assert_eq!(text.lines().count(), 1, "{text}");
    assert!(text.contains(r#""code":"E0601""#), "{text}");
    let later_use = format!(r#""later_use":{{"path":"{path}","start":464,"end":477,"line":19,"column":13}}"#);
    assert!(text.contains(&later_use), "{text}");
}

#[test]
fn json_locates_deferred_read_after_block_ending_in_defer() {
    let path = "tests/compile_fail/own/live_defer_after_block_ending_in_defer.and";
    let out = cli(&["check", "--format=json", path]);
    assert_eq!(out.status.code(), Some(1));
    let text = std::str::from_utf8(&out.stderr).unwrap();
    assert_eq!(text.lines().count(), 1, "{text}");
    assert!(text.contains(r#""code":"E0601""#), "{text}");
    let later_use = format!(r#""later_use":{{"path":"{path}","start":317,"end":330,"line":12,"column":13}}"#);
    assert!(text.contains(&later_use), "{text}");
}

#[test]
fn json_locates_deferred_read_after_doubly_discarded_block() {
    let path = "tests/compile_fail/own/live_defer_after_doubly_discarded_block.and";
    let out = cli(&["check", "--format=json", path]);
    assert_eq!(out.status.code(), Some(1));
    let text = std::str::from_utf8(&out.stderr).unwrap();
    assert_eq!(text.lines().count(), 1, "{text}");
    assert!(text.contains(r#""code":"E0601""#), "{text}");
    let later_use = format!(r#""later_use":{{"path":"{path}","start":306,"end":319,"line":13,"column":13}}"#);
    assert!(text.contains(&later_use), "{text}");
}

#[test]
fn json_locates_deferred_read_after_discarded_if_in_block() {
    let path = "tests/compile_fail/own/live_defer_after_block_with_terminal_if_stmt.and";
    let out = cli(&["check", "--format=json", path]);
    assert_eq!(out.status.code(), Some(1));
    let text = std::str::from_utf8(&out.stderr).unwrap();
    assert_eq!(text.lines().count(), 1, "{text}");
    assert!(text.contains(r#""code":"E0601""#), "{text}");
    let later_use = format!(r#""later_use":{{"path":"{path}","start":281,"end":294,"line":11,"column":13}}"#);
    assert!(text.contains(&later_use), "{text}");
}

#[test]
fn json_locates_deferred_read_after_discarded_match_in_block() {
    let path = "tests/compile_fail/own/live_defer_after_block_with_terminal_match_stmt.and";
    let out = cli(&["check", "--format=json", path]);
    assert_eq!(out.status.code(), Some(1));
    let text = std::str::from_utf8(&out.stderr).unwrap();
    assert_eq!(text.lines().count(), 1, "{text}");
    assert!(text.contains(r#""code":"E0601""#), "{text}");
    let later_use = format!(r#""later_use":{{"path":"{path}","start":333,"end":346,"line":14,"column":13}}"#);
    assert!(text.contains(&later_use), "{text}");
}

#[test]
fn json_locates_deferred_read_after_block_without_inner_defer() {
    let path = "tests/compile_fail/own/live_defer_after_block_without_inner_defer.and";
    let out = cli(&["check", "--format=json", path]);
    assert_eq!(out.status.code(), Some(1));
    let text = std::str::from_utf8(&out.stderr).unwrap();
    assert_eq!(text.lines().count(), 1, "{text}");
    assert!(text.contains(r#""code":"E0601""#), "{text}");
    let later_use = format!(r#""later_use":{{"path":"{path}","start":332,"end":345,"line":14,"column":13}}"#);
    assert!(text.contains(&later_use), "{text}");
}

#[test]
fn json_locates_deferred_read_registered_after_discarded_block() {
    let path = "tests/compile_fail/own/live_defer_after_discarded_block.and";
    let out = cli(&["check", "--format=json", path]);
    assert_eq!(out.status.code(), Some(1));
    let text = std::str::from_utf8(&out.stderr).unwrap();
    assert_eq!(text.lines().count(), 1, "{text}");
    assert!(text.contains(r#""code":"E0601""#), "{text}");
    let later_use = format!(r#""later_use":{{"path":"{path}","start":368,"end":381,"line":15,"column":13}}"#);
    assert!(text.contains(&later_use), "{text}");
}

#[test]
fn json_locates_deferred_read_after_terminal_discarded_block() {
    let path = "tests/compile_fail/own/live_defer_wrapped_match_stmt.and";
    let out = cli(&["check", "--format=json", path]);
    assert_eq!(out.status.code(), Some(1));
    let text = std::str::from_utf8(&out.stderr).unwrap();
    assert_eq!(text.lines().count(), 1, "{text}");
    assert!(text.contains(r#""code":"E0601""#), "{text}");
    let later_use = format!(r#""later_use":{{"path":"{path}","start":228,"end":241,"line":8,"column":13}}"#);
    assert!(text.contains(&later_use), "{text}");
}

#[test]
fn json_locates_deferred_read_after_wrapped_scalar_match_tail() {
    let path = "tests/compile_fail/own/live_defer_wrapped_scalar_match_tail.and";
    let out = cli(&["check", "--format=json", path]);
    assert_eq!(out.status.code(), Some(1));
    let text = std::str::from_utf8(&out.stderr).unwrap();
    assert_eq!(text.lines().count(), 1, "{text}");
    assert!(text.contains(r#""code":"E0601""#), "{text}");
    let later_use = format!(r#""later_use":{{"path":"{path}","start":235,"end":248,"line":8,"column":13}}"#);
    assert!(text.contains(&later_use), "{text}");
}

#[test]
fn json_locates_deferred_read_after_wrapped_match_branch() {
    let path = "tests/compile_fail/own/live_defer_after_wrapped_match_branch.and";
    let out = cli(&["check", "--format=json", path]);
    assert_eq!(out.status.code(), Some(1));
    let text = std::str::from_utf8(&out.stderr).unwrap();
    assert_eq!(text.lines().count(), 1, "{text}");
    assert!(text.contains(r#""code":"E0601""#), "{text}");
    let later_use = format!(r#""later_use":{{"path":"{path}","start":559,"end":572,"line":22,"column":13}}"#);
    assert!(text.contains(&later_use), "{text}");
}

#[test]
fn json_reports_live_borrow_on_forwarded_if_exit() {
    let path = "tests/compile_fail/own/live_defer_forwarded_if_exit.and";
    let out = cli(&["check", "--format=json", path]);
    assert_eq!(out.status.code(), Some(1));
    let text = std::str::from_utf8(&out.stderr).unwrap();
    assert_eq!(text.lines().count(), 1, "{text}");
    assert!(text.contains(r#""code":"E0601""#), "{text}");
    assert!(text.contains(r#""binding":"view""#), "{text}");
}

#[test]
fn json_locates_deferred_read_after_wrapped_conditional_branch() {
    let path = "tests/compile_fail/own/live_defer_after_match_arm_nested_if.and";
    let out = cli(&["check", "--format=json", path]);
    assert_eq!(out.status.code(), Some(1));
    let text = std::str::from_utf8(&out.stderr).unwrap();
    assert_eq!(text.lines().count(), 1, "{text}");
    assert!(text.contains(r#""code":"E0601""#), "{text}");
    let later_use = format!(r#""later_use":{{"path":"{path}","start":601,"end":614,"line":24,"column":13}}"#);
    assert!(text.contains(&later_use), "{text}");
}

#[test]
fn json_locates_deferred_read_after_match_in_if_branch() {
    let path = "tests/compile_fail/own/live_defer_after_match_arm_if_nested.and";
    let out = cli(&["check", "--format=json", path]);
    assert_eq!(out.status.code(), Some(1));
    let text = std::str::from_utf8(&out.stderr).unwrap();
    assert_eq!(text.lines().count(), 1, "{text}");
    assert!(text.contains(r#""code":"E0601""#), "{text}");
    let later_use = format!(r#""later_use":{{"path":"{path}","start":515,"end":528,"line":20,"column":13}}"#);
    assert!(text.contains(&later_use), "{text}");
}

#[test]
fn json_locates_deferred_read_after_guard_if_tail() {
    let path = "tests/compile_fail/own/live_defer_after_guard_if_tail.and";
    let out = cli(&["check", "--format=json", path]);
    assert_eq!(out.status.code(), Some(1));
    let text = std::str::from_utf8(&out.stderr).unwrap();
    assert_eq!(text.lines().count(), 1, "{text}");
    assert!(text.contains(r#""code":"E0601""#), "{text}");
    let later_use = format!(r#""later_use":{{"path":"{path}","start":480,"end":493,"line":19,"column":13}}"#);
    assert!(text.contains(&later_use), "{text}");
}

#[test]
fn json_locates_deferred_read_after_forwarded_if_tail() {
    let path = "tests/compile_fail/own/live_defer_after_match_arm_if_forwarded.and";
    let out = cli(&["check", "--format=json", path]);
    assert_eq!(out.status.code(), Some(1));
    let text = std::str::from_utf8(&out.stderr).unwrap();
    assert_eq!(text.lines().count(), 1, "{text}");
    assert!(text.contains(r#""code":"E0601""#), "{text}");
    let later_use = format!(r#""later_use":{{"path":"{path}","start":461,"end":474,"line":19,"column":13}}"#);
    assert!(text.contains(&later_use), "{text}");
}

#[test]
fn json_locates_deferred_read_after_match_arm_if() {
    let path = "tests/compile_fail/own/live_defer_after_match_arm_if.and";
    let out = cli(&["check", "--format=json", path]);
    assert_eq!(out.status.code(), Some(1));
    let text = std::str::from_utf8(&out.stderr).unwrap();
    assert_eq!(text.lines().count(), 1, "{text}");
    assert!(text.contains(r#""code":"E0601""#), "{text}");
    let later_use = format!(r#""later_use":{{"path":"{path}","start":383,"end":396,"line":16,"column":13}}"#);
    assert!(text.contains(&later_use), "{text}");
}

#[test]
fn json_locates_deferred_read_after_forwarded_guard_match_arm() {
    let path = "tests/compile_fail/own/live_defer_after_forwarded_guard_match_arm.and";
    let out = cli(&["check", "--format=json", path]);
    assert_eq!(out.status.code(), Some(1));
    let text = std::str::from_utf8(&out.stderr).unwrap();
    assert_eq!(text.lines().count(), 1, "{text}");
    assert!(text.contains(r#""code":"E0601""#), "{text}");
    let later_use = format!(r#""later_use":{{"path":"{path}","start":626,"end":639,"line":22,"column":13}}"#);
    assert!(text.contains(&later_use), "{text}");
}

#[test]
fn json_locates_deferred_read_after_direct_nested_match() {
    let path = "tests/compile_fail/own/live_defer_after_direct_nested_match.and";
    let out = cli(&["check", "--format=json", path]);
    assert_eq!(out.status.code(), Some(1));
    let text = std::str::from_utf8(&out.stderr).unwrap();
    assert_eq!(text.lines().count(), 1, "{text}");
    assert!(text.contains(r#""code":"E0601""#), "{text}");
    let later_use = format!(r#""later_use":{{"path":"{path}","start":392,"end":405,"line":15,"column":13}}"#);
    assert!(text.contains(&later_use), "{text}");
}

#[test]
fn json_locates_deferred_read_after_forwarded_nested_match() {
    let path = "tests/compile_fail/own/live_defer_after_forwarded_nested_match.and";
    let out = cli(&["check", "--format=json", path]);
    assert_eq!(out.status.code(), Some(1));
    let text = std::str::from_utf8(&out.stderr).unwrap();
    assert_eq!(text.lines().count(), 1, "{text}");
    assert!(text.contains(r#""code":"E0601""#), "{text}");
    let later_use = format!(r#""later_use":{{"path":"{path}","start":466,"end":479,"line":18,"column":13}}"#);
    assert!(text.contains(&later_use), "{text}");
}

#[test]
fn json_locates_deferred_read_after_forwarded_match_arm() {
    let path = "tests/compile_fail/own/live_defer_after_forwarded_match_arm.and";
    let out = cli(&["check", "--format=json", path]);
    assert_eq!(out.status.code(), Some(1));
    let text = std::str::from_utf8(&out.stderr).unwrap();
    assert_eq!(text.lines().count(), 1, "{text}");
    assert!(text.contains(r#""code":"E0601""#), "{text}");
    let later_use = format!(r#""later_use":{{"path":"{path}","start":408,"end":421,"line":16,"column":13}}"#);
    assert!(text.contains(&later_use), "{text}");
}

#[test]
fn json_locates_deferred_read_after_nested_match_guard() {
    let path = "tests/compile_fail/own/live_defer_after_nested_match_guard.and";
    let out = cli(&["check", "--format=json", path]);
    assert_eq!(out.status.code(), Some(1));
    let text = std::str::from_utf8(&out.stderr).unwrap();
    assert_eq!(text.lines().count(), 1, "{text}");
    assert!(text.contains(r#""code":"E0601""#), "{text}");
    let later_use = format!(r#""later_use":{{"path":"{path}","start":485,"end":498,"line":18,"column":13}}"#);
    assert!(text.contains(&later_use), "{text}");
}

#[test]
fn json_locates_deferred_read_after_match_block_guard() {
    let path = "tests/compile_fail/own/live_defer_after_match_block_guard.and";
    let out = cli(&["check", "--format=json", path]);
    assert_eq!(out.status.code(), Some(1));
    let text = std::str::from_utf8(&out.stderr).unwrap();
    assert_eq!(text.lines().count(), 1, "{text}");
    assert!(text.contains(r#""code":"E0601""#), "{text}");
    let later_use = format!(r#""later_use":{{"path":"{path}","start":427,"end":440,"line":16,"column":13}}"#);
    assert!(text.contains(&later_use), "{text}");
}

#[test]
fn json_locates_deferred_read_after_conditional_match_guard() {
    let path = "tests/compile_fail/own/live_defer_after_conditional_match_guard.and";
    let out = cli(&["check", "--format=json", path]);
    assert_eq!(out.status.code(), Some(1));
    let text = std::str::from_utf8(&out.stderr).unwrap();
    assert_eq!(text.lines().count(), 1, "{text}");
    assert!(text.contains(r#""code":"E0601""#), "{text}");
    let later_use = format!(r#""later_use":{{"path":"{path}","start":351,"end":364,"line":12,"column":13}}"#);
    assert!(text.contains(&later_use), "{text}");
}

#[test]
fn json_locates_deferred_read_registered_after_match_statement() {
    let path = "tests/compile_fail/own/live_defer_after_match_statement.and";
    let out = cli(&["check", "--format=json", path]);
    assert_eq!(out.status.code(), Some(1));
    let text = std::str::from_utf8(&out.stderr).unwrap();
    assert_eq!(text.lines().count(), 1, "{text}");
    assert!(text.contains(r#""code":"E0601""#), "{text}");
    let later_use = format!(r#""later_use":{{"path":"{path}","start":304,"end":317,"line":12,"column":13}}"#);
    assert!(text.contains(&later_use), "{text}");
}

#[test]
fn json_locates_deferred_read_after_terminal_match_statement_with_return() {
    let path = "tests/compile_fail/own/live_defer_terminal_match_stmt_with_return.and";
    let out = cli(&["check", "--format=json", path]);
    assert_eq!(out.status.code(), Some(1));
    let text = std::str::from_utf8(&out.stderr).unwrap();
    assert_eq!(text.lines().count(), 1, "{text}");
    assert!(text.contains(r#""code":"E0601""#), "{text}");
    let later_use = format!(r#""later_use":{{"path":"{path}","start":228,"end":241,"line":8,"column":13}}"#);
    assert!(text.contains(&later_use), "{text}");
}

#[test]
fn json_locates_deferred_read_after_scalar_match_with_return() {
    let path = "tests/compile_fail/own/live_defer_scalar_match_tail_with_return.and";
    let out = cli(&["check", "--format=json", path]);
    assert_eq!(out.status.code(), Some(1));
    let text = std::str::from_utf8(&out.stderr).unwrap();
    assert_eq!(text.lines().count(), 1, "{text}");
    assert!(text.contains(r#""code":"E0601""#), "{text}");
    let later_use = format!(r#""later_use":{{"path":"{path}","start":235,"end":248,"line":8,"column":13}}"#);
    assert!(text.contains(&later_use), "{text}");
}

#[test]
fn json_locates_borrow_in_if_arm_match_after_an_exit_check() {
    let path = "tests/compile_fail/own/live_defer_match_in_if_after_exit.and";
    let out = cli(&["check", "--format=json", path]);
    assert_eq!(out.status.code(), Some(1));
    let text = std::str::from_utf8(&out.stderr).unwrap();
    assert_eq!(text.lines().count(), 1, "{text}");
    assert!(text.contains(r#""live_borrow":"the outgoing result""#), "{text}");
    let creation = format!(r#""creation":{{"path":"{path}","start":421,"end":434,"line":14,"column":25}}"#);
    assert!(text.contains(&creation), "{text}");
}

#[test]
fn json_locates_borrow_in_match_tail_of_an_if_arm() {
    let path = "tests/compile_fail/own/live_defer_match_in_if_tail.and";
    let out = cli(&["check", "--format=json", path]);
    assert_eq!(out.status.code(), Some(1));
    let text = std::str::from_utf8(&out.stderr).unwrap();
    assert_eq!(text.lines().count(), 1, "{text}");
    assert!(text.contains(r#""live_borrow":"the outgoing result""#), "{text}");
    let creation = format!(r#""creation":{{"path":"{path}","start":339,"end":352,"line":11,"column":25}}"#);
    assert!(text.contains(&creation), "{text}");
}

#[test]
fn json_locates_borrow_in_block_wrapped_match_tail() {
    let path = "tests/compile_fail/own/live_defer_wrapped_match_tail.and";
    let out = cli(&["check", "--format=json", path]);
    assert_eq!(out.status.code(), Some(1));
    let text = std::str::from_utf8(&out.stderr).unwrap();
    assert_eq!(text.lines().count(), 1, "{text}");
    assert!(text.contains(r#""live_borrow":"the outgoing result""#), "{text}");
    let creation = format!(r#""creation":{{"path":"{path}","start":304,"end":317,"line":11,"column":25}}"#);
    assert!(text.contains(&creation), "{text}");
}

#[test]
fn json_locates_borrow_in_match_tail_without_an_early_exit() {
    let path = "tests/compile_fail/own/live_defer_match_tail.and";
    let out = cli(&["check", "--format=json", path]);
    assert_eq!(out.status.code(), Some(1));
    let text = std::str::from_utf8(&out.stderr).unwrap();
    assert_eq!(text.lines().count(), 1, "{text}");
    assert!(text.contains(r#""live_borrow":"the outgoing result""#), "{text}");
    let creation = format!(r#""creation":{{"path":"{path}","start":286,"end":299,"line":10,"column":21}}"#);
    assert!(text.contains(&creation), "{text}");
}

#[test]
fn json_locates_borrow_in_match_tail_with_a_returning_arm() {
    let path = "tests/compile_fail/own/live_defer_match_tail_with_return.and";
    let out = cli(&["check", "--format=json", path]);
    assert_eq!(out.status.code(), Some(1));
    let text = std::str::from_utf8(&out.stderr).unwrap();
    assert_eq!(text.lines().count(), 1, "{text}");
    assert!(text.contains(r#""live_borrow":"the outgoing result""#), "{text}");
    let creation = format!(r#""creation":{{"path":"{path}","start":354,"end":367,"line":13,"column":21}}"#);
    assert!(text.contains(&creation), "{text}");
}

#[test]
fn json_locates_borrow_in_match_tail_after_a_single_early_exit() {
    let path = "tests/compile_fail/own/live_defer_match_tail_after_single_exit.and";
    let out = cli(&["check", "--format=json", path]);
    assert_eq!(out.status.code(), Some(1));
    let text = std::str::from_utf8(&out.stderr).unwrap();
    assert_eq!(text.lines().count(), 1, "{text}");
    assert!(text.contains(r#""live_borrow":"the outgoing result""#), "{text}");
    let creation = format!(r#""creation":{{"path":"{path}","start":405,"end":418,"line":16,"column":21}}"#);
    assert!(text.contains(&creation), "{text}");
}

#[test]
fn json_locates_deferred_read_after_a_single_early_exit() {
    let path = "tests/compile_fail/own/live_view_defer_after_single_exit.and";
    let out = cli(&["check", "--format=json", path]);
    assert_eq!(out.status.code(), Some(1));
    let text = std::str::from_utf8(&out.stderr).unwrap();
    let later_use = format!(r#""later_use":{{"path":"{path}","start":259,"end":272,"line":11,"column":13}}"#);
    assert!(text.contains(&later_use), "{text}");
}

#[test]
fn json_preserves_a_return_witness_across_defer_registration() {
    let path = "tests/compile_fail/own/live_view_cfg_defer_registration.and";
    let out = cli(&["check", "--format=json", path]);
    assert_eq!(out.status.code(), Some(1));
    let text = std::str::from_utf8(&out.stderr).unwrap();
    assert_eq!(text.lines().count(), 1, "{text}");
    assert!(text.contains(r#""binding":"view""#), "{text}");
    let later_use = format!(r#""later_use":{{"path":"{path}","start":437,"end":447,"line":15,"column":16}}"#);
    assert!(text.contains(&later_use), "{text}");
}

#[test]
fn json_locates_a_read_in_the_next_defer_to_run() {
    let path = "tests/compile_fail/own/live_view_defer_successor.and";
    let out = cli(&["check", "--format=json", path]);
    assert_eq!(out.status.code(), Some(1));
    let text = std::str::from_utf8(&out.stderr).unwrap();
    let lines: Vec<_> = text.lines().collect();
    assert_eq!(lines.len(), 3, "{text}");
    assert!(lines.iter().all(|line| line.contains(r#""binding":"view""#)), "{text}");
    for (line, (start, end, row, column)) in
        lines.iter().zip([(330, 343, 12, 13), (506, 519, 20, 17), (696, 709, 29, 13)])
    {
        let later_use = format!(
            r#""later_use":{{"path":"{path}","start":{start},"end":{end},"line":{row},"column":{column}}}"#
        );
        assert!(line.contains(&later_use), "{line}");
    }
}

#[test]
fn json_locates_the_next_defer_across_cleanup_scopes() {
    let path = "tests/compile_fail/own/live_view_defer_outer_successor.and";
    let out = cli(&["check", "--format=json", path]);
    assert_eq!(out.status.code(), Some(1));
    let text = std::str::from_utf8(&out.stderr).unwrap();
    let lines: Vec<_> = text.lines().collect();
    assert_eq!(lines.len(), 2, "{text}");
    for (line, (start, end, row)) in lines.iter().zip([(298, 311, 11), (516, 529, 23)]) {
        let later_use = format!(
            r#""later_use":{{"path":"{path}","start":{start},"end":{end},"line":{row},"column":13}}"#
        );
        assert!(line.contains(r#""binding":"view""#) && line.contains(&later_use), "{line}");
    }
}

#[test]
fn json_locates_the_first_read_in_a_defer_successor_prefix() {
    let path = "tests/compile_fail/own/live_view_defer_successor_prefix.and";
    let out = cli(&["check", "--format=json", path]);
    assert_eq!(out.status.code(), Some(1));
    let text = std::str::from_utf8(&out.stderr).unwrap();
    let lines: Vec<_> = text.lines().collect();
    assert_eq!(lines.len(), 2, "{text}");
    assert!(lines.iter().all(|line| line.contains(r#""binding":"view""#)), "{text}");
    let later_use = format!(r#""later_use":{{"path":"{path}","start":336,"end":359,"line":13,"column":9}}"#);
    assert!(lines[0].contains(&later_use), "{}", lines[0]);
    assert!(!lines[1].contains(r#""later_use":"#), "{}", lines[1]);
}

#[test]
fn json_locates_a_straight_line_defer_initializer_read() {
    let path = "tests/compile_fail/own/live_view_defer_initializer.and";
    let out = cli(&["check", "--format=json", path]);
    assert_eq!(out.status.code(), Some(1));
    let text = std::str::from_utf8(&out.stderr).unwrap();
    let lines: Vec<_> = text.lines().collect();
    assert_eq!(lines.len(), 2, "{text}");
    assert!(lines.iter().all(|line| line.contains(r#""binding":"view""#)), "{text}");
    let later_use = format!(r#""later_use":{{"path":"{path}","start":346,"end":356,"line":13,"column":22}}"#);
    assert!(lines[0].contains(&later_use), "{}", lines[0]);
    assert!(!lines[1].contains(r#""later_use":"#), "{}", lines[1]);
}

#[test]
fn json_locates_a_straight_line_defer_assignment_read() {
    let path = "tests/compile_fail/own/live_view_defer_assignment.and";
    let out = cli(&["check", "--format=json", path]);
    assert_eq!(out.status.code(), Some(1));
    let text = std::str::from_utf8(&out.stderr).unwrap();
    let lines: Vec<_> = text.lines().collect();
    assert_eq!(lines.len(), 2, "{text}");
    assert!(lines.iter().all(|line| line.contains(r#""binding":"view""#)), "{text}");
    let later_use = format!(r#""later_use":{{"path":"{path}","start":351,"end":361,"line":13,"column":17}}"#);
    assert!(lines[0].contains(&later_use), "{}", lines[0]);
    assert!(!lines[1].contains(r#""later_use":"#), "{}", lines[1]);
}

#[test]
fn json_locates_deferred_assignment_reads_in_evaluation_order() {
    let path = "tests/compile_fail/own/live_view_defer_projected_assignment.and";
    let out = cli(&["check", "--format=json", path]);
    assert_eq!(out.status.code(), Some(1));
    let text = std::str::from_utf8(&out.stderr).unwrap();
    let lines: Vec<_> = text.lines().collect();
    assert_eq!(lines.len(), 2, "{text}");
    for (line, (start, end, row, column)) in lines.iter().zip([(362, 376, 13, 17), (657, 667, 27, 38)]) {
        let later_use = format!(
            r#""later_use":{{"path":"{path}","start":{start},"end":{end},"line":{row},"column":{column}}}"#
        );
        assert!(line.contains(r#""binding":"view""#) && line.contains(&later_use), "{line}");
    }
}

#[test]
fn json_locates_the_next_defers_branch_selector() {
    let path = "tests/compile_fail/own/live_view_defer_selector.and";
    let out = cli(&["check", "--format=json", path]);
    assert_eq!(out.status.code(), Some(1));
    let text = std::str::from_utf8(&out.stderr).unwrap();
    let lines: Vec<_> = text.lines().collect();
    assert_eq!(lines.len(), 3, "{text}");
    assert!(lines.iter().all(|line| line.contains(r#""binding":"view""#)), "{text}");
    for (line, (start, end, row, column)) in lines.iter().zip([(391, 405, 14, 14), (599, 609, 23, 27)]) {
        let later_use = format!(
            r#""later_use":{{"path":"{path}","start":{start},"end":{end},"line":{row},"column":{column}}}"#
        );
        assert!(line.contains(&later_use), "{line}");
    }
    assert!(!lines[2].contains(r#""later_use":"#), "{}", lines[2]);
}

#[test]
fn json_locates_only_the_guaranteed_read_in_a_deferred_loop_condition() {
    let path = "tests/compile_fail/own/live_view_defer_loop_condition.and";
    let out = cli(&["check", "--format=json", path]);
    assert_eq!(out.status.code(), Some(1));
    let text = std::str::from_utf8(&out.stderr).unwrap();
    let lines: Vec<_> = text.lines().collect();
    assert_eq!(lines.len(), 2, "{text}");
    assert!(lines.iter().all(|line| line.contains(r#""binding":"view""#)), "{text}");
    let later_use = format!(r#""later_use":{{"path":"{path}","start":332,"end":346,"line":12,"column":15}}"#);
    assert!(lines[0].contains(&later_use), "{}", lines[0]);
    assert!(!lines[1].contains(r#""later_use":"#), "{}", lines[1]);
}

#[test]
fn json_locates_deferred_range_bounds_in_evaluation_order() {
    let path = "tests/compile_fail/own/live_view_defer_range_input.and";
    let out = cli(&["check", "--format=json", path]);
    assert_eq!(out.status.code(), Some(1));
    let text = std::str::from_utf8(&out.stderr).unwrap();
    let lines: Vec<_> = text.lines().collect();
    assert_eq!(lines.len(), 3, "{text}");
    assert!(lines.iter().all(|line| line.contains(r#""binding":"view""#)), "{text}");
    for (line, (start, end, row, column)) in lines.iter().zip([(361, 371, 12, 24), (556, 566, 19, 32)]) {
        let later_use = format!(
            r#""later_use":{{"path":"{path}","start":{start},"end":{end},"line":{row},"column":{column}}}"#
        );
        assert!(line.contains(&later_use), "{line}");
    }
    assert!(!lines[2].contains(r#""later_use":"#), "{}", lines[2]);
}

#[test]
fn json_locates_deferred_string_iterator_inputs_in_evaluation_order() {
    let path = "tests/compile_fail/own/live_view_defer_string_input.and";
    let out = cli(&["check", "--format=json", path]);
    assert_eq!(out.status.code(), Some(1));
    let text = std::str::from_utf8(&out.stderr).unwrap();
    let lines: Vec<_> = text.lines().collect();
    assert_eq!(lines.len(), 4, "{text}");
    for (line, (start, end, row, column)) in
        lines.iter().zip([(380, 384, 13, 22), (565, 569, 20, 28), (768, 772, 27, 45)])
    {
        let later_use = format!(
            r#""later_use":{{"path":"{path}","start":{start},"end":{end},"line":{row},"column":{column}}}"#
        );
        assert!(line.contains(r#""binding":"view""#) && line.contains(&later_use), "{line}");
    }
    assert!(lines[3].contains(r#""binding":"view""#), "{}", lines[3]);
    assert!(!lines[3].contains(r#""later_use":"#), "{}", lines[3]);
}

#[test]
fn json_locates_deferred_element_iterator_inputs() {
    let path = "tests/compile_fail/own/live_view_defer_element_input.and";
    let out = cli(&["check", "--format=json", path]);
    assert_eq!(out.status.code(), Some(1));
    let text = std::str::from_utf8(&out.stderr).unwrap();
    let lines: Vec<_> = text.lines().collect();
    assert_eq!(lines.len(), 2, "{text}");
    let expected = [("rows", 319, 326, 11, 25), ("view", 544, 558, 19, 32)];
    for (line, (binding, start, end, row, column)) in lines.iter().zip(expected) {
        let later_use = format!(
            r#""later_use":{{"path":"{path}","start":{start},"end":{end},"line":{row},"column":{column}}}"#
        );
        assert!(line.contains(&format!(r#""binding":"{binding}""#)), "{line}");
        assert!(line.contains(&later_use), "{line}");
    }
}

#[test]
fn json_locates_a_read_after_fallthrough_joins_in_the_next_defer() {
    let path = "tests/compile_fail/own/live_view_defer_successor_join.and";
    let out = cli(&["check", "--format=json", path]);
    assert_eq!(out.status.code(), Some(1));
    let text = std::str::from_utf8(&out.stderr).unwrap();
    assert_eq!(text.lines().count(), 1, "{text}");
    assert!(text.contains(r#""binding":"view""#), "{text}");
    let later_use = format!(r#""later_use":{{"path":"{path}","start":410,"end":433,"line":14,"column":9}}"#);
    assert!(text.contains(&later_use), "{text}");
}

#[test]
fn json_locates_a_read_after_fallthrough_tests_in_the_next_defer() {
    let path = "tests/compile_fail/own/live_view_defer_test_join.and";
    let out = cli(&["check", "--format=json", path]);
    assert_eq!(out.status.code(), Some(1));
    let text = std::str::from_utf8(&out.stderr).unwrap();
    assert_eq!(text.lines().count(), 1, "{text}");
    assert!(text.contains(r#""binding":"view""#), "{text}");
    let later_use = format!(r#""later_use":{{"path":"{path}","start":363,"end":393,"line":13,"column":9}}"#);
    assert!(text.contains(&later_use), "{text}");
}

#[test]
fn json_locates_the_next_read_across_an_empty_defer() {
    let path = "tests/compile_fail/own/live_view_defer_empty_successor.and";
    let out = cli(&["check", "--format=json", path]);
    assert_eq!(out.status.code(), Some(1));
    let text = std::str::from_utf8(&out.stderr).unwrap();
    let lines: Vec<_> = text.lines().collect();
    assert_eq!(lines.len(), 2, "{text}");
    for (line, (start, end, row)) in lines.iter().zip([(298, 311, 11), (469, 482, 19)]) {
        let later_use = format!(
            r#""later_use":{{"path":"{path}","start":{start},"end":{end},"line":{row},"column":13}}"#
        );
        assert!(line.contains(r#""binding":"view""#) && line.contains(&later_use), "{line}");
    }
}

#[test]
fn json_locates_the_first_read_inside_a_nested_cleanup_block() {
    let path = "tests/compile_fail/own/live_view_defer_nested_successor.and";
    let out = cli(&["check", "--format=json", path]);
    assert_eq!(out.status.code(), Some(1));
    let text = std::str::from_utf8(&out.stderr).unwrap();
    assert_eq!(text.lines().count(), 1, "{text}");
    assert!(text.contains(r#""binding":"view""#), "{text}");
    let later_use = format!(r#""later_use":{{"path":"{path}","start":348,"end":361,"line":14,"column":13}}"#);
    assert!(text.contains(&later_use), "{text}");
}

#[test]
fn json_locates_a_cleanup_read_after_a_supported_nested_block() {
    let path = "tests/compile_fail/own/live_view_defer_nested_fallthrough.and";
    let out = cli(&["check", "--format=json", path]);
    assert_eq!(out.status.code(), Some(1));
    let text = std::str::from_utf8(&out.stderr).unwrap();
    let lines: Vec<_> = text.lines().collect();
    assert_eq!(lines.len(), 2, "{text}");
    assert!(lines.iter().all(|line| line.contains(r#""binding":"view""#)), "{text}");
    let later_use = format!(r#""later_use":{{"path":"{path}","start":403,"end":416,"line":16,"column":9}}"#);
    assert!(lines[0].contains(&later_use), "{}", lines[0]);
    assert!(!lines[1].contains(r#""later_use":"#), "{}", lines[1]);
}

#[test]
fn json_omits_cleanup_witnesses_beyond_a_loop_in_a_branch() {
    let path = "tests/compile_fail/own/live_view_defer_loop_in_branch.and";
    let out = cli(&["check", "--format=json", path]);
    assert_eq!(out.status.code(), Some(1));
    let text = std::str::from_utf8(&out.stderr).unwrap();
    let lines: Vec<_> = text.lines().collect();
    assert_eq!(lines.len(), 2, "{text}");
    for line in lines {
        assert!(line.contains(r#""code":"E0601""#) && line.contains(r#""binding":"view""#), "{line}");
        assert!(!line.contains(r#""later_use":"#), "{line}");
    }
}

#[test]
fn json_locates_a_cleanup_read_past_uninitialized_declarations() {
    let path = "tests/compile_fail/own/live_view_defer_uninitialized_decl.and";
    let out = cli(&["check", "--format=json", path]);
    assert_eq!(out.status.code(), Some(1));
    let text = std::str::from_utf8(&out.stderr).unwrap();
    assert_eq!(text.lines().count(), 1, "{text}");
    assert!(text.contains(r#""code":"E0601""#) && text.contains(r#""binding":"view""#), "{text}");
    let later_use = format!(r#""later_use":{{"path":"{path}","start":295,"end":308,"line":13,"column":9}}"#);
    assert!(text.contains(&later_use), "{text}");
}

#[test]
fn json_retains_deferred_assignment_rhs_evidence_before_a_looping_index() {
    let path = "tests/compile_fail/own/live_view_defer_assignment_index_prefix.and";
    let out = cli(&["check", "--format=json", path]);
    assert_eq!(out.status.code(), Some(1));
    let text = std::str::from_utf8(&out.stderr).unwrap();
    let lines: Vec<_> = text.lines().collect();
    assert_eq!(lines.len(), 2, "{text}");
    assert!(lines.iter().all(|line| line.contains(r#""code":"E0601""#)), "{text}");
    let later_use = format!(r#""later_use":{{"path":"{path}","start":431,"end":441,"line":13,"column":53}}"#);
    assert!(lines[0].contains(&later_use), "{text}");
    assert!(!lines[1].contains(r#""later_use":"#), "{text}");
}

#[test]
fn json_preserves_cleanup_witness_past_fallthrough_interpolation() {
    let path = "tests/compile_fail/own/live_view_defer_ordered_print.and";
    let out = cli(&["check", "--format=json", path]);
    assert_eq!(out.status.code(), Some(1));
    let text = std::str::from_utf8(&out.stderr).unwrap();
    let lines: Vec<_> = text.lines().collect();
    assert_eq!(lines.len(), 2, "{text}");
    assert!(lines.iter().all(|line| line.contains(r#""code":"E0601""#)), "{text}");
    let later_use = format!(r#""later_use":{{"path":"{path}","start":319,"end":332,"line":11,"column":13}}"#);
    assert!(lines[0].contains(&later_use), "{text}");
    assert!(!lines[1].contains(r#""later_use":"#), "{text}");
}
