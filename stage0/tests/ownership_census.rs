//! The census of the ownership MIR pilot (`andlang oc-census`,
//! compiler/src/oc_census.and): what the pilot makes of each function of
//! a program. It measures and never admits a program.

mod fixtures;

use std::path::{Path, PathBuf};
use std::process::{Command, Output};
use std::sync::OnceLock;

fn compiler() -> &'static Path {
    static EXE: OnceLock<PathBuf> = OnceLock::new();
    EXE.get_or_init(|| fixtures::build_stage1("andlang-oc-census-stage1"))
}

fn census(name: &str, source: &str) -> Output {
    let file = Path::new(env!("CARGO_TARGET_TMPDIR")).join(format!("occ_{name}.and"));
    std::fs::write(&file, source).unwrap();
    Command::new(compiler())
        .args(["oc-census", "--error-format=short"])
        .arg(&file)
        .current_dir(fixtures::root())
        .output()
        .unwrap()
}

/// One function of each fate the census can be made to report. `nested`
/// lends `a` and then lends it `mut` in a later argument, so its frame is
/// rejected. `ranged` and `opt` use forms the pilot does not build yet,
/// and stay in the graph with their signatures, so `calls_refused` is
/// still checked: its frame is valid, but `open`, as is `main`, which
/// reaches functions that are not valid. A generic definition is counted
/// apart from its instance, which is `open` too: the definition is not
/// checked. When the pilot learns to build one of the
/// refused forms, replace it here with one it still refuses.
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
    // Its definition is not checked, so the instance decides nothing.
    assert_eq!(row("first", "instance")[1..4], ["valid", row("first", "instance")[2], "open"], "{text}");
    assert_eq!(row("first", "template")[1], "generic", "{text}");
    let nested = row("nested", "normal");
    assert!(nested[1] == "rejected" && nested[3].starts_with('+'), "{text}");
    let ranged = row("ranged", "normal");
    assert!(ranged[1] == "refused" && ranged[3].contains("this kind of pattern"), "{text}");
    for name in ["opt", "uses_opt"] {
        let r = row(name, "normal");
        assert!(r[1] == "refused" && r[3].contains("which is scoped"), "{name}: {text}");
    }
    for name in ["calls_refused", "main"] {
        let r = row(name, "normal");
        assert!(r[1] == "valid" && r[3] == "open", "{name}: {text}");
    }
    assert_eq!(
        text.lines().last().unwrap(),
        "oc-census: 10 functions: valid 6 (3 with everything they reach valid), rejected 1, budget 0, escapes 0, refused 3, unknown 0; generic definitions 1",
    );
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

/// A call typed `Never` by a trait, whose implementation returns (#219):
/// the pilot refuses the caller instead of ending its path there. With the
/// path ended, the second move of `t`, on the loop's next turn, would not
/// be seen.
#[test]
fn a_never_call_of_a_method_that_returns_is_refused() {
    let (what, why) = fate("never_trait", "trait Stop {\n    fn stop(self) -> Never\n}\n\nstruct S { n: i64 }\n\nimpl Stop for S {\n    fn stop(self) {\n    }\n}\n\nfn eat(take s: String) {}\n\nfn main() {\n    const s = S { n: 1 }\n    const t = \"a long enough string to be on the heap\".to_string()\n    loop {\n        eat(take t)\n        s.stop()\n    }\n}\n", "main");
    assert_eq!(what, "refused", "{why}");
    assert!(
        why.contains("`Never` value from other than a call of a function declared to return it"),
        "{why}"
    );
}

/// `view` returns a `ref Pair` said to come from a `String` parameter, no
/// part of which can hold a `Pair`. The validator goes on after a bound
/// view once for each part the view may be of, so here it went on
/// nowhere: the two moves of `x` after the call were never checked, and
/// the pilot accepted a program `check` rejects (E0505). Such a view is
/// now refused, where it is declared and where it is called, so the
/// caller is refused too when the callee is only a stub.
#[test]
fn a_view_nothing_can_hold_is_refused() {
    for (tag, source) in [("view_empty", "struct Pair { a: i64, b: i64 }\nfn stop() -> Never { loop {} }\nfn view(x: String) -> ref Pair { stop() }\nfn eat(take s: String) {}\n\nfn main() {\n    const x = \"hello\".to_string()\n    const v = view(x)\n    eat(take x)\n    eat(take x)\n}\n"), ("view_empty_loop", "struct Pair { a: i64, b: i64 }\nfn stop() -> Never { loop {} }\nfn view(x: String) -> ref Pair { loop {} }\nfn eat(take s: String) {}\n\nfn main() {\n    const x = \"hello\".to_string()\n    const v = view(x)\n    eat(take x)\n    eat(take x)\n}\n")] {
        let (what, why) = fate(tag, source, "view");
        assert_eq!(what, "refused", "{tag}: {why}");
        assert!(why.contains("no part of a parameter it may come from can hold"), "{tag}: {why}");
    }
    let (what, why) = fate("view_empty_stub", "struct Pair { a: i64, b: i64 }\nfn stop() -> Never { loop {} }\nfn view(x: String) -> ref Pair { std.process.exit(1) }\nfn eat(take s: String) {}\n\nfn main() {\n    const x = \"hello\".to_string()\n    const v = view(x)\n    eat(take x)\n    eat(take x)\n}\n", "main");
    assert_eq!(what, "refused", "{why}");
    assert!(why.contains("no part of a parameter it may come from can hold"), "{why}");
    // With a result a `String` can hold, the second move is reached.
    let (what, at) = fate("view_held", "struct Pair { a: i64, b: i64 }\nfn stop() -> Never { loop {} }\nfn view(x: String) -> ref String { stop() }\nfn eat(take s: String) {}\n\nfn main() {\n    const x = \"hello\".to_string()\n    const v = view(x)\n    eat(take x)\n    eat(take x)\n}\n", "main");
    assert_eq!(what, "rejected", "{at}");
}

const SOURCE: &str = "struct Named { name: String, id: i64 }\n\nfn rename(mut a: Named) -> usize {\n    a.name = \"longer\".to_string()\n    1\n}\n\nfn name_len(a: Named, n: usize) -> usize {\n    a.name.len() + n\n}\n\nfn clean(mut a: Named) -> usize {\n    const k = rename(mut a)\n    name_len(a, k)\n}\n\nfn nested(mut a: Named) -> usize {\n    name_len(a, rename(mut a))\n}\n\nfn ranged(n: i64) -> i64 {\n    match n {\n        1..=3 => 1,\n        _ => 0,\n    }\n}\n\nfn calls_refused(n: i64) -> i64 {\n    ranged(n) + 1\n}\n\nfn first[T](take x: T) -> T {\n    x\n}\n\nfn opt(xs: List[String]) -> Option[str] {\n    if xs.is_empty() { None } else { Some(xs[0].as_str()) }\n}\n\nfn uses_opt(xs: List[String]) -> usize {\n    const o = opt(xs)\n    if o is Some(s) {\n        return s.len()\n    }\n    0\n}\n\nfn main() {\n    var a = Named { name: \"n\".to_string(), id: 1 }\n    const k = clean(mut a) + nested(mut a)\n    const j = calls_refused(first(2))\n    var xs = List[String].new()\n    xs.push(\"a\".to_string())\n    println(\"{k} {j} {uses_opt(xs)}\")\n}\n";
