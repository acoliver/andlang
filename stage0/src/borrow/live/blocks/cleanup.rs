//! Source-backed later-use evidence along cleanup paths.

use super::*;

pub(super) fn first_entry_input<'b>(
    mut stmts: impl Iterator<Item = &'b Stmt>,
    fallback: impl FnOnce() -> Option<&'b Expr>,
) -> Option<&'b Expr> {
    // Do not skip an evaluated statement to cite a later read.
    match stmts.find(|stmt| !matches!(stmt, Stmt::Defer(_) | Stmt::Let(_, None))) {
        Some(Stmt::Let(_, Some(value)) | Stmt::Expr(value)) => Some(value),
        // Assignment evaluates the RHS before the target place.
        Some(Stmt::Assign(_, value) | Stmt::CompoundAssign(_, _, value, _)) => Some(value),
        Some(Stmt::LetRef(_, place)) => first_reference_index(place),
        Some(_) => None,
        None => fallback(),
    }
}

pub(super) fn first_reference_index(place: &Place) -> Option<&Expr> {
    if !matches!(place.root, Root::Local(_)) {
        return None;
    }
    // Inline fields do not evaluate inputs. Stop at the first other projection.
    match place.path.iter().find(|proj| !matches!(proj, Proj::Field(_))) {
        Some(Proj::Index(index, _)) => Some(index),
        _ => None,
    }
}

impl Analyzer<'_> {
    pub(super) fn scan_tail_with_registered_defers(
        &mut self,
        stmts: &[Stmt],
        tail: &Expr,
        live: &mut LiveSet,
    ) {
        let base = self.enclosing_defers.len();
        self.enclosing_defers.extend(defers(stmts).cloned().map(std::rc::Rc::new));
        let depth = self.operand_places.len();
        self.snapshot_inputs(stmts, tail);
        self.scan_live_result(tail, live);
        self.operand_places.truncate(depth);
        self.enclosing_defers.truncate(base);
    }

    pub(in crate::borrow::live) fn scan_live_jump(
        &mut self,
        jump: CleanupJump,
        operand: Option<&Expr>,
        live: &mut LiveSet,
    ) {
        if operand.is_some_and(|value| self.scoped(value.ty)) && self.crosses_registered_defer(jump) {
            if let Some(result) = self.jump_result(operand, &[]) {
                self.scan_cleanup_path(CleanupPath { scopes: Vec::new(), result, operand, jump }, live);
                return;
            }
        }
        self.seed_cleanup_jump(jump, [], live);
        if let Some(operand) = operand {
            self.scan_live_result(operand, live);
        }
    }

    pub(super) fn seed_cleanup_jump(
        &mut self,
        jump: CleanupJump,
        result_uses: impl IntoIterator<Item = LiveUse>,
        live: &mut LiveSet,
    ) {
        let start = match jump {
            CleanupJump::Return => {
                live.clear();
                Some(0)
            }
            CleanupJump::Loop { id, continuing } => {
                *live = self.loop_target(id, continuing);
                self.live_loops.iter().rev().find(|target| target.id == id).map(|target| target.defer_base)
            }
        };
        // The payload must survive both the crossed and the local defers.
        live.extend(result_uses);
        if let Some(start) = start {
            self.scan_crossed_loop_defers(start, live);
        }
    }

    pub(super) fn crosses_registered_defer(&self, jump: CleanupJump) -> bool {
        let start = match jump {
            CleanupJump::Return => Some(0),
            CleanupJump::Loop { id, .. } => {
                self.live_loops.iter().rev().find(|target| target.id == id).map(|target| target.defer_base)
            }
        };
        start.is_some_and(|start| start < self.crossed_defer_end())
    }

    fn crossed_defer_end(&self) -> usize {
        self.live_loops.last().map_or(0, |target| target.defer_base).max(self.loop_input_defer_base)
    }

    fn scan_crossed_loop_defers(&mut self, start: usize, live: &mut LiveSet) {
        let end = self.crossed_defer_end();
        let crossed = self.enclosing_defers[start..end].to_vec();
        let mut successor = None;
        for block in &crossed {
            self.scan_cleanup_block(block, successor, live);
            successor = Some(block.as_ref());
        }
    }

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
        let mut uses = Vec::new();
        // Do not attach a successor read if this defer could bypass it.
        if !self.collect_block_entry_uses(block, &mut uses) {
            return;
        }
        uses.clear();
        self.collect_block_entry_uses(successor, &mut uses);
        self.record_prefix_uses(&mut uses);
    }

    // Returns whether the whole block was traversed, so callers can continue
    // past a nested block without walking its inputs again.
    fn collect_block_entry_uses(&self, block: &Block, uses: &mut Vec<(LiveSet, Span)>) -> bool {
        for input in self.block_witness_inputs(block) {
            let Some(expr) = input else { return false };
            if !self.collect_entry_input_uses(expr, uses) {
                return false;
            }
        }
        true
    }

    pub(super) fn collect_entry_input_uses(&self, expr: &Expr, uses: &mut Vec<(LiveSet, Span)>) -> bool {
        // Record only the inputs evaluated before a loop can start iterating.
        let loop_input = match &expr.kind {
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
            ExprKind::While(_, cond, _) => cond,
            _ => return self.collect_non_loop_input_uses(expr, uses),
        };
        self.collect_test_input_uses(loop_input, uses);
        false
    }

    pub(super) fn collect_ordered_input_uses<'b>(
        &self,
        inputs: impl IntoIterator<Item = &'b Expr>,
        uses: &mut Vec<(LiveSet, Span)>,
    ) -> bool {
        // An input that may not finish blocks evidence from subsequent inputs.
        inputs.into_iter().all(|input| self.collect_entry_input_uses(input, uses))
    }

    fn collect_non_loop_input_uses(&self, input: &Expr, uses: &mut Vec<(LiveSet, Span)>) -> bool {
        if let ExprKind::Block(block) = &input.kind {
            return self.collect_block_entry_uses(block, uses);
        }
        if let Some(reads) = self.linear_local_reads(input) {
            if !reads.is_empty() {
                uses.push((reads, input.loc.span));
            }
            return true;
        }
        // Selection evaluates the selector, but no individual arm is guaranteed.
        match &input.kind {
            ExprKind::If(..)
            | ExprKind::Match { .. }
            | ExprKind::Binary(BinOp::And | BinOp::Or, ..)
            | ExprKind::Is(..) => {
                self.collect_test_input_uses(input, uses);
                witness_falls_through(input)
            }
            ExprKind::Array(elements) | ExprKind::Tuple(elements) => {
                self.collect_ordered_input_uses(elements, uses) && input.ty != Ty::Never
            }
            ExprKind::Binary(_, left, right) if scalar(left.ty) && scalar(right.ty) => {
                self.collect_ordered_input_uses([left.as_ref(), right.as_ref()], uses)
                    && input.ty != Ty::Never
            }
            ExprKind::Unary(_, operand) | ExprKind::Convert(_, operand)
                if scalar(input.ty) && scalar(operand.ty) =>
            {
                self.collect_entry_input_uses(operand, uses)
            }
            ExprKind::Call(_, args) | ExprKind::GenericCall(_, _, args) if scalar_call_result(input.ty) => {
                self.collect_scalar_call_args(args, uses)
            }
            ExprKind::CallValue(callee, args) if scalar_call_result(input.ty) => {
                self.collect_entry_input_uses(callee, uses) && self.collect_scalar_call_args(args, uses)
            }
            ExprKind::FloatCall(_, values) | ExprKind::StrCall(_, values) => {
                self.collect_ordered_input_uses(values, uses) && input.ty != Ty::Never
            }
            ExprKind::Field(..) | ExprKind::Index(..) | ExprKind::Slice { .. } => {
                self.collect_projection_inputs(input, uses)
            }
            ExprKind::Intrinsic(crate::ir::Intrinsic::SliceContains, args) => match args.as_slice() {
                [CallArg::Borrow(base), CallArg::Borrow(needle)] => {
                    self.collect_ordered_input_uses([base, needle], uses) && input.ty != Ty::Never
                }
                _ => false,
            },
            ExprKind::Repeat(value, _) => {
                // Even a zero-length array evaluates its operand once.
                self.collect_entry_input_uses(value, uses) && input.ty != Ty::Never
            }
            ExprKind::Struct(_, fields) | ExprKind::Variant(_, _, fields) => {
                self.collect_ordered_input_uses(fields.iter().map(|(_, value)| value), uses)
                    && input.ty != Ty::Never
            }
            ExprKind::Format(parts) | ExprKind::Print(_, parts) | ExprKind::Panic(parts) => {
                self.collect_ordered_input_uses(parts.iter().filter_map(crate::ir::FmtPart::expr), uses)
                    && !matches!(input.kind, ExprKind::Panic(_))
            }
            ExprKind::Return(Some(value)) | ExprKind::Break(_, Some(value)) | ExprKind::Exit(value) => {
                self.collect_test_input_uses(value, uses);
                false
            }
            _ => false,
        }
    }

    fn collect_projection_inputs(&self, input: &Expr, uses: &mut Vec<(LiveSet, Span)>) -> bool {
        match &input.kind {
            ExprKind::Field(..) if scalar(input.ty) => match place_of(input) {
                Some(place) => {
                    self.owned_or_inline_place(&place)
                        && self.collect_ordered_input_uses(place_indices(&place), uses)
                }
                None => self.collect_entry_input_uses(field_base(input), uses),
            },
            ExprKind::Index(base, index) if matches!(base.ty, Ty::Slice(_)) => {
                self.collect_ordered_input_uses([base.as_ref(), index.as_ref()], uses)
                    && input.ty != Ty::Never
            }
            ExprKind::Index(base, index) if self.plain_array_read(base, input.ty) => {
                if let Some(place) = place_of(input) {
                    // Collect the indices of owned storage without treating the base as a value read.
                    (self.storage_root(&place, false).is_some()
                        || (scalar(input.ty) && self.owned_projection(&place)))
                        && self.collect_ordered_input_uses(place_indices(&place), uses)
                } else {
                    // A temporary array must be evaluated before its index.
                    self.collect_ordered_input_uses([base.as_ref(), index.as_ref()], uses)
                        && input.ty != Ty::Never
                }
            }
            ExprKind::Slice { base, lo, hi, .. }
                if matches!(base.ty, Ty::Str | Ty::String | Ty::Slice(_)) =>
            {
                self.collect_ordered_input_uses(
                    std::iter::once(base.as_ref()).chain(lo.as_deref()).chain(hi.as_deref()),
                    uses,
                ) && input.ty != Ty::Never
            }
            ExprKind::Slice { base, lo, hi, .. } if matches!(base.ty, Ty::Array(_)) => place_of(base)
                .is_some_and(|place| {
                    self.owned_or_inline_place(&place)
                        && self.collect_ordered_input_uses(
                            place_indices(&place).chain(lo.as_deref()).chain(hi.as_deref()),
                            uses,
                        )
                }),
            _ => false,
        }
    }

    fn owned_or_inline_place(&self, place: &Place) -> bool {
        self.storage_root(place, false).is_some() || self.owned_projection(place)
    }

    fn collect_scalar_call_args(&self, args: &[CallArg], uses: &mut Vec<(LiveSet, Span)>) -> bool {
        // Stop at arguments whose evaluation or retained borrow we do not model here.
        args.iter().all(|arg| match arg {
            CallArg::Borrow(value) | CallArg::Take(value) if scalar(value.ty) => {
                self.collect_entry_input_uses(value, uses)
            }
            _ => false,
        })
    }

    fn collect_test_input_uses(&self, input: &Expr, uses: &mut Vec<(LiveSet, Span)>) {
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
        self.collect_entry_input_uses(input, uses);
    }

    fn block_witness_inputs<'b>(&'b self, block: &'b Block) -> impl Iterator<Item = Option<&'b Expr>> + 'b {
        block
            .stmts
            .iter()
            // Neither an uninitialized declaration nor defer registration evaluates an input.
            .filter(|stmt| !matches!(stmt, Stmt::Let(_, None) | Stmt::Defer(_)))
            .flat_map(|stmt| {
                let (value, target) = self.statement_use_inputs(stmt);
                let is_ref = matches!(stmt, Stmt::LetRef(..));
                let value = match stmt {
                    Stmt::LetRef(_, place) => first_reference_index(place),
                    _ => value,
                };
                // The RHS runs before the target indices and store.
                let indices = target.into_iter().flat_map(place_indices).map(Some);
                // The rest of the reference place is not modeled as an input sequence.
                std::iter::once(value).chain(indices).chain(is_ref.then_some(None))
            })
            .chain(block.tail.as_deref().map(Some))
            // Do not propagate evidence past the block's deferred cleanup.
            .chain(defers(&block.stmts).next().map(|_| None))
    }
}
