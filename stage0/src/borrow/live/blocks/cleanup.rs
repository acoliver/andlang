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
        if !self.cleanup_inputs(block).all(|input| {
            input.is_some_and(|expr| test_falls_through(expr) || self.linear_local_reads(expr).is_some())
        }) {
            return;
        }
        let uses = self.cleanup_entry_uses(successor);
        self.record_prefix_uses(uses);
    }

    fn cleanup_entry_uses(&self, block: &Block) -> Vec<(LiveSet, Span)> {
        let mut uses = Vec::new();
        for expr in self.cleanup_inputs(block).map_while(|expr| expr) {
            if let Some(reads) = self.linear_local_reads(expr) {
                uses.push((reads, expr.loc.span));
                continue;
            }
            // Only the input before selection or the first iteration is guaranteed.
            let selector = match &expr.kind {
                ExprKind::Block(nested) => {
                    uses.extend(self.cleanup_entry_uses(nested));
                    if self.cleanup_block_falls_through(nested) {
                        continue;
                    }
                    break;
                }
                ExprKind::For { start, end, .. } => {
                    uses.extend(self.linear_prefix_uses([start.as_ref(), end.as_ref()].into_iter()));
                    break;
                }
                ExprKind::ForEach { src, .. } => match src {
                    IterSrc::Chars(text)
                    | IterSrc::Bytes(text)
                    | IterSrc::CharIndices(text)
                    | IterSrc::Lines(text) => text,
                    IterSrc::Split(text, sep) => {
                        uses.extend(self.linear_prefix_uses([text.as_ref(), sep.as_ref()].into_iter()));
                        break;
                    }
                    IterSrc::Elems(place, _, source) => {
                        uses.extend(self.element_input_uses(place, *source));
                        break;
                    }
                },
                ExprKind::If(cond, ..)
                | ExprKind::Match { scrutinee: cond, .. }
                | ExprKind::While(_, cond, _) => cond,
                ExprKind::Binary(BinOp::And | BinOp::Or, ..) | ExprKind::Is(..) => expr,
                _ => break,
            };
            let selector = first_test_operand(selector);
            uses.extend(self.linear_local_reads(selector).map(|reads| (reads, selector.loc.span)));
            if test_falls_through(expr) {
                continue;
            }
            break;
        }
        uses
    }

    fn cleanup_block_falls_through(&self, block: &Block) -> bool {
        self.cleanup_inputs(block).all(|input| {
            input.is_some_and(|expr| match &expr.kind {
                ExprKind::Block(nested) => self.cleanup_block_falls_through(nested),
                _ => test_falls_through(expr) || self.linear_local_reads(expr).is_some(),
            })
        })
    }

    fn cleanup_inputs<'b>(&'b self, block: &'b Block) -> impl Iterator<Item = Option<&'b Expr>> + 'b {
        block
            .stmts
            .iter()
            .flat_map(|stmt| {
                let (value, target) = self.statement_use_inputs(stmt);
                // The RHS runs before the target indices and store.
                let indices = target.into_iter().flat_map(|place| {
                    place.path.iter().filter_map(|proj| match proj {
                        Proj::Index(index, _) => Some(Some(index.as_ref())),
                        _ => None,
                    })
                });
                std::iter::once(value).chain(indices)
            })
            .chain(block.tail.as_deref().map(Some))
    }
}
