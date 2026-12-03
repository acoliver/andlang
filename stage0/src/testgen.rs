//! `andlang test` ([items.test]). With `Config.test` set, the entry module's
//! `@test` functions are kept, its `main` is replaced, and a generated `main`
//! runs the test named by the first program argument. Without an argument
//! it lists the tests, one per line, as `name` or `name should_panic`.
//!
//! The harness is Andlang source compiled with the entry module, like the
//! derived impls; a diagnostic inside a test's dispatch code is reported at
//! the test.

use crate::ast::{File, FnDecl, ItemKind, TestKind, TypeExpr};
use crate::derive::Derived;
use crate::diag::{Diagnostic, Diagnostics};
use std::fmt::Write as _;

/// One `@test` function.
pub struct Test<'a> {
    decl: &'a FnDecl,
    kind: TestKind,
    /// Returns `Result[(), E]`: an `Err` fails the test.
    returns_result: bool,
}

/// The entry module's tests, with E0921 for each whose signature is not
/// `fn name()` or `fn name() -> Result[(), E]`.
pub fn collect(file: &File) -> (Vec<Test<'_>>, Diagnostics) {
    let mut tests = Vec::new();
    let mut diags = Diagnostics::default();
    for item in &file.items {
        let ItemKind::Fn(f) = &item.kind else { continue };
        let Some(kind) = f.test else { continue };
        match signature_problem(f) {
            Some(problem) => {
                let msg = format!("the test `{}` {problem}", f.name.name);
                diags.push(
                    Diagnostic::error("E0921", f.name.span, msg).with_help(
                        "a test is `fn name()` or `fn name() -> Result[(), E]`, with no parameters",
                    ),
                );
            }
            None => {
                let returns_result = !matches!(f.ret, None | Some(TypeExpr::Unit(_)));
                tests.push(Test { decl: f, kind, returns_result });
            }
        }
    }
    (tests, diags)
}

fn signature_problem(f: &FnDecl) -> Option<&'static str> {
    if !f.params.is_empty() || f.self_param.is_some() {
        return Some("takes parameters");
    }
    if !f.generics.is_empty() {
        return Some("is generic");
    }
    if f.unsafe_ || f.c_abi {
        return Some("is `unsafe` or `extern \"C\"`");
    }
    match &f.ret {
        None | Some(TypeExpr::Unit(_)) => None,
        Some(TypeExpr::Generic(path, args, _))
            if matches!(path.as_slice(), [p] if p.name == "Result")
                && matches!(args.as_slice(), [TypeExpr::Unit(_), _]) =>
        {
            None
        }
        Some(_) => Some("must return `()` or `Result[(), E]`"),
    }
}

/// The entry module without its `main`, which the harness replaces.
pub fn without_main(file: &File) -> File {
    let mut file = file.clone();
    file.items.retain(|item| !matches!(&item.kind, ItemKind::Fn(f) if f.name.name == "main"));
    file
}

/// Appends the harness to `out` (the entry module's generated source),
/// recording each test's dispatch code in `generated`.
pub fn harness(tests: &[Test<'_>], out: &mut String, generated: &mut Vec<Derived>) {
    out.push_str(
        "\nextern \"C\" {\n    fn and_rt_arg_count() -> i32\n    fn and_rt_arg(i: i32, out: *mut String)\n}\n\n\
         fn main() {\n    var selected = String.new()\n    if unsafe { and_rt_arg_count() } > 1 {\n        \
         unsafe { and_rt_arg(1, std.ptr.addr_of_mut(mut selected)) }\n    }\n    const name = selected.as_str()\n",
    );
    for t in tests {
        let name = &t.decl.name.name;
        let start = out.len();
        let _ = writeln!(out, "    if name == \"{name}\" {{");
        if t.returns_result {
            let _ = write!(
                out,
                "        match {name}() {{\n            Ok(_) => {{}},\n            Err(e) => {{\n                \
                 eprintln(\"error: {{e}}\")\n                std.process.exit(1)\n            }},\n        }}\n"
            );
        } else {
            let _ = writeln!(out, "        {name}()");
        }
        out.push_str("        return\n    }\n");
        let context = format!("the test harness for `{name}`");
        generated.push(Derived { start, end: out.len(), attr: t.decl.name.span, context });
    }
    for t in tests {
        let suffix = if t.kind == TestKind::ShouldPanic { " should_panic" } else { "" };
        let _ = writeln!(out, "    println(\"{}{suffix}\")", t.decl.name.name);
    }
    out.push_str("}\n");
}
