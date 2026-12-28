use super::{check, compiler, decide, run};

#[test]
fn inlined_array_constants_are_indexable() {
    for file in ["tests/run/const/char_constants.and", "tests/run/const/array_constants.and"] {
        let out = run(compiler(), &["oc-check", file]);
        let text = String::from_utf8_lossy(&out.stdout);
        assert!(out.status.success(), "{file}: {text}");
        assert!(text.lines().last().unwrap().starts_with("GATE3\taccept\t"), "{file}: {text}");
    }
}

#[test]
fn literal_elements_run_once_before_the_indices() {
    let source = r#"fn first() -> i64 { 1 }
fn second() -> i64 { 2 }
fn row() -> usize { 0 }
fn column() -> usize { 0 }
fn main() {
    const selected = [[first(), second()]][row()][column()]
    println("{selected}")
}
"#;
    let (code, mir) = decide("oc-mir", "array_literal_order", source);
    assert_eq!(code, Some(0), "{mir}");
    let calls: Vec<_> = mir.lines().filter_map(|l| l.split_once("call f").map(|(_, call)| call)).collect();
    assert_eq!(calls, ["0()", "1()", "2()", "3()"], "{mir}");
    let (code, text) = check("array_literal_order", source);
    assert_eq!(code, Some(0), "{text}");
    assert!(text.contains("GATE3\taccept\t"), "{text}");
}

#[test]
fn a_move_in_an_element_is_visible_to_the_index() {
    let source = r#"fn consume(take value: String) -> i32 { 0 }
fn main() {
    const value = String.from("once")
    const selected = [consume(take value)][{ consume(take value); 0 }]
    println("{selected}")
}
"#;
    let (code, text) = check("array_literal_effect_conflict", source);
    assert_eq!(code, Some(1), "{text}");
    let last = text.lines().last().unwrap();
    assert!(last.starts_with("GATE3\treject\tPC ") && last.ends_with(":4:46\tE0505"), "{text}");
}

#[test]
fn both_matrix_indices_and_the_guard_respect_last_use() {
    let matrix = include_str!("../../../tests/run/const/array_constants.and");
    for (name, expr, changed, site) in [
        ("row", "GRID[1][0]", "GRID[{ line.clear(); 1 }][0]", ":19:22\tE0601"),
        ("column", "GRID[1][0]", "GRID[1][{ line.clear(); 0 }]", ":19:25\tE0601"),
        ("guard", "GRID[0][1]", "GRID[0][{ line.clear(); 1 }]", ":21:29\tE0601"),
    ] {
        let source = matrix.replace(expr, changed).replace("println(line)", "const last = line.as_str()");
        let live = format!("{}    println(last)\n}}\n", source.trim_end().strip_suffix('}').unwrap());
        let dead = source.replace("line.as_str()", "line.as_str()\n    println(last)");
        let (code, text) = check(&format!("matrix_live_{name}"), &live);
        assert_eq!(code, Some(1), "{text}");
        let last = text.lines().last().unwrap();
        assert!(last.starts_with("GATE3\treject\tPC ") && last.ends_with(site), "{text}");
        let (code, text) = check(&format!("matrix_dead_{name}"), &dead);
        assert_eq!(code, Some(0), "{text}");
        assert!(text.contains("GATE3\taccept\t"), "{text}");
    }
}
