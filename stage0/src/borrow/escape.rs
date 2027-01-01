//! Views that leave the block, branch or arm that owns what they borrow.
//!
//! A binding, assignment or `return` that receives such a view has its own
//! error, so an escape is reported only when its statement ends.

use super::*;

impl Analyzer<'_> {
    /// The value `e` leaves a scope that destroys its temporaries and the
    /// locals `dies` selects.
    pub(super) fn leaves_scope(&mut self, e: &Expr, dies: impl Fn(&Self, LocalId) -> bool) {
        if !self.report || self.escape.is_some() {
            return;
        }
        let dead = self.value_after_scope(e).into_iter().find(|origin| match origin {
            // A reference owns nothing that dies with it.
            Origin::Local(id) => dies(self, *id) && !matches!(self.f.locals[*id].ty, Ty::Ref(_)),
            _ => self.temp_ended(origin),
        });
        self.escape = dead.map(|origin| (origin, e.loc.span));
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
        let Some((origin, span)) = self.escape.take() else { return };
        let (source, help) = match origin {
            Origin::Local(id) => (
                format!("from `{}`", self.f.locals[id].name),
                "declare the borrowed value before the block, or produce an owned value",
            ),
            _ => (
                "a temporary value".to_string(),
                "store the value in a binding before the block, or produce an owned value",
            ),
        };
        let message = format!("this borrows {source}, which is destroyed before the value is used");
        self.error("E0614", span, message, help);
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
