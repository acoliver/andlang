//! Cleanup transfers for values carried by jumps.

use super::*;

pub(super) struct MatchJumpArm<'b> {
    arm: &'b crate::ir::Arm,
    transfer: MatchArmTransfer<'b>,
}

enum MatchArmTransfer<'b> {
    Body { result: JumpResult<'b>, guard_plan: GuardPlan<'b> },
    GuardExit(JumpArm<'b>),
}

enum GuardPlan<'b> {
    Plain,
    Block(ForwardedResult<'b>),
    Conditional(Box<MixedArm<'b>>),
}

impl Analyzer<'_> {
    pub(super) fn scan_jump_result(
        &mut self,
        result: JumpResult<'_>,
        scopes: &[&[Stmt]],
        live: &mut LiveSet,
    ) {
        match result {
            JumpResult::Exit(arm) => self.scan_jump_arm(*arm, live),
            JumpResult::BorrowedSequence(plan) => self.scan_borrowed_sequence(*plan, live),
            JumpResult::Parts(parts) => self.scan_result_and_cleanup(parts, scopes.iter().copied(), live),
            JumpResult::Forwarded(plan) => self.scan_forwarded_result(plan, live),
            JumpResult::Match { scrutinee, arms } => {
                self.scan_match_jump_result(scrutinee, arms, scopes, live)
            }
            JumpResult::Conditional { exit, cond, arms } => {
                let [then_arm, else_arm] = *arms;
                self.scan_cleanup_edges(&exit, cond, then_arm, else_arm, scopes, live);
            }
        }
    }

    fn scan_match_jump_result(
        &mut self,
        scrutinee: &Expr,
        arms: Vec<MatchJumpArm<'_>>,
        scopes: &[&[Stmt]],
        live: &mut LiveSet,
    ) {
        let mut joined = LiveSet::new();
        for MatchJumpArm { arm, transfer } in arms.into_iter().rev() {
            let mut arm_live = live.clone();
            match transfer {
                MatchArmTransfer::GuardExit(jump) => self.scan_jump_arm(jump, &mut arm_live),
                MatchArmTransfer::Body { result, guard_plan } => {
                    self.scan_match_arm(arm, result, guard_plan, scopes, &joined, &mut arm_live);
                }
            }
            if self.reported {
                return;
            }
            kill_pattern_bindings(&arm.pat, &mut arm_live);
            joined.extend(arm_live);
        }
        *live = joined;
        self.scan_live_result(scrutinee, live);
    }

    fn scan_match_arm(
        &mut self,
        arm: &crate::ir::Arm,
        result: JumpResult<'_>,
        guard_plan: GuardPlan<'_>,
        scopes: &[&[Stmt]],
        later: &LiveSet,
        live: &mut LiveSet,
    ) {
        self.scan_jump_result(result, scopes, live);
        if self.reported {
            return;
        }
        if let Some(guard) = &arm.guard {
            // A false guard continues with the remaining arms.
            live.extend(later.iter().copied());
            match guard_plan {
                GuardPlan::Plain => self.scan_live_result(guard, live),
                GuardPlan::Block(plan) => self.scan_forwarded_result(plan, live),
                GuardPlan::Conditional(plan) => self.scan_mixed_edges(*plan, live),
            }
        }
    }

    pub(super) fn jump_result<'b>(
        &self,
        operand: Option<&'b Expr>,
        scopes: &[&'b [Stmt]],
    ) -> Option<JumpResult<'b>> {
        match operand {
            Some(Expr { kind: ExprKind::Block(block), ty, .. }) if self.scoped(*ty) => {
                if let Some(plan) = self.borrowed_sequence(block, scopes) {
                    return Some(JumpResult::BorrowedSequence(Box::new(plan)));
                }
                self.forwarded_result(block, scopes).map(JumpResult::Forwarded)
            }
            Some(value @ Expr { kind: ExprKind::Block(block), .. }) if !normal(value) => {
                self.forwarded_result(block, scopes).map(JumpResult::Forwarded)
            }
            Some(value @ Expr { kind: ExprKind::If(..), .. }) if self.scoped(value.ty) || !normal(value) => {
                self.conditional_jump_result(value, scopes)
            }
            Some(value @ Expr { kind: ExprKind::Match { scrutinee, arms, .. }, .. })
                if self.scoped(value.ty) || !normal(value) =>
            {
                self.match_jump_result(scrutinee, arms, scopes)
            }
            _ if operand.is_none_or(normal) => self.cleanup_result(operand).map(JumpResult::Parts),
            _ => None,
        }
    }

    fn match_jump_result<'b>(
        &self,
        scrutinee: &'b Expr,
        arms: &'b [crate::ir::Arm],
        scopes: &[&'b [Stmt]],
    ) -> Option<JumpResult<'b>> {
        if !normal(scrutinee) {
            return None;
        }
        let guard_supported = self.supports_match_guard(scrutinee);
        let arms = arms
            .iter()
            .map(|arm| {
                let mut guard_plan = GuardPlan::Plain;
                if let Some(guard) = &arm.guard {
                    if !guard_supported {
                        return None;
                    }
                    if let Some(jump) = self.match_terminal_jump(guard, scopes) {
                        return Some(MatchJumpArm { arm, transfer: MatchArmTransfer::GuardExit(jump) });
                    }
                    guard_plan = self.plan_match_guard(guard, scopes)?;
                }
                let result = self.match_arm_result(&arm.body, scopes)?;
                Some(MatchJumpArm { arm, transfer: MatchArmTransfer::Body { result, guard_plan } })
            })
            .collect::<Option<_>>()?;
        Some(JumpResult::Match { scrutinee, arms })
    }

    fn supports_match_guard(&self, scrutinee: &Expr) -> bool {
        if scalar(scrutinee.ty) {
            return true;
        }
        if !self.p.is_copy(scrutinee.ty) || self.scoped(scrutinee.ty) {
            return false;
        }
        // Later patterns can reuse a temporary or immutable owned storage
        // without tracking a loan into storage that a guard could change.
        let Some(place) = place_of(scrutinee) else { return true };
        let root_ty = match place.root {
            // Stage0 only lowers immutable statics.
            Root::Static(id) => self.p.statics[id].ty,
            Root::Local(id) => {
                let local = &self.f.locals[id];
                if !matches!(local.kind, LocalKind::Const | LocalKind::Param(ParamMode::Take))
                    || local.pattern
                    || self.alias[id]
                {
                    return false;
                }
                local.ty
            }
        };
        self.p.is_copy(root_ty) && !self.scoped(root_ty) && self.inline_match_path(root_ty, &place.path)
    }

    fn inline_match_path(&self, mut ty: Ty, path: &[Proj]) -> bool {
        for proj in path {
            match proj {
                Proj::Field(_) => {}
                Proj::Index(..) if matches!(ty, Ty::Array(_)) => {}
                _ => return false,
            }
            ty = self.p.proj_ty(ty, proj);
        }
        true
    }

    fn plan_match_guard<'b>(&self, guard: &'b Expr, scopes: &[&'b [Stmt]]) -> Option<GuardPlan<'b>> {
        if normal(guard) {
            return Some(GuardPlan::Plain);
        }
        if let ExprKind::If(cond, then, otherwise) = &guard.kind {
            if !normal(cond) {
                return None;
            }
            let then_arm = self.mixed_branch(Some(then), scopes)?;
            let else_arm = self.mixed_branch(otherwise.as_ref(), scopes)?;
            return Some(GuardPlan::Conditional(Box::new(MixedArm {
                prefixes: Vec::new(),
                suffix: &[],
                tail: None,
                cond,
                then_arm,
                else_arm,
            })));
        }
        let ExprKind::Block(block) = &guard.kind else { return None };
        let mut plan = self.forwarded_result(block, scopes)?;
        // Guard completion unwinds only its own scopes. The exit plans
        // retain the enclosing defers for jumps out of the guard.
        plan.scopes = plan.scopes.split_off(scopes.len());
        Some(GuardPlan::Block(plan))
    }

    fn match_terminal_jump<'b>(&self, expr: &'b Expr, scopes: &[&'b [Stmt]]) -> Option<JumpArm<'b>> {
        if let ExprKind::Block(block) = &expr.kind {
            self.jump_arm(block, scopes)
        } else {
            self.terminal_jump(expr, scopes, scopes.len())
        }
    }

    fn match_arm_result<'b>(&self, body: &'b Expr, scopes: &[&'b [Stmt]]) -> Option<JumpResult<'b>> {
        if let Some(jump) = self.match_terminal_jump(body, scopes) {
            return Some(JumpResult::Exit(Box::new(jump)));
        }
        self.jump_result(Some(body), scopes)
    }

    fn conditional_jump_result<'b>(&self, value: &'b Expr, scopes: &[&'b [Stmt]]) -> Option<JumpResult<'b>> {
        let ExprKind::If(cond, then, otherwise) = &value.kind else { return None };
        if !normal(cond) {
            return None;
        }
        let exit = ConditionalExit { prefix: &[], test: value, suffix: &[], tail: None, returns_arm: true };
        let then_arm = self.cleanup_arm(&exit, Some(then), scopes)?;
        let else_arm = self.cleanup_arm(&exit, otherwise.as_ref(), scopes)?;
        Some(JumpResult::Conditional { exit, cond, arms: Box::new([then_arm, else_arm]) })
    }
}
