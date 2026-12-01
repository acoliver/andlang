//! Backward liveness for block bodies and block-local cleanup.

mod results;

use super::*;

enum CleanupJump {
    Return,
    Loop { id: LoopId, continuing: bool },
}

enum CleanupArm<'b> {
    Jump(JumpArm<'b>),
    Mixed(Box<MixedPlan<'b>>, Vec<ResultPart<'b>>),
    MixedResult(Box<MixedPlan<'b>>, Vec<ResultPart<'b>>),
    BorrowedSequence(Box<BorrowedSequence<'b>>),
    ForwardedResult(ForwardedResult<'b>),
    ConditionalResult { prefix: &'b [Stmt], result: JumpResult<'b> },
    ArmResult { block: &'b Block, result: Vec<ResultPart<'b>> },
    Fallthrough { block: Option<&'b Block>, result: Vec<ResultPart<'b>> },
}

struct ForwardedResult<'b> {
    scopes: Vec<&'b [Stmt]>,
    prefixes: Vec<SequencePrefix<'b>>,
    result: Vec<ResultPart<'b>>,
    tail: &'b Expr,
}

struct BorrowedSequence<'b> {
    scopes: Vec<&'b [Stmt]>,
    wrappers: Vec<SequencePrefix<'b>>,
    prefix: &'b [Stmt],
    tail: &'b Expr,
    terminal: StatementExit<'b>,
    exits: Vec<StatementExit<'b>>,
}

struct SequencePrefix<'b> {
    stmts: &'b [Stmt],
    exits: Vec<StatementExit<'b>>,
}

enum MixedPlan<'b> {
    Conditional(MixedArm<'b>),
    Sequence { block: &'b Block, exits: Vec<StatementExit<'b>>, tail_exit: Option<StatementExit<'b>> },
}

struct MixedArm<'b> {
    prefixes: Vec<&'b [Stmt]>,
    suffix: &'b [Stmt],
    tail: Option<&'b Expr>,
    cond: &'b Expr,
    then_arm: MixedBranch<'b>,
    else_arm: MixedBranch<'b>,
}

enum MixedBranch<'b> {
    Jump(JumpArm<'b>),
    Mixed(Box<MixedPlan<'b>>),
    Fallthrough(Option<&'b Block>),
}

enum JumpArm<'b> {
    Direct { path: CleanupPath<'b>, inherited: usize },
    Conditional(Box<JumpConditional<'b>>),
    Sequence(Box<JumpSequence<'b>>),
}

struct JumpSequence<'b> {
    terminal: JumpArm<'b>,
    prefix: &'b [Stmt],
    wrappers: Vec<&'b [Stmt]>,
    exits: Vec<StatementExit<'b>>,
}

struct JumpConditional<'b> {
    prefixes: Vec<&'b [Stmt]>,
    cond: &'b Expr,
    then_arm: JumpArm<'b>,
    else_arm: JumpArm<'b>,
}

enum StatementEnd<'b> {
    Result { jump: Option<CleanupJump>, operand: Option<&'b Expr> },
    Conditional(StatementExit<'b>),
    BorrowedTail(&'b Expr),
    Nested(CleanupPath<'b>),
}

struct StatementExit<'b> {
    index: usize,
    cond: &'b Expr,
    then_arm: CleanupArm<'b>,
    else_arm: CleanupArm<'b>,
}

struct ConditionalExit<'b> {
    prefix: &'b [Stmt],
    test: &'b Expr,
    suffix: &'b [Stmt],
    tail: Option<&'b Expr>,
    returns_arm: bool,
}

enum ResultPart<'b> {
    Plain(&'b Expr),
    Stable(LocalId, &'b Expr),
    Captured { owner: LocalId, place: Cow<'b, Place>, value: &'b Expr, source: Option<&'b Expr> },
}

impl ResultPart<'_> {
    fn cleanup_use(&self, slot: usize) -> Option<LiveUse> {
        match self {
            Self::Captured { owner, value, source, .. } => Some(LiveUse::CleanupResult {
                slot,
                owner: *owner,
                creation: source.unwrap_or(value).loc.span,
            }),
            Self::Stable(id, _) => Some(LiveUse::Local(*id)),
            Self::Plain(_) => None,
        }
    }
}

enum JumpResult<'b> {
    Exit(Box<JumpArm<'b>>),
    BorrowedSequence(Box<BorrowedSequence<'b>>),
    Parts(Vec<ResultPart<'b>>),
    Forwarded(ForwardedResult<'b>),
    Conditional { exit: ConditionalExit<'b>, cond: &'b Expr, arms: Box<[CleanupArm<'b>; 2]> },
    Match { scrutinee: &'b Expr, arms: Vec<results::MatchJumpArm<'b>> },
}

struct CleanupPath<'b> {
    scopes: Vec<&'b [Stmt]>,
    result: JumpResult<'b>,
    operand: Option<&'b Expr>,
    jump: CleanupJump,
}

impl Analyzer<'_> {
    pub(super) fn scan_live_block(&mut self, body: &Block, live: &mut LiveSet) {
        if let Some(path) = self.cleanup_path(body, None) {
            self.scan_cleanup_path(path, live);
            return;
        }
        if self.scan_conditional_cleanup(body, live).is_some()
            || self.scan_statement_exits(body, live).is_some()
        {
            return;
        }
        let tail = body.tail.as_deref();
        if self.scoped(body.ty) && matches!(tail.map(|e| &e.kind), Some(ExprKind::Block(_))) {
            if let Some(sequence) = self.borrowed_sequence(body, &[]) {
                self.scan_jump_result(JumpResult::BorrowedSequence(Box::new(sequence)), &[], live);
                return;
            }
            if let Some(plan) = self.forwarded_result(body, &[]) {
                self.scan_jump_result(JumpResult::Forwarded(plan), &[], live);
                return;
            }
        }
        let cleanup = if defers(&body.stmts).next().is_some() && falls_through(&body.stmts, tail) {
            self.cleanup_result(tail)
        } else {
            None
        };
        let skip_defers = cleanup.is_some();
        if let Some(result) = cleanup {
            self.scan_result_and_cleanup(result, [&body.stmts[..]], live);
        } else if let Some(tail) = tail {
            self.scan_live_result(tail, live);
        }
        self.scan_statements(&body.stmts, skip_defers, tail, live);
    }

    fn forwarded_result<'b>(
        &self,
        mut body: &'b Block,
        inherited: &[&'b [Stmt]],
    ) -> Option<ForwardedResult<'b>> {
        let mut scopes = inherited.to_vec();
        let mut prefixes = Vec::new();
        let (result, tail) = loop {
            let tail = body.tail.as_deref()?;
            let stmts = body.stmts.as_slice();
            prefixes.push(SequencePrefix { stmts, exits: self.statement_exits(stmts, &scopes)? });
            scopes.push(stmts);
            if let ExprKind::Block(nested) = &tail.kind {
                body = nested;
            } else {
                if !normal(tail) || !scopes.iter().any(|stmts| defers(stmts).next().is_some()) {
                    return None;
                }
                break (self.cleanup_result(Some(tail))?, tail);
            }
        };
        Some(ForwardedResult { scopes, prefixes, result, tail })
    }

    // Scan cleanup independently on each edge before joining at the test.
    fn scan_conditional_cleanup(&mut self, body: &Block, live: &mut LiveSet) -> Option<()> {
        let exit = self.conditional_exit(body)?;
        let ExprKind::If(cond, then, otherwise) = &exit.test.kind else { return None };
        if defers(exit.prefix).next().is_none() || !normal(cond) || !falls_through(exit.prefix, None) {
            return None;
        }
        let then_arm = self.cleanup_arm(&exit, Some(then), &[])?;
        let else_arm = self.cleanup_arm(&exit, otherwise.as_ref(), &[])?;
        let jumps = |arm: &CleanupArm<'_>| {
            matches!(
                arm,
                CleanupArm::Jump(_)
                    | CleanupArm::Mixed(..)
                    | CleanupArm::MixedResult(..)
                    | CleanupArm::BorrowedSequence(_)
            )
        };
        let jumping = jumps(&then_arm) || jumps(&else_arm);
        let borrowed_tail = exit.returns_arm && self.scoped(exit.test.ty);
        if !(jumping || borrowed_tail) {
            return None;
        }
        let prefix = exit.prefix;
        let result = JumpResult::Conditional { exit, cond, arms: Box::new([then_arm, else_arm]) };
        self.scan_result_cfg(result, &[], prefix, live);
        Some(())
    }

    fn borrowed_tail<'b>(&self, prefix: &'b [Stmt], tail: &'b Expr) -> Option<JumpResult<'b>> {
        let ExprKind::If(cond, then, otherwise) = &tail.kind else { return None };
        if !normal(cond) {
            return None;
        }
        let exit = ConditionalExit { prefix, test: tail, suffix: &[], tail: None, returns_arm: true };
        let then_arm = self.cleanup_arm(&exit, Some(then), &[])?;
        let else_arm = self.cleanup_arm(&exit, otherwise.as_ref(), &[])?;
        Some(JumpResult::Conditional { exit, cond, arms: Box::new([then_arm, else_arm]) })
    }

    fn statement_end<'b>(&self, body: &'b Block) -> (&'b [Stmt], StatementEnd<'b>) {
        if let Some((prefix, end)) = block_end(body) {
            if let Some((jump, operand)) = cleanup_jump(end) {
                return (prefix, StatementEnd::Result { jump: Some(jump), operand });
            }
            if let ExprKind::Block(nested) = &end.kind {
                if let Some(path) = self.cleanup_path(nested, Some(prefix)) {
                    return (prefix, StatementEnd::Nested(path));
                }
            }
            if let Some(exit) = self.statement_exit(prefix, prefix.len(), end, true, &[]) {
                return (prefix, StatementEnd::Conditional(exit));
            }
            if body.tail.is_some() && self.scoped(end.ty) && matches!(end.kind, ExprKind::If(..)) {
                return (prefix, StatementEnd::BorrowedTail(end));
            }
        }
        (&body.stmts, StatementEnd::Result { jump: None, operand: body.tail.as_deref() })
    }

    fn statement_exits<'b>(
        &self,
        stmts: &'b [Stmt],
        inherited: &[&'b [Stmt]],
    ) -> Option<Vec<StatementExit<'b>>> {
        let mut exits = Vec::new();
        // Validate each prefix before using it as an enclosing cleanup scope.
        for (index, stmt) in stmts.iter().enumerate() {
            if !falls_through(std::slice::from_ref(stmt), None) {
                let Stmt::Expr(test) = stmt else { return None };
                exits.push(self.statement_exit(&stmts[..index], index, test, false, inherited)?);
            }
        }
        Some(exits)
    }

    fn statement_exit<'b>(
        &self,
        prefix: &'b [Stmt],
        index: usize,
        test: &'b Expr,
        terminal: bool,
        inherited: &[&'b [Stmt]],
    ) -> Option<StatementExit<'b>> {
        let ExprKind::If(cond, then, otherwise) = &test.kind else { return None };
        if !normal(cond) {
            return None;
        }
        let context = ConditionalExit { prefix, test, suffix: &[], tail: None, returns_arm: false };
        let then_arm = self.cleanup_arm(&context, Some(then), inherited)?;
        let else_arm = self.cleanup_arm(&context, otherwise.as_ref(), inherited)?;
        let jumps = usize::from(matches!(then_arm, CleanupArm::Jump(_)))
            + usize::from(matches!(else_arm, CleanupArm::Jump(_)));
        let mixed = matches!(then_arm, CleanupArm::Mixed(..)) || matches!(else_arm, CleanupArm::Mixed(..));
        let supported = if terminal { jumps == 2 } else { jumps < 2 && (jumps == 1 || mixed) };
        if !supported {
            return None;
        }
        Some(StatementExit { index, cond, then_arm, else_arm })
    }

    fn conditional_exit<'b>(&self, body: &'b Block) -> Option<ConditionalExit<'b>> {
        if let Some((prefix, test)) = block_end(body) {
            let borrowed_tail = body.tail.is_some() && self.scoped(test.ty);
            if matches!(test.kind, ExprKind::If(..)) && (borrowed_tail || !normal(test)) {
                return Some(ConditionalExit {
                    prefix,
                    test,
                    suffix: &[],
                    tail: None,
                    returns_arm: body.tail.is_some(),
                });
            }
        }
        let tail = body.tail.as_deref();
        if !tail.is_none_or(normal) {
            return None;
        }
        let i = body.stmts.iter().rposition(|stmt| !falls_through(std::slice::from_ref(stmt), None))?;
        let (prefix, rest) = body.stmts.split_at(i);
        let (Stmt::Expr(test), suffix) = rest.split_first()? else { return None };
        Some(ConditionalExit { prefix, test, suffix, tail, returns_arm: false })
    }

    fn cleanup_arm<'b>(
        &self,
        exit: &ConditionalExit<'b>,
        block: Option<&'b Block>,
        inherited: &[&'b [Stmt]],
    ) -> Option<CleanupArm<'b>> {
        let Some(block) = block else {
            return Some(CleanupArm::Fallthrough { block: None, result: self.cleanup_result(exit.tail)? });
        };
        let mut scopes = inherited.to_vec();
        scopes.push(exit.prefix);
        if let Some(arm) = self.jump_arm(block, &scopes) {
            return Some(CleanupArm::Jump(arm));
        }
        let tail = block.tail.as_deref();
        let scoped = self.scoped(block.ty);
        if scoped && !exit.returns_arm {
            return None;
        }
        if scoped && matches!(tail.map(|e| &e.kind), Some(ExprKind::Block(_))) {
            if let Some(plan) = self.forwarded_result(block, &scopes) {
                return Some(CleanupArm::ForwardedResult(plan));
            }
        }
        if !falls_through(&block.stmts, tail) {
            if let Some(sequence) = self.borrowed_sequence(block, &scopes) {
                return Some(CleanupArm::BorrowedSequence(Box::new(sequence)));
            }
            let plan = Box::new(self.mixed_plan(block, &scopes)?);
            if scoped {
                let tail = match plan.as_ref() {
                    MixedPlan::Conditional(arm) => arm.tail?,
                    MixedPlan::Sequence { block, .. } => block.tail.as_deref()?,
                };
                return Some(CleanupArm::MixedResult(plan, self.cleanup_result(Some(tail))?));
            }
            return Some(CleanupArm::Mixed(plan, self.cleanup_result(exit.tail)?));
        }
        if scoped && matches!(tail.map(|e| &e.kind), Some(ExprKind::If(..))) {
            let prefix = block.stmts.as_slice();
            scopes.push(prefix);
            return Some(CleanupArm::ConditionalResult { prefix, result: self.jump_result(tail, &scopes)? });
        }
        if scoped {
            return Some(CleanupArm::ArmResult { block, result: self.cleanup_result(Some(tail?))? });
        }
        Some(CleanupArm::Fallthrough { block: Some(block), result: self.cleanup_result(exit.tail)? })
    }

    fn borrowed_sequence<'b>(
        &self,
        mut block: &'b Block,
        inherited: &[&'b [Stmt]],
    ) -> Option<BorrowedSequence<'b>> {
        let mut scopes = inherited.to_vec();
        let mut wrappers = Vec::new();
        while let Some(Expr { kind: ExprKind::Block(nested), .. }) = block.tail.as_deref() {
            if !self.scoped(nested.ty) {
                return None;
            }
            let stmts = block.stmts.as_slice();
            wrappers.push(SequencePrefix { stmts, exits: self.statement_exits(stmts, &scopes)? });
            scopes.push(stmts);
            block = nested;
        }
        let tail = block.tail.as_deref()?;
        let ExprKind::If(cond, then, Some(otherwise)) = &tail.kind else { return None };
        if !self.scoped(tail.ty) || !normal(cond) {
            return None;
        }
        let prefix = &block.stmts[..];
        let exits = self.statement_exits(prefix, &scopes)?;
        if inherited.is_empty()
            && !scopes.iter().any(|stmts| defers(stmts).next().is_some())
            && defers(prefix).next().is_none()
        {
            return None;
        }
        if inherited.is_empty() && exits.is_empty() && wrappers.is_empty() {
            return None;
        }
        let exit = ConditionalExit { prefix, test: tail, suffix: &[], tail: None, returns_arm: true };
        let then_arm = self.cleanup_arm(&exit, Some(then), &scopes)?;
        let else_arm = self.cleanup_arm(&exit, Some(otherwise), &scopes)?;
        let terminal = StatementExit { index: prefix.len(), cond, then_arm, else_arm };
        Some(BorrowedSequence { scopes, wrappers, prefix, tail, terminal, exits })
    }

    fn mixed_arm<'b>(&self, mut block: &'b Block, inherited: &[&'b [Stmt]]) -> Option<MixedArm<'b>> {
        let mut scopes = inherited.to_vec();
        while let Some((prefix, Expr { kind: ExprKind::Block(nested), .. })) = block_end(block) {
            // A scoped result can cross this scope only if its tail forwards it.
            let scoped = self.scoped(block.ty);
            if scoped != self.scoped(nested.ty)
                || (scoped && block.tail.is_none())
                || !falls_through(prefix, None)
            {
                return None;
            }
            scopes.push(prefix);
            block = nested;
        }
        let ConditionalExit { prefix, test, suffix, tail, .. } = self.conditional_exit(block)?;
        let ExprKind::If(cond, then, otherwise) = &test.kind else { return None };
        if !normal(cond) || !falls_through(prefix, None) {
            return None;
        }
        scopes.push(prefix);
        let then_arm = self.mixed_branch(Some(then), &scopes)?;
        let else_arm = self.mixed_branch(otherwise.as_ref(), &scopes)?;
        match (&then_arm, &else_arm) {
            (MixedBranch::Jump(_), MixedBranch::Jump(_))
            | (MixedBranch::Fallthrough(_), MixedBranch::Fallthrough(_)) => None,
            _ => Some(MixedArm {
                prefixes: scopes.split_off(inherited.len()),
                suffix,
                tail,
                cond,
                then_arm,
                else_arm,
            }),
        }
    }

    fn mixed_branch<'b>(
        &self,
        block: Option<&'b Block>,
        inherited: &[&'b [Stmt]],
    ) -> Option<MixedBranch<'b>> {
        let Some(body) = block else { return Some(MixedBranch::Fallthrough(None)) };
        if let Some(jump) = self.jump_arm(body, inherited) {
            return Some(MixedBranch::Jump(jump));
        }
        if self.scoped(body.ty) {
            return None;
        }
        if falls_through(&body.stmts, body.tail.as_deref()) {
            return Some(MixedBranch::Fallthrough(block));
        }
        self.mixed_plan(body, inherited).map(|plan| MixedBranch::Mixed(Box::new(plan)))
    }

    fn mixed_plan<'b>(&self, block: &'b Block, inherited: &[&'b [Stmt]]) -> Option<MixedPlan<'b>> {
        if let Some(arm) = self.mixed_arm(block, inherited) {
            return Some(MixedPlan::Conditional(arm));
        }
        let tail_exit = match block.tail.as_deref() {
            Some(tail) if !normal(tail) => {
                if self.scoped(block.ty) {
                    return None;
                }
                Some(self.statement_exit(&block.stmts, block.stmts.len(), tail, false, inherited)?)
            }
            _ => None,
        };
        let exits = self.statement_exits(&block.stmts, inherited)?;
        (exits.len() + usize::from(tail_exit.is_some()) > 1).then_some(MixedPlan::Sequence {
            block,
            exits,
            tail_exit,
        })
    }

    fn jump_arm<'b>(&self, mut block: &'b Block, inherited: &[&'b [Stmt]]) -> Option<JumpArm<'b>> {
        let mut scopes = inherited.to_vec();
        let end = loop {
            let (prefix, end) = block_end(block)?;
            if !falls_through(prefix, None) {
                let exits = self.statement_exits(prefix, &scopes)?;
                scopes.push(prefix);
                let terminal = self.terminal_jump(end, &scopes, scopes.len())?;
                return Some(JumpArm::Sequence(Box::new(JumpSequence {
                    terminal,
                    prefix,
                    wrappers: scopes[inherited.len()..scopes.len() - 1].to_vec(),
                    exits,
                })));
            }
            scopes.push(prefix);
            let ExprKind::Block(nested) = &end.kind else { break end };
            block = nested;
        };
        self.terminal_jump(end, &scopes, inherited.len())
    }

    fn terminal_jump<'b>(
        &self,
        end: &'b Expr,
        scopes: &[&'b [Stmt]],
        inherited: usize,
    ) -> Option<JumpArm<'b>> {
        if let ExprKind::If(cond, then, Some(otherwise)) = &end.kind {
            if !normal(cond) {
                return None;
            }
            return Some(JumpArm::Conditional(Box::new(JumpConditional {
                prefixes: scopes[inherited..].to_vec(),
                cond,
                then_arm: self.jump_arm(then, scopes)?,
                else_arm: self.jump_arm(otherwise, scopes)?,
            })));
        }
        let path = self.finish_cleanup_path(scopes.to_vec(), inherited, end)?;
        Some(JumpArm::Direct { path, inherited })
    }

    fn scan_cleanup_path(&mut self, path: CleanupPath<'_>, live: &mut LiveSet) {
        match path.result {
            JumpResult::Parts(parts) => {
                self.seed_cleanup_jump(path.jump, live);
                self.scan_result_and_cleanup(parts, path.scopes.iter().copied(), live);
                // The operand runs before cleanup, so expose its witness
                // only while scanning the statements that precede it.
                let mut operand = path.operand;
                for stmts in path.scopes.into_iter().rev() {
                    self.scan_statements(stmts, true, operand.take(), live);
                }
            }
            _ => self.scan_result_cfg(
                JumpResult::Exit(Box::new(JumpArm::Direct { path, inherited: 0 })),
                &[],
                &[],
                live,
            ),
        }
    }

    fn seed_cleanup_jump(&self, jump: CleanupJump, live: &mut LiveSet) {
        match jump {
            CleanupJump::Return => live.clear(),
            CleanupJump::Loop { id, continuing } => *live = self.loop_target(id, continuing),
        }
    }

    fn scan_result_and_cleanup<'b>(
        &mut self,
        result: Vec<ResultPart<'b>>,
        scopes: impl IntoIterator<Item = &'b [Stmt]>,
        live: &mut LiveSet,
    ) {
        let slot = self.capture_slots;
        self.capture_slots += result.len();
        // The complete result is live during cleanup. Each fresh borrow
        // stops contributing when we cross its own capture in the operand.
        live.extend(result.iter().enumerate().filter_map(|(i, part)| part.cleanup_use(slot + i)));
        for (block, successor) in cleanup_steps(scopes) {
            if self.reported {
                break;
            }
            self.scan_cleanup_block(block, successor, live);
        }
        for (i, part) in result.into_iter().enumerate().rev() {
            if self.reported {
                break;
            }
            self.scan_result_part(part, slot + i, live);
        }
        self.capture_slots = slot;
    }

    fn scan_result_part(&mut self, part: ResultPart<'_>, slot: usize, live: &mut LiveSet) {
        let usage = part.cleanup_use(slot);
        match part {
            ResultPart::Captured { place, value, source, .. } => {
                self.scan_captured_value(
                    usage.expect("captured result has a loan"),
                    &place,
                    value,
                    source,
                    live,
                );
            }
            ResultPart::Plain(value) | ResultPart::Stable(_, value) => self.scan_live_result(value, live),
        }
    }

    fn scan_cleanup_block(&mut self, block: &Block, successor: Option<&Block>, live: &mut LiveSet) {
        let depth = self.pending_view_uses.len();
        if self.report {
            self.record_cleanup_successor(block, successor);
        }
        self.scan_live_block(block, live);
        self.pending_view_uses.truncate(depth);
    }

    fn record_cleanup_successor(&mut self, block: &Block, successor: Option<&Block>) {
        let Some(successor) = successor else { return };
        // Only a straight-line cleanup body can carry a witness from the next defer.
        if !self
            .cleanup_inputs(block)
            .all(|input| input.is_some_and(|expr| self.linear_local_reads(expr).is_some()))
        {
            return;
        }
        let uses = self.cleanup_entry_uses(successor);
        self.record_prefix_uses(uses);
    }

    fn cleanup_entry_uses(&self, block: &Block) -> Vec<(LiveSet, Span)> {
        let mut uses = Vec::new();
        for expr in self.cleanup_inputs(block).map_while(|expr| expr) {
            if let Some(reads) = self.linear_local_reads(expr) {
                uses.push((reads, expr.loc.span));
                continue;
            }
            // Only the input before selection or the first iteration is guaranteed.
            let selector = match &expr.kind {
                ExprKind::For { start, end, .. } => {
                    uses.extend(self.linear_prefix_uses([start.as_ref(), end.as_ref()].into_iter()));
                    break;
                }
                ExprKind::ForEach { src, .. } => match src {
                    IterSrc::Chars(text)
                    | IterSrc::Bytes(text)
                    | IterSrc::CharIndices(text)
                    | IterSrc::Lines(text) => text,
                    IterSrc::Split(text, sep) => {
                        uses.extend(self.linear_prefix_uses([text.as_ref(), sep.as_ref()].into_iter()));
                        break;
                    }
                    IterSrc::Elems(..) => break,
                },
                ExprKind::If(cond, ..)
                | ExprKind::Match { scrutinee: cond, .. }
                | ExprKind::While(_, cond, _) => cond,
                ExprKind::Binary(BinOp::And | BinOp::Or, ..) | ExprKind::Is(..) => expr,
                _ => break,
            };
            let selector = first_test_operand(selector);
            uses.extend(self.linear_local_reads(selector).map(|reads| (reads, selector.loc.span)));
            break;
        }
        uses
    }

    fn cleanup_inputs<'b>(&'b self, block: &'b Block) -> impl Iterator<Item = Option<&'b Expr>> + 'b {
        block
            .stmts
            .iter()
            .flat_map(|stmt| {
                let (value, target) = self.statement_use_inputs(stmt);
                // The RHS runs before the target indices and store.
                let indices = target.into_iter().flat_map(|place| {
                    place.path.iter().filter_map(|proj| match proj {
                        Proj::Index(index, _) => Some(Some(index.as_ref())),
                        _ => None,
                    })
                });
                std::iter::once(value).chain(indices)
            })
            .chain(block.tail.as_deref().map(Some))
    }

    fn scan_statements(
        &mut self,
        stmts: &[Stmt],
        skip_defers: bool,
        tail: Option<&Expr>,
        live: &mut LiveSet,
    ) {
        let use_depth = self.pending_view_uses.len();
        if self.report {
            if let Some(tail) = tail {
                if let Some(reads) = self.linear_local_reads(tail) {
                    self.record_statement_uses(reads, tail.loc.span);
                } else {
                    self.record_control_input_uses(tail);
                }
            }
        }
        for stmt in stmts.iter().rev() {
            if self.reported {
                break;
            }
            if skip_defers && matches!(stmt, Stmt::Defer(_)) {
                // Registration does not evaluate the deferred body or skip the next read.
                continue;
            }
            let (expr, target) = if self.report { self.statement_use_inputs(stmt) } else { (None, None) };
            let evidence =
                expr.and_then(|expr| self.linear_local_reads(expr).map(|reads| (reads, expr.loc.span)));
            let joins_normally = self.pending_view_uses.len() > use_depth
                && expr.is_some_and(|expr| {
                    matches!(
                        expr.kind,
                        ExprKind::If(..)
                            | ExprKind::Match { .. }
                            | ExprKind::Is(..)
                            | ExprKind::Binary(BinOp::And | BinOp::Or, ..)
                    ) && normal(expr)
                });
            if evidence.is_none() && !joins_normally {
                // Only discard this block's evidence. A fallthrough join
                // keeps the common continuation without propagating
                // arm-specific reads before the branch.
                self.pending_view_uses.truncate(use_depth);
            }
            self.scan_live_stmt(stmt, live);
            if let Some((reads, span)) = evidence {
                if let Some(place) = target {
                    self.record_place_index_uses(place);
                }
                self.record_statement_uses(reads, span);
            } else if let Some(expr) = expr {
                self.record_control_input_uses(expr);
            }
        }
        self.pending_view_uses.truncate(use_depth);
    }

    fn statement_use_inputs<'b>(&self, stmt: &'b Stmt) -> (Option<&'b Expr>, Option<&'b Place>) {
        match stmt {
            Stmt::Expr(expr) | Stmt::Let(_, Some(expr)) => (Some(expr), None),
            Stmt::Assign(place, value) | Stmt::CompoundAssign(place, _, value, _)
                if self.linear_inline_place(place) =>
            {
                (Some(value), Some(place))
            }
            _ => (None, None),
        }
    }

    fn record_control_input_uses(&mut self, expr: &Expr) {
        let input = match &expr.kind {
            ExprKind::Binary(BinOp::And | BinOp::Or, ..) | ExprKind::Is(..) => expr,
            ExprKind::If(cond, ..) | ExprKind::While(_, cond, _) => cond,
            ExprKind::Match { scrutinee, .. } => scrutinee,
            ExprKind::Return(Some(value)) | ExprKind::Break(_, Some(value)) | ExprKind::Exit(value) => value,
            ExprKind::Panic(parts) => {
                self.record_panic_input_uses(parts);
                return;
            }
            ExprKind::For { start, end, .. } => {
                self.record_ordered_input_uses(start, end);
                return;
            }
            ExprKind::ForEach { src, .. } => match src {
                IterSrc::Chars(text)
                | IterSrc::Bytes(text)
                | IterSrc::CharIndices(text)
                | IterSrc::Lines(text) => text,
                IterSrc::Split(text, sep) => {
                    self.record_ordered_input_uses(text, sep);
                    return;
                }
                IterSrc::Elems(place, _, source) => {
                    if let Some(span) = source {
                        self.record_element_source_use(place, *span);
                    }
                    if self.linear_inline_place(place) {
                        self.record_place_index_uses(place);
                    }
                    return;
                }
            },
            _ => return,
        };
        let input = first_test_operand(input);
        if let Some(reads) = self.linear_local_reads(input) {
            self.record_statement_uses(reads, input.loc.span);
        }
    }

    fn record_panic_input_uses(&mut self, parts: &[crate::ir::FmtPart]) {
        // A non-linear operand may bypass later fields. Keep only the
        // straight-line prefix and prefer its first read in evaluation order.
        let uses = self.linear_prefix_uses(parts.iter().filter_map(crate::ir::FmtPart::expr));
        self.record_prefix_uses(uses);
    }

    fn linear_prefix_uses<'b>(&self, exprs: impl Iterator<Item = &'b Expr>) -> Vec<(LiveSet, Span)> {
        exprs.map_while(|value| self.linear_local_reads(value).map(|reads| (reads, value.loc.span))).collect()
    }

    fn record_prefix_uses(&mut self, prefix: Vec<(LiveSet, Span)>) {
        for (reads, span) in prefix.into_iter().rev() {
            self.record_statement_uses(reads, span);
        }
    }

    fn record_element_source_use(&mut self, place: &Place, span: Span) {
        let mut linear = true;
        place.for_each_index(&mut |index| linear = linear && self.linear_local_reads(index).is_some());
        if linear {
            let uses: Vec<_> = self.element_source_reads(place).map(|id| (id, span)).collect();
            self.pending_view_uses.extend(uses);
        }
    }

    fn record_ordered_input_uses(&mut self, first: &Expr, second: &Expr) {
        let Some(first_reads) = self.linear_local_reads(first) else { return };
        // Record in reverse order so the first use wins when both read the view.
        if let Some(second_reads) = self.linear_local_reads(second) {
            self.record_statement_uses(second_reads, second.loc.span);
        }
        self.record_statement_uses(first_reads, first.loc.span);
    }

    fn record_place_index_uses(&mut self, place: &Place) {
        // Push indices in reverse so the earliest index read is found first.
        for projection in place.path.iter().rev() {
            if let Proj::Index(index, _) = projection {
                if let Some(reads) = self.linear_local_reads(index) {
                    self.record_statement_uses(reads, index.loc.span);
                }
            }
        }
    }

    fn linear_inline_place(&self, place: &Place) -> bool {
        // Inline fields and array elements stay in local storage. A target
        // index can still branch or jump even when the RHS is straight-line.
        if self.storage_root(place, false).is_none() {
            return false;
        }
        let mut linear = true;
        place.for_each_index(&mut |index| linear = linear && self.linear_local_reads(index).is_some());
        linear
    }

    fn linear_local_reads(&self, expr: &Expr) -> Option<LiveSet> {
        let mut reads = LiveSet::new();
        self.collect_view_reads(expr, &mut reads).then_some(reads)
    }

    fn record_statement_uses(&mut self, reads: LiveSet, span: Span) {
        self.pending_view_uses.extend(reads.into_iter().filter_map(|usage| match usage {
            LiveUse::Local(id) => Some((id, span)),
            _ => None,
        }));
    }

    // Only a chain of unconditional trailing blocks can share this transfer.
    // Earlier jumps might skip some defer registrations.
    fn cleanup_path<'b>(&self, body: &'b Block, enclosing: Option<&'b [Stmt]>) -> Option<CleanupPath<'b>> {
        self.cleanup_path_from(body, Vec::from_iter(enclosing))
    }

    fn cleanup_path_from<'b>(
        &self,
        mut body: &'b Block,
        mut scopes: Vec<&'b [Stmt]>,
    ) -> Option<CleanupPath<'b>> {
        let inherited = scopes.len();
        loop {
            let (prefix, end) = block_end(body)?;
            scopes.push(prefix);
            body = match &end.kind {
                ExprKind::Block(block) => block,
                _ => return self.finish_cleanup_path(scopes, inherited, end),
            };
        }
    }

    fn finish_cleanup_path<'b>(
        &self,
        scopes: Vec<&'b [Stmt]>,
        enclosing: usize,
        end: &'b Expr,
    ) -> Option<CleanupPath<'b>> {
        let (jump, operand) = cleanup_jump(end)?;
        if (enclosing == 0 && !scopes.iter().any(|stmts| defers(stmts).next().is_some()))
            || !scopes[enclosing..].iter().all(|stmts| falls_through(stmts, None))
        {
            return None;
        }
        let result = self.jump_result(operand, &scopes)?;
        Some(CleanupPath { scopes, result, operand, jump })
    }

    fn cleanup_result<'b>(&self, value: Option<&'b Expr>) -> Option<Vec<ResultPart<'b>>> {
        let mut parts = Vec::new();
        if let Some(value) = value {
            self.collect_result_parts(value, &mut parts)?;
        }
        Some(parts)
    }

    fn collect_result_parts<'b>(&self, value: &'b Expr, parts: &mut Vec<ResultPart<'b>>) -> Option<()> {
        if !self.scoped(value.ty) || matches!(value.kind, ExprKind::Str(_) | ExprKind::FnRef(_)) {
            parts.push(ResultPart::Plain(value));
        } else if let Some(id) = self.retained_view_local(value).filter(|_| !matches!(value.ty, Ty::Fn(_))) {
            parts.push(ResultPart::Stable(id, value));
        } else if let Some((owner, place, value, source)) = self.direct_value_borrow(value) {
            parts.push(ResultPart::Captured { owner, place, value, source });
        } else {
            // Constructors evaluate their members in written order.
            match &value.kind {
                ExprKind::Tuple(values) | ExprKind::Array(values) => {
                    values.iter().try_for_each(|v| self.collect_result_parts(v, parts))?;
                }
                ExprKind::Struct(_, fields) | ExprKind::Variant(_, _, fields) => {
                    fields.iter().try_for_each(|(_, v)| self.collect_result_parts(v, parts))?;
                }
                ExprKind::Repeat(operand, 0) => parts.push(ResultPart::Plain(operand)),
                ExprKind::Repeat(operand, _) => self.collect_result_parts(operand, parts)?,
                _ => return None,
            }
        }
        Some(())
    }
}

fn cleanup_jump(end: &Expr) -> Option<(CleanupJump, Option<&Expr>)> {
    match &end.kind {
        ExprKind::Return(value) => Some((CleanupJump::Return, value.as_deref())),
        ExprKind::Break(id, value) => {
            Some((CleanupJump::Loop { id: *id, continuing: false }, value.as_deref()))
        }
        ExprKind::Continue(id) => Some((CleanupJump::Loop { id: *id, continuing: true }, None)),
        _ => None,
    }
}

fn defers(stmts: &[Stmt]) -> impl Iterator<Item = &Block> {
    stmts.iter().filter_map(|stmt| match stmt {
        Stmt::Defer(block) => Some(block),
        _ => None,
    })
}

fn first_test_operand(mut input: &Expr) -> &Expr {
    while let ExprKind::Binary(BinOp::And | BinOp::Or, first, _) | ExprKind::Is(first, ..) = &input.kind {
        input = first;
    }
    input
}

fn cleanup_steps<'b>(
    scopes: impl IntoIterator<Item = &'b [Stmt]>,
) -> impl Iterator<Item = (&'b Block, Option<&'b Block>)> {
    // Backward order visits outer scopes first and defers in registration order.
    // The previous block in this walk is the next to execute during cleanup.
    scopes.into_iter().flat_map(defers).scan(None, |successor, block| Some((block, successor.replace(block))))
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

pub(super) fn normal(e: &Expr) -> bool {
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
