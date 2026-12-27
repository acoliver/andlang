//! Acyclic ownership CFG for jump operands. Loop destinations enter as
//! precomputed continuation facts; this graph does not solve loop fixed points.

use super::*;

type Node = usize;

enum Op<'b> {
    Join,
    Eval(&'b Expr),
    Block(&'b Block),
    Cleanup(&'b Block, Option<&'b Block>),
    Bind(&'b crate::ir::Pat),
    Initialize(LocalId),
    Assign(&'b Place, Span, LiveSet),
    BindReference(LocalId, &'b Place),
    Statements(&'b [Stmt], Option<&'b Expr>),
    StatementSuffix(&'b [Stmt], usize, Option<&'b Expr>),
    Destination(CleanupJump),
    JumpCleanup(CleanupJump, LiveSet),
    ResultUse(LiveSet),
    Capture(ResultPart<'b>, usize),
    Continuation,
}

struct Instruction<'b> {
    op: Op<'b>,
    successors: Vec<Node>,
    registered: Vec<&'b [Stmt]>,
}

struct Cfg<'b> {
    nodes: Vec<Instruction<'b>>,
    registered: Vec<&'b [Stmt]>,
    next_capture: usize,
}

impl<'b> Cfg<'b> {
    fn node(&mut self, op: Op<'b>, successors: impl IntoIterator<Item = Node>) -> Node {
        let id = self.nodes.len();
        // Explicit jump edges already lower their local cleanup. Opaque
        // scans need the registrations in case they discover their own jump.
        let registered = match op {
            Op::Eval(_) | Op::Block(_) | Op::Statements(..) | Op::StatementSuffix(..) | Op::Capture(..) => {
                self.registered.clone()
            }
            _ => Vec::new(),
        };
        self.nodes.push(Instruction { op, successors: successors.into_iter().collect(), registered });
        id
    }

    fn reserve_captures(&mut self, parts: &[ResultPart<'b>]) -> (usize, LiveSet) {
        let slot = self.next_capture;
        self.next_capture += parts.len();
        let uses = parts.iter().enumerate().filter_map(|(i, part)| part.cleanup_use(slot + i)).collect();
        (slot, uses)
    }

    fn result(&mut self, parts: Vec<ResultPart<'b>>, scopes: &[&'b [Stmt]], dest: Node) -> Node {
        let (slot, uses) = self.reserve_captures(&parts);
        let mut next = self.result_destination(dest, uses);
        // Forward flow: evaluate the operand, then unwind inner scopes
        // first and run each scope's defers in reverse registration order.
        next = self.cleanup(scopes.iter().copied(), next);
        self.capture_parts(parts, slot, next)
    }

    fn result_destination(&mut self, mut dest: Node, mut uses: LiveSet) -> Node {
        // Leading aggregate members also survive crossed cleanup. Gather
        // them before scanning the destination instead of after its defers.
        let successor = dest;
        while matches!(self.nodes[dest].op, Op::ResultUse(_)) {
            dest = self.nodes[dest].successors[0];
        }
        if let Op::Destination(jump) = self.nodes[dest].op {
            let mut leading = successor;
            while let Op::ResultUse(captures) = &self.nodes[leading].op {
                uses.extend(captures);
                leading = self.nodes[leading].successors[0];
            }
            self.node(Op::JumpCleanup(jump, uses), [])
        } else {
            self.node(Op::ResultUse(uses), [successor])
        }
    }

    fn capture_parts(&mut self, parts: Vec<ResultPart<'b>>, slot: usize, mut next: Node) -> Node {
        for (i, part) in parts.into_iter().enumerate().rev() {
            next = match part {
                ResultPart::Discard(plan) => self.lower_result(*plan, &[], next),
                ResultPart::ConditionalExit { cond, jump, exits_on_true } => {
                    let exit = self.jump(*jump);
                    let successors = if exits_on_true { [exit, next] } else { [next, exit] };
                    self.node(Op::Eval(cond), successors)
                }
                ResultPart::ExitingPrefix(prefix, tail) => {
                    self.prefix_with_tail(prefix.stmts, prefix.exits, next, Some(tail))
                }
                part => self.node(Op::Capture(part, slot + i), [next]),
            };
        }
        next
    }

    fn cleanup(&mut self, scopes: impl IntoIterator<Item = &'b [Stmt]>, mut next: Node) -> Node {
        for (block, successor) in cleanup_steps(scopes) {
            next = self.node(Op::Cleanup(block, successor), [next]);
        }
        next
    }

    fn scoped_statement_exit(&mut self, stmts: &'b [Stmt], exit: StatementExit<'b>, next: Node) -> Node {
        self.with_registered(&stmts[..exit.index], |cfg| cfg.statement_exit(exit, next))
    }

    fn with_registered<T>(&mut self, stmts: &'b [Stmt], lower: impl FnOnce(&mut Self) -> T) -> T {
        if defers(stmts).next().is_none() {
            return lower(self);
        }
        self.registered.push(stmts);
        let result = lower(self);
        self.registered.pop();
        result
    }

    fn statement_exit(&mut self, exit: StatementExit<'b>, next: Node) -> Node {
        match exit.kind {
            StatementExitKind::Conditional(arm) => {
                let then_node = self.statement_arm(arm.then_arm, next);
                let else_node = self.statement_arm(arm.else_arm, next);
                self.node(Op::Eval(arm.cond), [then_node, else_node])
            }
            // The planner has already attached enclosing scopes to the jump
            // arms. Fallthrough only cleans up the statement's local scopes.
            StatementExitKind::Structured(plan) => self.lower_result(*plan, &[], next),
            StatementExitKind::Initialize(id, plan) => {
                let bind = self.node(Op::Initialize(id), [next]);
                self.lower_result(*plan, &[], bind)
            }
            StatementExitKind::Assign(plan) => self.assignment(*plan, next, &[], &LiveSet::new()),
            StatementExitKind::Reference(plan) => {
                let bind = self.node(Op::BindReference(plan.id, plan.place), [next]);
                self.index_inputs(plan.indices, bind)
            }
        }
    }

    fn assignment(
        &mut self,
        plan: AssignmentExit<'b>,
        next: Node,
        scopes: &[&'b [Stmt]],
        inherited_uses: &LiveSet,
    ) -> Node {
        match plan.value {
            AssignmentValue::Match(scrutinee, leading, arms) => {
                let (slot, mut uses) = self.reserve_captures(&leading);
                uses.extend(inherited_uses);
                let entry = self.match_assignment(scrutinee, arms, next, scopes, &uses);
                self.capture_parts(leading, slot, entry)
            }
            AssignmentValue::Branch(branch) => {
                self.assignment_store_branch(*branch, next, scopes, inherited_uses)
            }
            AssignmentValue::Forwarded { scopes: local, prefixes, input, result } => {
                let scopes: Vec<_> = scopes.iter().copied().chain(local).collect();
                let entry = self.with_forwarded_registrations(&prefixes, |cfg| {
                    cfg.assignment(*result, next, &scopes, inherited_uses)
                });
                self.forwarded_prefixes(prefixes, entry, input)
            }
            _ => self.single_assignment(plan, next, scopes, inherited_uses),
        }
    }

    fn match_assignment(
        &mut self,
        scrutinee: &'b Expr,
        arms: Vec<AssignmentMatchArm<'b>>,
        dest: Node,
        scopes: &[&'b [Stmt]],
        inherited_uses: &LiveSet,
    ) -> Node {
        let mut later = self.node(Op::Join, []);
        for AssignmentMatchArm { arm, guard_plan, transfer } in arms.into_iter().rev() {
            let body = self.assignment_transfer(transfer, dest, scopes, inherited_uses);
            let next = match (arm.guard.as_ref(), guard_plan) {
                (Some(guard), Some(plan)) => self.guard(guard, plan, body, later),
                _ => body,
            };
            let matched = self.node(Op::Bind(&arm.pat), [next]);
            later = self.node(Op::Join, [matched, later]);
        }
        self.node(Op::Eval(scrutinee), [later])
    }

    fn assignment_transfer(
        &mut self,
        transfer: AssignmentMatchTransfer<'b>,
        dest: Node,
        scopes: &[&'b [Stmt]],
        inherited_uses: &LiveSet,
    ) -> Node {
        match transfer {
            AssignmentMatchTransfer::Exit(jump) => self.jump(*jump),
            AssignmentMatchTransfer::Store(plan) => self.assignment(plan, dest, scopes, inherited_uses),
        }
    }

    fn assignment_store_branch(
        &mut self,
        branch: AssignmentStoreBranch<'b>,
        dest: Node,
        scopes: &[&'b [Stmt]],
        inherited_uses: &LiveSet,
    ) -> Node {
        let AssignmentStoreBranch { cond, leading, prefixes, then_arm, else_arm } = branch;
        let input = leading_input(&leading, cond);
        let (slot, mut uses) = self.reserve_captures(&leading);
        uses.extend(inherited_uses);
        let entry = self.with_forwarded_registrations(&prefixes, |cfg| {
            let then_node = cfg.assignment_transfer(then_arm, dest, scopes, &uses);
            let else_node = cfg.assignment_transfer(else_arm, dest, scopes, &uses);
            let entry = cfg.node(Op::Eval(cond), [then_node, else_node]);
            cfg.capture_parts(leading, slot, entry)
        });
        self.forwarded_prefixes(prefixes, entry, input)
    }

    fn single_assignment(
        &mut self,
        plan: AssignmentExit<'b>,
        next: Node,
        scopes: &[&'b [Stmt]],
        inherited_uses: &LiveSet,
    ) -> Node {
        let (slot, mut uses) = match &plan.value {
            AssignmentValue::Retained(parts, _) => self.reserve_captures(parts),
            _ => (self.next_capture, LiveSet::new()),
        };
        uses.extend(inherited_uses);
        let store = if plan.reaches_store {
            self.node(Op::Assign(plan.place, plan.span, uses.clone()), [next])
        } else {
            self.node(Op::Join, [])
        };
        let target = self.index_inputs(plan.indices, store);
        match plan.value {
            AssignmentValue::Result(value) => self.lower_result(value, scopes, target),
            AssignmentValue::Retained(parts, CapturePrefix::None) => {
                self.capture_assignment(parts, slot, uses, scopes, target)
            }
            AssignmentValue::Retained(parts, CapturePrefix::Forwarded { scopes: local, prefixes, tail }) => {
                let scopes: Vec<_> = scopes.iter().copied().chain(local).collect();
                let entry = self.with_forwarded_registrations(&prefixes, |cfg| {
                    cfg.capture_assignment(parts, slot, uses, &scopes, target)
                });
                self.forwarded_prefixes(prefixes, entry, tail)
            }
            AssignmentValue::Retained(parts, CapturePrefix::Mixed(plan, local)) => {
                let scopes: Vec<_> = scopes.iter().copied().chain(local).collect();
                self.mixed_result_entry(*plan, &scopes, |cfg, scopes| {
                    cfg.capture_assignment(parts, slot, uses, scopes, target)
                })
            }
            AssignmentValue::Match(..) | AssignmentValue::Branch(_) | AssignmentValue::Forwarded { .. } => {
                unreachable!("branching assignments are lowered separately")
            }
        }
    }

    fn capture_assignment(
        &mut self,
        parts: Vec<ResultPart<'b>>,
        slot: usize,
        uses: LiveSet,
        scopes: &[&'b [Stmt]],
        target: Node,
    ) -> Node {
        // Only the store needs the value during target evaluation, but RHS
        // cleanup needs it even when an index later exits.
        let next = if scopes.is_empty() {
            target
        } else {
            let result = self.node(Op::ResultUse(uses), [target]);
            self.cleanup(scopes.iter().copied(), result)
        };
        self.capture_parts(parts, slot, next)
    }

    fn index_inputs(&mut self, indices: IndexedInputs<'b>, mut next: Node) -> Node {
        for (index, result) in indices.into_iter().rev() {
            next = match result {
                Some(result) => self.lower_result(result, &[], next),
                None => self.node(Op::Eval(index), [next]),
            };
        }
        next
    }

    fn prefix_with_tail(
        &mut self,
        stmts: &'b [Stmt],
        exits: Vec<StatementExit<'b>>,
        mut next: Node,
        mut tail: Option<&'b Expr>,
    ) -> Node {
        let mut end = stmts.len();
        for exit in exits.into_iter().rev() {
            next = self.node(Op::StatementSuffix(&stmts[..end], exit.index + 1, tail.take()), [next]);
            end = exit.index;
            tail = exit.input;
            next = self.scoped_statement_exit(stmts, exit, next);
        }
        self.node(Op::Statements(&stmts[..end], tail), [next])
    }

    fn statement_arm(&mut self, arm: CleanupArm<'b>, next: Node) -> Node {
        match arm {
            CleanupArm::Jump(jump) => self.jump(jump),
            CleanupArm::Mixed(plan, _) => self.mixed(*plan, next),
            CleanupArm::Fallthrough { block: Some(block), .. } => self.node(Op::Block(block), [next]),
            _ => next,
        }
    }

    fn forwarded(&mut self, plan: ForwardedResult<'b>, dest: Node) -> Node {
        let tail = forwarded_input(&plan);
        let next = self.with_forwarded_registrations(&plan.prefixes, |cfg| {
            cfg.lower_result(*plan.result, &plan.scopes, dest)
        });
        self.forwarded_prefixes(plan.prefixes, next, tail)
    }

    fn forwarded_prefixes(
        &mut self,
        prefixes: Vec<SequencePrefix<'b>>,
        mut next: Node,
        mut tail: Option<&'b Expr>,
    ) -> Node {
        // A flattened tail prefix runs after all preceding prefixes, but
        // its own statements must still see registrations one at a time.
        self.register_forwarded_prefixes(&prefixes);
        for prefix in prefixes.into_iter().rev() {
            if defers(prefix.stmts).next().is_some() {
                self.registered.pop();
            }
            next = self.prefix_with_tail(prefix.stmts, prefix.exits, next, tail);
            tail = first_entry_input(prefix.stmts.iter(), || tail);
        }
        next
    }

    fn with_forwarded_registrations(
        &mut self,
        prefixes: &[SequencePrefix<'b>],
        lower: impl FnOnce(&mut Self) -> Node,
    ) -> Node {
        let base = self.registered.len();
        self.register_forwarded_prefixes(prefixes);
        let entry = lower(self);
        self.registered.truncate(base);
        entry
    }

    fn register_forwarded_prefixes(&mut self, prefixes: &[SequencePrefix<'b>]) {
        self.registered.extend(
            prefixes.iter().map(|prefix| prefix.stmts).filter(|stmts| defers(stmts).next().is_some()),
        );
    }

    fn jump(&mut self, jump: JumpArm<'b>) -> Node {
        match jump {
            JumpArm::Direct { path, inherited } => {
                let dest = self.node(Op::Destination(path.jump), []);
                let input = result_input(&path.result, path.operand);
                let next = self.lower_result(path.result, &path.scopes, dest);
                self.prepend_scopes(path.scopes.into_iter().skip(inherited), next, input)
            }
            JumpArm::Conditional(branch) => {
                let then_node = self.jump(branch.then_arm);
                let else_node = self.jump(branch.else_arm);
                let next = self.node(Op::Eval(branch.cond), [then_node, else_node]);
                self.prepend_scopes(branch.prefixes.into_iter(), next, Some(branch.cond))
            }
            JumpArm::Sequence(seq) => {
                // The sequence owns the prefix; the terminal jump treats it as inherited.
                let input = jump_input(&seq.terminal);
                let entry_input = first_entry_input(seq.prefix.iter(), || input);
                let next = self.jump(seq.terminal);
                let next = self.prefix_with_tail(seq.prefix, seq.exits, next, input);
                self.prepend_scopes(seq.wrappers.into_iter(), next, entry_input)
            }
        }
    }

    fn prepend_scopes(
        &mut self,
        scopes: impl DoubleEndedIterator<Item = &'b [Stmt]>,
        mut next: Node,
        mut input: Option<&'b Expr>,
    ) -> Node {
        for stmts in scopes.rev() {
            next = self.node(Op::Statements(stmts, input), [next]);
            input = first_entry_input(stmts.iter(), || input);
        }
        next
    }

    fn lower_result(&mut self, result: JumpResult<'b>, scopes: &[&'b [Stmt]], dest: Node) -> Node {
        match result {
            JumpResult::Parts(parts) => self.result(parts, scopes, dest),
            JumpResult::Exit(jump) => self.jump(*jump),
            JumpResult::Forwarded(plan) => self.forwarded(plan, dest),
            JumpResult::Match { scrutinee, leading, arms } => {
                let (slot, dest) = self.retain_leading_members(&leading, dest);
                let entry = self.lower_match(scrutinee, arms, scopes, dest);
                self.capture_parts(leading, slot, entry)
            }
            JumpResult::Conditional { exit, cond, leading, arms } => {
                let (slot, dest) = self.retain_leading_members(&leading, dest);
                let entry = self.conditional_result(&exit, cond, *arms, scopes, dest);
                self.capture_parts(leading, slot, entry)
            }
            JumpResult::BorrowedSequence(plan) => self.borrowed_sequence(*plan, dest),
        }
    }

    fn retain_leading_members(&mut self, parts: &[ResultPart<'b>], dest: Node) -> (usize, Node) {
        let (slot, uses) = self.reserve_captures(parts);
        // Jump edges bypass the normal consumer and do not use these captures.
        let dest = if uses.is_empty() { dest } else { self.node(Op::ResultUse(uses), [dest]) };
        (slot, dest)
    }

    fn conditional_result(
        &mut self,
        exit: &ConditionalExit<'b>,
        cond: &'b Expr,
        [then_arm, else_arm]: [CleanupArm<'b>; 2],
        inherited: &[&'b [Stmt]],
        dest: Node,
    ) -> Node {
        let mut scopes = inherited.to_vec();
        scopes.push(exit.prefix);
        let then_node = self.result_arm(then_arm, &scopes, exit, dest);
        let else_node = self.result_arm(else_arm, &scopes, exit, dest);
        self.node(Op::Eval(cond), [then_node, else_node])
    }

    fn borrowed_sequence(&mut self, plan: BorrowedSequence<'b>, dest: Node) -> Node {
        let BorrowedSequence { scopes, wrappers, prefix, tail, terminal, exits } = plan;
        let exit = ConditionalExit { prefix, test: tail, suffix: &[], tail: None, returns_arm: true };
        let arms = [terminal.then_arm, terminal.else_arm];
        let entry = self.with_forwarded_registrations(&wrappers, |cfg| {
            let entry = cfg.with_registered(prefix, |cfg| {
                cfg.conditional_result(&exit, terminal.cond, arms, &scopes, dest)
            });
            cfg.prefix_with_tail(prefix, exits, entry, Some(terminal.cond))
        });
        let input = first_entry_input(prefix.iter(), || Some(terminal.cond));
        self.forwarded_prefixes(wrappers, entry, input)
    }

    fn result_arm(
        &mut self,
        arm: CleanupArm<'b>,
        scopes: &[&'b [Stmt]],
        exit: &ConditionalExit<'b>,
        dest: Node,
    ) -> Node {
        match arm {
            CleanupArm::Jump(jump) => self.jump(jump),
            CleanupArm::BorrowedSequence(plan) => self.borrowed_sequence(*plan, dest),
            CleanupArm::ForwardedResult(plan) => self.forwarded(plan, dest),
            CleanupArm::ConditionalResult { prefix, result } => {
                let scopes: Vec<_> = scopes.iter().copied().chain([prefix]).collect();
                let condition = result_input(&result, None);
                let next = self.lower_result(result, &scopes, dest);
                self.node(Op::Statements(prefix, condition), [next])
            }
            CleanupArm::ArmResult { block, result } => {
                self.result_suffix(result, scopes, &block.stmts, block.tail.as_deref(), dest)
            }
            CleanupArm::Fallthrough { block, result } => {
                let next = self.result_suffix(result, scopes, exit.suffix, exit.tail, dest);
                block.map_or(next, |block| self.node(Op::Block(block), [next]))
            }
            CleanupArm::Mixed(plan, result) => {
                let next = self.result_suffix(result, scopes, exit.suffix, exit.tail, dest);
                self.mixed(*plan, next)
            }
            CleanupArm::MixedResult(plan, result) => self.mixed_result(*plan, result, scopes, dest),
        }
    }

    fn result_suffix(
        &mut self,
        result: Vec<ResultPart<'b>>,
        scopes: &[&'b [Stmt]],
        suffix: &'b [Stmt],
        tail: Option<&'b Expr>,
        dest: Node,
    ) -> Node {
        let scopes: Vec<_> = scopes.iter().copied().chain([suffix]).collect();
        let next = self.result(result, &scopes, dest);
        self.node(Op::Statements(suffix, tail), [next])
    }

    fn mixed_result(
        &mut self,
        plan: MixedPlan<'b>,
        result: Vec<ResultPart<'b>>,
        scopes: &[&'b [Stmt]],
        dest: Node,
    ) -> Node {
        self.mixed_result_entry(plan, scopes, |cfg, scopes| cfg.result(result, scopes, dest))
    }

    fn mixed_result_entry(
        &mut self,
        plan: MixedPlan<'b>,
        scopes: &[&'b [Stmt]],
        result: impl FnOnce(&mut Self, &[&'b [Stmt]]) -> Node,
    ) -> Node {
        match plan {
            MixedPlan::Conditional(arm) => {
                let scopes: Vec<_> =
                    scopes.iter().copied().chain(arm.prefixes.iter().copied()).chain([arm.suffix]).collect();
                let next = result(self, &scopes);
                let next = self.node(Op::Statements(arm.suffix, arm.tail), [next]);
                self.mixed_edges(*arm, next)
            }
            MixedPlan::Sequence { block, exits, .. } => {
                let scopes: Vec<_> = scopes.iter().copied().chain([block.stmts.as_slice()]).collect();
                let next = result(self, &scopes);
                self.prefix_with_tail(&block.stmts, exits, next, block.tail.as_deref())
            }
        }
    }

    fn mixed(&mut self, plan: MixedPlan<'b>, next: Node) -> Node {
        match plan {
            MixedPlan::Conditional(arm) => {
                // Only fallthrough reaches the suffix and its cleanup.
                let mut next = self.cleanup(arm.prefixes.iter().copied().chain([arm.suffix]), next);
                if let Some(tail) = arm.tail {
                    next = self.node(Op::Eval(tail), [next]);
                }
                next = self.node(Op::Statements(arm.suffix, arm.tail), [next]);
                self.mixed_edges(*arm, next)
            }
            MixedPlan::Sequence { block, exits, tail_exit } => {
                let next = self.cleanup([block.stmts.as_slice()], next);
                let (next, input) = if let Some(exit) = tail_exit {
                    let input = exit.input;
                    (self.scoped_statement_exit(&block.stmts, exit, next), input)
                } else if let Some(tail) = block.tail.as_deref() {
                    (self.node(Op::Eval(tail), [next]), Some(tail))
                } else {
                    (next, None)
                };
                self.prefix_with_tail(&block.stmts, exits, next, input)
            }
        }
    }

    fn mixed_edges(&mut self, arm: MixedArm<'b>, next: Node) -> Node {
        let then_node = self.mixed_branch(arm.then_arm, next);
        let else_node = self.mixed_branch(arm.else_arm, next);
        let next = self.node(Op::Eval(arm.cond), [then_node, else_node]);
        self.prepend_scopes(arm.prefixes.into_iter(), next, Some(arm.cond))
    }

    fn mixed_branch(&mut self, branch: MixedBranch<'b>, next: Node) -> Node {
        match branch {
            MixedBranch::Jump(jump) => self.jump(jump),
            MixedBranch::Fallthrough(Some(block)) => self.node(Op::Block(block), [next]),
            MixedBranch::Fallthrough(None) => next,
            MixedBranch::Mixed(plan) => self.mixed(*plan, next),
        }
    }

    fn guard(&mut self, guard: &'b Expr, plan: GuardPlan<'b>, yes: Node, no: Node) -> Node {
        let next = self.node(Op::Join, [yes, no]);
        match plan {
            GuardPlan::Plain => self.node(Op::Eval(guard), [next]),
            GuardPlan::Conditional(plan) => {
                let then_node = self.mixed_branch(plan.then_arm, next);
                let else_node = self.mixed_branch(plan.else_arm, next);
                self.node(Op::Eval(plan.cond), [then_node, else_node])
            }
            GuardPlan::Block(plan) => self.forwarded(plan, next),
            GuardPlan::Structured(plan) => self.lower_result(*plan, &[], next),
        }
    }

    fn lower_match(
        &mut self,
        scrutinee: &'b Expr,
        arms: Vec<MatchJumpArm<'b>>,
        scopes: &[&'b [Stmt]],
        dest: Node,
    ) -> Node {
        let mut later = self.node(Op::Join, []);
        for MatchJumpArm { arm, transfer } in arms.into_iter().rev() {
            let next = match transfer {
                MatchArmTransfer::GuardExit(jump) => self.jump(jump),
                MatchArmTransfer::Body { result, guard_plan } => {
                    let body = self.lower_result(result, scopes, dest);
                    arm.guard.as_ref().map_or(body, |guard| self.guard(guard, guard_plan, body, later))
                }
            };
            let matched = self.node(Op::Bind(&arm.pat), [next]);
            later = self.node(Op::Join, [matched, later]);
        }
        self.node(Op::Eval(scrutinee), [later])
    }
}

fn forwarded_input<'b>(plan: &ForwardedResult<'b>) -> Option<&'b Expr> {
    match plan.result.as_ref() {
        // Forwarded terminal jumps leave their prefix to this plan.
        JumpResult::Exit(jump) => jump_input(jump),
        result => result_input(result, plan.tail),
    }
}

pub(super) fn jump_input<'b>(jump: &JumpArm<'b>) -> Option<&'b Expr> {
    match jump {
        JumpArm::Direct { path, .. } => result_input(&path.result, path.operand),
        JumpArm::Conditional(branch) => Some(branch.cond),
        JumpArm::Sequence(_) => None,
    }
}

fn leading_input<'b>(parts: &[ResultPart<'b>], test: &'b Expr) -> Option<&'b Expr> {
    match parts.first() {
        None => Some(test),
        Some(
            ResultPart::Plain(expr)
            | ResultPart::Stable(_, expr)
            | ResultPart::Captured { value: expr, .. }
            | ResultPart::ReferencedView { value: expr, .. },
        ) => Some(*expr),
        _ => None,
    }
}

pub(in crate::borrow::live::blocks) fn result_input<'b>(
    result: &JumpResult<'b>,
    operand: Option<&'b Expr>,
) -> Option<&'b Expr> {
    match result {
        JumpResult::Conditional { cond, leading, .. } => leading_input(leading, cond),
        JumpResult::Match { scrutinee, leading, .. } => leading_input(leading, scrutinee),
        JumpResult::Parts(parts) => match parts.as_slice() {
            [ResultPart::Discard(plan)] => result_input(plan, None),
            _ => operand.filter(|_| !parts_have_exits(parts)),
        },
        JumpResult::Forwarded(plan) => {
            first_entry_input(plan.prefixes.iter().flat_map(|prefix| prefix.stmts), || forwarded_input(plan))
        }
        JumpResult::BorrowedSequence(plan) => {
            first_entry_input(plan.wrappers.iter().flat_map(|prefix| prefix.stmts).chain(plan.prefix), || {
                Some(plan.terminal.cond)
            })
        }
        JumpResult::Exit(_) => None,
    }
}

impl Analyzer<'_> {
    pub(in crate::borrow::live::blocks) fn register_result_place(
        &mut self,
        part: &ResultPart<'_>,
        slot: usize,
    ) {
        let (owner, place) = match part {
            ResultPart::Captured { owner, place, .. } => (*owner, place.as_ref()),
            ResultPart::ReferencedView { owner, place, .. } | ResultPart::Held(owner, place, _) => {
                (*owner, place)
            }
            _ => return,
        };
        if self.owned_storage_root(place) == Some(owner) {
            self.owned_capture_places.insert(slot, place.clone());
        }
    }

    pub(in crate::borrow::live::blocks) fn scan_result_cfg<'b>(
        &mut self,
        result: JumpResult<'b>,
        scopes: &[&'b [Stmt]],
        prefix: &'b [Stmt],
        live: &mut LiveSet,
    ) {
        let mut cfg = Cfg { nodes: Vec::new(), registered: Vec::new(), next_capture: self.capture_slots };
        let dest = cfg.node(Op::Continuation, []);
        let condition = result_input(&result, None);
        let entry = cfg.lower_result(result, scopes, dest);
        let entry =
            cfg.prepend_scopes([prefix].into_iter().filter(|stmts| !stmts.is_empty()), entry, condition);
        self.scan_cfg(cfg, entry, live);
    }

    pub(in crate::borrow::live) fn scan_branching_call_arguments(
        &mut self,
        call: &Expr,
        live: &mut LiveSet,
    ) -> Option<()> {
        if !normal(call) {
            return None;
        }
        let result = self.split_call_arguments(call, &[])?;
        self.scan_result_cfg(result, &[], &[], live);
        Some(())
    }

    pub(in crate::borrow::live) fn scan_fallthrough_aggregate(
        &mut self,
        value: &Expr,
        live: &mut LiveSet,
    ) -> Option<()> {
        if !is_aggregate_constructor(value) || !normal(value) {
            return None;
        }
        let result = match &value.kind {
            // Keep the operand live through its own cleanup, then discard it.
            ExprKind::Repeat(operand, 0) if self.scoped(operand.ty) => {
                self.structured_statement_result(operand, &[])?
            }
            _ if self.scoped(value.ty) => self.split_aggregate_result(value, &[])?,
            _ => return None,
        };
        self.scan_result_cfg(result, &[], &[], live);
        Some(())
    }

    pub(in crate::borrow::live) fn scan_fallthrough_view_store(
        &mut self,
        stmt: &Stmt,
        place: &Place,
        value: &Expr,
        live: &mut LiveSet,
    ) -> Option<()> {
        if !self.scoped(value.ty)
            || place_indices(place).next().is_none()
            || !falls_through(std::slice::from_ref(stmt), None)
        {
            return None;
        }
        let exit = self.assignment_statement_exit(&[], stmt, &[])?;
        let mut cfg = Cfg { nodes: Vec::new(), registered: Vec::new(), next_capture: self.capture_slots };
        let dest = cfg.node(Op::Continuation, []);
        let entry = cfg.statement_exit(exit, dest);
        self.scan_cfg(cfg, entry, live);
        Some(())
    }

    // Registration doesn't evaluate the deferred body. A field read after
    // just registrations sees the same stores as at the block's entry.
    fn snapshot_cleanup_results(&mut self, body: &Block) {
        for (k, stmt) in body.stmts.iter().enumerate() {
            let input = match stmt {
                Stmt::Let(_, Some(e)) | Stmt::Assign(_, e) | Stmt::Expr(e) => e,
                _ => continue,
            };
            let ExprKind::Block(block) = &input.kind else { continue };
            let Some(tail) = block.tail.as_deref() else { continue };
            if block.stmts.is_empty()
                || !block.stmts.iter().all(|s| matches!(s, Stmt::Defer(_)))
                || self.projected_copy(tail).is_none()
                || self.operand_places.iter().any(|(node, _)| std::ptr::eq(*node, tail))
            {
                continue;
            }
            let depth = self.operand_places.len();
            self.snapshot_inputs(&body.stmts[..k], tail);
            // Keep only the selection, not snapshots of the base aggregate.
            let selected = self.operand_places.get(depth).is_some_and(|(node, _)| std::ptr::eq(*node, tail));
            self.operand_places.truncate(depth + usize::from(selected));
        }
    }

    pub(in crate::borrow::live::blocks) fn scan_statement_exits(
        &mut self,
        body: &Block,
        live: &mut LiveSet,
    ) -> Option<()> {
        self.snapshot_cleanup_results(body);
        let (stmts, terminal) = self.statement_end(body);
        let exiting_input_tail = matches!(&terminal,
            StatementEnd::Result { operand: Some(operand), .. } if is_exiting_aggregate(operand) || is_exiting_call(operand)
        );
        // An aggregate initializer or assignment can need separate paths even without cleanup.
        if !exiting_input_tail
            && defers(stmts).next().is_none()
            && !stmts.iter().any(|stmt| {
                (matches!(stmt, Stmt::Assign(..) | Stmt::CompoundAssign(..))
                    || matches!(stmt, Stmt::Expr(expr) if is_exiting_aggregate(expr) || is_exiting_call(expr))
                    || matches!(stmt, Stmt::Let(_, Some(init)) if is_aggregate_constructor(init) || is_exiting_call(init)))
                    && !falls_through(std::slice::from_ref(stmt), None)
            })
        {
            return None;
        }
        let exits = self.statement_exits(stmts, &[])?;
        let structured_tail = matches!(
            &terminal,
            StatementEnd::Result { jump: None, operand: Some(tail) }
                if (matches!(tail.kind, ExprKind::Match { .. }) && self.scoped(tail.ty))
                    || (matches!(tail.kind, ExprKind::Match { .. } | ExprKind::Block(_)) && !normal(tail))
                    || (is_aggregate_constructor(tail) && self.scoped(tail.ty) && defers(stmts).next().is_some())
        );
        // Even one exit can bypass defer registration. Only the fallthrough
        // edge should see the cleanup registered after that exit.
        // A structured tail can itself carry a borrow or exit before fallthrough.
        let terminal_jump = matches!(&terminal, StatementEnd::Result { jump: Some(_), .. });
        if exits.is_empty() && !structured_tail && !exiting_input_tail && !terminal_jump {
            return None;
        }
        let mut cfg = Cfg { nodes: Vec::new(), registered: Vec::new(), next_capture: self.capture_slots };
        let dest = cfg.node(Op::Continuation, []);
        let (terminal, operand) =
            cfg.with_registered(stmts, |cfg| self.lower_statement_end(cfg, terminal, stmts, dest))?;
        let entry = cfg.prefix_with_tail(stmts, exits, terminal, operand);
        self.scan_cfg(cfg, entry, live);
        Some(())
    }

    fn lower_statement_end<'b>(
        &self,
        cfg: &mut Cfg<'b>,
        terminal: StatementEnd<'b>,
        stmts: &'b [Stmt],
        dest: Node,
    ) -> Option<(Node, Option<&'b Expr>)> {
        Some(match terminal {
            StatementEnd::Conditional(exit) => {
                let input = exit.input;
                (cfg.statement_exit(exit, dest), input)
            }
            StatementEnd::BorrowedTail(tail) => {
                let result = self.borrowed_tail(stmts, tail)?;
                let witness = result_input(&result, None);
                (cfg.lower_result(result, &[], dest), witness)
            }
            StatementEnd::Nested(path) => {
                let witness = first_entry_input(path.scopes.iter().skip(1).flat_map(|stmts| *stmts), || {
                    result_input(&path.result, path.operand)
                });
                (cfg.jump(JumpArm::Direct { path, inherited: 1 }), witness)
            }
            StatementEnd::Result { jump: Some(jump), operand } => {
                let result = self.jump_result(operand, &[stmts])?;
                let dest = cfg.node(Op::Destination(jump), []);
                let witness = result_input(&result, operand);
                (cfg.lower_result(result, &[stmts], dest), witness)
            }
            StatementEnd::Result { jump: None, operand } => {
                // The result planner separates supported nested exits from
                // fallthrough and rejects operands it cannot lower.
                let result = self.jump_result(operand, &[stmts])?;
                let witness = result_input(&result, operand);
                (cfg.lower_result(result, &[stmts], dest), witness)
            }
        })
    }

    fn scan_cfg(&mut self, cfg: Cfg<'_>, entry: Node, live: &mut LiveSet) {
        if self.reported {
            return;
        }
        let saved = self.capture_slots;
        self.capture_slots = cfg.next_capture;
        // A consumer is visited before its capture in the backward scan.
        // Register exact owned places up front, including for nested scans.
        for instruction in &cfg.nodes {
            if let Op::Capture(part, slot) = &instruction.op {
                self.register_result_place(part, *slot);
            }
        }
        let mut facts: Vec<LiveSet> = Vec::with_capacity(cfg.nodes.len());
        // Every edge points to a previously emitted node. One backward
        // topological traversal therefore suffices, including at joins.
        for Instruction { op, successors, registered } in cfg.nodes {
            let mut input = successors.into_iter().flat_map(|id| facts[id].iter().copied()).collect();
            let base = self.enclosing_defers.len();
            self.enclosing_defers
                .extend(registered.into_iter().flat_map(defers).cloned().map(std::rc::Rc::new));
            self.scan_cfg_op(op, live, &mut input);
            self.enclosing_defers.truncate(base);
            if self.reported {
                break;
            }
            facts.push(input);
        }
        self.owned_capture_places.split_off(&saved);
        self.capture_slots = saved;
        if !self.reported {
            *live = std::mem::take(&mut facts[entry]);
        }
    }

    fn scan_cfg_op(&mut self, op: Op<'_>, continuation: &LiveSet, live: &mut LiveSet) {
        match op {
            Op::Join => {}
            Op::Eval(expr) => self.scan_live_result(expr, live),
            Op::Block(block) => self.scan_live_block(block, live),
            Op::Cleanup(block, successor) => self.scan_cleanup_block(block, successor, live),
            Op::Bind(pat) => kill_pattern_bindings(pat, live),
            Op::Initialize(id) => {
                LiveUse::kill(live, id);
            }
            Op::Assign(place, span, uses) => {
                live.extend(uses);
                self.scan_live_store(place, span, live);
            }
            Op::BindReference(id, place) => self.bind_live_reference(id, place, live),
            Op::Statements(stmts, operand) => self.scan_statements(stmts, true, operand, live),
            Op::StatementSuffix(stmts, start, operand) => {
                let base = self.enclosing_defers.len();
                self.enclosing_defers.extend(defers(&stmts[..start]).cloned().map(std::rc::Rc::new));
                self.scan_statements(&stmts[start..], true, operand, live);
                self.enclosing_defers.truncate(base);
            }
            Op::Destination(_) => {}
            Op::JumpCleanup(jump, uses) => self.seed_cleanup_jump(jump, uses, live),
            Op::ResultUse(uses) => live.extend(uses),
            Op::Capture(part, slot) => self.scan_result_part(part, slot, live),
            Op::Continuation => live.extend(continuation.iter().copied()),
        }
    }
}

impl ResultPart<'_> {
    pub(in crate::borrow::live::blocks) fn cleanup_use(&self, slot: usize) -> Option<LiveUse> {
        match self {
            Self::Captured { owner, value, source, .. } => Some(LiveUse::CleanupResult {
                slot,
                owner: *owner,
                creation: source.unwrap_or(value).loc.span,
            }),
            Self::ReferencedView { owner, value, .. } => {
                Some(LiveUse::CleanupResult { slot, owner: *owner, creation: value.loc.span })
            }
            Self::BoxAddress(owner, creation) | Self::Held(owner, _, creation) => {
                Some(LiveUse::CleanupResult { slot, owner: *owner, creation: *creation })
            }
            Self::Stable(id, _) | Self::RefAddress(id) => Some(LiveUse::Local(*id)),
            Self::Plain(_)
            | Self::Invoke(_)
            | Self::Cleanup(_)
            | Self::Prefix(..)
            | Self::ExitingPrefix(..)
            | Self::ConditionalExit { .. }
            | Self::Discard(_) => None,
        }
    }
}
