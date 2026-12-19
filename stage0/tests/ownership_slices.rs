//! Slices in the ownership MIR pilot (`andlang oc`, compiler/src/oc_slice.and),
//! in shadow: production admission is unchanged. A slice is a view of the
//! whole list, array or text it is of.

mod fixtures;

use std::path::{Path, PathBuf};
use std::process::{Command, Output};
use std::sync::OnceLock;

fn compiler() -> &'static Path {
    static EXE: OnceLock<PathBuf> = OnceLock::new();
    EXE.get_or_init(|| fixtures::build_stage1("andlang-oc-slices-stage1"))
}

fn run(command: &str, name: &str, source: &str) -> Output {
    let file = Path::new(env!("CARGO_TARGET_TMPDIR")).join(format!("ocs_{name}.and"));
    std::fs::write(&file, source).unwrap();
    Command::new(compiler())
        .args([command, "--error-format=short"])
        .arg(&file)
        .current_dir(fixtures::root())
        .output()
        .unwrap()
}

/// The validator's verdict on the graph the MIR emits: "true", "false",
/// or "refused" where the pilot does not build the program (status 3).
fn verdict(name: &str, source: &str) -> String {
    let out = run("oc", name, source);
    let graph = String::from_utf8_lossy(&out.stdout);
    if graph.contains("main_rows result after = true.") {
        "true".to_string()
    } else if graph.contains("main_rows result after = false.") {
        "false".to_string()
    } else if out.status.code() == Some(3) {
        "refused".to_string()
    } else {
        panic!("{name}: no verdict: {}", String::from_utf8_lossy(&out.stderr))
    }
}

fn check_accepts(name: &str, source: &str) -> bool {
    run("check", name, source).status.success()
}

/// Slices lent to calls, named, indexed, iterated and passed on, each
/// decided as `check` decides it: a slice keeps its whole base borrowed
/// from where it is made to its last use.
#[test]
fn slice_pairs() {
    for (name, source) in [
        ("contains", "fn n(xs: [i64]) -> usize { xs.len() }\nfn grow(mut v: List[i64]) -> usize { v.push(9); 0 }\nfn eat(take v: List[i64]) -> usize { 0 }\nfn mk() -> List[i64] {\n    var v = List[i64].new()\n    v.push(1)\n    v.push(2)\n    v\n}\nfn has(xs: [i64], k: i64) -> bool { xs.contains(k) }\nfn main() {\n    const v = mk()\n    println(\"{has(v[..], 2)}\")\n}\n"),
        ("copy_out", "fn n(xs: [i64]) -> usize { xs.len() }\nfn main() {\n    var v = List[i64].new()\n    v.push(1)\n    const z = {\n        const s = v[..]\n        s\n    }\n    println(\"{n(z)}\")\n}\n"),
        ("each", "fn n(xs: [i64]) -> usize { xs.len() }\nfn grow(mut v: List[i64]) -> usize { v.push(9); 0 }\nfn eat(take v: List[i64]) -> usize { 0 }\nfn mk() -> List[i64] {\n    var v = List[i64].new()\n    v.push(1)\n    v.push(2)\n    v\n}\nfn sum(xs: [i64]) -> i64 {\n    var t = 0\n    for x in xs {\n        t = t + x\n    }\n    t\n}\nfn main() {\n    const v = mk()\n    println(\"{sum(v[..])}\")\n}\n"),
        ("each_local", "fn n(xs: [i64]) -> usize { xs.len() }\nfn grow(mut v: List[i64]) -> usize { v.push(9); 0 }\nfn eat(take v: List[i64]) -> usize { 0 }\nfn mk() -> List[i64] {\n    var v = List[i64].new()\n    v.push(1)\n    v.push(2)\n    v\n}\nfn main() {\n    var v = mk()\n    var t = 0\n    const s = v[..]\n    for x in s {\n        t = t + x\n    }\n    v.push(t)\n    println(\"{t}\")\n}\n"),
        ("each_slice_expr", "fn n(xs: [i64]) -> usize { xs.len() }\nfn mk() -> List[i64] {\n    var v = List[i64].new()\n    v.push(1)\n    v.push(2)\n    v\n}\nfn main() {\n    const v = mk()\n    var t = 0\n    for x in v[1..] {\n        t = t + x\n    }\n    println(\"{t}\")\n}\n"),
        ("elem_string", "fn total(xs: [String]) -> usize {\n    var t = 0\n    for x in xs {\n        t = t + x.len()\n    }\n    t + xs[0].len()\n}\nfn main() {\n    var v = List[String].new()\n    v.push(\"a\".to_string())\n    println(\"{total(v[..])}\")\n}\n"),
        ("elem_view_param", "fn first(xs: [String]) -> usize {\n    const z = {\n        const t = xs[0].as_str()\n        t\n    }\n    z.len()\n}\nfn main() {\n    var v = List[String].new()\n    v.push(\"a\".to_string())\n    println(\"{first(v[..])}\")\n}\n"),
        ("field", "struct Bag { items: List[i64], n: i64 }\nfn n(xs: [i64]) -> usize { xs.len() }\nfn grow(mut v: List[i64]) -> usize { v.push(9); 0 }\nfn eat(take v: List[i64]) -> usize { 0 }\nfn mk() -> List[i64] {\n    var v = List[i64].new()\n    v.push(1)\n    v.push(2)\n    v\n}\nfn main() {\n    var b = Bag { items: mk(), n: 0 }\n    const k = n(b.items[..])\n    b.n = 3\n    println(\"{k} {b.n}\")\n}\n"),
        ("index", "fn n(xs: [i64]) -> usize { xs.len() }\nfn grow(mut v: List[i64]) -> usize { v.push(9); 0 }\nfn eat(take v: List[i64]) -> usize { 0 }\nfn mk() -> List[i64] {\n    var v = List[i64].new()\n    v.push(1)\n    v.push(2)\n    v\n}\nfn first(xs: [i64]) -> i64 {\n    if xs.is_empty() {\n        return 0\n    }\n    xs[0] + xs[xs.len() - 1]\n}\nfn main() {\n    const v = mk()\n    println(\"{first(v[..])}\")\n}\n"),
        ("len", "fn n(xs: [i64]) -> usize { xs.len() }\nfn grow(mut v: List[i64]) -> usize { v.push(9); 0 }\nfn eat(take v: List[i64]) -> usize { 0 }\nfn mk() -> List[i64] {\n    var v = List[i64].new()\n    v.push(1)\n    v.push(2)\n    v\n}\nfn main() {\n    const v = mk()\n    println(\"{n(v[..])} {n(v[1..])} {n(v[0..v.len()])}\")\n}\n"),
        ("local", "fn n(xs: [i64]) -> usize { xs.len() }\nfn grow(mut v: List[i64]) -> usize { v.push(9); 0 }\nfn eat(take v: List[i64]) -> usize { 0 }\nfn mk() -> List[i64] {\n    var v = List[i64].new()\n    v.push(1)\n    v.push(2)\n    v\n}\nfn main() {\n    var v = mk()\n    const s = v[..]\n    const k = n(s)\n    v.push(3)\n    println(\"{k}\")\n}\n"),
        ("mut_param", "fn n(xs: [i64]) -> usize { xs.len() }\nfn grow(mut v: List[i64]) -> usize { v.push(9); 0 }\nfn eat(take v: List[i64]) -> usize { 0 }\nfn mk() -> List[i64] {\n    var v = List[i64].new()\n    v.push(1)\n    v.push(2)\n    v\n}\nfn f(mut v: List[i64]) -> usize {\n    const k = n(v[..])\n    v.push(1)\n    k\n}\nfn main() {\n    var v = mk()\n    println(\"{f(mut v)}\")\n}\n"),
        ("nested_slice_bound", "fn n(xs: [i64]) -> usize { xs.len() }\nfn mk() -> List[i64] {\n    var v = List[i64].new()\n    v.push(1)\n    v.push(2)\n    v\n}\nfn main() {\n    const v = mk()\n    println(\"{n(v[n(v[1..])..])}\")\n}\n"),
        ("param_list", "fn n(xs: [i64]) -> usize { xs.len() }\nfn grow(mut v: List[i64]) -> usize { v.push(9); 0 }\nfn eat(take v: List[i64]) -> usize { 0 }\nfn mk() -> List[i64] {\n    var v = List[i64].new()\n    v.push(1)\n    v.push(2)\n    v\n}\nfn f(v: List[i64]) -> usize {\n    const s = v[..]\n    n(s) + n(v[1..])\n}\nfn main() {\n    const v = mk()\n    println(\"{f(v)}\")\n}\n"),
        ("pass", "fn n(xs: [i64]) -> usize { xs.len() }\nfn grow(mut v: List[i64]) -> usize { v.push(9); 0 }\nfn eat(take v: List[i64]) -> usize { 0 }\nfn mk() -> List[i64] {\n    var v = List[i64].new()\n    v.push(1)\n    v.push(2)\n    v\n}\nfn m(xs: [i64]) -> usize { n(xs) + n(xs[1..]) }\nfn main() {\n    const v = mk()\n    println(\"{m(v[..])}\")\n}\n"),
        ("receiver_lit", "fn n(xs: [i64]) -> usize { xs.len() }\nfn mk() -> List[i64] {\n    var v = List[i64].new()\n    v.push(1)\n    v.push(2)\n    v\n}\nstruct Pad { total: usize }\nimpl Pad {\n    fn add(mut self, xs: [i64]) { self.total = self.total + xs.len() }\n}\nfn main() {\n    const v = mk()\n    var p = Pad { total: 0 }\n    p.add(v[1..])\n    println(\"{p.total}\")\n}\n"),
        ("receiver", "fn n(xs: [i64]) -> usize { xs.len() }\nfn mk() -> List[i64] {\n    var v = List[i64].new()\n    v.push(1)\n    v.push(2)\n    v\n}\nstruct Pad { total: usize }\nimpl Pad {\n    fn add(mut self, xs: [i64]) { self.total = self.total + xs.len() }\n}\nfn main() {\n    const v = mk()\n    var p = Pad { total: 0 }\n    p.add(v[0..v.len()])\n    println(\"{p.total}\")\n}\n"),
        ("str_slice", "fn len(s: str) -> usize { s.len() }\nfn main() {\n    var t = \"hello\".to_string()\n    const k = len(t[1..3])\n    t.push_str(\"!\")\n    println(\"{k}\")\n}\n"),
        ("two_slices", "fn n(xs: [i64]) -> usize { xs.len() }\nfn grow(mut v: List[i64]) -> usize { v.push(9); 0 }\nfn eat(take v: List[i64]) -> usize { 0 }\nfn mk() -> List[i64] {\n    var v = List[i64].new()\n    v.push(1)\n    v.push(2)\n    v\n}\nfn both(a: [i64], b: [i64]) -> usize { a.len() + b.len() }\nfn main() {\n    const v = mk()\n    println(\"{both(v[..1], v[1..])}\")\n}\n"),
    ] {
        assert_eq!(verdict(name, source), "true", "{name}");
        assert!(check_accepts(name, source), "{name}: check rejects it");
    }
    for (name, source) in [
        ("alias_write", "fn n(xs: [i64]) -> usize { xs.len() }\nfn grow(mut v: List[i64]) -> usize { v.push(9); 0 }\nfn eat(take v: List[i64]) -> usize { 0 }\nfn mk() -> List[i64] {\n    var v = List[i64].new()\n    v.push(1)\n    v.push(2)\n    v\n}\nfn main() {\n    var v = mk()\n    const s = v[..]\n    const t = s\n    v.push(3)\n    println(\"{n(t)}\")\n}\n"),
        ("copy_out_write", "fn n(xs: [i64]) -> usize { xs.len() }\nfn main() {\n    var v = List[i64].new()\n    v.push(1)\n    const z = {\n        const s = v[..]\n        s\n    }\n    v.push(2)\n    println(\"{n(z)}\")\n}\n"),
        ("each_push", "fn n(xs: [i64]) -> usize { xs.len() }\nfn grow(mut v: List[i64]) -> usize { v.push(9); 0 }\nfn eat(take v: List[i64]) -> usize { 0 }\nfn mk() -> List[i64] {\n    var v = List[i64].new()\n    v.push(1)\n    v.push(2)\n    v\n}\nfn main() {\n    var v = mk()\n    const s = v[..]\n    for x in s {\n        v.push(x)\n    }\n}\n"),
        ("local_assign", "fn n(xs: [i64]) -> usize { xs.len() }\nfn grow(mut v: List[i64]) -> usize { v.push(9); 0 }\nfn eat(take v: List[i64]) -> usize { 0 }\nfn mk() -> List[i64] {\n    var v = List[i64].new()\n    v.push(1)\n    v.push(2)\n    v\n}\nfn main() {\n    var v = mk()\n    const s = v[..]\n    v = mk()\n    println(\"{n(s)}\")\n}\n"),
        ("local_move", "fn n(xs: [i64]) -> usize { xs.len() }\nfn grow(mut v: List[i64]) -> usize { v.push(9); 0 }\nfn eat(take v: List[i64]) -> usize { 0 }\nfn mk() -> List[i64] {\n    var v = List[i64].new()\n    v.push(1)\n    v.push(2)\n    v\n}\nfn main() {\n    const v = mk()\n    const s = v[..]\n    const k = eat(take v)\n    println(\"{n(s)} {k}\")\n}\n"),
        ("local_write", "fn n(xs: [i64]) -> usize { xs.len() }\nfn grow(mut v: List[i64]) -> usize { v.push(9); 0 }\nfn eat(take v: List[i64]) -> usize { 0 }\nfn mk() -> List[i64] {\n    var v = List[i64].new()\n    v.push(1)\n    v.push(2)\n    v\n}\nfn main() {\n    var v = mk()\n    const s = v[..]\n    v.push(3)\n    println(\"{n(s)}\")\n}\n"),
        ("moved_base", "fn n(xs: [i64]) -> usize { xs.len() }\nfn grow(mut v: List[i64]) -> usize { v.push(9); 0 }\nfn eat(take v: List[i64]) -> usize { 0 }\nfn mk() -> List[i64] {\n    var v = List[i64].new()\n    v.push(1)\n    v.push(2)\n    v\n}\nfn main() {\n    const v = mk()\n    const k = eat(take v)\n    println(\"{n(v[..])} {k}\")\n}\n"),
        ("str_slice_write", "fn len(s: str) -> usize { s.len() }\nfn main() {\n    var t = \"hello\".to_string()\n    const s = t[1..3]\n    t.push_str(\"!\")\n    println(\"{len(s)}\")\n}\n"),
    ] {
        assert_eq!(verdict(name, source), "false", "{name}");
        assert!(!check_accepts(name, source), "{name}: check accepts it");
    }
}

/// Programs `check` accepts and the MIR rejects, because the base of a
/// slice is borrowed from before its bounds are computed until the view's
/// last use ([expr.order]): a bound that writes or moves the base, a
/// later argument that lends the base `mut`, and a write of a field's
/// list while a named slice of it is still used. The last frees what the
/// slice views; the built program fails (#217).
#[test]
fn slice_bases_stay_borrowed() {
    for (name, source) in [
        ("bound_move", "fn n(xs: [i64]) -> usize { xs.len() }\nfn grow(mut v: List[i64]) -> usize { v.push(9); 0 }\nfn eat(take v: List[i64]) -> usize { 0 }\nfn mk() -> List[i64] {\n    var v = List[i64].new()\n    v.push(1)\n    v.push(2)\n    v\n}\nfn main() {\n    const v = mk()\n    println(\"{n(v[eat(take v)..])}\")\n}\n"),
        ("bound_write", "fn n(xs: [i64]) -> usize { xs.len() }\nfn grow(mut v: List[i64]) -> usize { v.push(9); 0 }\nfn eat(take v: List[i64]) -> usize { 0 }\nfn mk() -> List[i64] {\n    var v = List[i64].new()\n    v.push(1)\n    v.push(2)\n    v\n}\nfn main() {\n    var v = mk()\n    println(\"{n(v[grow(mut v)..])}\")\n}\n"),
        ("field_write", "struct Bag { items: List[i64], n: i64 }\nfn n(xs: [i64]) -> usize { xs.len() }\nfn grow(mut v: List[i64]) -> usize { v.push(9); 0 }\nfn eat(take v: List[i64]) -> usize { 0 }\nfn mk() -> List[i64] {\n    var v = List[i64].new()\n    v.push(1)\n    v.push(2)\n    v\n}\nfn main() {\n    var b = Bag { items: mk(), n: 0 }\n    const s = b.items[..]\n    b.items.push(3)\n    println(\"{n(s)}\")\n}\n"),
        ("later_mut", "fn n(xs: [i64]) -> usize { xs.len() }\nfn grow(mut v: List[i64]) -> usize { v.push(9); 0 }\nfn eat(take v: List[i64]) -> usize { 0 }\nfn mk() -> List[i64] {\n    var v = List[i64].new()\n    v.push(1)\n    v.push(2)\n    v\n}\nfn two(xs: [i64], k: usize) -> usize { k }\nfn main() {\n    var v = mk()\n    println(\"{two(v[..], grow(mut v))}\")\n}\n"),
    ] {
        assert_eq!(verdict(name, source), "false", "{name}");
        assert!(check_accepts(name, source), "{name}: check now rejects it; move it to `slice_pairs`");
    }
}

/// Forms the pilot does not build yet are refused, never approximated:
/// first those `check` rejects, then those it accepts. Among the first:
/// a view of an element reached through a slice local borrows from that
/// local as well as from what it views, so it may not outlive the local
/// (E0614). The pilot keeps only what the slice views, and once accepted
/// these; it now refuses to name such a view.
/// A slice named in a `mut` parameter is a shared reborrow held while
/// the name is used: a write to the parameter meanwhile is rejected, as
/// `check` rejects it.
#[test]
fn mut_param_slice_is_held() {
    let source = "fn n(xs: [i64]) -> usize { xs.len() }\nfn grow(mut v: List[i64]) -> usize { v.push(9); 0 }\nfn eat(take v: List[i64]) -> usize { 0 }\nfn mk() -> List[i64] {\n    var v = List[i64].new()\n    v.push(1)\n    v.push(2)\n    v\n}\nfn f(mut v: List[i64]) -> usize {\n    const s = v[..]\n    v.push(1)\n    n(s)\n}\nfn main() {\n    var v = mk()\n    println(\"{f(mut v)}\")\n}\n";
    assert_eq!(verdict("mut_param_write", source), "false");
    assert!(!check_accepts("mut_param_write", source));
}

#[test]
fn unbuilt_slice_forms_are_refused() {
    for (name, source) in [
        ("elem_view_slice_asstr", "fn main() {\n    var v = List[String].new()\n    v.push(\"a\".to_string())\n    const z = {\n        const s = v[..]\n        s[0].as_str()\n    }\n    println(\"{z}\")\n}\n"),
        ("elem_view_slice_copy", "fn main() {\n    var v = List[String].new()\n    v.push(\"a\".to_string())\n    const z = {\n        const s = v[..]\n        const t = s[0][..]\n        t\n    }\n    println(\"{z}\")\n}\n"),
        ("elem_view_slice_list", "fn main() {\n    var v = List[List[i64]].new()\n    v.push(List[i64].new())\n    const z = {\n        const s = v[..]\n        s[0][..]\n    }\n    println(\"{z.len()}\")\n}\n"),
        ("elem_view_slice_text", "fn main() {\n    var v = List[String].new()\n    v.push(\"a\".to_string())\n    const z = {\n        const s = v[..]\n        s[0][..]\n    }\n    println(\"{z}\")\n}\n"),
        ("escape", "fn n(xs: [i64]) -> usize { xs.len() }\nfn grow(mut v: List[i64]) -> usize { v.push(9); 0 }\nfn eat(take v: List[i64]) -> usize { 0 }\nfn mk() -> List[i64] {\n    var v = List[i64].new()\n    v.push(1)\n    v.push(2)\n    v\n}\nfn main() {\n    const s = {\n        const v = mk()\n        v[..]\n    }\n    println(\"{n(s)}\")\n}\n"),
        ("var_slice_write", "fn n(xs: [i64]) -> usize { xs.len() }\nfn grow(mut v: List[i64]) -> usize { v.push(9); 0 }\nfn eat(take v: List[i64]) -> usize { 0 }\nfn mk() -> List[i64] {\n    var v = List[i64].new()\n    v.push(1)\n    v.push(2)\n    v\n}\nfn main() {\n    var v = mk()\n    var s = v[..]\n    v.push(3)\n    println(\"{n(s)}\")\n}\n"),
    ] {
        assert_eq!(verdict(name, source), "refused", "{name}");
        assert!(!check_accepts(name, source), "{name}: check accepts it");
    }
    for (name, source) in [
        ("elem_view_same_scope", "fn main() {\n    var v = List[String].new()\n    v.push(\"a\".to_string())\n    const s = v[..]\n    const z = s[0].as_str()\n    println(\"{z}\")\n}\n"),
        ("var_slice", "fn n(xs: [i64]) -> usize { xs.len() }\nfn grow(mut v: List[i64]) -> usize { v.push(9); 0 }\nfn eat(take v: List[i64]) -> usize { 0 }\nfn mk() -> List[i64] {\n    var v = List[i64].new()\n    v.push(1)\n    v.push(2)\n    v\n}\nfn main() {\n    var v = mk()\n    const w = mk()\n    var s = v[..]\n    s = w[..]\n    const k = n(s)\n    println(\"{k}\")\n}\n"),
        ("write_through", "fn n(xs: [i64]) -> usize { xs.len() }\nfn grow(mut v: List[i64]) -> usize { v.push(9); 0 }\nfn eat(take v: List[i64]) -> usize { 0 }\nfn mk() -> List[i64] {\n    var v = List[i64].new()\n    v.push(1)\n    v.push(2)\n    v\n}\nfn zero(mut xs: [i64]) { xs[0] = 0 }\nfn main() {\n    var v = mk()\n    zero(mut v[..])\n    println(\"{v.len()}\")\n}\n"),
    ] {
        assert_eq!(verdict(name, source), "refused", "{name}");
        assert!(check_accepts(name, source), "{name}: check rejects it");
    }
}

/// Preserve the backing storage and evaluate bounds exactly once, even
/// for a re-slice or a slice of static text. Computed owners cannot escape.
#[test]
fn computed_slice_bases() {
    let prelude = r#"fn count(xs: [String]) -> usize { xs.len() }
fn length(x: str) -> usize { x.len() }
fn both(x: str, n: usize) -> usize { x.len() + n }
fn make(take s: String) -> List[String] {
    var xs = List[String].new()
    xs.push(take s)
    xs
}
fn identity(take s: String) -> String { s }
fn edit(mut s: String) -> usize { s.clear(); 0 }
fn eat(take s: String) -> usize { 0 }
fn clear(mut xs: List[String]) -> usize { xs.clear(); 0 }
fn text_of(x: str) -> str { x }
"#;
    for (name, body, want, checked) in [
        ("base_asstr", "length(s.as_str()[..s.len()])", "true", true),
        ("base_asstr_write", "length(s.as_str()[..edit(mut s)])", "false", false),
        ("base_asstr_move", "length(s.as_str()[..eat(take s)])", "false", false),
        ("base_asstr_later", "both(s.as_str()[..], edit(mut s))", "false", false),
        ("base_sibling", "both(s.as_str()[..], edit(mut t))", "true", true),
        ("base_index", "length(xs[0].as_str()[..clear(mut xs)])", "false", false),
        ("base_release", "const k = length(s.as_str()[..]); s.clear(); k", "true", true),
        ("base_lit", "length(\"text\"[..edit(mut s)])", "true", true),
        ("base_lit_effect", "const k = length(\"text\"[..eat(take s)]); k + s.len()", "false", false),
        ("base_fresh", "count(make(take s)[..])", "true", true),
        ("base_fresh_move", "const k = count(make(take s)[..]); s.len() + k", "false", false),
        ("base_fresh_bound", "count(make(take s)[..s.len()])", "false", false),
        ("base_fresh_string", "length(identity(take s).as_str()[..])", "true", true),
        ("base_nested", "count(xs[..xs.len()][..1])", "true", true),
        ("base_nested_bad", "count(xs[..1][..clear(mut xs)])", "false", true),
        ("base_named", "const z = make(take s)[..]; count(z)", "refused", false),
        ("base_nested_effect", "const k = count(xs[..eat(take s)][..eat(take s)]); k", "false", false),
        ("base_escape", "const v = text_of(identity(take s).as_str()[..]); length(v)", "refused", false),
    ] {
        let source = format!(
            r#"{prelude}fn test(mut xs: List[String]) -> usize {{
    var s = "hello".to_string()
    var t = "other".to_string()
    {body}
}}
fn main() {{}}
"#
        );
        assert_eq!(verdict(name, &source), want, "{name}");
        assert_eq!(check_accepts(name, &source), checked, "{name}: check");
    }
}

/// A slice can expose storage even when its own type owns none.
#[test]
fn returned_reference_cannot_outlive_slice_owner() {
    let source = r#"fn make(take s: String) -> List[String] {
    var xs = List[String].new()
    xs.push(take s)
    xs
}
fn choose(xs: [String], other: String) -> ref String { other }
fn main() {
    const t = "fallback".to_string()
    const r = choose(make("x".to_string())[..], t)
    const _ = r.len()
}
"#;
    assert!(!check_accepts("base_ref", source));
    assert_eq!(verdict("base_ref", source), "refused");
}

/// A slice of r.a must not narrow r's borrow of p while evaluating
/// bounds or later arguments, even when the slice is sliced again.
#[test]
fn projected_slice_keeps_parent_alias() {
    let prelude = r#"struct P { a: String, b: String }
fn n(x: str) -> usize { x.len() }
fn both(x: str, k: usize) -> usize { x.len() + k }
fn edit(mut x: String) -> usize { x.clear(); 0 }
fn eat(take x: String) -> usize { 0 }
fn main() {
    var p = P { a: "a".to_string(), b: "b".to_string() }
    var t = "t".to_string()
    ref r = p
"#;
    for (name, expr, want) in [
        ("alias_bound", "n(r.a.as_str()[..edit(mut p.b)])", false),
        ("alias_plain", "n(r.a[..edit(mut p.b)])", false),
        ("alias_outer", "n(r.a[..][..edit(mut p.b)])", false),
        ("alias_move", "n(r.a.as_str()[..eat(take p.b)])", false),
        ("alias_later", "both(r.a.as_str()[..], edit(mut p.b))", false),
        ("alias_disjoint", "both(r.a.as_str()[..edit(mut t)], edit(mut t))", true),
        ("alias_after", "n(r.a.as_str()[..]); p.b.clear()", true),
        ("alias_read", "n(r.a.as_str()[..r.b.len()])", true),
    ] {
        let source = format!("{prelude}    const _ = {expr}\n}}\n");
        assert_eq!(verdict(name, &source), want.to_string(), "{name}");
        assert_eq!(check_accepts(name, &source), want, "{name}: check");
    }
}

/// A receiver that is a local with field projections only is lent at the
/// call, after the arguments, which may then write it (`t.tick()`); the
/// slice's loan of another parent is unaffected. Activation ends only the
/// receiver's lend, not that loan.
#[test]
fn slice_receiver_order() {
    let prelude = r#"struct Pad { a: String, b: String }
impl Pad {
    fn add(mut self, s: str, k: usize) { self.b.push_str(s) }
    fn tick(mut self) -> usize { self.b.clear(); 0 }
}
fn edit(mut s: String) -> usize { s.clear(); 0 }
fn main() {
    var p = Pad { a: "a".to_string(), b: "b".to_string() }
    var t = Pad { a: "t".to_string(), b: "z".to_string() }
    ref r = p
"#;
    for (name, expr, valid, checked) in [
        ("recv_projected", "t.add(r.a.as_str()[..], 0)", true, true),
        ("recv_bounds", "t.add(r.a.as_str()[..t.b.len()], 0)", true, true),
        ("recv_reslice", "t.add(r.a[..][..r.b.len()], 0)", true, true),
        ("recv_activation", "p.add(r.a.as_str()[..], 0)", false, false),
        ("recv_bound_mut", "t.add(r.a.as_str()[..t.tick()], 0)", true, true),
        ("recv_later_mut", "t.add(r.a.as_str()[..], edit(mut p.b))", false, false),
        ("recv_receiver_mut", "t.add(r.a.as_str()[..], t.tick())", true, true),
        ("recv_released", "t.add(r.a.as_str()[..t.b.len()], 0); p.b.clear(); t.b.clear()", true, true),
    ] {
        let source = format!("{prelude}    {expr}\n}}\n");
        assert_eq!(verdict(name, &source), valid.to_string(), "{name}");
        assert_eq!(check_accepts(name, &source), checked, "{name}: check");
    }
}

/// A later slice bound runs before earlier operands are consumed, even
/// when the earlier operand is an ordinary lend or formatted text.
#[test]
fn projected_operand_before_slice() {
    let prelude = r#"struct P { a: String, b: String, xs: List[String] }
fn both(x: str, y: str) -> usize { x.len() + y.len() }
fn strings(x: String, y: str) -> usize { x.len() + y.len() }
fn edit(mut x: String) -> usize { x.clear(); 0 }
fn eat(take x: String) -> usize { 0 }
impl P { fn add(mut self, x: str, y: str) -> usize { both(x, y) } }
fn main() {
    var p = P { a: "a".to_string(), b: "b".to_string(), xs: List[String].new() }
    var t = "t".to_string()
    var q = P { a: "q".to_string(), b: "z".to_string(), xs: List[String].new() }
    ref r = p
"#;
    for (name, expr, valid, checked) in [
        ("prior_plain", "both(r.a.as_str(), t.as_str()[..edit(mut p.b)])", false, false),
        ("prior_str", "strings(r.a, t.as_str()[..edit(mut p.b)])", false, true),
        ("prior_idx", "strings(r.xs[0], t.as_str()[..edit(mut p.b)])", false, true),
        ("prior_recv", "q.add(r.a.as_str(), t.as_str()[..edit(mut p.b)])", false, false),
        ("prior_fmt", "\"{r.a.as_str()}{t.as_str()[..edit(mut p.b)].len()}\"", false, true),
        ("prior_move", "both(r.a.as_str(), t.as_str()[..eat(take p.b)])", false, false),
        ("prior_disjoint", "both(r.a.as_str(), t.as_str()[..edit(mut q.b)])", true, true),
        ("prior_released", "both(r.a.as_str(), t.as_str()[..]); p.b.clear()", true, true),
        ("prior_recv_ok", "q.add(r.a.as_str(), t.as_str()[..p.b.len()])", true, true),
        ("prior_fmt_ok", "\"{r.a.as_str()}{t.as_str()[..edit(mut q.b)].len()}\"", true, true),
    ] {
        let source = format!("{prelude}    const _ = {expr}\n}}\n");
        assert_eq!(verdict(name, &source), valid.to_string(), "{name}");
        assert_eq!(check_accepts(name, &source), checked, "{name}: check");
    }
}
