//! Indexing and slicing ([expr.index], [types.slice]) and the statements specific to arrays and strings.

use super::data::*;
use super::*;

impl FnChecker<'_, '_> {
    // ------------------------------------------------- indexing and slicing

    /// `base[index]` and slicing `base[a..b]`.
    pub(super) fn index_expr(&mut self, base: &ast::Expr, index: &ast::Expr, span: Span) -> ir::Expr {
        let loc = self.loc(span);
        if let Some(e) = self.generic_fn_value(base, &[index], span) {
            return e;
        }
        if let Some(e) = self.index_method(base, index, span) {
            return self.deref_value(e);
        }
        let b = self.expr(base);
        let b = self.auto_deref(b);
        if let A::Range { start, end, inclusive } = &index.kind {
            return self.slice_of(b, start.as_deref(), end.as_deref(), *inclusive, span);
        }
        let i = self.expr_hint(index, Some(USIZE));
        let it = self.resolve(b.ty);
        if matches!(it, Ty::Str | Ty::String) {
            self.push(
                Diagnostic::error("E0410", span, format!("a `{}` cannot be indexed by an integer", self.show(it)))
                    .with_help("use `s.byte_at(i)` for a byte, `s.chars()` for characters, or slice it with a range: `s[a..b]`"),
            );
            return error_expr(loc);
        }
        if it == Ty::Error {
            return error_expr(loc);
        }
        let Some(et) = self.elem_of(it) else {
            let msg = format!("the type `{}` cannot be indexed", self.show(it));
            self.err("E0405", span, msg);
            return error_expr(loc);
        };
        if !self.coerce(i.ty, USIZE, index.span, "indices have type") {
            return error_expr(loc);
        }
        ir::Expr { kind: ir::ExprKind::Index(Box::new(b), Box::new(i)), ty: et, loc }
    }

    /// `v[a, b, ...]` on a value: indexing takes one index ([expr.index]).
    /// The arguments are not checked: they may as well be types.
    pub(super) fn multi_index_error(&mut self, v: ir::Expr, n: usize, span: Span) {
        let v = self.auto_deref(v);
        let t = self.resolve(v.ty);
        let indexable = matches!(t, Ty::Str | Ty::String)
            || self.elem_of(t).is_some()
            || self.has_lang_impl(t, Lang::Index);
        let d = if indexable {
            Diagnostic::error("E0405", span, format!("an index is one expression, but this gives {}", n))
                .with_help("index once per dimension: `a[i][j]`")
        } else {
            Diagnostic::error("E0405", span, format!("the type `{}` cannot be indexed", self.show(t)))
        };
        self.push(d);
    }

    /// The type of a variable or a field path of one, without checking it.
    pub(super) fn simple_type(&self, e: &ast::Expr) -> Option<Ty> {
        match &e.kind {
            A::Name(id) => self.lookup(&id.name).map(|l| self.locals[l].ty),
            A::Paren(b) => self.simple_type(b),
            A::Field { base, name } => {
                let mut t = self.resolve(self.simple_type(base)?);
                while let Some(inner) = self.pointee_of(t) {
                    t = self.resolve(inner);
                }
                let Ty::Struct(s) = t else { return None };
                self.g.structs[s as usize].fields.iter().find(|f| f.name == name.name).map(|f| f.ty)
            }
            _ => None,
        }
    }

    /// Whether `base[i]` calls the `index` method of a library type (`Map`)
    /// rather than naming an element ([expr.index]).
    pub(super) fn index_hook(&self, base: &ast::Expr) -> bool {
        self.simple_type(base).is_some_and(|t| self.has_lang_impl(t, Lang::Index))
    }

    /// Whether `t`, or what it borrows or boxes, has an impl of the lang
    /// trait `l` (`Index`, `IndexMut`), for any trait arguments.
    fn has_lang_impl(&self, t: Ty, l: Lang) -> bool {
        let mut t = self.resolve(t);
        while let Some(inner) = self.pointee_of(t) {
            t = self.resolve(inner);
        }
        let Some(tid) = self.g.lang_trait(l) else { return false };
        let tpl = self.g.nominal_template(t);
        self.g.impls.iter().any(|imp| {
            imp.trait_.as_ref().is_some_and(|b| b.trait_id == tid)
                && self.g.nominal_template(imp.self_ty) == tpl
        })
    }

    /// Whether `e` is a field path into `x[i]`, where `x` is a mutable
    /// variable of a library type with an `index_mut` method (`Arena`).
    pub(super) fn mut_index_root(&self, e: &ast::Expr) -> bool {
        match &e.kind {
            A::Paren(b) | A::Field { base: b, .. } | A::TupleField { base: b, .. } => self.mut_index_root(b),
            A::Index { base, index } if !matches!(index.kind, A::Range { .. }) && self.index_hook(base) => {
                let mut root = &**base;
                while let A::Field { base, .. } | A::Paren(base) = &root.kind {
                    root = base;
                }
                let A::Name(id) = &root.kind else { return false };
                let Some(l) = self.lookup(&id.name) else { return false };
                let mutable =
                    matches!(self.locals[l].kind, LocalKind::Var | LocalKind::Param(ParamMode::Mut));
                mutable && self.simple_type(base).is_some_and(|t| self.has_lang_impl(t, Lang::IndexMut))
            }
            _ => false,
        }
    }

    /// `m[k]` through the `index` method: the borrow it returns.
    pub(super) fn index_method(
        &mut self,
        base: &ast::Expr,
        index: &ast::Expr,
        span: Span,
    ) -> Option<ir::Expr> {
        if matches!(index.kind, A::Range { .. }) || !self.index_hook(base) {
            return None;
        }
        self.index_method_named(base, index, Lang::Index, span)
    }

    /// `base[index]` as a call of the method of the lang trait `l`
    /// (`Index`, or `IndexMut` for an assignment); None (reported) if the
    /// type does not implement it.
    pub(super) fn index_method_named(
        &mut self,
        base: &ast::Expr,
        index: &ast::Expr,
        l: Lang,
        span: Span,
    ) -> Option<ir::Expr> {
        let t = self.simple_type(base).map(|t| self.resolve(t));
        let method =
            self.g.lang_trait(l).and_then(|tid| self.g.traits[tid as usize].methods.first().cloned());
        let has = t.is_some_and(|t| self.has_lang_impl(t, l));
        let Some((method, _)) = method.filter(|_| has) else {
            let tname = t.map(|t| self.show(t)).unwrap_or_default();
            self.push(
                Diagnostic::error(
                    "E0503",
                    span,
                    format!("an element of `{}` cannot be assigned through indexing", tname),
                )
                .with_help("use `get_mut(k)`, or `insert(k, v)` to replace the value"),
            );
            return None;
        };
        let name = ast::Ident { name: method, span: index.span };
        let arg = ast::Arg { label: None, mode: ParamMode::Borrow, value: index.clone() };
        Some(self.method_call(base, &name, std::slice::from_ref(&arg), span))
    }

    pub(super) fn slice_of(
        &mut self,
        b: ir::Expr,
        lo: Option<&ast::Expr>,
        hi: Option<&ast::Expr>,
        inclusive: bool,
        span: Span,
    ) -> ir::Expr {
        let loc = self.loc(span);
        let ty = match self.resolve(b.ty) {
            Ty::Error => return error_expr(loc),
            Ty::Str | Ty::String => Ty::Str,
            Ty::Array(a) => {
                let e = self.g.arrays[a as usize].0;
                self.g.intern_slice(e)
            }
            t @ Ty::Slice(_) => t,
            t @ Ty::Struct(_) if self.g.list_elem(t).is_some() => {
                let e = self.g.list_elem(t).unwrap();
                self.g.intern_slice(e)
            }
            other => {
                let msg = format!("the type `{}` cannot be sliced", self.show(other));
                self.err("E0405", span, msg);
                return error_expr(loc);
            }
        };
        let bound = |c: &mut Self, e: Option<&ast::Expr>| -> Option<Box<ir::Expr>> {
            let e = e?;
            let v = c.expr_hint(e, Some(USIZE));
            c.coerce(v.ty, USIZE, e.span, "slice bounds have type");
            Some(Box::new(v))
        };
        let lo = bound(self, lo);
        let hi = bound(self, hi);
        ir::Expr { kind: ir::ExprKind::Slice { base: Box::new(b), lo, hi, inclusive }, ty, loc }
    }

    /// A slicing expression `place[a..b]` passed to a `mut` slice parameter:
    /// a mutable view of the place's elements ([types.slice]).
    pub(super) fn mut_view(&mut self, e: &ast::Expr, param_ty: Ty) -> Option<CallArg> {
        let A::Index { base, index } = &e.kind else { return None };
        let A::Range { start, end, inclusive } = &index.kind else { return None };
        self.elem_of(param_ty)?;
        let (mut p, mut t) = self.mutable_place(base, "pass a mutable view of")?;
        self.deref_place(&mut p, &mut t);
        let rloc = self.loc(base.span);
        let b = self.place_expr(&p, rloc);
        let view = self.slice_of(b, start.as_deref(), end.as_deref(), *inclusive, e.span);
        if view.ty == Ty::Error {
            return Some(CallArg::Borrow(view));
        }
        if !self.unify(view.ty, param_ty) {
            let msg = format!(
                "mismatched types: expected `{}`, found `{}`",
                self.show(param_ty),
                self.show(view.ty)
            );
            self.err("E0401", e.span, msg);
        }
        Some(CallArg::MutView(view, p, self.loc(e.span)))
    }

    // ----------------------------------------------------------- statements

    /// `ref x = place` / `mut ref x = place` ([stmt.ref]). A temporary bound
    /// by `ref` lives until the end of the block: it is a `const` (or, for
    /// `mut ref`, a `var`) binding.
    pub(super) fn ref_stmt(
        &mut self,
        mutable: bool,
        name: &ast::Ident,
        init: &ast::Expr,
        out: &mut Vec<ir::Stmt>,
    ) {
        if self.is_place_expr(init) {
            let place = if mutable {
                self.mutable_place_code(init, "take a `mut ref` to", "E0604")
            } else {
                self.place(init)
            };
            let Some((p, ty)) = place else {
                // Declared anyway, so later uses are not reported as unknown.
                self.declare(&name.name, name.span, Ty::Error, LocalKind::Var);
                return;
            };
            let id = self.declare(&name.name, name.span, ty, LocalKind::Ref(mutable));
            out.push(ir::Stmt::LetRef(id, p));
            return;
        }
        // `mut ref v = xs[a..b]`: a mutable view of a mutable place.
        if let (true, A::Index { base, index }) = (mutable, &init.kind) {
            if let A::Range { start, end, inclusive } = &index.kind {
                let Some((mut p, mut t)) = self.mutable_place_code(base, "bind a mutable view of", "E0604")
                else {
                    self.declare(&name.name, name.span, Ty::Error, LocalKind::Var);
                    return;
                };
                self.deref_place(&mut p, &mut t);
                let rloc = self.loc(base.span);
                let b = self.place_expr(&p, rloc);
                let view = self.slice_of(b, start.as_deref(), end.as_deref(), *inclusive, init.span);
                let id = self.declare(&name.name, name.span, view.ty, LocalKind::Const);
                if matches!(self.resolve(view.ty), Ty::Slice(_)) {
                    self.mut_views.push(id);
                }
                out.push(ir::Stmt::Let(id, Some(view)));
                return;
            }
        }
        let v = self.expr(init);
        if let Some(p) = ir::place_of(&v) {
            if mutable && !self.ir_place_mutable(&p, init.span, "take a `mut ref` to", "E0604") {
                return;
            }
            let id = self.declare(&name.name, name.span, v.ty, LocalKind::Ref(mutable));
            out.push(ir::Stmt::LetRef(id, p));
            return;
        }
        let kind = if mutable { LocalKind::Var } else { LocalKind::Const };
        let id = self.declare(&name.name, name.span, v.ty, kind);
        self.locals[id].ref_temporary = true;
        out.push(ir::Stmt::Let(id, Some(v)));
    }

    /// Whether an IR place may be modified (for places produced by calls
    /// such as `b.get_mut()`).
    pub(super) fn ir_place_mutable(
        &mut self,
        p: &ir::Place,
        span: Span,
        verb: &str,
        code: &'static str,
    ) -> bool {
        let ir::Root::Local(local) = p.root else {
            self.err(code, span, format!("cannot {} a static; statics are immutable", verb));
            return false;
        };
        if self.borrow_changes_guard(p, span) {
            return false;
        }
        match self.locals[local].kind {
            LocalKind::Var | LocalKind::Param(ParamMode::Mut) | LocalKind::Ref(true) => true,
            _ => {
                let name = self.locals[local].name.clone();
                self.push(
                    Diagnostic::error(
                        code,
                        span,
                        format!("cannot {} `{}`: it is not mutable", verb, self.place_name(p)),
                    )
                    .with_help(format!("declare `{}` with `var`", name)),
                );
                false
            }
        }
    }

    /// `defer { ... }` ([stmt.defer]). `return`, `break` and `continue` may
    /// not leave the block (E0460).
    pub(super) fn defer_stmt(&mut self, body: &ast::Block, out: &mut Vec<ir::Stmt>) {
        let saved = self.defer_barrier;
        self.defer_barrier = Some(self.loops.len());
        let b = self.block_statement(body);
        self.defer_barrier = saved;
        out.push(ir::Stmt::Defer(b));
    }

    /// E0460 for a jump out of a `defer` block. `loop_index` is the target
    /// loop's position in the loop stack (None for `return` and `?`).
    pub(super) fn jump_out_of_defer(&mut self, loop_index: Option<usize>, span: Span, what: &str) -> bool {
        let Some(barrier) = self.defer_barrier else { return false };
        if loop_index.is_some_and(|i| i >= barrier) {
            return false;
        }
        self.push(
            Diagnostic::error("E0460", span, format!("`{}` cannot leave a `defer` block", what)).with_help(
                "a deferred block runs while its scope is already exiting; it must finish normally",
            ),
        );
        true
    }
}
