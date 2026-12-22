//! Gate 6 formatter verification: `andlang fmt` round-trips the whole
//! corpus. The formatter already proves, in `compiler/src/fmt.and`
//! (`same_program`), that its output parses to the same tree with the
//! same comments in order before it writes anything, so this test does
//! not re-derive that. It requires refusal-free formatting of scratch
//! copies, byte-for-byte idempotence, and a clean `fmt --check`.
//! `tests/compile_fail` is split by batched `lex` and `parse` error
//! headers: lexical and syntax failures must be refused with the precise
//! reason and their bytes left unchanged; files that lex and parse must
//! format and be idempotent.

mod fixtures;

use std::collections::HashMap;
use std::path::{Path, PathBuf};
use std::process::{Command, Output};
use std::sync::OnceLock;

/// Bounded batch size for `fmt`/`lex`/`parse` invocations.
const BATCH: usize = 64;

fn compiler() -> &'static Path {
    static EXE: OnceLock<PathBuf> = OnceLock::new();
    EXE.get_or_init(|| fixtures::build_stage1("andlang-fmt-corpus-stage1"))
}

/// Corpus roots: the fixture trees, the standard library (at the repo
/// root after the Gate 7 move, otherwise `stage0/std`), the compiler's
/// own source, and the tracked `tools` sources.
fn roots(root: &Path) -> Vec<PathBuf> {
    let std = if root.join("std").is_dir() { root.join("std") } else { root.join("stage0/std") };
    ["tests/run", "tests/check", "tests/maturity", "tests/lib", "tests/fmt", "compiler/src", "tools"]
        .into_iter()
        .map(|d| root.join(d))
        .chain([std])
        .collect()
}

/// Every `.and` file under `dir`, recursively, package directories
/// included.
fn collect(dir: &Path, out: &mut Vec<PathBuf>) {
    let mut entries: Vec<_> = std::fs::read_dir(dir).unwrap().map(|e| e.unwrap().path()).collect();
    entries.sort();
    for p in entries {
        if p.is_dir() {
            collect(&p, out);
        } else if p.extension().is_some_and(|e| e == "and") {
            out.push(p);
        }
    }
}

/// Copies `src` under `dest_root`, keeping its path relative to `root`.
fn copy_preserving(src: &Path, root: &Path, dest_root: &Path) -> PathBuf {
    let dest = dest_root.join(src.strip_prefix(root).unwrap());
    std::fs::create_dir_all(dest.parent().unwrap()).unwrap();
    std::fs::copy(src, &dest).unwrap();
    dest
}

fn run(exe: &Path, args: &[PathBuf]) -> Output {
    Command::new(exe).args(args.iter().map(|a| a.as_os_str())).output().unwrap()
}

/// `--language-version=v0.2` for a v0.2 file, nothing for a v0.1 one.
fn version_arg(v02: bool) -> Option<PathBuf> {
    v02.then(|| PathBuf::from("--language-version=v0.2"))
}

fn fmt_args(paths: &[PathBuf], v02: bool) -> Vec<PathBuf> {
    let mut args = vec![PathBuf::from("fmt")];
    if let Some(a) = version_arg(v02) {
        args.push(a);
    }
    args.extend(paths.iter().cloned());
    args
}

/// Formats `paths` once, all in the same version. Returns the refusals by
/// path; any stderr line that is not an
/// `andlang fmt: PATH is not formatted: REASON` refusal, any stdout, or a
/// status other than 0 (no refusals) / 1 (some) is a failure.
fn fmt_batch(
    exe: &Path,
    paths: &[PathBuf],
    v02: bool,
    failures: &mut Vec<String>,
) -> HashMap<PathBuf, String> {
    let out = run(exe, &fmt_args(paths, v02));
    let mut refusals = HashMap::new();
    for line in String::from_utf8_lossy(&out.stderr).lines() {
        if line.is_empty() {
            continue;
        }
        match line.strip_prefix("andlang fmt: ").and_then(|r| r.rsplit_once(" is not formatted: ")) {
            Some((path, reason)) => {
                refusals.insert(PathBuf::from(path), reason.to_string());
            }
            None => failures.push(format!("unexpected fmt stderr: {line}")),
        }
    }
    if !out.stdout.is_empty() {
        failures.push(format!("fmt printed to stdout: {}", String::from_utf8_lossy(&out.stdout)));
    }
    let code = out.status.code().unwrap_or(-1);
    let want = if refusals.is_empty() { 0 } else { 1 };
    if code != want {
        failures.push(format!("fmt exited {code}, expected {want} ({} refusals)", refusals.len()));
    }
    refusals
}

fn check_batch(exe: &Path, paths: &[PathBuf], v02: bool, failures: &mut Vec<String>) {
    let mut args = vec![PathBuf::from("fmt")];
    if let Some(a) = version_arg(v02) {
        args.push(a);
    }
    args.push(PathBuf::from("--check"));
    args.extend(paths.iter().cloned());
    let out = run(exe, &args);
    if out.status.code() != Some(0) || !out.stdout.is_empty() || !out.stderr.is_empty() {
        failures.push(format!(
            "fmt --check on {} files: exit {:?}, stdout {}, stderr {}",
            paths.len(),
            out.status.code(),
            String::from_utf8_lossy(&out.stdout),
            String::from_utf8_lossy(&out.stderr)
        ));
    }
}

/// Formatting `paths` again must be refusal-free, change no bytes, and
/// leave `fmt --check` clean.
fn assert_idempotent(exe: &Path, paths: &[PathBuf], v02: bool, failures: &mut Vec<String>) {
    let before: Vec<Vec<u8>> = paths.iter().map(|p| std::fs::read(p).unwrap()).collect();
    for p in fmt_batch(exe, paths, v02, failures).keys() {
        failures.push(format!("{}: fmt refused on re-format", p.display()));
    }
    for (p, want) in paths.iter().zip(&before) {
        if &std::fs::read(p).unwrap() != want {
            failures.push(format!("{}: formatting is not idempotent", p.display()));
        }
    }
    check_batch(exe, paths, v02, failures);
}

/// Runs `exe PHASE PATH...` once and splits its stdout on the
/// `== PATH` headers the driver prints for a batch (a single path gets
/// no header). Returns the exit code and one section per input.
fn phase_sections(
    exe: &Path,
    phase: &str,
    paths: &[PathBuf],
    v02: bool,
    failures: &mut Vec<String>,
) -> (i32, Vec<(PathBuf, String)>) {
    let mut args = vec![PathBuf::from(phase)];
    if let Some(a) = version_arg(v02) {
        args.push(a);
    }
    args.extend(paths.iter().cloned());
    let out = run(exe, &args);
    let code = out.status.code().unwrap_or(-1);
    if !matches!(code, 0 | 1) || !out.stderr.is_empty() {
        failures.push(format!("{phase} exited {code} with stderr {}", String::from_utf8_lossy(&out.stderr)));
    }
    let mut sections: Vec<(PathBuf, String)> =
        if paths.len() == 1 { vec![(paths[0].clone(), String::new())] } else { Vec::new() };
    for line in String::from_utf8_lossy(&out.stdout).lines() {
        if let Some(name) = line.strip_prefix("== ") {
            sections.push((PathBuf::from(name), String::new()));
        } else if let Some((_, text)) = sections.last_mut() {
            text.push_str(line);
            text.push('\n');
        } else {
            failures.push(format!("{phase} output before the first header: {line}"));
        }
    }
    if sections.len() != paths.len() || !sections.iter().map(|(p, _)| p).eq(paths.iter()) {
        failures.push(format!(
            "{phase}: {} sections for {} paths, out of order",
            sections.len(),
            paths.len()
        ));
    }
    (code, sections)
}

fn first_error(section: &str) -> Option<String> {
    section.lines().find_map(|l| {
        l.strip_prefix("error ")
            .and_then(|rest| rest.split(' ').next())
            .filter(|c| c.starts_with('E'))
            .map(str::to_string)
    })
}

/// First `error E...` code per path from batched `phase` runs, each
/// batch in one version (the caller groups by version first).
fn phase_errors(
    exe: &Path,
    phase: &str,
    paths: &[PathBuf],
    v02: bool,
    failures: &mut Vec<String>,
) -> HashMap<PathBuf, String> {
    let mut errors = HashMap::new();
    for batch in paths.chunks(BATCH) {
        let (code, sections) = phase_sections(exe, phase, batch, v02, failures);
        let any = sections.iter().any(|(_, t)| first_error(t).is_some());
        if (code == 1) != any {
            failures.push(format!("{phase} exited {code} on a batch with errors={any}"));
        }
        for (p, t) in sections {
            if let Some(e) = first_error(&t) {
                errors.insert(p, e);
            }
        }
    }
    errors
}

/// Groups `paths` by effective version, as `(v0.1, v0.2)` batches.
/// The driver takes one `--language-version` per invocation, so a
/// batch must never mix the two.
fn by_version(paths: &[PathBuf]) -> (Vec<PathBuf>, Vec<PathBuf>) {
    let (mut v01, mut v02) = (Vec::new(), Vec::new());
    for p in paths {
        if fixtures::is_v02(p) {
            v02.push(p.clone());
        } else {
            v01.push(p.clone());
        }
    }
    (v01, v02)
}

/// Formats a group of scratch copies once, then re-formats them for
/// idempotence, both in one version.
fn format_group(
    exe: &Path,
    group: &[PathBuf],
    root: &Path,
    tmp: &Path,
    v02: bool,
    failures: &mut Vec<String>,
) {
    let dest = tmp.join(if v02 { "valid-v02" } else { "valid" });
    let copies: Vec<PathBuf> = group.iter().map(|p| copy_preserving(p, root, &dest)).collect();
    for batch in copies.chunks(BATCH) {
        for p in fmt_batch(exe, batch, v02, failures).keys() {
            failures.push(format!("{}: fmt refused a corpus file", p.display()));
        }
    }
    for batch in copies.chunks(BATCH) {
        assert_idempotent(exe, batch, v02, failures);
    }
}

/// lex/parse errors of `group` in one version, as path -> first code.
fn phase_errors_for(
    exe: &Path,
    phase: &str,
    group: &[PathBuf],
    v02: bool,
    failures: &mut Vec<String>,
) -> HashMap<PathBuf, String> {
    phase_errors(exe, phase, group, v02, failures)
}

#[test]
fn fmt_round_trips_the_corpus() {
    let exe = compiler();
    let root = fixtures::root();
    let tmp = Path::new(env!("CARGO_TARGET_TMPDIR")).join("fmt-corpus");
    let _ = std::fs::remove_dir_all(&tmp);
    std::fs::create_dir_all(&tmp).unwrap();
    let mut failures: Vec<String> = Vec::new();

    // The corpus the formatter must accept: refusal-free, then
    // idempotent, on scratch copies only.
    let mut valid: Vec<PathBuf> = Vec::new();
    for r in roots(&root) {
        assert!(r.is_dir(), "corpus root missing: {}", r.display());
        let before = valid.len();
        collect(&r, &mut valid);
        assert!(valid.len() > before, "corpus root empty: {}", r.display());
    }
    valid.sort();
    valid.dedup();
    // The v0.1 and v0.2 groups go through the same loops, each with its
    // own selector, so a v0.1 file is never carried along by a v0.2
    // batch or vice versa.
    let (v01, v02_group) = by_version(&valid);
    format_group(exe, &v01, &root, &tmp, false, &mut failures);
    format_group(exe, &v02_group, &root, &tmp, true, &mut failures);

    // tests/compile_fail, split by lex/parse error headers only.
    let cf_root = root.join("tests/compile_fail");
    assert!(cf_root.is_dir(), "missing: {}", cf_root.display());
    let mut compile_fail: Vec<PathBuf> = Vec::new();
    collect(&cf_root, &mut compile_fail);
    compile_fail.sort();
    assert!(!compile_fail.is_empty(), "tests/compile_fail is empty");
    // lex/parse and fmt alike are version-grouped, as above.
    let (v01, v02_group) = by_version(&compile_fail);
    let mut lex_errors = HashMap::new();
    let mut parse_errors = HashMap::new();
    for (group, v02) in [(v01, false), (v02_group, true)] {
        lex_errors.extend(phase_errors_for(exe, "lex", &group, v02, &mut failures));
        parse_errors.extend(phase_errors_for(exe, "parse", &group, v02, &mut failures));
    }
    let mut accepted: Vec<(PathBuf, bool)> = Vec::new();
    let (v01, v02_group) = by_version(&compile_fail);
    for (group, v02) in [(v01, false), (v02_group, true)] {
        for batch in group.chunks(BATCH) {
            let copies: Vec<_> = batch.iter().map(|p| copy_preserving(p, &root, &tmp)).collect();
            let mut refusals = fmt_batch(exe, &copies, v02, &mut failures);
            for (src, copy) in batch.iter().zip(copies) {
                let want = if lex_errors.contains_key(src) {
                    Some("it has lexical errors")
                } else if parse_errors.contains_key(src) {
                    Some("it has syntax errors")
                } else {
                    None
                };
                let got = refusals.remove(&copy);
                assert_eq!(got.as_deref(), want, "{}: fmt refusal", src.display());
                if want.is_some() {
                    assert!(
                        std::fs::read(src).unwrap() == std::fs::read(copy).unwrap(),
                        "{}: fmt changed a refused file",
                        src.display()
                    );
                } else {
                    accepted.push((copy, v02));
                }
            }
            assert!(refusals.is_empty(), "unexpected refusals: {refusals:?}");
        }
    }
    let refused = compile_fail.len() - accepted.len();
    let (lexical, syntax) = (lex_errors.len(), refused - lex_errors.len());
    assert!(lexical > 0 && syntax > 0 && !accepted.is_empty());
    // `accepted` carries the version each copy was formatted under, so
    // its re-format goes through the same selector.
    for v02 in [false, true] {
        let group: Vec<PathBuf> =
            accepted.iter().filter(|(_, v)| *v == v02).map(|(p, _)| p.clone()).collect();
        for batch in group.chunks(BATCH) {
            assert_idempotent(exe, batch, v02, &mut failures);
        }
    }

    eprintln!(
        "fmt corpus: {} valid, {} compile_fail ({} lexical, {} syntax, {} refused, {} round-tripped)",
        valid.len(),
        compile_fail.len(),
        lexical,
        syntax,
        refused,
        accepted.len()
    );
    assert!(failures.is_empty(), "{} formatter failures:\n{}", failures.len(), failures.join("\n"));
}
