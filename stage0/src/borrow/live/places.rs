//! The owned places a view may read, through calls, aggregates, patterns and loops.
//! Freeing one of them while the view is live is a conflict.

use super::*;
use crate::borrow::flow::{lend, Loan};

impl Analyzer<'_> {
    // Each recorded place is a possible backing store. An unresolved part
    // contributes no exact place, but does not erase the other parts' loans.
    pub(in crate::borrow) fn collect_value_places(&self, value: &Expr, places: &mut Vec<Place>) {
        if self.value(value).iter().all(|origin| *origin == Origin::Static) {
            return;
        }
        let mut sources = Vec::new();
        self.collect_source_places(value, &mut sources);
        for place in sources {
            if self.may_hold(value.ty, &place) && !places.contains(&place) {
                places.push(place);
            }
        }
    }

    /// What `value` is made from may read, whether or not its type can hold it.
    fn collect_source_places(&self, value: &Expr, places: &mut Vec<Place>) {
        if let Some(place) = place_of(value) {
            return self.collect_place_backing(&self.named_place(&place).unwrap_or(place), places);
        }
        match &value.kind {
            ExprKind::AddrOf(place, _) => self.collect_place_storage(place, places),
            ExprKind::Move(place) | ExprKind::Take(place) => self.collect_place_backing(place, places),
            ExprKind::Temp(x) | ExprKind::Deref(x) | ExprKind::Index(x, _) | ExprKind::Field(x, _) => {
                self.collect_value_places(x, places);
            }
            ExprKind::Slice { base, .. } => self.collect_borrowed_places(base, places),
            ExprKind::Closure { body, captures, .. } => {
                for_each_capture(body, captures, &mut |place| self.collect_place_backing(place, places));
            }
            ExprKind::Intrinsic(_, args) => self.collect_arg_places(args, value.ty, places),
            ExprKind::CallValue(callee, args) => {
                self.collect_value_places(callee, places);
                self.collect_arg_places(args, value.ty, places);
            }
            ExprKind::Call(target, args) | ExprKind::GenericCall(target, _, args) => {
                let first_only = self.derives_from_first(*target);
                for (k, arg) in args.iter().enumerate() {
                    if k == 0 || !first_only || passes_views(arg) {
                        self.collect_arg_places(std::slice::from_ref(arg), value.ty, places);
                    }
                }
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

    pub(in crate::borrow) fn collect_iterator_places(&self, src: &IterSrc, places: &mut Vec<Place>) {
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

    fn collect_arg_places(&self, args: &[CallArg], result: Ty, places: &mut Vec<Place>) {
        for arg in args {
            match arg {
                CallArg::Borrow(value) => {
                    if self.scoped(value.ty) {
                        self.collect_value_places(value, places);
                    }
                    if lends_to(self.p, value.ty, result) {
                        self.collect_storage_places(value, places);
                    }
                }
                CallArg::Take(value) => self.collect_value_places(value, places),
                CallArg::Mut(place, _) | CallArg::MutView(_, place, _) => {
                    self.collect_place_storage(place, places);
                }
            }
        }
    }

    fn collect_borrowed_places(&self, value: &Expr, places: &mut Vec<Place>) {
        if self.scoped(value.ty) {
            self.collect_value_places(value, places);
        }
        if can_lend(self.p, value.ty) {
            self.collect_storage_places(value, places);
        }
    }

    /// The owned places where `value` may be stored.
    fn collect_storage_places(&self, value: &Expr, places: &mut Vec<Place>) {
        if let Some(place) = place_of(value) {
            return self.collect_place_storage(&place, places);
        }
        match &value.kind {
            ExprKind::Deref(x) | ExprKind::Index(x, _) if self.scoped(x.ty) => {
                self.collect_borrowed_places(x, places);
            }
            ExprKind::Temp(x) | ExprKind::Deref(x) | ExprKind::Index(x, _) | ExprKind::Field(x, _) => {
                self.collect_storage_places(x, places);
            }
            _ => {}
        }
    }

    /// What a borrow of `place` itself covers, besides what it views.
    pub(in crate::borrow) fn collect_place_storage(&self, place: &Place, places: &mut Vec<Place>) {
        self.collect_place_backing(place, places);
        places.extend(self.named_storage(place).filter(|own| !places.contains(own)));
    }

    /// The owned storage behind `place`, or what its root's view borrows.
    pub(in crate::borrow) fn collect_place_backing(&self, place: &Place, places: &mut Vec<Place>) {
        for loan in self.place_loans(place) {
            if !places.contains(&loan.place) {
                places.push(loan.place);
            }
        }
    }

    /// What the value of local `id` borrows here.
    pub(in crate::borrow) fn local_loans(&self, id: LocalId) -> &[Loan] {
        self.flow.loans(id).unwrap_or(&self.loans[id])
    }

    /// The owned places that `place` may name, through any references.
    pub(in crate::borrow) fn place_loans(&self, place: &Place) -> Vec<Loan> {
        let inline = self.inline_prefix(place);
        let whole = inline.path.len() == place.path.len();
        if let Some(place) = self.owned_alias_place(&inline) {
            return vec![Loan::of_whole(place, whole)];
        }
        let Root::Local(id) = inline.root else { return Vec::new() };
        let rest = match (self.f.locals[id].ty, inline.path.as_slice()) {
            (Ty::Ref(_), [Proj::Deref, rest @ ..]) => Some(rest),
            (Ty::Ref(_), _) => None,
            (_, path) => Some(path),
        };
        let mut loans = Vec::new();
        for loan in self.local_loans(id) {
            let Some(held) = loan.held_within(&inline.path) else { continue };
            let part = rest.filter(|_| loan.exact).and_then(|rest| {
                let mut part = loan.place.clone();
                part.path.extend(rest.iter().cloned());
                self.owned_storage_root(&part).map(|_| part)
            });
            let exact = whole && part.is_some();
            lend(&mut loans, Loan { held, place: part.unwrap_or_else(|| loan.place.clone()), exact });
        }
        loans
    }

    /// What a binding initialized with `value` borrows.
    pub(in crate::borrow) fn reference_loans(&self, value: &Expr) -> Vec<Loan> {
        let mut loans = Vec::new();
        if matches!(value.ty, Ty::Ref(_) | Ty::Fn(_)) {
            self.collect_reference_loans(value, &mut loans);
        } else {
            self.collect_field_loans(value, &mut loans);
        }
        loans
    }

    /// What `value` borrows, each loan held by the field of a tuple or struct
    /// that stores it.
    fn collect_field_loans(&self, value: &Expr, loans: &mut Vec<Loan>) {
        if !matches!(value.ty, Ty::Struct(_) | Ty::Tuple(_)) {
            return self.collect_inexact_loans(value, loans);
        }
        if self.value(value).iter().all(|origin| *origin == Origin::Static) {
            return;
        }
        let tail = |block: &Block, loans: &mut Vec<Loan>| {
            if let Some(tail) = &block.tail {
                self.collect_field_loans(tail, loans);
            }
        };
        let field = |field: u32, x: &Expr, loans: &mut Vec<Loan>| {
            let mut part = Vec::new();
            self.collect_field_loans(x, &mut part);
            for mut loan in part {
                loan.held.insert(0, field);
                lend(loans, loan);
            }
        };
        let stored = match &value.kind {
            ExprKind::Move(place) | ExprKind::Take(place) => Some(place.clone()),
            _ => place_of(value),
        };
        if let Some(place) = stored {
            let place = self.named_place(&place).unwrap_or(place);
            for loan in self.place_loans(&place) {
                if self.may_hold(value.ty, &loan.place) {
                    lend(loans, Loan { exact: false, ..loan });
                }
            }
            return;
        }
        match &value.kind {
            ExprKind::Struct(_, fields) => fields.iter().for_each(|(i, x)| field(*i, x, loans)),
            ExprKind::Tuple(xs) => (0..).zip(xs).for_each(|(i, x)| field(i, x, loans)),
            ExprKind::Temp(x) => self.collect_field_loans(x, loans),
            ExprKind::Block(block) => tail(block, loans),
            ExprKind::If(_, then, otherwise) => {
                tail(then, loans);
                otherwise.iter().for_each(|block| tail(block, loans));
            }
            ExprKind::Match { arms, .. } => {
                arms.iter().for_each(|arm| self.collect_field_loans(&arm.body, loans));
            }
            ExprKind::Loop(id, block) => {
                block.for_each_break_value(*id, &mut |x| self.collect_field_loans(x, loans));
            }
            _ => self.collect_inexact_loans(value, loans),
        }
    }

    fn collect_reference_loans(&self, value: &Expr, loans: &mut Vec<Loan>) {
        let tail = |block: &Block, loans: &mut Vec<Loan>| {
            if let Some(tail) = &block.tail {
                self.collect_reference_loans(tail, loans);
            }
        };
        match &value.kind {
            ExprKind::AddrOf(place, _) => {
                // A reference does not say which field of its target is read.
                for loan in self.place_loans(place) {
                    lend(loans, Loan::of_whole(loan.place, loan.exact));
                }
                self.named_storage(place).into_iter().for_each(|own| lend(loans, Loan::of_whole(own, false)));
            }
            ExprKind::Local(id) => self.local_loans(*id).iter().for_each(|loan| lend(loans, loan.clone())),
            ExprKind::Closure { body, captures, .. } => for_each_capture(body, captures, &mut |place| {
                // The closure uses an owned place itself, not a view of it.
                let owned = matches!(place.root, Root::Local(id)
                    if !self.alias[id] && !self.scoped(self.f.locals[id].ty));
                for loan in self.place_loans(place) {
                    lend(loans, Loan::of_whole(loan.place, loan.exact || owned));
                }
                if matches!(place.root, Root::Local(id) if self.alias[id]) {
                    self.named_storage(place)
                        .into_iter()
                        .for_each(|own| lend(loans, Loan::of_whole(own, false)));
                }
            }),
            ExprKind::Block(block) => tail(block, loans),
            ExprKind::If(_, then, Some(otherwise)) => {
                tail(then, loans);
                tail(otherwise, loans);
            }
            ExprKind::Match { arms, .. } => {
                arms.iter().for_each(|arm| self.collect_reference_loans(&arm.body, loans));
            }
            _ => self.collect_inexact_loans(value, loans),
        }
    }

    fn collect_inexact_loans(&self, value: &Expr, loans: &mut Vec<Loan>) {
        let mut places = Vec::new();
        self.collect_value_places(value, &mut places);
        places.into_iter().for_each(|place| lend(loans, Loan::of_whole(place, false)));
    }

    /// What `ref name = place` names. An alias of a reference shares its
    /// loans.
    pub(in crate::borrow) fn alias_loans(&self, place: &Place) -> Vec<Loan> {
        match (place.root, place.path.as_slice()) {
            (Root::Local(id), []) if matches!(self.f.locals[id].ty, Ty::Ref(_)) => {
                self.local_loans(id).to_vec()
            }
            _ => self.place_loans(place),
        }
    }

    /// The local owning the list that `place` is an element of, or a part of
    /// an element. A borrow of an element covers the list ([own.excl]).
    pub(in crate::borrow) fn list_element_owner(&self, place: &Place) -> Option<LocalId> {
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
    pub(in crate::borrow) fn inline_prefix(&self, place: &Place) -> Place {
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

/// The places through which a closure uses what it captures. It borrows
/// only those, not the whole of each captured local ([own.excl]).
fn for_each_capture(body: &Expr, captures: &[(LocalId, bool)], visit: &mut dyn FnMut(&Place)) {
    crate::ir::for_each_place(body, &mut |place| {
        if matches!(place.root, Root::Local(id) if captures.iter().any(|&(c, _)| c == id)) {
            visit(place);
        }
    });
}
