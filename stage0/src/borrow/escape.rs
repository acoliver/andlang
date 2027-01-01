//! Views that leave the block, branch or arm that owns what they borrow.
//!
//! A binding, assignment or `return` that receives such a view has its own
//! error, so an escape is reported only when its statement ends.

use super::*;

impl Analyzer<'_> {
    /// The value `e` leaves a scope that destroys the locals `dies` selects.
    pub(super) fn leaves_scope(&mut self, e: &Expr, dies: impl Fn(&Self, LocalId) -> bool) {
        if !self.report || self.escape.is_some() {
            return;
        }
        self.escape = self.value(e).into_iter().find_map(|origin| match origin {
            // A reference owns nothing that dies with it.
            Origin::Local(id) if dies(self, id) && !matches!(self.f.locals[id].ty, Ty::Ref(_)) => {
                Some((id, e.loc.span))
            }
            _ => None,
        });
    }

    /// The names an `if` condition moved out of its operands die with the
    /// branch.
    pub(super) fn leaves_branch(&mut self, cond: &Expr, then: &Block) {
        let Some(tail) = &then.tail else { return };
        let mut binds = Vec::new();
        condition_binds(cond, &mut binds);
        self.leaves_scope(tail, |_, id| binds.contains(&id));
    }

    pub(super) fn report_escape(&mut self) {
        let Some((id, span)) = self.escape.take() else { return };
        let name = &self.f.locals[id].name;
        self.error(
            "E0614",
            span,
            format!("this borrows from `{name}`, which is destroyed before the value is used"),
            "declare the borrowed value before the block, or produce an owned value",
        );
    }
}

fn condition_binds(e: &Expr, out: &mut Vec<LocalId>) {
    if let ExprKind::Is(_, pat, _) = &e.kind {
        let mut binds = Vec::new();
        crate::flow::pat_binds_ref(pat, &mut Vec::new(), false, &mut binds);
        out.extend(binds.into_iter().map(|(id, ..)| id));
    }
    e.for_each_child(&mut |child| condition_binds(child, out));
}
