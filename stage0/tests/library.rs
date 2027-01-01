//! Libraries ([ffi.lib]): the self-hosted compiler's `build --lib` on
//! `tests/lib`, linked into a C host. One Andlang package inside a program
//! written in another language is the first step of adopting the language
//! (`docs/design/rust-interop.md`), so it is tested as a real link and run.

mod fixtures;

use fixtures::compiler::self_hosted_command;
use std::path::{Path, PathBuf};
use std::process::Command;

// `--lib` is a self-hosted compiler feature: the Rust compiler rejects
// the flag. The build and link cases therefore run on a self-hosted
// compiler: the shared selection when it is self-hosted, or a stage1
// compiler built by the Rust binary under `ANDLANG_TEST_COMPILER=rust`.
fn andlang(args: &[&str]) -> std::process::Output {
    self_hosted_command().args(args).output().unwrap()
}

/// Builds `tests/lib/NAME.and` as `out` and fails with the compiler's
/// output if it does not build.
fn build(kind: &str, name: &str, out: &Path) {
    let source = format!("tests/lib/{name}.and");
    let o = andlang(&["build", kind, "--error-format=short", &source, "-o", out.to_str().unwrap()]);
    assert!(o.status.success(), "{source}: {}", String::from_utf8_lossy(&o.stderr));
}

/// Compiles the C host with `args` and returns what it prints.
fn host(dir: &Path, name: &str, args: &[&str]) -> String {
    let exe = dir.join(name);
    let cc = std::env::var("CC").unwrap_or_else(|_| "cc".to_string());
    let o = Command::new(&cc)
        .arg(fixtures::root().join("tests/lib/host.c"))
        .args(args)
        .arg("-lm")
        .arg("-o")
        .arg(&exe)
        .output()
        .unwrap();
    assert!(o.status.success(), "linking {name}: {}", String::from_utf8_lossy(&o.stderr));
    let run = Command::new(&exe).output().unwrap();
    assert!(run.status.success(), "{name}: {:?} {}", run.status, String::from_utf8_lossy(&run.stderr));
    String::from_utf8(run.stdout).unwrap()
}

fn work(name: &str) -> PathBuf {
    let dir = Path::new(env!("CARGO_TARGET_TMPDIR")).join(name);
    let _ = std::fs::remove_dir_all(&dir);
    std::fs::create_dir_all(&dir).unwrap();
    dir
}

const TEXTSTAT: &str = "6 words, 3 lines, longest 15\n";

/// A static library links into a C program, and two of them into one:
/// each keeps its runtime to itself, so nothing is defined twice.
#[test]
fn static_libraries_link_into_a_c_program() {
    let dir = work("andlang-lib-static");
    let (a, b) = (dir.join("libtextstat.a"), dir.join("libtotal.a"));
    build("--lib", "textstat", &a);
    build("--lib=static", "total", &b);
    assert_eq!(host(&dir, "one", &[a.to_str().unwrap()]), TEXTSTAT);
    assert_eq!(
        host(&dir, "two", &["-DWITH_TOTAL", a.to_str().unwrap(), b.to_str().unwrap()]),
        format!("{TEXTSTAT}total 46\n")
    );
}

/// A shared library exports its `@export` functions and nothing else.
#[test]
fn a_shared_library_exports_only_its_exports() {
    let dir = work("andlang-lib-shared");
    let ext = if cfg!(target_os = "macos") { "dylib" } else { "so" };
    let lib = dir.join(format!("libtextstat.{ext}"));
    build("--lib=shared", "textstat", &lib);
    let rpath = format!("-Wl,-rpath,{}", dir.display());
    assert_eq!(host(&dir, "shared", &[lib.to_str().unwrap(), &rpath]), TEXTSTAT);
    let nm = Command::new("nm").args(["-g", "--defined-only"]).arg(&lib).output().unwrap();
    assert!(nm.status.success(), "nm: {}", String::from_utf8_lossy(&nm.stderr));
    let mut names: Vec<String> = String::from_utf8_lossy(&nm.stdout)
        .lines()
        .filter_map(|l| l.split_whitespace().last().map(|n| n.trim_start_matches('_').to_string()))
        .filter(|n| n.starts_with("textstat") || n.starts_with("and_"))
        .collect();
    names.sort();
    assert_eq!(names, ["textstat_label", "textstat_lines", "textstat_longest_line", "textstat_words"]);
}

/// The C flags of a debug and a release build (compiler/src/driver.and
/// `cc_flags`), for tests that compile a library's emitted C themselves.
const MODES: [(&str, &[&str]); 2] = [("debug", &["-O1", "-DAND_COUNT_ALLOCS"]), ("release", &["-O2"])];

/// Compiles `source` with `mode`'s flags and `args` as `exe`.
fn compile(source: &Path, mode: &[&str], args: &[&str], exe: &Path) -> std::process::Output {
    let cc = std::env::var("CC").unwrap_or_else(|_| "cc".to_string());
    Command::new(&cc)
        .args(["-std=c11", "-g", "-fno-strict-aliasing", "-fwrapv", "-ffp-contract=off", "-w", "-pthread"])
        .arg("-DAND_CONTRACTS=1")
        .args(mode)
        .arg(source)
        .args(args)
        .arg("-lm")
        .arg("-o")
        .arg(exe)
        .output()
        .unwrap()
}

/// The C of `tests/lib/threads.and`, written to `dir`.
fn threads_c(dir: &Path) -> PathBuf {
    let o = andlang(&["emit-c", "--lib", "--error-format=short", "tests/lib/threads.and"]);
    assert!(o.status.success(), "{}", String::from_utf8_lossy(&o.stderr));
    let c = dir.join("threads.c");
    std::fs::write(&c, o.stdout).unwrap();
    c
}

/// A host may call a library on several threads, so the library writes no
/// state they share: the caller location is each thread's own, and neither
/// the I/O flag nor the allocation count, which only a program reads, is
/// written (#264).
#[test]
fn a_library_shares_no_state_between_threads() {
    let dir = work("andlang-lib-thread-state");
    let c = threads_c(&dir);
    let library = format!("-DLIBRARY_C=\"{}\"", c.display());
    for (name, mode) in MODES {
        let exe = dir.join(name);
        let o = compile(&fixtures::root().join("tests/lib/threads_state.c"), mode, &[&library], &exe);
        assert!(o.status.success(), "{name}: {}", String::from_utf8_lossy(&o.stderr));
        let run = Command::new(&exe).output().unwrap();
        assert_eq!(run.status.code(), Some(0), "{name}: 3 is a shared caller location, 4 a written I/O flag");
        let nm = Command::new("nm").arg(&exe).output().unwrap();
        assert!(nm.status.success(), "nm: {}", String::from_utf8_lossy(&nm.stderr));
        assert!(
            !String::from_utf8_lossy(&nm.stdout).contains("and_live_allocs"),
            "{name} counts allocations"
        );
    }
}

/// Two threads in one library at once, as built for a host (both kinds of
/// library), and under the thread sanitizer where the C compiler has one
/// that works (on macOS 26.4 even an empty program crashes under it).
#[test]
fn two_threads_call_one_library() {
    let dir = work("andlang-lib-threads");
    let threads_host = fixtures::root().join("tests/lib/threads_host.c");
    let run = |exe: &Path| {
        let o = Command::new(exe).output().unwrap();
        let err = String::from_utf8_lossy(&o.stderr);
        assert!(o.status.success(), "{}: {:?} {err}", exe.display(), o.status);
        assert_eq!(String::from_utf8_lossy(&o.stdout).lines().count(), 400, "{}", exe.display());
    };
    let ext = if cfg!(target_os = "macos") { "dylib" } else { "so" };
    let rpath = format!("-Wl,-rpath,{}", dir.display());
    for (kind, file) in
        [("--lib=static", "libthreads.a".to_string()), ("--lib=shared", format!("libthreads.{ext}"))]
    {
        let lib = dir.join(file);
        build(kind, "threads", &lib);
        let exe = dir.join(&kind[6..]);
        let o = compile(&threads_host, &[], &[lib.to_str().unwrap(), &rpath], &exe);
        assert!(o.status.success(), "{kind}: {}", String::from_utf8_lossy(&o.stderr));
        run(&exe);
    }

    let empty = dir.join("empty.c");
    std::fs::write(&empty, "int main(void) { return 0; }\n").unwrap();
    let probe = dir.join("empty");
    let works = compile(&empty, &["-fsanitize=thread"], &[], &probe).status.success()
        && Command::new(&probe).output().unwrap().status.success();
    // A passing test's output is hidden, so a skip on Linux, where CI
    // relies on these runs, would go unseen.
    if cfg!(target_os = "linux") {
        assert!(works, "no working thread sanitizer");
    }
    if !works {
        eprintln!("skipped the sanitized runs: no working thread sanitizer");
        return;
    }
    let c = threads_c(&dir);
    for (name, mode) in MODES {
        let exe = dir.join(format!("sanitized-{name}"));
        let o = compile(&threads_host, mode, &["-fsanitize=thread", c.to_str().unwrap()], &exe);
        assert!(o.status.success(), "{name}: {}", String::from_utf8_lossy(&o.stderr));
        run(&exe);
    }
}

/// What `--lib` refuses: a library that exports nothing, a command that
/// needs a program, and a build with nowhere to write.
#[test]
fn library_errors() {
    let o = andlang(&["check", "--lib", "--error-format=short", "tests/lib/no_exports.and"]);
    assert_eq!(o.status.code(), Some(1));
    assert_eq!(
        String::from_utf8_lossy(&o.stderr),
        "tests/lib/no_exports.and:1:1: error[E0005]: a library exports nothing: mark a function `@export(\"name\")`\n"
    );
    let o = andlang(&["check", "--lib", "--error-format=short", "tests/lib/textstat.and"]);
    assert!(o.status.success(), "{}", String::from_utf8_lossy(&o.stderr));
    // The same file is not a program.
    let o = andlang(&["check", "--error-format=short", "tests/lib/textstat.and"]);
    assert!(String::from_utf8_lossy(&o.stderr).contains("error[E0001]: no `main` function"));
    let o = andlang(&["run", "--lib", "tests/lib/textstat.and"]);
    assert_eq!(o.status.code(), Some(2));
    assert!(
        String::from_utf8_lossy(&o.stderr).contains("`--lib` applies to build, check and emit-c, not `run`")
    );
    let o = andlang(&["build", "--lib", "--error-format=short", "tests/lib/textstat.and"]);
    assert!(String::from_utf8_lossy(&o.stderr).contains("error[E0003]: `--lib` needs `-o`"));
    // The C of a library has no `main` and marks only its exports visible.
    let o = andlang(&["emit-c", "--lib", "--error-format=short", "tests/lib/textstat.and"]);
    let c = String::from_utf8_lossy(&o.stdout);
    assert!(o.status.success() && !c.contains("int main(") && !c.contains("and_runtime_init();"));
    assert_eq!(
        c.matches("__attribute__((visibility(\"default\")))").count(),
        8,
        "four prototypes, four definitions"
    );
}
