const TEXT: &str = "fn text(s: String) -> str { s.as_str() }\n";

#[test]
fn captured_descriptor_provenance() {
    let cases = [
        (
            "capture",
            "fn main() { var s = \"hello\".to_string(); const v = text(s); const f = () => println(v); s = String.new(); f() }",
            Some("E0603"),
        ),
        (
            "capfield",
            "copy scoped struct V { x: str, y: str }\nfn main() { var s = \"hello\".to_string(); const v = V { x: text(s), y: \"\" }; const f = () => println(v.x); s = String.new(); f() }",
            Some("E0603"),
        ),
        (
            "capalias",
            "fn main() { var s = \"hello\".to_string(); ref w = s; const f = () => println(w); s = String.new(); f() }",
            Some("E0603"),
        ),
        (
            "ok_capture_last_use",
            "fn main() { var s = \"hello\".to_string(); const v = text(s); const f = () => println(v); f(); s = String.new() }",
            None,
        ),
        (
            "ok_disjoint_field",
            "copy scoped struct V { x: str, y: str }\nfn main() { var s = \"hello\".to_string(); var other = \"world\".to_string(); const v = V { x: text(s), y: \"\" }; const f = () => println(v.x); other = String.new(); f() }",
            None,
        ),
    ];
    for (name, body, error) in cases {
        super::check_both(name, &format!("{TEXT}{body}\n"), error);
    }
}

#[test]
fn constructor_and_replace_keep_descriptor_effects() {
    let bad = [
        (
            "closure",
            "fn main() { var s = \"some text which is not static\".to_string(); const v = text(s); const f = () => v; const (_, b) = (text(s), f()); s = String.new(); println(b) }",
        ),
        (
            "wrapped",
            "fn main() { var s = \"some text which is not static\".to_string(); const v = text(s); const f = () => println(v); const (_, b) = (text(s), f); s = String.new(); b() }",
        ),
        (
            "replace",
            "fn main() { var s = \"some text which is not static\".to_string(); var v = \"tag\"; const old = std.mem.replace(mut v, text(s)); const (_, b) = (text(s), v); s = String.new(); println(b) }",
        ),
        (
            "closure_bare",
            "fn main() { var s = \"some text which is not static\".to_string(); const v = text(s); const f = () => v; const b = f(); s = String.new(); println(b) }",
        ),
        (
            "wrapped_bare",
            "fn main() { var s = \"some text which is not static\".to_string(); const v = text(s); const f = () => println(v); const b = f; s = String.new(); b() }",
        ),
        (
            "replace_bare",
            "fn main() { var s = \"some text which is not static\".to_string(); var v = \"tag\"; const old = std.mem.replace(mut v, text(s)); s = String.new(); println(v) }",
        ),
    ];
    for (name, body) in bad {
        super::check_both(name, &format!("{TEXT}{body}\n"), Some("E0603"));
    }

    let good = [
        (
            "ok_closure",
            "fn main() { var s = \"some text which is not static\".to_string(); const v = text(s); const f = () => v; const (_, b) = (text(s), f()); println(b); s = String.new() }",
        ),
        (
            "ok_wrapped",
            "fn main() { var s = \"some text which is not static\".to_string(); const v = text(s); const f = () => println(v); const (_, b) = (text(s), f); b(); s = String.new() }",
        ),
        (
            "ok_replace",
            "fn main() { var s = \"some text which is not static\".to_string(); var v = \"tag\"; const old = std.mem.replace(mut v, text(s)); println(v); s = String.new() }",
        ),
    ];
    for (name, body) in good {
        super::check_both(name, &format!("{TEXT}{body}\n"), None);
    }
}

#[test]
fn closure_captures_retain_owned_roots() {
    let prefix = r#"struct P { a: String, b: String }
struct O { p: P, z: i64 }
fn text(s: String) -> str { s.as_str() }
fn main() {
    var o = O { p: P { a: "owned buffer".to_string(), b: String.new() }, z: 0 }
"#;
    for (name, body, error) in [
        ("read", "const f = () => println(o.p.a); o.p.a = String.new(); f()", Some("E0603")),
        (
            "copy",
            "const f = () => o.p.a.clear(); const c = f; const v = text(o.p.a); c(); println(v)",
            Some("E0602"),
        ),
        ("var", "var f = () => o.p.a.clear(); const v = text(o.p.a); f(); println(v)", Some("E0602")),
        (
            "field",
            "const f = () => o.p.a.as_str(); const v = f(); o.p.a = String.new(); println(v)",
            Some("E0603"),
        ),
        ("last", "const f = () => o.p.a.clear(); f(); const v = text(o.p.a); println(v)", None),
    ] {
        super::check_both(&format!("closure_root_{name}"), &format!("{prefix}{body} }}"), error);
    }
}

#[test]
fn pattern_alias_holds_storage_and_payload() {
    let prefix = r#"scoped struct V { x: str }
fn eat(take x: String) {}
fn change(mut s: String) -> bool { s = String.new(); true }
fn main() {
    var s = "owned backing payload".to_string()
    var a = Some(V { x: s.as_str() })
"#;
    for (name, body, error) in [
        ("owner", "s = String.new(); println(w.x)", Some("E0603")),
        ("slot", "a = None; println(w.x)", Some("E0603")),
        ("copy", "const t = w.x; s = String.new(); println(t)", Some("E0603")),
        ("move", "eat(take s); println(w.x)", Some("E0603")),
        ("loop", "for _ in 0..1 { s = String.new(); w.x.to_string() }", Some("E0603")),
        ("last", "println(w.x); s = String.new()", None),
    ] {
        let source = format!("{prefix}if a is Some(w) {{ {body} }} }}");
        super::check_both(&format!("payload_{name}"), &source, error);
    }
    let guard = "if a is Some(w) && change(mut s) { println(w.x) }";
    let defer = "match a { Some(w) => { defer { println(w.x) }; s = String.new() }, None => {} }";
    super::check_both("payload_guard", &format!("{prefix}{guard} }}"), Some("E0601"));
    super::check_both("payload_defer", &format!("{prefix}{defer} }}"), Some("E0603"));
}

#[test]
fn pattern_alias_holds_projected_backing() {
    let source = r#"scoped struct V { x: str }
struct P { n: String, other: String }
fn main() {
    var s = P { n: "a distinctly long string".to_string(), other: String.new() }
    const a = Some(V { x: s.n.as_str() })
    if a is Some(w) { s.n = String.new(); println(w.x) }
}"#;
    super::check_both("payload_field", source, Some("E0603"));
    super::check_both("payload_sibling", &source.replace("s.n =", "s.other ="), None);
    let slice = r#"scoped struct V { x: [String] }
fn main() {
    var a = List[String].new()
    a.push("a distinctly long string".to_string())
    const b = Some(V { x: a[..] })
    if b is Some(w) { a.clear(); println(w.x[0]) }
}"#;
    super::check_both("payload_slice", slice, Some("E0601"));
}

#[test]
fn stores_on_every_branch_replace_a_descriptor() {
    let prefix = r#"copy scoped struct D { x: str, y: str }
fn main() {
    var a = "alpha".to_string()
    var b = "beta".to_string()
    var d = D { x: a.as_str(), y: b.as_str() }
    var v = a.as_str()
"#;
    let field = "if a.len() > 1 { d.x = d.y } else { d.x = \"hi\" }";
    let mixed = "if b.len() > 1 { d = D { x: \"p\", y: \"q\" } } else { d.x = \"r\" }";
    let text = "match b.len() { 0 => { v = \"x\" }, _ => { v = b.as_str() } }";
    for (name, branch, owner, read, error) in [
        ("field_old", field, "a", "d.x", None),
        ("field_new", field, "b", "d.x", Some("E0603")),
        ("one_arm", "if b.len() > 1 { d.x = d.y }", "a", "d.x", Some("E0603")),
        ("mixed_old", mixed, "a", "d.x", None),
        ("mixed_sibling", mixed, "b", "d.y", Some("E0603")),
        ("text_old", text, "a", "v", None),
        ("text_new", text, "b", "v", Some("E0603")),
        ("text_kept", "match b.len() { 0 => { v = \"x\" }, _ => {} }", "a", "v", Some("E0603")),
        (
            "deferred",
            "if b.len() > 1 { defer { d.x = a.as_str() }; d.x = \"p\" } else { d.x = \"r\" }",
            "a",
            "d.x",
            Some("E0603"),
        ),
    ] {
        let source = format!("{prefix}    {branch}\n    {owner} = String.new()\n    println({read})\n}}\n");
        super::check_both(&format!("join_{name}"), &source, error);
    }
}

#[test]
fn nested_field_stores_replace_only_their_member() {
    let prefix = r#"copy scoped struct D { x: str, y: str }
fn main() {
    var a = "alpha".to_string()
    var b = "beta".to_string()
    var t = (D { x: a.as_str(), y: b.as_str() }, 1, a.as_str())
    t.2 = "z"
"#;
    let copy = "t.0.x = t.0.y";
    let inner = "t.0 = D { x: t.0.y, y: \"q\" }";
    let branch = "if b.len() > 1 { t.0.x = \"p\" } else { t.0 = D { x: \"q\", y: \"r\" } }";
    for (name, store, owner, read, error) in [
        ("text", "t.0.x = \"hi\"", "a", "t.0.x", None),
        ("copy_old", copy, "a", "t.0.x", None),
        ("copy_new", copy, "b", "t.0.x", Some("E0603")),
        ("kept", "t.0.y = \"hi\"", "a", "t.0.x", Some("E0603")),
        ("outer_sibling", "t.2 = \"y\"", "a", "t.0.x", Some("E0603")),
        ("inner_old", inner, "a", "t.0.x", None),
        ("inner_new", inner, "b", "t.0.x", Some("E0603")),
        ("inner_dropped", inner, "b", "t.0.y", None),
        ("branch_old", branch, "a", "t.0.x", None),
        ("branch_sibling", branch, "b", "t.0.y", Some("E0603")),
        ("one_arm", "if b.len() > 1 { t.0.x = \"p\" }", "a", "t.0.x", Some("E0603")),
        ("part_old", "t.0.x = \"p\"; const c = t.0", "a", "c.x", None),
        ("part_new", "t.0.x = \"p\"; const c = t.0", "b", "c.y", Some("E0603")),
        ("back", "t.0.x = \"p\"; t.0.x = a.as_str()", "a", "t.0.x", Some("E0603")),
    ] {
        let source = format!("{prefix}    {store}\n    {owner} = String.new()\n    println({read})\n}}\n");
        super::check_both(&format!("nested_{name}"), &source, error);
    }
}
