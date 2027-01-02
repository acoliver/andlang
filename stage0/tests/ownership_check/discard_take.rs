use super::{check, decide, drops};

#[test]
fn discarded_take_preserves_moves_and_cleanup() {
    let source = include_str!("../../../tests/run/drop/take_temporary.and");
    let (code, text) = check("discard_take_original", source);
    assert_eq!(code, Some(0), "{text}");
    assert!(text.contains("GATE3\taccept\t"), "{text}");
    let (code, text) = drops("discard_take_original", source);
    assert_eq!(code, Some(0), "{text}");
    assert!(text.starts_with("TEMPS\t6 same\t0 graph-only\t0 core-only\n"), "{text}");
    assert!(text.ends_with("DROPS\t4 same\t0 graph-only\t0 core-only\t0 skipped\n"), "{text}");
    let (code, text) = decide("oc-moves", "discard_take_original", source);
    assert_eq!(code, Some(0), "{text}");
    assert!(text.ends_with("MOVES\t11 same\t0 flow-only\t0 graph-only\t0 skipped\n"), "{text}");
}

const LOUD: &str = r#"struct Loud { n: usize }
impl Drop for Loud { fn drop(mut self) { println("{self.n}") } }
fn make(n: usize) -> Loud { Loud { n } }
fn after() {}
fn main() {
    var d = make(1)
    const _ = take d
    after()
}
"#;

#[test]
fn the_statement_retires_the_moved_value_before_the_next_call() {
    let (code, mir) = decide("oc-mir", "discard_take_end", LOUD);
    assert_eq!(code, Some(0), "{mir}");
    // oc-drops does not count this standalone discard. Check that the
    // move initializes a fresh slot in the block that ends before after().
    let main = mir.split_once(" main\n").unwrap().1.split("\nfn ").next().unwrap();
    assert_eq!(main.matches(" = move ").count(), 1, "{main}");
    let owner = main.lines().find_map(|l| l.trim().split_once(" = call ")).unwrap().0;
    let (before, _) = main.split_once(" = move ").unwrap();
    let start = before.rfind("open block\n").unwrap() + "open block\n".len();
    let statement = &main[start..];
    let mut lines = statement.lines().map(str::trim);
    let temp = lines.next().unwrap().strip_prefix("declare ").unwrap();
    assert_ne!(temp, owner, "{main}");
    assert_eq!(lines.next().unwrap(), format!("{temp} = move {owner}"), "{main}");
    let exit = lines.next().unwrap().strip_prefix("fall ").unwrap();
    assert_eq!(lines.next().unwrap(), format!("{exit}:"), "{main}");
    assert_eq!(lines.next().unwrap(), "open block", "{main}");
    assert!(lines.next().unwrap().starts_with("_ = call "), "{main}");
}

fn conflict(name: &str, source: &str, site: &str) {
    let (code, text) = check(name, source);
    assert_eq!(code, Some(1), "{text}");
    let line = text.lines().last().unwrap();
    assert!(line.starts_with("GATE3\treject\tPC ") && line.ends_with(site), "{text}");
}

#[test]
fn a_second_take_needs_reinitialization() {
    let twice = LOUD.replace("    after()", "    const _ = take d");
    conflict("discard_take_twice", &twice, ":8:15\tE0505");
    let fresh = twice
        .replace("    const _ = take d\n    const _", "    const _ = take d\n    d = make(2)\n    const _");
    let (code, text) = check("discard_take_fresh", &fresh);
    assert_eq!(code, Some(0), "{text}");
}

#[test]
fn a_move_checks_the_live_loan_of_a_field() {
    let live = r#"struct D { text: String, n: i64 }
fn main() {
    var d = D { text: String.from("ok"), n: 4 }
    const s = d.text.as_str()
    const _ = take d
    println(s)
}
"#;
    conflict("discard_take_live", live, ":5:15\tE0603");
    let dead = live.replace("    const _ = take d\n    println(s)", "    println(s)\n    const _ = take d");
    let (code, text) = check("discard_take_dead", &dead);
    assert_eq!(code, Some(0), "{text}");
}
