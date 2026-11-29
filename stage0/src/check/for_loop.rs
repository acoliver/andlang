//! `for` loops over ranges, arrays, slices, strings and the iteration protocol ([expr.loop], [trait.iter]).

use super::data::*;
use super::*;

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
    #[allow(clippy::excessive_nesting, clippy::too_many_lines)] // size debt: split this function
    pub(super) fn iter_source(&mut self, e: &ast::Expr, mode: ParamMode) -> Option<Src> {
        if mode == ParamMode::Take {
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
            return Some(Src::Proto(Recv::Value(v)));
        }
        if let A::Call { callee, args } = &e.kind {
            if let A::Field { base, name } = &callee.kind {
                let which = name.name.as_str();
                if matches!(which, "chars" | "bytes" | "char_indices" | "split" | "lines") {
                    let recv = self.expr(base);
                    let recv = self.auto_deref(recv);
                    let rt = self.resolve(recv.ty);
                    if matches!(rt, Ty::Str | Ty::String) {
                        if mode == ParamMode::Mut {
                            self.err("E0504", e.span, "unexpected `mut`: string pieces cannot be modified");
                            return None;
                        }
                        let s = Box::new(self.str_view(recv));
                        let want = if which == "split" { 1 } else { 0 };
                        if args.len() != want {
                            self.err(
                                "E0402",
                                e.span,
                                format!(
                                    "`{}` takes {} argument{}",
                                    which,
                                    want,
                                    if want == 1 { "" } else { "s" }
                                ),
                            );
                            return None;
                        }
                        return Some(Src::Builtin(match which {
                            "chars" => (IterSrc::Chars(s), Ty::Char, false, None),
                            "bytes" => (IterSrc::Bytes(s), Ty::Int(IntTy::U8), false, None),
                            "char_indices" => (IterSrc::CharIndices(s), Ty::Char, false, None),
                            "lines" => (IterSrc::Lines(s), Ty::Str, false, None),
                            _ => {
                                let sep = self.expr(&args[0].value);
                                let (sep, ok) =
                                    self.coerce_expr(sep, Ty::Str, args[0].value.span, "expected");
                                if !ok {
                                    return None;
                                }
                                (IterSrc::Split(s, Box::new(sep)), Ty::Str, false, None)
                            }
                        }));
                    }
                    if rt == Ty::Error {
                        return None;
                    }
                }
            }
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
            return Some(Src::Builtin((IterSrc::Elems(p, mode == ParamMode::Mut), et, true, None)));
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
        self.scopes.last_mut().unwrap().pop();
        Some(Src::Builtin((
            IterSrc::Elems(ir::Place::local(hidden), false),
            et,
            true,
            Some(ir::Stmt::Let(hidden, Some(v))),
        )))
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
}
