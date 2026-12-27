//! Backward transfer for slice bounds and view consumers.

use super::*;

impl Analyzer<'_> {
    // Forming a slice reads the stored descriptors as well as the array address.
    // Add their demand before walking backwards through the bounds, without
    // evaluating the base's indices a second time.
    pub(super) fn read_array_elements(&self, view: &Expr, p: &Place, live: &mut LiveSet) {
        let ExprKind::Slice { base, .. } = &view.kind else { unreachable!() };
        if matches!(base.ty, Ty::Array(_)) && self.scoped(base.ty) {
            if let Root::Local(id) = p.root {
                let slot = self.descriptor_slot(p).unwrap_or(reaching::Slot { id, part: None });
                live.extend(self.slot_uses(&slot, None));
            }
        }
    }

    pub(super) fn scan_view_index(&mut self, e: &Expr, base: &Expr, index: &Expr, live: &mut LiveSet) {
        if self.scan_referenced_view(e, base, Some(index), live).is_some() {
            return;
        }
        if let Some(id) = self.retained_view_local(base) {
            live.insert(LiveUse::Local(id));
            if self.reported {
                return;
            }
            let use_span = (self.report && blocks::witness_falls_through(index)).then_some(e.loc.span);
            self.with_pending_view_use(id, use_span, |this| this.scan_live_result(index, live));
            if !self.reported {
                self.scan_live_result(base, live);
            }
        } else if let Some((owner, place, source)) = self.direct_slice_chain(base) {
            // The first slice captures the array pointer; subsequent bounds and
            // the final index still need that storage.
            let usage = LiveUse::IndexedSlice {
                slot: self.capture_slots,
                owner,
                creation: source.loc.span,
                later_use: self.consumer_witness(e),
            };
            let slot = self.reserve_slice_capture(owner, &place);
            live.insert(usage);
            self.scan_live_result(index, live);
            self.scan_slice_chain(usage, &place, base, source, live);
            self.release_slice_capture(slot);
        } else {
            self.scan_linear_result(e, live);
        }
    }

    fn scan_referenced_view(
        &mut self,
        consumer: &Expr,
        slice: &Expr,
        index: Option<&Expr>,
        live: &mut LiveSet,
    ) -> Option<()> {
        let (owner, place) = self.referenced_view_backing(slice)?;
        let slot = self.reserve_slice_capture(owner, &place);
        let creation = slice.loc.span;
        let later_use = self.consumer_witness(consumer);
        let usage = if index.is_some() {
            LiveUse::IndexedSlice { slot, owner, creation, later_use }
        } else if slice.ty == Ty::Str {
            LiveUse::StringSlice { slot, owner, creation, later_use }
        } else {
            LiveUse::ArraySubview { slot, owner, creation, later_use }
        };
        live.insert(usage);
        if let Some(index) = index {
            self.scan_live_result(index, live);
        } else {
            self.scan_slice_bounds(consumer, live);
        }
        live.remove(&usage);
        self.release_slice_capture(slot);
        // Only forming the base view needs the broader reference.
        self.scan_live_result(slice, live);
        Some(())
    }

    // After evaluation, the assembled value needs the buffer, not the
    // broader alias used to reach it. Keep the actual field projection.
    pub(super) fn member_backing(&self, view: &Expr) -> Option<(LocalId, Place)> {
        if let ExprKind::Intrinsic(crate::ir::Intrinsic::StringAsStr, args) = &view.kind {
            let [CallArg::Borrow(base)] = args.as_slice() else { return None };
            let place = place_of(base)?;
            if self.inline_alias_root(&place).is_some() {
                let target = self.owned_alias_place(&place)?;
                return Some((self.owned_storage_root(&target)?, target));
            }
        }
        self.referenced_view_backing(view)
    }

    pub(super) fn referenced_view_backing(&self, mut view: &Expr) -> Option<(LocalId, Place)> {
        while let ExprKind::Slice { base, .. } = &view.kind {
            if !matches!(base.ty, Ty::Slice(_) | Ty::Str) {
                break;
            }
            view = base;
        }
        let base = match &view.kind {
            ExprKind::Slice { base, .. } if matches!(base.ty, Ty::Array(_) | Ty::String) => base.as_ref(),
            ExprKind::Intrinsic(crate::ir::Intrinsic::StringAsStr, args) => {
                let [CallArg::Borrow(base)] = args.as_slice() else { return None };
                base
            }
            _ => return None,
        };
        let place = place_of(base)?;
        if !matches!(place.path.as_slice(), [Proj::Deref, _, ..]) {
            return None;
        }
        let place = self.direct_ref_target(&place)?;
        let owner = self.owned_storage_root(&place)?;
        Some((owner, place))
    }

    fn consumer_witness(&self, consumer: &Expr) -> Option<Span> {
        (self.report && blocks::witness_falls_through(consumer)).then_some(consumer.loc.span)
    }

    fn with_pending_view_use(&mut self, id: LocalId, span: Option<Span>, scan: impl FnOnce(&mut Self)) {
        // The evidence is valid only while checking operands that cannot
        // jump past this consumer.
        if let Some(span) = span {
            self.pending_view_uses.push((id, span));
        }
        scan(self);
        if span.is_some() {
            self.pending_view_uses.pop();
        }
    }

    pub(super) fn scan_slice_chain(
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
        self.scan_direct_borrow(usage, place, source, live);
    }

    pub(super) fn direct_slice_chain<'b>(
        &self,
        mut view: &'b Expr,
    ) -> Option<(LocalId, Cow<'b, Place>, &'b Expr)> {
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

    pub(super) fn scan_local_subview(&mut self, view: &Expr, base: &Expr, live: &mut LiveSet) {
        if self.scan_referenced_view(view, base, None, live).is_some() {
            return;
        }
        let Some(id) = self.subview_local(view) else {
            if let Some((owner, place, source)) = self.direct_slice_chain(view) {
                // The source view has captured its pointer before the subview bounds.
                let slot = self.capture_slots;
                let creation = source.loc.span;
                let later_use = self.consumer_witness(view);
                let usage = if view.ty == Ty::Str {
                    LiveUse::StringSlice { slot, owner, creation, later_use }
                } else {
                    LiveUse::ArraySubview { slot, owner, creation, later_use }
                };
                let slot = self.reserve_slice_capture(owner, &place);
                live.insert(usage);
                self.scan_slice_chain(usage, &place, view, source, live);
                self.release_slice_capture(slot);
            } else {
                self.scan_linear_result(view, live);
            }
            return;
        };
        // The saved base still points into its owner while the bounds run.
        live.insert(LiveUse::Local(id));
        let ExprKind::Slice { lo, hi, .. } = &view.kind else { unreachable!() };
        let use_span = (self.report && lo.iter().chain(hi).all(|bound| blocks::witness_falls_through(bound)))
            .then_some(view.loc.span);
        self.with_pending_view_use(id, use_span, |this| this.scan_slice_bounds(view, live));
        if !self.reported {
            self.scan_live_result(base, live);
        }
    }

    pub(super) fn scan_string_slice(&mut self, view: &Expr, live: &mut LiveSet) {
        let ExprKind::Slice { base, .. } = &view.kind else { unreachable!() };
        if let Some(place) = place_of(base) {
            if self.scan_referenced_string_bounds(view, &place, live).is_some() {
                return;
            }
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
        let usage = LiveUse::StringSlice {
            slot: self.capture_slots,
            owner,
            creation: view.loc.span,
            later_use: self.consumer_witness(view),
        };
        let slot = self.reserve_slice_capture(owner, &place);
        live.insert(usage);
        self.scan_direct_borrow(usage, &place, view, live);
        self.release_slice_capture(slot);
    }

    fn scan_referenced_string_bounds(
        &mut self,
        view: &Expr,
        source: &Place,
        live: &mut LiveSet,
    ) -> Option<()> {
        if !matches!(source.path.as_slice(), [Proj::Deref, _, ..]) {
            return None;
        }
        let backing = self.direct_ref_target(source)?;
        let owner = self.owned_storage_root(&backing)?;
        let slot = self.reserve_slice_capture(owner, &backing);
        let usage = LiveUse::StringSlice {
            slot,
            owner,
            creation: view.loc.span,
            later_use: self.consumer_witness(view),
        };
        live.insert(usage);
        self.scan_slice_bounds(view, live);
        live.remove(&usage);
        self.release_slice_capture(slot);
        self.scan_place_use(source, live);
        Some(())
    }

    fn reserve_slice_capture(&mut self, owner: LocalId, place: &Place) -> usize {
        let slot = self.capture_slots;
        self.capture_slots += 1;
        if self.owned_storage_root(place) == Some(owner) {
            self.owned_capture_places.insert(slot, place.clone());
        }
        slot
    }

    fn release_slice_capture(&mut self, slot: usize) {
        self.owned_capture_places.remove(&slot);
        self.capture_slots = slot;
    }
}
