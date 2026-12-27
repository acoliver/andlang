//! Fields inside a box (og_box): separate storage, as without the box,
//! and nothing is moved out of one.
use super::{check, oc, verdict};

const TYPES: &str = "struct D { a: String, b: String }\nstruct O { d: D, n: i64 }\nstruct One { s: String }\nstruct G { a: String, b: String }\nimpl Drop for G { fn drop(mut self) { println(\"g\") } }\nstruct N { v: String, next: Box[N]? }\nfn d() -> D { D { a: \"a\".to_string(), b: \"b\".to_string() } }\nfn o() -> O { O { d: d(), n: 1 } }\nfn g() -> G { G { a: \"a\".to_string(), b: \"b\".to_string() } }\nfn muts(mut x: String, mut y: String) { x.clear(); y.clear() }\nfn change(mut x: Box[One]) { x.s.clear() }\nfn keep(take x: Box[D]) -> Box[D] { x }\n";

fn program(body: &str) -> String {
    format!("{TYPES}fn main() {{\n{body}\n}}\n")
}

/// Each program is decided as `check` decides it.
#[test]
fn boxed_field_pairs() {
    for (name, body) in [
        ("box_store_good", "    var x = Box.new(d())\n    ref r = x.a\n    x.b = \"c\".to_string()\n    println(r)"),
        ("box_store_bad", "    var x = Box.new(d())\n    ref r = x.a\n    x.a = \"c\".to_string()\n    println(r)"),
        ("box_view_good", "    var x = Box.new(d())\n    const v = x.a.as_str()\n    x.b.clear()\n    println(v)"),
        ("box_view_bad", "    var x = Box.new(d())\n    const v = x.a.as_str()\n    x.a.clear()\n    println(v)"),
        ("box_muts_good", "    var x = Box.new(d())\n    muts(mut x.a, mut x.b)"),
        ("box_parent_good", "    var x = Box.new(o())\n    ref r = x.d.a\n    x.n += 1\n    x.d.b.clear()\n    println(r)"),
        ("box_parent_bad", "    var x = Box.new(o())\n    ref r = x.d.a\n    x.d = d()\n    println(r)"),
        ("box_replaced_bad", "    var x = Box.new(One { s: \"s\".to_string() })\n    ref r = x.s\n    x = Box.new(One { s: \"t\".to_string() })\n    println(r)"),
        ("box_lent_bad", "    var x = Box.new(One { s: \"s\".to_string() })\n    ref r = x.s\n    change(mut x)\n    println(r)"),
        ("box_moved_bad", "    var x = Box.new(d())\n    ref r = x.a\n    const y = keep(take x)\n    println(r)\n    println(y.a)"),
        ("box_used_after_bad", "    var x = Box.new(d())\n    const y = keep(take x)\n    x.a.clear()\n    println(y.a)"),
        ("box_unset_bad", "    var x: Box[D]\n    x.a = \"s\".to_string()"),
        ("box_match_good", "    var x = Box.new((Some(\"s\".to_string()), \"t\".to_string()))\n    match x.0 { .Some(s) => { x.1.clear(); println(s) }, .None => {} }"),
        ("box_match_bad", "    var x = Box.new((Some(\"s\".to_string()), \"t\".to_string()))\n    match x.0 { .Some(s) => { x.0 = None; println(s) }, .None => {} }"),
        ("box_drop_good", "    var x = Box.new(g())\n    ref r = x.a\n    x.b.clear()\n    println(r)"),
        ("box_drop_bad", "    var x = Box.new(g())\n    ref r = x.a\n    x = Box.new(g())\n    println(r)"),
        ("box_box_good", "    var x = Box.new(Box.new(d()))\n    ref r = x.a\n    x.b.clear()\n    println(r)"),
        ("box_box_bad", "    var x = Box.new(Box.new(d()))\n    ref r = x.a\n    x.a.clear()\n    println(r)"),
        ("box_loop_good", "    var x = Box.new(d())\n    ref r = x.a\n    for i in 0..2 { x.b.push_str(\"{i}\") }\n    println(r)"),
        ("box_loop_bad", "    var x = Box.new(d())\n    for i in 0..2 { ref r = x.a\n    x.a.push_str(\"{i}\")\n    println(r) }"),
        ("box_element_bad", "    var xs = List[Box[D]].new()\n    xs.push(Box.new(d()))\n    ref r = xs[0].a\n    xs.clear()\n    println(r)"),
        ("box_recursive_bad", "    var x = Box.new(N { v: \"v\".to_string(), next: None })\n    ref r = x.v\n    x.v.clear()\n    println(r)"),
    ] {
        let out = oc(name, &program(body));
        let want = if name.ends_with("_bad") { "false" } else { "true" };
        assert_eq!(verdict(&out), want, "{name}: {}", String::from_utf8_lossy(&out.stderr));
        assert_eq!(check(name).status.success(), want == "true", "{name}: check disagrees");
    }
}

/// `check` misses this write under a `ref` of a copy field.
#[test]
fn a_copy_field_written_under_a_ref_is_rejected() {
    let out = oc(
        "box_copy_bad",
        &program("    var x = Box.new(o())\n    ref r = x.n\n    x.n = 4\n    println(\"{r}\")"),
    );
    assert_eq!(verdict(&out), "false", "{}", String::from_utf8_lossy(&out.stderr));
}

#[test]
fn a_move_out_of_a_box_is_refused() {
    let out = oc(
        "box_part_moved",
        &program("    const x = Box.new(o())\n    const q = take x.d\n    println(q.a)"),
    );
    let text = String::from_utf8_lossy(&out.stderr);
    assert!(!out.status.success() && text.contains("oc: a move out of a box"), "{text}");
}
