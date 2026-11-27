//! Name resolution, checking and lowering to `ir` for the v0.01 subset.

use crate::ast::{self, ExprKind, ItemKind, ParamMode};
use crate::diag::{Diagnostic, Diagnostics};
use crate::ir::{self, Builtin};
use crate::source::Span;
use std::collections::HashMap;

pub fn check(file: &ast::File, package: &str, module: &str) -> (Option<ir::Program>, Diagnostics) {
    let mut c = Checker { diags: Diagnostics::default(), fns: HashMap::new() };
    let mut decls: Vec<&ast::FnDecl> = Vec::new();
    for item in &file.items {
        let ItemKind::Fn(f) = &item.kind;
        if c.fns.contains_key(&f.name.name) {
            c.diags.push(Diagnostic::error(
                "E0301",
                f.name.span,
                format!("the name `{}` is defined more than once", f.name.name),
            ));
            continue;
        }
        c.fns.insert(f.name.name.clone(), decls.len());
        decls.push(f);
    }

    let main = match c.fns.get("main") {
        Some(&i) => {
            let m = decls[i];
            if !m.params.is_empty() || m.ret.is_some() {
                c.diags.push(Diagnostic::error(
                    "E0004",
                    m.sig_span,
                    "`main` must have the signature `fn main()`",
                ));
            }
            Some(i)
        }
        None => {
            c.diags.push(
                Diagnostic::error("E0001", Span::new(0, 0), "no `main` function")
                    .with_help("add `fn main() { ... }` to the file being run"),
            );
            None
        }
    };

    let mut fns = Vec::new();
    for f in &decls {
        let body = match &f.body {
            Some(b) => c.block(b),
            None => {
                c.diags.push(Diagnostic::error("E0203", f.sig_span, "expected a function body"));
                Vec::new()
            }
        };
        fns.push(ir::Function { name: f.name.name.clone(), body });
    }

    if c.diags.has_errors() {
        return (None, c.diags);
    }
    let program =
        ir::Program { package: package.to_string(), module: module.to_string(), fns, main: main.unwrap() };
    (Some(program), c.diags)
}

struct Checker {
    diags: Diagnostics,
    fns: HashMap<String, usize>,
}

impl Checker {
    fn err(&mut self, code: &'static str, span: Span, msg: impl Into<String>) {
        self.diags.push(Diagnostic::error(code, span, msg));
    }

    fn block(&mut self, b: &ast::Block) -> Vec<ir::Stmt> {
        let mut out = Vec::new();
        for s in &b.stmts {
            let ast::Stmt::Expr(e) = s;
            if let Some(stmt) = self.expr_stmt(e) {
                out.push(stmt);
            }
        }
        out
    }

    fn expr_stmt(&mut self, e: &ast::Expr) -> Option<ir::Stmt> {
        match &e.kind {
            ExprKind::Call { callee, args } => self.call(callee, args, e.span),
            ExprKind::Str(_) => None, // a value with no effect
            ExprKind::Name(id) => {
                if !self.fns.contains_key(&id.name) && Builtin::from_name(&id.name).is_none() {
                    self.unknown(id);
                } else {
                    self.err("E0200", id.span, "function values are not yet supported by stage0");
                }
                None
            }
            ExprKind::Field { .. } => {
                self.err("E0200", e.span, "field access and module paths are not yet supported by stage0");
                None
            }
        }
    }

    fn unknown(&mut self, id: &ast::Ident) {
        let mut d = Diagnostic::error("E0305", id.span, format!("unknown name `{}`", id.name));
        if let Some(s) = self.suggest(&id.name) {
            d = d.with_help(format!("a function with a similar name exists: `{}`", s));
        }
        self.diags.push(d);
    }

    fn suggest(&self, name: &str) -> Option<String> {
        let mut candidates: Vec<String> = self.fns.keys().cloned().collect();
        candidates.extend(["print", "println", "eprint", "eprintln"].iter().map(|s| s.to_string()));
        candidates.sort();
        candidates.into_iter().filter(|c| edit_distance(c, name) <= 2).min_by_key(|c| edit_distance(c, name))
    }

    /// The value of an argument expression. At v0.01 every value is a `str`
    /// constant; other types arrive with v0.02.
    fn str_value(&mut self, e: &ast::Expr) -> Option<String> {
        match &e.kind {
            ExprKind::Str(s) => Some(s.clone()),
            ExprKind::Call { callee, args } => {
                self.call(callee, args, e.span)?;
                // Calls in argument position need values; v0.01 has only unit.
                self.err("E0200", e.span, "using a call's result is not yet supported by stage0");
                None
            }
            ExprKind::Name(id) => {
                if self.fns.contains_key(&id.name) || Builtin::from_name(&id.name).is_some() {
                    self.err(
                        "E0401",
                        id.span,
                        format!("mismatched types: expected `str`, found function `{}`", id.name),
                    );
                } else {
                    self.unknown(id);
                }
                None
            }
            ExprKind::Field { .. } => {
                self.err("E0200", e.span, "field access and module paths are not yet supported by stage0");
                None
            }
        }
    }

    fn call(&mut self, callee: &ast::Expr, args: &[ast::Arg], span: Span) -> Option<ir::Stmt> {
        let ExprKind::Name(id) = &callee.kind else {
            self.err("E0200", callee.span, "calling this kind of expression is not yet supported by stage0");
            return None;
        };
        for a in args {
            if let Some(l) = &a.label {
                self.err("E0430", l.span, format!("argument label `{}` does not match a parameter", l.name));
                return None;
            }
            if a.mode != ParamMode::Borrow {
                let kw = if a.mode == ParamMode::Mut { "mut" } else { "take" };
                self.err("E0504", a.value.span, format!("unexpected `{}` marker on an argument", kw));
                return None;
            }
        }
        if let Some(&target) = self.fns.get(&id.name) {
            if !args.is_empty() {
                self.err(
                    "E0402",
                    span,
                    format!("`{}` takes 0 arguments but {} were given", id.name, args.len()),
                );
                return None;
            }
            return Some(ir::Stmt::Call(target));
        }
        if let Some(b) = Builtin::from_name(&id.name) {
            if args.len() != 1 {
                self.err(
                    "E0402",
                    span,
                    format!("`{}` takes 1 argument but {} were given", id.name, args.len()),
                );
                return None;
            }
            let text = self.str_value(&args[0].value)?;
            return Some(ir::Stmt::Print(b, text));
        }
        self.unknown(id);
        None
    }
}

fn edit_distance(a: &str, b: &str) -> usize {
    let a: Vec<char> = a.chars().collect();
    let b: Vec<char> = b.chars().collect();
    let mut prev: Vec<usize> = (0..=b.len()).collect();
    for i in 1..=a.len() {
        let mut cur = vec![i; b.len() + 1];
        for j in 1..=b.len() {
            let sub = prev[j - 1] + usize::from(a[i - 1] != b[j - 1]);
            cur[j] = sub.min(prev[j] + 1).min(cur[j - 1] + 1);
        }
        prev = cur;
    }
    prev[b.len()]
}
