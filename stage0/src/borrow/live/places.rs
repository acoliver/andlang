//! The owned places a view may read, through calls, aggregates, patterns and loops.
//! Freeing one of them while the view is live is a conflict.

use super::*;

impl Analyzer<'_> {
    // Each recorded place is a possible backing store. An unresolved part
    // contributes no exact place, but does not erase the other parts' loans.
    pub(in crate::borrow) fn collect_value_places(&self, value: &Expr, places: &mut Vec<Place>) {
        if self.value(value).iter().all(|origin| *origin == Origin::Static) {
            return;
        }
        if let Some(place) = place_of(value) {
            return self.collect_place_backing(&place, places);
        }
        match &value.kind {
            ExprKind::AddrOf(place, _) | ExprKind::Move(place) | ExprKind::Take(place) => {
                self.collect_place_backing(place, places);
            }
            ExprKind::Temp(x) | ExprKind::Deref(x) | ExprKind::Index(x, _) | ExprKind::Field(x, _) => {
                self.collect_value_places(x, places);
            }
            ExprKind::Slice { base, .. } => self.collect_borrowed_places(base, places),
            ExprKind::Intrinsic(_, args) => self.collect_arg_places(args, places),
            ExprKind::CallValue(callee, args) => {
                self.collect_value_places(callee, places);
                self.collect_arg_places(args, places);
            }
            ExprKind::Call(target, args) | ExprKind::GenericCall(target, _, args) => {
                let count = if self.derives_from_first(*target) { args.len().min(1) } else { args.len() };
                self.collect_arg_places(&args[..count], places);
            }
            ExprKind::Struct(_, fields) | ExprKind::Variant(_, _, fields) => {
                fields.iter().for_each(|(_, x)| self.collect_value_places(x, places));
            }
            ExprKind::Tuple(xs) | ExprKind::Array(xs) => {
                xs.iter().for_each(|x| self.collect_value_places(x, places));
            }
            ExprKind::Repeat(x, _) => self.collect_value_places(x, places),
            ExprKind::Block(block) => self.collect_tail_places(block, places),
            ExprKind::If(_, then, otherwise) => {
                self.collect_tail_places(then, places);
                otherwise.iter().for_each(|block| self.collect_tail_places(block, places));
            }
            ExprKind::Match { arms, .. } => {
                arms.iter().for_each(|arm| self.collect_value_places(&arm.body, places));
            }
            ExprKind::Loop(id, block) => {
                block.for_each_break_value(*id, &mut |x| self.collect_value_places(x, places));
            }
            _ => {}
        }
    }

    pub(super) fn collect_iterator_places(&self, src: &IterSrc, places: &mut Vec<Place>) {
        match src {
            IterSrc::Elems(place, ..) => self.collect_place_backing(place, places),
            IterSrc::Split(text, separator) => {
                self.collect_value_places(text, places);
                self.collect_value_places(separator, places);
            }
            IterSrc::Chars(text)
            | IterSrc::Bytes(text)
            | IterSrc::CharIndices(text)
            | IterSrc::Lines(text) => self.collect_value_places(text, places),
        }
    }

    fn collect_tail_places(&self, block: &Block, places: &mut Vec<Place>) {
        if let Some(tail) = &block.tail {
            self.collect_value_places(tail, places);
        }
    }

    fn collect_arg_places(&self, args: &[CallArg], places: &mut Vec<Place>) {
        for arg in args {
            match arg {
                CallArg::Borrow(value) => self.collect_borrowed_places(value, places),
                CallArg::Take(value) => self.collect_value_places(value, places),
                CallArg::Mut(place, _) | CallArg::MutView(_, place, _) => {
                    self.collect_place_backing(place, places);
                }
            }
        }
    }

    fn collect_borrowed_places(&self, value: &Expr, places: &mut Vec<Place>) {
        if self.scoped(value.ty) {
            self.collect_value_places(value, places);
        } else if let Some(place) = place_of(value).filter(|_| can_lend(self.p, value.ty)) {
            self.collect_place_backing(&place, places);
        }
    }

    /// The owned storage behind `place`, or what its root's view borrows.
    pub(in crate::borrow) fn collect_place_backing(&self, place: &Place, places: &mut Vec<Place>) {
        let place = self.inline_prefix(place);
        let owned = self.named_place(&place);
        let found = match (&owned, place.root) {
            (Some(place), _) => std::slice::from_ref(place),
            (None, Root::Local(id)) => self.lent_places[id].as_slice(),
            (None, Root::Static(_)) => return,
        };
        for place in found {
            if !places.contains(place) {
                places.push(place.clone());
            }
        }
    }

    /// The one owned place that `place` names, through any references.
    fn named_place(&self, place: &Place) -> Option<Place> {
        if let Some(owned) = self.owned_alias_place(place) {
            return Some(owned);
        }
        let Root::Local(id) = place.root else { return None };
        let rest = match (self.f.locals[id].ty, place.path.as_slice()) {
            (Ty::Ref(_), [Proj::Deref, rest @ ..]) => rest,
            (Ty::Ref(_), _) => return None,
            (_, path) => path,
        };
        let mut target = self.ref_targets[id].clone()?;
        target.path.extend(rest.iter().cloned());
        self.owned_storage_root(&target)?;
        Some(target)
    }

    /// The place a reference made by `value` refers to.
    pub(super) fn reference_target(&self, value: &Expr) -> Option<Place> {
        match &value.kind {
            ExprKind::AddrOf(place, _) => self.named_place(place),
            ExprKind::Local(id) if matches!(value.ty, Ty::Ref(_)) => self.ref_targets[*id].clone(),
            _ => None,
        }
    }

    /// What `ref name = place` names. An alias of a reference shares its
    /// target.
    pub(in crate::borrow) fn alias_target(&self, place: &Place) -> Option<Place> {
        match (place.root, place.path.as_slice()) {
            (Root::Local(id), []) if matches!(self.f.locals[id].ty, Ty::Ref(_)) => {
                self.ref_targets[id].clone()
            }
            _ => self.named_place(place),
        }
    }

    /// The local owning the list that `place` is an element of, or a part of
    /// an element. A borrow of an element covers the list ([own.excl]).
    pub(super) fn list_element_owner(&self, place: &Place) -> Option<LocalId> {
        let Root::Local(id) = place.root else { return None };
        let mut ty = self.f.locals[id].ty;
        let mut element = false;
        for projection in &place.path {
            match (projection, ty) {
                (Proj::Field(_), _) | (Proj::Index(..), Ty::Array(_)) | (Proj::Deref, Ty::Boxed(_)) => {}
                (Proj::Index(..), Ty::Struct(s)) if self.p.structs[s as usize].seq => element = true,
                _ => return None,
            }
            ty = self.p.proj_ty(ty, projection);
        }
        self.whole_owner(&Place::local(id)).filter(|_| element)
    }

    /// `place` up to its first step into a list's buffer: changing the list
    /// changes the element.
    fn inline_prefix(&self, place: &Place) -> Place {
        let mut prefix = Place { root: place.root, path: Vec::new() };
        for projection in &place.path {
            prefix.path.push(projection.clone());
            if self.storage_root(&prefix, true).is_none() {
                prefix.path.pop();
                break;
            }
        }
        prefix
    }
}
