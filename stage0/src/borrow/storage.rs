//! The storage behind a place, and the local whose borrow an argument carries.

use super::*;

impl Analyzer<'_> {
    pub(super) fn whole_owner(&self, p: &Place) -> Option<LocalId> {
        let Root::Local(owner) = p.root else { return None };
        (p.path.is_empty() && !self.alias[owner] && !self.scoped(self.f.locals[owner].ty)).then_some(owner)
    }

    pub(super) fn borrows_owner(&self, view: LocalId, owner: LocalId) -> bool {
        if let Some(loans) = self.flow.loans(view).filter(|_| self.var_borrower(view)) {
            return loans.iter().any(|loan| loan.place.root == Root::Local(owner));
        }
        // A closure's origins name its captures. Its loans also name what a
        // captured view borrows.
        if matches!(self.f.locals[view].ty, Ty::Fn(_))
            && self.loans[view].iter().any(|loan| loan.place.root == Root::Local(owner))
        {
            return true;
        }
        let origins = &self.origins[view];
        origins.contains(&Origin::Local(owner)) || origins.contains(&Origin::Param(owner))
    }

    /// Whether the views stored in `place`, a part of `view`, borrow `owner`.
    /// Where no loan of `view` names the owner its origins do, the loans do
    /// not say which field holds that borrow.
    fn part_borrows_owner(&self, view: LocalId, place: &Place, owner: LocalId) -> bool {
        let lent = |loans: &[flow::Loan]| loans.iter().any(|loan| loan.place.root == Root::Local(owner));
        self.borrows_owner(view, owner) && (lent(&self.place_loans(place)) || !lent(self.local_loans(view)))
    }

    /// The part of a binding that `arg` reads views from, or slices.
    fn stored_view_arg(&self, arg: &CallArg) -> Option<(LocalId, Place)> {
        let (CallArg::Borrow(value) | CallArg::Take(value)) = arg else { return None };
        let mut value = value;
        while let ExprKind::Slice { base, .. } = &value.kind {
            value = base;
        }
        let place = place_of(value)?;
        if place.path.is_empty() && !matches!(place.root, Root::Local(id) if self.alias[id]) {
            return None;
        }
        Some((self.stored_view_local(&place)?, place))
    }

    pub(super) fn bound_view_of(&self, arg: &CallArg, owner: LocalId) -> Option<LocalId> {
        if let Some((view, place)) = self.stored_view_arg(arg) {
            return self.part_borrows_owner(view, &place, owner).then_some(view);
        }
        let view = match arg {
            CallArg::Mut(p, _) => self.bound_place_source(p)?,
            CallArg::MutView(_, p, _) => {
                self.inline_alias_root(p).or_else(|| self.stable_ref_projection(p))?
            }
            _ => self.retained_view_binding(arg)?,
        };
        self.borrows_owner(view, owner).then_some(view)
    }

    pub(super) fn bound_place_source(&self, place: &Place) -> Option<LocalId> {
        self.inline_alias_root(place)
            .or_else(|| self.stable_ref_projection(place))
            .or_else(|| self.slice_place_backing(place).map(|(id, _)| id))
    }

    pub(super) fn inline_alias_root(&self, p: &Place) -> Option<LocalId> {
        self.storage_root(p, false).filter(|&id| self.alias[id])
    }

    pub(super) fn owned_storage_root(&self, place: &Place) -> Option<LocalId> {
        let root = self.storage_root(place, true)?;
        self.whole_owner(&Place::local(root))
    }

    pub(super) fn owned_alias_place(&self, place: &Place) -> Option<Place> {
        if self.owned_storage_root(place).is_some() {
            return Some(place.clone());
        }
        let id = self.inline_alias_root(place)?;
        let mut source = self.alias_places[id].clone()?;
        source.path.extend(place.path.iter().cloned());
        Some(source)
    }

    pub(super) fn box_address_owner(&self, place: &Place) -> Option<LocalId> {
        if !place.path.iter().any(|proj| matches!(proj, Proj::Deref)) {
            return None;
        }
        // Storage-root tracking permits Box dereferences after inline projections.
        // The whole-owner check excludes the separate root-reference case.
        self.owned_storage_root(place)
    }

    // Fields and fixed-array elements stay inside the root storage.
    // A box owns the storage behind its dereference; other pointers and
    // views can reach unrelated storage.
    pub(super) fn storage_root(&self, p: &Place, follow_owner: bool) -> Option<LocalId> {
        let Root::Local(id) = p.root else { return None };
        let mut ty = self.f.locals[id].ty;
        for (depth, projection) in p.path.iter().enumerate() {
            match projection {
                Proj::Field(_) => {}
                Proj::Index(..) if matches!(ty, Ty::Array(_)) => {}
                Proj::Deref if follow_owner && matches!(ty, Ty::Boxed(_)) => {}
                // The root reference has tracked origins; a reference
                // reached through a field may have different origins.
                Proj::Deref if follow_owner && depth == 0 && matches!(ty, Ty::Ref(_)) => {}
                _ => return None,
            }
            ty = self.p.proj_ty(ty, projection);
        }
        Some(id)
    }

    /// The binding that holds the views stored in `place`, a part of an array,
    /// a list, a tuple or a struct. An alias stands for the binding it names.
    pub(super) fn stored_view_local(&self, place: &Place) -> Option<LocalId> {
        let Root::Local(id) = place.root else { return None };
        let mut ty = self.f.locals[id].ty;
        for projection in &place.path {
            let stored = match projection {
                Proj::Field(_) => true,
                Proj::Index(..) => matches!(ty, Ty::Array(_) | Ty::Slice(_)) || self.borrow_list(ty),
                Proj::Deref => false,
            };
            if !stored {
                return None;
            }
            ty = self.p.proj_ty(ty, projection);
        }
        let holder = if self.alias[id] { self.alias_storage[id]? } else { id };
        let holds = self.f.locals[holder].kind == LocalKind::Const || self.var_borrower(holder);
        (holds && self.scoped(ty)).then_some(holder)
    }

    pub(super) fn retained_view_binding(&self, arg: &CallArg) -> Option<LocalId> {
        let (CallArg::Borrow(value) | CallArg::Take(value)) = arg else { return None };
        if matches!(value.kind, ExprKind::Slice { .. }) {
            return self.subview_local(value).map(|view| view.id);
        }
        if let Some(source) = self.stable_view_base(value).or_else(|| self.stable_as_str_source(value)) {
            return Some(source);
        }
        // A borrowed array is passed by address even when it is Copy.
        if matches!(arg, CallArg::Borrow(_)) && matches!(value.ty, Ty::Array(_)) {
            let place = place_of(value)?;
            return self
                .inline_alias_root(&place)
                .or_else(|| self.stable_ref_projection(&place))
                .or_else(|| self.slice_backing_source(&place))
                .or_else(|| self.stored_view_local(&place));
        }
        // Move checking has already rewritten consumed non-Copy locals.
        let (view, reborrow) = match &value.kind {
            ExprKind::Local(view) => (*view, false),
            ExprKind::Move(p) | ExprKind::Take(p) if p.path.is_empty() => match p.root {
                Root::Local(view) => (view, false),
                Root::Static(_) => return None,
            },
            ExprKind::AddrOf(p, _) => (self.bound_place_source(p)?, true),
            ExprKind::Field(..) | ExprKind::Index(..) => (self.inline_alias_root(&place_of(value)?)?, false),
            _ => return None,
        };
        let retains_borrow = match self.f.locals[view].kind {
            LocalKind::Const => self.scoped(value.ty),
            LocalKind::Var => self.var_borrower(view),
            // Do not count ordinary copied reads as retained borrows.
            LocalKind::Ref(_) => matches!(arg, CallArg::Borrow(_)) && !self.p.is_copy(value.ty),
            _ => false,
        };
        (reborrow || retains_borrow).then_some(view)
    }
}
