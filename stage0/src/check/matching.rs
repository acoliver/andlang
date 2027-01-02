//! `match` and `is` expressions and refutable bindings: arm types, exhaustiveness and its witnesses, and matching through borrows ([expr.match], [expr.is], [pat.exhaustive], [stmt.bind]).

use super::*;

impl<'g, 'a> FnChecker<'g, 'a> {
    /// Exhaustiveness ([pat.exhaustive]) and unreachable arms of a match on
    /// a value of type `t` (`what` is "match" or "binding").
    pub(super) fn check_arms(
        &mut self,
        arms: &[(ir::Pat, bool)],
        spans: &[Span],
        t: Ty,
        at: Span,
        what: &str,
    ) {
        if self.resolve(t) == Ty::Error {
            return;
        }
        let (unreachable, missing) = {
            let ctx = PatTypes { c: self };
            let rows: Vec<(exhaust::DPat, bool)> =
                arms.iter().map(|(p, guard)| (exhaust::lower(p, t, &ctx), *guard)).collect();
            let r = exhaust::check(&rows, t, &ctx);
            let missing: Vec<String> = r.missing.iter().map(|w| self.witness(w, t)).collect();
            (r.unreachable, missing)
        };
        for i in unreachable {
            if i < spans.len() {
                self.push(
                    Diagnostic::warning("W0801", spans[i], "unreachable match arm")
                        .with_help("the arms before it match every value this one matches"),
                );
            }
        }
        if missing.is_empty() {
            return;
        }
        let list = match missing.len() {
            1 => format!("`{}` is", missing[0]),
            n => {
                let quoted: Vec<String> = missing.iter().map(|m| format!("`{}`", m)).collect();
                format!("{} and {} are", quoted[..n - 1].join(", "), quoted[n - 1])
            }
        };
        if what == "match" {
            self.push(
                Diagnostic::error("E0801", at, format!("non-exhaustive match: {} not covered", list))
                    .with_help("add arms for them, or a `_ => ...` arm for every other value"),
            );
        } else {
            self.push(
                Diagnostic::error(
                    "E0802",
                    at,
                    format!("refutable pattern in a binding: {} not covered", list),
                )
                .with_help("add `else { ... }` that leaves the block (`const ... else`), or use `match`"),
            );
        }
    }

    /// A value that no arm matches, as source text.
    pub(super) fn witness(&self, w: &exhaust::DPat, t: Ty) -> String {
        use exhaust::{Ctor, DPat};
        let DPat::Ctor(c, args) = w else { return "_".into() };
        let t = self.resolve(t);
        let list = |me: &Self, tys: &[Ty]| -> Vec<String> {
            args.iter().zip(tys).map(|(a, &ft)| me.witness(a, ft)).collect()
        };
        match (c, t) {
            (Ctor::Variant(v), Ty::Enum(e)) => {
                let name = self.variant_name(e, *v);
                let tys: Vec<Ty> = self.variant_fields(e, *v).into_iter().map(|(_, t)| t).collect();
                if tys.is_empty() {
                    name
                } else {
                    format!("{}({})", name, list(self, &tys).join(", "))
                }
            }
            (Ctor::Bool(b), _) => b.to_string(),
            (Ctor::Range(a, b), _) => {
                let it = match t {
                    Ty::Int(it) => it,
                    _ => IntTy::I64,
                };
                // Witnesses are written as patterns: bounds are literals.
                let show = |v: i128| v.to_string();
                if *a == it.min() && *b == it.max() {
                    "_".into()
                } else if a == b {
                    show(*a)
                } else if *b == it.max() {
                    format!("{}..", show(*a))
                } else {
                    format!("{}..={}", show(*a), show(*b))
                }
            }
            (Ctor::Single, Ty::Tuple(id)) => {
                format!("({})", list(self, &self.g.tuples[id as usize]).join(", "))
            }
            (Ctor::Single, Ty::Struct(sid)) => {
                let info = &self.g.structs[sid as usize];
                let tys: Vec<Ty> = info.fields.iter().map(|f| f.ty).collect();
                let parts = list(self, &tys);
                match info.decl.kind {
                    ast::StructKind::Unit => info.decl.name.name.clone(),
                    ast::StructKind::Tuple(_) => format!("{}({})", info.decl.name.name, parts.join(", ")),
                    ast::StructKind::Named(_) => {
                        let named: Vec<String> = parts
                            .iter()
                            .zip(&info.fields)
                            .filter(|(p, _)| *p != "_")
                            .map(|(p, f)| format!("{}: {}", f.name, p))
                            .collect();
                        if named.is_empty() {
                            format!("{} {{ .. }}", info.decl.name.name)
                        } else {
                            format!("{} {{ {}, .. }}", info.decl.name.name, named.join(", "))
                        }
                    }
                }
            }
            // A borrow is matched by the pattern for what it points to.
            (Ctor::Single, Ty::Ref(r)) => self.witness(&args[0], self.g.refs[r as usize].0),
            (Ctor::Single, _) => "()".into(),
            (Ctor::Str(s), _) => format!("{:?}", s),
            _ => "_".into(),
        }
    }

    /// The type of a `match` so far, joined with an arm's (E0401 if they
    /// differ).
    fn join_arm(&mut self, ty: Option<Ty>, body: &ir::Expr, span: Span) -> Ty {
        let Some(t) = ty else { return body.ty };
        if !self.unify(body.ty, t) {
            let msg =
                format!("`match` arms have different types: `{}` and `{}`", self.show(t), self.show(body.ty));
            self.err("E0401", span, msg);
        }
        t
    }

    pub(super) fn match_expr(
        &mut self,
        scrut: &ast::Expr,
        arms: &[ast::MatchArm],
        hint: Option<Ty>,
        span: Span,
    ) -> ir::Expr {
        let loc = self.loc(span);
        let s = self.expr(scrut);
        let (s, held) = self.match_through_ref(s, scrut.span);
        let st = s.ty;
        let mut out = Vec::new();
        let mut ty: Option<Ty> = None;
        let mut pat_errors = false;
        for arm in arms {
            self.scopes.push(Vec::new());
            let before = self.g.diags.error_count();
            let first = self.locals.len();
            let pat = self.pat(&arm.pat, st, LocalKind::Const, &mut Vec::new(), None);
            pat_errors |= self.g.diags.error_count() != before;
            self.guard_binds.push(first..self.locals.len());
            let guard = arm.guard.as_ref().map(|g| self.cond(g));
            self.guard_binds.pop();
            let body = self.expr_hint(&arm.body, ty.or(hint));
            self.scopes.pop();
            if self.resolve(body.ty) != Ty::Never {
                ty = Some(self.join_arm(ty, &body, arm.body.span));
            }
            out.push(ir::Arm { pat, guard, body });
        }
        let rows: Vec<(ir::Pat, bool)> = out.iter().map(|a| (a.pat.clone(), a.guard.is_some())).collect();
        let spans: Vec<Span> = arms.iter().map(|a| a.pat.span()).collect();
        if !pat_errors {
            self.check_arms(&rows, &spans, st, scrut.span, "match");
        }
        let ty = ty.unwrap_or(Ty::Never);
        let m = ir::Expr {
            kind: ir::ExprKind::Match { scrutinee: Box::new(s), arms: out, moves: false },
            ty,
            loc,
        };
        Self::after_held(held, m)
    }

    /// `{ const (recv) = held; e }`, or `e`.
    pub(super) fn after_held(held: Option<ir::Stmt>, e: ir::Expr) -> ir::Expr {
        match held {
            Some(stmt) => {
                let (ty, loc) = (e.ty, e.loc);
                ir::Expr {
                    kind: ir::ExprKind::Block(ir::Block { stmts: vec![stmt], tail: Some(Box::new(e)), ty }),
                    ty,
                    loc,
                }
            }
            None => e,
        }
    }

    /// A borrowed scrutinee is matched as the value it borrows; the
    /// pattern's bindings borrow from it ([pat.forms]).
    pub(super) fn match_through_ref(&mut self, v: ir::Expr, span: Span) -> (ir::Expr, Option<ir::Stmt>) {
        if !matches!(self.resolve(v.ty), Ty::Ref(_)) {
            return (v, None);
        }
        // A borrow that is not in a variable is held in a hidden one, so
        // the match reads through it instead of consuming a copy.
        let (mut v, held) = if matches!(v.kind, ir::ExprKind::Local(_)) {
            (v, None)
        } else {
            let (ty, loc) = (v.ty, v.loc);
            let (tmp, stmt) = self.hold(v, span);
            (ir::Expr { kind: ir::ExprKind::Local(tmp), ty, loc }, Some(stmt))
        };
        while matches!(self.resolve(v.ty), Ty::Ref(_)) {
            v = self.deref_value(v);
        }
        (v, held)
    }

    /// `expr is pattern` ([expr.is]). In a condition (`if`, `while`, and the
    /// operands of `&&` there) the bindings stay in scope for the rest of
    /// the condition and the guarded block; elsewhere they bind nothing
    /// usable.
    pub(super) fn is_expr(&mut self, e: &ast::Expr, p: &ast::Pat, in_cond: bool, span: Span) -> ir::Expr {
        let loc = self.loc(span);
        let v = self.expr(e);
        // In a condition the bindings outlive the `is`, so a borrowed
        // temporary cannot be held in a block around it.
        let (v, held) = if in_cond && !matches!(v.kind, ir::ExprKind::Local(_)) {
            (v, None)
        } else {
            self.match_through_ref(v, e.span)
        };
        if !in_cond {
            self.scopes.push(Vec::new());
        }
        let pat = self.pat(p, v.ty, LocalKind::Const, &mut Vec::new(), None);
        if !in_cond {
            self.pop_cond_scope();
        }
        Self::after_held(
            held,
            ir::Expr { kind: ir::ExprKind::Is(Box::new(v), pat, false), ty: Ty::Bool, loc },
        )
    }

    /// A binding statement with a pattern other than a single name:
    /// destructuring, or `const pattern = value else { ... }`
    /// ([stmt.bind]).
    pub(super) fn pattern_binding(
        &mut self,
        pat: &ast::Pat,
        init: ir::Expr,
        kind: LocalKind,
        else_: Option<&ast::Block>,
        out: &mut Vec<ir::Stmt>,
    ) {
        let loc = init.loc;
        let ty = init.ty;
        // The `else` block is checked before the pattern declares its
        // names: they are not bound there.
        let else_b = else_.map(|b| {
            let blk = self.block(b);
            if self.resolve(blk.ty) != Ty::Never {
                let end = Span { start: b.span.end.saturating_sub(1), ..b.span };
                self.push(
                    Diagnostic::error(
                        "E0520",
                        end,
                        "the `else` block of `const ... else` must not finish normally",
                    )
                    .with_help("end it with `return`, `break`, `continue` or a panic"),
                );
            }
            blk
        });
        let errors = self.g.diags.error_count();
        let p = self.pat(pat, ty, kind, &mut Vec::new(), None);
        // A pattern with errors would give misleading witnesses.
        if else_b.is_none() && self.g.diags.error_count() == errors {
            self.check_arms(&[(p.clone(), false)], &[], ty, pat.span(), "binding");
        }
        let is = ir::Expr { kind: ir::ExprKind::Is(Box::new(init), p, true), ty: Ty::Bool, loc };
        match else_b {
            None => out.push(ir::Stmt::Expr(is)),
            Some(b) => {
                let not = ir::Expr { kind: ir::ExprKind::Unary(UnOp::Not, Box::new(is)), ty: Ty::Bool, loc };
                let e = ir::Expr { kind: ir::ExprKind::If(Box::new(not), b, None), ty: Ty::Unit, loc };
                out.push(ir::Stmt::Expr(e));
            }
        }
    }
}
