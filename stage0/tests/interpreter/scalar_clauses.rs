//! Clause ids name declarations; predicate targets name their executable specializations.

use super::{compiler, fixtures};
use std::collections::{BTreeMap, BTreeSet};
use std::path::Path;
use std::process::{Command, Output};

fn invoke(exe: &Path, args: &[&str], p: &Path) -> Output {
    Command::new(exe)
        .current_dir(fixtures::root())
        .env("ANDLANG_CACHE_DIR", Path::new(env!("CARGO_TARGET_TMPDIR")).join("predicate-cache"))
        .args(args)
        .arg("--error-format=short")
        .arg(p)
        .output()
        .unwrap()
}

fn dump(p: &Path) -> String {
    let out = invoke(compiler(), &["core"], p);
    assert!(out.status.success(), "{}", fixtures::show(&out.stderr));
    String::from_utf8(out.stdout).unwrap()
}

/// Verify linkage rather than the order in which lowering discovered functions or clauses.
fn implementations(text: &str) -> BTreeMap<String, String> {
    let rows = |prefix: &str| -> BTreeMap<_, _> {
        text.lines().filter_map(|l| l.strip_prefix(prefix)).map(|l| l.split_once(' ').unwrap()).collect()
    };
    let owners = rows("  owner ");
    let clauses = rows("  clause ");
    let functions: BTreeMap<_, _> = text
        .split("\n  fn ")
        .skip(1)
        .map(|f| {
            let (head, body) = f.split_once('\n').unwrap();
            (head.split_whitespace().next().unwrap(), body)
        })
        .collect();
    let mut result = BTreeMap::new();
    for (id, link) in rows("  predicate ") {
        let clause = link.strip_prefix("clause ").unwrap();
        let name = owners[id].trim_matches('"');
        let (parent, kind) = name.rsplit_once(".predicate.").unwrap();
        assert!(clauses[clause].starts_with(&format!("{kind} of ")));
        let helper = functions[id];
        assert!(helper.lines().any(|l| l.trim_start().starts_with("ret v")), "{name}: {helper}");
        for forbidden in ["contracts_on.", "contract_fail(", " = move s", "drop s", "refuse("] {
            assert!(!helper.contains(forbidden), "{name}: {helper}");
        }
        let needle = format!("call f{id}(");
        let callers: Vec<_> = functions.iter().filter(|(_, b)| b.contains(&needle)).collect();
        assert_eq!(callers.len(), 1, "{name}");
        let (caller_id, body) = callers[0];
        assert_eq!(owners[caller_id].trim_matches('"'), parent);
        assert!(body.contains("contracts_on.") && body.contains(&format!("contract_fail(clause {clause},")));
        assert!(result.insert(name.to_owned(), clause.to_owned()).is_none());
    }
    result
}

#[test]
fn scalar_clauses_link_to_executable_bodies() {
    let p = fixtures::root().join("formal/cases/adequacy/withdraw.and");
    let core = dump(&p);
    let impls = implementations(&core);
    for parent in ["charged", "waived"] {
        for kind in ["requires.0", "requires.1", "ensures.0"] {
            assert!(impls.contains_key(&format!("u0:withdraw:{parent}.predicate.{kind}")));
        }
    }
    assert!(impls.contains_key("u0:withdraw:debit.predicate.requires.0"));
    assert!(!impls.contains_key("u0:withdraw:debit.predicate.ensures.0")); // `match` stays inline
}

#[test]
fn a_generic_predicate_is_specialized_and_contract_levels_still_apply() {
    let p = Path::new(env!("CARGO_TARGET_TMPDIR")).join("predicate_levels.and");
    let decl =
        "fn pick[T](unused: T, skip: bool, d: i64) -> i64\n    requires skip || 10 / d > 0\n{\n    d\n}\n";
    let stage0 = Path::new(env!("CARGO_BIN_EXE_andlang"));
    for (skip, divisor, status, diagnostic) in [
        (true, 0, 0, ""),
        (false, 0, 101, "panic: attempt to divide by zero"),
        (false, -1, 101, "panic: precondition failed"),
    ] {
        let src = format!("{decl}\nfn main() {{\n    println(\"{{pick(7, true, 2)}}\")\n    println(\"{{pick(false, {skip}, {divisor})}}\")\n}}\n");
        std::fs::write(&p, src).unwrap();
        let impls = implementations(&dump(&p));
        assert_eq!(impls.len(), 2);
        assert_eq!(impls.values().collect::<BTreeSet<_>>().len(), 1, "both implement one declaration");
        for mode in ["--contracts=all", "--contracts=none"] {
            let want = invoke(stage0, &["run", mode], &p);
            assert_eq!(want.status.code(), Some(if mode == "--contracts=all" { status } else { 0 }));
            if mode == "--contracts=all" {
                assert!(String::from_utf8_lossy(&want.stderr).starts_with(diagnostic));
            }
            for action in ["run", "interp"] {
                let got = invoke(compiler(), &[action, mode], &p);
                assert_eq!(
                    (got.status.code(), got.stdout, got.stderr),
                    (want.status.code(), want.stdout.clone(), want.stderr.clone()),
                    "{action} {mode} {skip} {divisor}"
                );
            }
        }
    }
}

#[test]
fn observed_call_protocol() {
    let out = Command::new("python3")
        .current_dir(fixtures::root())
        .arg("tools/test_observed_calls.py")
        // `contract_pilot` runs the `bytes_at` replay.
        .arg("--skip-bytes-at")
        .arg(compiler())
        .arg(env!("CARGO_BIN_EXE_andlang"))
        .output()
        .expect("python3 is required for observed-call controls");
    assert!(out.status.success(), "{}", fixtures::show(&out.stderr));
}

#[test]
fn compiler_byte_is_links_its_own_postcondition() {
    let core = dump(&fixtures::root().join("compiler"));
    let impls = implementations(&core);
    let parent = "u0:lexer:Lexer.byte_is";
    let clause = &impls[&format!("{parent}.predicate.ensures.0")];
    assert!(core.contains(&format!("  clause {clause} ensures.0 of {parent} ")));
    assert_projected_capture(&core, parent, 0);
}

#[test]
fn compiler_bytes_at_extracts_only_its_postcondition() {
    let core = dump(&fixtures::root().join("compiler"));
    let impls = implementations(&core);
    let parent = "u0:lexer:Lexer.bytes_at";
    let name = format!("{parent}.predicate.ensures.0");
    let clause = &impls[&name];
    assert!(core.contains(&format!("  clause {clause} ensures.0 of {parent} ")));
    assert!(!impls.contains_key(&format!("{parent}.predicate.requires.0")));
    assert!(!impls.keys().any(|name| name.starts_with("u0:lexer:same_bytes.predicate.")));
    let (callee, _, _) = core_function(&core, "u0:lexer:same_bytes");
    let (helper, head, predicate) = core_function(&core, &name);
    assert!(head.contains("params=[s0 s1 s2 s3]"), "{head}");
    let (_, _, body) = core_function(&core, parent);
    assert!(!body.contains(&format!("call f{callee}(")));
    let requires = core
        .lines()
        .find_map(|line| {
            let (id, decl) = line.strip_prefix("  clause ")?.split_once(' ')?;
            decl.starts_with(&format!("requires.0 of {parent} ")).then_some(id)
        })
        .unwrap();
    let pre = true_arm(body, block(body, "0"));
    assert!(pre.contains("text.Len("));
    assert!(true_arm(body, pre).contains(&format!("contract_fail(clause {requires}, Lexer.bytes_at)")));
    let call = format!("call f{helper}(");
    assert_eq!(body.matches(&call).count(), 1);
    let (before, after) = body.split_once(&call).unwrap();
    let captures: Vec<_> = before.lines().rev().skip(1).take(4).collect();
    assert_eq!(captures.len(), 4);
    // The result, i, p and self.src, in first-use order.
    let expected_slots = ["load s4", "load s1", "load s2", "get s0.0"];
    let mut inputs = Vec::new();
    for (line, slot) in captures.into_iter().rev().zip(expected_slots) {
        let (value, rhs) = line.trim().split_once(" = ").unwrap();
        assert!(rhs.starts_with(&format!("{slot} [")), "{line}");
        inputs.push(value);
    }
    assert!(after.starts_with(&format!("{})", inputs.join(", "))));
    let gate = body.rsplit_once("contracts_on.2()").unwrap().1;
    assert!(true_arm(body, gate).contains(&call));
    let branch = block(predicate, "0");
    let rhs = true_arm(predicate, branch);
    let callee_call = format!("call f{callee}(");
    assert_eq!(predicate.matches(&callee_call).count(), 1);
    let offset = rhs.lines().position(|l| l.contains(&callee_call)).unwrap();
    let block_id = branch_target(branch);
    assert!(
        core.contains(&format!("  site {helper}:{block_id}:{offset} \"{name} sem.desugar.call +2:61/29\""))
    );
}

fn block<'a>(body: &'a str, id: &str) -> &'a str {
    body.split_once(&format!("    block {id}\n")).unwrap().1.split("    block ").next().unwrap()
}

fn branch_target(block: &str) -> &str {
    let branch = block.lines().find_map(|l| l.trim().strip_prefix("branch ")).unwrap();
    branch.split_once(" ? ").unwrap().1.split_once(" : ").unwrap().0
}

fn true_arm<'a>(body: &'a str, from: &str) -> &'a str {
    block(body, branch_target(from))
}

fn core_function<'a>(core: &'a str, owner: &str) -> (&'a str, &'a str, &'a str) {
    let suffix = format!(" \"{owner}\"");
    let id = core.lines().find_map(|l| l.strip_prefix("  owner ")?.strip_suffix(&suffix)).unwrap();
    let (head, body) = core.split_once(&format!("\n  fn {id} ")).unwrap().1.split_once('\n').unwrap();
    (id, head, body.split("\n  fn ").next().unwrap())
}

fn assert_projected_capture(core: &str, parent: &str, field: u32) {
    let (_, _, body) = core_function(core, parent);
    let (helper, head, predicate) = core_function(core, &format!("{parent}.predicate.ensures.0"));
    assert!(head.contains("params=[s0 s1 s2 s3]"), "{head}");
    let call = format!("call f{helper}(");
    let before = body.split_once(&call).unwrap().0;
    let captures = before.lines().rev().take(5).collect::<Vec<_>>();
    // Four argument loads, exactly one a direct field read from self.
    assert_eq!(captures.iter().filter(|l| l.contains(&format!("= get s0.{field} "))).count(), 1);
    assert_eq!(captures.iter().filter(|l| l.contains("= load s")).count(), 3);
    assert!(!captures.iter().any(|l| l.contains("= load s0 ")));
    assert!(before.contains("contracts_on."));
    assert_eq!(predicate.matches("text.Len(").count(), 1);
    assert_eq!(predicate.matches("text.ByteAt(").count(), 1);
    let branch = predicate.lines().find_map(|l| l.trim().strip_prefix("branch ")).unwrap();
    let rhs = branch.split_once(" ? ").unwrap().1.split_once(" : ").unwrap().0;
    let rhs_body = predicate.split_once(&format!("    block {rhs}\n")).unwrap().1;
    assert!(rhs_body.split("    block ").next().unwrap().contains("text.ByteAt("));
    assert!(core.lines().any(|l| l.starts_with("  site ")
        && l.contains(&format!("{parent}.predicate.ensures.0 sem.desugar.intrinsic"))));
}

const PROJECTED: &str = r#"scoped struct Text { parts: [str; 1], contents: str }

pure fn generic_bool[T](unused: T, b: bool) -> bool { b }
pure fn nonempty(s: str) -> bool { s.len() > 0 }

fn free_clause(s: str) -> bool
    ensures result == nonempty(s)
{ true }

impl Text {
    fn matches(self, i: usize, b: u8) -> bool
        ensures result == (i < self.contents.len() && self.contents.byte_at(i) == b)
    { i < self.contents.len() && self.contents.byte_at(i) == b }

    fn snapshot(self) -> bool
        ensures result == old(self.contents.len() > 0)
    { self.contents.len() > 0 }

    fn indexed(self, i: usize) -> bool
        ensures result == (self.parts[i].len() > 0)
    { self.parts[i].len() > 0 }

    pure fn has_text(self) -> bool { self.contents.len() > 0 }

    fn calls(self) -> bool
        ensures result == self.has_text()
    { self.has_text() }

    fn generic(self, b: bool) -> bool
        ensures result == generic_bool(b, b)
    { b }

    fn mutable_text(self, mut p: str) -> bool
        ensures result == (p.len() > 0)
    { true }

    fn clear(mut self) -> bool
        ensures result == (self.contents.len() > 0)
    {
        self.contents = ""
        false
    }
}

fn main() {
    var t = Text { parts: ["a"], contents: "a" }
    println("{t.matches(0, 97)} {t.matches(0, 98)} {t.matches(1, 97)} {t.matches(999, 97)}")
    print("{t.snapshot()} {t.indexed(0)} {t.calls()} ")
    var p: str = "a"
    if !t.generic(true) || !t.mutable_text(mut p) || !free_clause(p) { panic("unexpected false") }
    const replaced = t.clear()
    println("{replaced} {t.matches(0, 97)}")
}
"#;

#[test]
fn projected_clause_short_circuits_and_ineligible_neighbors_stay_inline() {
    let p = Path::new(env!("CARGO_TARGET_TMPDIR")).join("projected_clause.and");
    std::fs::write(&p, PROJECTED).unwrap();
    let core = dump(&p);
    let owner = "u0:projected_clause:Text";
    assert_projected_capture(&core, &format!("{owner}.matches"), 1);
    let impls = implementations(&core);
    assert_eq!(impls.keys().collect::<Vec<_>>(), [&format!("{owner}.matches.predicate.ensures.0")]);
    for method in ["snapshot", "indexed", "calls", "generic", "mutable_text", "clear"] {
        let (_, _, body) = core_function(&core, &format!("{owner}.{method}"));
        assert!(body.contains("contracts_on.") && body.contains("contract_fail(clause "), "{method}");
    }
    let stage0 = Path::new(env!("CARGO_BIN_EXE_andlang"));
    for mode in ["--contracts=all", "--contracts=safety", "--contracts=none"] {
        let want = invoke(stage0, &["run", mode], &p);
        assert_eq!(want.status.code(), Some(0), "{}", fixtures::show(&want.stderr));
        assert_eq!(want.stdout, b"true false false false\ntrue true true false false\n");
        for action in ["run", "interp"] {
            let got = invoke(compiler(), &[action, mode], &p);
            assert_eq!(
                (got.status.code(), got.stdout, got.stderr),
                (want.status.code(), want.stdout.clone(), want.stderr.clone()),
                "{action} {mode}"
            );
        }
    }
}

const CALL_PROBE: &str = r#"scoped struct Probe { src: str }

pure fn same(s: str, i: usize, p: str, k: usize) -> bool
    requires k <= p.len() && i <= s.len() && p.len() <= s.len() - i
{
    k == p.len() || (s.byte_at(i + k) == p.byte_at(k) && same(s, i, p, k + 1))
}

impl Probe {
    fn matches(self, i: usize, p: str) -> bool
        ensures result == (GUARD && same(self.src, i, p, 0))
    { BODY }
}

fn main() {
    const probe = Probe { src: "abc" }
    println("before")
    const first = probe.matches(1, "bc")
    println("{first}")
    const second = probe.matches(3, "x")
    println("{second}")
}
"#;

#[test]
fn called_clause_contract_diagnostics_match_all_engines() {
    let stage0 = Path::new(env!("CARGO_BIN_EXE_andlang"));
    let bound = "i + p.len() <= self.src.len()";
    for (name, guard, body, all_stdout, unchecked_stdout, diagnostic) in [
        ("guarded", bound, "i < self.src.len()", "before\ntrue\nfalse\n", "before\ntrue\nfalse\n", ""),
        ("wrong", bound, "false", "before\n", "before\nfalse\nfalse\n", "postcondition failed"),
        (
            "weak",
            "i <= self.src.len()",
            "i < self.src.len()",
            "before\ntrue\n",
            "before\ntrue\nfalse\n",
            "precondition failed",
        ),
    ] {
        let p = Path::new(env!("CARGO_TARGET_TMPDIR")).join(format!("clause_{name}.and"));
        std::fs::write(&p, CALL_PROBE.replace("GUARD", guard).replace("BODY", body)).unwrap();
        let impls = implementations(&dump(&p));
        assert_eq!(
            impls.keys().collect::<Vec<_>>(),
            [&format!("u0:clause_{name}:Probe.matches.predicate.ensures.0")]
        );
        for mode in ["--contracts=all", "--contracts=safety", "--contracts=none"] {
            let want = invoke(stage0, &["run", mode], &p);
            let all = mode == "--contracts=all";
            assert_eq!(want.status.code(), Some(if all && !diagnostic.is_empty() { 101 } else { 0 }));
            assert_eq!(want.stdout, if all { all_stdout } else { unchecked_stdout }.as_bytes());
            if all && !diagnostic.is_empty() {
                assert!(
                    want.stderr.starts_with(format!("panic: {diagnostic}:").as_bytes()),
                    "{}",
                    fixtures::show(&want.stderr)
                );
            } else {
                assert!(want.stderr.is_empty());
            }
            for action in ["run", "interp"] {
                let got = invoke(compiler(), &[action, mode], &p);
                assert_eq!(
                    (got.status.code(), &got.stdout, &got.stderr),
                    (want.status.code(), &want.stdout, &want.stderr),
                    "{name} {action} {mode}"
                );
            }
        }
    }
}

#[test]
fn impure_clause_call_is_rejected_before_core() {
    let p = Path::new(env!("CARGO_TARGET_TMPDIR")).join("impure_clause_call.and");
    std::fs::write(
        &p,
        CALL_PROBE.replace("pure fn same", "fn same").replace("GUARD", "true").replace("BODY", "false"),
    )
    .unwrap();
    for exe in [Path::new(env!("CARGO_BIN_EXE_andlang")), compiler()] {
        let checked = invoke(exe, &["check"], &p);
        assert!(!checked.status.success());
        let error = fixtures::show(&checked.stderr);
        assert!(error.contains("E1101") && error.contains("not a `pure fn`"), "{error}");
    }
}

#[test]
fn projected_observation_admits_text_but_not_integer_callees() {
    let tmp = Path::new(env!("CARGO_TARGET_TMPDIR"));
    let p = tmp.join("projected_predicates.and");
    let evidence = tmp.join("projected_predicates.json");
    assert!(!evidence.exists());
    std::fs::write(
        &p,
        r#"scoped struct Probe { src: str }
pure fn plus_one(i: usize) -> usize { i + 1 }
impl Probe {
    fn call(self, i: usize) -> bool
        ensures result == (i == self.src.len() || plus_one(i) == self.src.len())
    { true }
    fn text(self, p: str) -> bool
        ensures result == (p.len() > 0 && p.byte_at(0) == 97 && p.len() == self.src.len())
    { true }
}
fn main() {
    const probe = Probe { src: "a" }
    const text = "a"
    println("{probe.call(0)} {probe.text(text)}")
}
"#,
    )
    .unwrap();
    let impls = implementations(&dump(&p));
    let run = invoke(compiler(), &["interp", "--contracts=all"], &p);
    assert_eq!(
        (run.status.code(), run.stdout.as_slice(), run.stderr.as_slice()),
        (Some(0), b"true true\n".as_slice(), b"".as_slice())
    );
    for (name, status) in [("Probe.call", 4), ("Probe.text", 0)] {
        assert!(impls.contains_key(&format!("u0:projected_predicates:{name}.predicate.ensures.0")));
        let out = invoke(compiler(), &["interp", "--observe", name, "-o", evidence.to_str().unwrap()], &p);
        assert_eq!(out.status.code(), Some(status), "{}", fixtures::show(&out.stderr));
        if status == 0 {
            let report = std::fs::read_to_string(&evidence).unwrap();
            std::fs::remove_file(&evidence).unwrap();
            assert!(report.contains("andlang-observed-projected-calls-v2"), "{report}");
            assert!(report.contains(r#""texts":["61"],"calls":[{"args":[0,0]"#), "{report}");
        } else {
            assert!(!evidence.exists());
            assert!(fixtures::show(&out.stderr).contains("needs a by-value bool return"));
        }
    }
}
