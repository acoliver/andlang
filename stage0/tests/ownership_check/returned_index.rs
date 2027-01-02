//! Reading a scalar through a returned array reference. The index runs
//! under the loan. Assignments after the copy must be legal (#233, #217).
use super::{check, decide};

fn accepts(name: &str, src: &str) {
    let (status, text) = check(name, src);
    assert_eq!(status, Some(0), "{name}: {text}");
    assert!(text.lines().last().unwrap().starts_with("GATE3\taccept\t"), "{name}: {text}");
}

fn rejects(name: &str, src: &str, site: &str, code: &str) {
    let (status, text) = check(name, src);
    assert_eq!(status, Some(1), "{name}: {text}");
    assert!(text.starts_with("GATE3\treject\tPC "), "{name}: {text}");
    assert!(text.trim_end().ends_with(&format!("occ_{name}.and:{site}\t{code}")), "{name}: {text}");
}

#[test]
fn returned_array_retains_all_possible_origins() {
    let src = r#"fn either(x: [i64; 2], y: [i64; 2]) -> ref [i64; 2] { if x[0] == 0 { x } else { y } }
fn change(mut a: [i64; 2]) -> usize { a[0] = 1; 0 }
fn main() {
    var x = [1, 2]
    var y = [3, 4]
    var z = [5, 6]
    const v = either(x, y)[change(mut z)]
    x[0] = 3
    y[0] = 4
    println("{v}")
}
"#;
    accepts("either_unrelated", src);
    for origin in ["x", "y"] {
        let bad = src.replace("change(mut z)", &format!("change(mut {origin})"));
        rejects(&format!("either_{origin}"), &bad, "7:28", "E0601");
    }
}

#[test]
fn returned_array_nested_argument_and_cleanup() {
    // Reduced from tests/run/own/borrowed_arguments.and, without its callback.
    let src = r#"struct Pair { a: i64, b: [i64; 3] }
struct Bag { items: [Pair; 2], tag: i64 }
fn inner(p: Pair) -> ref [i64; 3] { p.b }
fn main() {
    var bag = Bag { items: [Pair { a: 1, b: [1, 2, 3] }, Pair { a: 2, b: [4, 5, 6] }], tag: 0 }
    var other = [4, 5, 6]
    println("{inner(bag.items[0])[2]}")
    const v = inner(bag.items[0])[{ defer { other[0] = 1 }; 0usize }]
    bag.items[0].b[0] = 0
    println("{v}")
}
"#;
    accepts("inner_defer", src);
    let bad = src.replace("other[0]", "bag.items[0].b[0]");
    rejects("inner_defer_write", &bad, "8:65", "E0603");
}

#[test]
fn returned_array_evaluates_each_index_once_in_order_before_the_copy() {
    let src = r#"struct Pair { b: [[i64; 2]; 2] }
fn inner(p: Pair) -> ref [[i64; 2]; 2] { p.b }
fn row() -> usize { 0 }
fn col() -> usize { 1 }
fn main() {
    var p = Pair { b: [[1, 2], [3, 4]] }
    const v = inner(p)[row()][col()]
    p.b[0][0] = 0
    println("{v}")
}
"#;
    accepts("returned_order", src);
    let (status, text) = decide("oc-mir", "returned_order", src);
    assert_eq!(status, Some(0), "{text}");
    let main = text.split_once("fn 3 main\n").unwrap().1;
    let trace: Vec<_> = main
        .lines()
        .filter_map(|line| {
            if let Some((_, call)) = line.split_once(" = call ") {
                Some(call)
            } else if line.contains(" = copy p") {
                Some("copy through loan")
            } else {
                line.trim().strip_prefix("release ").filter(|id| *id == "#0")
            }
        })
        .collect();
    assert_eq!(trace, ["f0(lend s0)", "f1()", "f2()", "copy through loan", "#0"], "{main}");
}
