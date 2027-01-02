//! Deferred blocks in the ownership MIR.
use super::{check, oc, verdict};

/// `defer` (oc_defer): a deferred block is built as code on every exit
/// of its block (its end, `break`, `continue`, `return`), after the
/// block's or the returned value is computed, later defers first. Each
/// program is decided as `check` decides it.
#[test]
fn defer_pairs() {
    for (name, source) in [
        ("defer_dc_good", "fn work(mut log: List[String], name: String) -> i64 {\n    defer { log.push(\"done\".to_string()) }\n    const v = name.as_str()\n    log.push(v.to_string())\n    v.len() as! i64\n}\n\nfn main() {\n    var log = List[String].new()\n    const n = \"n\".to_string()\n    const k = work(mut log, n)\n    println(\"{k} {log.len()}\")\n}\n"),
        ("defer_end_good", "fn eat(take s: String) {}\nfn see(s: String) {}\nfn grow(mut s: String) { s.push_str(\"!\") }\nfn main() {\n    var s = \"a\".to_string()\n    defer { see(s) }\n    grow(mut s)\n}\n"),
        ("defer_jump_break_good", "fn main() {\n    var n: i64\n    var k = 0\n    loop {\n        defer { n = 1 }\n        if k == 1 {\n            break\n        }\n        k += 1\n    }\n    println(\"{n}\")\n}\n"),
        ("defer_jump_cont_good", "fn main() {\n    var s = \"a\".to_string()\n    for i in 0..2 {\n        defer { s = \"x\".to_string() }\n        const y = s\n        if i == 0 {\n            continue\n        }\n    }\n}\n"),
        ("defer_jump_move_break_bad", "fn eat(take s: String) {}\nfn main() {\n    var s = \"a\".to_string()\n    var k = 0\n    loop {\n        s = \"b\".to_string()\n        defer { eat(take s) }\n        if k == 1 {\n            break\n        }\n        k += 1\n    }\n    println(s)\n}\n"),
        ("defer_jump_move_cont_bad", "fn eat(take s: String) {}\nfn main() {\n    var s = \"a\".to_string()\n    for i in 0..2 {\n        {\n            defer { eat(take s) }\n            if i == 0 {\n                continue\n            }\n        }\n        s = \"b\".to_string()\n    }\n}\n"),
        ("defer_jump_outer_good", "fn eat(take s: String) {}\nfn main() {\n    var s = \"a\".to_string()\n    var k = 0\n    defer { eat(take s) }\n    loop {\n        defer { println(s) }\n        if k == 1 {\n            break\n        }\n        k += 1\n    }\n    println(s)\n}\n"),
        ("defer_jump_read_moved_bad", "fn eat(take s: String) {}\nfn see(s: String) {}\nfn grow(mut s: String) { s.push_str(\"!\") }\nfn main() {\n    var s = \"a\".to_string()\n    var n = 0\n    while n < 3 {\n        defer { see(s) }\n        if n == 1 {\n            eat(take s)\n            break\n        }\n        n = n + 1\n    }\n}\n"),
        ("defer_moved_bad", "fn eat(take s: String) {}\nfn see(s: String) {}\nfn grow(mut s: String) { s.push_str(\"!\") }\nfn main() {\n    var s = \"a\".to_string()\n    defer { see(s) }\n    eat(take s)\n}\n"),
        ("defer_moved_ret_bad", "fn eat(take s: String) {}\nfn see(s: String) {}\nfn grow(mut s: String) { s.push_str(\"!\") }\nfn f(c: bool) -> i64 {\n    var s = \"a\".to_string()\n    defer { see(s) }\n    if c {\n        eat(take s)\n        return 1\n    }\n    2\n}\nfn main() { println(\"{f(true)}\") }\n"),
        ("defer_nested_good", "fn eat(take s: String) {}\nfn see(s: String) {}\nfn grow(mut s: String) { s.push_str(\"!\") }\nfn main() {\n    var s = \"a\".to_string()\n    {\n        defer { grow(mut s) }\n        see(s)\n    }\n    eat(take s)\n}\n"),
        ("defer_order_bad", "fn eat(take s: String) {}\nfn see(s: String) {}\nfn grow(mut s: String) { s.push_str(\"!\") }\nfn main() {\n    var s = \"a\".to_string()\n    defer { see(s) }\n    defer { eat(take s) }\n}\n"),
        ("defer_order_good", "fn eat(take s: String) {}\nfn see(s: String) {}\nfn grow(mut s: String) { s.push_str(\"!\") }\nfn main() {\n    var s = \"a\".to_string()\n    defer { eat(take s) }\n    defer { see(s) }\n}\n"),
        ("defer_reinit_ret_good", "fn eat(take s: String) {}\nfn see(s: String) {}\nfn grow(mut s: String) { s.push_str(\"!\") }\nfn f(c: bool) -> i64 {\n    var s = \"a\".to_string()\n    defer { see(s) }\n    if c {\n        eat(take s)\n        s = \"b\".to_string()\n        return 1\n    }\n    2\n}\nfn main() { println(\"{f(true)}\") }\n"),
        ("defer_ret_value_bad", "fn eat(take s: String) {}\nfn see(s: String) {}\nfn grow(mut s: String) { s.push_str(\"!\") }\nfn f() -> String {\n    var s = \"a\".to_string()\n    defer { see(s) }\n    s\n}\nfn main() { see(f()) }\n"),
        ("defer_ret_value_good", "fn eat(take s: String) {}\nfn see(s: String) {}\nfn grow(mut s: String) { s.push_str(\"!\") }\nfn f() -> String {\n    var s = \"a\".to_string()\n    defer { see(s) }\n    s.clone()\n}\nfn main() { see(f()) }\n"),
        ("defer_twice_moved_bad", "fn eat(take s: String) {}\nfn see(s: String) {}\nfn grow(mut s: String) { s.push_str(\"!\") }\nfn main() {\n    var s = \"a\".to_string()\n    defer { eat(take s) }\n    var n = 0\n    while n < 2 {\n        n = n + 1\n    }\n    eat(take s)\n}\n"),
        ("defer_value_block_bad", "fn eat(take s: String) {}\nfn see(s: String) {}\nfn grow(mut s: String) { s.push_str(\"!\") }\nfn main() {\n    var x: String\n    x = {\n        defer { see(x) }\n        \"a\".to_string()\n    }\n}\n"),
        ("defer_view_bad", "fn eat(take s: String) {}\nfn see(s: String) {}\nfn grow(mut s: String) { s.push_str(\"!\") }\nfn main() {\n    var s = \"a\".to_string()\n    const v = s.as_str()\n    defer { println(v) }\n    grow(mut s)\n}\n"),
        ("defer_view_good", "fn eat(take s: String) {}\nfn see(s: String) {}\nfn grow(mut s: String) { s.push_str(\"!\") }\nfn main() {\n    var s = \"a\".to_string()\n    grow(mut s)\n    const v = s.as_str()\n    defer { println(v) }\n}\n"),
    ] {
        let out = oc(name, source);
        let want = if name.ends_with("_bad") { "false" } else { "true" };
        assert_eq!(verdict(&out), want, "{name}: {}", String::from_utf8_lossy(&out.stderr));
        assert_eq!(check(name).status.success(), want == "true", "{name}: check disagrees");
    }
}

/// Where a block's end is not reached, its defers are checked on every
/// exit that runs them, and one no exit runs where it is registered, on a
/// path that stops (oc_defer.registered). Each program is decided as
/// `check` decides it.
#[test]
fn defer_unreached_end_pairs() {
    for (name, source) in [
        ("defer_unended_return_good", "fn eat(take s: String) {}\nfn see(s: String) {}\nfn grow(mut s: String) { s.push_str(\"!\") }\nfn f(c: bool) -> i64 {\n    var s = \"a\".to_string()\n    defer { see(s) }\n    grow(mut s)\n    return 1\n}\nfn main() { println(\"{f(true)}\") }\n"),
        ("defer_unended_return_moved_bad", "fn eat(take s: String) {}\nfn see(s: String) {}\nfn grow(mut s: String) { s.push_str(\"!\") }\nfn f(c: bool) -> i64 {\n    var s = \"a\".to_string()\n    defer { see(s) }\n    eat(take s)\n    return 1\n}\nfn main() { println(\"{f(true)}\") }\n"),
        ("defer_unended_return_reinit_good", "fn eat(take s: String) {}\nfn see(s: String) {}\nfn grow(mut s: String) { s.push_str(\"!\") }\nfn f(c: bool) -> i64 {\n    var s = \"a\".to_string()\n    defer { see(s) }\n    eat(take s)\n    s = \"b\".to_string()\n    return 1\n}\nfn main() { println(\"{f(true)}\") }\n"),
        ("defer_unended_return_registered_unset_good", "fn eat(take s: String) {}\nfn see(s: String) {}\nfn grow(mut s: String) { s.push_str(\"!\") }\nfn f(c: bool) -> i64 {\n    var s: String\n    defer { see(s) }\n    s = \"b\".to_string()\n    return 1\n}\nfn main() { println(\"{f(true)}\") }\n"),
        ("defer_unended_return_both_arms_good", "fn eat(take s: String) {}\nfn see(s: String) {}\nfn grow(mut s: String) { s.push_str(\"!\") }\nfn f(c: bool) -> i64 {\n    var s = \"a\".to_string()\n    defer { see(s) }\n    if c { return 1 } else { return 2 }\n}\nfn main() { println(\"{f(true)}\") }\n"),
        ("defer_unended_return_one_arm_moved_bad", "fn eat(take s: String) {}\nfn see(s: String) {}\nfn grow(mut s: String) { s.push_str(\"!\") }\nfn f(c: bool) -> i64 {\n    var s = \"a\".to_string()\n    defer { see(s) }\n    if c { eat(take s); return 1 } else { return 2 }\n}\nfn main() { println(\"{f(true)}\") }\n"),
        ("defer_unended_return_defer_moves_good", "fn eat(take s: String) {}\nfn see(s: String) {}\nfn grow(mut s: String) { s.push_str(\"!\") }\nfn f(c: bool) -> i64 {\n    var s = \"a\".to_string()\n    defer { eat(take s) }\n    see(s)\n    return 1\n}\nfn main() { println(\"{f(true)}\") }\n"),
        ("defer_unended_return_defers_order_good", "fn eat(take s: String) {}\nfn see(s: String) {}\nfn grow(mut s: String) { s.push_str(\"!\") }\nfn f(c: bool) -> i64 {\n    var s = \"a\".to_string()\n    defer { eat(take s) }\n    defer { see(s) }\n    return 1\n}\nfn main() { println(\"{f(true)}\") }\n"),
        ("defer_unended_return_defers_order_bad", "fn eat(take s: String) {}\nfn see(s: String) {}\nfn grow(mut s: String) { s.push_str(\"!\") }\nfn f(c: bool) -> i64 {\n    var s = \"a\".to_string()\n    defer { see(s) }\n    defer { eat(take s) }\n    return 1\n}\nfn main() { println(\"{f(true)}\") }\n"),
        ("defer_unended_return_view_good", "fn eat(take s: String) {}\nfn see(s: String) {}\nfn grow(mut s: String) { s.push_str(\"!\") }\nfn f(c: bool) -> i64 {\n    var s = \"a\".to_string()\n    grow(mut s)\n    const v = s.as_str()\n    defer { println(v) }\n    return 1\n}\nfn main() { println(\"{f(true)}\") }\n"),
        ("defer_unended_return_view_bad", "fn eat(take s: String) {}\nfn see(s: String) {}\nfn grow(mut s: String) { s.push_str(\"!\") }\nfn f(c: bool) -> i64 {\n    var s = \"a\".to_string()\n    const v = s.as_str()\n    defer { println(v) }\n    grow(mut s)\n    return 1\n}\nfn main() { println(\"{f(true)}\") }\n"),
        ("defer_unended_break_good", "fn eat(take s: String) {}\nfn see(s: String) {}\nfn grow(mut s: String) { s.push_str(\"!\") }\nfn f(c: bool) -> i64 {\n    var s = \"a\".to_string()\n    loop {\n        defer { see(s) }\n        grow(mut s)\n        break\n    }\n    1\n}\nfn main() { println(\"{f(true)}\") }\n"),
        ("defer_unended_break_moved_bad", "fn eat(take s: String) {}\nfn see(s: String) {}\nfn grow(mut s: String) { s.push_str(\"!\") }\nfn f(c: bool) -> i64 {\n    var s = \"a\".to_string()\n    loop {\n        defer { see(s) }\n        eat(take s)\n        break\n    }\n    1\n}\nfn main() { println(\"{f(true)}\") }\n"),
        ("defer_unended_continue_good", "fn eat(take s: String) {}\nfn see(s: String) {}\nfn grow(mut s: String) { s.push_str(\"!\") }\nfn f(c: bool) -> i64 {\n    var s = \"a\".to_string()\n    for i in 0..2 {\n        defer { s = \"x\".to_string() }\n        eat(take s)\n        continue\n    }\n    1\n}\nfn main() { println(\"{f(true)}\") }\n"),
        ("defer_unended_continue_moved_bad", "fn eat(take s: String) {}\nfn see(s: String) {}\nfn grow(mut s: String) { s.push_str(\"!\") }\nfn f(c: bool) -> i64 {\n    var s = \"a\".to_string()\n    for i in 0..2 {\n        defer { eat(take s) }\n        continue\n    }\n    1\n}\nfn main() { println(\"{f(true)}\") }\n"),
        ("defer_unended_panic_good", "fn eat(take s: String) {}\nfn see(s: String) {}\nfn grow(mut s: String) { s.push_str(\"!\") }\nfn f(c: bool) -> i64 {\n    var s = \"a\".to_string()\n    defer { see(s) }\n    panic(\"stop\")\n}\nfn main() { println(\"{f(true)}\") }\n"),
        ("defer_unended_panic_moved_after_good", "fn eat(take s: String) {}\nfn see(s: String) {}\nfn grow(mut s: String) { s.push_str(\"!\") }\nfn f(c: bool) -> i64 {\n    var s = \"a\".to_string()\n    defer { see(s) }\n    eat(take s)\n    panic(\"stop\")\n}\nfn main() { println(\"{f(true)}\") }\n"),
        ("defer_unended_nested_good", "fn eat(take s: String) {}\nfn see(s: String) {}\nfn grow(mut s: String) { s.push_str(\"!\") }\nfn f(c: bool) -> i64 {\n    var s = \"a\".to_string()\n    defer { see(s) }\n    {\n        defer { grow(mut s) }\n        return 1\n    }\n}\nfn main() { println(\"{f(true)}\") }\n"),
        ("defer_unended_nested_moved_bad", "fn eat(take s: String) {}\nfn see(s: String) {}\nfn grow(mut s: String) { s.push_str(\"!\") }\nfn f(c: bool) -> i64 {\n    var s = \"a\".to_string()\n    defer { see(s) }\n    {\n        defer { eat(take s) }\n        return 1\n    }\n}\nfn main() { println(\"{f(true)}\") }\n"),
        ("defer_unended_in_defer_good", "fn eat(take s: String) {}\nfn see(s: String) {}\nfn grow(mut s: String) { s.push_str(\"!\") }\nfn f(c: bool) -> i64 {\n    var s = \"a\".to_string()\n    defer {\n        loop {\n            defer { see(s) }\n            break\n        }\n    }\n    return 1\n}\nfn main() { println(\"{f(true)}\") }\n"),
        ("defer_unended_in_defer_unset_good", "fn eat(take s: String) {}\nfn see(s: String) {}\nfn grow(mut s: String) { s.push_str(\"!\") }\nfn f(c: bool) -> i64 {\n    var s = \"a\".to_string()\n    defer {\n        var t: String\n        loop {\n            defer { see(t) }\n            t = \"b\".to_string()\n            break\n        }\n    }\n    return 1\n}\nfn main() { println(\"{f(true)}\") }\n"),
        ("defer_unended_main_return_good", "fn main() {\n    var s: String\n    defer { println(s) }\n    s = \"b\".to_string()\n    return;\n}\n"),
    ] {
        let out = oc(name, source);
        let want = if name.ends_with("_bad") { "false" } else { "true" };
        assert_eq!(verdict(&out), want, "{name}: {}", String::from_utf8_lossy(&out.stderr));
        assert_eq!(check(name).status.success(), want == "true", "{name}: check disagrees");
    }
}

/// What the MIR does not build it refuses (status 3): a defer that does
/// not finish, one registered where no path reaches, one no exit runs of a
/// local that may hold no value, code after a call that never returns, a
/// closure body that never finishes, a `&&` or `||` whose right side never
/// finishes, a deferred `match` whose guard moves a value ([own.move]), and
/// an expression of type `Never` whose lowering finishes (an empty
/// `match`). `check` rejects only those in `REJECTED`.
#[test]
fn defer_unbuilt_checks_are_refused() {
    const REJECTED: [&str; 4] =
        ["defer_jump_guard_bad", "defer_ref_clo_loop", "defer_ref_clo_never", "defer_ref_dead_defer"];
    for (name, source) in [
        ("defer_unended_panic_registered_unset", "fn eat(take s: String) {}\nfn see(s: String) {}\nfn grow(mut s: String) { s.push_str(\"!\") }\nfn f(c: bool) -> i64 {\n    var s: String\n    defer { see(s) }\n    s = \"b\".to_string()\n    panic(\"stop\")\n}\nfn main() { println(\"{f(true)}\") }\n"),
        ("defer_unended_panic_registered_moved", "fn eat(take s: String) {}\nfn see(s: String) {}\nfn grow(mut s: String) { s.push_str(\"!\") }\nfn f(c: bool) -> i64 {\n    var s = \"a\".to_string()\n    eat(take s)\n    defer { see(s) }\n    panic(\"stop\")\n}\nfn main() { println(\"{f(true)}\") }\n"),
        ("defer_unended_main_loop", "fn main() {\n    var s: String\n    defer { println(s) }\n    loop {};\n}\n"),
        ("defer_jump_guard_bad", "fn eat(take s: String) { println(\"ate {s}\") }\nfn main() {\n    var s = \"original long enough string for heap storage\".to_string()\n    var k = 0\n    loop {\n        defer {\n            s = \"replacement long enough string for heap storage\".to_string()\n            match 1 {\n                1 if { eat(take s); false } => { s = \"guard true\".to_string() },\n                _ => {},\n            }\n        }\n        eat(take s)\n        if k == 0 { break }\n        k += 1\n    }\n    println(s)\n}\n"),
        ("defer_ref_and_return", "fn test(c: bool) {\n    var n: i64\n    defer { println(\"{n}\") }\n    n = 1\n    if c && { return } {} else { return };\n}\nfn main() { test(false) }\n"),
        ("defer_ref_clo_loop", "fn main() {\n    var s = \"a\".to_string()\n    defer { println(s) }\n    const f: fn() = () => loop {}\n    if true { const y = s; f(); }\n}\n"),
        ("defer_ref_clo_never", "fn stop() -> Never { loop {} }\nfn main() {\n    var n: i64\n    defer { println(\"{n}\") }\n    const f: fn() = () => stop()\n    if true { f(); return; } else { n = 1 }\n}\n"),
        ("defer_ref_dead_defer", "fn eat(take s: String) {}\nfn main() {\n    var s = \"a\".to_string()\n    const f = () => { eat(take s) }\n    return\n    defer { f() }\n}\n"),
        ("defer_ref_defer_loop", "fn main() {\n    var s: String\n    defer { println(s) }\n    defer { loop {} }\n}\n"),
        ("defer_ref_empty_match", "enum Void {}\n\nfn f(x: Void) {\n    var n: i64\n    defer { println(\"{n}\") }\n    n = 1\n    match x {};\n}\n\nfn main() {}\n"),
        ("defer_ref_empty_match_defer", "enum Void {}\n\nfn f(x: Void) {\n    var n: i64\n    defer { println(\"{n}\") }\n    defer { n = 1; match x {}; }\n}\n\nfn main() {}\n"),
        ("defer_ref_empty_match_or", "enum Void {}\n\nfn f(x: Void, c: bool) {\n    var n: i64\n    defer { println(\"{n}\") }\n    n = 1\n    while c || (match x {}) {};\n}\n\nfn main() {}\n"),
        ("defer_ref_empty_view", "enum Void {}\n\nfn f(x: Void) {\n    var n: i64\n    defer { println(\"{n}\") }\n    n = 1\n    const v: str = match x {}\n}\n\nfn main() {}\n"),
        ("defer_ref_empty_view_defer", "enum Void {}\n\nfn f(x: Void) {\n    var n: i64\n    defer { println(\"{n}\") }\n    defer { n = 1; const v: str = match x {} }\n}\n\nfn main() {}\n"),
        ("defer_ref_empty_view_loop", "enum Void {}\n\nfn f(x: Void) {\n    var n: i64\n    defer { println(\"{n}\") }\n    n = 1\n    loop {\n        const v: str = match x {}\n        break\n    };\n}\n\nfn main() {}\n"),
        ("defer_ref_never_call", "fn stop() -> Never { loop {} }\nfn main() {\n    var s: String\n    defer { println(s) }\n    stop();\n    s = \"b\".to_string()\n}\n"),
        ("defer_ref_or_loop", "fn test(c: bool) {\n    var n: i64\n    defer { println(\"{n}\") }\n    defer { n = 1; while c || loop {} {} }\n}\nfn main() { test(true) }\n"),
    ] {
        let out = oc(name, source);
        assert_eq!(out.status.code(), Some(3), "{name}: {}", String::from_utf8_lossy(&out.stderr));
        assert_eq!(check(name).status.success(), !REJECTED.contains(&name), "{name}: check");
    }
}
