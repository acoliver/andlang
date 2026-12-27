use super::{check_both, OWNERS, VIEW_RECORD};

#[test]
fn direct_argument_places_remain_borrowed_until_invocation() {
    let source = r#"fn first(xs: List[String], i: usize) -> str { xs[i].as_str() }
fn wipe(mut xs: List[String]) -> usize { xs.clear(); 0 }
fn main() {
    var xs = List[String].new()
    xs.push("hello".to_string())
    println("{first(xs, wipe(mut xs))}")
}"#;
    check_both("operand_clear", source, Some("E0601"));
    let after = source.replace("wipe(mut xs)", "0").replace("\n}", "\n    xs.clear()\n}");
    check_both("operand_clear_after", &after, None);
    let moved = r#"fn pair(a: String, k: usize) -> (str, str) { (a.as_str(), "b") }
fn eat(take s: String) -> usize { s.len() }
fn main() {
    const s = "ab".to_string()
    const (m, r) = pair(s, eat(take s))
    println(m)
}"#;
    check_both("operand_move", moved, Some("E0603"));
}

#[test]
fn argument_slice_formation_reads_the_captured_array() {
    let source = r#"fn same(v: [i64]) -> [i64] { v }
fn main() {
    var xs: [i64; 3] = [1, 2, 3]
    const f = () => { xs[0] = 9 }
    const v = same(xs[..])
    f()
    println("{v[0]}")
}"#;
    check_both("operand_exclusive", source, Some("E0602"));
    check_both(
        "operand_exclusive_after",
        &source.replace("    f()\n", "").replace("const v =", "f(); const v ="),
        None,
    );
}

#[test]
fn operand_pending_slots_capture_the_value_at_argument_evaluation() {
    let cases = [
        (
            "operand_relay_old",
            "var s = text(p.a); s = text(p.b); show(relay(s), { p.a = String.new(); 1 });",
            None,
        ),
        (
            "operand_relay_new",
            "var s = text(p.b); show(relay(s), { p.a = String.new(); 1 }); s = text(p.a); println(s)",
            None,
        ),
        (
            "operand_relay_live",
            "var s = text(p.b); s = text(p.a); show(relay(s), { p.a = String.new(); 1 });",
            Some("E0603"),
        ),
        (
            "operand_future_ok",
            "var s = text(p.b); show(s, { p.a = String.new(); 1 }); s = text(p.a); println(s)",
            None,
        ),
        ("operand_slot_ok", "var s = text(p.a); s = text(p.b); show(s, { p.a = String.new(); 1 })", None),
        ("operand_ref_ok", "var r = pin(p.a); r = pin(p.b); show(text(r), { p.a = String.new(); 1 })", None),
        (
            "operand_slot_live",
            "var s = text(p.b); s = text(p.a); show(s, { p.a = String.new(); 1 })",
            Some("E0603"),
        ),
        (
            "operand_same_expression_snapshot_ok",
            "var s = text(p.b); show(s, { s = text(p.a); p.a = String.new(); 1 })",
            None,
        ),
        (
            "operand_same_expression_snapshot_live",
            "var s = text(p.a); show(s, { s = text(p.b); p.a = String.new(); 1 })",
            Some("E0603"),
        ),
    ];
    for (name, statements, error) in cases {
        let source = format!(
            "{VIEW_RECORD}fn relay(s: str) -> str {{ s }}\nfn main() {{ {OWNERS}\n    {statements}\n}}\n"
        );
        check_both(name, &source, error);
    }
}

#[test]
fn operand_computed_values_hold_their_origin_through_later_operands() {
    let cases = [
        ("operand_nested", "show(relay(text(p.a), { p.a = String.new(); 0 }), 0)", Some("E0603")),
        (
            "operand_owned_result",
            "const v = convert(text(p.a), { p.a = String.new(); 0 }); println(v)",
            Some("E0603"),
        ),
        ("operand_owned", "show(convert(text(p.a), { p.a = String.new(); 0 }).as_str(), 0)", Some("E0603")),
        ("operand_field", "show(pack(p.a).s, { p.a = String.new(); 0 })", Some("E0603")),
        ("operand_repeat", "show(([text(p.a); 2][0]), { p.a = String.new(); 0 })", Some("E0603")),
        ("operand_varslot", "var v = text(p.a); show(v, { p.a = String.new(); 0 })", Some("E0603")),
        ("operand_loopval", "show(loop { break text(p.a) }, { p.a = String.new(); 0 })", Some("E0603")),
        ("operand_disjoint_ok", "show(relay(text(p.a), { p.b = String.new(); 0 }), 0)", None),
        ("operand_last_use_ok", "show(text(p.a), 0); p.a = String.new()", None),
    ];
    for (name, expression, error) in cases {
        let source = format!(
            "{VIEW_RECORD}fn relay(x: str, n: i64) -> str {{ x }}\nfn pack(x: String) -> V {{ V {{ s: text(x), other: \"\" }} }}\nfn convert(x: str, n: i64) -> String {{ x.to_string() }}\nfn main() {{ {OWNERS}\n    {expression}\n}}\n"
        );
        check_both(name, &source, error);
    }
}

#[test]
fn operand_implicit_discard_keeps_nested_argument_holds() {
    let call = "show(relay(text(p.a), { p.a = String.new(); 0 }), 2)";
    for (name, header, tail, error) in [
        ("operand_implicit", "", call.to_owned(), Some("E0603")),
        ("operand_ensures", " -> ()\n    ensures true\n", call.to_owned(), Some("E0603")),
        ("operand_semi", "", format!("{call};"), Some("E0603")),
        ("operand_disjoint_tail", "", call.replace("p.a =", "p.b ="), None),
        ("operand_last_use_tail", "", "show(text(p.a), 0); p.a = String.new()".to_owned(), None),
    ] {
        let source = format!("{VIEW_RECORD}fn relay(x: str, n: i64) -> str {{ x }}\nfn main(){header} {{ {OWNERS}\n    {tail}\n}}\n");
        check_both(name, &source, error);
    }
}

#[test]
fn operand_transfer_through_cleanup_patterns_and_indices() {
    for (name, body) in [
        ("cleanup", "const v = { defer { p.a = String.new() }; text(p.a) }; println(v)"),
        ("pattern", "const (v, n) = (text(p.a), 1); p.a = String.new(); println(v)"),
        ("payload", "const Some(v) = Some(text(p.a)) else { return }; p.a = String.new(); println(v)"),
        ("index", r#"var s = ["x"]; s[{ p.a = String.new(); 0usize }] = text(p.a); println(s[0])"#),
        ("break", "const v = loop { break text(p.a) }; p.a = String.new(); println(v)"),
    ] {
        let bad = format!("{VIEW_RECORD}fn main() {{ {OWNERS}\n    {body}\n}}\n");
        check_both(&format!("transfer_{name}"), &bad, Some("E0603"));
        let side = bad.replace("p.a = String.new()", "p.b = String.new()");
        check_both(&format!("transfer_{name}_side"), &side, None);
    }
}

#[test]
fn formatted_alias_holds_its_projected_buffer() {
    let source = r#"struct Pair { a: String, b: String }
fn edit(mut x: String) -> usize { x.clear(); 0 }
fn main() {
    var p = Pair { a: "one".to_string(), b: "two".to_string() }

    var t = "t".to_string()
    ref r = p
    const _ = "{r.a.as_str()}{t.as_str()[..edit(mut p.b)].len()}"
}"#;
    check_both("fmt_alias_side", source, None);
    check_both("fmt_alias_overlap", &source.replace("mut p.b", "mut p.a"), Some("E0601"));
}

#[test]
fn forwarding_nested_returned_operands_stay_live_until_call_end() {
    for (name, action, error) in [
        ("replace", "p.a = String.new()", Some("E0603")),
        ("move", "dropit(take p.a)", Some("E0603")),
        ("mutate", "p.a.push_str(\"additional bytes to change storage\")", Some("E0601")),
        ("cleanup", "defer { p.a = String.new() }", Some("E0603")),
        ("sibling", "p.b = String.new()", None),
    ] {
        let source = format!(
            "{VIEW_RECORD}fn probe(s: str, n: usize) -> String {{ s.to_string() }}\nfn dropit(take s: String) -> usize {{ s.len() }}\nfn main() {{ {OWNERS}\n    probe(text(pin(p.a)), {{ {action}; 1usize }})\n}}\n"
        );
        check_both(&format!("forwarding_nested_{name}"), &source, error);
        let named = source.replace("probe(text(pin(p.a))", "const r = pin(p.a); probe(text(r)");
        check_both(&format!("forwarding_named_{name}"), &named, error);
    }
}

#[test]
fn forwarding_discard_and_move_keep_the_returned_buffer() {
    let prefix = format!("{VIEW_RECORD}fn probe(s: str, n: usize) -> String {{ s.to_string() }}\nfn dropit(take s: String) -> usize {{ s.len() }}\nfn main() {{ {OWNERS}\n");
    for (name, stmt) in [
        ("take", "probe(text(pin(p.a)), dropit(take p.a))"),
        ("semi", "probe(text(pin(p.a)), { p.a = String.new(); 1usize });"),
        ("one_arm", "if true { probe(text(pin(p.a)), { p.a = String.new(); 1usize }) }"),
    ] {
        let source = format!("{prefix}    {stmt}\n}}\n");
        check_both(&format!("forwarding_discard_{name}"), &source, Some("E0603"));
    }
}

#[test]
fn forwarding_third_owned_operands_preserve_prior_holds() {
    for (name, third, mutation, error) in [
        ("string_new", "String.new()", "p.a = String.new()", Some("E0603")),
        ("block", "{ String.new() }", "p.a = String.new()", Some("E0603")),
        ("legal_sibling", "{ String.new() }", "p.b = String.new()", None),
    ] {
        let source = format!(
            "{VIEW_RECORD}fn probe(s: str, n: usize, extra: String) {{ println(s) }}\nfn main() {{ {OWNERS}\n    probe(text(p.a), {{ {mutation}; 1usize }}, {third})\n}}\n"
        );
        check_both(&format!("forwarding_third_{name}"), &source, error);
    }
}

#[test]
fn forwarding_two_field_pattern_preserves_each_origin() {
    for (name, pattern, changed, output, error) in [
        ("first_field", "(a, b)", "p.a", "a", Some("E0603")),
        ("second_field", "(a, b)", "p.b", "b", Some("E0603")),
        ("disjoint_sibling", "(a, _)", "p.b", "a", None),
    ] {
        let source = format!(
            "{VIEW_RECORD}fn main() {{ {OWNERS}\n    const {pattern} = (text(p.a), text(p.b)); {changed} = String.new(); println({output})\n}}\n"
        );
        check_both(&format!("forwarding_pattern_{name}"), &source, error);
    }
}

#[test]
fn forwarding_direct_and_nested_projections_keep_precise_origins() {
    for (name, projection, changed, error) in [
        ("direct_overlap", "v.s", "p.a", Some("E0603")),
        ("direct_sibling", "v.s", "p.b", None),
        ("nested_overlap", "q.0", "p.a", Some("E0603")),
        ("nested_sibling", "q.0", "p.b", None),
    ] {
        let binding = if name.starts_with("nested") { "const q = (v.s, 0);" } else { "" };
        let source = format!(
            "{VIEW_RECORD}fn main() {{ {OWNERS}\n    const v = V {{ s: text(p.a), other: text(p.b) }}; {binding} {changed} = String.new(); println({projection})\n}}\n"
        );
        check_both(&format!("forwarding_projection_{name}"), &source, error);
    }
}

#[test]
fn binding_loans_at_closure_creation() {
    let source = r#"fn main() {
    var s = "payload".to_string()
    const v = s.as_str()
    const f = () => s.clear()
    f()
    println(v)
}"#;
    check_both("closure_view", source, Some("E0601"));
    let after = source.replace("    println(v)\n", "").replace("const f", "println(v); const f");
    check_both("closure_after", &after, None);
    let shared = source
        .replace("const v = s.as_str()", "const c = () => s.clear()")
        .replace("() => s.clear()\n    f()", "() => println(s)\n    f()")
        .replace("println(v)", "c()");
    check_both("closure_shared", &shared, Some("E0602"));
}

#[test]
fn binding_loans_inside_closures() {
    let source = r#"fn main() {
    const f = () => {
        var t = "payload".to_string()
        const v = t.as_str()
        t = String.new()
        println(v)
    }
    f()
}"#;
    check_both("closure_inner", source, Some("E0603"));
    let after = source.replace("t = String.new()\n        println(v)", "println(v); t = String.new()");
    check_both("closure_inner_after", &after, None);
}

#[test]
fn binding_loans_on_nonmoving_patterns() {
    let source = r#"fn main() {
    var out: (u32, String)? = Some((5, "a".to_string()))
    if out is Some(x) {
        const old = std.mem.replace(mut out, None)
        println("{x.0} {x.1}")
    }
}"#;
    check_both("pattern_replace", source, Some("E0601"));
    let after = source
        .replace("        println(\"{x.0} {x.1}\")\n", "")
        .replace("const old", "println(x.1); const old");
    check_both("pattern_after", &after, None);
}

#[test]
fn binding_loans_start_only_on_the_taken_edge() {
    let source = r#"fn change(mut o: String?) -> bool { o = None; true }
fn main() {
    var o = Some("payload".to_string())
    if change(mut o) && o is Some(s) { println(s) }
}"#;
    check_both("pattern_before", source, None);
    let after = source.replace("change(mut o) && o is Some(s)", "o is Some(s) && change(mut o)");
    check_both("pattern_during", &after, Some("E0601"));
}

#[test]
fn binding_loans_in_a_closure_environment_are_simultaneous() {
    let source = r#"fn main() {
    var s = "payload".to_string()
    const v = s.as_str()
    const f = () => { s.clear(); println(v) }
    f()
}"#;
    check_both("captures_owner_first", source, Some("E0601"));
    let reversed = source.replace("s.clear(); println(v)", "println(v); s.clear()");
    check_both("captures_view_first", &reversed, Some("E0601"));
}

const SLOT: &str = r#"copy scoped struct V { x: str, y: str }
fn text(s: String) -> str { s.as_str() }
"#;

#[test]
fn alias_transfer_to_selected_parts() {
    for (slot, init, selected) in
        [("plain", "\"fixed\"", ""), ("field", "V { x: \"fixed\", y: \"other\" }", ".x")]
    {
        let prefix =
            format!("var s = \"payload\".to_string(); var v = {init}; mut ref w = v; w{selected} = text(s)");
        for (kind, body) in [
            ("let", "const (_, b) = (text(s), PART); READ"),
            ("match", "match (text(s), PART) { (_, b) => { READ } }"),
        ] {
            let body = body.replace("PART", &format!("v{selected}"));
            let name = format!("slot_{slot}_{kind}");
            let escape = format!(
                "{SLOT}fn leak() -> str {{ {prefix}; {} }}\nfn main() {{ println(leak()) }}",
                body.replace("READ", "b")
            );
            check_both(&format!("{name}_escape"), &escape, Some("E0613"));
            let source = format!("{SLOT}fn main() {{ {prefix}; {body} }}");
            check_both(&name, &source.replace("READ", "s = String.new(); println(b)"), Some("E0603"));
            check_both(
                &format!("{name}_last"),
                &source.replace("READ", "println(b); s = String.new()"),
                None,
            );
        }
    }
}

#[test]
fn alias_transfer_across_cleanup_and_arguments() {
    let prefix = r#"struct P { a: String, b: String }
fn show(s: str, n: i64) { println(s) }
fn main() {
    var p = P { a: "alpha".to_string(), b: "beta".to_string() }
    var v = V { y: text(p.b), x: text(p.a) }
"#;
    for (name, action) in [
        ("cleanup", "const t = { defer { WRITE }; v.x }; println(t)"),
        ("arg", "ref w = v; show(w.x, { WRITE; 1 })"),
        ("copy", "ref w = v; const x = w.x; WRITE; println(x)"),
        (
            "slot",
            "var t = \"fixed\"; mut ref w = t; w = text(p.a); const x = { defer { WRITE }; t }; println(x)",
        ),
    ] {
        for (field, error) in [("a", Some("E0603")), ("b", None)] {
            let source = format!("{SLOT}{prefix}    {action}\n}}\n")
                .replace("WRITE", &format!("p.{field} = String.new()"));
            check_both(&format!("alias_{name}_{field}"), &source, error);
        }
    }
}

#[test]
fn field_store_origins_follow_the_destination() {
    for (kind, write) in
        [("alias", "mut ref slot = pair.0; slot = s.as_str()"), ("direct", "pair.0 = s.as_str()")]
    {
        let prefix =
            format!("fn pick(a: str) -> str {{ var s = \"local\".to_string(); var pair = (a, a); {write}; ");
        for (case, tail, error) in [
            ("sibling", "pair.1", None),
            ("stored", "pair.0", Some("E0613")),
            ("copied", "pair.1 = pair.0; pair.1", Some("E0613")),
            ("whole", "pair = (a, s.as_str()); pair.1", Some("E0613")),
        ] {
            let source = format!("{prefix}{tail} }}\nfn main() {{ println(pick(\"okay\")) }}");
            check_both(&format!("field_store_{kind}_{case}"), &source, error);
        }
    }
}

#[test]
fn current_operand_and_continuation_require_independent_fields() {
    let prefix = "copy scoped struct V { x: str, y: str }\nfn text(s: String) -> str { s.as_str() }\nfn reset(mut s: String) -> usize { s = String.new(); 0 }\nfn show(n: usize, s: str) { println(s) }\nfn main() {\n    var a = \"first payload\".to_string()\n    var b = \"second payload\".to_string()\n    const v = V { x: text(a), y: text(b) }\n";
    for (name, body, error) in [
        ("operand_const_bad", "    show(reset(mut a), v.x); println(v.y)\n", Some("E0601")),
        ("operand_const_alone_bad", "    show(reset(mut a), v.x)\n", Some("E0601")),
        ("operand_const_ok", "    show(reset(mut a), v.y); println(v.y)\n", None),
        ("operand_sum_bad", "    const n = reset(mut a) + v.x.len(); println(v.y)\n", Some("E0601")),
        ("operand_sum_ok", "    const n = reset(mut a) + v.y.len(); println(v.y)\n", None),
    ] {
        let source = format!("{prefix}{body}}}\n");
        check_both(name, &source, error);
    }
}

#[test]
fn alias_stores_replace_only_the_written_descriptor() {
    let prefix = "copy scoped struct V { x: str, y: str }\nfn text(s: String) -> str { s.as_str() }\nfn consume(t: str, n: usize) { println(t) }\nfn main() {\n    var a = \"first payload\".to_string()\n    var b = \"second payload\".to_string()\n    var v = V { y: text(b), x: text(a) }\n";
    for (name, body, error) in [
        ("operand_swap_bad", "    mut ref w = v; w.y = w.x; a.clear(); println(v.y)\n", Some("E0601")),
        ("operand_swap_ok", "    mut ref w = v; w.y = w.x; b.clear(); println(v.y)\n", None),
        ("operand_alias_bad", "    ref r = v; a.clear(); println(r.x)\n", Some("E0601")),
        ("operand_alias_ok", "    ref r = v; a.clear(); println(r.y)\n", None),
        (
            "operand_slot_bad",
            "    mut ref w = v.y; w = text(a); ref r = v; a.clear(); println(r.y)\n",
            Some("E0601"),
        ),
        ("operand_slot_ok", "    mut ref w = v.y; w = text(a); ref r = v; b.clear(); println(r.y)\n", None),
        (
            "operand_slot_disjoint",
            "    mut ref w = v.y; w = text(a); ref r = v; b.clear(); println(r.x)\n",
            None,
        ),
        ("operand_slice_bad", "    consume(text(a)[..], { a.clear(); 0usize })\n", Some("E0601")),
        ("operand_slice_ok", "    consume(text(a)[..], { b.clear(); 0usize })\n", None),
    ] {
        let source = format!("{prefix}{body}}}\n");
        check_both(name, &source, error);
    }
}

#[test]
fn alias_reads_and_pending_arguments_retain_backing() {
    for (name, source, error) in [
        (
            "operand_scalar_read",
            "fn text(x: String) -> str { x.as_str() }\nfn main() { var s = \"hello\".to_string(); var v = \"tag\"; mut ref w = v; w = text(s); s = String.new(); println(w) }",
            Some("E0603"),
        ),
        (
            "operand_field_read",
            "fn text(x: String) -> str { x.as_str() }\ncopy scoped struct V { x: str, y: str }\nfn main() { var s = \"hello\".to_string(); var v = V { x: \"tag\", y: \"second\" }; mut ref w = v; w.x = text(s); s = String.new(); println(w.x) }",
            Some("E0603"),
        ),
        (
            "operand_record_arg",
            "fn text(s: String) -> str { s.as_str() }\ncopy struct Tag { x: i64 }\nfn useit(v: str, n: i64, a: Tag) { println(v) }\nfn main() { var s = \"some text which is not static\".to_string(); const t = Tag { x: 1 }; useit(text(s), { s = String.new(); 1 }, t); }",
            Some("E0603"),
        ),
        (
            "operand_closure_arg",
            "fn text(s: String) -> str { s.as_str() }\nfn useit(v: str, n: i64, a: fn()) { println(v) }\nfn main() { var s = \"some text which is not static\".to_string(); useit(text(s), { s = String.new(); 1 }, () => println(\"x\")); }",
            Some("E0603"),
        ),
    ] {
        check_both(name, source, error);
    }
}

#[test]
fn scoped_array_slice_argument_keeps_its_origin_live() {
    let prefix = r#"struct P { owner: String, other: String }
fn use_slice(xs: [str], n: usize) { println(xs[0]) }
fn wipe(mut s: String) -> usize { s.clear(); 0 }
fn main() {
    var s = "abcdefghijklmnopqrstuvwxyz0123456789".to_string()
    var values = ["x", "y"]
    values[0] = s.as_str()
"#;
    for (name, statements, error) in [
        (
            "scoped_array_pinned_regression",
            "wipe(mut s); use_slice(values[..], 0)",
            Some("E0601"),
        ),
        (
            "scoped_array_idxstore_regression",
            "s.push_str(\"zzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzz\"); use_slice(values[..], 0)",
            Some("E0601"),
        ),
        (
            "scoped_array_later_argument_conflict",
            "use_slice(values[..], wipe(mut s))",
            Some("E0601"),
        ),
        (
            "scoped_array_last_use_control",
            "use_slice(values[..], 0); s.clear()",
            None,
        ),
        (
            "scoped_array_disjoint_field_control",
            "var p = P { owner: \"second\".to_string(), other: \"safe\".to_string() }; values[1] = p.owner.as_str(); use_slice(values[..], wipe(mut p.other))",
            None,
        ),
        (
            "scoped_array_whole_replacement_control",
            "values = [\"new\", \"array\"]; s.clear(); use_slice(values[..], 0)",
            None,
        ),
        (
            "scoped_array_pending_replacement",
            "use_slice(values[..], { values = [\"new\", \"array\"]; 0 })",
            Some("E0603"),
        ),
    ] {
        let source = format!("{prefix}    {statements}\n}}\n");
        check_both(name, &source, error);
    }
}

const TEXT_STORE: &str = r#"fn view(s: String) -> str { s.as_str() }
fn run() {
    var s = "violet blooms and sage".to_string()
"#;

#[test]
fn collection_selected_element_keeps_the_stored_view() {
    for (name, body, error) in [
        ("push", "s = String.new(); println(a[0])", Some("E0603")),
        ("packed", "const (_, v) = (view(s), a[0]); s = String.new(); println(v)", Some("E0603")),
        ("match", "match (view(s), a[0]) { (_, v) => { s = String.new(); println(v) } }", Some("E0603")),
        ("some", "if (view(s), Some(a[0])) is (_, Some(v)) { s = String.new(); println(v) }", Some("E0603")),
        ("pop", "const (_, v) = (view(s), a.pop().unwrap()); s = String.new(); println(v)", Some("E0603")),
        ("last", "const (_, v) = (view(s), a[0]); println(v); s = String.new()", None),
    ] {
        let source = format!(
            "{TEXT_STORE}    var a = List[str].new(); a.push(view(s)); {body}\n}}\nfn main() {{ run() }}\n"
        );
        check_both(&format!("stored_{name}"), &source, error);
        check_both(
            &format!("static_{name}"),
            &source.replace("a.push(view(s))", "a.push(\"permanent\")"),
            None,
        );
    }
}

#[test]
fn collection_selected_element_cannot_escape() {
    let source = r#"fn leak() -> str {
    var s = "juniper berries".to_string()
    var a = List[str].new(); a.push(view(s))
    const (_, v) = (view(s), a[0]); v
}
fn view(s: String) -> str { s.as_str() }
fn main() { println(leak()) }"#;
    check_both("stored_escape", source, Some("E0613"));
}

#[test]
fn collection_fill_keeps_the_loan_through_discard() {
    for (name, sig, last) in
        [("ordinary", "", "println(v)"), ("contract", " -> ()\n    ensures true\n", "v.to_string()")]
    {
        let source = format!("fn test(){sig} {{ var s = \"leaf\".to_string(); var a = [\"fixed\"]; a.fill(s.as_str()); const (_, v) = (s.as_str(), a[0]); s = String.new(); {last} }}\nfn main() {{ test() }}");
        check_both(&format!("filled_{name}"), &source, Some("E0603"));
        check_both(
            &format!("filled_static_{name}"),
            &source.replace("a.fill(s.as_str())", "a.fill(\"fixed\")"),
            None,
        );
    }
}

#[test]
fn collection_pending_and_replaced_descriptors() {
    let prefix = r#"struct Duo { x: String, y: String }
fn view(s: String) -> str { s.as_str() }
fn run() {
    var d = Duo { x: "redbridge".to_string(), y: "blue".to_string() }
"#;
    for (name, extra, body) in [
        (
            "take",
            "fn see(v: str, i: i64, take z: String) { println(v) }",
            "var z = String.new(); see(view(d.x), { d.x = String.new(); 1 }, take z)",
        ),
        (
            "named",
            "fn see(v: str, i: i64, z: fn()) { println(v) }",
            "const cb = () => println(\"ok\"); see(view(d.x), { d.x = String.new(); 1 }, cb)",
        ),
        (
            "old",
            "",
            "var a = view(d.x); const b = std.mem.replace(mut a, \"z\"); d.x = String.new(); println(b)",
        ),
        ("list", "", "var a = List[str].new(); a.push(view(d.x)); d.x = String.new(); println(a[0])"),
    ] {
        let source = format!("{extra}\n{prefix}    {body}\n}}\nfn main() {{ run() }}");
        check_both(&format!("descriptor_{name}"), &source, Some("E0603"));
        check_both(&format!("descriptor_side_{name}"), &source.replace("d.x =", "d.y ="), None);
    }
}

#[test]
fn collection_copies_text_not_the_iteration_slot() {
    let literal = r#"fn f(mut v: List[str], s: str) { for o in ["+", "-"] { v.push(o) } }
fn main() {}"#;
    check_both("iteration_literal", literal, None);
    check_both("iteration_param", &literal.replace("\"+\"", "s"), Some("E0610"));
    let separate = r#"fn see(mut v: List[str], take s: str) { println(s) }
fn f(mut v: List[str], s: str) { see(mut v, s) }
fn main() {}"#;
    check_both("list_arg_not_stored", separate, None);
}

#[test]
fn collection_index_retains_aliased_elements() {
    for write in ["w[0] = view(s)", "w.fill(view(s))"] {
        let name = if write.contains("fill") { "fill" } else { "index" };
        let src = format!("{TEXT_STORE} var a = [\"x\", \"y\"]; mut ref w = a; {write}; s = String.new(); println(w[0])\n}}\nfn main() {{ run() }}");
        check_both(&format!("array_alias_{name}"), &src, Some("E0603"));
        let last = src.replace("s = String.new(); println(w[0])", "println(w[0]); s = String.new()");
        check_both(&format!("array_alias_last_{name}"), &last, None);
    }
}

#[test]
fn collection_iteration_copies_projected_backing() {
    let src = r#"struct D { x: String, y: String }
fn main() {
    var d = D { x: "text".to_string(), y: String.new() }
    var out = List[str].new()
    const a = [d.x.as_str()]
    for o in a { out.insert(0usize, o) }
    d.x = String.new()
    println(out[0])
}"#;
    check_both("insert_element", src, Some("E0603"));
    check_both("insert_element_side", &src.replace("d.x =", "d.y ="), None);
}

#[test]
fn stored_element_selected_after_mutation() {
    for (name, store, read) in [
        ("iter_array", "var a = [\"fixed\"]; for u in mut a { u = view(s) }", "a[0]"),
        ("iter_list", "var a = List[str].new(); a.push(\"fixed\"); for u in mut a { u = view(s) }", "a[0]"),
        ("map_get", "var a = Map[i64, str].new(); a.insert(1, view(s))", "a.get(1).unwrap()"),
        ("map_remove", "var a = Map[i64, str].new(); a.insert(1, view(s))", "a.remove(1).unwrap()"),
    ] {
        let src = format!("{TEXT_STORE} {store}; const (_, v) = (view(s), {read}); s = String.new(); println(v)\n}}\nfn main() {{ run() }}");
        check_both(&format!("stored_element_{name}"), &src, Some("E0603"));
        let last = src.replace("s = String.new(); println(v)", "println(v); s = String.new()");
        check_both(&format!("stored_element_last_{name}"), &last, None);
    }
}

#[test]
fn stored_element_cannot_escape_via_second_iteration() {
    for (name, body) in [
        ("simple", "for u in mut a { u = s.as_str() }; var v = \"\"; for t in a { v = t }; v"),
        ("copy", "for u in mut a { u = s.as_str() }; var v = \"\"; for t in a { v = t }; const w = v; w"),
        ("replace", "for u in mut a { const _ = std.mem.replace(mut u, s.as_str()) }; a[0]"),
        ("field", "var b = [(\"fixed\", 0)]; for u in mut b { u.0 = s.as_str() }; b[0].0"),
    ] {
        let src = format!("fn leak() -> str {{ var s = String.new(); var a = [\"fixed\"]; {body} }}\nfn main() {{ println(leak()) }}");
        check_both(&format!("stored_escape_{name}"), &src, Some("E0613"));
    }
}

#[test]
fn stored_element_respects_destination_lifetime() {
    let body = r#"var a = ["init"]; for u in mut a { u = s.as_str() }; for t in a { saved = t }"#;
    let inner = format!(
        "fn main() {{ var saved = \"\"; if true {{ var s = String.new(); {body} }}; println(saved) }}"
    );
    check_both("stored_inner", &inner, Some("E0614"));
    let outer = format!("fn main() {{ var saved = \"\"; var s = String.new(); if true {{ {body} }}; s = String.new(); println(saved) }}");
    check_both("stored_outer", &outer, Some("E0603"));
    let caller = "fn put(mut a: [str; 1], s: str) { for u in mut a { u = s } }\nfn main() {}";
    check_both("stored_caller", caller, Some("E0610"));
    let key = "fn put(mut a: Map[str, i64], s: str) { a.insert(s, 0); }\nfn main() {}";
    check_both("stored_key", key, Some("E0610"));
}

const EXCHANGE_PREFIX: &str = r#"copy scoped struct V { x: str }
fn edit(mut a: V) -> mut ref V { a }
fn text(s: String) -> str { s.as_str() }
"#;

#[test]
fn exchange_returned_and_swapped_operands() {
    for (name, setup, read) in [
        ("returned", r#"var a = V { x: "init" }; const w = edit(mut a); w.x = text(s)"#, "a.x"),
        ("swap", r#"var a = "init"; var b = text(s); std.mem.swap(mut a, mut b)"#, "a"),
        ("array", r#"var a = ["init"]; var b = [text(s)]; std.mem.swap(mut a, mut b)"#, "a[0]"),
    ] {
        let start = format!(
            r#"{EXCHANGE_PREFIX}fn main() {{
            var s = "a long string that owns its storage".to_string()
            {setup}
        "#
        );
        let pair = format!("{start}const (_, t) = (text(s), {read}); ");
        check_both(
            &format!("exchange_bare_{name}"),
            &format!("{start}s = String.new(); println({read}) }}"),
            Some("E0603"),
        );
        check_both(
            &format!("exchange_pair_{name}"),
            &format!("{pair}s = String.new(); println(t) }}"),
            Some("E0603"),
        );
        check_both(&format!("exchange_last_{name}"), &format!("{pair}println(t); s = String.new() }}"), None);
    }
}

#[test]
fn exchange_swap_escape_and_caller_cases() {
    let cases = [
        (
            "exchange_escape_array",
            r#"fn work() -> str {
    var s = "a long string that owns its storage".to_string()
    var a = ["init"]; var b = [text(s)]; std.mem.swap(mut a, mut b); var out = ""; for u in a { out = u }; out
}
fn main() { println(work()) }"#,
            Some("E0613"),
        ),
        (
            "exchange_leak_array",
            r#"fn work() -> str {
    var s = "a long string that owns its storage".to_string()
    var a = ["init"]; var b = [text(s)]; std.mem.swap(mut a, mut b)
    const (_, t) = (text(s), a[0])
    t
}
fn main() { println(work()) }"#,
            Some("E0613"),
        ),
        (
            "exchange_escape_returned",
            r#"fn work() -> str {
    var s = "a long string that owns its storage".to_string()
    var a = V { x: "init" }; const w = edit(mut a); w.x = text(s)
    const (_, t) = (text(s), a.x)
    t
}
fn main() { println(work()) }"#,
            Some("E0613"),
        ),
        (
            "exchange_escape_swap",
            r#"fn work() -> str {
    var s = "a long string that owns its storage".to_string()
    var a = "init"; var b = text(s); std.mem.swap(mut a, mut b)
    const (_, t) = (text(s), a)
    t
}
fn main() { println(work()) }"#,
            Some("E0613"),
        ),
        (
            "exchange_ref_escape",
            r#"fn work() -> str {
    var s = "a long string that owns its storage".to_string()
    var a = V { x: "init" }; const w = edit(mut a); w.x = text(s); a.x
}
fn main() { println(work()) }"#,
            Some("E0613"),
        ),
        (
            "exchange_escape_match",
            r#"fn work() -> str {
    var s = "local string allocated here".to_string()
    var a = "fixed"
    var b = s.as_str()
    std.mem.swap(mut a, mut b)
    match (s.as_str(), a) { (_, x) => x }
}
fn main() { println(work()) }"#,
            Some("E0613"),
        ),
        (
            "exchange_swap_into_caller",
            r#"fn work(mut dest: str) {
    var s = "a long string that owns its storage".to_string()
    var b = text(s); std.mem.swap(mut dest, mut b)
}
fn main() { var x = ""; work(mut x); println(x) }"#,
            Some("E0610"),
        ),
    ];
    for (name, body, error) in cases {
        check_both(name, &format!("{EXCHANGE_PREFIX}{body}"), error);
    }
}

#[test]
fn exchange_list_clear_and_extracted_text() {
    let cleared = r#"fn main() { var s = "long storage that goes away".to_string(); var a = List[str].new(); a.push(s.as_str()); a.clear(); s = String.new(); println("{a.len()}") }"#;
    check_both("exchange_clear_after_push", cleared, None);

    let extracted = r#"fn main() {
    var s = "long storage that goes away".to_string()
    var a = List[str].new(); a.push(s.as_str())
    const v = a[0]
    a.clear(); s = String.new(); println(v)
}"#;
    check_both("exchange_extracted_survives_clear", extracted, Some("E0603"));
}

#[test]
fn exchange_swap_escape_pair_forms() {
    let escape_match = r#"fn work() -> str {
    var s = "local string allocated here".to_string()
    var a = "fixed"
    var b = s.as_str()
    std.mem.swap(mut a, mut b)
    const (_, x) = (s.as_str(), a); x
}
fn main() { println(work()) }"#;
    check_both("exchange_escape_pair", escape_match, Some("E0613"));
    let literal = escape_match.replace("(s.as_str(), a)", "(s.as_str(), b)");
    check_both("exchange_static_pair", &literal, None);
    let reswap = literal.replace("    const (_, x)", "    std.mem.swap(mut b, mut a); const (_, x)");
    check_both("exchange_reswap_pair", &reswap, Some("E0613"));
}

#[test]
fn exchange_returned_projection_and_alternatives() {
    let start = format!(
        r#"{EXCHANGE_PREFIX}fn choose(mut a: V, mut b: V, c: bool) -> mut ref V {{
        if c {{ a }} else {{ b }}
    }}
    fn main() {{
        var s = String.new()
        var p = (V {{ x: "" }}, V {{ x: "" }})
    "#
    );
    for (name, call, field, error) in [
        ("sibling", "edit(mut p.0)", 1, None),
        ("same", "edit(mut p.0)", 0, Some("E0603")),
        ("left", "choose(mut p.0, mut p.1, true)", 0, Some("E0603")),
        ("right", "choose(mut p.0, mut p.1, false)", 1, Some("E0603")),
    ] {
        let source =
            format!("{start}const w = {call}; w.x = text(s); s = String.new(); println(p.{field}.x) }}");
        check_both(&format!("exchange_project_{name}"), &source, error);
    }
}

#[test]
fn exchange_clear_distinguishes_slots_and_buffers() {
    let start = r#"fn main() {
        var s = String.new()
        var a = List[str].new()
        a.push(s.as_str())
    "#;
    for (name, body, error) in [
        ("copy", "const t = a[0]; a.clear(); println(t)", None),
        ("slot", "ref t = a[0]; a.clear(); println(t)", Some("E0601")),
        ("before", "s = String.new(); a.clear()", Some("E0603")),
        ("refill", "a.clear(); a.push(s.as_str()); s = String.new(); println(a[0])", Some("E0603")),
        ("maybe", "if s.len() > 0 { a.clear() }; s = String.new(); println(\"{a.len()}\")", Some("E0603")),
    ] {
        check_both(&format!("exchange_clear_{name}"), &format!("{start}{body} }}"), error);
    }
}
