//! What each `var` borrows at the point the walk has reached.
//!
//! A `const` or `ref` binding borrows the same places for as long as it
//! exists. A `var` borrows what its last assignment stored, so its loans
//! follow control flow: an assignment replaces them, and paths that meet
//! join them.

use super::*;
use crate::ir::{Arm, Intrinsic, LoopId};
use std::rc::Rc;

/// An owned place that a binding borrows.
#[derive(Clone, Debug, PartialEq)]
pub(super) struct Loan {
    /// The field of the binding that holds the borrow, as a path through
    /// tuples and structs. It ends at an array, a list or an enum: a loan of
    /// any part of those is a loan of the whole.
    pub(super) held: Vec<u32>,
    pub(super) place: Place,
    /// The binding refers to `place` itself, so a field of the binding is
    /// that field of `place`. Otherwise it may read any part of `place`.
    pub(super) exact: bool,
}

impl Loan {
    /// A loan that any part of the binding may hold.
    pub(super) fn of_whole(place: Place, exact: bool) -> Loan {
        Loan { held: Vec::new(), place, exact }
    }

    /// The same loan, held by the part of the binding at `path`. None if
    /// another field holds it.
    pub(super) fn held_within(&self, path: &[Proj]) -> Option<Vec<u32>> {
        let mut held = self.held.as_slice();
        for step in path {
            match (step, held) {
                (Proj::Field(field), [first, rest @ ..]) if field == first => held = rest,
                (Proj::Field(_), [_, ..]) => return None,
                _ => return Some(Vec::new()),
            }
        }
        Some(held.to_vec())
    }

    /// The same loan, of a value stored in the part of a binding at `path`.
    fn stored_at(self, path: &[Proj]) -> Loan {
        let mut held: Vec<u32> = path
            .iter()
            .map_while(|step| match step {
                Proj::Field(field) => Some(*field),
                _ => None,
            })
            .collect();
        if held.len() == path.len() {
            held.extend(self.held);
        }
        Loan { held, ..self }
    }
}

/// Adds `loan`, which is exact only if it is on every path.
pub(super) fn lend(loans: &mut Vec<Loan>, loan: Loan) {
    match loans.iter_mut().find(|known| known.held == loan.held && known.place == loan.place) {
        Some(known) => known.exact &= loan.exact,
        None => loans.push(loan),
    }
}

type VarLoans = BTreeMap<LocalId, Vec<Loan>>;

#[derive(Clone, Default, PartialEq)]
pub(super) struct Views {
    /// The loans of each assigned `var`.
    vars: VarLoans,
    /// What the closures made so far assign to each `var` when called.
    calls: VarLoans,
    /// The held arguments whose places have changed.
    pub(super) broken: BTreeMap<usize, held::Broken>,
}

/// A `defer` block, which runs at each exit from the block it is in.
#[derive(Clone)]
struct Deferred {
    body: Rc<Block>,
    depth: u32,
    /// The scopes of temporaries entered before it: each walk of the body
    /// numbers its own the same way.
    entered: u32,
    /// Whether a walk that reports has been through it.
    seen: bool,
}

/// A loop, or a closure body, which may run any number of times.
struct Frame {
    /// None for a closure.
    id: Option<LoopId>,
    /// How many `defer` blocks are outside it.
    defers: usize,
    /// Joined where the body starts again.
    again: Option<Views>,
    /// Joined where the code after it starts.
    exit: Option<Views>,
}

#[derive(Default)]
pub(super) struct Flow {
    /// None where the walk cannot be reached, and outside the reporting walk.
    pub(super) now: Option<Views>,
    /// The arguments evaluated so far of each call the walk is in.
    pub(super) held: Vec<held::Held>,
    pub(super) next_held: usize,
    frames: Vec<Frame>,
    /// The `defer` blocks of the blocks the walk is in, innermost last.
    defers: Vec<Deferred>,
    /// What each closure the walk is in assigns, innermost last.
    assigned: Vec<VarLoans>,
    /// The loans where a place is moved, assigned or passed as `mut`, by
    /// the span its conflict is reported at. The live check runs after the
    /// walk, and needs what each `var` borrowed there.
    changes: BTreeMap<Span, Views>,
    /// The origins each local has other than by a swap with the `mut`
    /// parameter they name. Any other may go back to that parameter.
    lent: BTreeSet<(LocalId, Origin)>,
}

impl Flow {
    pub(super) fn start(&mut self) {
        self.now = Some(Views::default());
    }

    pub(super) fn finish(&mut self) {
        self.now = None;
    }

    pub(super) fn loans(&self, id: LocalId) -> Option<&[Loan]> {
        self.now.as_ref()?.vars.get(&id).map(Vec::as_slice)
    }

    /// A place changes here, in a conflict reported at `span`. Code that is
    /// walked more than once may borrow something else each time.
    pub(super) fn change(&mut self, span: Span) {
        if self.now.is_some() {
            let known = join(self.changes.remove(&span), self.now.clone());
            self.changes.extend(known.map(|views| (span, views)));
        }
    }

    /// What `var` `id` borrowed at the change reported at `span`.
    pub(super) fn loans_at(&self, id: LocalId, span: Span) -> &[Loan] {
        self.changes.get(&span).and_then(|views| views.vars.get(&id)).map_or(&[], Vec::as_slice)
    }
}

fn join(a: Option<Views>, b: Option<Views>) -> Option<Views> {
    let (mut a, b) = match (a, b) {
        (Some(a), Some(b)) => (a, b),
        (a, b) => return a.or(b),
    };
    lend_each(&mut a.vars, b.vars);
    lend_each(&mut a.calls, b.calls);
    join_broken(&mut a, b.broken);
    Some(a)
}

fn join_broken(known: &mut Views, more: BTreeMap<usize, held::Broken>) {
    for (id, broken) in more {
        known.broken.entry(id).or_insert(broken);
    }
}

fn lend_each(known: &mut VarLoans, more: VarLoans) {
    for (id, loans) in more {
        let known = known.entry(id).or_default();
        loans.into_iter().for_each(|loan| lend(known, loan));
    }
}

/// `join` for the start of a loop. A step such as `node = node.next` would
/// add a longer place on every pass, so a place inside one already lent
/// widens that loan instead.
fn join_again(head: Option<Views>, again: Option<Views>) -> Option<Views> {
    let (mut head, again) = match (head, again) {
        (Some(head), Some(again)) => (head, again),
        (head, again) => return head.or(again),
    };
    widen_each(&mut head.vars, again.vars);
    widen_each(&mut head.calls, again.calls);
    join_broken(&mut head, again.broken);
    Some(head)
}

fn widen_each(head: &mut VarLoans, again: VarLoans) {
    for (id, loans) in again {
        let known = head.entry(id).or_default();
        for loan in loans {
            let outer = known.iter_mut().find(|outer| {
                outer.held == loan.held
                    && outer.place.root == loan.place.root
                    && outer.place.path.len() < loan.place.path.len()
                    && loan.place.path.starts_with(&outer.place.path)
            });
            match outer {
                Some(outer) => outer.exact = false,
                None => lend(known, loan),
            }
        }
    }
}

/// Whether a closure can be reached through a value of `t`.
fn holds_fn(p: &Program, t: Ty, seen: &mut Vec<Ty>) -> bool {
    if seen.contains(&t) {
        return false;
    }
    seen.push(t);
    match t {
        Ty::Fn(_) => true,
        Ty::Ref(r) | Ty::Ptr(r) => holds_fn(p, p.refs[r as usize].0, seen),
        Ty::Boxed(b) => holds_fn(p, p.boxes[b as usize], seen),
        Ty::Slice(s) => holds_fn(p, p.slices[s as usize], seen),
        Ty::Array(a) => holds_fn(p, p.arrays[a as usize].0, seen),
        Ty::Struct(s) => p.structs[s as usize].fields.iter().any(|f| holds_fn(p, f.ty, seen)),
        Ty::Tuple(id) => p.tuples[id as usize].iter().any(|&e| holds_fn(p, e, seen)),
        Ty::Enum(e) => {
            p.enums[e as usize].variants.iter().any(|v| v.fields.iter().any(|f| holds_fn(p, f.ty, seen)))
        }
        _ => false,
    }
}

impl Analyzer<'_> {
    pub(super) fn add(&mut self, id: LocalId, o: &Origins) {
        self.flow.lent.extend(o.iter().map(|&x| (id, x)));
        for &x in o {
            self.changed |= self.origins[id].insert(x);
        }
    }

    /// The local that `id` names a part of, or `id` itself.
    fn named_local(&self, id: LocalId) -> Option<LocalId> {
        if self.alias[id] {
            self.alias_storage[id]
        } else {
            Some(id)
        }
    }

    /// The `var` that an assignment to `id` changes.
    fn assigned_var(&self, id: LocalId) -> Option<LocalId> {
        let target = self.named_local(id)?;
        (self.f.locals[target].kind == LocalKind::Var).then_some(target)
    }

    /// `value` is stored in `place`.
    pub(super) fn assign_loans(&mut self, place: &Place, value: &Expr) {
        let Root::Local(id) = place.root else { return };
        let Some(target) = self.assigned_var(id) else { return };
        if self.flow.now.is_none() {
            return;
        }
        let loans = self.reference_loans(value);
        if !self.alias[id] {
            self.forget_part(target, &place.path);
        }
        self.store_loans(target, place, loans);
    }

    /// `place`, which is `target`, a part of it or an alias of one, may hold
    /// `loans` from here on, besides what it held.
    fn store_loans(&mut self, target: LocalId, place: &Place, loans: Vec<Loan>) {
        let whole = place.path.is_empty();
        let named = place.root == Root::Local(target);
        let Some(now) = &mut self.flow.now else { return };
        let known = now.vars.entry(target).or_default();
        for loan in loans {
            let loan = Loan { exact: loan.exact && whole, ..loan };
            // An alias does not say which field of `target` it names.
            let loan =
                if named { loan.stored_at(&place.path) } else { Loan::of_whole(loan.place, loan.exact) };
            if let Some(assigned) = self.flow.assigned.last_mut() {
                lend(assigned.entry(target).or_default(), loan.clone());
            }
            lend(known, loan);
        }
    }

    /// A pattern binds `id` to a value that may read `loans`.
    pub(super) fn bind_loans(&mut self, id: LocalId, loans: Vec<Loan>) {
        loans.iter().for_each(|loan| lend(&mut self.loans[id], loan.clone()));
        if !self.alias[id] && self.f.locals[id].kind == LocalKind::Var {
            self.store_loans(id, &Place::local(id), loans);
        }
    }

    /// What `id` held in the field at `path` is replaced. An element or a
    /// payload is not a field: the rest of its unit may hold the same loan.
    fn forget_part(&mut self, id: LocalId, path: &[Proj]) {
        if path.is_empty() {
            return self.forget_loans(id);
        }
        let Some(loans) = self.flow.now.as_mut().and_then(|now| now.vars.get_mut(&id)) else { return };
        if path.iter().all(|step| matches!(step, Proj::Field(_))) {
            loans.retain(|loan| loan.held.len() < path.len() || loan.held_within(path).is_none());
        }
    }

    /// What `id` held is replaced.
    pub(super) fn forget_loans(&mut self, id: LocalId) {
        if let Some(now) = &mut self.flow.now {
            now.vars.remove(&id);
        }
    }

    /// `std.mem.swap` and `std.mem.replace` store in the places they are
    /// given. The result of `replace` is read after this, so the places keep
    /// their old loans too.
    fn exchange_loans(&mut self, args: &[CallArg]) {
        let [CallArg::Mut(a, at), other] = args else { return };
        match other {
            // Two parts of one local: each may hold what the other held.
            CallArg::Mut(b, _) if self.stored_local(a).is_some_and(|id| self.stored_local(b) == Some(id)) => {
                let Root::Local(id) = a.root else { return };
                let Some(target) = self.assigned_var(id) else { return };
                let ((_, from_a), (_, from_b)) = (self.held_by(a), self.held_by(b));
                self.store_loans(target, a, from_b);
                self.store_loans(target, b, from_a);
            }
            CallArg::Mut(b, from) => {
                let (from_a, from_b) = (self.held_by(a), self.held_by(b));
                self.exchange_into(a, from_b, self.stored_local(b), from.span);
                self.exchange_into(b, from_a, self.stored_local(a), at.span);
            }
            CallArg::Borrow(value) | CallArg::Take(value) => {
                let held = (self.value(value), self.reference_loans(value));
                self.exchange_into(a, held, None, value.loc.span);
            }
            CallArg::MutView(..) => {}
        }
    }

    fn held_by(&self, place: &Place) -> (Origins, Vec<Loan>) {
        let Root::Local(id) = place.root else { return Default::default() };
        let Some(source) = self.assigned_var(id) else { return (self.read_place(place), Vec::new()) };
        let mut loans = self.local_loans(source).to_vec();
        if *place != Place::local(source) {
            for loan in &mut loans {
                *loan = Loan::of_whole(loan.place.clone(), loan.exact && place.path.is_empty());
            }
        }
        (self.read_place(&Place::local(source)), loans)
    }

    /// The local that a store in `place` changes.
    fn stored_local(&self, place: &Place) -> Option<LocalId> {
        let Root::Local(id) = place.root else { return None };
        self.named_local(id)
    }

    fn is_mut_param(&self, id: LocalId) -> bool {
        self.f.locals[id].kind == LocalKind::Param(ParamMode::Mut)
    }

    /// A call may keep a borrow in `place`, besides what it held.
    fn store_in_var(&mut self, place: &Place, origins: &Origins, loans: Vec<Loan>) {
        let Root::Local(id) = place.root else { return };
        let Some(target) = self.assigned_var(id) else { return };
        if self.scoped(self.f.locals[target].ty) {
            self.add(target, origins);
            self.store_loans(target, place, loans);
        }
    }

    /// The value at `span`, held by `from` if it is swapped, is stored in
    /// `place` under the rules for an assignment. Origins ignore the order of
    /// statements, so what a `var` gets from a `mut` parameter is also there
    /// before the swap: it may go back to that parameter.
    fn exchange_into(
        &mut self,
        place: &Place,
        (mut origins, loans): (Origins, Vec<Loan>),
        from: Option<LocalId>,
        span: Span,
    ) {
        let Some(target) = self.stored_local(place) else { return };
        if !self.scoped(self.p.place_ty(self.f, place)) {
            return;
        }
        if let Some(from) = from {
            if self.is_mut_param(target) {
                let held = Origin::Param(target);
                if !self.flow.lent.contains(&(from, held)) {
                    origins.remove(&held);
                }
            } else if self.is_mut_param(from) && origins.remove(&Origin::Param(from)) {
                self.changed |= self.origins[target].insert(Origin::Param(from));
            }
        }
        self.assign_local(target, &origins, span);
        if self.f.locals[target].kind == LocalKind::Var {
            self.store_loans(target, place, loans);
        }
    }

    /// A borrow with origins `o` is assigned through the alias `id`.
    pub(super) fn add_through_alias(&mut self, id: LocalId, o: &Origins) {
        if let Some(target) = self.assigned_var(id) {
            self.add(target, o);
        }
    }

    /// A call may keep a consumed borrow in a value it is given as `mut`:
    /// `views.push(s.as_str())`. A borrowed parameter cannot be stored
    /// ([own.param]).
    fn store_arguments(&mut self, args: &[CallArg]) {
        for (i, arg) in args.iter().enumerate() {
            let CallArg::Mut(place, _) = arg else { continue };
            for (j, other) in args.iter().enumerate() {
                let CallArg::Take(value) = other else { continue };
                if j != i && self.scoped(value.ty) {
                    let (origins, mut loans) = (self.value(value), self.reference_loans(value));
                    loans.iter_mut().for_each(|loan| *loan = Loan::of_whole(loan.place.clone(), false));
                    self.store_in_var(place, &origins, loans);
                }
            }
        }
    }

    /// A call may run any closure it can reach, and so assign what that
    /// closure assigns.
    fn run_closures(&mut self, callee: Option<&Expr>, args: &[CallArg]) {
        let Some(now) = &self.flow.now else { return };
        if now.calls.is_empty() {
            return;
        }
        let calls = now.calls.clone();
        let mut origins = callee.map(|callee| self.value(callee)).unwrap_or_default();
        for arg in args {
            match arg {
                CallArg::Mut(place, _) | CallArg::MutView(_, place, _) => {
                    if holds_fn(self.p, self.p.place_ty(self.f, place), &mut Vec::new()) {
                        origins.extend(self.read_place(place));
                    }
                }
                CallArg::Borrow(value) => {
                    if holds_fn(self.p, value.ty, &mut Vec::new()) {
                        origins.extend(self.borrow_of(value));
                    }
                }
                CallArg::Take(value) => {
                    if holds_fn(self.p, value.ty, &mut Vec::new()) {
                        origins.extend(self.value(value));
                    }
                }
            }
        }
        // A closure that captures another has the other's name as its origin.
        let mut reached = Vec::new();
        let mut next: Vec<Origin> = origins.into_iter().collect();
        while let Some(origin) = next.pop() {
            if let Origin::Local(id) = origin {
                if !reached.contains(&id) {
                    reached.push(id);
                    next.extend(self.origins[id].iter().copied());
                }
            }
        }
        for (target, loans) in calls {
            if reached.iter().any(|&id| self.assigned_var(id) == Some(target)) {
                self.store_loans(target, &Place::local(target), loans);
            }
        }
    }

    /// `defer` schedules `body`. This walk finds its origins and numbers its
    /// temporaries. It reports only where control cannot reach the `defer`:
    /// otherwise the walks where the body runs do.
    pub(super) fn defer_borrows(&mut self, body: &Block, depth: u32) {
        let entered = self.temps.entered;
        let now = self.flow.now.take();
        let seen = now.is_none();
        let report = self.report;
        self.report = report && seen;
        self.block(body, depth);
        self.report = report;
        self.flow.now = now;
        self.flow.defers.push(Deferred { body: Rc::new(body.clone()), depth, entered, seen });
    }

    pub(super) fn defers(&self) -> usize {
        self.flow.defers.len()
    }

    /// The walk reaches the end of a block that had `outer` deferred blocks
    /// outside it.
    pub(super) fn end_defers(&mut self, outer: usize, result: Option<&Expr>) {
        self.run_defers(outer, result);
        // No exit is reached where the block loops forever.
        for k in (outer..self.flow.defers.len()).rev() {
            if !self.flow.defers[k].seen {
                self.run_defer(k);
            }
        }
        self.flow.defers.truncate(outer);
    }

    /// Control leaves the blocks whose `defer` blocks follow the first
    /// `outer`. `result` was evaluated before they run, but its loans are
    /// read after, so it keeps those from before.
    fn run_defers(&mut self, outer: usize, result: Option<&Expr>) {
        if self.flow.defers.len() == outer {
            return;
        }
        let before = result.filter(|x| self.scoped(x.ty)).and_then(|_| self.flow.now.clone());
        for k in (outer..self.flow.defers.len()).rev() {
            if self.flow.now.is_some() {
                self.run_defer(k);
            }
        }
        if before.is_some() {
            self.flow.now = join(self.flow.now.take(), before);
        }
    }

    fn run_defer(&mut self, k: usize) {
        self.flow.defers[k].seen = true;
        let Deferred { body, depth, entered, .. } = self.flow.defers[k].clone();
        let after = std::mem::replace(&mut self.temps.entered, entered);
        self.block(&body, depth);
        self.temps.entered = after;
    }

    /// Keeps the loans at each place that `e` changes, once its operands
    /// have been evaluated.
    pub(super) fn record_changes(&mut self, e: &Expr) {
        match &e.kind {
            ExprKind::Move(p) | ExprKind::Take(p) => {
                self.flow.change(e.loc.span);
                self.break_held(p, held::Change::Move, e.loc.span);
            }
            ExprKind::Closure { .. } => {
                self.flow.change(e.loc.span);
                for place in self.closure_changes(e) {
                    self.break_held(&place, held::Change::Lend, e.loc.span);
                }
            }
            ExprKind::Call(_, args)
            | ExprKind::CallValue(_, args)
            | ExprKind::GenericCall(_, _, args)
            | ExprKind::Intrinsic(_, args) => {
                for arg in args {
                    let (CallArg::Mut(p, loc) | CallArg::MutView(_, p, loc)) = arg else { continue };
                    self.flow.change(loc.span);
                    if !held::is_shared_addr_of(self.p, e) {
                        self.break_held(p, held::Change::Lend, loc.span);
                    }
                }
            }
            ExprKind::Is(value, pat, true) => {
                self.break_held_by_pattern(value, pat);
                let mut binds = Vec::new();
                crate::flow::pat_binds(pat, &mut Vec::new(), &mut binds);
                for (id, _) in binds {
                    self.flow.change(self.f.locals[id].decl);
                }
            }
            _ => {}
        }
    }

    /// Runs `walk` on code that may be skipped.
    pub(super) fn optional(&mut self, walk: impl FnOnce(&mut Self)) {
        let skipped = self.flow.now.clone();
        walk(self);
        self.flow.now = join(self.flow.now.take(), skipped);
    }

    /// Where control goes after `e`, and what calling it assigns.
    pub(super) fn flow_after(&mut self, e: &Expr) {
        match &e.kind {
            ExprKind::Break(id, value) => self.jump(Some(*id), false, value.as_deref()),
            ExprKind::Continue(id) => self.jump(Some(*id), true, None),
            ExprKind::Return(_) => self.jump(None, true, None),
            ExprKind::Intrinsic(Intrinsic::MemSwap | Intrinsic::MemReplace, args) => {
                self.exchange_loans(args)
            }
            ExprKind::CallValue(callee, args) => self.run_closures(Some(callee), args),
            ExprKind::Call(_, args) | ExprKind::GenericCall(_, _, args) | ExprKind::Intrinsic(_, args) => {
                self.store_arguments(args);
                self.run_closures(None, args);
            }
            _ => {}
        }
        if e.ty == Ty::Never {
            self.flow.now = None;
        }
    }

    /// Control goes to the end of loop `id`, or to its start if `again`.
    /// Without an `id` it leaves the closure or the function.
    fn jump(&mut self, id: Option<LoopId>, again: bool, value: Option<&Expr>) {
        let target = self.flow.frames.iter().rposition(|frame| frame.id == id);
        let outer = target.map_or(0, |k| self.flow.frames[k].defers);
        self.run_defers(outer, value);
        let now = self.flow.now.take();
        if let Some(k) = target {
            let frame = &mut self.flow.frames[k];
            let meets = if again { &mut frame.again } else { &mut frame.exit };
            *meets = join(meets.take(), now);
        }
    }

    /// The innermost loop may end here.
    fn may_leave(&mut self) {
        let now = self.flow.now.clone();
        if let Some(frame) = self.flow.frames.last_mut() {
            frame.exit = join(frame.exit.take(), now);
        }
    }

    /// Walks a body that may run again with what it assigned, until the
    /// loans at its start stop growing. A `var` declared deeper than `depth`
    /// is the body's own, and each pass declares it again.
    fn repeated(&mut self, id: Option<LoopId>, depth: u32, walk: impl Fn(&mut Self)) {
        let entered = self.temps.entered;
        loop {
            let head = self.flow.now.clone();
            let defers = self.flow.defers.len();
            self.flow.frames.push(Frame { id, defers, again: None, exit: None });
            walk(self);
            let Some(frame) = self.flow.frames.pop() else { return };
            let mut again = join(self.flow.now.take(), frame.again);
            if let Some(again) = &mut again {
                again.vars.retain(|&var, _| self.depth[var] <= depth);
                again.calls.retain(|&var, _| self.depth[var] <= depth);
                // The body's own calls hold their arguments anew on each pass.
                again.broken.retain(|id, _| self.flow.held.iter().any(|held| held.id == *id));
            }
            let next = join_again(head.clone(), again);
            if next == head {
                self.flow.now = frame.exit;
                return;
            }
            self.flow.now = next;
            // Each pass numbers the scopes of temporaries the same way.
            self.temps.entered = entered;
        }
    }

    pub(super) fn loop_borrows(&mut self, id: LoopId, body: &Block, depth: u32) {
        self.repeated(Some(id), depth, |a| a.block(body, depth + 1));
    }

    pub(super) fn while_borrows(&mut self, id: LoopId, cond: &Expr, body: &Block, depth: u32) {
        self.repeated(Some(id), depth, |a| {
            a.condition(cond, depth);
            a.may_leave();
            a.block(body, depth + 1);
        });
    }

    /// The body of a `for`, whose input has been evaluated.
    pub(super) fn for_body_borrows(&mut self, id: LoopId, body: &Block, depth: u32) {
        self.repeated(Some(id), depth, |a| {
            a.may_leave();
            a.block(body, depth + 1);
        });
    }

    /// The body runs where the closure is called, any number of times. Until
    /// then what it captures cannot change, so it starts with what each
    /// `var` holds here.
    pub(super) fn closure_body_borrows(&mut self, body: &Expr, depth: u32) {
        let before = self.flow.now.clone();
        // What the body changes, it changes when it runs: see `closure_changes`.
        let held = std::mem::take(&mut self.flow.held);
        self.flow.assigned.push(VarLoans::new());
        self.repeated(None, depth, |a| a.expr(body, depth));
        let assigned = self.flow.assigned.pop().unwrap_or_default();
        self.flow.held = held;
        self.flow.now = before;
        if let Some(now) = &mut self.flow.now {
            lend_each(&mut now.calls, assigned);
        }
    }

    pub(super) fn if_borrows(&mut self, cond: &Expr, then: &Block, otherwise: Option<&Block>, depth: u32) {
        self.condition(cond, depth);
        let before = self.flow.now.clone();
        self.block(then, depth + 1);
        self.leaves_branch(cond, then);
        let after = std::mem::replace(&mut self.flow.now, before);
        if let Some(otherwise) = otherwise {
            self.block(otherwise, depth + 1);
        }
        self.flow.now = join(after, self.flow.now.take());
    }

    /// Names bound inside the matched value get their origins first:
    /// origins only grow, so one read too early would stay wrong.
    pub(super) fn match_borrows(&mut self, scrutinee: &Expr, arms: &[Arm], moves: bool, depth: u32) {
        self.expr(scrutinee, depth);
        let mut before = self.flow.now.take();
        let mut after = None;
        for arm in arms {
            self.flow.now.clone_from(&before);
            self.bind_pat(scrutinee, &arm.pat, moves, depth + 1);
            if moves {
                self.break_held_by_pattern(scrutinee, &arm.pat);
            }
            if let Some(guard) = &arm.guard {
                self.condition(guard, depth);
                before = join(before, self.flow.now.clone());
            }
            self.with_temps(|a| a.expr(&arm.body, depth));
            self.leaves_scope(&arm.body, |a, id| a.depth[id] > depth);
            after = join(after, self.flow.now.take());
        }
        self.flow.now = after;
    }
}
