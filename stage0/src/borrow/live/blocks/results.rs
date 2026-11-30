//! Cleanup transfers for values carried by jumps.

use super::*;

impl Analyzer<'_> {
    pub(super) fn scan_jump_result(
        &mut self,
        result: JumpResult<'_>,
        scopes: &[&[Stmt]],
        live: &mut LiveSet,
    ) {
        match result {
            JumpResult::BorrowedSequence(plan) => self.scan_borrowed_sequence(*plan, live),
            JumpResult::Parts(parts) => self.scan_result_and_cleanup(parts, scopes.iter().copied(), live),
            JumpResult::Forwarded(plan) => self.scan_forwarded_result(plan, live),
            JumpResult::Conditional { exit, cond, arms } => {
                let [then_arm, else_arm] = *arms;
                self.scan_cleanup_edges(&exit, cond, then_arm, else_arm, scopes, live);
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
}
