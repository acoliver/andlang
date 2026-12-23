//! The fixtures under `tests/` and how a compiler is checked against their
//! headers (format: docs/evals/conformance.md): shared by the conformance
//! harness (stage0) and the self-hosting tests (the self-hosted compiler).
#![allow(dead_code)]

pub mod compiler;

use std::io::{Read, Write};
use std::path::{Path, PathBuf};
use std::process::{Child, Command, Output, Stdio};
use std::time::{Duration, Instant};

/// The milestone in progress. Its fixtures run too: a fixture is committed
/// with the feature it tests, so one that is "not yet due" would only go
/// unchecked. Later milestones' fixtures are skipped.
pub const MILESTONE: &str = "v0.09";

/// The milestone the self-hosted compiler implements. Where the language
/// changed after stage0's milestone, a fixture of the old behaviour has
/// `// until:` and one of the new `// since:` this milestone; the
/// self-hosting tests compare the two compilers only on fixtures that
/// apply to both.
pub const SELF_HOSTED: &str = "v0.2";

/// The repository root.
pub fn root() -> PathBuf {
    Path::new(env!("CARGO_MANIFEST_DIR")).parent().unwrap().to_path_buf()
}

/// The fixtures under `dir`: files, and package directories as one each.
pub fn collect(dir: &Path, out: &mut Vec<PathBuf>) {
    // A package is one test program. Its imported files are not standalone tests.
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
        } else if p.extension().is_some_and(|e| e == "and") {
            out.push(p);
        }
    }
}

#[derive(Default, Debug)]
pub struct Headers {
    pub spec: Vec<String>,
    pub since: Option<String>,
    /// The last milestone whose behaviour the fixture tests.
    pub until: Option<String>,
    /// `// language-version:` beside `since`: the notation a fixture is
    /// written in (`v0.1` `[]` or `v0.2` `<>`), forwarded to the compiler.
    /// It does not affect eligibility, which `since`/`until` alone decide.
    pub language_version: Option<String>,
    pub stdout: Option<Vec<u8>>,
    pub stderr: Option<Vec<u8>>,
    pub stderr_contains: Vec<String>,
    pub exit: i32,
    pub args: Vec<String>,
    /// Bytes for the program's standard input (empty if not given).
    pub stdin: Vec<u8>,
    /// `// command: test` runs the fixture with `andlang test` instead of
    /// `run` (or `check`, for diagnostics) ([items.test]).
    pub test_command: bool,
    pub expect_errors: Vec<String>,
    pub expect_warnings: Vec<String>,
    pub no_other: bool,
}

pub fn unescape(s: &str) -> Vec<u8> {
    let mut out = Vec::new();
    let mut chars = s.chars();
    while let Some(c) = chars.next() {
        if c == '\\' {
            match chars.next() {
                Some('n') => out.push(b'\n'),
                Some('t') => out.push(b'\t'),
                Some('\\') => out.push(b'\\'),
                Some('0') => out.push(0),
                // `\xHH`: one byte, for input that is not UTF-8.
                Some('x') => {
                    let hex: String = chars.by_ref().take(2).collect();
                    out.push(u8::from_str_radix(&hex, 16).expect("two hex digits after `\\x`"));
                }
                Some(o) => {
                    out.push(b'\\');
                    out.extend(o.to_string().as_bytes());
                }
                None => out.push(b'\\'),
            }
        } else {
            out.extend(c.to_string().as_bytes());
        }
    }
    out
}

/// Whether the fixture is a library package ([pkg.manifest]): a package
/// directory with no `src/main.and`. It has no program, so `run` and a
/// plain `emit-c` do not apply to it; `check` and `test` do.
pub fn library_package(path: &Path) -> bool {
    path.is_dir() && !path.join("src/main.and").is_file()
}

/// `compiler emit-c FILE`, to be run in `dir`, for the program of the
/// fixture `dir/FILE`: for a library package that is its test program
/// (`--test`), the only one it has.
pub fn emit_c(compiler: &Path, dir: &Path, file: &Path) -> Command {
    let mut c = Command::new(compiler);
    c.current_dir(dir).args(["emit-c", "--error-format=short"]).arg(file);
    if library_package(&dir.join(file)) {
        c.arg("--test");
    }
    c
}

pub fn headers(path: &Path) -> Result<Headers, String> {
    let entry;
    // A package's headers are in its root module: `src/main.and`, or
    // `src/lib.and` for a library package ([pkg.manifest]).
    let path = if path.is_dir() {
        entry = match path.join("src/main.and").is_file() {
            true => path.join("src/main.and"),
            false => path.join("src/lib.and"),
        };
        &entry
    } else {
        path
    };
    let text = std::fs::read_to_string(path).map_err(|e| e.to_string())?;
    // A leading byte order mark is ignored, as the compiler ignores it ([lex.source]).
    let text = text.strip_prefix('\u{feff}').unwrap_or(&text);
    let mut h = Headers::default();
    for line in text.lines() {
        let Some(rest) = line.strip_prefix("// ") else { break };
        let (key, value) = match rest.split_once(':') {
            Some((k, v)) => (k.trim(), v.strip_prefix(' ').unwrap_or(v)),
            None => (rest.trim(), ""),
        };
        match key {
            "spec" => h.spec = value.split(',').map(|s| s.trim().to_string()).collect(),
            "since" => h.since = Some(value.trim().to_string()),
            "until" => h.until = Some(value.trim().to_string()),
            "language-version" => h.language_version = Some(value.trim().to_string()),
            "profile" => {}
            "stdout" => h.stdout = Some(unescape(value)),
            "stdout-file" => {
                let p = path.parent().unwrap().join(value.trim());
                h.stdout = Some(std::fs::read(&p).map_err(|e| format!("{}: {}", p.display(), e))?);
            }
            "stderr" => h.stderr = Some(unescape(value)),
            "stderr-contains" => h.stderr_contains.push(value.to_string()),
            "exit" => h.exit = value.trim().parse().map_err(|_| format!("bad exit: {}", value))?,
            "args" => h.args = value.split_whitespace().map(String::from).collect(),
            "stdin" => h.stdin = unescape(value),
            "command" if value.trim() == "test" => h.test_command = true,
            "command" => return Err(format!("unknown command `{}`: only `test` can be given", value.trim())),
            "stdin-file" => {
                let p = path.parent().unwrap().join(value.trim());
                h.stdin = std::fs::read(&p).map_err(|e| format!("{}: {}", p.display(), e))?;
            }
            "expect-error" => h.expect_errors.push(value.trim().to_string()),
            "expect-warning" => h.expect_warnings.push(value.trim().to_string()),
            "no-other-diagnostics" => h.no_other = true,
            _ => break, // first ordinary comment ends the header
        }
    }
    if h.spec.is_empty() {
        return Err("missing `// spec:` header".into());
    }
    Ok(h)
}

pub fn rel(p: &Path) -> String {
    p.strip_prefix(root()).unwrap_or(p).to_string_lossy().into_owned()
}

pub fn show(bytes: &[u8]) -> String {
    format!("{:?}", String::from_utf8_lossy(bytes))
}

/// Whether the fixture tests stage0's milestone.
pub fn applies(h: &Headers) -> bool {
    applies_at(h, MILESTONE)
}

/// Whether the fixture tests milestone `m`.
pub fn applies_at(h: &Headers, m: &str) -> bool {
    h.since.as_deref().is_none_or(|s| version(s) <= version(m))
        && h.until.as_deref().is_none_or(|u| version(m) <= version(u))
}

/// A milestone (`v0.09`, `v0.1`, `v0.2`) as the decimal it is named by,
/// so that v0.09 < v0.1 < v0.2.
fn version(m: &str) -> f64 {
    m.strip_prefix('v').and_then(|v| v.parse().ok()).unwrap_or_else(|| panic!("bad milestone `{m}`"))
}

/// Parses `path:L:C: error[CODE]: msg` lines into `CODE at L:C`.
pub fn diagnostics(stderr: &str) -> Vec<String> {
    stderr
        .lines()
        .filter_map(|l| {
            let (loc, rest) = l.split_once(": error[").or_else(|| l.split_once(": warning["))?;
            // Diagnostics inside the file only (not `error[E0002]` lines).
            if !loc.contains(".and:") {
                return None;
            }
            let code = rest.split(']').next()?;
            let mut parts = loc.rsplitn(3, ':');
            let col = parts.next()?;
            let line = parts.next()?;
            Some(format!("{} at {}:{}", code, line, col))
        })
        .collect()
}

/// `compile_fail` tests must be rejected (exit 1); `check` tests must be
/// accepted (exit 0). Both compare the listed diagnostics.
pub fn check_diagnostics(
    mut compiler: Command,
    path: &Path,
    h: &Headers,
    expect_exit: i32,
) -> Result<(), String> {
    let command = if h.test_command { "test" } else { "check" };
    let out = compiler
        .arg(command)
        .arg("--error-format=short")
        .args(language_version_arg(h))
        .arg(rel(path))
        .output()
        .map_err(|e| e.to_string())?;
    let stderr = String::from_utf8_lossy(&out.stderr).into_owned();
    let got = diagnostics(&stderr);
    let mut problems = Vec::new();
    if out.status.code() != Some(expect_exit) {
        problems.push(format!("compiler exit code {:?} (expected {})", out.status.code(), expect_exit));
    }
    for text in &h.stderr_contains {
        if !stderr.contains(text) {
            problems.push(format!("stderr does not contain `{}`", text));
        }
    }
    let expected: Vec<&String> = h.expect_errors.iter().chain(&h.expect_warnings).collect();
    for want in &expected {
        if !got.contains(want) {
            problems.push(format!("missing `{}`", want));
        }
    }
    if h.no_other {
        for g in &got {
            if !expected.contains(&g) {
                problems.push(format!("unexpected `{}`", g));
            }
        }
    }
    if problems.is_empty() {
        Ok(())
    } else {
        let indented: String = stderr.lines().map(|l| format!("      {l}\n")).collect();
        Err(format!("{}\n    compiler output:\n{indented}", problems.join("; ")))
    }
}

pub fn check_run(compiler: Command, path: &Path, h: &Headers) -> Result<(), String> {
    let command = if h.test_command { "test" } else { "run" };
    check_output(&observe(compiler, command, path, h)?, h)
}

/// Runs `compiler COMMAND FILE -- ARGS` on a run fixture with its stdin,
/// as `andlang run` would be run on it.
pub fn observe(compiler: Command, command: &str, path: &Path, h: &Headers) -> Result<Output, String> {
    start(compiler, command, path, h)?.wait_with_output().map_err(|e| e.to_string())
}

/// The `--language-version` argument for a fixture, if it declares one:
/// nothing for untagged fixtures.
fn language_version_arg(h: &Headers) -> Vec<String> {
    h.language_version.as_ref().map(|v| vec![format!("--language-version={v}")]).unwrap_or_default()
}

/// Whether `path` is written in v0.2: its own `// language-version:`
/// header, else the nearest enclosing `andlang.toml`'s
/// `language-version` (a package's version, as the compiler reads it).
/// The other harness reads `language_version` directly and needs no
/// fallback: fmt fixtures are plain files whose header is their only
/// source of version, but a corpus file may sit in a package.
pub fn is_v02(path: &Path) -> bool {
    if headers(path).is_ok_and(|h| h.language_version.as_deref() == Some("v0.2")) {
        return true;
    }
    let mut dir = path.parent().map(Path::to_path_buf);
    while let Some(d) = dir.take() {
        let manifest = d.join("andlang.toml");
        if manifest.is_file() {
            return std::fs::read_to_string(&manifest)
                .is_ok_and(|t| t.lines().any(|l| l.trim() == r#"language-version = "v0.2""#));
        }
        dir = d.parent().map(Path::to_path_buf);
    }
    false
}

/// Starts `compiler COMMAND FILE -- ARGS` on a run fixture and gives it
/// its stdin.
fn start(mut compiler: Command, command: &str, path: &Path, h: &Headers) -> Result<Child, String> {
    let mut child = compiler
        .arg(command)
        .arg("--error-format=short")
        .args(language_version_arg(h))
        .arg(rel(path))
        .arg("--")
        .env_remove("ANDLANG_BACKTRACE")
        .args(&h.args)
        .stdin(Stdio::piped())
        .stdout(Stdio::piped())
        .stderr(Stdio::piped())
        .spawn()
        .map_err(|e| e.to_string())?;
    // Small inputs fit the pipe buffer; the compiler does not read stdin.
    let mut stdin = child.stdin.take().expect("piped stdin");
    stdin.write_all(&h.stdin).map_err(|e| e.to_string())?;
    drop(stdin);
    Ok(child)
}

/// What a tool prints about the host, trimmed, or a note that it could
/// not be asked. `ps` and `uptime` are on every host the suite runs on.
fn host_says(tool: &str, args: &[&str]) -> String {
    match Command::new(tool).args(args).output() {
        Ok(out) if out.status.success() => String::from_utf8_lossy(&out.stdout).trim().to_string(),
        _ => format!("(`{tool}` gave nothing)"),
    }
}

/// What a run had used when the watchdog gave up on it. Whether it was
/// short of processor time, or was not being given any, decides what to
/// do about a fixture that is stopped on one host and finishes on another.
pub fn gave_up(path: &Path, pid: u32, waited: Duration) -> String {
    let used = host_says("ps", &["-o", "time=", "-p", &pid.to_string()]);
    let cores = std::thread::available_parallelism().map_or(0, |n| n.get());
    format!(
        "{}: stopped after {:.1} s of wall time, having used {used} of processor time; {cores} processors; {}",
        rel(path),
        waited.as_secs_f64(),
        host_says("uptime", &[])
    )
}

/// What to say of a run that finished, if it took a third of the
/// watchdog's limit or more: the margin a host leaves is then in every
/// log, and a fixture drifting towards the limit is seen before it is
/// stopped.
pub fn near_limit(path: &Path, took: Duration, limit: Duration) -> Option<String> {
    (took * 3 >= limit).then(|| {
        format!(
            "{}: finished after {:.1} s of wall time; it is stopped at {:.0} s",
            rel(path),
            took.as_secs_f64(),
            limit.as_secs_f64()
        )
    })
}

/// As `observe`, with a watchdog: a run still going after `limit` is
/// stopped and gives `None`. That is the harness giving up, not a result
/// of the program.
pub fn observe_within(
    compiler: Command,
    command: &str,
    path: &Path,
    h: &Headers,
    limit: Duration,
) -> Result<Option<Output>, String> {
    let mut child = start(compiler, command, path, h)?;
    // The streams are read as the program writes them, so a full pipe
    // cannot stall it.
    let stdout = drain(child.stdout.take().expect("piped stdout"));
    let stderr = drain(child.stderr.take().expect("piped stderr"));
    let started = Instant::now();
    let status = loop {
        if let Some(status) = child.try_wait().map_err(|e| e.to_string())? {
            break Some(status);
        }
        if started.elapsed() >= limit {
            break None;
        }
        std::thread::sleep(Duration::from_millis(5));
    };
    // Not `eprintln!`: the test harness captures that, and shows it only
    // if the test fails. A stop, or a run close to one, belongs in the log
    // either way.
    if status.is_none() {
        let _ = writeln!(std::io::stderr(), "{}", gave_up(path, child.id(), started.elapsed()));
        child.kill().map_err(|e| e.to_string())?;
        child.wait().map_err(|e| e.to_string())?;
    } else if let Some(said) = near_limit(path, started.elapsed(), limit) {
        let _ = writeln!(std::io::stderr(), "{said}");
    }
    let stdout = stdout.join().expect("the stdout reader").map_err(|e| e.to_string())?;
    let stderr = stderr.join().expect("the stderr reader").map_err(|e| e.to_string())?;
    Ok(status.map(|status| Output { status, stdout, stderr }))
}

/// Reads a stream to its end on another thread.
fn drain(mut stream: impl Read + Send + 'static) -> std::thread::JoinHandle<std::io::Result<Vec<u8>>> {
    std::thread::spawn(move || {
        let mut bytes = Vec::new();
        stream.read_to_end(&mut bytes).map(|_| bytes)
    })
}

/// Whether a run's exit code and output are the ones the fixture expects.
pub fn check_output(out: &Output, h: &Headers) -> Result<(), String> {
    let mut problems = Vec::new();
    let code = out.status.code().unwrap_or(-1);
    if code != h.exit {
        problems.push(format!("exit code {} (expected {})", code, h.exit));
    }
    let want_stdout = h.stdout.clone().unwrap_or_default();
    if out.stdout != want_stdout {
        problems.push(format!("stdout {} (expected {})", show(&out.stdout), show(&want_stdout)));
    }
    if let Some(want) = &h.stderr {
        if &out.stderr != want {
            problems.push(format!("stderr {} (expected {})", show(&out.stderr), show(want)));
        }
    } else if h.stderr_contains.is_empty() && !out.stderr.is_empty() {
        problems.push(format!("unexpected stderr {}", show(&out.stderr)));
    }
    let stderr = String::from_utf8_lossy(&out.stderr);
    for s in &h.stderr_contains {
        if !stderr.contains(s.as_str()) {
            problems.push(format!("stderr does not contain {:?}", s));
        }
    }
    if problems.is_empty() {
        Ok(())
    } else {
        Err(problems.join("; "))
    }
}

/// Parity tests always need a self-hosted side, even in explicit Rust mode.
/// Only that mode may need to bootstrap a second compiler through stage0.
pub fn build_stage1(name: &str) -> PathBuf {
    let selected = compiler::selected();
    if selected.self_hosted {
        return selected.exe;
    }
    if let Some(path) = std::env::var_os("ANDLANG_TEST_STAGE1") {
        let exe = PathBuf::from(path);
        assert!(exe.is_absolute() && exe.is_file(), "invalid ANDLANG_TEST_STAGE1: {}", exe.display());
        return exe;
    }
    let dir = Path::new(env!("CARGO_TARGET_TMPDIR"));
    let exe = dir.join(name);
    // Not the default cache beside the source: an entry per change of
    // the compiler would pile up in the repository.
    let cache = dir.join(format!("{name}-cache"));
    let _ = std::fs::remove_dir_all(&cache);
    let status = Command::new(env!("CARGO_BIN_EXE_andlang"))
        .args(["build", "--release", "compiler", "-o"])
        .arg(&exe)
        .env("ANDLANG_CACHE_DIR", &cache)
        .current_dir(root())
        .status()
        .unwrap();
    assert!(status.success(), "building compiler/ failed");
    exe
}
