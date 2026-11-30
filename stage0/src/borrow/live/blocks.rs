//! Backward liveness for block bodies and block-local cleanup.

use super::*;

enum CleanupJump {
    Return,
    Loop { id: LoopId, continuing: bool },
}

impl Analyzer<'_> {
    pub(super) fn scan_live_block(&mut self, body: &Block, live: &mut LiveSet) {
        let (stmts, tail, jump) = self.cleanup_prefix(body);
        let defers = stmts.iter().filter_map(|stmt| match stmt {
            Stmt::Defer(block) => Some(block),
            _ => None,
        });
        let analyze_defers = defers.clone().next().is_some()
            && (jump.is_some() || (!self.scoped(body.ty) && falls_through(stmts, tail)));
        match jump {
            Some(CleanupJump::Return) => live.clear(),
            Some(CleanupJump::Loop { id, continuing }) => *live = self.loop_target(id, continuing),
            None => {}
        }
        if analyze_defers {
            // Cleanup runs in reverse registration order. Walk it backward
            // before the tail, which is evaluated before cleanup starts.
            for block in defers {
                self.scan_live_block(block, live);
                if self.reported {
                    return;
                }
            }
        }
        if let Some(tail) = tail {
            self.scan_live_result(tail, live);
        }
        for stmt in stmts.iter().rev() {
            if self.reported {
                return;
            }
            if !analyze_defers || !matches!(stmt, Stmt::Defer(_)) {
                self.scan_live_stmt(stmt, live);
            }
        }
    }

    // A final direct jump runs every defer registered in this block.
    // Other edges need per-path registration tracking.
    fn cleanup_prefix<'b>(&self, body: &'b Block) -> (&'b [Stmt], Option<&'b Expr>, Option<CleanupJump>) {
        let stmts = body.stmts.as_slice();
        let tail = body.tail.as_deref();
        let (prefix, end) = match (tail, stmts.split_last()) {
            (None, Some((Stmt::Expr(end), prefix))) => (prefix, Some(end)),
            _ => (stmts, tail),
        };
        let (jump, operand) = match end.map(|e| &e.kind) {
            Some(ExprKind::Return(value)) => (CleanupJump::Return, value.as_deref()),
            Some(ExprKind::Break(id, value)) => {
                (CleanupJump::Loop { id: *id, continuing: false }, value.as_deref())
            }
            Some(ExprKind::Continue(id)) => (CleanupJump::Loop { id: *id, continuing: true }, None),
            _ => return (stmts, tail, None),
        };
        if operand.is_none_or(|e| !self.scoped(e.ty))
            && prefix.iter().any(|s| matches!(s, Stmt::Defer(_)))
            && falls_through(prefix, operand)
        {
            (prefix, operand, Some(jump))
        } else {
            (stmts, tail, None)
        }
    }
}

// Until cleanup is tracked on jump edges, do not assume that every
// defer is registered or that a block reaches its fallthrough cleanup.
fn falls_through(stmts: &[Stmt], tail: Option<&Expr>) -> bool {
    fn normal(e: &Expr) -> bool {
        if e.ty == Ty::Never
            || matches!(
                e.kind,
                ExprKind::Return(_)
                    | ExprKind::Break(..)
                    | ExprKind::Continue(_)
                    | ExprKind::Exit(_)
                    | ExprKind::Panic(_)
            )
        {
            return false;
        }
        let mut ok = true;
        e.for_each_child(&mut |child| ok = ok && normal(child));
        ok
    }
    let mut ok = true;
    for stmt in stmts {
        stmt.for_each_expr(&mut |e| ok = ok && normal(e));
    }
    ok && tail.is_none_or(normal)
}
