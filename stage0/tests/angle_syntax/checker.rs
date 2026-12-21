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
