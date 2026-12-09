//! The two corpora under `formal/cases`, run by their own runners, so that
//! a compiler change which breaks one of them is seen here.
//!
//! `ownership` is the acceptance list of the v0.2 checker
//! (`docs/roadmap/v0.2-plan.md`, (a)7): pairs of an illegal program and
//! its nearest legal neighbour. Its runner's baseline mode tolerates the
//! named illegal programs the compilers still accept; this test pins that
//! baseline exactly, for both compilers. The checker goes into the
//! self-hosted compiler only, so when it closes a gap the two stop
//! agreeing and the expectations here change with it. `adequacy` replays
//! an observed weak contract (`docs/design/contract-pilot.md`, decision
//! 5).
//!
//! The runners are Python, as the tools of CONTRIBUTING are: they are the
//! one definition of what passing means, and are not repeated in Rust.

mod fixtures;

use std::path::{Path, PathBuf};
use std::process::Command;
use std::sync::OnceLock;

/// The self-hosted compiler, built once by stage0 with `--release`.
fn self_hosted() -> &'static Path {
    static EXE: OnceLock<PathBuf> = OnceLock::new();
    EXE.get_or_init(|| fixtures::build_stage1("andlang-formal-cases-stage1"))
}

fn stage0() -> &'static Path {
    Path::new(env!("CARGO_BIN_EXE_andlang"))
}

/// Runs `formal/cases/{script}` on `compiler` from the repository root;
/// its status and output.
fn runner(script: &str, compiler: &Path, args: &[&str]) -> (Option<i32>, String) {
    let root = fixtures::root();
    let cache = Path::new(env!("CARGO_TARGET_TMPDIR")).join("andlang-formal-cases-cache");
    let out = Command::new("python3")
        .current_dir(&root)
        .env("ANDLANG_CACHE_DIR", &cache)
        .arg(root.join("formal").join("cases").join(script))
        .arg(compiler)
        .args(args)
        .output()
        .unwrap_or_else(|e| panic!("python3 is needed to run formal/cases/{script}: {e}"));
    let text = format!("{}{}", String::from_utf8_lossy(&out.stdout), String::from_utf8_lossy(&out.stderr));
    (out.status.code(), text)
}

/// Each legal program is accepted and gives its output, compiled by both
/// compilers and interpreted. Of the 19 illegal ones, 7 are rejected at
/// the marked line and 12 are the named gaps: the same ones for stage0
/// and the self-hosted compiler.
#[test]
fn ownership_pairs_hold_at_the_baseline() {
    let pairs = |compiler: &Path, engine: &str| {
        let (code, text) = runner("ownership/check.py", compiler, &["--positive", engine, "--baseline"]);
        assert_eq!(
            (code, text.lines().last()),
            (Some(0), Some("19 pairs, 12 known gaps, 0 failures")),
            "{} with {engine}:\n{text}",
            compiler.display()
        );
        text
    };
    let by_stage0 = pairs(stage0(), "run");
    assert_eq!(pairs(self_hosted(), "run"), by_stage0, "self-hosted, compiled");
    assert_eq!(pairs(self_hosted(), "interp"), by_stage0, "self-hosted, interpreted");
}

/// One weak clause admits both 68 and 70 on the same call, and the exact
/// clause fails the body that omits the fee: interpreted, and compiled by
/// both compilers.
#[test]
fn the_adequacy_witness_replays() {
    for (compiler, engine) in [(self_hosted(), "interp"), (self_hosted(), "run"), (stage0(), "run")] {
        let (code, text) = runner("adequacy/replay.py", compiler, &["--engine", engine]);
        assert_eq!(code, Some(0), "{} with {engine}:\n{text}", compiler.display());
        assert!(
            text.contains("\"weak_clause_accepted\": [68, 70]"),
            "{} with {engine}:\n{text}",
            compiler.display()
        );
    }
}
