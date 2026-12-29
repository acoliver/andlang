//! Human-readable diagnostics parity: the self-hosted compiler gives
//! stage0's human format, byte for byte, for errors, warnings, related
//! notes, help and fixes, in the default and explicit formats, while
//! short and JSON stay as they were. The checks are by `check`, from the
//! repository root, on fixtures both compilers accept as diagnostics.

mod fixtures;

use std::path::{Path, PathBuf};
use std::process::{Command, Output};
use std::sync::OnceLock;

/// The self-hosted compiler, built once by stage0 with `--release`.
fn self_hosted() -> &'static Path {
    static EXE: OnceLock<PathBuf> = OnceLock::new();
    EXE.get_or_init(|| fixtures::build_stage1("andlang-human-stage1"))
}

fn stage0() -> &'static Path {
    Path::new(env!("CARGO_BIN_EXE_andlang"))
}

fn run(exe: &Path, args: &[&str]) -> Output {
    let root = fixtures::root();
    Command::new(exe)
        .args(args)
        .current_dir(&root)
        .env("ANDLANG_STD_DIR", root.join("std"))
        .env("ANDLANG_RUNTIME_DIR", root.join("runtime"))
        .env("ANDLANG_CACHE_DIR", Path::new(env!("CARGO_TARGET_TMPDIR")).join("human-diagnostics-cache"))
        .output()
        .unwrap()
}

fn text(bytes: &[u8]) -> String {
    String::from_utf8(bytes.to_vec()).expect("UTF-8 output")
}

/// Stage0 and the self-hosted compiler agree on status, stdout and
/// stderr for `check` with the given format flag, or no flag.
fn agree(path: &str, flag: Option<&str>) -> (Option<i32>, String, String) {
    let args: Vec<&str> = match flag {
        Some(f) => vec!["check", f, path],
        None => vec!["check", path],
    };
    let old = run(stage0(), &args);
    let new = run(self_hosted(), &args);
    assert_eq!(
        (old.status.code(), old.stdout.as_slice(), old.stderr.as_slice()),
        (new.status.code(), new.stdout.as_slice(), new.stderr.as_slice()),
        "{path} with {flag:?}:\n  stage0: {:?}\n  self-hosted: {:?}",
        old,
        new
    );
    (old.status.code(), text(&old.stdout), text(&old.stderr))
}

/// The human format, and the default: a location, the source line and
/// carets, and the help, with the same status as short.
#[test]
fn human_error_shows_location_excerpt_carets_and_help() {
    let path = "tests/compile_fail/unknown_function.and";
    let (status, _, stderr) = agree(path, Some("--error-format=human"));
    assert_eq!(status, Some(1));
    let expected = concat!(
        "error[E0305]: unknown name `printn`\n",
        " --> tests/compile_fail/unknown_function.and:6:5\n",
        "  |\n",
        "6 |     printn(\"typo\")\n",
        "  |     ^^^^^^\n",
        "  = help: a similar name exists: `print`\n",
        "\n",
    );
    assert_eq!(stderr, expected);
    let (default_status, _, default) = agree(path, None);
    assert_eq!((default_status, default.as_str()), (status, expected));
    let (short_status, _, short) = agree(path, Some("--error-format=short"));
    assert_eq!(short_status, status);
    assert_eq!(short, "tests/compile_fail/unknown_function.and:6:5: error[E0305]: unknown name `printn`\n");
}

/// A warning in human format, with status 0.
#[test]
fn human_warning_is_status_zero_with_help() {
    let path = "tests/check/bitwise_comparison_warning.and";
    let (status, _, stderr) = agree(path, Some("--error-format=human"));
    assert_eq!(status, Some(0));
    assert!(stderr.starts_with("warning[W0201]: `&` mixed with `==` without parentheses\n"), "{stderr}");
    assert!(stderr.contains(" --> tests/check/bitwise_comparison_warning.and:8:15\n"), "{stderr}");
    assert!(stderr.contains("8 |     const w = flags & 4 == 4\n"), "{stderr}");
    assert!(stderr.contains("  |               ^^^^^^^^^\n"), "{stderr}");
    assert!(
        stderr.contains("  = help: add parentheses to make the intended grouping explicit\n"),
        "{stderr}"
    );
    assert!(stderr.ends_with("\n\n"), "{stderr}");
}

/// Related notes and help in human format, with the primary span.
#[test]
fn human_related_notes_name_their_places() {
    let path = "tests/compile_fail/own/live_defer_match_guard_registrations.and";
    let (status, _, stderr) = agree(path, Some("--error-format=human"));
    assert_eq!(status, Some(1));
    assert!(
        stderr.contains("error[E0601]: `text` is passed as `mut` while `view` still borrows it\n"),
        "{stderr}"
    );
    assert!(
        stderr.contains(" --> tests/compile_fail/own/live_defer_match_guard_registrations.and:16:26\n"),
        "{stderr}"
    );
    assert!(stderr.contains("16 |                 grow(mut text)\n"), "{stderr}");
    assert!(stderr.contains("  = note: tests/compile_fail/own/live_defer_match_guard_registrations.and:9:18: `text` is borrowed here\n"), "{stderr}");
    assert!(
        stderr.contains("  = help: use the view for the last time before the mutable call\n"),
        "{stderr}"
    );
}

/// A fix in human format, with its help.
#[test]
fn human_fix_shows_the_replacement() {
    let path = "tests/compile_fail/let_keyword.and";
    let (status, _, stderr) = agree(path, Some("--error-format=human"));
    assert_eq!(status, Some(1));
    assert!(stderr.contains("error[E0108]: `let` is not an Andlang keyword\n"), "{stderr}");
    assert!(stderr.contains("5 |     let x = \"no\"\n"), "{stderr}");
    assert!(stderr.contains("  |     ^^^\n"), "{stderr}");
    assert!(
        stderr.contains("  = help: use `const` for an immutable binding or `var` for a mutable one\n"),
        "{stderr}"
    );
    assert!(stderr.contains("  = fix: replace `let` with `const`\n"), "{stderr}");
    assert!(stderr.ends_with("\n\n"), "{stderr}");
}

/// A successful check is quiet in every format, default included.
#[test]
fn successful_check_is_quiet_in_human_and_default() {
    for flag in
        [Some("--error-format=human"), None, Some("--error-format=short"), Some("--error-format=json")]
    {
        assert_eq!(agree("tests/run/hello.and", flag), (Some(0), String::new(), String::new()), "{flag:?}");
    }
}

/// A driver error has no place: it reads the same in human, short and
/// default, and the JSON form names the path with a null span.
#[test]
fn driver_error_is_the_same_in_human_and_short() {
    let missing = "tests/tooling-no-such-file.and";
    let (human_status, _, human) = agree(missing, Some("--error-format=human"));
    assert_eq!(human_status, Some(1));
    assert!(human.starts_with("error[E0003]: cannot read `tests/tooling-no-such-file.and`:"), "{human}");
    assert_eq!(human, agree(missing, Some("--error-format=short")).2);
    assert_eq!(human, agree(missing, None).2);
    let (_, _, json) = agree(missing, Some("--error-format=json"));
    assert!(
        json.starts_with(r#"{"version":1,"severity":"error","code":"E0003","message":"cannot read"#),
        "{json}"
    );
    assert!(json.ends_with(&format!("\"path\":\"{missing}\",\"span\":null,\"help\":null}}\n")), "{json}");
    assert_eq!(json.lines().count(), 1);
}

/// Syntax diagnostics in human format, and the short and JSON forms
/// unchanged.
#[test]
fn syntax_error_in_human_and_other_formats() {
    let path = "tests/compile_fail/unterminated_string.and";
    let (status, _, stderr) = agree(path, Some("--error-format=human"));
    assert_eq!(status, Some(1));
    assert!(stderr.starts_with("error["), "{stderr}");
    assert!(stderr.contains(" --> tests/compile_fail/unterminated_string.and:"), "{stderr}");
    assert!(stderr.contains("  |\n"), "{stderr}");
    assert!(stderr.contains("^"), "{stderr}");
    assert!(stderr.ends_with("\n\n"), "{stderr}");
    let (short_status, _, short) = agree(path, Some("--error-format=short"));
    assert_eq!(short_status, status);
    assert!(short.starts_with("tests/compile_fail/unterminated_string.and:"), "{short}");
    let (_, _, json) = agree(path, Some("--error-format=json"));
    assert!(json.starts_with(r#"{"version":1,"severity":"error""#), "{json}");
}

/// An insertion fix replaces the empty string at its place: human
/// shows `replace `` with ...`, as stage0's `text.get(start..start)`
/// succeeds and yields an empty original.
/// The fixture is since v0.2, so stage0 accepts it and only the
/// self-hosted compiler reports it; its human and short forms are
/// checked here.
#[test]
fn human_insertion_fix_replaces_the_empty_string() {
    let path = "tests/compile_fail/own/take_marker_required.and";
    let out = run(self_hosted(), &["check", "--error-format=human", path]);
    assert_eq!(out.status.code(), Some(1));
    assert!(out.stdout.is_empty());
    let stderr = text(&out.stderr);
    assert!(
        stderr.contains("error[E0507]: `name` is moved into a `take` parameter: write `take name`\n"),
        "{stderr}"
    );
    assert!(stderr.contains("14 | fn relay(take name: String) -> usize { record(name) }\n"), "{stderr}");
    assert!(stderr.contains("  = fix: replace `` with `take `\n"), "{stderr}");
    assert!(!stderr.contains("= fix: write"), "{stderr}");
    let out = run(self_hosted(), &["check", "--error-format=short", path]);
    assert_eq!(out.status.code(), Some(1));
    assert!(text(&out.stderr).contains("error[E0507]"));
}

/// A tab before the span keeps its width in the caret line.
#[test]
fn human_carets_keep_a_tab_before_the_span() {
    let dir = Path::new(env!("CARGO_TARGET_TMPDIR")).join("human-tab");
    std::fs::create_dir_all(&dir).unwrap();
    let path = dir.join("tab.and");
    std::fs::write(&path, "fn main() {\n\tprintn(\"x\")\n}\n").unwrap();
    let shown = path.to_str().unwrap();
    let old = run(stage0(), &["check", "--error-format=human", shown]);
    let new = run(self_hosted(), &["check", "--error-format=human", shown]);
    assert_eq!(
        (old.status.code(), old.stdout.as_slice(), old.stderr.as_slice()),
        (new.status.code(), new.stdout.as_slice(), new.stderr.as_slice()),
        "stage0: {:?}\nself-hosted: {:?}",
        old,
        new
    );
    let stderr = text(&old.stderr);
    assert!(stderr.contains("2 | \tprintn(\"x\")\n  | \t^^^^^^\n"), "{stderr:?}");
}

/// A diagnostic on a line past 9 widens the gutter.
#[test]
fn human_gutter_widens_past_nine_lines() {
    let dir = Path::new(env!("CARGO_TARGET_TMPDIR")).join("human-gutter");
    std::fs::create_dir_all(&dir).unwrap();
    let path = dir.join("gutter.and");
    let mut source = String::from("fn main() {\n");
    for _ in 0..10 {
        source.push_str("    const _ = 1\n");
    }
    source.push_str("    printn(\"x\")\n}\n");
    std::fs::write(&path, source).unwrap();
    let shown = path.to_str().unwrap();
    let old = run(stage0(), &["check", "--error-format=human", shown]);
    let new = run(self_hosted(), &["check", "--error-format=human", shown]);
    assert_eq!(
        (old.status.code(), old.stdout.as_slice(), old.stderr.as_slice()),
        (new.status.code(), new.stdout.as_slice(), new.stderr.as_slice()),
        "stage0: {:?}\nself-hosted: {:?}",
        old,
        new
    );
    let stderr = text(&old.stderr);
    assert!(stderr.contains("  --> "), "{stderr}");
    assert!(stderr.contains("12 |     printn(\"x\")\n"), "{stderr}");
    assert!(stderr.contains("   |     ^^^^^^\n"), "{stderr}");
}

/// CRLF endings, a tab before a multibyte character, and a span that
/// starts after it: the default human output agrees byte for byte,
/// with the line shown without its CR, the tab kept in the caret pad,
/// and the column counted in characters.
#[test]
fn human_crlf_tab_and_multibyte_match_byte_for_byte() {
    let dir = Path::new(env!("CARGO_TARGET_TMPDIR")).join("human-crlf");
    std::fs::create_dir_all(&dir).unwrap();
    let path = dir.join("crlf.and");
    std::fs::write(&path, "fn main() {\r\n\tprintln(\"café\"); printn(\"x\")\r\n}\r\n").unwrap();
    let shown = path.to_str().unwrap();
    let (status, _, stderr) = agree(shown, None);
    assert_eq!(status, Some(1));
    assert!(!stderr.contains('\r'), "{stderr:?}");
    assert!(stderr.contains("error[E0305]: unknown name `printn`\n"), "{stderr}");
    assert!(stderr.contains(&format!(" --> {shown}:2:19\n")), "{stderr}");
    assert!(stderr.contains("2 | \tprintln(\"café\"); printn(\"x\")\n"), "{stderr}");
    assert!(stderr.contains("  | \t                 ^^^^^^\n"), "{stderr}");
    assert!(stderr.contains("  = help: a similar name exists: `print`\n"), "{stderr}");
}

/// `check --fix` edits the source in the default human format, the
/// explicit human format, the short format and JSON, and reports
/// status 1 on the first check.
#[test]
fn check_fix_edits_source_in_default_human_explicit_human_short_and_json() {
    let original = "fn main() {\n    let x = 1\n    let mut y = 2\n    y += x\n}\n";
    let fixed = "fn main() {\n    const x = 1\n    var y = 2\n    y += x\n}\n";
    for (name, args) in [
        ("human-fix-default", vec!["check", "--fix"]),
        ("human-fix-explicit", vec!["check", "--fix", "--error-format=human"]),
        ("human-fix-short", vec!["check", "--fix", "--error-format=short"]),
        ("human-fix-json", vec!["check", "--fix", "--error-format=json"]),
    ] {
        let dir = Path::new(env!("CARGO_TARGET_TMPDIR")).join(name);
        std::fs::create_dir_all(&dir).unwrap();
        let path = dir.join("fix.and");
        std::fs::write(&path, original).unwrap();
        let mut run_args: Vec<&str> = args.clone();
        run_args.push(path.to_str().unwrap());
        let out = run(self_hosted(), &run_args);
        assert_eq!(out.status.code(), Some(1), "{name}: {out:?}");
        assert!(out.stdout.is_empty(), "{name}: {out:?}");
        let stderr = text(&out.stderr);
        assert!(stderr.contains("E0108"), "{name}: {stderr}");
        assert!(stderr.contains("andlang: applied 2 fix(es) to"), "{name}: {stderr}");
        if name == "human-fix-default" || name == "human-fix-explicit" {
            assert!(stderr.contains(" --> "), "{name}: {stderr}");
            assert!(stderr.contains("  = fix: "), "{name}: {stderr}");
        }
        if name == "human-fix-json" {
            assert!(stderr.starts_with(r#"{"version":1,"severity":"error""#), "{name}: {stderr}");
        }
        assert_eq!(std::fs::read_to_string(&path).unwrap(), fixed, "{name}");
        let out = run(self_hosted(), &["check", path.to_str().unwrap()]);
        assert_eq!(out.status.code(), Some(0), "{name} second check: {out:?}");
        assert!(out.stdout.is_empty() && out.stderr.is_empty(), "{name} second check: {out:?}");
    }
}

/// A driver error under `check --fix` in human format keeps its
/// one-line form and status 1, and does not fall through to fix
/// application.
#[test]
fn check_fix_driver_error_keeps_one_line_human_form() {
    let out =
        run(self_hosted(), &["check", "--fix", "--error-format=human", "tests/tooling-no-such-file.and"]);
    assert_eq!(out.status.code(), Some(1));
    assert!(out.stdout.is_empty());
    let stderr = text(&out.stderr);
    assert_eq!(stderr.lines().count(), 1, "{stderr}");
    assert!(stderr.starts_with("error[E0003]: cannot read `tests/tooling-no-such-file.and`:"), "{stderr}");
    let out =
        run(self_hosted(), &["check", "--fix", "--error-format=json", "tests/tooling-no-such-file.and"]);
    assert_eq!(out.status.code(), Some(1));
    let stderr = text(&out.stderr);
    assert_eq!(stderr.lines().count(), 1, "{stderr}");
    assert!(stderr.contains(r#""span":null"#), "{stderr}");
}

/// A missing filename with a newline stays a driver error: JSON
/// escapes the newline in both the message and the path and stays on
/// one line, and human keeps the plain message.
#[test]
fn driver_error_with_newline_in_missing_filename() {
    let missing = "tests/tooling-no\nsuch-file.and";
    let (human_status, _, human) = agree(missing, Some("--error-format=human"));
    assert_eq!(human_status, Some(1));
    assert!(human.starts_with("error[E0003]: cannot read `tests/tooling-no\nsuch-file.and`:"), "{human}");
    assert_eq!(human, agree(missing, Some("--error-format=short")).2);
    assert_eq!(human, agree(missing, None).2);
    let (json_status, _, json) = agree(missing, Some("--error-format=json"));
    assert_eq!(json_status, Some(1));
    assert_eq!(json.lines().count(), 1, "{json:?}");
    assert!(json.contains(r#""message":"cannot read `tests/tooling-no\nsuch-file.and`:"#), "{json}");
    assert!(
        json.ends_with(concat!(r#""path":"tests/tooling-no\nsuch-file.and","span":null,"help":null}"#, "\n")),
        "{json}"
    );
}

/// A human syntax diagnostic with a fix is printed whole and the file
/// is edited, rather than being treated as a one-line driver error.
#[test]
fn check_fix_human_syntax_diagnostic_is_printed_and_applied() {
    let dir = Path::new(env!("CARGO_TARGET_TMPDIR")).join("human-fix-single");
    std::fs::create_dir_all(&dir).unwrap();
    let path = dir.join("single.and");
    std::fs::write(&path, "fn main() {\n    let x = \"no\"\n}\n").unwrap();
    let out = run(self_hosted(), &["check", "--fix", path.to_str().unwrap()]);
    assert_eq!(out.status.code(), Some(1));
    assert!(out.stdout.is_empty());
    let stderr = text(&out.stderr);
    assert!(stderr.contains("error[E0108]: `let` is not an Andlang keyword\n"), "{stderr}");
    assert!(stderr.contains(" --> "), "{stderr}");
    assert!(stderr.contains("2 |     let x = \"no\"\n"), "{stderr}");
    assert!(stderr.contains("  = fix: replace `let` with `const`\n"), "{stderr}");
    assert!(stderr.contains("andlang: applied 1 fix(es) to"), "{stderr}");
    assert_eq!(std::fs::read_to_string(&path).unwrap(), "fn main() {\n    const x = \"no\"\n}\n");
    let out = run(self_hosted(), &["check", path.to_str().unwrap()]);
    assert_eq!(out.status.code(), Some(0), "{out:?}");
}
