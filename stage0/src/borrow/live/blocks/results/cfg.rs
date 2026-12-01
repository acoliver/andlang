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
    LegacyResult(JumpResult<'b>, &'b [&'b [Stmt]]),
    LegacyJump(JumpArm<'b>),
    LegacyGuardBlock(ForwardedResult<'b>),
    LegacyMixed(Box<MixedPlan<'b>>),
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
                    ResultPart::Captured { owner, .. } => {
                        let slot = self.next_capture;
                        self.next_capture += 1;
                        Some(LiveUse::CleanupResult { slot, owner: *owner })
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
        for scope in scopes {
            for block in defers(scope) {
                next = self.node(Op::Block(block), [next]);
            }
        }
        for (part, capture) in parts.into_iter().rev() {
            next = self.node(Op::Capture(part, capture), [next]);
        }
        next
    }

    fn jump(&mut self, jump: JumpArm<'b>) -> Node {
        if let JumpArm::Conditional(branch) = jump {
            let then_node = self.jump(branch.then_arm);
            let else_node = self.jump(branch.else_arm);
            let mut next = self.node(Op::Eval(branch.cond), [then_node, else_node]);
            for stmts in branch.prefixes.into_iter().rev() {
                next = self.node(Op::Statements(stmts), [next]);
            }
            return next;
        }
        let JumpArm::Direct {
            path: CleanupPath { scopes, result: JumpResult::Parts(parts), jump },
            inherited,
        } = jump
        else {
            return self.node(Op::LegacyJump(jump), []);
        };
        let dest = self.node(Op::Destination(jump), []);
        let mut next = self.result(parts, &scopes, dest);
        for stmts in scopes.into_iter().skip(inherited).rev() {
            next = self.node(Op::Statements(stmts), [next]);
        }
        next
    }

    fn mixed_branch(&mut self, branch: MixedBranch<'b>, next: Node) -> Node {
        match branch {
            MixedBranch::Jump(jump) => self.jump(jump),
            MixedBranch::Fallthrough(Some(block)) => self.node(Op::Block(block), [next]),
            MixedBranch::Fallthrough(None) => next,
            MixedBranch::Mixed(plan) => self.node(Op::LegacyMixed(plan), [next]),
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
            GuardPlan::Block(plan) => self.node(Op::LegacyGuardBlock(plan), [next]),
        }
    }

    fn lower_match(&mut self, scrutinee: &'b Expr, arms: Vec<MatchJumpArm<'b>>, scopes: &'b [&'b [Stmt]]) {
        let dest = self.node(Op::Continuation, []);
        let mut later = self.node(Op::Join, []);
        for MatchJumpArm { arm, transfer } in arms.into_iter().rev() {
            let next = match transfer {
                MatchArmTransfer::GuardExit(jump) => self.jump(jump),
                MatchArmTransfer::Body { result, guard_plan } => {
                    let body = match result {
                        JumpResult::Parts(parts) => self.result(parts, scopes, dest),
                        JumpResult::Exit(jump) => self.jump(*jump),
                        result => self.node(Op::LegacyResult(result, scopes), [dest]),
                    };
                    arm.guard.as_ref().map_or(body, |guard| self.guard(guard, guard_plan, body, later))
                }
            };
            let matched = self.node(Op::Bind(&arm.pat), [next]);
            later = self.node(Op::Join, [matched, later]);
        }
        self.node(Op::Eval(scrutinee), [later]);
    }
}

impl Analyzer<'_> {
    pub(super) fn scan_match_cfg<'b>(
        &mut self,
        scrutinee: &'b Expr,
        arms: Vec<MatchJumpArm<'b>>,
        scopes: &'b [&'b [Stmt]],
        live: &mut LiveSet,
    ) {
        let saved = self.capture_slots;
        let mut cfg = Cfg { nodes: Vec::new(), next_capture: saved };
        cfg.lower_match(scrutinee, arms, scopes);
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
            *live = facts.pop().expect("a match CFG has a scrutinee");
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
            Op::LegacyResult(result, scopes) => self.scan_jump_result(result, scopes, live),
            Op::LegacyJump(jump) => self.scan_jump_arm(jump, live),
            Op::LegacyGuardBlock(plan) => self.scan_forwarded_result(plan, live),
            Op::LegacyMixed(plan) => self.scan_mixed_plan(*plan, live),
            Op::Continuation => live.extend(continuation.iter().copied()),
        }
    }
}
