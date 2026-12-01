//! Acyclic ownership CFG for match operands. Loop destinations enter as
//! precomputed continuation facts; this graph does not solve loop fixed points.

use super::*;

type Node = usize;

enum Op<'b> {
    Join,
    Eval(&'b Expr),
    Block(&'b Block),
    Bind(&'b crate::ir::Pat),
    Statements(&'b [Stmt]),
    Destination(CleanupJump),
    ResultUse(LiveSet),
    Capture(ResultPart<'b>, Option<LiveUse>),
    LegacyResult(JumpResult<'b>, Vec<&'b [Stmt]>),
    Continuation,
}

struct Cfg<'b> {
    nodes: Vec<(Op<'b>, Vec<Node>)>,
    next_capture: usize,
}

impl<'b> Cfg<'b> {
    fn node(&mut self, op: Op<'b>, successors: impl IntoIterator<Item = Node>) -> Node {
        let id = self.nodes.len();
        self.nodes.push((op, successors.into_iter().collect()));
        id
    }

    fn result(&mut self, parts: Vec<ResultPart<'b>>, scopes: &[&'b [Stmt]], dest: Node) -> Node {
        let mut uses = LiveSet::new();
        let parts: Vec<_> = parts
            .into_iter()
            .map(|part| {
                let capture = match &part {
                    ResultPart::Captured { owner, value, source, .. } => {
                        let slot = self.next_capture;
                        self.next_capture += 1;
                        Some(LiveUse::CleanupResult {
                            slot,
                            owner: *owner,
                            creation: source.unwrap_or(value).loc.span,
                        })
                    }
                    ResultPart::Stable(id, _) => Some(LiveUse::Local(*id)),
                    ResultPart::Plain(_) => None,
                };
                uses.extend(capture);
                (part, capture)
            })
            .collect();
        let mut next = self.node(Op::ResultUse(uses), [dest]);
        // Forward flow: evaluate the operand, then unwind inner scopes
        // first and run each scope's defers in reverse registration order.
        next = self.cleanup(scopes.iter().copied(), next);
        for (part, capture) in parts.into_iter().rev() {
            next = self.node(Op::Capture(part, capture), [next]);
        }
        next
    }

    fn cleanup(&mut self, scopes: impl IntoIterator<Item = &'b [Stmt]>, mut next: Node) -> Node {
        for scope in scopes {
            for block in defers(scope) {
                next = self.node(Op::Block(block), [next]);
            }
        }
        next
    }

    fn statement_exit(&mut self, exit: StatementExit<'b>, next: Node) -> Node {
        let then_node = self.statement_arm(exit.then_arm, next);
        let else_node = self.statement_arm(exit.else_arm, next);
        self.node(Op::Eval(exit.cond), [then_node, else_node])
    }

    fn prefix(&mut self, stmts: &'b [Stmt], exits: Vec<StatementExit<'b>>, mut next: Node) -> Node {
        let mut end = stmts.len();
        for exit in exits.into_iter().rev() {
            next = self.node(Op::Statements(&stmts[exit.index + 1..end]), [next]);
            end = exit.index;
            next = self.statement_exit(exit, next);
        }
        self.node(Op::Statements(&stmts[..end]), [next])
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
        let mut next = self.result(plan.result, &plan.scopes, dest);
        for prefix in plan.prefixes.into_iter().rev() {
            next = self.prefix(prefix.stmts, prefix.exits, next);
        }
        next
    }

    fn jump(&mut self, jump: JumpArm<'b>) -> Node {
        match jump {
            JumpArm::Direct { path, inherited } => {
                let dest = self.node(Op::Destination(path.jump), []);
                let next = self.lower_result(path.result, &path.scopes, dest);
                self.prepend_scopes(path.scopes.into_iter().skip(inherited), next)
            }
            JumpArm::Conditional(branch) => {
                let then_node = self.jump(branch.then_arm);
                let else_node = self.jump(branch.else_arm);
                let next = self.node(Op::Eval(branch.cond), [then_node, else_node]);
                self.prepend_scopes(branch.prefixes.into_iter(), next)
            }
            JumpArm::Sequence(seq) => {
                let next = self.jump(seq.terminal);
                let next = self.prefix(seq.prefix, seq.exits, next);
                self.prepend_scopes(seq.wrappers.into_iter(), next)
            }
        }
    }

    fn prepend_scopes(
        &mut self,
        scopes: impl DoubleEndedIterator<Item = &'b [Stmt]>,
        mut next: Node,
    ) -> Node {
        for stmts in scopes.rev() {
            next = self.node(Op::Statements(stmts), [next]);
        }
        next
    }

    fn lower_result(&mut self, result: JumpResult<'b>, scopes: &[&'b [Stmt]], dest: Node) -> Node {
        match result {
            JumpResult::Parts(parts) => self.result(parts, scopes, dest),
            JumpResult::Exit(jump) => self.jump(*jump),
            JumpResult::Forwarded(plan) => self.forwarded(plan, dest),
            JumpResult::Match { scrutinee, arms } => self.lower_match(scrutinee, arms, scopes, dest),
            result => self.node(Op::LegacyResult(result, scopes.to_vec()), [dest]),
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
                next = self.node(Op::Statements(arm.suffix), [next]);
                let then_node = self.mixed_branch(arm.then_arm, next);
                let else_node = self.mixed_branch(arm.else_arm, next);
                let next = self.node(Op::Eval(arm.cond), [then_node, else_node]);
                self.prepend_scopes(arm.prefixes.into_iter(), next)
            }
            MixedPlan::Sequence { block, exits, tail_exit } => {
                let next = self.cleanup([block.stmts.as_slice()], next);
                let next = if let Some(exit) = tail_exit {
                    self.statement_exit(exit, next)
                } else if let Some(tail) = &block.tail {
                    self.node(Op::Eval(tail), [next])
                } else {
                    next
                };
                self.prefix(&block.stmts, exits, next)
            }
        }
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

impl Analyzer<'_> {
    pub(super) fn scan_match_cfg<'b>(
        &mut self,
        scrutinee: &'b Expr,
        arms: Vec<MatchJumpArm<'b>>,
        scopes: &[&'b [Stmt]],
        live: &mut LiveSet,
    ) {
        let saved = self.capture_slots;
        let mut cfg = Cfg { nodes: Vec::new(), next_capture: saved };
        let dest = cfg.node(Op::Continuation, []);
        let entry = cfg.lower_match(scrutinee, arms, scopes, dest);
        self.capture_slots = cfg.next_capture;
        let mut facts: Vec<LiveSet> = Vec::with_capacity(cfg.nodes.len());
        // Every edge points to a previously emitted node. One backward
        // topological traversal therefore suffices, including at joins.
        for (op, successors) in cfg.nodes {
            let mut input = successors.into_iter().flat_map(|id| facts[id].iter().copied()).collect();
            self.scan_cfg_op(op, live, &mut input);
            if self.reported {
                break;
            }
            facts.push(input);
        }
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
            Op::Bind(pat) => kill_pattern_bindings(pat, live),
            Op::Statements(stmts) => self.scan_statements(stmts, true, live),
            Op::Destination(jump) => self.seed_cleanup_jump(jump, live),
            Op::ResultUse(uses) => live.extend(uses),
            Op::Capture(ResultPart::Captured { place, value, source, .. }, Some(loan)) => {
                self.scan_captured_value(loan, &place, value, source, live);
            }
            Op::Capture(ResultPart::Plain(value) | ResultPart::Stable(_, value), _) => {
                self.scan_live_result(value, live);
            }
            Op::Capture(..) => unreachable!("captured result has a loan"),
            Op::LegacyResult(result, scopes) => self.scan_jump_result(result, &scopes, live),
            Op::Continuation => live.extend(continuation.iter().copied()),
        }
    }
}
