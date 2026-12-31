//! Calls of foreign functions in the ownership pilot (docs/roadmap/formal-plan.md,
//! the decision of 2026-12-21). A call the rule admits leaves its caller
//! `foreign`, not closed, and the census names the C symbols. The programs
//! are only checked: no foreign function here is linked or run.
mod fixtures;

use std::path::{Path, PathBuf};
use std::process::{Command, Output};
use std::sync::OnceLock;

fn compiler() -> &'static Path {
    static EXE: OnceLock<PathBuf> = OnceLock::new();
    EXE.get_or_init(|| fixtures::build_stage1("andlang-ofr-stage1"))
}

fn run(args: &[&str], name: &str, source: &str) -> Output {
    let file = Path::new(env!("CARGO_TARGET_TMPDIR")).join(format!("ofr_{name}.and"));
    std::fs::write(&file, source).unwrap();
    at(args, &file)
}

fn at(args: &[&str], target: &Path) -> Output {
    Command::new(compiler())
        .args(args)
        .arg("--error-format=short")
        .arg(target)
        .current_dir(fixtures::root())
        .output()
        .unwrap()
}

fn text(out: &Output) -> String {
    assert_eq!(out.status.code(), Some(0), "{}", String::from_utf8_lossy(&out.stderr));
    String::from_utf8_lossy(&out.stdout).into_owned()
}

/// Function `name`'s fate and detail, and the symbols its FOREIGN line has.
fn row(census: &str, name: &str) -> (String, String, String) {
    let end = format!(":{name}");
    let of = |kind: &str, key: usize| {
        census
            .lines()
            .map(|l| l.split('\t').collect::<Vec<_>>())
            .find(|c| c[0] == kind && c[key].ends_with(&end) && c[1] != "generic")
    };
    let c = of("CENSUS", 4).unwrap_or_else(|| panic!("no row for {name}: {census}"));
    (c[1].to_string(), c[3].to_string(), of("FOREIGN", 1).map_or(String::new(), |f| f[2].to_string()))
}

fn is(census: &str, name: &str, want: [&str; 3]) {
    let (a, b, c) = row(census, name);
    assert_eq!([a.as_str(), b.as_str(), c.as_str()], want, "{name}: {census}");
}

/// Each allowed type as a parameter and a result, raw pointers, no
/// parameters, a unit result, `@safe` and `unsafe` calls, and a parser's
/// shape. `oc` accepts each and says what its verdict rests on.
#[test]
fn a_call_of_scalars_and_pointers_is_admitted_under_premises() {
    let programs = [
        ("a_type_i8", "extern \"C\" { @safe fn c_same(x: i8) -> i8 }\nfn main() {\n    const v: i8 = 1\n    const r = c_same(v)\n    println(\"{r}\")\n}\n"),
        ("a_type_i16", "extern \"C\" { @safe fn c_same(x: i16) -> i16 }\nfn main() {\n    const v: i16 = 1\n    const r = c_same(v)\n    println(\"{r}\")\n}\n"),
        ("a_type_i32", "extern \"C\" { @safe fn c_same(x: i32) -> i32 }\nfn main() {\n    const v: i32 = 1\n    const r = c_same(v)\n    println(\"{r}\")\n}\n"),
        ("a_type_i64", "extern \"C\" { @safe fn c_same(x: i64) -> i64 }\nfn main() {\n    const v: i64 = 1\n    const r = c_same(v)\n    println(\"{r}\")\n}\n"),
        ("a_type_isize", "extern \"C\" { @safe fn c_same(x: isize) -> isize }\nfn main() {\n    const v: isize = 1\n    const r = c_same(v)\n    println(\"{r}\")\n}\n"),
        ("a_type_u8", "extern \"C\" { @safe fn c_same(x: u8) -> u8 }\nfn main() {\n    const v: u8 = 1\n    const r = c_same(v)\n    println(\"{r}\")\n}\n"),
        ("a_type_u16", "extern \"C\" { @safe fn c_same(x: u16) -> u16 }\nfn main() {\n    const v: u16 = 1\n    const r = c_same(v)\n    println(\"{r}\")\n}\n"),
        ("a_type_u32", "extern \"C\" { @safe fn c_same(x: u32) -> u32 }\nfn main() {\n    const v: u32 = 1\n    const r = c_same(v)\n    println(\"{r}\")\n}\n"),
        ("a_type_u64", "extern \"C\" { @safe fn c_same(x: u64) -> u64 }\nfn main() {\n    const v: u64 = 1\n    const r = c_same(v)\n    println(\"{r}\")\n}\n"),
        ("a_type_usize", "extern \"C\" { @safe fn c_same(x: usize) -> usize }\nfn main() {\n    const v: usize = 1\n    const r = c_same(v)\n    println(\"{r}\")\n}\n"),
        ("a_type_f32", "extern \"C\" { @safe fn c_same(x: f32) -> f32 }\nfn main() {\n    const v: f32 = 1.0\n    const r = c_same(v)\n    println(\"{r}\")\n}\n"),
        ("a_type_f64", "extern \"C\" { @safe fn c_same(x: f64) -> f64 }\nfn main() {\n    const v: f64 = 1.0\n    const r = c_same(v)\n    println(\"{r}\")\n}\n"),
        ("a_type_bool", "extern \"C\" { @safe fn c_same(x: bool) -> bool }\nfn main() {\n    const v: bool = true\n    const r = c_same(v)\n    println(\"{r}\")\n}\n"),
        ("a_type_char", "extern \"C\" { @safe fn c_same(x: char) -> char }\nfn main() {\n    const v: char = 'a'\n    const r = c_same(v)\n    println(\"{r}\")\n}\n"),
        ("a_type_ptr", "extern \"C\" { fn c_skip(p: *u8) -> *u8 }\nfn main() {\n    const t = \"ab\"\n    const p = unsafe { c_skip(t.as_ptr()) }\n    println(\"{p.is_null()}\")\n}\n"),
        ("a_type_mut_ptr", "extern \"C\" { fn c_fill(p: *mut i32) }\nfn main() {\n    var n: i32 = 0\n    unsafe { c_fill(std.ptr.addr_of_mut(mut n)) }\n    println(\"{n}\")\n}\n"),
        ("a_type_unit", "extern \"C\" { @safe fn c_tick(n: i32) }\nfn main() {\n    c_tick(1)\n    println(\"ok\")\n}\n"),
        ("a_no_params", "extern \"C\" { @safe fn c_now() -> i64 }\nfn main() { println(\"{c_now()}\") }\n"),
        ("o_move_fine", "extern \"C\" { @safe fn c_same(n: usize) -> i32 }\nfn size(take s: String) -> usize { s.len() }\nfn main() {\n    const s = \"gone\".to_string()\n    println(\"{c_same(size(take s))}\")\n}\n"),
        ("f32", "type Bytes = *u8\nextern \"C\" { fn strtof(p: *u8, last: *mut *u8) -> f32 }\nfn parse(s: str) -> f64 {\n    const text = CString.new(s).unwrap()\n    unsafe { strtof(text.as_ptr(), std.ptr.null[Bytes]()) as f64 }\n}\nfn main() {\n    const x = parse(\"12.5\")\n    println(\"{x}\")\n}\n"),
    ];
    for (name, source) in programs {
        let census = text(&run(&["oc-census"], name, source));
        let (what, detail, symbols) = row(&census, "main");
        assert_eq!((what.as_str(), detail.as_str()), ("valid", "foreign"), "{name}: {census}");
        assert!(
            !symbols.is_empty() && census.contains("; valid under foreign premises "),
            "{name}: {census}"
        );
        let out = run(&["oc"], name, source);
        assert!(text(&out).contains("main_rows result after = true."), "{name}");
        let note = format!("under premises about the foreign functions {symbols}");
        assert!(String::from_utf8_lossy(&out.stderr).contains(&note), "{name}");
        // The older lowering keeps its refusal.
        assert_eq!(run(&["og"], name, source).status.code(), Some(3), "{name}");
    }
}

/// What the rule leaves out stays refused, for that reason: other types,
/// a mode, a result of `Never`, a wrong declaration of a runtime function,
/// and any foreign call where a source defines an `extern "C"` body.
#[test]
fn other_foreign_calls_stay_refused() {
    let programs = [
        ("r_repr_c_plain", "a call of a function outside the graph", "@repr(C)\nstruct Point { x: i32, y: i32 }\nextern \"C\" { @safe fn c_norm(p: Point) -> i32 }\nfn main() {\n    const p = Point { x: 1, y: 2 }\n    println(\"{c_norm(p)}\")\n}\n"),
        ("r_repr_c_result", "a call of a function outside the graph", "@repr(C)\nstruct Point { x: i32, y: i32 }\nextern \"C\" { @safe fn c_origin() -> Point }\nfn main() {\n    const p = c_origin()\n    println(\"{p.x}\")\n}\n"),
        ("r_take_scalar", "a call of a function outside the graph", "extern \"C\" { @safe fn c_eat(take n: i32) -> i32 }\nfn main() { println(\"{c_eat(1)}\") }\n"),
        ("r_never", "a call of a function outside the graph", "extern \"C\" { @safe fn c_stop(n: i32) -> Never }\nfn main() {\n    println(\"x\")\n    c_stop(1)\n}\n"),
        ("r_extern_body_unused", "a call of a function outside the graph", "extern \"C\" { @safe fn c_same(x: i32) -> i32 }\nextern \"C\" fn spare() -> i32 { 42 }\nfn main() { println(\"{c_same(1)}\") }\n"),
        ("cfn", "a call whose result borrows", "extern \"C\" {\n    fn hook(cb: extern \"C\" fn(i32) -> i32)\n    fn get_cb() -> extern \"C\" fn(i32) -> i32\n}\nfn main() { unsafe { hook(get_cb()) } }\n"),
        ("cfn_param", "a call of a function outside the graph", "extern \"C\" { @safe fn hook(cb: extern \"C\" fn(i32) -> i32) }\nfn give(cb: extern \"C\" fn(i32) -> i32) { hook(cb) }\nfn main() { println(\"x\") }\n"),
        ("cfn_body", "a call of a function outside the graph", "extern \"C\" { @safe fn hook(cb: extern \"C\" fn(i32) -> i32) }\nextern \"C\" fn twice(x: i32) -> i32 { x * 2 }\nfn main() { hook(twice) }\n"),
        ("w_wrong_types", "with other types than the library's", "extern \"C\" { fn and_rt_cstr_len(x: i32) -> i32 }\nfn main() {\n    const x = unsafe { and_rt_cstr_len(3) }\n    println(\"{x}\")\n}\n"),
    ];
    for (name, why, source) in programs {
        let out = run(&["oc"], name, source);
        let err = String::from_utf8_lossy(&out.stderr);
        assert!(out.status.code() == Some(3) && err.contains(why), "{name}: {err}");
        assert!(!text(&run(&["oc-census"], name, source)).contains("FOREIGN"), "{name}");
    }
    // `--lib` has no pilot command at all.
    assert_eq!(run(&["oc", "--lib"], "lib", "fn main() {}\n").status.code(), Some(2));
}

/// The body may be in a module of a package that nothing calls. Without
/// it the same package is admitted.
#[test]
fn an_unused_c_body_in_a_package_closes_the_rule() {
    let dir = Path::new(env!("CARGO_TARGET_TMPDIR")).join("ofr_package");
    std::fs::create_dir_all(dir.join("src")).unwrap();
    std::fs::write(
        dir.join("andlang.toml"),
        "[package]\nname = \"app\"\nversion = \"0.1.0\"\nedition = \"2027\"\n",
    )
    .unwrap();
    let main = "import self.spare\nextern \"C\" { @safe fn c_same(x: i32) -> i32 }\nfn main() { println(\"{c_same(1)}\") }\n";
    std::fs::write(dir.join("src/main.and"), main).unwrap();
    for (head, want) in [
        ("extern \"C\" ", ["refused", "oc: a call of a function outside the graph", ""]),
        ("", ["valid", "foreign", "c_same"]),
    ] {
        std::fs::write(dir.join("src/spare.and"), format!("{head}fn never_called() -> i32 {{ 42 }}\n"))
            .unwrap();
        is(&text(&at(&["oc-census"], &dir)), "main", want);
    }
}

/// The caller's own operations are checked as at any call: a conflict
/// with a live loan and a use after a move are rejected.
#[test]
fn the_callers_operations_are_still_checked() {
    let programs = [
        ("o_live_loan", "E0601", "extern \"C\" { @safe fn c_two(a: usize, b: usize) -> i32 }\nfn grow(mut s: String) -> usize { s.push_str(\"x\"); s.len() }\nfn main() {\n    var s = \"hey\".to_string()\n    const view = s.as_str()\n    const r = c_two(1, grow(mut s))\n    println(\"{view} {r}\")\n}\n"),
        ("o_move_unused_result", "E0505", "extern \"C\" { @safe fn c_same(n: usize) -> i32 }\nfn size(take s: String) -> usize { s.len() }\nfn main() {\n    const s = \"gone\".to_string()\n    const _ = c_same(size(take s))\n    println(\"{s}\")\n}\n"),
        ("f_parse_float_after_move", "E0505", "extern \"C\" {\n    fn atof(s: *u8) -> f64\n}\nfn eat(take s: String) -> usize { s.len() }\nfn parse_float(take text: String) -> f64 {\n    const n = eat(take text)\n    const c = CString.new(text.as_str()).unwrap()\n    println(\"{n}\")\n    unsafe { atof(c.as_ptr()) }\n}\nfn main() {\n    const v = parse_float(\"2.5\".to_string())\n    println(\"{v}\")\n}\n"),
    ];
    for (name, code, source) in programs {
        let check = run(&["check"], name, source);
        assert!(String::from_utf8_lossy(&check.stderr).contains(code), "{name}");
        assert!(text(&run(&["oc"], name, source)).contains("main_rows result after = false."), "{name}");
    }
}

/// Symbols are the union over what a function reaches, though stand-ins
/// of one shape are shared. A rejected or open function keeps its fate.
#[test]
fn the_census_names_the_symbols_each_function_reaches() {
    let two = text(&run(&["oc-census"], "two", "extern \"C\" {\n    @safe fn c_one(x: usize) -> usize\n    @safe fn c_two(x: usize) -> usize\n}\nfn lib_shape(s: String) -> usize { s.len() }\nfn wrap_one(x: usize) -> usize { c_one(x) }\nfn wrap_two(x: usize) -> usize { c_two(x) }\nfn both(x: usize) -> usize { wrap_one(x) + wrap_two(x) }\nfn main() {\n    const s = \"ab\".to_string()\n    println(\"{both(1)} {lib_shape(s)}\")\n}\n"));
    is(&two, "lib_shape", ["valid", "", ""]);
    is(&two, "wrap_one", ["valid", "foreign", "c_one"]);
    is(&two, "wrap_two", ["valid", "foreign", "c_two"]);
    is(&two, "main", ["valid", "foreign", "c_one,c_two"]);
    let pair = text(&run(&["oc-census"], "pair", "extern \"C\" {\n    @safe fn c_one(x: i64) -> i64\n    @safe fn c_two(x: i64) -> i64\n}\nfn even(n: i64) -> i64 { if n <= 0 { c_one(n) } else { odd(n - 1) } }\nfn odd(n: i64) -> i64 { if n <= 0 { c_two(n) } else { even(n - 1) } }\nfn main() { println(\"{even(4)}\") }\n"));
    is(&pair, "even", ["valid", "foreign", "c_one,c_two"]);
    is(&pair, "odd", ["valid", "foreign", "c_one,c_two"]);
    let instance = text(&run(&["oc-census"], "instance", "extern \"C\" { @safe fn c_one(x: i64) -> i64 }\nfn through[T](take x: T, n: i64) -> (T, i64) { (x, c_one(n)) }\nfn main() {\n    const (a, b) = through(true, 1)\n    println(\"{a} {b}\")\n}\n"));
    // Both the called instance and its definition check reach c_one.
    is(&instance, "through", ["valid", "foreign", "c_one"]);
    is(&instance, "main", ["valid", "foreign", "c_one"]);
    let conditional = instance.lines().filter(|line| {
        line.starts_with("CENSUS\tvalid\t")
            && line.contains("\tforeign\t")
            && line.ends_with(":through\tinstance")
    });
    assert_eq!(conditional.count(), 2, "{instance}");
    assert!(instance.contains("valid under foreign premises 3"), "{instance}");
    let rejected = text(&run(&["oc-census"], "rejected", "extern \"C\" { @safe fn c_one(x: i64) -> i64 }\nfn eat(take s: String) -> i64 { s.len() as! i64 }\nfn bad() -> i64 {\n    const s = \"a\".to_string()\n    const n = c_one(eat(take s))\n    n + (s.len() as! i64)\n}\nfn main() { println(\"{bad()}\") }\n"));
    assert_eq!((row(&rejected, "bad").0.as_str(), row(&rejected, "bad").2.as_str()), ("rejected", "c_one"));
    is(&rejected, "main", ["valid", "open", "c_one"]);
    let open = text(&run(&["oc-census"], "open", "extern \"C\" { @safe fn c_one(x: i64) -> i64 }\nfn ranged(n: i64) -> i64 {\n    match n {\n        k @ 1..=3 => k,\n        _ => 0,\n    }\n}\nfn opened(n: i64) -> i64 { ranged(n) + c_one(n) }\nfn main() { println(\"{opened(2)}\") }\n"));
    is(&open, "opened", ["valid", "open", "c_one"]);
}

/// Merged shards print the same symbols and details as a serial run.
#[test]
fn foreign_lines_survive_sharding() {
    let programs = [
        ("s_two_symbols", "extern \"C\" {\n    @safe fn c_one(x: usize) -> usize\n    @safe fn c_two(x: usize) -> usize\n}\nfn lib_shape(s: String) -> usize { s.len() }\nfn wrap_one(x: usize) -> usize { c_one(x) }\nfn wrap_two(x: usize) -> usize { c_two(x) }\nfn both(x: usize) -> usize { wrap_one(x) + wrap_two(x) }\nfn main() {\n    const s = \"ab\".to_string()\n    println(\"{both(1)} {lib_shape(s)}\")\n}\n"),
        ("s_recursive_pair", "extern \"C\" {\n    @safe fn c_one(x: i64) -> i64\n    @safe fn c_two(x: i64) -> i64\n}\nfn even(n: i64) -> i64 { if n <= 0 { c_one(n) } else { odd(n - 1) } }\nfn odd(n: i64) -> i64 { if n <= 0 { c_two(n) } else { even(n - 1) } }\nfn main() { println(\"{even(4)}\") }\n"),
        ("s_rejected_caller", "extern \"C\" { @safe fn c_one(x: i64) -> i64 }\nfn eat(take s: String) -> i64 { s.len() as! i64 }\nfn bad() -> i64 {\n    const s = \"a\".to_string()\n    const n = c_one(eat(take s))\n    n + (s.len() as! i64)\n}\nfn main() { println(\"{bad()}\") }\n"),
        ("s_open_caller", "extern \"C\" { @safe fn c_one(x: i64) -> i64 }\nfn ranged(n: i64) -> i64 {\n    match n {\n        k @ 1..=3 => k,\n        _ => 0,\n    }\n}\nfn opened(n: i64) -> i64 { ranged(n) + c_one(n) }\nfn main() { println(\"{opened(2)}\") }\n"),
    ];
    let tmp = Path::new(env!("CARGO_TARGET_TMPDIR"));
    for (name, source) in programs {
        let serial = text(&run(&["oc-census", "--blockers"], name, source));
        assert!(serial.contains("FOREIGN\t"), "{serial}");
        let merged = tmp.join(format!("ofr_{name}.merged"));
        for n in ["1", "2", "3"] {
            let out = Command::new("python3")
                .arg(fixtures::root().join("tools/oc_census_sharded.py"))
                .arg(compiler())
                .args([&tmp.join(format!("ofr_{name}.and")), &merged])
                .arg(n)
                .current_dir(fixtures::root())
                .output()
                .unwrap();
            assert!(out.status.success(), "{}", String::from_utf8_lossy(&out.stderr));
            assert_eq!(std::fs::read_to_string(&merged).unwrap(), serial, "{name}, {n} shards");
        }
    }
}

/// A function that reads through a raw pointer or moves one is valid only
/// under the premise that the access is defined, and so is its caller.
/// Taking a pointer and testing it for null rests on nothing.
#[test]
fn a_use_of_a_raw_pointer_is_a_premise() {
    let source = "extern \"C\" { @safe fn c_same(x: u8) -> u8 }\nfn first(s: str) -> u8 {\n    const p = s.as_ptr()\n    unsafe { *p }\n}\nfn moved(s: str) -> bool {\n    const p = s.as_ptr()\n    const q = unsafe { p.add(1) }\n    q.is_null()\n}\nfn taken(s: str) -> bool {\n    const p = s.as_ptr()\n    p.is_null()\n}\nfn both(s: str) -> u8 { c_same(first(s)) }\nfn main() {\n    const s = \"ab\"\n    println(\"{first(s)} {moved(s)} {taken(s)} {both(s)}\")\n}\n";
    let census = text(&run(&["oc-census"], "raw", source));
    is(&census, "first", ["valid", "foreign", "raw-pointer"]);
    is(&census, "moved", ["valid", "foreign", "raw-pointer"]);
    is(&census, "taken", ["valid", "", ""]);
    is(&census, "both", ["valid", "foreign", "c_same,raw-pointer"]);
    is(&census, "main", ["valid", "foreign", "c_same,raw-pointer"]);
    let out = run(&["oc"], "raw", source);
    assert!(text(&out).contains("main_rows result after = true."));
    let notes = String::from_utf8_lossy(&out.stderr).into_owned();
    assert!(notes.contains("under the premise that every use of a raw pointer is defined"), "{notes}");
    assert!(notes.contains("under premises about the foreign functions c_same\n"), "{notes}");
}

/// A place reached through a raw pointer, and a built-in that reads,
/// writes, copies or reallocates through one, rest on the same premise
/// as a read, whether or not the function is built.
#[test]
fn a_place_behind_a_raw_pointer_is_a_premise() {
    let programs = [
        ("raw_place_compound", "fn f(p: *mut i64) -> i64 {\n    unsafe { *p += 1 }\n    1\n}\nfn main() {\n    var v = 7\n    println(\"{f(std.ptr.addr_of_mut(mut v))} {v}\")\n}\n"),
        ("raw_place_assign", "fn f(p: *mut i64) -> i64 {\n    unsafe { *p = 3 }\n    1\n}\nfn main() {\n    var v = 7\n    println(\"{f(std.ptr.addr_of_mut(mut v))} {v}\")\n}\n"),
        ("raw_place_let_ref", "fn f(p: *mut i64) -> i64 {\n    unsafe {\n        ref x = *p\n        x + 1\n    }\n}\nfn main() {\n    var v = 7\n    println(\"{f(std.ptr.addr_of_mut(mut v))} {v}\")\n}\n"),
        ("raw_place_field", "struct S { a: i64, b: i64 }\nfn f(p: *mut S) -> i64 {\n    unsafe { (*p).a += 1 }\n    1\n}\nfn main() {\n    var v = S { a: 1, b: 2 }\n    println(\"{f(std.ptr.addr_of_mut(mut v))} {v.a}\")\n}\n"),
        ("raw_place_addr_of", "struct S { a: i64, b: i64 }\nfn g(p: *i64) -> i64 { 1 }\nfn f(p: *mut S) -> i64 {\n    unsafe { g(std.ptr.addr_of((*p).a)) }\n}\nfn main() {\n    var v = S { a: 1, b: 2 }\n    println(\"{f(std.ptr.addr_of_mut(mut v))} {v.a}\")\n}\n"),
        ("raw_place_mut_arg", "fn bump(mut x: i64) { x += 1 }\nfn f(p: *mut i64) -> i64 {\n    unsafe { bump(mut *p) }\n    1\n}\nfn main() {\n    var v = 7\n    println(\"{f(std.ptr.addr_of_mut(mut v))} {v}\")\n}\n"),
        ("raw_place_each", "fn f(p: *mut [i64; 2]) -> i64 {\n    var n = 0\n    unsafe {\n        for x in *p { n += x }\n    }\n    n\n}\nfn main() {\n    var v = [1, 2]\n    println(\"{f(std.ptr.addr_of_mut(mut v))}\")\n}\n"),
        ("raw_builtin_read", "fn f(p: *i64) -> i64 { unsafe { std.ptr.read(p) } }\nfn main() {\n    const v = 7\n    println(\"{f(std.ptr.addr_of(v))}\")\n}\n"),
        ("raw_builtin_write", "fn f(p: *mut i64) { unsafe { std.ptr.write(p, 3) } }\nfn main() {\n    f(std.ptr.null[i64]())\n}\n"),
        ("raw_builtin_copy", "fn f(p: *i64, q: *mut i64) { unsafe { std.ptr.copy_nonoverlapping(p, q, 1) } }\nfn main() {\n    f(std.ptr.null[i64](), std.ptr.null[i64]())\n}\n"),
        ("raw_builtin_realloc", "fn f(p: *mut i64) -> bool { unsafe { std.mem.realloc(p, 2).is_null() } }\nfn main() {\n    println(\"{f(std.ptr.null[i64]())}\")\n}\n"),
    ];
    for (name, source) in programs {
        let census = text(&run(&["oc-census"], name, source));
        assert_eq!(row(&census, "f").2, "raw-pointer", "{name}: {census}");
        assert_eq!(row(&census, "main").2, "raw-pointer", "{name}: {census}");
    }
}
