//! Calls of user functions: generic instantiation at the call and argument passing modes ([own.param]).

use super::*;

impl<'g, 'a> FnChecker<'g, 'a> {
    /// A call to a function or method of this module ([expr.call],
    /// [own.param]). `recv` is the receiver of a method call, which is the
    /// `self` argument.
    pub(super) fn user_call(
        &mut self,
        idx: usize,
        recv: Option<(Recv, Span)>,
        args: &[ast::Arg],
        span: Span,
    ) -> ir::Expr {
        self.user_call_known(idx, &[], recv, args, span)
    }

    /// A call of function `idx`. For a generic function, `known` gives the
    /// generic parameters the receiver's type determines; the others are
    /// inferred from the arguments and the expected type ([gen.decl]).
    pub(super) fn user_call_known(
        &mut self,
        idx: usize,
        known: &[(u32, Ty)],
        recv: Option<(Recv, Span)>,
        args: &[ast::Arg],
        span: Span,
    ) -> ir::Expr {
        let loc = self.loc(span);
        let name = self.g.fns[idx].decl.name.name.clone();
        let decl = self.g.fns[idx].decl;
        if decl.unsafe_ || (decl.extern_c && !decl.safe) {
            let what = if decl.extern_c { "foreign" } else { "unsafe" };
            self.require_unsafe(span, &format!("calling the {} function `{}`", what, name));
        } else if !decl.pure_ {
            self.require_pure(span, &format!("calling `{}`, which is not a `pure fn`,", name));
        }
        let generic = !self.g.fns[idx].generics.is_empty() && self.g.fns[idx].inst.is_none();
        let (tys, sig) = if generic {
            let tys = self.fresh_args(idx, known);
            let sig = self.sig_for(idx, &tys);
            (tys, sig)
        } else {
            (Vec::new(), self.g.sigs[idx].clone())
        };
        let params = sig.params;
        let ret = sig.ret;
        let mut out = Vec::new();
        let two_phase = recv.as_ref().is_some_and(|_| params[0].mode == ParamMode::Mut);
        let explicit = if recv.is_some() { &params[1..] } else { &params[..] };
        if let Some((r, rspan)) = recv {
            let p = &params[0];
            let rloc = self.loc(rspan);
            if let (ParamMode::Take, Recv::Place(pl, _)) = (p.mode, &r) {
                self.record_receiver_move(pl, rspan, &name);
            }
            match (p.mode, r) {
                (ParamMode::Mut, Recv::Place(pl, _)) => out.push(CallArg::Mut(pl, rloc)),
                (ParamMode::Mut, Recv::Value(_)) => unreachable!("checked by method_call"),
                (mode, r) => {
                    let v = match r {
                        Recv::Place(pl, _) => self.place_expr(&pl, rloc),
                        Recv::Value(v) => v,
                    };
                    out.push(if mode == ParamMode::Take { CallArg::Take(v) } else { CallArg::Borrow(v) });
                }
            }
        }
        self.std_callee = self.g.is_std(decl.name.span);
        let args_ok = self.call_args(&name, explicit, args, two_phase, &mut out, span);
        self.std_callee = false;
        if !args_ok {
            return error_expr(loc);
        }
        if generic {
            self.unify_assoc_args(idx, &tys);
            return ir::Expr { kind: ir::ExprKind::GenericCall(idx, tys, out), ty: ret, loc };
        }
        ir::Expr { kind: ir::ExprKind::Call(idx, out), ty: ret, loc }
    }

    /// Checks the explicit arguments of a call against `explicit` (after
    /// any receiver already in `out`), including exclusivity within the
    /// call ([own.excl]). Returns false if an error was reported.
    pub(super) fn call_args(
        &mut self,
        name: &str,
        explicit: &[SigParam],
        args: &[ast::Arg],
        two_phase: bool,
        out: &mut Vec<CallArg>,
        span: Span,
    ) -> bool {
        if !self.arity_ok(name, explicit.len(), args, span) {
            return false;
        }
        let mut ok = true;
        for (a, p) in args.iter().zip(explicit) {
            ok &= self.check_arg(name, a, p, out);
        }
        ok && self.mut_args_exclusive(out, two_phase) && self.closure_args_exclusive(out)
    }

    /// E0402 unless there are `n` arguments.
    fn arity_ok(&mut self, name: &str, n: usize, args: &[ast::Arg], span: Span) -> bool {
        if args.len() != n {
            for a in args {
                self.expr(&a.value);
            }
            let s = if n == 1 { "" } else { "s" };
            self.err(
                "E0402",
                span,
                format!(
                    "`{}` takes {} argument{} but {} {} given",
                    name,
                    n,
                    s,
                    args.len(),
                    if args.len() == 1 { "was" } else { "were" }
                ),
            );
            return false;
        }
        true
    }

    /// One argument against parameter `p`: its label, `mut` marker and
    /// type. Pushes it to `out`; false if an error was reported.
    fn check_arg(&mut self, name: &str, a: &ast::Arg, p: &SigParam, out: &mut Vec<CallArg>) -> bool {
        let mut ok = true;
        if let Some(l) = &a.label {
            if l.name != p.name {
                self.push(
                    Diagnostic::error(
                        "E0430",
                        l.span,
                        format!("argument label `{}` does not match the parameter `{}`", l.name, p.name),
                    )
                    .with_help("labels must name the parameters in order"),
                );
                ok = false;
            }
        }
        match (p.mode, a.mode) {
            (ParamMode::Mut, ParamMode::Mut)
                if self.elem_of(p.ty).is_some()
                    && matches!(&a.value.kind, A::Index { index, .. } if matches!(index.kind, A::Range { .. })) =>
            {
                match self.mut_view(&a.value, p.ty) {
                    Some(arg) => out.push(arg),
                    None => ok = false,
                }
            }
            (ParamMode::Mut, ParamMode::Mut) => {
                let Some((place, lt)) = self.mutable_place(&a.value, "pass as `mut`") else {
                    return false;
                };
                if !self.unify(lt, p.ty) {
                    let msg = format!(
                        "mismatched types: the parameter `{}` is `mut {}`, but the argument is `{}`",
                        p.name,
                        self.show(p.ty),
                        self.show(lt)
                    );
                    self.err("E0401", a.value.span, msg);
                    ok = false;
                }
                out.push(CallArg::Mut(place, self.loc(a.value.span)));
            }
            (ParamMode::Mut, _) => {
                self.expr(&a.value);
                self.push(
                    Diagnostic::error(
                        "E0504",
                        a.value.span,
                        format!(
                            "`{}` takes `{}` as `mut`; the argument needs the `mut` marker",
                            name, p.name
                        ),
                    )
                    .with_help("write `mut` before the argument: `f(mut x)`"),
                );
                ok = false;
            }
            (_, ParamMode::Mut) => {
                self.expr(&a.value);
                self.err(
                    "E0504",
                    a.value.span,
                    format!("unexpected `mut` marker: the parameter `{}` of `{}` is not `mut`", p.name, name),
                );
                ok = false;
            }
            (mode, _) => {
                let (arg, good) = self.value_arg(a, p, mode);
                ok &= good;
                out.push(arg);
            }
        }
        ok
    }

    /// An argument for a borrowed or `take` parameter. A `str` is accepted
    /// for a borrowed `String` parameter of a library function (map keys,
    /// `Borrow` in core/stdlib.md).
    fn value_arg(&mut self, a: &ast::Arg, p: &SigParam, mode: ParamMode) -> (CallArg, bool) {
        let v = self.expr_hint(&a.value, Some(p.ty));
        let v = if self.std_callee
            && mode == ParamMode::Borrow
            && self.resolve(p.ty) == Ty::String
            && self.resolve(v.ty) == Ty::Str
        {
            // Looked up as a `String` with the same contents.
            let loc = v.loc;
            ir::Expr {
                kind: ir::ExprKind::Intrinsic(ir::Intrinsic::StringFrom, vec![CallArg::Borrow(v)]),
                ty: Ty::String,
                loc,
            }
        } else {
            v
        };
        let (v, good) = self.coerce_expr(v, p.ty, a.value.span, "expected");
        (if mode == ParamMode::Take { CallArg::Take(v) } else { CallArg::Borrow(v) }, good)
    }

    /// Exclusivity within one call ([own.excl]): a place passed as `mut`
    /// cannot be used by any other argument; disjoint fields are
    /// different places (E0601).
    pub(super) fn mut_args_exclusive(&mut self, out: &[CallArg], two_phase: bool) -> bool {
        for (i, a) in out.iter().enumerate() {
            let (CallArg::Mut(place, mloc) | CallArg::MutView(_, place, mloc)) = a else { continue };
            let conflict = out.iter().enumerate().any(|(j, b)| {
                j != i
                    && match b {
                        CallArg::Mut(other, _) | CallArg::MutView(_, other, _) => {
                            other.overlaps(place) || (!(i == 0 && two_phase) && index_mentions(other, place))
                        }
                        // Two-phase borrows: a `mut self` receiver's borrow
                        // begins after the arguments are evaluated, so
                        // values computed from it (`v.push(v.len())`) do
                        // not conflict; a borrowed non-copy place stays
                        // live during the call and does. The borrow check
                        // finds arguments that change the receiver.
                        CallArg::Borrow(v) | CallArg::Take(v) if i == 0 && two_phase => {
                            self.borrow_overlaps(v, place)
                        }
                        CallArg::Borrow(v) | CallArg::Take(v) => mentions(v, place),
                    }
            });
            if conflict {
                let n = self.place_name(place);
                self.push(
                    Diagnostic::error(
                        "E0601",
                        mloc.span,
                        format!(
                            "`{}` is passed as `mut` and also used by another argument of the same call",
                            n
                        ),
                    )
                    .with_help(format!("copy the value first: `const copy = {}`", n)),
                );
                return false;
            }
        }
        true
    }

    /// A view carries its borrow into the call, even when the view is Copy.
    fn borrow_overlaps(&self, v: &ir::Expr, place: &ir::Place) -> bool {
        match &v.kind {
            ir::ExprKind::AddrOf(p, _) => p.overlaps(place),
            // Constructing an aggregate retains the borrows of its inputs.
            // Do not descend into computations that merely read those borrows.
            ir::ExprKind::Variant(_, _, fields) | ir::ExprKind::Struct(_, fields) => {
                fields.iter().any(|(_, value)| self.borrow_overlaps(value, place))
            }
            ir::ExprKind::Tuple(values) | ir::ExprKind::Array(values) => {
                values.iter().any(|value| self.borrow_overlaps(value, place))
            }
            ir::ExprKind::Repeat(value, n) => *n != 0 && self.borrow_overlaps(value, place),
            ir::ExprKind::Call(target, args) | ir::ExprKind::GenericCall(target, _, args)
                if self.g.is_scoped(self.resolve(v.ty)) =>
            {
                self.call_result_overlaps(*target, args, place)
            }
            ir::ExprKind::CallValue(_, args) if self.g.is_scoped(self.resolve(v.ty)) => {
                args.iter().any(|arg| self.result_arg_overlaps(arg, place))
            }
            ir::ExprKind::Block(_)
            | ir::ExprKind::If(..)
            | ir::ExprKind::Match { .. }
            | ir::ExprKind::Loop(..)
                if self.g.is_scoped(self.resolve(v.ty)) =>
            {
                self.branch_borrow_overlaps(v, place)
            }
            _ => self.direct_view_overlaps(v, place),
        }
    }

    /// A borrowed result derives from the receiver or the function's
    /// parameters ([own.ref.return]). The expect helpers derive from the
    /// payload only, not the message.
    fn call_result_overlaps(&self, target: usize, args: &[CallArg], place: &ir::Place) -> bool {
        let first_only = self.g.sigs[target].has_self
            || matches!(self.g.fn_lang(target), Some(Lang::OptionExpect | Lang::ResultExpect));
        let sources = if first_only { &args[..args.len().min(1)] } else { args };
        sources.iter().any(|arg| self.result_arg_overlaps(arg, place))
    }

    fn result_arg_overlaps(&self, arg: &CallArg, place: &ir::Place) -> bool {
        match arg {
            CallArg::Borrow(value) => match ir::place_of(value) {
                Some(p) => p.overlaps(place),
                None => self.borrow_overlaps(value, place),
            },
            CallArg::Mut(p, _) | CallArg::MutView(_, p, _) => p.overlaps(place),
            // A consumed argument can pass along borrows it already holds.
            CallArg::Take(value) => self.borrow_overlaps(value, place),
        }
    }

    fn branch_borrow_overlaps(&self, v: &ir::Expr, place: &ir::Place) -> bool {
        let tail_overlaps = |b: &ir::Block| b.tail.as_ref().is_some_and(|t| self.borrow_overlaps(t, place));
        match &v.kind {
            ir::ExprKind::Block(b) => tail_overlaps(b),
            ir::ExprKind::If(_, t, el) => tail_overlaps(t) || el.as_ref().is_some_and(tail_overlaps),
            ir::ExprKind::Match { arms, .. } => arms.iter().any(|a| self.borrow_overlaps(&a.body, place)),
            ir::ExprKind::Loop(id, body) => {
                let mut overlaps = false;
                body.for_each_break_value(*id, &mut |value| {
                    overlaps = overlaps || self.borrow_overlaps(value, place);
                });
                overlaps
            }
            _ => unreachable!("only branch expressions are passed here"),
        }
    }

    fn direct_view_overlaps(&self, v: &ir::Expr, place: &ir::Place) -> bool {
        if let Some(source) = Self::view_base(v) {
            return match ir::place_of(source) {
                Some(p) => p.overlaps(place),
                None => self.borrow_overlaps(source, place),
            };
        }
        !self.g.is_copy(self.resolve(v.ty)) && ir::place_of(v).is_some_and(|p| p.overlaps(place))
    }

    fn view_base(v: &ir::Expr) -> Option<&ir::Expr> {
        match &v.kind {
            ir::ExprKind::Slice { base, .. } => Some(base),
            ir::ExprKind::Intrinsic(ir::Intrinsic::StringAsStr, args) => {
                let [CallArg::Borrow(base)] = args.as_slice() else { unreachable!("string view receiver") };
                Some(base)
            }
            _ => None,
        }
    }

    /// A closure argument that assigns or mutably borrows what it captures
    /// conflicts with every other use of those variables (E0601).
    fn closure_args_exclusive(&mut self, out: &[CallArg]) -> bool {
        for (i, a) in out.iter().enumerate() {
            let CallArg::Borrow(ir::Expr { kind: ir::ExprKind::Closure { captures, .. }, .. }) = a else {
                continue;
            };
            for &(c, mutable) in captures {
                let place = ir::Place::local(c);
                let conflict = out.iter().enumerate().any(|(j, b)| {
                    j != i
                        && match b {
                            CallArg::Mut(other, _) | CallArg::MutView(_, other, _) => other.overlaps(&place),
                            CallArg::Borrow(v) | CallArg::Take(v) => mutable && mentions(v, &place),
                        }
                });
                if conflict {
                    self.closure_conflict(a, c, mutable);
                    return false;
                }
            }
        }
        true
    }

    /// E0601: closure argument `a` captures local `c` that another argument
    /// of the same call uses (`mutable`: the closure modifies it).
    fn closure_conflict(&mut self, a: &CallArg, c: LocalId, mutable: bool) {
        let n = self.locals[c].name.clone();
        let span = match a {
            CallArg::Borrow(v) => v.loc.span,
            _ => unreachable!(),
        };
        let msg = if mutable {
            format!("the closure modifies `{}`, which another argument of the same call uses", n)
        } else {
            format!("the closure uses `{}`, which another argument of the same call passes as `mut`", n)
        };
        self.push(
            Diagnostic::error("E0601", span, msg)
                .with_help("a closure borrows what it captures for as long as it is alive ([expr.closure])"),
        );
    }

    /// `x.field.0` for diagnostics.
    pub(super) fn place_name(&self, p: &ir::Place) -> String {
        let (mut s, mut t) = match p.root {
            ir::Root::Local(id) => (self.locals[id].name.clone(), self.locals[id].ty),
            ir::Root::Static(i) => (self.g.statics[i].name.name.clone(), Ty::Error),
        };
        for pr in &p.path {
            let i = match pr {
                ir::Proj::Field(i) => *i,
                ir::Proj::Index(..) => {
                    s = format!("{}[_]", s);
                    t = Ty::Error;
                    continue;
                }
                ir::Proj::Deref => {
                    if let Some((inner, _)) = self.ptr_parts(t) {
                        s = format!("(*{})", s);
                        t = inner;
                    } else {
                        t = self.pointee_of(t).unwrap_or(Ty::Error);
                    }
                    continue;
                }
            };
            match self.resolve(t) {
                Ty::Struct(sid) => {
                    let f = &self.g.structs[sid as usize].fields[i as usize];
                    s = format!("{}.{}", s, f.name);
                    t = f.ty;
                }
                Ty::Tuple(id) => {
                    s = format!("{}.{}", s, i);
                    t = self.g.tuples[id as usize][i as usize];
                }
                _ => s = format!("{}.{}", s, i),
            }
        }
        // `*p` rather than `(*p)` when nothing follows the dereference.
        if s.starts_with("(*")
            && s.ends_with(')')
            && s[1..].find(['(', ')']).is_some_and(|k| k + 2 == s.len())
        {
            s = s[1..s.len() - 1].to_string();
        }
        s
    }

    /// The argument of a print built-in: a `str`, or an interpolated string
    /// whose values are numbers, `bool` or `str` ([lex.literal.interp]).
    pub(super) fn format_parts(&mut self, arg: &ast::Expr) -> Option<Vec<FmtPart>> {
        if let A::Str(pieces) = &arg.kind {
            return self.interp_parts(pieces);
        }
        let v = self.expr(arg);
        let (v, ok) = self.coerce_expr(v, Ty::Str, arg.span, "expected");
        if !ok {
            return None;
        }
        Some(vec![FmtPart::Value(v)])
    }
}

/// Whether an index within `p` mentions `place`: `xs[n]` reads `n`.
fn index_mentions(p: &ir::Place, place: &ir::Place) -> bool {
    let mut found = false;
    p.for_each_index(&mut |i| found = found || mentions(i, place));
    found
}
