//! Live uses of one field of a tuple or struct.

use super::*;
use crate::borrow::flow::Loan;

/// A binding that is read later, or the field of it that is. `part` numbers
/// the fields within the type of the binding, each before its own fields, and
/// is 0 for the whole binding. A field ends where that of a `Loan` does.
#[derive(Clone, Copy, PartialEq, Eq, PartialOrd, Ord)]
pub(in crate::borrow) struct ViewUse {
    pub(in crate::borrow) id: LocalId,
    part: usize,
}

impl ViewUse {
    pub(in crate::borrow) fn whole(id: LocalId) -> ViewUse {
        ViewUse { id, part: 0 }
    }
}

impl LiveUse {
    pub(in crate::borrow) fn whole(id: LocalId) -> LiveUse {
        LiveUse::Local(ViewUse::whole(id))
    }
}

/// Ends every live use of `id`. Returns whether there was one.
pub(super) fn end_uses(live: &mut LiveSet, id: LocalId) -> bool {
    let before = live.len();
    live.retain(|usage| !matches!(usage, LiveUse::Local(view) if view.id == id));
    live.len() != before
}

fn leading_fields(path: &[Proj]) -> Vec<u32> {
    path.iter()
        .map_while(|step| match step {
            Proj::Field(field) => Some(*field),
            _ => None,
        })
        .collect()
}

impl Analyzer<'_> {
    fn view_use(&self, id: LocalId, path: &[u32]) -> ViewUse {
        let mut ty = self.f.locals[id].ty;
        let mut part = 0;
        for &field in path {
            let types = self.field_types(ty);
            part += 1 + types[..field as usize].iter().map(|&ty| self.part_count(ty)).sum::<usize>();
            ty = types[field as usize];
        }
        ViewUse { id, part }
    }

    /// The path to the field that `view` reads.
    fn part_path(&self, view: ViewUse) -> Vec<u32> {
        let mut ty = self.f.locals[view.id].ty;
        let mut left = view.part;
        let mut path = Vec::new();
        while left > 0 {
            left -= 1;
            let types = self.field_types(ty);
            let mut field = 0;
            while left >= self.part_count(types[field]) {
                left -= self.part_count(types[field]);
                field += 1;
            }
            path.push(field as u32);
            ty = types[field];
        }
        path
    }

    fn part_count(&self, ty: Ty) -> usize {
        1 + self.field_types(ty).into_iter().map(|ty| self.part_count(ty)).sum::<usize>()
    }

    /// The types of the fields of a tuple or struct that holds borrows.
    fn field_types(&self, ty: Ty) -> Vec<Ty> {
        let count = match ty {
            _ if !self.scoped(ty) => 0,
            Ty::Struct(record) => self.p.structs[record as usize].fields.len(),
            Ty::Tuple(tuple) => self.p.tuples[tuple as usize].len(),
            _ => 0,
        };
        (0..count).map(|field| self.p.proj_ty(ty, &Proj::Field(field as u32))).collect()
    }

    /// The use of the views stored in `place`, a part of a binding.
    pub(in crate::borrow) fn stored_view_use(&self, place: &Place) -> Option<ViewUse> {
        self.stored_view_local(place).filter(|&id| place.root == Root::Local(id))?;
        self.field_read(place)
    }

    /// The views that reading `place` uses, if its root holds any. A field
    /// that cannot borrow uses none.
    pub(super) fn field_read(&self, place: &Place) -> Option<ViewUse> {
        let Root::Local(id) = place.root else { return None };
        let holds = self.f.locals[id].kind == LocalKind::Const || self.var_borrower(id);
        if self.alias[id] || !holds {
            return None;
        }
        let path = leading_fields(&place.path);
        let mut ty = self.f.locals[id].ty;
        for &field in &path {
            if self.static_ref(ty, field) {
                return None;
            }
            ty = self.p.proj_ty(ty, &Proj::Field(field));
        }
        self.scoped(ty).then(|| self.view_use(id, &path))
    }

    /// The loans of `loans` that `view` may read.
    pub(super) fn loans_read<'l>(&self, view: ViewUse, loans: &'l [Loan]) -> impl Iterator<Item = &'l Loan> {
        let path = self.part_path(view);
        loans.iter().filter(move |loan| loan.held.iter().zip(&path).all(|(a, b)| a == b))
    }

    /// Whether the views that `view` reads borrow `owner`. Where no loan of
    /// the binding names the owner its origins do, the loans do not say which
    /// field holds that borrow.
    pub(super) fn use_borrows_owner(&self, view: ViewUse, owner: LocalId) -> bool {
        let names = |loan: &Loan| loan.place.root == Root::Local(owner);
        let loans = &self.loans[view.id];
        self.borrows_owner(view.id, owner)
            && (self.loans_read(view, loans).any(names) || !loans.iter().any(names))
    }

    /// `place` is replaced, so nothing before this reads the views it held. A
    /// use of more than `place` still reads the other fields.
    pub(super) fn end_replaced_uses(&self, place: &Place, live: &mut LiveSet) {
        let Root::Local(id) = place.root else { return };
        let path = leading_fields(&place.path);
        if !self.var_borrower(id) || path.len() != place.path.len() {
            return;
        }
        let uses: Vec<_> = live
            .iter()
            .filter_map(|usage| match usage {
                LiveUse::Local(view) if view.id == id => Some(*view),
                _ => None,
            })
            .collect();
        for view in uses {
            let read = self.part_path(view);
            if !read.iter().zip(&path).all(|(a, b)| a == b) {
                continue;
            }
            live.remove(&LiveUse::Local(view));
            for depth in read.len()..path.len() {
                let around = Place {
                    root: place.root,
                    path: path[..depth].iter().map(|&field| Proj::Field(field)).collect(),
                };
                self.read_other_fields(&around, path[depth], live);
            }
        }
    }

    /// Reads every field of `around` but `replaced`.
    fn read_other_fields(&self, around: &Place, replaced: u32, live: &mut LiveSet) {
        let count = self.field_types(self.p.place_ty(self.f, around)).len() as u32;
        for field in (0..count).filter(|&field| field != replaced) {
            let mut sibling = around.clone();
            sibling.path.push(Proj::Field(field));
            live.extend(self.field_read(&sibling).map(LiveUse::Local));
        }
    }
}
