//! A text form of the syntax tree and syntax errors (`andlang parse`), so
//! that another parser can be compared with this one.
//!
//! One node per line, indented two spaces per level: a node name, then its
//! attributes, then its children on the following lines. `S:E` is a byte
//! span, `name@S:E` an identifier, `-` an absent optional value, and strings
//! are quoted as by `andlang lex`. Errors follow the tree:
//! `error CODE START END`, in report order.
//!
//! ```text
//! file
//!   item pub 0:30
//!     fn main@7:11 vis=pub sig=4:13
//!       body
//!         block 14:30
//! ```

use crate::ast::*;
use crate::diag::Diagnostics;
use crate::lexer::quoted;
use crate::source::Span;
use std::fmt::Write as _;

pub fn dump(file: &File, diags: &Diagnostics) -> String {
    let mut d = Dumper { out: String::new(), depth: 0 };
    d.line("file");
    d.nest(|d| {
        for i in &file.imports {
            d.import(i);
        }
        for i in &file.items {
            d.item(i);
        }
    });
    for e in &diags.items {
        let _ = writeln!(d.out, "error {} {} {}", e.code, e.span.start, e.span.end);
    }
    d.out
}

struct Dumper {
    out: String,
    depth: usize,
}

fn sp(s: Span) -> String {
    format!("{}:{}", s.start, s.end)
}

fn id(i: &Ident) -> String {
    format!("{}@{}:{}", i.name, i.span.start, i.span.end)
}

fn opt_id(i: Option<&Ident>) -> String {
    i.map_or_else(|| "-".to_string(), id)
}

/// Identifiers separated by spaces, or `-` for none.
fn path(p: &[Ident]) -> String {
    if p.is_empty() {
        return "-".to_string();
    }
    p.iter().map(id).collect::<Vec<_>>().join(" ")
}

fn q(s: &str) -> String {
    let mut out = String::new();
    quoted(&mut out, s);
    out
}

fn vis(v: Visibility) -> &'static str {
    match v {
        Visibility::Private => "private",
        Visibility::Pkg => "pkg",
        Visibility::Pub => "pub",
    }
}

fn mode(m: ParamMode) -> &'static str {
    match m {
        ParamMode::Borrow => "borrow",
        ParamMode::Mut => "mut",
        ParamMode::Take => "take",
    }
}

fn flag(on: bool, name: &str) -> String {
    if on {
        format!(" {name}")
    } else {
        String::new()
    }
}

impl Dumper {
    fn line(&mut self, text: impl AsRef<str>) {
        for _ in 0..self.depth {
            self.out.push_str("  ");
        }
        self.out.push_str(text.as_ref());
        self.out.push('\n');
    }

    fn nest(&mut self, f: impl FnOnce(&mut Self)) {
        self.depth += 1;
        f(self);
        self.depth -= 1;
    }

    /// A labelled child: `label` on its own line, `f`'s nodes below it.
    fn child(&mut self, label: &str, f: impl FnOnce(&mut Self)) {
        self.line(label);
        self.nest(f);
    }

    fn import(&mut self, i: &ImportDecl) {
        let head = if i.same_package { "import self" } else { "import" };
        let kind = match &i.kind {
            ImportKind::Module { alias } => format!("module alias={}", opt_id(alias.as_ref())),
            ImportKind::Selective(_) => "selective".to_string(),
        };
        self.line(format!("{head} {} {} {kind}", sp(i.span), path(&i.path)));
        if let ImportKind::Selective(items) = &i.kind {
            self.nest(|d| {
                for it in items {
                    d.line(format!(
                        "name {} {} alias={}",
                        sp(it.span),
                        id(&it.name),
                        opt_id(it.alias.as_ref())
                    ));
                }
            });
        }
    }

    fn item(&mut self, i: &Item) {
        self.line(format!("item {} {} lang={}", vis(i.vis), sp(i.span), opt_id(i.lang.as_ref())));
        self.nest(|d| {
            for c in &i.cfg {
                d.cfg(c);
            }
            match &i.kind {
                ItemKind::Fn(f) => d.func(f),
                ItemKind::Const(c) => {
                    d.line(format!("const {}", id(&c.name)));
                    d.nest(|d| {
                        d.opt_ty("type", c.ty.as_ref());
                        d.expr(&c.value);
                    });
                }
                ItemKind::Static(s) => {
                    d.line(format!("static {}", id(&s.name)));
                    d.nest(|d| {
                        d.ty(&s.ty);
                        d.expr(&s.value);
                    });
                }
                ItemKind::Struct(s) => d.structure(s),
                ItemKind::Enum(e) => d.enumeration(e),
                ItemKind::Impl(i) => d.implementation(i),
                ItemKind::Trait(t) => d.trait_decl(t),
                ItemKind::Alias(a) => {
                    d.line(format!("alias {}", id(&a.name)));
                    d.nest(|d| {
                        d.generics(&a.generics);
                        d.ty(&a.ty);
                    });
                }
            }
        });
    }

    fn cfg(&mut self, c: &CfgPred) {
        let (head, children): (String, &[CfgPred]) = match c {
            CfgPred::Flag(n) => (format!("cfg {}", id(n)), &[]),
            CfgPred::Is(n, v) => (format!("cfg {} = {}", id(n), q(v)), &[]),
            CfgPred::All(v) => ("cfg all".to_string(), v),
            CfgPred::Any(v) => ("cfg any".to_string(), v),
            CfgPred::Not(p) => ("cfg not".to_string(), std::slice::from_ref(p.as_ref())),
        };
        self.line(head);
        self.nest(|d| children.iter().for_each(|c| d.cfg(c)));
    }

    fn generics(&mut self, g: &[GenericParam]) {
        self.generic_list("generics", g);
    }

    fn generic_list(&mut self, label: &str, g: &[GenericParam]) {
        if g.is_empty() {
            return;
        }
        self.child(label, |d| {
            for p in g {
                d.line(format!("param {}", id(&p.name)));
                d.nest(|d| p.bounds.iter().for_each(|b| d.ty(b)));
            }
        });
    }

    fn derives(&mut self, derives: &[Ident]) {
        if !derives.is_empty() {
            self.line(format!("derive {}", path(derives)));
        }
    }

    fn structure(&mut self, s: &StructDecl) {
        let kind = match &s.kind {
            StructKind::Named(_) => "named",
            StructKind::Tuple(_) => "tuple",
            StructKind::Unit => "unit",
        };
        let flags = flag(s.copy, "copy") + &flag(s.scoped, "scoped") + &flag(s.repr_c, "repr_c");
        self.line(format!("struct {} {} {kind}{flags}", id(&s.name), sp(s.span)));
        self.nest(|d| {
            d.generics(&s.generics);
            d.derives(&s.derives);
            match &s.kind {
                StructKind::Named(fields) => fields.iter().for_each(|f| d.field_decl(f)),
                StructKind::Tuple(tys) => tys.iter().for_each(|t| d.ty(t)),
                StructKind::Unit => {}
            }
            s.invariants.iter().for_each(|f| d.func(f));
        });
    }

    fn enumeration(&mut self, e: &EnumDecl) {
        let flags = flag(e.copy, "copy") + &flag(e.scoped, "scoped");
        self.line(format!("enum {} {}{flags}", id(&e.name), sp(e.span)));
        self.nest(|d| {
            d.generics(&e.generics);
            d.derives(&e.derives);
            d.opt_ty("tag", e.tag_ty.as_ref());
            e.variants.iter().for_each(|v| d.variant(v));
        });
    }

    fn field_decl(&mut self, f: &FieldDecl) {
        self.line(format!("field {} {}", vis(f.vis), id(&f.name)));
        self.nest(|d| {
            d.ty(&f.ty);
            if let Some(e) = &f.default {
                d.child("default", |d| d.expr(e));
            }
        });
    }

    fn variant(&mut self, v: &VariantDecl) {
        let kind = if v.fields.is_some() { "fields" } else { "unit" };
        self.line(format!("variant {} {kind}", id(&v.name)));
        self.nest(|d| {
            for f in v.fields.iter().flatten() {
                d.line(format!("field {}", opt_id(f.name.as_ref())));
                d.nest(|d| d.ty(&f.ty));
            }
            if let Some(t) = &v.tag {
                d.child("value", |d| d.expr(t));
            }
        });
    }

    fn implementation(&mut self, i: &ImplDecl) {
        self.line(format!("impl {}", sp(i.span)));
        self.nest(|d| {
            d.generics(&i.generics);
            d.opt_ty("trait", i.trait_ref.as_ref());
            d.child("self", |d| d.ty(&i.self_ty));
            for (n, t) in &i.assoc {
                d.line(format!("assoc {}", id(n)));
                d.nest(|d| d.ty(t));
            }
            i.fns.iter().for_each(|f| d.func(f));
        });
    }

    fn trait_decl(&mut self, t: &TraitDecl) {
        self.line(format!("trait {} {}", id(&t.name), sp(t.span)));
        self.nest(|d| {
            d.generics(&t.generics);
            if !t.supers.is_empty() {
                d.child("supers", |d| t.supers.iter().for_each(|s| d.ty(s)));
            }
            for (n, bounds) in &t.assoc {
                d.line(format!("assoc {}", id(n)));
                d.nest(|d| bounds.iter().for_each(|b| d.ty(b)));
            }
            t.fns.iter().for_each(|f| d.func(f));
        });
    }

    fn func(&mut self, f: &FnDecl) {
        let test = match f.test {
            None => "-",
            Some(TestKind::Pass) => "pass",
            Some(TestKind::ShouldPanic) => "should_panic",
        };
        let inline = match f.inline {
            None => "-",
            Some(InlineHint::Inline) => "inline",
            Some(InlineHint::Never) => "never",
            Some(InlineHint::Cold) => "cold",
        };
        let flags = flag(f.unsafe_, "unsafe")
            + &flag(f.pure_, "pure")
            + &flag(f.unchecked, "unchecked")
            + &flag(f.extern_c, "extern_c")
            + &flag(f.c_abi, "c_abi")
            + &flag(f.safe, "safe");
        self.line(format!(
            "fn {} vis={} sig={} test={test} inline={inline} safety_doc_only={} link={} export={}{flags}",
            id(&f.name),
            vis(f.vis),
            sp(f.sig_span),
            opt_id(f.safety_doc_only.as_ref()),
            opt_id(f.link.as_ref()),
            opt_id(f.export.as_ref()),
        ));
        self.nest(|d| d.func_parts(f));
    }

    fn func_parts(&mut self, f: &FnDecl) {
        self.generics(&f.generics);
        if let Some((m, s)) = f.self_param {
            self.line(format!("self {} {}", mode(m), sp(s)));
        }
        for p in &f.params {
            self.line(format!("param {} {}", mode(p.mode), id(&p.name)));
            self.nest(|d| d.ty(&p.ty));
        }
        self.opt_ty("ret", f.ret.as_ref());
        self.generic_list("outer_bounds", &f.outer_bounds);
        for c in &f.contracts {
            let kind = match c.kind {
                ContractKind::Requires => "requires",
                ContractKind::RequiresSafety => "requires_safety",
                ContractKind::Ensures => "ensures",
            };
            self.line(format!("contract {kind} {}", sp(c.span)));
            self.nest(|d| d.expr(&c.expr));
        }
        if let Some(b) = &f.body {
            self.child("body", |d| d.block(b));
        }
    }

    fn opt_ty(&mut self, label: &str, t: Option<&TypeExpr>) {
        if let Some(t) = t {
            self.child(label, |d| d.ty(t));
        }
    }

    fn ty(&mut self, t: &TypeExpr) {
        let s = sp(t.span());
        let (head, children): (String, Vec<&TypeExpr>) = match t {
            TypeExpr::Path(p, _) => (format!("tpath {s} {}", path(p)), vec![]),
            TypeExpr::Unit(_) => (format!("tunit {s}"), vec![]),
            TypeExpr::Tuple(v, _) => (format!("ttuple {s}"), v.iter().collect()),
            TypeExpr::Generic(p, args, _) => (format!("tgeneric {s} {}", path(p)), args.iter().collect()),
            TypeExpr::Optional(t, _) => (format!("toptional {s}"), vec![t]),
            TypeExpr::Array(t, len, _) => {
                let len = match len {
                    ArrayLen::Lit(n) => n.to_string(),
                    ArrayLen::Name(n) => id(n),
                    ArrayLen::Other => "other".to_string(),
                };
                (format!("tarray {s} len={len}"), vec![t])
            }
            TypeExpr::Slice(t, _) => (format!("tslice {s}"), vec![t]),
            TypeExpr::Ref(m, t, _) => (format!("tref {s}{}", flag(*m, "mut")), vec![t]),
            TypeExpr::StaticRef(t, _) => (format!("tstaticref {s}"), vec![t]),
            TypeExpr::Ptr(m, t, _) => (format!("tptr {s}{}", flag(*m, "mut")), vec![t]),
            TypeExpr::Assoc(n, t, _) => (format!("tassoc {s} {}", id(n)), vec![t]),
            TypeExpr::Fn(params, ret, c, _) => {
                self.line(format!("tfn {s}{}", flag(*c, "extern_c")));
                self.nest(|d| {
                    for (m, t) in params {
                        d.line(format!("param {}", mode(*m)));
                        d.nest(|d| d.ty(t));
                    }
                    d.opt_ty("ret", ret.as_deref());
                });
                return;
            }
        };
        self.line(head);
        self.nest(|d| children.into_iter().for_each(|t| d.ty(t)));
    }

    fn pat(&mut self, p: &Pat) {
        let s = sp(p.span());
        match p {
            Pat::Wild(_) => self.line(format!("pwild {s}")),
            Pat::Unit(_) => self.line(format!("punit {s}")),
            Pat::Bind { name, var, sub, .. } => {
                self.line(format!("pbind {s} {}{}", id(name), flag(*var, "var")));
                self.nest(|d| sub.iter().for_each(|p| d.pat(p)));
            }
            Pat::Lit(e) => self.child(&format!("plit {s}"), |d| d.expr(e)),
            Pat::Range { lo, hi, inclusive, .. } => {
                self.line(format!("prange {s}{}", flag(*inclusive, "inclusive")));
                self.nest(|d| {
                    d.expr(lo);
                    hi.iter().for_each(|e| d.expr(e));
                });
            }
            Pat::Tuple(ps, _) => self.child(&format!("ptuple {s}"), |d| ps.iter().for_each(|p| d.pat(p))),
            Pat::Or(ps, _) => self.child(&format!("por {s}"), |d| ps.iter().for_each(|p| d.pat(p))),
            Pat::Variant { path: qual, dot, name, fields, rest, .. } => {
                let kind = if fields.is_some() { "fields" } else { "unit" };
                let flags = flag(*dot, "dot") + &flag(*rest, "rest");
                self.line(format!("pvariant {s} {} qual {} {kind}{flags}", id(name), path(qual)));
                self.nest(|d| fields.iter().flatten().for_each(|f| d.field_pat(f)));
            }
            Pat::Struct { path: p, fields, rest, .. } => {
                self.line(format!("pstruct {s} {}{}", path(p), flag(*rest, "rest")));
                self.nest(|d| fields.iter().for_each(|f| d.field_pat(f)));
            }
        }
    }

    fn field_pat(&mut self, f: &FieldPat) {
        self.line(format!("field {}", opt_id(f.name.as_ref())));
        self.nest(|d| d.pat(&f.pat));
    }

    fn block(&mut self, b: &Block) {
        self.line(format!("block {}", sp(b.span)));
        self.nest(|d| b.stmts.iter().for_each(|s| d.stmt(s)));
    }

    fn stmt(&mut self, s: &Stmt) {
        match s {
            Stmt::Bind { mutable, pat, ty, init, else_, span } => {
                self.line(format!("bind {} {}", sp(*span), if *mutable { "var" } else { "const" }));
                self.nest(|d| {
                    d.pat(pat);
                    d.opt_ty("type", ty.as_ref());
                    if let Some(e) = init {
                        d.child("init", |d| d.expr(e));
                    }
                    if let Some(b) = else_ {
                        d.child("else", |d| d.block(b));
                    }
                });
            }
            Stmt::Assign { place, op, op_span, value } => {
                let op = op.map_or("=".to_string(), |o| format!("{}=", o.symbol()));
                self.line(format!("assign {op} {}", sp(*op_span)));
                self.nest(|d| {
                    d.expr(place);
                    d.expr(value);
                });
            }
            Stmt::Ref { mutable, name, init, span } => {
                self.line(format!("ref {} {}{}", sp(*span), id(name), flag(*mutable, "mut")));
                self.nest(|d| d.expr(init));
            }
            Stmt::Defer { body, span } => self.child(&format!("defer {}", sp(*span)), |d| d.block(body)),
            Stmt::Expr { expr, semi } => {
                self.child(&format!("expr{}", flag(*semi, "semi")), |d| d.expr(expr))
            }
        }
    }

    fn expr(&mut self, e: &Expr) {
        let s = sp(e.span);
        if !self.leaf_expr(&e.kind, &s) && !self.control_expr(&e.kind, &s) {
            self.compound_expr(&e.kind, &s);
        }
    }

    fn label(l: &Option<Ident>) -> String {
        format!("label={}", opt_id(l.as_ref()))
    }

    /// Expressions without subexpressions; false for the others.
    fn leaf_expr(&mut self, k: &ExprKind, s: &str) -> bool {
        let text = match k {
            ExprKind::Int { digits, suffix } => {
                format!("int {s} {digits} {}", suffix.as_deref().unwrap_or("-"))
            }
            ExprKind::Float { text, suffix } => {
                format!("float {s} {text} {}", suffix.as_deref().unwrap_or("-"))
            }
            ExprKind::Bool(b) => format!("bool {s} {b}"),
            ExprKind::CStr(t) => format!("cstr {s} {}", q(t)),
            ExprKind::Unit => format!("unit {s}"),
            ExprKind::Name(n) => format!("name {s} {}", id(n)),
            ExprKind::Char(c) => format!("char {s} {:x}", u32::from(*c)),
            ExprKind::InferredVariant(n) => format!("dotvariant {s} {}", id(n)),
            ExprKind::Continue { label } => format!("continue {s} {}", Self::label(label)),
            ExprKind::Str(pieces) => {
                self.child(&format!("str {s}"), |d| pieces.iter().for_each(|p| d.str_piece(p)));
                return true;
            }
            _ => return false,
        };
        self.line(text);
        true
    }

    /// Branches, loops and jumps; false for other expressions.
    fn control_expr(&mut self, k: &ExprKind, s: &str) -> bool {
        match k {
            ExprKind::If { cond, then, else_ } => self.child(&format!("if {s}"), |d| {
                d.expr(cond);
                d.block(then);
                else_.iter().for_each(|e| d.expr(e));
            }),
            ExprKind::Block(b) => self.child(&format!("blockexpr {s}"), |d| d.block(b)),
            ExprKind::Unsafe(b) => self.child(&format!("unsafe {s}"), |d| d.block(b)),
            ExprKind::Unchecked(b) => self.child(&format!("unchecked {s}"), |d| d.block(b)),
            ExprKind::Loop { label, body } => {
                self.child(&format!("loop {s} {}", Self::label(label)), |d| d.block(body))
            }
            ExprKind::While { label, cond, body } => {
                self.child(&format!("while {s} {}", Self::label(label)), |d| {
                    d.expr(cond);
                    d.block(body);
                })
            }
            ExprKind::For { label, pat, mode: m, iter, body } => {
                self.child(&format!("for {s} {} {}", Self::label(label), mode(*m)), |d| {
                    d.pat(pat);
                    d.expr(iter);
                    d.block(body);
                })
            }
            ExprKind::Break { label, value } => self
                .child(&format!("break {s} {}", Self::label(label)), |d| {
                    value.iter().for_each(|v| d.expr(v))
                }),
            ExprKind::Return(v) => self.child(&format!("return {s}"), |d| v.iter().for_each(|v| d.expr(v))),
            ExprKind::Match { scrutinee, arms } => self.child(&format!("match {s}"), |d| {
                d.expr(scrutinee);
                arms.iter().for_each(|a| d.arm(a));
            }),
            _ => return false,
        }
        true
    }

    fn str_piece(&mut self, p: &StrPiece) {
        match p {
            StrPiece::Text(t) => self.line(format!("text {}", q(t))),
            StrPiece::Interp { expr, spec } => {
                let spec = spec.as_deref().map_or("-".to_string(), q);
                self.child(&format!("interp {spec}"), |d| d.expr(expr));
            }
        }
    }

    fn arm(&mut self, a: &MatchArm) {
        self.child("arm", |d| {
            d.pat(&a.pat);
            if let Some(g) = &a.guard {
                d.child("guard", |d| d.expr(g));
            }
            d.expr(&a.body);
        });
    }

    fn compound_expr(&mut self, k: &ExprKind, s: &str) {
        let unary = |op: UnOp| match op {
            UnOp::Neg => "-",
            UnOp::WrappingNeg => "wrapping-",
            UnOp::Not => "!",
            UnOp::BitNot => "~",
            UnOp::Deref => "*",
        };
        match k {
            ExprKind::Field { base, name } => {
                self.child(&format!("field {s} {}", id(name)), |d| d.expr(base))
            }
            ExprKind::TupleField { base, index, index_span } => {
                self.child(&format!("tuplefield {s} {index} {}", sp(*index_span)), |d| d.expr(base))
            }
            ExprKind::Call { callee, args } => self.child(&format!("call {s}"), |d| {
                d.expr(callee);
                for a in args {
                    d.line(format!("arg {} label={}", mode(a.mode), opt_id(a.label.as_ref())));
                    d.nest(|d| d.expr(&a.value));
                }
            }),
            ExprKind::Paren(e) => self.child(&format!("paren {s}"), |d| d.expr(e)),
            ExprKind::Take(e) => self.child(&format!("take {s}"), |d| d.expr(e)),
            ExprKind::Try(e) => self.child(&format!("try {s}"), |d| d.expr(e)),
            ExprKind::Unary { op, operand } => {
                self.child(&format!("unary {s} {}", unary(*op)), |d| d.expr(operand))
            }
            ExprKind::Binary { op, op_span, lhs, rhs } => {
                self.child(&format!("binary {s} {} {}", op.symbol(), sp(*op_span)), |d| {
                    d.expr(lhs);
                    d.expr(rhs);
                })
            }
            ExprKind::Cast { kind, expr, ty } => {
                let kind = match kind {
                    CastKind::Lossless => "as",
                    CastKind::Checked => "as?",
                    CastKind::Wrapping => "as!",
                };
                self.child(&format!("cast {s} {kind}"), |d| {
                    d.expr(expr);
                    d.ty(ty);
                })
            }
            _ => self.aggregate_expr(k, s),
        }
    }

    fn aggregate_expr(&mut self, k: &ExprKind, s: &str) {
        match k {
            ExprKind::Range { start, end, inclusive } => {
                let parts = format!("start={} end={}", start.is_some(), end.is_some());
                self.child(&format!("range {s} {parts}{}", flag(*inclusive, "inclusive")), |d| {
                    start.iter().chain(end.iter()).for_each(|e| d.expr(e));
                })
            }
            ExprKind::Array(v) => self.child(&format!("array {s}"), |d| v.iter().for_each(|e| d.expr(e))),
            ExprKind::Tuple(v) => self.child(&format!("tuple {s}"), |d| v.iter().for_each(|e| d.expr(e))),
            ExprKind::Repeat { value, count } => self.child(&format!("repeat {s}"), |d| {
                d.expr(value);
                d.expr(count);
            }),
            ExprKind::Index { base, index } => self.child(&format!("index {s}"), |d| {
                d.expr(base);
                d.expr(index);
            }),
            ExprKind::Instantiate { base, args } => self.child(&format!("instantiate {s}"), |d| {
                d.expr(base);
                args.iter().for_each(|e| d.expr(e));
            }),
            ExprKind::StructLit { path: p, fields, base } => {
                self.child(&format!("structlit {s} {}", path(p)), |d| {
                    for f in fields {
                        d.line(format!("field {}", id(&f.name)));
                        d.nest(|d| f.value.iter().for_each(|v| d.expr(v)));
                    }
                    if let Some(b) = base {
                        d.child("base", |d| d.expr(b));
                    }
                })
            }
            ExprKind::Is { expr, pat } => self.child(&format!("is {s}"), |d| {
                d.expr(expr);
                d.pat(pat);
            }),
            ExprKind::Closure { params, ret, body } => self.child(&format!("closure {s}"), |d| {
                for p in params {
                    d.line(format!("param {} {}", mode(p.mode), id(&p.name)));
                    d.nest(|d| d.opt_ty("type", p.ty.as_ref()));
                }
                d.opt_ty("ret", ret.as_ref());
                d.expr(body);
            }),
            _ => unreachable!("every expression kind is dumped"),
        }
    }
}

#[cfg(test)]
mod tests {
    fn dump(src: &str) -> String {
        let (tokens, lex) = crate::lexer::lex(src);
        assert!(!lex.has_errors());
        let (file, diags) = crate::parser::parse(tokens);
        super::dump(&file, &diags)
    }

    #[test]
    fn nodes_spans_and_errors() {
        let src = "import std.io.{Error as E}\nfn f(take p: P[i32]) -> i32? {\n    var n = p.x + 1\n    \
                   if n is .Some(_) { return None }\n    n += 1\n    Some(n as! i32)\n}\nfn g( {}\n";
        let expected = "\
file
  import 0:26 std@7:10 io@11:13 selective
    name 15:25 Error@15:20 alias=E@24:25
  item private 27:147 lang=-
    fn f@30:31 vis=private sig=27:55 test=- inline=- safety_doc_only=- link=- export=-
      param take p@37:38
        tgeneric 40:46 P@40:41
          tpath 42:45 i32@42:45
      ret
        toptional 51:55
          tpath 51:54 i32@51:54
      body
        block 56:147
          bind 62:77 var
            pbind 66:67 n@66:67
            init
              binary 70:77 + 74:75
                field 70:73 x@72:73
                  name 70:71 p@70:71
                int 76:77 1 -
          expr
            if 82:114
              is 85:98
                name 85:86 n@85:86
                pvariant 90:98 Some@91:95 qual - fields dot
                  field -
                    pwild 96:97
              block 99:114
                expr
                  return 101:112
                    name 108:112 None@108:112
          assign += 121:123
            name 119:120 n@119:120
            int 124:125 1 -
          expr
            call 130:145
              name 130:134 Some@130:134
              arg borrow label=-
                cast 135:144 as!
                  name 135:136 n@135:136
                  tpath 141:144 i32@141:144
error E0203 154 155
";
        assert_eq!(dump(src), expected);
    }
}
