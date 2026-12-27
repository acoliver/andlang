//! Explain the conflict selected by the live-borrow check.

use super::*;
use crate::diag::{BorrowConflict, BorrowOperation};

impl Analyzer<'_> {
    // If control flow obscures the last store, keep all possible backing
    // paths, just as the origin pass keeps all possible owners.
    pub(in crate::borrow) fn record_ref_store(&mut self, id: LocalId, value: &Expr) {
        if !self.mutable_descriptor(id) {
            return;
        }
        let mut places = Vec::new();
        self.collect_initializer_places(value, &mut places);
        self.merge_backing(id, &places);
    }

    pub(super) fn merge_backing(&mut self, id: LocalId, places: &[Place]) {
        for place in places {
            if !self.binding_places[id].contains(place) {
                self.binding_places[id].push(place.clone());
                self.changed = true;
            }
        }
    }

    pub(in crate::borrow) fn record_binding_capture(&mut self, id: LocalId, value: &Expr) {
        self.record_ref_store(id, value);
        if !self.report {
            return;
        }
        if let ExprKind::Closure { captures, .. } = &value.kind {
            for &(root, exclusive) in captures {
                if exclusive {
                    self.exclusive_captures.insert((id, root));
                }
            }
        } else {
            let source = match &value.kind {
                ExprKind::Local(source) => Some(*source),
                ExprKind::Move(place) | ExprKind::Take(place) => match place.root {
                    Root::Local(source) => Some(source),
                    Root::Static(_) => None,
                },
                _ => None,
            };
            if let Some(source) = source {
                let roots: Vec<_> = self
                    .exclusive_captures
                    .iter()
                    .filter(|(binding, _)| *binding == source)
                    .copied()
                    .collect();
                self.exclusive_captures.extend(roots.into_iter().map(|(_, root)| (id, root)));
            }
        }
        if self.f.locals[id].kind != LocalKind::Const {
            return;
        }
        self.binding_captures[id] = self.initializer_capture(value);
        let mut places = Vec::new();
        self.collect_initializer_places(value, &mut places);
        self.binding_places[id] = places;
        self.direct_ref_places[id] = match &value.kind {
            ExprKind::AddrOf(place, _) if self.owned_storage_root(place).is_some() => Some(place.clone()),
            _ => None,
        };
    }

    // If only indirect storage can supply the reference, protect each
    // possible container, not a guessed element or unrelated sibling.
    fn argument_storage(&self, ty: Ty, result: Ty, place: Place, places: &mut Vec<Place>) {
        let mut held = Vec::new();
        let record = match ty {
            Ty::Struct(s) if matches!(result, Ty::Ref(_)) => &self.p.structs[s as usize],
            _ => return places.push(place),
        };
        if record.seq || has_storage(self.p, ty, false, &mut held) || returns_ref_to(self.p, result, &held) {
            return places.push(place);
        }
        for (index, field) in record.fields.iter().enumerate() {
            if can_lend(self.p, field.ty, result) {
                let mut child = place.clone();
                child.path.push(Proj::Field(index as u32));
                places.push(child);
            }
        }
    }

    fn argument_places(&self, value: &Expr, places: &mut Vec<Place>) {
        for arg in self.result_args(value) {
            if let CallArg::Mut(p, _) | CallArg::MutView(_, p, _) = arg {
                // An extracted descriptor can still borrow the former contents.
                if let Root::Local(id) = p.root {
                    self.collect_descriptor_places(id, places);
                }
                if let Some(place) = self.owned_alias_place(p) {
                    places.push(place);
                }
                continue;
            }
            if let CallArg::Take(v) = arg {
                self.collect_initializer_places(v, places);
                continue;
            }
            let CallArg::Borrow(v) = arg else { continue };
            // A str or slice forwards its backing. A ref parameter may
            // project a different place, so its address is not a descriptor.
            if self.scoped(v.ty) && !matches!(v.ty, Ty::Ref(_) | Ty::Fn(_)) {
                self.collect_initializer_places(v, places);
            }
            // Intrinsics supply their backing through direct_value_borrow.
            if matches!(value.kind, ExprKind::Intrinsic(..)) || !can_lend(self.p, v.ty, value.ty) {
                continue;
            }
            // A materialized dereference can lend its referent even when
            // the reference was never stored in a local.
            let Some(p) = place_of(v) else {
                self.collect_referenced_backing(v, places);
                continue;
            };
            if let Some(place) = self.owned_alias_place(&p) {
                self.argument_storage(v.ty, value.ty, place, places);
            } else if let Some(id) = self.storage_root(&p, true).filter(|&id| self.shared_slot(id)) {
                self.collect_descriptor_places(id, places);
            }
        }
    }

    // Each recorded place is a possible backing store. An unresolved arm
    // contributes no exact place, but does not erase the other arms' loans.
    pub(in crate::borrow) fn collect_initializer_places(&self, value: &Expr, places: &mut Vec<Place>) {
        if !self.scoped(value.ty) {
            return;
        }
        if let Some((_, snapshot)) = self.operand_places.iter().find(|(node, _)| std::ptr::eq(*node, value)) {
            places.extend_from_slice(snapshot);
            return;
        }
        self.argument_places(value, places);
        let shared_descriptor = matches!(value.ty, Ty::Ref(id)
            if matches!(self.p.refs[id as usize], (Ty::Str | Ty::Slice(_), false)));
        if shared_descriptor {
            // A shared reference to a const descriptor retains its backing places.
            if let ExprKind::AddrOf(place, false) = &value.kind {
                if let (Root::Local(id), []) = (place.root, place.path.as_slice()) {
                    self.collect_descriptor_places(id, places);
                }
                return;
            }
        }
        // A pending slice retains both inline storage and every element loan.
        if let ExprKind::Slice { base, .. } = &value.kind {
            if matches!(base.ty, Ty::Array(_)) && self.scoped(base.ty) {
                if let Some(place) = place_of(base).and_then(|p| self.owned_alias_place(&p)) {
                    places.push(place);
                }
                self.collect_initializer_places(base, places);
            }
        }
        if let Some((owner, place, ..)) = self.direct_value_borrow(value) {
            if self.owned_storage_root(&place) == Some(owner) && !places.contains(&place) {
                places.push(place.into_owned());
            }
            return;
        }
        self.result_places(value, places);
    }

    // Walk only the operands that can contribute to the value, just
    // as in value(). A projection may forward a temporary's loans.
    fn result_places(&self, value: &Expr, places: &mut Vec<Place>) {
        match &value.kind {
            ExprKind::Struct(_, fields) | ExprKind::Variant(_, _, fields) => {
                for (_, part) in fields {
                    self.collect_initializer_places(part, places);
                }
            }
            ExprKind::Tuple(parts) | ExprKind::Array(parts) => {
                for part in parts {
                    self.collect_initializer_places(part, places);
                }
            }
            ExprKind::Repeat(x, n) if *n != 0 => self.collect_initializer_places(x, places),
            ExprKind::Field(x, _) | ExprKind::Index(x, _) | ExprKind::Temp(x) => {
                self.collect_initializer_places(x, places);
            }
            ExprKind::Block(block) => {
                if let Some(tail) = &block.tail {
                    self.collect_initializer_places(tail, places);
                }
            }
            ExprKind::Slice { base, .. } if matches!(base.ty, Ty::Array(_) | Ty::String) => {
                self.collect_referenced_backing(base, places);
            }
            ExprKind::Intrinsic(crate::ir::Intrinsic::StringAsStr, args) => {
                if let [CallArg::Borrow(base)] = args.as_slice() {
                    self.collect_referenced_backing(base, places);
                }
            }
            ExprKind::Slice { base, .. } => self.collect_initializer_places(base, places),
            ExprKind::Deref(reference) if matches!(reference.ty, Ty::Ref(_)) => {
                self.collect_initializer_places(reference, places);
            }
            ExprKind::Closure { captures, .. } => {
                for &(id, _) in captures {
                    self.collect_descriptor_places(id, places);
                    let root = Place::local(id);
                    if self.owned_storage_root(&root) == Some(id) && !places.contains(&root) {
                        places.push(root);
                    }
                    if let Some(p) = &self.alias_places[id] {
                        places.push(p.clone());
                    }
                }
            }
            ExprKind::CallValue(c, _) => self.collect_initializer_places(c, places),
            ExprKind::Local(id) => self.collect_descriptor_places(*id, places),
            ExprKind::Move(p) | ExprKind::Take(p) => {
                if let Root::Local(id) = p.root {
                    self.collect_descriptor_places(id, places);
                }
            }
            ExprKind::If(_, then, Some(otherwise)) => {
                for tail in [then.tail.as_deref(), otherwise.tail.as_deref()].into_iter().flatten() {
                    self.collect_initializer_places(tail, places);
                }
            }
            ExprKind::Loop(id, b) => {
                b.for_each_break_value(*id, &mut |v| self.collect_initializer_places(v, places))
            }
            ExprKind::Match { arms, .. } => {
                for arm in arms {
                    self.collect_initializer_places(&arm.body, places);
                }
            }
            _ => {}
        }
    }

    fn collect_referenced_backing(&self, base: &Expr, places: &mut Vec<Place>) {
        // Flow materializes an unnamed dereference without changing its backing.
        if let ExprKind::Temp(inner) = &base.kind {
            return self.collect_referenced_backing(inner, places);
        }
        if let Some(place) = place_of(base).and_then(|place| self.direct_ref_target(&place)) {
            if !places.contains(&place) {
                places.push(place);
            }
        } else if let ExprKind::Field(inner, _) | ExprKind::Index(inner, _) = &base.kind {
            self.collect_referenced_backing(inner, places);
        } else if let ExprKind::Deref(reference) = &base.kind {
            // A call result may have several backing places and no direct target.
            self.collect_initializer_places(reference, places);
        }
    }

    pub(super) fn collect_descriptor_places(&self, id: LocalId, places: &mut Vec<Place>) {
        let id = self.alias_storage[id].or_else(|| self.iter_text.get(&id).copied()).unwrap_or(id);
        if (self.f.locals[id].kind != LocalKind::Const && !self.mutable_descriptor(id)) || self.alias[id] {
            return;
        }
        for place in &self.binding_places[id] {
            if !places.contains(place) {
                places.push(place.clone());
            }
        }
    }

    fn initializer_capture(&self, value: &Expr) -> Option<(LocalId, Span)> {
        self.direct_value_borrow(value)
            .map(|(owner, _, value, source)| (owner, source.unwrap_or(value).loc.span))
            .or_else(|| match &value.kind {
                ExprKind::Block(block) => self.initializer_capture(block.tail.as_deref()?),
                ExprKind::Slice { base, .. } if matches!(base.ty, Ty::Str | Ty::Slice(_)) => {
                    self.initializer_capture(base)
                }
                ExprKind::If(_, then, Some(otherwise)) => {
                    // A single creation span is valid only if both results
                    // trace back to the very same capture.
                    let capture = self.initializer_capture(then.tail.as_deref()?)?;
                    (self.initializer_capture(otherwise.tail.as_deref()?) == Some(capture)).then_some(capture)
                }
                ExprKind::Match { arms, .. } => {
                    let (first, rest) = arms.split_first()?;
                    let capture = self.initializer_capture(&first.body)?;
                    rest.iter()
                        .all(|arm| self.initializer_capture(&arm.body) == Some(capture))
                        .then_some(capture)
                }
                ExprKind::AddrOf(place, false) if place.path.is_empty() => {
                    // Taking a shared reference to the descriptor preserves
                    // the view's backing borrow as well as borrowing the slot.
                    let Root::Local(source) = place.root else { return None };
                    let local = &self.f.locals[source];
                    (local.kind == LocalKind::Const
                        && !self.alias[source]
                        && matches!(local.ty, Ty::Str | Ty::Slice(_)))
                    .then_some(self.binding_captures[source])?
                }
                ExprKind::Deref(reference)
                    if matches!(reference.ty, Ty::Ref(_)) && matches!(value.ty, Ty::Str | Ty::Slice(_)) =>
                {
                    self.copied_binding_capture(reference)
                }
                _ => self.copied_binding_capture(value),
            })
    }

    fn copied_binding_capture(&self, value: &Expr) -> Option<(LocalId, Span)> {
        let ExprKind::Local(source) = value.kind else { return None };
        // Copying an immutable view preserves its capture, not the span of the read.
        let local = &self.f.locals[source];
        (local.kind == LocalKind::Const && !self.alias[source] && self.p.is_copy(value.ty))
            .then_some(self.binding_captures[source])?
    }

    pub(super) fn direct_ref_target(&self, place: &Place) -> Option<Place> {
        let (Root::Local(id), [Proj::Deref, rest @ ..]) = (place.root, place.path.as_slice()) else {
            return None;
        };
        self.stable_ref_projection(place)?;
        let mut target = self.direct_ref_places[id].clone()?;
        target.path.extend(rest.iter().cloned());
        self.owned_storage_root(&target)?;
        Some(target)
    }

    fn direct_mut_ref_destination(&self, place: &Place) -> Option<Place> {
        let Root::Local(id) = place.root else { return None };
        let Ty::Ref(reference) = self.f.locals[id].ty else { return None };
        if !self.p.refs[reference as usize].1 {
            return None;
        }
        self.direct_ref_target(place)
    }

    fn live_borrow_of(&self, p: &Place, live: &LiveSet) -> Option<(LocalId, LiveUse, String)> {
        if let Some(owner) = self.whole_owner(p) {
            return live.iter().find_map(|&use_| {
                self.borrower_name(use_, owner).map(|name| (owner, use_, name.into_owned()))
            });
        }
        let target = if self.owned_storage_root(p).is_some() {
            Cow::Borrowed(p)
        } else {
            Cow::Owned(self.owned_alias_place(p).or_else(|| self.direct_mut_ref_destination(p))?)
        };
        let owner = self.owned_storage_root(&target)?;
        let destination_alias = match (p.root, &target) {
            (Root::Local(id), Cow::Owned(_)) => Some(id),
            _ => None,
        };
        live.iter().find_map(|&use_| {
            let overlaps = match use_ {
                // A resolved destination uses its own mutable reference loan.
                LiveUse::Local(id) if destination_alias == Some(id) => false,
                LiveUse::Local(id) | LiveUse::Field(id, _) => {
                    // The write is authorized by the destination and its parents, not its children.
                    let mut chain = std::iter::successors(destination_alias, |&id| self.alias_parents[id]);
                    !chain.any(|parent| parent == id)
                        && (self.alias_places[id].as_ref().is_some_and(|p| p.overlaps(&target))
                            || self
                                .reaching_ref(use_)
                                .map_or(&self.binding_places[id], |r| &r.places)
                                .iter()
                                .any(|place| place.overlaps(&target)))
                }
                LiveUse::Argument { slot, owner: captured, .. }
                | LiveUse::CleanupResult { slot, owner: captured, .. }
                | LiveUse::FormattedView { slot, owner: captured, .. }
                | LiveUse::AggregateMember { slot, owner: captured, .. }
                | LiveUse::StringSlice { slot, owner: captured, .. }
                | LiveUse::IndexedSlice { slot, owner: captured, .. }
                | LiveUse::ArraySubview { slot, owner: captured, .. }
                    if captured == owner =>
                {
                    self.owned_capture_places.get(&slot)?.overlaps(&target)
                }
                _ => return None,
            };
            if !overlaps {
                return None;
            }
            self.borrower_name(use_, owner).map(|name| (owner, use_, name.into_owned()))
        })
    }

    fn report_live_conflict(
        &mut self,
        conflict: (LocalId, LiveUse, String),
        operation: BorrowOperation,
        code: &'static str,
        span: Span,
        help: &str,
    ) {
        let (owner_id, use_, view) = conflict;
        let owner_decl = self.f.locals[owner_id].decl;
        let owner = self.f.locals[owner_id].name.clone();
        let iterator = match use_ {
            LiveUse::Iterator(id) => self.live_loops.iter().rev().find(|target| target.id == id),
            _ => None,
        };
        let capture_span = |capture: Option<(LocalId, Span)>| {
            capture.filter(|(captured, _)| *captured == owner_id).map(|(_, span)| span)
        };
        let local = match use_ {
            LiveUse::Local(id) | LiveUse::Field(id, _) => Some(&self.f.locals[id]),
            _ => None,
        };
        let msg = match operation {
            BorrowOperation::Move => format!("cannot move `{owner}` while {view} still borrows it"),
            BorrowOperation::Assign => format!("cannot assign to `{owner}` while {view} still borrows it"),
            BorrowOperation::Read => format!("cannot use `{owner}` while {view} borrows it exclusively"),
            BorrowOperation::MutableArgument => {
                format!("`{owner}` is passed as `mut` while {view} still borrows it")
            }
        };
        let diagnostic = Diagnostic::error(code, span, msg).with_help(help);
        let conflict = BorrowConflict {
            operation,
            owner,
            live_borrow: view,
            binding: local.map(|l| l.name.clone()),
            owner_decl,
            binding_decl: local.map(|l| l.decl),
            creation: match use_ {
                LiveUse::CleanupResult { creation, .. }
                | LiveUse::Argument { creation, .. }
                | LiveUse::FormattedView { creation, .. }
                | LiveUse::AggregateMember { creation, .. }
                | LiveUse::StringSlice { creation, .. }
                | LiveUse::IndexedSlice { creation, .. }
                | LiveUse::ArraySubview { creation, .. } => Some(creation),
                LiveUse::Local(id) | LiveUse::Field(id, _) => capture_span(self.binding_captures[id]),
                LiveUse::SplitText { capture, .. } => capture_span(capture),
                LiveUse::Iterator(_) => {
                    iterator.and_then(|target| target.captures.into_iter().find_map(capture_span))
                }
            },
            later_use: match use_ {
                LiveUse::Argument { later_use, .. }
                | LiveUse::FormattedView { later_use, .. }
                | LiveUse::AggregateMember { later_use, .. }
                | LiveUse::StringSlice { later_use, .. }
                | LiveUse::IndexedSlice { later_use, .. }
                | LiveUse::ArraySubview { later_use, .. } => later_use,
                LiveUse::SplitText { later_use, .. } => later_use,
                LiveUse::Iterator(_) => iterator.map(|target| target.span),
                LiveUse::Local(id) | LiveUse::Field(id, _) => {
                    self.pending_view_uses.iter().rev().find_map(|&(view, span)| (view == id).then_some(span))
                }
                LiveUse::CleanupResult { .. } => None,
            },
        };
        self.report_error(diagnostic.with_borrow(conflict));
    }

    pub(super) fn check_live_expr(&mut self, e: &Expr, live: &LiveSet) {
        if self.reported || live.is_empty() {
            return;
        }
        if let Some(place) = place_of(e) {
            self.check_live_read(&place, e.loc.span, live);
            // Only index operands remain to be checked inside a place.
            for proj in &place.path {
                if let Proj::Index(index, _) = proj {
                    self.check_live_expr(index, live);
                }
            }
            return;
        }
        if let ExprKind::Move(p) | ExprKind::Take(p) = &e.kind {
            if let Some(conflict) = self.live_borrow_of(p, live) {
                self.report_live_conflict(
                    conflict,
                    BorrowOperation::Move,
                    "E0603",
                    e.loc.span,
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

    /// Any use of a place conflicts with a live exclusive borrow of it.
    pub(super) fn check_live_place_read(&mut self, e: &Expr, live: &LiveSet) {
        if let Some(place) = place_of(e).filter(|_| self.report && !self.reported) {
            self.check_live_read(&place, e.loc.span, live);
        }
    }

    /// Every place read in `e`, as [`Self::check_live_read`] does for one.
    pub(super) fn check_live_place_reads(&mut self, e: &Expr, live: &LiveSet) {
        if !self.report || self.reported {
            return;
        }
        if let Some(place) = place_of(e) {
            self.check_live_read(&place, e.loc.span, live);
            for proj in &place.path {
                if let Proj::Index(index, _) = proj {
                    self.check_live_place_reads(index, live);
                }
            }
            return;
        }
        e.for_each_child(&mut |child| self.check_live_place_reads(child, live));
    }

    /// A read of an owned place while a live `mut ref` binding (or a `for x in
    /// mut` element) borrows an overlapping place exclusively ([own.excl]).
    pub(super) fn check_live_read(&mut self, p: &Place, span: Span, live: &LiveSet) {
        let Root::Local(root) = p.root else { return };
        if matches!(self.f.locals[root].kind, LocalKind::Ref(_)) || self.owned_storage_root(p).is_none() {
            return;
        }
        for &u in live {
            let LiveUse::Local(id) = u else { continue };
            let name = &self.f.locals[id].name;
            let (view, help) = if self.exclusive_captures.contains(&(id, root)) {
                (format!("closure `{name}`"), "finish using the closure before borrowing its capture")
            } else if id != root
                && self.f.locals[id].kind == LocalKind::Ref(true)
                && self.alias_places[id].as_ref().is_some_and(|place| place.overlaps(p))
            {
                (format!("`{name}`"), "use the `mut ref` binding for the last time before using its place")
            } else {
                continue;
            };
            self.report_live_conflict((root, u, view), BorrowOperation::Read, "E0602", span, help);
            return;
        }
    }

    pub(super) fn check_live_store(&mut self, p: &Place, span: Span, live: &LiveSet) {
        if let Some(conflict) = self.live_borrow_of(p, live) {
            self.report_live_conflict(
                conflict,
                BorrowOperation::Assign,
                "E0603",
                span,
                "use the view for the last time before assigning to its owner",
            );
        }
    }

    pub(super) fn check_live_mut_args(&mut self, e: &Expr, live: &LiveSet) {
        let Some(args) = call_args(e) else { return };
        for arg in args {
            let (CallArg::Mut(p, loc) | CallArg::MutView(_, p, loc)) = arg else { continue };
            self.check_live_exclusive(p, loc.span, live);
            if self.reported {
                return;
            }
        }
    }

    // Creation borrows the captures. It does not execute the body.
    pub(super) fn scan_captures(&mut self, captures: &[(LocalId, bool)], span: Span, live: &mut LiveSet) {
        for &(id, _) in captures {
            if self.scoped(self.f.locals[id].ty) || self.tracks_alias(id) {
                live.insert(LiveUse::Local(id));
            }
        }
        for &(id, exclusive) in captures {
            let p = Place::local(id);
            if exclusive {
                self.check_live_exclusive(&p, span, live);
            } else {
                self.check_live_read(&p, span, live);
            }
        }
    }

    fn check_live_exclusive(&mut self, p: &Place, span: Span, live: &LiveSet) {
        if let Some(conflict) = self.live_borrow_of(p, live) {
            self.report_live_conflict(
                conflict,
                BorrowOperation::MutableArgument,
                "E0601",
                span,
                "use the view for the last time before the exclusive borrow",
            );
        }
    }
}
