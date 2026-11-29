//! Last uses of immutable views along straight-line statement sequences.

use super::*;
use crate::ir::BinOp;

impl Analyzer<'_> {
    pub(super) fn check_straight_line_borrows(&mut self, body: &Block) {
        if self.reported {
            return;
        }
        let mut live = BTreeSet::new();
        if let Some(tail) = &body.tail {
            if !self.collect_view_reads(tail, &mut live) {
                live.clear();
            }
        }
        for stmt in body.stmts.iter().rev() {
            let mut reads = BTreeSet::new();
            let mut linear = !matches!(stmt, Stmt::Defer(_));
            stmt.for_each_expr(&mut |e| linear = linear && self.collect_view_reads(e, &mut reads));
            if !linear {
                // No control-flow joins yet. Do not infer a last use across
                // a statement with conditional evaluation or a jump.
                live.clear();
                continue;
            }
            if let Stmt::Let(id, _) = stmt {
                live.remove(id);
            }
            if let Stmt::Expr(e) = stmt {
                self.check_live_mut_args(e, &live);
                if self.reported {
                    return;
                }
            }
            live.extend(reads);
        }
    }

    fn collect_view_reads(&self, e: &Expr, reads: &mut BTreeSet<LocalId>) -> bool {
        if e.ty == Ty::Never
            || matches!(
                e.kind,
                ExprKind::Block(_)
                    | ExprKind::If(..)
                    | ExprKind::Match { .. }
                    | ExprKind::Is(..)
                    | ExprKind::Loop(..)
                    | ExprKind::While(..)
                    | ExprKind::For { .. }
                    | ExprKind::ForEach { .. }
                    | ExprKind::Return(_)
                    | ExprKind::Break(..)
                    | ExprKind::Continue(_)
                    | ExprKind::Exit(_)
                    | ExprKind::Panic(_)
                    | ExprKind::Closure { .. }
                    | ExprKind::Binary(BinOp::And | BinOp::Or, ..)
            )
        {
            return false;
        }
        if let ExprKind::Local(id) = e.kind {
            if self.f.locals[id].kind == LocalKind::Const && self.scoped(e.ty) {
                reads.insert(id);
            }
        }
        let mut linear = true;
        e.for_each_child(&mut |child| linear = linear && self.collect_view_reads(child, reads));
        linear
    }

    fn check_live_mut_args(&mut self, e: &Expr, live: &BTreeSet<LocalId>) {
        let args = match &e.kind {
            ExprKind::Call(_, args)
            | ExprKind::CallValue(_, args)
            | ExprKind::GenericCall(_, _, args)
            | ExprKind::Intrinsic(_, args) => args,
            _ => return,
        };
        for arg in args {
            let (CallArg::Mut(p, loc) | CallArg::MutView(_, p, loc)) = arg else { continue };
            let Some(owner) = self.whole_owner(p) else { continue };
            if let Some(&view) = live.iter().find(|&&view| self.borrows_owner(view, owner)) {
                let owner = &self.f.locals[owner].name;
                let view = &self.f.locals[view].name;
                self.error(
                    "E0601",
                    loc.span,
                    format!("`{owner}` is passed as `mut` while `{view}` still borrows it"),
                    "use the view for the last time before the mutable call",
                );
                return;
            }
        }
    }
}
