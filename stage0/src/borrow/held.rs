//! What a call's arguments keep borrowed while later ones are evaluated.
//!
//! An argument is borrowed until the call returns ([own.param]), so a later
//! argument cannot move or change what it borrows. The change matters only
//! on paths that reach the call, so it is kept with the loans of each path.

use super::flow::Loan;
use super::*;
use crate::diag::BorrowOperation;
use crate::ir::Intrinsic;

/// An argument already evaluated, of a call that has not started.
pub(super) struct Held {
    /// Never used again, so a path that left the call cannot match another.
    pub(super) id: usize,
    ty: Ty,
    loans: Vec<Loan>,
    /// The captured places that a closure argument changes when it runs.
    changes: Vec<Place>,
    span: Span,
    /// Passed as `mut`: borrowed shared until the call starts.
    reserved: bool,
}

#[derive(Clone, Copy, PartialEq)]
pub(super) enum Change {
    Move,
    Assign,
    Lend,
    /// By a closure argument, when the call runs it: a later argument borrows
    /// the place.
    Closure,
}

/// A change of a place that a held argument borrows.
#[derive(Clone, PartialEq)]
pub(super) struct Broken {
    change: Change,
    owner: LocalId,
    span: Span,
}

/// A change to report unless the live check finds another conflict.
pub(super) struct HeldConflict {
    broken: Broken,
    creation: Span,
    call: Span,
    reserved: bool,
}

impl Analyzer<'_> {
    /// The arguments of `call`, each held while the later ones are evaluated.
    pub(super) fn call_borrows(&mut self, call: &Expr, args: &[CallArg], depth: u32) {
        if let ExprKind::CallValue(callee, _) = &call.kind {
            self.expr(callee, depth);
        }
        let start = self.flow.held.len();
        for arg in args {
            arg.for_each_expr(&mut |x| self.expr(x, depth));
            self.hold(arg);
        }
        let held = self.flow.held.split_off(start);
        let Some(now) = &mut self.flow.now else { return };
        for arg in held {
            let Some(broken) = now.broken.remove(&arg.id) else { continue };
            if self.held_conflict.is_none() {
                self.held_conflict = Some(HeldConflict {
                    broken,
                    creation: arg.span,
                    call: call.loc.span,
                    reserved: arg.reserved,
                });
            }
        }
    }

    fn hold(&mut self, arg: &CallArg) {
        if self.flow.now.is_none() {
            return;
        }
        let value = match arg {
            CallArg::Borrow(value) | CallArg::Take(value) => value,
            // A `mut self` receiver is borrowed shared until the call
            // ([own.excl]). The call's types exclude any other use of a
            // `mut` argument.
            CallArg::Mut(place, loc) | CallArg::MutView(_, place, loc) => {
                let id = self.next_held();
                let ty = self.p.place_ty(self.f, place);
                let loans = self.place_loans(place);
                let held = Held { id, ty, loans, changes: Vec::new(), span: loc.span, reserved: true };
                self.flow.held.push(held);
                return;
            }
        };
        let mut loans = Vec::new();
        // A copy is passed by value, except an array.
        let by_address = !self.p.is_copy(value.ty) || matches!(value.ty, Ty::Array(_));
        if let (CallArg::Borrow(_), true, Some(place)) = (arg, by_address, place_of(value)) {
            loans = self.place_loans(&place);
        }
        if self.scoped(value.ty) {
            self.reference_loans(value).into_iter().for_each(|loan| flow::lend(&mut loans, loan));
        }
        let changes = self.closure_changes(value);
        let id = self.next_held();
        let held = Held { id, ty: value.ty, loans, changes, span: value.loc.span, reserved: false };
        for earlier in &self.flow.held {
            let target = earlier
                .changes
                .iter()
                .flat_map(|place| self.place_loans(place))
                .find(|target| self.held_overlaps(&held, &target.place));
            if let (Some(Loan { place: Place { root: Root::Local(owner), .. }, .. }), Some(now)) =
                (target, &mut self.flow.now)
            {
                let broken = Broken { change: Change::Closure, owner, span: earlier.span };
                now.broken.entry(id).or_insert(broken);
            }
        }
        self.flow.held.push(held);
    }

    fn next_held(&mut self) -> usize {
        self.flow.next_held += 1;
        self.flow.next_held - 1
    }

    /// `place` changes here, in a conflict reported at `span`.
    pub(super) fn break_held(&mut self, place: &Place, change: Change, span: Span) {
        if self.flow.now.is_none() || self.flow.held.is_empty() {
            return;
        }
        if change == Change::Move && self.p.is_copy(self.p.place_ty(self.f, place)) {
            return;
        }
        for target in self.place_loans(place) {
            let Root::Local(owner) = target.place.root else { continue };
            for held in &self.flow.held {
                if !self.held_overlaps(held, &target.place) {
                    continue;
                }
                if let Some(now) = &mut self.flow.now {
                    now.broken.entry(held.id).or_insert(Broken { change, owner, span });
                }
            }
        }
    }

    fn held_overlaps(&self, held: &Held, target: &Place) -> bool {
        self.loans_overlap(held.ty, held.loans.iter(), target)
    }

    /// The parts of a matched place that `pat` moves out of it ([pat.bind]).
    pub(super) fn break_held_by_pattern(&mut self, value: &Expr, pat: &crate::ir::Pat) {
        if self.flow.held.is_empty() {
            return;
        }
        let Some(place) = place_of(value) else { return };
        let mut binds = Vec::new();
        crate::flow::pat_binds_ref(pat, &mut Vec::new(), false, &mut binds);
        for (id, path, through) in binds {
            if !through {
                let mut part = place.clone();
                part.path.extend(path.into_iter().map(Proj::Field));
                self.break_held(&part, Change::Move, self.f.locals[id].decl);
            }
        }
    }

    /// The captured places that `value`, if it is a closure, changes.
    pub(super) fn closure_changes(&self, value: &Expr) -> Vec<Place> {
        let mut places = Vec::new();
        if let ExprKind::Closure { body, captures, .. } = &value.kind {
            for_each_change(self.p, self.f, body, &mut |place| {
                let captured = matches!(place.root, Root::Local(id) if captures.iter().any(|c| c.0 == id));
                if captured && !places.contains(place) {
                    places.push(place.clone());
                }
            });
        }
        places
    }

    pub(super) fn report_held_conflict(&mut self) {
        let Some(HeldConflict { broken, creation, call, reserved }) = self.held_conflict.take() else {
            return;
        };
        let (operation, code, help) = match broken.change {
            Change::Move => {
                (BorrowOperation::Move, "E0603", "use the view for the last time before moving its owner")
            }
            Change::Assign => (
                BorrowOperation::Assign,
                "E0603",
                "use the view for the last time before assigning to its owner",
            ),
            Change::Lend | Change::Closure => (
                BorrowOperation::MutableArgument,
                "E0601",
                "use the view for the last time before the mutable call",
            ),
        };
        let help = match broken.change {
            _ if !reserved => help,
            Change::Move => "the call uses its receiver after evaluating its arguments",
            _ => "evaluate the argument before the call: `const k = ...`",
        };
        let owner = broken.owner;
        let use_ = live::LiveUse::Argument { slot: 0, owner, creation, later_use: Some(call) };
        let view = match broken.change {
            _ if reserved => "the receiver of the call",
            Change::Closure => "a later argument",
            _ => "an earlier argument",
        };
        let conflict = (owner, use_, view.to_string());
        self.report_live_conflict(conflict, operation, code, broken.span, help);
    }
}

/// Whether `e` is `std.ptr.addr_of(x)`, which borrows nothing
/// ([unsafe.ptr]). Its place is a `CallArg::Mut`, as for `addr_of_mut`.
pub(super) fn is_shared_addr_of(p: &Program, e: &Expr) -> bool {
    matches!((&e.kind, e.ty), (ExprKind::Intrinsic(Intrinsic::PtrAddrOf, _), Ty::Ptr(r)) if !p.refs[r as usize].1)
}

/// Visits each place that `e` assigns, or borrows as `mut`.
fn for_each_change(program: &Program, f: &Function, e: &Expr, visit: &mut dyn FnMut(&Place)) {
    match &e.kind {
        _ if is_shared_addr_of(program, e) => {}
        ExprKind::AddrOf(p, true) => visit(p),
        ExprKind::Call(_, args)
        | ExprKind::CallValue(_, args)
        | ExprKind::GenericCall(_, _, args)
        | ExprKind::Intrinsic(_, args) => {
            for arg in args {
                if let CallArg::Mut(p, _) | CallArg::MutView(_, p, _) = arg {
                    visit(p);
                }
            }
        }
        ExprKind::ForEach { var, src, body, .. } => {
            if let (IterSrc::Elems(p, ..), LocalKind::Ref(true)) = (src, &f.locals[*var].kind) {
                visit(p);
            }
            block_changes(f, body, visit);
        }
        ExprKind::If(_, then, otherwise) => {
            block_changes(f, then, visit);
            otherwise.iter().for_each(|b| block_changes(f, b, visit));
        }
        ExprKind::Block(b) | ExprKind::Loop(_, b) | ExprKind::While(_, _, b) => block_changes(f, b, visit),
        ExprKind::For { body, .. } => block_changes(f, body, visit),
        _ => {}
    }
    e.for_each_child(&mut |c| for_each_change(program, f, c, visit));
}

fn block_changes(f: &Function, b: &Block, visit: &mut dyn FnMut(&Place)) {
    for s in &b.stmts {
        match s {
            Stmt::Assign(p, _) | Stmt::CompoundAssign(p, _, _, _) => visit(p),
            Stmt::LetRef(id, p) if f.locals[*id].kind == LocalKind::Ref(true) => visit(p),
            Stmt::Defer(d) => block_changes(f, d, visit),
            _ => {}
        }
    }
}
