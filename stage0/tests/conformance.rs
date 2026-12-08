//! Conformance harness: runs every test under `tests/run`,
//! `tests/maturity`, `tests/compile_fail` and `tests/check` at the
//! repository root (format:
//! docs/evals/conformance.md), plus determinism checks.

mod common;
mod fixtures;

use common::spec_labels;
use fixtures::{applies, check_diagnostics, check_run, collect, headers, rel};
use std::path::{Path, PathBuf};
use std::process::Command;

fn repo_root() -> PathBuf {
    Path::new(env!("CARGO_MANIFEST_DIR")).parent().unwrap().to_path_buf()
}

fn andlang() -> Command {
    let mut c = Command::new(env!("CARGO_BIN_EXE_andlang"));
    c.current_dir(repo_root());
    c.env("ANDLANG_CACHE_DIR", cache_dir());
    c
}

fn cache_dir() -> PathBuf {
    Path::new(env!("CARGO_TARGET_TMPDIR")).join("andlang-cache")
}

#[test]
fn conformance() {
    let root = repo_root();
    let mut tests: Vec<(PathBuf, &str)> = Vec::new();
    for kind in ["run", "maturity", "compile_fail", "check"] {
        let mut paths = Vec::new();
        collect(&root.join("tests").join(kind), &mut paths);
        tests.extend(paths.into_iter().map(|p| (p, kind)));
    }
    assert!(tests.len() > 10, "no tests found under {}", root.display());

    let labels = spec_labels(&root);
    let mut failures = Vec::new();
    let (mut passed, mut not_due) = (0, 0);
    for (p, kind) in &tests {
        let h = match headers(p) {
            Ok(h) => h,
            Err(e) => {
                failures.push(format!("FAIL {}: {}", rel(p), e));
                continue;
            }
        };
        if let Some(l) = h.spec.iter().find(|l| !labels.contains(l.as_str())) {
            failures.push(format!("FAIL {}: `{}` is not a label in docs/spec/full", rel(p), l));
            continue;
        }
        if !applies(&h) {
            not_due += 1;
            continue;
        }
        let result = match *kind {
            "run" | "maturity" => check_run(andlang(), p, &h),
            "compile_fail" => check_diagnostics(andlang(), p, &h, 1),
            _ => check_diagnostics(andlang(), p, &h, 0),
        };
        match result {
            Ok(()) => passed += 1,
            Err(e) => failures.push(format!("FAIL {}: {}", rel(p), e)),
        }
    }
    eprintln!("conformance: {} passed, {} failed, {} not yet due", passed, failures.len(), not_due);
    if !failures.is_empty() {
        panic!("\n{}\n", failures.join("\n"));
    }
}

#[test]
fn library_panic_source_frame() {
    for (file, expected) in [
        (
            "nested_library_caller.and",
            "panic: key not found in the map\n  at nested_library_caller.and:17:15\n  in std/map.and:319:58\n",
        ),
        (
            "list_capacity.and",
            "panic: capacity overflow\n  at list_capacity.and:6:16\n  in std/list.and:45:24\n",
        ),
        (
            "expect_err.and",
            "panic: load failed: -7\n  at expect_err.and:9:15\n  in std/prelude.and:68:19\n",
        ),
    ] {
        let out = andlang()
            .args(["run", &format!("tests/run/panic/{file}")])
            .env("ANDLANG_BACKTRACE", "1")
            .output()
            .unwrap();
        assert_eq!(out.status.code(), Some(101), "{file}");
        assert_eq!(String::from_utf8_lossy(&out.stderr), expected, "{file}");
    }
}

/// Emitting C twice, from different working directories and paths, gives
/// byte-identical output (v0.01 exit criterion; v0.1 criterion 6).
#[test]
fn deterministic_c_output() {
    let root = repo_root();
    let mut run = Vec::new();
    collect(&root.join("tests/run"), &mut run);
    collect(&root.join("tests/maturity"), &mut run);
    // A library package has no program, so stage0 has no C to emit for it.
    run.retain(|p| !fixtures::library_package(p));
    for p in run.iter().filter(|p| headers(p).is_ok_and(|h| applies(&h))) {
        let a = andlang().args(["emit-c", &rel(p)]).output().unwrap();
        let b = Command::new(env!("CARGO_BIN_EXE_andlang"))
            .current_dir(p.parent().unwrap())
            .args(["emit-c", p.file_name().unwrap().to_str().unwrap()])
            .env("ANDLANG_HASH_SEED", "different")
            .output()
            .unwrap();
        assert!(a.status.success(), "{}: {}", rel(p), String::from_utf8_lossy(&a.stderr));
        assert_eq!(a.stdout, b.stdout, "{}: C output differs between runs", rel(p));
        let text = String::from_utf8_lossy(&a.stdout);
        assert!(!text.contains(&*root.to_string_lossy()), "{}: C output contains an absolute path", rel(p));
    }
}
