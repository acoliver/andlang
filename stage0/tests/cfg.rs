//! `@cfg` depends on the build profile: `debug_assertions` holds in debug
//! builds and not with `--release` ([ct.cfg]).

use std::path::PathBuf;
use std::process::Command;

fn fixture() -> PathBuf {
    PathBuf::from(env!("CARGO_MANIFEST_DIR")).join("../tests/run/cfg/cfg_items.and")
}

fn run(args: &[&str]) -> String {
    let out = Command::new(env!("CARGO_BIN_EXE_andlang"))
        .arg("run")
        .args(args)
        .arg(fixture())
        .env("ANDLANG_CACHE_DIR", std::env::temp_dir().join("andlang-cfg-test-cache"))
        .output()
        .expect("runs andlang");
    assert!(out.status.success(), "{}", String::from_utf8_lossy(&out.stderr));
    String::from_utf8(out.stdout).expect("UTF-8 output")
}

#[test]
fn debug_assertions_follow_the_profile() {
    assert!(run(&[]).starts_with("true unix debug\n"));
    assert!(run(&["--release"]).starts_with("true unix release\n"));
}
