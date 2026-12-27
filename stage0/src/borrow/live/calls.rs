//! Backward transfer for ordered call arguments.

use super::*;

impl Analyzer<'_> {
    pub(in crate::borrow) fn bind_element(&mut self, elem: LocalId, p: &Place, exclusive: bool) {
        self.alias[elem] = true;
        let Root::Local(id) = p.root else { return };
        if exclusive {
            // Writes reach the collection, but no one iteration proves a
            // whole-slot replacement. Do not give the element an exact place.
            self.alias_storage[elem] = Some(self.alias_storage[id].unwrap_or(id));
        } else if p.path.is_empty()
            && self.f.locals[elem].ty == Ty::Str
            && matches!(self.f.locals[id].ty, Ty::Array(_))
            && !self.alias[id]
        {
            self.iter_text.insert(elem, id);
        }
    }

    // A sole inline input identifies a containing member, not an exact
    // pointee. Other possible origins still participate in every write.
    pub(in crate::borrow) fn record_returned_field(&mut self, id: LocalId, e: &Expr) {
        let Ty::Ref(r) = e.ty else { return };
        if self.f.locals[id].kind != LocalKind::Const || !self.p.refs[r as usize].1 {
            return;
        }
        let [CallArg::Mut(p, _)] = self.result_args(e) else { return };
        let Root::Local(root) = p.root else { return };
        if !self.alias[root]
            && self.p.place_ty(self.f, p) == self.p.refs[r as usize].0
            && p.path.iter().all(|pr| matches!(pr, Proj::Field(_)))
        {
            if let Some(i) = self.store_field(root, p) {
                self.returned_fields.insert(id, (root, i));
            }
        }
    }

    // A returned mutable reference can select any mutable source. Its
    // origins include the actual roots even when there is no unique place.
    fn store_targets(&self, p: &Place) -> Vec<Place> {
        if let (Root::Local(id), Some(Proj::Deref)) = (p.root, p.path.first()) {
            if matches!(self.f.locals[id].ty, Ty::Ref(r) if self.p.refs[r as usize].1) {
                return self.returned_targets(id);
            }
        }
        vec![self.owned_alias_place(p).unwrap_or_else(|| p.clone())]
    }

    fn returned_targets(&self, id: LocalId) -> Vec<Place> {
        let mut targets = Vec::new();
        for &origin in &self.origins[id] {
            let (Origin::Local(i) | Origin::Param(i)) = origin else { continue };
            let mut target = Place::local(i);
            if let Some(&(_, field)) = self.returned_fields.get(&id).filter(|(root, _)| *root == i) {
                target.path.push(Proj::Field(field));
            }
            targets.push(target);
        }
        targets
    }

    fn descriptor_loans(&self, p: &Place) -> (Origins, Vec<Place>) {
        let mut origins = self.read_place(p);
        let mut places = Vec::new();
        for target in self.store_targets(p) {
            if let Root::Local(root) = target.root {
                let id = self.alias_storage[root].unwrap_or(root);
                origins.extend(self.read_origins(id, &target));
                self.collect_descriptor_places(id, &mut places);
            }
        }
        (origins, places)
    }

    fn transfer_loans(&mut self, p: &Place, o: &Origins, places: &[Place], span: Span) {
        self.check_static_field(p, o, span);
        for target in self.store_targets(p) {
            let Root::Local(root) = target.root else { continue };
            let id = self.alias_storage[root].unwrap_or(root);
            self.check_static_field(&target, o, span);
            self.merge_backing(id, places);
            self.assign_local(id, &target, o, span);
        }
    }

    // Library collections retain transferred elements (including map keys),
    // not borrowed inputs such as indices, lookup keys or comparators.
    pub(in crate::borrow) fn call_stores(&mut self, e: &Expr, args: &[CallArg]) {
        use crate::ir::Intrinsic as In;
        let [CallArg::Mut(p, _) | CallArg::MutView(_, p, _), inputs @ ..] = args else { return };
        if matches!(e.kind, ExprKind::Intrinsic(In::MemSwap, _)) {
            if let [CallArg::Mut(q, _) | CallArg::MutView(_, q, _)] = inputs {
                if self.scoped(self.p.place_ty(self.f, p)) {
                    // Read both sides before either write, on every pass.
                    let (a, left) = self.descriptor_loans(p);
                    let (b, right) = self.descriptor_loans(q);
                    self.transfer_loans(p, &b, &right, e.loc.span);
                    self.transfer_loans(q, &a, &left, e.loc.span);
                }
            }
            return;
        }
        let replace = matches!(e.kind, ExprKind::Intrinsic(In::MemReplace | In::SliceFill, _));
        let collection = matches!(e.kind, ExprKind::Call(t, _) | ExprKind::GenericCall(t, _, _) if self.p.fns[t].is_std())
            && matches!(self.p.place_ty(self.f, p), Ty::Struct(s) if self.p.structs[s as usize].scoped);
        if !replace && !collection {
            return;
        }
        for arg in inputs {
            let v = match arg {
                CallArg::Take(v) => v,
                CallArg::Borrow(v) if replace => v,
                _ => continue,
            };
            self.store_descriptor(p, v, e.loc.span);
        }
    }

    pub(in crate::borrow) fn store_descriptor(&mut self, p: &Place, e: &Expr, span: Span) {
        if !self.scoped(e.ty) {
            return;
        }
        // Copying a str transfers the element's buffer, not the address
        // of the loop slot. Address-taking still uses place_origins.
        let o = match e.kind {
            ExprKind::Local(i) if self.iter_text.contains_key(&i) => self.origins[self.iter_text[&i]].clone(),
            _ => self.value(e),
        };
        let mut places = Vec::new();
        self.collect_initializer_places(e, &mut places);
        self.transfer_loans(p, &o, &places, span);
    }

    pub(super) fn owned_call_input(&self, value: &Expr) -> bool {
        // Materialization owns the result regardless of how it was built.
        matches!(
            value.kind,
            ExprKind::Temp(_) | ExprKind::Call(..) | ExprKind::GenericCall(..) | ExprKind::CallValue(..)
        ) && value.ty != Ty::Never
            && !self.scoped(value.ty)
    }

    pub(super) fn scan_direct_borrow(
        &mut self,
        usage: LiveUse,
        place: &Place,
        source: &Expr,
        live: &mut LiveSet,
    ) {
        // Strings save the buffer before bounds run. Arrays obtain their
        // pointer afterwards, so an exiting bound can prevent the read.
        let mut reached = true;
        let read = match &source.kind {
            ExprKind::Slice { base, lo, hi, .. } => {
                if base.ty == Ty::String {
                    self.scan_slice_bounds(source, live);
                } else {
                    reached = lo.iter().chain(hi).all(|e| blocks::input_completes(e));
                }
                base.as_ref()
            }
            ExprKind::Intrinsic(crate::ir::Intrinsic::StringAsStr, args) => {
                let [CallArg::Borrow(base)] = args.as_slice() else { unreachable!() };
                base
            }
            _ => source,
        };
        live.remove(&usage);
        if matches!(usage, LiveUse::Argument { .. })
            && self.report
            && !self.reported
            && reached
            && !place.path.iter().any(|pr| matches!(pr, Proj::Index(e, _) if !blocks::input_completes(e)))
        {
            self.check_live_read(place, read.loc.span, live);
        }
        if matches!(&source.kind, ExprKind::Slice { base, .. } if base.ty != Ty::String) {
            self.scan_slice_bounds(source, live);
        }
        self.scan_live_indices(place, live);
    }

    pub(super) fn scan_live_intrinsic(
        &mut self,
        e: &Expr,
        op: crate::ir::Intrinsic,
        args: &[CallArg],
        live: &mut LiveSet,
    ) {
        use crate::ir::Intrinsic as In;
        match (op, args) {
            (In::StringAsStr, [CallArg::Borrow(base)]) => self.scan_live_result(base, live),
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
                    self.referenced_view_backing(value).map(|(owner, place)| (owner, place, value))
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
        let mut held = vec![Vec::new(); args.len()];
        for (i, (arg, view)) in args.iter().zip(&referenced_views).enumerate() {
            if let Some((owner, place, value)) = view {
                self.owned_capture_places.insert(start + i, place.clone());
                live.insert(captured(i, *owner, value, None));
            } else if let Some((owner, place, value, source)) = self.direct_argument_borrow(arg) {
                if self.owned_storage_root(&place) == Some(owner) {
                    self.owned_capture_places.insert(start + i, place.into_owned());
                }
                live.insert(captured(i, owner, value, source));
            } else if let CallArg::Borrow(value) | CallArg::Take(value) = arg {
                held[i] =
                    self.hold_result(value, |slot, owner| captured(slot - start, owner, value, None), live);
            }
        }
        for (i, (arg, view)) in args.iter().zip(referenced_views).enumerate().rev() {
            // Before this operand evaluates, its result does not exist.
            for usage in &held[i] {
                live.remove(usage);
            }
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
