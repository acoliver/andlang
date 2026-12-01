//! CLI and driver contracts independent of the conformance harness.

#[path = "tooling/cleanup.rs"]
mod cleanup;

use stage0::{driver, source::SourceFile};
use std::path::Path;
use std::process::{Command, Output};

const HELLO: &str = "tests/run/hello.and";
const UNKNOWN: &str = "tests/compile_fail/unknown_function.and";
const WARNING: &str = "tests/check/bitwise_comparison_warning.and";

fn cli(args: &[&str]) -> Output {
    Command::new(env!("CARGO_BIN_EXE_andlang"))
        .current_dir(Path::new(env!("CARGO_MANIFEST_DIR")).parent().unwrap())
        .args(args)
        .output()
        .unwrap()
}

fn stages(out: &Output) -> Vec<&str> {
    std::str::from_utf8(&out.stderr)
        .unwrap()
        .lines()
        .filter_map(|line| line.strip_prefix("timing "))
        .map(|line| {
            let (stage, duration) = line.split_once(' ').unwrap();
            assert!(duration.strip_suffix(" ns").unwrap().parse::<u128>().is_ok());
            stage
        })
        .collect()
}

#[test]
fn compile_api_still_emits_c_unless_syntax_only() {
    let file = SourceFile::new("hello.and", "fn main() {}".into());
    let compiled = driver::compile(&file, false);
    assert!(compiled.c_source.is_some());
    assert!(!compiled.diags.has_errors());
    let syntax = driver::compile(&file, true);
    assert!(syntax.c_source.is_none());
    assert!(!syntax.diags.has_errors());
}

#[test]
fn check_stops_before_codegen_and_syntax_only_stops_before_semantics() {
    let cache = Path::new(env!("CARGO_TARGET_TMPDIR")).join(format!("check-cache-{}", std::process::id()));
    let check = Command::new(env!("CARGO_BIN_EXE_andlang"))
        .current_dir(Path::new(env!("CARGO_MANIFEST_DIR")).parent().unwrap())
        .env("CC", "andlang-tooling-test-no-such-cc")
        .env("ANDLANG_CACHE_DIR", &cache)
        .args(["check", "--timings", HELLO])
        .output()
        .unwrap();
    assert!(check.status.success(), "{check:?}");
    assert!(check.stdout.is_empty());
    assert!(!cache.exists());
    let front_end = ["load", "lex", "parse", "expand", "check", "flow", "borrow"];
    assert_eq!(stages(&check), front_end);

    let emit = cli(&["emit-c", "--timings", HELLO]);
    assert!(emit.status.success() && !emit.stdout.is_empty());
    assert_eq!(stages(&emit), [front_end.as_slice(), &["emit-c"]].concat());

    let syntax = cli(&["check", "--syntax-only", "--timings", UNKNOWN]);
    assert!(syntax.status.success());
    assert_eq!(stages(&syntax), ["load", "lex", "parse"]);

    let lex_error = cli(&["check", "--timings", "tests/compile_fail/unterminated_string.and"]);
    assert_eq!(lex_error.status.code(), Some(1));
    assert_eq!(stages(&lex_error), ["load", "lex"]);

    let quiet = cli(&["check", HELLO]);
    assert!(quiet.status.success() && quiet.stdout.is_empty() && quiet.stderr.is_empty());
}

#[test]
fn check_and_emit_c_preserve_front_end_diagnostics() {
    for path in [
        UNKNOWN,
        WARNING,
        "tests/compile_fail/own/struct_moves.and",
        "tests/compile_fail/derive/not_derivable.and",
    ] {
        for format in ["--error-format=human", "--error-format=short", "--format=json"] {
            let check = cli(&["check", format, path]);
            let emit = cli(&["emit-c", format, path]);
            assert_eq!(check.status.code(), Some(i32::from(path != WARNING)), "{path}");
            assert_eq!(check.status, emit.status, "{path}");
            assert!(!check.stderr.is_empty(), "{path}");
            assert_eq!(check.stderr, emit.stderr, "{path}");
            assert!(check.stdout.is_empty());
        }
    }
}

#[test]
fn json_contract_for_warning_and_error() {
    let cases = [
        (
            UNKNOWN,
            1,
            r#"{"version":1,"severity":"error","code":"E0305","message":"unknown name `printn`","path":"tests/compile_fail/unknown_function.and","span":{"start":107,"end":113,"line":6,"column":5},"help":"a similar name exists: `print`"}"#,
        ),
        (
            WARNING,
            0,
            r#"{"version":1,"severity":"warning","code":"W0201","message":"`&` mixed with `==` without parentheses","path":"tests/check/bitwise_comparison_warning.and","span":{"start":170,"end":179,"line":8,"column":15},"help":"add parentheses to make the intended grouping explicit"}"#,
        ),
    ];
    for (path, status, expected) in cases {
        let out = cli(&["check", "--format=json", path]);
        assert_eq!(out.status.code(), Some(status), "{out:?}");
        assert!(out.stdout.is_empty());
        assert_eq!(std::str::from_utf8(&out.stderr).unwrap(), format!("{expected}\n"));
        let alias = cli(&["check", "--error-format=json", path]);
        assert_eq!(out.stderr, alias.stderr);
    }
}

#[test]
fn json_driver_error_has_no_span_and_timings_do_not_mix_with_json() {
    let missing = "tests/tooling-no-such-file.and";
    let out = cli(&["check", "--format=json", missing]);
    assert_eq!(out.status.code(), Some(1));
    assert!(out.stdout.is_empty());
    let err = std::str::from_utf8(&out.stderr).unwrap();
    assert!(err.starts_with(r#"{"version":1,"severity":"error","code":"E0003","message":"cannot read"#));
    assert!(err.ends_with(&format!("\",\"path\":\"{missing}\",\"span\":null,\"help\":null}}\n")));
    assert_eq!(err.lines().count(), 1);

    let conflict = cli(&["check", "--format=json", "--timings", HELLO]);
    assert_eq!(conflict.status.code(), Some(2));
    assert!(String::from_utf8_lossy(&conflict.stderr).contains("cannot combine"));
}

#[test]
fn json_explains_the_live_borrow_selected_by_the_checker() {
    for (path, evidence, owner, binding, creation) in [
        (
            "tests/compile_fail/own/live_defer_match_guard_registrations.and",
            r#""borrow":{"rule":"own.excl","operation":"mutable_argument","owner":"text","live_borrow":"`view`","binding":"view""#,
            (251, 255, 8, 9),
            Some((289, 293, 9, 11)),
            Some((296, 309, 9, 18)),
        ),
        (
            "tests/compile_fail/own/live_copied_view_creation.and",
            r#""borrow":{"rule":"own.excl","operation":"mutable_argument","owner":"text","live_borrow":"`again`","binding":"again""#,
            (174, 178, 7, 9),
            Some((267, 272, 10, 11)),
            Some((219, 232, 8, 18)),
        ),
        (
            "tests/compile_fail/own/live_subview_creation.and",
            r#""borrow":{"rule":"own.excl","operation":"mutable_argument","owner":"text","live_borrow":"`again`","binding":"again""#,
            (187, 191, 7, 9),
            Some((285, 290, 10, 11)),
            Some((232, 245, 8, 18)),
        ),
        (
            "tests/compile_fail/own/live_deref_view_creation.and",
            r#""borrow":{"rule":"own.excl","operation":"mutable_argument","owner":"text","live_borrow":"`indirect`","binding":"indirect""#,
            (183, 187, 7, 9),
            Some((288, 296, 10, 11)),
            Some((228, 241, 8, 18)),
        ),
        (
            "tests/compile_fail/own/live_ref_slice_index.and",
            r#""borrow":{"rule":"own.excl","operation":"mutable_argument","owner":"xs","live_borrow":"`source`","binding":"source""#,
            (221, 223, 8, 9),
            Some((267, 273, 10, 11)),
            Some((250, 256, 9, 18)),
        ),
        (
            "tests/compile_fail/own/live_defer_match_jump_operand.and",
            r#""borrow":{"rule":"own.excl","operation":"mutable_argument","owner":"text","live_borrow":"the outgoing result","binding":null"#,
            (221, 225, 8, 9),
            None,
            Some((356, 369, 12, 21)),
        ),
        (
            "tests/compile_fail/own/live_defer_block_jump_operand.and",
            r#""borrow":{"rule":"own.excl","operation":"mutable_argument","owner":"text","live_borrow":"the outgoing result","binding":null"#,
            (209, 213, 8, 9),
            None,
            Some((313, 326, 11, 19)),
        ),
    ] {
        let out = cli(&["check", "--format=json", path]);
        assert_eq!(out.status.code(), Some(1));
        let text = std::str::from_utf8(&out.stderr).unwrap();
        assert_eq!(text.lines().count(), 1);
        assert!(text.contains(r#""code":"E0601""#), "{text}");
        assert!(text.contains(evidence), "{text}");
        let location = |key, (start, end, line, column)| {
            format!(
                r#""{key}":{{"path":"{path}","start":{start},"end":{end},"line":{line},"column":{column}}}"#
            )
        };
        assert!(text.contains(&location("owner_decl", owner)), "{text}");
        if let Some(binding) = binding {
            assert!(text.contains(&location("binding_decl", binding)), "{text}");
        } else {
            assert!(!text.contains("binding_decl"), "{text}");
        }
        if let Some(creation) = creation {
            assert!(text.contains(&location("creation", creation)), "{text}");
        } else {
            assert!(!text.contains(r#""creation":"#), "{text}");
        }
        let short = cli(&["check", "--error-format=short", path]);
        assert!(!std::str::from_utf8(&short.stderr).unwrap().contains(evidence));
    }
}

#[test]
fn json_locates_the_capture_and_call_for_an_earlier_argument() {
    let path = "tests/compile_fail/own/boxed_array_argument_order.and";
    let out = cli(&["check", "--format=json", path]);
    assert_eq!(out.status.code(), Some(1));
    let text = std::str::from_utf8(&out.stderr).unwrap();
    assert_eq!(text.lines().count(), 1);
    assert!(text.contains(r#""live_borrow":"an earlier argument""#), "{text}");
    for (key, start, end, column) in [("creation", 408, 417, 10), ("later_use", 403, 434, 5)] {
        let field =
            format!(r#""{key}":{{"path":"{path}","start":{start},"end":{end},"line":12,"column":{column}}}"#);
        assert!(text.contains(&field), "{text}");
    }
}

#[test]
fn json_locates_capture_and_consumer_for_retained_members() {
    for (fixture, label, creation, later_use) in [
        ("live_direct_format_view", "an earlier interpolation part", (381, 394, 15), (371, 421, 5)),
        ("live_direct_aggregate_view", "an aggregate member", (406, 412, 19), (405, 430, 18)),
    ] {
        let path = format!("tests/compile_fail/own/{fixture}.and");
        let out = cli(&["check", "--format=json", &path]);
        assert_eq!(out.status.code(), Some(1));
        let text = std::str::from_utf8(&out.stderr).unwrap().lines().next().unwrap();
        assert!(text.contains(&format!(r#""live_borrow":"{label}""#)), "{text}");
        for (key, (start, end, column)) in [("creation", creation), ("later_use", later_use)] {
            let field = format!(
                r#""{key}":{{"path":"{path}","start":{start},"end":{end},"line":12,"column":{column}}}"#
            );
            assert!(text.contains(&field), "{text}");
        }
    }
}

#[test]
fn json_locates_slice_capture_and_consumer() {
    for (fixture, label, line, column, start, capture_end, use_end) in [
        ("live_direct_slice_index", "the indexed slice", 12, 15, 389, 395, 411),
        ("live_direct_subview_bound", "the array subview", 10, 18, 323, 334, 352),
        ("live_string_slice_bound", "the string slice", 12, 19, 414, 438, 438),
    ] {
        let path = format!("tests/compile_fail/own/{fixture}.and");
        let out = cli(&["check", "--format=json", &path]);
        assert_eq!(out.status.code(), Some(1));
        let text = std::str::from_utf8(&out.stderr).unwrap().lines().next().unwrap();
        assert!(text.contains(&format!(r#""live_borrow":"{label}""#)), "{text}");
        for (key, end) in [("creation", capture_end), ("later_use", use_end)] {
            let field = format!(
                r#""{key}":{{"path":"{path}","start":{start},"end":{end},"line":{line},"column":{column}}}"#
            );
            assert!(text.contains(&field), "{text}");
        }
    }
}

#[test]
fn json_locates_iteration_that_still_needs_the_source() {
    for (fixture, label, start, end, line, capture, column) in [
        ("string_iterator_source_live", "the iterator", 193, 249, 8, 202, 14),
        ("split_source_order", "the split input", 180, 263, 7, 193, 18),
    ] {
        let path = format!("tests/compile_fail/own/{fixture}.and");
        let out = cli(&["check", "--format=json", &path]);
        assert_eq!(out.status.code(), Some(1));
        let stderr = std::str::from_utf8(&out.stderr).unwrap();
        let mut lines = stderr.lines();
        let text = lines.next().unwrap();
        assert!(text.contains(&format!(r#""live_borrow":"{label}""#)), "{text}");
        for (key, start, end, column) in
            [("later_use", start, end, 5), ("creation", capture, capture + 4, column)]
        {
            let field = format!(
                r#""{key}":{{"path":"{path}","start":{start},"end":{end},"line":{line},"column":{column}}}"#
            );
            assert!(text.contains(&field), "{text}");
        }
        if fixture == "string_iterator_source_live" {
            let named_view = lines.next().unwrap();
            assert!(named_view.contains(r#""code":"E0603""#), "{named_view}");
            assert!(!named_view.contains(r#""creation":"#), "{named_view}");
        }
    }
}

#[test]
fn json_reports_creation_only_when_branch_results_agree() {
    for (fixture, start, end) in
        [("live_conditional_view_creation", 274, 287), ("live_match_view_creation", 277, 290)]
    {
        let path = format!("tests/compile_fail/own/{fixture}.and");
        let out = cli(&["check", "--format=json", &path]);
        assert_eq!(out.status.code(), Some(1));
        let text = std::str::from_utf8(&out.stderr).unwrap();
        let lines: Vec<_> = text.lines().collect();
        assert_eq!(lines.len(), 2, "{text}");
        for line in &lines {
            assert!(line.contains(r#""code":"E0601""#), "{line}");
        }
        let creation =
            format!(r#""creation":{{"path":"{path}","start":{start},"end":{end},"line":9,"column":18}}"#);
        assert!(lines[0].contains(&creation), "{}", lines[0]);
        assert!(!lines[1].contains(r#""creation":"#), "{}", lines[1]);
    }
}

#[test]
fn json_reports_split_capture_only_for_an_unambiguous_input() {
    let path = "tests/compile_fail/own/split_capture_provenance.and";
    let out = cli(&["check", "--format=json", path]);
    assert_eq!(out.status.code(), Some(1));
    let text = std::str::from_utf8(&out.stderr).unwrap();
    let lines: Vec<_> = text.lines().collect();
    assert_eq!(lines.len(), 2, "{text}");
    let creation = format!(r#""creation":{{"path":"{path}","start":247,"end":250,"line":9,"column":29}}"#);
    assert!(lines[0].contains(r#""owner":"sep""#) && lines[0].contains(&creation), "{}", lines[0]);
    assert!(lines[1].contains(r#""owner":"text""#) && !lines[1].contains(r#""creation":"#), "{}", lines[1]);
}

#[test]
fn json_locates_the_operation_that_still_needs_a_named_view() {
    let path = "tests/compile_fail/own/live_ref_slice_index.and";
    let out = cli(&["check", "--format=json", path]);
    assert_eq!(out.status.code(), Some(1));
    let text = std::str::from_utf8(&out.stderr).unwrap();
    assert!(text.contains(r#""binding":"source""#), "{text}");
    let later_use = format!(r#""later_use":{{"path":"{path}","start":309,"end":332,"line":11,"column":18}}"#);
    assert!(text.contains(&later_use), "{text}");

    let path = "tests/compile_fail/own/live_view_retained_args.and";
    let out = cli(&["check", "--format=json", path]);
    assert_eq!(out.status.code(), Some(1));
    let text = std::str::from_utf8(&out.stderr).unwrap();
    let later_use = format!(r#""later_use":{{"path":"{path}","start":334,"end":362,"line":11,"column":5}}"#);
    assert!(text.contains(r#""binding":"view""#) && text.contains(&later_use), "{text}");

    let path = "tests/compile_fail/own/live_indirect_slice_subview.and";
    let out = cli(&["check", "--format=json", path]);
    assert_eq!(out.status.code(), Some(1));
    let lines: Vec<_> = std::str::from_utf8(&out.stderr).unwrap().lines().collect();
    assert_eq!(lines.len(), 2);
    let later_use = format!(r#""later_use":{{"path":"{path}","start":395,"end":419,"line":13,"column":18}}"#);
    assert!(lines[0].contains(r#""binding":"view""#) && lines[0].contains(&later_use), "{}", lines[0]);
    assert!(!lines[1].contains(r#""later_use":"#), "{}", lines[1]);

    let out =
        cli(&["check", "--format=json", "tests/compile_fail/own/live_defer_match_guard_registrations.and"]);
    assert_eq!(out.status.code(), Some(1));
    let text = std::str::from_utf8(&out.stderr).unwrap();
    assert!(!text.contains(r#""later_use":"#), "{text}");
}

#[test]
fn json_locates_consumers_of_named_interpolation_and_aggregate_members() {
    let cases = [
        ("live_view_retained_format", [(345, 381, 12, 5), (495, 525, 18, 21), (643, 677, 25, 5)].as_slice()),
        ("live_named_aggregate_member", [(287, 311, 9, 20)].as_slice()),
    ];
    for (fixture, expected) in cases {
        let path = format!("tests/compile_fail/own/{fixture}.and");
        let out = cli(&["check", "--format=json", &path]);
        assert_eq!(out.status.code(), Some(1));
        let stderr = std::str::from_utf8(&out.stderr).unwrap();
        assert_eq!(stderr.lines().count(), expected.len(), "{stderr}");
        for (line, (start, end, row, column)) in stderr.lines().zip(expected) {
            let later_use = format!(
                r#""later_use":{{"path":"{path}","start":{start},"end":{end},"line":{row},"column":{column}}}"#
            );
            assert!(line.contains(r#""binding":"view""#) && line.contains(&later_use), "{line}");
        }
    }
}

#[test]
fn json_locates_a_named_views_read_in_the_next_statement() {
    let path = "tests/compile_fail/own/live_view_call.and";
    let out = cli(&["check", "--format=json", path]);
    assert_eq!(out.status.code(), Some(1));
    let text = std::str::from_utf8(&out.stderr).unwrap();
    assert!(text.contains(r#""binding":"live""#), "{text}");
    let later_use = format!(r#""later_use":{{"path":"{path}","start":339,"end":352,"line":13,"column":5}}"#);
    assert!(text.contains(&later_use), "{text}");
}

#[test]
fn json_locates_the_nearest_read_in_a_straight_line_sequence() {
    let path = "tests/compile_fail/own/live_view_later_statement.and";
    let out = cli(&["check", "--format=json", path]);
    assert_eq!(out.status.code(), Some(1));
    let stderr = std::str::from_utf8(&out.stderr).unwrap();
    let lines: Vec<_> = stderr.lines().collect();
    assert_eq!(lines.len(), 2, "{stderr}");
    let later_use = format!(r#""later_use":{{"path":"{path}","start":319,"end":332,"line":12,"column":5}}"#);
    assert!(lines[0].contains(r#""binding":"view""#) && lines[0].contains(&later_use), "{}", lines[0]);
    assert!(
        lines[1].contains(r#""binding":"view""#) && !lines[1].contains(r#""later_use":"#),
        "{}",
        lines[1]
    );
}

#[test]
fn json_locates_a_later_named_view_read_in_an_initializer() {
    let path = "tests/compile_fail/own/live_view_later_initializer.and";
    let out = cli(&["check", "--format=json", path]);
    assert_eq!(out.status.code(), Some(1));
    let text = std::str::from_utf8(&out.stderr).unwrap();
    assert!(text.contains(r#""binding":"view""#), "{text}");
    let later_use = format!(r#""later_use":{{"path":"{path}","start":330,"end":340,"line":11,"column":20}}"#);
    assert!(text.contains(&later_use), "{text}");
}

#[test]
fn json_locates_a_later_named_view_read_in_an_assignment() {
    let path = "tests/compile_fail/own/live_view_later_assignment.and";
    let out = cli(&["check", "--format=json", path]);
    assert_eq!(out.status.code(), Some(1));
    let text = std::str::from_utf8(&out.stderr).unwrap();
    assert!(text.contains(r#""operation":"assign","owner":"text""#), "{text}");
    let later_use = format!(r#""later_use":{{"path":"{path}","start":261,"end":271,"line":11,"column":12}}"#);
    assert!(text.contains(&later_use), "{text}");
}

#[test]
fn json_locates_a_later_named_view_read_in_a_compound_assignment() {
    let path = "tests/compile_fail/own/live_view_later_compound_assignment.and";
    let out = cli(&["check", "--format=json", path]);
    assert_eq!(out.status.code(), Some(1));
    let text = std::str::from_utf8(&out.stderr).unwrap();
    assert!(text.contains(r#""binding":"view""#), "{text}");
    let later_use = format!(r#""later_use":{{"path":"{path}","start":320,"end":330,"line":12,"column":13}}"#);
    assert!(text.contains(&later_use), "{text}");
}

#[test]
fn json_locates_a_later_view_read_in_a_projected_assignment() {
    let path = "tests/compile_fail/own/live_view_later_projected_assignment.and";
    let out = cli(&["check", "--format=json", path]);
    assert_eq!(out.status.code(), Some(1));
    let text = std::str::from_utf8(&out.stderr).unwrap();
    assert!(text.contains(r#""operation":"assign","owner":"text""#), "{text}");
    assert!(text.contains(r#""binding":"view""#), "{text}");
    let later_use = format!(r#""later_use":{{"path":"{path}","start":281,"end":291,"line":11,"column":17}}"#);
    assert!(text.contains(&later_use), "{text}");
}

#[test]
fn json_locates_a_later_view_read_in_an_assignment_target_index() {
    let path = "tests/compile_fail/own/live_view_later_assignment_index.and";
    let out = cli(&["check", "--format=json", path]);
    assert_eq!(out.status.code(), Some(1));
    let text = std::str::from_utf8(&out.stderr).unwrap();
    let lines: Vec<_> = text.lines().collect();
    assert_eq!(lines.len(), 2, "{text}");
    for line in &lines {
        assert!(line.contains(r#""code":"E0603""#), "{line}");
        assert!(line.contains(r#""operation":"assign","owner":"text""#), "{line}");
        assert!(line.contains(r#""binding":"view""#), "{line}");
    }
    let later_use = format!(r#""later_use":{{"path":"{path}","start":316,"end":330,"line":11,"column":13}}"#);
    assert!(lines[0].contains(&later_use), "{}", lines[0]);
    assert!(!lines[1].contains(r#""later_use":"#), "{}", lines[1]);
}

#[test]
fn json_locates_a_common_read_after_a_fallthrough_if() {
    let path = "tests/compile_fail/own/live_view_after_if_join.and";
    let out = cli(&["check", "--format=json", path]);
    assert_eq!(out.status.code(), Some(1));
    let stderr = std::str::from_utf8(&out.stderr).unwrap();
    let lines: Vec<_> = stderr.lines().collect();
    assert_eq!(lines.len(), 2, "{stderr}");
    let later_use = format!(r#""later_use":{{"path":"{path}","start":408,"end":421,"line":14,"column":9}}"#);
    assert!(lines[0].contains(r#""binding":"view""#) && lines[0].contains(&later_use), "{}", lines[0]);
    assert!(
        lines[1].contains(r#""binding":"view""#) && !lines[1].contains(r#""later_use":"#),
        "{}",
        lines[1]
    );
}

#[test]
fn json_locates_a_common_read_after_a_fallthrough_match() {
    let path = "tests/compile_fail/own/live_view_after_match_join.and";
    let out = cli(&["check", "--format=json", path]);
    assert_eq!(out.status.code(), Some(1));
    let stderr = std::str::from_utf8(&out.stderr).unwrap();
    let lines: Vec<_> = stderr.lines().collect();
    assert_eq!(lines.len(), 2, "{stderr}");
    assert!(lines.iter().all(|line| line.contains(r#""binding":"view""#)), "{stderr}");
    let later_use = format!(r#""later_use":{{"path":"{path}","start":405,"end":418,"line":16,"column":5}}"#);
    assert!(lines[0].contains(&later_use), "{}", lines[0]);
    assert!(!lines[1].contains(r#""later_use":"#), "{}", lines[1]);
}

#[test]
fn json_locates_reads_in_branch_inputs_before_an_early_exit() {
    let path = "tests/compile_fail/own/live_view_branch_input.and";
    let out = cli(&["check", "--format=json", path]);
    assert_eq!(out.status.code(), Some(1));
    let text = std::str::from_utf8(&out.stderr).unwrap();
    let lines: Vec<_> = text.lines().collect();
    assert_eq!(lines.len(), 2, "{text}");
    for (line, (start, end, row, column)) in lines.into_iter().zip([(320, 334, 12, 8), (486, 496, 20, 11)]) {
        let later_use = format!(
            r#""later_use":{{"path":"{path}","start":{start},"end":{end},"line":{row},"column":{column}}}"#
        );
        assert!(line.contains(r#""binding":"view""#) && line.contains(&later_use), "{line}");
    }
}

#[test]
fn json_locates_a_while_condition_read_without_assuming_the_body_runs() {
    let path = "tests/compile_fail/own/live_view_while_input.and";
    let out = cli(&["check", "--format=json", path]);
    assert_eq!(out.status.code(), Some(1));
    let text = std::str::from_utf8(&out.stderr).unwrap();
    let lines: Vec<_> = text.lines().collect();
    assert_eq!(lines.len(), 2, "{text}");
    assert!(lines.iter().all(|line| line.contains(r#""binding":"view""#)), "{text}");
    let later_use = format!(r#""later_use":{{"path":"{path}","start":302,"end":316,"line":12,"column":11}}"#);
    assert!(lines[0].contains(&later_use), "{}", lines[0]);
    assert!(!lines[1].contains(r#""later_use":"#), "{}", lines[1]);
}

#[test]
fn json_locates_range_bound_reads_in_evaluation_order() {
    let path = "tests/compile_fail/own/live_view_range_input.and";
    let out = cli(&["check", "--format=json", path]);
    assert_eq!(out.status.code(), Some(1));
    let text = std::str::from_utf8(&out.stderr).unwrap();
    let lines: Vec<_> = text.lines().collect();
    assert_eq!(lines.len(), 3, "{text}");
    assert!(lines.iter().all(|line| line.contains(r#""binding":"view""#)), "{text}");
    for (line, (start, end, row, column)) in lines.iter().zip([(359, 369, 12, 16), (516, 526, 19, 24)]) {
        let later_use = format!(
            r#""later_use":{{"path":"{path}","start":{start},"end":{end},"line":{row},"column":{column}}}"#
        );
        assert!(line.contains(&later_use), "{line}");
    }
    assert!(!lines[2].contains(r#""later_use":"#), "{}", lines[2]);
}

#[test]
fn json_locates_string_iterator_inputs_before_the_loop() {
    let path = "tests/compile_fail/own/indirect_str_iterator_live.and";
    let out = cli(&["check", "--format=json", path]);
    assert_eq!(out.status.code(), Some(1));
    let text = std::str::from_utf8(&out.stderr).unwrap();
    let lines: Vec<_> = text.lines().collect();
    assert_eq!(lines.len(), 2, "{text}");
    for (line, (start, end, row, column)) in lines.into_iter().zip([(355, 360, 13, 14), (552, 561, 21, 30)]) {
        let later_use = format!(
            r#""later_use":{{"path":"{path}","start":{start},"end":{end},"line":{row},"column":{column}}}"#
        );
        assert!(line.contains(r#""binding":"view""#) && line.contains(&later_use), "{line}");
    }
}

#[test]
fn json_locates_a_read_in_an_element_iterator_source_index() {
    let path = "tests/compile_fail/own/live_view_element_iterator_index.and";
    let out = cli(&["check", "--format=json", path]);
    assert_eq!(out.status.code(), Some(1));
    let text = std::str::from_utf8(&out.stderr).unwrap();
    assert_eq!(text.lines().count(), 1, "{text}");
    assert!(text.contains(r#""binding":"view""#), "{text}");
    let later_use = format!(r#""later_use":{{"path":"{path}","start":316,"end":330,"line":11,"column":22}}"#);
    assert!(text.contains(&later_use), "{text}");
}

#[test]
fn json_locates_the_source_place_of_an_element_iterator() {
    let path = "tests/compile_fail/own/live_view_element_iterator_source.and";
    let out = cli(&["check", "--format=json", path]);
    assert_eq!(out.status.code(), Some(1));
    let text = std::str::from_utf8(&out.stderr).unwrap();
    assert_eq!(text.lines().count(), 1, "{text}");
    assert!(text.contains(r#""binding":"rows""#), "{text}");
    let later_use = format!(r#""later_use":{{"path":"{path}","start":221,"end":228,"line":9,"column":17}}"#);
    assert!(text.contains(&later_use), "{text}");
}

#[test]
fn json_locates_later_reads_through_conditional_initializers() {
    let path = "tests/compile_fail/own/live_view_conditional_initializer.and";
    let out = cli(&["check", "--format=json", path]);
    assert_eq!(out.status.code(), Some(1));
    let text = std::str::from_utf8(&out.stderr).unwrap();
    let lines: Vec<_> = text.lines().collect();
    assert_eq!(lines.len(), 3, "{text}");
    assert!(lines.iter().all(|line| line.contains(r#""binding":"view""#)), "{text}");
    for (line, (start, end, row, column)) in lines.iter().zip([(394, 415, 14, 5), (547, 557, 21, 21)]) {
        let later_use = format!(
            r#""later_use":{{"path":"{path}","start":{start},"end":{end},"line":{row},"column":{column}}}"#
        );
        assert!(line.contains(&later_use), "{line}");
    }
    assert!(!lines[2].contains(r#""later_use":"#), "{}", lines[2]);
}

#[test]
fn json_locates_later_reads_through_conditional_assignments() {
    let path = "tests/compile_fail/own/live_view_conditional_assignment.and";
    let out = cli(&["check", "--format=json", path]);
    assert_eq!(out.status.code(), Some(1));
    let text = std::str::from_utf8(&out.stderr).unwrap();
    let lines: Vec<_> = text.lines().collect();
    assert_eq!(lines.len(), 3, "{text}");
    assert!(lines.iter().all(|line| line.contains(r#""binding":"view""#)), "{text}");
    for (line, (start, end, row, column)) in lines.iter().zip([(434, 463, 15, 5), (603, 613, 23, 15)]) {
        let later_use = format!(
            r#""later_use":{{"path":"{path}","start":{start},"end":{end},"line":{row},"column":{column}}}"#
        );
        assert!(line.contains(&later_use), "{line}");
    }
    assert!(!lines[2].contains(r#""later_use":"#), "{}", lines[2]);
}

#[test]
fn json_distinguishes_guaranteed_reads_from_short_circuited_reads() {
    let path = "tests/compile_fail/own/live_view_short_circuit_input.and";
    let out = cli(&["check", "--format=json", path]);
    assert_eq!(out.status.code(), Some(1));
    let text = std::str::from_utf8(&out.stderr).unwrap();
    let lines: Vec<_> = text.lines().collect();
    assert_eq!(lines.len(), 3, "{text}");
    assert!(lines.iter().all(|line| line.contains(r#""binding":"view""#)), "{text}");
    for (i, start, end, row, column) in [(0, 346, 360, 13, 17), (2, 727, 750, 30, 5)] {
        let later_use = format!(
            r#""later_use":{{"path":"{path}","start":{start},"end":{end},"line":{row},"column":{column}}}"#
        );
        assert!(lines[i].contains(&later_use), "{}", lines[i]);
    }
    assert!(!lines[1].contains(r#""later_use":"#), "{}", lines[1]);
}

#[test]
fn json_locates_reads_in_pattern_test_inputs_and_after_the_test() {
    let path = "tests/compile_fail/own/live_view_pattern_test_input.and";
    let out = cli(&["check", "--format=json", path]);
    assert_eq!(out.status.code(), Some(1));
    let text = std::str::from_utf8(&out.stderr).unwrap();
    let lines: Vec<_> = text.lines().collect();
    assert_eq!(lines.len(), 3, "{text}");
    assert!(lines.iter().all(|line| line.contains(r#""binding":"view""#)), "{text}");
    for (i, start, end, row, column) in [(0, 337, 347, 13, 8), (2, 669, 693, 28, 5)] {
        let later_use = format!(
            r#""later_use":{{"path":"{path}","start":{start},"end":{end},"line":{row},"column":{column}}}"#
        );
        assert!(lines[i].contains(&later_use), "{}", lines[i]);
    }
    assert!(!lines[1].contains(r#""later_use":"#), "{}", lines[1]);
}

#[test]
fn json_locates_reads_in_terminator_operands() {
    let cases = [
        ("live_view_terminator_input", 2, [(321, 331, 12, 12), (461, 479, 19, 22)].as_slice()),
        ("live_view_unconditional_loop", 3, [(299, 309, 10, 38)].as_slice()),
    ];
    for (fixture, count, spans) in cases {
        let path = format!("tests/compile_fail/own/{fixture}.and");
        let out = cli(&["check", "--format=json", &path]);
        assert_eq!(out.status.code(), Some(1));
        let text = std::str::from_utf8(&out.stderr).unwrap();
        let lines: Vec<_> = text.lines().collect();
        assert_eq!(lines.len(), count, "{text}");
        for (line, (start, end, row, column)) in lines.iter().zip(spans) {
            let later_use = format!(
                r#""later_use":{{"path":"{path}","start":{start},"end":{end},"line":{row},"column":{column}}}"#
            );
            assert!(line.contains(r#""binding":"view""#) && line.contains(&later_use), "{line}");
        }
        assert!(lines[spans.len()..].iter().all(|line| !line.contains(r#""later_use":"#)), "{text}");
    }
}

#[test]
fn json_locates_the_first_view_read_in_a_panic_message() {
    let path = "tests/compile_fail/own/live_view_panic_input.and";
    let out = cli(&["check", "--format=json", path]);
    assert_eq!(out.status.code(), Some(1));
    let text = std::str::from_utf8(&out.stderr).unwrap();
    let lines: Vec<_> = text.lines().collect();
    assert_eq!(lines.len(), 2, "{text}");
    assert!(lines.iter().all(|line| line.contains(r#""binding":"view""#)), "{text}");
    let later_use = format!(r#""later_use":{{"path":"{path}","start":343,"end":357,"line":13,"column":21}}"#);
    assert!(lines[0].contains(&later_use), "{text}");
    assert!(!lines[1].contains(r#""later_use":"#), "{text}");
}

#[test]
fn json_locates_a_return_operand_read_before_deferred_cleanup() {
    let path = "tests/compile_fail/own/live_view_deferred_return_input.and";
    let out = cli(&["check", "--format=json", path]);
    assert_eq!(out.status.code(), Some(1));
    let text = std::str::from_utf8(&out.stderr).unwrap();
    assert_eq!(text.lines().count(), 1, "{text}");
    assert!(text.contains(r#""binding":"view""#), "{text}");
    let later_use = format!(r#""later_use":{{"path":"{path}","start":325,"end":335,"line":12,"column":12}}"#);
    assert!(text.contains(&later_use), "{text}");
}

#[test]
fn json_locates_a_return_operand_read_in_a_cleanup_cfg_arm() {
    let path = "tests/compile_fail/own/live_view_cfg_return_input.and";
    let out = cli(&["check", "--format=json", path]);
    assert_eq!(out.status.code(), Some(1));
    let text = std::str::from_utf8(&out.stderr).unwrap();
    assert_eq!(text.lines().count(), 1, "{text}");
    assert!(text.contains(r#""binding":"view""#), "{text}");
    let later_use = format!(r#""later_use":{{"path":"{path}","start":387,"end":397,"line":14,"column":16}}"#);
    assert!(text.contains(&later_use), "{text}");
}

#[test]
fn json_locates_terminal_operand_only_after_the_conditional_exit_check() {
    let path = "tests/compile_fail/own/live_view_cfg_terminal_input.and";
    let out = cli(&["check", "--format=json", path]);
    assert_eq!(out.status.code(), Some(1));
    let text = std::str::from_utf8(&out.stderr).unwrap();
    let lines: Vec<_> = text.lines().collect();
    assert_eq!(lines.len(), 2, "{text}");
    assert!(lines.iter().all(|line| line.contains(r#""binding":"view""#)), "{text}");
    let later_use = format!(r#""later_use":{{"path":"{path}","start":401,"end":411,"line":14,"column":12}}"#);
    assert!(lines[0].contains(&later_use), "{}", lines[0]);
    assert!(!lines[1].contains(r#""later_use":"#), "{}", lines[1]);
}

#[test]
fn json_locates_a_borrowed_arm_tail_only_on_its_fallthrough_path() {
    let path = "tests/compile_fail/own/live_view_cfg_arm_tail.and";
    let out = cli(&["check", "--format=json", path]);
    assert_eq!(out.status.code(), Some(1));
    let text = std::str::from_utf8(&out.stderr).unwrap();
    let lines: Vec<_> = text.lines().collect();
    assert_eq!(lines.len(), 2, "{text}");
    assert!(lines.iter().all(|line| line.contains(r#""binding":"view""#)), "{text}");
    let later_use = format!(r#""later_use":{{"path":"{path}","start":439,"end":443,"line":15,"column":9}}"#);
    assert!(lines[0].contains(&later_use), "{}", lines[0]);
    assert!(!lines[1].contains(r#""later_use":"#), "{}", lines[1]);
}

#[test]
fn json_locates_a_forwarded_tail_only_in_its_own_fallthrough_segment() {
    let path = "tests/compile_fail/own/live_view_cfg_forwarded_tail.and";
    let out = cli(&["check", "--format=json", path]);
    assert_eq!(out.status.code(), Some(1));
    let text = std::str::from_utf8(&out.stderr).unwrap();
    let lines: Vec<_> = text.lines().collect();
    assert_eq!(lines.len(), 2, "{text}");
    assert!(lines.iter().all(|line| line.contains(r#""binding":"view""#)), "{text}");
    let later_use = format!(r#""later_use":{{"path":"{path}","start":435,"end":439,"line":15,"column":13}}"#);
    assert!(lines[0].contains(&later_use), "{}", lines[0]);
    assert!(!lines[1].contains(r#""later_use":"#), "{}", lines[1]);
}

#[test]
fn json_locates_a_scalar_arm_tail_only_after_the_exit_check() {
    let path = "tests/compile_fail/own/live_view_cfg_scalar_arm_tail.and";
    let out = cli(&["check", "--format=json", path]);
    assert_eq!(out.status.code(), Some(1));
    let text = std::str::from_utf8(&out.stderr).unwrap();
    let lines: Vec<_> = text.lines().collect();
    assert_eq!(lines.len(), 2, "{text}");
    assert!(lines.iter().all(|line| line.contains(r#""binding":"view""#)), "{text}");
    let later_use = format!(r#""later_use":{{"path":"{path}","start":434,"end":444,"line":14,"column":9}}"#);
    assert!(lines[0].contains(&later_use), "{}", lines[0]);
    assert!(!lines[1].contains(r#""later_use":"#), "{}", lines[1]);
}

#[test]
fn json_locates_the_next_cleanup_cfg_exit_condition() {
    let path = "tests/compile_fail/own/live_view_cfg_exit_condition.and";
    let out = cli(&["check", "--format=json", path]);
    assert_eq!(out.status.code(), Some(1));
    let text = std::str::from_utf8(&out.stderr).unwrap();
    let lines: Vec<_> = text.lines().collect();
    assert_eq!(lines.len(), 2, "{text}");
    assert!(lines.iter().all(|line| line.contains(r#""binding":"view""#)), "{text}");
    let later_use = format!(r#""later_use":{{"path":"{path}","start":386,"end":400,"line":14,"column":8}}"#);
    assert!(lines[0].contains(&later_use), "{}", lines[0]);
    assert!(!lines[1].contains(r#""later_use":"#), "{}", lines[1]);
}

#[test]
fn json_locates_a_nested_cfg_condition_only_inside_its_outer_arm() {
    let path = "tests/compile_fail/own/live_view_cfg_nested_condition.and";
    let out = cli(&["check", "--format=json", path]);
    assert_eq!(out.status.code(), Some(1));
    let text = std::str::from_utf8(&out.stderr).unwrap();
    let lines: Vec<_> = text.lines().collect();
    assert_eq!(lines.len(), 2, "{text}");
    assert!(lines.iter().all(|line| line.contains(r#""binding":"view""#)), "{text}");
    let later_use = format!(r#""later_use":{{"path":"{path}","start":369,"end":383,"line":13,"column":12}}"#);
    assert!(lines[0].contains(&later_use), "{}", lines[0]);
    assert!(!lines[1].contains(r#""later_use":"#), "{}", lines[1]);
}

#[test]
fn json_locates_the_outer_cleanup_cfg_condition() {
    let path = "tests/compile_fail/own/live_view_cfg_root_condition.and";
    let out = cli(&["check", "--format=json", path]);
    assert_eq!(out.status.code(), Some(1));
    let text = std::str::from_utf8(&out.stderr).unwrap();
    assert_eq!(text.lines().count(), 1, "{text}");
    assert!(text.contains(r#""binding":"view""#), "{text}");
    let later_use = format!(r#""later_use":{{"path":"{path}","start":318,"end":332,"line":12,"column":8}}"#);
    assert!(text.contains(&later_use), "{text}");
}

#[test]
fn json_locates_the_enclosing_tail_only_on_cleanup_fallthrough() {
    let path = "tests/compile_fail/own/live_view_cfg_fallthrough_tail.and";
    let out = cli(&["check", "--format=json", path]);
    assert_eq!(out.status.code(), Some(1));
    let text = std::str::from_utf8(&out.stderr).unwrap();
    let lines: Vec<_> = text.lines().collect();
    assert_eq!(lines.len(), 2, "{text}");
    assert!(lines.iter().all(|line| line.contains(r#""binding":"view""#)), "{text}");
    let later_use = format!(r#""later_use":{{"path":"{path}","start":389,"end":399,"line":14,"column":5}}"#);
    assert!(lines[0].contains(&later_use), "{}", lines[0]);
    assert!(!lines[1].contains(r#""later_use":"#), "{}", lines[1]);
}

#[test]
fn json_locates_a_borrowed_sequence_condition_after_an_exit_check() {
    let path = "tests/compile_fail/own/live_view_cfg_borrowed_sequence_condition.and";
    let out = cli(&["check", "--format=json", path]);
    assert_eq!(out.status.code(), Some(1));
    let text = std::str::from_utf8(&out.stderr).unwrap();
    let lines: Vec<_> = text.lines().collect();
    assert_eq!(lines.len(), 2, "{text}");
    assert!(lines.iter().all(|line| line.contains(r#""binding":"view""#)), "{text}");
    let later_use = format!(r#""later_use":{{"path":"{path}","start":446,"end":460,"line":16,"column":16}}"#);
    assert!(lines[0].contains(&later_use), "{}", lines[0]);
    assert!(!lines[1].contains(r#""later_use":"#), "{}", lines[1]);
}

#[test]
fn json_locates_terminal_conditions_after_early_exit_checks() {
    let path = "tests/compile_fail/own/live_view_cfg_terminal_condition.and";
    let out = cli(&["check", "--format=json", path]);
    assert_eq!(out.status.code(), Some(1));
    let text = std::str::from_utf8(&out.stderr).unwrap();
    let lines: Vec<_> = text.lines().collect();
    assert_eq!(lines.len(), 3, "{text}");
    assert!(lines.iter().all(|line| line.contains(r#""binding":"view""#)), "{text}");
    for (i, start, end, row, column) in [(0, 456, 470, 16, 12), (2, 1015, 1029, 39, 8)] {
        let later_use = format!(
            r#""later_use":{{"path":"{path}","start":{start},"end":{end},"line":{row},"column":{column}}}"#
        );
        assert!(lines[i].contains(&later_use), "{}", lines[i]);
    }
    assert!(!lines[1].contains(r#""later_use":"#), "{}", lines[1]);
}

#[test]
fn json_locates_a_nested_result_condition_only_in_its_arm() {
    let path = "tests/compile_fail/own/live_view_cfg_conditional_arm_input.and";
    let out = cli(&["check", "--format=json", path]);
    assert_eq!(out.status.code(), Some(1));
    let text = std::str::from_utf8(&out.stderr).unwrap();
    let lines: Vec<_> = text.lines().collect();
    assert_eq!(lines.len(), 2, "{text}");
    assert!(lines.iter().all(|line| line.contains(r#""binding":"view""#)), "{text}");
    let later_use = format!(r#""later_use":{{"path":"{path}","start":428,"end":442,"line":15,"column":16}}"#);
    assert!(lines[0].contains(&later_use), "{}", lines[0]);
    assert!(!lines[1].contains(r#""later_use":"#), "{}", lines[1]);
}

#[test]
fn json_locates_match_scrutinees_before_structured_jumps() {
    let path = "tests/compile_fail/own/live_view_cfg_match_input.and";
    let out = cli(&["check", "--format=json", path]);
    assert_eq!(out.status.code(), Some(1));
    let text = std::str::from_utf8(&out.stderr).unwrap();
    let lines: Vec<_> = text.lines().collect();
    assert_eq!(lines.len(), 2, "{text}");
    for (line, (start, end, row, column)) in lines.iter().zip([(378, 388, 13, 20), (640, 650, 25, 18)]) {
        let later_use = format!(
            r#""later_use":{{"path":"{path}","start":{start},"end":{end},"line":{row},"column":{column}}}"#
        );
        assert!(line.contains(r#""binding":"view""#) && line.contains(&later_use), "{line}");
    }
}

#[test]
fn json_locates_a_jump_sequence_operand_only_after_the_exit_check() {
    let path = "tests/compile_fail/own/live_view_cfg_jump_sequence_input.and";
    let out = cli(&["check", "--format=json", path]);
    assert_eq!(out.status.code(), Some(1));
    let text = std::str::from_utf8(&out.stderr).unwrap();
    let lines: Vec<_> = text.lines().collect();
    assert_eq!(lines.len(), 2, "{text}");
    assert!(lines.iter().all(|line| line.contains(r#""binding":"view""#)), "{text}");
    let later_use = format!(r#""later_use":{{"path":"{path}","start":438,"end":448,"line":15,"column":16}}"#);
    assert!(lines[0].contains(&later_use), "{}", lines[0]);
    assert!(!lines[1].contains(r#""later_use":"#), "{}", lines[1]);
}

#[test]
fn json_omits_a_post_join_read_when_a_branch_can_loop() {
    let path = "tests/compile_fail/own/live_view_after_branch_loop.and";
    let out = cli(&["check", "--format=json", path]);
    assert_eq!(out.status.code(), Some(1));
    let text = std::str::from_utf8(&out.stderr).unwrap();
    assert_eq!(text.lines().count(), 1, "{text}");
    assert!(text.contains(r#""code":"E0601"#) && text.contains(r#""binding":"view""#), "{text}");
    assert!(!text.contains(r#""later_use":"#), "{text}");
}

#[test]
fn json_omits_the_call_witness_when_an_argument_can_loop() {
    let path = "tests/compile_fail/own/live_view_call_argument_loop.and";
    let out = cli(&["check", "--format=json", path]);
    assert_eq!(out.status.code(), Some(1));
    let text = std::str::from_utf8(&out.stderr).unwrap();
    let lines: Vec<_> = text.lines().collect();
    assert_eq!(lines.len(), 2, "{text}");
    for line in &lines {
        assert!(line.contains(r#""code":"E0601"#), "{line}");
        assert!(!line.contains(r#""later_use":"#), "{line}");
    }
    assert!(lines[0].contains(r#""binding":"view""#), "{text}");
    assert!(lines[1].contains(r#""live_borrow":"an earlier argument","binding":null"#), "{text}");
    let creation = format!(r#""creation":{{"path":"{path}","start":521,"end":534,"line":21,"column":10}}"#);
    assert!(lines[1].contains(&creation), "{text}");
}

#[test]
fn json_preserves_direct_capture_locations_without_unreachable_consumers() {
    let path = "tests/compile_fail/own/live_view_direct_consumer_loop.and";
    let out = cli(&["check", "--format=json", path]);
    assert_eq!(out.status.code(), Some(1));
    let text = std::str::from_utf8(&out.stderr).unwrap();
    let lines: Vec<_> = text.lines().collect();
    assert_eq!(lines.len(), 2, "{text}");
    let expected =
        [("an earlier interpolation part", 291, 304, 10, 15), ("an aggregate member", 433, 446, 15, 19)];
    for (line, (label, start, end, row, col)) in lines.into_iter().zip(expected) {
        let creation = format!(
            r#""creation":{{"path":"{path}","start":{start},"end":{end},"line":{row},"column":{col}}}"#
        );
        assert!(line.contains(r#""code":"E0601"#) && line.contains(label), "{line}");
        assert!(line.contains(&creation) && !line.contains(r#""later_use":"#), "{line}");
    }
}

#[test]
fn json_omits_direct_slice_consumers_when_an_operand_can_loop() {
    let path = "tests/compile_fail/own/live_view_direct_slice_loop.and";
    let out = cli(&["check", "--format=json", path]);
    assert_eq!(out.status.code(), Some(1));
    let text = std::str::from_utf8(&out.stderr).unwrap();
    let lines: Vec<_> = text.lines().collect();
    assert_eq!(lines.len(), 2, "{text}");
    let expected = [("the indexed slice", 274, 287, 10), ("the string slice", 462, 532, 20)];
    for (line, (label, start, end, row)) in lines.into_iter().zip(expected) {
        let creation =
            format!(r#""creation":{{"path":"{path}","start":{start},"end":{end},"line":{row},"column":18}}"#);
        assert!(line.contains(r#""code":"E0601"#) && line.contains(label), "{line}");
        assert!(line.contains(&creation) && !line.contains(r#""later_use":"#), "{line}");
    }
}

#[test]
fn json_preserves_split_capture_without_an_unreachable_loop_span() {
    let path = "tests/compile_fail/own/live_view_split_separator_loop.and";
    let out = cli(&["check", "--format=json", path]);
    assert_eq!(out.status.code(), Some(1));
    let text = std::str::from_utf8(&out.stderr).unwrap();
    assert_eq!(text.lines().count(), 1, "{text}");
    assert!(
        text.contains(r#""code":"E0601""#) && text.contains(r#""live_borrow":"the split input""#),
        "{text}"
    );
    let creation = format!(r#""creation":{{"path":"{path}","start":174,"end":178,"line":7,"column":18}}"#);
    assert!(text.contains(&creation) && !text.contains(r#""later_use":"#), "{text}");
}
