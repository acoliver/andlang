//! Backward transfer for ordered call arguments.

use super::*;

impl Analyzer<'_> {
    pub(super) fn scan_live_intrinsic(
        &mut self,
        e: &Expr,
        op: crate::ir::Intrinsic,
        args: &[CallArg],
        live: &mut LiveSet,
    ) {
        use crate::ir::Intrinsic as In;
        match (op, args) {
            (In::SliceSwap | In::SliceFill | In::SliceReverse, _)
                if args.iter().all(|arg| self.ordered_arg(arg)) =>
            {
                self.scan_ordered_call(e, args, live);
            }
            (In::SliceContains, [CallArg::Borrow(base), CallArg::Borrow(needle)]) => {
                self.scan_view_index(e, base, needle, live);
            }
            _ => self.scan_linear_result(e, live),
        }
    }

    pub(super) fn scan_ordered_call(&mut self, call: &Expr, args: &[CallArg], live: &mut LiveSet) {
        // The mutable argument is used by the call, after all scalar
        // arguments have been evaluated. Same-call overlap is checked separately.
        self.check_live_mut_args(call, live);
        // The argument retains the borrows of the scoped value, whether
        // it is borrowed, copied, or moved.
        let referenced_views: Vec<_> = args
            .iter()
            .map(|arg| match arg {
                CallArg::Borrow(value) | CallArg::Take(value) => {
                    self.referenced_argument_backing(value).map(|(owner, place)| (owner, place, value))
                }
                _ => None,
            })
            .collect();
        live.extend(args.iter().zip(&referenced_views).filter_map(|(arg, view)| {
            if view.is_some() {
                None
            } else {
                self.retained_view_arg(arg).map(LiveUse::Local)
            }
        }));
        let use_depth = self.pending_view_uses.len();
        let later_use = (self.report && !self.reported && args.iter().all(argument_falls_through))
            .then_some(call.loc.span);
        if let Some(span) = later_use {
            self.record_pending_call_uses(span, args);
        }
        // Distinct slots keep repeated borrows of one owner independent,
        // even across nested calls. A borrow begins at its own argument.
        let start = self.capture_slots;
        self.capture_slots += args.len();
        let captured = |i, owner, value: &Expr, source: Option<&Expr>| LiveUse::Argument {
            slot: start + i,
            owner,
            creation: source.unwrap_or(value).loc.span,
            later_use,
        };
        for (i, (arg, view)) in args.iter().zip(&referenced_views).enumerate() {
            if let Some((owner, place, value)) = view {
                self.owned_capture_places.insert(start + i, place.clone());
                live.insert(captured(i, *owner, value, None));
            } else if let Some((owner, place, value, source)) = self.direct_argument_borrow(arg) {
                if self.owned_storage_root(&place) == Some(owner) {
                    self.owned_capture_places.insert(start + i, place.into_owned());
                }
                live.insert(captured(i, owner, value, source));
            }
        }
        for (i, (arg, view)) in args.iter().zip(referenced_views).enumerate().rev() {
            if let Some((owner, _, value)) = view {
                // Only forming the view uses the broader reference.
                live.remove(&captured(i, owner, value, None));
                self.scan_live_result(value, live);
                continue;
            }
            if let Some((owner, place, value, source)) = self.direct_argument_borrow(arg) {
                self.scan_captured_value(captured(i, owner, value, source), &place, value, source, live);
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
        self.owned_capture_places.split_off(&start);
        self.capture_slots = start;
        self.pending_view_uses.truncate(use_depth);
    }

    fn referenced_argument_backing(&self, value: &Expr) -> Option<(LocalId, Place)> {
        if let ExprKind::Intrinsic(crate::ir::Intrinsic::StringAsStr, args) = &value.kind {
            let [CallArg::Borrow(base)] = args.as_slice() else { return None };
            let place = place_of(base)?;
            if !matches!(place.path.as_slice(), [Proj::Deref, _, ..]) {
                return None;
            }
            let place = self.direct_ref_target(&place)?;
            Some((self.owned_storage_root(&place)?, place))
        } else {
            self.referenced_array_slice_backing(value)
        }
    }

    fn record_pending_call_uses(&mut self, span: Span, args: &[CallArg]) {
        for arg in args {
            let (CallArg::Borrow(value) | CallArg::Take(value)) = arg else { continue };
            let ExprKind::Local(id) = value.kind else { continue };
            if self.retained_view_arg(arg) == Some(id) {
                self.pending_view_uses.push((id, span));
            }
        }
    }
}

fn argument_falls_through(arg: &CallArg) -> bool {
    let mut falls_through = true;
    arg.for_each_expr(&mut |e| falls_through = falls_through && blocks::witness_falls_through(e));
    falls_through
}
