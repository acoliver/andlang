//! What each `var` borrows at the point the walk has reached.
//!
//! A `const` or `ref` binding borrows the same places for as long as it
//! exists. A `var` borrows what its last assignment stored, so its loans
//! follow control flow: an assignment replaces them, and paths that meet
//! join them.

use super::*;
use crate::ir::{Arm, LoopId};

/// An owned place that a binding borrows.
#[derive(Clone, Debug, PartialEq)]
pub(super) struct Loan {
    pub(super) place: Place,
    /// The binding refers to `place` itself, so a field of the binding is
    /// that field of `place`. Otherwise it may read any part of `place`.
    pub(super) exact: bool,
}

/// Adds `loan`, which is exact only if it is on every path.
pub(super) fn lend(loans: &mut Vec<Loan>, loan: Loan) {
    match loans.iter_mut().find(|known| known.place == loan.place) {
        Some(known) => known.exact &= loan.exact,
        None => loans.push(loan),
    }
}

/// The loans of each assigned `var`.
type Views = BTreeMap<LocalId, Vec<Loan>>;

/// A loop, or a closure body, which may also run any number of times.
struct Frame {
    /// None for a closure.
    id: Option<LoopId>,
    /// Joined where the body starts again.
    again: Option<Views>,
    /// Joined where the code after it starts.
    exit: Option<Views>,
}

#[derive(Default)]
pub(super) struct Flow {
    /// None where the walk cannot be reached, and outside the reporting walk.
    now: Option<Views>,
    frames: Vec<Frame>,
}

impl Flow {
    pub(super) fn start(&mut self) {
        self.now = Some(Views::new());
    }

    pub(super) fn finish(&mut self) {
        self.now = None;
    }

    pub(super) fn loans(&self, id: LocalId) -> Option<&[Loan]> {
        self.now.as_ref()?.get(&id).map(Vec::as_slice)
    }
}

fn join(a: Option<Views>, b: Option<Views>) -> Option<Views> {
    let (mut a, b) = match (a, b) {
        (Some(a), Some(b)) => (a, b),
        (a, b) => return a.or(b),
    };
    for (id, loans) in b {
        let known = a.entry(id).or_default();
        loans.into_iter().for_each(|loan| lend(known, loan));
    }
    Some(a)
}

/// `join` for the start of a loop. A step such as `node = node.next` would
/// add a longer place on every pass, so a place inside one already lent
/// widens that loan instead.
fn join_again(head: Option<Views>, again: Option<Views>) -> Option<Views> {
    let (mut head, again) = match (head, again) {
        (Some(head), Some(again)) => (head, again),
        (head, again) => return head.or(again),
    };
    for (id, loans) in again {
        let known = head.entry(id).or_default();
        for loan in loans {
            let outer = known.iter_mut().find(|outer| {
                outer.place.root == loan.place.root
                    && outer.place.path.len() < loan.place.path.len()
                    && loan.place.path.starts_with(&outer.place.path)
            });
            match outer {
                Some(outer) => outer.exact = false,
                None => lend(known, loan),
            }
        }
    }
    Some(head)
}

impl Analyzer<'_> {
    /// `value` is stored in `place`.
    pub(super) fn assign_loans(&mut self, place: &Place, value: &Expr) {
        let Root::Local(id) = place.root else { return };
        let whole = place.path.is_empty();
        let Some(target) = (if self.alias[id] { self.alias_storage[id] } else { Some(id) }) else { return };
        if self.flow.now.is_none() || self.f.locals[target].kind != LocalKind::Var {
            return;
        }
        let mut loans = self.reference_loans(value);
        if !whole {
            loans.iter_mut().for_each(|loan| loan.exact = false);
        }
        let Some(views) = &mut self.flow.now else { return };
        let known = views.entry(target).or_default();
        if whole && !self.alias[id] {
            *known = loans;
        } else {
            loans.into_iter().for_each(|loan| lend(known, loan));
        }
    }

    /// Runs `walk` on code that may be skipped.
    pub(super) fn optional(&mut self, walk: impl FnOnce(&mut Self)) {
        let skipped = self.flow.now.clone();
        walk(self);
        self.flow.now = join(self.flow.now.take(), skipped);
    }

    /// Where control goes after `e`.
    pub(super) fn flow_after(&mut self, e: &Expr) {
        let frames = &mut self.flow.frames;
        match &e.kind {
            ExprKind::Break(id, _) => {
                if let Some(frame) = frames.iter_mut().rev().find(|frame| frame.id == Some(*id)) {
                    frame.exit = join(frame.exit.take(), self.flow.now.take());
                }
            }
            ExprKind::Continue(id) => {
                if let Some(frame) = frames.iter_mut().rev().find(|frame| frame.id == Some(*id)) {
                    frame.again = join(frame.again.take(), self.flow.now.take());
                }
            }
            ExprKind::Return(_) => {
                if let Some(frame) = frames.iter_mut().rev().find(|frame| frame.id.is_none()) {
                    frame.again = join(frame.again.take(), self.flow.now.take());
                }
            }
            _ => {}
        }
        if e.ty == Ty::Never {
            self.flow.now = None;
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
    /// loans at its start stop growing.
    fn repeated(&mut self, id: Option<LoopId>, walk: impl Fn(&mut Self)) {
        let entered = self.temps.entered;
        loop {
            let head = self.flow.now.clone();
            self.flow.frames.push(Frame { id, again: None, exit: None });
            walk(self);
            let Some(frame) = self.flow.frames.pop() else { return };
            let again = join(self.flow.now.take(), frame.again);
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
        self.repeated(Some(id), |a| a.block(body, depth + 1));
    }

    pub(super) fn while_borrows(&mut self, id: LoopId, cond: &Expr, body: &Block, depth: u32) {
        self.repeated(Some(id), |a| {
            a.condition(cond, depth);
            a.may_leave();
            a.block(body, depth + 1);
        });
    }

    /// The body of a `for`, whose input has been evaluated.
    pub(super) fn for_body_borrows(&mut self, id: LoopId, body: &Block, depth: u32) {
        self.repeated(Some(id), |a| {
            a.may_leave();
            a.block(body, depth + 1);
        });
    }

    pub(super) fn closure_body_borrows(&mut self, body: &Expr, depth: u32) {
        self.repeated(None, |a| {
            a.may_leave();
            a.expr(body, depth);
        });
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
