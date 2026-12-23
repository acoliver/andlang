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
