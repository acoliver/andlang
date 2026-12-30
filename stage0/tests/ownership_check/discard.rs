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
