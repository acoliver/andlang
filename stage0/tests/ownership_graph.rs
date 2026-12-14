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

/// formal/theories/OgSample1.v holds the lowered graph of its sample between
/// the definition of `g` and the closing period; formal.yml runs it.
#[test]
fn checked_in_graph_is_fresh() {
    let root = fixtures::root();
    let out = og(&root.join("formal/oracle/og_sample1.and"));
    assert!(out.status.success(), "og failed: {}", String::from_utf8_lossy(&out.stderr));
    let theory = std::fs::read_to_string(root.join("formal/theories/OgSample1.v")).unwrap();
    let start = "Definition g : CallGraph.program :=\n";
    let body = &theory[theory.find(start).expect("no definition of g") + start.len()..];
    let body = &body[..body.find("\n.\n").expect("no end of g") + 1];
    assert_eq!(
        String::from_utf8_lossy(&out.stdout),
        body,
        "regenerate formal/theories/OgSample1.v from `andlang og formal/oracle/og_sample1.and`"
    );
}

/// Each program is refused with status 3 and the reason named, never lowered.
#[test]
fn unported_forms_are_refused() {
    let cases = [
        ("branch", "fn main() {\n    var x = 1\n    if x == 1 {\n        x = 2\n    }\n}\n", "this kind of expression"),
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
