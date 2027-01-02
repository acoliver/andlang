//! Rust to reuse the differential harness, watchdog and shared stage1 build.
//! Model-dependent matches are tested separately, never counted as default runs.

use super::{compiler, fixtures, interpret_with_model, refused, Interpreted};
use std::path::{Path, PathBuf};
use std::process::{Command, Output};

const ABS_MODEL: &str = "--model=libc.abs.i32";

/// The fixture whose only unmodeled call is `abs`: the premise must be
/// enough for it if it is refused by default.
const ABS_ONLY: &str = "tests/run/cfg/cfg_items.and";

/// Try the same explicit premise on every refused run, serially and under
/// the same limit. An unrelated refusal is still not a match.
pub(super) fn compare_refusals(results: &[Interpreted], cache: &Path) {
    for result in results {
        let Interpreted::Pending(p, _) = result else { continue };
        if fixtures::headers(p).unwrap().test_command {
            continue;
        }
        match interpret_with_model(p, cache, Some(ABS_MODEL)).unwrap() {
            Interpreted::Same => eprintln!("{}: identical under {ABS_MODEL}", fixtures::rel(p)),
            Interpreted::Pending(_, why) => {
                assert_ne!(fixtures::rel(p), ABS_ONLY, "refused under {ABS_MODEL}: {why}");
            }
            Interpreted::TimedOut(name) => panic!("{name}: timed out under {ABS_MODEL}"),
            Interpreted::Differs(message) => panic!("{ABS_MODEL}: {message}"),
        }
    }
}

/// By default, a foreign function other than a runtime binding
/// has no model, and a function that calls one is refused by the foreign
/// function's name: in these programs `main`, so before anything runs. A
/// program's own declaration of a runtime symbol is not `std`'s, so it is
/// refused too.
#[test]
fn a_foreign_function_without_a_model_is_refused() {
    const ABS: &str = r#"extern "C" {
    fn abs(x: i32) -> i32
}

fn main() {
    println("{unsafe { abs(-3) }}")
}
"#;
    const FOREIGN_VALUE: &str = r#"extern "C" {
    fn unmodeled_probe() -> i32
}

fn main() {
    const callback = unsafe { unmodeled_probe }
    println("{callback()}")
}
"#;
    const RUNTIME_SYMBOL: &str = r#"// A program's own declaration of a runtime symbol is not `std`'s.
extern "C" {
    fn and_rt_stream_flush(fd: i32) -> i32
}

fn main() {
    println("{unsafe { and_rt_stream_flush(1) }}")
}
"#;
    let dir = Path::new(env!("CARGO_TARGET_TMPDIR")).join("andlang-interp-foreign");
    std::fs::create_dir_all(&dir).unwrap();
    for (name, text, symbol) in [
        ("foreign_abs", ABS, "abs"),
        ("foreign_value", FOREIGN_VALUE, "unmodeled_probe"),
        ("foreign_runtime_symbol", RUNTIME_SYMBOL, "and_rt_stream_flush"),
    ] {
        let program = dir.join(format!("{name}.and"));
        std::fs::write(&program, text).unwrap();
        let out = Command::new(compiler())
            .current_dir(fixtures::root())
            .env("ANDLANG_CACHE_DIR", dir.join("cache"))
            .args(["interp", "--error-format=short"])
            .arg(&program)
            .output()
            .unwrap_or_else(|e| panic!("{name}: {e}"));
        let stderr = String::from_utf8_lossy(&out.stderr);
        assert_eq!(out.status.code(), Some(3), "{name}: {stderr}");
        assert!(out.stdout.is_empty(), "{name}: {}", fixtures::show(&out.stdout));
        let expected =
            format!("not yet ported: interpreting the foreign function `{symbol}`, which has no model");
        assert!(stderr.starts_with(&expected), "{name}: {stderr}");
    }
}

const DECL: &str = "extern \"C\" {\n    fn abs(x: i32) -> i32\n}\n";
const MAIN: &str = "fn main() { println(\"{unsafe { abs(-42) }}\") }\n";

fn program(name: &str, source: &str) -> PathBuf {
    let dir = Path::new(env!("CARGO_TARGET_TMPDIR")).join("model-abs").join(name);
    std::fs::create_dir_all(&dir).unwrap();
    let file = dir.join("entry.and");
    std::fs::write(&file, source).unwrap();
    file
}

fn invoke(file: &Path, args: &[&str]) -> Output {
    let mut cmd = Command::new(compiler());
    cmd.current_dir(fixtures::root()).env("ANDLANG_CACHE_DIR", file.parent().unwrap().join("cache"));
    if !args.contains(&"run") {
        cmd.env("CC", "/nonexistent/andlang-no-cc");
    }
    cmd.args(args).arg("--error-format=short").arg(file).output().unwrap()
}

#[test]
fn modeled_abs_agrees_with_libc_and_names_the_premise_in_core() {
    let body = r#"fn magnitude(x: i32) -> i32 { unsafe { abs(x) } }
fn arg(mut n: i32) -> i32 {
    n += 1
    -n
}
fn main() {
    var n: i32 = 1
    const y = magnitude(arg(mut n))
    println("{y} {n}")
    for x in [-2147483647i32, -17, 0, 17, 2147483647] {
        println("{magnitude(x)}")
    }
}
"#;
    let file = program("defined", &format!("{DECL}{body}"));
    let dump = invoke(&file, &["core", ABS_MODEL]);
    assert!(dump.status.success(), "{dump:?}");
    let text = String::from_utf8(dump.stdout).unwrap();
    assert_eq!(text.matches("model.libc.abs.i32(").count(), 1, "{text}");
    assert!(!text.contains("host.abs") && !text.contains("refuse("), "{text}");
    assert!(refused(&invoke(&file, &["interp"])));
    for release in [false, true] {
        let mut native = vec!["run"];
        let mut guest = vec!["interp", ABS_MODEL];
        if release {
            native.push("--release");
            guest.push("--release");
        }
        let a = invoke(&file, &native);
        let b = invoke(&file, &guest);
        assert!(a.status.success() && b.status.success(), "{a:?} {b:?}");
        assert_eq!(a.stdout, b"2 2\n2147483647\n17\n0\n17\n2147483647\n");
        assert_eq!(b.stdout, a.stdout);
        assert_eq!(b.stderr, a.stderr);
    }
}

#[test]
fn unrepresentable_abs_stops_in_the_model_only() {
    // Do not invoke libc: the C result is undefined.
    let file = program("min", &format!("{DECL}{}", MAIN.replace("-42", "-2147483648")));
    for opts in [&["interp", ABS_MODEL][..], &["interp", ABS_MODEL, "--release"]] {
        let out = invoke(&file, opts);
        assert_eq!(out.status.code(), Some(101), "{out:?}");
        assert!(out.stdout.is_empty());
        assert!(
            out.stderr
                .starts_with(b"panic: the interpreter met undefined behavior: libc.abs.i32: abs(INT_MIN)\n"),
            "{out:?}"
        );
    }
}

#[test]
fn abs_premise_is_not_symbol_dispatch() {
    let body = program(
        "body",
        "extern \"C\" fn abs(x: i32) -> i32 { x + 1 }\nfn main() { println(\"{abs(-42)}\") }\n",
    );
    let out = invoke(&body, &["interp", ABS_MODEL]);
    assert!(out.status.success(), "{out:?}");
    assert_eq!(out.stdout, b"-41\n");
    let source = format!("{DECL}{MAIN}");
    let safe = program("safe", &source.replace("fn abs", "@safe fn abs"));
    assert!(refused(&invoke(&safe, &["interp"])));
    let out = invoke(&safe, &["interp", ABS_MODEL]);
    assert!(out.status.success() && out.stdout == b"42\n", "{out:?}");
    for (name, text, symbol) in [
        ("param", source.replace("i32)", "i64)"), "abs"),
        ("result", source.replace("-> i32", "-> i64"), "abs"),
        ("arity", source.replace("x: i32", "x: i32, y: i32").replace("abs(-42)", "abs(-42, 0)"), "abs"),
        ("take", source.replace("abs(x:", "abs(take x:"), "abs"),
        ("linked", format!("@link(\"c\")\n{source}"), "abs"),
        ("other_link", format!("@link(\"m\")\nextern \"C\" {{ fn other() }}\n{source}"), "abs"),
        (
            "export",
            format!("@export(\"abs\")\npub extern \"C\" fn shadow(x: i32) -> i32 {{ x }}\n{source}"),
            "abs",
        ),
        ("runtime", source.replace("abs", "and_rt_stream_flush"), "and_rt_stream_flush"),
        (
            "indirect",
            format!("{DECL}fn main() {{ const f = unsafe {{ abs }}; println(\"{{f(-42)}}\") }}\n"),
            "abs",
        ),
    ] {
        let out = invoke(&program(name, &text), &["interp", ABS_MODEL]);
        assert!(refused(&out) && out.stdout.is_empty(), "{name}: {out:?}");
        assert!(String::from_utf8_lossy(&out.stderr).contains(&format!("`{symbol}`, which has no model")));
    }
}

#[test]
fn model_is_an_explicit_execution_option_not_proof_evidence() {
    let file = program("options", &format!("{DECL}{MAIN}"));
    let evidence = file.with_extension("json");
    assert!(!evidence.exists());
    for args in [
        &["interp", "--model"][..],
        &["interp", "--model="],
        &["interp", "--model=unknown"],
        &["interp", ABS_MODEL, ABS_MODEL],
        &["interp", ABS_MODEL, "--test"],
        &["interp", ABS_MODEL, "--observe", "main", "-o", evidence.to_str().unwrap()],
        &["core", ABS_MODEL, "--alternative", "false"],
        &["fmt", "--check", ABS_MODEL],
        &["lex", ABS_MODEL],
        &["parse", ABS_MODEL],
        &["check", ABS_MODEL],
        &["run", ABS_MODEL],
        &["test", "--interp", ABS_MODEL],
    ] {
        let out = invoke(&file, args);
        assert_eq!(out.status.code(), Some(2), "{args:?}: {out:?}");
        assert!(out.stdout.is_empty());
        assert!(String::from_utf8_lossy(&out.stderr).contains("model"), "{out:?}");
    }
    assert!(!evidence.exists());
    let out = Command::new(compiler())
        .current_dir(fixtures::root())
        .arg("interp")
        .arg(&file)
        .args(["--", ABS_MODEL])
        .output()
        .unwrap();
    assert!(refused(&out), "{out:?}");
}

#[test]
fn duplicate_provider_declarations_do_not_select_a_target() {
    let package = Path::new(env!("CARGO_TARGET_TMPDIR")).join("model-abs").join("twice");
    let src = package.join("src");
    std::fs::create_dir_all(&src).unwrap();
    std::fs::write(
        package.join("andlang.toml"),
        "[package]\nname = \"twice\"\nversion = \"0.1.0\"\nedition = \"2027\"\n",
    )
    .unwrap();
    let main = "fn main() { println(\"{unsafe { abs(-2) }} {util.magnitude(-4)}\") }\n";
    std::fs::write(src.join("main.and"), format!("import self.util\n{DECL}{main}")).unwrap();
    let helper = "pub fn magnitude(x: i32) -> i32 { unsafe { abs(x) } }\n";
    std::fs::write(src.join("util.and"), format!("{DECL}{helper}")).unwrap();
    let out = invoke(&package, &["interp", ABS_MODEL]);
    assert!(refused(&out) && out.stdout.is_empty(), "{out:?}");
    assert!(String::from_utf8_lossy(&out.stderr).contains("`abs`, which has no model"));
}
