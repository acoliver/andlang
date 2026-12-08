//! The v0.09 compile-speed criterion: stage0 compiles the whole test suite
//! (every fixture under tests/, through the front end and C generation, as
//! `andlang check` and `emit-c` do, without invoking the C compiler) in
//! under 10 seconds. Fixtures are independent, so they are compiled in
//! parallel on all available cores, as a build would.
//!
//! The limit applies to an optimized compiler: run with
//! `cargo test --release --test compile_speed` (CI does). A debug build
//! skips the test, which would only slow the debug suite down.

mod fixtures;

use stage0::cfg::Config;
use stage0::driver::{self, CompileMode, Timings};
use stage0::package::{DependencyGraph, ModuleGraph};
use std::path::{Path, PathBuf};
use std::sync::atomic::{AtomicUsize, Ordering};
use std::time::{Duration, Instant};

const LIMIT: Duration = Duration::from_secs(10);

fn repo_root() -> PathBuf {
    Path::new(env!("CARGO_MANIFEST_DIR")).parent().unwrap().to_path_buf()
}

/// The fixtures under `dir`: `.and` files, and package directories (whose
/// own files are not separate fixtures), as the conformance test finds them.
fn collect(dir: &Path, out: &mut Vec<PathBuf>) {
    if dir.join("andlang.toml").is_file() {
        out.push(dir.to_owned());
        return;
    }
    let Ok(entries) = std::fs::read_dir(dir) else { return };
    let mut entries: Vec<_> = entries.flatten().map(|e| e.path()).collect();
    entries.sort();
    for p in entries {
        if p.is_dir() {
            collect(&p, out);
        } else if p.extension().is_some_and(|e| e == "and")
            && fixtures::headers(&p).is_ok_and(|h| fixtures::applies(&h))
        {
            out.push(p);
        }
    }
}

/// Compiles one fixture as the CLI would; returns whether it compiled
/// without errors.
fn compile(path: &Path, mode: CompileMode) -> bool {
    let mut config = Config::host(true);
    // `// command: test` fixtures are compiled by `andlang test`.
    config.test = std::fs::read_to_string(path)
        .is_ok_and(|text| text.lines().map_while(|l| l.strip_prefix("// ")).any(|l| l == "command: test"));
    let mut timings = Timings::new(false);
    if path.is_dir() {
        // A library package ([pkg.manifest]) is compiled from `src/lib.and`,
        // where its headers are, and has no `main` unless it is tested.
        config.library_package = fixtures::library_package(path);
        config.test = fixtures::headers(path).is_ok_and(|h| h.test_command);
        let entry = if config.library_package { "lib" } else { "main" };
        let Ok(deps) = DependencyGraph::load(path) else { return false };
        let name = deps.get(deps.root()).expect("loaded root").manifest.package.name.clone();
        let Ok(graph) = ModuleGraph::load_with_dependencies(&deps, entry, config) else { return false };
        return !driver::compile_package(&graph, &name, mode, &mut timings).diags.has_errors();
    }
    match driver::load(&path.to_string_lossy()) {
        Ok(file) => !driver::compile_with_mode(&file, mode, config, &mut timings).diags.has_errors(),
        Err(_) => false,
    }
}

#[test]
fn stage0_compiles_the_test_suite_in_under_ten_seconds() {
    if cfg!(debug_assertions) {
        eprintln!("skipped in a debug build: run `cargo test --release --test compile_speed`");
        return;
    }
    let root = repo_root();
    // Each fixture, how it is compiled, and whether it should compile.
    let mut jobs: Vec<(PathBuf, CompileMode, bool)> = Vec::new();
    for (kind, mode, ok) in [
        ("run", CompileMode::EmitC, true),
        ("maturity", CompileMode::EmitC, true),
        ("compile_fail", CompileMode::Check, false),
        ("check", CompileMode::Check, true),
    ] {
        let mut paths = Vec::new();
        collect(&root.join("tests").join(kind), &mut paths);
        jobs.extend(paths.into_iter().map(|p| (p, mode, ok)));
    }
    assert!(jobs.len() > 1000, "only {} fixtures found", jobs.len());

    // Relative paths in fixtures (`args:`, data files) do not matter here:
    // nothing is run.
    let workers = std::thread::available_parallelism().map_or(1, |n| n.get());
    let next = AtomicUsize::new(0);
    let wrong = std::sync::Mutex::new(Vec::new());
    let start = Instant::now();
    std::thread::scope(|s| {
        for _ in 0..workers {
            s.spawn(|| loop {
                let i = next.fetch_add(1, Ordering::Relaxed);
                let Some((path, mode, ok)) = jobs.get(i) else { break };
                if compile(path, *mode) != *ok {
                    wrong.lock().unwrap().push(path.display().to_string());
                }
            });
        }
    });
    let elapsed = start.elapsed();
    eprintln!("compiled {} fixtures in {:.2} s on {workers} threads", jobs.len(), elapsed.as_secs_f64());
    // The conformance test checks the diagnostics; this only confirms that
    // the fixtures were really compiled.
    let wrong = wrong.into_inner().unwrap();
    assert!(wrong.is_empty(), "unexpected result for:\n{}", wrong.join("\n"));
    assert!(elapsed < LIMIT, "compiling the test suite took {:.2} s", elapsed.as_secs_f64());
}
