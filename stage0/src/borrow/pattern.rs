//! The origins of the names a pattern binds.

use super::*;

impl Analyzer<'_> {
    /// Pattern bindings take the origins of the matched value; bindings
    /// that borrow parts of a place stand for that place.
    pub(super) fn bind_pat(&mut self, x: &Expr, pat: &crate::ir::Pat, moves: bool, depth: u32) {
        let mut binds = Vec::new();
        crate::flow::pat_binds_ref(pat, &mut Vec::new(), false, &mut binds);
        let place = place_of(x);
        let viewed = if self.scoped(x.ty) { self.value(x) } else { Origins::new() };
        let mut named = viewed.clone();
        if let (Some(p), false) = (&place, moves) {
            named.extend(self.place_origins(p));
        }
        let mut places = Vec::new();
        if self.report && self.scoped(x.ty) {
            self.collect_value_places(x, &mut places);
        }
        let mut statics = Vec::new();
        static_binds(self.p, pat, &mut statics);
        for (id, ..) in &binds {
            self.forget_loans(*id);
        }
        for (id, path, through) in binds {
            self.depth[id] = depth;
            self.temps.matched_at[id] = Some(x.loc.span);
            // A name bound to a `ref(static) str` field holds static text
            // whatever the matched value borrows (E0611 keeps it static).
            if statics.contains(&id) {
                self.add(id, &Origins::from([Origin::Static]));
                continue;
            }
            // Beneath a `Deref` a binding borrows what the matched borrow
            // points to, so it has that borrow's origins.
            let borrows = (place.is_some() && !moves) || through;
            if borrows && !self.p.is_copy(self.f.locals[id].ty) {
                self.alias[id] = true;
                if let Some(matched) = place.as_ref().filter(|_| !moves && !through) {
                    self.record_pattern_place(id, matched, &path);
                }
            }
            if self.scoped(self.f.locals[id].ty) || self.alias[id] {
                // A copied view does not borrow the place it was read from.
                let copied = !self.alias[id] && self.scoped(x.ty);
                self.add(id, if copied { &viewed } else { &named });
                if self.report {
                    let part = place.as_ref().filter(|_| self.alias[id] && !moves && !through);
                    self.lend_to_binding(id, &places, part, &path);
                }
            }
        }
    }

    /// A pattern borrows the selected payload. Replacing an ancestor
    /// overlaps it, but writing a sibling does not. Alternative patterns
    /// may bind the same name to more than one projection.
    fn record_pattern_place(&mut self, id: LocalId, matched: &Place, path: &[u32]) {
        let Some(mut selected) = self.owned_alias_place(matched) else { return };
        selected.path.extend(path.iter().map(|&field| Proj::Field(field)));
        self.alias_storage[id] = self.owned_storage_root(&selected);
        if !self.binding_places[id].contains(&selected) {
            // A later ref binding can reuse a unique target. An or-pattern
            // with different targets has no such single place.
            self.alias_places[id] = self.binding_places[id].is_empty().then(|| selected.clone());
            self.binding_places[id].push(selected);
        }
    }

    /// `id` may read `places`, and the part of the matched place it names.
    /// Alternative patterns may bind one name to more than one part.
    fn lend_to_binding(&mut self, id: LocalId, places: &[Place], matched: Option<&Place>, path: &[u32]) {
        let mut lent = places.to_vec();
        if let Some(matched) = matched {
            let mut part = matched.clone();
            part.path.extend(path.iter().map(|&field| Proj::Field(field)));
            self.collect_place_backing(&part, &mut lent);
        }
        let loans = lent.into_iter().map(|place| flow::Loan::of_whole(place, false)).collect();
        self.bind_loans(id, loans);
    }
}

/// The names `pat` binds directly to a `ref(static) str` field of a struct
/// or variant.
fn static_binds(p: &Program, pat: &crate::ir::Pat, out: &mut Vec<LocalId>) {
    use crate::ir::Pat;
    let field = |p: &Program, f: &[(u32, Pat)], st: &dyn Fn(u32) -> bool, out: &mut Vec<LocalId>| {
        for (i, sub) in f {
            match sub {
                Pat::Bind(id, None) if st(*i) => out.push(*id),
                _ => static_binds(p, sub, out),
            }
        }
    };
    match pat {
        Pat::Struct(sid, fs) => {
            field(p, fs, &|i| p.structs[*sid as usize].fields[i as usize].static_ref, out)
        }
        Pat::Variant(eid, v, fs) => {
            field(p, fs, &|i| p.enums[*eid as usize].variants[*v as usize].fields[i as usize].static_ref, out)
        }
        Pat::Bind(_, Some(sub)) | Pat::Deref(sub) => static_binds(p, sub, out),
        Pat::Tuple(ps) => ps.iter().for_each(|q| static_binds(p, q, out)),
        // A name is static only if every alternative binds it to a static
        // field.
        Pat::Or(ps) => {
            let mut each = ps.iter().map(|q| {
                let mut v = Vec::new();
                static_binds(p, q, &mut v);
                v
            });
            if let Some(first) = each.next() {
                let rest: Vec<Vec<LocalId>> = each.collect();
                out.extend(first.into_iter().filter(|id| rest.iter().all(|r| r.contains(id))));
            }
        }
        _ => {}
    }
}
