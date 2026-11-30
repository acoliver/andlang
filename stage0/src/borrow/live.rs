//! Last uses of immutable views in statement sequences and conditional arms.

mod loops;

use super::*;
use crate::ir::{BinOp, LoopId};
use std::borrow::Cow;

#[derive(Clone, Copy)]
enum LoopHead<'a> {
    Infinite,
    While(&'a Expr),
    Finite { var: LocalId, index: Option<LocalId>, source: Option<&'a IterSrc> },
}

#[derive(Clone, Copy, PartialEq, Eq, PartialOrd, Ord)]
enum LiveUse {
    Local(LocalId),
    Iterator(LoopId),
    SplitText(LoopId),
    Argument { slot: usize, owner: LocalId },
    FormattedView { slot: usize, owner: LocalId },
    AggregateMember { slot: usize, owner: LocalId },
    StringSlice { slot: usize, owner: LocalId },
    IndexedSlice { slot: usize, owner: LocalId },
    ArraySubview { slot: usize, owner: LocalId },
}

type LiveSet = BTreeSet<LiveUse>;

pub(super) struct LoopTargets {
    id: LoopId,
    head: LiveSet,
    exit: LiveSet,
    source: Option<(LocalId, Origins)>,
}

impl Analyzer<'_> {
    pub(super) fn check_live_borrows(&mut self, body: &Block) {
        if self.reported {
            return;
        }
        self.scan_live_block(body, &mut BTreeSet::new());
    }

    fn scan_live_block(&mut self, body: &Block, live: &mut LiveSet) {
        if let Some(tail) = &body.tail {
            self.scan_live_result(tail, live);
        }
        for stmt in body.stmts.iter().rev() {
            if self.reported {
                return;
            }
            self.scan_live_stmt(stmt, live);
        }
    }

    fn scan_live_stmt(&mut self, stmt: &Stmt, live: &mut LiveSet) {
        match stmt {
            Stmt::Expr(e) => self.scan_live_result(e, live),
            Stmt::Let(id, init) => {
                live.remove(&LiveUse::Local(*id));
                if let Some(e) = init {
                    self.scan_live_result(e, live);
                }
            }
            Stmt::Assign(p, value) => self.scan_live_assignment(p, value, value.loc.span, live),
            Stmt::CompoundAssign(p, _, value, loc) => self.scan_live_assignment(p, value, loc.span, live),
            Stmt::LetRef(id, p) => {
                if live.remove(&LiveUse::Local(*id)) && self.tracks_alias(*id) {
                    if let Some(root) = self.inline_alias_root(p) {
                        live.insert(LiveUse::Local(root));
                    }
                }
                live.extend(self.alias_initializer_source(p).map(LiveUse::Local));
                self.scan_live_indices(p, live);
            }
            // Deferred execution is not modeled yet.
            Stmt::Defer(_) => live.clear(),
        }
    }

    fn scan_live_assignment(&mut self, p: &Place, value: &Expr, span: Span, live: &mut LiveSet) {
        // Forward order is value, target indices, then store.
        if value.ty == Ty::Never {
            live.clear();
        } else {
            self.check_live_store(p, span, live);
            // A store through a borrow still needs the referent.
            live.extend(self.reborrow_local(p).map(LiveUse::Local));
            self.scan_live_indices(p, live);
        }
        if !self.reported {
            self.scan_live_result(value, live);
        }
    }

    fn scan_live_indices(&mut self, p: &Place, live: &mut LiveSet) {
        for projection in p.path.iter().rev() {
            if self.reported {
                break;
            }
            if let Proj::Index(index, _) = projection {
                self.scan_live_result(index, live);
            }
        }
    }

    fn scan_live_result(&mut self, e: &Expr, live: &mut LiveSet) {
        match &e.kind {
            ExprKind::Return(value) => self.scan_live_terminator(value.as_deref(), live),
            ExprKind::Exit(code) => self.scan_live_terminator(Some(code), live),
            ExprKind::Block(block) => self.scan_live_block(block, live),
            ExprKind::If(cond, then, otherwise) => {
                self.scan_live_if(cond, then, otherwise.as_ref(), live);
            }
            ExprKind::Match { scrutinee, arms, .. } => {
                self.scan_live_match(scrutinee, arms, live);
            }
            ExprKind::Is(value, pat, _) => {
                kill_pattern_bindings(pat, live);
                self.scan_live_result(value, live);
            }
            ExprKind::Binary(BinOp::And | BinOp::Or, left, right) => {
                // The right operand may be skipped. Its reads are live
                // before the left operand, not after the right operand.
                let mut right_live = live.clone();
                self.scan_live_result(right, &mut right_live);
                if !self.reported {
                    live.extend(right_live);
                    self.scan_live_result(left, live);
                }
            }
            ExprKind::Unary(_, operand) | ExprKind::Convert(_, operand)
                if scalar(e.ty) && scalar(operand.ty) =>
            {
                self.scan_live_result(operand, live);
            }
            ExprKind::Binary(_, left, right) if scalar(left.ty) && scalar(right.ty) => {
                // A scalar result does not retain any borrow made while
                // evaluating that operand.
                self.scan_live_result(right, live);
                if !self.reported {
                    self.scan_live_result(left, live);
                }
            }
            ExprKind::Call(id, args) | ExprKind::GenericCall(id, _, args)
                if scalar_call_result(self.p.fns[*id].ret)
                    && args.iter().all(|arg| self.ordered_arg(arg)) =>
            {
                self.scan_ordered_call(e, args, live);
            }
            ExprKind::CallValue(callee, args)
                if matches!(callee.ty, Ty::Fn(id) if scalar_call_result(self.p.fn_types[id as usize].ret))
                    && args.iter().all(|arg| self.ordered_arg(arg)) =>
            {
                self.scan_ordered_call(e, args, live);
                // The callee expression is evaluated before the arguments.
                if !self.reported {
                    self.scan_live_result(callee, live);
                }
            }
            ExprKind::While(id, cond, body) => self.scan_live_loop(*id, LoopHead::While(cond), body, live),
            ExprKind::Loop(id, body) => self.scan_live_loop(*id, LoopHead::Infinite, body, live),
            ExprKind::For { id, var, start, end, body, .. } => {
                self.scan_live_loop(
                    *id,
                    LoopHead::Finite { var: *var, index: None, source: None },
                    body,
                    live,
                );
                // Range bounds run once, in source order, before the loop.
                self.scan_live_result(end, live);
                self.scan_live_result(start, live);
            }
            ExprKind::ForEach { id, index, var, src, body } => {
                let kind = LoopHead::Finite { var: *var, index: *index, source: Some(src) };
                self.scan_live_loop(*id, kind, body, live);
                // The iterator is not live until its source is evaluated.
                live.remove(&LiveUse::Iterator(*id));
                if !self.reported {
                    self.scan_iteration_source(*id, src, live);
                }
            }
            ExprKind::Break(id, value) => {
                *live = self.loop_target(*id, false);
                if let Some(value) = value {
                    self.scan_live_result(value, live);
                }
            }
            ExprKind::Continue(id) => *live = self.loop_target(*id, true),
            _ => self.scan_live_aggregate_or_linear(e, live),
        }
    }

    fn scan_live_terminator(&mut self, operand: Option<&Expr>, live: &mut LiveSet) {
        // Execution skips later statements, but still evaluates the operand.
        live.clear();
        if let Some(operand) = operand {
            self.scan_live_result(operand, live);
        }
    }

    fn scan_live_aggregate_or_linear(&mut self, e: &Expr, live: &mut LiveSet) {
        match &e.kind {
            ExprKind::AddrOf(place, _) if self.reborrow_local(place).is_some() => {
                self.scan_place_use(place, live);
            }
            ExprKind::Field(..) if scalar(e.ty) => self.scan_scalar_field(e, live),
            ExprKind::Intrinsic(crate::ir::Intrinsic::SliceContains, args) => match args.as_slice() {
                [CallArg::Borrow(base), CallArg::Borrow(needle)] if scalar(needle.ty) => {
                    self.scan_view_index(e, base, needle, live)
                }
                _ => self.scan_linear_result(e, live),
            },
            ExprKind::StrCall(crate::ir::StrFn::ByteAt, args) => {
                self.scan_view_index(e, &args[0], &args[1], live);
            }
            ExprKind::Index(base, index) if matches!(base.ty, Ty::Slice(_)) => {
                self.scan_view_index(e, base, index, live);
            }
            ExprKind::Index(base, index) => {
                let place = place_of(e);
                if let Some(place) = place.as_ref().filter(|p| {
                    self.storage_root(p, false).is_some()
                        || (scalar(e.ty) && self.ordered_scalar_projection(p))
                }) {
                    self.scan_place_use(place, live);
                } else if place.is_none() && self.plain_array_read(base, e.ty) {
                    // The array temporary does not carry borrows into the index.
                    self.scan_live_result(index, live);
                    if !self.reported {
                        self.scan_live_result(base, live);
                    }
                } else {
                    self.scan_linear_result(e, live);
                }
            }
            ExprKind::Slice { base, .. } if matches!(base.ty, Ty::Str | Ty::Slice(_)) => {
                self.scan_local_subview(e, base, live);
            }
            ExprKind::Slice { base, .. } if base.ty == Ty::String => {
                self.scan_string_slice(e, live);
            }
            ExprKind::Slice { base, .. } if matches!(base.ty, Ty::Array(_)) => {
                if let Some(place) = place_of(base)
                    .filter(|p| self.ordered_stable_place(p) || self.slice_backing_source(p).is_some())
                {
                    live.extend(self.reborrow_local(&place).map(LiveUse::Local));
                    self.scan_inline_view(e, &place, live);
                } else if let Some((_, place)) = self.direct_borrow_source(e) {
                    // The fixed-array pointer is formed only after the bounds.
                    self.scan_inline_view(e, &place, live);
                } else {
                    self.scan_linear_result(e, live);
                }
            }
            ExprKind::Format(parts) | ExprKind::Print(_, parts) | ExprKind::Panic(parts)
                if parts
                    .iter()
                    .filter_map(crate::ir::FmtPart::expr)
                    .all(|v| self.ordered_member(v, true)) =>
            {
                if matches!(e.kind, ExprKind::Panic(_)) {
                    live.clear();
                }
                let values = parts.iter().rev().filter_map(crate::ir::FmtPart::expr);
                self.scan_retained_values(values, true, live);
            }
            ExprKind::Repeat(value, _) if scalar(value.ty) => {
                // The operand runs once, even for an empty array.
                self.scan_live_result(value, live);
            }
            ExprKind::Tuple(values) | ExprKind::Array(values)
                if values.iter().all(|v| self.ordered_member(v, false)) =>
            {
                self.scan_retained_values(values.iter().rev(), false, live);
            }
            ExprKind::Struct(_, fields) | ExprKind::Variant(_, _, fields)
                if fields.iter().all(|(_, v)| self.ordered_member(v, false)) =>
            {
                self.scan_retained_values(fields.iter().rev().map(|(_, v)| v), false, live);
            }
            _ => self.scan_linear_result(e, live),
        }
    }

    fn plain_array_read(&self, base: &Expr, element: Ty) -> bool {
        matches!(base.ty, Ty::Array(_)) && !self.scoped(base.ty) && self.p.is_copy(element)
    }

    fn owned_projection(&self, place: &Place) -> bool {
        self.storage_root(place, true).is_some_and(|id| !self.scoped(self.f.locals[id].ty))
    }

    pub(super) fn stable_ref_projection(&self, place: &Place) -> Option<LocalId> {
        let id = self.storage_root(place, true)?;
        let local = &self.f.locals[id];
        (local.kind == LocalKind::Const && !self.alias[id] && matches!(local.ty, Ty::Ref(_))).then_some(id)
    }

    pub(super) fn alias_initializer_source(&self, place: &Place) -> Option<LocalId> {
        if place.path.is_empty() {
            return self.stable_ref_projection(place);
        }
        self.stable_ref_projection(place).or_else(|| self.slice_place_backing(place).map(|(id, _)| id))
    }

    fn borrowed_place_local(&self, place: &Place) -> Option<LocalId> {
        self.definite_alias(place).or_else(|| self.stable_ref_projection(place))
    }

    fn reborrow_local(&self, place: &Place) -> Option<LocalId> {
        self.borrowed_place_local(place).or_else(|| self.slice_place_backing(place).map(|(id, _)| id))
    }

    fn ordered_scalar_projection(&self, place: &Place) -> bool {
        self.owned_projection(place)
            || self.stable_ref_projection(place).is_some()
            || self.slice_place_backing(place).is_some()
    }

    fn scan_place_use(&mut self, place: &Place, live: &mut LiveSet) {
        live.extend(self.reborrow_local(place).map(LiveUse::Local));
        self.scan_live_indices(place, live);
    }

    fn scan_scalar_field(&mut self, e: &Expr, live: &mut LiveSet) {
        let mut base = e;
        while let ExprKind::Field(parent, _) = &base.kind {
            base = parent;
        }
        if matches!(base.kind, ExprKind::Struct(..) | ExprKind::Tuple(..))
            || matches!(&base.kind, ExprKind::Index(array, _) if self.plain_array_read(array, base.ty) && place_of(base).is_none())
            || matches!(
                base.kind,
                ExprKind::Block(_) | ExprKind::If(..) | ExprKind::Match { .. } | ExprKind::Loop(..)
            )
        {
            self.scan_live_result(base, live);
            return;
        }
        let indexed_place = place_of(e).filter(|place| {
            place.path.iter().any(|p| matches!(p, Proj::Index(..))) && self.ordered_scalar_projection(place)
        });
        if let Some(place) = indexed_place {
            self.scan_place_use(&place, live);
        } else {
            self.scan_linear_result(e, live);
        }
    }

    fn stable_view_local(&self, id: LocalId, ty: Ty) -> Option<LocalId> {
        let id = if self.alias[id] { self.alias_storage[id]? } else { id };
        let local = &self.f.locals[id];
        (local.kind == LocalKind::Const && local.ty == ty).then_some(id)
    }

    pub(super) fn stable_view_base(&self, base: &Expr) -> Option<LocalId> {
        match (&base.kind, base.ty) {
            (ExprKind::Local(id), ty @ (Ty::Slice(_) | Ty::Str)) => self.stable_view_local(*id, ty),
            (ExprKind::Deref(_), Ty::Slice(_) | Ty::Str) => self.stable_ref_projection(&place_of(base)?),
            _ => None,
        }
    }

    fn scan_view_index(&mut self, e: &Expr, base: &Expr, index: &Expr, live: &mut LiveSet) {
        if let Some(id) = self.retained_view_local(base) {
            live.insert(LiveUse::Local(id));
            self.scan_ordered_values([index, base].into_iter(), live);
        } else if let Some((owner, place, source)) = self.direct_slice_chain(base) {
            // The first slice captures the array pointer; subsequent bounds and
            // the final index still need that storage.
            let usage = LiveUse::IndexedSlice { slot: self.capture_slots, owner };
            self.capture_slots += 1;
            live.insert(usage);
            self.scan_live_result(index, live);
            self.scan_slice_chain(usage, &place, base, source, live);
            self.capture_slots -= 1;
        } else {
            self.scan_linear_result(e, live);
        }
    }

    fn scan_slice_chain(
        &mut self,
        usage: LiveUse,
        place: &Place,
        mut view: &Expr,
        source: &Expr,
        live: &mut LiveSet,
    ) {
        while !std::ptr::eq(view, source) {
            self.scan_slice_bounds(view, live);
            let ExprKind::Slice { base, .. } = &view.kind else { unreachable!() };
            view = base;
        }
        let slice = matches!(source.kind, ExprKind::Slice { .. }).then_some(source);
        self.scan_direct_borrow(usage, place, slice, live);
    }

    fn direct_slice_chain<'b>(&self, mut view: &'b Expr) -> Option<(LocalId, Cow<'b, Place>, &'b Expr)> {
        while let ExprKind::Slice { base, .. } = &view.kind {
            if matches!(base.ty, Ty::Array(_) | Ty::String) {
                let (owner, place) = self.direct_borrow_source(view)?;
                return Some((owner, place, view));
            }
            view = base;
        }
        if matches!(view.kind, ExprKind::Intrinsic(crate::ir::Intrinsic::StringAsStr, _)) {
            let (owner, place) = self.direct_borrow_source(view)?;
            return Some((owner, place, view));
        }
        None
    }

    fn scan_local_subview(&mut self, view: &Expr, base: &Expr, live: &mut LiveSet) {
        let Some(id) = self.subview_local(view) else {
            if let Some((owner, place, source)) = self.direct_slice_chain(view) {
                // The source view has captured its pointer before the subview bounds.
                let slot = self.capture_slots;
                let usage = if view.ty == Ty::Str {
                    LiveUse::StringSlice { slot, owner }
                } else {
                    LiveUse::ArraySubview { slot, owner }
                };
                self.capture_slots += 1;
                live.insert(usage);
                self.scan_slice_chain(usage, &place, view, source, live);
                self.capture_slots -= 1;
            } else {
                self.scan_linear_result(view, live);
            }
            return;
        };
        // The saved base still points into its owner while the bounds run.
        live.insert(LiveUse::Local(id));
        self.scan_slice_bounds(view, live);
        if !self.reported {
            self.scan_live_result(base, live);
        }
    }

    fn scan_string_slice(&mut self, view: &Expr, live: &mut LiveSet) {
        let ExprKind::Slice { base, .. } = &view.kind else { unreachable!() };
        if let Some(place) = place_of(base) {
            if let Some(id) = self.borrowed_place_local(&place) {
                live.insert(LiveUse::Local(id));
                self.scan_inline_view(view, &place, live);
                return;
            }
        }
        let Some((owner, place)) = self.direct_borrow_source(view) else {
            self.scan_linear_result(view, live);
            return;
        };
        let usage = LiveUse::StringSlice { slot: self.capture_slots, owner };
        self.capture_slots += 1;
        live.insert(usage);
        self.scan_direct_borrow(usage, &place, Some(view), live);
        self.capture_slots -= 1;
    }

    fn scan_retained_values<'e>(
        &mut self,
        values: impl Iterator<Item = &'e Expr>,
        formatting: bool,
        live: &mut LiveSet,
    ) {
        let values: Vec<_> = values.map(|v| (v, self.direct_member_view(v, formatting))).collect();
        let start = self.capture_slots;
        self.capture_slots += values.len();
        let captured = |i, owner| {
            let slot = start + i;
            if formatting {
                LiveUse::FormattedView { slot, owner }
            } else {
                LiveUse::AggregateMember { slot, owner }
            }
        };
        // Rendering or assembly still needs the views after evaluation.
        live.extend(values.iter().enumerate().filter_map(|(i, (value, direct))| {
            direct
                .as_ref()
                .map(|(owner, ..)| captured(i, *owner))
                .or_else(|| self.retained_view_local(value).map(LiveUse::Local))
        }));
        for (i, (value, direct)) in values.into_iter().enumerate() {
            if let Some((owner, place, _, source)) = direct {
                self.scan_captured_value(captured(i, owner), &place, value, source, live);
            } else if !self.reported {
                self.scan_live_result(value, live);
            }
        }
        self.capture_slots = start;
    }

    fn direct_member_view<'b>(
        &self,
        value: &'b Expr,
        formatting: bool,
    ) -> Option<(LocalId, Cow<'b, Place>, &'b Expr, Option<&'b Expr>)> {
        if matches!(value.ty, Ty::Str | Ty::Slice(_)) || (!formatting && matches!(value.ty, Ty::Ref(_))) {
            self.direct_value_borrow(value)
        } else {
            None
        }
    }

    fn ordered_member(&self, value: &Expr, formatting: bool) -> bool {
        self.ordered_value(value)
            || self.direct_member_view(value, formatting).is_some()
            || (!formatting
                && !self.scoped(value.ty)
                && match &value.kind {
                    ExprKind::Struct(_, fields) => fields.iter().all(|(_, v)| self.ordered_member(v, false)),
                    ExprKind::Tuple(values) | ExprKind::Array(values) => {
                        values.iter().all(|v| self.ordered_member(v, false))
                    }
                    _ => false,
                })
    }

    fn scan_ordered_values<'e>(
        &mut self,
        reverse_values: impl Iterator<Item = &'e Expr>,
        live: &mut LiveSet,
    ) {
        for value in reverse_values {
            if self.reported {
                break;
            }
            self.scan_live_result(value, live);
        }
    }

    fn scan_live_if(&mut self, cond: &Expr, then: &Block, otherwise: Option<&Block>, live: &mut LiveSet) {
        // Both arms start with the uses after the if. Uses in one
        // arm must not constrain mutations in the other.
        let mut then_live = live.clone();
        self.scan_live_block(then, &mut then_live);
        if !self.reported {
            if let Some(otherwise) = otherwise {
                self.scan_live_block(otherwise, live);
            }
            live.extend(then_live);
            self.scan_live_result(cond, live);
        }
    }

    fn scan_ordered_call(&mut self, call: &Expr, args: &[CallArg], live: &mut LiveSet) {
        // The mutable argument is used by the call, after all scalar
        // arguments have been evaluated. Same-call overlap is checked separately.
        self.check_live_mut_args(call, live);
        // The argument retains the borrows of the scoped value, whether
        // it is borrowed, copied, or moved.
        live.extend(args.iter().filter_map(|arg| self.retained_view_arg(arg)).map(LiveUse::Local));
        // Distinct slots keep repeated borrows of one owner independent,
        // even across nested calls. A borrow begins at its own argument.
        let start = self.capture_slots;
        self.capture_slots += args.len();
        let captured = |i, owner| LiveUse::Argument { slot: start + i, owner };
        live.extend(
            args.iter().enumerate().filter_map(|(i, arg)| {
                self.direct_argument_borrow(arg).map(|(owner, ..)| captured(i, owner))
            }),
        );
        for (i, arg) in args.iter().enumerate().rev() {
            if let Some((owner, place, value, source)) = self.direct_argument_borrow(arg) {
                self.scan_captured_value(captured(i, owner), &place, value, source, live);
                continue;
            }
            if self.reported {
                continue;
            }
            if let Some((place, backing)) = self.borrowed_array_place(arg) {
                live.insert(LiveUse::Local(backing));
                self.scan_live_indices(&place, live);
                continue;
            }
            match arg {
                CallArg::Borrow(value) | CallArg::Take(value) => self.scan_live_result(value, live),
                CallArg::Mut(place, _) => self.scan_live_indices(place, live),
                CallArg::MutView(view, place, _) => self.scan_inline_view(view, place, live),
            }
        }
        self.capture_slots = start;
    }

    fn scan_captured_value(
        &mut self,
        usage: LiveUse,
        place: &Place,
        value: &Expr,
        source: Option<&Expr>,
        live: &mut LiveSet,
    ) {
        if let Some(source) = source {
            self.scan_slice_chain(usage, place, value, source, live);
        } else {
            let slice = matches!(value.kind, ExprKind::Slice { .. }).then_some(value);
            self.scan_direct_borrow(usage, place, slice, live);
        }
    }

    fn scan_direct_borrow(
        &mut self,
        usage: LiveUse,
        place: &Place,
        slice: Option<&Expr>,
        live: &mut LiveSet,
    ) {
        // String slicing saves the buffer before evaluating bounds, while
        // fixed-array slicing obtains its pointer after evaluating them.
        let captures_before_bounds = slice.is_some() && self.p.place_ty(self.f, place) == Ty::String;
        if !captures_before_bounds {
            live.remove(&usage);
        }
        if let Some(view) = slice {
            self.scan_slice_bounds(view, live);
        }
        live.remove(&usage);
        self.scan_live_indices(place, live);
    }

    fn direct_argument_borrow<'b>(
        &self,
        arg: &'b CallArg,
    ) -> Option<(LocalId, Cow<'b, Place>, &'b Expr, Option<&'b Expr>)> {
        let (CallArg::Borrow(value) | CallArg::Take(value)) = arg else { return None };
        // Borrowed arrays capture an address after the place indices run.
        if matches!(arg, CallArg::Borrow(_)) && matches!(value.ty, Ty::Array(_)) {
            let place = place_of(value)?;
            let root = self.storage_root(&place, true)?;
            return Some((self.whole_owner(&Place::local(root))?, Cow::Owned(place), value, None));
        }
        self.direct_value_borrow(value)
    }

    fn direct_value_borrow<'b>(
        &self,
        value: &'b Expr,
    ) -> Option<(LocalId, Cow<'b, Place>, &'b Expr, Option<&'b Expr>)> {
        if let Some((owner, place)) = self.direct_borrow_source(value) {
            return Some((owner, place, value, None));
        }
        let (owner, place, source) = self.direct_slice_chain(value)?;
        Some((owner, place, value, Some(source)))
    }

    fn direct_borrow_source<'b>(&self, value: &'b Expr) -> Option<(LocalId, Cow<'b, Place>)> {
        let place = match &value.kind {
            ExprKind::AddrOf(place, _) => Cow::Borrowed(place),
            ExprKind::Intrinsic(crate::ir::Intrinsic::StringAsStr, args) => {
                let [CallArg::Borrow(base)] = args.as_slice() else { return None };
                Cow::Owned(place_of(base)?)
            }
            ExprKind::Slice { base, .. } if matches!(base.ty, Ty::Array(_) | Ty::String) => {
                Cow::Owned(place_of(base)?)
            }
            _ => return None,
        };
        let root = self.storage_root(&place, true)?;
        let owner = self.whole_owner(&Place::local(root))?;
        Some((owner, place))
    }

    fn scan_inline_view(&mut self, view: &Expr, place: &Place, live: &mut LiveSet) {
        self.scan_slice_bounds(view, live);
        // Walk only the place indices, not the duplicate base expression.
        self.scan_live_indices(place, live);
    }

    fn scan_slice_bounds(&mut self, view: &Expr, live: &mut LiveSet) {
        let ExprKind::Slice { lo, hi, .. } = &view.kind else { unreachable!() };
        self.scan_ordered_values(hi.iter().chain(lo.iter()).map(Box::as_ref), live);
    }

    fn ordered_arg(&self, arg: &CallArg) -> bool {
        match arg {
            CallArg::Borrow(value) | CallArg::Take(value) => {
                scalar(value.ty)
                    || self.retained_view_arg(arg).is_some()
                    || self.direct_argument_borrow(arg).is_some()
            }
            CallArg::Mut(place, _) => self.ordered_stable_place(place) || self.mutable_arg_use(arg).is_some(),
            CallArg::MutView(view, place, _) => {
                matches!(view.kind, ExprKind::Slice { .. })
                    && self.ordered_stable_place(place)
                    && matches!(self.p.place_ty(self.f, place), Ty::Array(_))
            }
        }
    }

    fn ordered_stable_place(&self, place: &Place) -> bool {
        self.storage_root(place, false).is_some() || self.stable_ref_projection(place).is_some()
    }

    // Borrow parameters take arrays by address, even when the elements are Copy.
    fn borrowed_array_place(&self, arg: &CallArg) -> Option<(Place, LocalId)> {
        let CallArg::Borrow(value) = arg else { return None };
        if !matches!(value.ty, Ty::Array(_)) {
            return None;
        }
        let place = place_of(value)?;
        let backing = self.borrowed_place_local(&place).or_else(|| self.slice_backing_source(&place))?;
        Some((place, backing))
    }

    fn retained_view_arg(&self, arg: &CallArg) -> Option<LocalId> {
        if let Some((_, backing)) = self.borrowed_array_place(arg) {
            return Some(backing);
        }
        match arg {
            CallArg::Borrow(value) | CallArg::Take(value) => self.retained_view_local(value),
            _ => self.mutable_arg_use(arg),
        }
    }

    fn mutable_arg_use(&self, arg: &CallArg) -> Option<LocalId> {
        match arg {
            CallArg::Mut(place, _) => self.reborrow_local(place),
            CallArg::MutView(_, place, _) => self.borrowed_place_local(place),
            _ => None,
        }
    }

    fn tracks_alias(&self, id: LocalId) -> bool {
        self.alias_storage[id].is_some() || self.alias_borrow_source[id].is_some()
    }

    fn definite_alias(&self, place: &Place) -> Option<LocalId> {
        self.inline_alias_root(place).filter(|&id| self.tracks_alias(id))
    }

    fn ordered_value(&self, value: &Expr) -> bool {
        scalar(value.ty) || self.retained_view_local(value).is_some()
    }

    fn retained_view_local(&self, value: &Expr) -> Option<LocalId> {
        if matches!(value.kind, ExprKind::Slice { .. }) {
            return self.subview_local(value);
        }
        if let ExprKind::AddrOf(place, _) = &value.kind {
            return self.reborrow_local(place);
        }
        self.retained_view_base(value).or_else(|| self.stable_view_base(value))
    }

    pub(super) fn stable_as_str_source(&self, value: &Expr) -> Option<LocalId> {
        let ExprKind::Intrinsic(crate::ir::Intrinsic::StringAsStr, args) = &value.kind else {
            return None;
        };
        let [CallArg::Borrow(base)] = args.as_slice() else { return None };
        self.borrowed_place_local(&place_of(base)?)
    }

    fn retained_view_base(&self, value: &Expr) -> Option<LocalId> {
        if let Some(source) = self.stable_as_str_source(value) {
            return Some(source);
        }
        let id = match (&value.kind, value.ty) {
            (ExprKind::Local(id), ty) if !matches!(ty, Ty::Fn(_)) && self.scoped(ty) => *id,
            (ExprKind::Move(place), ty) if place.path.is_empty() && self.scoped(ty) => {
                let Root::Local(id) = place.root else { return None };
                id
            }
            _ => return None,
        };
        (self.f.locals[id].kind == LocalKind::Const && !self.alias[id]).then_some(id)
    }

    pub(super) fn subview_local(&self, mut view: &Expr) -> Option<LocalId> {
        // Each subview carries the same borrow, but its bounds still run.
        while let ExprKind::Slice { base, .. } = &view.kind {
            if matches!(base.ty, Ty::Array(_)) {
                return self.reborrow_local(&place_of(base)?);
            }
            if base.ty == Ty::String {
                return self.borrowed_place_local(&place_of(base)?);
            }
            if !matches!(base.ty, Ty::Str | Ty::Slice(_)) {
                return None;
            }
            view = base;
        }
        self.retained_view_base(view).or_else(|| self.stable_view_base(view))
    }

    fn scan_live_match(&mut self, scrutinee: &Expr, arms: &[crate::ir::Arm], live: &mut LiveSet) {
        let mut joined = BTreeSet::new();
        for arm in arms.iter().rev() {
            let mut arm_live = live.clone();
            self.scan_live_result(&arm.body, &mut arm_live);
            if self.reported {
                return;
            }
            if let Some(guard) = &arm.guard {
                // A failed guard continues with later arms, but the body
                // only runs on success and never falls through to them.
                arm_live.extend(joined.iter().copied());
                self.scan_live_result(guard, &mut arm_live);
                if self.reported {
                    return;
                }
            }
            kill_pattern_bindings(&arm.pat, &mut arm_live);
            joined.extend(arm_live);
        }
        *live = joined;
        self.scan_live_result(scrutinee, live);
    }

    fn scan_linear_result(&mut self, e: &Expr, live: &mut LiveSet) {
        let mut reads = BTreeSet::new();
        if self.collect_view_reads(e, &mut reads) {
            self.check_live_expr(e, live);
            live.extend(reads);
        } else {
            live.clear();
        }
    }

    fn collect_view_reads(&self, e: &Expr, reads: &mut LiveSet) -> bool {
        if e.ty == Ty::Never
            || matches!(
                e.kind,
                ExprKind::Block(_)
                    | ExprKind::If(..)
                    | ExprKind::Match { .. }
                    | ExprKind::Is(..)
                    | ExprKind::Loop(..)
                    | ExprKind::While(..)
                    | ExprKind::For { .. }
                    | ExprKind::ForEach { .. }
                    | ExprKind::Return(_)
                    | ExprKind::Break(..)
                    | ExprKind::Continue(_)
                    | ExprKind::Exit(_)
                    | ExprKind::Panic(_)
                    | ExprKind::Closure { .. }
                    | ExprKind::Binary(BinOp::And | BinOp::Or, ..)
            )
        {
            return false;
        }
        reads.extend(self.stable_view_base(e).map(LiveUse::Local));
        // Move checking rewrites reads of consumed non-Copy bindings.
        let read = match &e.kind {
            ExprKind::Local(id) => Some(*id),
            ExprKind::AddrOf(place, _) => self.reborrow_local(place),
            ExprKind::Move(p) | ExprKind::Take(p) if p.path.is_empty() => match p.root {
                Root::Local(id) => Some(id),
                Root::Static(_) => None,
            },
            _ => None,
        };
        if let Some(id) = read {
            if self.tracks_alias(id) || (self.f.locals[id].kind == LocalKind::Const && self.scoped(e.ty)) {
                reads.insert(LiveUse::Local(id));
            }
        }
        if let Some(args) = call_args(e) {
            reads.extend(args.iter().filter_map(|arg| self.mutable_arg_use(arg)).map(LiveUse::Local));
        }
        let mut linear = true;
        e.for_each_child(&mut |child| linear = linear && self.collect_view_reads(child, reads));
        linear
    }

    fn live_borrow_of(&self, p: &Place, live: &LiveSet) -> Option<(&str, Cow<'_, str>)> {
        let owner = self.whole_owner(p)?;
        let borrower = live.iter().find_map(|&use_| self.borrower_name(use_, owner))?;
        Some((&self.f.locals[owner].name, borrower))
    }

    fn borrower_name(&self, use_: LiveUse, owner: LocalId) -> Option<Cow<'_, str>> {
        let local_name = |id: LocalId| Cow::Owned(format!("`{}`", self.f.locals[id].name));
        match use_ {
            LiveUse::Local(id) => self.alias_storage[id]
                .map_or_else(
                    || self.borrows_owner(self.alias_borrow_source[id].unwrap_or(id), owner),
                    |root| root == owner,
                )
                .then(|| local_name(id)),
            LiveUse::Argument { owner: captured, .. } => {
                (captured == owner).then_some(Cow::Borrowed("an earlier argument"))
            }
            LiveUse::FormattedView { owner: captured, .. } => {
                (captured == owner).then_some(Cow::Borrowed("an earlier interpolation part"))
            }
            LiveUse::AggregateMember { owner: captured, .. } => {
                (captured == owner).then_some(Cow::Borrowed("an aggregate member"))
            }
            LiveUse::StringSlice { owner: captured, .. } => {
                (captured == owner).then_some(Cow::Borrowed("the string slice"))
            }
            LiveUse::IndexedSlice { owner: captured, .. } => {
                (captured == owner).then_some(Cow::Borrowed("the indexed slice"))
            }
            LiveUse::ArraySubview { owner: captured, .. } => {
                (captured == owner).then_some(Cow::Borrowed("the array subview"))
            }
            LiveUse::SplitText(id) => {
                let (_, origins) = self.prepared_split.iter().rev().find(|(key, _)| *key == id)?;
                (origins.contains(&Origin::Local(owner)) || origins.contains(&Origin::Param(owner)))
                    .then_some(Cow::Borrowed("the split input"))
            }
            LiveUse::Iterator(id) => {
                let target = self.live_loops.iter().rev().find(|target| target.id == id)?;
                let (var, origins) = target.source.as_ref()?;
                if !origins.contains(&Origin::Local(owner)) && !origins.contains(&Origin::Param(owner)) {
                    return None;
                }
                // Keep the element name when it borrows the same owner.
                Some(if self.borrows_owner(*var, owner) {
                    local_name(*var)
                } else {
                    Cow::Borrowed("the iterator")
                })
            }
        }
    }

    fn check_live_expr(&mut self, e: &Expr, live: &LiveSet) {
        if self.reported || live.is_empty() {
            return;
        }
        if let ExprKind::Move(p) | ExprKind::Take(p) = &e.kind {
            if let Some((owner, view)) = self.live_borrow_of(p, live) {
                self.error(
                    "E0603",
                    e.loc.span,
                    format!("cannot move `{owner}` while {view} still borrows it"),
                    "use the view for the last time before moving its owner",
                );
                return;
            }
        }
        e.for_each_child(&mut |child| self.check_live_expr(child, live));
        if !self.reported {
            self.check_live_mut_args(e, live);
        }
    }

    fn check_live_store(&mut self, p: &Place, span: Span, live: &LiveSet) {
        if let Some((owner, view)) = self.live_borrow_of(p, live) {
            self.error(
                "E0603",
                span,
                format!("cannot assign to `{owner}` while {view} still borrows it"),
                "use the view for the last time before assigning to its owner",
            );
        }
    }

    fn check_live_mut_args(&mut self, e: &Expr, live: &LiveSet) {
        let Some(args) = call_args(e) else { return };
        for arg in args {
            let (CallArg::Mut(p, loc) | CallArg::MutView(_, p, loc)) = arg else { continue };
            if let Some((owner, view)) = self.live_borrow_of(p, live) {
                self.error(
                    "E0601",
                    loc.span,
                    format!("`{owner}` is passed as `mut` while {view} still borrows it"),
                    "use the view for the last time before the mutable call",
                );
                return;
            }
        }
    }
}

fn call_args(e: &Expr) -> Option<&[CallArg]> {
    match &e.kind {
        ExprKind::Call(_, args)
        | ExprKind::CallValue(_, args)
        | ExprKind::GenericCall(_, _, args)
        | ExprKind::Intrinsic(_, args) => Some(args),
        _ => None,
    }
}

// Pattern bindings do not exist while evaluating the tested value.
fn kill_pattern_bindings(pat: &crate::ir::Pat, live: &mut LiveSet) {
    let mut binds = Vec::new();
    crate::flow::pat_binds(pat, &mut Vec::new(), &mut binds);
    for (id, _) in binds {
        live.remove(&LiveUse::Local(id));
    }
}

fn scalar(ty: Ty) -> bool {
    matches!(ty, Ty::Int(_) | Ty::Float(_) | Ty::Bool | Ty::Char)
}

fn scalar_call_result(ty: Ty) -> bool {
    ty == Ty::Unit || scalar(ty)
}
