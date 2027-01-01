use super::{check, decide, drops};

#[test]
fn stopping_indices_preserve_the_element_move_restriction() {
    let source = r#"fn get(a: [String; 1]) -> ref [String; 1] { a }
fn main() {
    const s = String.from("owned")
    const items = [take s]
    const n = loop {
        const x = BASE[break 1usize]
        break 2usize;
    }
    println("{n}")
}
"#;
    accepted("ij_stop_place", &source.replace("BASE", "items"));
    for (name, base) in [("fresh", "[take s]"), ("view", "items[..]"), ("returned", "get(items)")] {
        let mut text = source.replace("BASE", base);
        if name == "fresh" {
            text = text.replace("    const items = [take s]\n", "");
        }
        let label = format!("ij_stop_{name}");
        let (status, verdict) = check(&label, &text);
        assert_eq!(status, Some(3), "{label}: {verdict}");
        assert!(verdict.starts_with("GATE3\trefused\toc: a stopping index may consume"), "{verdict}");
        let (status, graph) = decide("oc", &label, &text);
        assert_eq!(status, Some(3), "{label}: {graph}");
        assert!(graph.is_empty(), "{label}: unexpected graph: {graph}");
        let copy = text
            .replace("String; 1", "i64; 1")
            .replace("String.from(\"owned\")", "3")
            .replace("take s]", "s]");
        accepted(&format!("{label}_copy"), &copy);
    }
}

#[test]
fn a_receiver_exit_runs_only_the_reached_indices() {
    let src = r#"fn pick(mut i: usize) -> usize { i += 1; 0 }
fn later() -> usize { 0 }
fn main() {
    var b = [[Box.new([1, 2])]]
    var i = 0usize
    const n = loop {
        defer { b = [[Box.new([3, 4])]] }
        const x = b[pick(mut i)][break { defer { i += 2 }; 5usize }].get()[later()]
        break 6usize;
    }
    println("{n}")
}
"#;
    let write = "b = [[Box.new([3, 4])]]";
    for (name, text) in [("explicit", src.to_string()), ("implicit", src.replace(".get()", ""))] {
        let label = format!("ij_receiver_{name}");
        accepted(&label, &text);
        let (code, mir) = decide("oc-mir", &label, &text);
        assert_eq!(code, Some(0), "{mir}");
        assert_eq!(mir.matches("call f0(").count(), 1, "{mir}");
        assert!(!mir.contains("call f1("), "{mir}");
        let (_, path) = mir.rsplit_once(" main\n").unwrap();
        let (mut reached, _) = path.split_once("  break ").unwrap();
        assert_eq!(reached.matches("hold #").count(), 1, "{mir}");
        assert_eq!(reached.matches("exit #").count(), 1, "{mir}");
        for event in ["call f0(lend s1)", "hold #0 shared s0", "s1 = stand", "exit #0", "s0 = stand"] {
            reached = reached.split_once(event).unwrap_or_else(|| panic!("missing {event}: {mir}")).1;
        }
        let conflict = text.replace("i += 2", write);
        let column = conflict.lines().nth(7).unwrap().find("[[Box").unwrap() + 1;
        rejects(&format!("{label}_live"), &conflict, &format!(":8:{column}\tE0603"));
    }
}

#[test]
fn a_box_dereference_selects_storage_before_the_first_index() {
    let src = r#"fn main() {
    var b = Box.new([1, 2])
    const n = loop {
        const x = b[break { b = Box.new([3, 4]); 5usize }]
        break 6usize;
    }
    println("{n}")
}
"#;
    let write = "b = Box.new([3, 4])";
    let deferred = src.replace(write, &format!("defer {{ {write} }}"));
    let plain = src.replace("Box.new([1, 2])", "[1, 2]").replace("Box.new([3, 4])", "[3, 4]");
    accepted("ij_plain_first", &plain);
    for (kind, source) in
        [("read", src.to_string()), ("bind", src.replace("const x", "ref x")), ("inner", deferred)]
    {
        for base in ["b", "b.get()"] {
            let text = source.replace("b[break", &format!("{base}[break"));
            let column = text.lines().nth(3).unwrap().find("Box.new").unwrap() + 1;
            rejects(&format!("ij_box_{kind}_{column}"), &text, &format!(":4:{column}\tE0603"));
        }
    }
    let clean = src.replace("{ b = Box.new([3, 4]); 5usize }", "5usize");
    let first = clean
        .replace("Box.new([1, 2])", "[Box.new([1, 2])]")
        .replace("b[break", "b[break 2usize].get()[break");
    accepted("ij_box_first_exit", &first);
    let (code, mir) = decide("oc-mir", "ij_box_first_exit", &first);
    assert_eq!(code, Some(0), "{mir}");
    for unreachable in ["hold #", "exit #", "release #", "copy s0"] {
        assert!(!mir.contains(unreachable), "{mir}");
    }
    assert_eq!(mir.matches("  break L").count(), 1, "{mir}");
    // A write in the index after the one that breaks is in no path (D034).
    let dead_write = clean
        .replace("Box.new([1, 2])", "[Box.new([1, 2])]")
        .replace("b[break 5usize]", "b[break 2usize].get()[break { b = [Box.new([3, 4])]; 5usize }]");
    accepted("ij_box_dead_write", &dead_write);
    for (name, unsupported) in [
        ("mut", clean.replace("b[break", "b.get_mut()[break")),
        ("move", clean.replace("[1, 2]", "[String.from(\"a\")]").replace("b[break", "b.get()[break")),
    ] {
        let label = format!("ij_box_refuse_{name}");
        let (code, verdict) = check(&label, &unsupported);
        assert_eq!(code, Some(3), "{verdict}");
        assert!(verdict.starts_with("GATE3\trefused\t"), "{verdict}");
        assert_eq!(decide("oc", &label, &unsupported), (Some(3), String::new()));
    }
}

#[test]
fn a_box_jump_keeps_the_alias_parent_but_not_a_direct_sibling() {
    let src = r#"struct Pair { a: Box[[i64; 2]], b: i64 }
fn main() {
    var p = Pair { a: Box.new([1, 2]), b: 2 }
    ref r = p
    const n = loop {
        const x = r.a[break { p.b = 7; 5usize }]
        break 6usize;
    }
    println("{n}")
}
"#;
    rejects("ij_box_alias", src, ":6:37\tE0603");
    rejects("ij_box_typed", &src.replace("ref r =", "const r: ref Pair ="), ":6:37\tE0603");
    accepted("ij_box_field", &src.replace("r.a[", "p.a["));
    let explicit = src.replace("a[break", "a.get()[break");
    rejects("ij_get_alias", &explicit, ":6:43\tE0603");
    rejects("ij_get_typed", &explicit.replace("ref r =", "const r: ref Pair ="), ":6:43\tE0603");
    accepted("ij_get_field", &explicit.replace("r.a.get()", "p.a.get()"));
}

#[test]
fn a_box_selection_ends_between_operand_and_iteration_cleanup() {
    let src = r#"fn tick(mut z: usize) -> usize { z += 1; z }
fn main() {
    var b = Box.new([1, 2])
    var z = 0usize
    const n = loop {
        defer { b = Box.new([3, 4]) }
        const x = b[break { defer { tick(mut z); }; 5usize }]
        break 6usize;
    }
    println("{n}")
}
"#;
    accepted("ij_box_cleanup", src);
    let explicit = src.replace("b[break", "b.get()[break");
    accepted("ij_get_cleanup", &explicit);
    let (status, mir) = decide("oc-mir", "ij_box_order", src);
    assert_eq!(status, Some(0), "{mir}");
    assert_eq!(decide("oc-mir", "ij_get_order", &explicit), (status, mir.clone()));
    let (_, path) = mir.rsplit_once(" main\n").unwrap();
    let (mut reached, _) = path.split_once("  break ").unwrap();
    assert_eq!(reached.matches("call f0(").count(), 1, "{mir}");
    assert_eq!(reached.matches("exit #0").count(), 1, "{mir}");
    for event in ["hold #0 shared s0", "call f0(lend s1)", "exit #0", "s0 = stand"] {
        reached = reached.split_once(event).unwrap_or_else(|| panic!("missing {event}: {mir}")).1;
    }
}

#[test]
fn an_explicit_box_receiver_is_selected_once_before_a_stopping_index() {
    let src = r#"fn pick(mut i: usize) -> usize { i += 1; 0 }
fn main() {
    var b = [Box.new([1, 2])]
    var i = 0usize
    const n = loop {
        const x = b[pick(mut i)].get()[break { defer { i += 2 }; 5usize }]
        break 6usize;
    }
    println("{n}")
}
"#;
    accepted("ij_get_once", src);
    let (status, mir) = decide("oc-mir", "ij_get_once", src);
    assert_eq!(status, Some(0), "{mir}");
    assert_eq!(mir.matches("call f0(").count(), 1, "{mir}");
    let implicit = src.replace(".get()", "");
    assert_eq!(decide("oc-mir", "ij_auto_once", &implicit), (status, mir));
    let write = src.replace("defer { i += 2 }", "b[0] = Box.new([3, 4])");
    rejects("ij_get_write", &write, ":6:55\tE0603");
    rejects("ij_auto_write", &write.replace(".get()", ""), ":6:49\tE0603");
}

const BREAK: &str = include_str!("../../../tests/run/ref/defer_order_on_direct_index_break.and");
const CONTINUE: &str = include_str!("../../../tests/run/ref/defer_order_on_direct_index_continue.and");

fn accepted(name: &str, source: &str) {
    let (status, text) = check(name, source);
    assert_eq!(status, Some(0), "{name}: {text}");
    assert!(text.contains("GATE3\taccept\t"), "{name}: {text}");
}

fn rejects(name: &str, source: &str, site: &str) {
    let (status, text) = check(name, source);
    assert_eq!(status, Some(1), "{name}: {text}");
    let line = text.lines().last().unwrap();
    assert!(line.starts_with("GATE3\treject\tPC ") && line.ends_with(site), "{name}: {text}");
}

#[test]
fn a_later_index_can_leave_the_iteration() {
    accepted("ij_break", BREAK);
    accepted("ij_continue", CONTINUE);
}

#[test]
fn a_parent_grant_lives_through_conditional_index_and_bound_exits() {
    let edge = r#"struct Grid { a: [[usize; 1]; 1], b: usize }
fn flag() -> bool { true }
fn main() {
    var t = Grid { a: [[1]], b: 2 }
    ref r = t
    const y = loop {
        const x = r.a[0][if flag() { break { t.b = 8; 4usize } } else { 0usize }]
        break x;
    }
    t.b = 5
    println("{y}")
}
"#;
    rejects("ij_parent_conditional", edge, ":7:52\tE0603");
    let direct =
        edge.replace("if flag() { break { t.b = 8; 4usize } } else { 0usize }", "break { t.b = 8; 4usize }");
    rejects("ij_parent_direct", &direct, ":7:40\tE0603");
    accepted("ij_parent_no_write", &edge.replace("t.b = 8; ", ""));
    accepted("ij_parent_disjoint_field", &edge.replace("r.a[", "t.a["));

    let deferred = edge.replace(
        "if flag() { break { t.b = 8; 4usize } } else { 0usize }",
        "if flag() { break { defer { t.b = 8 }; 4usize } } else { 0usize }",
    );
    rejects("ij_parent_inner_defer", &deferred, ":7:60\tE0603");
}

#[test]
fn first_array_bounds_keep_the_parent_until_the_exit_operand_finishes() {
    let bound = r#"struct D { a: [i64; 2], b: usize }
fn main() {
    var t = D { a: [3, 4], b: 0 }
    ref r = t
    const y = loop {
        const xs = r.a[..if t.b == 0 { break { t.b = 8; 4i64 } } else { 1usize }]
        break xs[0];
    }
    println("{y}")
}
"#;
    rejects("ij_parent_bound", bound, ":6:54\tE0603");
    accepted("ij_parent_bound_no_write", &bound.replace("t.b = 8; ", ""));
    let temporary = bound
        .replace("4i64", "4usize")
        .replace("else { 1usize }]", "else { 1usize }].len()")
        .replace("break xs[0];", "break xs;");
    rejects("ij_parent_temporary_bound", &temporary, ":6:54\tE0603");
    accepted("ij_parent_temporary_bound_no_write", &temporary.replace("t.b = 8; ", ""));
    let typed = bound.replace("ref r =", "const r: ref D =");
    let length = temporary.replace("ref r =", "const r: ref D =");
    let indexed = typed.replace("1usize }]", "1usize }][0]").replace("break xs[0];", "break xs;");
    for (name, src) in [("named", typed), ("length", length), ("indexed", indexed)] {
        rejects(&format!("ij_typed_{name}"), &src, ":6:54\tE0603");
        accepted(&format!("ij_subview_{name}"), &src.replace("a[..if", "a[..][..if"));
        accepted(&format!("ij_field_{name}"), &src.replace("r.a[", "t.a["));
        let outer =
            src.replace("t.b = 8; ", "").replace("const xs =", "defer { t.b = 8 }\n        const xs =");
        accepted(&format!("ij_outer_{name}"), &outer);
    }
}

const ORDER: &str = r#"fn first() -> usize { 1 }
fn operand() -> usize { 7 }
fn cleanup() { println("cleanup") }
fn never() { println("unreachable") }
fn after() { println("after") }
fn main() {
    var items: [[usize; 2]; 2] = [[10, 11], [20, 21]]
    const result = loop {
        defer { cleanup(); }
        ref item = items[first()][break operand()]
        defer { never(); }
        break item;
    }
    after()
}
"#;

#[test]
fn first_index_then_break_operand_then_registered_cleanup() {
    accepted("ij_order", ORDER);
    let (status, mir) = decide("oc-mir", "ij_order", ORDER);
    assert_eq!(status, Some(0), "{mir}");
    // The break runs cleanup, so it has no check of its own.
    assert!(!mir.contains("  stop\n"), "{mir}");
    let (_, path) = mir.rsplit_once(" main\n").unwrap();
    let calls: Vec<_> = path.lines().filter_map(|l| l.split_once("call ").map(|(_, c)| c)).collect();
    assert_eq!(calls, ["f0()", "f1()", "f2()", "f4()"], "{mir}");
    assert!(!mir.contains("call f3("), "{mir}");
    assert!(!path.contains("watch "), "{mir}");
}

#[test]
fn selection_through_an_alias_keeps_the_enclosing_loan() {
    let source = r#"struct T { a: [[[usize; 1]; 1]; 1], b: usize }
fn main() {
    var a: [[[usize; 1]; 1]; 1] = [[[1]]]
    var t = T { a: a, b: 0 }
    ref r = t
    const y = loop {
        const x = r.a[0][0][break 3usize]
        break x;
    }
    println("{y}")
}
"#;
    accepted("ij_alias", source);
    let mid = source.replace("[0][0]", "[0][{ t.b = 4; 0usize }]");
    rejects("ij_alias_mid", &mid, ":7:34\tE0603");
    let operand = source.replace("break 3usize", "break { t.b = 4; 3usize }");
    rejects("ij_alias_operand", &operand, ":7:43\tE0603");
    accepted("ij_disjoint", &operand.replace("r.a[", "t.a["));
}

#[test]
fn an_index_expression_keeps_the_selected_field_lent() {
    let field = r#"fn zero() -> usize { 0 }
struct T { a: [[usize; 1]; 1] }
fn main() {
    var a: [[usize; 1]; 1] = [[1]]
    var t = T { a: a }
    const y = loop {
        const x = t.a[0][break 3usize]
        break x;
    }
    println("{y}")
}
"#;
    accepted("ij_field", field);
    accepted("ij_computed_field", &field.replace("a[0]", "a[zero()]"));
    let write = field.replace("break 3usize", "break { t.a[0][0] = 4; 3usize }");
    rejects("ij_field_write", &write, ":7:46\tE0603");
}

#[test]
fn a_stopping_index_in_the_operand_also_selects_storage() {
    let moved = r#"fn main() {
    var a: [[usize; 1]; 1] = [[1]]
    var b = List[[usize; 1]].new()
    b.push([1])
    const gone = take b
    const v = loop {
        ref x = a[0][break b[0][break 2usize]]
        break x;
    }
    println("{v}")
}
"#;
    rejects("ij_nested_move", moved, ":7:28\tE0505");
    let direct = moved.replace("a[0][break b[0][break 2usize]]", "b[0][break 2usize]");
    rejects("ij_direct_move", &direct, ":7:13\tE0505");
    accepted("ij_nested", &moved.replace("const gone = take b", ""));
    accepted("ij_direct", &direct.replace("const gone = take b", ""));
}

#[test]
fn an_exclusive_loan_conflicts_with_selection() {
    let live = ORDER
        .replace("ref item", "mut ref r = items[0][0]\n        defer println(\"{r}\")\n        ref item");
    rejects("ij_exclusive", &live, ":12:13\tE0602");
}

#[test]
fn selection_lasts_through_the_operand_but_not_iteration_cleanup() {
    let during = ORDER.replace("break operand()", "break { items[0][1] = 4; operand() }");
    rejects("ij_during", &during, ":10:57\tE0603");
    let before = ORDER.replace("items[first()]", "items[{ items[0][1] = 4; first() }]");
    accepted("ij_before", &before);
    let after = ORDER.replace("defer { cleanup(); }", "defer { items[0][1] = 4 }");
    accepted("ij_after", &after);
}

#[test]
fn only_reached_indices_run() {
    let nested = ORDER
        .replace("[[usize; 2]; 2] = [[10, 11], [20, 21]]", "[[[usize; 2]; 2]; 1] = [[[10, 11], [20, 21]]]");
    for (name, indices, calls) in
        [("ij_third", "[0][first()][break operand()]", 1), ("ij_suffix", "[0][break operand()][first()]", 0)]
    {
        let source = nested.replace("[first()][break operand()]", indices);
        accepted(name, &source);
        let (status, mir) = decide("oc-mir", name, &source);
        assert_eq!(status, Some(0), "{mir}");
        assert_eq!(mir.matches("call f0()").count(), calls, "{mir}");
    }
}

#[test]
fn conditional_fallthrough_still_binds_item() {
    let source = ORDER.replace("break operand()", "if first() == 1 { break operand() } else { 0usize }");
    accepted("ij_fall", &source);
    let live = source.replace("defer { never(); }", "items[0][0] = 4");
    rejects("ij_fall_live", &live, ":11:23\tE0603");
}

#[test]
fn a_deferred_read_keeps_the_loan_live_through_the_first_index() {
    let live = ORDER.replace("ref item = items[first()]", "ref r = items[0][0]\n        defer println(\"{r}\")\n        ref item = items[{ items[0][0] = 42; first() }]");
    rejects("ij_live", &live, ":12:42\tE0603");
    accepted("ij_last", &live.replace("defer println", "println"));
}

#[test]
fn a_continue_runs_cleanup_after_earlier_effects() {
    let live = CONTINUE.replace("ref item = items[{ println(\"first\"); 1 }]", "const s = String.from(\"hi\")\n        defer println(s)\n        ref item = items[{ const gone = take s; 1 }]");
    assert_ne!(live, CONTINUE);
    rejects("ij_moved", &live, ":15:15\tE0505");
    accepted("ij_used", &live.replace("defer println(s)", "println(s)"));
}

#[test]
fn breaking_from_an_index_drops_the_iteration_local() {
    let local =
        ORDER.replace("defer { cleanup(); }", "const s = String.from(\"x\")\n        defer println(s)");
    accepted("ij_local", &local);
    let (status, text) = drops("ij_local", &local);
    assert_eq!(status, Some(0), "{text}");
    assert_eq!(
        text,
        "TEMPS\t0 same\t0 graph-only\t0 core-only\nDROPS\t1 same\t0 graph-only\t0 core-only\t0 skipped\n"
    );
}

#[test]
fn computed_indices_hold_storage_through_the_operand_but_not_outer_cleanup() {
    let src = r#"struct G { a: [usize; 2], b: usize }
fn get(a: [usize; 2]) -> ref [usize; 2] { a }
fn main() {
    var g = G { a: [3, 6], b: 0 }
    ref r = g
    var z = 0usize
    const v = loop {
        defer { g.a[1] = 4 }
        const x = BASE[break { WRITE; 2usize }]
        break x;
    }
    println("{v} {z}")
}
"#;
    let control = src.replace("BASE", "get(r.a)").replace("WRITE", "defer { z = 5 }");
    let (status, mir) = decide("oc-mir", "ij_computed_order", &control);
    assert_eq!(status, Some(0), "{mir}");
    let (_, path) = mir.rsplit_once(" main\n").unwrap();
    let (reached, _) = path.split_once("  break ").unwrap();
    assert_eq!(reached.matches("call f0(").count(), 1, "{mir}");
    assert!(!reached.contains("copy "), "{mir}");
    let mut rest = reached;
    for event in [
        "hold #0 shared s0\n",
        "view #1 = call f0(lend s0.0)",
        "s2 = lit",
        "exit #1",
        "exit #0",
        "s0.0 = move",
    ] {
        rest = rest.split_once(event).unwrap_or_else(|| panic!("missing {event}: {mir}")).1;
    }
    for (name, base) in [("field", "get(g.a)"), ("parent", "get(r.a)"), ("slice", "r.a[..]")] {
        let source = src.replace("BASE", base);
        for (slot, target) in [("a", "g.a[0]"), ("b", "g.b"), ("z", "z")] {
            for deferred in [false, true] {
                let label = format!("ij_{name}_{slot}_{deferred}");
                let write = format!("{target} = 5");
                let effect = if deferred { format!("defer {{ {write} }}") } else { write };
                let text = source.replace("WRITE", &effect);
                if slot == "z" || (slot == "b" && name == "field") {
                    accepted(&label, &text);
                } else {
                    let column = text.lines().nth(8).unwrap().find("= 5").unwrap() + 3;
                    rejects(&label, &text, &format!(":9:{column}\tE0603"));
                }
            }
        }
    }
}
