//! Expressions of the typed IR dump (`andlang ir`); see the parent module.

use super::{flag, name, q, Dumper};
use crate::ir::*;

impl Dumper<'_> {
    pub(super) fn expr(&mut self, e: &Expr) {
        let at = format!(": {} @{}:{}", self.ty(e.ty), e.loc.span.start, e.loc.span.end);
        if !self.leaf(&e.kind, &at) && !self.control(&e.kind, &at) && !self.call_like(&e.kind, &at) {
            self.compound(&e.kind, &at);
        }
    }

    fn exprs(&mut self, head: &str, es: &[Expr]) {
        self.child(head, |d| es.iter().for_each(|e| d.expr(e)));
    }

    /// Expressions without subexpressions; false for the others.
    fn leaf(&mut self, k: &ExprKind, at: &str) -> bool {
        let text = match k {
            ExprKind::Int(i) => format!("int {i} {at}"),
            ExprKind::Float(f) => format!("float {f} {at}"),
            ExprKind::FloatLit(t) => format!("floatlit {t} {at}"),
            ExprKind::Bool(b) => format!("bool {b} {at}"),
            ExprKind::Str(s) => format!("str {} {at}", q(s)),
            ExprKind::Char(c) => format!("char {c:x} {at}"),
            ExprKind::Unit => format!("unit {at}"),
            ExprKind::Local(id) => format!("local {id} {at}"),
            ExprKind::Static(id) => format!("static {id} {at}"),
            ExprKind::Continue(l) => format!("continue {l} {at}"),
            ExprKind::FnRef(f) => format!("fnref {f} {at}"),
            ExprKind::SizeOf(t, align) => {
                format!("{} {} {at}", if *align { "alignof" } else { "sizeof" }, self.ty(*t))
            }
            ExprKind::ContractsOn(level) => format!("contractson {} {at}", name(level)),
            ExprKind::ContractFail(f) => {
                format!("contractfail {} {} {} {at}", name(f.side), q(&f.text), q(&f.function))
            }
            ExprKind::Take(p) => return self.place_expr("take", p, at),
            ExprKind::Move(p) => return self.place_expr("move", p, at),
            ExprKind::AddrOf(p, m) => return self.place_expr(&format!("addrof{}", flag(*m, "mut")), p, at),
            _ => return false,
        };
        self.line(text);
        true
    }

    fn place_expr(&mut self, head: &str, p: &Place, at: &str) -> bool {
        self.child(&format!("{head} {at}"), |d| d.place(p));
        true
    }

    /// Branches, blocks, loops and jumps; false for other expressions.
    fn control(&mut self, k: &ExprKind, at: &str) -> bool {
        match k {
            ExprKind::If(c, then, else_) => self.child(&format!("if {at}"), |d| {
                d.expr(c);
                d.block(then);
                else_.iter().for_each(|b| d.block(b));
            }),
            ExprKind::Block(b) => self.child(&format!("blockexpr {at}"), |d| d.block(b)),
            ExprKind::Loop(id, b) => self.child(&format!("loop {id} {at}"), |d| d.block(b)),
            ExprKind::While(id, c, b) => self.child(&format!("while {id} {at}"), |d| {
                d.expr(c);
                d.block(b);
            }),
            ExprKind::For { id, var, start, end, inclusive, body } => {
                let head = format!("for {id} var={var}{} {at}", flag(*inclusive, "inclusive"));
                self.child(&head, |d| {
                    d.expr(start);
                    d.expr(end);
                    d.block(body);
                })
            }
            ExprKind::ForEach { id, index, var, src, body } => {
                let index = index.map_or("-".to_string(), |i| i.to_string());
                self.child(&format!("foreach {id} index={index} var={var} {at}"), |d| {
                    d.iter_src(src);
                    d.block(body);
                })
            }
            ExprKind::Break(id, v) => {
                self.child(&format!("break {id} {at}"), |d| v.iter().for_each(|e| d.expr(e)))
            }
            ExprKind::Return(v) => self.child(&format!("return {at}"), |d| v.iter().for_each(|e| d.expr(e))),
            ExprKind::Match { scrutinee, arms, moves } => {
                self.child(&format!("match{} {at}", flag(*moves, "moves")), |d| {
                    d.expr(scrutinee);
                    arms.iter().for_each(|a| d.arm(a));
                })
            }
            ExprKind::Is(e, p, moves) => self.child(&format!("is{} {at}", flag(*moves, "moves")), |d| {
                d.expr(e);
                d.pat(p);
            }),
            _ => return false,
        }
        true
    }

    fn arm(&mut self, a: &Arm) {
        self.child("arm", |d| {
            d.pat(&a.pat);
            if let Some(g) = &a.guard {
                d.child("guard", |d| d.expr(g));
            }
            d.expr(&a.body);
        });
    }

    fn iter_src(&mut self, s: &IterSrc) {
        match s {
            IterSrc::Elems(p, m, span) => {
                let span = span.map_or("-".to_string(), |s| format!("{}:{}", s.start, s.end));
                self.child(&format!("elems{} @{span}", flag(*m, "mut")), |d| d.place(p));
            }
            IterSrc::Chars(e) => self.child("chars", |d| d.expr(e)),
            IterSrc::Bytes(e) => self.child("bytes", |d| d.expr(e)),
            IterSrc::CharIndices(e) => self.child("char_indices", |d| d.expr(e)),
            IterSrc::Lines(e) => self.child("lines", |d| d.expr(e)),
            IterSrc::Split(e, sep) => self.child("split", |d| {
                d.expr(e);
                d.expr(sep);
            }),
        }
    }

    /// Calls and the built-in operations with arguments; false for others.
    fn call_like(&mut self, k: &ExprKind, at: &str) -> bool {
        match k {
            ExprKind::Call(f, args) => self.child(&format!("call {f} {at}"), |d| d.args(args)),
            ExprKind::GenericCall(f, tys, args) => {
                let tys: Vec<String> = tys.iter().map(|&t| self.ty(t)).collect();
                self.child(&format!("gcall {f} [{}] {at}", tys.join(", ")), |d| d.args(args))
            }
            ExprKind::CallValue(callee, args) => self.child(&format!("callvalue {at}"), |d| {
                d.expr(callee);
                d.args(args);
            }),
            ExprKind::Intrinsic(i, args) => {
                self.child(&format!("intrinsic {} {at}", name(i)), |d| d.args(args))
            }
            ExprKind::FloatCall(f, es) => self.exprs(&format!("floatcall {} {at}", name(f)), es),
            ExprKind::StrCall(f, es) => self.exprs(&format!("strcall {} {at}", name(f)), es),
            ExprKind::Print(b, parts) => self.child(&format!("print {} {at}", name(b)), |d| d.fmt(parts)),
            ExprKind::Format(parts) => self.child(&format!("format {at}"), |d| d.fmt(parts)),
            ExprKind::Panic(parts) => self.child(&format!("panic {at}"), |d| d.fmt(parts)),
            ExprKind::Exit(e) => self.child(&format!("exit {at}"), |d| d.expr(e)),
            ExprKind::Closure { params, body, captures, locals } => {
                let ps: Vec<String> = params.iter().map(|p| p.to_string()).collect();
                let caps: Vec<String> =
                    captures.iter().map(|(id, m)| format!("{id}{}", if *m { "m" } else { "" })).collect();
                let head = format!(
                    "closure params=[{}] captures=[{}] locals={}..{} {at}",
                    ps.join(" "),
                    caps.join(" "),
                    locals.0,
                    locals.1
                );
                self.child(&head, |d| d.expr(body))
            }
            _ => return false,
        }
        true
    }

    fn args(&mut self, args: &[CallArg]) {
        for a in args {
            match a {
                CallArg::Borrow(e) => self.child("arg borrow", |d| d.expr(e)),
                CallArg::Take(e) => self.child("arg take", |d| d.expr(e)),
                CallArg::Mut(p, loc) => {
                    let at = format!("{}:{}", loc.span.start, loc.span.end);
                    self.child(&format!("arg mut @{at}"), |d| d.place(p));
                }
                CallArg::MutView(e, p, loc) => {
                    let at = format!("{}:{}", loc.span.start, loc.span.end);
                    self.child(&format!("arg mutview @{at}"), |d| {
                        d.expr(e);
                        d.place(p);
                    });
                }
            }
        }
    }

    fn fmt(&mut self, parts: &[FmtPart]) {
        for p in parts {
            match p {
                FmtPart::Text(t) => self.line(format!("text {}", q(t))),
                FmtPart::Value(e) => self.child("value", |d| d.expr(e)),
                FmtPart::Debug(e) => self.child("debug", |d| d.expr(e)),
                FmtPart::Spec(e, s) => self.child(&format!("spec {}", spec(s)), |d| d.expr(e)),
                FmtPart::User(e, f, tys) => {
                    let tys: Vec<String> = tys.iter().map(|&t| self.ty(t)).collect();
                    self.child(&format!("user {f} [{}]", tys.join(", ")), |d| d.expr(e));
                }
            }
        }
    }

    /// Operators, conversions and aggregates.
    fn compound(&mut self, k: &ExprKind, at: &str) {
        match k {
            ExprKind::Temp(e) => self.child(&format!("temp {at}"), |d| d.expr(e)),
            ExprKind::Deref(e) => self.child(&format!("deref {at}"), |d| d.expr(e)),
            ExprKind::PtrCast(e) => self.child(&format!("ptrcast {at}"), |d| d.expr(e)),
            ExprKind::Index(b, i) => self.child(&format!("index {at}"), |d| {
                d.expr(b);
                d.expr(i);
            }),
            ExprKind::Array(es) => self.exprs(&format!("array {at}"), es),
            ExprKind::Tuple(es) => self.exprs(&format!("tuple {at}"), es),
            ExprKind::Repeat(e, n) => self.child(&format!("repeat {n} {at}"), |d| d.expr(e)),
            ExprKind::Field(e, i) => self.child(&format!("field {i} {at}"), |d| d.expr(e)),
            ExprKind::Unary(op, e) => self.child(&format!("unary {} {at}", name(op)), |d| d.expr(e)),
            ExprKind::Binary(op, l, r) => self.child(&format!("binary {} {at}", op.symbol()), |d| {
                d.expr(l);
                d.expr(r);
            }),
            ExprKind::Convert(c, e) => self.child(&format!("convert {} {at}", name(c)), |d| d.expr(e)),
            ExprKind::Struct(s, fields) => self.child(&format!("struct {s} {at}"), |d| d.field_exprs(fields)),
            ExprKind::Variant(e, v, fields) => {
                self.child(&format!("variant {e} {v} {at}"), |d| d.field_exprs(fields))
            }
            ExprKind::Tag(e, tags) => {
                let tags: Vec<String> = tags.iter().map(|t| t.to_string()).collect();
                self.child(&format!("tag [{}] {at}", tags.join(" ")), |d| d.expr(e))
            }
            ExprKind::FromTag(en, e) => self.child(&format!("fromtag {en} {at}"), |d| d.expr(e)),
            ExprKind::Slice { base, lo, hi, inclusive } => {
                let parts = format!("lo={} hi={}", lo.is_some(), hi.is_some());
                self.child(&format!("slice {parts}{} {at}", flag(*inclusive, "inclusive")), |d| {
                    d.expr(base);
                    lo.iter().chain(hi.iter()).for_each(|e| d.expr(e));
                })
            }
            _ => unreachable!("every expression kind is dumped: {k:?}"),
        }
    }

    fn field_exprs(&mut self, fields: &[(u32, Expr)]) {
        for (i, e) in fields {
            self.child(&format!("field {i}"), |d| d.expr(e));
        }
    }
}

/// A format specification as written: `[[fill]align][+][#][0][width][.precision][type]`.
fn spec(s: &FmtSpec) -> String {
    let mut out = String::new();
    if let Some(a) = s.align {
        out.push(s.fill);
        out.push(a);
    }
    out.push_str(&flag(s.plus, "+").replace(' ', ""));
    out.push_str(&flag(s.alt, "#").replace(' ', ""));
    out.push_str(&flag(s.zero, "0").replace(' ', ""));
    if let Some(w) = s.width {
        out.push_str(&w.to_string());
    }
    if let Some(p) = s.precision {
        out.push('.');
        out.push_str(&p.to_string());
    }
    if s.kind != ' ' {
        out.push(s.kind);
    }
    q(&out)
}
