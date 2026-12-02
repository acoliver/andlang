//! Branching aggregate members with one value-producing continuation.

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
}
