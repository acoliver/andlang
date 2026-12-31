//! The Gate 3 candidate's decision on whole programs (`andlang oc-check`,
//! compiler/src/oc_check.and) against `check`, through the paired runner
//! tools/ownership_diff.and. Production admission is unchanged. Programs
//! are only checked: no case here is linked or run.
mod fixtures;

#[path = "ownership_check/option_query.rs"]
mod option_query;

#[path = "ownership_check/discard.rs"]
mod discard;
#[path = "ownership_check/returned_index.rs"]
mod returned_index;

use std::collections::HashSet;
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
const REVIEW: [(&str, &str); 9] = [
    ("challenges/assigned_field.bad", "incomplete"),
    ("challenges/assigned_field.good", "incomplete"),
    ("challenges/assigned_projection.bad", "incomplete"),
    ("challenges/assigned_projection.good", "incomplete"),
    ("challenges/assigned_sibling.bad", "incomplete"),
    ("challenges/assigned_sibling.good", "incomplete"),
    ("challenges/implicit_trailing_take.bad", "new-graph-rejection"),
    ("challenges/ref_trailing_take.bad", "new-graph-rejection"),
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
        let site = text.trim_end().rsplit('\t').nth(1).unwrap();
        assert!(site.starts_with(&format!("{file}:{line}:")), "{name}, line {line}: {text}");
        tried += 1;
    }
    assert_eq!(tried, 25);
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
    assert_eq!(tried, 26);
}

fn check(name: &str, source: &str) -> (Option<i32>, String) {
    decide("oc-check", name, source)
}

/// Check the retirement evidence before removing it from the historical
/// drop output. Each same retirement has four noticed comparisons.
fn retirement_evidence(text: &str) -> String {
    let mut count = None;
    let mut noticed = None;
    let mut tried = None;
    let mut details = 0;
    let mut held = 0;
    let mut remaining = Vec::new();
    let mut detail_rows = HashSet::new();
    let mut core = 0;
    for line in text.lines() {
        if let Some(rest) = line.strip_prefix("RETIRE\t") {
            let fields: Vec<_> = rest.split('\t').collect();
            assert_eq!(fields.len(), 4, "{line}");
            for field in &fields[..3] {
                assert!(!field.is_empty() && field.bytes().all(|b| b.is_ascii_digit()), "{line}");
            }
            assert!(!fields[3].is_empty() && fields[3].bytes().all(|b| b == b'0' || b == b'1'), "{line}");
            assert!(
                detail_rows.insert((fields[0], fields[1], fields[2], fields[3])),
                "duplicate RETIRE detail: {line}"
            );
            held += usize::from(fields[3].bytes().any(|b| b == b'1'));
            details += 1;
        } else if line.starts_with("COREEDGE\t") {
            assert!(line.ends_with("\t1\t1"), "{text}");
        } else if line.starts_with("COREMOVES\t") {
            core += 1;
            assert!(line.contains("\t0 core-only\t0 graph-only\t"), "{text}");
        } else if let Some(rest) = line.strip_prefix("RETIRED\t") {
            assert!(count.is_none(), "duplicate RETIRED line: {line}");
            let fields: Vec<_> = rest.split_whitespace().collect();
            assert_eq!(fields.len(), 6, "{line}");
            assert_eq!(fields[1], "same", "{line}");
            assert_eq!(fields[3], "of", "{line}");
            assert_eq!(fields[5], "noticed", "{line}");
            count = Some(fields[0].parse::<usize>().unwrap());
            noticed = Some(fields[2].parse::<usize>().unwrap());
            tried = Some(fields[4].parse::<usize>().unwrap());
        } else {
            remaining.push(line);
        }
    }
    assert_eq!(core, 1, "{text}");
    let count = count.expect("missing RETIRED line");
    let noticed = noticed.expect("missing noticed count");
    let tried = tried.expect("missing tried count");
    assert_eq!(details, count, "{text}");
    assert_eq!(noticed, 4 * count, "{text}");
    assert_eq!(tried, noticed, "{text}");
    let drops = remaining.iter().find_map(|line| {
        line.strip_prefix("DROPS\t")
            .and_then(|rest| rest.split_whitespace().next())
            .and_then(|n| n.parse::<usize>().ok())
    });
    assert_eq!(Some(held), drops, "{text}");
    format!("{}\n", remaining.join("\n"))
}

/// `oc-drops` on a program whose locals both sides destroy in one order,
/// without the `LOCALS` line that says so (local_order.rs counts them).
fn drops(name: &str, source: &str) -> (Option<i32>, String) {
    let (code, text) = decide("oc-drops", name, source);
    let text = retirement_evidence(&text);
    let (locals, rest): (Vec<&str>, Vec<&str>) =
        text.split_inclusive('\n').partition(|line| line.starts_with("LOCALS\t"));
    assert_eq!(locals.len(), 1, "{text}");
    assert!(locals[0].ends_with(" same\t0 graph-only\t0 core-only\n"), "{text}");
    (code, rest.concat())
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

const TWICE: &str = "    const s = \"a\".to_string()\n    eat(take s)\n    eat(take s)\n";

/// `--test` decides the `@test` functions, which are not in the program
/// without it.
#[test]
fn a_test_is_decided_only_with_the_option() {
    let good = "tests/run/test/single_test.and";
    let out = run(compiler(), &["oc-check", "--test", good]);
    let text = String::from_utf8_lossy(&out.stdout);
    assert_eq!(out.status.code(), Some(0), "{text}{}", String::from_utf8_lossy(&out.stderr));
    assert!(text.ends_with(" functions and the call of main\n"), "{text}");
    let out = run(compiler(), &["oc-controls", "--test", good]);
    assert_eq!(out.status.code(), Some(0), "{}", String::from_utf8_lossy(&out.stdout));

    let source = format!("fn eat(take s: String) {{}}\nfn main() {{}}\n\n@test\nfn twice() {{\n{TWICE}}}\n");
    let (code, text) = check("test_moved", &source);
    assert_eq!(code, Some(0), "{text}");
    let file = Path::new(env!("CARGO_TARGET_TMPDIR")).join("occ_test_moved.and");
    let out = run(compiler(), &["oc-check", "--test", file.to_str().unwrap()]);
    let text = String::from_utf8_lossy(&out.stdout);
    assert_eq!(out.status.code(), Some(1), "{text}{}", String::from_utf8_lossy(&out.stderr));
    assert!(text.contains("GATE3\treject\tPC ") && text.contains("occ_test_moved.and:8:"), "{text}");
}

/// A library package has no `main`; each of its functions is decided, a
/// private one that nothing calls included.
#[test]
fn a_library_package_is_decided_without_a_main() {
    let dir = Path::new(env!("CARGO_TARGET_TMPDIR")).join("occ_library");
    std::fs::create_dir_all(dir.join("src")).unwrap();
    let manifest = "[package]\nname = \"occ_library\"\nversion = \"0.1.0\"\nedition = \"2027\"\n";
    std::fs::write(dir.join("andlang.toml"), manifest).unwrap();
    let decided = |command: &str, body: &str| {
        let source = format!("pub fn eat(take s: String) {{}}\n\nfn unused() {{\n{body}}}\n");
        std::fs::write(dir.join("src/lib.and"), source).unwrap();
        let out = run(compiler(), &[command, dir.to_str().unwrap()]);
        (out.status.code(), String::from_utf8_lossy(&out.stdout).into_owned())
    };
    let once = "    const s = \"a\".to_string()\n    eat(take s)\n";
    let (code, text) = decided("oc-check", once);
    assert_eq!(code, Some(0), "{text}");
    assert!(text.ends_with("GATE3\taccept\t2 functions\n"), "{text}");
    let (code, text) = decided("oc-controls", once);
    assert_eq!(code, Some(0), "{text}");

    let (code, text) = decided("oc-check", TWICE);
    assert_eq!(code, Some(1), "{text}");
    assert!(text.contains("GATE3\treject\tPC ") && text.contains("src/lib.and:6:"), "{text}");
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
    let want = "CONTROL\tmove removed\t16 of 16 noticed\nEDGES\t0 of 0 noticed\nMOVES\t8 same\t0 flow-only\t0 graph-only\t0 skipped\n";
    assert_eq!(text, want);
}

/// Owned locals left by `return`, `break`, `continue` and the end of their
/// scope: whole, moved on one path only, and with one field moved.
const DROPS: &str = r#"struct Pair { a: String, b: String }
fn eat(take s: String) -> usize { s.len() }
fn part(c: bool) -> usize {
    const p = Pair { a: "x".to_string(), b: "y".to_string() }
    if c {
        return eat(take p.a)
    }
    p.b.len()
}
fn early(c: bool) -> usize {
    const a = "a".to_string()
    const b = "b".to_string()
    if c {
        return eat(take a)
    }
    b.len()
}
fn looped(n: usize) -> usize {
    var total: usize = 0
    for i in 0..n {
        const s = "s".to_string()
        if i == 1 {
            continue
        }
        if i == 3 {
            total += eat(take s)
            break
        }
        total += s.len()
    }
    total
}
fn maybe(c: bool) -> usize {
    const s = "m".to_string()
    if c {
        const _ = eat(take s)
    }
    1
}
fn held(take s: String, c: bool) -> usize {
    if c {
        return 1
    }
    s.len()
}
fn given(take s: String, c: bool) -> usize {
    if c {
        return eat(take s)
    }
    s.len()
}
fn main() {
    const h = held("h".to_string(), true)
    const g = given("g".to_string(), false)
    println("{part(true)} {early(true)} {looped(5)} {maybe(false)} {h} {g}")
}
"#;

/// The accepted graph and the core agree on what is left to destroy at
/// each exit. The states: one each in `eat`, `maybe` and `given`, two each
/// in `part`, `looped` and `held`, three in `early`.
#[test]
fn the_graph_and_the_core_destroy_the_same_values() {
    let (code, text) = drops("drops", DROPS);
    assert_eq!(code, Some(0), "{text}");
    assert_eq!(
        text,
        "TEMPS\t0 same\t0 graph-only\t0 core-only\nDROPS\t12 same\t0 graph-only\t0 core-only\t0 skipped\n"
    );
}

/// A list transferred into an owned record remains held in that record
/// until both locals retire at the same scope-end exit.
#[test]
fn retirement_details_preserve_owned_record_holds() {
    let source = r#"struct Owner { items: List[String] }
fn main() {
    var items = List[String].new()
    items.push("item".to_string())
    const owner = Owner { items: take items }
}
"#;
    let (code, text) = decide("oc-drops", "owned-record-retirement", source);
    assert_eq!(code, Some(0), "{text}");
    let details: Vec<_> = text
        .lines()
        .filter_map(|line| {
            let rest = line.strip_prefix("RETIRE\t")?;
            let fields: Vec<_> = rest.split('\t').collect();
            assert_eq!(fields.len(), 4, "{line}");
            Some((fields[0], fields[1], fields[2], fields[3]))
        })
        .collect();
    let empty =
        details.iter().find(|(_, slot, exit, bits)| *slot == "0" && *exit == "0" && !bits.contains('1'));
    let held =
        details.iter().find(|(_, slot, exit, bits)| *slot == "1" && *exit == "0" && bits.contains('1'));
    assert!(empty.is_some(), "{text}");
    assert!(held.is_some(), "{text}");
    assert_eq!(empty.unwrap().0, held.unwrap().0, "{text}");
    let rest = retirement_evidence(&text);
    assert!(rest.contains("DROPS\t1 same\t0 graph-only\t0 core-only\t0 skipped\n"), "{rest}");
    assert!(text.contains("RETIRED\t2 same\t8 of 8 noticed"), "{text}");
}

/// A local whose initializer jumps before its commit has no retirement on
/// that exit; a committed local moved before return retires with no held drop.
#[test]
fn retirement_distinguishes_an_aborted_initializer_from_a_move() {
    let source = r#"fn probe(flag: bool) -> String {
    const v = if flag {
        return "early".to_string()
    } else {
        "normal".to_string()
    }
    return take v
}
fn main() {}
"#;
    let (code, text) = decide("oc-drops", "retirement-jump-before-commit", source);
    assert_eq!(code, Some(0), "{text}");
    let details: Vec<_> = text.lines().filter(|line| line.starts_with("RETIRE\t")).collect();
    assert_eq!(details.len(), 1, "{text}");
    let fields: Vec<_> = details[0].split('\t').collect();
    assert_eq!(fields.len(), 5, "{text}");
    assert_eq!(&fields[2..4], &["1", "2"], "v retires on the second return only: {text}");
    assert!(fields[4].bytes().all(|bit| bit == b'0'), "{text}");
    assert!(text.lines().any(|line| line == "RETIRED\t1 same\t4 of 4 noticed"), "{text}");
    let rest = retirement_evidence(&text);
    assert!(rest.contains("DROPS\t0 same\t0 graph-only\t0 core-only\t0 skipped\n"), "{rest}");
}

/// A jump in a file other than the program's is matched to its own exit:
/// `Map.insert` in std returns early while it holds the key.
#[test]
fn an_exit_in_another_file_is_matched() {
    let out = run(compiler(), &["oc-drops", "tests/run/std/hash.and"]);
    let text = String::from_utf8_lossy(&out.stdout);
    assert_eq!(out.status.code(), Some(0), "{text}");
    assert!(!text.contains("std:std:Map.insert"), "{text}");
}

/// A function `main` does not reach is compared too.
#[test]
fn an_unreached_function_is_compared() {
    let source = r#"fn spare(c: bool) -> usize {
    const s = "x".to_string()
    if c {
        return 0
    }
    s.len()
}
fn main() {}
"#;
    let (code, text) = drops("unreached", source);
    assert_eq!(code, Some(0), "{text}");
    assert_eq!(
        text,
        "TEMPS\t0 same\t0 graph-only\t0 core-only\nDROPS\t2 same\t0 graph-only\t0 core-only\t0 skipped\n"
    );
}

/// A defer in a block whose end is not reached is also checked on a path
/// no run takes (oc_defer.registered). The comparison leaves that path
/// out: only the exits that run are compared.
#[test]
fn a_path_no_run_takes_is_not_compared() {
    let source = r#"fn see(s: String) {}
fn eat(take s: String) {}
fn returned() -> usize {
    const s = "x".to_string()
    defer { see(s) }
    return 1
}
fn moved(c: bool) -> usize {
    const s = "x".to_string()
    defer { eat(take s) }
    if c { return 1 } else { return 2 }
}
fn broken() {
    const s = "x".to_string()
    loop {
        const t = "y".to_string()
        defer { see(t) }
        break
    }
}
fn stopped() {
    const s = "x".to_string()
    defer { eat(take s) }
    panic("stop")
}
fn main() {
    println("{returned()} {moved(true)}")
    broken()
    stopped()
}
"#;
    let (code, text) = drops("unended-defers", source);
    assert_eq!(code, Some(0), "{text}");
    assert_eq!(
        text,
        "TEMPS\t0 same\t0 graph-only\t0 core-only\nDROPS\t4 same\t0 graph-only\t0 core-only\t0 skipped\n"
    );
}

/// Exits at which the graph once held a value the core did not: two jumps
/// inside a local's own initializer, after an earlier field and before a
/// variant's payload, the exit of `while true`, and a guard that fails
/// before it binds.
const EARLY_EXITS: &str = r#"struct Pair { a: String, n: usize }
enum Kind { Named(String), Empty }
fn num(c: bool) -> usize? { if c { Some(1) } else { None } }
fn name(c: bool) -> String? { if c { Some("n".to_string()) } else { None } }
fn partial(c: bool) -> Pair? {
    const s = "x".to_string()
    const d = Pair { a: s, n: num(c)? }
    Some(d)
}
fn tagged(c: bool) -> usize? {
    const k = if c { Kind.Named(name(c)?) } else { Kind.Empty }
    match k {
        .Named(s) => Some(s.len()),
        .Empty => None,
    }
}
fn endless(c: bool) -> usize {
    const s = "x".to_string()
    while true {
        if c {
            return s.len()
        }
    }
    0
}
fn guarded(n: usize) -> String {
    match n {
        0 => "a".to_string(),
        _ if name(n == 1) is Some(a) => a,
        _ => "b".to_string(),
    }
}
fn main() {
    println("{partial(true) is None} {tagged(true) is None} {endless(true)} {guarded(1)}")
}
"#;

/// A jump inside an initializer leaves the local holding nothing on both
/// sides. What was evaluated before the jump is then in a temporary
/// (`a_jump_destroys_the_same_temporaries`).
#[test]
fn an_early_exit_destroys_the_same_locals() {
    let (code, text) = drops("early", EARLY_EXITS);
    assert_eq!(code, Some(0), "{text}");
    assert_eq!(
        text,
        "TEMPS\t1 same\t0 graph-only\t0 core-only\nDROPS\t3 same\t0 graph-only\t0 core-only\t0 skipped\n"
    );
}

/// Temporaries held where a jump leaves: an argument before a `?`, the
/// source of a loop that takes it, a match arm's value under `return`, and
/// a payload that a nested pattern moved out.
const JUMP_TEMPORARIES: &str = r#"enum Src { One(String), Two(String) }
fn size(s: str) -> Result[usize, String] {
    if s.len() > 3 { Ok(s.len()) } else { Err("short".to_string()) }
}
fn tried(n: usize) -> Result[usize, String] {
    return Ok(size("n is {n}".as_str())?)
}
fn looped(take xs: List[String]) -> usize {
    for x in take xs {
        return x.len()
    }
    0
}
fn arm(n: usize) -> Result[usize, String] {
    return match n {
        0 => Ok(1),
        _ => size("n is {n}".as_str()),
    }
}
fn nested(take s: Src?) -> usize {
    const t = match take s {
        Some(.One(x)) => x,
        Some(.Two(x)) => return x.len(),
        None => return 90,
    }
    t.len()
}
fn main() {
    var xs = List[String].new()
    xs.push("a".to_string())
    const a = looped(take xs)
    const b = nested(Some(Src.One("a".to_string())))
    const c = nested(Some(Src.Two("b".to_string())))
    println("{tried(3) is Ok(_)} {arm(3) is Ok(_)} {a} {b} {c}")
}
"#;

/// A jump destroys the same temporaries in the graph and in the core: the
/// text in `tried` at the `?` and at the `return`, and the list in `looped`.
/// The other two have ended or moved out by then.
#[test]
fn a_jump_destroys_the_same_temporaries() {
    let (code, text) = drops("temporaries", JUMP_TEMPORARIES);
    assert_eq!(code, Some(0), "{text}");
    assert!(text.starts_with("TEMPS\t3 same\t0 graph-only\t0 core-only\n"), "{text}");
}

#[test]
fn a_normal_let_initializer_destroys_the_same_temporary() {
    let source = r#"fn size(xs: String) -> usize { xs.len() }
fn probe(take xs: String) -> usize {
    const n = size(take xs)
    n
}
fn main() {}
"#;
    let (code, text) = drops("statement-drop", source);
    assert_eq!(code, Some(0), "{text}");
    assert!(text.starts_with("TEMPS\t1 same\t0 graph-only\t0 core-only\n"), "{text}");
    assert!(text.ends_with("DROPS\t0 same\t0 graph-only\t0 core-only\t0 skipped\n"), "{text}");
}

#[test]
fn a_conditional_named_call_argument_is_one_temporary() {
    let source = r#"fn size(xs: String) -> usize { xs.len() }
fn probe(c: bool) -> usize {
    const n = size(if c { "a".to_string() } else { "b".to_string() })
    n
}
fn main() {}
"#;
    let (code, text) = drops("conditional-call-initializer", source);
    assert_eq!(code, Some(0), "{text}");
    assert!(text.starts_with("TEMPS\t1 same\t0 graph-only\t0 core-only\n"), "{text}");
    assert!(text.ends_with("DROPS\t0 same\t0 graph-only\t0 core-only\t0 skipped\n"), "{text}");
}

#[test]
fn consecutive_call_initializers_and_two_borrowed_operands_are_counted() {
    let source = r#"fn size(xs: String) -> usize { xs.len() }
fn pair(a: String, b: String) -> usize { a.len() + b.len() }
fn probe(take xs: String, take ys: String) -> usize {
    const c = pair("a".to_string(), "b".to_string())
    const a = size(take xs)
    const b = size(take ys)
    a + b + c
}
fn main() {}
"#;
    let (code, text) = drops("consecutive-and-borrowed", source);
    assert_eq!(code, Some(0), "{text}");
    assert!(text.starts_with("TEMPS\t4 same\t0 graph-only\t0 core-only\n"), "{text}");
    assert!(text.ends_with("DROPS\t0 same\t0 graph-only\t0 core-only\t0 skipped\n"), "{text}");
}

#[test]
fn ordinary_borrow_and_consuming_call_do_not_destroy_caller_values() {
    let source = r#"fn view(xs: str) -> usize { xs.len() }
fn take_size(take xs: String) -> usize { xs.len() }
fn ordinary(take xs: String) -> usize {
    const n = view(xs.as_str())
    n + xs.len()
}
fn consuming(take xs: String) -> usize {
    const n = take_size(take xs)
    n
}
fn main() {}
"#;
    let (code, text) = drops("borrow-and-consume", source);
    assert_eq!(code, Some(0), "{text}");
    assert!(text.starts_with("TEMPS\t0 same\t0 graph-only\t0 core-only\n"), "{text}");
    assert!(text.ends_with("DROPS\t2 same\t0 graph-only\t0 core-only\t0 skipped\n"), "{text}");
}

#[test]
fn an_inner_call_initializer_is_distinct_from_an_unrelated_block_tail() {
    let inner = r#"fn size(xs: String) -> usize { xs.len() }
fn probe() -> usize {
    const n = size(size("x".to_string()).to_string())
    n
}
fn main() {}
"#;
    let (code, text) = drops("inner-call-initializer", inner);
    assert_eq!(code, Some(0), "{text}");
    assert!(text.starts_with("TEMPS\t2 same\t0 graph-only\t0 core-only\n"), "{text}");

    let tail = r#"fn size(xs: String) -> usize { xs.len() }
fn probe() -> usize {
    const n = size("x".to_string())
    { "tail".to_string() }
    n
}
fn main() {}
"#;
    let (code, text) = drops("unrelated-block-tail", tail);
    assert_eq!(code, Some(0), "{text}");
    assert!(text.starts_with("TEMPS\t1 same\t0 graph-only\t0 core-only\n"), "{text}");
}

#[test]
fn a_normal_call_argument_before_a_later_question_mark_is_destroyed() {
    let source = r#"fn length(s: String) -> usize { s.len() }
fn maybe(c: bool) -> Result[usize, String] {
    if c { Ok(3) } else { Err("no".to_string()) }
}
fn combine(a: usize, b: usize) -> Result[usize, String] { Ok(a + b) }
fn probe() -> Result[usize, String] {
    const n = combine(length("first".to_string()), maybe(false)?)
    n
}
fn main() {}
"#;
    let (code, text) = drops("normal-before-question", source);
    assert_eq!(code, Some(0), "{text}");
    assert!(text.starts_with("TEMPS\t2 same\t0 graph-only\t0 core-only\n"), "{text}");
    assert!(text.ends_with("DROPS\t0 same\t0 graph-only\t0 core-only\t0 skipped\n"), "{text}");
}

#[test]
fn a_call_statement_destroys_its_unused_result_and_borrowed_operand() {
    let source = r#"fn keep(take xs: String) -> String { xs }
fn observe(xs: String) { println("{xs}") }
fn statement(take xs: String, take ys: String) {
    keep(take xs)
    observe(take ys);
}
fn main() {}
"#;
    let (code, text) = drops("unused-call-result", source);
    assert_eq!(code, Some(0), "{text}");
    assert_eq!(
        text,
        "TEMPS\t2 same\t0 graph-only\t0 core-only\nDROPS\t0 same\t0 graph-only\t0 core-only\t0 skipped\n"
    );
}

#[test]
fn calls_assigned_to_the_same_place_have_distinct_normal_exits() {
    let source = r#"fn size(xs: String) -> usize { xs.len() }
fn assigned(take xs: String, take ys: String) -> usize {
    var n: usize = 0
    n = size(take xs)
    n += size(take ys)
    return n
}
fn main() {}
"#;
    let (code, text) = drops("repeated-assignment", source);
    assert_eq!(code, Some(0), "{text}");
    assert_eq!(
        text,
        "TEMPS\t2 same\t0 graph-only\t0 core-only\nDROPS\t0 same\t0 graph-only\t0 core-only\t0 skipped\n"
    );
}

/// The first operand needs destruction on both exits: at `?` on error,
/// or at the end of the assignment on success.
#[test]
fn an_assignment_cleans_up_on_both_exits() {
    let source = r#"fn length(s: String) -> usize { s.len() }
fn maybe(c: bool) -> Result[usize, String] {
    if c { Ok(3) } else { Err("no".to_string()) }
}
fn combine(a: usize, b: usize) -> Result[usize, String] { Ok(a + b) }
fn probe() -> Result[usize, String] {
    var n: Result[usize, String] = Ok(0)
    n = combine(length("first".to_string()), maybe(false)?)
    n
}
fn main() {}
"#;
    let (code, text) = drops("assignment-before-question", source);
    assert_eq!(code, Some(0), "{text}");
    assert_eq!(
        text,
        "TEMPS\t2 same\t0 graph-only\t0 core-only\nDROPS\t1 same\t0 graph-only\t0 core-only\t0 skipped\n"
    );
}

/// Borrowing a field leaves its owner whole. A block passes its tail
/// value on to the caller, even when the next operand can jump.
#[test]
fn a_borrowed_call_argument_keeps_its_producer() {
    let source = r#"struct Pair { left: String, right: String }
fn pair() -> Pair { Pair { left: "a".to_string(), right: "b".to_string() } }
fn both(a: String, b: usize) -> usize { a.len() + b }
fn probe(take x: String, y: usize?) -> usize? {
    var n = both(pair().left, 0)
    n = both({ take x }, y?)
    Some(n)
}
fn main() {}
"#;
    let (code, text) = drops("argument-producers", source);
    assert_eq!(code, Some(0), "{text}");
    assert_eq!(
        text,
        "TEMPS\t3 same\t0 graph-only\t0 core-only\nDROPS\t0 same\t0 graph-only\t0 core-only\t0 skipped\n"
    );
}

#[test]
fn an_assignment_ends_its_operand_before_the_return_even_with_a_view() {
    let source = r#"fn view(x: String, y: String, c: bool) -> str { if c { x.as_str() } else { y.as_str() } }
fn both(a: str, b: String) -> usize { a.len() + b.len() }
fn probe(take xs: String, take ys: String, take zs: String, c: bool) -> usize {
    var n: usize = 0
    const v = view(xs, zs, c)
    n = both(v, take ys)
    return n
}
fn main() {}
"#;
    let (code, text) = drops("assignment-with-view", source);
    assert_eq!(code, Some(0), "{text}");
    assert_eq!(
        text,
        "TEMPS\t1 same\t0 graph-only\t0 core-only\nDROPS\t2 same\t0 graph-only\t0 core-only\t0 skipped\n"
    );
}

#[test]
fn named_unit_call_tails_match_explicit_and_implicit_unit() {
    let source = r#"fn observe(x: String) {}
fn explicit(take x: String) { observe(take x); }
fn implicit(take x: String) { observe(take x) }
fn main() {}
"#;
    let (code, text) = drops("named-unit-tails", source);
    assert_eq!(code, Some(0), "{text}");
    assert_eq!(
        text,
        "TEMPS\t2 same\t0 graph-only\t0 core-only\nDROPS\t0 same\t0 graph-only\t0 core-only\t0 skipped\n"
    );
}

#[test]
fn named_call_block_tail_runs_defer_cleanup() {
    let source = r#"fn size(x: String) -> usize { x.len() }
fn deferred(take x: String) -> usize {
    defer { println("done") }
    size(take x)
}
fn main() {}
"#;
    let (code, text) = drops("deferred-call-tail", source);
    assert_eq!(code, Some(0), "{text}");
    assert_eq!(
        text,
        "TEMPS\t1 same\t0 graph-only\t0 core-only\nDROPS\t0 same\t0 graph-only\t0 core-only\t0 skipped\n"
    );
}

#[test]
fn a_live_view_loan_survives_the_named_call_tail() {
    let source = r#"fn view(x: String, y: String, c: bool) -> str { if c { x.as_str() } else { y.as_str() } }
fn both(a: str, b: String) -> usize { a.len() + b.len() }
fn probe(take xs: String, take ys: String, take zs: String, c: bool) -> usize {
    const v = view(xs, zs, c)
    both(v, take ys)
}
fn main() {}
"#;
    let (code, text) = drops("live-view-call-tail", source);
    assert_eq!(code, Some(0), "{text}");
    assert_eq!(
        text,
        "TEMPS\t1 same\t0 graph-only\t0 core-only\nDROPS\t2 same\t0 graph-only\t0 core-only\t0 skipped\n"
    );
}

#[test]
fn a_nested_tail_can_release_a_view_before_the_call() {
    let source = r#"fn view(x: String, y: String, c: bool) -> str { if c { x.as_str() } else { y.as_str() } }
fn both(a: usize, b: String) -> usize { a + b.len() }
fn probe(take xs: String, take ys: String, take zs: String, c: bool) -> usize {
    const n = {
        const v = view(xs, zs, c)
        both(v.len(), take ys)
    }
    n
}
fn main() {}
"#;
    let (code, text) = drops("nested-view-tail", source);
    assert_eq!(code, Some(0), "{text}");
    assert_eq!(
        text,
        "TEMPS	1 same	0 graph-only	0 core-only
DROPS	2 same	0 graph-only	0 core-only	0 skipped
"
    );
}

#[test]
fn nested_named_call_tail_is_distinct_from_the_outer_call() {
    let source = r#"fn size(x: String) -> usize { x.len() }
fn both(x: String, y: usize) -> usize? { Some(x.len() + y) }
fn probe(take x: String, take y: String) -> usize? {
    both(take x, { size(take y) })
}
fn main() {}
"#;
    let (code, text) = drops("nested-call-tail", source);
    assert_eq!(code, Some(0), "{text}");
    assert_eq!(
        text,
        "TEMPS\t2 same\t0 graph-only\t0 core-only\nDROPS\t0 same\t0 graph-only\t0 core-only\t0 skipped\n"
    );
}

#[test]
fn named_call_tail_cleans_prior_arguments_on_question_mark_jump() {
    let source = r#"fn both(x: String, y: usize) -> usize? { Some(x.len() + y) }
fn probe(take x: String, y: usize?) -> usize? {
    both(take x, y?)
}
fn main() {}
"#;
    let (code, text) = drops("call-tail-question", source);
    assert_eq!(code, Some(0), "{text}");
    assert_eq!(
        text,
        "TEMPS\t2 same\t0 graph-only\t0 core-only\nDROPS\t0 same\t0 graph-only\t0 core-only\t0 skipped\n"
    );
}

#[test]
fn an_owned_named_call_tail_escapes_its_block() {
    let source = r#"fn make() -> String { "owned".to_string() }
fn keep(take x: String) -> String { x }
fn probe() -> String {
    keep({ make() })
}
fn main() {}
"#;
    let (code, text) = drops("owned-call-tail", source);
    assert_eq!(code, Some(0), "{text}");
    assert_eq!(
        text,
        "TEMPS\t0 same\t0 graph-only\t0 core-only\nDROPS\t0 same\t0 graph-only\t0 core-only\t0 skipped\n"
    );
}

#[path = "ownership_check/index_jump.rs"]
mod index_jump;

#[path = "ownership_check/jump_order.rs"]
mod jump_order;

#[path = "ownership_check/named_order.rs"]
mod named_order;

#[path = "ownership_check/condition_order.rs"]
mod condition_order;

#[path = "ownership_check/closure_order.rs"]
mod closure_order;

#[path = "ownership_check/rule_codes.rs"]
mod rule_codes;

#[path = "ownership_check/local_order.rs"]
mod local_order;
