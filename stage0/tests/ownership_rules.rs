//! Batched lowering rules of the ownership MIR pilot (`andlang oc`):
//! patterns, literals, control flow under returned views, and view
//! arguments and returns. In shadow: production admission is unchanged.

mod fixtures;

use std::path::{Path, PathBuf};
use std::process::{Command, Output};
use std::sync::OnceLock;

fn compiler() -> &'static Path {
    static EXE: OnceLock<PathBuf> = OnceLock::new();
    EXE.get_or_init(|| fixtures::build_stage1("andlang-oc-rules-stage1"))
}

fn run(command: &str, name: &str, source: &str) -> Output {
    let file = Path::new(env!("CARGO_TARGET_TMPDIR")).join(format!("ocr_{name}.and"));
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

/// Text and range patterns read the scrutinee; a text matched against
/// literals only is read once; copy-only `is` tests on a `mut` parameter
/// read in place; array literals own their elements; and a named
/// returned view is a child region that branches, loops and jumps may
/// cross (og_check view_sel, unw8). A write to the view's origin while it
/// is held is rejected even inside a nested block, which both source
/// checkers miss (#217). `check` is the self-hosted checker.
#[test]
fn batch_two_rules() {
    for (name, source, want, checked) in [
        ("pat_c1", "struct R { pos: (usize, usize)?, n: usize }\nfn f(mut r: R) -> usize { if r.n > 0 && r.pos is Some((a, b)) { r.n = a; return b }; 0 }\nfn main() {}\n", "true", true),
        ("pat_c2", "struct R { pos: (usize, usize)?, n: usize }\nfn f(mut r: R) -> usize { if r.pos is Some((a, b)) && a == b { r.pos = None; return a }; 0 }\nfn main() {}\n", "true", true),
        ("pat_c4", "struct R { pair: (usize, usize), n: usize }\nfn f(mut r: R) -> usize { const (a, b) = r.pair; r.pair = (0, 0); a + b }\nfn main() {}\n", "true", true),
        ("pat_c5", "struct R { pos: (usize, usize)?, n: usize }\nfn bump(mut r: R) -> bool { r.pos = None; true }\nfn f(mut r: R) -> usize { if r.pos is Some((a, b)) && bump(mut r) { return a + b }; 0 }\nfn main() {}\n", "true", true),
        ("pat_s1", "fn f(m: str) -> i64 { match m { \"a\" => 1, \"bc\" => 2, _ => 0 } }\nfn main() {}\n", "true", true),
        ("pat_s2", "fn f(n: i64) -> i64 { match n { 1..=3 => 1, 4..=9 => 2, _ => 0 } }\nfn main() {}\n", "true", true),
        ("pat_s3", "fn eat(take s: String) {}\nfn f(take s: String) -> i64 { match s.as_str() { \"a\" => { eat(take s); 1 }, _ => 0 } }\nfn main() {}\n", "true", true),
        ("pat_s5", "fn f(mut s: String) -> i64 { match s.as_str() { \"a\" => { s.clear(); 1 }, _ => 0 } }\nfn main() {}\n", "true", true),
        ("pat_t1", "fn f(m: str) -> i64 { match m { \"a\" => 1, \"bc\" | \"d\" => 2, _ => 0 } }\nfn main() {}\n", "true", true),
        ("pat_t2", "fn f(mut s: String) -> i64 { match s.as_str() { \"a\" => { s.clear(); 1 }, _ => 0 } }\nfn main() {}\n", "true", true),
        ("pat_t3", "fn eat(take s: String) {}\nfn f(take s: String) -> i64 { match s.as_str() { \"a\" => { eat(take s); 1 }, _ => 0 } }\nfn main() {}\n", "true", true),
        ("pat_t4", "fn eat(take s: String) {}\nfn f(take s: String) -> i64 { const v = s.as_str(); eat(take s); match v { \"a\" => 1, _ => 0 } }\nfn main() {}\n", "false", false),
        ("hold_arm_clear_then_use", "struct Tok { kind: i64, text: String }\nstruct P { toks: List[Tok], pos: usize, n: i64 }\nfn tok(p: P) -> ref Tok { p.toks[p.pos] }\nfn see(s: String) -> usize { s.len() }\nfn eat(take s: String) {}\nfn f(mut p: P, c: bool) -> usize { ref t = tok(p); if c { p.toks.clear(); see(t.text) } else { 0 } }\nfn main() {}\n", "false", true),
        ("hold_arm_mut_then_use", "struct Tok { kind: i64, text: String }\nstruct P { toks: List[Tok], pos: usize, n: i64 }\nfn tok(p: P) -> ref Tok { p.toks[p.pos] }\nfn see(s: String) -> usize { s.len() }\nfn eat(take s: String) {}\nfn f(mut p: P, c: bool) -> usize { ref t = tok(p); if c { p.n = 2; see(t.text) } else { 0 } }\nfn main() {}\n", "false", true),
        ("hold_arm_use_other_mut", "struct Tok { kind: i64, text: String }\nstruct P { toks: List[Tok], pos: usize, n: i64 }\nfn tok(p: P) -> ref Tok { p.toks[p.pos] }\nfn see(s: String) -> usize { s.len() }\nfn eat(take s: String) {}\nfn f(mut p: P, c: bool) -> usize { ref t = tok(p); if c { see(t.text) } else { p.n = 2; 0 } }\nfn main() {}\n", "false", true),
        ("hold_array_move", "struct Tok { kind: i64, text: String }\nstruct P { toks: List[Tok], pos: usize, n: i64 }\nfn tok(p: P) -> ref Tok { p.toks[p.pos] }\nfn see(s: String) -> usize { s.len() }\nfn eat(take s: String) {}\nfn count(xs: [String]) -> usize { xs.len() }\nfn f(take s: String) -> usize { const n = count([s][..]); see(s) + n }\nfn main() {}\n", "false", false),
        ("hold_array_owned", "struct Tok { kind: i64, text: String }\nstruct P { toks: List[Tok], pos: usize, n: i64 }\nfn tok(p: P) -> ref Tok { p.toks[p.pos] }\nfn see(s: String) -> usize { s.len() }\nfn eat(take s: String) {}\nfn f(take s: String) -> usize { const xs = [s]; xs.len() }\nfn main() {}\n", "true", true),
        ("hold_array_slice", "struct Tok { kind: i64, text: String }\nstruct P { toks: List[Tok], pos: usize, n: i64 }\nfn tok(p: P) -> ref Tok { p.toks[p.pos] }\nfn see(s: String) -> usize { s.len() }\nfn eat(take s: String) {}\nfn count(xs: [i64]) -> usize { xs.len() }\nfn f(a: i64, b: i64) -> usize { count([a, b][..]) }\nfn main() {}\n", "true", true),
        ("hold_early_return", "struct Tok { kind: i64, text: String }\nstruct P { toks: List[Tok], pos: usize, n: i64 }\nfn tok(p: P) -> ref Tok { p.toks[p.pos] }\nfn see(s: String) -> usize { s.len() }\nfn eat(take s: String) {}\nfn f(p: P) -> usize { ref t = tok(p); if t.kind == 0 { return 1 }; see(t.text) }\nfn main() {}\n", "true", true),
        ("hold_is_text", "struct Tok { kind: i64, text: String }\nstruct P { toks: List[Tok], pos: usize, n: i64 }\nfn tok(p: P) -> ref Tok { p.toks[p.pos] }\nfn see(s: String) -> usize { s.len() }\nfn eat(take s: String) {}\nfn f(p: P) -> usize { ref t = tok(p); if t.kind == 1 && t.text.len() > 0 { see(t.text) } else { 0 } }\nfn main() {}\n", "true", true),
        ("hold_loop_bind_break", "struct Tok { kind: i64, text: String }\nstruct P { toks: List[Tok], pos: usize, n: i64 }\nfn tok(p: P) -> ref Tok { p.toks[p.pos] }\nfn see(s: String) -> usize { s.len() }\nfn eat(take s: String) {}\nfn f(p: P) -> usize { var k = 0; loop { ref t = tok(p); if t.kind == 0 { break }; k += 1; if k > 3 { break } }; k }\nfn main() {}\n", "true", true),
        ("hold_loop_bind_continue", "struct Tok { kind: i64, text: String }\nstruct P { toks: List[Tok], pos: usize, n: i64 }\nfn tok(p: P) -> ref Tok { p.toks[p.pos] }\nfn see(s: String) -> usize { s.len() }\nfn eat(take s: String) {}\nfn f(p: P) -> usize { var k = 0; while k < 3 { k += 1; ref t = tok(p); if t.kind == 0 { continue }; k += see(t.text) }; k }\nfn main() {}\n", "true", true),
        ("hold_match_kind", "struct Tok { kind: i64, text: String }\nstruct P { toks: List[Tok], pos: usize, n: i64 }\nfn tok(p: P) -> ref Tok { p.toks[p.pos] }\nfn see(s: String) -> usize { s.len() }\nfn eat(take s: String) {}\nfn f(p: P) -> usize { ref t = tok(p); match t.kind { 0 => see(t.text), _ => 2 } }\nfn main() {}\n", "true", true),
        ("hold_outside_mut_break", "struct Tok { kind: i64, text: String }\nstruct P { toks: List[Tok], pos: usize, n: i64 }\nfn tok(p: P) -> ref Tok { p.toks[p.pos] }\nfn see(s: String) -> usize { s.len() }\nfn eat(take s: String) {}\nfn f(mut p: P) -> usize { ref t = tok(p); loop { p.toks.clear(); break }; see(t.text) }\nfn main() {}\n", "false", true),
        ("hold_static_text", "struct Tok { kind: i64, text: String }\nstruct P { toks: List[Tok], pos: usize, n: i64 }\nfn tok(p: P) -> ref Tok { p.toks[p.pos] }\nfn see(s: String) -> usize { s.len() }\nfn eat(take s: String) {}\nstruct M { name: ref(static) str, n: i64 }\nfn f() -> i64 { const m = M { name: \"x\", n: 2 }; m.n }\nfn main() {}\n", "true", true),
        ("hold_while_mut", "struct Tok { kind: i64, text: String }\nstruct P { toks: List[Tok], pos: usize, n: i64 }\nfn tok(p: P) -> ref Tok { p.toks[p.pos] }\nfn see(s: String) -> usize { s.len() }\nfn eat(take s: String) {}\nfn f(mut p: P) -> usize { ref t = tok(p); var k = 0; while k < 3 { p.toks.clear(); k += see(t.text) }; k }\nfn main() {}\n", "false", true),
        ("hold_while_read", "struct Tok { kind: i64, text: String }\nstruct P { toks: List[Tok], pos: usize, n: i64 }\nfn tok(p: P) -> ref Tok { p.toks[p.pos] }\nfn see(s: String) -> usize { s.len() }\nfn eat(take s: String) {}\nfn f(p: P) -> usize { ref t = tok(p); var k = 0; while k < 3 { k += see(t.text) }; k }\nfn main() {}\n", "true", true),
    ] {
        assert_eq!(check_accepts(name, source), checked, "{name}: check");
        assert!(checked || want != "true", "{name}: the graph accepts what the checker rejects");
        assert_eq!(verdict(name, source), want, "{name}");
    }
}

/// Static text a function returns stands for a part of a parameter;
/// a slice name with computed bounds holds its base while they run; a
/// `str` a call returns is held as an argument until the call ends; a
/// view neither arm of an `if` nor any later statement uses ends after
/// the condition. Writes to a view's origin while it is used are still
/// rejected, including several both source checkers miss (#217).
/// `check` is the self-hosted checker.
#[test]
fn batch_three_rules() {
    for (name, source, want, checked) in [
        ("b3_m3", "fn count(x: str) -> usize { x.len() }\nfn cut(mut s: String) -> usize { s.clear(); 0 }\nfn f() -> usize { var s = \"abc-long-enough\".to_string(); const t = s[cut(mut s)..]; count(t) }\nfn main() {}\n", "false", false),
        ("b3_m4", "fn count(x: str) -> usize { x.len() }\nfn f() -> usize { var s = \"abc-long-enough\".to_string(); const t = s[1..s.len()]; s.clear(); count(t) }\nfn main() {}\n", "false", false),
        ("b3_m5", "fn count(x: str) -> usize { x.len() }\nfn f() -> usize { var s = \"abc-long-enough\".to_string(); const t = s[1..s.len()]; const n = count(t); s.clear(); n }\nfn main() {}\n", "true", true),
        ("b3_n1", "fn count(x: str) -> usize { x.len() }\nfn f(s: String) -> usize { const t = s[1..s.len()]; count(t) }\nfn main() {}\n", "true", true),
        ("b3_n2", "fn count(x: str) -> usize { x.len() }\nfn f(o: str) -> usize { const t = o[8..o.len()]; count(t) }\nfn main() {}\n", "true", true),
        ("b3_n5", "fn count(x: str) -> usize { x.len() }\nfn f(mut s: String) -> usize { const t = s[1..s.len()]; const n = count(t); s.clear(); n }\nfn main() {}\n", "refused", true),
        ("b3_n6", "fn count(x: str) -> usize { x.len() }\nfn f(s: String) -> usize { const v = s.as_str(); const t = v[1..v.len()]; count(t) }\nfn main() {}\n", "true", true),
        ("b3_r1", "enum Vis { Pub, Pkg, Priv }\nfn vis(v: Vis) -> str { match v { .Pub => \"pub\", .Pkg => \"pkg\", .Priv => \"\" } }\nfn main() { println(vis(Vis.Pub)) }\n", "true", true),
        ("b3_r2", "struct M { name: String, v: i64 }\nfn label(m: M) -> str { if m.v > 0 { m.name.as_str() } else { \"none\" } }\nfn f(mut m: M) -> usize { const l = label(m); m.name.clear(); l.len() }\nfn main() {}\n", "false", true),
        ("b3_r3", "struct M { name: String, v: i64 }\nfn label(m: M) -> str { if m.v > 0 { m.name.as_str() } else { \"none\" } }\nfn f(mut m: M) -> usize { const n = label(m).len(); m.name.clear(); n }\nfn main() {}\n", "true", true),
        ("b3_r4", "fn name() -> str { \"x\" }\nfn main() { println(name()) }\n", "refused", true),
        ("b3_v1", "struct M { name: String, v: i64 }\nfn label(m: M) -> str { m.name.as_str() }\nfn count(x: str) -> usize { x.len() }\nfn f(m: M) -> usize { count(label(m)) }\nfn main() {}\n", "true", true),
        ("b3_v2", "struct M { name: String, v: i64 }\nfn label(m: M) -> str { m.name.as_str() }\nfn both(x: str, n: usize) -> usize { x.len() + n }\nfn cut(mut m: M) -> usize { m.name.clear(); 0 }\nfn f(mut m: M) -> usize { both(label(m), cut(mut m)) }\nfn main() {}\n", "false", true),
        ("b3_v3", "struct M { name: String, v: i64 }\nfn label(m: M) -> str { m.name.as_str() }\nfn both(x: str, n: usize) -> usize { x.len() + n }\nfn f(mut m: M) -> usize { const n = both(label(m), 1); m.name.clear(); n }\nfn main() {}\n", "true", true),
        ("b3_v4", "struct M { name: String, v: i64 }\nfn label(m: M) -> str { m.name.as_str() }\nfn both(x: str, n: usize) -> usize { x.len() + n }\nfn f() -> usize { var m = M { name: \"a\".to_string(), v: 1 }; both(label(m), { m.name.clear(); 0 }) }\nfn main() {}\n", "false", true),
        ("dead_alias_after", "struct Tok { kind: i64, text: String }\nstruct P { toks: List[Tok], pos: usize, n: i64 }\nimpl P {\n    fn tok(self) -> ref Tok { self.toks[self.pos] }\n    fn error(mut self) -> usize { self.n += 1; 0 }\n    fn skip(mut self) { self.pos += 1 }\n}\nfn see(s: String) -> usize { s.len() }\nfn f(mut p: P) -> usize { const t = p.tok(); ref k = t.text; if t.kind == 0 { p.toks.clear() }; see(k) }\nfn main() {}\n", "refused", true),
        ("dead_dead_clear", "struct Tok { kind: i64, text: String }\nstruct P { toks: List[Tok], pos: usize, n: i64 }\nimpl P {\n    fn tok(self) -> ref Tok { self.toks[self.pos] }\n    fn error(mut self) -> usize { self.n += 1; 0 }\n    fn skip(mut self) { self.pos += 1 }\n}\nfn see(s: String) -> usize { s.len() }\nfn f(mut p: P) -> usize { const t = p.tok(); if t.kind == 0 { p.toks.clear() }; 0 }\nfn main() {}\n", "true", true),
        ("dead_dead_if", "struct Tok { kind: i64, text: String }\nstruct P { toks: List[Tok], pos: usize, n: i64 }\nimpl P {\n    fn tok(self) -> ref Tok { self.toks[self.pos] }\n    fn error(mut self) -> usize { self.n += 1; 0 }\n    fn skip(mut self) { self.pos += 1 }\n}\nfn see(s: String) -> usize { s.len() }\nfn f(mut p: P) -> usize { const t = p.tok(); if t.kind == 0 { return p.error() }; 1 }\nfn main() {}\n", "true", true),
        ("dead_dead_if_else", "struct Tok { kind: i64, text: String }\nstruct P { toks: List[Tok], pos: usize, n: i64 }\nimpl P {\n    fn tok(self) -> ref Tok { self.toks[self.pos] }\n    fn error(mut self) -> usize { self.n += 1; 0 }\n    fn skip(mut self) { self.pos += 1 }\n}\nfn see(s: String) -> usize { s.len() }\nfn f(mut p: P) -> usize { const t = p.tok(); if t.kind == 0 { p.error() } else { p.skip(); 2 } }\nfn main() {}\n", "true", true),
        ("dead_in_arg", "struct Tok { kind: i64, text: String }\nstruct P { toks: List[Tok], pos: usize, n: i64 }\nimpl P {\n    fn tok(self) -> ref Tok { self.toks[self.pos] }\n    fn error(mut self) -> usize { self.n += 1; 0 }\n    fn skip(mut self) { self.pos += 1 }\n}\nfn see(s: String) -> usize { s.len() }\nfn two(a: usize, b: usize) -> usize { a + b }\nfn f(mut p: P) -> usize { const t = p.tok(); two(if t.kind == 0 { p.error() } else { 1 }, see(t.text)) }\nfn main() {}\n", "false", false),
        ("dead_live_after", "struct Tok { kind: i64, text: String }\nstruct P { toks: List[Tok], pos: usize, n: i64 }\nimpl P {\n    fn tok(self) -> ref Tok { self.toks[self.pos] }\n    fn error(mut self) -> usize { self.n += 1; 0 }\n    fn skip(mut self) { self.pos += 1 }\n}\nfn see(s: String) -> usize { s.len() }\nfn f(mut p: P) -> usize { const t = p.tok(); if t.kind == 0 { p.error(); }; see(t.text) }\nfn main() {}\n", "false", false),
        ("dead_live_arm", "struct Tok { kind: i64, text: String }\nstruct P { toks: List[Tok], pos: usize, n: i64 }\nimpl P {\n    fn tok(self) -> ref Tok { self.toks[self.pos] }\n    fn error(mut self) -> usize { self.n += 1; 0 }\n    fn skip(mut self) { self.pos += 1 }\n}\nfn see(s: String) -> usize { s.len() }\nfn f(mut p: P) -> usize { const t = p.tok(); if t.kind == 0 { p.error() } else { see(t.text) } }\nfn main() {}\n", "false", true),
        ("dead_live_clear_after", "struct Tok { kind: i64, text: String }\nstruct P { toks: List[Tok], pos: usize, n: i64 }\nimpl P {\n    fn tok(self) -> ref Tok { self.toks[self.pos] }\n    fn error(mut self) -> usize { self.n += 1; 0 }\n    fn skip(mut self) { self.pos += 1 }\n}\nfn see(s: String) -> usize { s.len() }\nfn f(mut p: P) -> usize { const t = p.tok(); if t.kind == 0 { p.toks.clear() }; see(t.text) }\nfn main() {}\n", "false", true),
        ("dead_loop_dead", "struct Tok { kind: i64, text: String }\nstruct P { toks: List[Tok], pos: usize, n: i64 }\nimpl P {\n    fn tok(self) -> ref Tok { self.toks[self.pos] }\n    fn error(mut self) -> usize { self.n += 1; 0 }\n    fn skip(mut self) { self.pos += 1 }\n}\nfn see(s: String) -> usize { s.len() }\nfn f(mut p: P) -> usize { var k = 0; while k < 3 { const t = p.tok(); if t.kind == 0 { p.skip() }; k += 1 }; k }\nfn main() {}\n", "true", true),
        ("dead_loop_live", "struct Tok { kind: i64, text: String }\nstruct P { toks: List[Tok], pos: usize, n: i64 }\nimpl P {\n    fn tok(self) -> ref Tok { self.toks[self.pos] }\n    fn error(mut self) -> usize { self.n += 1; 0 }\n    fn skip(mut self) { self.pos += 1 }\n}\nfn see(s: String) -> usize { s.len() }\nfn f(mut p: P) -> usize { const t = p.tok(); var k = 0; while k < 3 { if t.kind == 0 { p.skip() }; k += 1 }; k }\nfn main() {}\n", "false", false),
        ("dead_nested_cond", "struct Tok { kind: i64, text: String }\nstruct P { toks: List[Tok], pos: usize, n: i64 }\nimpl P {\n    fn tok(self) -> ref Tok { self.toks[self.pos] }\n    fn error(mut self) -> usize { self.n += 1; 0 }\n    fn skip(mut self) { self.pos += 1 }\n}\nfn see(s: String) -> usize { s.len() }\nfn f(mut p: P) -> usize { const t = p.tok(); const n = if t.kind == 0 { p.error() } else { 1 }; n }\nfn main() {}\n", "true", true),
    ] {
        assert_eq!(check_accepts(name, source), checked, "{name}: check");
        assert!(checked || want != "true", "{name}: the graph accepts what the checker rejects");
        assert_eq!(verdict(name, source), want, "{name}");
    }
}

/// A view's origin is the grant it goes through; text in a `mut`
/// parameter is named through a shared reborrow held while it is used;
/// a trimmed text is a view of what it trims; a guardless match on a
/// copy read through a view copies it and ends dead views before the
/// arms; a value a library `Display` formats is held until the text is
/// built; a copy field of a call's owned result is read from a fresh
/// temporary. `check` is the self-hosted checker.
#[test]
fn batch_four_rules() {
    for (name, source, want, checked) in [
        ("b4_m_clear", "enum K { Ident, Num, End }\nstruct Tok { kind: K, n: i64, text: String }\nstruct P { toks: List[Tok], pos: usize, n: i64 }\nimpl P {\n    fn tok(self) -> ref Tok { self.toks[self.pos] }\n    fn error(mut self) -> usize { self.n += 1; 0 }\n    fn skip(mut self) { self.pos += 1 }\n}\nfn see(s: String) -> usize { s.len() }\nfn f(mut p: P) -> usize { const t = p.tok(); match t.kind { .Ident => { p.toks.clear(); 0 }, _ => 1 } }\nfn main() {}\n", "false", true),
        ("b4_m_clear_live", "enum K { Ident, Num, End }\nstruct Tok { kind: K, n: i64, text: String }\nstruct P { toks: List[Tok], pos: usize, n: i64 }\nimpl P {\n    fn tok(self) -> ref Tok { self.toks[self.pos] }\n    fn error(mut self) -> usize { self.n += 1; 0 }\n    fn skip(mut self) { self.pos += 1 }\n}\nfn see(s: String) -> usize { s.len() }\nfn f(mut p: P) -> usize { const t = p.tok(); match t.kind { .Ident => { p.toks.clear(); see(t.text) }, _ => 1 } }\nfn main() {}\n", "false", true),
        ("b4_m_dead", "enum K { Ident, Num, End }\nstruct Tok { kind: K, n: i64, text: String }\nstruct P { toks: List[Tok], pos: usize, n: i64 }\nimpl P {\n    fn tok(self) -> ref Tok { self.toks[self.pos] }\n    fn error(mut self) -> usize { self.n += 1; 0 }\n    fn skip(mut self) { self.pos += 1 }\n}\nfn see(s: String) -> usize { s.len() }\nfn f(mut p: P) -> usize { const t = p.tok(); match t.kind { .Ident => { p.skip(); 1 }, _ => p.error() } }\nfn main() {}\n", "false", true),
        ("b4_m_dead_let", "enum K { Ident, Num, End }\nstruct Tok { kind: K, n: i64, text: String }\nstruct P { toks: List[Tok], pos: usize, n: i64 }\nimpl P {\n    fn tok(self) -> ref Tok { self.toks[self.pos] }\n    fn error(mut self) -> usize { self.n += 1; 0 }\n    fn skip(mut self) { self.pos += 1 }\n}\nfn see(s: String) -> usize { s.len() }\nfn f(mut p: P) -> usize { const t = p.tok(); const r = match t.kind { .Ident => { p.skip(); 1 }, _ => p.error() }; r }\nfn main() {}\n", "false", true),
        ("b4_m_dead_n", "enum K { Ident, Num, End }\nstruct Tok { kind: K, n: i64, text: String }\nstruct P { toks: List[Tok], pos: usize, n: i64 }\nimpl P {\n    fn tok(self) -> ref Tok { self.toks[self.pos] }\n    fn error(mut self) -> usize { self.n += 1; 0 }\n    fn skip(mut self) { self.pos += 1 }\n}\nfn see(s: String) -> usize { s.len() }\nfn f(mut p: P) -> usize { const t = p.tok(); match t.n { 1 => { p.skip(); 1 }, _ => p.error() } }\nfn main() {}\n", "true", true),
        ("b4_m_guard", "enum K { Ident, Num, End }\nstruct Tok { kind: K, n: i64, text: String }\nstruct P { toks: List[Tok], pos: usize, n: i64 }\nimpl P {\n    fn tok(self) -> ref Tok { self.toks[self.pos] }\n    fn error(mut self) -> usize { self.n += 1; 0 }\n    fn skip(mut self) { self.pos += 1 }\n}\nfn see(s: String) -> usize { s.len() }\nfn f(mut p: P) -> usize { const t = p.tok(); match t.kind { .Ident if p.n > 0 => { p.skip(); 1 }, _ => 0 } }\nfn main() {}\n", "false", true),
        ("b4_m_live_after", "enum K { Ident, Num, End }\nstruct Tok { kind: K, n: i64, text: String }\nstruct P { toks: List[Tok], pos: usize, n: i64 }\nimpl P {\n    fn tok(self) -> ref Tok { self.toks[self.pos] }\n    fn error(mut self) -> usize { self.n += 1; 0 }\n    fn skip(mut self) { self.pos += 1 }\n}\nfn see(s: String) -> usize { s.len() }\nfn f(mut p: P) -> usize { const t = p.tok(); match t.kind { .Ident => { p.skip() }, _ => {} }; see(t.text) }\nfn main() {}\n", "false", false),
        ("b4_m_live_arm", "enum K { Ident, Num, End }\nstruct Tok { kind: K, n: i64, text: String }\nstruct P { toks: List[Tok], pos: usize, n: i64 }\nimpl P {\n    fn tok(self) -> ref Tok { self.toks[self.pos] }\n    fn error(mut self) -> usize { self.n += 1; 0 }\n    fn skip(mut self) { self.pos += 1 }\n}\nfn see(s: String) -> usize { s.len() }\nfn f(mut p: P) -> usize { const t = p.tok(); match t.kind { .Ident => see(t.text), _ => p.error() } }\nfn main() {}\n", "false", true),
        ("b4_m_value", "enum K { Ident, Num, End }\nstruct Tok { kind: K, n: i64, text: String }\nstruct P { toks: List[Tok], pos: usize, n: i64 }\nimpl P {\n    fn tok(self) -> ref Tok { self.toks[self.pos] }\n    fn error(mut self) -> usize { self.n += 1; 0 }\n    fn skip(mut self) { self.pos += 1 }\n}\nfn see(s: String) -> usize { s.len() }\nfn f(mut p: P) -> usize { const t = p.tok(); const r = match t.n { 0 => p.error(), _ => 2 }; r }\nfn main() {}\n", "true", true),
        ("b4_m_value_live", "enum K { Ident, Num, End }\nstruct Tok { kind: K, n: i64, text: String }\nstruct P { toks: List[Tok], pos: usize, n: i64 }\nimpl P {\n    fn tok(self) -> ref Tok { self.toks[self.pos] }\n    fn error(mut self) -> usize { self.n += 1; 0 }\n    fn skip(mut self) { self.pos += 1 }\n}\nfn see(s: String) -> usize { s.len() }\nfn f(mut p: P) -> usize { const t = p.tok(); const r = match t.n { 0 => p.error(), _ => 2 }; r + see(t.text) }\nfn main() {}\n", "false", false),
        ("b4_mp_after", "struct M { name: String, n: i64 }\nfn see(x: str) -> usize { x.len() }\nfn bump(mut m: M) { m.n += 1 }\nfn f(mut m: M) -> usize { const v = m.name.as_str(); const n = see(v); m.name.clear(); n }\nfn main() {}\n", "true", true),
        ("b4_mp_clear", "struct M { name: String, n: i64 }\nfn see(x: str) -> usize { x.len() }\nfn bump(mut m: M) { m.n += 1 }\nfn f(mut m: M) -> usize { const v = m.name.as_str(); m.name.clear(); see(v) }\nfn main() {}\n", "false", false),
        ("b4_mp_if_dead", "struct M { name: String, n: i64 }\nfn see(x: str) -> usize { x.len() }\nfn bump(mut m: M) { m.n += 1 }\nfn f(mut m: M) -> usize { const v = m.name.as_str(); if see(v) > 0 { m.name.clear() }; 0 }\nfn main() {}\n", "true", true),
        ("b4_mp_if_live", "struct M { name: String, n: i64 }\nfn see(x: str) -> usize { x.len() }\nfn bump(mut m: M) { m.n += 1 }\nfn f(mut m: M) -> usize { const v = m.name.as_str(); if m.n > 0 { m.name.clear() }; see(v) }\nfn main() {}\n", "false", false),
        ("b4_mp_loop", "struct M { name: String, n: i64 }\nfn see(x: str) -> usize { x.len() }\nfn bump(mut m: M) { m.n += 1 }\nfn f(mut m: M) -> usize { var k = 0; while k < 3 { const v = m.name.as_str(); k += see(v); m.name.push_str(\"x\") }; k }\nfn main() {}\n", "true", true),
        ("b4_mp_read", "struct M { name: String, n: i64 }\nfn see(x: str) -> usize { x.len() }\nfn bump(mut m: M) { m.n += 1 }\nfn f(mut m: M) -> usize { const v = m.name.as_str(); see(v) }\nfn main() {}\n", "true", true),
        ("b4_mp_return", "struct M { name: String, n: i64 }\nfn see(x: str) -> usize { x.len() }\nfn bump(mut m: M) { m.n += 1 }\nfn f(mut m: M) -> usize { const v = m.name.as_str(); if m.n > 0 { return 1 }; see(v) }\nfn main() {}\n", "true", true),
        ("b4_mp_sibling", "struct M { name: String, n: i64 }\nfn see(x: str) -> usize { x.len() }\nfn bump(mut m: M) { m.n += 1 }\nfn f(mut m: M) -> usize { const v = m.name.as_str(); m.n = 3; see(v) }\nfn main() {}\n", "true", true),
        ("b4_mp_slice", "struct M { name: String, n: i64 }\nfn see(x: str) -> usize { x.len() }\nfn bump(mut m: M) { m.n += 1 }\nfn f(mut m: M) -> usize { const v = m.name[1..]; see(v) }\nfn main() {}\n", "true", true),
        ("b4_mp_whole", "struct M { name: String, n: i64 }\nfn see(x: str) -> usize { x.len() }\nfn bump(mut m: M) { m.n += 1 }\nfn f(mut m: M) -> usize { const v = m.name.as_str(); bump(mut m); see(v) }\nfn main() {}\n", "false", false),
        ("b4_a", "fn w(s: str) -> str { s }\nfn f(raw: str, i: usize) -> String { w(raw[0..i]).to_string() }\nfn main() {}\n", "true", true),
        ("b4_b", "fn f(m: bool) -> String { (if m { \"ref mut\" } else { \"ref\" }).to_string() }\nfn main() {}\n", "true", true),
        ("b4_c", "fn w(s: str) -> str { s }\nfn f(raw: str, i: usize) -> usize { w(raw[0..i]).len() }\nfn main() {}\n", "true", true),
        ("b4_d", "fn f(raw: str) -> bool { raw.trim().is_empty() }\nfn main() {}\n", "true", true),
        ("b4_e", "fn f(mut s: String) -> usize { const v = s.trim(); s.clear(); v.len() }\nfn main() {}\n", "false", false),
        ("b4_g", "fn f() -> usize { var s = \" ab \".to_string(); const v = s.as_str().trim(); s.clear(); v.len() }\nfn main() {}\n", "false", false),
        ("b4_h", "fn f() -> usize { var s = \" ab \".to_string(); const v = s.as_str().trim(); const n = v.len(); s.clear(); n }\nfn main() {}\n", "true", true),
        ("b4_i", "fn t(s: str) -> str { s.trim_end() }\nfn f() -> usize { var s = \" ab \".to_string(); const v = t(s.as_str()); s.clear(); v.len() }\nfn main() {}\n", "false", false),
        ("b4_j", "fn both(a: str, n: usize) -> usize { a.len() + n }\nfn f() -> usize { var s = \" ab \".to_string(); both(s.as_str().trim(), { s.clear(); 0 }) }\nfn main() {}\n", "false", true),
        ("b4_k", "fn t(s: str) -> str { s.trim_end() }\nfn main() { println(t(\"ab \")) }\n", "true", true),
        ("b4_p1", "enum V { Str(String), N(i64) }\nfn text_of(v: V) -> str { match v { .Str(t) => t.as_str(), _ => panic(\"no\") } }\nfn main() {}\n", "true", true),
        ("b4_p2", "enum V { Str(String), N(i64) }\nfn f(mut v: V) -> usize { match v { .Str(t) => { const s = t.as_str(); s.len() }, _ => 0 } }\nfn main() {}\n", "refused", true),
        ("b4_p3", "enum V { Str(String), N(i64) }\nfn f(v: V, mut w: V) -> usize { match v { .Str(t) => { const s = t.as_str(); w = V.N(1); s.len() }, _ => 0 } }\nfn main() {}\n", "true", true),
        ("b4_p4", "struct M { name: String, n: i64 }\nfn f(m: M) -> usize { ref r = m; const s = r.name.as_str(); s.len() }\nfn main() {}\n", "true", true),
        ("b4_u1", "import std.process.{ExitStatus}\nfn f(st: ExitStatus) -> usize { const shown = \"{st}\"; shown.len() }\nfn main() {}\n", "refused", true),
        ("b4_u2", "import std.process.{ExitStatus}\nstruct H { st: ExitStatus, n: i64 }\nfn g(take h: H) {}\nfn f(take h: H) -> usize { const shown = \"{h.st}\"; g(take h); shown.len() }\nfn main() {}\n", "refused", true),
        ("b4_u3", "import std.process.{ExitStatus}\nstruct H { st: ExitStatus, n: i64 }\nfn g(take h: H) -> usize { 0 }\nfn f(take h: H) -> String { \"{h.st}{g(take h)}\" }\nfn main() {}\n", "refused", true),
        ("b4_u4", "import std.fs\nfn f(p: str) -> usize { match fs.read_to_string(p) { Ok(s) => s.len(), Err(e) => { println(\"{e}\"); 0 } } }\nfn main() {}\n", "refused", true),
        ("b4_o_after", "struct W { mag: u64, neg: bool }\nstruct B { name: String, w: W }\nfn wide(n: u64) -> W { W { mag: n, neg: false } }\nfn mk(take s: String) -> B { B { name: s, w: wide(1) } }\nfn eat(take s: String) {}\nfn f(take s: String) -> u64 { const m = mk(take s).w.mag; eat(take s); m }\nfn main() {}\n", "false", false),
        ("b4_o_field", "struct W { mag: u64, neg: bool }\nstruct B { name: String, w: W }\nfn wide(n: u64) -> W { W { mag: n, neg: false } }\nfn mk(take s: String) -> B { B { name: s, w: wide(1) } }\nfn eat(take s: String) {}\nfn f(n: u64) -> u64 { wide(n).mag }\nfn main() {}\n", "true", true),
        ("b4_o_moved", "struct W { mag: u64, neg: bool }\nstruct B { name: String, w: W }\nfn wide(n: u64) -> W { W { mag: n, neg: false } }\nfn mk(take s: String) -> B { B { name: s, w: wide(1) } }\nfn eat(take s: String) {}\nfn f(take s: String) -> u64 { eat(take s); mk(take s).w.mag }\nfn main() {}\n", "false", false),
        ("b4_o_nested", "struct W { mag: u64, neg: bool }\nstruct B { name: String, w: W }\nfn wide(n: u64) -> W { W { mag: n, neg: false } }\nfn mk(take s: String) -> B { B { name: s, w: wide(1) } }\nfn eat(take s: String) {}\nfn f(take s: String) -> u64 { mk(take s).w.mag }\nfn main() {}\n", "true", true),
        ("b4_o_noncopy", "struct W { mag: u64, neg: bool }\nstruct B { name: String, w: W }\nfn wide(n: u64) -> W { W { mag: n, neg: false } }\nfn mk(take s: String) -> B { B { name: s, w: wide(1) } }\nfn eat(take s: String) {}\nfn f(take s: String) -> usize { const x = mk(take s).name; x.len() }\nfn main() {}\n", "refused", true),
    ] {
        assert_eq!(check_accepts(name, source), checked, "{name}: check");
        assert!(checked || want != "true", "{name}: the graph accepts what the checker rejects");
        assert_eq!(verdict(name, source), want, "{name}");
    }
}

/// An `is` test on the right of `&&` or `||` may bind from an element of
/// a shared parameter, whose grant protects it on both paths; a part of
/// a parameter passed `mut` is still refused there. An `is` test of a
/// copy part of the view a call returns reads a copy, and the view ends.
/// `check` is the self-hosted checker.
#[test]
fn batch_five_rules() {
    for (name, source, want, checked) in [
        ("b5_i_list", "enum V { Str(String), N(i64) }\nfn see(s: String) -> usize { s.len() }\nfn wipe(mut vs: List[V]) -> bool { vs.clear(); true }\nfn f(c: bool, vs: List[V], k: usize) -> usize { if c && vs[k] is .Str(s) { see(s) } else { 0 } }\nfn main() {}\n", "true", true),
        ("b5_i_mut", "enum V { Str(String), N(i64) }\nfn see(s: String) -> usize { s.len() }\nfn wipe(mut vs: List[V]) -> bool { vs.clear(); true }\nfn f(c: bool, mut vs: List[V], k: usize) -> usize { if c && vs[k] is .Str(s) { see(s) } else { 0 } }\nfn main() {}\n", "true", true),
        ("b5_i_mut_write", "enum V { Str(String), N(i64) }\nfn see(s: String) -> usize { s.len() }\nfn wipe(mut vs: List[V]) -> bool { vs.clear(); true }\nfn f(mut vs: List[V], k: usize) -> usize { if wipe(mut vs) && vs[k] is .Str(s) { see(s) } else { 0 } }\nfn main() {}\n", "refused", false),
        ("b5_i_nested", "enum V { Str(String), N(i64) }\nfn see(s: String) -> usize { s.len() }\nfn wipe(mut vs: List[V]) -> bool { vs.clear(); true }\nfn f(c: bool, vss: List[List[V]], k: usize) -> usize { if c && vss[k][0] is .Str(s) { see(s) } else { 0 } }\nfn main() {}\n", "true", true),
        ("b5_i_or", "enum V { Str(String), N(i64) }\nfn see(s: String) -> usize { s.len() }\nfn wipe(mut vs: List[V]) -> bool { vs.clear(); true }\nfn f(c: bool, vs: [V], k: usize) -> usize { if c || vs[k] is .N(_) { 1 } else { 0 } }\nfn main() {}\n", "true", true),
        ("b5_i_shared", "enum V { Str(String), N(i64) }\nfn see(s: String) -> usize { s.len() }\nfn wipe(mut vs: List[V]) -> bool { vs.clear(); true }\nfn f(c: bool, vs: [V], k: usize) -> usize { if c && vs[k] is .Str(s) { see(s) } else { 0 } }\nfn main() {}\n", "true", true),
        ("b5_v_and", "copy enum K { A, B(i64) }\nstruct E { ty: K, name: String }\nstruct S { es: List[E], n: i64 }\nimpl S {\n    fn get(self, k: usize) -> ref E { self.es[k] }\n    fn wipe(mut self) -> bool { self.es.clear(); true }\n}\nfn f(mut s: S) -> bool { s.get(0).ty is .A && s.wipe() }\nfn main() {}\n", "true", true),
        ("b5_v_arg", "copy enum K { A, B(i64) }\nstruct E { ty: K, name: String }\nstruct S { es: List[E], n: i64 }\nimpl S {\n    fn get(self, k: usize) -> ref E { self.es[k] }\n    fn wipe(mut self) -> bool { self.es.clear(); true }\n}\nfn two(a: bool, b: bool) -> bool { a }\nfn f(mut s: S) -> bool { two(s.get(0).ty is .A, s.wipe()) }\nfn main() {}\n", "true", true),
        ("b5_v_copy", "copy enum K { A, B(i64) }\nstruct E { ty: K, name: String }\nstruct S { es: List[E], n: i64 }\nimpl S {\n    fn get(self, k: usize) -> ref E { self.es[k] }\n    fn wipe(mut self) -> bool { self.es.clear(); true }\n}\nfn f(s: S) -> bool { s.get(0).ty is .B(_) }\nfn main() {}\n", "true", true),
        ("b5_v_copy_after", "copy enum K { A, B(i64) }\nstruct E { ty: K, name: String }\nstruct S { es: List[E], n: i64 }\nimpl S {\n    fn get(self, k: usize) -> ref E { self.es[k] }\n    fn wipe(mut self) -> bool { self.es.clear(); true }\n}\nfn f(mut s: S) -> bool { const t = s.get(0).ty is .A; s.es.clear(); t }\nfn main() {}\n", "true", true),
    ] {
        assert_eq!(check_accepts(name, source), checked, "{name}: check");
        assert!(checked || want != "true", "{name}: the graph accepts what the checker rejects");
        assert_eq!(verdict(name, source), want, "{name}");
    }
}

/// A scoped struct parameter passed `mut` (the lexer's `mut self`) may be
/// lent whole `mut` to a graph function that takes it `mut`, and its
/// `str` fields read as borrowed leaves. Replacing the struct or a `str`
/// field stays refused; pushing to its list while iterating it is
/// rejected, though both source checkers accept it (#217).
/// `check` is the self-hosted checker.
#[test]
fn batch_six_rules() {
    for (name, source, want, checked) in [
        ("b6_l_byte", "scoped struct Lx { src: str, pos: usize, toks: List[i64] }\nimpl Lx {\n    fn bump(mut self) -> bool { self.pos += 1; self.pos < self.src.len() }\n    fn push(mut self, t: i64) { self.toks.push(t) }\n    fn peek(self) -> usize { self.src.len() - self.pos }\n    fn run(mut self) -> u8 { const b = self.src.byte_at(self.pos); self.push(1); b }\n}\nfn main() {}\n", "true", true),
        ("b6_l_iter_scoped", "scoped struct B { src: str, toks: List[i64] }\nimpl B {\n    fn push(mut self, t: i64) { self.toks.push(t) }\n    fn run(mut self) -> i64 { var s = 0; for t in self.toks { s += t; self.push(t * 1000) }; s }\n}\nfn main() {\n    var b = B { src: \"x\", toks: List.new() }\n    for i in 0..4 { b.toks.push(i) }\n    println(\"{b.run()} {b.toks.len()}\")\n}\n", "refused", true),
        ("b6_l_relend", "scoped struct Lx { src: str, pos: usize, toks: List[i64] }\nimpl Lx {\n    fn bump(mut self) -> bool { self.pos += 1; self.pos < self.src.len() }\n    fn push(mut self, t: i64) { self.toks.push(t) }\n    fn peek(self) -> usize { self.src.len() - self.pos }\n    fn run(mut self) -> usize { while self.bump() { self.push(1) }; self.toks.len() }\n}\nfn main() {}\n", "true", true),
        ("b6_l_replace", "scoped struct Lx { src: str, pos: usize, toks: List[i64] }\nimpl Lx {\n    fn bump(mut self) -> bool { self.pos += 1; self.pos < self.src.len() }\n    fn push(mut self, t: i64) { self.toks.push(t) }\n    fn peek(self) -> usize { self.src.len() - self.pos }\n    fn swap(mut self, s: str) { self.src = s }\n    fn run(mut self) -> usize { self.swap(\"x\"); self.pos }\n}\nfn main() {}\n", "refused", false),
        ("b6_l_shared", "scoped struct Lx { src: str, pos: usize, toks: List[i64] }\nimpl Lx {\n    fn bump(mut self) -> bool { self.pos += 1; self.pos < self.src.len() }\n    fn push(mut self, t: i64) { self.toks.push(t) }\n    fn peek(self) -> usize { self.src.len() - self.pos }\n    fn run(mut self) -> usize { const n = self.peek(); self.push(1); n }\n}\nfn main() {}\n", "true", true),
        ("b6_l_shared_relend", "scoped struct Lx { src: str, pos: usize, toks: List[i64] }\nimpl Lx {\n    fn bump(mut self) -> bool { self.pos += 1; self.pos < self.src.len() }\n    fn push(mut self, t: i64) { self.toks.push(t) }\n    fn peek(self) -> usize { self.src.len() - self.pos }\n    fn run(self, mut o: Lx) -> usize { o.push(1); self.peek() }\n}\nfn main() {}\n", "true", true),
        ("b6_l_take", "scoped struct Lx { src: str, pos: usize, toks: List[i64] }\nimpl Lx {\n    fn bump(mut self) -> bool { self.pos += 1; self.pos < self.src.len() }\n    fn push(mut self, t: i64) { self.toks.push(t) }\n    fn peek(self) -> usize { self.src.len() - self.pos }\n    fn eat(take self) -> usize { 0 }\n    fn run(mut self) -> usize { self.bump(); 0 }\n}\nfn main() {}\n", "refused", true),
        ("b6_l_toks_bad", "scoped struct Lx { src: str, pos: usize, toks: List[i64] }\nimpl Lx {\n    fn bump(mut self) -> bool { self.pos += 1; self.pos < self.src.len() }\n    fn push(mut self, t: i64) { self.toks.push(t) }\n    fn peek(self) -> usize { self.src.len() - self.pos }\n    fn run(mut self) -> usize { for t in self.toks { self.push(t) }; self.pos }\n}\nfn main() {}\n", "false", true),
        ("b6_l_toks_ref", "scoped struct Lx { src: str, pos: usize, toks: List[i64] }\nimpl Lx {\n    fn bump(mut self) -> bool { self.pos += 1; self.pos < self.src.len() }\n    fn push(mut self, t: i64) { self.toks.push(t) }\n    fn peek(self) -> usize { self.src.len() - self.pos }\n    fn run(mut self) -> usize { self.push(1); for t in self.toks { self.pos += 1 }; self.pos }\n}\nfn main() {}\n", "true", true),
        ("b6_l_view_live", "scoped struct Lx { src: str, pos: usize, toks: List[i64] }\nimpl Lx {\n    fn bump(mut self) -> bool { self.pos += 1; self.pos < self.src.len() }\n    fn push(mut self, t: i64) { self.toks.push(t) }\n    fn peek(self) -> usize { self.src.len() - self.pos }\n    fn run(mut self) -> usize { const v = self.src; self.push(1); v.len() }\n}\nfn main() {}\n", "refused", true),
        ("b6_l_view_relend", "scoped struct Lx { src: str, pos: usize, toks: List[i64] }\nimpl Lx {\n    fn bump(mut self) -> bool { self.pos += 1; self.pos < self.src.len() }\n    fn push(mut self, t: i64) { self.toks.push(t) }\n    fn peek(self) -> usize { self.src.len() - self.pos }\n    fn run(mut self) -> usize { const v = self.src[0..1]; const b = self.bump(); v.len() }\n}\nfn main() {}\n", "false", true),
    ] {
        assert_eq!(check_accepts(name, source), checked, "{name}: check");
        assert!(checked || want != "true", "{name}: the graph accepts what the checker rejects");
        assert_eq!(verdict(name, source), want, "{name}");
    }
}

/// `const (a, b) = (x, y)` binds each element where the tuple is built,
/// unless several elements are views and one holds a loan: the source
/// gives every view binding all the loans of the tuple (`b7_t_shadow`).
/// A view that holds a loan stays live until the last element has been
/// evaluated, as in the tuple (`b7_m_a04`), and may not be discarded.
/// `var` bindings are not split (`b7_v_move`), and a `var` assigned from
/// a split view keeps that view's places (`b7_w01`). A `const` array of
/// text literals, or a static one, is iterated with each element as
/// static text; it has no other use. `check` is the self-hosted checker.
#[test]
fn batch_seven_rules() {
    for (name, source, want, checked) in [
        ("b7_a_break", "fn f(w: str) -> usize { var r = 0; for o in [\"+\", \"-\"] { if o == w { break }; r += o.len() }; r }\nfn main() {}\n", "true", true),
        ("b7_a_enum", "fn f() -> usize { var n = 0; for (i, o) in [\"+\", \"-\"].enumerate() { n += i }; n }\nfn main() {}\n", "refused", true),
        ("b7_a_escape", "fn f(mut v: List[str]) { for o in [\"+\", \"-\"] { v.push(o) } }\nfn main() {}\n", "refused", true),
        ("b7_a_index", "fn f() -> usize { const ops = [\"+\", \"-\"]; ops[0].len() }\nfn main() {}\n", "refused", true),
        ("b7_a_inline", "fn f(w: str) -> usize { var n = 0; for x in [\"x\", \"y\"] { n += x.len() }; n }\nfn main() {}\n", "true", true),
        ("b7_a_keep", "fn f() -> usize { var s = \"\".to_string(); for x in [\"x\", \"y\"] { s.push_str(x) }; s.len() }\nfn main() {}\n", "true", true),
        ("b7_a_local", "fn f(w: str) -> bool { const ops = [\"+\", \"-\"]; for o in ops { if o == w { return true } }; false }\nfn main() {}\n", "true", true),
        ("b7_a_mutate", "fn f(mut s: String) -> usize { const v = s.as_str(); for o in [\"+\", \"-\"] { s.push_str(o) }; v.len() }\nfn main() {}\n", "false", false),
        ("b7_a_mutate_ok", "fn f(mut s: String) -> usize { for o in [\"+\", \"-\"] { s.push_str(o) }; s.len() }\nfn main() {}\n", "true", true),
        ("b7_a_nested", "fn f(w: str) -> usize { var n = 0; for a in [\"x\", \"y\"] { for b in [\"p\", \"q\"] { n += a.len() + b.len() } }; n }\nfn main() {}\n", "true", true),
        ("b7_a_nonlit", "fn f(w: str) -> usize { const xs = [w, \"y\"]; var n = 0; for x in xs { n += x.len() }; n }\nfn main() {}\n", "refused", true),
        ("b7_a_return", "fn f(w: str) -> usize { for o in [\"+\", \"-\"] { if o == w { return o.len() } }; 0 }\nfn main() {}\n", "true", true),
        ("b7_a_static", "static RES: [str; 2] = [\"a\", \"b\"]\nfn f(w: str) -> bool { for k in RES { if k == w { return true } }; false }\nfn main() {}\n", "true", true),
        ("b7_a_store", "struct K { k: ref(static) str }\nfn f() -> usize { var n = 0; for o in [\"+\", \"-\"] { const k = K { k: o }; n += k.k.len() }; n }\nfn main() {}\n", "refused", false),
        ("b7_a_var", "fn f() -> usize { var ops = [\"+\", \"-\"]; ops = [\"*\", \"/\"]; var n = 0; for o in ops { n += o.len() }; n }\nfn main() {}\n", "refused", true),
        ("b7_a_view_out", "fn f() -> str { var r = \"\"; for o in [\"+\", \"-\"] { r = o }; r }\nfn main() {}\n", "refused", false),
        ("b7_m_a04", "fn eat(take s: String) -> usize { s.len() }\nfn see(s: str) -> usize { s.len() }\nfn f(take s: String) -> usize { const (x, n) = (s.as_str(), eat(take s)); n }\nfn main() {}\n", "false", false),
        ("b7_m_after_ok", "fn eat(take s: String) -> usize { s.len() }\nfn see(s: str) -> usize { s.len() }\nfn f(take s: String) -> usize { const (x, n) = (s.as_str(), 1); const m = see(x); m + eat(take s) + n }\nfn main() {}\n", "true", true),
        ("b7_m_b04", "fn eat(take s: String) -> usize { s.len() }\nfn see(s: str) -> usize { s.len() }\nfn f(take s: String) -> usize { const (x, n, m) = (s.as_str(), 1, eat(take s)); n + m }\nfn main() {}\n", "false", false),
        ("b7_m_b05", "fn eat(take s: String) -> usize { s.len() }\nfn see(s: str) -> usize { s.len() }\nfn f(take s: String) -> usize { const (n, x, m) = (1, s.as_str(), eat(take s)); n + m }\nfn main() {}\n", "false", false),
        ("b7_m_b11", "fn eat(take s: String) -> usize { s.len() }\nfn see(s: str) -> usize { s.len() }\nstruct P { a: String, b: String }\nfn f(take p: P) -> usize { const (x, n) = (p.a.as_str(), eat(take p.a)); n }\nfn main() {}\n", "false", false),
        ("b7_m_b14", "fn eat(take s: String) -> usize { s.len() }\nfn see(s: str) -> usize { s.len() }\nfn f(take s: String, c: bool) -> usize { const (x, n) = (s.as_str(), if c { eat(take s) } else { 0 }); n }\nfn main() {}\n", "false", false),
        ("b7_m_k11", "fn eat(take s: String) -> usize { s.len() }\nfn see(s: str) -> usize { s.len() }\nfn f(take s: String) -> usize { const (x, n) = (s[0..1], eat(take s)); n }\nfn main() {}\n", "false", false),
        ("b7_m_k14", "fn eat(take s: String) -> usize { s.len() }\nfn see(s: str) -> usize { s.len() }\nfn f(take s: String) -> usize { const (x, n) = (s.as_str(), eat(take s)); const k = 2; n + k }\nfn main() {}\n", "false", false),
        ("b7_m_other", "fn eat(take s: String) -> usize { s.len() }\nfn see(s: str) -> usize { s.len() }\nfn f(take s: String, take t: String) -> usize { const (x, n) = (s.as_str(), eat(take t)); see(x) + n }\nfn main() {}\n", "true", true),
        ("b7_t_calls", "fn see(s: str) -> usize { s.len() }\nfn eat(take s: String) -> usize { s.len() }\nfn wipe(mut s: String) -> usize { s.clear(); 0 }\nfn first(s: str) -> str { s }\nfn f(a: str, b: str) -> usize { const (x, y) = (first(a), first(b)); see(x) + see(y) }\nfn main() {}\n", "refused", true),
        ("b7_t_copy_view", "fn see(s: str) -> usize { s.len() }\nfn eat(take s: String) -> usize { s.len() }\nfn wipe(mut s: String) -> usize { s.clear(); 0 }\nfn f(mut s: String) -> usize { const (k, y) = (s.len(), s.as_str()); const n = see(y); wipe(mut s); k + n }\nfn main() {}\n", "true", true),
        ("b7_t_defer", "fn see(s: str) -> usize { s.len() }\nfn eat(take s: String) -> usize { s.len() }\nfn wipe(mut s: String) -> usize { s.clear(); 0 }\nfn f(mut s: String) -> usize { const (x, k) = (s.as_str(), 1); defer { println(x) }; k }\nfn main() {}\n", "refused", true),
        ("b7_t_defer_bad", "fn see(s: str) -> usize { s.len() }\nfn eat(take s: String) -> usize { s.len() }\nfn wipe(mut s: String) -> usize { s.clear(); 0 }\nfn f(mut s: String) -> usize { const (x, k) = (s.as_str(), 1); defer { println(x) }; wipe(mut s) + k }\nfn main() {}\n", "refused", false),
        ("b7_t_loop", "fn see(s: str) -> usize { s.len() }\nfn eat(take s: String) -> usize { s.len() }\nfn wipe(mut s: String) -> usize { s.clear(); 0 }\nfn f(mut s: String) -> usize { var n = 0; while n < 3 { const (x, k) = (s.as_str(), n); n += see(x) + k + 1 }; wipe(mut s); n }\nfn main() {}\n", "true", true),
        ("b7_t_loop_bad", "fn see(s: str) -> usize { s.len() }\nfn eat(take s: String) -> usize { s.len() }\nfn wipe(mut s: String) -> usize { s.clear(); 0 }\nfn f(mut s: String) -> usize { var n = 0; const (x, k) = (s.as_str(), 1); while n < 3 { wipe(mut s); n += see(x) + k }; n }\nfn main() {}\n", "false", false),
        ("b7_t_move_elem", "fn see(s: str) -> usize { s.len() }\nfn eat(take s: String) -> usize { s.len() }\nfn wipe(mut s: String) -> usize { s.clear(); 0 }\nfn f(take a: String, b: str) -> usize { const (x, y) = (a, b); eat(take x) + see(y) }\nfn main() {}\n", "true", true),
        ("b7_t_move_then", "fn see(s: str) -> usize { s.len() }\nfn eat(take s: String) -> usize { s.len() }\nfn wipe(mut s: String) -> usize { s.clear(); 0 }\nfn f(take a: String, b: str) -> usize { const (x, y) = (a, b); const n = eat(take x); n + a.len() }\nfn main() {}\n", "false", false),
        ("b7_t_moved", "fn see(s: str) -> usize { s.len() }\nfn eat(take s: String) -> usize { s.len() }\nfn wipe(mut s: String) -> usize { s.clear(); 0 }\nfn f(take a: String) -> usize { const (x, y) = (a.as_str(), eat(take a)); see(x) + y }\nfn main() {}\n", "false", false),
        ("b7_t_nested", "fn see(s: str) -> usize { s.len() }\nfn eat(take s: String) -> usize { s.len() }\nfn wipe(mut s: String) -> usize { s.clear(); 0 }\nfn f(a: str, b: str) -> usize { const (x, y) = ((a, b), a); see(y) }\nfn main() {}\n", "refused", true),
        ("b7_t_order", "fn see(s: str) -> usize { s.len() }\nfn eat(take s: String) -> usize { s.len() }\nfn wipe(mut s: String) -> usize { s.clear(); 0 }\nfn f(mut s: String) -> usize { const (n, x) = (wipe(mut s), s.as_str()); see(x) + n }\nfn main() {}\n", "true", true),
        ("b7_t_owned_view", "fn see(s: str) -> usize { s.len() }\nfn eat(take s: String) -> usize { s.len() }\nfn wipe(mut s: String) -> usize { s.clear(); 0 }\nfn f(mut s: String, take a: String) -> usize { const (x, y) = (a, s.as_str()); const n = see(y); wipe(mut s); eat(take x) + n }\nfn main() {}\n", "true", true),
        ("b7_t_shadow", "fn see(s: str) -> usize { s.len() }\nfn eat(take s: String) -> usize { s.len() }\nfn wipe(mut s: String) -> usize { s.clear(); 0 }\nfn f(mut s: String, t: str) -> usize { const (x, y) = (t, s.as_str()); const n = see(y); wipe(mut s); see(x) + n }\nfn main() {}\n", "refused", false),
        ("b7_t_two_mixed", "fn see(s: str) -> usize { s.len() }\nfn eat(take s: String) -> usize { s.len() }\nfn wipe(mut s: String) -> usize { s.clear(); 0 }\nfn f(mut s: String, t: str) -> usize { const (x, y) = (t, s.as_str()); see(x) + see(y) }\nfn main() {}\n", "refused", true),
        ("b7_t_two_params", "fn see(s: str) -> usize { s.len() }\nfn eat(take s: String) -> usize { s.len() }\nfn wipe(mut s: String) -> usize { s.clear(); 0 }\nfn f(a: str, b: str) -> usize { const (x, y) = (a, b); see(x) + see(y) }\nfn main() {}\n", "true", true),
        ("b7_t_view_ok", "fn see(s: str) -> usize { s.len() }\nfn eat(take s: String) -> usize { s.len() }\nfn wipe(mut s: String) -> usize { s.clear(); 0 }\nfn f(mut s: String) -> usize { const (x, n) = (s.as_str(), 1); const m = see(x); wipe(mut s); m + n }\nfn main() {}\n", "true", true),
        ("b7_t_view_write", "fn see(s: str) -> usize { s.len() }\nfn eat(take s: String) -> usize { s.len() }\nfn wipe(mut s: String) -> usize { s.clear(); 0 }\nfn f(mut s: String) -> usize { const (x, n) = (s.as_str(), 1); wipe(mut s); see(x) + n }\nfn main() {}\n", "false", false),
        ("b7_t_views", "fn see(s: str) -> usize { s.len() }\nfn eat(take s: String) -> usize { s.len() }\nfn wipe(mut s: String) -> usize { s.clear(); 0 }\nfn f(a: str, b: str) -> usize { const (x, y) = (a, b); x.len() + y.len() }\nfn main() {}\n", "true", true),
        ("b7_t_wild", "fn see(s: str) -> usize { s.len() }\nfn eat(take s: String) -> usize { s.len() }\nfn wipe(mut s: String) -> usize { s.clear(); 0 }\nfn f(a: str, b: str) -> usize { const (x, _) = (a, b); see(x) }\nfn main() {}\n", "refused", true),
        ("b7_v_after", "fn see(s: str) -> usize { s.len() }\nfn eat(take s: String) -> usize { s.len() }\nfn wipe(mut s: String) -> usize { s.clear(); 0 }\nfn f(take s: String) -> usize { var (x, n) = (s.as_str(), 1); const m = eat(take s); if x == \"a\" { m } else { n } }\nfn main() {}\n", "refused", false),
        ("b7_v_clear", "fn see(s: str) -> usize { s.len() }\nfn eat(take s: String) -> usize { s.len() }\nfn wipe(mut s: String) -> usize { s.clear(); 0 }\nfn f(mut s: String) -> usize { var (x, n) = (s.as_str(), 1); s.clear(); if x == \"a\" { 1 } else { n } }\nfn main() {}\n", "refused", false),
        ("b7_v_copy_only", "fn see(s: str) -> usize { s.len() }\nfn eat(take s: String) -> usize { s.len() }\nfn wipe(mut s: String) -> usize { s.clear(); 0 }\nfn f(a: i64, b: i64) -> i64 { var (x, y) = (a, b); x = x + 1; x + y }\nfn main() {}\n", "true", true),
        ("b7_v_move", "fn see(s: str) -> usize { s.len() }\nfn eat(take s: String) -> usize { s.len() }\nfn wipe(mut s: String) -> usize { s.clear(); 0 }\nfn f(take s: String) -> usize { var (x, n) = (s.as_str(), eat(take s)); n }\nfn main() {}\n", "refused", false),
        ("b7_v_wipe", "fn see(s: str) -> usize { s.len() }\nfn eat(take s: String) -> usize { s.len() }\nfn wipe(mut s: String) -> usize { s.clear(); 0 }\nfn f(mut s: String) -> usize { var (x, n) = (s.as_str(), wipe(mut s)); n }\nfn main() {}\n", "refused", false),
        ("b7_w01", "fn see(s: str) -> usize { s.len() }\nfn eat(take s: String) -> usize { s.len() }\nfn wipe(mut s: String) -> usize { s.clear(); 0 }\nstruct K { a: String, n: usize }\nfn f() -> usize { var s = \"ab\".to_string(); var w = \"\"; const (x, n) = (s.as_str(), 1); w = x; s.clear(); if w == \"a\" { 1 } else { n } }\nfn main() {}\n", "false", false),
        ("b7_w02", "fn see(s: str) -> usize { s.len() }\nfn eat(take s: String) -> usize { s.len() }\nfn wipe(mut s: String) -> usize { s.clear(); 0 }\nstruct K { a: String, n: usize }\nfn f() -> usize { var s = \"ab\".to_string(); var w = \"\"; const x = s.as_str(); const n = 1; w = x; s.clear(); if w == \"a\" { 1 } else { n } }\nfn main() {}\n", "false", false),
        ("b7_w03", "fn see(s: str) -> usize { s.len() }\nfn eat(take s: String) -> usize { s.len() }\nfn wipe(mut s: String) -> usize { s.clear(); 0 }\nstruct K { a: String, n: usize }\nfn f() -> usize { var s = \"ab\".to_string(); const (x, n) = (s.as_str(), 1); var w = x; s.clear(); if w == \"a\" { 1 } else { n } }\nfn main() {}\n", "false", false),
        ("b7_w05", "fn see(s: str) -> usize { s.len() }\nfn eat(take s: String) -> usize { s.len() }\nfn wipe(mut s: String) -> usize { s.clear(); 0 }\nstruct K { a: String, n: usize }\nfn f() -> usize { const s = \"ab\".to_string(); const (x, n) = (s.as_str(), 1); var w = x; const m = eat(take s); if w == \"a\" { m } else { n } }\nfn main() {}\n", "false", false),
        ("b7_w_ok", "fn see(s: str) -> usize { s.len() }\nfn eat(take s: String) -> usize { s.len() }\nfn wipe(mut s: String) -> usize { s.clear(); 0 }\nstruct K { a: String, n: usize }\nfn f() -> usize { var s = \"ab\".to_string(); const (x, n) = (s.as_str(), 1); var w = x; const r = if w == \"a\" { 1 } else { n }; s.clear(); r }\nfn main() {}\n", "true", true),
        ("b7_w_x02", "fn see(s: str) -> usize { s.len() }\nfn eat(take s: String) -> usize { s.len() }\nfn wipe(mut s: String) -> usize { s.clear(); 0 }\nstruct K { a: String, n: usize }\nfn f() -> usize { var s = \"ab\".to_string(); const (x, n) = (s.as_str(), 1); var w1 = x; var w2 = w1; s.clear(); if w2 == \"a\" { 1 } else { n } }\nfn main() {}\n", "false", false),
        ("b7_w_x03", "fn see(s: str) -> usize { s.len() }\nfn eat(take s: String) -> usize { s.len() }\nfn wipe(mut s: String) -> usize { s.clear(); 0 }\nstruct K { a: String, n: usize }\nfn f(c: bool) -> usize { var s = \"ab\".to_string(); const (x, n) = (s.as_str(), 1); var w = if c { x } else { \"z\" }; s.clear(); if w == \"a\" { 1 } else { n } }\nfn main() {}\n", "false", false),
        ("b7_w_y03", "fn see(s: str) -> usize { s.len() }\nfn eat(take s: String) -> usize { s.len() }\nfn wipe(mut s: String) -> usize { s.clear(); 0 }\nstruct K { a: String, n: usize }\nfn f() -> usize { var k = K { a: \"ab\".to_string(), n: 1 }; const (x, n) = (k.a.as_str(), 1); var w = x; k.a.clear(); if w == \"a\" { 1 } else { n } }\nfn main() {}\n", "false", true),
        ("b7_w_z02", "fn see(s: str) -> usize { s.len() }\nfn eat(take s: String) -> usize { s.len() }\nfn wipe(mut s: String) -> usize { s.clear(); 0 }\nstruct K { a: String, n: usize }\nfn f() -> usize { var s = \"ab\".to_string(); var w = \"\"; var k = 0; while k < 2 { const (x, n) = (s.as_str(), k); w = x; s.push_str(\"c\"); k += n + 1 }; if w == \"a\" { 1 } else { 0 } }\nfn main() {}\n", "false", false),
    ] {
        assert_eq!(check_accepts(name, source), checked, "{name}: check");
        assert!(checked || want != "true", "{name}: the graph accepts what the checker rejects");
        assert_eq!(verdict(name, source), want, "{name}");
    }
}

/// A binding `is` test of a `mut` parameter's place in a `&&`/`||` chain
/// is matched through a shared hold opened before the chain and released
/// after the `if`, as a single `if x is P` is: the earlier operands and
/// both branches run under it, which is stricter than the source
/// (`b8_c_write_then`, `b8_c_write_else`). Only fields and plain indices
/// are taken before the chain (`b8_c_calc_index` stays refused).
/// `check` is the self-hosted checker.
#[test]
fn batch_eight_rules() {
    for (name, source, want, checked) in [
        ("b8_c_calc_index", "struct L { label: String?, n: usize }\nstruct S { loops: List[L], cur: String?, k: usize }\nfn see(s: str) -> usize { s.len() }\nfn f(mut s: S, i: usize, w: str) -> bool { s.loops[i + 1].label is Some(n) && n == w }\nfn main() {}\n", "refused", true),
        ("b8_c_field", "struct L { label: String?, n: usize }\nstruct S { loops: List[L], cur: String?, k: usize }\nfn see(s: str) -> usize { s.len() }\nfn f(mut s: S, w: str) -> bool { s.cur is Some(n) && n == w }\nfn main() {}\n", "true", true),
        ("b8_c_if", "struct L { label: String?, n: usize }\nstruct S { loops: List[L], cur: String?, k: usize }\nfn see(s: str) -> usize { s.len() }\nfn f(mut s: S, w: str) -> usize { if s.cur is Some(n) && see(n) > 0 { see(n) } else { 0 } }\nfn main() {}\n", "true", true),
        ("b8_c_index", "struct L { label: String?, n: usize }\nstruct S { loops: List[L], cur: String?, k: usize }\nfn see(s: str) -> usize { s.len() }\nfn f(mut s: S, i: usize, w: str) -> bool { if s.loops[i].label is Some(n) && n == w { return true }; false }\nfn main() {}\n", "true", true),
        ("b8_c_or", "struct L { label: String?, n: usize }\nstruct S { loops: List[L], cur: String?, k: usize }\nfn see(s: str) -> usize { s.len() }\nfn f(mut s: S, w: str) -> bool { w.is_empty() || (s.cur is Some(n) && n == w) }\nfn main() {}\n", "true", true),
        ("b8_c_push", "struct L { label: String?, n: usize }\nstruct S { loops: List[L], cur: String?, k: usize }\nfn see(s: str) -> usize { s.len() }\nfn f(mut s: S, i: usize, w: str) -> usize { if s.loops[i].label is Some(n) && n == w { s.loops.push(L { label: None, n: 0 }); see(n) } else { 0 } }\nfn main() {}\n", "false", false),
        ("b8_c_push_ok", "struct L { label: String?, n: usize }\nstruct S { loops: List[L], cur: String?, k: usize }\nfn see(s: str) -> usize { s.len() }\nfn f(mut s: S, i: usize, w: str) -> usize { const r = if s.loops[i].label is Some(n) && n == w { see(n) } else { 0 }; s.loops.push(L { label: None, n: 0 }); r }\nfn main() {}\n", "true", true),
        ("b8_c_two", "struct L { label: String?, n: usize }\nstruct S { loops: List[L], cur: String?, k: usize }\nfn see(s: str) -> usize { s.len() }\nfn f(mut s: S, i: usize, w: str) -> bool { s.cur is Some(a) && s.loops[i].label is Some(b) && a == b }\nfn main() {}\n", "true", true),
        ("b8_c_write_after", "struct L { label: String?, n: usize }\nstruct S { loops: List[L], cur: String?, k: usize }\nfn see(s: str) -> usize { s.len() }\nfn f(mut s: S, w: str) -> usize { const r = if s.cur is Some(n) && n == w { 1 } else { 0 }; s.cur = None; r }\nfn main() {}\n", "true", true),
        ("b8_c_write_before", "struct L { label: String?, n: usize }\nstruct S { loops: List[L], cur: String?, k: usize }\nfn see(s: str) -> usize { s.len() }\nfn f(mut s: S, w: str) -> usize { if { s.k = 2; true } && s.cur is Some(n) && n == w { 1 } else { 0 } }\nfn main() {}\n", "true", true),
        ("b8_c_write_cond", "struct L { label: String?, n: usize }\nstruct S { loops: List[L], cur: String?, k: usize }\nfn see(s: str) -> usize { s.len() }\nfn f(mut s: S, w: str) -> usize { if s.cur is Some(n) && { s.cur = None; true } { see(n) } else { 0 } }\nfn main() {}\n", "false", false),
        ("b8_c_write_else", "struct L { label: String?, n: usize }\nstruct S { loops: List[L], cur: String?, k: usize }\nfn see(s: str) -> usize { s.len() }\nfn f(mut s: S, w: str) -> usize { if s.cur is Some(n) && n == w { 1 } else { s.cur = None; 0 } }\nfn main() {}\n", "false", true),
        ("b8_c_write_then", "struct L { label: String?, n: usize }\nstruct S { loops: List[L], cur: String?, k: usize }\nfn see(s: str) -> usize { s.len() }\nfn f(mut s: S, w: str) -> usize { if s.cur is Some(n) && n == w { s.cur = None; 1 } else { 0 } }\nfn main() {}\n", "false", true),
        ("b8_c_write_use", "struct L { label: String?, n: usize }\nstruct S { loops: List[L], cur: String?, k: usize }\nfn see(s: str) -> usize { s.len() }\nfn f(mut s: S, w: str) -> usize { if s.cur is Some(n) && n == w { s.cur = None; see(n) } else { 0 } }\nfn main() {}\n", "false", false),
        ("b8_d_after_bind", "struct L { label: String?, n: usize }\nstruct S { loops: List[L], cur: String?, k: usize }\nfn see(s: str) -> usize { s.len() }\nfn wipe(mut s: S) { s.cur = None }\nfn f(mut s: S, w: str) -> usize { var r = 0; if s.cur is Some(n) && n == w { r = see(n) }; wipe(mut s); r }\nfn main() {}\n", "true", true),
        ("b8_d_loop", "struct L { label: String?, n: usize }\nstruct S { loops: List[L], cur: String?, k: usize }\nfn see(s: str) -> usize { s.len() }\nfn wipe(mut s: S) { s.cur = None }\nfn f(mut s: S, w: str) -> usize { var r = 0; for i in 0..3 { if s.cur is Some(n) && n == w { r += 1 }; s.k += 1 }; r }\nfn main() {}\n", "true", true),
        ("b8_d_loop_bad", "struct L { label: String?, n: usize }\nstruct S { loops: List[L], cur: String?, k: usize }\nfn see(s: str) -> usize { s.len() }\nfn wipe(mut s: S) { s.cur = None }\nfn f(mut s: S, w: str) -> usize { var r = 0; for i in 0..3 { if s.cur is Some(n) && n == w { wipe(mut s); r += see(n) } }; r }\nfn main() {}\n", "false", false),
        ("b8_d_match_guard", "struct L { label: String?, n: usize }\nstruct S { loops: List[L], cur: String?, k: usize }\nfn see(s: str) -> usize { s.len() }\nfn wipe(mut s: S) { s.cur = None }\nfn f(mut s: S, w: str, c: usize) -> usize { match c { 0 if s.cur is Some(n) && n == w => 1, _ => 0 } }\nfn main() {}\n", "refused", true),
        ("b8_d_mut_self", "struct L { label: String?, n: usize }\nstruct S { loops: List[L], cur: String?, k: usize }\nfn see(s: str) -> usize { s.len() }\nfn wipe(mut s: S) { s.cur = None }\nimpl S { fn g(mut self, w: str) -> bool { if self.cur is Some(n) && n == w { self.k = 1; return true }; false } }\nfn main() {}\n", "true", true),
        ("b8_d_mut_self_bad", "struct L { label: String?, n: usize }\nstruct S { loops: List[L], cur: String?, k: usize }\nfn see(s: str) -> usize { s.len() }\nfn wipe(mut s: S) { s.cur = None }\nimpl S { fn g(mut self, w: str) -> usize { if self.cur is Some(n) && n == w { self.cur = None; return see(n) }; 0 } }\nfn main() {}\n", "false", false),
        ("b8_d_nested", "struct L { label: String?, n: usize }\nstruct S { loops: List[L], cur: String?, k: usize }\nfn see(s: str) -> usize { s.len() }\nfn wipe(mut s: S) { s.cur = None }\nfn f(mut s: S, w: str) -> usize { if s.cur is Some(n) && n == w { if s.cur is Some(m) && m == w { see(m) + see(n) } else { 0 } } else { 0 } }\nfn main() {}\n", "true", true),
        ("b8_d_ret_bad", "struct L { label: String?, n: usize }\nstruct S { loops: List[L], cur: String?, k: usize }\nfn see(s: str) -> usize { s.len() }\nfn wipe(mut s: S) { s.cur = None }\nfn f(mut s: S, w: str) -> str { if s.cur is Some(n) && n == w { return n }; \"\" }\nfn main() {}\n", "refused", true),
        ("b8_d_return", "struct L { label: String?, n: usize }\nstruct S { loops: List[L], cur: String?, k: usize }\nfn see(s: str) -> usize { s.len() }\nfn wipe(mut s: S) { s.cur = None }\nfn f(mut s: S, w: str) -> usize { if s.cur is Some(n) && n == w { return see(n) }; s.cur = None; 0 }\nfn main() {}\n", "true", true),
        ("b8_d_take_mut", "struct L { label: String?, n: usize }\nstruct S { loops: List[L], cur: String?, k: usize }\nfn see(s: str) -> usize { s.len() }\nfn wipe(mut s: S) { s.cur = None }\nfn f(mut s: S, w: str) -> usize { if s.cur is Some(n) && n == w { const x = see(n); s.k = x; x } else { 0 } }\nfn main() {}\n", "true", true),
        ("b8_d_value", "struct L { label: String?, n: usize }\nstruct S { loops: List[L], cur: String?, k: usize }\nfn see(s: str) -> usize { s.len() }\nfn wipe(mut s: S) { s.cur = None }\nfn f(mut s: S, w: str) -> usize { const b = s.cur is Some(n) && n == w; s.cur = None; if b { 1 } else { 0 } }\nfn main() {}\n", "true", true),
        ("b8_d_while", "struct L { label: String?, n: usize }\nstruct S { loops: List[L], cur: String?, k: usize }\nfn see(s: str) -> usize { s.len() }\nfn wipe(mut s: S) { s.cur = None }\nfn f(mut s: S, w: str) -> usize { var r = 0; while s.cur is Some(n) && n == w { s.cur = None; r += 1 }; r }\nfn main() {}\n", "refused", true),
        ("b8_d_wipe_call", "struct L { label: String?, n: usize }\nstruct S { loops: List[L], cur: String?, k: usize }\nfn see(s: str) -> usize { s.len() }\nfn wipe(mut s: S) { s.cur = None }\nfn f(mut s: S, w: str) -> usize { if s.cur is Some(n) && n == w { wipe(mut s); 1 } else { 0 } }\nfn main() {}\n", "false", true),
        ("b8_e_cast", "struct L { label: String?, n: usize }\nstruct S { loops: List[L], cur: String?, k: usize }\nfn see(s: str) -> usize { s.len() }\nfn wipe(mut s: S) { s.cur = None }\nfn f(mut s: S, i: u32, w: str) -> bool { s.loops[i as usize].label is Some(n) && n == w }\nfn main() {}\n", "true", true),
        ("b8_e_cast_bad", "struct L { label: String?, n: usize }\nstruct S { loops: List[L], cur: String?, k: usize }\nfn see(s: str) -> usize { s.len() }\nfn wipe(mut s: S) { s.cur = None }\nfn f(mut s: S, i: u32, w: str) -> usize { if s.loops[i as usize].label is Some(n) && n == w { s.loops.clear(); see(n) } else { 0 } }\nfn main() {}\n", "false", false),
    ] {
        assert_eq!(check_accepts(name, source), checked, "{name}: check");
        assert!(checked || want != "true", "{name}: the graph accepts what the checker rejects");
        assert_eq!(verdict(name, source), want, "{name}");
    }
}

/// A `mut ref` a call returns (`Arena.get_mut`, a graph function) is an
/// exclusive view of the arguments its signature names, as a `ref` is a
/// shared one: the origin may not be read, lent or replaced while the
/// name is used (`b9_m_read_other`, `b9_m_two`, `b9_m_clear`, which the
/// source checkers accept, #217). A list's element is its leaf, so a
/// store through it is consumed into the list. A pattern binding a part
/// of it would alias the leaf with no loan, so it is refused (`b9_x_*`).
/// `check` is the self-hosted checker.
#[test]
fn batch_nine_rules() {
    for (name, source, want, checked) in [
        ("b9_m_after", "struct E { kind: u32, name: String }\nstruct B { exprs: Arena[E], n: u32 }\nfn see(s: str) -> usize { s.len() }\nimpl B { fn put(mut self, e: Id[E], k: u32) { mut ref x = self.exprs.get_mut(e); x.kind = k; self.n = 1 } }\nfn main() {}\n", "true", true),
        ("b9_m_branch", "struct E { kind: u32, name: String }\nstruct B { exprs: Arena[E], n: u32 }\nfn see(s: str) -> usize { s.len() }\nimpl B { fn put(mut self, e: Id[E], c: bool) { if c { mut ref x = self.exprs.get_mut(e); x.kind = 1 }; self.n = 2 } }\nfn main() {}\n", "true", true),
        ("b9_m_call_self", "struct E { kind: u32, name: String }\nstruct B { exprs: Arena[E], n: u32 }\nfn see(s: str) -> usize { s.len() }\nimpl B { fn bump(mut self) { self.n += 1 } fn put(mut self, e: Id[E]) { mut ref x = self.exprs.get_mut(e); self.bump(); x.kind = 1 } }\nfn main() {}\n", "false", true),
        ("b9_m_clear", "struct E { kind: u32, name: String }\nstruct B { exprs: Arena[E], n: u32 }\nfn see(s: str) -> usize { s.len() }\nimpl B { fn put(mut self, e: Id[E]) { mut ref x = self.exprs.get_mut(e); self.exprs = Arena[E].new(); x.kind = 1 } }\nfn main() {}\n", "false", true),
        ("b9_m_get", "struct E { kind: u32, name: String }\nstruct B { exprs: Arena[E], n: u32 }\nfn see(s: str) -> usize { s.len() }\nimpl B { fn take_kind(mut self, e: Id[E]) -> u32 { mut ref x = self.exprs.get_mut(e); const k = x.kind; x.kind = 0; k } }\nfn main() {}\n", "true", true),
        ("b9_m_loop", "struct E { kind: u32, name: String }\nstruct B { exprs: Arena[E], n: u32 }\nfn see(s: str) -> usize { s.len() }\nimpl B { fn put(mut self, es: [Id[E]]) { for e in es { mut ref x = self.exprs.get_mut(e); x.kind += 1 } } }\nfn main() {}\n", "true", true),
        ("b9_m_name_view", "struct E { kind: u32, name: String }\nstruct B { exprs: Arena[E], n: u32 }\nfn see(s: str) -> usize { s.len() }\nimpl B { fn nm(mut self, e: Id[E]) -> usize { mut ref x = self.exprs.get_mut(e); const s = x.name.as_str(); x.kind = 3; see(s) } }\nfn main() {}\n", "refused", true),
        ("b9_m_name_view_bad", "struct E { kind: u32, name: String }\nstruct B { exprs: Arena[E], n: u32 }\nfn see(s: str) -> usize { s.len() }\nimpl B { fn nm(mut self, e: Id[E]) -> usize { mut ref x = self.exprs.get_mut(e); const s = x.name.as_str(); x.name = String.new(); see(s) } }\nfn main() {}\n", "refused", true),
        ("b9_m_overlap", "struct E { kind: u32, name: String }\nstruct B { exprs: Arena[E], n: u32 }\nfn see(s: str) -> usize { s.len() }\nimpl B { fn put(mut self, e: Id[E], k: u32) { mut ref x = self.exprs.get_mut(e); self.n = 1; x.kind = k } }\nfn main() {}\n", "true", true),
        ("b9_m_own", "struct E { kind: u32, name: String }\nstruct B { exprs: Arena[E], n: u32 }\nfn see(s: str) -> usize { s.len() }\nstruct P { a: E, b: E }\nfn pick(mut p: P) -> mut ref E { mut ref x = p.a; x }\nfn f(mut p: P) { mut ref x = pick(mut p); x.kind = 1; p.b.kind = 2 }\nfn main() {}\n", "refused", true),
        ("b9_m_own_bad", "struct E { kind: u32, name: String }\nstruct B { exprs: Arena[E], n: u32 }\nfn see(s: str) -> usize { s.len() }\nstruct P { a: E, b: E }\nfn pick(mut p: P) -> mut ref E { mut ref x = p.a; x }\nfn f(mut p: P) { mut ref x = pick(mut p); p.b.kind = 2; x.kind = 1 }\nfn main() {}\n", "refused", true),
        ("b9_m_read_other", "struct E { kind: u32, name: String }\nstruct B { exprs: Arena[E], n: u32 }\nfn see(s: str) -> usize { s.len() }\nimpl B { fn put(mut self, e: Id[E], f: Id[E]) -> u32 { mut ref x = self.exprs.get_mut(e); const k = self.exprs.get(f).kind; x.kind = k; k } }\nfn main() {}\n", "false", true),
        ("b9_m_rebind", "struct E { kind: u32, name: String }\nstruct B { exprs: Arena[E], n: u32 }\nfn see(s: str) -> usize { s.len() }\nimpl B { fn put(mut self, e: Id[E], f: Id[E]) { mut ref x = self.exprs.get_mut(e); x.kind = 1; x = self.exprs.get_mut(f); x.kind = 2 } }\nfn main() {}\n", "refused", true),
        ("b9_m_replace", "struct E { kind: u32, name: String }\nstruct B { exprs: Arena[E], n: u32 }\nfn see(s: str) -> usize { s.len() }\nimpl B { fn take_name(mut self, e: Id[E]) -> String { mut ref x = self.exprs.get_mut(e); std.mem.replace(mut x.name, String.new()) } }\nfn main() {}\n", "true", true),
        ("b9_m_two", "struct E { kind: u32, name: String }\nstruct B { exprs: Arena[E], n: u32 }\nfn see(s: str) -> usize { s.len() }\nimpl B { fn put(mut self, e: Id[E], f: Id[E]) { mut ref x = self.exprs.get_mut(e); mut ref y = self.exprs.get_mut(f); y.kind = 1; x.kind = 2 } }\nfn main() {}\n", "false", true),
        ("b9_m_var", "struct E { kind: u32, name: String }\nstruct B { exprs: Arena[E], n: u32 }\nfn see(s: str) -> usize { s.len() }\nimpl B { fn put(mut self, e: Id[E], f: Id[E]) { var x = self.exprs.get_mut(e); x.kind = 1 } }\nfn main() {}\n", "true", true),
        ("b9_m_write", "struct E { kind: u32, name: String }\nstruct B { exprs: Arena[E], n: u32 }\nfn see(s: str) -> usize { s.len() }\nimpl B { fn put(mut self, e: Id[E], k: u32) { mut ref x = self.exprs.get_mut(e); x.kind = k } }\nfn main() {}\n", "true", true),
        ("b9_n_nested", "enum K { Unit, Num(u64), Text(String) }\nstruct E { kind: K, n: u32 }\nstruct Body { exprs: Arena[E] }\nstruct G { body: Body, x: u32 }\nimpl G {\n    fn take_kind(mut self, e: Id[E]) -> K {\n        mut ref x = self.body.exprs.get_mut(e)\n        std.mem.replace(mut x.kind, K.Unit)\n    }\n    fn put_kind(mut self, e: Id[E], take k: K) {\n        mut ref x = self.body.exprs.get_mut(e)\n        x.kind = k\n    }\n}\nfn main() {}\n", "true", true),
        ("b9_x_copy_ok", "enum K { A(String), N(u32) }\nstruct E2 { k: K, n: u32 }\nstruct H { name: String, n: u32 }\nstruct E { kids: List[String], n: u32 }\nstruct B { ks: Arena[E2], hs: Arena[H], es: Arena[E] }\nfn see(s: str) -> u32 { s.len() as! u32 }\nfn reset(mut k: K) { k = K.N(0) }\nimpl B { fn f(mut self, e: Id[E2]) -> u32 { mut ref x = self.ks.get_mut(e); x.n = 3; x.n } }\nfn main() {}\n", "true", true),
        ("b9_x_for", "enum K { A(String), N(u32) }\nstruct E2 { k: K, n: u32 }\nstruct H { name: String, n: u32 }\nstruct E { kids: List[String], n: u32 }\nstruct B { ks: Arena[E2], hs: Arena[H], es: Arena[E] }\nfn see(s: str) -> u32 { s.len() as! u32 }\nfn reset(mut k: K) { k = K.N(0) }\nimpl B { fn f(mut self, e: Id[E]) -> u32 { var r = 0; mut ref x = self.es.get_mut(e); for k in x.kids { x.kids.clear(); r += see(k.as_str()) }; r } }\nfn main() {}\n", "refused", true),
        ("b9_x_if", "enum K { A(String), N(u32) }\nstruct E2 { k: K, n: u32 }\nstruct H { name: String, n: u32 }\nstruct E { kids: List[String], n: u32 }\nstruct B { ks: Arena[E2], hs: Arena[H], es: Arena[E] }\nfn see(s: str) -> u32 { s.len() as! u32 }\nfn reset(mut k: K) { k = K.N(0) }\nimpl B { fn f(mut self, e: Id[E2]) -> u32 { mut ref x = self.ks.get_mut(e); if x.k is .A(s) { x.k = K.N(1); return see(s.as_str()) }; 0 } }\nfn main() {}\n", "refused", true),
        ("b9_x_index", "enum K { A(String), N(u32) }\nstruct E2 { k: K, n: u32 }\nstruct H { name: String, n: u32 }\nstruct E { kids: List[String], n: u32 }\nstruct B { ks: Arena[E2], hs: Arena[H], es: Arena[E] }\nfn see(s: str) -> u32 { s.len() as! u32 }\nfn reset(mut k: K) { k = K.N(0) }\nimpl B { fn f(mut self, e: Id[E]) -> u32 { mut ref x = self.es.get_mut(e); match x.kids[0] { k => { x.kids.clear(); see(k.as_str()) } } } }\nfn main() {}\n", "refused", true),
        ("b9_x_match", "enum K { A(String), N(u32) }\nstruct E2 { k: K, n: u32 }\nstruct H { name: String, n: u32 }\nstruct E { kids: List[String], n: u32 }\nstruct B { ks: Arena[E2], hs: Arena[H], es: Arena[E] }\nfn see(s: str) -> u32 { s.len() as! u32 }\nfn reset(mut k: K) { k = K.N(0) }\nimpl B { fn f(mut self, e: Id[E2]) -> u32 { mut ref x = self.ks.get_mut(e); match x.k { .A(s) => { x.k = K.N(7); see(s.as_str()) }, .N(n) => 0 } } }\nfn main() {}\n", "refused", true),
        ("b9_x_replace", "enum K { A(String), N(u32) }\nstruct E2 { k: K, n: u32 }\nstruct H { name: String, n: u32 }\nstruct E { kids: List[String], n: u32 }\nstruct B { ks: Arena[E2], hs: Arena[H], es: Arena[E] }\nfn see(s: str) -> u32 { s.len() as! u32 }\nfn reset(mut k: K) { k = K.N(0) }\nimpl B { fn f(mut self, e: Id[E2]) -> u32 { mut ref x = self.ks.get_mut(e); match x.k { .A(s) => { const m = std.mem.replace(mut x.k, K.N(1)); see(s.as_str()) }, .N(n) => 0 } } }\nfn main() {}\n", "refused", true),
        ("b9_x_reset", "enum K { A(String), N(u32) }\nstruct E2 { k: K, n: u32 }\nstruct H { name: String, n: u32 }\nstruct E { kids: List[String], n: u32 }\nstruct B { ks: Arena[E2], hs: Arena[H], es: Arena[E] }\nfn see(s: str) -> u32 { s.len() as! u32 }\nfn reset(mut k: K) { k = K.N(0) }\nimpl B { fn f(mut self, e: Id[E2]) -> u32 { mut ref x = self.ks.get_mut(e); match x.k { .A(s) => { reset(mut x.k); see(s.as_str()) }, .N(n) => 0 } } }\nfn main() {}\n", "refused", true),
        ("b9_x_struct", "enum K { A(String), N(u32) }\nstruct E2 { k: K, n: u32 }\nstruct H { name: String, n: u32 }\nstruct E { kids: List[String], n: u32 }\nstruct B { ks: Arena[E2], hs: Arena[H], es: Arena[E] }\nfn see(s: str) -> u32 { s.len() as! u32 }\nfn reset(mut k: K) { k = K.N(0) }\nimpl B { fn f(mut self, e: Id[H]) -> u32 { mut ref x = self.hs.get_mut(e); match x { H { name, n } => { x.name = String.new(); see(name.as_str()) } } } }\nfn main() {}\n", "refused", true),
        ("b9_x_while", "enum K { A(String), N(u32) }\nstruct E2 { k: K, n: u32 }\nstruct H { name: String, n: u32 }\nstruct E { kids: List[String], n: u32 }\nstruct B { ks: Arena[E2], hs: Arena[H], es: Arena[E] }\nfn see(s: str) -> u32 { s.len() as! u32 }\nfn reset(mut k: K) { k = K.N(0) }\nimpl B { fn f(mut self, e: Id[E2]) -> u32 { var r = 0; var x = self.ks.get_mut(e); while x.k is .A(s) { x.k = K.N(1); r = see(s.as_str()) }; r } }\nfn main() {}\n", "refused", true),
    ] {
        assert_eq!(check_accepts(name, source), checked, "{name}: check");
        assert!(checked || want != "true", "{name}: the graph accepts what the checker rejects");
        assert_eq!(verdict(name, source), want, "{name}");
    }
}

/// A function returning a scoped value (`str?`, `Option[ref T]`, a tuple
/// or `scoped struct` holding views) hands it to its caller: an owned
/// value of the declared shape with a unit placeholder for each view
/// part, checked under frozen origins (GraphHandoff `Hand`). Only values
/// built of text literals are handed yet; a view part of a parameter, a
/// computed part, a `defer` and a signature with no borrowed origin are
/// refused (`b10_r_*`). A caller binds the value as an `is` or `match`
/// scrutinee (`b10_t_*`, batch eleven). `check` is the self-hosted
/// checker.
#[test]
fn batch_ten_rules() {
    for (name, source, want, checked) in [
        ("b10_h_role", "fn role(name: str) -> str? { match name { \"PartialEq\" => Some(\"partial_eq\"), \"Hash\" => Some(\"hash\"), _ => None } }\nfn main() {}\n", "true", true),
        ("b10_h_none", "fn pick(name: str) -> str? { None }\nfn main() {}\n", "true", true),
        ("b10_h_return", "fn pick(name: str, c: bool) -> str? { if c { return Some(\"yes\") }; if name.is_empty() { Some(\"empty\") } else { None } }\nfn main() {}\n", "true", true),
        ("b10_h_tuple", "fn pair(name: str) -> (str, u32)? { if name.is_empty() { Some((\"none\", 0)) } else { None } }\nfn main() {}\n", "true", true),
        ("b10_h_ref_none", "struct T { n: u32 }\nfn find(ts: [T], k: u32) -> Option[ref T] { None }\nfn main() {}\n", "true", true),
        ("b10_h_method", "struct S { n: u32 }\nimpl S { fn name(self) -> str? { if self.n == 0 { None } else { Some(\"some\") } } }\nfn main() {}\n", "true", true),
        ("b10_h_scoped_struct", "scoped struct W { a: str, n: u32 }\nfn mk(s: str) -> W { W { a: \"lit\", n: 3 } }\nfn main() {}\n", "true", true),
        ("b10_h_local", "fn role(name: str) -> str? { const s = name.to_string(); if s.len() > 2 { Some(\"long\") } else { None } }\nfn main() {}\n", "true", true),
        ("b10_r_param", "fn echo(name: str) -> str? { if name.is_empty() { None } else { Some(name) } }\nfn main() {}\n", "refused", true),
        ("b10_r_computed", "fn see(s: str) -> u32 { s.len() as! u32 }\nfn pair(name: str) -> (str, u32)? { Some((\"a\", see(name))) }\nfn main() {}\n", "refused", true),
        ("b10_r_defer", "fn see(s: str) -> usize { s.len() }\nfn role(name: str) -> str? { defer { see(name) }; Some(\"x\") }\nfn main() {}\n", "refused", true),
        ("b10_r_no_origin", "fn role() -> str? { Some(\"x\") }\nfn main() {}\n", "refused", true),
        ("b10_t_caller", "fn role(name: str) -> str? { match name { \"Eq\" => Some(\"eq\"), _ => None } }\nfn has(name: str) -> bool { role(name) is Some(_) }\nfn main() {}\n", "true", true),
        ("b10_t_main_call", "fn role(name: str) -> str? { match name { \"Eq\" => Some(\"eq\"), _ => None } }\nfn main() { if role(\"Eq\") is Some(r) { println(\"{r}\") } }\n", "true", true),
    ] {
        assert_eq!(check_accepts(name, source), checked, "{name}: check");
        assert!(checked || want != "true", "{name}: the graph accepts what the checker rejects");
        assert_eq!(verdict(name, source), want, "{name}");
    }
}

/// A scoped call result bound by its caller as the scrutinee of an `is`
/// test or a `match` (oc_bind, GraphHandoff `BindScoped`): the value is
/// stored to a vacant temporary under a shared grant through the callee's
/// first origin, which locks every origin and pins the temporary until
/// the arms join (`EndChild`). Owned parts are copied out of the
/// temporary; a `str` binding names the grant, and a `ref` part is read
/// through it. A write, `mut` lend or push to any origin while the
/// binding is open is rejected (`b11_f_*`), even after the binding's last
/// use (`b11_c_*`: the source checkers end it there, so the graph is
/// stricter). A test that binds nothing ends the binding before its
/// branch. A `ref` binding whose origin is not a leaf is refused
/// (`b11_r_map_ref`); a jump out of the binding ends it on its edge
/// (batch twelve). `check` is the self-hosted
/// checker.
#[test]
fn batch_eleven_rules() {
    for (name, source, want, checked) in [
        ("b11_t_if", "fn role(name: str) -> str? { match name { \"Eq\" => Some(\"eq\"), _ => None } }\nfn f(mut x: String) -> usize { var n = 0; if role(x.as_str()) is Some(s) { n = s.len() }; x.push_str(\"a\"); n }\nfn main() {}\n", "true", true),
        ("b11_t_match", "fn role(name: str) -> str? { match name { \"Eq\" => Some(\"eq\"), _ => None } }\nfn f(mut x: String) -> usize { const n = match role(x.as_str()) { Some(s) => s.len(), None => 0 }; x.push_str(\"a\"); n }\nfn main() {}\n", "true", true),
        ("b11_t_guard", "fn role(name: str) -> str? { match name { \"Eq\" => Some(\"eq\"), _ => None } }\nfn f(mut x: String) -> usize { const n = match role(x.as_str()) { Some(s) if s.len() > 1 => s.len(), _ => 0 }; x.push_str(\"a\"); n }\nfn main() {}\n", "true", true),
        ("b11_t_test", "fn role(name: str) -> str? { match name { \"Eq\" => Some(\"eq\"), _ => None } }\nfn f(mut x: String) -> bool { const b = role(x.as_str()) is Some(_); x.push_str(\"a\"); b }\nfn main() {}\n", "true", true),
        ("b11_t_test_return", "struct G { m: Map[String, u32] }\nfn f(mut g: G, name: str) -> u32 { if g.m.get(name.to_string()) is Some(_) { g.m.clear(); return 1 }; 0 }\nfn main() {}\n", "true", true),
        ("b11_t_ref", "struct T { n: u32 }\nfn find(ts: [T], k: u32) -> Option[ref T] { None }\nfn f(mut ts: List[T]) -> u32 { var n = 0; if find(ts[..], 3) is Some(t) { n = t.n }; ts.push(T { n: 1 }); n }\nfn main() {}\n", "true", true),
        ("b11_t_ref_fields", "struct T { n: u32, m: u32 }\nfn find(ts: [T], k: u32) -> Option[ref T] { None }\nfn f(mut ts: List[T]) -> u32 { var n = 0; if find(ts[..], 3) is Some(T { n: a, m: b }) { n = a + b }; ts.push(T { n: 1, m: 2 }); n }\nfn main() {}\n", "true", true),
        ("b11_t_ref_variant", "enum E { S(u32), T(u32) }\nstruct G { lang: Map[String, E], n: u32 }\nfn f(mut g: G, role: str) -> u32 {\n    var r = 0\n    if g.lang.get(role.to_string()) is Some(.S(s)) { r = s }\n    g.lang.clear()\n    r\n}\nfn main() {}\n", "true", true),
        ("b11_t_tuple", "fn pair(name: str) -> (str, u32)? { if name.is_empty() { Some((\"none\", 0)) } else { None } }\nfn f(mut x: String) -> u32 { var r = 0; if pair(x.as_str()) is Some((s, n)) { r = n + s.len() as! u32 }; x.push_str(\"a\"); r }\nfn main() {}\n", "true", true),
        ("b11_t_two", "fn pick(a: str, b: str) -> str? { if a.is_empty() { Some(\"x\") } else { None } }\nfn f(mut x: String, mut y: String) -> usize { var n = 0; if pick(x.as_str(), y.as_str()) is Some(s) { n = s.len() }; y.push_str(\"a\"); n }\nfn main() {}\n", "true", true),
        ("b11_t_list_get", "fn f(mut xs: List[u32]) -> u32 { var n = 0; if xs.get(0) is Some(v) { n = v + 0 }; xs.push(1); n }\nfn main() {}\n", "true", true),
        ("b11_t_loop", "fn role(name: str) -> str? { match name { \"Eq\" => Some(\"eq\"), _ => None } }\nfn f(mut xs: List[String]) -> usize { var n = 0; for x in xs { if role(x.as_str()) is Some(s) { n += s.len() } }; xs.clear(); n }\nfn main() {}\n", "true", true),
        ("b11_t_nested", "fn role(name: str) -> str? { match name { \"Eq\" => Some(\"eq\"), _ => None } }\nfn f(mut x: String, mut y: String) -> usize { var n = 0; if role(x.as_str()) is Some(s) { if role(y.as_str()) is Some(t) { n = s.len() + t.len() } }; x.push_str(\"a\"); y.push_str(\"b\"); n }\nfn main() {}\n", "true", true),
        ("b11_t_inner_break", "fn role(name: str) -> str? { match name { \"Eq\" => Some(\"eq\"), _ => None } }\nfn f(mut x: String) -> usize { var n = 0; if role(x.as_str()) is Some(s) { var i = 0; while i < 3 { n += s.len(); i += 1; if n > 5 { break } } }; x.push_str(\"a\"); n }\nfn main() {}\n", "true", true),
        ("b11_f_push", "fn role(name: str) -> str? { match name { \"Eq\" => Some(\"eq\"), _ => None } }\nfn f(mut x: String) -> usize { var n = 0; if role(x.as_str()) is Some(s) { x.push_str(\"a\"); n = s.len() }; n }\nfn main() {}\n", "false", false),
        ("b11_f_mut_lend", "fn role(name: str) -> str? { match name { \"Eq\" => Some(\"eq\"), _ => None } }\nfn bump(mut s: String) { s.push_str(\"z\") }\nfn f(mut x: String) -> usize { var n = 0; if role(x.as_str()) is Some(s) { bump(mut x); n = s.len() }; n }\nfn main() {}\n", "false", false),
        ("b11_f_match", "fn role(name: str) -> str? { match name { \"Eq\" => Some(\"eq\"), _ => None } }\nfn f(mut x: String) -> usize { match role(x.as_str()) { Some(s) => { x.clear(); s.len() }, None => 0 } }\nfn main() {}\n", "false", false),
        ("b11_f_ref", "struct T { n: u32 }\nfn find(ts: [T], k: u32) -> Option[ref T] { None }\nfn f(mut ts: List[T]) -> u32 { var n = 0; if find(ts[..], 3) is Some(t) { ts.push(T { n: 1 }); n = t.n }; n }\nfn main() {}\n", "false", false),
        ("b11_f_two", "fn pick(a: str, b: str) -> str? { if a.is_empty() { Some(\"x\") } else { None } }\nfn f(mut x: String, mut y: String) -> usize { var n = 0; if pick(x.as_str(), y.as_str()) is Some(s) { y.push_str(\"a\"); n = s.len() }; n }\nfn main() {}\n", "false", false),
        ("b11_f_list_get", "fn f(mut xs: List[u32]) -> u32 { var n = 0; if xs.get(0) is Some(v) { xs.push(1); n = v + 0 }; n }\nfn main() {}\n", "false", false),
        ("b11_f_nested", "fn role(name: str) -> str? { match name { \"Eq\" => Some(\"eq\"), _ => None } }\nfn f(mut x: String, mut y: String) -> usize { var n = 0; if role(x.as_str()) is Some(s) { if role(y.as_str()) is Some(t) { x.push_str(\"a\"); n = s.len() + t.len() } }; n }\nfn main() {}\n", "false", false),
        ("b11_c_after_use", "fn role(name: str) -> str? { match name { \"Eq\" => Some(\"eq\"), _ => None } }\nfn f(mut x: String) -> usize { var n = 0; if role(x.as_str()) is Some(s) { n = s.len(); x.push_str(\"a\") }; n }\nfn main() {}\n", "false", true),
        ("b11_r_return", "fn role(name: str) -> str? { match name { \"Eq\" => Some(\"eq\"), _ => None } }\nfn f(mut x: String) -> usize { if role(x.as_str()) is Some(s) { return s.len() }; x.push_str(\"a\"); 0 }\nfn main() {}\n", "true", true),
        ("b11_r_break", "fn role(name: str) -> str? { match name { \"Eq\" => Some(\"eq\"), _ => None } }\nfn f(mut x: String) -> usize { var n = 0; while true { if role(x.as_str()) is Some(s) { n = s.len(); break }; x.push_str(\"a\") }; n }\nfn main() {}\n", "true", true),
        ("b11_r_map_ref", "fn f(mut m: Map[u32, u32]) -> u32 { var n = 0; if m.get(1) is Some(v) { n = v + 0 }; m.insert(2, 3); n }\nfn main() {}\n", "refused", true),
    ] {
        assert_eq!(check_accepts(name, source), checked, "{name}: check");
        assert!(checked || want != "true", "{name}: the graph accepts what the checker rejects");
        assert_eq!(verdict(name, source), want, "{name}");
    }
}

/// A `return`, `?`, `break` or `continue` out of an arm of a scoped
/// binding ends the binding on its edge only (`Op.Exit`: EndChild, then
/// the jump), its value computed first outside the binding; the arms
/// that stay go on under it. A view returned past the binding could be
/// its payload and is refused (`b12_r_*`). `check` is the self-hosted
/// checker.
#[test]
fn batch_twelve_rules() {
    for (name, source, want, checked) in [
        ("b12_t_return_owned", "fn role(name: str) -> str? { match name { \"Eq\" => Some(\"eq\"), _ => None } }\nfn f(mut x: String) -> String { if role(x.as_str()) is Some(s) { return \"a\".to_string() }; x.push_str(\"a\"); \"b\".to_string() }\nfn main() {}\n", "true", true),
        ("b12_t_return_after_write", "fn role(name: str) -> str? { match name { \"Eq\" => Some(\"eq\"), _ => None } }\nfn f(mut x: String) -> usize { var n = 0; if role(x.as_str()) is Some(s) { n = s.len(); return n + 1 }; x.push_str(\"a\"); n }\nfn main() {}\n", "true", true),
        ("b12_t_return_unit", "fn role(name: str) -> str? { match name { \"Eq\" => Some(\"eq\"), _ => None } }\nfn f(mut x: String) { if role(x.as_str()) is Some(s) { if s.len() > 1 { return } }; x.push_str(\"a\") }\nfn main() {}\n", "true", true),
        ("b12_t_break", "fn role(name: str) -> str? { match name { \"Eq\" => Some(\"eq\"), _ => None } }\nfn f(mut x: String) -> usize { var n = 0; var i = 0; while i < 3 { i += 1; match role(x.as_str()) { Some(s) => { n = s.len(); break }, None => {} }; x.push_str(\"a\") }; n }\nfn main() {}\n", "true", true),
        ("b12_t_continue", "fn role(name: str) -> str? { match name { \"Eq\" => Some(\"eq\"), _ => None } }\nfn f(mut xs: List[String]) -> usize { var n = 0; for x in xs { if role(x.as_str()) is Some(s) { if s.len() > 1 { continue }; n += s.len() } }; xs.clear(); n }\nfn main() {}\n", "true", true),
        ("b12_t_try", "fn role(name: str) -> str? { match name { \"Eq\" => Some(\"eq\"), _ => None } }\nfn g(n: usize) -> Result[usize, String] { Ok(n) }\nfn f(mut x: String) -> Result[usize, String] { var n = 0; if role(x.as_str()) is Some(s) { n = g(s.len())? }; x.push_str(\"a\"); Ok(n) }\nfn main() {}\n", "true", true),
        ("b12_t_other_arm", "fn role(name: str) -> str? { match name { \"Eq\" => Some(\"eq\"), _ => None } }\nfn f(mut x: String) -> usize { match role(x.as_str()) { Some(s) => return s.len(), None => {} }; x.push_str(\"a\"); 0 }\nfn main() {}\n", "true", true),
        ("b12_t_nested", "fn role(name: str) -> str? { match name { \"Eq\" => Some(\"eq\"), _ => None } }\nfn f(mut x: String, mut y: String) -> usize { if role(x.as_str()) is Some(s) { if role(y.as_str()) is Some(t) { return s.len() + t.len() } }; x.push_str(\"a\"); y.push_str(\"b\"); 0 }\nfn main() {}\n", "true", true),
        ("b12_f_write_before", "fn role(name: str) -> str? { match name { \"Eq\" => Some(\"eq\"), _ => None } }\nfn f(mut x: String) -> usize { if role(x.as_str()) is Some(s) { x.push_str(\"a\"); const n = s.len(); return n }; 0 }\nfn main() {}\n", "false", false),
        ("b12_r_payload", "fn role(name: str) -> str? { match name { \"Eq\" => Some(\"eq\"), _ => None } }\nfn f(x: String) -> str { if role(x.as_str()) is Some(s) { return s }; \"z\" }\nfn main() {}\n", "refused", true),
    ] {
        assert_eq!(check_accepts(name, source), checked, "{name}: check");
        assert!(checked || want != "true", "{name}: the graph accepts what the checker rejects");
        assert_eq!(verdict(name, source), want, "{name}");
    }
}

/// A scoped binding's `match` or `if .. is` whose arms include one that
/// binds nothing ends the binding in every arm: at the start of an arm
/// that binds nothing, else at the arm's end, so a payload-free arm may
/// write the origin. An arm that binds still holds the grant to its end
/// (`c` rows: the self-hosted check accepts a write after the payload's
/// last use, which oc does not yet end the grant before).
#[test]
fn batch_thirteen_rules() {
    for (name, source, want, checked) in [
        ("b13_t_free_arm", "fn role(name: str) -> str? { match name { \"Eq\" => Some(\"eq\"), _ => None } }\nfn f(mut x: String) -> usize { match role(x.as_str()) { Some(s) => s.len(), None => { x.push_str(\"a\"); 0 } } }\nfn main() {}\n", "true", true),
        ("b13_t_both_free", "fn role(name: str) -> str? { match name { \"Eq\" => Some(\"eq\"), _ => None } }\nfn f(mut x: String) -> usize { match role(x.as_str()) { Some(_) => { x.push_str(\"a\"); 1 }, None => { x.push_str(\"b\"); 0 } } }\nfn main() {}\n", "true", true),
        ("b13_c_after_use", "fn role(name: str) -> str? { match name { \"Eq\" => Some(\"eq\"), _ => None } }\nfn f(mut x: String) -> usize { match role(x.as_str()) { Some(s) => { const n = s.len(); x.push_str(\"a\"); n }, None => 0 } }\nfn main() {}\n", "false", true),
        ("b13_f_write_before", "fn role(name: str) -> str? { match name { \"Eq\" => Some(\"eq\"), _ => None } }\nfn f(mut x: String) -> usize { match role(x.as_str()) { Some(s) => { x.push_str(\"a\"); s.len() }, None => { x.push_str(\"b\"); 0 } } }\nfn main() {}\n", "false", false),
        ("b13_f_ref_alias", "struct T { n: u32 }\nfn find(ts: [T], k: u32) -> Option[ref T] { None }\nfn f(mut ts: List[T]) -> u32 { match find(ts[..], 3) { Some(t) => { ts.push(T { n: 1 }); t.n }, None => { ts.push(T { n: 2 }); 0 } } }\nfn main() {}\n", "false", false),
        ("b13_t_ref_free_arm", "struct T { n: u32 }\nfn find(ts: [T], k: u32) -> Option[ref T] { None }\nfn f(mut ts: List[T]) -> u32 { match find(ts[..], 3) { Some(t) => t.n, None => { ts.push(T { n: 2 }); 0 } } }\nfn main() {}\n", "true", true),
        ("b13_t_cstr_lit", "enum E { Fn(u32), Other(u32) }\nstruct G { lang: Map[String, E], n: u32 }\nfn unported(mut g: G) { g.n += 1 }\nfn f(mut g: G, role: str) -> u32 {\n    const k = match g.lang.get(role.to_string()) {\n        Some(.Fn(f)) => f,\n        _ => {\n            unported(mut g)\n            return 0\n        },\n    }\n    g.lang.clear()\n    k\n}\nfn main() {}\n", "true", true),
        ("b13_c_struct_field", "fn denial(name: str) -> str? { match name { \"Eq\" => Some(\"eq\"), _ => None } }\nstruct C { errs: List[String], name: String }\nfn error(mut c: C, take msg: String) { c.errs.push(take msg) }\nfn f(mut c: C) -> bool {\n    match denial(c.name.as_str()) {\n        Some(reason) => {\n            error(mut c, \"no: {reason}\")\n            false\n        },\n        None => true,\n    }\n}\nfn main() {}\n", "false", true),
        ("b13_t_nested", "fn role(name: str) -> str? { match name { \"Eq\" => Some(\"eq\"), _ => None } }\nfn f(mut x: String, mut y: String) -> usize { match role(x.as_str()) { Some(s) => { match role(y.as_str()) { Some(t) => t.len() + s.len(), None => { y.push_str(\"b\"); s.len() } } }, None => { x.push_str(\"a\"); 0 } } }\nfn main() {}\n", "true", true),
        ("b13_c_nested_outer", "fn role(name: str) -> str? { match name { \"Eq\" => Some(\"eq\"), _ => None } }\nfn f(mut x: String, mut y: String) -> usize { match role(x.as_str()) { Some(s) => { match role(y.as_str()) { Some(t) => { x.push_str(\"a\"); t.len() }, None => s.len() } }, None => 0 } }\nfn main() {}\n", "false", true),
        ("b13_t_if_else", "fn role(name: str) -> str? { match name { \"Eq\" => Some(\"eq\"), _ => None } }\nfn f(mut x: String) -> usize { var n = 0; if role(x.as_str()) is Some(s) { n = s.len() } else { x.push_str(\"a\") }; n }\nfn main() {}\n", "true", true),
        ("b13_t_free_return", "fn role(name: str) -> str? { match name { \"Eq\" => Some(\"eq\"), _ => None } }\nfn f(mut x: String) -> usize { match role(x.as_str()) { Some(s) => s.len(), None => { x.push_str(\"a\"); return 0 } } }\nfn main() {}\n", "true", true),
    ] {
        assert_eq!(check_accepts(name, source), checked, "{name}: check");
        assert!(checked || want != "true", "{name}: the graph accepts what the checker rejects");
        assert_eq!(verdict(name, source), want, "{name}");
    }
}

/// A slice of a `str` part reached through a parameter's grant (a field
/// of a borrowed scoped parameter or receiver) is a view of that leaf, as
/// a slice of a `String` part is. A slice of a `mut` parameter's `str`
/// with computed bounds, a returned slice and a write of the `str` field
/// stay refused (`r` rows), as for `String`.
#[test]
fn batch_fourteen_rules() {
    for (name, source, want, checked) in [
        ("b14_t_to_string", "scoped struct L { src: str, pos: usize }\nfn rest(l: L) -> String { l.src[0..l.pos].to_string() }\nfn main() {}\n", "true", true),
        ("b14_t_named", "scoped struct L { src: str, pos: usize }\nfn f(l: L) -> usize { const a = l.src[1..l.pos]; a.len() }\nfn main() {}\n", "true", true),
        ("b14_t_arg", "scoped struct L { src: str, pos: usize }\nfn n(s: str) -> usize { s.len() }\nfn f(l: L) -> usize { n(l.src[l.pos..]) }\nfn main() {}\n", "true", true),
        ("b14_t_mut_bound", "scoped struct L { src: str, pos: usize }\nfn f(mut l: L) -> usize { const a = l.src[0..l.pos]; l.pos += 1; a.len() }\nfn main() {}\n", "true", true),
        ("b14_t_mut_literal", "scoped struct L { src: str, pos: usize }\nfn f(mut l: L) -> usize { const a = l.src[0..2]; l.pos += 1; a.len() }\nfn main() {}\n", "true", true),
        ("b14_t_receiver", "scoped struct L { src: str, pos: usize }\nimpl L { fn rest(self) -> bool { self.src[self.pos..].starts_with(\"ab\") } }\nfn main() {}\n", "true", true),
        ("b14_t_mut_receiver", "scoped struct L { src: str, pos: usize }\nimpl L { fn word(mut self) -> String { const start = self.pos; self.pos += 2; self.src[start..self.pos].to_string() } }\nfn main() {}\n", "true", true),
        ("b14_t_compare", "scoped struct L { src: str, pos: usize }\nfn f(l: L) -> bool { l.src[0..2] == \"ab\" }\nfn main() {}\n", "true", true),
        ("b14_r_returned", "scoped struct L { src: str, pos: usize }\nfn f(l: L) -> str { l.src[0..l.pos] }\nfn main() {}\n", "refused", true),
        ("b14_r_write_src", "scoped struct L { src: str, pos: usize }\nfn f(mut l: L) -> usize { const a = l.src[0..l.pos]; l.src = \"x\"; a.len() }\nfn main() {}\n", "refused", true),
        ("b14_t_local", "fn f(n: usize) -> usize { const s = \"abcdef\"; const a = s[0..n]; a.len() }\nfn main() {}\n", "true", true),
    ] {
        assert_eq!(check_accepts(name, source), checked, "{name}: check");
        assert!(checked || want != "true", "{name}: the graph accepts what the checker rejects");
        assert_eq!(verdict(name, source), want, "{name}");
    }
}

/// A name bound directly to a `ref(static) str` field (of a variant or a
/// struct) is static text, as E0611 keeps every value such a field holds
/// static: it takes nothing from the scrutinee, so it may be compared,
/// formatted, lent, matched against text, stored in another static field
/// and used after the scrutinee is reassigned. A fixed name that views
/// only static text (`if d { "a" } else { "b" }`) is stored into a
/// static field as a text literal is. An alternative binding the name to
/// a `str` that is not static, a scoped `Option[ref K]` scrutinee and a
/// parameter's `str` stored into a static field (E0611) stay refused.
#[test]
fn batch_fifteen_rules() {
    for (name, source, want, checked) in [
        ("b15_t_repro", "enum K { Named(ref(static) str, i32), Other }\nfn f(k: K) -> i32 { match k { .Named(name, n) => n, .Other => 1 } }\nfn main() {}\n", "true", true),
        ("b15_t_compare", "enum K { Named(ref(static) str, i32), Other }\nfn f(k: K) -> bool { match k { .Named(name, _) => name == \"x\", .Other => false } }\nfn main() {}\n", "true", true),
        ("b15_t_format", "enum K { Named(ref(static) str, i32), Other }\nfn f(k: K) -> String { match k { .Named(name, n) => \"{name}:{n}\", .Other => \"\".to_string() } }\nfn main() {}\n", "true", true),
        ("b15_t_str_arg", "enum K { Named(ref(static) str, i32), Other }\nfn n(s: str) -> usize { s.len() }\nfn f(k: K) -> usize { match k { .Named(name, _) => n(name), .Other => 0 } }\nfn main() {}\n", "true", true),
        ("b15_t_len", "enum K { Named(ref(static) str, i32), Other }\nfn f(k: K) -> usize { match k { .Named(name, _) => name.len(), .Other => 0 } }\nfn main() {}\n", "true", true),
        ("b15_t_text_match", "enum K { Named(ref(static) str, i32), Other }\nfn f(k: K) -> i32 { match k { .Named(name, _) => match name { \"x\" => 1, _ => 2 }, .Other => 0 } }\nfn main() {}\n", "true", true),
        ("b15_t_rebuild", "enum K { Named(ref(static) str, i32), Other }\nenum J { Tag(ref(static) str), None }\nfn f(k: K) -> J { match k { .Named(name, _) => J.Tag(name), .Other => J.None } }\nfn main() {}\n", "true", true),
        ("b15_t_struct_bind", "struct M { name: ref(static) str, n: i32 }\nfn f(m: M) -> bool { match m { M { name, n } => name == \"a\" && n == 1 } }\nfn main() {}\n", "true", true),
        ("b15_t_clear_scrutinee", "enum K { Named(ref(static) str, i32), Other }\nfn f(mut k: K) -> usize { const n = match k { .Named(name, _) => name, .Other => \"\" }; k = K.Other; n.len() }\nfn main() {}\n", "true", true),
        ("b15_t_if_static_field", "struct M { name: ref(static) str, n: i32 }\nfn f(d: bool) -> M { const msg = if d { \"a\" } else { \"b\" }; M { name: msg, n: 1 } }\nfn main() {}\n", "true", true),
        ("b15_t_if_static_variant", "enum K { Named(ref(static) str, i32), Other }\nfn f(d: bool) -> K { const msg = if d { \"a\" } else { \"b\" }; K.Named(msg, 1) }\nfn main() {}\n", "true", true),
        ("b15_t_two_arms_owned", "enum E { A(ref(static) str), B(String) }\nfn f(e: E) -> usize { match e { .A(s) => s.len(), .B(t) => t.len() } }\nfn main() {}\n", "true", true),
        ("b15_r_list_get", "enum K { Named(ref(static) str, i32), Other }\nfn f(ks: List[K]) -> usize { match ks.get(0) { Some(.Named(name, _)) => name.len(), _ => 0 } }\nfn main() {}\n", "refused", true),
        ("b15_r_or_mixed", "scoped enum E { A(ref(static) str), B(str) }\nfn f(e: E) -> usize { match e { .A(s) | .B(s) => s.len() } }\nfn main() {}\n", "refused", true),
        ("b15_r_ref_option", "enum K { Named(ref(static) str, i32), Other }\nfn f(o: Option[ref K]) -> usize { match o { Some(.Named(name, _)) => name.len(), _ => 0 } }\nfn main() {}\n", "refused", true),
        ("b15_r_param_field", "struct M { name: ref(static) str, n: i32 }\nfn f(s: str) -> M { M { name: s, n: 1 } }\nfn main() {}\n", "refused", false),
        ("b15_f_guard_move", "struct M { name: ref(static) str, s: String }\nfn eat(take m: M) -> bool { false }\nfn f(take m: M) -> usize { match m { M { name: _, s: _ } if eat(take m) => 0, M { name, s: _ } => name.len() } }\nfn main() {}\n", "false", true),
        ("b15_f_guard_move_nested", "struct M { name: ref(static) str }\nstruct O { m: M, n: i32 }\nfn eat(take o: O) -> bool { false }\nfn f(take o: O) -> usize { match o { O { m: _, n: _ } if eat(take o) => 0, O { m: M { name }, n: _ } => name.len() } }\nfn main() {}\n", "false", true),
        ("b15_t_struct_static", "struct M { name: ref(static) str, s: String }\nfn f(m: M) -> usize { match m { M { name, s: _ } => name.len() } }\nfn main() {}\n", "true", true),
    ] {
        assert_eq!(check_accepts(name, source), checked, "{name}: check");
        assert!(checked || want != "true", "{name}: the graph accepts what the checker rejects");
        assert_eq!(verdict(name, source), want, "{name}");
    }
}

/// A library instance that runs the program's code (`ne` of a program's
/// `eq`, `List[K].contains`, `[K]` equality, `List[K].clone`) is a graph
/// function of the MIR pilot, built and checked as the program's are,
/// instead of a call outside the graph (oc_emit.oc_included). A write to
/// a list while a view of it is compared by `!=` is rejected. `List.eq`
/// and `List.clone` read the list's private `len` field, a place the
/// graph's list shape lacks, so their programs are rejected for now.
#[test]
fn batch_sixteen_rules() {
    for (name, source, want, checked) in [
        ("b16_t_differ", "enum K { A, B(i64) }\nimpl PartialEq for K {\n    fn eq(self, other: K) -> bool {\n        match self {\n            .A => other is .A,\n            .B(x) => match other {\n                .B(y) => x == y,\n                _ => false,\n            },\n        }\n    }\n}\nfn differ(a: K, b: K) -> bool { a != b }\nfn main() { const _ = { differ(K.A, K.B(1)) }; }\n", "true", true),
        ("b16_t_contains", "enum K { A, B(i64) }\nimpl PartialEq for K {\n    fn eq(self, other: K) -> bool {\n        match self {\n            .A => other is .A,\n            .B(x) => match other {\n                .B(y) => x == y,\n                _ => false,\n            },\n        }\n    }\n}\nfn has(xs: List[K], k: K) -> bool { xs.contains(k) }\nfn main() { const _ = { var xs = List[K].new(); xs.push(K.B(2)); has(xs, K.B(2)) }; }\n", "true", true),
        ("b16_f_list_eq_std_field", "enum K { A, B(i64) }\nimpl PartialEq for K {\n    fn eq(self, other: K) -> bool {\n        match self {\n            .A => other is .A,\n            .B(x) => match other {\n                .B(y) => x == y,\n                _ => false,\n            },\n        }\n    }\n}\nfn same(a: List[K], b: List[K]) -> bool { a == b }\nfn main() { const _ = { same(List[K].new(), List[K].new()) }; }\n", "false", true),
        ("b16_t_slice_eq", "enum K { A, B(i64) }\nimpl PartialEq for K {\n    fn eq(self, other: K) -> bool {\n        match self {\n            .A => other is .A,\n            .B(x) => match other {\n                .B(y) => x == y,\n                _ => false,\n            },\n        }\n    }\n}\nfn same(a: [K], b: [K]) -> bool { a == b }\nfn main() { const _ = { var xs = List[K].new(); xs.push(K.A); same(xs[..], xs[..]) }; }\n", "true", true),
        ("b16_f_list_clone_std_field", "enum K { A, B(i64) }\nimpl PartialEq for K {\n    fn eq(self, other: K) -> bool {\n        match self {\n            .A => other is .A,\n            .B(x) => match other {\n                .B(y) => x == y,\n                _ => false,\n            },\n        }\n    }\n}\nimpl Clone for K {\n    fn clone(self) -> K {\n        match self {\n            .A => K.A,\n            .B(x) => K.B(x),\n        }\n    }\n}\nfn dup(xs: List[K]) -> List[K] { xs.clone() }\nfn main() { const _ = { var xs = List[K].new(); xs.push(K.A); dup(xs).len() == 1 }; }\n", "false", true),
        ("b16_t_view_ne", "enum K { A, B(i64) }\nimpl PartialEq for K {\n    fn eq(self, other: K) -> bool {\n        match self {\n            .A => other is .A,\n            .B(x) => match other {\n                .B(y) => x == y,\n                _ => false,\n            },\n        }\n    }\n}\nfn f(xs: List[K]) -> bool { ref v = xs[0]; v != K.A }\nfn main() {}\n", "true", true),
        ("b16_t_contains_then_push", "enum K { A, B(i64) }\nimpl PartialEq for K {\n    fn eq(self, other: K) -> bool {\n        match self {\n            .A => other is .A,\n            .B(x) => match other {\n                .B(y) => x == y,\n                _ => false,\n            },\n        }\n    }\n}\nfn f(take ys: List[K], take k: K) -> bool { var xs = take ys; ref v = xs[0]; const r = xs.contains(v); xs.push(take k); r }\nfn main() {}\n", "true", true),
        ("b16_f_ne_after_push", "enum K { A, B(i64) }\nimpl PartialEq for K {\n    fn eq(self, other: K) -> bool {\n        match self {\n            .A => other is .A,\n            .B(x) => match other {\n                .B(y) => x == y,\n                _ => false,\n            },\n        }\n    }\n}\nfn f(take ys: List[K]) -> bool { var xs = take ys; ref v = xs[0]; xs.push(K.A); v != K.A }\nfn main() {}\n", "false", false),
    ] {
        assert_eq!(check_accepts(name, source), checked, "{name}: check");
        assert!(checked || want != "true", "{name}: the graph accepts what the checker rejects");
        assert_eq!(verdict(name, source), want, "{name}");
    }
}

/// A choice among text literals passed as an argument or receiver is
/// static text: its condition, scrutinee and guards run through the
/// ordinary branch lowering and its value is left out of the graph. A
/// `ref(static) str` field argument is static too, but is read where it
/// is, so a moved owner is still caught. `check` is the self-hosted
/// checker.
#[test]
fn batch_seventeen_rules() {
    for (name, source, want, checked) in [
        ("b17_t_if_sep", "fn sep(i: usize, mut out: String) { out.push_str(if i > 0 { \", \" } else { \"\" }) }\nfn main() {}\n", "true", true),
        ("b17_t_match_receiver", "enum F { Fst, Snd }\nfn name(f: F) -> String { (match f { .Fst => \".0\", .Snd => \".1\" }).to_string() }\nfn main() {}\n", "true", true),
        ("b17_t_match_push", "enum F { Fst, Snd }\nfn put(f: F, mut out: String) { out.push_str(match f { .Fst => \".0\", .Snd => \".1\" }) }\nfn main() {}\n", "true", true),
        ("b17_t_match_guard", "fn f(n: i64, mut out: String) { out.push_str(match n { x if x > 3 => \"big\", 0 => \"zero\", _ => \"small\" }) }\nfn main() {}\n", "true", true),
        ("b17_t_choice_to_fn", "fn emit(s: str) -> usize { s.len() }\nfn f(c: bool) -> usize { emit(if c { \"yes\" } else { \"no\" }) }\nfn main() {}\n", "true", true),
        ("b17_r_non_literal_arm", "fn pick(c: bool, s: str, mut out: String) { out.push_str(if c { \"a\" } else { s }) }\nfn main() {}\n", "refused", true),
        ("b17_t_cond_reads_then_push", "fn f(take ys: List[i64], mut out: String) { var xs = take ys; out.push_str(if xs.len() > 0 { \"x\" } else { \"y\" }); xs.push(1) }\nfn main() {}\n", "true", true),
        ("b17_f_cond_moves", "fn eat(take s: String) -> bool { true }\nfn f(take s: String, mut out: String) -> usize { out.push_str(if eat(take s) { \"a\" } else { \"b\" }); s.len() }\nfn main() {}\n", "false", false),
        ("b17_t_static_field_eq", "struct M { name: ref(static) str, n: i64 }\nfn is_fill(m: M) -> bool { m.name == \"Fill\" }\nfn main() {}\n", "true", true),
        ("b17_t_static_field_push", "struct M { name: ref(static) str, n: i64 }\nfn f(m: M, mut out: String) { out.push_str(m.name) }\nfn main() {}\n", "true", true),
        ("b17_f_static_field_moved", "struct M { name: ref(static) str, n: i64 }\nfn eat(take m: M) {}\nfn f(take m: M) -> bool { eat(take m); m.name == \"Fill\" }\nfn main() {}\n", "false", false),
        ("b17_t_static_field_then_write", "struct M { name: ref(static) str, n: i64 }\nfn f(mut m: M) -> bool { const r = m.name == \"Fill\"; m.n = 3; r }\nfn main() {}\n", "true", true),
    ] {
        assert_eq!(check_accepts(name, source), checked, "{name}: check");
        assert!(checked || want != "true", "{name}: the graph accepts what the checker rejects");
        assert_eq!(verdict(name, source), want, "{name}");
    }
}

/// An `is` test on the right of `&&` or `||` that binds a borrow is
/// built when nothing in the function writes, lends `mut`, moves or
/// reassigns a place overlapping what it borrows (a `ref` alias or loop
/// element follows to the aliased place): the source checker's wider
/// liveness for such a binding then has no write to conflict with
/// (oc_unwritten). Any such write keeps the refusal.
#[test]
fn batch_eighteen_rules() {
    for (name, source, want, checked) in [
        ("b18_t_ref_elem_right", "enum K { A(String), B }\nstruct T { kind: K, n: usize }\nfn f(ts: List[T], i: usize, ok: bool) -> usize { ref t = ts[i]; if ok && t.kind is .A(s) { return s.len() }; 0 }\nfn main() {}\n", "true", true),
        ("b18_t_ref_owned_elem_right", "enum K { A(String), B }\nstruct T { kind: K, n: usize }\nfn f(take ys: List[T], i: usize, ok: bool) -> usize { var ts = take ys; var n = 0; ref t = ts[i]; if ok && t.kind is .A(s) { n = s.len() }; n }\nfn main() {}\n", "true", true),
        ("b18_t_loop_elem_right", "enum K { A(String), B }\nstruct T { kind: K, n: usize }\nfn f(ts: List[T], c: bool) -> usize { var n = 0; for t in ts { if c && t.kind is .A(s) { n += s.len() } }; n }\nfn main() {}\n", "true", true),
        ("b18_t_mut_self_other_field", "enum K { A(String), B }\nstruct T { kind: K, n: usize }\nimpl T { fn f(mut self, ok: bool) -> usize { var k = 0; if ok && self.kind is .A(s) { k = s.len() }; self.n = k; k } }\nfn main() {}\n", "true", true),
        ("b18_r_scoped_call_right", "enum K { A(String), B }\nstruct T { kind: K, n: usize }\nfn f(xs: List[String], c: bool) -> usize { if c && xs.last() is Some(s) { return s.len() }; 0 }\nfn main() {}\n", "refused", true),
        ("b18_r_loop_write_before", "enum K { A(String), B }\nstruct T { kind: K, n: usize }\nfn f(take k0: K, c: bool) -> usize { var x = take k0; var n = 0; var i = 0; while i < 3 { x = K.B; if c && x is .A(s) { n += s.len() }; i += 1 }; n }\nfn main() {}\n", "refused", false),
        ("b18_r_left_writes_scrutinee", "enum K { A(String), B }\nstruct T { kind: K, n: usize }\nfn bump(mut t: K) -> bool { t = K.B; true }\nfn f(take k0: K) -> usize { var t = take k0; if bump(mut t) && t is .A(s) { return s.len() }; 0 }\nfn main() {}\n", "refused", false),
        ("b18_r_later_write", "enum K { A(String), B }\nstruct T { kind: K, n: usize }\nfn f(take k0: K, c: bool) -> usize { var t = take k0; var n = 0; if c && t is .A(s) { n = s.len() }; t = K.B; n }\nfn main() {}\n", "refused", true),
        ("b18_r_push_aliased_list", "enum K { A(String), B }\nstruct T { kind: K, n: usize }\nfn f(take ys: List[T], i: usize, ok: bool) -> usize { var ts = take ys; var n = 0; ref t = ts[i]; if ok && t.kind is .A(s) { n = s.len() }; ts.push(T { kind: K.B, n: 0 }); n }\nfn main() {}\n", "refused", true),
        ("b18_r_mut_self_same_field", "enum K { A(String), B }\nstruct T { kind: K, n: usize }\nimpl T { fn f(mut self, ok: bool) -> usize { var k = 0; if ok && self.kind is .A(s) { k = s.len() }; self.kind = K.B; k } }\nfn main() {}\n", "refused", true),
        ("b18_r_pattern_root", "enum K { A(String), B }\nstruct T { kind: K, n: usize }\nfn f(c: bool) -> usize {\n    var o: T? = Some(T { kind: K.A(\"x\".to_string()), n: 0 })\n    var n = 0\n    var k = 0\n    while k < 2 {\n        match o {\n            Some(t) => { if c && t.kind is .A(s) { n += s.len() } },\n            None => {},\n        }\n        o = None\n        k += 1\n    }\n    n\n}\nfn main() {}\n", "refused", false),
        ("b18_r_index_field", "enum K { A(String), B }\nstruct T { kind: K, n: usize }\nfn f(c: bool, i: usize, j: usize, mut ts: List[T]) -> usize {\n    var n = 0\n    var k = 0\n    while k < 2 {\n        ts[j].n = 1\n        if c && ts[i].kind is .A(s) { n += s.len() }\n        k += 1\n    }\n    n\n}\nfn main() {}\n", "refused", false),
    ] {
        assert_eq!(check_accepts(name, source), checked, "{name}: check");
        assert!(checked || want != "true", "{name}: the graph accepts what the checker rejects");
        assert_eq!(verdict(name, source), want, "{name}");
    }
}

/// A `Display` value formatted through its graph `fmt` method: an
/// ordinary call lending the held value and a fresh formatter, a scalar
/// standing for the text being built (oc_format.method_call). A later
/// operand lending the value `mut` while it is held is false in the
/// graph, which the source checker accepts.
#[test]
fn batch_nineteen_rules() {
    for (name, source, want, checked) in [
        ("b19_fmt_scalar_field", "struct P { n: i64 }\nimpl Display for P {\n    fn fmt(self, mut f: Formatter) -> Result[(), FmtError] { f.write_str(\"{self.n}\") }\n}\nfn main() { const p = P { n: 3 }; println(\"{p}\") }\n", "true", true),
        ("b19_fmt_string_field", "struct P { name: String }\nimpl Display for P {\n    fn fmt(self, mut f: Formatter) -> Result[(), FmtError] { f.write_str(\"<{self.name}>\") }\n}\nfn main() { const p = P { name: \"a\".to_string() }; const s = \"{p}!\"; println(s) }\n", "true", true),
        ("b19_fmt_elem_then_push", "struct P { n: i64 }\nimpl Display for P {\n    fn fmt(self, mut f: Formatter) -> Result[(), FmtError] { f.write_str(\"{self.n}\") }\n}\nfn main() { var xs = List[P].new(); xs.push(P { n: 1 }); const s = \"{xs[0]}\"; xs.push(P { n: 2 }); println(s) }\n", "true", true),
        ("b19_fmt_calls_graph_fn", "struct P { name: String }\nfn label(p: P) -> usize { p.name.len() }\nimpl Display for P {\n    fn fmt(self, mut f: Formatter) -> Result[(), FmtError] { const k = label(self); f.write_str(\"{k}\") }\n}\nfn main() { const p = P { name: \"ab\".to_string() }; println(\"{p}\") }\n", "true", true),
        ("b19_fmt_loop_binding", "struct P { name: String }\nimpl Display for P {\n    fn fmt(self, mut f: Formatter) -> Result[(), FmtError] { f.write_str(\"<{self.name}>\") }\n}\nfn main() { var xs = List[P].new(); xs.push(P { name: \"a\".to_string() }); for x in xs { const s = \"{x}\"; println(s) }; xs.push(P { name: \"b\".to_string() }) }\n", "true", true),
        ("b19_r_fmt_then_mut_lend", "struct P { name: String }\nimpl Display for P {\n    fn fmt(self, mut f: Formatter) -> Result[(), FmtError] { f.write_str(\"<{self.name}>\") }\n}\nfn poke(mut q: P) -> usize { q.name = \"z\".to_string(); 1 }\nfn main() { var p = P { name: \"a\".to_string() }; const s = \"{p}{poke(mut p)}\"; println(s) }\n", "false", true),
        ("b19_f_fmt_then_take", "struct P { name: String }\nimpl Display for P { fn fmt(self, mut f: Formatter) -> Result[(), FmtError] { f.write_str(\"<{self.name}>\") } }\nfn eat(take p: P) -> usize { p.name.len() }\nfn f(take p: P) -> String { \"{p}{eat(take p)}\" }\nfn main() { println(f(P { name: \"abcdefghijklmnopqrstuvwxyz\".to_string() })) }\n", "false", true),
        ("b19_f_elem_fmt_then_take", "struct P { name: String }\nimpl Display for P { fn fmt(self, mut f: Formatter) -> Result[(), FmtError] { f.write_str(\"<{self.name}>\") } }\nfn eatl(take xs: List[P]) -> usize { xs.len() }\nfn f(take xs: List[P]) -> String { \"{xs[0]}{eatl(take xs)}\" }\nfn main() { var xs = List[P].new(); xs.push(P { name: \"abcdefghijklmnopqrstuvwxyz\".to_string() }); println(f(take xs)) }\n", "false", true),
    ] {
        assert_eq!(check_accepts(name, source), checked, "{name}: check");
        assert!(checked || want != "true", "{name}: the graph accepts what the checker rejects");
        assert_eq!(verdict(name, source), want, "{name}");
    }
}

/// Raw pointers are unchecked integer leaves (og_types): `as_ptr()` and
/// `std.ptr.addr_of` use their place shared, `addr_of_mut` uses it `mut`,
/// and the pointer then flows as an integer, so a pointer outliving its
/// owner is accepted (only dereferencing it, which is `unsafe`, is
/// refused). Taking `addr_of_mut` of a place lent to an earlier argument
/// is false in the graph, which the source checker accepts.
#[test]
fn batch_twenty_rules() {
    for (name, source, want, checked) in [
        ("b20_t_as_ptr_then_push", "fn main() { var s = \"ab\".to_string(); const p = s.as_ptr(); s.push_str(\"c\"); const z = p.is_null(); println(\"{s} {z}\") }\n", "true", true),
        ("b20_t_addr_of_mut_then_read", "fn main() { var x = 1; const p = std.ptr.addr_of_mut(mut x); const z = p.is_null(); println(\"{x} {z}\") }\n", "true", true),
        ("b20_f_addr_of_shared", "fn both(a: List[u8], p: *List[u8]) -> usize { a.len() }\nfn main() { var xs = List[u8].new(); const n = both(xs, std.ptr.addr_of(xs)); println(\"{n}\") }\n", "false", true),
        ("b20_t_ptr_after_move", "fn eat(take s: String) -> usize { s.len() }\nfn main() { var s = \"ab\".to_string(); const p = s.as_ptr(); const n = eat(take s); const z = p.is_null(); println(\"{n} {z}\") }\n", "true", true),
        ("b20_f_addr_of_mut_under_shared_arg", "fn both(a: List[u8], p: *mut List[u8]) -> usize { a.len() }\nfn main() { var xs = List[u8].new(); const n = both(xs, std.ptr.addr_of_mut(mut xs)); println(\"{n}\") }\n", "false", true),
        ("b20_r_addr_of_mut_under_view", "fn main() { var s = \"ab\".to_string(); const v = s.as_str(); const p = std.ptr.addr_of_mut(mut s); const z = p.is_null(); println(\"{v} {z}\") }\n", "false", false),
        ("b20_f_addr_of_under_view", "fn main() {\n    var s = \"ab\".to_string()\n    const v = s.as_str()\n    const p = std.ptr.addr_of(s)\n    println(\"{v} {p.is_null()}\")\n}\n", "false", false),
    ] {
        assert_eq!(check_accepts(name, source), checked, "{name}: check");
        assert!(checked || want != "true", "{name}: the graph accepts what the checker rejects");
        assert_eq!(verdict(name, source), want, "{name}");
    }
}

/// A conversion between integers, floats, characters and `bool` reads a
/// copy scalar into a fresh integer leaf, and an integer's or float's
/// `to_string` is a built-in returning an owned `String` (oc_build
/// scalar, oc_args known_builtin). A float literal is a scalar literal.
#[test]
fn batch_twentyone_rules() {
    for (name, source, want, checked) in [
        ("b21_t_int_as_f64_param", "fn half(x: i64) -> f64 { const y = x as! f64; y }\nfn main() { const h = half(3); println(\"{h}\") }\n", "true", true),
        ("b21_t_char_as_u32", "fn code(c: char) -> u32 { c as u32 }\nfn main() { const n = code('a'); println(\"{n}\") }\n", "true", true),
        ("b21_t_float_as_int", "fn whole(f: f64) -> i64 { const n = f as! i64; n }\nfn main() { const k = 5; const n = whole(k as! f64); println(\"{n}\") }\n", "true", true),
        ("b21_t_elem_as_f64_then_push", "fn main() { var xs = List[i64].new(); xs.push(1); const f = xs[0] as! f64; xs.push(2); println(\"{f} {xs.len()}\") }\n", "true", true),
        ("b21_t_int_to_string_push", "fn main() { const n = 7; var names = List[String].new(); const s = n.to_string(); names.push(take s); println(\"{names.len()}\") }\n", "true", true),
        ("b21_t_float_to_string_push", "fn text(f: f64) -> String { f.to_string() }\nfn main() { const k = 3; var names = List[String].new(); names.push(text(k as! f64)); println(\"{names.len()}\") }\n", "true", true),
        ("b21_f_uninit_conv", "fn main() { var x: i64; const y = x as! f64; println(\"{y}\") }\n", "false", false),
        ("b21_f_conv_in_loop_push", "fn main() { var xs = List[i64].new(); xs.push(1); for x in xs { const f = x as! f64; xs.push(2); println(\"{f}\") } }\n", "false", false),
        ("b21_t_float_literal_conv", "fn main() { const f = 1.5; const n = f as! i64; println(\"{n}\") }\n", "true", true),
    ] {
        assert_eq!(check_accepts(name, source), checked, "{name}: check");
        assert!(checked || want != "true", "{name}: the graph accepts what the checker rejects");
        assert_eq!(verdict(name, source), want, "{name}");
    }
}

/// Fixed scoped values (oc_fixed): tuples and options whose views are
/// static text or views of shared parameters are temporaries of integer
/// leaves with no loans; a view of a local stays refused.
#[test]
fn batch_twentytwo_rules() {
    for (name, source, want, checked) in [
        ("b22_t_if_literal_tuple", "fn f(c: bool) -> usize { const (a, b) = if c { (\"x\", \"y\") } else { (\"p\", \"q\") }; a.len() + b.len() }\nfn main() { const n = f(true); println(\"{n}\") }\n", "true", true),
        ("b22_t_match_literal_tuple", "fn f(c: i64) -> usize { const (a, b) = match c { 1 => (\"x\", \"y\"), _ => (\"p\", \"q\") }; a.len() + b.len() }\nfn main() { const n = f(1); println(\"{n}\") }\n", "true", true),
        ("b22_t_match_str_params", "fn f(s: str, t: str) -> usize { match (s, t) { (\"a\", \"b\") => 1, _ => 0 } }\nfn main() { const n = f(\"a\", \"b\"); println(\"{n}\") }\n", "true", true),
        ("b22_r_split_param_views", "fn f(p: [String]) -> usize { const (m, g) = (p[1].as_str(), p[2].as_str()); m.len() + g.len() }\nfn main() {}\n", "refused", true),
        ("b22_t_some_shared_slice", "fn k(args: [i64]?) -> usize { 0 }\nfn f(xs: [i64]) -> usize { k(Some(xs)) }\nfn main() {}\n", "true", true),
        ("b22_t_none_arg", "fn k(args: [i64]?) -> usize { 0 }\nfn main() { const n = k(None); println(\"{n}\") }\n", "true", true),
        ("b22_t_forwarded_option", "fn k(args: [i64]?) -> usize { 0 }\nfn f(args: [i64]?) -> usize { k(args) }\nfn main() { const n = f(None); println(\"{n}\") }\n", "true", true),
        ("b22_r_local_slice_some", "fn k(args: [i64]?) -> usize { 0 }\nfn main() { var local = List[i64].new(); const n = k(Some(local[..])); local.push(1); println(\"{n}\") }\n", "refused", true),
        ("b22_t_fixed_tuple_then_write", "fn f(c: bool) -> usize { var n = 0; const (a, b) = if c { (\"x\", \"y\") } else { (\"p\", \"q\") }; n = 3; a.len() + b.len() + n }\nfn main() { const n = f(false); println(\"{n}\") }\n", "true", true),
        ("b22_r_mut_param_view_tuple", "fn f(mut s: String) -> usize { const (a, b) = (s.as_str(), \"y\"); a.len() + b.len() }\nfn main() {}\n", "refused", true),
        ("b22_t_forwarded_tuple", "fn k(t: (str, str)) -> usize { 0 }\nfn f(t: (str, str)) -> usize { k(t) }\nfn main() { const n = f((\"a\", \"b\")); println(\"{n}\") }\n", "true", true),
        ("b22_r_match_binds_param", "fn f(s: str, t: str) -> usize { match (s, t) { (a, \"b\") => a.len(), _ => 0 } }\nfn main() { const n = f(\"a\", \"b\"); println(\"{n}\") }\n", "refused", true),
        ("b22_f_uninit_in_fixed_tuple", "fn k(t: (str, i64)) -> usize { 0 }\nfn main() { var x: i64; const n = k((\"a\", x)); println(\"{n}\") }\n", "false", false),
        ("b22_f_uninit_in_branch", "fn k(t: (str, i64)) -> usize { 0 }\nfn f(s: str, c: bool) -> usize {\n    var x: i64\n    k(if c { (s, x) } else { (\"z\", 2) })\n}\nfn main() {}\n", "false", false),
        ("b22_f_uninit_in_arm", "fn k(t: (str, i64)) -> usize { 0 }\nfn f(s: str, c: i64) -> usize {\n    var x: i64\n    k(match c { 1 => (s, x), _ => (\"z\", 2) })\n}\nfn main() {}\n", "false", false),
        ("b22_f_uninit_scrutinee_branch", "fn f(s: str, c: bool) -> i64 {\n    var x: i64\n    match if c { (s, x) } else { (\"z\", 2) } {\n        (\"a\", _) => 1,\n        _ => 0,\n    }\n}\nfn main() {}\n", "false", false),
        ("b22_t_literal_branches", "fn k(t: (str, i64)) -> usize { t.1 as! usize }\nfn f(s: str, c: bool) -> usize { k(if c { (s, 1) } else { (\"z\", 2) }) }\nfn main() {}\n", "true", true),
        ("b22_f_nested_if", "fn k(t: (str, i64)) -> usize { 0 }\nfn f(s: str, c: bool) -> usize {\n    var d: bool\n    k(if c { if d { (s, 1) } else { (\"z\", 2) } } else { (\"y\", 3) })\n}\nfn main() {}\n", "false", false),
        ("b22_f_block_if", "fn k(t: (str, i64)) -> usize { 0 }\nfn f(s: str) -> usize {\n    var d: bool\n    k({ if d { (s, 1) } else { (\"z\", 2) } })\n}\nfn main() {}\n", "false", false),
        ("b22_f_nested_scrutinee", "fn f(s: str, c: bool) -> i64 {\n    var d: bool\n    match if c { if d { (s, 1) } else { (\"q\", 2) } } else { (\"z\", 2) } {\n        (\"a\", _) => 1,\n        _ => 0,\n    }\n}\nfn main() {}\n", "false", false),
        ("b22_f_nested_option", "fn k(a: [i64]?) -> usize { 0 }\nfn f(xs: [i64], c: bool) -> usize {\n    var d: bool\n    k(if c { if d { Some(xs) } else { None } } else { None })\n}\nfn main() {}\n", "false", false),
        ("b22_t_nested_if_set", "fn k(t: (str, i64)) -> usize { 0 }\nfn f(s: str, c: bool, d: bool) -> usize { k(if c { if d { (s, 1) } else { (\"z\", 2) } } else { (\"y\", 3) }) }\nfn main() {}\n", "true", true),
    ] {
        assert_eq!(check_accepts(name, source), checked, "{name}: check");
        assert!(checked || want != "true", "{name}: the graph accepts what the checker rejects");
        assert_eq!(verdict(name, source), want, "{name}");
    }
}

/// A shared `ref` of a part of a parameter passed `mut` is a shared loan
/// through its grant, held through the last statement naming it; a
/// `const` tuple of text literals chosen by a pure condition names static
/// text (oc_fixed.literal_texts_only).
#[test]
fn batch_twentythree_rules() {
    for (name, source, want, checked) in [
        ("b23_t_ref_mut_param_elem", "struct S { xs: List[u32] }\nfn a(mut s: S, i: usize) -> u32 { ref t = s.xs[i]; const v = t + 1; s.xs.push(v); v }\nfn main() { var s = S { xs: List[u32].new() }; s.xs.push(1); const n = a(mut s, 0); println(\"{n}\") }\n", "true", true),
        ("b23_t_ref_mut_param_field", "struct I { n: i64 }\nstruct S { inner: I }\nfn a(mut s: S) -> i64 { ref t = s.inner; const x = t.n; s.inner.n = 3; x }\nfn main() { var s = S { inner: I { n: 1 } }; const n = a(mut s); println(\"{n}\") }\n", "true", true),
        ("b23_f_ref_mut_param_push_live", "struct S { xs: List[u32] }\nfn a(mut s: S) -> u32 { ref t = s.xs[0]; s.xs.push(1); t + 0 }\nfn main() {}\n", "false", false),
        ("b23_f_ref_mut_param_call_live", "struct S { xs: List[u32] }\nfn g(mut s: S) { s.xs.push(2) }\nfn a(mut s: S) -> u32 { ref t = s.xs[0]; g(mut s); t }\nfn main() {}\n", "false", false),
        ("b23_r_ref_through_mut_ref", "struct S { xs: List[u32] }\nfn a(mut s: S) -> u32 { mut ref m = s; ref t = m.xs[0]; t + 0 }\nfn main() {}\n", "refused", true),
        ("b23_t_match_mut_param_write", "struct S { xs: List[u32]?, n: u32 }\nfn a(mut s: S) -> u32 { const k = match s.xs { Some(_) => 1, None => 0 }; s.n = k; k }\nfn main() {}\n", "true", true),
        ("b23_t_typed_literal_tuple", "fn f(c: bool) -> usize { const (k, s): (u64, str) = if c { (4, \"0x\") } else { (1, \"0b\") }; s.len() + k as! usize }\nfn main() { const n = f(true); println(\"{n}\") }\n", "true", true),
        ("b23_t_enum_literal_tuple", "copy enum Side { A, B }\nfn f(side: Side) -> usize { const (w, h) = match side { .A => (\"x\", \"y\"), .B => (\"z\", \"w\") }; w.len() }\nfn main() { const n = f(Side.A); println(\"{n}\") }\n", "true", true),
        ("b23_f_uninit_literal_choice", "fn f() -> usize { var c: bool; const (a, b) = if c { (\"x\", \"y\") } else { (\"p\", \"q\") }; a.len() + b.len() }\nfn main() { const n = f(); println(\"{n}\") }\n", "false", false),
        ("b23_r_var_literal_tuple", "fn f(c: bool) -> usize { var (a, b) = if c { (\"x\", \"y\") } else { (\"p\", \"q\") }; a.len() + b.len() }\nfn main() { const n = f(true); println(\"{n}\") }\n", "refused", true),
        ("b23_r_param_in_literal_tuple", "fn f(p: str, c: bool) -> usize { const (a, b) = if c { (p, \"q\") } else { (\"x\", \"y\") }; a.len() + b.len() }\nfn main() { const n = f(\"a\", true); println(\"{n}\") }\n", "refused", true),
        ("b23_r_view_tuple_then_write", "fn f() -> usize { var s = \"ab\".to_string(); const (a, b) = (s.as_str(), \"y\"); s = \"c\".to_string(); a.len() + b.len() }\nfn main() { const n = f(); println(\"{n}\") }\n", "refused", false),
        ("b23_r_owned_option_view_tuple", "fn f() -> usize { const o: String? = Some(\"ab\".to_string()); const (a, _) = match o { Some(t) => (t.as_str(), \"y\"), None => (\"x\", \"y\") }; a.len() }\nfn main() { const n = f(); println(\"{n}\") }\n", "refused", true),
    ] {
        assert_eq!(check_accepts(name, source), checked, "{name}: check");
        assert!(checked || want != "true", "{name}: the graph accepts what the checker rejects");
        assert_eq!(verdict(name, source), want, "{name}");
    }
}

/// A `const ... else` is tested then committed: the failing edge runs the
/// `else` block, which leaves, and the bindings are made in the enclosing
/// region with no flag or join (oc_cond.commit_else). A guardless `match`
/// whose arms bind only copies by value reads a `mut` parameter's part in
/// place, with no hold lasting into the arms (oc_match.arms_mode).
#[test]
fn batch_twentyfour_rules() {
    for (name, source, want, checked) in [
        ("b24_t_let_else_return", "struct P { code: u32 }\nfn f(mut tail: List[P]) -> u32 { const Some(p) = tail.pop() else { return 0 }; p.code }\nfn main() { var l = List[P].new(); l.push(P { code: 1 }); const n = f(mut l); println(\"{n}\") }\n", "true", true),
        ("b24_t_let_else_break", "struct P { code: u32 }\nfn f(mut tail: List[P]) -> u32 { var s = 0u32; loop { const Some(p) = tail.pop() else { break }; s += p.code }; s }\nfn main() { var l = List[P].new(); l.push(P { code: 1 }); const n = f(mut l); println(\"{n}\") }\n", "true", true),
        ("b24_t_let_else_move", "struct P { name: String }\nfn k(take p: P) -> usize { p.name.len() }\nfn f(mut tail: List[P]) -> usize { const Some(p) = tail.pop() else { return 0 }; k(take p) }\nfn main() { var l = List[P].new(); l.push(P { name: \"ab\".to_string() }); const n = f(mut l); println(\"{n}\") }\n", "true", true),
        ("b24_f_let_else_reads_moved", "fn f(c: bool) -> usize { var o: String? = None; if c { o = Some(\"ab\".to_string()) }; const Some(s) = o else { return if o is None { 0 } else { 1 } }; s.len() }\nfn main() { const n = f(true); println(\"{n}\") }\n", "false", false),
        ("b24_t_let_else_moved_then_write", "fn f() -> usize { var o: String? = Some(\"ab\".to_string()); const Some(t) = o else { return 0 }; o = None; t.len() }\nfn main() { const n = f(); println(\"{n}\") }\n", "true", true),
        ("b24_r_let_else_ref_view_write", "struct S { o: String?, n: u32 }\nfn f() -> usize { var s = S { o: Some(\"ab\".to_string()), n: 0 }; ref r = s; const Some(t) = r.o else { return 0 }; s.o = None; t.len() }\nfn main() { const n = f(); println(\"{n}\") }\n", "refused", false),
        ("b24_t_copy_arm_mut_call", "struct F { owner: u32? }\nstruct S { fns: List[F], n: u32 }\nfn subst(mut s: S, o: u32) -> u32 { s.n += 1; o + s.n }\nfn a(mut s: S, idx: usize) -> u32? { const owner = match s.fns[idx].owner { Some(o) => Some(subst(mut s, o)), None => None }; owner }\nfn main() {}\n", "true", true),
        ("b24_t_copy_arm_write_matched", "struct F { owner: u32? }\nstruct S { fns: List[F], n: u32 }\nfn a(mut s: S, idx: usize) -> u32 { match s.fns[idx].owner { Some(o) => { s.fns[idx].owner = None; o + 1 }, None => 0 } }\nfn main() {}\n", "true", true),
        ("b24_f_noncopy_arm_mut_call", "struct G { name: String?, n: u32 }\nfn bump(mut s: G) { s.name = None }\nfn a(mut s: G) -> usize { match s.name { Some(t) => { bump(mut s); t.len() }, None => 0 } }\nfn main() {}\n", "false", false),
        ("b24_f_guard_arm_mut_call", "struct F { owner: u32? }\nstruct S { fns: List[F], n: u32 }\nfn subst(mut s: S, o: u32) -> u32 { s.n += 1; o + s.n }\nfn a(mut s: S, idx: usize) -> u32 { match s.fns[idx].owner { Some(o) if o > 0 => subst(mut s, o), _ => 0 } }\nfn main() {}\n", "false", true),
    ] {
        assert_eq!(check_accepts(name, source), checked, "{name}: check");
        assert!(checked || want != "true", "{name}: the graph accepts what the checker rejects");
        assert_eq!(verdict(name, source), want, "{name}");
    }
}

/// The census fate (`valid`, `refused`, ...) of function `func` of the
/// program, for a function whose program `oc` refuses elsewhere.
fn census_fate(name: &str, source: &str, func: &str) -> String {
    let out = run("oc-census", name, source);
    let census = String::from_utf8_lossy(&out.stdout);
    let suffix = format!(":{func}");
    census
        .lines()
        .map(|l| l.split('\t').collect::<Vec<_>>())
        .find(|c| c.len() > 4 && c[0] == "CENSUS" && c[4].ends_with(&suffix))
        .map(|c| c[1].to_string())
        .unwrap_or_else(|| panic!("{name}: no census line for {func}"))
}

/// A fixed scoped struct local (oc_fixlocal): `var l = mk(s)` of a scoped
/// struct whose scoped fields are all `str`, from a call whose scoped
/// arguments are shared `str` parameters or literals, is a slot with its
/// `str` fields integer leaves. Owned fields may be written and moved and
/// the local lent whole to graph functions; writing a `str` field,
/// replacing, returning or storing it, or an origin that is a local, is
/// refused. `mk` itself is refused (a handed value other than static
/// text), so `oc` refuses every program and `f`'s census fate is pinned.
#[test]
fn batch_twentyfive_rules() {
    for (name, source, want, fate, checked) in [
        ("b25_t_fixed_local_basic", "scoped struct L { src: str, pos: usize, toks: List[u32] }\nfn mk(src: str) -> L { L { src, pos: 0, toks: List.new() } }\nimpl L { fn step(mut self) { self.pos += 1; self.toks.push(self.pos as! u32) } fn peek(self) -> usize { self.src.len() - self.pos } }\nfn f(s: str) -> usize { var l = mk(s); l.pos += 1; l.step(); l.peek() }\nfn main() { const n = f(\"abc\"); println(\"{n}\") }\n", "true", "valid", true),
        ("b25_t_fixed_local_take_owned_field", "scoped struct L { src: str, pos: usize, toks: List[u32] }\nfn mk(src: str) -> L { L { src, pos: 0, toks: List.new() } }\nimpl L { fn step(mut self) { self.pos += 1; self.toks.push(self.pos as! u32) } fn peek(self) -> usize { self.src.len() - self.pos } }\nfn f(s: str) -> List[u32] { var l = mk(s); l.step(); take l.toks }\nfn main() { const v = f(\"abc\"); println(\"{v.len()}\") }\n", "true", "valid", true),
        ("b25_r_fixed_local_str_field_write", "scoped struct L { src: str, pos: usize, toks: List[u32] }\nfn mk(src: str) -> L { L { src, pos: 0, toks: List.new() } }\nimpl L { fn step(mut self) { self.pos += 1; self.toks.push(self.pos as! u32) } fn peek(self) -> usize { self.src.len() - self.pos } }\nfn f(s: str) -> usize { var l = mk(s); l.src = \"x\"; l.peek() }\nfn main() { const n = f(\"abc\"); println(\"{n}\") }\n", "refused", "refused", true),
        ("b25_r_fixed_local_reassigned", "scoped struct L { src: str, pos: usize, toks: List[u32] }\nfn mk(src: str) -> L { L { src, pos: 0, toks: List.new() } }\nimpl L { fn step(mut self) { self.pos += 1; self.toks.push(self.pos as! u32) } fn peek(self) -> usize { self.src.len() - self.pos } }\nfn f(s: str) -> usize { var l = mk(s); l.step(); l = mk(s); l.peek() }\nfn main() { const n = f(\"abc\"); println(\"{n}\") }\n", "refused", "refused", true),
        ("b25_r_fixed_local_returned", "scoped struct L { src: str, pos: usize, toks: List[u32] }\nfn mk(src: str) -> L { L { src, pos: 0, toks: List.new() } }\nimpl L { fn step(mut self) { self.pos += 1; self.toks.push(self.pos as! u32) } fn peek(self) -> usize { self.src.len() - self.pos } }\nfn f(s: str) -> L { var l = mk(s); l.step(); return l }\nfn main() { const l = f(\"abc\"); println(\"{l.peek()}\") }\n", "refused", "refused", true),
        ("b25_r_fixed_local_stored", "scoped struct L { src: str, pos: usize, toks: List[u32] }\nfn mk(src: str) -> L { L { src, pos: 0, toks: List.new() } }\nimpl L { fn step(mut self) { self.pos += 1; self.toks.push(self.pos as! u32) } fn peek(self) -> usize { self.src.len() - self.pos } }\nscoped struct W { l: L, n: u32 }\nfn f(s: str) -> usize { var l = mk(s); l.step(); const w = W { l: take l, n: 1 }; w.l.peek() }\nfn main() { const n = f(\"abc\"); println(\"{n}\") }\n", "refused", "refused", true),
        ("b25_r_fixed_local_origin_local_live", "scoped struct L { src: str, pos: usize, toks: List[u32] }\nfn mk(src: str) -> L { L { src, pos: 0, toks: List.new() } }\nimpl L { fn step(mut self) { self.pos += 1; self.toks.push(self.pos as! u32) } fn peek(self) -> usize { self.src.len() - self.pos } }\nfn f(s: str) -> usize { var t = s.to_string(); var l = mk(t.as_str()); t.push_str(\"c\"); l.peek() }\nfn main() { const n = f(\"abc\"); println(\"{n}\") }\n", "refused", "refused", true),
        ("b25_r_fixed_local_origin_local_dead", "scoped struct L { src: str, pos: usize, toks: List[u32] }\nfn mk(src: str) -> L { L { src, pos: 0, toks: List.new() } }\nimpl L { fn step(mut self) { self.pos += 1; self.toks.push(self.pos as! u32) } fn peek(self) -> usize { self.src.len() - self.pos } }\nfn f(s: str) -> usize { var t = s.to_string(); var l = mk(t.as_str()); const n = l.peek(); t.push_str(\"c\"); n }\nfn main() { const n = f(\"abc\"); println(\"{n}\") }\n", "refused", "refused", true),
        ("b25_t_fixed_local_literal_origin", "scoped struct L { src: str, pos: usize, toks: List[u32] }\nfn mk(src: str) -> L { L { src, pos: 0, toks: List.new() } }\nimpl L { fn step(mut self) { self.pos += 1; self.toks.push(self.pos as! u32) } fn peek(self) -> usize { self.src.len() - self.pos } }\nfn f(s: str) -> usize { var l = mk(\"lit\"); l.step(); l.peek() + s.len() }\nfn main() { const n = f(\"abc\"); println(\"{n}\") }\n", "true", "valid", true),
        ("b25_t_fixed_local_lent_mut_graph", "scoped struct L { src: str, pos: usize, toks: List[u32] }\nfn mk(src: str) -> L { L { src, pos: 0, toks: List.new() } }\nimpl L { fn step(mut self) { self.pos += 1; self.toks.push(self.pos as! u32) } fn peek(self) -> usize { self.src.len() - self.pos } }\nfn g(mut l: L) { l.pos += 1; l.step() }\nfn f(s: str) -> usize { var l = mk(s); g(mut l); l.peek() }\nfn main() { const n = f(\"abc\"); println(\"{n}\") }\n", "true", "valid", true),
    ] {
        assert_eq!(check_accepts(name, source), checked, "{name}: check");
        assert!(checked || want != "true", "{name}: the graph accepts what the checker rejects");
        assert_eq!(verdict(name, source), want, "{name}");
        assert_eq!(census_fate(name, source, "f"), fate, "{name}: census");
    }
}

/// A scoped struct result built by a struct literal (oc_hand.built):
/// each `str` field text or a shared `str` parameter among the declared
/// origins, the owned fields moved in, in order, and the fresh value of
/// the result's shape handed. A view of a local, a `mut` parameter and
/// struct update stay refused.
#[test]
fn batch_twentysix_rules() {
    for (name, source, want, fate, checked) in [
        ("b26_t_hand_param", "scoped struct L { src: str, pos: usize, toks: List[u32] }\nfn mk(src: str) -> L { L { src, pos: 0, toks: List.new() } }\nfn main() { var l = mk(\"abc\"); l.pos += 1; println(\"{l.pos}\") }\n", "true", "valid", true),
        ("b26_t_hand_literal", "scoped struct L { src: str, pos: usize, toks: List[u32] }\nfn mk(src: str) -> L { L { src: \"lit\", pos: 0, toks: List.new() } }\nfn main() { var l = mk(\"abc\"); l.pos += 1; println(\"{l.pos}\") }\n", "true", "valid", true),
        ("b26_r_hand_local_view", "scoped struct L { src: str, pos: usize, toks: List[u32] }\nfn mk(src: str) -> L { const t = \"x\".to_string(); L { src: t.as_str(), pos: 0, toks: List.new() } }\nfn main() { var l = mk(\"abc\"); l.pos += 1; println(\"{l.pos}\") }\n", "refused", "refused", false),
        ("b26_t_hand_second_param", "scoped struct L { src: str, pos: usize, toks: List[u32] }\nfn mk(a: str, src: str) -> L { L { src, pos: a.len(), toks: List.new() } }\nfn main() { var l = mk(\"x\", \"abc\"); l.pos += 1; println(\"{l.pos}\") }\n", "true", "valid", true),
        ("b26_t_hand_owned_moved", "scoped struct L { src: str, pos: usize, toks: List[u32] }\nfn mk(src: str, take v: List[u32]) -> L { L { src, pos: v.len(), toks: v } }\nfn main() { var l = mk(\"abc\", List.new()); l.pos += 1; println(\"{l.pos}\") }\n", "true", "valid", true),
        ("b26_r_hand_update", "scoped struct L { src: str, pos: usize, toks: List[u32] }\nfn mk(src: str) -> L { const base = L { src, pos: 0, toks: List.new() }; L { pos: 1, ..base } }\nfn main() { var l = mk(\"abc\"); l.pos += 1; println(\"{l.pos}\") }\n", "refused", "refused", true),
        ("b26_r_hand_mut_param", "scoped struct L { src: str, pos: usize, toks: List[u32] }\nfn mk(mut src: str) -> L { L { src, pos: 0, toks: List.new() } }\nfn main() { var s = \"abc\"; var l = mk(mut s); l.pos += 1; println(\"{l.pos}\") }\n", "refused", "refused", true),
    ] {
        assert_eq!(check_accepts(name, source), checked, "{name}: check");
        assert!(checked || want != "true", "{name}: the graph accepts what the checker rejects");
        assert_eq!(verdict(name, source), want, "{name}");
        assert_eq!(census_fate(name, source, "mk"), fate, "{name}: census");
    }
}

/// Gate 3 batch 27: a slice, with computed bounds, of a `str` field of a
/// scoped parameter passed `mut` views text fixed for the call (views_kept
/// refuses writes and `mut` lends of that field), so it needs no loan:
/// named, copied, compared. A slice of an owned field, a written `str`
/// field and a returned slice stay refused; pure `char` predicates are
/// built-ins with a fresh scalar result.
#[test]
fn batch_twentyseven_rules() {
    for (name, source, want, fate, checked, func) in [
        ("b27_t_slice_name", "scoped struct L { src: str, pos: usize, toks: List[String] }\nfn mk(src: str) -> L { L { src, pos: 0, toks: List.new() } }\nimpl L { fn word(mut self) -> usize { const start = self.pos; self.pos += 2; const w = self.src[start..self.pos]; self.toks.push(w.to_string()); w.len() } }\nfn main() { var l = mk(\"abcd\"); println(\"{l.word()}\") }\n", "true", "valid", true, "L.word"),
        ("b27_t_slice_to_string", "scoped struct L { src: str, pos: usize, toks: List[String] }\nfn mk(src: str) -> L { L { src, pos: 0, toks: List.new() } }\nimpl L { fn word(mut self) -> usize { const start = self.pos; self.pos += 2; self.toks.push(self.src[start..self.pos].to_string()); self.toks.len() } }\nfn main() { var l = mk(\"abcd\"); println(\"{l.word()}\") }\n", "true", "valid", true, "L.word"),
        ("b27_t_slice_compared", "scoped struct L { src: str, pos: usize, toks: List[String] }\nfn mk(src: str) -> L { L { src, pos: 0, toks: List.new() } }\nimpl L { fn word(mut self) -> bool { const start = self.pos; self.pos += 2; self.src[start..self.pos] == \"ab\" } }\nfn main() { var l = mk(\"abcd\"); println(\"{l.word()}\") }\n", "true", "valid", true, "L.word"),
        ("b27_r_owned_field", "scoped struct N { src: str, name: String }\nfn mkn(src: str) -> N { N { src, name: \"ab\".to_string() } }\nimpl N { fn word(mut self) -> usize { const w = self.name[0..self.name.len()]; self.name.push_str(\"x\"); w.len() } }\nfn main() { var n = mkn(\"a\"); println(\"{n.word()}\") }\n", "refused", "refused", true, "N.word"),
        ("b27_r_src_written", "scoped struct L { src: str, pos: usize, toks: List[String] }\nfn mk(src: str) -> L { L { src, pos: 0, toks: List.new() } }\nimpl L { fn word(mut self) -> usize { const start = self.pos; self.pos += 2; const w = self.src[start..self.pos]; self.src = \"x\"; w.len() } }\nfn main() { var l = mk(\"abcd\"); println(\"{l.word()}\") }\n", "refused", "refused", true, "L.word"),
        ("b27_r_slice_returned", "scoped struct L { src: str, pos: usize, toks: List[String] }\nfn mk(src: str) -> L { L { src, pos: 0, toks: List.new() } }\nimpl L { fn word(mut self) -> str { const start = self.pos; self.pos += 2; const w = self.src[start..self.pos]; w } }\nfn main() { var l = mk(\"abcd\"); println(\"{l.word()}\") }\n", "refused", "refused", true, "L.word"),
        ("b27_t_char_predicates", "scoped struct L { src: str, pos: usize, toks: List[String] }\nfn mk(src: str) -> L { L { src, pos: 0, toks: List.new() } }\nimpl L { fn word(mut self) -> bool { const c = 'a'; self.pos += 1; c.is_alphabetic() && c.is_alphanumeric() && !c.is_numeric() } }\nfn main() { var l = mk(\"abcd\"); println(\"{l.word()}\") }\n", "true", "valid", true, "L.word"),
    ] {
        assert_eq!(check_accepts(name, source), checked, "{name}: check");
        assert!(checked || want != "true", "{name}: the graph accepts what the checker rejects");
        assert_eq!(verdict(name, source), want, "{name}");
        assert_eq!(census_fate(name, source, func), fate, "{name}: census");
    }
}

#[test]
fn batch_twentyeight_rules() {
    for (name, source, want, fate, checked, func) in [
        ("b28_t_frozen_pair", "scoped struct L { src: str, pos: usize }\nfn mk(src: str) -> L { L { src, pos: 0 } }\nimpl L { fn pair(mut self) -> usize { const start = self.pos; self.pos += 1; const (n, w) = (self.pos, self.src[start..self.pos]); n + w.len() } }\nfn main() { var l = mk(\"abcd\"); println(\"{l.pair()}\") }\n", "true", "valid", true, "L.pair"),
        ("b28_t_frozen_pair_lent", "scoped struct L { src: str, pos: usize }\nfn mk(src: str) -> L { L { src, pos: 0 } }\nfn k(t: (usize, str)) -> usize { t.0 + t.1.len() }\nimpl L { fn pair(mut self) -> usize { const start = self.pos; self.pos += 1; k((self.pos, self.src[start..self.pos])) } }\nfn main() { var l = mk(\"abcd\"); println(\"{l.pair()}\") }\n", "refused", "valid", true, "L.pair"),
        ("b28_r_frozen_pair_returned", "scoped struct L { src: str, pos: usize }\nfn mk(src: str) -> L { L { src, pos: 0 } }\nimpl L { fn pair(mut self) -> (usize, str) { const start = self.pos; self.pos += 1; (self.pos, self.src[start..self.pos]) } }\nfn main() { var l = mk(\"abcd\"); const p = l.pair(); println(\"{p.0}\") }\n", "refused", "refused", true, "L.pair"),
        ("b28_t_param_slice_returned", "fn trim(s: str) -> str { if s.len() > 0 { s[0..s.len() - 1] } else { s } }\nfn main() { const r = trim(\"abc\"); println(\"{r}\") }\n", "true", "valid", true, "trim"),
        ("b28_r_local_slice_returned", "fn trim(s: str) -> str { const o = s.to_string(); const v = o.as_str(); v[0..1] }\nfn main() { const r = trim(\"abc\"); println(\"{r}\") }\n", "refused", "refused", false, "trim"),
    ] {
        assert_eq!(check_accepts(name, source), checked, "{name}: check");
        assert!(checked || want != "true", "{name}: the graph accepts what the checker rejects");
        assert_eq!(verdict(name, source), want, "{name}");
        assert_eq!(census_fate(name, source, func), fate, "{name}: census");
    }
}

/// Library iteration (oc_proto): a shared `for` over a place through the
/// iteration protocol, with a library iterator and `next`
/// (check_protofact), is a loop over the source. The iterator is never
/// built; an owned source is lent shared for the whole loop, and a `ref`
/// item, alone or the one name of a tuple pattern of wildcards, is a view
/// of all of the source as one leaf, held until the item's last use. A
/// write to the source in the body is rejected, which the source checker
/// accepts (#217), and so are a write to it under a loop over the item
/// (or an item of the item) and a `mut` lend of it beside the item in one
/// call. An item stored past the loop is refused (a scoped `Option`). A
/// user `Iterator`, or a program's own type with a library `Iterable`
/// impl (even one named `Arena`), records no fact and is unchanged.
#[test]
fn batch_twentynine_rules() {
    for (name, source, want, fate, checked) in [
        ("b29_t_arena_param_sum", "fn f(a: Arena[i64]) -> i64 { var s = 0; for (_, x) in a { s += x } s }\nfn main() { var a = Arena[i64].new(); const _ = a.add(3); println(\"{f(a)}\") }\n", "true", "valid", true),
        ("b29_t_map_keys_local", "fn f() -> usize { var m = Map[u32, u32].new(); m.insert(1, 2); var s = 0usize; for k in m.keys() { s += k as usize } s }\nfn main() { println(\"{f()}\") }\n", "true", "valid", true),
        ("b29_f_arena_add_in_loop", "fn f() -> i64 { var a = Arena[i64].new(); const _ = a.add(1); var s = 0; for (_, x) in a { s += x; const _ = a.add(2) } s }\nfn main() { println(\"{f()}\") }\n", "false", "rejected", true),
        ("b29_f_map_insert_in_keys", "fn f() -> usize { var m = Map[u32, u32].new(); m.insert(1, 2); var s = 0usize; for k in m.keys() { s += k as usize; m.insert(3, 4) } s }\nfn main() { println(\"{f()}\") }\n", "false", "rejected", true),
        ("b29_r_item_stored_outside", "fn f() -> i64 { var a = Arena[i64].new(); const _ = a.add(1); var last: ref i64? = None; for (_, x) in a { last = Some(x) } a = Arena[i64].new(); if last is Some(v) { v } else { 0 } }\nfn main() { println(\"{f()}\") }\n", "refused", "refused", false),
        ("b29_f_item_loop_write", "fn f() -> i64 { var o = Arena[List[i64]].new(); var l = List[i64].new(); l.push(1); l.push(2); const _ = o.add(take l); var s = 0; for (_, inner) in o { for x in inner { s += x; if s == 1 { o = Arena[List[i64]].new() } } return s } s }\nfn main() { println(\"{f()}\") }\n", "false", "rejected", false),
        ("b29_f_item_protocol_loop_write", "fn f() -> i64 { var o = Arena[Arena[i64]].new(); var l = Arena[i64].new(); const _ = l.add(1000); const _ = o.add(take l); var s = 0; for (_, inner) in o { for (_, x) in inner { s += x; if x == 1000 { o = Arena[Arena[i64]].new() } } return s } s }\nfn main() { println(\"{f()}\") }\n", "false", "rejected", true),
        ("b29_f_item_beside_mut_source", "fn g(s: String, mut a: Arena[String]) -> String { a = Arena[String].new(); s.clone() }\nfn f() -> String { var a = Arena[String].new(); const _ = a.add(\"x\".to_string()); for (_, x) in a { return g(x, mut a) } String.new() }\nfn main() { println(\"{f()}\") }\n", "false", "rejected", true),
        ("b29_t_user_arena", "struct Arena { n: u32 }\nstruct It { n: u32 }\nimpl Iterator for It { type Item = u32\n    fn next(mut self) -> u32? { if self.n == 0 { None } else { self.n -= 1; Some(self.n) } } }\nimpl Iterable for Arena { type Item = u32\n    type Iter = It\n    fn iter(self) -> It { It { n: self.n } } }\nfn f() -> u32 { var a = Arena { n: 3 }; var s = 0u32; for x in a { s += x } s }\nfn main() { println(\"{f()}\") }\n", "true", "valid", true),
        ("b29_t_user_iterator", "struct C { n: u32 }\nimpl Iterator for C { type Item = u32\n    fn next(mut self) -> u32? { if self.n == 0 { None } else { self.n -= 1; Some(self.n) } } }\nfn f() -> u32 { var c = C { n: 3 }; var s = 0u32; for x in c { s += x } s }\nfn main() { println(\"{f()}\") }\n", "true", "valid", true),
    ] {
        assert_eq!(check_accepts(name, source), checked, "{name}: check");
        assert!(checked || want != "true", "{name}: the graph accepts what the checker rejects");
        assert_eq!(verdict(name, source), want, "{name}");
        assert_eq!(census_fate(name, source, "f"), fate, "{name}: census");
    }
}
