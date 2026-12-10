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
    assert!(!impls.keys().any(|name| name.contains("Lexer.bytes_at.predicate.")));
    assert_projected_capture(&core, parent, 0);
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

pure fn nonempty(s: str) -> bool { s.len() > 0 }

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

    fn calls(self) -> bool
        ensures result == nonempty(self.contents)
    { nonempty(self.contents) }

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
    for method in ["snapshot", "indexed", "calls", "clear"] {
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
