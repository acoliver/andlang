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
        .output()
        .expect("python3 is required for observed-call controls");
    assert!(out.status.success(), "{}", fixtures::show(&out.stderr));
}
