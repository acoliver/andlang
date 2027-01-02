//! `for` loops over ranges, arrays, slices, strings and the iteration protocol ([expr.loop], [trait.iter]).

use super::data::*;
use super::*;
use std::ops::ControlFlow;

impl FnChecker<'_, '_> {
    // --------------------------------------------------------------- `for`

    /// `for pat in [mut] iterable { body }` ([expr.loop]).
    pub(super) fn for_loop(
        &mut self,
        label: &Option<ast::Ident>,
        pat: &ast::Pat,
        mode: ParamMode,
        iter: &ast::Expr,
        body: &ast::Block,
        loc: Loc,
    ) -> ir::Expr {
        if let A::Range { start: Some(start), end: Some(end), inclusive } = &iter.kind {
            if mode == ParamMode::Mut {
                self.err("E0504", iter.span, "unexpected `mut`: a range yields values, not places");
                return error_expr(loc);
            }
            return self.range_for(label, pat, start, end, *inclusive, iter.span, body, loc);
        }
        if let A::Range { .. } = &iter.kind {
            self.err("E0200", iter.span, "`for` over an open range is not yet supported by stage0");
            return error_expr(loc);
        }
        // `xs.enumerate()`, `s.chars()`, `s.bytes()`, ...
        let mut enumerate = false;
        let mut source = iter;
        if let A::Call { callee, args } = &iter.kind {
            if let A::Field { base, name } = &callee.kind {
                if args.is_empty() && name.name == "enumerate" {
                    enumerate = true;
                    source = base;
                }
            }
        }
        let (src, elem, is_ref, init) = match self.iter_source(source, mode) {
            Some(Src::Builtin((a, b, c, d))) => (a, b, c, d),
            Some(Src::Proto(recv)) => {
                return self.protocol_for(label, pat, mode, recv, source, enumerate, body, loc);
            }
            None => return error_expr(loc),
        };
        let char_indices = matches!(src, IterSrc::CharIndices(_));
        let indexed = enumerate || char_indices;
        if enumerate && matches!(src, IterSrc::CharIndices(_)) {
            self.err("E0200", iter.span, "`char_indices().enumerate()` is not yet supported by stage0");
            return error_expr(loc);
        }
        let id = self.enter_loop(label, false);
        self.scopes.push(Vec::new());
        // The loop variables: (index, element), bound by the pattern.
        let (index_pat, elem_pat) = if indexed {
            match pat {
                ast::Pat::Tuple(ps, _) if ps.len() == 2 => (Some(&ps[0]), &ps[1]),
                _ => {
                    self.push(
                        Diagnostic::error("E0401", pat.span(), "this loop yields `(index, value)` pairs")
                            .with_help("bind both: `for (i, x) in ...`"),
                    );
                    self.scopes.pop();
                    self.loops.pop();
                    return error_expr(loc);
                }
            }
        } else {
            (None, pat)
        };
        let mut prelude = Vec::new();
        let index = index_pat.map(|p| self.loop_var(p, USIZE, LocalKind::Const, &mut prelude));
        let kind = if is_ref { LocalKind::Ref(mode == ParamMode::Mut) } else { LocalKind::Const };
        let var = self.loop_var(elem_pat, elem, kind, &mut prelude);
        let mut b = self.loop_body(body);
        if !prelude.is_empty() {
            prelude.append(&mut b.stmts);
            b.stmts = prelude;
        }
        self.scopes.pop();
        self.loops.pop();
        let e = ir::Expr { kind: ir::ExprKind::ForEach { id, index, var, src, body: b }, ty: Ty::Unit, loc };
        match init {
            // A temporary iterable is held in a hidden local for the loop.
            Some(s) => {
                let b = ir::Block { stmts: vec![s], tail: Some(Box::new(e)), ty: Ty::Unit };
                ir::Expr { kind: ir::ExprKind::Block(b), ty: Ty::Unit, loc }
            }
            None => e,
        }
    }

    /// A loop variable bound by a pattern: a name binds directly; any other
    /// pattern binds a hidden variable, destructured at the start of the
    /// body.
    pub(super) fn loop_var(
        &mut self,
        p: &ast::Pat,
        ty: Ty,
        kind: LocalKind,
        prelude: &mut Vec<ir::Stmt>,
    ) -> LocalId {
        match p {
            ast::Pat::Bind { name, var: false, sub: None, .. } if self.name_is_binding(&name.name) => {
                self.declare(&name.name, name.span, ty, kind)
            }
            ast::Pat::Wild(span) => {
                let id = self.declare("_", *span, ty, kind);
                self.scopes.last_mut().unwrap().pop();
                id
            }
            _ => {
                let id = self.declare("(item)", p.span(), ty, kind);
                self.scopes.last_mut().unwrap().pop();
                let loc = self.loc(p.span());
                let init = ir::Expr { kind: ir::ExprKind::Local(id), ty, loc };
                self.pattern_binding(p, init, LocalKind::Const, None, prelude);
                id
            }
        }
    }

    /// Whether a bare name in a pattern binds (it does not name a constant or
    /// a unit variant).
    pub(super) fn name_is_binding(&self, name: &str) -> bool {
        self.prelude_variant(name).is_none() && !matches!(self.g.items.get(name), Some(Item::Const(_)))
    }

    /// The source of a `for` loop that is not a range: (source, element
    /// type, whether the variable borrows the element).
    pub(super) fn iter_source(&mut self, e: &ast::Expr, mode: ParamMode) -> Option<Src> {
        if mode == ParamMode::Take {
            return self.take_source(e);
        }
        if let ControlFlow::Break(src) = self.string_source(e, mode) {
            return src;
        }
        // Arrays and slices: the elements, borrowed.
        if self.is_place_expr(e) {
            let (mut p, mut t) = if mode == ParamMode::Mut {
                self.mutable_place(e, "iterate with `mut` over")?
            } else {
                self.place(e)?
            };
            self.deref_place(&mut p, &mut t);
            let Some(et) = self.elem_of(t) else {
                if matches!(self.resolve(t), Ty::Str | Ty::String | Ty::Error) {
                    return self.not_iterable(t, e.span);
                }
                return Some(Src::Proto(Recv::Place(p, t)));
            };
            return Some(Src::Builtin((
                IterSrc::Elems(p, mode == ParamMode::Mut, Some(e.span)),
                et,
                true,
                None,
            )));
        }
        if mode == ParamMode::Mut {
            if let A::Index { .. } = &e.kind {
                let v = self.expr(e);
                let _ = v;
                self.err(
                    "E0200",
                    e.span,
                    "`for x in mut xs[a..b]` is not yet supported by stage0; loop over the indices",
                );
                return None;
            }
            self.err("E0503", e.span, "`for ... in mut` needs a place that can be modified");
            return None;
        }
        // A temporary (or a view): held in a hidden local for the loop.
        let v = self.expr(e);
        let t = self.resolve(v.ty);
        if t == Ty::Error {
            return None;
        }
        let Some(et) = self.elem_of(t) else {
            if matches!(t, Ty::Str | Ty::String) {
                return self.not_iterable(t, e.span);
            }
            return Some(Src::Proto(Recv::Value(v)));
        };
        let hidden = self.declare("(iterable)", e.span, v.ty, LocalKind::Const);
        self.locals[hidden].iterates = true;
        self.scopes.last_mut().unwrap().pop();
        Some(Src::Builtin((
            IterSrc::Elems(ir::Place::local(hidden), false, None),
            et,
            true,
            Some(ir::Stmt::Let(hidden, Some(v))),
        )))
    }

    /// `for x in take coll`: the collection is moved into the loop (an
    /// explicit `take` for a `var`, which stays usable after a new
    /// assignment; any other binding is simply moved).
    fn take_source(&mut self, e: &ast::Expr) -> Option<Src> {
        // `for x in take coll`: the collection is moved into the loop
        // (an explicit `take` for a `var`, which stays usable after a
        // new assignment; any other binding is simply moved).
        let is_var = matches!(&e.kind, A::Name(id) if self.lookup(&id.name).is_some_and(|l| self.locals[l].kind == LocalKind::Var));
        let v = if is_var { self.take(e, self.loc(e.span)) } else { self.expr(e) };
        if self.resolve(v.ty) == Ty::Error {
            return None;
        }
        let rt = self.resolve(v.ty);
        if matches!(rt, Ty::Array(_) | Ty::Slice(_) | Ty::Str | Ty::String) {
            self.err(
                "E0200",
                e.span,
                "`for ... in take` over an array, slice or string is not yet supported by stage0",
            );
            return None;
        }
        Some(Src::Proto(Recv::Value(v)))
    }

    /// `for c in s.chars()` and the other string pieces (`bytes`,
    /// `char_indices`, `split(sep)`, `lines`). Continue if `e` is not one
    /// of them; Break with the source, or None if an error was reported.
    fn string_source(&mut self, e: &ast::Expr, mode: ParamMode) -> ControlFlow<Option<Src>> {
        let A::Call { callee, args } = &e.kind else { return ControlFlow::Continue(()) };
        let A::Field { base, name } = &callee.kind else { return ControlFlow::Continue(()) };
        let which = name.name.as_str();
        if !matches!(which, "chars" | "bytes" | "char_indices" | "split" | "lines") {
            return ControlFlow::Continue(());
        }
        let recv = self.expr(base);
        let recv = self.auto_deref(recv);
        let rt = self.resolve(recv.ty);
        if !matches!(rt, Ty::Str | Ty::String) {
            return if rt == Ty::Error { ControlFlow::Break(None) } else { ControlFlow::Continue(()) };
        }
        if mode == ParamMode::Mut {
            self.err("E0504", e.span, "unexpected `mut`: string pieces cannot be modified");
            return ControlFlow::Break(None);
        }
        let s = Box::new(self.str_view(recv));
        let want = if which == "split" { 1 } else { 0 };
        if args.len() != want {
            self.err(
                "E0402",
                e.span,
                format!("`{}` takes {} argument{}", which, want, if want == 1 { "" } else { "s" }),
            );
            return ControlFlow::Break(None);
        }
        ControlFlow::Break(Some(Src::Builtin(match which {
            "chars" => (IterSrc::Chars(s), Ty::Char, false, None),
            "bytes" => (IterSrc::Bytes(s), Ty::Int(IntTy::U8), false, None),
            "char_indices" => (IterSrc::CharIndices(s), Ty::Char, false, None),
            "lines" => (IterSrc::Lines(s), Ty::Str, false, None),
            _ => {
                let sep = self.expr(&args[0].value);
                let (sep, ok) = self.coerce_expr(sep, Ty::Str, args[0].value.span, "expected");
                if !ok {
                    return ControlFlow::Break(None);
                }
                (IterSrc::Split(s, Box::new(sep)), Ty::Str, false, None)
            }
        })))
    }

    pub(super) fn not_iterable<T>(&mut self, t: Ty, span: Span) -> Option<T> {
        let msg = format!("cannot iterate over `{}` with `for`", self.show(t));
        self.push(Diagnostic::error("E0401", span, msg).with_help(
            "`for` iterates over ranges, arrays, slices, the `chars()`, `bytes()`, `char_indices()`, `split(sep)` and `lines()` of strings, and types that implement `Iterable` or `Iterator`",
        ));
        None
    }

    #[allow(clippy::too_many_arguments)]
    pub(super) fn range_for(
        &mut self,
        label: &Option<ast::Ident>,
        pat: &ast::Pat,
        start: &ast::Expr,
        end: &ast::Expr,
        inclusive: bool,
        iter_span: Span,
        body: &ast::Block,
        loc: Loc,
    ) -> ir::Expr {
        let s = self.expr(start);
        let e = self.expr(end);
        if !self.unify(s.ty, e.ty) {
            let msg = format!(
                "the range bounds have different types: `{}` and `{}`",
                self.show(s.ty),
                self.show(e.ty)
            );
            self.err("E0401", iter_span, msg);
        } else if !self.require(s.ty, Class::Int) {
            let msg = format!("`for` ranges must have integer bounds, found `{}`", self.show(s.ty));
            self.err("E0401", iter_span, msg);
        }
        let ty = s.ty;
        let id = self.enter_loop(label, false);
        self.scopes.push(Vec::new());
        let mut prelude = Vec::new();
        let var_id = self.loop_var(pat, ty, LocalKind::Const, &mut prelude);
        let mut b = self.loop_body(body);
        if !prelude.is_empty() {
            prelude.append(&mut b.stmts);
            b.stmts = prelude;
        }
        self.scopes.pop();
        self.loops.pop();
        ir::Expr {
            kind: ir::ExprKind::For {
                id,
                var: var_id,
                start: Box::new(s),
                end: Box::new(e),
                inclusive,
                body: b,
            },
            ty: Ty::Unit,
            loc,
        }
    }

    /// The trait method `name` of `t` if it is the lang trait `tr`'s.
    fn std_trait_method(&mut self, t: Ty, name: &str, tr: Lang) -> Option<(usize, Vec<(u32, Ty)>)> {
        let tid = self.g.lang_trait(tr)?;
        let (f, known) = self.trait_method(t, name, None)?;
        (self.g.fns[f].trait_ == Some(tid)).then_some((f, known))
    }

    /// `for x in coll` over a type that implements the iteration protocol
    /// ([trait.iter]):
    ///
    /// ```text
    /// { var it = coll.iter(); loop { match it.next() { Some(x) => body, _ => break } } }
    /// ```
    ///
    /// An iterator is iterated directly; `mut` uses `iter_mut` and `take`
    /// `into_iter`. `coll.enumerate()` also counts the elements.
    #[allow(clippy::too_many_arguments)]
    pub(super) fn protocol_for(
        &mut self,
        label: &Option<ast::Ident>,
        pat: &ast::Pat,
        mode: ParamMode,
        recv: Recv,
        source: &ast::Expr,
        enumerate: bool,
        body: &ast::Block,
        loc: Loc,
    ) -> ir::Expr {
        let span = source.span;
        let rt = self.resolve(match &recv {
            Recv::Place(_, t) => *t,
            Recv::Value(v) => v.ty,
        });
        let Some((init, method, tr)) = self.protocol_iter(recv, rt, mode, span) else {
            return error_expr(loc);
        };
        let it_ty = self.resolve(init.ty);
        if it_ty == Ty::Error {
            return error_expr(loc);
        }
        let it = self.declare("(iter)", span, init.ty, LocalKind::Var);
        self.locals[it].iterates = true;
        self.scopes.last_mut().unwrap().pop();
        let mut outer = vec![ir::Stmt::Let(it, Some(init))];
        let count = if enumerate {
            let c = self.declare("(count)", span, USIZE, LocalKind::Var);
            self.scopes.last_mut().unwrap().pop();
            let zero = ir::Expr { kind: ir::ExprKind::Int(0), ty: USIZE, loc };
            outer.push(ir::Stmt::Let(c, Some(zero)));
            Some(c)
        } else {
            None
        };
        let Some(next) = self.protocol_next(it, it_ty, method, tr, span) else {
            return error_expr(loc);
        };
        let Some((eid, ir::Generic::Option, args)) = self.generic_of(next.ty) else {
            return error_expr(loc);
        };
        let item = args[0];
        let id = self.enter_loop(label, false);
        self.scopes.push(Vec::new());
        let Some((index_pat, elem_pat)) = self.enumerate_pats(pat, enumerate) else {
            self.scopes.pop();
            self.loops.pop();
            return error_expr(loc);
        };
        let mut stmts = Vec::new();
        if let (Some(c), Some(ip)) = (count, index_pat) {
            let mut prelude = Vec::new();
            let index = self.loop_var(ip, USIZE, LocalKind::Const, &mut prelude);
            let cur = ir::Expr { kind: ir::ExprKind::Local(c), ty: USIZE, loc };
            stmts.push(ir::Stmt::Let(index, Some(cur)));
            let one = ir::Expr { kind: ir::ExprKind::Int(1), ty: USIZE, loc };
            stmts.push(ir::Stmt::CompoundAssign(ir::Place::local(c), BinOp::Add, one, loc));
            stmts.append(&mut prelude);
        }
        let mut prelude = Vec::new();
        let var = self.loop_var(elem_pat, item, LocalKind::Const, &mut prelude);
        // Bound by the `Some(x)` pattern, so declared up front.
        self.locals[var].pattern = true;
        stmts.append(&mut prelude);
        let mut b = self.loop_body(body);
        self.scopes.pop();
        self.loops.pop();
        stmts.append(&mut b.stmts);
        let body_ty = b.ty;
        let arm_body = ir::Block { stmts, tail: b.tail, ty: body_ty };
        let some = self.variant_index(eid, "Some").unwrap_or(1);
        let lp = protocol_loop(id, eid, some, var, arm_body, next, loc);
        let b = ir::Block { stmts: outer, tail: Some(Box::new(lp)), ty: Ty::Unit };
        ir::Expr { kind: ir::ExprKind::Block(b), ty: Ty::Unit, loc }
    }

    /// The loop's iterator: `iter()`, `iter_mut()` or `into_iter()` by
    /// `mode`, or the iterator itself (E0401 if there is neither). With
    /// the method and trait it came from.
    fn protocol_iter(
        &mut self,
        recv: Recv,
        rt: Ty,
        mode: ParamMode,
        span: Span,
    ) -> Option<(ir::Expr, &'static str, Lang)> {
        let (method, tr) = match mode {
            ParamMode::Borrow => ("iter", Lang::Iterable),
            ParamMode::Mut => ("iter_mut", Lang::IterableMut),
            ParamMode::Take => ("into_iter", Lang::IntoIterator),
        };
        let is_iterator =
            mode != ParamMode::Mut && self.std_trait_method(rt, "next", Lang::Iterator).is_some();
        let init = if let Some((f, known)) = self.std_trait_method(rt, method, tr) {
            self.user_call_known(f, &known, Some((recv, span)), &[], span)
        } else if is_iterator {
            // An iterator is the loop's state itself.
            match recv {
                Recv::Place(p, _) => self.place_expr(&p, self.loc(span)),
                Recv::Value(v) => v,
            }
        } else {
            let msg = format!("cannot iterate over `{}` with `for`", self.show(rt));
            let help = match mode {
                ParamMode::Borrow => "implement `Iterable` (or `Iterator`) for the type".to_string(),
                _ => format!(
                    "`for ... in {}` needs an implementation of `{}`",
                    mode_kw(mode),
                    self.g.lang_trait_name(tr)
                ),
            };
            self.push(Diagnostic::error("E0401", span, msg).with_help(help));
            return None;
        };
        Some((init, method, tr))
    }

    /// `it.next()` on the loop's iterator (E0703 if it is not one).
    fn protocol_next(
        &mut self,
        it: LocalId,
        it_ty: Ty,
        method: &str,
        tr: Lang,
        span: Span,
    ) -> Option<ir::Expr> {
        let Some((nf, nknown)) = self.std_trait_method(it_ty, "next", Lang::Iterator) else {
            let msg = format!("`{}` does not implement `Iterator`", self.show(it_ty));
            self.push(Diagnostic::error("E0703", span, msg).with_help(format!(
                "the `{}` of an `{}` implementation must be an iterator",
                method,
                self.g.lang_trait_name(tr)
            )));
            return None;
        };
        Some(self.user_call_known(
            nf,
            &nknown,
            Some((Recv::Place(ir::Place::local(it), it_ty), span)),
            &[],
            span,
        ))
    }

    /// The patterns of the index and the element: `(i, x)` for
    /// `enumerate()` (E0401 otherwise), or just the element.
    fn enumerate_pats<'p>(
        &mut self,
        pat: &'p ast::Pat,
        enumerate: bool,
    ) -> Option<(Option<&'p ast::Pat>, &'p ast::Pat)> {
        if enumerate {
            match pat {
                ast::Pat::Tuple(ps, _) if ps.len() == 2 => Some((Some(&ps[0]), &ps[1])),
                _ => {
                    self.push(
                        Diagnostic::error("E0401", pat.span(), "this loop yields `(index, value)` pairs")
                            .with_help("bind both: `for (i, x) in ...`"),
                    );
                    None
                }
            }
        } else {
            Some((None, pat))
        }
    }
}

fn mode_kw(m: ParamMode) -> &'static str {
    match m {
        ParamMode::Borrow => "",
        ParamMode::Mut => "mut",
        ParamMode::Take => "take",
    }
}

/// `loop { match next { Some(var) => body, _ => break } }`, where `some`
/// is the `Some` variant of the option enum `eid`.
fn protocol_loop(
    id: usize,
    eid: u32,
    some: u32,
    var: LocalId,
    arm_body: ir::Block,
    next: ir::Expr,
    loc: Loc,
) -> ir::Expr {
    let body_ty = arm_body.ty;
    let arms = vec![
        ir::Arm {
            pat: ir::Pat::Variant(eid, some, vec![(0, ir::Pat::Bind(var, None))]),
            guard: None,
            body: ir::Expr { kind: ir::ExprKind::Block(arm_body), ty: body_ty, loc },
        },
        ir::Arm {
            pat: ir::Pat::Wild,
            guard: None,
            body: ir::Expr { kind: ir::ExprKind::Break(id, None), ty: Ty::Never, loc },
        },
    ];
    let m = ir::Expr {
        kind: ir::ExprKind::Match { scrutinee: Box::new(next), arms, moves: false },
        ty: Ty::Unit,
        loc,
    };
    let lp = ir::Block { stmts: Vec::new(), tail: Some(Box::new(m)), ty: Ty::Unit };
    ir::Expr { kind: ir::ExprKind::Loop(id, lp), ty: Ty::Unit, loc }
}
