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
        assert_eq!(verdict(name, source), want, "{name}");
    }
}
