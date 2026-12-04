//! A text form of the typed IR (`andlang ir`), as the checker produces it,
//! so that the self-hosted checker can be compared with this one.
//!
//! The program's type tables come first (structs, enums, statics), then the
//! functions in table order. One node per line, indented two spaces per
//! level. An expression line is its kind and attributes, then `: TYPE` and
//! `@START:END` (bytes in its source file); its children follow. Types are
//! written out structurally (`Option[i32]`, `(i32, str)`, `mut ref T`); a
//! generic parameter of a template is `$N`. Strings are quoted as by
//! `andlang lex`, and floats are printed as `Display` prints them.

mod expr;

use super::*;
use crate::lexer::quoted;
use crate::source::{ModuleId, PackageId};
use std::fmt::Write as _;

pub fn dump(p: &Program) -> String {
    let mut d = Dumper { p, out: String::new(), depth: 0 };
    let libs = if p.link_libraries.is_empty() { "-".to_string() } else { p.link_libraries.join(",") };
    d.line(format!("program {} {} main={} link={libs}", p.package, p.module, p.main));
    d.nest(|d| {
        for (i, s) in p.structs.iter().enumerate() {
            d.structure(i, s);
        }
        for (i, e) in p.enums.iter().enumerate() {
            d.enumeration(i, e);
        }
        for (i, s) in p.statics.iter().enumerate() {
            d.line(format!("static {i} {} {} = {}", s.name, d.ty(s.ty), value(&s.value)));
        }
        for (i, f) in p.fns.iter().enumerate() {
            d.function(i, f);
        }
    });
    d.out
}

pub(super) struct Dumper<'a> {
    pub(super) p: &'a Program,
    out: String,
    depth: usize,
}

pub(super) fn q(s: &str) -> String {
    let mut out = String::new();
    quoted(&mut out, s);
    out
}

pub(super) fn flag(on: bool, name: &str) -> String {
    if on {
        format!(" {name}")
    } else {
        String::new()
    }
}

fn module(m: &ModuleId) -> String {
    match m.package {
        PackageId::Std => format!("std:{}", m.name),
        PackageId::User(n) => format!("u{n}:{}", m.name),
    }
}

pub(super) fn mode(m: crate::ast::ParamMode) -> &'static str {
    match m {
        crate::ast::ParamMode::Borrow => "borrow",
        crate::ast::ParamMode::Mut => "mut",
        crate::ast::ParamMode::Take => "take",
    }
}

/// A constant value of a static.
fn value(v: &crate::consteval::Value) -> String {
    use crate::consteval::Value;
    match v {
        Value::Int(i) => i.to_string(),
        Value::Float(f) => f.to_string(),
        Value::Bool(b) => b.to_string(),
        Value::Str(s) => q(s),
        Value::Unit => "()".to_string(),
        Value::Agg(vs) => format!("[{}]", vs.iter().map(value).collect::<Vec<_>>().join(", ")),
        Value::Variant(i, vs) => {
            format!("variant {i}[{}]", vs.iter().map(value).collect::<Vec<_>>().join(", "))
        }
    }
}

impl Dumper<'_> {
    pub(super) fn line(&mut self, text: impl AsRef<str>) {
        for _ in 0..self.depth {
            self.out.push_str("  ");
        }
        self.out.push_str(text.as_ref());
        self.out.push('\n');
    }

    pub(super) fn nest(&mut self, f: impl FnOnce(&mut Self)) {
        self.depth += 1;
        f(self);
        self.depth -= 1;
    }

    /// A labelled child: `label` on its own line, `f`'s nodes below it.
    pub(super) fn child(&mut self, label: &str, f: impl FnOnce(&mut Self)) {
        self.line(label);
        self.nest(f);
    }

    /// The type written out structurally.
    pub(super) fn ty(&self, t: Ty) -> String {
        let p = self.p;
        match t {
            Ty::Param(i) => format!("${i}"),
            Ty::Infer(i) => format!("?{i}"),
            Ty::Error => "{error}".to_string(),
            Ty::Tuple(i) => {
                let elems: Vec<String> = p.tuples[i as usize].iter().map(|&e| self.ty(e)).collect();
                format!("({})", elems.join(", "))
            }
            Ty::Array(a) => {
                let (e, n) = p.arrays[a as usize];
                format!("[{}; {n}]", self.ty(e))
            }
            Ty::Slice(s) => format!("[{}]", self.ty(p.slices[s as usize])),
            Ty::Boxed(b) => format!("Box[{}]", self.ty(p.boxes[b as usize])),
            Ty::Fn(f) => fn_ty_name(&p.fn_types[f as usize], &|t| self.ty(t)),
            Ty::Ref(r) => {
                let (t, m) = p.refs[r as usize];
                format!("{}ref {}", if m { "mut " } else { "" }, self.ty(t))
            }
            Ty::Ptr(r) => {
                let (t, m) = p.refs[r as usize];
                format!("*{}{}", if m { "mut " } else { "" }, self.ty(t))
            }
            t => p.ty_name(t),
        }
    }

    fn fields(&mut self, fields: &[FieldDef]) {
        for f in fields {
            self.line(format!("field {} {}{}", f.name, self.ty(f.ty), flag(f.static_ref, "static_ref")));
        }
    }

    fn structure(&mut self, i: usize, s: &StructDef) {
        let flags = flag(s.template, "template")
            + &flag(s.instance, "instance")
            + &flag(s.copy, "copy")
            + &flag(s.scoped, "scoped")
            + &flag(s.tuple, "tuple")
            + &flag(s.seq, "seq");
        let drop = s.drop_fn.map_or("-".to_string(), |f| f.to_string());
        self.line(format!("struct {i} {} {} drop={drop}{flags}", s.name, module(&s.module)));
        self.nest(|d| d.fields(&s.fields));
    }

    fn enumeration(&mut self, i: usize, e: &EnumDef) {
        let flags = flag(e.template, "template") + &flag(e.copy, "copy") + &flag(e.scoped, "scoped");
        let drop = e.drop_fn.map_or("-".to_string(), |f| f.to_string());
        let generic = match &e.generic {
            None => "-".to_string(),
            Some((g, args)) => {
                let g = match g {
                    Generic::Option => "Option".to_string(),
                    Generic::Result => "Result".to_string(),
                    Generic::User(t) => format!("enum{t}"),
                };
                let args: Vec<String> = args.iter().map(|&t| self.ty(t)).collect();
                format!("{g}[{}]", args.join(", "))
            }
        };
        self.line(format!(
            "enum {i} {} {} tag={} drop={drop} generic={generic}{flags}",
            e.name,
            module(&e.module),
            e.tag_ty.name()
        ));
        self.nest(|d| {
            for v in &e.variants {
                d.line(format!("variant {} {}", v.name, v.tag));
                d.nest(|d| d.fields(&v.fields));
            }
        });
    }

    fn local_kind(k: LocalKind) -> String {
        match k {
            LocalKind::Const => "const".to_string(),
            LocalKind::Var => "var".to_string(),
            LocalKind::Param(m) => format!("param {}", mode(m)),
            LocalKind::Ref(m) => if m { "ref mut" } else { "ref" }.to_string(),
        }
    }

    fn function(&mut self, i: usize, f: &Function) {
        let kind = match f.kind {
            FnKind::Normal => "normal",
            FnKind::Template => "template",
            FnKind::Instance => "instance",
            FnKind::Extern => "extern",
        };
        let inline = match f.inline {
            None => "-",
            Some(crate::ast::InlineHint::Inline) => "inline",
            Some(crate::ast::InlineHint::Never) => "never",
            Some(crate::ast::InlineHint::Cold) => "cold",
        };
        let flags = flag(f.borrows_first, "borrows_first") + &flag(f.preconditions, "preconditions");
        let export = f.export.as_deref().unwrap_or("-");
        let params: Vec<String> = f.params.iter().map(|p| p.to_string()).collect();
        self.line(format!(
            "fn {i} {} {kind} {} src={} params=[{}] ret={} loops={} export={export} inline={inline}{flags}",
            f.name,
            module(&f.module),
            f.source.0,
            params.join(" "),
            self.ty(f.ret),
            f.loops,
        ));
        self.nest(|d| {
            for (n, l) in f.locals.iter().enumerate() {
                let kind = Self::local_kind(l.kind);
                let pattern = flag(l.pattern, "pattern");
                let decl = format!("{}:{}", l.decl.start, l.decl.end);
                d.line(format!("local {n} {} {} {kind} @{decl}{pattern}", l.name, d.ty(l.ty)));
            }
            if f.kind != FnKind::Extern {
                d.block(&f.body);
            }
        });
    }

    pub(super) fn block(&mut self, b: &Block) {
        let ty = self.ty(b.ty);
        self.child(&format!("block : {ty}"), |d| {
            b.stmts.iter().for_each(|s| d.stmt(s));
            if let Some(t) = &b.tail {
                d.child("tail", |d| d.expr(t));
            }
        });
    }

    fn stmt(&mut self, s: &Stmt) {
        match s {
            Stmt::Let(id, init) => self.child(&format!("let {id}"), |d| init.iter().for_each(|e| d.expr(e))),
            Stmt::LetRef(id, place) => self.child(&format!("letref {id}"), |d| d.place(place)),
            Stmt::Defer(b) => self.child("defer", |d| d.block(b)),
            Stmt::Assign(place, e) => self.child("assign", |d| {
                d.place(place);
                d.expr(e);
            }),
            Stmt::CompoundAssign(place, op, e, loc) => {
                let at = format!("{}:{}", loc.span.start, loc.span.end);
                self.child(&format!("compound {} @{at}", op.symbol()), |d| {
                    d.place(place);
                    d.expr(e);
                })
            }
            Stmt::Expr(e) => self.child("expr", |d| d.expr(e)),
        }
    }

    /// A place: its root, then one line per projection.
    pub(super) fn place(&mut self, p: &Place) {
        let root = match p.root {
            Root::Local(id) => format!("local {id}"),
            Root::Static(id) => format!("static {id}"),
        };
        self.child(&format!("place {root}"), |d| {
            for proj in &p.path {
                match proj {
                    Proj::Field(i) => d.line(format!("field {i}")),
                    Proj::Deref => d.line("deref"),
                    Proj::Index(e, loc) => {
                        let at = format!("{}:{}", loc.span.start, loc.span.end);
                        d.child(&format!("index @{at}"), |d| d.expr(e));
                    }
                }
            }
        });
    }

    pub(super) fn pat(&mut self, p: &Pat) {
        match p {
            Pat::Wild => self.line("pwild"),
            Pat::Bind(id, sub) => self.child(&format!("pbind {id}"), |d| sub.iter().for_each(|p| d.pat(p))),
            Pat::Int(i) => self.line(format!("pint {i}")),
            Pat::Range(lo, hi) => self.line(format!("prange {lo} {hi}")),
            Pat::Bool(b) => self.line(format!("pbool {b}")),
            Pat::Str(s) => self.line(format!("pstr {}", q(s))),
            Pat::Tuple(ps) => self.child("ptuple", |d| ps.iter().for_each(|p| d.pat(p))),
            Pat::Or(ps) => self.child("por", |d| ps.iter().for_each(|p| d.pat(p))),
            Pat::Deref(p) => self.child("pderef", |d| d.pat(p)),
            Pat::Struct(s, fields) => self.child(&format!("pstruct {s}"), |d| d.field_pats(fields)),
            Pat::Variant(e, v, fields) => self.child(&format!("pvariant {e} {v}"), |d| d.field_pats(fields)),
        }
    }

    fn field_pats(&mut self, fields: &[(u32, Pat)]) {
        for (i, p) in fields {
            self.child(&format!("field {i}"), |d| d.pat(p));
        }
    }
}

/// The `Debug` name of a built-in enum value, which the self-hosted
/// compiler spells the same way.
pub(super) fn name(v: impl std::fmt::Debug) -> String {
    let mut s = String::new();
    let _ = write!(s, "{v:?}");
    s
}
