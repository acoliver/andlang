//! An expression statement reads a place. Only an explicit take consumes it.
use super::{check, decide};

fn accepted(name: &str, source: &str) {
    let (status, text) = check(name, source);
    assert_eq!(status, Some(0), "{name}: {text}");
    assert!(text.contains("GATE3\taccept\t"), "{name}: {text}");
}

fn rejected(name: &str, source: &str, site: &str) {
    let (status, text) = check(name, source);
    assert_eq!(status, Some(1), "{name}: {text}");
    assert!(text.starts_with("GATE3\treject\tPC "), "{name}: {text}");
    assert!(text.trim_end().ends_with(&format!("occ_{name}.and:{site}\tE0505")), "{name}: {text}");
}

fn evidence(command: &str, name: &str, source: &str) -> String {
    let (status, text) = decide(command, name, source);
    assert_eq!(status, Some(0), "{name} {command}: {text}");
    text
}

const BARE: &str = "fn main() {\n    var s = \"red\".to_string()\n    s;\n}\n";

#[test]
fn discarded_owner_stays_initialized_until_scope_exit() {
    let name = "discard_bare";
    accepted(name, BARE);
    let moves = evidence("oc-moves", name, BARE);
    assert!(moves.contains("MOVES\t0 same\t0 flow-only\t0 graph-only"), "{moves}");
    let drops = evidence("oc-drops", name, BARE);
    assert!(drops.contains("DROPS\t1 same\t0 graph-only\t0 core-only\t0 skipped"), "{drops}");
    accepted("discard_later_read", &BARE.replace("s;", "s;\n    println(\"{s}\")"));
}

#[test]
fn explicit_take_moves_once_and_subsequent_reads_fail() {
    let name = "discard_take";
    let taken = BARE.replace("s;", "take s;");
    accepted(name, &taken);
    let moves = evidence("oc-moves", name, &taken);
    assert!(moves.contains("MOVES\t1 same\t0 flow-only\t0 graph-only"), "{moves}");
    assert!(moves.contains("CONTROL\tmove removed\t2 of 2 noticed"), "{moves}");
    let drops = evidence("oc-drops", name, &taken);
    assert!(drops.contains("DROPS\t0 same\t0 graph-only\t0 core-only\t0 skipped"), "{drops}");
    rejected("discard_take_read", &taken.replace("s;", "s;\n    println(\"{s}\")"), "4:5");
    rejected("discard_take_place", &taken.replace("s;", "s;\n    s;"), "4:5");
}

#[test]
fn discarded_projections_read_the_selected_storage_once() {
    let field = r#"struct Duo { l: String, r: String }
fn main() {
    const d = Duo { l: "sun".to_string(), r: "sea".to_string() }
    d.l;
    println("{d.l} {d.r}")
}
"#;
    let indexed = r#"fn at(mut n: usize) -> usize { n += 1; 0 }
fn main() {
    var n = 0usize
    const a = ["red".to_string()]
    a[at(mut n)];
    println("{a[0]} {n}")
}
"#;
    for (name, source) in [("discard_field", field), ("discard_index", indexed)] {
        accepted(name, source);
        let moves = evidence("oc-moves", name, source);
        assert!(moves.contains("MOVES\t0 same\t0 flow-only\t0 graph-only"), "{moves}");
        evidence("oc-drops", name, source);
    }
    let mir = evidence("oc-mir", "discard_index", indexed);
    assert_eq!(mir.matches("call f0(").count(), 1, "{mir}");
}

const CHOICE: &str = r#"struct Seal { id: i64 }
impl Drop for Seal { fn drop(mut self) { println("{self.id}") } }
fn mint(i: i64) -> Seal { Seal { id: i } }
fn mark(i: i64) { println("{i}") }
fn work(flag: bool) {
    var a = mint(1)
    var b = mint(2)
    if flag {
        defer { mark(7) }
        mint(5)
    } else { mint(6) };
}
fn main() { work(true) }
"#;

#[test]
fn discarded_choice_retires_once_at_the_statement() {
    let implicit = CHOICE.replace("};", "}");
    for (name, src) in [("choice_explicit", CHOICE), ("choice_implicit", implicit.as_str())] {
        accepted(name, src);
        let drops = evidence("oc-drops", name, src);
        assert!(drops.contains("TEMPS\t1 same\t0 graph-only\t0 core-only"), "{drops}");
        assert!(drops.contains("LOCALS\t1 same\t0 graph-only\t0 core-only"), "{drops}");
        assert!(drops.contains("DROPS\t2 same\t0 graph-only\t0 core-only\t0 skipped"), "{drops}");
        let mir = evidence("oc-mir", name, src);
        assert_eq!(mir.matches("call f0(").count(), 4, "{mir}");
        assert!(!mir.contains("_ = call f0("), "{mir}");
    }
}

fn nodes(graph: &str) -> Vec<&str> {
    let (_, code) = graph.split_once("(fun pc => List.nth_error [").unwrap();
    code.split_once("] pc)").unwrap().0.trim().lines().collect()
}

#[test]
fn deferred_arm_keeps_its_value_until_the_join() {
    let src = CHOICE.replace("if flag", "defer { mark(9) }\n    if flag").replace("};", "};\n    mark(8)");
    let graph = evidence("oc", "discard_defer_order", &src);
    let pc = nodes(&graph);
    // The statement owns slot 5. The first arm owns 7 during its defer.
    for (at, expected) in [
        (23, "FallTo 24"),
        (24, "Open Exit.Block 25"),
        (25, "Declare 6 26"),
        (26, "Declare 5 27"),
        (30, "Test 31 47"),
        (32, "Declare 7 33"),
        (36, "Core2.Call 0 "),
        (36, "Store (Syntax.Owner (7, [])) 37"),
        (41, "(7)%Z"),
        (42, "Core2.Call 1 "),
        (45, "Move (7, []))) (CallGraph.Store (Syntax.Owner (5, [])) 46"),
        (46, "FallTo 54"),
        (51, "Core2.Call 0 "),
        (51, "Store (Syntax.Owner (5, [])) 52"),
        (53, "FallTo 54"),
        (54, "FallTo 55"), // statement closes before mark(8) and then mark(9)
        (57, "(8)%Z"),
        (58, "Core2.Call 1 "),
        (63, "(9)%Z"),
        (64, "Core2.Call 1 "),
    ] {
        assert!(pc[at].contains(expected), "PC {at}: {}", pc[at]);
    }
}

#[test]
fn returning_arm_has_no_result_to_retire() {
    let src = CHOICE.replace("mint(5)", "return").replace("};", "};\n    mark(8)");
    let name = "discard_return";
    accepted(name, &src);
    let graph = evidence("oc", name, &src);
    let pc = nodes(&graph);
    assert!(pc[30].contains("Test 31 51"));
    assert!(pc[34].contains("Test 35 43"));
    assert!(pc[42].contains("Perform (CallGraph.Raise) 43"));
    assert!(pc[46].contains("(7)%Z"));
    assert!(pc[47].contains("Core2.Call 1 "));
    assert!(pc[50].contains("CallGraph.Give"));
    assert!(!pc[31..51].iter().any(|n| n.contains("Store (Syntax.Owner (5, []))")));
    assert!(pc[55].contains("Store (Syntax.Owner (5, [])) 56"));
    let drops = evidence("oc-drops", name, &src);
    assert!(drops.contains("TEMPS\t1 same\t0 graph-only\t0 core-only"), "{drops}");
    assert!(drops.contains("DROPS\t4 same\t0 graph-only\t0 core-only\t0 skipped"), "{drops}");
}

const BUILT: &str = r#"struct Seal { id: i64 }
impl Drop for Seal { fn drop(mut self) { println("{self.id}") } }
struct Two { a: Seal, b: Seal }
enum Held { Pair(Seal, Seal), None }
fn mint(i: i64) -> Seal { Seal { id: i } }
fn work(flag: bool) {
    const s = mint(1)
    BUILD;
    println("9")
}
fn main() { work(true) }
"#;

/// The statement owns the value built, so both sides destroy it once at
/// the statement's end, before the next statement runs.
#[test]
fn discarded_constructor_retires_once_at_the_statement() {
    for (name, build) in [
        ("built_variant", "Held.Pair(take s, mint(2))"),
        ("built_struct", "Two { a: take s, b: mint(2) }"),
        ("built_tuple", "(take s, mint(2))"),
    ] {
        let source = BUILT.replace("BUILD", build);
        accepted(name, &source);
        let drops = evidence("oc-drops", name, &source);
        assert!(drops.contains("TEMPS\t1 same\t0 graph-only\t0 core-only"), "{drops}");
        assert!(drops.contains("\t0 graph-only\t0 core-only\t0 skipped"), "{drops}");
        let moves = evidence("oc-moves", name, &source);
        assert!(moves.contains("MOVES\t1 same\t0 flow-only\t0 graph-only\t0 skipped"), "{moves}");
        assert_eq!(evidence("interp", name, &source), "1\n2\n9\n");
        let reused = source.replace("println(\"9\")", "println(\"{s.id}\")");
        rejected(&format!("{name}_reused"), &reused, "9:15");
    }
}

/// A part that returns leaves the parts already built to that exit, and
/// the whole value to the statement's own end.
#[test]
fn discarded_constructor_with_a_returning_part_retires_on_each_exit() {
    let name = "built_exit";
    let source = BUILT.replace("BUILD", "Held.Pair(mint(3), if flag { return } else { mint(2) })");
    accepted(name, &source);
    let drops = evidence("oc-drops", name, &source);
    assert!(drops.contains("TEMPS\t2 same\t0 graph-only\t0 core-only"), "{drops}");
    assert_eq!(evidence("interp", name, &source), "3\n1\n");
    let completes = source.replace("work(true)", "work(false)");
    assert_eq!(evidence("interp", "built_completes", &completes), "3\n2\n9\n1\n");
}
