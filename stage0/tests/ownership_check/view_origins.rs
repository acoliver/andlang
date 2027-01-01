//! What a selected, sliced or returned view borrows (oc_select, oc_slice,
//! oc_mutref, oc_give).
use super::check;

fn accepted(name: &str, source: &str) {
    let (status, text) = check(name, source);
    assert_eq!(status, Some(0), "{name}: {text}");
    assert!(text.contains("GATE3\taccept\t"), "{name}: {text}");
}

/// Rejected by the graph itself, at `at` (`line:column`), with `code`.
fn rejected(name: &str, source: &str, at: &str, code: &str) {
    let (status, text) = check(name, source);
    assert_eq!(status, Some(1), "{name}: {text}");
    let line = text.lines().last().unwrap_or_default();
    assert!(line.starts_with("GATE3\treject\tPC "), "{name}: {text}");
    assert!(line.ends_with(&format!(":{at}\t{code}")), "{name}: {text}");
}

fn refused(name: &str, source: &str, why: &str) {
    let (status, text) = check(name, source);
    assert_eq!(status, Some(3), "{name}: {text}");
    assert!(text.contains(why), "{name}: {text}");
}

/// `BODY` is line 8.
const SELECTED: &str = r#"struct D { l: [i64; 2], r: [i64; 2], s: [i64; 2] }
fn sum(v: [i64], n: i64) -> i64 { v[0] + n }
fn wipe(mut a: [i64; 2]) -> i64 { a = [0, 0]
    1 }
fn f(c: bool) {
    var d = D { l: [1, 2], r: [3, 4], s: [5, 6] }
    const v = if c { d.l[..] } else { d.r[..] }
    BODY
}
fn main() { f(true)
    f(false) }
"#;

#[test]
fn a_selected_view_borrows_every_place_it_may_be_of() {
    let with = |body: &str| SELECTED.replace("BODY", body);
    let store = with("d.l = [7, 8]; println(\"{v[0]}\")");
    rejected("selected_left", &store, "8:11", "E0603");
    rejected("selected_right", &store.replace("d.l = ", "d.r = "), "8:11", "E0603");
    accepted("selected_other", &store.replace("d.l = ", "d.s = "));
    let call = with("println(\"{sum(v, wipe(mut d.l))}\")");
    rejected("selected_call_left", &call, "8:22", "E0601");
    rejected("selected_call_right", &call.replace("mut d.l", "mut d.r"), "8:22", "E0601");
    accepted("selected_call_other", &call.replace("mut d.l", "mut d.s"));
    accepted("selected_after", &with("const k = sum(v, 1); d.l = [7, 8]; d.r = [7, 8]; println(\"{k}\")"));
}

/// `ARGS` is on line 7.
const CHOSEN: &str = r#"struct D { l: [i64; 2], r: [i64; 2], s: [i64; 2] }
fn read(v: [i64], n: i64) -> i64 { v[0] + n }
fn put(mut a: [i64; 2]) -> i64 { a = [7, 8]
    1 }
fn f(c: bool) -> i64 {
    var d = D { l: [1, 2], r: [3, 4], s: [5, 6] }
    read(ARGS)
}
fn main() { println("{f(true)} {f(false)}") }
"#;

#[test]
fn a_view_chosen_in_an_argument_is_held_for_the_call() {
    let put = CHOSEN.replace("ARGS", "if c { d.l[..] } else { d.r[..] }, put(mut d.l)");
    rejected("chosen_first", &put, "7:45", "E0601");
    rejected("chosen_second", &put.replace("mut d.l", "mut d.r"), "7:45", "E0601");
    accepted("chosen_other", &put.replace("mut d.l", "mut d.s"));
    let inner = CHOSEN.replace("ARGS", "if c { const t: [i64; 2] = [1, 2]; t[..] } else { d.r[..] }, 1");
    refused("chosen_inner", &inner, "a view of a local that ends before the view");
}

#[test]
fn a_slice_of_a_slice_borrows_the_first_owner() {
    let named = r#"struct D { t: String, o: String }
fn main() {
    var d = D { t: "hello".to_string(), o: "there".to_string() }
    const v = d.t.as_str()[1..][1..]
    d.t = "away".to_string()
    println("{v} {d.o}")
}
"#;
    rejected("slices_named", named, "5:11", "E0603");
    accepted("slices_named_other", &named.replace("    d.t = ", "    d.o = "));
    let stored = r#"struct D { t: String, o: String }
fn main() {
    var d = D { t: "hello".to_string(), o: "there".to_string() }
    var w: [str; 2] = ["", ""]
    w[0] = d.t.as_str()[1..][1..]
    d.t = "away".to_string()
    println("{w[0]} {d.o}")
}
"#;
    rejected("slices_stored", stored, "6:11", "E0603");
    accepted("slices_stored_other", &stored.replace("    d.t = ", "    d.o = "));
    let lent = r#"fn read(v: [i64], n: i64) -> i64 { v[0] + n }
fn put(mut a: [i64; 4]) -> i64 { a = [7, 8, 9, 10]
    1 }
fn main() {
    var a: [i64; 4] = [1, 2, 3, 4]
    const n = read(a[1..][1..], put(mut a))
    println("{n}")
}
"#;
    rejected("slices_lent", lent, "6:33", "E0601");
    accepted("slices_lent_alone", &lent.replace("put(mut a))", "1)"));
}

#[test]
fn a_const_mut_ref_holds_its_place_until_its_last_use() {
    let write = r#"struct Data { left: String, right: String }
fn main() {
    var data = Data { left: "a".to_string(), right: "b".to_string() }
    const l: mut ref String = data.left
    data.left.clear()
    l.push_str("d")
    println("{data.left}{data.right}")
}
"#;
    rejected("mut_ref_write", write, "5:5", "E0601");
    accepted("mut_ref_other", &write.replace("data.left.clear()", "data.right.clear()"));
    let after = write.replace(
        "    data.left.clear()\n    l.push_str(\"d\")\n",
        "    l.push_str(\"d\")\n    data.left.clear()\n",
    );
    accepted("mut_ref_after", &after);
    let read = r#"struct Data { left: [i64; 2], right: [i64; 2] }
fn main() {
    var data = Data { left: [1, 2], right: [3, 4] }
    const l: mut ref [i64; 2] = data.left
    const n = data.left[0]
    l[0] = 5;
    println("{n}")
}
"#;
    rejected("mut_ref_read", read, "5:15", "E0602");
}

#[test]
fn a_returned_mut_ref_holds_its_argument() {
    let source = r#"fn select(mut target: i32, fallback: i32) -> mut ref i32 {
    target
}
fn main() {
    var target: i32 = 2
    const s = select(mut target, 20)
    target = 4
    s += 5
    println("{target}")
}
"#;
    rejected("returned_mut_ref", source, "7:14", "E0603");
    accepted("returned_mut_ref_alone", &source.replace("    target = 4\n", ""));
    let deferred = r#"fn select(mut target: String) -> mut ref String {
    defer target.clear()
    target
}
fn main() {
    var target = "a".to_string()
    const s = select(mut target)
    s.push_str("b")
    println("{target}")
}
"#;
    rejected("returned_mut_ref_defer", deferred, "2:11", "E0601");
    accepted("returned_mut_ref_defer_read", &deferred.replace("target.clear()", "println(\"{target}\")"));
}

#[test]
fn a_static_result_borrows_nothing() {
    let source = r#"fn name(c: bool) -> str { if c { "yes" } else { "no" } }
fn outer() -> str { name(true) }
fn label(mut n: String) -> str { "hi" }
fn main() {
    var s = "x".to_string()
    const w = label(mut s)
    const g = outer
    s.clear()
    println("{w} {g()} {outer()} {name(false)} {s}")
}
"#;
    accepted("static_result", &source.replace("label(mut s)", "name(true)"));
    // The signature of `label` lends its result from `n`, whatever the body returns.
    rejected("static_result_lent", source, "8:5", "E0601");
    let viewed = r#"fn label(mut n: String) -> str { "hi" }
fn main() {
    var s = "x".to_string()
    const v = s.as_str()
    const w = label(mut s)
    println("{w} {v}")
}
"#;
    rejected("static_result_viewed", viewed, "5:15", "E0601");
}

/// The signature still lends the result from `self`.
#[test]
fn static_text_is_forwarded_past_a_parameter_that_could_lend() {
    let source = r#"struct T { k: i64, s: String }
fn name(k: i64) -> str { if k == 1 { "a" } else { "b" } }
impl T { fn label(self) -> str { name(self.k) } }
fn main() {
    var t = T { k: 1, s: "x".to_string() }
    const w = t.label()
    t.s = "y".to_string()
    println("{w}")
}
"#;
    accepted("static_forwarded", &source.replace("    t.s = \"y\".to_string()\n", ""));
    rejected("static_forwarded_lent", source, "7:11", "E0603");
}

/// The source checker rejects each (E0613).
#[test]
fn a_view_of_a_local_is_not_a_static_result() {
    let source = r#"fn same(v: str) -> str { v }
fn name(c: bool) -> str {
    const s = "x".to_string()
    BODY
}
fn main() { println("{name(false)}") }
"#;
    let why = "a view returned of other than a parameter or static text";
    refused("static_local", &source.replace("BODY", "s.as_str()"), why);
    refused("static_named", &source.replace("BODY", "const v = s.as_str(); v"), why);
    refused("static_call", &source.replace("BODY", "same(s.as_str())"), why);
    let branch = source.replace("BODY", "if c { \"fixed\" } else { s.as_str() }");
    refused("static_branch", &branch, why);
}

/// A temporary ends with the statement that names the view, however many
/// calls the view was returned through (E0614).
#[test]
fn a_named_view_through_nested_calls_may_not_be_of_a_temporary() {
    let source = r#"struct Doc { name: String }
fn mk() -> String { "abc long enough to be on the heap".to_string() }
fn mkdoc() -> Doc { Doc { name: mk() } }
fn name_of(d: Doc) -> str { d.name.as_str() }
fn id(s: str) -> str { s }
fn main() {
    const a = mk()
    const v = VIEW
    println("{v} {a}")
}
"#;
    let why = "a scoped call that borrows a temporary";
    for (name, view) in [
        ("nested_two", "id(id(mk().as_str()))"),
        ("nested_three", "id(id(id(mk().as_str())))"),
        ("nested_part", "id(name_of(mkdoc()))"),
    ] {
        refused(name, &source.replace("VIEW", view), why);
    }
    accepted("nested_owner", &source.replace("VIEW", "id(id(a.as_str()))"));
    accepted("nested_literal", &source.replace("VIEW", "id(id(\"abc\"))"));
    accepted("nested_statement", &source.replace("VIEW", "id(id(mk().as_str())).len()"));
}
