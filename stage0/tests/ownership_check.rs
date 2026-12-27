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
const REVIEW: [(&str, &str); 10] = [
    ("break_value.bad", "incomplete"),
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

/// A legal program the candidate may accept or reject, but must decide.
/// It is rejected while a `var` view keeps the union of its assignments
/// (`var_view_narrowing_is_stricter` in ownership_mir.rs). Its illegal
/// neighbor, `join.bad`, must always be rejected.
const UNSETTLED: &str = "join.good";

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
    let unsettled: Vec<_> = rows.iter().filter(|(name, _)| name == UNSETTLED).collect();
    assert_eq!(unsettled.len(), 1);
    assert!(["legal", "legal-rejected"].contains(&unsettled[0].1.as_str()), "{unsettled:?}");
    let review: Vec<_> = rows
        .iter()
        .filter(|(name, _)| name != UNSETTLED)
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
/// missing report and every budget too small, on each accepted legal case:
/// 25, and `UNSETTLED` when it is accepted.
#[test]
fn damaged_evidence_and_small_budgets_are_blocked() {
    let mut tried = 0;
    let mut expected = 25;
    for (name, delta) in compared("oc-check") {
        if delta != "legal" {
            continue;
        }
        if name == UNSETTLED {
            expected += 1;
        }
        let out = run(compiler(), &["oc-controls", &format!("formal/cases/ownership/{name}.and")]);
        let text = String::from_utf8_lossy(&out.stdout);
        assert_eq!(out.status.code(), Some(0), "{name}: {text}");
        let controls: Vec<_> = text.lines().filter(|l| l.starts_with("CONTROL\t")).collect();
        assert_eq!(controls.len(), 9, "{name}: {text}");
        assert!(controls.iter().all(|l| !l.contains("\t0 of ")), "{name}: {text}");
        tried += 1;
    }
    assert_eq!(tried, expected);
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
    let want = "CONTROL\tmove removed\t16 of 16 noticed\nMOVES\t8 same\t0 flow-only\t0 graph-only\n";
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
    let (code, text) = decide("oc-drops", "drops", DROPS);
    assert_eq!(code, Some(0), "{text}");
    assert_eq!(
        text,
        "TEMPS\t0 same\t0 graph-only\t0 core-only\nDROPS\t12 same\t0 graph-only\t0 core-only\t0 skipped\n"
    );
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
    let (code, text) = decide("oc-drops", "unreached", source);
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
    let (code, text) = decide("oc-drops", "unended-defers", source);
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
    let (code, text) = decide("oc-drops", "early", EARLY_EXITS);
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
    let (code, text) = decide("oc-drops", "temporaries", JUMP_TEMPORARIES);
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
    let (code, text) = decide("oc-drops", "statement-drop", source);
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
    let (code, text) = decide("oc-drops", "conditional-call-initializer", source);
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
    let (code, text) = decide("oc-drops", "consecutive-and-borrowed", source);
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
    let (code, text) = decide("oc-drops", "borrow-and-consume", source);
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
    let (code, text) = decide("oc-drops", "inner-call-initializer", inner);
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
    let (code, text) = decide("oc-drops", "unrelated-block-tail", tail);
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
    let (code, text) = decide("oc-drops", "normal-before-question", source);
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
    let (code, text) = decide("oc-drops", "unused-call-result", source);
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
    let (code, text) = decide("oc-drops", "repeated-assignment", source);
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
    let (code, text) = decide("oc-drops", "assignment-before-question", source);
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
    let (code, text) = decide("oc-drops", "argument-producers", source);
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
    let (code, text) = decide("oc-drops", "assignment-with-view", source);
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
    let (code, text) = decide("oc-drops", "named-unit-tails", source);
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
    let (code, text) = decide("oc-drops", "deferred-call-tail", source);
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
    let (code, text) = decide("oc-drops", "live-view-call-tail", source);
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
    let (code, text) = decide("oc-drops", "nested-view-tail", source);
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
    let (code, text) = decide("oc-drops", "nested-call-tail", source);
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
    let (code, text) = decide("oc-drops", "call-tail-question", source);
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
    let (code, text) = decide("oc-drops", "owned-call-tail", source);
    assert_eq!(code, Some(0), "{text}");
    assert_eq!(
        text,
        "TEMPS\t0 same\t0 graph-only\t0 core-only\nDROPS\t0 same\t0 graph-only\t0 core-only\t0 skipped\n"
    );
}

#[test]
fn a_closure_call_destroys_its_borrowed_computed_string_temporary() {
    let source = r#"fn probe(c: bool) -> usize {
    const size = (s: String) => s.len()
    size(if c { "first".to_string() } else { "second".to_string() })
}
fn main() {}
"#;
    let (code, text) = decide("oc-drops", "closure-computed-borrow", source);
    assert_eq!(code, Some(0), "{text}");
    assert_eq!(
        text,
        "TEMPS\t1 same\t0 graph-only\t0 core-only\nDROPS\t0 same\t0 graph-only\t0 core-only\t0 skipped\n"
    );
}

#[test]
fn a_closure_call_borrows_a_place_that_survives_for_reuse() {
    let source = r#"fn probe(take value: String) -> usize {
    const size = (s: String) => s.len()
    const first = size(value)
    first + value.len()
}
fn main() {}
"#;
    let (code, text) = decide("oc-drops", "closure-place-borrow", source);
    assert_eq!(code, Some(0), "{text}");
    assert_eq!(
        text,
        "TEMPS\t0 same\t0 graph-only\t0 core-only\nDROPS\t1 same\t0 graph-only\t0 core-only\t0 skipped\n"
    );
}

#[test]
fn a_later_question_mark_can_jump_before_the_closure_runs() {
    let source = r#"fn probe(take s: String, y: usize?) -> usize? {
    const size = (x: String, n: usize) => x.len() + n
    const a = size(take s, y?)
    Some(a)
}
fn main() {}
"#;
    let (code, text) = decide("oc-drops", "closure-take-question", source);
    assert_eq!(code, Some(0), "{text}");
    assert_eq!(
        text,
        "TEMPS\t2 same\t0 graph-only\t0 core-only\nDROPS\t0 same\t0 graph-only\t0 core-only\t0 skipped\n"
    );
}

#[test]
fn a_conditional_closure_operand_has_one_producer_on_each_exit() {
    let source = r#"fn make() -> String { "hi".to_string() }
fn probe(c: bool, y: usize?) -> usize? {
    const f = (x: String, n: usize) => x.len() + n
    const a = f(if c { make() } else { make() }, y?)
    Some(a)
}
fn main() {}
"#;
    let (code, text) = decide("oc-drops", "closure-choice-question", source);
    assert_eq!(code, Some(0), "{text}");
    assert_eq!(
        text,
        "TEMPS\t2 same\t0 graph-only\t0 core-only\nDROPS\t0 same\t0 graph-only\t0 core-only\t0 skipped\n"
    );
}

#[test]
fn a_closure_operand_survives_until_the_enclosing_named_call_ends() {
    let source = r#"fn add(a: usize, b: usize) -> usize { a + b }
fn probe(take s: String, y: usize?) -> usize? {
    const size = (x: String) => x.len()
    const a = add(size(take s), y?)
    Some(a)
}
fn main() {}
"#;
    let (code, text) = decide("oc-drops", "closure-in-named-call", source);
    assert_eq!(code, Some(0), "{text}");
    assert_eq!(
        text,
        "TEMPS\t2 same\t0 graph-only\t0 core-only\nDROPS\t0 same\t0 graph-only\t0 core-only\t0 skipped\n"
    );
}

#[test]
fn a_closure_statement_drops_the_projected_owner_and_unused_result() {
    let source = r#"struct Pair { v: String, w: String }
fn pair() -> Pair { Pair { v: make(), w: make() } }
fn make() -> String { "hi".to_string() }
fn main() {
    const f = (s: String) => make()
    f(pair().v);
}
"#;
    let (code, text) = decide("oc-drops", "closure-projection-result", source);
    assert_eq!(code, Some(0), "{text}");
    assert_eq!(
        text,
        "TEMPS\t2 same\t0 graph-only\t0 core-only\nDROPS\t0 same\t0 graph-only\t0 core-only\t0 skipped\n"
    );
}

#[test]
fn a_discarded_closure_result_retires_before_both_borrowed_arguments() {
    let source = r#"fn left() -> String { "left".to_string() }
fn right() -> String { "right".to_string() }
fn main() {
    const f = (a: String, b: String) => "result".to_string()
    f(left(), right());
}
"#;
    let (code, text) = decide("oc-drops", "closure-result-order", source);
    assert_eq!(code, Some(0), "{text}");
    assert_eq!(
        text,
        "TEMPS\t3 same\t0 graph-only\t0 core-only\nDROPS\t0 same\t0 graph-only\t0 core-only\t0 skipped\n"
    );
}

#[test]
fn a_borrowed_call_result_retires_before_its_own_operands() {
    let source = r#"fn make() -> String { "part".to_string() }
fn named(a: String, b: String) -> String { make() }
fn main() {
    const produce = (a: String, b: String) => make()
    const size = (v: String) => v.len()
    size(produce(make(), make()));
    size(named(make(), make()));
}
"#;
    let (code, text) = decide("oc-drops", "closure-nested-order", source);
    assert_eq!(code, Some(0), "{text}");
    assert_eq!(
        text,
        "TEMPS\t6 same\t0 graph-only\t0 core-only\nDROPS\t0 same\t0 graph-only\t0 core-only\t0 skipped\n"
    );
}

#[test]
fn two_incoming_ownership_states_observe_the_same_closure_cleanup() {
    let source = r#"struct Pair { v: String, w: String }
fn pair() -> Pair { Pair { v: make(), w: make() } }
fn make() -> String { "hi".to_string() }
fn probe(take s: String, flag: bool) {
    const f = (a: String, b: String) => make()
    if flag { const z = take s; }
    f(pair().v, make());
}
fn main() { probe(make(), true); }
"#;
    let (code, text) = decide("oc-drops", "closure-order-visits", source);
    assert_eq!(code, Some(0), "{text}");
    assert_eq!(
        text,
        "TEMPS\t3 same\t0 graph-only\t0 core-only\nDROPS\t2 same\t0 graph-only\t0 core-only\t0 skipped\n"
    );
}

#[test]
fn two_borrowed_operands_retire_separately_on_success_and_question_mark() {
    let source = r#"fn make() -> String { "hi".to_string() }
fn probe(y: usize?) -> usize? {
    const f = (a: String, b: String, n: usize) => a.len() + b.len() + n
    const x = f(make(), make(), y?)
    Some(x)
}
fn main() { const a = probe(None); }
"#;
    let (code, text) = decide("oc-drops", "closure-order-jump", source);
    assert_eq!(code, Some(0), "{text}");
    assert_eq!(
        text,
        "TEMPS\t4 same\t0 graph-only\t0 core-only\nDROPS\t0 same\t0 graph-only\t0 core-only\t0 skipped\n"
    );
}

#[path = "ownership_check/jump_order.rs"]
mod jump_order;

#[path = "ownership_check/named_order.rs"]
mod named_order;

#[path = "ownership_check/condition_order.rs"]
mod condition_order;
