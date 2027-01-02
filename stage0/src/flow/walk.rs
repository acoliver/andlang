//! The analysis of blocks, statements and expressions, with loops run to a fixpoint.

use super::*;
use crate::ir::UnOp;

impl Analyzer<'_> {
    pub(super) fn block(&mut self, b: &mut Block, s: &mut State, consume_tail: bool) {
        let base = self.defers.len();
        // The state when the latest `defer` was registered, for analyzing
        // the real body if the end of the block is unreachable.
        let mut registered: Vec<(usize, State)> = Vec::new();
        for (i, stmt) in b.stmts.iter_mut().enumerate() {
            if let Stmt::Defer(d) = stmt {
                self.defers.push(d.clone());
                registered.push((i, s.clone()));
                continue;
            }
            self.stmt(stmt, s);
        }
        if let Some(t) = &mut b.tail {
            self.expr(t, s, consume_tail);
        }
        // The deferred blocks run at the end, in reverse order. Their
        // bodies are rewritten once (moves are flagged at run time).
        self.defers.truncate(base);
        for (i, at) in registered.into_iter().rev() {
            let Stmt::Defer(d) = &mut b.stmts[i] else { unreachable!() };
            if s.is_some() {
                self.block(d, s, false);
            } else {
                let mut st = at;
                self.block(d, &mut st, false);
            }
        }
    }

    /// Checks the deferred blocks registered since `from` against the state
    /// at an early exit (`return`, `break`, `continue`), and returns the
    /// state they leave, which is the one the jump's target sees.
    pub(super) fn run_defers(&mut self, from: usize, s: &State) -> State {
        if s.is_none() {
            return None;
        }
        let mut st = s.clone();
        // `block` checks a deferred block against the guard it is written
        // in; the guard a jump leaves does not restrict it.
        let guard = self.guard.take();
        for i in (from..self.defers.len()).rev() {
            let mut d = self.defers[i].clone();
            self.block(&mut d, &mut st, false);
        }
        self.guard = guard;
        st
    }

    pub(super) fn stmt(&mut self, stmt: &mut Stmt, s: &mut State) {
        match stmt {
            Stmt::Let(id, init) => match init {
                Some(e) => {
                    self.expr(e, s, true);
                    if let ExprKind::Closure { captures, .. } = &e.kind {
                        let name = self.f.locals[*id].name.clone();
                        for &(c, _) in captures {
                            self.frozen[c] = Some((name.clone(), self.f.locals[*id].decl));
                        }
                    }
                    if let Some(st) = s {
                        st[*id] = St::Init;
                    }
                }
                // A declaration in a loop starts uninitialized on every
                // iteration.
                None => {
                    if let Some(st) = s {
                        st[*id] = St::Uninit;
                    }
                }
            },
            Stmt::Assign(place, e) => {
                self.expr(e, s, true);
                self.proj_indices(place, s);
                self.assign(place, e.loc.span, s);
            }
            Stmt::CompoundAssign(place, _, e, loc) => {
                self.expr(e, s, false);
                self.proj_indices(place, s);
                self.use_place(place, loc.span, false, false, s);
                self.assign(place, loc.span, s);
            }
            Stmt::Expr(e) => self.expr(e, s, false),
            Stmt::LetRef(id, place) => {
                self.proj_indices(place, s);
                let span = self.f.locals[*id].decl;
                let place = place.clone();
                self.use_place(&place, span, false, false, s);
                if let Some(st) = s {
                    st[*id] = St::Init;
                }
            }
            Stmt::Defer(_) => unreachable!("handled by block"),
        }
    }

    pub(super) fn expr(&mut self, e: &mut Expr, s: &mut State, consume: bool) {
        if place_of(e).is_some() {
            self.expr_indices(e, s);
            let place = place_of(e).unwrap();
            if self.use_place(&place, e.loc.span, consume, false, s) {
                e.kind = ExprKind::Move(place);
            }
            return;
        }
        // Only the outermost projection can move a field. Its bases are
        // non-places too, so place_flow visits them via expr_kind directly.
        if let ExprKind::Field(base, _) = &e.kind {
            if consume && self.quiet == 0 && e.ty != Ty::Never && !self.p.is_copy(e.ty) {
                self.check_temporary_move(base, e.loc.span);
            }
        }
        self.expr_kind(e, s, consume);
        // A borrowed temporary with a destructor is destroyed at the end of
        // its statement.
        let wrap = !consume
            && e.ty != Ty::Never
            && !matches!(e.kind, ExprKind::Temp(_) | ExprKind::Move(_))
            && self.p.needs_drop(e.ty);
        if wrap {
            let ty = e.ty;
            let loc = e.loc;
            let inner = std::mem::replace(e, Expr { kind: ExprKind::Unit, ty, loc });
            e.kind = ExprKind::Temp(Box::new(inner));
        }
    }

    /// The flow of an expression: what it moves, borrows and initializes
    /// ([own.move], [own.init]).
    pub(super) fn expr_kind(&mut self, e: &mut Expr, s: &mut State, consume: bool) {
        match e.kind {
            ExprKind::Int(_)
            | ExprKind::Float(_)
            | ExprKind::FloatLit(_)
            | ExprKind::Bool(_)
            | ExprKind::Str(_)
            | ExprKind::Char(_)
            | ExprKind::FnRef(_)
            | ExprKind::ContractsOn(_)
            | ExprKind::ContractFail(_)
            | ExprKind::Unit => {}
            ExprKind::Local(_) | ExprKind::Static(_) => unreachable!("handled as places"),
            ExprKind::Closure { .. }
            | ExprKind::CallValue(..)
            | ExprKind::Format(..)
            | ExprKind::Intrinsic(..)
            | ExprKind::FloatCall(..)
            | ExprKind::StrCall(..)
            | ExprKind::Call(..)
            | ExprKind::GenericCall(..)
            | ExprKind::Print(..)
            | ExprKind::Panic(..)
            | ExprKind::Exit(..) => self.call_flow(e, s),
            ExprKind::Array(..)
            | ExprKind::Repeat(..)
            | ExprKind::Slice { .. }
            | ExprKind::Struct(..)
            | ExprKind::Tuple(..)
            | ExprKind::Unary(..)
            | ExprKind::Convert(..)
            | ExprKind::Binary(..)
            | ExprKind::Variant(..)
            | ExprKind::Tag(..)
            | ExprKind::FromTag(..) => self.value_flow(e, s),
            ExprKind::Take(..)
            | ExprKind::Move(..)
            | ExprKind::AddrOf(..)
            | ExprKind::Temp(..)
            | ExprKind::PtrCast(..)
            | ExprKind::SizeOf(..)
            | ExprKind::Field(..)
            | ExprKind::Index(..)
            | ExprKind::Deref(..) => self.place_flow(e, s, consume),
            ExprKind::If(..) | ExprKind::Block(..) | ExprKind::Is(..) | ExprKind::Match { .. } => {
                self.branch_flow(e, s, consume)
            }
            ExprKind::Return(..) | ExprKind::Break(..) | ExprKind::Continue(..) => self.jump_flow(e, s),
            ExprKind::ForEach { .. } | ExprKind::Loop(..) | ExprKind::While(..) | ExprKind::For { .. } => {
                self.loop_flow(e, s)
            }
        }
        // Code after an expression of type `Never` is unreachable.
        if e.ty == Ty::Never {
            *s = None;
        }
    }

    /// Calls, closures and formatting: arguments are evaluated in order.
    fn call_flow(&mut self, e: &mut Expr, s: &mut State) {
        let span = e.loc.span;
        match &mut e.kind {
            // The body runs zero or more times, wherever the closure is
            // called: it sees the captures as they are now, and its own
            // effects on them are not tracked past it.
            ExprKind::Closure { params, body, captures, .. } => {
                for &(c, _) in captures.iter() {
                    self.use_place(&Place::local(c), span, false, false, s);
                }
                let mut bs = s.clone();
                if let Some(st) = &mut bs {
                    for &p in params.iter() {
                        st[p] = St::Init;
                    }
                }
                let saved = std::mem::take(&mut self.defers);
                self.captured.push(captures.iter().map(|c| c.0).collect());
                self.expr(body, &mut bs, true);
                self.captured.pop();
                self.defers = saved;
            }
            ExprKind::CallValue(c, args) => {
                self.expr(c, s, false);
                self.args(args, s);
            }
            ExprKind::Format(parts) => {
                for p in parts {
                    p.for_each_expr_mut(&mut |v| self.expr(v, s, false));
                }
            }
            ExprKind::Intrinsic(_, args) => self.args(args, s),
            ExprKind::FloatCall(_, xs) | ExprKind::StrCall(_, xs) => {
                for x in xs {
                    self.expr(x, s, false);
                }
            }
            ExprKind::Call(_, args) | ExprKind::GenericCall(_, _, args) => self.args(args, s),
            ExprKind::Print(_, parts) | ExprKind::Panic(parts) => {
                for p in parts {
                    p.for_each_expr_mut(&mut |v| self.expr(v, s, false));
                }
            }
            ExprKind::Exit(x) => self.expr(x, s, false),
            _ => unreachable!("`expr_kind` sends only its own kinds to `call_flow`"),
        }
    }

    /// Aggregates and operators: their operands are evaluated in order.
    fn value_flow(&mut self, e: &mut Expr, s: &mut State) {
        match &mut e.kind {
            ExprKind::Array(xs) => {
                for x in xs {
                    self.expr(x, s, true);
                }
            }
            ExprKind::Repeat(x, _) => self.expr(x, s, true),
            // A view borrows its base; a temporary base lives to the end of
            // the statement.
            ExprKind::Slice { base, lo, hi, .. } => {
                self.expr(base, s, false);
                for b in [lo, hi].into_iter().flatten() {
                    self.expr(b, s, false);
                }
            }
            ExprKind::Struct(_, fields) => {
                for (_, f) in fields {
                    self.expr(f, s, true);
                }
            }
            ExprKind::Tuple(elems) => {
                for x in elems {
                    self.expr(x, s, true);
                }
            }
            ExprKind::Unary(_, x) | ExprKind::Convert(_, x) => self.expr(x, s, false),
            // As in a condition, so that `is` bindings are assigned in the
            // rest of an `&&` chain ([expr.is]); afterwards either path.
            ExprKind::Binary(BinOp::And, l, r) => {
                let (lt, lf) = self.cond_states(l, s);
                let (rt, rf) = self.cond_states(r, &lt);
                *s = join(&join(&rt, &rf), &lf);
            }
            ExprKind::Binary(BinOp::Or, l, r) => {
                let (lt, lf) = self.cond_states(l, s);
                let (rt, rf) = self.cond_states(r, &lf);
                *s = join(&lt, &join(&rt, &rf));
            }
            ExprKind::Binary(_, l, r) => {
                self.expr(l, s, false);
                self.expr(r, s, false);
            }
            ExprKind::Variant(_, _, fields) => {
                for (_, f) in fields {
                    self.expr(f, s, true);
                }
            }
            ExprKind::Tag(x, _) | ExprKind::FromTag(_, x) => self.expr(x, s, false),
            _ => unreachable!("`expr_kind` sends only its own kinds to `value_flow`"),
        }
    }

    /// Moves, borrows and reads of places and of parts of temporaries.
    fn place_flow(&mut self, e: &mut Expr, s: &mut State, consume: bool) {
        let span = e.loc.span;
        let ety = e.ty;
        match &mut e.kind {
            ExprKind::Take(place) => {
                self.proj_indices(place, s);
                let place = place.clone();
                self.use_place(&place, span, true, true, s);
            }
            ExprKind::Move(place) => {
                let place = place.clone();
                self.use_place(&place, span, true, false, s);
            }
            // A borrow reads the place (it must be initialized).
            ExprKind::AddrOf(place, _) => {
                self.proj_indices(place, s);
                let place = place.clone();
                self.use_place(&place, span, false, false, s);
            }
            ExprKind::Temp(x) => self.expr_kind(x, s, false),
            ExprKind::PtrCast(x) => self.expr(x, s, false),
            ExprKind::SizeOf(..) => {}
            // The base of a field of a temporary is itself a temporary.
            // A field of an element or of what a temporary points to: only
            // the field is used.
            ExprKind::Field(base, _) if matches!(base.kind, ExprKind::Index(..) | ExprKind::Deref(_)) => {
                self.expr_kind(base, s, false);
                self.temp_part_move(consume, ety, span, "a part of a temporary");
            }
            ExprKind::Field(base, _) => self.expr_kind(base, s, true),
            // An element or the inside of a temporary (`make()[i]`): the
            // temporary is consumed, the index read.
            ExprKind::Index(base, idx) => {
                self.expr_kind(base, s, true);
                self.expr(idx, s, false);
                self.temp_part_move(consume, ety, span, "an element of a temporary array");
            }
            ExprKind::Deref(base) => {
                let what = if matches!(base.ty, Ty::Ref(_)) {
                    "a value reached through a borrow"
                } else if matches!(base.ty, Ty::Ptr(_)) {
                    "a value reached through a raw pointer (use `std.ptr.read`)"
                } else {
                    "the contents of a temporary `Box`"
                };
                self.expr_kind(base, s, true);
                self.temp_part_move(consume, ety, span, what);
            }
            _ => unreachable!("`expr_kind` sends only its own kinds to `place_flow`"),
        }
    }

    /// A field move must leave every enclosing destructor a whole value.
    /// Index and dereference projections have their own E0530 check.
    fn check_temporary_move(&mut self, mut base: &Expr, span: Span) {
        let mut inner_drop = false;
        while let ExprKind::Field(parent, _) = &base.kind {
            inner_drop |= self.p.has_drop_impl(base.ty);
            base = parent;
        }
        if matches!(base.kind, ExprKind::Index(..) | ExprKind::Deref(_)) {
            return;
        }
        let owner = if self.p.has_drop_impl(base.ty) {
            "a temporary"
        } else if inner_drop {
            "a part of a temporary"
        } else {
            return;
        };
        self.diags.push(
            Diagnostic::error(
                "E0532",
                span,
                format!("cannot move a field out of {owner} whose type implements `Drop`"),
            )
            .with_help("move the whole value, or replace the field instead of moving it"),
        );
    }

    /// `if`, blocks, `is` and `match`: the states of the branches join.
    fn branch_flow(&mut self, e: &mut Expr, s: &mut State, consume: bool) {
        match &mut e.kind {
            ExprKind::If(c, t, el) => {
                let (mut ts, mut es) = self.cond_states(c, s);
                self.block(t, &mut ts, true);
                if let Some(el) = el {
                    self.block(el, &mut es, true);
                }
                *s = join(&ts, &es);
            }
            ExprKind::Block(b) => self.block(b, s, true),
            ExprKind::Is(x, pat, moves) => {
                let src = self.scrutinee(x, *moves, s);
                self.bind(pat, x.ty, src.as_ref(), *moves, s);
            }
            ExprKind::Match { scrutinee, arms, moves } => {
                // A moving match (`?`, `unwrap`, `expect`, `unwrap_or`)
                // consumes the whole value, like a method taking `self`.
                let src = if *moves {
                    self.expr(scrutinee, s, true);
                    None
                } else {
                    self.scrutinee(scrutinee, false, s)
                };
                let mut out: State = None;
                for arm in arms {
                    let mut st = s.clone();
                    self.bind(&arm.pat, scrutinee.ty, src.as_ref(), *moves, &mut st);
                    if let Some(g) = &mut arm.guard {
                        let outer = self.guard.replace(g.loc.span);
                        // The body runs only when the guard is true.
                        st = self.cond_states(g, &st).0;
                        self.guard = outer;
                    }
                    // An arm's value is the match's value.
                    let _ = consume;
                    self.expr(&mut arm.body, &mut st, true);
                    out = join(&out, &st);
                }
                *s = out;
            }
            _ => unreachable!("`expr_kind` sends only its own kinds to `branch_flow`"),
        }
    }

    /// `return`, `break` and `continue`: the state flows to their target.
    fn jump_flow(&mut self, e: &mut Expr, s: &mut State) {
        match &mut e.kind {
            ExprKind::Return(v) => {
                if let Some(v) = v {
                    self.expr(v, s, true);
                }
                self.run_defers(0, s);
                *s = None;
            }
            ExprKind::Break(id, v) => {
                let id = *id;
                if let Some(v) = v {
                    self.expr(v, s, true);
                }
                let out = self.run_defers(self.loop_defers[id], s);
                self.loops[id].breaks = join(&self.loops[id].breaks, &out);
                *s = None;
            }
            ExprKind::Continue(id) => {
                let id = *id;
                let out = self.run_defers(self.loop_defers[id], s);
                self.loops[id].continues = join(&self.loops[id].continues, &out);
                *s = None;
            }
            _ => unreachable!("`expr_kind` sends only its own kinds to `jump_flow`"),
        }
    }

    /// Loops: the body runs until the state at its head is stable.
    fn loop_flow(&mut self, e: &mut Expr, s: &mut State) {
        let span = e.loc.span;
        match &mut e.kind {
            ExprKind::ForEach { id, index, var, src, body } => {
                match src {
                    IterSrc::Elems(place, ..) => {
                        self.proj_indices(place, s);
                        let place = place.clone();
                        self.use_place(&place, span, false, false, s);
                    }
                    IterSrc::Chars(x) | IterSrc::Bytes(x) | IterSrc::CharIndices(x) | IterSrc::Lines(x) => {
                        self.expr(x, s, false)
                    }
                    IterSrc::Split(a, b) => {
                        self.expr(a, s, false);
                        self.expr(b, s, false);
                    }
                }
                let (var, index) = (*var, *index);
                let exit = self.iterate(*id, s, |a, head| {
                    let mut st = head.clone();
                    // The loop variable, and the counter of `enumerate()`.
                    for l in std::iter::once(var).chain(index) {
                        init_local(&mut st, l);
                    }
                    a.block(body, &mut st, false);
                    (st, head.clone())
                });
                *s = exit;
            }
            ExprKind::Loop(id, body) => {
                let exit = self.iterate(*id, s, |a, head| {
                    let mut st = head.clone();
                    a.block(body, &mut st, false);
                    (st, None)
                });
                *s = exit;
            }
            ExprKind::While(id, cond, body) => {
                let exit = self.iterate(*id, s, |a, head| {
                    let (mut st, after_cond) = a.cond_states(cond, head);
                    a.block(body, &mut st, false);
                    (st, after_cond)
                });
                *s = exit;
            }
            ExprKind::For { id, var, start, end, body, .. } => {
                self.expr(start, s, false);
                self.expr(end, s, false);
                let var = *var;
                let exit = self.iterate(*id, s, |a, head| {
                    let mut st = head.clone();
                    if let Some(v) = &mut st {
                        v[var] = St::Init;
                    }
                    a.block(body, &mut st, false);
                    // Zero iterations are possible: the head state exits too.
                    (st, head.clone())
                });
                *s = exit;
            }
            _ => unreachable!("`expr_kind` sends only its own kinds to `loop_flow`"),
        }
    }

    /// E0530 for moving a non-copy part out of an indexed or boxed
    /// temporary (the rest of it could not be destroyed separately).
    pub(super) fn temp_part_move(&mut self, consume: bool, ty: Ty, span: Span, what: &str) {
        if consume && !self.p.is_copy(ty) && ty != Ty::Never && self.quiet == 0 {
            self.diags.push(
                Diagnostic::error("E0530", span, format!("cannot move out of {}", what))
                    .with_help("store the temporary in a binding first, or copy the part you need"),
            );
        }
    }

    pub(super) fn args(&mut self, args: &mut [CallArg], s: &mut State) {
        for a in args {
            match a {
                CallArg::Borrow(v) => self.expr(v, s, false),
                CallArg::Take(v) => self.expr(v, s, true),
                CallArg::Mut(place, loc) => {
                    self.proj_indices(place, s);
                    let (place, span) = (place.clone(), loc.span);
                    self.use_place(&place, span, false, false, s);
                }
                CallArg::MutView(view, _, _) => self.expr(view, s, false),
            }
        }
    }

    /// Evaluates the value matched by a pattern. Returns its place if it is
    /// one (its parts are then bound in place); a temporary is consumed.
    /// A condition's states when it is true and when it is false: the
    /// bindings of an `is` hold on the true path through `&&`, and after
    /// the left side of `||` is false ([expr.is]).
    pub(super) fn cond_states(&mut self, c: &mut Expr, s: &State) -> (State, State) {
        match &mut c.kind {
            ExprKind::Binary(BinOp::And, l, r) => {
                let (lt, lf) = self.cond_states(l, s);
                let (rt, rf) = self.cond_states(r, &lt);
                (rt, join(&lf, &rf))
            }
            ExprKind::Binary(BinOp::Or, l, r) => {
                let (lt, lf) = self.cond_states(l, s);
                let (rt, rf) = self.cond_states(r, &lf);
                (join(&lt, &rt), rf)
            }
            ExprKind::Unary(UnOp::Not, x) => {
                let (t, f) = self.cond_states(x, s);
                (f, t)
            }
            // A pattern that does not match moves and binds nothing
            // ([own.move]).
            ExprKind::Is(x, pat, moves) => {
                let mut st = s.clone();
                let src = self.scrutinee(x, *moves, &mut st);
                let unmatched = st.clone();
                self.bind(pat, x.ty, src.as_ref(), *moves, &mut st);
                (st, unmatched)
            }
            _ => {
                let mut st = s.clone();
                self.expr(c, &mut st, false);
                (st.clone(), st)
            }
        }
    }

    pub(super) fn scrutinee(&mut self, x: &mut Expr, moves: bool, s: &mut State) -> Option<Place> {
        if place_of(x).is_some() {
            self.expr_indices(x, s);
            let p = place_of(x).unwrap();
            // Moving binds check the parts they move; reading checks that
            // the value is there.
            if !moves {
                self.use_place(&p, x.loc.span, false, false, s);
            }
            return Some(p);
        }
        self.expr(x, s, true);
        None
    }

    /// Initializes the bindings of `pat`, which matches `src` (a place) or
    /// a temporary.
    /// A non-copy binding that borrows `part` of the matched place
    /// `whole`: `var` would move it out (E0531).
    fn borrowing_bind(&mut self, id: LocalId, part: &Place, whole: &Place) {
        let of = self.show_place(part);
        let take = self.take_hint(whole);
        if self.f.locals[id].kind == LocalKind::Var {
            let name = self.f.locals[id].name.clone();
            let d = Diagnostic::error(
                "E0531",
                self.f.locals[id].decl,
                format!("cannot bind `{}` with `var`: it would move `{}` out of a borrowed place", name, of),
            )
            .with_help(format!("{take} to move the value, or bind without `var` to borrow it"));
            self.report(Root::Local(id), d);
        }
        self.borrowed[id] = Some((of, take));
    }

    /// How to move out of the matched place: `take` needs a `var` root
    /// ([own.move.explicit]), so an immutable owner is rebound first.
    fn take_hint(&self, whole: &Place) -> String {
        let shown = self.show_place(whole);
        match whole.root {
            Root::Local(root) if self.f.locals[root].kind != LocalKind::Var => {
                let name = &self.f.locals[root].name;
                format!("rebind it with `var {name} = {name}`, then match on `take {shown}`")
            }
            _ => format!("match on `take {shown}`"),
        }
    }

    pub(super) fn bind(&mut self, pat: &Pat, value: Ty, src: Option<&Place>, moves: bool, s: &mut State) {
        let mut binds = Vec::new();
        pat_binds_ref(pat, &mut Vec::new(), false, &mut binds);
        if moves || src.is_none() {
            self.check_binding_modes(&binds);
        }
        for (id, path, through) in binds {
            let ty = self.f.locals[id].ty;
            // Beneath a borrow nothing moves ([pat.bind]).
            let moves = moves && !through;
            if through && !self.p.is_copy(ty) {
                self.through_borrow(id, src);
            }
            if let Some(place) = src {
                let mut part = place.clone();
                part.path.extend(path.iter().map(|&i| Proj::Field(i)));
                let span = self.f.locals[id].decl;
                self.use_place(&part, span, moves, false, s);
                if !moves && !self.p.is_copy(ty) {
                    self.borrowing_bind(id, &part, place);
                }
            } else if !through {
                self.check_temporary_bind(value, id, &path);
            }
            if let Some(st) = s {
                st[id] = St::Init;
            }
        }
        if src.is_none() {
            self.check_one_owner(pat, None);
        }
    }

    /// Each part of a matched temporary has one owner: in `a @ p`, `a` takes
    /// the whole value, so `p` may bind only copies of its parts ([own.move]).
    /// `owner` is the binding that took the value around `pat`.
    fn check_one_owner(&mut self, pat: &Pat, owner: Option<LocalId>) {
        match pat {
            Pat::Bind(id, sub) => {
                let mut owner = owner;
                if !self.p.is_copy(self.f.locals[*id].ty) {
                    if let Some(first) = owner {
                        self.second_owner(*id, first);
                    }
                    owner = owner.or(Some(*id));
                }
                if let Some(sub) = sub {
                    self.check_one_owner(sub, owner);
                }
            }
            Pat::Tuple(ps) | Pat::Or(ps) => ps.iter().for_each(|sp| self.check_one_owner(sp, owner)),
            Pat::Struct(_, fs) | Pat::Variant(_, _, fs) => {
                fs.iter().for_each(|(_, sp)| self.check_one_owner(sp, owner))
            }
            // Beneath a borrow nothing moves ([pat.bind]).
            Pat::Deref(_) => {}
            Pat::Wild | Pat::Int(_) | Pat::Range(..) | Pat::Bool(_) | Pat::Str(_) => {}
        }
    }

    fn second_owner(&mut self, id: LocalId, first: LocalId) {
        let (local, owner) = (&self.f.locals[id], &self.f.locals[first]);
        let d = Diagnostic::error(
            "E0505",
            local.decl,
            format!("cannot bind `{}`: its value was moved into `{}`", local.name, owner.name),
        )
        .with_help("keep one of the two bindings, or match on a place to borrow both")
        .with_related(owner.decl, "moved here");
        self.report(Root::Local(id), d);
    }

    /// The alternatives of an or-pattern on an owned value must all move a
    /// name or all borrow it ([pat.forms]).
    fn check_binding_modes(&mut self, binds: &[(LocalId, Path, bool)]) {
        for (k, (id, _, through)) in binds.iter().enumerate() {
            let mixed = binds[..k].iter().any(|(other, _, t)| other == id && t != through);
            let local = &self.f.locals[*id];
            if !mixed || self.p.is_copy(local.ty) {
                continue;
            }
            let d = Diagnostic::error(
                "E0810",
                local.decl,
                format!(
                    "`{}` is moved in one alternative of the pattern and borrowed in another",
                    local.name
                ),
            )
            .with_help("use a separate arm for each alternative");
            self.report(Root::Local(*id), d);
        }
    }

    /// A binding moves its part out of a matched temporary ([pat.bind]):
    /// no type on the way to it may have a destructor ([own.move]).
    fn check_temporary_bind(&mut self, value: Ty, id: LocalId, path: &[u32]) {
        let local = &self.f.locals[id];
        if self.p.is_copy(local.ty) {
            return;
        }
        let mut t = value;
        for &i in path {
            if self.p.has_drop_impl(t) {
                let d = Diagnostic::error(
                    "E0532",
                    local.decl,
                    format!("cannot move `{}` out of a value whose type implements `Drop`", local.name),
                )
                .with_help("bind the whole value, or match on a place to borrow its parts");
                self.report(Root::Local(id), d);
                return;
            }
            t = self.p.field_ty(t, i);
        }
    }

    /// A binding beneath a `Deref` pattern borrows what the matched borrow
    /// points to: `var` cannot bind a non-copy part of it (E0531).
    fn through_borrow(&mut self, id: LocalId, src: Option<&Place>) {
        let of = match src {
            Some(place) => format!("a value borrowed by `{}`", self.show_place(place)),
            None => "a borrowed value".to_string(),
        };
        if self.f.locals[id].kind == LocalKind::Var {
            let name = self.f.locals[id].name.clone();
            let d = Diagnostic::error(
                "E0531",
                self.f.locals[id].decl,
                format!("cannot bind `{}` with `var`: it would move out of {}", name, of),
            )
            .with_help("bind without `var` to borrow it, or `.clone()` it");
            self.report(Root::Local(id), d);
        }
    }

    /// Runs a loop to its fixpoint. `step` analyzes one iteration from the
    /// loop head and returns (state at the end of the body, state on the
    /// normal exit path, if any). Returns the state after the loop.
    pub(super) fn iterate(
        &mut self,
        id: LoopId,
        entry: &State,
        mut step: impl FnMut(&mut Self, &State) -> (State, State),
    ) -> State {
        let saved = std::mem::take(&mut self.loops[id]);
        self.loop_defers[id] = self.defers.len();
        let mut head = entry.clone();
        self.quiet += 1;
        // States only move down a finite lattice, so this terminates; the
        // bound is a guard against a bug, not a semantic limit.
        for _ in 0..64 {
            self.loops[id] = LoopAcc::default();
            let (end, _) = step(self, &head);
            let back = join(&end, &self.loops[id].continues);
            let next = join(entry, &back);
            if next == head {
                break;
            }
            head = next;
        }
        self.quiet -= 1;
        self.loops[id] = LoopAcc::default();
        let (_, normal_exit) = step(self, &head);
        let exit = join(&normal_exit, &self.loops[id].breaks);
        self.loops[id] = saved;
        exit
    }
}

/// Marks local `l` initialized in a reachable state.
fn init_local(s: &mut State, l: LocalId) {
    if let Some(v) = s {
        v[l] = St::Init;
    }
}
