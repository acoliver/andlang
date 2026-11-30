//! Backward liveness for block bodies and fallthrough cleanup.

use super::*;

impl Analyzer<'_> {
    pub(super) fn scan_live_block(&mut self, body: &Block, live: &mut LiveSet) {
        let defers = body.stmts.iter().filter_map(|stmt| match stmt {
            Stmt::Defer(block) => Some(block),
            _ => None,
        });
        let analyze_defers = defers.clone().next().is_some() && !self.scoped(body.ty) && falls_through(body);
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
        if let Some(tail) = &body.tail {
            self.scan_live_result(tail, live);
        }
        for stmt in body.stmts.iter().rev() {
            if self.reported {
                return;
            }
            if !analyze_defers || !matches!(stmt, Stmt::Defer(_)) {
                self.scan_live_stmt(stmt, live);
            }
        }
    }
}

// Until cleanup is tracked on jump edges, do not assume that every
// defer is registered or that a block reaches its fallthrough cleanup.
fn falls_through(body: &Block) -> bool {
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
    body.for_each_expr(&mut |e| ok = ok && normal(e));
    ok
}
