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

/// The compiler under test, which runs the compiled programs.
fn chosen() -> PathBuf {
    fixtures::compiler::selected().exe
}

/// The self-hosted compiler, which has the interpreter.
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

/// Stage0 is only the bootstrap path. The runner names the illegal programs
/// it may still accept and reports each as pending. Rejecting one correctly
/// passes, so their number is not asserted (#247).
#[test]
fn ownership_stage0_baseline() {
    let (code, text) = runner("ownership/check.py", stage0(), &["--positive", "run", "--baseline"]);
    let summary = text.lines().last().unwrap_or_default();
    assert_eq!(code, Some(0), "{text}");
    assert!(summary.starts_with("22 pairs, ") && summary.ends_with(" pending, 0 failures"), "{text}");
    for line in text.lines().filter(|line| line.contains(" PENDING ")) {
        eprintln!("stage0 {line}");
    }
}

/// Check the marked rejection and the legal neighbour's exact output.
/// Never pass --baseline here, even for the historical stage0 gaps.
#[test]
fn ownership_pairs_self_hosted() {
    for engine in ["run", "interp"] {
        let (code, text) = runner("ownership/check.py", self_hosted(), &["--positive", engine]);
        assert_eq!(
            (code, text.lines().last()),
            (Some(0), Some("22 pairs, 0 pending, 0 failures")),
            "self-hosted with {engine}:\n{text}"
        );
    }
}

/// One weak clause admits both 68 and 70 on the same call, and the exact
/// clause fails the body that omits the fee: interpreted and compiled.
#[test]
fn the_adequacy_witness_replays() {
    for (compiler, engine) in [(self_hosted(), "interp"), (chosen().as_path(), "run")] {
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
/// Exercise the finite oracle interpreted and compiled.
#[test]
fn refinement_transfers_agree() {
    for (compiler, engine) in [(chosen().as_path(), "run"), (self_hosted(), "interp")] {
        let out = Command::new(compiler)
            .args([engine, "--error-format=short", "formal/cases/refinement"])
            .current_dir(fixtures::root())
            .output()
            .unwrap();
        assert!(out.status.success(), "{engine}: {}", String::from_utf8_lossy(&out.stderr));
        assert_eq!(String::from_utf8_lossy(&out.stdout).replace("\r\n", "\n"), "refinements ok\n");
    }
}

mod services {
    use super::{chosen, fixtures, self_hosted};
    use std::path::Path;
    use std::process::Command;

    const PROVIDERS: &str = include_str!("../../formal/cases/services/providers.and");
    const WINDOW: &str = include_str!("../../formal/cases/services/window.and");
    const BASE: &str = "fee 3\nbefore 100\nat 97\nafter 97\nmissing true\nskipped 100\nindependent 101\n";

    // Reuse the path and executable cache across edits. Never edit the checkout.
    fn evaluate(compiler: &Path, engine: &str, case: &str, src: &str, failure: Option<&str>) -> String {
        let dir = Path::new(env!("CARGO_TARGET_TMPDIR")).join("service-cases").join(case);
        std::fs::create_dir_all(&dir).unwrap();
        let file = dir.join("sample.and");
        std::fs::write(&file, src).unwrap();
        let out = Command::new(compiler)
            .args([engine, "--error-format=short", "--contracts=none"])
            .arg(&file)
            .env("ANDLANG_CACHE_DIR", dir.join("cache"))
            .current_dir(fixtures::root())
            .output()
            .unwrap();
        let err = String::from_utf8_lossy(&out.stderr);
        let expected = if failure.is_some() { 101 } else { 0 };
        assert_eq!(out.status.code(), Some(expected), "{case} {engine}: {err}");
        if let Some(reason) = failure {
            assert!(err.contains(reason), "{case} {engine}: {err}");
        }
        String::from_utf8(out.stdout).unwrap().replace("\r\n", "\n")
    }

    #[test]
    fn provider_edits_reach_only_the_expected_answers() {
        let body = PROVIDERS.replace("Some(amount + 1)", "Some(amount + 2)");
        let fixture = PROVIDERS.replace("Memory { fee: 2 }", "Memory { fee: 5 }");
        let changed = "fee 4\nbefore 100\nat 96\nafter 96\nmissing true\nskipped 100\nindependent 101\n";
        let shifted = "fee 6\nbefore 100\nat 94\nafter 94\nmissing true\nskipped 100\nindependent 101\n";
        for (compiler, engine) in [(chosen().as_path(), "run"), (self_hosted(), "interp")] {
            for (src, expected) in
                [(PROVIDERS, BASE), (&body, changed), (&fixture, shifted), (PROVIDERS, BASE)]
            {
                assert_eq!(evaluate(compiler, engine, "edits", src, None), expected, "{engine}");
            }
        }
    }

    #[test]
    fn disabling_contracts_preserves_window_checks() {
        let overflow = WINDOW.replace("usize.MAX - 1", "usize.MAX");
        let endpoint = WINDOW.replace("element(data[..], 1)", "element(data[..], 2)");
        for (compiler, engine) in [(chosen().as_path(), "run"), (self_hosted(), "interp")] {
            let run = |src: &str, reason| evaluate(compiler, engine, "window", src, reason);
            assert_eq!(run(WINDOW, None), "window ok\n");
            assert_eq!(run(&overflow, Some("attempt to add with overflow")), "");
            assert_eq!(run(&endpoint, Some("index out of bounds")), "");
        }
    }

    #[test]
    fn measure_provider_specialization() {
        // Exercise one, two and four concrete pairs while keeping all call sites.
        let two = PROVIDERS.replace("Offset { tick: 9 }", "Fixed { tick: 10 }");
        let one = two.replace("Empty { fee: 2 }", "Memory { fee: 2 }");
        for (pairs, src) in [(1, one.as_str()), (2, two.as_str()), (4, PROVIDERS)] {
            let code = evaluate(self_hosted(), "emit-c", "sizes", src, None);
            let count = |name: &str| code.lines().filter(|s| s.contains(name) && s.ends_with(" {")).count();
            let fees = count("fee_for_g");
            let debits = count("debit_g");
            eprintln!("{pairs} pairs, {fees} fee_for bodies, {debits} debit bodies, {} C bytes", code.len());
            assert!((1..=pairs.min(2)).contains(&fees));
            assert!((1..=pairs).contains(&debits));
        }
    }
}
