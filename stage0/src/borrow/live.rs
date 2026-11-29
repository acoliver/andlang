//! Last uses of immutable views along straight-line statement sequences.

use super::*;
use crate::ir::BinOp;

impl Analyzer<'_> {
    pub(super) fn check_straight_line_borrows(&mut self, body: &Block) {
        if self.reported {
            return;
        }
        self.scan_live_block(body, &mut BTreeSet::new());
    }

    fn scan_live_block(&mut self, body: &Block, live: &mut BTreeSet<LocalId>) {
        if let Some(tail) = &body.tail {
            if let ExprKind::Block(block) = &tail.kind {
                self.scan_live_block(block, live);
            } else {
                let mut reads = BTreeSet::new();
                if self.collect_view_reads(tail, &mut reads) {
                    self.check_live_expr(tail, live);
                    live.extend(reads);
                } else {
                    live.clear();
                }
            }
        }
        for stmt in body.stmts.iter().rev() {
            if self.reported {
                return;
            }
            self.scan_live_stmt(stmt, live);
        }
    }

    fn scan_live_stmt(&mut self, stmt: &Stmt, live: &mut BTreeSet<LocalId>) {
        if let Stmt::Expr(Expr { kind: ExprKind::Block(block), .. }) = stmt {
            self.scan_live_block(block, live);
            return;
        }

        let mut reads = BTreeSet::new();
        let mut linear = !matches!(stmt, Stmt::Defer(_));
        stmt.for_each_expr(&mut |e| linear = linear && self.collect_view_reads(e, &mut reads));
        if !linear {
            // No control-flow joins yet. Do not infer a last use across
            // a statement with conditional evaluation or a jump.
            live.clear();
            return;
        }
        if let Stmt::Let(id, _) = stmt {
            live.remove(id);
        }
        stmt.for_each_expr(&mut |e| self.check_live_expr(e, live));
        if self.reported {
            return;
        }
        // The right-hand side is evaluated before the store, so only
        // borrows live after the statement can conflict with the store.
        match stmt {
            Stmt::Assign(p, value) => self.check_live_store(p, value.loc.span, live),
            Stmt::CompoundAssign(p, _, _, loc) => self.check_live_store(p, loc.span, live),
            _ => {}
        }
        if self.reported {
            return;
        }
        live.extend(reads);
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
        // Move checking rewrites reads of consumed non-Copy bindings.
        let read = match &e.kind {
            ExprKind::Local(id) => Some(*id),
            ExprKind::Move(p) | ExprKind::Take(p) if p.path.is_empty() => match p.root {
                Root::Local(id) => Some(id),
                Root::Static(_) => None,
            },
            _ => None,
        };
        if let Some(id) = read {
            if self.f.locals[id].kind == LocalKind::Const && self.scoped(e.ty) {
                reads.insert(id);
            }
        }
        let mut linear = true;
        e.for_each_child(&mut |child| linear = linear && self.collect_view_reads(child, reads));
        linear
    }

    fn live_borrow_of(&self, p: &Place, live: &BTreeSet<LocalId>) -> Option<(&str, &str)> {
        let owner = self.whole_owner(p)?;
        let &view = live.iter().find(|&&view| self.borrows_owner(view, owner))?;
        Some((&self.f.locals[owner].name, &self.f.locals[view].name))
    }

    fn check_live_expr(&mut self, e: &Expr, live: &BTreeSet<LocalId>) {
        if self.reported || live.is_empty() {
            return;
        }
        if let ExprKind::Move(p) | ExprKind::Take(p) = &e.kind {
            if let Some((owner, view)) = self.live_borrow_of(p, live) {
                self.error(
                    "E0603",
                    e.loc.span,
                    format!("cannot move `{owner}` while `{view}` still borrows it"),
                    "use the view for the last time before moving its owner",
                );
                return;
            }
        }
        e.for_each_child(&mut |child| self.check_live_expr(child, live));
        if !self.reported {
            self.check_live_mut_args(e, live);
        }
    }

    fn check_live_store(&mut self, p: &Place, span: Span, live: &BTreeSet<LocalId>) {
        if let Some((owner, view)) = self.live_borrow_of(p, live) {
            self.error(
                "E0603",
                span,
                format!("cannot assign to `{owner}` while `{view}` still borrows it"),
                "use the view for the last time before assigning to its owner",
            );
        }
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
            if let Some((owner, view)) = self.live_borrow_of(p, live) {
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
