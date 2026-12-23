//! Compiler selection for the conformance harness.
//!
//! The default is a self-hosted compiler built once, with the checked-in
//! C seed, and used for every fixture at the v0.2 milestone. The caller
//! chooses an explicit compiler with `ANDLANG_TEST_COMPILER` (an absolute
//! path, validated before any fixture runs); the Rust stage0 binary can
//! be requested with `ANDLANG_TEST_COMPILER=rust`, and an explicit
//! `ANDLANG_TEST_COMPILER` always beats `ANDLANG_TEST_STAGE1`. When no
//! explicit compiler is set, `ANDLANG_TEST_STAGE1` (set by CI to a
//! freshly built compiler for the invocation) is reused instead of
//! rebuilding from the seed.
//!
//! Resolution and the seed build happen once per integration-test
//! process, cached in a `OnceLock`. Every `selected()` call returns a
//! clone of that shared selection, so a seed-built executable stays
//! valid for the whole process and no test rebuilds the seed. The seed
//! build runs in a private, uniquely named directory under
//! `CARGO_TARGET_TMPDIR` and publishes the finished executable by
//! rename to a stable destination named after the test binary
//! (`andlang-seed-<test-binary>`), so a partial build is never visible
//! at the published path and no stale executable is reused: the build
//! always runs, once, and replaces it. The staging directory is
//! removed after publication.
//!
//! On POSIX the build is `tools/bootstrap` run with that staging
//! directory as its output directory, producing `andlang2` there. It
//! takes `CC` from the caller (defaulting to `cc` when `CC` is unset
//! or empty) and pins `ANDLANG_STD_DIR` and `ANDLANG_RUNTIME_DIR` to
//! this checkout's root `std/` and `runtime/`, because the checked-in
//! seed still defaults to the old `stage0/` paths. The resulting
//! compiler's commands pin the same variables so fixture results do
//! not depend on the caller's environment.
//!
//! Windows has no `tools/bootstrap` equivalent, so the seed build
//! compiles `bootstrap/windows.c` (the wrapper that supplies the
//! runtime entry points the portable seed lacks) with MinGW-w64 GCC
//! flags (`-Wa,-mbig-obj`, `-Wl,--stack,33554432`) and `.exe` names,
//! following `bootstrap/README.md`. The effective `CC` is the caller's
//! value when set, or `gcc -Wl,--stack,33554432` when unset or empty,
//! and that value is forwarded to the seed invocation so the compiler
//! it builds uses the same C compiler, as in
//! `.github/workflows/windows.yml`. A Windows run needs MinGW-w64 GCC
//! on `PATH` (or `CC` set to it); `ANDLANG_TEST_COMPILER` or
//! `ANDLANG_TEST_STAGE1` pointing at a prebuilt `.exe` skips the
//! seed build.

use super::{root, MILESTONE, SELF_HOSTED};
use std::ffi::OsStr;
use std::path::{Path, PathBuf};
use std::process::Command;
use std::sync::atomic::{AtomicUsize, Ordering};
use std::sync::OnceLock;

/// Which compiler the conformance harness runs, and the milestone its
/// fixtures apply at. Plain data with no owned resources: cloning a
/// selection is always safe, and a seed-built executable outlives every
/// command built from it because the shared selection is cached for
/// the whole process.
#[derive(Debug, Clone, PartialEq, Eq)]
pub struct Selection {
    pub exe: PathBuf,
    pub milestone: &'static str,
    pub cache: PathBuf,
    pub self_hosted: bool,
}

fn tmp_dir() -> PathBuf {
    Path::new(env!("CARGO_TARGET_TMPDIR")).to_path_buf()
}

fn cache_dir(name: &str) -> PathBuf {
    tmp_dir().join(name)
}

fn validate_executable(value: &OsStr, env: &str) -> Result<PathBuf, String> {
    let path = PathBuf::from(value);
    if !path.is_absolute() {
        return Err(format!("invalid {env} (must be an absolute path): {}", path.display()));
    }
    if !path.is_file() {
        return Err(format!("invalid {env} (not a file): {}", path.display()));
    }
    #[cfg(unix)]
    {
        use std::os::unix::fs::PermissionsExt;
        let mode = std::fs::metadata(&path)
            .map_err(|e| format!("invalid {env}: {}: {e}", path.display()))?
            .permissions()
            .mode();
        if mode & 0o111 == 0 {
            return Err(format!("invalid {env} (not executable): {}", path.display()));
        }
    }
    Ok(path)
}

fn selection(exe: PathBuf, milestone: &'static str, cache: PathBuf, self_hosted: bool) -> Selection {
    Selection { exe, milestone, cache, self_hosted }
}

fn rust_selection() -> Selection {
    selection(PathBuf::from(env!("CARGO_BIN_EXE_andlang")), MILESTONE, cache_dir("andlang-cache"), false)
}

fn self_hosted_selection(exe: PathBuf) -> Selection {
    selection(exe, SELF_HOSTED, cache_dir("andlang-cache-self-hosted"), true)
}

/// The outcome of resolving the environment: a compiler to run, or a
/// request to build one from the checked-in C seed. Kept as an enum so
/// resolution stays side-effect free and testable.
#[derive(Debug, PartialEq, Eq)]
pub enum Resolution {
    Ready(Selection),
    SeedBuild,
}

/// Resolves the compiler from the two environment variables, without
/// building anything. Building is the caller's job when it wants the
/// default; this keeps the precedence testable and side-effect free.
pub fn resolve(
    compiler: Option<std::ffi::OsString>,
    stage1: Option<std::ffi::OsString>,
) -> Result<Resolution, String> {
    if let Some(value) = compiler {
        if value == OsStr::new("rust") {
            return Ok(Resolution::Ready(rust_selection()));
        }
        return Ok(Resolution::Ready(self_hosted_selection(validate_executable(
            &value,
            "ANDLANG_TEST_COMPILER",
        )?)));
    }
    if let Some(value) = stage1 {
        return Ok(Resolution::Ready(self_hosted_selection(validate_executable(
            &value,
            "ANDLANG_TEST_STAGE1",
        )?)));
    }
    Ok(Resolution::SeedBuild)
}

/// The shared selection for this process, resolved and, when neither
/// environment variable is set, built from the checked-in C seed.
/// Computed once; later calls return the same selection.
fn shared() -> &'static Selection {
    static SELECTION: OnceLock<Selection> = OnceLock::new();
    SELECTION.get_or_init(|| {
        match resolve(std::env::var_os("ANDLANG_TEST_COMPILER"), std::env::var_os("ANDLANG_TEST_STAGE1"))
            .unwrap_or_else(|e| panic!("{e}"))
        {
            Resolution::Ready(sel) => sel,
            Resolution::SeedBuild => build_from_seed(),
        }
    })
}

/// The compiler the harness runs, resolving the environment and, when
/// neither variable is set, building from the checked-in C seed. The
/// build happens once per process; each call returns a clone of the
/// shared selection.
pub fn selected() -> Selection {
    shared().clone()
}

/// A fresh directory under `CARGO_TARGET_TMPDIR`. `create_dir` only
/// succeeds for a name that does not exist yet, so the directory is
/// created exactly once and is never shared with or deleted by another
/// process. The attempt counter covers the unlikely case that a
/// previous process left a directory with this process's id behind.
fn fresh_dir(prefix: &str) -> PathBuf {
    static NEXT: AtomicUsize = AtomicUsize::new(0);
    loop {
        let n = NEXT.fetch_add(1, Ordering::Relaxed);
        let dir = tmp_dir().join(format!("{prefix}-{}-{n}", std::process::id()));
        match std::fs::create_dir(&dir) {
            Ok(()) => return dir,
            Err(e) if e.kind() == std::io::ErrorKind::AlreadyExists => continue,
            Err(e) => panic!("cannot create the build directory {}: {e}", dir.display()),
        }
    }
}

/// The stable published destination for the seed build of this test
/// binary, following the `build_stage1` naming convention: under
/// `CARGO_TARGET_TMPDIR`, named after the test binary so concurrent
/// test binaries do not share a destination.
fn published_seed_exe() -> PathBuf {
    let stem = std::env::current_exe()
        .ok()
        .and_then(|p| p.file_stem().map(|s| s.to_string_lossy().into_owned()))
        .unwrap_or_else(|| env!("CARGO_PKG_NAME").to_string());
    if cfg!(windows) {
        tmp_dir().join(format!("andlang-seed-{stem}.exe"))
    } else {
        tmp_dir().join(format!("andlang-seed-{stem}"))
    }
}

/// The effective `CC`: the caller's value when set and not blank,
/// otherwise `cc`, or on Windows the `gcc` command with the stack
/// linker flag from `.github/workflows/windows.yml`. An empty or
/// whitespace-only `CC` is treated as unset, matching the empty
/// check in `tools/bootstrap` and the workflow.
fn effective_cc() -> String {
    match std::env::var("CC") {
        Ok(value) if !value.trim().is_empty() => value,
        _ => {
            if cfg!(windows) {
                "gcc -Wl,--stack,33554432".to_string()
            } else {
                "cc".to_string()
            }
        }
    }
}

fn split_cc(cc: &str) -> (String, Vec<String>) {
    let mut parts = cc.split_whitespace().map(str::to_owned);
    // `effective_cc` is never blank, so this always finds a program.
    let program = parts.next().expect("effective CC is empty");
    (program, parts.collect())
}

/// Builds `compiler/` with the checked-in C seed in a private staging
/// directory and publishes the result by rename to the stable
/// destination for this test binary. Intermediates stay in the staging
/// directory, which is removed after publication; a failed build
/// publishes nothing.
fn build_from_seed() -> Selection {
    let published = published_seed_exe();
    let staging = fresh_dir("andlang-seed-build");
    let result = build_in_staging(&staging, &published);
    let _ = std::fs::remove_dir_all(&staging);
    result.unwrap_or_else(|e| panic!("{e}"));
    self_hosted_selection(published)
}

#[cfg(not(windows))]
fn build_in_staging(staging: &Path, published: &Path) -> Result<(), String> {
    let status = Command::new(root().join("tools/bootstrap"))
        .arg(staging)
        .current_dir(root())
        .status()
        .map_err(|e| format!("could not launch tools/bootstrap: {e}"))?;
    if !status.success() {
        return Err("tools/bootstrap failed".to_string());
    }
    std::fs::rename(staging.join("andlang2"), published)
        .map_err(|e| format!("cannot publish the seed build {}: {e}", published.display()))
}

#[cfg(windows)]
fn build_in_staging(staging: &Path, published: &Path) -> Result<(), String> {
    let root = root();
    // The seed invocation must see the same effective `CC` as the
    // first compilation, so the stack linker flag reaches the
    // compiler it builds when `CC` is unset. The first compilation
    // itself also needs the flag, so it is in the fixed flags below
    // rather than only in the forwarded value.
    let cc = effective_cc();
    let (program, cc_args) = split_cc(&cc);
    let seed = staging.join("seed.exe");
    let built = staging.join("andlang2.exe");
    let mut cc_cmd = Command::new(&program);
    cc_cmd.args(&cc_args).args([
        "-std=c11",
        "-O1",
        "-w",
        "-fno-strict-aliasing",
        "-fwrapv",
        "-ffp-contract=off",
        "-Wa,-mbig-obj",
        "-Wl,--stack,33554432",
        "-o",
    ]);
    cc_cmd.arg(&seed).arg(root.join("bootstrap/windows.c")).arg("-lm").current_dir(&root);
    let status = cc_cmd.status().map_err(|e| format!("could not launch `{program}` from CC: {e}"))?;
    if !status.success() {
        return Err("building the C seed failed".to_string());
    }
    let status = Command::new(&seed)
        .args(["build", "--release", "--error-format=short", "compiler", "-o"])
        .arg(&built)
        .env("CC", &cc)
        .env("ANDLANG_CACHE_DIR", staging.join("cache"))
        .env("ANDLANG_STD_DIR", root.join("std"))
        .env("ANDLANG_RUNTIME_DIR", root.join("runtime"))
        .current_dir(&root)
        .status()
        .map_err(|e| format!("could not launch the built C seed {}: {e}", seed.display()))?;
    if !status.success() {
        return Err("building compiler/ from the C seed failed".to_string());
    }
    std::fs::rename(&built, published)
        .map_err(|e| format!("cannot publish the seed build {}: {e}", published.display()))
}

/// A command for `sel`, run from the repository root with its cache and,
/// for a self-hosted compiler, the repository's std and runtime paths.
/// The caller's own `ANDLANG_STD_DIR` and `ANDLANG_RUNTIME_DIR` are
/// dropped for the fixture runs so they cannot change the result.
pub fn command_for(sel: &Selection) -> Command {
    let mut c = Command::new(&sel.exe);
    c.current_dir(root());
    c.env("ANDLANG_CACHE_DIR", &sel.cache);
    if sel.self_hosted {
        c.env("ANDLANG_STD_DIR", root().join("std"));
        c.env("ANDLANG_RUNTIME_DIR", root().join("runtime"));
    } else {
        c.env_remove("ANDLANG_STD_DIR");
        c.env_remove("ANDLANG_RUNTIME_DIR");
    }
    c
}

/// A command for the shared compiler, at the repository root. The
/// selection is cached for the whole process, so the command stays
/// valid after this function returns.
pub fn selected_command() -> Command {
    command_for(shared())
}

/// A fresh command for the shared compiler, pinned to a directory.
/// Each call gets a new `Command`; the shared selection keeps the
/// executable alive for the whole process.
pub fn selected_at(dir: &Path) -> Command {
    let mut command = selected_command();
    command.current_dir(dir);
    command
}

/// A command for a self-hosted compiler: the shared selection when it
/// is self-hosted (an explicit absolute `ANDLANG_TEST_COMPILER`, an
/// `ANDLANG_TEST_STAGE1`, or the seed build), and a stage1 compiler
/// built by the Rust binary via `fixtures::build_stage1` when the
/// shared selection is the Rust compiler. Self-host-only features
/// (`--units`, `--lib`) therefore still run under
/// `ANDLANG_TEST_COMPILER=rust`, through the independent Rust build
/// path, and the stage1 build itself is cached for the process.
pub fn self_hosted_command() -> Command {
    if shared().self_hosted {
        return selected_command();
    }
    static STAGE1: OnceLock<PathBuf> = OnceLock::new();
    let exe = STAGE1.get_or_init(|| super::build_stage1("andlang-selector-stage1"));
    command_for(&self_hosted_selection(exe.clone()))
}

/// The Rust stage0 binary, always. Tests that assert stage0-specific
/// behaviour (panic source frames, determinism) stay pinned to it even
/// when the conformance harness selects the self-hosted compiler.
pub fn stage0() -> Command {
    command_for(&rust_selection())
}
