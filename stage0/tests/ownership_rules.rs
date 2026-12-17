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
        ("b4_b", "fn f(m: bool) -> String { (if m { \"ref mut\" } else { \"ref\" }).to_string() }\nfn main() {}\n", "refused", true),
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
        ("b5_i_mut", "enum V { Str(String), N(i64) }\nfn see(s: String) -> usize { s.len() }\nfn wipe(mut vs: List[V]) -> bool { vs.clear(); true }\nfn f(c: bool, mut vs: List[V], k: usize) -> usize { if c && vs[k] is .Str(s) { see(s) } else { 0 } }\nfn main() {}\n", "refused", true),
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
        ("b6_l_view_relend", "scoped struct Lx { src: str, pos: usize, toks: List[i64] }\nimpl Lx {\n    fn bump(mut self) -> bool { self.pos += 1; self.pos < self.src.len() }\n    fn push(mut self, t: i64) { self.toks.push(t) }\n    fn peek(self) -> usize { self.src.len() - self.pos }\n    fn run(mut self) -> usize { const v = self.src[0..1]; const b = self.bump(); v.len() }\n}\nfn main() {}\n", "refused", true),
    ] {
        assert_eq!(check_accepts(name, source), checked, "{name}: check");
        assert_eq!(verdict(name, source), want, "{name}");
    }
}
