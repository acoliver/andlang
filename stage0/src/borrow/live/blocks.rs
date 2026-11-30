//! Backward liveness for block bodies and block-local cleanup.

use super::*;

enum CleanupJump {
    Return,
    Loop { id: LoopId, continuing: bool },
}

struct CleanupPath<'b> {
    scopes: Vec<&'b [Stmt]>,
    operand: Option<&'b Expr>,
    result_borrow: Option<LocalId>,
    jump: CleanupJump,
}

impl Analyzer<'_> {
    pub(super) fn scan_live_block(&mut self, body: &Block, live: &mut LiveSet) {
        if let Some(path) = self.cleanup_path(body) {
            self.scan_cleanup_path(path, live);
            return;
        }
        let tail = body.tail.as_deref();
        let cleanup = self
            .cleanup_result(body.ty, tail)
            .filter(|_| defers(&body.stmts).next().is_some() && falls_through(&body.stmts, tail));
        if let Some(borrow) = cleanup {
            live.extend(borrow.map(LiveUse::Local));
            self.scan_defers(&body.stmts, live);
        }
        if !self.reported {
            if let Some(tail) = tail {
                self.scan_live_result(tail, live);
            }
        }
        self.scan_statements(&body.stmts, cleanup.is_some(), live);
    }

    fn scan_cleanup_path(&mut self, path: CleanupPath<'_>, live: &mut LiveSet) {
        match path.jump {
            CleanupJump::Return => live.clear(),
            CleanupJump::Loop { id, continuing } => *live = self.loop_target(id, continuing),
        }
        // A jump unwinds inner scopes before outer ones. Backward transfer
        // reaches the outer cleanup first, then the operand and prefixes.
        live.extend(path.result_borrow.map(LiveUse::Local));
        for stmts in &path.scopes {
            self.scan_defers(stmts, live);
        }
        if !self.reported {
            if let Some(operand) = path.operand {
                self.scan_live_result(operand, live);
            }
        }
        for stmts in path.scopes.into_iter().rev() {
            self.scan_statements(stmts, true, live);
        }
    }

    fn scan_defers(&mut self, stmts: &[Stmt], live: &mut LiveSet) {
        // Cleanup runs in reverse registration order.
        for block in defers(stmts) {
            if self.reported {
                return;
            }
            self.scan_live_block(block, live);
        }
    }

    fn scan_statements(&mut self, stmts: &[Stmt], skip_defers: bool, live: &mut LiveSet) {
        for stmt in stmts.iter().rev() {
            if self.reported {
                return;
            }
            if !skip_defers || !matches!(stmt, Stmt::Defer(_)) {
                self.scan_live_stmt(stmt, live);
            }
        }
    }

    // Only a chain of unconditional trailing blocks can share this transfer.
    // Earlier jumps might skip some defer registrations.
    fn cleanup_path<'b>(&self, mut body: &'b Block) -> Option<CleanupPath<'b>> {
        let mut scopes = Vec::new();
        loop {
            let (prefix, end) = block_end(body)?;
            scopes.push(prefix);
            body = match &end.kind {
                ExprKind::Block(block) => block,
                _ => return self.finish_cleanup_path(scopes, end),
            };
        }
    }

    fn finish_cleanup_path<'b>(&self, scopes: Vec<&'b [Stmt]>, end: &'b Expr) -> Option<CleanupPath<'b>> {
        let (jump, operand) = match &end.kind {
            ExprKind::Return(value) => (CleanupJump::Return, value.as_deref()),
            ExprKind::Break(id, value) => {
                (CleanupJump::Loop { id: *id, continuing: false }, value.as_deref())
            }
            ExprKind::Continue(id) => (CleanupJump::Loop { id: *id, continuing: true }, None),
            _ => return None,
        };
        let result_borrow = self.cleanup_result(operand.map_or(Ty::Unit, |e| e.ty), operand)?;
        (scopes.iter().any(|stmts| defers(stmts).next().is_some())
            && scopes.iter().all(|stmts| falls_through(stmts, None))
            && operand.is_none_or(normal))
        .then_some(CleanupPath { scopes, operand, result_borrow, jump })
    }

    fn cleanup_result(&self, ty: Ty, value: Option<&Expr>) -> Option<Option<LocalId>> {
        if !self.scoped(ty) {
            return Some(None);
        }
        // Only stable views have a backing borrow we can carry across
        // cleanup without needing a transfer for a newly formed result.
        self.stable_view_base(value?).map(Some)
    }
}

fn defers(stmts: &[Stmt]) -> impl Iterator<Item = &Block> {
    stmts.iter().filter_map(|stmt| match stmt {
        Stmt::Defer(block) => Some(block),
        _ => None,
    })
}

fn block_end(block: &Block) -> Option<(&[Stmt], &Expr)> {
    if let Some(tail) = &block.tail {
        return Some((&block.stmts, tail));
    }
    let (Stmt::Expr(end), prefix) = block.stmts.split_last()? else { return None };
    Some((prefix, end))
}

// Until cleanup is tracked on jump edges, do not assume that every
// defer is registered or that a block reaches its fallthrough cleanup.
fn falls_through(stmts: &[Stmt], tail: Option<&Expr>) -> bool {
    let mut ok = true;
    for stmt in stmts {
        stmt.for_each_expr(&mut |e| ok = ok && normal(e));
    }
    ok && tail.is_none_or(normal)
}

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
