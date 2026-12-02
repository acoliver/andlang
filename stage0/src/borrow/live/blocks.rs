//! Backward liveness for block bodies and block-local cleanup.

mod cleanup;
mod results;

use super::*;
use cleanup::{first_entry_input, first_reference_index};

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
    result: Box<JumpResult<'b>>,
    tail: Option<&'b Expr>,
}

struct BorrowedSequence<'b> {
    scopes: Vec<&'b [Stmt]>,
    wrappers: Vec<SequencePrefix<'b>>,
    prefix: &'b [Stmt],
    tail: &'b Expr,
    terminal: ConditionalStatement<'b>,
    exits: Vec<StatementExit<'b>>,
}

struct SequencePrefix<'b> {
    stmts: &'b [Stmt],
    exits: Vec<StatementExit<'b>>,
}

enum MixedPlan<'b> {
    Conditional(Box<MixedArm<'b>>),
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
    input: Option<&'b Expr>,
    kind: StatementExitKind<'b>,
}

enum StatementExitKind<'b> {
    Conditional(Box<ConditionalStatement<'b>>),
    Structured(Box<JumpResult<'b>>),
    Initialize(LocalId, Box<JumpResult<'b>>),
    Assign(Box<results::AssignmentExit<'b>>),
    Reference(Box<results::ReferenceExit<'b>>),
}

struct ConditionalStatement<'b> {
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

    fn forwarded_result<'b>(&self, body: &'b Block, inherited: &[&'b [Stmt]]) -> Option<ForwardedResult<'b>> {
        self.forwarded_result_plan(body, inherited, true)
    }

    fn forwarded_result_plan<'b>(
        &self,
        mut body: &'b Block,
        inherited: &[&'b [Stmt]],
        require_active_defer: bool,
    ) -> Option<ForwardedResult<'b>> {
        let mut scopes = inherited.to_vec();
        let mut prefixes = Vec::new();
        let (result, tail) = loop {
            let (stmts, tail) = if let Some((prefix, end)) = block_end(body).filter(|(_, end)| {
                body.tail.is_some()
                    || cleanup_jump(end).is_some()
                    || (matches!(end.kind, ExprKind::If(..) | ExprKind::Match { .. } | ExprKind::Block(_))
                        && !self.scoped(end.ty)
                        && !normal(end))
            }) {
                (prefix, Some(end))
            } else {
                // There is no result to carry; the prefix still owns its
                // exit edges and any cleanup registered on fallthrough.
                (body.stmts.as_slice(), None)
            };
            prefixes.push(SequencePrefix { stmts, exits: self.statement_exits(stmts, &scopes)? });
            scopes.push(stmts);
            if let Some(ExprKind::Block(nested)) = tail.map(|tail| &tail.kind) {
                body = nested;
                continue;
            }
            if require_active_defer && !scopes.iter().any(|stmts| defers(stmts).next().is_some()) {
                return None;
            }
            let Some(tail) = tail else {
                break (Box::new(JumpResult::Parts(Vec::new())), None);
            };
            let result = if cleanup_jump(tail).is_some() {
                // The forwarded prefixes lower their own statements. The
                // terminal jump uses those scopes only for cleanup.
                JumpResult::Exit(Box::new(self.terminal_jump(tail, &scopes, scopes.len())?))
            } else if matches!(tail.kind, ExprKind::Match { .. })
                || (matches!(tail.kind, ExprKind::If(..)) && (self.scoped(tail.ty) || !normal(tail)))
            {
                self.jump_result(Some(tail), &scopes)?
            } else if normal(tail) {
                JumpResult::Parts(self.cleanup_result(Some(tail))?)
            } else {
                return None;
            };
            break (Box::new(result), Some(tail));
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
                    | CleanupArm::ForwardedResult(_)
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
            if let Some(exit) = self.statement_exit(prefix, end, true, &[]) {
                return (prefix, StatementEnd::Conditional(exit));
            }
            if body.tail.is_some() && self.scoped(end.ty) && matches!(end.kind, ExprKind::If(..)) {
                return (prefix, StatementEnd::BorrowedTail(end));
            }
            // A discarded non-borrowed value can share tail lowering: it adds
            // no result borrow to the cleanup edges.
            if body.tail.is_none()
                && matches!(end.kind, ExprKind::Match { .. } | ExprKind::Block(_))
                && !self.scoped(end.ty)
                && !normal(end)
            {
                return (prefix, StatementEnd::Result { jump: None, operand: Some(end) });
            }
        }
        (&body.stmts, StatementEnd::Result { jump: None, operand: body.tail.as_deref() })
    }

    fn nonterminal_statement_exit<'b>(
        &self,
        prefix: &'b [Stmt],
        test: &'b Expr,
        inherited: &[&'b [Stmt]],
    ) -> Option<StatementExit<'b>> {
        match &test.kind {
            ExprKind::Match { .. } | ExprKind::Block(_) => {
                self.structured_statement_exit(prefix, test, inherited)
            }
            ExprKind::If(..) => self
                .statement_exit(prefix, test, false, inherited)
                .or_else(|| self.structured_statement_exit(prefix, test, inherited)),
            _ => None,
        }
    }

    fn structured_statement_exit<'b>(
        &self,
        prefix: &'b [Stmt],
        test: &'b Expr,
        inherited: &[&'b [Stmt]],
    ) -> Option<StatementExit<'b>> {
        if self.scoped(test.ty) {
            return None;
        }
        let scopes: Vec<_> = inherited.iter().copied().chain([prefix]).collect();
        let plan = self.structured_statement_result(test, &scopes)?;
        Some(StatementExit {
            index: prefix.len(),
            input: results::result_input(&plan, None),
            kind: StatementExitKind::Structured(Box::new(plan)),
        })
    }

    fn statement_exit<'b>(
        &self,
        prefix: &'b [Stmt],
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
        Some(StatementExit {
            index: prefix.len(),
            input: Some(cond),
            kind: StatementExitKind::Conditional(Box::new(ConditionalStatement { cond, then_arm, else_arm })),
        })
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
        let exiting_match_tail = exit.returns_arm
            && tail.is_some_and(|tail| matches!(tail.kind, ExprKind::Match { .. }) && !normal(tail));
        let exiting_block_tail = exit.returns_arm
            && tail.is_some_and(|tail| matches!(tail.kind, ExprKind::Block(_)) && !normal(tail))
            && !falls_through(&block.stmts, None);
        if exiting_match_tail
            || exiting_block_tail
            || (scoped && matches!(tail.map(|e| &e.kind), Some(ExprKind::Block(_) | ExprKind::Match { .. })))
        {
            // A forwarded borrow or an exiting match can affect later defer
            // registrations even when no cleanup is active in the branch.
            let require_active_defer = !scoped && !exiting_match_tail;
            if let Some(plan) = self.forwarded_result_plan(block, &scopes, require_active_defer) {
                return Some(CleanupArm::ForwardedResult(plan));
            }
        }
        if !falls_through(&block.stmts, tail) {
            if let Some(sequence) = self.borrowed_sequence(block, &scopes) {
                return Some(CleanupArm::BorrowedSequence(Box::new(sequence)));
            }
            let Some(plan) = self.mixed_plan(block, &scopes) else {
                // A borrowed tail stays live while this branch unwinds its
                // defers; its earlier exits carry no fallthrough result.
                if scoped && tail.is_some_and(normal) {
                    return self.forwarded_result(block, &scopes).map(CleanupArm::ForwardedResult);
                }

                // A statement exit can bypass later registration even when
                // the branch has no active cleanup.
                if exit.returns_arm
                    && !scoped
                    && tail.is_none_or(|tail| {
                        normal(tail) || matches!(tail.kind, ExprKind::Block(_) | ExprKind::If(..))
                    })
                {
                    return self
                        .forwarded_result_plan(block, &scopes, false)
                        .map(CleanupArm::ForwardedResult);
                }
                return None;
            };
            let plan = Box::new(plan);
            if scoped {
                let tail = match plan.as_ref() {
                    MixedPlan::Conditional(arm) => arm.tail?,
                    MixedPlan::Sequence { block, .. } => block.tail.as_deref()?,
                };
                return Some(CleanupArm::MixedResult(plan, self.cleanup_result(Some(tail))?));
            }
            return Some(CleanupArm::Mixed(plan, self.cleanup_result(exit.tail)?));
        }
        if scoped && matches!(tail.map(|e| &e.kind), Some(ExprKind::If(..) | ExprKind::Match { .. })) {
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
        let terminal = ConditionalStatement { cond, then_arm, else_arm };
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
            return Some(MixedPlan::Conditional(Box::new(arm)));
        }
        let tail_exit = match block.tail.as_deref() {
            Some(tail) if !normal(tail) => {
                if self.scoped(block.ty) {
                    return None;
                }
                Some(self.nonterminal_statement_exit(&block.stmts, tail, inherited)?)
            }
            _ => None,
        };
        let exits = self.statement_exits(&block.stmts, inherited)?;
        let has_structured_exit = exits
            .iter()
            .chain(tail_exit.iter())
            .any(|exit| !matches!(exit.kind, StatementExitKind::Conditional(_)));
        (has_structured_exit || exits.len() + usize::from(tail_exit.is_some()) > 1)
            .then_some(MixedPlan::Sequence { block, exits, tail_exit })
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
                // Propagate entry evidence through unconditional scopes, not cleanup.
                let mut operand = path.operand;
                for stmts in path.scopes.into_iter().rev() {
                    self.scan_statements(stmts, true, operand, live);
                    operand = first_entry_input(stmts.iter(), || operand);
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

    fn scan_statements(
        &mut self,
        stmts: &[Stmt],
        skip_defers: bool,
        tail: Option<&Expr>,
        live: &mut LiveSet,
    ) {
        let use_depth = self.pending_view_uses.len();
        let mut uses = Vec::new();
        if self.report {
            if let Some(tail) = tail {
                self.collect_entry_input_uses(tail, &mut uses);
                self.record_prefix_uses(&mut uses);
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
            if matches!(stmt, Stmt::Let(_, None)) {
                // Nothing is evaluated here, but the declaration still kills its local.
                self.scan_live_stmt(stmt, live);
                continue;
            }
            let (expr, target) = if self.report { self.statement_use_inputs(stmt) } else { (None, None) };
            let preserves_witness = match (stmt, expr, target) {
                (_, Some(value), Some(place)) => {
                    let inputs = std::iter::once(value).chain(place_indices(place));
                    self.collect_ordered_input_uses(inputs, &mut uses)
                }
                (_, Some(expr), None) => self.collect_entry_input_uses(expr, &mut uses),
                (Stmt::LetRef(_, place), _, _) if self.report => {
                    if let Some(index) = first_reference_index(place) {
                        self.collect_entry_input_uses(index, &mut uses);
                    }
                    false
                }
                _ => false,
            };
            if !preserves_witness {
                // Discard this block's continuation evidence, not the prefix just collected.
                self.pending_view_uses.truncate(use_depth);
            }
            self.scan_live_stmt(stmt, live);
            self.record_prefix_uses(&mut uses);
        }
        self.pending_view_uses.truncate(use_depth);
    }

    fn statement_use_inputs<'b>(&self, stmt: &'b Stmt) -> (Option<&'b Expr>, Option<&'b Place>) {
        match stmt {
            Stmt::Expr(expr) | Stmt::Let(_, Some(expr)) => (Some(expr), None),
            Stmt::Assign(place, value) | Stmt::CompoundAssign(place, _, value, _)
                if self.storage_root(place, false).is_some() =>
            {
                (Some(value), Some(place))
            }
            _ => (None, None),
        }
    }

    fn record_prefix_uses(&mut self, prefix: &mut Vec<(LiveSet, Span)>) {
        for (reads, span) in prefix.drain(..).rev() {
            self.record_statement_uses(reads, span);
        }
    }

    fn element_input_uses(&self, place: &Place, source: Option<Span>) -> Vec<(LiveSet, Span)> {
        let mut uses = Vec::new();
        let indices_finish = self.collect_ordered_input_uses(place_indices(place), &mut uses);
        if self.storage_root(place, false).is_none() {
            uses.clear();
        }
        // Earlier inline index reads remain valid even if the source is never formed.
        if !indices_finish {
            return uses;
        }
        if let Some(span) = source {
            let reads = self.element_source_reads(place).map(LiveUse::Local).collect();
            uses.push((reads, span));
        }
        uses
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

    fn retained_result_local(&self, value: &Expr) -> Option<LocalId> {
        if let Some(id) = self.retained_view_local(value) {
            return Some(id);
        }
        let place = place_of(value)?;
        let (Root::Local(id), [Proj::Field(field)]) = (place.root, place.path.as_slice()) else {
            return None;
        };
        let local = &self.f.locals[id];
        let Ty::Struct(record) = local.ty else { return None };
        if self.alias[id] || local.kind != LocalKind::Const || !self.p.is_copy(local.ty) {
            return None;
        }
        // Aggregate origins are not field-sensitive. Reuse them only when
        // this field is the sole source of non-static borrows.
        let fields = &self.p.structs[record as usize].fields;
        let mut borrowed = fields.iter().enumerate().filter(|(_, f)| !f.static_ref && self.scoped(f.ty));
        (borrowed.next().is_some_and(|(i, _)| i == *field as usize) && borrowed.next().is_none())
            .then_some(id)
    }

    fn collect_result_parts<'b>(&self, value: &'b Expr, parts: &mut Vec<ResultPart<'b>>) -> Option<()> {
        if !self.scoped(value.ty) || matches!(value.kind, ExprKind::Str(_) | ExprKind::FnRef(_)) {
            parts.push(ResultPart::Plain(value));
        } else if let Some(id) = self.retained_result_local(value).filter(|_| !matches!(value.ty, Ty::Fn(_)))
        {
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

pub(super) fn witness_falls_through(expr: &Expr) -> bool {
    // A nested loop can prevent the successor read even without an explicit jump.
    falls_through_expr(expr, false)
}

fn place_indices(place: &Place) -> impl Iterator<Item = &Expr> {
    place.path.iter().filter_map(|projection| match projection {
        Proj::Index(index, _) => Some(index.as_ref()),
        _ => None,
    })
}

fn cleanup_steps<'b>(
    scopes: impl IntoIterator<Item = &'b [Stmt]>,
) -> impl Iterator<Item = (&'b Block, Option<&'b Block>)> {
    // Backward order visits outer scopes first and defers in registration order.
    scopes.into_iter().flat_map(defers).scan(None, |successor, block| {
        let next = *successor;
        // Empty defers cannot bypass a read or supply one. Keep visiting
        // them, but don't let them hide the next nonempty cleanup body.
        if !(block.stmts.is_empty() && block.tail.is_none()) {
            *successor = Some(block);
        }
        Some((block, next))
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

pub(super) fn normal(e: &Expr) -> bool {
    falls_through_expr(e, true)
}

fn falls_through_expr(e: &Expr, allow_loops: bool) -> bool {
    if !allow_loops
        && matches!(
            e.kind,
            ExprKind::Loop(..) | ExprKind::While(..) | ExprKind::For { .. } | ExprKind::ForEach { .. }
        )
    {
        return false;
    }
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
    e.for_each_child(&mut |child| ok = ok && falls_through_expr(child, allow_loops));
    ok
}
