//! Explain the conflict selected by the live-borrow check.

use super::*;
use crate::borrow::flow::Loan;
use crate::diag::{BorrowConflict, BorrowOperation};

impl Analyzer<'_> {
    pub(in crate::borrow) fn record_binding_capture(&mut self, id: LocalId, value: &Expr) {
        if !self.report || self.f.locals[id].kind != LocalKind::Const {
            return;
        }
        self.binding_captures[id] = self.initializer_capture(value);
        let mut places = Vec::new();
        self.collect_initializer_places(value, &mut places);
        self.binding_places[id] = places;
        // A `defer` block is walked at each exit it runs at.
        for loan in self.reference_loans(value) {
            crate::borrow::flow::lend(&mut self.loans[id], loan);
        }
        self.direct_ref_places[id] = match &value.kind {
            ExprKind::AddrOf(place, _) if self.owned_storage_root(place).is_some() => Some(place.clone()),
            _ => None,
        };
    }

    // Each recorded place is a possible backing store. An unresolved arm
    // contributes no exact place, but does not erase the other arms' loans.
    fn collect_initializer_places(&self, value: &Expr, places: &mut Vec<Place>) {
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
        } else if !matches!(value.ty, Ty::Str | Ty::Slice(_))
            && !matches!(value.ty, Ty::Ref(id)
                if !self.scoped(self.p.refs[id as usize].0))
        {
            return;
        }
        if let Some((owner, place, ..)) = self.direct_value_borrow(value) {
            if self.owned_storage_root(&place) == Some(owner) && !places.contains(&place) {
                places.push(place.into_owned());
            }
            return;
        }
        match &value.kind {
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
            ExprKind::Local(id) => self.collect_descriptor_places(*id, places),
            ExprKind::If(_, then, Some(otherwise)) => {
                for tail in [then.tail.as_deref(), otherwise.tail.as_deref()].into_iter().flatten() {
                    self.collect_initializer_places(tail, places);
                }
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
        if let Some(place) = place_of(base).and_then(|place| self.direct_ref_target(&place)) {
            if !places.contains(&place) {
                places.push(place);
            }
        }
    }

    fn collect_descriptor_places(&self, id: LocalId, places: &mut Vec<Place>) {
        if self.f.locals[id].kind != LocalKind::Const || self.alias[id] {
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

    /// A live view of the storage at `own`, whose root also holds views. Only
    /// loans tell the two apart: an origin may name either.
    fn scoped_borrow_of(
        &self,
        own: &Place,
        span: Span,
        live: &LiveSet,
    ) -> Option<(LocalId, LiveUse, String)> {
        let Root::Local(owner) = own.root else { return None };
        live.iter().find_map(|&use_| {
            let LiveUse::Local(view) = use_ else { return None };
            let known = if self.var_borrower(view.id) {
                self.flow.loans_at(view.id, span)
            } else {
                &self.loans[view.id]
            };
            let loans = self.loans_read(view, known);
            let named = self.alias_own[view.id].as_ref().is_some_and(|place| place.overlaps(own));
            let borrows =
                view.id != owner && (named || self.loans_overlap(self.f.locals[view.id].ty, loans, own));
            borrows.then(|| (owner, use_, format!("`{}`", self.f.locals[view.id].name)))
        })
    }

    fn live_borrow_of(&self, p: &Place, span: Span, live: &LiveSet) -> Option<(LocalId, LiveUse, String)> {
        if let Some(owner) = self.whole_owner(p) {
            return live.iter().find_map(|&use_| {
                self.borrower_name(use_, owner, span).map(|name| (owner, use_, name.into_owned()))
            });
        }
        if let Some(own) = self.scoped_storage(p) {
            return self.scoped_borrow_of(&own, span, live);
        }
        let element_owner = self.list_element_owner(p);
        let target = if element_owner.is_some() || self.owned_storage_root(p).is_some() {
            Cow::Borrowed(p)
        } else {
            Cow::Owned(self.owned_alias_place(p).or_else(|| self.direct_mut_ref_destination(p))?)
        };
        let owner = element_owner.or_else(|| self.owned_storage_root(&target))?;
        let frees = !self.p.is_copy(self.p.place_ty(self.f, &target));
        let destination_alias = match (p.root, &target) {
            (Root::Local(id), Cow::Owned(_)) => Some(id),
            _ => None,
        };
        live.iter().find_map(|&use_| {
            let overlaps = match use_ {
                // A resolved destination uses its own mutable reference loan.
                LiveUse::Local(view) if destination_alias == Some(view.id) => false,
                LiveUse::Local(view) if self.var_borrower(view.id) => {
                    let loans = self.loans_read(view, self.flow.loans_at(view.id, span));
                    self.loans_overlap(self.f.locals[view.id].ty, loans, &target)
                }
                LiveUse::Local(view) => {
                    let id = view.id;
                    // The write is authorized by the destination and its parents, not its children.
                    let mut chain = std::iter::successors(destination_alias, |&id| self.alias_parents[id]);
                    match self.alias_places[id].as_ref() {
                        Some(place) if !chain.any(|parent| parent == id) => place.overlaps(&target),
                        _ => {
                            self.binding_places[id].iter().any(|place| place.overlaps(&target))
                                || self.loans_overlap(
                                    self.f.locals[id].ty,
                                    self.loans_read(view, &self.loans[id]),
                                    &target,
                                )
                        }
                    }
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
                LiveUse::Iterator(id) => {
                    let iterator = self.live_loops.iter().rev().find(|target| target.id == id)?;
                    frees && iterator.places.iter().any(|place| place.overlaps(&target))
                }
                _ => return None,
            };
            if !overlaps {
                return None;
            }
            self.borrower_name(use_, owner, span).map(|name| (owner, use_, name.into_owned()))
        })
    }

    /// Whether a change of `target` affects what a value of type `ty`, with
    /// `loans`, reads. Overwriting a copy value frees nothing, so that matters
    /// only to a borrow that names the value itself or may refer to it. A type
    /// parameter may own storage, and is not copy.
    pub(in crate::borrow) fn loans_overlap<'l>(
        &self,
        ty: Ty,
        mut loans: impl Iterator<Item = &'l Loan>,
        target: &Place,
    ) -> bool {
        let written = self.p.place_ty(self.f, target);
        let any = !self.p.is_copy(written) || self.refers_to(ty, target);
        loans.any(|loan| (any || loan.exact) && loan.place.overlaps(target))
    }

    /// Whether a reference in a value of type `ty` may refer to `target`, to
    /// a value that `target` is a part of, or to a part of `target`.
    fn refers_to(&self, ty: Ty, target: &Place) -> bool {
        let mut place = Place { root: target.root, path: Vec::new() };
        let mut around = vec![self.p.place_ty(self.f, &place)];
        for projection in &target.path {
            place.path.push(projection.clone());
            around.push(self.p.place_ty(self.f, &place));
        }
        let within = owned_parts(self.p, self.p.place_ty(self.f, target));
        referents(self.p, ty).iter().any(|t| around.contains(t) || within.contains(t))
    }

    pub(in crate::borrow) fn report_live_conflict(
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
            LiveUse::Local(view) => Some(&self.f.locals[view.id]),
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
                LiveUse::Local(view) => capture_span(self.binding_captures[view.id]),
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
                LiveUse::Local(read) => self
                    .pending_view_uses
                    .iter()
                    .rev()
                    .find_map(|&(view, span)| (view == read).then_some(span)),
                LiveUse::CleanupResult { .. } => None,
            },
        };
        self.report_error(diagnostic.with_borrow(conflict));
    }

    pub(super) fn check_live_expr(&mut self, e: &Expr, live: &LiveSet) {
        if self.reported || live.is_empty() {
            return;
        }
        if matches!(e.kind, ExprKind::Closure { .. }) {
            return self.check_live_closure(e, live);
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
            if let Some(conflict) = self.live_borrow_of(p, e.loc.span, live) {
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

    /// A closure borrows what it changes exclusively, from where it is made.
    fn check_live_closure(&mut self, closure: &Expr, live: &LiveSet) {
        for place in self.closure_changes(closure) {
            if let Some(conflict) = self.live_borrow_of(&place, closure.loc.span, live) {
                self.report_live_conflict(
                    conflict,
                    BorrowOperation::MutableArgument,
                    "E0601",
                    closure.loc.span,
                    "use the view for the last time before the mutable call",
                );
                return;
            }
        }
    }

    /// A binding statement moves the parts its pattern binds out of a
    /// matched place, without a `Move` node ([pat.bind]).
    pub(super) fn check_live_pattern_moves(&mut self, value: &Expr, pat: &crate::ir::Pat, live: &LiveSet) {
        let Some(place) = place_of(value) else { return };
        let mut binds = Vec::new();
        crate::flow::pat_binds_ref(pat, &mut Vec::new(), false, &mut binds);
        for (id, path, through) in binds {
            if through || self.p.is_copy(self.f.locals[id].ty) {
                continue;
            }
            let mut part = place.clone();
            part.path.extend(path.into_iter().map(Proj::Field));
            if let Some(conflict) = self.live_borrow_of(&part, self.f.locals[id].decl, live) {
                self.report_live_conflict(
                    conflict,
                    BorrowOperation::Move,
                    "E0603",
                    self.f.locals[id].decl,
                    "use the view for the last time before moving its owner",
                );
                return;
            }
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
        let exclusive = live.iter().find_map(|&use_| match use_ {
            LiveUse::Local(ViewUse { id, .. })
                if id != root
                    && self.f.locals[id].kind == LocalKind::Ref(true)
                    && self.alias_places[id].as_ref().is_some_and(|place| place.overlaps(p)) =>
            {
                Some(id)
            }
            _ => None,
        });
        let Some(id) = exclusive else { return };
        let Some(owner) = self.owned_storage_root(p) else { return };
        let view = format!("`{}`", self.f.locals[id].name);
        self.report_live_conflict(
            (owner, LiveUse::whole(id), view),
            BorrowOperation::Read,
            "E0602",
            span,
            "use the `mut ref` binding for the last time before using its place",
        );
    }

    pub(super) fn check_live_store(&mut self, p: &Place, span: Span, live: &LiveSet) {
        if let Some(conflict) = self.live_borrow_of(p, span, live) {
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
            if let Some(conflict) = self.live_borrow_of(p, loc.span, live) {
                self.report_live_conflict(
                    conflict,
                    BorrowOperation::MutableArgument,
                    "E0601",
                    loc.span,
                    "use the view for the last time before the mutable call",
                );
                return;
            }
        }
    }
}
