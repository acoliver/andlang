//! The reference interpreter against the compiled programs
//! (`docs/design/executable-core.md`, v0.2 gate 2, [sem.diff]): the
//! self-hosted compiler's `interp` and `run` on every run fixture.

mod fixtures;

use std::path::{Path, PathBuf};
use std::process::Command;
use std::sync::OnceLock;
use std::time::Duration;

/// How long the interpreter may run one fixture before the harness stops
/// it. The fixtures it finishes take under a second each; this is for a
/// program it cannot finish at all, which would otherwise hang the test.
const INTERP_LIMIT: Duration = Duration::from_secs(30);

/// The self-hosted compiler, built once by stage0 with `--release`.
fn compiler() -> &'static Path {
    static EXE: OnceLock<PathBuf> = OnceLock::new();
    EXE.get_or_init(|| fixtures::build_stage1("andlang-stage1-interp"))
}

/// Runs `f` on every program, on all cores, keeping its results.
fn par_map<R: Send>(programs: &[PathBuf], f: impl Fn(&Path) -> Option<R> + Sync) -> Vec<R> {
    let workers = std::thread::available_parallelism().map_or(1, |n| n.get());
    let next = std::sync::atomic::AtomicUsize::new(0);
    let results = std::sync::Mutex::new(Vec::new());
    std::thread::scope(|s| {
        for _ in 0..workers {
            s.spawn(|| loop {
                let i = next.fetch_add(1, std::sync::atomic::Ordering::Relaxed);
                let Some(p) = programs.get(i) else { break };
                if let Some(r) = f(p) {
                    results.lock().unwrap().push(r);
                }
            });
        }
    });
    results.into_inner().unwrap()
}

/// What the reference interpreter did with one run fixture.
enum Interpreted {
    /// Same output and status as the compiled program and the fixture.
    Same,
    /// Refused with "not yet ported" (status 3) before running anything.
    Pending,
    /// Still running at `INTERP_LIMIT` and stopped: no result to compare.
    TimedOut(String),
    Differs(String),
}

/// Runs a run fixture with `interp` and, unless the interpreter refuses
/// it, compiled with `run`: both must give the fixture's output and status,
/// and exactly the same bytes as each other ([sem.diff]).
fn interpret_fixture(p: &Path, cache: &Path) -> Option<Interpreted> {
    let h = fixtures::headers(p).unwrap_or_else(|e| panic!("{}: {e}", fixtures::rel(p)));
    if !fixtures::applies_at(&h, fixtures::SELF_HOSTED) {
        return None;
    }
    if h.test_command {
        // `andlang test --interp` is a later slice.
        return Some(Interpreted::Pending);
    }
    let command = || {
        let mut c = Command::new(compiler());
        c.current_dir(fixtures::root()).env("ANDLANG_CACHE_DIR", cache);
        c
    };
    let interp = match fixtures::observe_within(command(), "interp", p, &h, INTERP_LIMIT) {
        Ok(Some(o)) => o,
        Ok(None) => return Some(Interpreted::TimedOut(fixtures::rel(p))),
        Err(e) => return Some(Interpreted::Differs(format!("{}: {e}", fixtures::rel(p)))),
    };
    if interp.status.code() == Some(3) && interp.stderr.starts_with(b"not yet ported: ") {
        return Some(Interpreted::Pending);
    }
    let rel = fixtures::rel(p);
    if let Err(e) = fixtures::check_output(&interp, &h) {
        return Some(Interpreted::Differs(format!("{rel} (interpreted): {e}")));
    }
    let run = match fixtures::observe(command(), "run", p, &h) {
        Ok(o) => o,
        Err(e) => return Some(Interpreted::Differs(format!("{rel}: {e}"))),
    };
    if (run.status.code(), &run.stdout, &run.stderr) != (interp.status.code(), &interp.stdout, &interp.stderr)
    {
        return Some(Interpreted::Differs(format!(
            "{rel}: compiled {:?} {} {}, interpreted {:?} {} {}",
            run.status.code(),
            fixtures::show(&run.stdout),
            fixtures::show(&run.stderr),
            interp.status.code(),
            fixtures::show(&interp.stdout),
            fixtures::show(&interp.stderr)
        )));
    }
    Some(Interpreted::Same)
}

/// The run fixtures the interpreter starts and cannot finish within
/// `INTERP_LIMIT`: neither identical nor refused, and listed by name so
/// that the set cannot grow unnoticed. `std/map_set.and` fills a map with
/// 100000 entries and removes 50000 of them, each removal rebuilding the
/// table. Measured on copies of it with fewer entries, the interpreter
/// agreed with the compiled program and took 0.7, 4.1 and 32 seconds for
/// 500, 1000 and 2000 entries, where the compiled program took under half
/// a second for each.
const TOO_SLOW: [&str; 1] = ["tests/run/std/map_set.and"];

/// The executable core, so far (`docs/design/executable-core.md`, v0.2
/// gate 2): every run fixture the interpreter does not refuse as not yet
/// ported, and finishes, gives exactly the compiled program's output and
/// status. The count only grows as the lowering and interpreter cover
/// more forms.
#[test]
fn interpreter_matches_compiled_run_fixtures() {
    let root = fixtures::root();
    let mut programs = Vec::new();
    fixtures::collect(&root.join("tests").join("run"), &mut programs);
    let cache = Path::new(env!("CARGO_TARGET_TMPDIR")).join("andlang-interp-cache");
    let results = par_map(&programs, |p| interpret_fixture(p, &cache));
    let same = results.iter().filter(|r| matches!(r, Interpreted::Same)).count();
    let pending = results.iter().filter(|r| matches!(r, Interpreted::Pending)).count();
    let differ: Vec<&String> =
        results.iter().filter_map(|r| if let Interpreted::Differs(d) = r { Some(d) } else { None }).collect();
    let mut slow: Vec<&str> = results
        .iter()
        .filter_map(|r| if let Interpreted::TimedOut(f) = r { Some(f.as_str()) } else { None })
        .collect();
    slow.sort_unstable();
    eprintln!(
        "interp: {same} run fixtures identical, {pending} not yet interpreted, {} stopped as too slow, {} different",
        slow.len(),
        differ.len()
    );
    assert!(differ.is_empty(), "{}", differ.iter().map(|d| d.as_str()).collect::<Vec<_>>().join("\n"));
    assert_eq!(slow, TOO_SLOW, "run fixtures the interpreter did not finish");
    assert_eq!(same + pending + slow.len(), 535, "applicable run fixtures");
    assert_eq!(same, 508, "run fixtures identical when interpreted");
}

/// Contracts are checked at the level the program is built with (2 all,
/// 1 safety, 0 none; `--release` defaults to safety): the interpreter
/// and the compiled program agree at each level on the contract fixtures
/// the interpreter runs.
#[test]
fn contract_levels_match_compiled() {
    let levels: &[&[&str]] = &[&["--release"], &["--contracts=safety"], &["--contracts=none"]];
    assert_eq!(builds_match("contract", levels), 24, "contract fixture runs compared");
}

/// Only a debug build reports the heap allocations still live at exit:
/// the interpreter and a release build agree on the box fixtures.
#[test]
fn release_builds_match_compiled() {
    assert_eq!(builds_match("box", &[&["--release"]]), 5, "release box fixture runs compared");
}

/// Compares the fixtures in `tests/run/{dir}` the interpreter runs,
/// interpreted and compiled, with each set of flags; the runs compared.
fn builds_match(dir: &str, levels: &[&[&str]]) -> usize {
    let root = fixtures::root();
    let mut programs = Vec::new();
    fixtures::collect(&root.join("tests").join("run").join(dir), &mut programs);
    let cache = Path::new(env!("CARGO_TARGET_TMPDIR")).join(format!("andlang-interp-{dir}-cache"));
    let compared = par_map(&programs, |p| {
        let rel = fixtures::rel(p);
        let observe = |command: &str, flags: &[&str]| {
            Command::new(compiler())
                .current_dir(fixtures::root())
                .env("ANDLANG_CACHE_DIR", &cache)
                .arg(command)
                .args(flags)
                .args(["--error-format=short", rel.as_str()])
                .output()
                .unwrap_or_else(|e| panic!("{rel}: {e}"))
        };
        let mut n = 0;
        for flags in levels {
            let interp = observe("interp", flags);
            if interp.status.code() == Some(3) && interp.stderr.starts_with(b"not yet ported: ") {
                return None;
            }
            let run = observe("run", flags);
            assert_eq!(
                (run.status.code(), fixtures::show(&run.stdout), fixtures::show(&run.stderr)),
                (interp.status.code(), fixtures::show(&interp.stdout), fixtures::show(&interp.stderr)),
                "{rel} with {flags:?}: compiled, interpreted"
            );
            n += 1;
        }
        Some(n)
    });
    compared.iter().sum()
}
