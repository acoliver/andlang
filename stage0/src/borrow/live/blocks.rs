//! Backward liveness for block bodies and block-local cleanup.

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
    ArmResult { block: &'b Block, result: Vec<ResultPart<'b>> },
    Fallthrough { block: Option<&'b Block>, result: Vec<ResultPart<'b>> },
}

struct ForwardedResult<'b> {
    scopes: Vec<&'b [Stmt]>,
    prefixes: Vec<SequencePrefix<'b>>,
    result: Vec<ResultPart<'b>>,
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

enum JumpResult<'b> {
    Parts(Vec<ResultPart<'b>>),
    Forwarded(ForwardedResult<'b>),
    Conditional { exit: ConditionalExit<'b>, cond: &'b Expr, arms: Box<[CleanupArm<'b>; 2]> },
}

struct CleanupPath<'b> {
    scopes: Vec<&'b [Stmt]>,
    result: JumpResult<'b>,
    jump: CleanupJump,
}

impl Analyzer<'_> {
    pub(super) fn scan_live_block(&mut self, body: &Block, live: &mut LiveSet) {
        if let Some(path) = self.cleanup_path(body, None) {
            self.scan_cleanup_path(path, 0, live);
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
                self.scan_borrowed_sequence(sequence, live);
                return;
            }
            if let Some(plan) = self.forwarded_result(body, &[]) {
                self.scan_forwarded_result(plan, live);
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
        self.scan_statements(&body.stmts, skip_defers, live);
    }

    fn forwarded_result<'b>(
        &self,
        mut body: &'b Block,
        inherited: &[&'b [Stmt]],
    ) -> Option<ForwardedResult<'b>> {
        let mut scopes = inherited.to_vec();
        let mut prefixes = Vec::new();
        let result = loop {
            let tail = body.tail.as_deref()?;
            if !self.scoped(tail.ty) {
                return None;
            }
            let stmts = body.stmts.as_slice();
            prefixes.push(SequencePrefix { stmts, exits: self.statement_exits(stmts, &scopes)? });
            scopes.push(stmts);
            if let ExprKind::Block(nested) = &tail.kind {
                body = nested;
            } else {
                if !normal(tail) || !scopes.iter().any(|stmts| defers(stmts).next().is_some()) {
                    return None;
                }
                break self.cleanup_result(Some(tail))?;
            }
        };
        Some(ForwardedResult { scopes, prefixes, result })
    }

    fn scan_forwarded_result(&mut self, plan: ForwardedResult<'_>, live: &mut LiveSet) {
        self.scan_result_and_cleanup(plan.result, plan.scopes, live);
        for prefix in plan.prefixes.into_iter().rev() {
            self.scan_exit_sequence(prefix.stmts, prefix.exits, live);
        }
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
        self.scan_cleanup_edges(&exit, cond, then_arm, else_arm, &[], live);
        self.scan_statements(exit.prefix, true, live);
        Some(())
    }

    fn scan_cleanup_edges(
        &mut self,
        exit: &ConditionalExit<'_>,
        cond: &Expr,
        then_arm: CleanupArm<'_>,
        else_arm: CleanupArm<'_>,
        inherited: &[&[Stmt]],
        live: &mut LiveSet,
    ) {
        let mut then_live = live.clone();
        self.scan_cleanup_arm(then_arm, exit, inherited, &mut then_live);
        if !self.reported {
            self.scan_cleanup_arm(else_arm, exit, inherited, live);
        }
        if !self.reported {
            live.extend(then_live);
            self.scan_live_result(cond, live);
        }
    }

    fn scan_statement_exits(&mut self, body: &Block, live: &mut LiveSet) -> Option<()> {
        let (stmts, terminal) = self.statement_end(body);
        defers(stmts).next()?;
        let exits = self.statement_exits(stmts, &[])?;
        let ordinary_end = matches!(terminal, StatementEnd::Result { jump: None, .. });
        if exits.len() < if ordinary_end { 2 } else { 1 } {
            return None;
        }
        match terminal {
            StatementEnd::Conditional(exit) => self.scan_statement_exit(exit, live),
            StatementEnd::BorrowedTail(tail) => self.scan_borrowed_tail(stmts, tail, live)?,
            StatementEnd::Nested(path) => self.scan_cleanup_path(path, 1, live),
            StatementEnd::Result { jump, operand } => {
                if let Some(jump) = jump {
                    let result = self.jump_result(operand, &[stmts])?;
                    self.seed_cleanup_jump(jump, live);
                    self.scan_jump_result(result, &[stmts], live);
                } else {
                    if !operand.is_none_or(normal) {
                        return None;
                    }
                    let result = self.cleanup_result(operand)?;
                    self.scan_result_and_cleanup(result, [stmts], live);
                }
            }
        }
        self.scan_exit_sequence(stmts, exits, live);
        Some(())
    }

    fn scan_borrowed_tail(&mut self, prefix: &[Stmt], tail: &Expr, live: &mut LiveSet) -> Option<()> {
        let ExprKind::If(cond, then, otherwise) = &tail.kind else { return None };
        if !normal(cond) {
            return None;
        }
        let exit = ConditionalExit { prefix, test: tail, suffix: &[], tail: None, returns_arm: true };
        let then_arm = self.cleanup_arm(&exit, Some(then), &[])?;
        let else_arm = self.cleanup_arm(&exit, otherwise.as_ref(), &[])?;
        self.scan_cleanup_edges(&exit, cond, then_arm, else_arm, &[], live);
        Some(())
    }

    fn scan_exit_sequence(&mut self, stmts: &[Stmt], exits: Vec<StatementExit<'_>>, live: &mut LiveSet) {
        let mut end = stmts.len();
        for exit in exits.into_iter().rev() {
            self.scan_statements(&stmts[exit.index + 1..end], true, live);
            if self.reported {
                return;
            }
            end = exit.index;
            self.scan_statement_exit(exit, live);
        }
        self.scan_statements(&stmts[..end], true, live);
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

    fn scan_statement_exit(&mut self, exit: StatementExit<'_>, live: &mut LiveSet) {
        let mut then_live = live.clone();
        self.scan_statement_arm(exit.then_arm, &mut then_live);
        if !self.reported {
            self.scan_statement_arm(exit.else_arm, live);
        }
        if !self.reported {
            live.extend(then_live);
            self.scan_live_result(exit.cond, live);
        }
    }

    fn scan_statement_arm(&mut self, arm: CleanupArm<'_>, live: &mut LiveSet) {
        // Fallthrough already inherits the later registrations and cleanup.
        match arm {
            CleanupArm::Jump(arm) => self.scan_jump_arm(arm, live),
            CleanupArm::Mixed(arm, _) => self.scan_mixed_plan(*arm, live),
            CleanupArm::Fallthrough { block: Some(block), .. } => self.scan_live_block(block, live),
            _ => {}
        }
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
        if exits.is_empty() && wrappers.is_empty() {
            return None;
        }
        let exit = ConditionalExit { prefix, test: tail, suffix: &[], tail: None, returns_arm: true };
        let then_arm = self.cleanup_arm(&exit, Some(then), &scopes)?;
        let else_arm = self.cleanup_arm(&exit, Some(otherwise), &scopes)?;
        let terminal = StatementExit { index: prefix.len(), cond, then_arm, else_arm };
        Some(BorrowedSequence { scopes, wrappers, prefix, tail, terminal, exits })
    }

    fn scan_borrowed_sequence(&mut self, sequence: BorrowedSequence<'_>, live: &mut LiveSet) {
        let BorrowedSequence { scopes, wrappers, prefix, tail, terminal, exits } = sequence;
        let exit = ConditionalExit { prefix, test: tail, suffix: &[], tail: None, returns_arm: true };
        self.scan_cleanup_edges(&exit, terminal.cond, terminal.then_arm, terminal.else_arm, &scopes, live);
        self.scan_exit_sequence(prefix, exits, live);
        for wrapper in wrappers.into_iter().rev() {
            self.scan_exit_sequence(wrapper.stmts, wrapper.exits, live);
        }
    }

    fn scan_cleanup_arm(
        &mut self,
        arm: CleanupArm<'_>,
        exit: &ConditionalExit<'_>,
        inherited: &[&[Stmt]],
        live: &mut LiveSet,
    ) {
        let scopes = || inherited.iter().copied().chain(std::iter::once(exit.prefix));
        match arm {
            CleanupArm::Jump(arm) => self.scan_jump_arm(arm, live),
            CleanupArm::BorrowedSequence(sequence) => self.scan_borrowed_sequence(*sequence, live),
            CleanupArm::ForwardedResult(plan) => self.scan_forwarded_result(plan, live),
            CleanupArm::Mixed(arm, result) => {
                self.scan_result_and_cleanup(result, scopes().chain(std::iter::once(exit.suffix)), live);
                self.scan_statements(exit.suffix, true, live);
                if !self.reported {
                    self.scan_mixed_plan(*arm, live);
                }
            }
            CleanupArm::MixedResult(plan, result) => {
                self.scan_mixed_result(*plan, result, scopes(), live);
            }
            CleanupArm::ArmResult { block, result } => {
                // The arm's result is formed before either scope unwinds.
                self.scan_result_and_cleanup(
                    result,
                    scopes().chain(std::iter::once(block.stmts.as_slice())),
                    live,
                );
                self.scan_statements(&block.stmts, true, live);
            }
            CleanupArm::Fallthrough { block, result } => {
                // Only fallthrough forms the tail result and registers the later defers.
                self.scan_result_and_cleanup(result, scopes().chain(std::iter::once(exit.suffix)), live);
                self.scan_statements(exit.suffix, true, live);
                if !self.reported {
                    if let Some(block) = block {
                        self.scan_live_block(block, live);
                    }
                }
            }
        }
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

    fn scan_mixed_plan(&mut self, plan: MixedPlan<'_>, live: &mut LiveSet) {
        match plan {
            MixedPlan::Conditional(arm) => self.scan_mixed_arm(arm, live),
            MixedPlan::Sequence { block, exits, tail_exit } => {
                // Enclosing fallthrough cleanup is already in live. Each
                // jump replans cleanup using only the scopes it has reached.
                self.scan_defers(&block.stmts, live);
                if !self.reported {
                    if let Some(exit) = tail_exit {
                        self.scan_statement_exit(exit, live);
                    } else if let Some(tail) = &block.tail {
                        self.scan_live_result(tail, live);
                    }
                    self.scan_exit_sequence(&block.stmts, exits, live);
                }
            }
        }
    }

    fn scan_mixed_result<'b>(
        &mut self,
        plan: MixedPlan<'b>,
        result: Vec<ResultPart<'b>>,
        enclosing: impl Iterator<Item = &'b [Stmt]>,
        live: &mut LiveSet,
    ) {
        match plan {
            MixedPlan::Conditional(arm) => {
                let scopes = enclosing.chain(arm.prefixes.iter().copied()).chain(std::iter::once(arm.suffix));
                self.scan_result_and_cleanup(result, scopes, live);
                self.scan_statements(arm.suffix, true, live);
                self.scan_mixed_edges(arm, live);
            }
            MixedPlan::Sequence { block, exits, tail_exit: _ } => {
                self.scan_result_and_cleanup(
                    result,
                    enclosing.chain(std::iter::once(block.stmts.as_slice())),
                    live,
                );
                self.scan_exit_sequence(&block.stmts, exits, live);
            }
        }
    }

    fn scan_mixed_arm(&mut self, arm: MixedArm<'_>, live: &mut LiveSet) {
        // Only paths reaching the suffix register its defers. Jump leaves
        // replace this continuation with their own destination and cleanup.
        for prefix in &arm.prefixes {
            self.scan_defers(prefix, live);
        }
        self.scan_defers(arm.suffix, live);
        if !self.reported {
            if let Some(tail) = arm.tail {
                self.scan_live_result(tail, live);
            }
            self.scan_statements(arm.suffix, true, live);
        }
        self.scan_mixed_edges(arm, live);
    }

    fn scan_mixed_edges(&mut self, arm: MixedArm<'_>, live: &mut LiveSet) {
        if self.reported {
            return;
        }
        let mut then_live = live.clone();
        self.scan_mixed_branch(arm.then_arm, &mut then_live);
        if !self.reported {
            self.scan_mixed_branch(arm.else_arm, live);
        }
        if !self.reported {
            live.extend(then_live);
            self.scan_live_result(arm.cond, live);
            for prefix in arm.prefixes.into_iter().rev() {
                self.scan_statements(prefix, true, live);
            }
        }
    }

    fn scan_mixed_branch(&mut self, branch: MixedBranch<'_>, live: &mut LiveSet) {
        match branch {
            MixedBranch::Jump(jump) => self.scan_jump_arm(jump, live),
            MixedBranch::Mixed(arm) => self.scan_mixed_plan(*arm, live),
            MixedBranch::Fallthrough(Some(block)) => self.scan_live_block(block, live),
            MixedBranch::Fallthrough(None) => {}
        }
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

    fn scan_jump_arm(&mut self, arm: JumpArm<'_>, live: &mut LiveSet) {
        match arm {
            JumpArm::Direct { path, inherited } => self.scan_cleanup_path(path, inherited, live),
            JumpArm::Sequence(sequence) => self.scan_jump_sequence(*sequence, live),
            JumpArm::Conditional(branch) => {
                let mut then_live = LiveSet::new();
                self.scan_jump_arm(branch.then_arm, &mut then_live);
                if !self.reported {
                    self.scan_jump_arm(branch.else_arm, live);
                }
                if !self.reported {
                    live.extend(then_live);
                    self.scan_live_result(branch.cond, live);
                    for prefix in branch.prefixes.into_iter().rev() {
                        self.scan_statements(prefix, true, live);
                    }
                }
            }
        }
    }

    fn scan_jump_sequence(&mut self, sequence: JumpSequence<'_>, live: &mut LiveSet) {
        let JumpSequence { terminal, prefix, wrappers, exits } = sequence;
        self.scan_jump_arm(terminal, live);
        self.scan_exit_sequence(prefix, exits, live);
        for prefix in wrappers.into_iter().rev() {
            self.scan_statements(prefix, true, live);
        }
    }

    fn scan_cleanup_path(&mut self, path: CleanupPath<'_>, outer_scopes: usize, live: &mut LiveSet) {
        self.seed_cleanup_jump(path.jump, live);
        // A jump unwinds inner scopes before outer ones. Backward transfer
        // reaches the outer cleanup first, then the operand and prefixes.
        self.scan_jump_result(path.result, &path.scopes, live);
        for stmts in path.scopes.into_iter().skip(outer_scopes).rev() {
            self.scan_statements(stmts, true, live);
        }
    }

    fn scan_jump_result(&mut self, result: JumpResult<'_>, scopes: &[&[Stmt]], live: &mut LiveSet) {
        match result {
            JumpResult::Parts(parts) => self.scan_result_and_cleanup(parts, scopes.iter().copied(), live),
            JumpResult::Forwarded(plan) => self.scan_forwarded_result(plan, live),
            JumpResult::Conditional { exit, cond, arms } => {
                let [then_arm, else_arm] = *arms;
                self.scan_cleanup_edges(&exit, cond, then_arm, else_arm, scopes, live);
            }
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
        let captured = |i, owner| LiveUse::CleanupResult { slot: slot + i, owner };
        // The complete result is live during cleanup. Each fresh borrow
        // stops contributing when we cross its own capture in the operand.
        live.extend(result.iter().enumerate().filter_map(|(i, part)| match part {
            ResultPart::Captured { owner, .. } => Some(captured(i, *owner)),
            ResultPart::Stable(id, _) => Some(LiveUse::Local(*id)),
            ResultPart::Plain(_) => None,
        }));
        for stmts in scopes {
            self.scan_defers(stmts, live);
        }
        for (i, part) in result.into_iter().enumerate().rev() {
            if self.reported {
                break;
            }
            match part {
                ResultPart::Captured { owner, place, value, source } => {
                    self.scan_captured_value(captured(i, owner), &place, value, source, live);
                }
                ResultPart::Plain(value) | ResultPart::Stable(_, value) => self.scan_live_result(value, live),
            }
        }
        self.capture_slots = slot;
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
        Some(CleanupPath { scopes, result, jump })
    }

    fn jump_result<'b>(&self, operand: Option<&'b Expr>, scopes: &[&'b [Stmt]]) -> Option<JumpResult<'b>> {
        match operand {
            Some(Expr { kind: ExprKind::Block(block), ty, .. }) if self.scoped(*ty) => {
                Some(JumpResult::Forwarded(self.forwarded_result(block, scopes)?))
            }
            Some(value) if self.scoped(value.ty) && matches!(value.kind, ExprKind::If(..)) => {
                self.conditional_jump_result(value, scopes)
            }
            _ if operand.is_none_or(normal) => self.cleanup_result(operand).map(JumpResult::Parts),
            _ => None,
        }
    }

    fn conditional_jump_result<'b>(&self, value: &'b Expr, scopes: &[&'b [Stmt]]) -> Option<JumpResult<'b>> {
        let ExprKind::If(cond, then, Some(otherwise)) = &value.kind else { return None };
        if !normal(cond) {
            return None;
        }
        let exit = ConditionalExit { prefix: &[], test: value, suffix: &[], tail: None, returns_arm: true };
        let then_arm = self.cleanup_arm(&exit, Some(then), scopes)?;
        let else_arm = self.cleanup_arm(&exit, Some(otherwise), scopes)?;
        Some(JumpResult::Conditional { exit, cond, arms: Box::new([then_arm, else_arm]) })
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
