//! v0.1 porting checks ([`docs/roadmap/v0.1-mvp.md`]): each phase of the
//! self-hosted compiler in `compiler/`, built by stage0, must produce the
//! same dump as stage0's phase on every UTF-8 source file in the repository.

mod fixtures;

use std::path::{Path, PathBuf};
use std::process::Command;
use std::sync::OnceLock;

fn repo_root() -> PathBuf {
    Path::new(env!("CARGO_MANIFEST_DIR")).parent().unwrap().to_path_buf()
}

fn sources(dir: &Path, out: &mut Vec<PathBuf>) {
    let mut entries: Vec<_> = std::fs::read_dir(dir).unwrap().map(|e| e.unwrap().path()).collect();
    entries.sort();
    for p in entries {
        if p.is_dir() {
            sources(&p, out);
        } else if p.extension().is_some_and(|e| e == "and") {
            out.push(p);
        }
    }
}

/// The source files (relative path and text as the driver reads it: UTF-8,
/// without a byte order mark) of tests/, std/ and compiler/.
fn files() -> Vec<(String, String)> {
    let root = repo_root();
    let mut paths = Vec::new();
    for dir in ["tests", "std", "compiler"] {
        sources(&root.join(dir), &mut paths);
    }
    let files: Vec<(String, String)> = paths
        .iter()
        .filter_map(|p| {
            let rel = p.strip_prefix(&root).unwrap().to_string_lossy().into_owned();
            let text = String::from_utf8(std::fs::read(p).unwrap()).ok()?;
            let text = text.strip_prefix('\u{feff}').map(str::to_string).unwrap_or(text);
            Some((rel, text))
        })
        .collect();
    assert!(files.len() > 1000, "only {} source files found", files.len());
    files
}

/// The self-hosted compiler, built once by stage0 with `--release`.
fn compiler() -> &'static Path {
    static EXE: OnceLock<PathBuf> = OnceLock::new();
    EXE.get_or_init(|| fixtures::build_stage1("andlang-stage1"))
}

/// The self-hosted compiler built by itself (stage2): stage1's `build
/// --release compiler`, through its own driver and C compiler run.
fn stage2() -> &'static Path {
    static EXE: OnceLock<PathBuf> = OnceLock::new();
    EXE.get_or_init(|| {
        let dir = Path::new(env!("CARGO_TARGET_TMPDIR"));
        let exe = dir.join("andlang-stage2");
        let out = Command::new(compiler())
            .args(["build", "--release", "--error-format=short", "compiler", "-o"])
            .arg(&exe)
            .env("ANDLANG_CACHE_DIR", dir.join("andlang-stage1-cache"))
            .current_dir(repo_root())
            .output()
            .unwrap();
        assert!(
            out.status.success(),
            "stage1 building compiler/ failed: {}",
            String::from_utf8_lossy(&out.stderr)
        );
        exe
    })
}

/// Runs `compiler/ PHASE FILE...` on every source and compares its output
/// with `want`, stage0's dump of one file.
fn compare(phase: &str, want: impl Fn(&str) -> String) {
    compare_with(compiler(), phase, want);
}

/// `compare`, for the build `exe` of the self-hosted compiler.
fn compare_with(exe: &Path, phase: &str, want: impl Fn(&str) -> String) {
    let files = files();
    let output = Command::new(exe)
        .arg(phase)
        .args(files.iter().map(|(rel, _)| rel))
        .current_dir(repo_root())
        .output()
        .unwrap();
    assert!(output.status.code().is_some_and(|c| c <= 1), "{}", String::from_utf8_lossy(&output.stderr));
    let got = String::from_utf8(output.stdout).unwrap();
    let mut expected = String::new();
    for (rel, text) in &files {
        expected.push_str(&format!("== {rel}\n"));
        expected.push_str(&want(text));
    }
    if got != expected {
        let (g, w): (Vec<&str>, Vec<&str>) = (got.lines().collect(), expected.lines().collect());
        let at = g.iter().zip(&w).position(|(a, b)| a != b).unwrap_or(g.len().min(w.len()));
        let file = w[..at.min(w.len())].iter().rev().find(|l| l.starts_with("== ")).unwrap_or(&"?");
        panic!(
            "`{phase}` differs in {file} at line {at}:\n  stage0:   {}\n  compiler: {}",
            w.get(at).unwrap_or(&"<end>"),
            g.get(at).unwrap_or(&"<end>")
        );
    }
}

#[test]
fn lexer_matches_stage0() {
    compare("lex", |text| {
        let (tokens, diags) = stage0::lexer::lex(text);
        stage0::lexer::dump(&tokens, &diags)
    });
}

/// The package in `source` (a copy of `compiler/`) built by the compiler
/// under test with every contract checked, as `name` in the temporary dir.
fn build_with_contracts(source: &Path, name: &str) -> PathBuf {
    let dir = Path::new(env!("CARGO_TARGET_TMPDIR"));
    let exe = dir.join(name);
    let cache = dir.join(format!("{name}-cache"));
    let _ = std::fs::remove_dir_all(&cache);
    let out = fixtures::compiler::selected_command()
        .args(["build", "--contracts=all", "--error-format=short"])
        .arg(source)
        .arg("-o")
        .arg(&exe)
        .env("ANDLANG_CACHE_DIR", &cache)
        .current_dir(repo_root())
        .output()
        .unwrap();
    assert!(out.status.success(), "building {}: {}", source.display(), String::from_utf8_lossy(&out.stderr));
    exe
}

/// The first contracts in the compiler's own source (v0.2 gate 4,
/// `docs/roadmap/formal-plan.md` section 4): `Lexer.byte_is` and
/// `Lexer.bytes_at` state what they return, `bytes_at` through
/// `same_bytes`, a definition without its loop, and under the
/// precondition that keeps `i + p.len()` from overflowing. With every
/// contract checked, the compiler lexes every source as stage0 does, so
/// the clauses hold on each call the corpus makes, through the real
/// callers in `lex_strings.and`.
#[test]
fn lexer_contracts_hold_on_every_source() {
    let exe = build_with_contracts(&repo_root().join("compiler"), "andlang-contracts");
    compare_with(&exe, "lex", |text| {
        let (tokens, diags) = stage0::lexer::lex(text);
        stage0::lexer::dump(&tokens, &diags)
    });
}

/// The contract of `Lexer.bytes_at` says what the function returns, so a
/// body that returns something else fails it where it is called: with the
/// comparison starting at the second byte, lexing a raw string stops at
/// the postcondition. Built without contract checks, that body ends the
/// string early and reports an error (E0107) in the source being lexed,
/// which has none.
#[test]
fn a_wrong_lexer_body_fails_its_contract() {
    let dir = Path::new(env!("CARGO_TARGET_TMPDIR")).join("andlang-wrong-lexer");
    let _ = std::fs::remove_dir_all(&dir);
    std::fs::create_dir_all(dir.join("compiler/src")).unwrap();
    let from = repo_root().join("compiler");
    std::fs::copy(from.join("andlang.toml"), dir.join("compiler/andlang.toml")).unwrap();
    for entry in std::fs::read_dir(from.join("src")).unwrap() {
        let p = entry.unwrap().path();
        if p.extension().is_some_and(|e| e == "and") {
            std::fs::copy(&p, dir.join("compiler/src").join(p.file_name().unwrap())).unwrap();
        }
    }
    let lexer = dir.join("compiler/src/lexer.and");
    let text = std::fs::read_to_string(&lexer).unwrap();
    const RIGHT: &str = "for k in 0..p.len() {\n            if self.src.byte_at(i + k) != p.byte_at(k) {";
    assert_eq!(text.matches(RIGHT).count(), 1, "the loop of `bytes_at`");
    std::fs::write(&lexer, text.replace(RIGHT, &RIGHT.replace("0..p.len()", "1..p.len()"))).unwrap();
    let exe = build_with_contracts(&dir.join("compiler"), "andlang-wrong-lexer-exe");
    let program = dir.join("raw.and");
    std::fs::write(&program, "fn main() {\n    const a = r#\"x#\"#\n    println(a)\n}\n").unwrap();
    let out = Command::new(&exe).arg("lex").arg(&program).current_dir(repo_root()).output().unwrap();
    let stderr = String::from_utf8_lossy(&out.stderr);
    assert_eq!(out.status.code(), Some(101), "{stderr}");
    let expected = "panic: postcondition failed: result == (i + p.len() <= self.src.len() && \
                    same_bytes(self.src, i, p, 0))\n  in Lexer.bytes_at, at src/lexer.and:";
    assert!(stderr.starts_with(expected), "{stderr}");
}

#[test]
fn parser_matches_stage0() {
    // As `andlang parse`: a file with lexical errors is not parsed, and
    // only its errors are printed.
    compare("parse", |text| {
        let (tokens, diags) = stage0::lexer::lex(text);
        if diags.has_errors() {
            let dump = stage0::lexer::dump(&tokens, &diags);
            return dump.lines().filter(|l| l.starts_with("error ")).map(|l| format!("{l}\n")).collect();
        }
        let (file, diags) = stage0::parser::parse(tokens);
        stage0::parser::dump(&file, &diags)
    });
}

/// The programs among the fixtures: standalone `.and` files under
/// tests/run, tests/maturity and tests/compile_fail (not the files of a
/// package, which are modules of a program, not programs).
fn programs() -> Vec<PathBuf> {
    fn walk(dir: &Path, out: &mut Vec<PathBuf>) {
        // A package is one program; its modules are not.
        if dir.join("andlang.toml").is_file() {
            out.push(dir.to_owned());
            return;
        }
        let mut entries: Vec<_> = std::fs::read_dir(dir).unwrap().map(|e| e.unwrap().path()).collect();
        entries.sort();
        for p in entries {
            if p.is_dir() {
                walk(&p, out);
            } else if p.extension().is_some_and(|e| e == "and") {
                out.push(p);
            }
        }
    }
    let root = repo_root();
    let mut out = Vec::new();
    for dir in ["tests/run", "tests/maturity", "tests/compile_fail"] {
        walk(&root.join(dir), &mut out);
    }
    // Only where the language is the same for both compilers.
    out.retain(|p| {
        fixtures::headers(p).is_err()
            || fixtures::headers(p).is_ok_and(|h| {
                fixtures::applies_at(&h, fixtures::MILESTONE)
                    && fixtures::applies_at(&h, fixtures::SELF_HOSTED)
            })
    });
    out
}

/// Stage0's dump of a program (a file or a package directory) in `mode`,
/// if it compiles that far.
fn stage0_dump(path: &Path, mode: stage0::driver::CompileMode) -> Option<String> {
    use stage0::driver::{self, Timings};
    use stage0::package::{DependencyGraph, ModuleGraph};
    let config = stage0::cfg::Config::host(true);
    let mut timings = Timings::new(false);
    if path.is_dir() {
        let deps = DependencyGraph::load(path).ok()?;
        let name = deps.get(deps.root())?.manifest.package.name.clone();
        let graph = ModuleGraph::load_with_dependencies(&deps, "main", config).ok()?;
        return driver::compile_package(&graph, &name, mode, &mut timings).output;
    }
    let file = driver::load(&path.to_string_lossy()).ok()?;
    driver::compile_with_mode(&file, mode, config, &mut timings).output
}

/// What a self-hosted checker phase did with one program.
enum Outcome {
    Same,
    NotPorted,
    Differs(String),
}

/// Compares `compiler/ PHASE FILE` with stage0's dump at `depth`, for a
/// program stage0 gets that far with.
fn compare_checker(phase: &str, depth: stage0::ir::Depth, path: &Path) -> Option<Outcome> {
    let want = stage0_dump(path, stage0::driver::CompileMode::Ir(depth))?;
    let rel = path.strip_prefix(repo_root()).unwrap();
    let out = Command::new(compiler())
        .args([phase, "--error-format=short"])
        .arg(rel)
        .current_dir(repo_root())
        .output()
        .unwrap();
    if out.status.code() == Some(3) {
        return Some(Outcome::NotPorted);
    }
    let got = String::from_utf8_lossy(&out.stdout);
    if got == want {
        return Some(Outcome::Same);
    }
    let at = got.lines().zip(want.lines()).position(|(a, b)| a != b).unwrap_or(0);
    let line = |s: &str| s.lines().nth(at).unwrap_or("<end>").to_string();
    let detail = format!(
        "{}: line {at}\n  stage0:   {}\n  compiler: {}\n  {}",
        rel.display(),
        line(&want),
        line(&got),
        String::from_utf8_lossy(&out.stderr).lines().next().unwrap_or("")
    );
    Some(Outcome::Differs(detail))
}

/// Runs a checker phase on every program in parallel. Every program it
/// handles must match stage0 exactly; at most `max_not_ported` percent may
/// need something not yet ported (a limit lowered as the port proceeds).
fn compare_phase(phase: &str, depth: stage0::ir::Depth, max_not_ported: usize) {
    let _ = compiler();
    let programs = programs();
    let workers = std::thread::available_parallelism().map_or(1, |n| n.get());
    let next = std::sync::atomic::AtomicUsize::new(0);
    let results = std::sync::Mutex::new(Vec::new());
    std::thread::scope(|s| {
        for _ in 0..workers {
            s.spawn(|| loop {
                let i = next.fetch_add(1, std::sync::atomic::Ordering::Relaxed);
                let Some(p) = programs.get(i) else { break };
                if let Some(o) = compare_checker(phase, depth, p) {
                    results.lock().unwrap().push(o);
                }
            });
        }
    });
    let results = results.into_inner().unwrap();
    let same = results.iter().filter(|o| matches!(o, Outcome::Same)).count();
    let not_ported = results.iter().filter(|o| matches!(o, Outcome::NotPorted)).count();
    let differ: Vec<&String> =
        results.iter().filter_map(|o| if let Outcome::Differs(d) = o { Some(d) } else { None }).collect();
    eprintln!("{phase}: {same} identical, {not_ported} not yet ported, {} different", differ.len());
    assert!(differ.is_empty(), "{}", differ.iter().map(|d| d.as_str()).collect::<Vec<_>>().join("\n"));
    assert!(same > 1000, "only {same} programs compared");
    assert!(
        not_ported * 100 <= results.len() * max_not_ported,
        "{not_ported} of {} programs not yet ported",
        results.len()
    );
}

/// The self-hosted checker's type tables (`andlang types`: collected
/// declarations, generic parameters and bounds, resolved fields and
/// variants, and the instances they need) are identical to stage0's, for
/// every program.
#[test]
fn types_match_stage0() {
    compare_phase("types", stage0::ir::Depth::Types, 0);
}

/// The declarations (`andlang decls`: the type tables after impls and
/// signatures, then every function as declared) are identical to stage0's,
/// for every program.
#[test]
fn decls_match_stage0() {
    compare_phase("decls", stage0::ir::Depth::Declarations, 0);
}

/// The functions of a program's IR dump, each with its locals and body.
fn ir_functions(dump: &str) -> Vec<String> {
    let mut out: Vec<String> = Vec::new();
    let mut open = false;
    for line in dump.lines() {
        if line.starts_with("  fn ") {
            out.push(format!("{line}\n"));
            open = true;
        } else if open && line.starts_with("    ") {
            let f = out.last_mut().unwrap();
            f.push_str(line);
            f.push('\n');
        } else {
            open = false;
        }
    }
    out
}

/// The phases whose whole dump the self-hosted compiler reproduces: the
/// command and stage0's mode.
const IR: (&str, stage0::driver::CompileMode) =
    ("ir", stage0::driver::CompileMode::Ir(stage0::ir::Depth::Bodies));
const FLOW: (&str, stage0::driver::CompileMode) = ("flow", stage0::driver::CompileMode::Flow);
const CHECK: (&str, stage0::driver::CompileMode) = ("check", stage0::driver::CompileMode::Check);
const EMIT_C: (&str, stage0::driver::CompileMode) = ("emit-c", stage0::driver::CompileMode::EmitC);

/// Runs `f` on every program, on all cores, keeping its results.
fn par_map<R: Send>(programs: &[PathBuf], f: impl Fn(&Path) -> Option<R> + Sync) -> Vec<R> {
    par_map_items(programs, |p| f(p))
}

/// Runs `f` on every item, on all cores, keeping its results.
fn par_map_items<T: Sync, R: Send>(items: &[T], f: impl Fn(&T) -> Option<R> + Sync) -> Vec<R> {
    let workers = std::thread::available_parallelism().map_or(1, |n| n.get());
    let next = std::sync::atomic::AtomicUsize::new(0);
    let results = std::sync::Mutex::new(Vec::new());
    std::thread::scope(|s| {
        for _ in 0..workers {
            s.spawn(|| loop {
                let i = next.fetch_add(1, std::sync::atomic::Ordering::Relaxed);
                let Some(item) = items.get(i) else { break };
                if let Some(r) = f(item) {
                    results.lock().unwrap().push(r);
                }
            });
        }
    });
    results.into_inner().unwrap()
}

/// The C functions a translation unit defines for the program (after the
/// runtime): its functions, drop functions, closures, thunks and `main`.
fn c_definitions(c: &str) -> usize {
    let program = c.find("static const char AND_FILE[]").map_or("", |i| &c[i..]);
    program.lines().filter(|l| l.ends_with(") {") && !l.starts_with(' ') && !l.starts_with("struct ")).count()
}

/// Compares `compiler/ PHASE FILE` with stage0's whole dump of that phase
/// (type tables, statics and every function's IR) for a program stage0
/// accepts. Returns the number of functions, or the first difference.
fn compare_program(
    path: &Path,
    (phase, mode): (&str, stage0::driver::CompileMode),
) -> Option<Result<usize, String>> {
    let want = stage0_dump(path, mode)?;
    let rel = path.strip_prefix(repo_root()).unwrap();
    let out = Command::new(compiler())
        .args([phase, "--error-format=short"])
        .arg(rel)
        .current_dir(repo_root())
        .output()
        .unwrap();
    let got = String::from_utf8_lossy(&out.stdout);
    if out.status.code() != Some(0) {
        return Some(Err(format!(
            "{}: status {:?}: {}",
            rel.display(),
            out.status.code(),
            String::from_utf8_lossy(&out.stderr)
        )));
    }
    if got != want {
        let line = want
            .lines()
            .zip(got.lines())
            .position(|(w, g)| w != g)
            .unwrap_or(want.lines().count().min(got.lines().count()));
        let (w, g) = (want.lines().nth(line).unwrap_or("<end>"), got.lines().nth(line).unwrap_or("<end>"));
        return Some(Err(format!("{}: line {}\n  stage0:   {w}\n  compiler: {g}", rel.display(), line + 1)));
    }
    Some(Ok(if phase == "emit-c" { c_definitions(&want) } else { ir_functions(&want).len() }))
}

/// The checker ([`docs/roadmap/v0.1-mvp.md`], Bodies): for every program
/// stage0 accepts, and for the self-hosted compiler itself, the
/// self-hosted `ir` command prints exactly stage0's dump.
#[test]
fn ir_matches_stage0() {
    whole_dumps_match(IR, 1357);
}

/// Move checking ([`docs/roadmap/v0.1-mvp.md`], Moves): for every program
/// stage0's move checking accepts, and for the self-hosted compiler, the
/// self-hosted `flow` command prints exactly stage0's dump, with the same
/// reads marked as moves and the same temporaries.
#[test]
fn flow_matches_stage0() {
    whole_dumps_match(FLOW, 1331);
}

/// Every program stage0 accepts in `phase`, and the compiler itself, has
/// stage0's whole dump; `count` is how many there are.
fn whole_dumps_match(phase: (&str, stage0::driver::CompileMode), count: usize) {
    let _ = compiler();
    let mut programs = programs();
    programs.push(repo_root().join("compiler"));
    let results = par_map(&programs, |p| compare_program(p, phase));
    let same = results.iter().filter(|r| r.is_ok()).count();
    let fns: usize = results.iter().filter_map(|r| r.as_ref().ok()).sum();
    let differ: Vec<&String> = results.iter().filter_map(|r| r.as_ref().err()).collect();
    eprintln!("{}: {same} programs ({fns} functions) identical, {} different", phase.0, differ.len());
    assert!(differ.is_empty(), "{}", differ.iter().map(|d| d.as_str()).collect::<Vec<_>>().join("\n"));
    assert_eq!(same, count, "programs compared");
}

/// Stage0's diagnostics for a program it rejects, as `andlang ir
/// --error-format=short` prints them (files named by their path relative
/// to the repository, package files from the package root).
fn stage0_rejection(path: &Path, mode: stage0::driver::CompileMode) -> Option<String> {
    use stage0::diag::Format;
    use stage0::driver::{self, Timings};
    use stage0::package::{DependencyGraph, ModuleGraph};
    let config = stage0::cfg::Config::host(true);
    let mut timings = Timings::new(false);
    if path.is_dir() {
        let deps = match DependencyGraph::load(path) {
            Ok(d) => d,
            // A dependency cycle (E0304) renders as the driver prints it.
            Err(e) => return e.code().map(|_| format!("{e}\n")),
        };
        let name = deps.get(deps.root())?.manifest.package.name.clone();
        let graph = ModuleGraph::load_with_dependencies(&deps, "main", config).ok()?;
        let c = driver::compile_package(&graph, &name, mode, &mut timings);
        return (c.output.is_none() && c.diags.has_errors()).then(|| c.render_diagnostics(Format::Short));
    }
    let loaded = driver::load(&path.to_string_lossy()).ok()?;
    let rel = path.strip_prefix(repo_root()).unwrap().to_string_lossy().into_owned();
    let file = stage0::source::SourceFile::new(rel, loaded.text);
    let c = driver::compile_with_mode(&file, mode, config, &mut timings);
    (c.output.is_none() && c.diags.has_errors()).then(|| c.render_diagnostics(&file, Format::Short))
}

/// The self-hosted compiler's diagnostics for a program stage0 rejects:
/// None if stage0 accepts it, NotPorted if the port stops at a form or
/// error it does not handle yet (exit status 3).
fn compare_rejection(path: &Path, (phase, mode): (&str, stage0::driver::CompileMode)) -> Option<Outcome> {
    let want = stage0_rejection(path, mode)?;
    let rel = path.strip_prefix(repo_root()).unwrap();
    let out = Command::new(compiler())
        .args([phase, "--error-format=short"])
        .arg(rel)
        .current_dir(repo_root())
        .output()
        .unwrap();
    if out.status.code() == Some(3) {
        return Some(Outcome::NotPorted);
    }
    let got = String::from_utf8_lossy(&out.stderr);
    if out.status.code() == Some(1) && got == want {
        return Some(Outcome::Same);
    }
    Some(Outcome::Differs(format!(
        "{}:\n  stage0:\n{want}  compiler (status {:?}):\n{got}",
        rel.display(),
        out.status.code()
    )))
}

/// For the programs stage0 rejects, the diagnostics the self-hosted
/// compiler reports are stage0's, in its short format, unless it stops at
/// something not yet ported.
#[test]
fn diagnostics_match_stage0() {
    rejections_match(IR, 204);
}

/// The programs stage0 rejects by the end of move checking: those the
/// checker rejects, and the use of moved or unassigned values and the
/// moves out of borrows, statics and indexed places it then finds.
#[test]
fn flow_diagnostics_match_stage0() {
    rejections_match(FLOW, 226);
}

/// Diagnostics parity ([`docs/roadmap/v0.1-mvp.md`], criterion 3): every
/// program stage0's `check` rejects, by the end of the borrow check
/// (including the paths it plans through `defer` cleanup, statements that
/// may exit and branching members), gets the same diagnostics.
#[test]
fn check_diagnostics_match_stage0() {
    rejections_match(CHECK, 917);
}

/// Building runs the same checks: `emit-c` rejects every program stage0's
/// rejects, with its diagnostics.
#[test]
fn emit_c_diagnostics_match_stage0() {
    rejections_match(EMIT_C, 917);
}

/// Whether stage0's `check` accepts a program: no errors after the
/// borrow check (its `check` has no output).
fn stage0_accepts(path: &Path) -> bool {
    use stage0::driver::{self, CompileMode, Timings};
    use stage0::package::{DependencyGraph, ModuleGraph};
    let config = stage0::cfg::Config::host(true);
    let mut timings = Timings::new(false);
    if path.is_dir() {
        let Ok(deps) = DependencyGraph::load(path) else { return false };
        let Some(name) = deps.get(deps.root()).map(|p| p.manifest.package.name.clone()) else { return false };
        let Ok(graph) = ModuleGraph::load_with_dependencies(&deps, "main", config) else { return false };
        return !driver::compile_package(&graph, &name, CompileMode::Check, &mut timings).diags.has_errors();
    }
    let Ok(file) = driver::load(&path.to_string_lossy()) else { return false };
    !driver::compile_with_mode(&file, CompileMode::Check, config, &mut timings).diags.has_errors()
}

/// The other half of diagnostics parity: every program stage0's `check`
/// accepts, and the self-hosted compiler itself, is accepted.
#[test]
fn check_accepts_as_stage0() {
    let _ = compiler();
    let mut programs = programs();
    programs.push(repo_root().join("compiler"));
    let results = par_map(&programs, |p| {
        if !stage0_accepts(p) {
            return None;
        }
        let rel = p.strip_prefix(repo_root()).unwrap();
        let out = Command::new(compiler())
            .args(["check", "--error-format=short"])
            .arg(rel)
            .current_dir(repo_root())
            .output()
            .unwrap();
        Some(match out.status.code() {
            Some(0) if out.stdout.is_empty() && out.stderr.is_empty() => Outcome::Same,
            Some(3) => Outcome::NotPorted,
            status => Outcome::Differs(format!(
                "{}: status {status:?}: {}",
                rel.display(),
                String::from_utf8_lossy(&out.stderr)
            )),
        })
    });
    let same = results.iter().filter(|o| matches!(o, Outcome::Same)).count();
    let not_ported = results.iter().filter(|o| matches!(o, Outcome::NotPorted)).count();
    let differ: Vec<&String> =
        results.iter().filter_map(|o| if let Outcome::Differs(d) = o { Some(d) } else { None }).collect();
    eprintln!("check: {same} programs accepted, {not_ported} not yet ported, {} rejected", differ.len());
    assert!(differ.is_empty(), "{}", differ.iter().map(|d| d.as_str()).collect::<Vec<_>>().join("\n"));
    assert_eq!((same, not_ported), (633, 0), "programs accepted, and not yet ported");
}

/// Every program stage0 rejects in `phase` gets its diagnostics; at least
/// `at_least` are identical (none differ).
fn rejections_match(phase: (&str, stage0::driver::CompileMode), at_least: usize) {
    let _ = compiler();
    let results = par_map(&programs(), |p| compare_rejection(p, phase));
    let same = results.iter().filter(|o| matches!(o, Outcome::Same)).count();
    let not_ported = results.iter().filter(|o| matches!(o, Outcome::NotPorted)).count();
    let differ: Vec<&String> =
        results.iter().filter_map(|o| if let Outcome::Differs(d) = o { Some(d) } else { None }).collect();
    eprintln!(
        "{} diagnostics: {same} identical, {not_ported} not yet ported, {} different",
        phase.0,
        differ.len()
    );
    assert!(differ.is_empty(), "{}", differ.iter().map(|d| d.as_str()).collect::<Vec<_>>().join("\n"));
    assert!(same >= at_least, "only {same} programs' diagnostics identical (at least {at_least} expected)");
}

/// C emission ([`docs/roadmap/v0.1-mvp.md`], C): for every program stage0
/// compiles to C, and for the self-hosted compiler, the self-hosted
/// `emit-c` prints exactly stage0's translation unit.
#[test]
fn c_matches_stage0() {
    whole_dumps_match(EMIT_C, 633);
}

/// The fixed point ([`docs/roadmap/v0.1-mvp.md`], criterion 1): the
/// self-hosted compiler (stage1, built by stage0) compiles itself to C
/// identical to stage0's; that C, compiled (stage2), compiles the compiler
/// to the same C again, so every later stage is the same program.
#[test]
fn self_hosted_c_is_a_fixed_point() {
    let root = repo_root();
    let emit = |exe: &Path| {
        let out = Command::new(exe).args(["emit-c", "compiler"]).current_dir(&root).output().unwrap();
        assert!(out.status.success(), "{}", String::from_utf8_lossy(&out.stderr));
        String::from_utf8(out.stdout).unwrap()
    };
    let c1 = emit(compiler());
    let want = stage0_dump(&root.join("compiler"), stage0::driver::CompileMode::EmitC).unwrap();
    assert!(c1 == want, "the self-hosted compiler's C for itself differs from stage0's");
    assert!(emit(stage2()) == c1, "stage2's C differs from stage1's");
}

/// Conformance ([`docs/roadmap/v0.1-mvp.md`], criterion 2): stage2 runs
/// every run and maturity fixture with the output, error output and exit
/// status its headers expect, as stage0 does in `conformance.rs`. Each is
/// built as separately compiled units (`ANDLANG_SPLIT_FUNCTIONS=0`), so
/// every call between units, shared runtime state and unit-local string,
/// drop function and closure is exercised; every eighth is also built as
/// one unit, which is stage0's C exactly (`c_matches_stage0`). The
/// fixtures that use `andlang test` run that command.
#[test]
fn stage2_passes_the_run_fixtures() {
    let root = fixtures::root();
    let mut programs = Vec::new();
    for kind in ["run", "maturity"] {
        fixtures::collect(&root.join("tests").join(kind), &mut programs);
    }
    let cache = Path::new(env!("CARGO_TARGET_TMPDIR")).join("andlang-stage2-cache");
    let modes: Vec<(usize, &str)> = (0..programs.len())
        .flat_map(|i| {
            let one = (i % 8 == 0).then_some((i, "100000"));
            std::iter::once((i, "0")).chain(one)
        })
        .collect();
    let results = par_map_items(&modes, |&(i, split)| {
        let p = &programs[i];
        let h = fixtures::headers(p).ok()?;
        if !fixtures::applies(&h) {
            return None;
        }
        let mut c = Command::new(stage2());
        c.current_dir(&root).env("ANDLANG_CACHE_DIR", &cache).env("ANDLANG_SPLIT_FUNCTIONS", split);
        let units = if split == "0" { "as units" } else { "as one unit" };
        let r = fixtures::check_run(c, p, &h).map_err(|e| format!("{} ({units}): {e}", fixtures::rel(p)));
        Some((split == "0", r))
    });
    let passed = results.iter().filter(|(split, r)| *split && r.is_ok()).count();
    let failed: Vec<&String> = results.iter().filter_map(|(_, r)| r.as_ref().err()).collect();
    eprintln!("stage2: {passed} run fixtures passed as units, {} builds failed", failed.len());
    assert!(failed.is_empty(), "{}", failed.iter().map(|d| d.as_str()).collect::<Vec<_>>().join("\n"));
    assert_eq!(passed, 631, "run fixtures");
    let objects = std::fs::read_dir(cache.join("objects")).unwrap();
    let units = objects.filter(|e| e.as_ref().unwrap().path().extension().is_some_and(|x| x == "o")).count();
    assert!(units > 536, "only {units} units compiled: the programs were not split");
}

/// The C compilers on this machine that differ from one another: `cc`,
/// and `gcc` and `clang` when they are different compilers (on macOS all
/// three are Clang).
fn distinct_c_compilers() -> Vec<String> {
    let mut seen: Vec<Vec<u8>> = Vec::new();
    let mut out = Vec::new();
    for cc in ["cc", "gcc", "clang"] {
        let Ok(v) = Command::new(cc).arg("--version").output() else { continue };
        if v.status.success() && !seen.contains(&v.stdout) {
            seen.push(v.stdout);
            out.push(cc.to_string());
        }
    }
    out
}

/// No Rust after bootstrap, and diverse double-compiling
/// ([`docs/roadmap/v0.1-mvp.md`], criteria 4 and 7): `bootstrap/andlang.c`,
/// compiled by each distinct C compiler here (GCC and Clang on Linux),
/// compiles `compiler/` to C, that C compiled by the same C compiler is a
/// compiler of the current source, and its C for the compiler is exactly
/// stage0's. So the Rust chain and each C chain agree. The file may be
/// older than the source; it must still build a current compiler.
#[test]
fn bootstrap_c_builds_the_compiler() {
    let root = repo_root();
    let dir = Path::new(env!("CARGO_TARGET_TMPDIR"));
    let want = stage0_dump(&root.join("compiler"), stage0::driver::CompileMode::EmitC).unwrap();
    let compilers = distinct_c_compilers();
    assert!(!compilers.is_empty(), "no C compiler");
    // Diverse double-compiling needs two C compilers (Linux CI: GCC and Clang).
    if cfg!(target_os = "linux") {
        assert!(compilers.len() >= 2, "only {compilers:?}: diverse double-compiling needs GCC and Clang");
    }
    for cc in &compilers {
        let build = |c: &Path, exe: &Path| {
            let status = Command::new(cc)
                .args(["-std=c11", "-fno-strict-aliasing", "-fwrapv", "-ffp-contract=off", "-w", "-O0", "-o"])
                .arg(exe)
                .arg(c)
                .arg("-lm")
                .status()
                .unwrap();
            assert!(status.success(), "{cc} failed on {}", c.display());
        };
        // Seed invocations pin the new root paths (seed defaults: old `stage0/`).
        let emit = |exe: &Path, c: &Path, seed: bool| {
            let mut cmd = Command::new(exe);
            cmd.args(["emit-c", "compiler", "-o"]).arg(c).current_dir(&root);
            if seed {
                cmd.env("ANDLANG_STD_DIR", root.join("std")).env("ANDLANG_RUNTIME_DIR", root.join("runtime"));
            }
            let out = cmd.output().unwrap();
            assert!(out.status.success(), "{}: {}", exe.display(), String::from_utf8_lossy(&out.stderr));
        };
        let (b0, b1) =
            (dir.join(format!("andlang-bootstrap0-{cc}")), dir.join(format!("andlang-bootstrap1-{cc}")));
        let (c0, c1) =
            (dir.join(format!("andlang-bootstrap0-{cc}.c")), dir.join(format!("andlang-bootstrap1-{cc}.c")));
        build(&root.join("bootstrap/andlang.c"), &b0);
        emit(&b0, &c0, true);
        build(&c0, &b1);
        emit(&b1, &c1, false);
        assert!(
            std::fs::read(&c1).unwrap() == want.as_bytes(),
            "the compiler built from bootstrap/andlang.c by {cc} emits different C"
        );
    }
    eprintln!("bootstrap: built with {}", compilers.join(", "));
}

/// Copies a package's sources (`andlang.toml` and the `.and` files) from
/// `from` to `to`; build caches and other files are left behind.
fn copy_sources(from: &Path, to: &Path) {
    std::fs::create_dir_all(to).unwrap();
    for e in std::fs::read_dir(from).unwrap() {
        let p = e.unwrap().path();
        let dest = to.join(p.file_name().unwrap());
        if p.is_dir() {
            if p.file_name().is_some_and(|n| n != ".andlang-cache") {
                copy_sources(&p, &dest);
            }
        } else if p.extension().is_some_and(|x| x == "and")
            || p.file_name().is_some_and(|n| n == "andlang.toml")
        {
            std::fs::copy(&p, &dest).unwrap();
        }
    }
}

/// Deterministic output ([`docs/roadmap/v0.1-mvp.md`], criterion 6):
/// stage2 compiles the compiler, from a copy in another directory, and
/// every run and maturity fixture, from its own directory, with other
/// environment variables and another hash seed, to the same C as from the
/// repository root, and the C names no absolute path. For a library
/// package that is its test program, the only one it has.
#[test]
fn stage2_c_is_deterministic() {
    let root = repo_root();
    let elsewhere = Path::new(env!("CARGO_TARGET_TMPDIR")).join("andlang-elsewhere");
    let _ = std::fs::remove_dir_all(&elsewhere);
    copy_sources(&root.join("compiler"), &elsewhere.join("compiler"));
    let emit = |dir: &Path, file: &Path, moved: bool| {
        let mut c = fixtures::emit_c(stage2(), dir, file);
        if moved {
            c.env("ANDLANG_STD_DIR", root.join("std"))
                .env("ANDLANG_RUNTIME_DIR", root.join("runtime"))
                .env("ANDLANG_HASH_SEED", "different")
                .env("LC_ALL", "C")
                .env("TZ", "Pacific/Kiritimati")
                .env("HOME", &elsewhere);
        }
        let out = c.output().unwrap();
        assert!(out.status.success(), "{}: {}", file.display(), String::from_utf8_lossy(&out.stderr));
        out.stdout
    };
    let (a, b) = (emit(&root, Path::new("compiler"), false), emit(&elsewhere, Path::new("compiler"), true));
    assert!(a == b, "the compiler's C differs when compiled from another directory");
    let mut programs = Vec::new();
    for kind in ["run", "maturity"] {
        fixtures::collect(&root.join("tests").join(kind), &mut programs);
    }
    let differ = par_map(&programs, |p| {
        let rel = p.strip_prefix(&root).unwrap();
        let a = emit(&root, rel, false);
        let b = emit(p.parent().unwrap(), Path::new(p.file_name().unwrap()), true);
        let absolute = String::from_utf8_lossy(&a).contains(&*root.to_string_lossy());
        (a != b || absolute).then(|| rel.display().to_string())
    });
    assert!(differ.is_empty(), "C differs between directories or names an absolute path: {differ:?}");
    let text = String::from_utf8_lossy(&a);
    assert!(!text.contains(&*root.to_string_lossy()), "the compiler's C names an absolute path");
}

/// Separate compilation ([`docs/roadmap/v0.1-mvp.md`], criterion 5):
/// stage2 builds the compiler, which has more functions than
/// `SPLIT_FUNCTIONS` in `compiler/src/emit_split.and`, as separately
/// compiled units. After one function body changes, a rebuild compiles
/// exactly one new unit, and the compiler it links still compiles the
/// compiler to stage0's C.
#[test]
fn stage2_rebuilds_one_unit_after_a_body_edit() {
    let root = repo_root();
    let dir = Path::new(env!("CARGO_TARGET_TMPDIR")).join("andlang-body-edit");
    let _ = std::fs::remove_dir_all(&dir);
    copy_sources(&root.join("compiler"), &dir.join("compiler"));
    let cache = dir.join("cache");
    let build = || {
        let out = Command::new(stage2())
            .args(["build", "--release", "--error-format=short", "compiler", "-o", "andc"])
            .current_dir(&dir)
            .env("ANDLANG_CACHE_DIR", &cache)
            .env("ANDLANG_STD_DIR", root.join("std"))
            .env("ANDLANG_RUNTIME_DIR", root.join("runtime"))
            .output()
            .unwrap();
        assert!(out.status.success(), "{}", String::from_utf8_lossy(&out.stderr));
        let objects = std::fs::read_dir(cache.join("objects")).unwrap();
        objects.filter(|e| e.as_ref().unwrap().path().extension().is_some_and(|x| x == "o")).count()
    };
    let before = build();
    assert!(before > 1, "the compiler was built as one unit");
    let file = dir.join("compiler/src/driver.and");
    let text = std::fs::read_to_string(&file).unwrap();
    let edited = text.replacen("cannot create cache directory", "cannot create the cache directory", 1);
    assert!(edited != text, "the edited text is not in driver.and");
    std::fs::write(&file, edited).unwrap();
    assert_eq!(build(), before + 1, "a body edit compiled other than one unit");
    let c = Command::new(dir.join("andc")).args(["emit-c", "compiler"]).current_dir(&root).output().unwrap();
    let want = stage0_dump(&root.join("compiler"), stage0::driver::CompileMode::EmitC).unwrap();
    assert!(c.status.success() && c.stdout == want.as_bytes(), "the rebuilt compiler emits different C");
    let _ = std::fs::remove_dir_all(&dir);
}

/// `andlang test` ([items.test]): for every fixture that uses it, the
/// self-hosted compiler's harness, runner and diagnostics give stage0's
/// output and exit status, with the same filter argument.
#[test]
fn test_command_matches_stage0() {
    let root = fixtures::root();
    let mut programs = Vec::new();
    for kind in ["run", "compile_fail"] {
        fixtures::collect(&root.join("tests").join(kind), &mut programs);
    }
    let dir = Path::new(env!("CARGO_TARGET_TMPDIR"));
    let results = par_map(&programs, |p| {
        let h = fixtures::headers(p).ok()?;
        if !h.test_command {
            return None;
        }
        let run = |exe: &Path, cache: &str| {
            Command::new(exe)
                .args(["test", "--error-format=short", &fixtures::rel(p)])
                .args(&h.args)
                .env("ANDLANG_CACHE_DIR", dir.join(cache))
                .current_dir(&root)
                .output()
                .unwrap()
        };
        let (want, got) =
            (run(Path::new(env!("CARGO_BIN_EXE_andlang")), "test-s0"), run(compiler(), "test-s1"));
        let same =
            (want.status.code(), &want.stdout, &want.stderr) == (got.status.code(), &got.stdout, &got.stderr);
        Some(if same { Ok(()) } else { Err(format!("{}: {want:?}\n{got:?}", fixtures::rel(p))) })
    });
    let differ: Vec<&String> = results.iter().filter_map(|r| r.as_ref().err()).collect();
    assert!(differ.is_empty(), "{}", differ.iter().map(|d| d.as_str()).collect::<Vec<_>>().join("\n"));
    assert_eq!(results.len(), 11, "fixtures that use `andlang test`");
}

/// `andlang fmt` ([`docs/design/tooling.md`], "The formatter"): each
/// `tests/fmt/NAME.in.and` becomes `NAME.out.and`, which is canonical
/// already (`--check` passes), and a file that does not parse is refused
/// (status 1) and left as it was.
#[test]
fn fmt_matches_its_fixtures() {
    let dir = Path::new(env!("CARGO_TARGET_TMPDIR")).join("fmt-fixtures");
    let _ = std::fs::remove_dir_all(&dir);
    std::fs::create_dir_all(&dir).unwrap();
    let fixtures = repo_root().join("tests/fmt");
    let mut names: Vec<String> = std::fs::read_dir(&fixtures)
        .unwrap()
        .filter_map(|e| e.unwrap().file_name().to_str()?.strip_suffix(".in.and").map(str::to_string))
        .collect();
    names.sort();
    assert!(names.len() >= 4, "formatter fixtures: {names:?}");
    let fmt = |args: &[&Path]| Command::new(compiler()).arg("fmt").args(args).output().unwrap();
    for name in &names {
        let work = dir.join(format!("{name}.and"));
        std::fs::copy(fixtures.join(format!("{name}.in.and")), &work).unwrap();
        let out = fmt(&[&work]);
        assert_eq!(out.status.code(), Some(0), "{name}: {}", String::from_utf8_lossy(&out.stderr));
        let want = std::fs::read_to_string(fixtures.join(format!("{name}.out.and"))).unwrap();
        assert_eq!(std::fs::read_to_string(&work).unwrap(), want, "{name}");
        let check = Command::new(compiler()).args(["fmt", "--check"]).arg(&work).output().unwrap();
        assert_eq!(check.status.code(), Some(0), "{name}.out.and is not canonical");
    }
    let broken = dir.join("broken.and");
    let text = "fn main() {\n    const x = 1 +\n}\n";
    std::fs::write(&broken, text).unwrap();
    let out = fmt(&[&broken]);
    assert_eq!(out.status.code(), Some(1));
    assert_eq!(std::fs::read_to_string(&broken).unwrap(), text);
}

/// The self-hosted compiler's own source is in the canonical style.
#[test]
fn compiler_source_is_formatted() {
    let src = repo_root().join("compiler/src");
    let mut files: Vec<PathBuf> = std::fs::read_dir(&src)
        .unwrap()
        .map(|e| e.unwrap().path())
        .filter(|p| p.extension().is_some_and(|e| e == "and"))
        .collect();
    files.sort();
    let out = Command::new(compiler()).args(["fmt", "--check"]).args(&files).output().unwrap();
    let stdout = String::from_utf8_lossy(&out.stdout);
    assert_eq!(out.status.code(), Some(0), "not formatted (run `andlang fmt` on them):\n{stdout}");
}

/// The fixtures of what the self-hosted compiler's milestone changed from
/// stage0's (`// since:` it, or `// until:` an earlier one): the
/// self-hosted compiler passes those for its milestone, as stage0 passes
/// its own in the conformance harness.
#[test]
fn self_hosted_milestone_fixtures() {
    let root = fixtures::root();
    let mut tests = Vec::new();
    for kind in ["run", "maturity", "compile_fail", "check"] {
        let mut paths = Vec::new();
        fixtures::collect(&root.join("tests").join(kind), &mut paths);
        tests.extend(paths.into_iter().map(|p| (p, kind)));
    }
    let cache = Path::new(env!("CARGO_TARGET_TMPDIR")).join("andlang-milestone-cache");
    let results = par_map_items(&tests, |(p, kind)| {
        let h = fixtures::headers(p).ok()?;
        let (old, new) = (fixtures::applies(&h), fixtures::applies_at(&h, fixtures::SELF_HOSTED));
        if !new || old {
            return Some((old, Ok(())));
        }
        let mut c = Command::new(compiler());
        c.current_dir(&root).env("ANDLANG_CACHE_DIR", &cache);
        let r = match *kind {
            "run" | "maturity" => fixtures::check_run(c, p, &h),
            "compile_fail" => fixtures::check_diagnostics(c, p, &h, 1),
            _ => fixtures::check_diagnostics(c, p, &h, 0),
        };
        Some((false, r.map_err(|e| format!("{}: {e}", fixtures::rel(p)))))
    });
    let new: Vec<&Result<(), String>> = results.iter().filter(|(old, _)| !old).map(|(_, r)| r).collect();
    let failed: Vec<&String> = new.iter().filter_map(|r| r.as_ref().err()).collect();
    eprintln!(
        "{} milestone fixtures: {} passed, {} failed",
        fixtures::SELF_HOSTED,
        new.len() - failed.len(),
        failed.len()
    );
    assert!(failed.is_empty(), "{}", failed.iter().map(|d| d.as_str()).collect::<Vec<_>>().join("\n"));
    assert_eq!(new.len(), 22, "fixtures run");
}
