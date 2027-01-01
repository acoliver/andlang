//! Views that may come from more than one place: a branch, several stores
//! into one list, and a call with two origins. Writing any of the sources is
//! illegal while the view is used; writing another place is legal.
use super::scoped_premises::{hold, Built::*, Pair};

/// A branch in a call argument views a list element or a pattern binding
/// (#357), and a later argument changes one of its sources.
const BRANCH_ARGUMENT: &[Pair] = &[
    (
        "branch_argument_element",
        r#"fn main() {
    var a = heap()
    var b = heap()
    var c = heap()
    const first = a.len() > 3
    var rows = List[W].new()
    rows.push(W { name: heap(), other: heap() })
    println("{size(if first { rows[0].name.as_str() } else { b.as_str() }, wipe(mut HERE))}")
}
"#,
        "rows[0].name",
        "c",
        Pending,
    ),
    (
        "branch_argument_element_else",
        r#"fn main() {
    var a = heap()
    var b = heap()
    var c = heap()
    const first = a.len() > 3
    var rows = List[W].new()
    rows.push(W { name: heap(), other: heap() })
    println("{size(if first { rows[0].name.as_str() } else { b.as_str() }, wipe(mut HERE))}")
}
"#,
        "b",
        "c",
        Pending,
    ),
    (
        "branch_argument_element_slice",
        r#"fn main() {
    var a = heap()
    var b = heap()
    var c = heap()
    const first = a.len() > 3
    var rows = List[W].new()
    rows.push(W { name: heap(), other: heap() })
    println("{size(if first { rows[0].name[..] } else { b[..] }, wipe(mut HERE))}")
}
"#,
        "rows[0].name",
        "c",
        Pending,
    ),
    (
        "branch_argument_binding_else",
        r#"fn f(w: Option[String], first: bool) -> i64 {
    var b = heap()
    var c = heap()
    match w {
        Some(s) => size(if first { s.as_str() } else { b.as_str() }, wipe(mut HERE)),
        None => c.len() as! i64 + b.len() as! i64,
    }
}
fn main() { println("{f(Some(heap()), true)}") }
"#,
        "b",
        "c",
        Pending,
    ),
    (
        "branch_argument_binding",
        r#"fn main() {
    var a = heap()
    var b = heap()
    var c = heap()
    const first = a.len() > 3
    var w = Some(heap())
    if w is Some(s) { println("{size(if first { s.as_str() } else { b.as_str() }, HERE)}") }
    w = None
    println("{a} {b} {c} {w.is_some()}")
}
"#,
        "{ w = None; 1 }",
        "{ c.clear(); 1 }",
        Pending,
    ),
];

#[test]
fn a_branch_in_an_argument_keeps_each_source_borrowed() {
    hold(BRANCH_ARGUMENT);
}

/// A list holds views of two sources, stored directly or through a name that
/// views one of them.
const LIST_STORES: &[Pair] = &[
    (
        "list_two_sources_first",
        r#"fn main() {
    var a = heap()
    var b = heap()
    var c = heap()
    const first = a.len() > 3
    var xs = List[str].new()
    xs.push(a.as_str())
    xs.push(b.as_str())
    HERE.clear()
    println("{xs[0]} {first}")
}
"#,
        "a",
        "c",
        Decided,
    ),
    (
        "list_two_sources_second",
        r#"fn main() {
    var a = heap()
    var b = heap()
    var c = heap()
    const first = a.len() > 3
    var xs = List[str].new()
    xs.push(a.as_str())
    xs.push(b.as_str())
    HERE.clear()
    println("{xs[0]} {first}")
}
"#,
        "b",
        "c",
        Decided,
    ),
    (
        "joined_list_first",
        r#"fn main() {
    var a = heap()
    var b = heap()
    var c = heap()
    const first = a.len() > 3
    var v = if first { a.as_str() } else { b.as_str() }
    var xs = List[str].new()
    xs.push(v)
    v = "text"
    xs.push(v)
    HERE.clear()
    println("{xs[0]}")
}
"#,
        "a",
        "c",
        Pending,
    ),
    (
        "joined_list_second",
        r#"fn main() {
    var a = heap()
    var b = heap()
    var c = heap()
    const first = a.len() > 3
    var v = if first { a.as_str() } else { b.as_str() }
    var xs = List[str].new()
    xs.push(v)
    v = "text"
    xs.push(v)
    HERE.clear()
    println("{xs[0]}")
}
"#,
        "b",
        "c",
        Pending,
    ),
];

#[test]
fn a_list_keeps_the_source_of_each_store_borrowed() {
    hold(LIST_STORES);
}

/// A call result may view either of two arguments.
const TWO_ORIGINS: &[Pair] = &[
    (
        "result_two_origins_first",
        r#"fn pick(x: str, y: str) -> str { if x.len() > 3 { x } else { y } }
fn main() {
    var a = heap()
    var b = heap()
    var c = heap()
    const first = a.len() > 3
    const v = pick(a.as_str(), b.as_str())
    HERE.clear()
    println("{v} {first}")
}
"#,
        "a",
        "c",
        Decided,
    ),
    (
        "result_two_origins_second",
        r#"fn pick(x: str, y: str) -> str { if x.len() > 3 { x } else { y } }
fn main() {
    var a = heap()
    var b = heap()
    var c = heap()
    const first = a.len() > 3
    const v = pick(a.as_str(), b.as_str())
    HERE.clear()
    println("{v} {first}")
}
"#,
        "b",
        "c",
        Decided,
    ),
    (
        "scoped_result_two_origins_first",
        r#"fn pair(x: str, y: str) -> (str, str) { (x, y) }
fn main() {
    var a = heap()
    var b = heap()
    var c = heap()
    const first = a.len() > 3
    const v = pair(a.as_str(), b.as_str())
    HERE.clear()
    println("{v.0} {v.1} {first}")
}
"#,
        "a",
        "c",
        Pending,
    ),
    (
        "scoped_result_two_origins_second",
        r#"fn pair(x: str, y: str) -> (str, str) { (x, y) }
fn main() {
    var a = heap()
    var b = heap()
    var c = heap()
    const first = a.len() > 3
    const v = pair(a.as_str(), b.as_str())
    HERE.clear()
    println("{v.0} {v.1} {first}")
}
"#,
        "b",
        "c",
        Pending,
    ),
];

#[test]
fn a_result_keeps_each_origin_borrowed() {
    hold(TWO_ORIGINS);
}
