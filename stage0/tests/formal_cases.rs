//! The two corpora under `formal/cases`, run by their own runners, so that
//! a compiler change which breaks one of them is seen here.
//!
//! `ownership` is the acceptance list of the v0.2 checker
//! (`docs/roadmap/v0.2-plan.md`, (a)7): pairs of an illegal program and
//! its nearest legal neighbour. Only stage0 may use the historical
//! baseline. The self-hosted compiler must reject every negative at its
//! marked conflict. `adequacy` replays an observed weak contract
//! (`docs/design/contract-pilot.md`, decision 5).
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

/// Stage0 is only the bootstrap path. Keep its baseline explicit.
#[test]
fn ownership_stage0_baseline() {
    let (code, text) = runner("ownership/check.py", stage0(), &["--positive", "run", "--baseline"]);
    let baseline = "22 pairs, 15 known gaps, 0 failures";
    assert_eq!((code, text.lines().last()), (Some(0), Some(baseline)), "{text}");
}

/// Check the marked rejection and the legal neighbour's exact output.
/// Never pass --baseline here, even for the historical stage0 gaps.
#[test]
fn ownership_pairs_self_hosted() {
    for engine in ["run", "interp"] {
        let (code, text) = runner("ownership/check.py", self_hosted(), &["--positive", engine]);
        assert_eq!(
            (code, text.lines().last()),
            (Some(0), Some("22 pairs, 0 known gaps, 0 failures")),
            "self-hosted with {engine}:\n{text}"
        );
    }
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

/// The reference transfer rules are outside normal program acceptance.
/// Exercise the finite oracle through all three existing execution paths.
#[test]
fn refinement_transfers_agree() {
    for (compiler, engine) in [(stage0(), "run"), (self_hosted(), "run"), (self_hosted(), "interp")] {
        let out = Command::new(compiler)
            .args([engine, "--error-format=short", "formal/cases/refinement"])
            .current_dir(fixtures::root())
            .output()
            .unwrap();
        assert!(out.status.success(), "{engine}: {}", String::from_utf8_lossy(&out.stderr));
        assert_eq!(String::from_utf8_lossy(&out.stdout).replace("\r\n", "\n"), "refinements ok\n");
    }
}
