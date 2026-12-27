//! Returned references keep their argument borrow until the last read.

#[path = "ownership_returned/captures.rs"]
mod captures;

#[test]
fn protocol_iteration_rejects_collection_mutation() {
    let prefix = "fn main() { var m: Map[i64, i64] = Map.new(); m.insert(1, 1); ";
    for (name, loop_body, error) in [
        ("protocol_insert_semicolon", "for (_, _) in m { m.insert(2, 2); }", Some("E0601")),
        ("protocol_insert_tail", "for (_, _) in m { m.insert(2, 2) }", Some("E0601")),
        ("protocol_insert_after", "for (_, _) in m { println(\"item\") }\n    m.insert(2, 2);", None),
    ] {
        check_both(name, &format!("{prefix}{loop_body} }}\n"), error);
    }
}

mod fixtures;

use std::path::{Path, PathBuf};
use std::process::{Command, Output};
use std::sync::OnceLock;

fn stage1() -> &'static Path {
    static EXE: OnceLock<PathBuf> = OnceLock::new();
    EXE.get_or_init(|| fixtures::build_stage1("andlang-returned-stage1"))
}

fn run(exe: &Path, op: &str, file: &Path) -> Output {
    Command::new(exe)
        .args([op, "--error-format=short"])
        .arg(file)
        .current_dir(fixtures::root())
        .output()
        .unwrap()
}

fn program(name: &str, source: &str) -> PathBuf {
    let path = Path::new(env!("CARGO_TARGET_TMPDIR")).join(format!("returned_{name}.and"));
    std::fs::write(&path, source).unwrap();
    path
}

fn check_both(name: &str, source: &str, error: Option<&str>) -> PathBuf {
    let path = program(name, source);
    for exe in [Path::new(env!("CARGO_BIN_EXE_andlang")), stage1()] {
        let out = run(exe, "check", &path);
        let err = String::from_utf8_lossy(&out.stderr);
        assert_eq!(out.status.code(), Some(i32::from(error.is_some())), "{exe:?} {name}: {err}");
        if let Some(code) = error {
            assert!(err.contains(&format!("error[{code}]")), "{exe:?} {name}: {err}");
        }
    }
    path
}

fn graph(file: &Path, accepted: bool) {
    let out = run(stage1(), "oc", file);
    assert!(out.status.success(), "{file:?}: {}", String::from_utf8_lossy(&out.stderr));
    let text = String::from_utf8_lossy(&out.stdout);
    assert_eq!(text.matches("main_rows result after = ").count(), 1, "{file:?}");
    assert!(text.contains(&format!("main_rows result after = {accepted}.")), "{file:?}");
}

const NUMBER: &str = "fn same(n: i64) -> ref i64 { n }";
const RECORD: &str = "struct Pair { a: i64, b: i64 }\nfn key(p: Pair) -> ref i64 { p.a }";

#[test]
fn returned_number_and_record_borrows() {
    for (name, prefix, owner, call, write) in [
        ("number", NUMBER, "var n = 1", "same(n)", "n = 2"),
        ("record", RECORD, "var p = Pair { a: 1, b: 0 }", "key(p)", "p.a = 2"),
    ] {
        let start = format!("{prefix}\nfn main() {{ {owner}; const r = {call};");
        let good = format!("{start} println(\"{{r}}\"); {write} }}\n");
        let bad = format!("{start} {write}; println(\"{{r}}\") }}\n");
        graph(&check_both(&format!("{name}_last"), &good, None), true);
        graph(&check_both(&format!("{name}_live"), &bad, Some("E0603")), false);
    }
}

#[test]
fn only_the_receiver_lends_a_method_result() {
    let start = r#"struct Pair { a: i64, b: i64 }
impl Pair { fn get(self, other: Pair) -> ref i64 { self.a } }
struct Both { left: Pair, right: Pair }
fn eat(take p: Pair) {}
fn bump(mut p: Pair) { p.a = 5 }
fn main() {
    var x = Both { left: Pair { a: 1, b: 2 }, right: Pair { a: 3, b: 4 } }
    const r = x.left.get(x.right)"#;
    for (name, op, error) in [
        ("sibling", "x.right.a = 4", None),
        ("mut_sibling", "bump(mut x.right)", None),
        ("move_sibling", "eat(take x.right)", None),
        ("receiver", "x.left.a = 4", Some("E0603")),
    ] {
        let source = format!("{start}\n    {op}\n    println(\"{{r}}\")\n}}\n");
        graph(&check_both(name, &source, error), error.is_none());
    }
}

#[test]
fn returned_borrows_cannot_outlive_the_argument() {
    for (name, prefix, call) in
        [("number_temp", NUMBER, "same(1 + 2)"), ("record_temp", RECORD, "key(Pair { a: 1, b: 0 })")]
    {
        let source = format!("{prefix}\nfn main() {{ const r = {call}; println(\"{{r}}\") }}\n");
        check_both(name, &source, Some("E0614"));
    }
    let local = format!("{RECORD}\nfn bad() -> ref i64 {{ const p = Pair {{ a: 1, b: 0 }}; key(p) }}\nfn main() {{ println(\"{{bad()}}\") }}\n");
    check_both("local", &local, Some("E0613"));
}

#[test]
fn moving_the_base_in_a_bound() {
    let owned = r#"fn eat(take x: [String; 2]) -> usize { 1usize }
fn main() {
    var xs = ["a".to_string(), "b".to_string()]
    const v = xs[0..eat(take xs)]
    println("{v[0]}")
}"#;
    let conditional = r#"fn eat(take x: [i64; 2]) -> usize { 1usize }
fn first(x: [i64]) -> i64 { x[0] }
fn main() {
    var xs: [i64; 2] = [1, 2]
    const n = first(xs[0..if xs[0] > 0 { eat(take xs) } else { 1usize }])
    println("{n}")
}"#;
    check_both("owned", owned, Some("E0505"));
    check_both("conditional", conditional, Some("E0505"));
}

#[test]
fn graph_keeps_bound_and_condition_effects() {
    let bounds = [
        (
            "lower_mutating_bound",
            "fn first(xs: [i64]) -> i64 { xs[0] }\nfn main() { var xs: [i64; 3] = [1, 2, 3]; const g = () => { xs[1] = 8; 1usize }; const n = first(xs[g()..3]); println(\"{n}\") }\n",
            true,
        ),
        (
            "upper_mutating_bound",
            "fn first(xs: [i64]) -> i64 { xs[0] }\nfn main() { var xs: [i64; 3] = [1, 2, 3]; const g = () => { xs[0] = 9; 1usize }; const n = first(xs[0..g()]); println(\"{n}\") }\n",
            true,
        ),
        (
            "post_bound_mutation",
            "fn main() { var xs: [i64; 3] = [1, 2, 3]; const g = () => { xs[1] = 8; 1usize }; const v = xs[0..g()]; const n = g(); println(\"{v[0]} {n}\") }\n",
            false,
        ),
        (
            "take_before_bound_reset",
            "fn eat(take xs: [i64; 2]) -> usize { 1usize }\nfn main() { var xs: [i64; 2] = [1, 2]; const n = eat(take xs); const v = xs[0..{ xs = [3, 4]; n }]; println(\"{v[0]}\") }\n",
            false,
        ),
        (
            "safe_and_assignment",
            "fn f(a: bool, b: bool) -> i64 { var x: i64; if a && { x = 7; b } { x } else { 0 } }\nfn main() { println(\"{f(false, false)}\") }\n",
            true,
        ),
        (
            "unsafe_or_assignment",
            "fn f(a: bool, b: bool) -> i64 { var x: i64; if a || { x = 7; b } { x } else { 0 } }\nfn main() { println(\"{f(false, false)}\") }\n",
            false,
        ),
    ];
    for (name, source, expected) in bounds {
        graph(&program(name, source), expected);
    }
}

#[test]
fn shared_reference_replacement() {
    let start = r#"fn bump(mut n: i64) { n = 2 }
fn eat(take n: i64) {}
fn main() { var x = 1; var y = 2; var r = same(x);"#;
    for (name, op, error) in [
        ("slot_write", "x = 2", Some("E0603")),
        ("mut_call", "bump(mut x)", Some("E0601")),
        ("take_call", "eat(take x)", Some("E0603")),
        ("killed", "x = 3; r = same(y)", None),
        ("old_owner", "r = same(y); x = 3", None),
        ("new_owner", "r = same(y); y = 3", Some("E0603")),
        ("replacement_temp", "r = same(7)", Some("E0614")),
    ] {
        let source = format!("{NUMBER}\n{start} {op}; println(\"{{r}}\") }}\n");
        check_both(name, &source, error);
    }
}

#[test]
fn shared_reference_paths() {
    let start = "fn main() { var p = Pair { a: 1, b: 2 };";
    for (name, bindings, a, b) in [
        ("replaced", "var r = same(p.a); r = same(p.b)", false, true),
        ("nested", "const t = same(p.a); const r = same(t)", true, false),
        ("copied_before", "var t = same(p.a); const r = t; t = same(p.b)", true, false),
        ("copied_after", "var t = same(p.a); t = same(p.b); const r = t", false, true),
        ("unchanged_join", "var r = same(p.a); r = same(p.b); if p.a == 1 { println(\"hi\") }", false, true),
        (
            "copy_join",
            "var t = same(p.a); const r = t; t = same(p.b); if p.a == 1 { println(\"hi\") }",
            true,
            false,
        ),
        ("both_arms", "var r = same(p.a); if p.a == 1 { r = same(p.b) } else { r = same(p.b) }", false, true),
        ("joined", "var r = same(p.a); if p.a > 0 { r = same(p.b) }", true, true),
        ("loop", "var r = same(p.a); var i = 0; while i < 1 { r = same(p.b); i += 1 }", true, true),
    ] {
        for (field, live) in [("a", a), ("b", b)] {
            let source =
                format!("{NUMBER}\n{RECORD}\n{start} {bindings}; p.{field} = 3; println(\"{{r}}\") }}\n");
            check_both(&format!("{name}_{field}"), &source, live.then_some("E0603"));
        }
    }
}

#[test]
fn mutable_view_keeps_the_selected_field() {
    let source = r#"struct P { a: String, b: String, c: String }
fn main() {
    var p = P { a: "first".to_string(), b: "second".to_string(), c: String.new() }
    var v = if p.b.len() > 0 { p.a.as_str() } else { p.b.as_str() }
    p.a = String.new()
    println(v)
}"#;
    check_both("field_choice", source, Some("E0603"));
    check_both("field_sibling", &source.replace("p.a =", "p.c ="), None);
}

#[test]
fn text_call_keeps_its_argument_field() {
    let source = r#"struct P { a: String, b: String }
fn text(s: String) -> str { s.as_str() }
fn wipe(mut s: String) { s = String.new() }
fn work() {
    var p = P { a: "first".to_string(), b: "second".to_string() }
    const v = text(p.a)
    p.a = String.new()
    v.to_string()
}
fn main() { work() }
"#;
    check_both("text_tail", source, Some("E0603"));
    check_both("text_semi", &source.replace("v.to_string()", "v.to_string();"), Some("E0603"));
    let contract = source
        .replace("work() {", "work() -> ()\n    ensures true\n{")
        .replace("p.a = String.new()", "wipe(mut p.a)");
    check_both("text_contract", &contract, Some("E0601"));
    let join =
        source.replace("const v = text(p.a)", "var v = p.b.as_str(); if p.a.len() > 0 { v = text(p.a) }");
    check_both("text_store", &join, Some("E0603"));
    check_both("text_sibling", &source.replace("p.a =", "p.b ="), None);
    let last = source.replace("p.a = String.new()\n    v.to_string()", "println(v)\n    p.a = String.new()");
    check_both("text_last", &last, None);
}

#[test]
fn computed_bound_retains_its_transitive_dependency() {
    let source = r#"fn pin(x: i64) -> ref i64 { x }
fn limit() -> usize { var q = 4; const r = pin(q); println("{r}"); q = 9; 1usize }
fn worker() -> i64 {
    var x: [i64; 2] = [3, 8]
    const v = x[..{ x[0] += 1; limit() }]
    v[0]
}
fn middle() -> i64 { worker() }
fn main() { println("{middle()}") }
"#;
    for (name, bad) in [("closed", false), ("open", true)] {
        let mut case = source.to_owned();
        if bad {
            case = case.replace("println(\"{r}\"); q = 9", "q = 9; println(\"{r}\")");
        }
        let path = check_both(name, &case, bad.then_some("E0603"));
        graph(&path, !bad);
        let out = run(stage1(), "oc-census", &path);
        assert!(out.status.success());
        let text = String::from_utf8(out.stdout).unwrap();
        for function in ["limit", "worker", "middle", "main"] {
            let key = format!("u0:returned_{name}:{function}");
            let row = text
                .lines()
                .map(|l| l.split('\t').collect::<Vec<_>>())
                .find(|r| r.first() == Some(&"CENSUS") && r[4] == key)
                .unwrap();
            if bad && function == "limit" {
                assert_eq!(row[1], "rejected", "{text}");
            } else {
                assert_eq!((row[1], row[3]), ("valid", if bad { "open" } else { "" }), "{text}");
            }
        }
        if !bad {
            for (exe, op) in
                [(Path::new(env!("CARGO_BIN_EXE_andlang")), "run"), (stage1(), "run"), (stage1(), "interp")]
            {
                let out = run(exe, op, &path);
                assert!(out.status.success(), "{out:?}");
                assert_eq!(out.stdout, b"4\n4\n");
            }
        }
    }
}

#[test]
fn aggregate_parameter_views_keep_their_origin() {
    let text = r#"struct P { a: String, b: String }
fn text(p: P) -> str { p.a.as_str() }
fn relay(s: str) -> str { s }
fn wipe(mut s: String) { s = String.new() }
fn work() {
    var p = P { a: "live".to_string(), b: "other".to_string() }
    const v = text(p)
    p.a = String.new()
    v.to_string()
}
fn main() { work() }
"#;
    for (name, source, error) in [
        ("aggregate_tail", text.to_owned(), Some("E0603")),
        ("aggregate_explicit", text.replace("work() {", "work() -> () {"), Some("E0603")),
        (
            "aggregate_contract",
            text.replace("work() {", "work() -> ()\n    ensures true\n{")
                .replace("p.a = String.new()", "wipe(mut p.a)"),
            Some("E0601"),
        ),
        (
            "aggregate_copy",
            text.replace("const v = text(p)", "const v = text(p)\n    const u = v")
                .replace("v.to_string()", "u.to_string()"),
            Some("E0603"),
        ),
        ("aggregate_mut", text.replace("p.a = String.new()", "wipe(mut p.a)"), Some("E0601")),
        (
            "aggregate_relay",
            text.replace("const v = text(p)", "const v = relay(p.a.as_str())"),
            Some("E0603"),
        ),
        ("aggregate_semi", text.replace("v.to_string()", "v.to_string();"), Some("E0603")),
        (
            "aggregate_sibling",
            text.replace("const v = text(p)", "const v = relay(p.a.as_str())")
                .replace("p.a = String.new()", "p.b = String.new()"),
            None,
        ),
        (
            "aggregate_last",
            text.replace("p.a = String.new()\n    v.to_string()", "println(v)\n    p.a = String.new()"),
            None,
        ),
    ] {
        check_both(name, &source, error);
    }
}

#[test]
fn returned_views_of_nested_storage() {
    let array = r#"struct A { a: [String; 2], b: i64 }
fn slice(xs: [String; 2]) -> [String] { xs[..] }
fn main() {
    var o = A { a: ["a".to_string(), "b".to_string()], b: 0 }
    const v = slice(o.a)
    o.a = [String.new(), String.new()]
    println("{v[0]}")
}
"#;
    check_both("aggregate_array_field", array, Some("E0603"));
    check_both("aggregate_array_ok", &array.replace("o.a = [String.new(), String.new()]", "o.b = 3"), None);

    let outer = r#"struct P { a: String, b: String }
struct Outer { p: P, i: i64 }
fn get(p: P) -> ref String { p.a }
fn main() {
    var o = Outer { p: P { a: "live".to_string(), b: "ok".to_string() }, i: 7 }
    const r = get(o.p)
    o.p.a = String.new()
    println("{r}")
}
"#;
    check_both("aggregate_outer_ref", outer, Some("E0603"));
    check_both("aggregate_outer_side", &outer.replace("o.p.a = String.new()", "o.i = 8"), None);
}

#[test]
fn forwarded_list_element_borrows_its_list() {
    let source = r#"struct Log { entries: List[String], count: usize }
fn relay(s: str) -> str { s }
impl Log {
    fn read(mut self) -> usize {
        const view = relay(self.entries[0].as_str())
        self.entries.clear()
        view.len()
    }
}
fn main() {}
"#;
    check_both("list_clear", source, Some("E0601"));
    check_both("list_sibling", &source.replace("self.entries.clear()", "self.count += 1"), None);
}

#[test]
fn returned_list_views_block_mutation_until_last_use() {
    let base = r#"struct Log { xs: List[String], count: i64 }
fn get(xs: List[String]) -> str { xs[0].as_str() }
fn read(l: Log) -> str { get(l.xs) }
fn work() {
    var l = Log { xs: List[String].new(), count: 0 }
    l.xs.push("starting text".to_string())
    const v = "#;
    let cases = [
        ("listtail", "get(l.xs)\n    l.xs.clear()\n    v.to_string()", "E0601"),
        ("listsemi", "get(l.xs)\n    l.xs.clear()\n    v.to_string();", "E0601"),
        ("listparent", "read(l)\n    l.xs.clear()\n    println(v)", "E0601"),
        ("listwrite", "get(l.xs)\n    l.xs[0] = String.new()\n    println(v)", "E0603"),
        ("listreset", "get(l.xs)\n    l.xs = List[String].new()\n    println(v)", "E0603"),
        ("listside_ok", "get(l.xs)\n    l.count = 2\n    println(v)", ""),
    ];
    for (name, body, error) in cases {
        let source = format!("{base}{body}\n}}\nfn main() {{ work() }}\n");
        check_both(name, &source, (!error.is_empty()).then_some(error));
    }
}

#[test]
fn rebound_returned_field_tracks_the_current_origin() {
    let prelude = r#"struct P { a: String, b: String }
fn pin(s: String) -> ref String { s }
fn text(s: String) -> str { s.as_str() }
fn main() {
    var p = P { a: "old payload".to_string(), b: String.new() }
    var r = pin(p.a)
    "#;
    for (name, statements, error) in [
        ("rebound_ok", "r = pin(p.b); const v = text(r); p.a = String.new(); println(v)", None),
        ("rebound_p_b_bad", "r = pin(p.b); const v = text(r); p.b = String.new(); println(v)", Some("E0603")),
        (
            "rebound_copy_bad",
            "const v = r.as_str(); r = pin(p.b); p.a = String.new(); println(v)",
            Some("E0603"),
        ),
        ("rebound_as_str", "r = pin(p.b); const v = r.as_str(); p.a = String.new(); println(v)", None),
        ("rebound_text", "const v = text(r); r = pin(p.b); p.b = String.new(); println(v)", None),
    ] {
        let source = format!("{prelude}{statements}\n}}\n");
        check_both(name, &source, error);
    }
}

#[test]
fn returned_view_from_mutable_and_scoped_arguments_stays_live() {
    let mut_source = r#"struct P { a: String, b: String }
fn text(mut p: P) -> str { p.a.as_str() }
fn work() {
    var p = P { a: "abc".to_string(), b: String.new() }
    const v = text(mut p)
    p.a = String.new()
    v.to_string()"#;
    let contract = mut_source.replace("work() {", "work() -> ()\n    ensures true\n{");
    let semi = mut_source.replace("v.to_string()", "v.to_string();");
    let scoped = r#"scoped struct P { a: String, b: String }
fn text(p: P) -> str { p.a.as_str() }
fn work() {
    var p = P { a: "abc".to_string(), b: String.new() }
    const v = text(p)
    p.a = String.new()
    v.to_string()"#;
    for (name, source) in [
        ("mut_tail_bad", mut_source.to_owned()),
        ("mut_contract_bad", contract),
        ("scoped_tail_bad", scoped.to_owned()),
        ("mut_semi_bad", semi),
    ] {
        check_both(name, &format!("{source}\n}}\nfn main() {{ work() }}\n"), Some("E0603"));
    }
    let positive =
        mut_source.replace("p.a = String.new()\n    v.to_string()", "v.to_string()\n    p.a = String.new()");
    check_both("mut_last_use_ok", &format!("{positive}\n}}\nfn main() {{ work() }}\n"), None);
    let sibling = scoped
        .replace("fn text(p: P) -> str { p.a.as_str() }", "fn text(s: String) -> str { s.as_str() }")
        .replace("text(p)", "text(p.a)")
        .replace("p.a = String.new()", "p.b = String.new()");
    check_both("scoped_sibling_ok", &format!("{sibling}\n}}\nfn main() {{ work() }}\n"), None);
}

#[test]
fn scoped_inline_field_return_rejects_temporary_origin() {
    let source = r#"scoped struct S { a: i64, text: str }
fn get(s: S) -> ref i64 { s.a }
fn main() { const r = get(S { a: 2, text: "abc" }); println("{r}") }
"#;
    check_both("scoped_temp_bad", source, Some("E0614"));
}

#[test]
fn exclusive_capture_of_list_with_borrowed_elements() {
    let source = r#"fn main() {
    var w = List[str].new()
    w.push("x")
    const c = () => w.push("y")
    println(w[0])
    c()
}
"#;
    check_both("exclusive_read", source, Some("E0602"));
    check_both("released_read", &source.replace("println(w[0])\n    c()", "c()\n    println(w[0])"), None);
}

#[test]
fn returned_list_elements_keep_their_container_borrow() {
    let direct = r#"struct Log { xs: List[String], n: i64 }
fn get(xs: List[String]) -> ref String { xs[0] }
fn main() {
    var l = Log { xs: List[String].new(), n: 0 }
    l.xs.push("alpha".to_string())
    const z = get(l.xs)
    "#;
    for (name, op, error) in [
        ("list_clear", "l.xs.clear(); println(\"{z}\")", Some("E0601")),
        ("list_reset", "l.xs = List[String].new(); println(\"{z}\")", Some("E0603")),
        ("list_write", "l.xs[0] = String.new(); println(\"{z}\")", Some("E0603")),
        ("list_ok", "l.n = 1; println(\"{z}\")", None),
        ("list_after_ok", "println(\"{z}\"); l.xs.clear()", None),
    ] {
        check_both(&format!("ref_{name}"), &format!("{direct}{op}\n}}\n"), error);
    }

    let record = r#"struct Log { xs: List[String], n: i64 }
impl Log { fn get(self) -> ref String { self.xs[0] } }
fn inspect() {
    var l = Log { xs: List[String].new(), n: 0 }
    l.xs.push("alpha".to_string())
    const z = l.get()
    "#;
    for (name, body, error) in [
        ("tail", "l.xs.clear(); z.len()", Some("E0601")),
        ("explicit", "l.xs = List[String].new(); z.len()", Some("E0603")),
        ("ensures", "l.xs.clear(); z.len()", Some("E0601")),
        ("method", "l.xs.clear(); println(\"{z}\")", Some("E0601")),
        ("deferred", "defer { println(\"{z}\") }; l.xs.clear()", Some("E0601")),
        ("copy", "const v = z; l.xs.clear(); println(\"{v}\")", Some("E0601")),
        ("tail_ok", "defer { l.xs.clear() }; z.len()", None),
    ] {
        let signature = match name {
            "explicit" => "fn inspect() -> () {",
            "ensures" => "fn inspect() -> ()\n    ensures true\n{",
            _ => "fn inspect() {",
        };
        let start = record.replace("fn inspect() {", signature);
        let source = format!("{start}{body}\n}}\nfn main() {{ inspect() }}\n");
        check_both(&format!("record_{name}"), &source, error);
    }
}

#[test]
fn branch_returned_list_reference_lives_through_refutable_read() {
    let prelude = r#"enum Pat { Deref(usize), Wild, Lit(String) }
struct Pats { xs: List[Pat] }
impl Pats { fn get(self, i: usize) -> ref Pat { self.xs[i] } }
struct Body { pats: Pats, count: i64 }
fn refutable(p: Pat) -> bool { p is .Lit(_) }
fn mk() -> Body { var b = Body { pats: Pats { xs: List.new() }, count: 0 }; b.pats.xs.push(Pat.Lit("abc".to_string())); b }
"#;
    let local = r#"fn local(p: Pat) -> bool {
    var loc = mk()
    const q = if p is .Deref(d) { loc.pats.get(d) } else { p }
    loc.pats.xs.clear()
    refutable(q)
}"#;
    let parameter = r#"fn parameter(mut m: Body, p: Pat) -> bool {
    const q = if p is .Deref(d) { m.pats.get(d) } else { p }
    m.pats.xs.clear()
    refutable(q)
}"#;
    for (name, function, receiver) in [("local", local, "loc"), ("mut_param", parameter, "m")] {
        let source = format!("{prelude}\n{function}\nfn main() {{}}\n");
        check_both(&format!("branch_{name}_clear_live"), &source, Some("E0601"));

        let after_last = function.replace(
            &format!("    {receiver}.pats.xs.clear()\n    refutable(q)"),
            &format!("    const result = refutable(q)\n    {receiver}.pats.xs.clear()\n    result"),
        );
        check_both(
            &format!("branch_{name}_clear_after"),
            &format!("{prelude}\n{after_last}\nfn main() {{}}\n"),
            None,
        );

        let sibling = function.replace(
            &format!("    {receiver}.pats.xs.clear()\n    refutable(q)"),
            &format!("    {receiver}.count = 1\n    refutable(q)"),
        );
        check_both(
            &format!("branch_{name}_sibling_live"),
            &format!("{prelude}\n{sibling}\nfn main() {{}}\n"),
            None,
        );
    }
}

#[test]
fn constructed_and_projected_results_keep_every_backing_place() {
    let prelude = r#"struct P { a: String, b: String }
fn text(x: String) -> str { x.as_str() }
scoped struct V { s: str }
fn pack(x: String) -> V { V { s: text(x) } }
"#;
    for (name, value, read, write, error) in [
        ("aggregate", "V { s: text(p.a) }", "v.s.to_string()", "p.a = String.new()", Some("E0603")),
        ("option", "Some(text(p.a))", "v.unwrap().to_string()", "p.a = String.new()", Some("E0603")),
        ("projection", "pack(p.a).s", "v.to_string()", "p.a = String.new()", Some("E0603")),
        ("tuple", "(text(p.a), 3)", "v.0.to_string()", "p.a = String.new()", Some("E0603")),
        ("defer", "V { s: text(p.a) }", "42", "p.a = String.new()", Some("E0603")),
        ("sibling", "V { s: text(p.a) }", "v.s.to_string()", "p.b = String.new()", None),
    ] {
        let body = if name == "defer" {
            format!("defer {{ println(v.s) }}; {write}")
        } else {
            format!("{write}; {read}")
        };
        let source = format!(
            "{prelude}fn work() {{ var p = P {{ a: \"payload 01234567890123456789\".to_string(), b: String.new() }}; const v = {value}; {body} }}\nfn main() {{ work() }}\n"
        );
        check_both(&format!("constructed_{name}"), &source, error);
    }

    let list = r#"struct Log { xs: List[String], n: i64 }
fn first(xs: List[String]) -> str { xs[0].as_str() }
fn main() {
    var log = Log { xs: List[String].new(), n: 0 }
    log.xs.push("payload 01234567890123456789".to_string())
"#;
    for (name, value, read) in
        [("some", "Some(first(log.xs))", "r.unwrap()"), ("tuple", "(first(log.xs), 1)", "r.0")]
    {
        let source = format!("{list} const r = {value}; log.xs.clear(); println(\"{{{read}}}\")\n}}\n");
        check_both(&format!("constructed_list_{name}"), &source, Some("E0601"));
    }
}

#[test]
fn mutable_aggregate_loans_follow_stores() {
    let start = r#"struct P { a: String, b: String }
scoped struct V { s: str }
fn text(x: String) -> str { x.as_str() }
fn main() {
    var p = P { a: "payload".to_string(), b: String.new() }
    var v = V { s: text(p.a) }
"#;
    for (name, ops, error) in [
        ("live", "p.a = String.new()", Some("E0603")),
        ("field", "v.s = text(p.b); p.b = String.new()", Some("E0603")),
        ("replace", "v = V { s: text(p.b) }; p.a = String.new()", None),
        ("sibling", "p.b = String.new()", None),
    ] {
        let source = format!("{start}    {ops}\n    v.s.to_string()\n}}\n");
        check_both(&format!("aggregate_var_{name}"), &source, error);
    }
}

#[test]
fn scoped_tuple_results_cannot_escape_owned_fields() {
    for (name, ty, read) in [("ref", "ref String", "p.0"), ("str", "str", "p.0.as_str()")] {
        let get = format!("fn get(p: (String, str)) -> {ty} {{ {read} }}");
        let binding = r#"const t = ("payload".to_string(), "tag")"#;
        let bad = format!("{get}\nfn bad() -> {ty} {{ {binding}; get(t) }}\nfn main() {{}}\n");
        check_both(&format!("tuple_escape_{name}"), &bad, Some("E0613"));
        let ok = format!("{get}\nfn main() {{ {binding}; const r = get(t); println(\"{{r}}\") }}\n");
        check_both(&format!("tuple_local_{name}"), &ok, None);
    }
}

#[test]
fn reborrow_after_a_join_follows_the_source_at_the_copy() {
    let start = r#"struct P { a: String, b: String }
fn pin(s: String) -> ref String { s }
fn main() {
    var p = P { a: "a".to_string(), b: "b".to_string() }
    var r = pin(p.a)
    if p.a.len() == 1 { r = pin(p.b) } else { r = pin(p.b) }
    const v = r.as_str()
"#;
    for (field, error) in [("a", None), ("b", Some("E0603"))] {
        let source = format!("{start}    p.{field} = String.new()\n    println(v)\n}}\n");
        check_both(&format!("joined_text_{field}"), &source, error);
    }
}

#[test]
fn copies_and_conditional_results_keep_only_reaching_loans() {
    let start = r#"struct P { a: String, b: String }
scoped struct V { s: str }
fn text(x: String) -> str { x.as_str() }
fn pin(x: String) -> ref String { x }
fn main() {
    var p = P { a: "a".to_string(), b: "b".to_string() }
"#;
    for (name, setup, read) in [
        ("copy", "var v = text(p.a); v = text(p.b); const w = v; v = text(p.a)", "println(w)"),
        (
            "branch",
            "var r = pin(p.a); r = pin(p.b); const t = if p.b.len() > 0 { r } else { pin(p.b) }",
            r#"println("{t}")"#,
        ),
        ("field", "var v = V { s: text(p.a) }; v.s = text(p.b)", "println(v.s)"),
        (
            "packed",
            "var r = pin(p.a); r = pin(p.b); const v = V { s: r.as_str() }; r = pin(p.a)",
            "println(v.s)",
        ),
        ("aggregate", "var v = V { s: text(p.a) }; v.s = text(p.b); const w = v", "println(w.s)"),
    ] {
        for (field, error) in [("a", None), ("b", Some("E0603"))] {
            let source = format!("{start}    {setup}\n    p.{field} = String.new()\n    {read}\n}}\n");
            check_both(&format!("reaching_{name}_{field}"), &source, error);
        }
    }
}

#[test]
fn packed_reborrow_outlives_discarded_tail_and_cleanup() {
    for (name, arrow, tail) in [
        ("tail", "", "v.s.to_string()"),
        ("defer", "", "defer { println(v.s) }; 9"),
        ("explicit", " -> ()", "v.s.len()"),
        ("semicolon", "", "v.s.len();"),
    ] {
        let source = format!(
            r#"struct P {{ a: String, b: String }}
scoped struct V {{ s: str }}
fn pin(x: String) -> ref String {{ x }}
fn work(){arrow} {{
    var p = P {{ a: "payload".to_string(), b: String.new() }}
    const r = pin(p.a)
    const v = V {{ s: r.as_str() }}
    p.a = String.new()
    {tail}
}}
fn main() {{ work() }}
"#
        );
        check_both(&format!("packed_{name}"), &source, Some("E0603"));
    }
}

#[test]
fn nested_reborrows_retain_list_storage_through_construction() {
    let start = r#"struct Log { xs: List[String], count: i64 }
impl Log { fn get(self) -> ref String { self.xs[0] } }
scoped struct V { s: str }
fn work() {
    var l = Log { xs: List.new(), count: 0 }
    l.xs.push("payload".to_string())
    const r = l.get()
"#;
    for (name, init, read) in [
        ("record", "V { s: r.as_str() }", "println(v.s)"),
        ("array", "[r.as_str()]", "println(v[0])"),
        ("tuple", "(r.as_str(), 1)", "println(v.0)"),
        ("option", "Some(r.as_str())", "println(v.unwrap())"),
        ("join", r#"if l.count == 0 { r.as_str() } else { "other" }"#, "println(v)"),
        ("discard", "V { s: r.as_str() }", "v.s.to_string()"),
    ] {
        let bad = format!(
            "{start}    const v = {init}\n    l.xs.clear()\n    {read}\n}}\nfn main() {{ work() }}\n"
        );
        check_both(&format!("nested_list_{name}"), &bad, Some("E0601"));
        let good = bad.replace("l.xs.clear()", "l.count = 1");
        check_both(&format!("nested_list_side_{name}"), &good, None);
        if name == "discard" {
            let contract = bad.replace("fn work() {", "fn work() -> ()\n    ensures true\n{");
            check_both("nested_list_contract", &contract, Some("E0601"));
        }
    }
}

#[test]
fn replacing_one_aggregate_field_preserves_the_other() {
    let start = r#"struct P { a: String, b: String, c: String }
scoped struct V { left: str, right: str }
fn text(s: String) -> str { s.as_str() }
fn main() {
    var p = P { a: "a".to_string(), b: "b".to_string(), c: "c".to_string() }
    var v = V { left: text(p.a), right: text(p.b) }
    v.left = text(p.c)
"#;
    for (field, error) in [("a", None), ("b", Some("E0603")), ("c", Some("E0603"))] {
        let source =
            format!("{start}    p.{field} = String.new()\n    println(v.left); println(v.right)\n}}\n");
        check_both(&format!("replace_field_{field}"), &source, error);
    }
}

#[test]
fn copied_string_descriptors_use_the_value_at_the_read() {
    let start = r#"fn main() {
    var s = "abc".to_string()
    var v = "x"
"#;
    for (name, stores, read, error) in [
        ("before", "const w = v; v = s.as_str()", "w", None),
        ("after", "v = s.as_str(); const w = v", "w", Some("E0601")),
        ("replaced", r#"v = s.as_str(); v = "safe"; v = v"#, "v", None),
        ("retained", "v = s.as_str(); v = v", "v", Some("E0601")),
    ] {
        let source = format!("{start}    {stores}\n    s.clear()\n    println({read})\n}}\n");
        check_both(&format!("descriptor_copy_{name}"), &source, error);
    }
}

#[test]
fn combining_versions_of_a_record_preserves_each_copys_loans() {
    let start = r#"copy scoped struct V { s: str }
fn text(x: String) -> str { x.as_str() }
fn main() {
    var a = "first".to_string()
    var b = "second".to_string()
    var v = V { s: text(a) }
    const old = v
    v.s = text(b)
"#;
    for (name, value, body, error) in [
        ("tuple", "(old, v)", "a = String.new(); println(t.0.s)", Some("E0603")),
        ("reverse", "(v, old)", "a.clear(); println(t.1.s)", Some("E0601")),
        ("array", "[old, v]", "const gone = take a; println(t[0].s)", Some("E0603")),
        ("branch", "if true { old } else { v }", "a = String.new(); println(t.s)", Some("E0603")),
        ("nested", "([v], [old])", "defer { println(t.1[0].s) }; a = String.new()", Some("E0603")),
        ("current", "(old, v)", "b = String.new(); println(t.1.s)", Some("E0603")),
        ("last", "(old, v)", "println(t.0.s); a = String.new()", None),
        ("only_new", "v", "a = String.new(); println(t.s)", None),
    ] {
        let source = format!("{start}    const t = {value}\n    {body}\n}}\n");
        check_both(&format!("versions_{name}"), &source, error);
        let earlier = source.replace("V { s: text(a) }", r#"V { s: "init" }; v.s = text(a)"#);
        check_both(&format!("earlier_store_{name}"), &earlier, error);
    }
}

const VIEW_RECORD: &str = r#"struct P { a: String, b: String }
copy scoped struct V { s: str, other: str }
fn pin(x: String) -> ref String { x }
fn text(x: String) -> str { x.as_str() }
fn show(x: str, n: i64) -> usize { x.len() }
"#;
const OWNERS: &str = r#"var p = P { a: "alpha".to_string(), b: "beta".to_string() }"#;

#[test]
fn pending_results_live_until_the_consumer() {
    let call = "show(text(p.a), { p.a = String.new(); 0 })";
    for (name, header, expr, error) in [
        ("tail", "", call.to_string(), Some("E0603")),
        ("semi", "", format!("{call};"), Some("E0603")),
        ("contract", " -> ()\n    ensures true\n", call.to_string(), Some("E0603")),
        ("loop", "", format!("while true {{ {call} }}"), Some("E0603")),
        ("nested", "", call.replace("text(p.a)", "pin(p.a).as_str()"), Some("E0603")),
        ("tuple", "", call.replace("show(", "const t = (") + "; println(t.0)", Some("E0603")),
        ("clear", "", call.replace("p.a = String.new()", "p.a.clear()"), Some("E0601")),
        ("side", "", call.replace("p.a =", "p.b ="), None),
        ("after", "", "show(text(p.a), 0); p.a = String.new()".into(), None),
    ] {
        let source = format!("{VIEW_RECORD}fn main(){header} {{ {OWNERS}\n    {expr}\n}}\n");
        check_both(&format!("pending_{name}"), &source, error);
    }
}

#[test]
fn pending_reaching_match_and_projected_copy() {
    for (name, setup, read) in [
        (
            "match",
            "var r = pin(p.a); match p.b.len() { 0 => { r = pin(p.b) }, _ => { r = pin(p.b) } }",
            "println(\"{r}\")",
        ),
        (
            "field",
            "var v = V { s: text(p.a), other: text(p.a) }; v.s = text(p.b); const t = v.s",
            "println(t)",
        ),
    ] {
        for (field, error) in [("a", None), ("b", Some("E0603"))] {
            let source = format!(
                "{VIEW_RECORD}fn main() {{ {OWNERS}\n    {setup}; p.{field} = String.new(); {read}\n}}\n"
            );
            check_both(&format!("pending_{name}_{field}"), &source, error);
        }
    }
}

#[path = "ownership_returned/operands.rs"]
mod operands;
