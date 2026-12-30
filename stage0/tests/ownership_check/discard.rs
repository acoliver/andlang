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
        (23, "Open Exit.Block 24"),
        (25, "Declare 5 26"),
        (29, "Test 30 46"),
        (31, "Declare 7 32"),
        (35, "Core2.Call 0 "),
        (35, "Store (Syntax.Owner (7, [])) 36"),
        (41, "Core2.Call 1 "),
        (44, "Move (7, []))) (CallGraph.Store (Syntax.Owner (5, [])) 45"),
        (45, "FallTo 53"),
        (50, "Core2.Call 0 "),
        (50, "Store (Syntax.Owner (5, [])) 51"),
        (52, "FallTo 53"),
        (53, "FallTo 54"), // statement closes before mark(8) and then mark(9)
        (56, "(8)%Z"),
        (57, "Core2.Call 1 "),
        (62, "(9)%Z"),
        (63, "Core2.Call 1 "),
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
    assert!(pc[29].contains("Test 30 50"));
    assert!(pc[46].contains("Core2.Call 1 "));
    assert!(pc[49].contains("CallGraph.Give"));
    assert!(!pc[30..50].iter().any(|n| n.contains("Store (Syntax.Owner (5, []))")));
    assert!(pc[54].contains("Store (Syntax.Owner (5, [])) 55"));
    let drops = evidence("oc-drops", name, &src);
    assert!(drops.contains("TEMPS\t1 same\t0 graph-only\t0 core-only"), "{drops}");
    assert!(drops.contains("DROPS\t4 same\t0 graph-only\t0 core-only\t0 skipped"), "{drops}");
}
