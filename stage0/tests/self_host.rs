//! v0.1 porting checks ([`docs/roadmap/v0.1-mvp.md`]): each phase of the
//! self-hosted compiler in `compiler/`, built by stage0, must produce the
//! same dump as stage0's phase on every UTF-8 source file in the repository.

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
    for dir in ["tests", "stage0/std", "compiler"] {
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
    EXE.get_or_init(|| {
        let exe = Path::new(env!("CARGO_TARGET_TMPDIR")).join("andlang-stage1");
        let status = Command::new(env!("CARGO_BIN_EXE_andlang"))
            .args(["build", "--release", "compiler", "-o"])
            .arg(&exe)
            .current_dir(repo_root())
            .status()
            .unwrap();
        assert!(status.success(), "building compiler/ failed");
        exe
    })
}

/// Runs `compiler/ PHASE FILE...` on every source and compares its output
/// with `want`, stage0's dump of one file.
fn compare(phase: &str, want: impl Fn(&str) -> String) {
    let files = files();
    let output = Command::new(compiler())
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
    let out = Command::new(compiler()).arg(phase).arg(rel).current_dir(repo_root()).output().unwrap();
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

/// Compares `compiler/ PHASE FILE` with stage0's whole dump of that phase
/// (type tables, statics and every function's IR) for a program stage0
/// accepts. Returns the number of functions, or the first difference.
fn compare_program(
    path: &Path,
    (phase, mode): (&str, stage0::driver::CompileMode),
) -> Option<Result<usize, String>> {
    let want = stage0_dump(path, mode)?;
    let rel = path.strip_prefix(repo_root()).unwrap();
    let out = Command::new(compiler()).arg(phase).arg(rel).current_dir(repo_root()).output().unwrap();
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
    Some(Ok(ir_functions(&want).len()))
}

/// The checker ([`docs/roadmap/v0.1-mvp.md`], Bodies): for every program
/// stage0 accepts, and for the self-hosted compiler itself, the
/// self-hosted `ir` command prints exactly stage0's dump.
#[test]
fn ir_matches_stage0() {
    whole_dumps_match(IR, 1227);
}

/// Move checking ([`docs/roadmap/v0.1-mvp.md`], Moves): for every program
/// stage0's move checking accepts, and for the self-hosted compiler, the
/// self-hosted `flow` command prints exactly stage0's dump, with the same
/// reads marked as moves and the same temporaries.
#[test]
fn flow_matches_stage0() {
    whole_dumps_match(FLOW, 1209);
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
    let out = Command::new(compiler()).arg(phase).arg(rel).current_dir(repo_root()).output().unwrap();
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
    rejections_match(IR, 190);
}

/// The programs stage0 rejects by the end of move checking: those the
/// checker rejects, and the use of moved or unassigned values and the
/// moves out of borrows, statics and indexed places it then finds.
#[test]
fn flow_diagnostics_match_stage0() {
    rejections_match(FLOW, 208);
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

/// The declarations stage0's C starts with after the runtime (`emit` in
/// `emit_c/program.rs`): the file name and the caller's location, the
/// string constants and a blank line, the type definitions (and a blank
/// line if there are any), then the statics and a blank line.
fn c_head(c: &str) -> &str {
    let start = c.find("static const char AND_FILE[] = ").expect("the C head");
    let rest = &c[start..];
    let lines: Vec<&str> = rest.split_inclusive('\n').collect();
    let mut n = 2;
    while lines[n].starts_with("static const and_str and_str_") {
        n += 1;
    }
    n += 1;
    let types = n;
    let type_line =
        |l: &str| l.starts_with("typedef ") || l.starts_with("struct ") || l.starts_with([' ', '}']);
    while type_line(lines[n]) {
        n += 1;
    }
    if n > types {
        n += 1;
    }
    while lines[n].starts_with("static const ") {
        n += 1;
    }
    n += 1;
    &rest[..lines[..n].iter().map(|l| l.len()).sum::<usize>()]
}

/// Compares `compiler/ emit-c FILE`, which prints the C head and stops
/// (status 3) before the function bodies, with stage0's head.
fn compare_c_head(path: &Path) -> Option<Result<(), String>> {
    let want = stage0_dump(path, stage0::driver::CompileMode::EmitC)?;
    let want = c_head(&want);
    let rel = path.strip_prefix(repo_root()).unwrap();
    let out = Command::new(compiler()).arg("emit-c").arg(rel).current_dir(repo_root()).output().unwrap();
    let got = String::from_utf8_lossy(&out.stdout);
    if out.status.code() != Some(3) || got != want {
        let line = want.lines().zip(got.lines()).position(|(w, g)| w != g).unwrap_or(0);
        let (w, g) = (want.lines().nth(line).unwrap_or("<end>"), got.lines().nth(line).unwrap_or("<end>"));
        let status = out.status.code();
        return Some(Err(format!(
            "{}: status {status:?}, line {}\n  stage0:   {w}\n  compiler: {g}",
            rel.display(),
            line + 1
        )));
    }
    Some(Ok(()))
}

/// C emission, so far ([`docs/roadmap/v0.1-mvp.md`], C): for every
/// program stage0 compiles to C, and for the self-hosted compiler, the
/// self-hosted `emit-c` prints stage0's string constants, type
/// definitions and statics: the names, numbering and layout of every C
/// type the functions will use.
#[test]
fn c_heads_match_stage0() {
    let _ = compiler();
    let mut programs = programs();
    programs.push(repo_root().join("compiler"));
    let results = par_map(&programs, compare_c_head);
    let same = results.iter().filter(|r| r.is_ok()).count();
    let differ: Vec<&String> = results.iter().filter_map(|r| r.as_ref().err()).collect();
    eprintln!("emit-c heads: {same} identical, {} different", differ.len());
    assert!(differ.is_empty(), "{}", differ.iter().map(|d| d.as_str()).collect::<Vec<_>>().join("\n"));
    assert_eq!(same, 526, "programs compared");
}
