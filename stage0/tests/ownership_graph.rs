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
        ("oracle/og_enum_copy", "OgEnumCopy", "true"),
        ("oracle/og_enum_view", "OgEnumView", "false"),
        ("cases/ownership/reassign.good", "OgPairReassign", "true"),
        ("cases/ownership/reassign.bad", "OgPairReassignBad", "false"),
        ("cases/ownership/alias.good", "OgPairAlias", "true"),
        ("cases/ownership/alias.bad", "OgPairAliasBad", "false"),
        ("cases/ownership/fields.good", "OgPairFields", "true"),
        ("cases/ownership/fields.bad", "OgPairFieldsBad", "false"),
        ("cases/ownership/branch_gap.good", "OgPairBranchGap", "true"),
        ("cases/ownership/branch_gap.bad", "OgPairBranchGapBad", "false"),
        ("cases/ownership/join.good", "OgPairJoin", "true"),
        ("cases/ownership/join.bad", "OgPairJoinBad", "false"),
        ("cases/ownership/back_edge.good", "OgPairBackEdge", "true"),
        ("cases/ownership/back_edge.bad", "OgPairBackEdgeBad", "false"),
        ("cases/ownership/argument.good", "OgPairArgument", "true"),
        ("cases/ownership/argument.bad", "OgPairArgumentBad", "false"),
        ("cases/ownership/argument_take.good", "OgPairArgumentTake", "true"),
        ("cases/ownership/argument_take.bad", "OgPairArgumentTakeBad", "false"),
        // receiver.bad is refused by elaboration (E0601) before the graph.
        ("cases/ownership/receiver.good", "OgPairReceiver", "true"),
        ("cases/ownership/copy_payload.good", "OgPairCopyPayload", "true"),
        ("cases/ownership/copy_payload.bad", "OgPairCopyPayloadBad", "false"),
        ("cases/ownership/match_arm.good", "OgPairMatchArm", "true"),
        ("cases/ownership/match_arm.bad", "OgPairMatchArmBad", "false"),
        ("cases/ownership/pattern.good", "OgPairPattern", "true"),
        ("cases/ownership/pattern.bad", "OgPairPatternBad", "false"),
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
            // A child loan would shift `Via 1`, so `rename(mut a)` would
            // reach `other`: refused where parameters are borrowed.
            "held_via",
            "struct Named { name: String, id: i64 }\nfn name_len(x: Named, n: usize) -> usize { x.name.len() + n }\nfn rename(mut a: Named) -> usize {\n    a.name = \"longer\".to_string()\n    1\n}\nfn probe(mut other: Named, mut a: Named) {\n    println(\"{name_len(a, rename(mut a))}\")\n}\nfn main() {\n    var other = Named { name: \"other\".to_string(), id: 1 }\n    var a = Named { name: \"abc\".to_string(), id: 2 }\n    probe(mut other, mut a)\n}\n",
            "in a function with borrowed parameters",
        ),
        (
            // println reads `s` after every part is evaluated.
            "print_text",
            "fn replace_text(mut s: String) -> i64 {\n    s = \"replacement\".to_string()\n    1\n}\nfn main() {\n    var s = \"abc\".to_string()\n    println(\"{s} {replace_text(mut s)}\")\n}\n",
            "computed after a `String` place",
        ),
        (
            "view_argument",
            "fn size(x: (u32, String)) -> u32 { x.0 }\nfn main() {\n    const out: (u32, String)? = Some((5, \"abc\".to_string()))\n    if out is Some(x) {\n        println(\"{size(x)}\")\n    }\n}\n",
            "a pattern binding that borrows",
        ),
        (
            "pattern_temporary",
            "fn make() -> i64? { Some(1) }\nfn main() {\n    if make() is Some(v) {\n        println(\"{v}\")\n    }\n}\n",
            "a pattern on a temporary",
        ),
        (
            "defer",
            "fn main() {\n    var x = 1\n    defer {\n        x = 2\n    }\n}\n",
            "this kind of statement",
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

#[test]
fn census_continues_after_a_refusal_without_admitting_the_program() {
    let file = Path::new(env!("CARGO_TARGET_TMPDIR")).join("og_census.and");
    // Both calls need the same prelude stand-in, even across a failed probe.
    let source = concat!(
        "fn before(x: i64) -> i64 { x.clone() }\n",
        "fn wide() -> u64 { 18446744073709551615u64 }\n",
        "fn after(x: i64) -> i64 { x.clone() }\n",
        "fn main() {}\n",
    );
    std::fs::write(&file, source).unwrap();
    let out = Command::new(compiler())
        .args(["og-census", "--error-format=short"])
        .arg(&file)
        .current_dir(fixtures::root())
        .output()
        .unwrap();
    assert!(out.status.success(), "{}", String::from_utf8_lossy(&out.stderr));
    let report = String::from_utf8(out.stdout).unwrap();
    assert!(report.contains("\tbefore\tlowered\n"));
    assert!(report.contains("\twide\tblocked: "));
    assert!(report.contains("\tafter\tlowered\n"));
    assert!(report.contains("count\t3\tuser\tgraph\tlowered\n"));
    let bodies = report.lines().filter(|s| s.starts_with("body\t")).count();
    assert!(report.ends_with(&format!("total\t{bodies}\n")));
    assert_eq!(og(&file).status.code(), Some(3));
}

#[test]
fn census_probes_instances_numbered_by_the_graph() {
    let file = Path::new(env!("CARGO_TARGET_TMPDIR")).join("og_census_generic.and");
    let source = "fn id[T](take x: T) -> T { x }\nfn main() { const n = id(42) }\n";
    std::fs::write(&file, source).unwrap();
    let out = Command::new(compiler())
        .args(["og-census", "--error-format=short"])
        .arg(&file)
        .current_dir(fixtures::root())
        .output()
        .unwrap();
    assert!(out.status.success(), "{}", String::from_utf8_lossy(&out.stderr));
    let report = String::from_utf8(out.stdout).unwrap();
    assert!(report.contains("count\t1\tuser\toutside\ttemplate\n"));
    assert!(!report.contains("\tuser\tgraph\tinstance\n"));
    // Follow production numbering, including on compilers predating instance lowering.
    let graph = og(&file);
    if graph.status.success() {
        assert!(report.contains("count\t2\tuser\tgraph\tlowered\n"));
    } else {
        assert_eq!(graph.status.code(), Some(3));
        assert!(report.contains("count\t1\tuser\toutside\tinstance\n"));
        assert!(report.contains("\tmain\tblocked: a call of a function outside the graph"));
    }
}
