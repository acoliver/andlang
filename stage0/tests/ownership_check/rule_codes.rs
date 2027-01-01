//! The code a rejection ends with (compiler/src/oc_rule.and) is the one
//! `check` reports, on the same line.
use super::{check, compiler, run};
use std::path::Path;

const TYPES: &str = "struct N { id: i64, name: String }\nimpl Drop for N { fn drop(mut self) { println(\"drop {self.id}\") } }\nstruct Plain { a: N, b: N }\nstruct Pair { a: N, b: N }\nimpl Drop for Pair { fn drop(mut self) { println(\"pair\") } }\nstruct One { name: String }\nimpl Drop for One { fn drop(mut self) { println(self.name) } }\nstruct Wrap { one: One, tag: String }\nenum Slot { Empty, One(N), Two(N, N) }\nenum Loud { Quiet, Say(String) }\nimpl Drop for Loud { fn drop(mut self) { println(\"loud\") } }\nfn n(id: i64) -> N { N { id: id, name: \"n\".to_string() } }\nfn eat(take x: N) { println(\"eat {x.id}\") }\nfn eats(take s: String) { println(s) }\nfn look(x: N) -> i64 { x.id }\nfn bump(mut x: N) { x.id += 1 }\nfn two(mut a: String, mut b: String) { a.clear(); b.clear() }\n";

fn codes(text: &str, line: &str) -> Vec<String> {
    text.lines()
        .filter(|l| l.contains(&format!(".and:{line}:")))
        .filter_map(|l| l.split("error[").nth(1))
        .filter_map(|l| l.split(']').next())
        .map(str::to_string)
        .collect()
}

#[test]
fn a_rejection_names_the_rule() {
    for (name, source) in [
        ("part_drop_bad", format!("{TYPES}{}", "fn main() {\n    const p = Pair { a: n(1), b: n(2) }\n    const x = take p.a\n    println(\"{x.id}\")\n}\n")),
        ("temp_part_bad", format!("{TYPES}{}", "fn main() {\n    const s = n(1).name\n    println(s)\n}\n")),
        ("use_after_bad", format!("{TYPES}{}", "fn main() {\n    const a = n(1)\n    eat(take a)\n    println(\"{a.id}\")\n}\n")),
        ("part_same_bad", "struct P { a: String, b: String }\nfn eat(take s: String) {}\nfn all(take p: P) {}\nfn see(p: P) {}\nfn main() {\n    const p = P { a: \"a\".to_string(), b: \"b\".to_string() }\n    eat(take p.a)\n    eat(take p.a)\n}\n".to_string()),
        ("part_lend_bad", "struct P { a: String, b: String }\nfn eat(take s: String) {}\nfn all(take p: P) {}\nfn see(p: P) {}\nfn main() {\n    const p = P { a: \"a\".to_string(), b: \"b\".to_string() }\n    eat(take p.a)\n    see(p)\n}\n".to_string()),
        ("part_move_bad", "struct P { a: String, b: String }\nfn eat(take s: String) {}\nfn all(take p: P) {}\nfn see(p: P) {}\nfn main() {\n    const p = P { a: \"a\".to_string(), b: \"b\".to_string() }\n    eat(take p.a)\n    all(take p)\n}\n".to_string()),
        ("part_let_bad", "struct P { a: String, b: String }\nfn eat(take s: String) {}\nfn all(take p: P) {}\nfn see(p: P) {}\nfn main() {\n    const p = P { a: \"a\".to_string(), b: \"b\".to_string() }\n    eat(take p.a)\n    const q = take p\n    see(q)\n}\n".to_string()),
        ("assign_lent_bad", format!("{TYPES}{}", "fn main() {\n    var a = n(1)\n    const v = a.name.as_str()\n    a = n(2)\n    println(v)\n}\n")),
        ("list_clear_lent_bad", format!("{TYPES}{}", "fn main() {\n    var l = List[N].new()\n    l.push(n(1))\n    ref r = l[0]\n    l.clear()\n    println(\"{r.id}\")\n}\n")),
        ("body_lent_bad", "struct A { s: String }\nimpl Drop for A { fn drop(mut self) { const v = self.s.as_str(); self.s.clear(); println(v) } }\nfn main() { const a = A { s: \"x\".to_string() }; println(a.s) }\n".to_string()),
        ("code_unset", "fn eat(take s: String) {}\nfn main() {\n    var s: String\n    eat(take s)\n}\n".to_string()),
        ("code_unset_loop", "fn eat(take s: String) {}\nfn main() {\n    for i in 0..2 {\n        println(\"{i}\")\n        var s: String\n        eat(take s)\n    }\n}\n".to_string()),
        ("code_moved_loop", "fn eat(take s: String) {}\nfn main() {\n    const s = \"a\".to_string()\n    for i in 0..2 {\n        println(\"{i}\")\n        eat(take s)\n    }\n}\n".to_string()),
    ] {
        let (status, text) = check(name, &source);
        assert_eq!(status, Some(1), "{name}: {text}");
        let fields: Vec<_> = text.trim_end().lines().last().unwrap().split('\t').collect();
        assert_eq!(fields.len(), 5, "{name}: {text}");
        let line = fields[3].rsplit(':').nth(1).unwrap();
        let file = Path::new(env!("CARGO_TARGET_TMPDIR")).join(format!("occ_{name}.and"));
        let out = run(compiler(), &["check", "--error-format=short", file.to_str().unwrap()]);
        let reported = String::from_utf8_lossy(&out.stderr);
        assert!(codes(&reported, line).contains(&fields[4].to_string()), "{name}: {text}{reported}");
    }
}

/// A place passed as `mut` is also used by an argument that reads it
/// through a `ref`, even one of a copy type ([own.param]). `check` accepts
/// these calls until admission switches, as does the fixture
/// tests/compile_fail/own/bound_ref_overlap.and. A copy made before the
/// call is a separate value.
#[test]
fn a_ref_of_a_mut_argument_is_a_use_of_it() {
    own_param(&[
        (
            "ref_beside_mut_bad",
            "    var n = 1\n    ref r = n\n    add(mut n, r)\n    println(\"{n}\")",
            false,
        ),
        (
            "ref_sum_beside_mut_bad",
            "    var n = 1\n    ref r = n\n    add(mut n, r + 1)\n    println(\"{n}\")",
            false,
        ),
        (
            "ref_before_mut_bad",
            "    var n = 1\n    ref r = n\n    add_first(r, mut n)\n    println(\"{n}\")",
            false,
        ),
        (
            "ref_computed_before_mut_bad",
            "    var n = 1\n    ref r = n\n    add_first(r + 1, mut n)\n    println(\"{n}\")",
            false,
        ),
        (
            "closure_before_mut_bad",
            "    var n = 1\n    const c = () => n + 1\n    add_first(c(), mut n)\n    println(\"{n}\")",
            false,
        ),
        (
            "element_before_mut_bad",
            "    var l = List[i64].new(); l.push(1)\n    ref r = l[0]\n    add_first(r, mut l[0])\n    println(\"{l[0]}\")",
            false,
        ),
        (
            "ref_before_other_mut_good",
            "    var n = 1; var m = 1\n    ref r = m\n    add_first(r, mut n)\n    println(\"{n}{r}\")",
            true,
        ),
        (
            "copy_before_mut_good",
            "    var n = 1\n    ref r = n\n    const c = r\n    add_first(c, mut n)\n    println(\"{n}\")",
            true,
        ),
        (
            "copy_beside_mut_good",
            "    var n = 1\n    ref r = n\n    const c = r\n    add(mut n, c)\n    println(\"{n}\")",
            true,
        ),
        (
            "ref_of_other_good",
            "    var n = 1\n    var m = 2\n    ref r = m\n    add(mut n, r)\n    println(\"{n}\")",
            true,
        ),
    ]);
}

/// An argument is done with a name after its last read of it, so it may
/// then write, lend or move what the name viewed ([own.excl]). A view a
/// call returned is still a use of what it views.
#[test]
fn an_argument_may_write_what_it_has_finished_reading() {
    own_param(&[
        (
            "write_after_last_read_good",
            "    var n = 1; var m = 1\n    ref r = n\n    add_first({ const k = r; n = 5; k }, mut m)\n    println(\"{n}{m}\")",
            true,
        ),
        (
            "lend_after_last_read_good",
            "    var n = 1; var m = 1\n    ref r = n\n    add_first({ const k = r; add(mut n, 1); k }, mut m)\n    println(\"{n}{m}\")",
            true,
        ),
        (
            "push_after_last_read_good",
            "    var l = List[i64].new(); l.push(1); var m = 1\n    ref r = l[0]\n    add_first({ const k = r; l.push(3); k }, mut m)\n    println(\"{l.len()}{m}\")",
            true,
        ),
        (
            "write_after_closure_good",
            "    var n = 1; var m = 1\n    const c = () => n + 1\n    add_first({ const k = c(); n = 5; k }, mut m)\n    println(\"{n}{m}\")",
            true,
        ),
        (
            "call_view_before_mut_bad",
            "    var s = String.from(\"abc\")\n    const v = word(s.as_str())\n    grow(v.len(), mut s)\n    println(\"{s}\")",
            false,
        ),
        (
            "clear_after_call_view_good",
            "    var s = String.from(\"abc\"); var d = String.from(\"d\")\n    const v = word(s.as_str())\n    grow({ const k = v.len(); s.clear(); k }, mut d)\n    println(\"{s}{d}\")",
            true,
        ),
    ]);
}

fn own_param(rows: &[(&str, &str, bool)]) {
    for &(name, body, accepted) in rows {
        let source = format!("fn word(s: str) -> str {{ s[0..1] }} fn grow(n: usize, mut d: String) {{ if n > 0 {{ d.push_str(\"x\") }} }} fn add(mut dst: i64, src: i64) {{ dst += src }}\nfn add_first(src: i64, mut dst: i64) {{ dst += src }}\nfn main() {{\n{body}\n}}\n");
        let (status, text) = check(name, &source);
        assert_eq!(status, Some(if accepted { 0 } else { 1 }), "{name}: {text}");
        if !accepted {
            let last = text.trim_end().lines().last().unwrap();
            assert!(last.contains(".and:6:") && last.ends_with("\tE0601"), "{name}: {text}");
        }
    }
}
