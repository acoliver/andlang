//! Rust stage0 regressions for [stmt.expr], independent of the selected milestone.
mod fixtures;

use fixtures::compiler::stage0;

fn check(name: &str, text: &str, status: i32) -> String {
    let path = std::path::Path::new(env!("CARGO_TARGET_TMPDIR"))
        .join(format!("discard_{name}_{}.and", std::process::id()));
    std::fs::write(&path, text).unwrap();
    let out = stage0().args(["check", "--error-format=short"]).arg(&path).output().unwrap();
    let stderr = String::from_utf8(out.stderr).unwrap();
    assert_eq!(out.status.code(), Some(status), "{text}\n{stderr}");
    stderr
}

#[test]
fn a_discard_does_not_constrain_later_inference() {
    for context in ["", "defer", "if true", "while false"] {
        for semi in ["", ";"] {
            let src = format!(
                "fn main() {{ var xs = List.new(); {context} {{ xs.pop().expect(\"empty\"){semi} }}; xs.push(1) }}"
            );
            let err = check("inference", &src, 0);
            assert!(err.is_empty(), "{src}\n{err}");
        }
    }
}

#[test]
fn a_later_constraint_can_reveal_an_ignored_result() {
    for semi in ["", ";"] {
        let src = format!(
            r#"fn read() -> Result[i64, String] {{ Ok(1) }}
fn main() {{
    var x = None
    defer {{ x.expect("empty"){semi} }}
    x = Some(read())
}}"#
        );
        let err = check("ignored", &src, 0);
        assert_eq!(fixtures::diagnostics(&err), ["W1001 at 4:13"], "{err}");
    }
}

#[test]
fn a_closure_must_expect_unit_before_its_body_is_checked() {
    let src = "fn apply[T](f: fn() -> T) -> T { f() }\n\
               fn main() { const x = apply(() => { if true { return }; 42 }); const _ = x }";
    let err = check("generic", src, 1);
    assert_eq!(fixtures::diagnostics(&err), ["E0401 at 2:35"], "{err}");
    let src = "fn main() { const f: fn() = () => { if true { return }; 42 }; f() }";
    assert!(check("expected", src, 0).is_empty());
}

#[test]
fn a_discard_hint_does_not_suggest_an_inference_class_as_a_type() {
    let src = "fn f() ensures true { 42 }\nfn main() { f() }";
    let err = check("contract", src, 0);
    assert_eq!(fixtures::diagnostics(&err), ["W0501 at 1:23"], "{err}");
    assert!(!err.contains("-> integer"), "{err}");
}

#[test]
fn rust_checks_the_shared_discard_diagnostics() {
    for (file, status) in [
        ("tests/check/discarded_tail_warnings.and", 0),
        ("tests/compile_fail/stmt/discarded_tail_errors.and", 1),
    ] {
        let path = fixtures::root().join(file);
        let headers = fixtures::headers(&path).unwrap();
        fixtures::check_diagnostics(stage0(), &path, &headers, status).unwrap();
    }
}

#[test]
fn a_discard_neither_hints_branches_nor_moves_a_nested_borrow() {
    for semi in ["", ";"] {
        let src = format!(
            r#"enum Color {{ Red, Blue }}
fn inspect(x: String) {{ {{ x }}{semi} }}
fn main() {{
    const f: fn() = () => {{ if true {{ Color.Red }} else {{ .Blue }}{semi} }}
    f()
    inspect("x".to_string())
    if true {{ Color.Red }} else {{ .Blue }}{semi}
}}"#
        );
        let err = check("whole", &src, 0);
        assert!(err.is_empty(), "{src}\n{err}");
    }
}

#[test]
fn discarding_a_call_still_requires_a_concrete_instance() {
    for semi in ["", ";"] {
        let src = format!("fn make[T]() -> T {{ loop {{}} }}\nfn main() {{ if false {{ make(){semi} }} }}");
        let err = check("unresolved", &src, 1);
        assert_eq!(fixtures::diagnostics(&err), ["E0404 at 2:24"], "{err}");
        let typed = src.replace("make()", "make[i64]()");
        assert!(check("specialized", &typed, 0).is_empty());
    }
}

#[test]
fn discarded_unresolved_array_literals_are_reported_after_inference() {
    for semi in ["", ";"] {
        let src = format!("fn main() {{ if true {{ []{semi} }} }}");
        let err = check("array_tail", &src, 1);
        assert_eq!(fixtures::diagnostics(&err), ["E0404 at 1:23"], "{err}");
    }

    let src = "fn main() { const xs: [i64; 0] = [] }";
    assert!(check("array_context", src, 0).is_empty());

    let src = "fn main() { var xs = [] }";
    let err = check("array_local", src, 1);
    assert_eq!(fixtures::diagnostics(&err), ["E0404 at 1:17"], "{err}");
    assert!(err.contains("the type of `xs` cannot be inferred"), "{err}");
}

#[test]
fn discarded_nested_inference_is_reported_but_typed_values_are_accepted() {
    for value in ["() => loop {}", "loop { break panic(\"x\") }"] {
        for semi in ["", ";"] {
            let src = format!("fn main() {{ if true {{ {value}{semi} }} }}");
            let err = check("nested_discard", &src, 1);
            assert_eq!(fixtures::diagnostics(&err), ["E0404 at 1:23"], "{src}\n{err}");
        }
    }

    for src in ["fn main() { const f: fn() = () => loop {} }", "fn main() { if true { loop { break () } } }"]
    {
        let err = check("typed_discard", src, 0);
        assert!(err.is_empty(), "{src}\n{err}");
    }
}

#[test]
fn a_parenthesized_result_keeps_the_statement_span() {
    let src = "fn f() -> Result[i64, String] { Ok(1) }\nfn main() { (f()); defer { (f()) } }";
    let err = check("parentheses", src, 0);
    assert_eq!(fixtures::diagnostics(&err), ["W1001 at 2:13", "W1001 at 2:28"], "{err}");
}

#[test]
fn nested_inference_errors_stay_on_the_binding() {
    for semi in ["", ";"] {
        let src =
            format!(r#"fn main() {{ var xs = List.new(); if false {{ xs.pop().expect("empty"){semi} }} }}"#);
        let err = check("nested", &src, 1);
        assert_eq!(fixtures::diagnostics(&err), ["E0404 at 1:17"], "{err}");
        assert!(err.contains("the type of `xs`"), "{err}");
    }
    let src = "fn make[T]() -> T { loop {} }\nfn main() { var xs = List.new();\n    make() }";
    let err = check("independent", src, 1);
    assert_eq!(fixtures::diagnostics(&err), ["E0404 at 2:17", "E0404 at 3:5"], "{err}");
}

#[test]
fn a_closure_keeps_its_template_return_context() {
    for arg in ["()", "1"] {
        let src = format!(
            r#"fn make[T]() -> T {{ loop {{}} }}
fn wrap[T](x: T) {{
    const f: fn() -> T = () => make()
    const g: fn() = () => 42
    const _ = f
    const _ = g
}}
fn main() {{ wrap({arg}) }}"#
        );
        let err = check("specialized_closure", &src, 0);
        assert!(err.is_empty(), "{src}\n{err}");
    }
}

#[test]
fn constructors_are_values_but_function_calls_can_have_effects() {
    let src = "struct Tag(i64)\nenum Status { Good(i64), Bad }\n\
               fn make() { Tag(1) }\nfn mark() { Status.Good(2) }\n\
               fn tag() -> Tag { Tag(3) }\nfn main() { make(); mark(); tag() }";
    let err = check("constructors", src, 0);
    assert_eq!(fixtures::diagnostics(&err), ["W0501 at 3:13", "W0501 at 4:13"], "{err}");
}
