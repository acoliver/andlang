//! The Gate 3 candidate's decision on whole programs (`andlang oc-check`,
//! compiler/src/oc_check.and) against `check`, through the paired runner
//! tools/ownership_diff.and. Production admission is unchanged. Programs
//! are only checked: no case here is linked or run.
mod fixtures;

use std::path::{Path, PathBuf};
use std::process::{Command, Output};
use std::sync::OnceLock;

fn compiler() -> &'static Path {
    static EXE: OnceLock<PathBuf> = OnceLock::new();
    EXE.get_or_init(|| fixtures::build_stage1("andlang-occ-stage1"))
}

fn run(exe: &Path, args: &[&str]) -> Output {
    Command::new(exe).args(args).current_dir(fixtures::root()).output().unwrap()
}

fn runner() -> &'static Path {
    static EXE: OnceLock<PathBuf> = OnceLock::new();
    EXE.get_or_init(|| {
        let exe = Path::new(env!("CARGO_TARGET_TMPDIR")).join("ownership_diff");
        let out = run(compiler(), &["build", "tools/ownership_diff.and", "-o", exe.to_str().unwrap()]);
        assert!(out.status.success(), "{}", String::from_utf8_lossy(&out.stderr));
        exe
    })
}

/// The inputs whose comparison is not the expected one, with the reason.
/// `incomplete` admits nothing: the candidate refused, or the type checker
/// rejected the program before there was a graph (`receiver.bad`). The two
/// `new-graph-rejection`s are illegal programs `check` accepts.
const REVIEW: [(&str, &str); 12] = [
    ("break_value.bad", "incomplete"),
    ("break_value.good", "incomplete"),
    ("challenges/assigned_field.bad", "incomplete"),
    ("challenges/assigned_field.good", "incomplete"),
    ("challenges/assigned_projection.bad", "incomplete"),
    ("challenges/assigned_projection.good", "incomplete"),
    ("challenges/assigned_sibling.bad", "incomplete"),
    ("challenges/assigned_sibling.good", "incomplete"),
    ("challenges/implicit_trailing_take.bad", "new-graph-rejection"),
    ("challenges/ref_trailing_take.bad", "new-graph-rejection"),
    ("join.good", "legal-rejected"),
    ("receiver.bad", "incomplete"),
];

fn compared(mode: &str) -> Vec<(String, String)> {
    let exe = compiler().to_str().unwrap();
    let out = run(runner(), &[exe, exe, mode]);
    let text = String::from_utf8_lossy(&out.stdout).into_owned();
    assert_eq!(out.status.code(), Some(1), "{text}{}", String::from_utf8_lossy(&out.stderr));
    let mut rows: Vec<_> = text
        .lines()
        .filter_map(|l| l.strip_prefix("formal/cases/ownership/"))
        .filter_map(|l| l.split_once(".and\t"))
        .map(|(name, rest)| (name.to_string(), rest.split('\t').next().unwrap().to_string()))
        .collect();
    rows.sort();
    rows
}

#[test]
fn the_candidate_decides_the_ownership_pairs() {
    let rows = compared("oc-check");
    assert_eq!(rows.len(), 58);
    let review: Vec<_> = rows
        .iter()
        .filter(|(name, delta)| delta != if name.ends_with(".good") { "legal" } else { "graph-only" })
        .map(|(name, delta)| (name.as_str(), delta.as_str()))
        .collect();
    assert_eq!(review, REVIEW);
}

#[test]
fn the_paired_runner_reads_the_compilers_output() {
    let out = run(compiler(), &["test", "--error-format=short", "tools/ownership_diff.and"]);
    assert!(out.status.success(), "{}", String::from_utf8_lossy(&out.stdout));
    let rows = compared("og");
    let decided = rows.iter().filter(|(_, d)| d == "legal" || d == "graph-only").count();
    assert!(decided > 0, "no `og` verdict was read: {rows:?}");
}

/// A graph rejection names the source of the node it rejects: in every
/// illegal case, the line its `// conflict` comment is on.
#[test]
fn a_rejection_is_reported_at_the_conflict() {
    let mut tried = 0;
    for (name, delta) in compared("oc-check") {
        if delta != "graph-only" && delta != "new-graph-rejection" {
            continue;
        }
        let file = format!("formal/cases/ownership/{name}.and");
        let source = std::fs::read_to_string(fixtures::root().join(&file)).unwrap();
        let line = 1 + source.lines().position(|l| l.contains("// conflict")).unwrap();
        let out = run(compiler(), &["oc-check", &file]);
        let text = String::from_utf8_lossy(&out.stdout);
        let site = text.trim_end().rsplit('\t').next().unwrap();
        assert!(site.starts_with(&format!("{file}:{line}:")), "{name}, line {line}: {text}");
        tried += 1;
    }
    assert_eq!(tried, 24);
}

/// Every single-row change, a table missing or added, callback evidence, a
/// missing report and every budget too small, on each accepted legal case.
#[test]
fn damaged_evidence_and_small_budgets_are_blocked() {
    let mut tried = 0;
    for (name, delta) in compared("oc-check") {
        if delta != "legal" {
            continue;
        }
        let out = run(compiler(), &["oc-controls", &format!("formal/cases/ownership/{name}.and")]);
        let text = String::from_utf8_lossy(&out.stdout);
        assert_eq!(out.status.code(), Some(0), "{name}: {text}");
        let controls: Vec<_> = text.lines().filter(|l| l.starts_with("CONTROL\t")).collect();
        assert_eq!(controls.len(), 9, "{name}: {text}");
        assert!(controls.iter().all(|l| !l.contains("\t0 of ")), "{name}: {text}");
        tried += 1;
    }
    assert_eq!(tried, 24);
}

fn check(name: &str, source: &str) -> (Option<i32>, String) {
    decide("oc-check", name, source)
}

fn decide(command: &str, name: &str, source: &str) -> (Option<i32>, String) {
    let file = Path::new(env!("CARGO_TARGET_TMPDIR")).join(format!("occ_{name}.and"));
    std::fs::write(&file, source).unwrap();
    let out = run(compiler(), &[command, file.to_str().unwrap()]);
    (out.status.code(), String::from_utf8_lossy(&out.stdout).into_owned())
}

/// An acceptance names what it rests on; an ownership error, a refusal and
/// a type error are not acceptances.
#[test]
fn the_status_and_the_verdict_line_agree() {
    let foreign = "extern \"C\" { @safe fn c_now() -> i64 }\nfn main() { println(\"{c_now()}\") }\n";
    let (code, text) = check("foreign", foreign);
    assert_eq!(code, Some(0), "{text}");
    let want =
        "PREMISE\tforeign\tc_now\nPREMISE\tstand-ins\t1\nGATE3\taccept\t1 functions and the call of main\n";
    assert_eq!(text, want);

    let moved = "fn eat(take s: String) {}\nfn main() {\n    const s = \"a\".to_string()\n    eat(take s)\n    eat(take s)\n}\n";
    let (code, text) = check("moved", moved);
    assert_eq!(code, Some(1), "{text}");
    assert!(text.starts_with("GATE3\treject\tPC "), "{text}");

    assert_eq!(check("untyped", "fn main() { const x: i64 = \"a\" }\n"), (Some(1), String::new()));
}

/// Moves of a field on one path, of two fields, of a returned parameter,
/// of a variable assigned again, and of a matched value and its payload.
const MOVES: &str = r#"struct Pair { a: String, b: String }
fn eat(take s: String) -> usize { s.len() }
fn part(c: bool) -> usize {
    const p = Pair { a: "x".to_string(), b: "y".to_string() }
    if c {
        return eat(take p.a)
    }
    p.b.len()
}
fn both() -> usize {
    const p = Pair { a: "x".to_string(), b: "y".to_string() }
    eat(take p.a) + eat(take p.b)
}
fn hand(take s: String) -> String { s }
fn again() -> usize {
    var s = "a".to_string()
    const n = eat(take s)
    s = "b".to_string()
    n + eat(take s)
}
fn opened(take o: String?) -> usize {
    match take o {
        Some(s) => eat(take s),
        None => 0,
    }
}
fn main() {
    const h = hand("h".to_string())
    const o = opened(Some("o".to_string()))
    println("{part(true)} {both()} {h} {again()} {o}")
}
"#;

/// The accepted graph moves what move checking marks for the backends, and
/// a move missing from either side would show.
#[test]
fn the_graph_moves_what_move_checking_marks() {
    let (code, text) = decide("oc-moves", "moves", MOVES);
    assert_eq!(code, Some(0), "{text}");
    let want = "CONTROL\tmove removed\t16 of 16 noticed\nMOVES\t8 same\t0 flow-only\t0 graph-only\n";
    assert_eq!(text, want);
}
