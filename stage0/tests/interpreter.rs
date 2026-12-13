//! The reference interpreter against the compiled programs
//! (`docs/design/executable-core.md`, v0.2 gate 2, [sem.diff]): the
//! self-hosted compiler's `interp` and `run` on every run fixture.

mod fixtures;

use std::path::{Path, PathBuf};
use std::process::Command;
use std::sync::OnceLock;
use std::time::Duration;

/// How long the interpreter may run one fixture before the harness stops
/// it. This is for a program it cannot finish at all, which would
/// otherwise hang the test. Most fixtures take well under a second; the
/// longest, `std/map_set.and`, took six alone where this was measured.
const INTERP_LIMIT: Duration = Duration::from_secs(30);

/// The self-hosted compiler, built once by stage0 with `--release`.
fn compiler() -> &'static Path {
    static EXE: OnceLock<PathBuf> = OnceLock::new();
    EXE.get_or_init(|| fixtures::build_stage1("andlang-stage1-interp"))
}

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

/// What the reference interpreter did with one run fixture.
enum Interpreted {
    /// Same output and status as the compiled program and the fixture.
    Same,
    /// Refused as not yet ported (`refused`).
    Pending,
    /// Still running at `INTERP_LIMIT` and stopped: no result to compare.
    TimedOut(String),
    Differs(String),
}

/// Whether the interpreter refused the program: status 3 and, as the last
/// line of standard error, what is not ported yet. The run stops at the
/// first function it calls that has such a form, so the program may have
/// written something before that line.
fn refused(out: &std::process::Output) -> bool {
    let last = out.stderr.split(|b| *b == b'\n').rev().find(|line| !line.is_empty());
    out.status.code() == Some(3) && last.is_some_and(|line| line.starts_with(b"not yet ported: "))
}

/// Compare `interp` with `run`, or `test --interp` with `test`. Both
/// engines must give the fixture's output and status unless refused,
/// and exactly the same bytes as each other ([sem.diff]).
fn interpret_fixture(p: &Path, cache: &Path) -> Option<Interpreted> {
    let h = fixtures::headers(p).unwrap_or_else(|e| panic!("{}: {e}", fixtures::rel(p)));
    if !fixtures::applies_at(&h, fixtures::SELF_HOSTED) {
        return None;
    }
    let command = || {
        let mut c = Command::new(compiler());
        c.current_dir(fixtures::root()).env("ANDLANG_CACHE_DIR", cache);
        c
    };
    let mut interpreted = command();
    let (guest, native) = if h.test_command {
        interpreted.arg("--interp").env("CC", "/nonexistent/andlang-no-cc");
        ("test", "test")
    } else {
        ("interp", "run")
    };
    let interp = match fixtures::observe_within(interpreted, guest, p, &h, INTERP_LIMIT) {
        Ok(Some(o)) => o,
        Ok(None) => return Some(Interpreted::TimedOut(fixtures::rel(p))),
        Err(e) => return Some(Interpreted::Differs(format!("{}: {e}", fixtures::rel(p)))),
    };
    if refused(&interp) {
        return Some(Interpreted::Pending);
    }
    let rel = fixtures::rel(p);
    if let Err(e) = fixtures::check_output(&interp, &h) {
        return Some(Interpreted::Differs(format!("{rel} (interpreted): {e}")));
    }
    let run = match fixtures::observe(command(), native, p, &h) {
        Ok(o) => o,
        Err(e) => return Some(Interpreted::Differs(format!("{rel}: {e}"))),
    };
    if (run.status.code(), &run.stdout, &run.stderr) != (interp.status.code(), &interp.stdout, &interp.stderr)
    {
        return Some(Interpreted::Differs(format!(
            "{rel}: compiled {:?} {} {}, interpreted {:?} {} {}",
            run.status.code(),
            fixtures::show(&run.stdout),
            fixtures::show(&run.stderr),
            interp.status.code(),
            fixtures::show(&interp.stdout),
            fixtures::show(&interp.stderr)
        )));
    }
    Some(Interpreted::Same)
}

/// The run fixtures the interpreter starts and cannot finish within
/// `INTERP_LIMIT`: neither identical nor refused, and listed by name so
/// that the set cannot grow unnoticed. There are none. `std/map_set.and`
/// was one while `Map.remove` rebuilt the table on every call: it removes
/// 50000 of a map's 100000 entries.
const TOO_SLOW: [&str; 0] = [];

/// The executable core, so far (`docs/design/executable-core.md`, v0.2
/// gate 2): every run fixture the interpreter does not refuse as not yet
/// ported, and finishes, gives exactly the compiled program's output and
/// status. The count only grows as the lowering and interpreter cover
/// more forms.
#[test]
fn interpreter_matches_compiled_run_fixtures() {
    let root = fixtures::root();
    let mut programs = Vec::new();
    fixtures::collect(&root.join("tests").join("run"), &mut programs);
    let cache = Path::new(env!("CARGO_TARGET_TMPDIR")).join("andlang-interp-cache");
    let mut results = par_map(&programs, |p| interpret_fixture(p, &cache));
    let rerun = watchdog::rerun_alone(&mut results, &cache);
    let same = results.iter().filter(|r| matches!(r, Interpreted::Same)).count();
    let pending = results.iter().filter(|r| matches!(r, Interpreted::Pending)).count();
    let differ: Vec<&String> =
        results.iter().filter_map(|r| if let Interpreted::Differs(d) = r { Some(d) } else { None }).collect();
    let mut slow: Vec<&str> = results
        .iter()
        .filter_map(|r| if let Interpreted::TimedOut(f) = r { Some(f.as_str()) } else { None })
        .collect();
    slow.sort_unstable();
    eprintln!(
        "interp: {same} run fixtures identical, {pending} not yet interpreted, {} stopped as too slow, {} different",
        slow.len(),
        differ.len()
    );
    assert!(differ.is_empty(), "{}", differ.iter().map(|d| d.as_str()).collect::<Vec<_>>().join("\n"));
    assert_eq!(slow, TOO_SLOW, "run fixtures the interpreter did not finish (run again alone: {rerun:?})");
    assert_eq!(same + pending + slow.len(), 567, "applicable run fixtures");
    assert_eq!(same, 561, "run fixtures identical when interpreted");
}

/// Contracts are checked at the level the program is built with (2 all,
/// 1 safety, 0 none; `--release` defaults to safety): the interpreter
/// and the compiled program agree at each level on the contract fixtures
/// the interpreter runs.
#[test]
fn contract_levels_match_compiled() {
    let levels: &[&[&str]] = &[&["--release"], &["--contracts=safety"], &["--contracts=none"]];
    assert_eq!(builds_match("contract", levels), 42, "contract fixture runs compared");
}

/// A loop over a sequence costs the interpreter its length, not its
/// length squared. `for x in xs`, `xs.iter()` and a slice indexed in a
/// `while` once copied the whole sequence for every element; the fixtures
/// are too short to show that, so this program has 50000 elements.
/// Measured when the copies were removed: 8000 elements took 4.73 seconds
/// of processor time before and 0.06 after, and 80000 took 0.32 after.
#[test]
fn loops_over_a_sequence_cost_its_length() {
    const PROGRAM: &str = "fn total(xs: [u64]) -> u64 {
    var t: u64 = 0
    var i: usize = 0
    while i < xs.len() {
        t += xs[i]
        i += 1
    }
    t
}

fn main() {
    var xs: List[u64] = List.new()
    for i in 0..50000u64 {
        xs.push(i)
    }
    var t: u64 = 0
    for x in xs {
        t += x
    }
    for y in xs.iter() {
        t += y
    }
    println(\"{t} {total(xs[..])}\")
}
";
    let dir = Path::new(env!("CARGO_TARGET_TMPDIR")).join("andlang-interp-cost");
    std::fs::create_dir_all(&dir).unwrap();
    let program = dir.join("loops.and");
    std::fs::write(&program, PROGRAM).unwrap();
    let mut command = Command::new(compiler());
    command.current_dir(fixtures::root()).env("ANDLANG_CACHE_DIR", dir.join("cache"));
    let headers = fixtures::Headers::default();
    let out = fixtures::observe_within(command, "interp", &program, &headers, INTERP_LIMIT)
        .unwrap()
        .unwrap_or_else(|| panic!("the interpreter was still running after {INTERP_LIMIT:?}"));
    assert!(out.status.success(), "{}", fixtures::show(&out.stderr));
    assert_eq!(fixtures::show(&out.stdout), fixtures::show(b"2499950000 1249975000\n"));
}

/// The program of `borrows_have_the_compiled_addresses`.
const ADDRESSES: &str = r#"struct Pair { a: i64, b: i64 }

fn same_array(xs: [i64; 3], p: *i64) -> bool {
    unsafe { std.ptr.addr_of(xs[0]) == p }
}

fn same_struct(s: Pair, p: *i64) -> bool {
    unsafe { std.ptr.addr_of(s.a) == p }
}

fn same_borrowing(s: Pair, p: *i64) -> ref i64 {
    if unsafe { std.ptr.addr_of(s.a) == p } { s.a } else { s.b }
}

fn make() -> [i64; 3] { [4, 5, 6] }

struct Cell { v: i64, w: [i64; 2] }

struct Outer { cell: Cell, n: i64 }

fn get(c: Cell) -> ref i64 { c.v }

fn opt(c: Cell, some: bool) -> Option[ref i64] {
    if some { Some(c.v) } else { None }
}

// Takes `x` by pointer, since the result may borrow from it, and says
// whether that is `p`.
fn at(x: i64, p: *i64) -> ref i64 {
    println("{unsafe { std.ptr.addr_of(x) } == p}")
    x
}

fn via(f: fn([i64; 3], *i64) -> bool, xs: [i64; 3], p: *i64) -> bool { f(xs, p) }

fn main() {
    const xs = [1, 2, 3]
    const s = Pair { a: 10, b: 20 }
    const grid = [[1, 2, 3], [4, 5, 6]]
    const px = unsafe { std.ptr.addr_of(xs[0]) }
    const ps = unsafe { std.ptr.addr_of(s.a) }
    const pg = unsafe { std.ptr.addr_of(grid[1][0]) }
    println("{same_array(xs, px)} {same_struct(s, ps)} {same_borrowing(s, ps)}")
    println("{same_array(grid[1], pg)} {same_array(grid[0], pg)} {same_array(make(), px)}")
    const closure = (ys: [i64; 3], p: *i64) => unsafe { std.ptr.addr_of(ys[0]) == p }
    const borrowing = (t: Pair, p: *i64) => if unsafe { std.ptr.addr_of(t.a) == p } { t.a } else { t.b }
    println("{via(same_array, xs, px)} {via(closure, xs, px)} {closure(grid[1], pg)} {borrowing(s, ps)}")
    // A `ref` binding is its place, with the index it had when bound.
    var i: usize = 0
    ref r = xs[i]
    i = 2
    ref whole = s
    const pr = unsafe { std.ptr.addr_of(r) }
    const pw = unsafe { std.ptr.addr_of(whole.a) }
    println("{r} {xs[i]} {pr == px} {pw == ps}")
    // A reference held as a value is the address of its place.
    const o = Outer { cell: Cell { v: 7, w: [8, 9] }, n: 3 }
    const pv = unsafe { std.ptr.addr_of(o.cell.v) }
    const pn = unsafe { std.ptr.addr_of(o.n) }
    const held = get(o.cell)
    ref again = held
    println("{at(held, pv)} {at(again, pv)}")
    if opt(o.cell, true) is Some(x) {
        println("{at(x, pv)}")
    }
    // A pattern binding of a type that is not copy is the matched part;
    // one of a copy type is a copy.
    match o {
        Outer { cell, n } => println("{at(cell.v, pv)} {at(n, pn)}"),
    }
    // An element of a view, and the variable of a loop over one, is the
    // element viewed.
    const p1 = unsafe { std.ptr.addr_of(xs[1]) }
    const tail = xs[1..]
    println("{at(tail[0], p1)}")
    for x in tail {
        println("{at(x, p1)}")
    }
}
"#;

/// A borrow has the address it has in the compiled program. A borrowed
/// parameter the compiled program takes by pointer (an array, and every
/// borrowed parameter of a function whose result may borrow from its
/// parameters; emit_types.and `param_by_pointer`) is the caller's value,
/// and one taken by value is a copy at another address. A `ref` binding
/// is its place, and a reference held as a value is the address of its
/// place. A pattern binding of a type that is not copy is the matched
/// part, and one of a copy type a copy. An element of a view, and the
/// variable of a loop over one, is the element viewed. The language
/// leaves a parameter's address open for copy values ([own.param]), so
/// this compares the interpreter with the compiled program and is not a
/// run fixture.
#[test]
fn borrows_have_the_compiled_addresses() {
    let dir = Path::new(env!("CARGO_TARGET_TMPDIR")).join("andlang-interp-addresses");
    std::fs::create_dir_all(&dir).unwrap();
    let program = dir.join("borrowed_addresses.and");
    std::fs::write(&program, ADDRESSES).unwrap();
    let observe = |command: &str| {
        Command::new(compiler())
            .current_dir(fixtures::root())
            .env("ANDLANG_CACHE_DIR", dir.join("cache"))
            .args([command, "--error-format=short"])
            .arg(&program)
            .output()
            .unwrap_or_else(|e| panic!("{command}: {e}"))
    };
    let (run, interp) = (observe("run"), observe("interp"));
    assert!(run.status.success(), "{}", fixtures::show(&run.stderr));
    const EXPECTED: &[u8] = b"true false 10\ntrue false false\ntrue true true 20\n1 3 true true\ntrue\ntrue\n7 7\ntrue\n7\ntrue\nfalse\n7 3\ntrue\n2\ntrue\n2\nfalse\n3\n";
    assert_eq!(fixtures::show(&run.stdout), fixtures::show(EXPECTED));
    assert_eq!(
        (run.status.code(), fixtures::show(&run.stdout), fixtures::show(&run.stderr)),
        (interp.status.code(), fixtures::show(&interp.stdout), fixtures::show(&interp.stderr)),
        "compiled, interpreted"
    );
}

/// Where the compiled program has undefined behavior, the interpreter
/// stops and says so, where it can tell: it does not run on as if the
/// program were defined. These two programs are not run fixtures, since
/// the compiled program has no answer to compare; each compiles, and both
/// compilers printed a stale value for it when this was written.
#[test]
fn undefined_behavior_stops_the_interpreter() {
    const STALE_PAYLOAD: &str = r#"// Not a defined program: it reads through a pointer into the payload of a
// variant the value no longer is ([ub.deref]).
fn main() {
    var out: (u32, String)? = Some((5, "a".to_string()))
    var p: *u32 = std.ptr.null[u32]()
    if out is Some(x) {
        p = unsafe { std.ptr.addr_of(x.0) }
    }
    out = None
    println("{unsafe { *p }}")
}
"#;
    const STATIC_WRITE: &str = r#"// Not a defined program: it writes to an immutable static through a raw pointer.
static LIMIT: i64 = 40

fn main() {
    const p = unsafe { std.ptr.addr_of(LIMIT) as *mut i64 }
    unsafe { *p = 41 }
    println("{LIMIT}")
}
"#;
    let dir = Path::new(env!("CARGO_TARGET_TMPDIR")).join("andlang-interp-undefined");
    std::fs::create_dir_all(&dir).unwrap();
    let cases = [
        ("stale_payload", STALE_PAYLOAD, "an access to a part of a value that is no longer there"),
        ("static_write", STATIC_WRITE, "a write to a static"),
    ];
    for (name, text, what) in cases {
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
        assert_eq!(out.status.code(), Some(101), "{name}: {stderr}");
        assert!(out.stdout.is_empty(), "{name}: {}", fixtures::show(&out.stdout));
        let expected = format!("panic: the interpreter met undefined behavior: {what}\n");
        assert!(stderr.starts_with(&expected), "{name}: {stderr}");
    }
}

/// The text of a `str` or a `String` is a value in the interpreter, not
/// bytes at an address, so a pointer to it is refused by name (here in
/// `main`, so before anything runs), where the compiled program prints
/// `false false false 104 104`. Without the refusal the interpreter would
/// follow the pointer into a value that has no parts.
#[test]
fn a_pointer_to_text_is_refused() {
    const PROGRAM: &str = r#"fn main() {
    const s = "hi"
    const p = s.as_ptr()
    const owned = "there".to_string()
    const q = owned.as_str().as_ptr()
    println("{p.is_null()} {q.is_null()} {p == q} {unsafe { *p }} {unsafe { *q.add(1) }}")
}
"#;
    let dir = Path::new(env!("CARGO_TARGET_TMPDIR")).join("andlang-interp-text-pointer");
    std::fs::create_dir_all(&dir).unwrap();
    let program = dir.join("text_pointer.and");
    std::fs::write(&program, PROGRAM).unwrap();
    let out = Command::new(compiler())
        .current_dir(fixtures::root())
        .env("ANDLANG_CACHE_DIR", dir.join("cache"))
        .args(["interp", "--error-format=short"])
        .arg(&program)
        .output()
        .unwrap();
    let stderr = String::from_utf8_lossy(&out.stderr);
    assert_eq!(out.status.code(), Some(3), "{stderr}");
    assert!(out.stdout.is_empty(), "{}", fixtures::show(&out.stdout));
    assert!(stderr.starts_with("not yet ported: interpreting a pointer to the bytes of text"), "{stderr}");
}

/// A function of the runtime that `std` declares is run by calling it
/// (a host binding). An error it reports reaches the program with the
/// operating system's code and message, which differ between systems, so
/// this compares the interpreter with the compiled program on the same
/// input and is not a run fixture.
#[test]
fn host_bindings_match_compiled() {
    const PROGRAM: &str = r#"import std.io

fn main() {
    var line = String.from("kept")
    match io.stdin().read_line(mut line) {
        Ok(n) => println("read {n}"),
        Err(e) => println("{e} | {e.code()} | {line}"),
    }
    var rest = String.new()
    match io.stdin().read_to_string(mut rest) {
        Ok(n) => println("then {n} [{rest}]"),
        Err(e) => println("then {e.code() == 0}"),
    }
}
"#;
    let dir = Path::new(env!("CARGO_TARGET_TMPDIR")).join("andlang-interp-host");
    std::fs::create_dir_all(&dir).unwrap();
    let program = dir.join("host_error.and");
    std::fs::write(&program, PROGRAM).unwrap();
    let observe = |command: &str| {
        let mut child = Command::new(compiler())
            .current_dir(fixtures::root())
            .env("ANDLANG_CACHE_DIR", dir.join("cache"))
            .args([command, "--error-format=short"])
            .arg(&program)
            .stdin(std::process::Stdio::piped())
            .stdout(std::process::Stdio::piped())
            .stderr(std::process::Stdio::piped())
            .spawn()
            .unwrap_or_else(|e| panic!("{command}: {e}"));
        std::io::Write::write_all(&mut child.stdin.take().unwrap(), b"bad \xff line\nmore\n").unwrap();
        child.wait_with_output().unwrap()
    };
    let (run, interp) = (observe("run"), observe("interp"));
    assert!(run.status.success(), "{}", fixtures::show(&run.stderr));
    let printed = String::from_utf8_lossy(&run.stdout);
    assert!(printed.contains(" | kept\nthen 5 [more\n]\n"), "{printed}");
    assert_eq!(
        (run.status.code(), fixtures::show(&run.stdout), fixtures::show(&run.stderr)),
        (interp.status.code(), fixtures::show(&interp.stdout), fixtures::show(&interp.stderr)),
        "compiled, interpreted"
    );
}

/// The environment is the interpreter's own, so a variable that is set
/// reaches the interpreted program as it reaches the compiled one. A run
/// fixture cannot set one, so this compares the two on the same program.
#[test]
fn the_environment_matches_compiled() {
    const PROGRAM: &str = r#"import std.env

fn main() {
    const set = "ANDLANG_INTERP_TEST_SET"
    const empty = "ANDLANG_INTERP_TEST_EMPTY"
    const unset = "ANDLANG_INTERP_TEST_UNSET"
    for name in [set, empty, unset] {
        match env.get(name) {
            Some(v) => println("{name} [{v}] {v.len()}"),
            None => println("{name} is not set"),
        }
    }
    println("{env.args().len()}")
}
"#;
    let dir = Path::new(env!("CARGO_TARGET_TMPDIR")).join("andlang-interp-env");
    std::fs::create_dir_all(&dir).unwrap();
    let program = dir.join("env_set.and");
    std::fs::write(&program, PROGRAM).unwrap();
    let observe = |command: &str| {
        Command::new(compiler())
            .current_dir(fixtures::root())
            .env("ANDLANG_CACHE_DIR", dir.join("cache"))
            .env("ANDLANG_INTERP_TEST_SET", "a b=c \u{e9}")
            .env("ANDLANG_INTERP_TEST_EMPTY", "")
            .env_remove("ANDLANG_INTERP_TEST_UNSET")
            .args([command, "--error-format=short"])
            .arg(&program)
            .output()
            .unwrap_or_else(|e| panic!("{command}: {e}"))
    };
    let (run, interp) = (observe("run"), observe("interp"));
    assert_eq!(
        String::from_utf8_lossy(&run.stdout),
        "ANDLANG_INTERP_TEST_SET [a b=c \u{e9}] 8\nANDLANG_INTERP_TEST_EMPTY [] 0\n\
         ANDLANG_INTERP_TEST_UNSET is not set\n1\n"
    );
    assert_eq!(
        (run.status.code(), fixtures::show(&run.stdout), fixtures::show(&run.stderr)),
        (interp.status.code(), fixtures::show(&interp.stdout), fixtures::show(&interp.stderr)),
        "compiled, interpreted"
    );
}

/// A foreign function that is not a runtime function declared by `std`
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
    const callback = unmodeled_probe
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

const REFUSAL_REACHED: &str = r#"fn one() -> i32 { 1 }

fn first_byte(s: str) -> u8 {
    const p = s.as_ptr()
    unsafe { *p }
}

fn main() {
    println("before {one()}")
    const text = "hi"
    println("{first_byte(text)}")
    println("after")
}
"#;

const REFUSAL_NOT_REACHED: &str = r#"import std.env

fn first_byte(s: str) -> u8 {
    const p = s.as_ptr()
    unsafe { *p }
}

fn main() {
    const text = "hi"
    const scale = 3
    const pick = (n: usize) => {
        const p = text.as_ptr()
        (unsafe { *p }) as usize * scale + n
    }
    if env.args().len() > 1 {
        println("{first_byte(text)} {pick(1)}")
    }
    println("done {env.args().len()}")
}
"#;

const REFUSAL_IN_CLOSURE: &str = r#"fn one() -> usize { 1 }

fn main() {
    const text = "hi"
    const scale = 3
    const pick = (n: usize) => {
        const p = text.as_ptr()
        (unsafe { *p }) as usize * scale + n
    }
    println("made {one()}")
    println("{pick(1)}")
    println("after")
}
"#;

/// A function with a form the interpreter does not run yet stops the run
/// when it is called, and not before: what the program did until then
/// has happened, and a run that never calls the function is not refused.
/// A closure is refused the same way. In the core such a function has its
/// parameters and one block, which refuses.
#[test]
fn a_refusal_is_at_the_function_reached() {
    const WHAT: &str = "not yet ported: interpreting a pointer to the bytes of text (in function 1)\n";
    let dir = Path::new(env!("CARGO_TARGET_TMPDIR")).join("andlang-interp-refusal");
    std::fs::create_dir_all(&dir).unwrap();
    let observe = |command: &str, name: &str, text: &str, args: &[&str]| {
        let program = dir.join(format!("{name}.and"));
        std::fs::write(&program, text).unwrap();
        Command::new(compiler())
            .current_dir(fixtures::root())
            .env("ANDLANG_CACHE_DIR", dir.join("cache"))
            .args([command, "--error-format=short"])
            .arg(&program)
            .arg("--")
            .args(args)
            .output()
            .unwrap_or_else(|e| panic!("{name}: {e}"))
    };
    let none: &[&str] = &[];
    for (name, text, args, printed, what) in [
        ("refusal_reached", REFUSAL_REACHED, none, "before 1\n", WHAT),
        ("refusal_in_closure", REFUSAL_IN_CLOSURE, none, "made 1\n", WHAT),
        (
            "refusal_not_reached",
            REFUSAL_NOT_REACHED,
            &["x"][..],
            "",
            &WHAT.replace("function 1", "function 0"),
        ),
    ] {
        let out = observe("interp", name, text, args);
        assert!(refused(&out), "{name}: {:?} {}", out.status.code(), fixtures::show(&out.stderr));
        assert_eq!(String::from_utf8_lossy(&out.stdout), printed, "{name}");
        assert_eq!(String::from_utf8_lossy(&out.stderr), what, "{name}");
    }
    let run = observe("run", "refusal_not_reached", REFUSAL_NOT_REACHED, none);
    let interp = observe("interp", "refusal_not_reached", REFUSAL_NOT_REACHED, none);
    assert_eq!(String::from_utf8_lossy(&run.stdout), "done 1\n");
    assert_eq!(
        (run.status.code(), fixtures::show(&run.stdout), fixtures::show(&run.stderr)),
        (interp.status.code(), fixtures::show(&interp.stdout), fixtures::show(&interp.stderr)),
        "compiled, interpreted"
    );
    let core = observe("core", "refusal_in_closure", REFUSAL_IN_CLOSURE, none);
    let dump = String::from_utf8_lossy(&core.stdout);
    let stub =
        "  fn 1 main.closure source=1 params=[s0 s1] env slots=2 values=0 entry=0\n    block 0\n      \
                refuse(\"a pointer to the bytes of text\")\n";
    assert!(core.status.success() && dump.contains(stub), "{dump}");
}

/// The interpreter runs the compiler (`docs/design/contract-pilot.md`,
/// step 1): interpreted, the compiler's `lex` prints what the compiled
/// compiler's prints. The first two sources have raw and multi-line
/// strings, which are lexed through `Lexer.bytes_at`. The functions of the
/// compiler the interpreter cannot run (those that call C's `realpath`,
/// `atof` and `strtof`, and its own host bindings) are not called by
/// `lex`.
#[test]
fn the_interpreter_runs_the_compilers_lexer() {
    let cache = Path::new(env!("CARGO_TARGET_TMPDIR")).join("andlang-interp-lexer-cache");
    for (source, strings) in [
        ("tests/run/escapes.and", true),
        ("tests/run/string/strings.and", true),
        ("compiler/src/lexer.and", false),
    ] {
        let observe = |args: &[&str]| {
            Command::new(compiler())
                .current_dir(fixtures::root())
                .env("ANDLANG_CACHE_DIR", &cache)
                .args(args)
                .arg(source)
                .output()
                .unwrap_or_else(|e| panic!("{source}: {e}"))
        };
        let compiled = observe(&["lex"]);
        let interpreted = observe(&["interp", "--error-format=short", "compiler", "--", "lex"]);
        let tokens = String::from_utf8_lossy(&compiled.stdout);
        assert!(compiled.status.success() && !tokens.is_empty(), "{source}");
        assert_eq!(tokens.contains(" str raw ") && tokens.contains(" str multiline "), strings, "{source}");
        assert_eq!(
            (compiled.status.code(), &compiled.stdout, fixtures::show(&compiled.stderr)),
            (interpreted.status.code(), &interpreted.stdout, fixtures::show(&interpreted.stderr)),
            "{source}: compiled, interpreted"
        );
    }
}

const CLAUSES_MAIN: &str = r#"import std.env
import self.other

trait Area {
    fn size(self) -> i64
        ensures result >= 0
}

trait Mass {
    fn size(self) -> i64
        ensures result >= 1

    fn double(self) -> i64
        ensures result >= 2
    {
        Mass.size(self) * 2
    }
}

struct Tile { side: i64 }
    invariant side >= 0
    invariant side < 100

impl Area for Tile {
    fn size(self) -> i64
        ensures result == self.side * self.side
    {
        self.side * self.side
    }
}

impl Mass for Tile {
    fn size(self) -> i64
        ensures result == self.side + 1
    {
        self.side + 1
    }
}

impl Tile {
    pub fn grown(self) -> Tile { Tile { side: self.side + 1 } }
}

fn clamp(x: i64) -> i64
    requires x >= 0
    requires x < 1000
    ensures result <= 5
    ensures result >= 0
{
    if x > 5 { 5 } else { x }
}

fn count[T](xs: [T]) -> usize
    ensures result == xs.len()
    ensures result < 100
{
    xs.len()
}

fn main() {
    const t = Tile { side: 3 }
    const ints = [1, 2, 3]
    const flags = [true, false]
    println("{Area.size(t)} {Mass.size(t)} {t.double()} {t.grown().side}")
    println("{clamp(7)} {other.clamp(70)} {count(ints[..])} {count(flags[..])}")
    if env.args().len() > 1 {
        println("{clamp(2000)}")
    }
}
"#;

const CLAUSES_OTHER: &str = r#"pub fn clamp(x: i64) -> i64
    requires x >= 0
    ensures result <= 10
{
    if x > 10 { 10 } else { x }
}
"#;

/// The clauses of `CLAUSES_MAIN` and `CLAUSES_OTHER`, as `andlang core`
/// lists them.
const CLAUSE_TABLE: [&str; 15] = [
    r#"clause 0 invariant.0 of u0:main:Tile "side >= 0""#,
    r#"clause 1 invariant.1 of u0:main:Tile "side < 100""#,
    r#"clause 2 ensures.0 of u0:main:Area.size "result >= 0""#,
    r#"clause 3 ensures.0 of u0:main:Tile.size (impl Area) "result == self.side * self.side""#,
    r#"clause 4 ensures.0 of u0:main:Mass.size "result >= 1""#,
    r#"clause 5 ensures.0 of u0:main:Tile.size (impl Mass) "result == self.side + 1""#,
    r#"clause 6 ensures.0 of u0:main:Mass.double "result >= 2""#,
    r#"clause 7 requires.0 of u0:main:clamp "x >= 0""#,
    r#"clause 8 requires.1 of u0:main:clamp "x < 1000""#,
    r#"clause 9 ensures.0 of u0:main:clamp "result <= 5""#,
    r#"clause 10 ensures.1 of u0:main:clamp "result >= 0""#,
    r#"clause 11 requires.0 of u0:other:clamp "x >= 0""#,
    r#"clause 12 ensures.0 of u0:other:clamp "result <= 10""#,
    r#"clause 13 ensures.0 of u0:main:count "result == xs.len()""#,
    r#"clause 14 ensures.1 of u0:main:count "result < 100""#,
];

/// Each function of that program with contract checks, and the clauses
/// its checks refer to.
const CLAUSE_CHECKS: [&str; 8] = [
    "Tile.size: 0 1 2 3",
    "Tile.size: 0 1 4 5",
    "Tile.double: 6",
    "Tile.grown: 0 1 0 1",
    "clamp: 7 8 9 10",
    "clamp: 11 12",
    "count: 13 14",
    "count: 13 14",
];

/// The clause lines of a core dump, and for each function with contract
/// checks its name (without an instance's number) and their clauses.
fn clause_lines(dump: &str) -> (Vec<String>, Vec<String>) {
    let (mut clauses, mut checks) = (Vec::new(), Vec::<String>::new());
    let mut entered = None;
    for line in dump.lines() {
        if line.starts_with("  clause ") {
            clauses.push(line.trim().to_string());
        } else if let Some(rest) = line.strip_prefix("  fn ") {
            let name = rest.split(' ').nth(1).unwrap_or_default();
            entered = Some(match name.rsplit_once(".g") {
                Some((plain, n)) if n.bytes().all(|b| b.is_ascii_digit()) => plain,
                _ => name,
            });
        } else if let Some(rest) = line.trim().strip_prefix("contract_fail(clause ") {
            if let Some(name) = entered.take() {
                checks.push(format!("{name}:"));
            }
            let clause = rest.split(',').next().unwrap_or_default();
            checks.last_mut().expect("a function").push_str(&format!(" {clause}"));
        }
    }
    (clauses, checks)
}

/// A contract clause has an identity in the core
/// (`docs/design/contract-pilot.md`, decision 2): what declares it, its
/// kind, and its position among the clauses of that kind there. Two
/// functions of one name in two modules, the methods two traits give one
/// type, a trait's clause and an impl's own, and the two invariants of a
/// struct are told apart; an inherited clause is the trait's, wherever
/// it is checked; the instances of a generic function check one clause.
/// Lines added above the declarations change no identity, and a failure
/// is reported with the text of its clause. (The compiled program cannot
/// be compared: two traits' methods of one name do not compile, #47.)
#[test]
fn clauses_have_identities() {
    let dir = Path::new(env!("CARGO_TARGET_TMPDIR")).join("andlang-interp-clauses");
    let package = |name: &str, above: &str| {
        let root = dir.join(name);
        std::fs::create_dir_all(root.join("src")).unwrap();
        let manifest = "[package]\nname = \"clauses\"\nversion = \"0.1.0\"\nedition = \"2027\"\n";
        std::fs::write(root.join("andlang.toml"), manifest).unwrap();
        std::fs::write(root.join("src").join("main.and"), format!("{above}{CLAUSES_MAIN}")).unwrap();
        std::fs::write(root.join("src").join("other.and"), CLAUSES_OTHER).unwrap();
        root
    };
    let observe = |args: &[&str], root: &Path, rest: &[&str]| {
        Command::new(compiler())
            .current_dir(fixtures::root())
            .env("ANDLANG_CACHE_DIR", dir.join("cache"))
            .args(args)
            .arg(root)
            .args(rest)
            .output()
            .unwrap_or_else(|e| panic!("{args:?}: {e}"))
    };
    let (plain, moved) = (package("plain", ""), package("moved", "// moved\n//\n\n"));
    let core = observe(&["core", "--error-format=short"], &plain, &[]);
    assert!(core.status.success(), "{}", fixtures::show(&core.stderr));
    let (clauses, checks) = clause_lines(&String::from_utf8_lossy(&core.stdout));
    assert_eq!(clauses, CLAUSE_TABLE);
    assert_eq!(checks, CLAUSE_CHECKS);
    let core = observe(&["core", "--error-format=short"], &moved, &[]);
    assert_eq!(clause_lines(&String::from_utf8_lossy(&core.stdout)).0, CLAUSE_TABLE, "moved down");
    let run = observe(&["interp", "--error-format=short"], &plain, &["--", "x"]);
    let stderr = String::from_utf8_lossy(&run.stderr);
    assert_eq!(run.status.code(), Some(101), "{stderr}");
    assert!(stderr.starts_with("panic: precondition failed: x < 1000\n  in clamp, called at "), "{stderr}");
}

/// Only a debug build reports the heap allocations still live at exit:
/// the interpreter and a release build agree on the box fixtures.
#[test]
fn release_builds_match_compiled() {
    assert_eq!(builds_match("box", &[&["--release"]]), 8, "release box fixture runs compared");
}

/// Compares the fixtures in `tests/run/{dir}` the interpreter runs,
/// interpreted and compiled, with each set of flags; the runs compared.
fn builds_match(dir: &str, levels: &[&[&str]]) -> usize {
    let root = fixtures::root();
    let mut programs = Vec::new();
    fixtures::collect(&root.join("tests").join("run").join(dir), &mut programs);
    let cache = Path::new(env!("CARGO_TARGET_TMPDIR")).join(format!("andlang-interp-{dir}-cache"));
    let compared = par_map(&programs, |p| {
        let rel = fixtures::rel(p);
        let observe = |command: &str, flags: &[&str]| {
            Command::new(compiler())
                .current_dir(fixtures::root())
                .env("ANDLANG_CACHE_DIR", &cache)
                .arg(command)
                .args(flags)
                .args(["--error-format=short", rel.as_str()])
                .output()
                .unwrap_or_else(|e| panic!("{rel}: {e}"))
        };
        let mut n = 0;
        for flags in levels {
            let interp = observe("interp", flags);
            if refused(&interp) {
                return None;
            }
            let run = observe("run", flags);
            assert_eq!(
                (run.status.code(), fixtures::show(&run.stdout), fixtures::show(&run.stderr)),
                (interp.status.code(), fixtures::show(&interp.stdout), fixtures::show(&interp.stderr)),
                "{rel} with {flags:?}: compiled, interpreted"
            );
            n += 1;
        }
        Some(n)
    });
    compared.iter().sum()
}

/// A defer builds its closures on either exit, but the two exits refer to
/// the same lifted code. Neither another expression nor another generic
/// instance may share those bodies.
#[test]
fn deferred_closure_bodies_are_per_expression_and_instance() {
    let root = fixtures::root();
    let out = Command::new(compiler())
        .current_dir(&root)
        .args(["core", "--error-format=short", "tests/run/closure/deferred_closures.and"])
        .output()
        .unwrap();
    assert!(out.status.success(), "{}", fixtures::show(&out.stderr));
    let dump = String::from_utf8(out.stdout).unwrap();
    let mut instances = Vec::new();
    let mut bodies = std::collections::BTreeMap::new();
    for function in dump.split("\n  fn ").skip(1) {
        let (header, ops) = function.split_once('\n').unwrap();
        let mut fields = header.split_whitespace();
        let (id, name, source) = (fields.next().unwrap(), fields.next().unwrap(), fields.next().unwrap());
        if name.ends_with(".closure") {
            bodies.insert(id, source);
        } else if name.starts_with("visit.g") {
            let targets: Vec<_> = ops
                .lines()
                .filter_map(|line| line.split_once(" = fn_value.f"))
                .map(|(_, tail)| tail.split_once('(').unwrap().0)
                .collect();
            instances.push((source, targets));
        }
    }
    assert_eq!((instances.len(), bodies.len()), (2, 4), "{dump}");
    for (source, ids) in instances {
        assert_eq!(ids.len(), 4);
        assert_ne!(ids[0], ids[1]);
        assert_eq!(ids[..2], ids[2..]);
        assert!(ids.iter().all(|id| bodies.get(id) == Some(&source)));
    }
}

#[path = "interpreter/site_owners.rs"]
mod site_owners;

#[path = "interpreter/check_sites.rs"]
mod check_sites;

#[path = "interpreter/scalar_clauses.rs"]
mod scalar_clauses;

#[path = "interpreter/watchdog.rs"]
mod watchdog;

#[path = "interpreter/test_command.rs"]
mod test_command;

#[path = "interpreter/powf.rs"]
mod powf;
