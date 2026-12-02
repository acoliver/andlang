//! Branching aggregate members and their capture continuations.

use super::*;

impl Analyzer<'_> {
    pub(super) fn collect_scoped_member_if<'b>(
        &self,
        cond: &'b Expr,
        then: &'b Block,
        otherwise: &'b Block,
        parts: &mut Vec<ResultPart<'b>>,
        scopes: &[&'b [Stmt]],
    ) -> Option<()> {
        if !normal(cond) {
            return None;
        }
        // Only one arm feeds the aggregate continuation. Its captures must
        // not become live on the other arm's jump edge.
        let (jump, survivor, exits_on_true) = if let Some(jump) = self.jump_arm(then, scopes) {
            (jump, otherwise, true)
        } else {
            (self.jump_arm(otherwise, scopes)?, then, false)
        };
        parts.push(ResultPart::ConditionalExit { cond, jump: Box::new(jump), exits_on_true });
        self.collect_member_block(survivor, parts, Some(scopes))
    }

    pub(super) fn collect_scoped_member_match<'b>(
        &self,
        scrutinee: &'b Expr,
        arms: &'b [crate::ir::Arm],
        parts: &mut Vec<ResultPart<'b>>,
        scopes: &[&'b [Stmt]],
    ) -> Option<()> {
        if !self.supports_match_guard(scrutinee) {
            return None;
        }
        let mut plan = self.match_jump_result(scrutinee, arms, scopes)?;
        let JumpResult::Match { arms, .. } = &mut plan else { return None };
        let mut survivor = None;
        for MatchJumpArm { arm, transfer } in arms {
            let MatchArmTransfer::Body { result, guard_plan } = transfer else { continue };
            if !Self::statement_guard_fallthrough_is_local(guard_plan) {
                return None;
            }
            if !matches!(result, JumpResult::Exit(_)) {
                if survivor.replace(&arm.body).is_some() {
                    return None;
                }
                // The selected arm enters the capture sequence below, which
                // retains its result until the aggregate is consumed.
                *result = JumpResult::Parts(Vec::new());
            }
        }
        parts.push(ResultPart::Discard(Box::new(plan)));
        self.collect_result_parts(survivor?, parts, Some(scopes))
    }

    pub(super) fn split_tuple_result<'b>(
        &self,
        value: &'b Expr,
        scopes: &[&'b [Stmt]],
    ) -> Option<JumpResult<'b>> {
        let ExprKind::Tuple(members) = &value.kind else { return None };
        let (first, rest) = members.split_first()?;
        if !self.scoped(first.ty) {
            return None;
        }
        if let ExprKind::Match { scrutinee, arms, .. } = &first.kind {
            return self.split_tuple_match(scrutinee, arms, rest, scopes);
        }
        let ExprKind::If(cond, then, Some(otherwise)) = &first.kind else { return None };
        if !normal(cond) {
            return None;
        }
        // Specialize the tuple suffix for each arm so only the selected
        // borrow is live. Splitting the first member needs no prefix replay.
        let plan_arm = |block| {
            let mut parts = Vec::new();
            self.collect_member_block(block, &mut parts, Some(scopes))?;
            rest.iter().try_for_each(|member| self.collect_result_parts(member, &mut parts, Some(scopes)))?;
            Some(CleanupArm::ConditionalResult { prefix: &[], result: JumpResult::Parts(parts) })
        };
        let exit = ConditionalExit { prefix: &[], test: first, suffix: &[], tail: None, returns_arm: true };
        Some(JumpResult::Conditional { exit, cond, arms: Box::new([plan_arm(then)?, plan_arm(otherwise)?]) })
    }

    fn split_tuple_match<'b>(
        &self,
        scrutinee: &'b Expr,
        arms: &'b [crate::ir::Arm],
        rest: &'b [Expr],
        scopes: &[&'b [Stmt]],
    ) -> Option<JumpResult<'b>> {
        if !self.supports_match_guard(scrutinee) {
            return None;
        }
        let mut plan = self.match_jump_result(scrutinee, arms, scopes)?;
        let JumpResult::Match { arms, .. } = &mut plan else { return None };
        for MatchJumpArm { arm, transfer } in arms {
            // A terminal guard bypasses both the arm body and the tuple suffix.
            if matches!(transfer, MatchArmTransfer::GuardExit(_)) {
                continue;
            }
            let MatchArmTransfer::Body { result, guard_plan } = transfer else {
                return None;
            };
            // A block guard's outer scopes are already trimmed. Structured
            // tails may still carry enclosing scopes and need separate localization.
            if let GuardPlan::Block { plan, .. } = guard_plan {
                if !matches!(*plan.result, JumpResult::Parts(_) | JumpResult::Exit(_)) {
                    return None;
                }
            }
            if !matches!(result, JumpResult::Exit(_)) {
                let mut parts = Vec::new();
                self.collect_result_parts(&arm.body, &mut parts, Some(scopes))?;
                rest.iter()
                    .try_for_each(|member| self.collect_result_parts(member, &mut parts, Some(scopes)))?;
                *result = JumpResult::Parts(parts);
            }
        }
        Some(plan)
    }
}
