//! Positive differential controls and guest-only checks for the C models.

use super::{compiler, fixtures, refused};
use std::path::Path;
use std::process::{Command, Output};

fn run(name: &str, source: &str, command: &str, release: bool) -> Output {
    let file = source_file(name, source);
    let cache = file.with_file_name("cache");
    let mut c = Command::new(compiler());
    c.current_dir(fixtures::root()).env("ANDLANG_CACHE_DIR", cache).arg(command);
    if release {
        c.arg("--release");
    }
    if command != "run" {
        for id in ["libc.abs.i32", "libc.strcmp", "libc.malloc", "libc.free", "libc.qsort", "libc.puts"] {
            c.arg(format!("--model={id}"));
        }
    }
    if command == "interp" {
        c.env("CC", "/nonexistent/no-guest-compiler");
    }
    c.arg("--error-format=short").arg(file).output().unwrap()
}

const PUTS: &str = r#"extern "C" { fn puts(s: *u8) -> i32 }
fn main() {
    const rc = unsafe { puts(c"hello".as_ptr()) }
    println("{rc}")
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
fn model_results_match_the_native_target() {
    for (name, source) in [("puts", PUTS), ("library", LIBRARY), ("storage", STORAGE)] {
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
    assert!(dump.contains("model.libc.abs.i32") && dump.contains("model.libc.strcmp"), "{dump}");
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

const IDENTITY: &str = r#"fn main() {
    const s = CString.new("abc").unwrap()
    println("{s.as_ptr() == s.as_ptr()}")
}
"#;

const FIELD: &str = r#"@repr(C)
copy struct Record { a: i32, b: i32 }
fn main() {
    var r = Record { a: 1, b: 2 }
    const base = std.ptr.addr_of_mut(mut r) as *mut u8
    const first = std.ptr.addr_of_mut(mut r.a) as *mut u8
    println("{base == first}")
}
"#;

const EXPORT: &str = r#"extern "C" { fn abs(x: i32) -> i32 }
@export("abs")
extern "C" fn different(x: i32) -> i32 { 9 }
fn main() { println("{unsafe { abs(-2) }}") }
"#;

#[test]
fn refuse_ambiguous_addresses_results_and_providers() {
    let effect = BAD_SORT.replace(", 3, 4,", ", 2, 4,");
    let tied = effect.replace("println(\"called\"); ", "");
    let wrong = LIBRARY.replace("abs(x: i32) -> i32", "abs(x: i64) -> i64");
    for (name, source, why) in [
        ("identity", IDENTITY, "pointer identity"),
        ("field", FIELD, "pointer identity"),
        ("effect", effect.as_str(), "read-only comparator"),
        ("tied", tied.as_str(), "equal keys"),
        ("export", EXPORT, "`abs`, which has no model"),
        ("wrong", wrong.as_str(), "`abs`, which has no model"),
    ] {
        let out = run(name, source, "interp", false);
        assert!(refused(&out) && out.stdout.is_empty(), "{name}: {out:?}");
        assert!(String::from_utf8_lossy(&out.stderr).contains(why), "{name}: {out:?}");
    }
}

#[test]
fn multiple_imports_of_one_symbol_are_ambiguous() {
    let dir = Path::new(env!("CARGO_TARGET_TMPDIR")).join("interp-models/dual");
    std::fs::create_dir_all(dir.join("src")).unwrap();
    let manifest = "[package]\nname = \"dual\"\nversion = \"0.1.0\"\nedition = \"2027\"\n";
    std::fs::write(dir.join("andlang.toml"), manifest).unwrap();
    std::fs::write(dir.join("src/other.and"), "extern \"C\" { pub fn abs(x: i32) -> i32 }\n").unwrap();
    let main = BAD_PROVIDER.replace("@link(\"other\")", "import self.other");
    std::fs::write(dir.join("src/main.and"), main).unwrap();
    let out = Command::new(compiler())
        .current_dir(fixtures::root())
        .args(["interp", "--model=libc.abs.i32", "--error-format=short"])
        .arg(dir)
        .output()
        .unwrap();
    assert!(refused(&out) && out.stdout.is_empty(), "{out:?}");
    assert!(String::from_utf8_lossy(&out.stderr).contains("`abs`, which has no model"), "{out:?}");
}

#[test]
fn six_conditional_matches_are_separate_from_the_default_count() {
    let cache = Path::new(env!("CARGO_TARGET_TMPDIR")).join("interp-models/fixtures");
    let cases = [
        ("cfg/cfg_items", "abs", "libc.abs.i32"),
        ("unsafe/pointers", "abs", "libc.abs.i32 libc.strlen libc.malloc libc.realloc libc.free"),
        ("unsafe/link_libm", "ldexp", "libm.ldexp.f64 libm.cbrt.f64 libm.hypot.f64"),
        ("unsafe/c_fn_pointers", "qsort", "libc.qsort"),
        ("unsafe/repr_c_structs", "div", "libc.div.i32 libc.qsort"),
        ("ffi/c_strings", "strlen", "libc.strlen libc.strcmp libc.getenv libc.puts"),
    ];
    for (name, symbol, models) in cases {
        let file = fixtures::root().join(format!("tests/run/{name}.and"));
        let h = fixtures::headers(&file).unwrap();
        let command = || {
            let mut c = Command::new(compiler());
            c.current_dir(fixtures::root()).env("ANDLANG_CACHE_DIR", &cache);
            c
        };
        let default = fixtures::observe(command(), "interp", &file, &h).unwrap();
        let reason = format!("`{symbol}`, which has no model");
        assert!(refused(&default) && String::from_utf8_lossy(&default.stderr).contains(&reason), "{name}");
        let mut guest = command();
        guest.env("CC", "/nonexistent/no-guest-compiler");
        for id in models.split_whitespace() {
            guest.arg(format!("--model={id}"));
        }
        let out = fixtures::observe_within(guest, "interp", &file, &h, super::INTERP_LIMIT).unwrap().unwrap();
        let native = fixtures::observe(command(), "run", &file, &h).unwrap();
        fixtures::check_output(&out, &h).unwrap();
        assert_eq!(out.status.code(), native.status.code(), "{name}");
        assert_eq!(out.stdout, native.stdout, "{name}");
        assert_eq!(out.stderr, native.stderr, "{name}");
        eprintln!("conditional match: {name} with {models}");
    }
}

const ARRAY: &str = r#"fn echo(b: bool) -> bool
    ensures result == b
{ b }
fn main() {
    var xs = [1i32, 2]
    const base = std.ptr.addr_of_mut(mut xs) as *mut u8
    const first = std.ptr.addr_of_mut(mut xs[0]) as *mut u8
    const second = std.ptr.addr_of_mut(mut xs[1]) as *mut u8
    println("{echo(base == first)} {first == base} {base == second} {first == second}")
}
"#;

fn source_file(name: &str, source: &str) -> std::path::PathBuf {
    let dir = Path::new(env!("CARGO_TARGET_TMPDIR")).join("interp-models").join(name);
    std::fs::create_dir_all(&dir).unwrap();
    let file = dir.join("main.and");
    std::fs::write(&file, source).unwrap();
    file
}

fn invoke() -> Command {
    let mut cmd = Command::new(compiler());
    cmd.current_dir(fixtures::root()).env("CC", "/nonexistent/no-guest-compiler");
    cmd
}

#[test]
fn array_base_and_first_element_have_one_address() {
    let file = source_file("array", ARRAY);
    let default = invoke().arg("interp").arg(&file).output().unwrap();
    assert!(refused(&default), "{default:?}");
    for release in [false, true] {
        let native = run("array", ARRAY, "run", release);
        let mut cmd = invoke();
        cmd.args(["interp", "--model=libc.qsort"]);
        if release {
            cmd.arg("--release");
        }
        let guest = cmd.arg(&file).output().unwrap();
        assert!(native.status.success(), "{native:?}");
        assert!(guest.status.success(), "{guest:?}");
        assert_eq!(native.stdout, b"true true false false\n");
        assert_eq!(guest.stdout, native.stdout);
        assert_eq!(guest.stderr, native.stderr);
    }
}

#[test]
fn selecting_any_model_excludes_observation_before_execution() {
    let file = source_file("no-evidence", ARRAY);
    for model in ["--model=libc.qsort", "--model=libc.strlen", "--model=libc.abs.i32"] {
        let record = file.with_extension(format!("{}.json", std::process::id()));
        assert!(!record.exists());
        let out = invoke()
            .args(["interp", "--observe", "echo", "-o"])
            .arg(&record)
            .arg(model)
            .arg(&file)
            .output()
            .unwrap();
        assert_eq!(out.status.code(), Some(2), "{out:?}");
        assert!(out.stdout.is_empty() && !record.exists(), "{out:?}");
        let err = String::from_utf8_lossy(&out.stderr);
        assert!(err.contains("`--model` cannot be used with `--observe`"), "{err}");
    }
}

#[test]
fn unused_link_directives_also_affect_the_provider() {
    let source = r#"@link("other")
extern "C" { fn another() }
extern "C" { fn abs(x: i32) -> i32 }
fn main() { println("{unsafe { abs(-3) }}") }
"#;
    let file = source_file("other-link", source);
    let core = invoke().args(["core", "--model=libc.abs.i32"]).arg(&file).output().unwrap();
    let dump = String::from_utf8(core.stdout).unwrap();
    assert!(core.status.success() && !dump.contains("model.libc.abs.i32"), "{dump}");
    assert!(dump.contains("`abs`, which has no model"), "{dump}");
    let out = invoke().args(["interp", "--model=libc.abs.i32"]).arg(file).output().unwrap();
    assert!(refused(&out) && out.stdout.is_empty(), "{out:?}");
}

#[test]
fn file_commands_validate_all_options_before_touching_input() {
    let source = "fn main(){println(\"raw\")}\n";
    let file = source_file("file-commands", source);
    for command in ["fmt", "lex", "parse"] {
        for first in [true, false] {
            let mut cmd = invoke();
            cmd.arg(command);
            if first {
                cmd.arg("--model=libc.qsort").arg(&file);
            } else {
                cmd.arg(&file).arg("--model=libc.qsort");
            }
            let out = cmd.output().unwrap();
            assert_eq!(out.status.code(), Some(2), "{out:?}");
            assert!(out.stdout.is_empty(), "{out:?}");
            assert!(String::from_utf8_lossy(&out.stderr).contains("`--model` requires"));
            assert_eq!(std::fs::read_to_string(&file).unwrap(), source);
        }
    }
}

#[test]
fn model_spelling_after_separator_is_guest_data() {
    let source = r#"import std.env
fn main() {
    const args = env.args()
    println("{args[1]}")
}
"#;
    let file = source_file("guest-args", source);
    let out = invoke().arg("interp").arg(file).args(["--", "--model=unrecognized"]).output().unwrap();
    assert!(out.status.success(), "{out:?}");
    assert_eq!(out.stdout, b"--model=unrecognized\n");
}

// An erased qsort argument is safe to restore. The pointer stored inside
// the element still names fresh bytes when the comparator's helper sees it.
const FRESH_IN_COMPARATOR: &str = r#"extern "C" {
    fn malloc(n: usize) -> *mut u8
    fn free(p: *mut u8)
    fn qsort(p: *mut u8, n: usize, size: usize, cmp: extern "C" fn(*u8, *u8) -> i32)
}
@repr(C)
copy struct Item { storage: *mut u8, key: i32 }

fn inspect(p: *mut u8, x: i32, y: i32) -> i32 {
    const _ = p as *mut i32
    if x < y { -1 } else if x > y { 1 } else { 0 }
}
extern "C" fn cmp(a: *u8, b: *u8) -> i32 {
    const x = unsafe { std.ptr.read(a as *Item) }
    const y = unsafe { std.ptr.read(b as *Item) }
    inspect(x.storage, x.key, y.key)
}
fn main() {
    unsafe {
        const p = malloc(8)
        const q = malloc(8)
        var xs: [Item; 2] = [Item { storage: p, key: 2 }, Item { storage: q, key: 1 }]
        qsort(std.ptr.addr_of_mut(mut xs) as *mut u8, 2, std.mem.size_of[Item](), cmp)
        const extra = malloc(8)
        const _ = extra as *mut i32
        free(extra)
        free(p)
        free(q)
    }
}
"#;

#[test]
fn a_comparator_cannot_establish_a_cell_type_through_a_loaded_pointer() {
    let setup = "const _ = p as *mut i32\n        const _ = q as *mut i32\n        var xs:";
    let typed = FRESH_IN_COMPARATOR.replace("var xs:", setup);
    for release in [false, true] {
        let out = run("fresh", FRESH_IN_COMPARATOR, "interp", release);
        assert!(refused(&out) && out.stdout.is_empty(), "{out:?}");
        let err = String::from_utf8_lossy(&out.stderr);
        assert!(err.contains("typing fresh C storage in a qsort comparator"), "{err}");
        let control = run("typed", &typed, "interp", release);
        assert!(control.status.success() && control.stdout.is_empty(), "{control:?}");
    }
}
