//! Conformance harness: runs every test under `tests/run`,
//! `tests/maturity`, `tests/compile_fail` and `tests/check` at the
//! repository root (format:
//! docs/evals/conformance.md), plus determinism checks.
//!
//! By default it builds a self-hosted compiler once, with the checked-in
//! C seed, and runs every fixture applicable at v0.2 against it.
//! `ANDLANG_TEST_COMPILER` chooses the compiler instead: an absolute
//! path to a self-hosted compiler, or `rust` for the Rust stage0
//! binary at v0.09. An explicit value beats `ANDLANG_TEST_STAGE1`,
//! which CI sets to a compiler it built for the invocation. An invalid
//! value fails before any fixture runs. The default seed build runs
//! `tools/bootstrap` on POSIX and pins `ANDLANG_STD_DIR` and
//! `ANDLANG_RUNTIME_DIR` to this checkout's root `std/` and
//! `runtime/`; fixture commands pin the same variables, so they do
//! not inherit the caller's overrides. The panic
//! frame and determinism checks run the same selection.
//!
//! `cargo test --test conformance conformance`
//! `ANDLANG_TEST_COMPILER=rust cargo test --test conformance conformance`
//! `ANDLANG_TEST_COMPILER=<absolute-path> cargo test --test conformance conformance`

mod common;
mod fixtures;

use common::spec_labels;
use fixtures::compiler::{command_for, selected, selected_at, selected_command, stage0, Selection};
use fixtures::{applies_at, check_diagnostics, check_run, collect, headers, rel};
use std::path::{Path, PathBuf};
use std::process::Command;

fn repo_root() -> PathBuf {
    Path::new(env!("CARGO_MANIFEST_DIR")).parent().unwrap().to_path_buf()
}

fn env_value<'a>(cmd: &'a Command, key: &str) -> Option<&'a std::ffi::OsStr> {
    cmd.get_envs().find_map(|(k, v)| (k == key).then_some(v)).flatten()
}

#[test]
fn conformance() {
    let sel = selected();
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
        if !applies_at(&h, sel.milestone) {
            not_due += 1;
            continue;
        }
        let result = match *kind {
            "run" | "maturity" => check_run(command_for(&sel), p, &h),
            "compile_fail" => check_diagnostics(command_for(&sel), p, &h, 1),
            _ => check_diagnostics(command_for(&sel), p, &h, 0),
        };
        match result {
            Ok(()) => passed += 1,
            Err(e) => failures.push(format!("FAIL {}: {}", rel(p), e)),
        }
    }
    eprintln!(
        "conformance: {} passed, {} failed, {} not yet due (milestone {}, compiler {})",
        passed,
        failures.len(),
        not_due,
        sel.milestone,
        sel.exe.display()
    );
    if !failures.is_empty() {
        panic!("\n{}\n", failures.join("\n"));
    }
}

#[test]
fn static_none_uses_the_declared_option_type() {
    let dir = Path::new(env!("CARGO_TARGET_TMPDIR"));
    let valid = dir.join("static-none.and");
    let typo = dir.join("static-none-typo.and");
    let source = r#"static M: i64? = None
fn main() { println("{M is None}") }
"#;
    std::fs::write(&valid, source).unwrap();
    std::fs::write(&typo, source.replacen("None", "Nnoe", 1)).unwrap();

    for compiler in [stage0, fixtures::compiler::self_hosted_command] {
        let check = compiler().args(["check", "--error-format=short"]).arg(&valid).output().unwrap();
        assert!(check.status.success(), "{}", String::from_utf8_lossy(&check.stderr));
        let run = compiler().arg("run").arg(&valid).output().unwrap();
        assert!(run.status.success(), "{}", String::from_utf8_lossy(&run.stderr));
        assert_eq!(run.stdout, b"true\n");

        let bad = compiler().args(["check", "--error-format=short"]).arg(&typo).output().unwrap();
        let stderr = String::from_utf8(bad.stderr).unwrap();
        assert_eq!(bad.status.code(), Some(1), "{stderr}");
        assert!(stderr.contains(":1:18: error[E0305]: unknown name `Nnoe`"), "{stderr}");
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
        let out = selected_command()
            .args(["run", &format!("tests/run/panic/{file}")])
            .env("ANDLANG_BACKTRACE", "1")
            .output()
            .unwrap();
        assert_eq!(out.status.code(), Some(101), "{file}");
        assert_eq!(String::from_utf8_lossy(&out.stderr), expected, "{file}");
    }
}

#[test]
fn discarded_pattern_tests_preserve_drop_and_defer_order() {
    let source = Path::new(env!("CARGO_TARGET_TMPDIR"))
        .join(format!("d033_discarded_pattern_{}.and", std::process::id()));
    std::fs::write(
        &source,
        r#"
struct Guard { name: String }

impl Drop for Guard {
    fn drop(mut self) { println("drop {self.name}") }
}

fn main() {
    const none: i64? = None
    if true { none is Some(_) }
    println("false test")
    Some(Guard { name: "direct".to_string() }) is Some(g);
    {
        defer { println("defer nested") }
        !(Some(Guard { name: "nested".to_string() }) is Some(h))
    }
    {
        const Some(g) = Some(Guard { name: "const".to_string() }) else { return }
        defer { println("defer {g.name}") }
    }
}
"#,
    )
    .unwrap();

    let out = stage0().args(["run", source.to_str().unwrap()]).output().unwrap();
    assert!(out.status.success(), "{}", String::from_utf8_lossy(&out.stderr));
    assert_eq!(
        String::from_utf8_lossy(&out.stdout),
        "false test\ndrop direct\ndrop nested\ndefer nested\ndefer const\ndrop const\n"
    );
    assert!(out.stderr.is_empty(), "{}", String::from_utf8_lossy(&out.stderr));
}

#[test]
fn discarded_tuple_projections_evaluate_indices_and_check_bounds() {
    let dir = Path::new(env!("CARGO_TARGET_TMPDIR"));
    let pid = std::process::id();
    for (name, body, expected) in [
        ("read", "(a[index()].0, 3)", "index\n"),
        ("alias", "ref a0 = a[index()].0; 5", "index\n"),
        ("mut", "consume(mut a[index()].0)", "index\nconsume\n"),
        ("borrow", "first(a[index()].0, xs)", "index\nfirst\n"),
        ("borrow_unit", "use_ref(a[index()].0)", "index\ncalled\n"),
        ("const_borrow_unit", "const r: ref U = a[index()].0; 5", "index\n"),
        ("unit_temporary", "([()][index()], later())", "index\nlater\n"),
        ("root_temporary", "(make_units()[index()], later())", "root\nindex\nlater\n"),
        (
            "unit_subslice",
            "const units = [(), ()]; const s = units[1..]; (s[index()], later())",
            "index\nlater\n",
        ),
        ("represented", "([1][index()], later())", "index\nlater\n"),
    ] {
        let expected_oob = if name == "root_temporary" { "root\nindex\n" } else { "index\n" };
        for (tail, semi) in [("implicit", ""), ("explicit", ";")] {
            for index in [0, 1] {
                let case = format!("{name}_{tail}_{index}");
                let source = dir.join(format!("discarded_tuple_{case}_{pid}.and"));
                let text = format!(
                    r#"
type U = ()
fn use_ref(x: ref U) -> i64 {{ println("called"); 7 }}
fn index() -> usize {{ println("index"); {index} }}
fn consume(mut x: ()) -> i64 {{ println("consume"); 1 }}
fn make_units() -> [(); 1] {{ println("root"); [()] }}
fn later() -> i64 {{ println("later"); 3 }}
fn first(x: (), xs: [i64; 1]) -> ref i64 {{ println("first"); xs[0] }}
fn main() {{
    var a = [((), 2)]
    const xs = [1]
    if true {{ {body}{semi} }}
}}
"#
                );
                std::fs::write(&source, text).unwrap();
                let out = stage0().arg("run").arg(&source).output().unwrap();
                let stderr = String::from_utf8_lossy(&out.stderr);
                let stdout = String::from_utf8_lossy(&out.stdout);
                if index == 0 {
                    assert!(out.status.success(), "{case}: {stderr}");
                    assert_eq!(stdout, expected, "{case}");
                    assert!(stderr.is_empty(), "{case}: {stderr}");
                } else {
                    assert_eq!(out.status.code(), Some(101), "{case}: {stderr}");
                    assert_eq!(stdout, expected_oob, "{case}");
                    assert!(stderr.contains("index out of bounds"), "{case}: {stderr}");
                }
            }
        }
    }
}

#[test]
fn discarded_tuple_projection_return_in_index_skips_later_operand() {
    let dir = Path::new(env!("CARGO_TARGET_TMPDIR"));
    let pid = std::process::id();
    for (tail, semi) in [("implicit", ""), ("explicit", ";")] {
        let case = format!("return_in_index_{tail}");
        let source = dir.join(format!("discarded_tuple_{case}_{pid}.and"));
        let text = format!(
            r#"
fn later() -> i64 {{ println("later"); 3 }}
fn main() {{
    if true {{ ([()][{{ println("index"); return }}], later()){semi} }}
}}
"#
        );
        std::fs::write(&source, text).unwrap();
        let out = stage0().arg("run").arg(&source).output().unwrap();
        let stderr = String::from_utf8_lossy(&out.stderr);
        assert!(out.status.success(), "{case}: {stderr}");
        assert_eq!(String::from_utf8_lossy(&out.stdout), "index\n", "{case}");
        assert!(stderr.is_empty(), "{case}: {stderr}");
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
    // A library package has no program, so there is no C to emit for it.
    run.retain(|p| !fixtures::library_package(p));
    let milestone = selected().milestone;
    for p in run.iter().filter(|p| headers(p).is_ok_and(|h| applies_at(&h, milestone))) {
        let a = selected_command().args(["emit-c", &rel(p)]).output().unwrap();
        let b = selected_at(p.parent().unwrap())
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

#[cfg(test)]
mod tests {
    use super::*;
    use fixtures::compiler::{resolve, Resolution};
    use std::ffi::{OsStr, OsString};

    fn ready(sel: Resolution) -> Selection {
        match sel {
            Resolution::Ready(sel) => sel,
            Resolution::SeedBuild => panic!("expected a ready selection"),
        }
    }

    fn assert_env(cmd: &Command, key: &str, want: &Path) {
        assert_eq!(env_value(cmd, key), Some(OsStr::new(want.as_os_str())), "{key}");
    }

    fn valid_exe() -> PathBuf {
        std::env::current_exe().unwrap()
    }

    #[test]
    fn no_overrides_builds_from_seed() {
        assert_eq!(resolve(None, None).unwrap(), Resolution::SeedBuild);
    }

    #[test]
    fn rust_selection_uses_stage0_milestone_and_cache() {
        let sel = ready(resolve(Some(OsString::from("rust")), None).unwrap());
        assert_eq!(sel.milestone, fixtures::MILESTONE);
        assert!(!sel.self_hosted);
        assert_eq!(sel.exe, PathBuf::from(env!("CARGO_BIN_EXE_andlang")));

        let cmd = command_for(&sel);
        assert_eq!(cmd.get_program(), OsStr::new(env!("CARGO_BIN_EXE_andlang")));
        assert_eq!(cmd.get_current_dir(), Some(repo_root().as_path()));
        assert_eq!(env_value(&cmd, "ANDLANG_STD_DIR"), None);
        assert_eq!(env_value(&cmd, "ANDLANG_RUNTIME_DIR"), None);
    }

    #[test]
    fn explicit_compiler_uses_self_hosted_milestone_and_separate_cache() {
        let exe = valid_exe();
        assert_ne!(exe, PathBuf::from(env!("CARGO_BIN_EXE_andlang")));
        let sel = ready(resolve(Some(exe.clone().into_os_string()), None).unwrap());
        assert_eq!(sel.milestone, fixtures::SELF_HOSTED);
        assert!(sel.self_hosted);
        assert_eq!(sel.exe, exe);

        let cmd = command_for(&sel);
        let root = repo_root();
        assert_eq!(cmd.get_program(), OsStr::new(exe.as_os_str()));
        assert_eq!(cmd.get_current_dir(), Some(root.as_path()));
        assert_env(&cmd, "ANDLANG_CACHE_DIR", &sel.cache);
        assert_env(&cmd, "ANDLANG_STD_DIR", &root.join("std"));
        assert_env(&cmd, "ANDLANG_RUNTIME_DIR", &root.join("runtime"));
    }

    #[test]
    fn stage1_is_used_when_no_explicit_compiler() {
        let exe = valid_exe();
        let sel = ready(resolve(None, Some(exe.clone().into_os_string())).unwrap());
        assert_eq!(sel.milestone, fixtures::SELF_HOSTED);
        assert!(sel.self_hosted);
        assert_eq!(sel.exe, exe);
    }

    #[test]
    fn explicit_compiler_beats_stage1() {
        let exe = valid_exe();
        let other = PathBuf::from("/tmp/no-such-andlang");
        assert!(resolve(Some(OsString::from("rust")), Some(other.clone().into_os_string())).is_ok());
        let sel = ready(resolve(Some(exe.clone().into_os_string()), Some(other.into_os_string())).unwrap());
        assert_eq!(sel.exe, exe);
        assert_eq!(sel.milestone, fixtures::SELF_HOSTED);
    }

    #[test]
    fn invalid_overrides_are_rejected() {
        let missing = repo_root().join("no-such-andlang");
        assert!(!missing.exists());
        for bad in [OsStr::new("relative/andlang"), OsStr::new(""), missing.as_os_str()] {
            assert!(resolve(Some(bad.to_os_string()), None).is_err(), "{bad:?}");
            assert!(resolve(None, Some(bad.to_os_string())).is_err(), "{bad:?}");
        }
        assert!(resolve(Some(OsString::from("/")), None).is_err());
        assert!(resolve(None, Some(OsString::from("rust"))).is_err());
    }

    #[cfg(unix)]
    #[test]
    fn non_executable_file_is_rejected() {
        use std::os::unix::fs::PermissionsExt;
        // An existing checked-in file with no execute bit. Nothing is
        // written or removed here, so a failed assertion cannot leave
        // a file behind in the checkout.
        let path = repo_root().join("README.md");
        assert!(path.is_file());
        assert_eq!(std::fs::metadata(&path).unwrap().permissions().mode() & 0o111, 0);
        assert!(resolve(Some(path.into_os_string()), None).is_err());
    }
}
