//! Rust to share the stage1 build and process checks of the interpreter
//! harness. The generated runner must not require a native guest build.

use super::{compiler, fixtures, refused};
use std::path::Path;
use std::process::{Command, Output};

fn run(name: &str, text: &str, options: &[&str], interpreted: bool) -> Output {
    let dir = Path::new(env!("CARGO_TARGET_TMPDIR")).join("test-workers").join(name);
    std::fs::create_dir_all(&dir).unwrap();
    let path = dir.join("entry.and");
    std::fs::write(&path, text).unwrap();
    let mut cmd = Command::new(compiler());
    cmd.current_dir(fixtures::root()).arg("test");
    if interpreted {
        cmd.arg("--interp").env("CC", "/nonexistent/andlang-no-cc");
    }
    cmd.args(options).arg(path).env("ANDLANG_CACHE_DIR", dir.join("cache")).output().unwrap()
}

#[test]
fn interpreted_cases_preserve_guest_exit_and_report_warnings_once() {
    const PROGRAM: &str = r#"import std.process
fn warning(a: i64, b: i64) -> bool { a & b == 0 }
@test(should_panic)
fn exits_three() {
    eprintln("not yet ported: interpreting a perfectly ordinary message")
    std.process.exit(3)
}
@test
fn still_runs() { assert(true) }
"#;
    for flags in [&["--error-format=short"][..], &["--error-format=json", "--release", "--contracts=none"]] {
        let native = run("exit3", PROGRAM, flags, false);
        assert_eq!(native.status.code(), Some(1), "{native:?}");
        assert_eq!(String::from_utf8_lossy(&native.stderr).matches("W0201").count(), 1);
        let stdout = String::from_utf8_lossy(&native.stdout);
        assert!(stdout.contains("exit status: 3") && stdout.contains("test still_runs ... ok"), "{stdout}");
        let guest = run("exit3", PROGRAM, flags, true);
        assert_eq!(guest.status.code(), native.status.code());
        assert_eq!(guest.stdout, native.stdout);
        assert_eq!(guest.stderr, native.stderr);
    }
}

#[test]
fn an_interpreted_test_cannot_grant_itself_a_host_binding() {
    let text = r#"extern "C" {
    fn and_rt_stream_flush(fd: i32) -> i32
}
@test(should_panic)
fn unmodeled() { const _ = unsafe { and_rt_stream_flush(1) } }
"#;
    let out = run("foreign", text, &["--error-format=short"], true);
    assert!(refused(&out), "{out:?}");
    let err = String::from_utf8(out.stderr).unwrap();
    assert!(
        err.contains("`unmodeled`") && err.contains("`and_rt_stream_flush`, which has no model"),
        "{err}"
    );
}

#[test]
fn listing_failure_preserves_check_diagnostics() {
    let source = "fn broken( {\n";
    let options = ["--error-format=json"];
    let native = run("syntax", source, &options, false);
    let guest = run("syntax", source, &options, true);
    assert_eq!(native.status.code(), Some(1));
    assert!(!native.stderr.is_empty());
    assert_eq!(guest.status.code(), native.status.code());
    assert_eq!(guest.stderr, native.stderr);
    assert!(guest.stdout.is_empty());
}

#[test]
fn a_model_is_opt_in_and_reaches_test_workers() {
    let text = r#"extern "C" { fn abs(x: i32) -> i32 }
@test
fn modeled() { assert(unsafe { abs(-2) } == 2) }
"#;
    let default = run("abs", text, &[], true);
    assert!(refused(&default), "{default:?}");
    assert!(String::from_utf8_lossy(&default.stderr).contains("`abs`, which has no model"));
    let selected = run("abs", text, &["--model=libc.abs.i32"], true);
    assert!(selected.status.success(), "{selected:?}");
    assert!(String::from_utf8_lossy(&selected.stdout).contains("test modeled ... ok"));
}
