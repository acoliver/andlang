//! The census of the ownership MIR pilot (`andlang oc-census`,
//! compiler/src/oc_census.and): what the pilot makes of each function of
//! a program. It measures and never admits a program.

mod fixtures;

use std::path::{Path, PathBuf};
use std::process::{Command, Output};
#[path = "ownership_batches/pin.rs"]
pub mod pin;
use pin::{compiler, pin, Pin::*};

fn census(name: &str, source: &str) -> Output {
    pin::run("oc-census", name, source)
}

/// A computed index keeps the shared receiver held through evaluation.
/// Its returned view then watches the receiver until its last use.
#[test]
fn returned_reference_from_a_held_receiver() {
    let source = r#"struct Item { label: String }
struct Store { items: List[Item], tag: usize }
impl Store {
    fn get(self, i: usize) -> ref Item { self.items[i] }
    fn index(self) -> usize { self.tag }
    fn test(mut self) -> usize {
        const t = self.get(self.index())
        const n = t.label.len()
        self.tag = n
        n
    }
}
fn main() {}
"#;
    let ok = pin::run("oc-check", "held_index", source);
    assert_eq!(ok.status.code(), Some(0), "{ok:?}");
    let arg = source.replace("index(self) -> usize {", "index(mut self) -> usize { self.tag += 1;");
    let live = source.replace("const n =", "self.tag = 1\n        const n =");
    for (name, src, site) in [("held_arg", arg, ":7:28\tE0601"), ("held_live", live, ":8:20\tE0603")] {
        let out = pin::run("oc-check", name, &src);
        assert_eq!(out.status.code(), Some(1), "{out:?}");
        assert!(String::from_utf8_lossy(&out.stdout).trim_end().ends_with(site), "{out:?}");
    }
}

/// The nested receiver is the origin, not the copied argument. Both
/// outcomes of the chained test release the grant before the next write.
#[test]
fn scoped_test_through_a_held_receiver() {
    let source = r#"enum Node { Expr(i64), Other }
struct Block { stmts: List[Node] }
struct Store { blocks: Arena[Block] }
impl Store {
    fn change(mut self, n: i64) {}
    fn test(mut self, id: Id[Block], flag: bool) {
        if flag && self.blocks.get(id).stmts.last() is Some(.Expr(n)) {
            self.change(n)
        } else { self.change(0) }
    }
}
fn main() {}
"#;
    let out = pin::run("oc-check", "held_receiver", source);
    assert_eq!(out.status.code(), Some(0), "{out:?}");
    let live = source
        .replace("flag && ", "")
        .replace("Some(.Expr(n))", "Some(x)")
        .replace("self.change(n)", "defer { if x is .Other { println(\"other\") } }; self.change(1)");
    let out = pin::run("oc-check", "held_receiver_live", &live);
    assert_eq!(out.status.code(), Some(1), "{out:?}");
    assert!(String::from_utf8_lossy(&out.stdout).contains("\tE0601"), "{out:?}");
}

/// A computed String key has cleanup of its own. The inner defer still
/// needs the result, while the outer write needs its loan to have ended.
#[test]
fn scoped_call_keeps_its_origin_through_cleanup() {
    let source = r#"struct S { text: String }
impl S { fn get(self, key: String) -> str { self.text.as_str() } }
fn wrap(t: str) -> str? { Some(t) }
fn both(a: str, b: str) -> str { if a.len() > 3 { a } else { b } }
fn key(mut s: S) -> String { s.text = "other".to_string(); "a".to_string() }
fn test(mut s: S, flag: bool) {
    BODY
}
fn main() {}
"#;
    let test = r#"wrap(s.get("key".to_string())) is Some(t)"#;
    for (name, body) in [
        ("held_fall", r#"if TEST { defer { println(t) } }; s.text = "end".to_string()"#),
        ("held_return", r#"defer { s.text = "end".to_string() }; if TEST { defer { println(t) }; return }"#),
        (
            "held_break",
            r#"loop { if TEST { defer { println(t) }; break }; break }; s.text = "end".to_string()"#,
        ),
        (
            "held_continue",
            r#"while flag { if TEST { defer { println(t) }; continue }; break }; s.text = "end".to_string()"#,
        ),
        (
            "held_arg_exit",
            r#"defer { s.text = "end".to_string() }; if wrap(s.get(if flag { "arg".to_string() } else { return })) is Some(t) { println(t) }"#,
        ),
    ] {
        let text = source.replace("BODY", &body.replace("TEST", test));
        for command in ["check", "oc-check"] {
            let out = pin::run(command, name, &text);
            assert_eq!(out.status.code(), Some(0), "{name}: {out:?}");
        }
    }
    for (name, body, code, reason) in [
        ("held_arg_write", "if wrap(s.get(key(mut s))) is Some(t) { println(t) }", 1, "\tE0601"),
        (
            "held_deferred_write",
            r#"if TEST { defer { println(t) }; s.text = "bad".to_string(); return }"#,
            1,
            "\tE0603",
        ),
        (
            "held_moved_key",
            r#"const a = "abc".to_string(); const b = take a; if wrap(s.get(a)) is Some(t) { println(t) }"#,
            1,
            "\tE0505",
        ),
        (
            "held_second_origin",
            r#"if wrap(both(s.text.as_str(), "tmp".to_string().as_str())) is Some(t) { println(t) }"#,
            3,
            "a scoped call that borrows a temporary",
        ),
    ] {
        let text = source.replace("BODY", &body.replace("TEST", test));
        let out = pin::run("oc-check", name, &text);
        assert_eq!(out.status.code(), Some(code), "{name}: {out:?}");
        assert!(String::from_utf8_lossy(&out.stdout).contains(reason), "{name}: {out:?}");
    }
}

/// A view of a list element in a record ends on each path, including
/// between copying the last argument and activating a `mut` receiver.
#[test]
fn returned_element_ends_at_the_last_read_on_each_arm() {
    let source = r#"enum Kind { Call(i64, i64, String), Other }
struct Item { kind: Kind, n: i64 }
struct Store { items: Arena[Item] }
impl Store {
    fn write(mut self, n: i64) {}
    fn test(mut self, e: Id[Item], flag: bool) {
        ref x = self.items.get(e)
        BODY
    }
}
fn main() {}
"#;
    let first = "if x.kind is .Call(_, _, _) { self.write(1) } else if !(x.kind is .Other) { self.write(2) }";
    let nested =
        "if x.kind is .Call(f, slot, _) { if flag { self.write(x.n) } } else { if flag { self.write(x.n) } }";
    for (name, body, error) in [
        ("other_arm", first, None),
        ("copy_before_call", nested, None),
        ("later_read", "if flag { self.write(x.n) }; println(\"{x.n}\")", Some(19)),
        ("deferred_read", "defer { println(\"{x.n}\") }; if flag { self.write(x.n) }", Some(47)),
    ] {
        let text = source.replace("BODY", body);
        let expected = i32::from(error.is_some());
        let ordinary = pin::run("check", name, &text);
        assert_eq!(ordinary.status.code(), Some(expected), "{ordinary:?}");
        let out = pin::run("oc-check", name, &text);
        assert_eq!(out.status.code(), Some(expected), "{out:?}");
        let report = String::from_utf8_lossy(&out.stdout);
        if let Some(col) = error {
            assert!(report.contains("GATE3\treject\tPC "), "{out:?}");
            assert!(report.contains(&format!(":8:{col}\tE0601")), "{out:?}");
        } else {
            assert!(report.contains("GATE3\taccept\t"), "{out:?}");
        }
    }
}

/// Reading through a projected leaf must not shrink the watched origin.
#[test]
fn returned_element_alias_keeps_the_whole_record_borrowed() {
    let source = r#"enum Kind { Call(String), Other }
struct Item { kind: Kind, n: i64 }
struct Store { tag: i64, items: List[Item] }
impl Store {
    fn get(self) -> ref Item { self.items[0] }
    fn test(mut self) {
        ref x = self.get()
        if x.kind is .Call(text) { self.tag = 3; println("{text}") }
    }
}
fn main() {}
"#;
    let out = pin::run("oc-check", "element_alias", source);
    assert_eq!(out.status.code(), Some(1), "{out:?}");
    let report = String::from_utf8_lossy(&out.stdout);
    assert!(report.contains("GATE3\treject\tPC ") && report.contains("\tE0603"), "{out:?}");
    let after = source.replace("self.tag = 3; println(\"{text}\")", "println(\"{text}\"); self.tag = 3");
    let out = pin::run("oc-check", "element_alias_after", &after);
    assert_eq!(out.status.code(), Some(0), "{out:?}");
    let rows = census("element_alias_after", &after);
    assert!(rows.status.success(), "{rows:?}");
    assert!(String::from_utf8_lossy(&rows.stdout).contains(":Store.get\tnormal"), "{rows:?}");
}

/// `nested` lends `a` and then lends it `mut` in a later argument.
#[test]
fn nested_loan_is_not_admitted() {
    pin("nested", SOURCE, IllegalUnbuilt);
}

/// Count all the functions, but derive the totals from the rows so that
/// building more legal functions is fine.
#[test]
fn each_fate_is_reported() {
    let out = census("fates", SOURCE);
    assert_eq!(out.status.code(), Some(0), "{}", String::from_utf8_lossy(&out.stderr));
    assert!(out.stderr.is_empty(), "{}", String::from_utf8_lossy(&out.stderr));
    let text = String::from_utf8_lossy(&out.stdout);
    let rows: Vec<Vec<&str>> =
        text.lines().filter(|l| l.starts_with("CENSUS\t")).map(|l| l.split('\t').collect()).collect();
    let row = |name: &str, kind: &str| {
        rows.iter()
            .find(|r| r[4].ends_with(&format!(":{name}")) && r[5] == kind)
            .unwrap_or_else(|| panic!("no line for {name} ({kind}): {text}"))
            .clone()
    };
    for name in ["rename", "name_len", "clean"] {
        assert_eq!(row(name, "normal")[1..4], ["valid", row(name, "normal")[2], ""], "{name}: {text}");
    }
    let first_instances: Vec<_> =
        rows.iter().filter(|r| r[4].ends_with(":first") && r[5] == "instance").collect();
    assert_eq!(first_instances.len(), 2, "{text}");
    assert!(first_instances.iter().all(|r| r[1] == "valid" && r[3].is_empty()), "{text}");
    assert_eq!(row("first", "template")[1], "generic", "{text}");
    let nested = row("nested", "normal");
    assert!(nested[1] == "rejected" && nested[3].starts_with('+'), "{text}");
    for (name, reason) in [("ranged", "this kind of pattern"), ("opt", "scoped"), ("uses_opt", "scoped")] {
        let r = row(name, "normal");
        match r[1] {
            "valid" => assert!(matches!(r[3], "" | "open"), "{text}"),
            "refused" if r[3].contains(reason) => {
                eprintln!("pending #233 {name}: required fate=valid; actual fate=refused ({})", r[3]);
            }
            _ => panic!("{name}: {text}"),
        }
    }
    let calls = row("calls_refused", "normal");
    let detail = if row("ranged", "normal")[1] == "valid" { "" } else { "open" };
    assert!(calls[1] == "valid" && calls[3] == detail, "{text}");
    let main = row("main", "normal");
    assert!(main[1] == "valid" && main[3] == "open", "{text}");
    assert_eq!(rows.len(), 12, "{text}");
    let count = |what: &str| rows.iter().filter(|r| r[1] == what).count();
    let closed = rows.iter().filter(|r| r[1] == "valid" && r[3].is_empty()).count();
    assert_eq!(text.lines().last().unwrap(), format!(
        "oc-census: {} functions: valid {} ({closed} with everything they reach valid), rejected 1, budget 0, escapes 0, refused {}, unknown 0; generic definitions {}",
        rows.len() - count("generic"), count("valid"), count("refused"), count("generic"),
    ));
}

/// A program the front end rejects has no census: the diagnostics and
/// status 1, as for every other command.
#[test]
fn a_program_with_errors_has_no_census() {
    let out = census("front_end", "fn main() {\n    var s = \"abc\".to_string()\n    const other = s.clone()\n    s.push_str(s.as_str()) // conflict\n    println(\"{s}\")\n}\n");
    assert_eq!(out.status.code(), Some(1), "{}", String::from_utf8_lossy(&out.stderr));
    assert!(out.stdout.is_empty(), "{}", String::from_utf8_lossy(&out.stdout));
    assert!(String::from_utf8_lossy(&out.stderr).contains("error[E0601]"));
}

/// The fate of function `name` in the census of `source`: its fate and
/// detail columns.
fn fate(tag: &str, source: &str, name: &str) -> (String, String) {
    let out = census(tag, source);
    assert_eq!(out.status.code(), Some(0), "{}", String::from_utf8_lossy(&out.stderr));
    let text = String::from_utf8_lossy(&out.stdout).to_string();
    let row: Vec<&str> = text
        .lines()
        .filter(|l| l.starts_with("CENSUS\t"))
        .map(|l| l.split('\t').collect::<Vec<_>>())
        .find(|r| r[4].ends_with(&format!(":{name}")))
        .unwrap_or_else(|| panic!("no line for {name}: {text}"));
    (row[1].to_string(), row[3].to_string())
}

/// What the census says of a function does not depend on the body of a
/// function it does not reach. `victim` ends in a call that never
/// returns, with nothing after it. Its graph once ran on into the next
/// function's nodes, so its fate changed with whether `other`, which it
/// never calls, was built. A call that never returns now ends its path.
#[test]
fn a_function_is_judged_on_its_own_nodes() {
    let refused = fate("neighbour_refused", "fn stop() -> Never { loop {} }\nfn victim() { loop { stop() } }\nfn other() -> i64 { match 1 { 1..=3 => 1, _ => 0 } }\nfn main() {}\n", "victim");
    let built = fate("neighbour_built", "fn stop() -> Never { loop {} }\nfn victim() { loop { stop() } }\nfn other() -> i64 { 1 }\nfn main() {}\n", "victim");
    let reaches = fate("neighbour_open", "fn stop() -> Never { loop {} }\nfn victim() { loop { stop() } }\nfn other() { unbuilt() }\nfn unbuilt() { match 1 { 1..=3 => (), _ => () } }\nfn main() {}\n", "victim");
    let closed = ("valid".to_string(), String::new());
    assert_eq!(refused, closed);
    assert_eq!(built, closed);
    assert_eq!(reaches, closed);
}

/// A call typed `Never` by a trait, whose implementation returns (#219).
/// With the path ended at the call, the second move of `t`, on the loop's
/// next turn, would not be seen. The implementation is an error (E0716),
/// so no command judges the caller.
#[test]
fn a_never_method_that_returns_is_an_error() {
    let source = "trait Stop {\n    fn stop(self) -> Never\n}\n\nstruct S { n: i64 }\n\nimpl Stop for S {\n    fn stop(self) {\n    }\n}\n\nfn eat(take s: String) {}\n\nfn main() {\n    const s = S { n: 1 }\n    const t = \"a long enough string to be on the heap\".to_string()\n    loop {\n        eat(take t)\n        s.stop()\n    }\n}\n";
    for command in ["check", "oc", "oc-census"] {
        let out = pin::run(command, "never_trait", source);
        let err = String::from_utf8_lossy(&out.stderr);
        assert_eq!(out.status.code(), Some(1), "{command}: {err}");
        assert!(err.contains("error[E0716]"), "{command}: {err}");
        assert!(out.stdout.is_empty(), "{command}");
    }
}

/// `view` returns a `ref Pair` said to come from a `String` parameter, no
/// part of which can hold a `Pair`. The validator goes on after a bound
/// view once for each part the view may be of; with none, it went on
/// nowhere and the two moves of `x` after the call were never checked
/// (the pilot accepted a program `check` rejects, E0505). Such a view is
/// now declared as the leaf it would lie in (og_types.leaf_result), so
/// the caller goes on and the second move is rejected, also when the
/// callee is only a stub.
#[test]
fn a_view_nothing_can_hold_is_checked_after() {
    for (tag, source, expected) in [("view_empty", "struct Pair { a: i64, b: i64 }\nfn stop() -> Never { loop {} }\nfn view(x: String) -> ref Pair { stop() }\nfn eat(take s: String) {}\n\nfn main() {\n    const x = \"hello\".to_string()\n    const v = view(x)\n    eat(take x)\n    eat(take x)\n}\n", Illegal), ("view_empty_loop", "struct Pair { a: i64, b: i64 }\nfn stop() -> Never { loop {} }\nfn view(x: String) -> ref Pair { loop {} }\nfn eat(take s: String) {}\n\nfn main() {\n    const x = \"hello\".to_string()\n    const v = view(x)\n    eat(take x)\n    eat(take x)\n}\n", Illegal), ("view_empty_stub", "struct Pair { a: i64, b: i64 }\nfn stop() -> Never { loop {} }\nfn view(x: String) -> ref Pair { std.process.exit(1) }\nfn eat(take s: String) {}\n\nfn main() {\n    const x = \"hello\".to_string()\n    const v = view(x)\n    eat(take x)\n    eat(take x)\n}\n", Illegal)] {
        pin(tag, source, expected);
        let (what, at) = fate(tag, source, "main");
        assert_eq!(what, "rejected", "{tag}: {at}");
    }
}

fn census_args(name: &str, args: &[&str]) -> (PathBuf, Output) {
    let file = Path::new(env!("CARGO_TARGET_TMPDIR")).join(format!("occ_{name}.and"));
    std::fs::write(&file, SOURCE).unwrap();
    let out = Command::new(compiler())
        .args(["oc-census", "--error-format=short"])
        .args(args)
        .arg(&file)
        .current_dir(fixtures::root())
        .output()
        .unwrap();
    assert_eq!(out.status.code(), Some(0), "{name}: {}", String::from_utf8_lossy(&out.stderr));
    (file, out)
}

/// `main` always reaches `nested`. Every blocker is listed, however many.
/// `calls_refused` depends on `ranged` alone. A refused function's calls
/// are followed: `uses_opt` waits on `opt` as well as on itself.
#[test]
fn blockers_name_what_a_function_waits_on() {
    let (_, out) = census_args("blockers", &["--blockers"]);
    let text = String::from_utf8_lossy(&out.stdout);
    let blocked: Vec<(&str, &str)> = text
        .lines()
        .filter_map(|l| l.strip_prefix("BLOCKED\t"))
        .map(|l| l.split_once('\t').unwrap())
        .collect();
    let of = |name: &str| {
        blocked
            .iter()
            .find(|(k, _)| k.ends_with(&format!(":{name}")))
            .unwrap_or_else(|| panic!("no BLOCKED line for {name}: {text}"))
            .1
    };
    let unresolved = |name: &str| blocked.iter().any(|(k, _)| k.ends_with(&format!(":{name}")));
    let refused = |name: &str| {
        text.lines().any(|line| line.starts_with("CENSUS\trefused\t") && line.contains(&format!(":{name}\t")))
    };
    assert_eq!(unresolved("calls_refused"), refused("ranged"), "{text}");
    if refused("ranged") {
        assert!(of("calls_refused").ends_with(":ranged") && !of("calls_refused").contains(','), "{text}");
    }
    let mut expected = vec!["nested"];
    expected.extend(["ranged", "opt", "uses_opt"].into_iter().filter(|n| refused(n)));
    assert!(!unresolved("first"), "{text}");
    let names = |name: &str| -> Vec<&str> {
        let mut v: Vec<_> = of(name).split(',').map(|k| k.rsplit(':').next().unwrap()).collect();
        v.sort_unstable();
        v
    };
    expected.sort_unstable();
    assert_eq!(names("main"), expected, "{text}");
    assert!(!text.lines().any(|l| l.starts_with("BLOCKED	") && l.ends_with("	*")), "{text}");
    // A refused `opt` keeps `uses_opt` undecided whether or not `uses_opt`
    // is built itself.
    if refused("opt") {
        let mut waits = vec!["opt"];
        if refused("uses_opt") {
            waits.push("uses_opt");
        }
        assert_eq!(names("uses_opt"), waits, "{text}");
    }
    assert!(of("nested").ends_with(":nested"), "{text}");
    for name in ["rename", "name_len", "clean"] {
        assert!(!blocked.iter().any(|(k, _)| k.ends_with(&format!(":{name}"))), "{name} is decided: {text}");
    }
    // The census lines and totals are those of a run without the option.
    let (_, plain) = census_args("blockers", &[]);
    let without: Vec<&str> = text.lines().filter(|l| !l.starts_with("BLOCKED\t")).collect();
    assert_eq!(without.join("\n"), String::from_utf8_lossy(&plain.stdout).trim_end(), "{text}");
}

/// `--function NAMES` prints the graph of each named function with its
/// fate, and nothing for the others.
#[test]
fn function_prints_only_the_named_graphs() {
    let (_, out) = census_args("function", &["--function", "nested,clean"]);
    let text = String::from_utf8_lossy(&out.stdout);
    let heads: Vec<&str> = text.lines().filter(|l| l.starts_with("OC-FUNCTION\t")).collect();
    assert_eq!(heads.len(), 2, "{text}");
    let head = |name: &str| {
        *heads
            .iter()
            .find(|l| l.split('\t').nth(1).unwrap().ends_with(&format!(":{name}")))
            .unwrap_or_else(|| panic!("{name}: {text}"))
    };
    assert_eq!(head("clean").split('\t').nth(3), Some("valid"), "{text}");
    assert!(head("nested").split('\t').nth(3).unwrap().starts_with("rejected"), "{text}");
    assert!(text.contains("<<< rejected"), "the rejecting node is marked: {text}");
    assert!(!text.lines().any(|l| l.starts_with("CENSUS\t") || l.starts_with("oc-census:")), "{text}");
}

/// `tools/oc_census_sharded.py` merges `--shard K/N` runs into exactly
/// the output of one `--blockers` run, whatever the number of shards.
#[test]
fn shards_merge_to_the_serial_census() {
    let (file, serial) = census_args("shard_serial", &["--blockers"]);
    let serial = String::from_utf8_lossy(&serial.stdout).to_string();
    for n in ["1", "3", "4"] {
        let merged = Path::new(env!("CARGO_TARGET_TMPDIR")).join(format!("occ_shard_{n}.txt"));
        let out = Command::new("python3")
            .arg(fixtures::root().join("tools/oc_census_sharded.py"))
            .arg(compiler())
            .arg(&file)
            .arg(&merged)
            .arg(n)
            .current_dir(fixtures::root())
            .output()
            .expect("python3 is needed to merge census shards");
        assert!(out.status.success(), "{n} shards: {}", String::from_utf8_lossy(&out.stderr));
        assert_eq!(std::fs::read_to_string(&merged).unwrap(), serial, "{n} shards");
    }
}

/// Keep the template separate from both the called instance and the
/// instance at String that checks the definition. They share a name.
#[test]
fn generic_callers_close_over_definition_checks() {
    let wrap = "fn make[T]() -> T { loop {} }\nfn wrap[T](x: T) -> T { make() }\nfn main() { if false { wrap(()) } }\n";
    let compare = include_str!("../../tests/run/option/compare.and");
    for (tag, source, names) in
        [("wrap_make", wrap, ["wrap", "make"]), ("option_compare", compare, ["same", "smallest"])]
    {
        let out = census(tag, source);
        assert_eq!(out.status.code(), Some(0), "{}", String::from_utf8_lossy(&out.stderr));
        let text = String::from_utf8_lossy(&out.stdout);
        let rows: Vec<_> = text.lines().filter(|l| l.starts_with("CENSUS\t")).collect();
        assert_eq!(rows.len(), 7, "{text}");
        let count = |name: &str, kind: &str, status: &str| {
            rows.iter()
                .filter(|l| {
                    l.starts_with(&format!("CENSUS\t{status}\t"))
                        && l.split('\t').nth(3) == Some("")
                        && l.ends_with(&format!(":{name}\t{kind}"))
                })
                .count()
        };
        assert_eq!(count("main", "normal", "valid"), 1, "{text}");
        for name in names {
            assert_eq!(count(name, "template", "generic"), 1, "{text}");
            assert_eq!(count(name, "instance", "valid"), 2, "{text}");
        }
    }
}

/// A copy instance can pass even when a second use of T is invalid.
#[test]
fn a_rejected_definition_check_keeps_the_caller_open() {
    let invalid = "fn dup[T](take x: T) -> (T, T) { (x, x) }\nfn main() { const p = dup(1) }\n";
    let out = census("dup", invalid);
    assert_eq!(out.status.code(), Some(0), "{}", String::from_utf8_lossy(&out.stderr));
    let text = String::from_utf8_lossy(&out.stdout);
    let instances: Vec<_> = text.lines().filter(|l| l.ends_with(":dup\tinstance")).collect();
    assert_eq!(instances.len(), 2, "{text}");
    assert_eq!(instances.iter().filter(|l| l.starts_with("CENSUS\trejected\t")).count(), 1, "{text}");
    let open = |l: &str| l.starts_with("CENSUS\tvalid\t") && l.contains("\topen\t");
    assert!(instances.iter().any(|l| open(l)), "{text}");
    assert!(text.lines().any(|l| open(l) && l.ends_with(":main\tnormal")), "{text}");
}

/// A bound that excludes String is checked at an opaque type instead, and
/// that instance closes the caller.
#[test]
fn a_definition_checked_at_an_opaque_type_closes_its_caller() {
    let source = "trait Shape { fn area(self) -> i64 }\nstruct Q { n: i64 }\nimpl Shape for Q { fn area(self) -> i64 { self.n } }\nfn total[T: Shape](a: T) -> i64 { a.area() }\nfn main() { const n = total(Q { n: 2 }); println(\"{n}\") }\n";
    let out = census("total", source);
    assert_eq!(out.status.code(), Some(0), "{}", String::from_utf8_lossy(&out.stderr));
    let text = String::from_utf8_lossy(&out.stdout);
    let closed = |end: &str| {
        text.lines()
            .filter(|l| {
                l.starts_with("CENSUS\tvalid\t") && l.split('\t').nth(3) == Some("") && l.ends_with(end)
            })
            .count()
    };
    assert_eq!(closed(":total\tinstance"), 2, "{text}");
    assert_eq!(closed(":main\tnormal"), 1, "{text}");
}

/// The borrowed argument is the whole Store. Only its tokens field
/// supplies the leaf used to read the text.
fn receiver_case(name: &str, body: &str, error: Option<&str>) {
    let source = r#"enum Kind { Word(String), Other }
struct Token { k: Kind }
struct Store { tokens: List[Token], tag: usize }
fn bump(mut n: usize) -> usize { n += 1; n }
fn read(text: str, n: usize) -> usize { text.len() + n }
fn count(a: usize, b: usize) -> usize { a + b }
impl Store {
    fn get(self) -> ref Token { self.tokens[0] }
    fn test(mut self, flag: bool) -> usize {
        const t = self.get()
        if t.k is .Word(s) {
            const d = s.as_str()
            BODY
        }
        0
    }
}
fn main() {}
"#
    .replace("BODY", body);
    let out = pin::run("oc-check", name, &source);
    assert_eq!(out.status.code(), Some(i32::from(error.is_some())), "{name}: {out:?}");
    let report = String::from_utf8_lossy(&out.stdout);
    if let Some(code) = error {
        assert!(
            report.contains("GATE3\treject\tPC ") && report.contains(&format!("\t{code}")),
            "{name}: {out:?}"
        );
    } else {
        assert!(report.contains("GATE3\taccept\t"), "{name}: {out:?}");
    }
}

#[test]
fn returned_receiver_pattern_leaf_liveness() {
    for (name, body, error) in [
        ("last_read", "const n = d.len(); self.tag = n; return n", None),
        (
            "owned_arm",
            "const owned = s.clone(); if flag { self.tag = 1; return owned.len() }; return d.len()",
            None,
        ),
        ("receiver_later_read", "self.tag = 1; return d.len()", Some("E0603")),
        ("copied_view", "const other = d; self.tag = 1; return other.len()", Some("E0603")),
        ("two_views", "const e = d; return read(e, d.len())", None),
        ("scalar_first", "return count(d.len(), bump(mut self.tag))", None),
        ("borrow_first", "return read(d, bump(mut self.tag))", Some("E0601")),
        ("inline_first", "return read(s.as_str(), bump(mut self.tag))", Some("E0601")),
        ("argument_exit", "return read(d, if flag { 2 } else { return 1 })", None),
        ("bytes_backedge", "for b in d.bytes() { self.tag = b as usize }", Some("E0603")),
        ("chars_backedge", "for c in d.chars() { self.tokens.clear() }", Some("E0601")),
        ("chars_break", "for c in d.chars() { self.tag = 1; break }", None),
        ("after_bytes", r#"for b in d.bytes() { println("{b}") }; self.tag = 2"#, None),
        (
            "moved_key",
            "const key = s.clone(); const saved = take key; return read(d, key.len())",
            Some("E0505"),
        ),
    ] {
        receiver_case(name, body, error);
    }
}

/// Register the read last so it runs before the write on every exit.
/// A backedge also has to account for the next iteration.
#[test]
fn returned_receiver_pattern_leaf_defers() {
    for (name, edge) in
        [("fall", ""), ("return", "; return 1"), ("break", "; break"), ("continue", "; continue")]
    {
        let block = if matches!(name, "break" | "continue") {
            format!("while flag {{ BODY{edge} }}")
        } else {
            format!("BODY{edge}")
        };
        let conflict = block.replace("BODY", "defer { println(d) }; self.tag = 2");
        receiver_case(&format!("view_live_{name}"), &conflict, Some("E0603"));
        let ordered = block.replace("BODY", "defer { self.tag = 2 }; defer { println(d) }");
        if name == "continue" {
            // Another iteration may read the same outer view again.
            receiver_case("view_next_iteration", &ordered, Some("E0603"));
        } else {
            receiver_case(&format!("view_done_{name}"), &ordered, None);
        }
    }
}

const SOURCE: &str = "struct Named { name: String, id: i64 }\n\nfn rename(mut a: Named) -> usize {\n    a.name = \"longer\".to_string()\n    1\n}\n\nfn name_len(a: Named, n: usize) -> usize {\n    a.name.len() + n\n}\n\nfn clean(mut a: Named) -> usize {\n    const k = rename(mut a)\n    name_len(a, k)\n}\n\nfn nested(mut a: Named) -> usize {\n    name_len(a, rename(mut a))\n}\n\nfn ranged(n: i64) -> i64 {\n    match n {\n        k @ 1..=3 => k,\n        _ => 0,\n    }\n}\n\nfn calls_refused(n: i64) -> i64 {\n    ranged(n) + 1\n}\n\nfn first[T](take x: T) -> T {\n    x\n}\n\nfn opt(xs: List[String]) -> Option[str] {\n    if xs.is_empty() { None } else { Some(xs[0].as_str()) }\n}\n\nfn uses_opt(xs: List[String]) -> usize {\n    const o = opt(xs)\n    if o is Some(s) {\n        return s.len()\n    }\n    0\n}\n\nfn main() {\n    var a = Named { name: \"n\".to_string(), id: 1 }\n    const k = clean(mut a) + nested(mut a)\n    const j = calls_refused(first(2))\n    var xs = List[String].new()\n    xs.push(\"a\".to_string())\n    println(\"{k} {j} {uses_opt(xs)}\")\n}\n";

/// A fixed scoped local is set without emitting its call
/// (oc_fixlocal.fixed_init), but its callee is still reached: when the
/// callee is refused, the caller is valid only with something open, never
/// closed. The census once read dependencies only from emitted calls, so
/// `f` and `main` counted as closed over a refused `mk` (#246).
#[test]
fn a_fixed_local_still_depends_on_its_call() {
    let src = "copy scoped struct V { data: str, n: usize }\nfn mk(p: str) -> V {\n    const n: usize = match p.len() {\n        k @ 1..=3 => k,\n        _ => 0,\n    }\n    V { data: p, n }\n}\nfn f() -> usize { const v = mk(\"hi\"); v.n }\nfn main() { println(\"{f()}\") }\n";
    assert_eq!(fate("fixed_dep_mk", src, "mk").0, "refused");
    for name in ["f", "main"] {
        let (verdict, detail) = fate(&format!("fixed_dep_{name}"), src, name);
        assert!(verdict != "valid" || detail == "open", "{name}: {verdict} {detail}");
    }
}

/// What the census says of a function does not depend on the order of
/// declarations. The preflight of a scoped call once read the state the
/// previous function left, and panicked when `f` came before `mk` (#246).
#[test]
fn a_verdict_does_not_depend_on_declaration_order() {
    let callee = "fn mk(p: str) -> V { var n: usize = 0; for c in p.chars() { n += c.len_utf8() }; V { data: p, n } }\n";
    let caller = "fn f(p: str) -> usize { const t = p; const v = mk(t); v.n }\n";
    let head = "copy scoped struct V { data: str, n: usize }\n";
    let tail = "fn main() { const s = \"xx\"; println(\"{f(s)}\") }\n";
    let before = fate("order_before", &format!("{head}{callee}{caller}{tail}"), "f");
    let after = fate("order_after", &format!("{head}{caller}{callee}{tail}"), "f");
    assert_eq!(before, after);
}

/// A program's own declaration of a runtime function is a host binding
/// only with the parameter and result types the library declares it with
/// (og_trust.host_binding). With other types it says nothing true of the
/// function linked, so its caller is refused, and the reason names the
/// symbol. It once counted by symbol and number of parameters alone, and
/// `and_rt_cstr_len(x: i32) -> i32` was valid.
#[test]
fn a_runtime_symbol_is_a_binding_only_with_the_library_types() {
    let cases: [(&str, &str, &str, Option<&str>); 18] = [
        ("exact_renamed", "extern \"C\" { fn and_rt_cstr_len(text: *u8) -> usize }\nfn main() {\n    const t = \"x\"\n    const x = unsafe { and_rt_cstr_len(t.as_ptr()) }\n    println(\"{x}\")\n}\n", "and_rt_cstr_len", None),
        ("exact_safe", "extern \"C\" { @safe fn and_rt_process_id() -> u32 }\nfn main() { println(\"{and_rt_process_id() > 0}\") }\n", "and_rt_process_id", None),
        ("alias", "type Len = usize\nextern \"C\" {\n    fn and_rt_cstr_len(p: *u8) -> Len\n}\nfn main() {\n    const t = \"x\"\n    const x = unsafe { and_rt_cstr_len(t.as_ptr()) }\n    println(\"{x}\")\n}\n", "and_rt_cstr_len", None),
        ("wrong_types", "extern \"C\" { fn and_rt_cstr_len(x: i32) -> i32 }\nfn main() {\n    const x = unsafe { and_rt_cstr_len(3) }\n    println(\"{x}\")\n}\n", "and_rt_cstr_len", Some("with other types than the library's")),
        ("wrong_result", "extern \"C\" { fn and_rt_cstr_len(p: *u8) -> i32 }\nfn main() {\n    const t = \"x\"\n    const x = unsafe { and_rt_cstr_len(t.as_ptr()) }\n    println(\"{x}\")\n}\n", "and_rt_cstr_len", Some("with other types than the library's")),
        ("wrong_mut", "extern \"C\" { fn and_rt_cstr_len(p: *mut u8) -> usize }\nfn main() {\n    var b: u8 = 0\n    const x = unsafe { and_rt_cstr_len(std.ptr.addr_of_mut(mut b)) }\n    println(\"{x}\")\n}\n", "and_rt_cstr_len", Some("with other types than the library's")),
        ("wrong_pointee", "extern \"C\" { fn and_rt_os_error_message(code: i32, out: *mut usize) }\nfn main() {\n    var n: usize = 0\n    unsafe { and_rt_os_error_message(0, std.ptr.addr_of_mut(mut n)) }\n    println(\"{n}\")\n}\n", "and_rt_os_error_message", Some("with other types than the library's")),
        ("take_mode", "extern \"C\" { fn and_rt_stream_flush(take fd: i32) -> i32 }\nfn main() {\n    const x = unsafe { and_rt_stream_flush(1) }\n    println(\"{x}\")\n}\n", "and_rt_stream_flush", Some("with other types than the library's")),
        ("wrong_arity", "extern \"C\" { fn and_rt_stream_flush(fd: i32, extra: i32) -> i32 }\nfn main() {\n    const x = unsafe { and_rt_stream_flush(1, 2) }\n    println(\"{x}\")\n}\n", "and_rt_stream_flush", Some("with other types than the library's")),
        ("safe_wrong_types", "extern \"C\" { @safe fn and_rt_cstr_len(x: i32) -> i32 }\nfn main() { println(\"{and_rt_cstr_len(1)}\") }\n", "and_rt_cstr_len", Some("with other types than the library's")),
        ("other_struct", "struct Text { n: i64 }\nextern \"C\" {\n    fn and_rt_os_error_message(code: i32, out: *mut Text)\n}\nfn main() {\n    var s = Text { n: 1 }\n    unsafe { and_rt_os_error_message(0, std.ptr.addr_of_mut(mut s)) }\n    println(\"{s.n}\")\n}\n", "and_rt_os_error_message", Some("with other types than the library's")),
        ("struct_result", "@repr(C)\nstruct Out { n: i64 }\nextern \"C\" {\n    fn and_rt_process_id() -> Out\n}\nfn main() {\n    const o = unsafe { and_rt_process_id() }\n    println(\"{o.n}\")\n}\n", "and_rt_process_id", Some("with other types than the library's")),
        ("param_order", "extern \"C\" { fn and_rt_fs_read_utf8(length: usize, path: *u8, out: *mut String) -> i32 }\nfn main() {\n    var s = String.new()\n    const c = unsafe { and_rt_fs_read_utf8(1, \"x\".as_ptr(), std.ptr.addr_of_mut(mut s)) }\n    println(\"{c}\")\n}\n", "and_rt_fs_read_utf8", Some("with other types than the library's")),
        ("pointer_depth", "extern \"C\" { fn and_rt_fs_read_bytes(path: *u8, length: usize, out: *mut *mut *mut u8, out_length: *mut usize) -> i32 }\nfn main() {\n    var q: *mut u8 = std.ptr.null[u8]()\n    var p: *mut *mut u8 = std.ptr.addr_of_mut(mut q)\n    var pp: *mut *mut *mut u8 = std.ptr.addr_of_mut(mut p)\n    var n: usize = 0\n    const c = unsafe { and_rt_fs_read_bytes(\"x\".as_ptr(), 1, pp, std.ptr.addr_of_mut(mut n)) }\n    println(\"{c}\")\n}\n", "and_rt_fs_read_bytes", Some("with other types than the library's")),
        ("added_result", "extern \"C\" { fn and_rt_arg(i: i32, out: *mut String) -> i32 }\nfn main() {\n    var s = String.new()\n    const c = unsafe { and_rt_arg(0, std.ptr.addr_of_mut(mut s)) }\n    println(\"{c}\")\n}\n", "and_rt_arg", Some("with other types than the library's")),
        ("missing_result", "extern \"C\" { fn and_rt_cstr_len(p: *u8) }\nfn main() {\n    const t = \"x\"\n    unsafe { and_rt_cstr_len(t.as_ptr()) }\n    println(\"done\")\n}\n", "and_rt_cstr_len", Some("with other types than the library's")),
        ("usize_as_u64", "extern \"C\" { fn and_rt_cstr_len(p: *u8) -> u64 }\nfn main() {\n    const t = \"x\"\n    const x = unsafe { and_rt_cstr_len(t.as_ptr()) }\n    println(\"{x}\")\n}\n", "and_rt_cstr_len", Some("with other types than the library's")),
        ("command_spawn", "extern \"C\" {\n    fn and_rt_command_wait(pid: i64, status: *mut i32) -> i32\n    fn and_rt_command_spawn(program: *u8, program_length: usize, args: *String, arg_count: usize, err_path: *u8, err_length: usize, pid: *mut i64) -> i32\n}\nfn main() {\n    const t = \"x\"\n    var s = String.new()\n    var p: i64 = 0\n    const x = unsafe { and_rt_command_spawn(t.as_ptr(), 1, std.ptr.addr_of(s), 0, t.as_ptr(), 0, std.ptr.addr_of_mut(mut p)) }\n    println(\"{x}\")\n}\n", "and_rt_command_spawn", Some("which the library does not declare")),
    ];
    for (tag, source, symbol, refusal) in cases {
        let (what, why) = fate(&format!("host_{tag}"), source, "main");
        match refusal {
            None => assert_eq!((what.as_str(), why.as_str()), ("valid", ""), "{tag}"),
            Some(reason) => {
                assert_eq!(what, "refused", "{tag}: {why}");
                assert!(
                    why.contains(&format!("the runtime's `{symbol}`")) && why.contains(reason),
                    "{tag}: {why}"
                );
            }
        }
    }
    // Reached through a wrapper, the wrapper is refused and its caller is
    // valid only with something open.
    let wrapped = "extern \"C\" { fn and_rt_cstr_len(x: i32) -> i32 }\nfn wrapper(v: i32) -> i32 { unsafe { and_rt_cstr_len(v) } }\nfn main() {\n    const x = wrapper(3)\n    println(\"{x}\")\n}\n";
    let (what, why) = fate("host_wrapper", wrapped, "wrapper");
    assert!(what == "refused" && why.contains("the runtime's `and_rt_cstr_len`"), "{what}: {why}");
    assert_eq!(fate("host_wrapper_main", wrapped, "main"), ("valid".to_string(), "open".to_string()));
}

/// The library directory with `from` replaced by `to` in `file`, as a
/// copy under the test's temporary directory.
fn changed_library(tag: &str, file: &str, from: &str, to: &str) -> PathBuf {
    // The library is at `std` once gate 7 moves it, at `stage0/std` before.
    let root = fixtures::root();
    let library = [root.join("std"), root.join("stage0/std")].into_iter().find(|p| p.is_dir()).unwrap();
    let copy = Path::new(env!("CARGO_TARGET_TMPDIR")).join(format!("occ_std_{tag}"));
    let _ = std::fs::remove_dir_all(&copy);
    std::fs::create_dir_all(&copy).unwrap();
    for entry in std::fs::read_dir(&library).unwrap() {
        let path = entry.unwrap().path();
        std::fs::copy(&path, copy.join(path.file_name().unwrap())).unwrap();
    }
    let text = std::fs::read_to_string(copy.join(file)).unwrap();
    assert!(text.contains(from), "{file} no longer has `{from}`");
    std::fs::write(copy.join(file), text.replace(from, to)).unwrap();
    copy
}

/// The host table's types are the library's own. The library modules that
/// declare runtime functions load and give a census. A library that
/// declares one with other types gets no verdict at all, from the census,
/// `oc` or `og` (og_trust.library_closed), whether the declaration is in
/// the prelude or in an imported module. A module the program does not
/// load is not read.
#[test]
fn a_library_declaration_must_match_the_host_table() {
    let imports = "import std.io\nimport std.fs\nimport std.env\nimport std.process\nfn main() {}\n";
    let plain = "fn main() {\n    println(\"ok\")\n}\n";
    let out = census("host_table", imports);
    assert_eq!(out.status.code(), Some(0), "{}", String::from_utf8_lossy(&out.stderr));
    let decls = pin::run("decls", "host_table_decls", imports);
    let decls = String::from_utf8_lossy(&decls.stdout);
    for symbol in ["stream_flush", "fs_exists", "env_var", "command_wait", "cstr_len", "arena_generation"] {
        assert!(decls.contains(&format!("@and_rt_{symbol} extern")), "{symbol} is not loaded: {decls}");
    }
    let changed = [
        (
            "io",
            "io.and",
            "fn and_rt_stream_flush(fd: i32) -> i32",
            "fn and_rt_stream_flush(take fd: i32) -> i32",
            imports,
        ),
        (
            "ffi",
            "ffi.and",
            "fn and_rt_cstr_len(p: *u8) -> usize",
            "fn and_rt_cstr_len(take p: *u8) -> usize",
            plain,
        ),
    ];
    for (tag, file, from, to, source) in changed {
        let library = changed_library(tag, file, from, to);
        let run = |command: &str, name: &str, text: &str| {
            let program = Path::new(env!("CARGO_TARGET_TMPDIR")).join(format!("occ_std_{tag}_{name}.and"));
            std::fs::write(&program, text).unwrap();
            Command::new(compiler())
                .args([command, "--error-format=short"])
                .arg(&program)
                .env("ANDLANG_STD_DIR", &library)
                .current_dir(fixtures::root())
                .output()
                .unwrap()
        };
        let outs =
            ["check", "oc-census", "oc", "og"].map(|command| (command, run(command, "loaded", source)));
        let unloaded = run("oc-census", "plain", plain);
        // Removed before anything is asserted, so a failure leaves no copy.
        std::fs::remove_dir_all(&library).unwrap();
        for (command, out) in outs {
            let err = String::from_utf8_lossy(&out.stderr);
            if command == "check" {
                assert_eq!(out.status.code(), Some(0), "the changed library still type checks: {err}");
                continue;
            }
            assert_eq!(out.status.code(), Some(3), "{tag} {command}: {err}");
            assert!(out.stdout.is_empty(), "{tag} {command}: {}", String::from_utf8_lossy(&out.stdout));
            assert!(
                err.contains("the library's declaration of `and_rt_")
                    && err.contains("differs from the host table's"),
                "{tag} {command}: {err}"
            );
        }
        // `plain` loads the prelude (ffi.and) and not std.io.
        let expected = if file == "io.and" { 0 } else { 3 };
        assert_eq!(
            unloaded.status.code(),
            Some(expected),
            "{tag}, a program that does not import the module"
        );
    }
}
