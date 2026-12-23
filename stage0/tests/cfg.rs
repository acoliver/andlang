//! Checks that depend on the build profile: `@cfg(debug_assertions)` holds
//! in debug builds and not with `--release` ([ct.cfg]), and `debug_assert`
//! is checked only in debug builds ([contract.loop]).

mod fixtures;

use fixtures::compiler::{command_for, selected};
use std::path::PathBuf;

fn fixture(name: &str) -> PathBuf {
    PathBuf::from(env!("CARGO_MANIFEST_DIR")).join("../tests/run").join(name)
}

fn run(name: &str, args: &[&str]) -> String {
    let sel = selected();
    let out = command_for(&sel).arg("run").args(args).arg(fixture(name)).output().expect("runs andlang");
    assert!(out.status.success(), "{}", String::from_utf8_lossy(&out.stderr));
    String::from_utf8(out.stdout).expect("UTF-8 output")
}

#[test]
fn debug_assertions_follow_the_profile() {
    assert!(run("cfg/cfg_items.and", &[]).starts_with("true unix debug\n"));
    assert!(run("cfg/cfg_items.and", &["--release"]).starts_with("true unix release\n"));
}

#[test]
fn debug_assert_is_not_checked_in_release() {
    assert_eq!(run("contract/debug_assert.and", &["--release"]), "checked\nrelease only\n");
}
