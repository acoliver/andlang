//! Positive differential controls and guest-only checks for the C models.

use super::{compiler, fixtures, refused};
use std::path::Path;
use std::process::{Command, Output};

fn run(name: &str, source: &str, command: &str, release: bool) -> Output {
    let dir = Path::new(env!("CARGO_TARGET_TMPDIR")).join("interp-models").join(name);
    std::fs::create_dir_all(&dir).unwrap();
    let file = dir.join("main.and");
    std::fs::write(&file, source).unwrap();
    let mut c = Command::new(compiler());
    c.current_dir(fixtures::root()).env("ANDLANG_CACHE_DIR", dir.join("cache")).arg(command);
    if release {
        c.arg("--release");
    }
    if command == "interp" {
        c.env("CC", "/nonexistent/no-guest-compiler");
    }
    c.arg("--error-format=short").arg(file).output().unwrap()
}

const POW: &str = r#"import std.env
fn main() {
    const x: f32 = 0.730121374
    const y: f32 = 1.50217581
    const runtime = if env.args().len() == 1 { x } else { 1.0 }
    const a = x.powf(y)
    const b = runtime.powf(y)
    assert(a == b)
    println("{a as f64} {b as f64}")
}
"#;

const LIBRARY: &str = r#"extern "C" {
    fn abs(x: i32) -> i32
    fn strcmp(a: *u8, b: *u8) -> i32
}
fn main() {
    unsafe {
        const less = strcmp(c"aa".as_ptr(), c"ab".as_ptr()) < 0
        println("{abs(-17)} {less}")
    }
}
"#;

const STORAGE: &str = r#"extern "C" {
    fn malloc(n: usize) -> *mut u8
    fn free(p: *mut u8)
}
fn main() {
    unsafe {
        const b = malloc(2)
        std.ptr.write(b.add(1), 42)
        println("{*b.add(1)}")
        free(b)
        const p = malloc(8)
        const q = p as *mut i64
        std.ptr.write(q, 257)
        assert(p == (q as *mut u8))
        println("{*q}")
        free(p)
    }
}
"#;

#[test]
fn a_byte_alias_cannot_read_an_entire_typed_cell() {
    let mixed = STORAGE.replace("{*q}", "{*p}");
    let guest = run("mixed", &mixed, "interp", false);
    assert!(refused(&guest), "{guest:?}");
    assert!(String::from_utf8_lossy(&guest.stderr).contains("byte access to typed C storage"));
}

#[test]
fn models_and_f32_power_match_the_native_target() {
    for (name, source) in [("pow", POW), ("library", LIBRARY), ("storage", STORAGE)] {
        for release in [false, true] {
            let native = run(name, source, "run", release);
            let guest = run(name, source, "interp", release);
            assert!(native.status.success(), "{native:?}");
            assert!(guest.status.success(), "{guest:?}");
            assert_eq!(guest.stdout, native.stdout);
            assert_eq!(guest.stderr, native.stderr);
        }
    }
    let core = run("library", LIBRARY, "core", false);
    let dump = String::from_utf8(core.stdout).unwrap();
    assert!(dump.contains("model.c.abs") && dump.contains("model.c.strcmp"), "{dump}");
}

const BAD_PROVIDER: &str = r#"@link("other")
extern "C" { fn abs(x: i32) -> i32 }
fn main() { println("{unsafe { abs(-2) }}") }
"#;

const FREED: &str = r#"extern "C" {
    fn malloc(n: usize) -> *mut u8
    fn free(p: *mut u8)
}
fn main() {
    unsafe {
        const p = malloc(8)
        free(p)
        free(p)
    }
}
"#;

const BAD_SORT: &str = r#"extern "C" {
    fn qsort(p: *mut u8, n: usize, size: usize, cmp: extern "C" fn(*u8, *u8) -> i32)
}
extern "C" fn cmp(a: *u8, b: *u8) -> i32 { println("called"); 0 }
fn main() {
    var xs: [i32; 2] = [2, 1]
    unsafe { qsort(std.ptr.addr_of_mut(mut xs) as *mut u8, 3, 4, cmp) }
}
"#;

#[test]
fn refuse_another_provider_and_stop_before_invalid_access() {
    let provider = run("provider", BAD_PROVIDER, "interp", false);
    assert!(refused(&provider), "{provider:?}");
    for (name, source, why) in [("free", FREED, "live C allocation"), ("sort", BAD_SORT, "qsort element")] {
        let guest = run(name, source, "interp", false);
        let err = String::from_utf8_lossy(&guest.stderr);
        assert_eq!(guest.status.code(), Some(101), "{err}");
        assert!(guest.stdout.is_empty() && err.contains(why), "{guest:?}");
    }
}
