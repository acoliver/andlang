//! The storage behind a place, and the local whose borrow an argument carries.

use super::*;
use crate::ir::IntTy;

impl Analyzer<'_> {
    pub(super) fn whole_owner(&self, p: &Place) -> Option<LocalId> {
        let Root::Local(owner) = p.root else { return None };
        (p.path.is_empty() && !self.alias[owner] && !self.scoped(self.f.locals[owner].ty)).then_some(owner)
    }

    /// The place whose own storage a borrow of `place` covers, if its root
    /// holds views as well as storage, as a `List[str]` does.
    pub(super) fn scoped_storage(&self, place: &Place) -> Option<Place> {
        let Root::Local(id) = place.root else { return None };
        let ty = self.f.locals[id].ty;
        let own = !self.alias[id] && self.scoped(ty) && can_lend(self.p, ty) && !self.through_view(place);
        own.then(|| self.inline_prefix(place))
    }

    /// As [`Self::scoped_storage`], for a place that an alias may name.
    pub(super) fn named_storage(&self, place: &Place) -> Option<Place> {
        match place.root {
            Root::Local(id) if self.alias[id] && !self.through_view(place) => self.alias_own[id].clone(),
            _ => self.scoped_storage(place),
        }
    }

    /// The loop variable `var` borrows an element of `p`, as `ref var = p[i]`
    /// does. Reading it uses the borrow even if no iteration follows.
    pub(super) fn bind_element_owner(&mut self, var: LocalId, p: &Place) {
        self.alias_own[var] = self.named_storage(p);
        let outer = self.inline_alias_root(p);
        let source = self
            .alias_initializer_source(p)
            .or_else(|| self.stable_slice_local(p))
            .or_else(|| outer.and_then(|root| self.alias_borrow_source[root]));
        self.alias_borrow_source[var] = source;
        if source.is_none() {
            self.alias_box_owner[var] = match outer {
                Some(root) => self.alias_storage[root].or(self.alias_box_owner[root]),
                None => self
                    .owned_storage_root(p)
                    .or_else(|| self.list_element_owner(p))
                    .or_else(|| self.scoped_storage(p).and_then(|_| self.storage_root(p, true))),
            };
        }
    }

    /// Whether `place` is reached through a reference or slice that its root
    /// holds, so that it is not stored in the root.
    pub(super) fn through_view(&self, place: &Place) -> bool {
        let Root::Local(id) = place.root else { return false };
        let mut ty = self.f.locals[id].ty;
        place.path.iter().any(|projection| {
            let view =
                matches!((projection, ty), (Proj::Deref, Ty::Ref(_)) | (Proj::Index(..), Ty::Slice(_)));
            ty = self.p.proj_ty(ty, projection);
            view
        })
    }

    /// The place that a `ref` binding to a part of a scoped value stands for.
    /// Reading the binding copies what is stored there.
    pub(super) fn named_place(&self, place: &Place) -> Option<Place> {
        let Root::Local(id) = place.root else { return None };
        let mut named = self.alias_source[id].clone()?;
        named.path.extend(place.path.iter().cloned());
        Some(named)
    }

    /// Those of `origins` that a value of type `ty` can hold. A `str` read
    /// from a `List[str]` does not borrow the list, only what the list views.
    pub(super) fn held_origins(&self, origins: Origins, ty: Ty) -> Origins {
        let mut held = Origins::new();
        let mut seen = Vec::new();
        let mut rest: Vec<Origin> = origins.into_iter().collect();
        while let Some(origin) = rest.pop() {
            match origin {
                Origin::Local(id) if !self.may_hold(ty, &Place::local(id)) => {
                    if !seen.contains(&id) {
                        seen.push(id);
                        rest.extend(self.origins[id].iter().copied());
                    }
                }
                _ => {
                    held.insert(origin);
                }
            }
        }
        held
    }

    /// Whether a value of type `ty` can borrow the storage at `place`. Only
    /// a place whose root also holds views needs the types to tell.
    pub(super) fn may_hold(&self, ty: Ty, place: &Place) -> bool {
        let Root::Local(id) = place.root else { return true };
        !self.scoped(self.f.locals[id].ty) || may_refer(self.p, ty, self.p.place_ty(self.f, place))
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

/// Whether a value of type `view` can refer to storage that a value of type
/// `owner` owns. A closure, a raw pointer or a type parameter may refer to
/// anything.
fn may_refer(p: &Program, view: Ty, owner: Ty) -> bool {
    fn go(p: &Program, view: Ty, owned: &[Ty], seen: &mut Vec<Ty>) -> bool {
        owned_parts(p, view).into_iter().any(|part| {
            if seen.contains(&part) {
                return false;
            }
            seen.push(part);
            let target = match part {
                Ty::Str => return owned.iter().any(|&t| is_text(t)),
                Ty::Slice(s) => p.slices[s as usize],
                Ty::Ref(r) => p.refs[r as usize].0,
                Ty::Fn(_) | Ty::Ptr(_) | Ty::Param(_) | Ty::Formatter | Ty::Infer(_) | Ty::Error => {
                    return true
                }
                _ => return false,
            };
            owned.contains(&target)
                || (is_text(target) && owned.iter().any(|&t| is_text(t)))
                || go(p, target, owned, seen)
        })
    }
    let owned = owned_parts(p, owner);
    owned.iter().any(|part| matches!(part, Ty::Fn(_) | Ty::Param(_))) || go(p, view, &owned, &mut Vec::new())
}

/// Storage that a `str` can view, and that a `[u8]` can.
fn is_text(t: Ty) -> bool {
    matches!(t, Ty::String | Ty::Int(IntTy::U8))
}
