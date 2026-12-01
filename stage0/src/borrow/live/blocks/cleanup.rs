//! Source-backed later-use evidence along cleanup paths.

use super::*;

impl Analyzer<'_> {
    pub(super) fn scan_cleanup_block(
        &mut self,
        block: &Block,
        successor: Option<&Block>,
        live: &mut LiveSet,
    ) {
        let depth = self.pending_view_uses.len();
        if self.report {
            self.record_cleanup_successor(block, successor);
        }
        self.scan_live_block(block, live);
        self.pending_view_uses.truncate(depth);
    }

    fn record_cleanup_successor(&mut self, block: &Block, successor: Option<&Block>) {
        let Some(successor) = successor else { return };
        // Do not attach a successor read if this defer could bypass it.
        if !self.block_preserves_witness(block) {
            return;
        }
        self.record_block_entry_uses(successor);
    }

    fn record_block_entry_uses(&mut self, block: &Block) {
        let mut uses = Vec::new();
        self.collect_block_entry_uses(block, &mut uses);
        self.record_prefix_uses(uses);
    }

    // Returns whether the whole block was traversed, so callers can continue
    // past a nested block without walking its inputs again.
    fn collect_block_entry_uses(&self, block: &Block, uses: &mut Vec<(LiveSet, Span)>) -> bool {
        for input in self.block_witness_inputs(block) {
            let Some(expr) = input else { return false };
            if let Some(reads) = self.linear_local_reads(expr) {
                uses.push((reads, expr.loc.span));
                continue;
            }
            // Only the input before selection or the first iteration is guaranteed.
            let selector = match &expr.kind {
                ExprKind::Block(nested) => {
                    if self.collect_block_entry_uses(nested, uses) {
                        continue;
                    }
                    return false;
                }
                ExprKind::For { start, end, .. } => {
                    self.collect_ordered_input_uses([start.as_ref(), end.as_ref()], uses);
                    return false;
                }
                ExprKind::ForEach { src, .. } => match src {
                    IterSrc::Chars(text)
                    | IterSrc::Bytes(text)
                    | IterSrc::CharIndices(text)
                    | IterSrc::Lines(text) => text,
                    IterSrc::Split(text, sep) => {
                        self.collect_ordered_input_uses([text.as_ref(), sep.as_ref()], uses);
                        return false;
                    }
                    IterSrc::Elems(place, _, source) => {
                        uses.extend(self.element_input_uses(place, *source));
                        return false;
                    }
                },
                ExprKind::If(cond, ..)
                | ExprKind::Match { scrutinee: cond, .. }
                | ExprKind::While(_, cond, _) => cond,
                ExprKind::Binary(BinOp::And | BinOp::Or, ..) | ExprKind::Is(..) => expr,
                _ => return false,
            };
            self.collect_test_input_uses(selector, uses);
            if test_falls_through(expr) {
                continue;
            }
            return false;
        }
        true
    }

    pub(super) fn collect_ordered_input_uses<'b>(
        &self,
        inputs: impl IntoIterator<Item = &'b Expr>,
        uses: &mut Vec<(LiveSet, Span)>,
    ) -> bool {
        // An input that may not finish blocks evidence from subsequent inputs.
        for input in inputs {
            if let ExprKind::Block(block) = &input.kind {
                if !self.collect_block_entry_uses(block, uses) {
                    return false;
                }
            } else if let Some(reads) = self.linear_local_reads(input) {
                uses.push((reads, input.loc.span));
            } else {
                // Selection evaluates the selector, but no individual arm is guaranteed.
                let selector = match &input.kind {
                    ExprKind::If(cond, ..) => cond,
                    ExprKind::Match { scrutinee, .. } => scrutinee,
                    ExprKind::Binary(BinOp::And | BinOp::Or, ..) | ExprKind::Is(..) => input,
                    _ => return false,
                };
                self.collect_test_input_uses(selector, uses);
                if !witness_falls_through(input) {
                    return false;
                }
            }
        }
        true
    }

    pub(super) fn collect_test_input_uses(&self, input: &Expr, uses: &mut Vec<(LiveSet, Span)>) {
        let mut input = input;
        // Follow only the expressions evaluated before any branch is selected.
        loop {
            input = match &input.kind {
                ExprKind::Binary(BinOp::And | BinOp::Or, first, _) | ExprKind::Is(first, ..) => first,
                ExprKind::If(cond, ..) => cond,
                ExprKind::Match { scrutinee, .. } => scrutinee,
                _ => break,
            };
        }
        if let ExprKind::Block(block) = &input.kind {
            self.collect_block_entry_uses(block, uses);
        } else {
            uses.extend(self.linear_local_reads(input).map(|reads| (reads, input.loc.span)));
        }
    }

    pub(super) fn block_preserves_witness(&self, block: &Block) -> bool {
        self.block_witness_inputs(block).all(|input| {
            input.is_some_and(|expr| match &expr.kind {
                ExprKind::Block(nested) => self.block_preserves_witness(nested),
                _ => test_falls_through(expr) || self.linear_local_reads(expr).is_some(),
            })
        })
    }

    fn block_witness_inputs<'b>(&'b self, block: &'b Block) -> impl Iterator<Item = Option<&'b Expr>> + 'b {
        block
            .stmts
            .iter()
            // A declaration without an initializer has no inputs to evaluate.
            .filter(|stmt| !matches!(stmt, Stmt::Let(_, None)))
            .flat_map(|stmt| {
                let (value, target) = self.statement_use_inputs(stmt);
                // The RHS runs before the target indices and store.
                let indices = target.into_iter().flat_map(place_indices).map(Some);
                std::iter::once(value).chain(indices)
            })
            .chain(block.tail.as_deref().map(Some))
    }
}
