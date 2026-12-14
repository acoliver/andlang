//! The gate 3 ownership graph (`andlang og`, docs/design/ownership-migration.md):
//! the graph checked in for Rocq is the one the compiler lowers today, and a
//! form the lowering does not handle is refused rather than approximated.

mod fixtures;

use std::path::{Path, PathBuf};
use std::process::{Command, Output};
use std::sync::OnceLock;

/// The self-hosted compiler, built once for this test binary.
fn compiler() -> &'static Path {
    static EXE: OnceLock<PathBuf> = OnceLock::new();
    EXE.get_or_init(|| fixtures::build_stage1("andlang-og-stage1"))
}

fn og(file: &Path) -> Output {
    Command::new(compiler())
        .args(["og", "--error-format=short"])
        .arg(file)
        .current_dir(fixtures::root())
        .output()
        .unwrap()
}

/// Each generated Rocq file is exactly what `andlang og` prints for its
/// source today, and states the verdict expected of it; formal.yml checks
/// in Rocq that `validate10` gives that verdict on the printed evidence.
#[test]
fn checked_in_oracles_are_fresh() {
    let root = fixtures::root();
    let oracles = [
        ("oracle/og_sample1", "OgSample1", "true"),
        ("oracle/og_moved", "OgMoved", "false"),
        ("oracle/og_flow", "OgFlow", "true"),
        ("oracle/og_branch_moved", "OgBranchMoved", "false"),
        ("oracle/og_loop_moved", "OgLoopMoved", "false"),
        ("cases/ownership/reassign.good", "OgPairReassign", "true"),
        ("cases/ownership/reassign.bad", "OgPairReassignBad", "false"),
        ("cases/ownership/alias.good", "OgPairAlias", "true"),
        ("cases/ownership/alias.bad", "OgPairAliasBad", "false"),
        ("cases/ownership/fields.good", "OgPairFields", "true"),
        ("cases/ownership/fields.bad", "OgPairFieldsBad", "false"),
        ("cases/ownership/branch_gap.good", "OgPairBranchGap", "true"),
        ("cases/ownership/branch_gap.bad", "OgPairBranchGapBad", "false"),
    ];
    for (source, theory, verdict) in oracles {
        let out = og(&root.join(format!("formal/{source}.and")));
        assert!(out.status.success(), "{source}: {}", String::from_utf8_lossy(&out.stderr));
        let printed = String::from_utf8_lossy(&out.stdout);
        let file = std::fs::read_to_string(root.join(format!("formal/theories/{theory}.v"))).unwrap();
        assert_eq!(
            printed, file,
            "regenerate formal/theories/{theory}.v from `andlang og formal/{source}.and`"
        );
        assert!(printed.contains(&format!("main_rows result after = {verdict}.")), "{source}: verdict");
    }
}

/// Each program is refused with status 3 and the reason named, never lowered.
#[test]
fn unported_forms_are_refused() {
    let cases = [
        (
            "match",
            "fn main() {\n    var x = 1\n    match x {\n        1 => {\n            x = 2\n        },\n        _ => {},\n    }\n}\n",
            "this kind of expression",
        ),
        // The graph runs no destructors.
        (
            "drop",
            "struct D { n: i64 }\n\nimpl Drop for D {\n    fn drop(mut self) {}\n}\n\nfn main() {\n    const d = D { n: 1 }\n}\n",
            "which has a destructor",
        ),
        // A lend after a nested call would be reserved before the call runs.
        (
            "order",
            "fn change(mut x: i64) -> i64 {\n    x = 2\n    1\n}\n\nfn consume(take n: i64, x: i64) {}\n\nfn main() {\n    var x: i64 = 0\n    consume(change(mut x), x)\n}\n",
            "a lent argument after a nested call",
        ),
        // A scoped struct is a borrow; the graph would let it escape as owned.
        (
            "scoped",
            "scoped struct Token { n: i64 }\n\nfn token(s: String) -> Token {\n    Token { n: 0 }\n}\n\nfn main() {}\n",
            "which is scoped",
        ),
        // The graph moves either way; the source requires the marker (E0507).
        (
            "unmarked",
            "struct Pair { a: i64, b: i64 }\n\nfn eat(take q: Pair) -> i64 { q.b }\n\nfn main() {\n    var p = Pair { a: 1, b: 2 }\n    const n = eat(p)\n}\n",
            "without `take`",
        ),
        // The graph's integers are mathematical; a u64 above i64 is not reinterpreted.
        ("wide", "fn big() -> u64 { 18446744073709551615u64 }\n\nfn main() {}\n", "above the largest `i64`"),
    ];
    for (name, text, reason) in cases {
        let file = Path::new(env!("CARGO_TARGET_TMPDIR")).join(format!("og_{name}.and"));
        std::fs::write(&file, text).unwrap();
        let out = og(&file);
        let err = String::from_utf8_lossy(&out.stderr);
        assert_eq!(out.status.code(), Some(3), "{name}: {err}");
        assert!(err.contains("not yet ported: ") && err.contains(reason), "{name}: {err}");
        assert!(out.stdout.is_empty(), "{name}");
    }
}
