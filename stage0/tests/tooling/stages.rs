//! `--timings` and `--syntax-only` on packages, and where they are refused.

use super::fixtures::compiler::self_hosted_command;
use super::{cli, stages, HELLO};
use std::path::Path;

/// A package's modules load as one stage, and `--syntax-only` reads all
/// of them: a type error in one passes, and a syntax error does not.
#[test]
fn package_stages_and_syntax_only() {
    let dir = Path::new(env!("CARGO_TARGET_TMPDIR")).join("tooling-package");
    std::fs::create_dir_all(dir.join("src")).unwrap();
    let manifest = "[package]\nname = \"app\"\nversion = \"0.1.0\"\nedition = \"2027\"\n";
    std::fs::write(dir.join("andlang.toml"), manifest).unwrap();
    let main = "import self.util\n\nfn main() {\n    println(\"{util.one()}\")\n}\n";
    std::fs::write(dir.join("src/main.and"), main).unwrap();
    let util = |text: &str| std::fs::write(dir.join("src/util.and"), text).unwrap();
    let app = dir.to_str().unwrap();

    util("pub fn one() -> i32 { 1 }\n");
    let check = cli(&["check", "--timings", app]);
    assert!(check.status.success(), "{check:?}");
    // Only stage0 binds imports in a stage of its own.
    let ran: Vec<_> = stages(&check).into_iter().filter(|s| *s != "resolve").collect();
    assert_eq!(ran, ["load-manifests", "load-package", "expand", "check", "flow", "borrow"]);

    util("pub fn one() -> i32 { \"no\" }\n");
    assert_eq!(cli(&["check", app]).status.code(), Some(1));
    let syntax = cli(&["check", "--syntax-only", "--timings", app]);
    assert!(syntax.status.success(), "{syntax:?}");
    assert_eq!(stages(&syntax), ["load-manifests", "load-package"]);

    util("pub fn one( {\n");
    let broken = cli(&["check", "--syntax-only", "--error-format=short", app]);
    assert_eq!(broken.status.code(), Some(1));
    assert!(String::from_utf8_lossy(&broken.stderr).starts_with("src/util.and:1:"), "{broken:?}");
}

/// The self-hosted compiler refuses a stage option its command would
/// ignore. Stage0 ignores it.
#[test]
fn stage_options_are_refused_where_they_do_nothing() {
    for (args, message) in [
        (["run", "--syntax-only", HELLO], "`--syntax-only` applies to check, not `run`"),
        (["ir", "--timings", HELLO], "`--timings` applies to check, emit-c, build, run and compiled tests"),
    ] {
        let out = self_hosted_command().args(args).output().unwrap();
        assert_eq!(out.status.code(), Some(2), "{args:?}");
        assert!(String::from_utf8_lossy(&out.stderr).contains(message), "{out:?}");
    }
}
