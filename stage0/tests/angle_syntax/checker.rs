//! Checker tests for v0.2 angle generics: missing, non-generic,
//! uncalled and qualified bases, valid controls, and the v0.1
//! bracket diagnostics. Uses the parent harness via `super`.

use super::*;
use std::path::Path;
use std::process::Command;

#[test]
fn v02_generic_derive_generates_angle_impls() {
    // Debug also needs angle notation on the generated Result type.
    let path = scratch(
        "derive.and",
        r#"@derive(Clone, PartialEq, Debug)
struct Pair<T: Clone + PartialEq + Debug> { first: T, second: T }

fn main() {
    const p = Pair { first: 1, second: 2 }
    println("{p == p.clone()}")
}
"#,
    );
    assert_check_ok(&path, Some("v0.2"));
    let out = Command::new(compiler())
        .current_dir(fixtures::root())
        .args(["run", "--error-format=short", "--language-version=v0.2"])
        .arg(&path)
        .output()
        .unwrap();
    assert!(out.status.success(), "generic derive run failed:\n{}", String::from_utf8_lossy(&out.stderr));
    assert_eq!(String::from_utf8_lossy(&out.stdout), "true\n");
}

#[test]
fn v02_missing_angle_base_reports_the_original_name_not_e0204() {
    // `missing` is not in scope. The base check must surface E0305
    // for `missing` (called and uncalled); a muted base check used to
    // let both `check` and `ir` accept the program.
    let call = scratch("missing-call.and", "fn main() {\n    const x = missing<i32>(1)\n}\n");
    assert_rejected_check_and_ir(&call, "error[E0305]: unknown name `missing`", "error[E0204]");

    let uncalled = scratch("missing-uncalled.and", "fn main() {\n    const x = missing<i32>\n}\n");
    assert_rejected_check_and_ir(&uncalled, "error[E0305]: unknown name `missing`", "error[E0204]");
}

#[test]
fn v02_missing_field_angle_base_reports_the_field_not_e0204() {
    // `r.z` does not exist on `R`. The field check must surface
    // E0403 for `z` (called and uncalled), never a muted acceptance
    // or a false E0204.
    let call = scratch(
        "missing-field-call.and",
        "struct R { x: i32 }\nfn main() {\n    var r = R { x: 1 }\n    const y = r.z<i32>(1)\n}\n",
    );
    assert_rejected_check_and_ir(&call, "error[E0403]: `R` has no field `z`", "error[E0204]");

    let uncalled = scratch(
        "missing-field-uncalled.and",
        "struct R { x: i32 }\nfn main() {\n    var r = R { x: 1 }\n    const y = r.z<i32>\n}\n",
    );
    assert_rejected_check_and_ir(&uncalled, "error[E0403]: `R` has no field `z`", "error[E0204]");
}

#[test]
fn v02_nongeneric_function_and_local_angle_calls_are_e0204_at_the_base() {
    // A non-generic function or a local takes no generic arguments:
    // E0204 at the base, with the comparison repair, not the E0402
    // an explicit `[]` generic call would give.
    let func = scratch(
        "nongeneric-call.and",
        "fn f(v: i32) -> i32 { v }\nfn main() {\n    const x = f<i32>(1)\n}\n",
    );
    assert_e0204_not_via_explicit(&func, "error[E0204]: `<` after `f` starts generic arguments here");
    let out = check_versioned(&func, Some("v0.2"));
    assert!(
        String::from_utf8_lossy(&out.stderr).contains("for comparisons, parenthesize them"),
        "E0204 should carry the comparison repair:\n{}",
        String::from_utf8_lossy(&out.stderr)
    );

    let local = scratch("local-call.and", "fn main() {\n    const a = 1\n    const x = a<i32>(1)\n}\n");
    assert_e0204_not_via_explicit(&local, "error[E0204]: `<` after `a` starts generic arguments here");
}

#[test]
fn v02_nongeneric_field_angle_call_is_e0204_not_a_type_check() {
    // `r.x` is a value. `r.x<i32>(1)` is E0204 at `x`, not an
    // attempt to read `i32` as a type or a value.
    let call = scratch(
        "field-call.and",
        "struct R { x: i32 }\nfn main() {\n    var r = R { x: 1 }\n    const y = r.x<i32>(1)\n}\n",
    );
    assert_e0204_not_via_explicit(&call, "error[E0204]: `<` after `x` starts generic arguments here");
}

#[test]
fn v02_uncalled_angle_forms_do_not_claim_a_call_follows() {
    // Uncalled `f<i32>` is still E0204 (the parser committed to
    // generic arguments), but the message must not say `>(` follows
    // when no call follows, and `i32` is checked as an expression.
    let func = scratch(
        "nongeneric-uncalled.and",
        "fn f(v: i32) -> i32 { v }\nfn main() {\n    const x = f<i32>\n}\n",
    );
    let out = check_versioned(&func, Some("v0.2"));
    assert_eq!(out.status.code(), Some(1), "uncalled nongeneric form should reject");
    let stderr = String::from_utf8_lossy(&out.stderr);
    assert!(stderr.contains("error[E0204]"), "expected E0204:\n{stderr}");
    assert!(
        !stderr.contains("because `>(` follows"),
        "uncalled form must not claim a call follows:\n{stderr}"
    );

    let local = scratch("local-uncalled.and", "fn main() {\n    const a = 1\n    const x = a<i32>\n}\n");
    let out = check_versioned(&local, Some("v0.2"));
    assert_eq!(out.status.code(), Some(1), "uncalled local form should reject");
    let stderr = String::from_utf8_lossy(&out.stderr);
    assert!(stderr.contains("error[E0204]"), "expected E0204:\n{stderr}");
    assert!(
        !stderr.contains("because `>(` follows"),
        "uncalled form must not claim a call follows:\n{stderr}"
    );
}

#[test]
fn v02_valid_generic_calls_still_check_and_dump_ir() {
    // Positive control for the E0204 repairs: a generic function
    // called with explicit type arguments, and a generic type path
    // constructor, both check and produce IR.
    let id = scratch(
        "valid-id.and",
        "fn id<T>(take v: T) -> T { v }\nfn main() {\n    const x = id<i32>(1)\n    const y = id<str>(\"ok\")\n}\n",
    );
    assert_check_ok(&id, Some("v0.2"));
    assert_ir_ok(&id);

    let first = scratch(
        "valid-first.and",
        "fn first<T: Clone>(xs: [T]) -> T { xs[0].clone() }\nfn main() {\n    const a = [1, 2]\n    const head = first<i64>(a[..])\n}\n",
    );
    assert_check_ok(&first, Some("v0.2"));
    assert_ir_ok(&first);

    let list =
        scratch("valid-list.and", "fn main() {\n    var xs: List<i32> = List.new()\n    xs.push(1)\n}\n");
    assert_check_ok(&list, Some("v0.2"));
    assert_ir_ok(&list);
}

#[test]
fn v02_trap_reports_only_e0204_but_other_errors_stay() {
    // The trap is one parsed argument, so the outer call's arity is
    // noise: only E0204.
    let trap = scratch(
        "trap-only.and",
        "fn f(a: bool, b: bool) -> bool { a && b }
fn main() {
    const a = 1
    const b = 2
    const c = 3
    const d = 4
    const trap = f(a < b, c > (d))
}
",
    );
    assert_rejected_check_and_ir(&trap, "error[E0204]", "error[E0402]");
    trap_keeps_unrelated_errors();
}

fn trap_keeps_unrelated_errors() {
    // An unrelated bad-arity call keeps its E0402, and an unknown
    // name inside the trap still reports its own diagnostic.
    let both = scratch(
        "trap-and-arity.and",
        "fn f(a: bool, b: bool) -> bool { a && b }
fn main() {
    const a = 1
    const b = 2
    const c = 3
    const d = 4
    const trap = f(a < b, c > (d))
    const bad = f(1)
}
",
    );
    let out = check_versioned(&both, Some("v0.2"));
    assert_eq!(out.status.code(), Some(1), "trap and bad arity should reject");
    let stderr = String::from_utf8_lossy(&out.stderr);
    assert!(
        stderr.contains("error[E0204]"),
        "expected E0204:
{stderr}"
    );
    assert!(
        stderr.contains(":8:17: error[E0402]: `f` takes 2 arguments but 1 was given"),
        "the unrelated bad-arity call keeps its E0402:
{stderr}"
    );

    let missing = scratch(
        "trap-missing.and",
        "fn f(a: bool, b: bool) -> bool { a && b }
fn main() {
    const a = 1
    const b = 2
    const c = 3
    const d = 4
    const trap = f(a < b, c > (missing))
}
",
    );
    let out = check_versioned(&missing, Some("v0.2"));
    assert_eq!(out.status.code(), Some(1), "trap with unknown name should reject");
    let stderr = String::from_utf8_lossy(&out.stderr);
    assert!(
        stderr.contains("error[E0204]"),
        "expected E0204:
{stderr}"
    );
    assert!(
        stderr.contains("error[E0305]: unknown name `missing`"),
        "the unknown name inside the trap still reports:
{stderr}"
    );
    assert!(
        !stderr.contains("error[E0402]"),
        "no outer-call E0402:
{stderr}"
    );
    trap_keeps_nested_arity();
}

#[test]
fn v02_valid_two_type_arg_call_as_single_argument_keeps_outer_arity() {
    // A valid `pair<i32, str>(...)` is not a trap: no E0204 is
    // reported for it, so the outer arity error stays.
    let two = scratch(
        "valid-generic-two-args.and",
        "fn pair<T, U>(take a: T, take b: U) -> (T, U) { (a, b) }\nfn take2(x: i32, y: i32) -> i32 { x + y }\nfn main() {\n    const x = take2(pair<i32, str>(1, \"ok\"))\n}\n",
    );
    let out = check_versioned(&two, Some("v0.2"));
    assert_eq!(out.status.code(), Some(1), "one argument for two parameters should reject");
    let stderr = String::from_utf8_lossy(&out.stderr);
    assert!(
        stderr.contains("error[E0402]: `take2` takes 2 arguments but 1 was given"),
        "the outer E0402 must stay for a valid generic call:\n{stderr}"
    );
    assert!(!stderr.contains("error[E0204]"), "a valid generic call must not report E0204:\n{stderr}");

    let zero = scratch(
        "valid-generic-zero-args.and",
        "fn pair<T, U>(take a: T, take b: U) -> (T, U) { (a, b) }\nfn nothing() -> i32 { 0 }\nfn main() {\n    const x = nothing(pair<i32, str>(1, \"ok\"))\n}\n",
    );
    let out = check_versioned(&zero, Some("v0.2"));
    assert_eq!(out.status.code(), Some(1), "one argument for zero parameters should reject");
    let stderr = String::from_utf8_lossy(&out.stderr);
    assert!(
        stderr.contains("error[E0402]: `nothing` takes 0 arguments but 1 was given"),
        "the outer E0402 must stay for a valid generic call:\n{stderr}"
    );
    assert!(!stderr.contains("error[E0204]"), "a valid generic call must not report E0204:\n{stderr}");
}

#[test]
fn v02_trap_suppression_is_not_reused_for_a_second_outer_call() {
    // A trap in one statement does not excuse arity in another.
    let path = scratch(
        "trap-then-arity.and",
        "fn f(a: bool, b: bool) -> bool { a && b }\nfn main() {\n    const a = 1\n    const b = 2\n    const c = 3\n    const d = 4\n    const trap = f(a < b, c > (d))\n    const bad = f(1)\n}\n",
    );
    let out = check_versioned(&path, Some("v0.2"));
    assert_eq!(out.status.code(), Some(1), "trap plus bad arity should reject");
    let stderr = String::from_utf8_lossy(&out.stderr);
    assert!(stderr.contains("error[E0204]"), "expected E0204:\n{stderr}");
    assert!(
        stderr.contains(":8:17: error[E0402]: `f` takes 2 arguments but 1 was given"),
        "the second call keeps its E0402:\n{stderr}"
    );
}

fn trap_keeps_nested_arity() {
    // Nested arity inside the trap's call argument stays: `g(1)`
    // reports its own E0402 while the outer `f` arity is suppressed.
    let nested = scratch(
        "trap-nested-arity.and",
        "fn f(a: bool, b: bool) -> bool { a && b }
fn g(x: i32, y: i32) -> i32 { x + y }
fn main() {
    const a = 1
    const b = 2
    const c = 3
    const trap = f(a < b, c > (g(1)))
}
",
    );
    let out = check_versioned(&nested, Some("v0.2"));
    assert_eq!(out.status.code(), Some(1), "nested arity should reject");
    let stderr = String::from_utf8_lossy(&out.stderr);
    assert!(
        stderr.contains("error[E0204]"),
        "expected E0204:
{stderr}"
    );
    assert!(
        stderr.contains(":7:32: error[E0402]: `g` takes 2 arguments but 1 was given"),
        "the nested `g` call keeps its E0402:
{stderr}"
    );
    assert!(
        !stderr.contains("`f` takes 2 arguments"),
        "the outer `f` arity is suppressed:
{stderr}"
    );
}

#[test]
fn v02_qualified_angle_calls_resolve_at_the_base() {
    // A module-qualified generic function checks; a non-generic
    // qualified function is E0204 at its member, and a missing
    // member keeps its E0305. Packages select v0.2 per package.
    let root_dir = Path::new(env!("CARGO_TARGET_TMPDIR")).join("angle-syntax-v02/qualified");
    let _ = std::fs::remove_dir_all(&root_dir);
    std::fs::create_dir_all(root_dir.join("dep/src")).unwrap();
    std::fs::create_dir_all(root_dir.join("app/src")).unwrap();
    let dep = root_dir.join("dep");
    let app = root_dir.join("app");
    std::fs::write(
        dep.join("andlang.toml"),
        "[package]\nname = \"dep\"\nversion = \"0.1.0\"\nedition = \"2027\"\nlanguage-version = \"v0.2\"\n",
    )
    .unwrap();
    std::fs::write(
        dep.join("src/lib.and"),
        "pub fn id<T>(take v: T) -> T { v }\npub fn f(v: i32) -> i32 { v }\n",
    )
    .unwrap();
    std::fs::write(
        app.join("andlang.toml"),
        "[package]\nname = \"app\"\nversion = \"0.1.0\"\nedition = \"2027\"\nlanguage-version = \"v0.2\"\n[dependencies]\ndep = { path = \"../dep\" }\n",
    )
    .unwrap();
    let check_app = |body: &str| {
        std::fs::write(app.join("src/main.and"), body).unwrap();
        Command::new(compiler())
            .current_dir(fixtures::root())
            .args(["check", "--error-format=short"])
            .arg(&app)
            .output()
            .unwrap()
    };
    let out = check_app("import dep\nfn main() { const x = dep.id<i32>(1) }\n");
    assert!(out.status.success(), "qualified generic call failed:\n{}", String::from_utf8_lossy(&out.stderr));

    let out = check_app("import dep\nfn main() { const x = dep.f<i32>(1) }\n");
    assert_eq!(out.status.code(), Some(1), "qualified nongeneric call should reject");
    let stderr = String::from_utf8_lossy(&out.stderr);
    assert!(
        stderr.contains("error[E0204]: `<` after `f` starts generic arguments here"),
        "expected E0204 at `f`:\n{stderr}"
    );
    assert!(!stderr.contains("error[E0402]"), "must not fall through to explicit_generic_call:\n{stderr}");

    let out = check_app("import dep\nfn main() { const x = dep.missing<i32>(1) }\n");
    assert_eq!(out.status.code(), Some(1), "qualified missing call should reject");
    let stderr = String::from_utf8_lossy(&out.stderr);
    assert!(
        stderr.contains("error[E0305]: no item named `missing`"),
        "expected the original E0305:\n{stderr}"
    );
    assert!(!stderr.contains("error[E0204]"), "missing member must not become E0204:\n{stderr}");
}

#[test]
fn v01_bracket_forms_keep_their_stage0_diagnostics() {
    // v0.1 parity: the `[]` forms keep stage0's codes, not E0204.
    let generic = scratch(
        "v01-generic.and",
        "fn id[T](take v: T) -> T { v }\nfn main() {\n    const x = id[i32](1)\n}\n",
    );
    assert_check_ok(&generic, Some("v0.1"));

    let nongeneric =
        scratch("v01-nongeneric.and", "fn f(v: i32) -> i32 { v }\nfn main() {\n    const x = f[i32](1)\n}\n");
    let out = check_versioned(&nongeneric, Some("v0.1"));
    assert_eq!(out.status.code(), Some(1), "v0.1 nongeneric bracket call should reject");
    let stderr = String::from_utf8_lossy(&out.stderr);
    assert!(
        stderr.contains("error[E0402]: `f` takes 0 type arguments but 1 was given"),
        "expected stage0 E0402:\n{stderr}"
    );
    assert!(!stderr.contains("error[E0204]"), "v0.1 must not report E0204:\n{stderr}");

    let missing = scratch("v01-missing.and", "fn main() {\n    const x = missing[i32](1)\n}\n");
    let out = check_versioned(&missing, Some("v0.1"));
    assert_eq!(out.status.code(), Some(1), "v0.1 missing bracket call should reject");
    assert!(
        String::from_utf8_lossy(&out.stderr)
            .contains("error[E0200]: calling this kind of expression is not yet supported by stage0"),
        "expected stage0 E0200:\n{}",
        String::from_utf8_lossy(&out.stderr)
    );
}

#[test]
fn v02_generic_struct_literal_is_rejected() {
    // `{` is not a generic-list follower, so the targeted
    // chained-comparison path reports the annotation rewrite.
    // The rewrite itself checks.
    let path = scratch(
        "cell.and",
        r#"struct Cell<T> { value: T }
fn main() {
    const cell = Cell<i32> { value: 0 }
}
"#,
    );
    let out = check_versioned(&path, Some("v0.2"));
    assert_eq!(
        out.status.code(),
        Some(1),
        "expected rejection, got:\n{}",
        String::from_utf8_lossy(&out.stderr)
    );
    let stderr = String::from_utf8_lossy(&out.stderr);
    assert!(
        stderr.contains(":3:26: error[E0202]: generic arguments do not belong on a struct literal in v0.2"),
        "expected the annotation guidance at the `>` of the `Cell<i32>` literal:\n{stderr}"
    );
    assert!(
        !stderr.contains("comparison operators cannot be chained"),
        "the struct-literal rejection must not read as a chained comparison:\n{stderr}"
    );

    let out = Command::new(compiler())
        .current_dir(fixtures::root())
        .args(["check", "--error-format=json", "--language-version=v0.2"])
        .arg(&path)
        .output()
        .unwrap();
    let stderr = String::from_utf8_lossy(&out.stderr);
    assert!(
        stderr.contains(r#""help":"for example: write `const p: Cell<i32> = Cell { value: 0 }`""#),
        "the help must show the example spec repair, with generic args:\n{stderr}"
    );
    assert!(!stderr.contains("const p: Cell ="), "the help must not drop the generic arguments:\n{stderr}");

    let repaired = scratch(
        "cell-repaired.and",
        r#"struct Cell<T> { value: T }
fn main() {
    const p: Cell<i32> = Cell { value: 0 }
    println("{p.value}")
}
"#,
    );
    assert_check_ok(&repaired, Some("v0.2"));
}

#[test]
fn v02_comparison_into_block_is_two_call_args() {
    // `{{` is not a generic-list follower, so the `<` and `>` here
    // stay comparisons: two call arguments, the second a `>` whose
    // right-hand side is a block. The struct-literal trap above
    // requires a `{ field:` shape, which a block does not have.
    let path = scratch(
        "block-arg.and",
        r#"fn f(a: bool, b: bool) -> bool { a && b }
fn main() {
    const a = 1
    const b = 2
    const c = 3
    const d = 4
    const x = f(a < b, c > { const v = d; v })
    println("{x}")
}
"#,
    );
    let tree = parse_tree_v02(&path);
    let call = binding_init(&tree, "x");
    assert_eq!(call.label, "call");
    let args = call_args(call);
    assert_eq!(args.len(), 2);
    assert_binary(args[0], "<", "name a", "name b");
    assert_binary(args[1], ">", "name c", "blockexpr");
    assert_check_ok(&path, Some("v0.2"));
}

#[test]
fn v02_trap_restores_by_type_arg_count() {
    // One template: `f3`/`f4` boolean functions, integers a,b,c,d,
    // and a boolean variable `m` for the middle expression of the
    // three-type case. Each row is (name, call, E0204 count, E0402
    // count). A trap restores type args - 1, wherever it sits, and
    // only exact restoration suppresses the outer E0402.
    let cases: [(&str, &str, usize, usize); 6] = [
        ("trap-3types", "f3(a < b, m, d > (a))", 1, 0),
        ("trap-3types-leading", "f3(a < b, d > (a), m)", 1, 0),
        ("trap-3types-trailing", "f3(m, a < b, d > (a))", 1, 0),
        ("trap-3types-short", "f3(a < b, d > (a))", 1, 1),
        ("trap-3types-over", "f3(a < b, d > (a), b < c, d > (a))", 2, 1),
        ("trap-4types-two", "f4(a < b, d > (a), b < c, d > (a))", 2, 0),
    ];
    for (name, call, e0204, e0402) in cases {
        let program = format!(
            "fn f3(a: bool, b: bool, c: bool) -> bool {{ a && b && c }}\nfn f4(a: bool, b: bool, c: bool, d: bool) -> bool {{ a && b && c && d }}\nfn main() {{\n    const a = 1\n    const b = 2\n    const c = 3\n    const d = 4\n    const m = true\n    const trap = {call}\n}}\n"
        );
        let path = scratch(&format!("{name}.and"), &program);
        let out = check_versioned(&path, Some("v0.2"));
        assert_eq!(
            out.status.code(),
            Some(1),
            "{name} should reject:\n{}",
            String::from_utf8_lossy(&out.stderr)
        );
        let stderr = String::from_utf8_lossy(&out.stderr);
        assert_eq!(stderr.matches("error[E0204]").count(), e0204, "{name}: E0204 count:\n{stderr}");
        assert_eq!(stderr.matches("error[E0402]").count(), e0402, "{name}: E0402 count:\n{stderr}");
    }
}
