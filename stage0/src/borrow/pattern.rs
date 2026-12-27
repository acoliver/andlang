//! The origins of the names a pattern binds.

use super::*;

impl Analyzer<'_> {
    /// Pattern bindings take the origins of the matched value; bindings
    /// that borrow parts of a place stand for that place.
    pub(super) fn bind_pat(
        &mut self,
        x: &Expr,
        pat: &crate::ir::Pat,
        moves: bool,
        depth: u32,
        before: &[Stmt],
    ) {
        let mut binds = Vec::new();
        crate::flow::pat_binds_ref(pat, &mut Vec::new(), false, &mut binds);
        let place = place_of(x);
        let mut o = if self.scoped(x.ty) { self.value(x) } else { Origins::new() };
        if let (Some(p), false) = (&place, moves) {
            o.extend(self.place_origins(p));
        }
        let mut statics = Vec::new();
        static_binds(self.p, pat, &mut statics);
        for (id, path, through) in binds {
            self.depth[id] = depth;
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
                if let (Some(p), false, false) = (&place, moves, through) {
                    self.record_pattern_place(id, p, &path);
                }
            }
            if self.scoped(self.f.locals[id].ty) || self.alias[id] {
                let part = pattern_source(x, &path);
                if std::ptr::eq(part, x) {
                    self.add(id, &o);
                } else {
                    self.add(id, &self.component_origins(before, x, part));
                }
                // The payload can borrow other storage in addition to its slot.
                // Keep these places separate from the unique reborrow target.
                if self.report && self.scoped(self.f.locals[id].ty) {
                    let mut places = Vec::new();
                    self.collect_initializer_places(part, &mut places);
                    self.binding_places[id].extend(places);
                }
            }
        }
    }

    // Alternative patterns may select different parts of the same owner.
    fn record_pattern_place(&mut self, id: LocalId, p: &Place, path: &[u32]) {
        let Some(mut selected) = self.owned_alias_place(p) else { return };
        selected.path.extend(path.iter().copied().map(Proj::Field));
        self.alias_storage[id] = self.owned_storage_root(&selected);
        let places = &mut self.binding_places[id];
        if !places.contains(&selected) {
            self.alias_places[id] = places.is_empty().then(|| selected.clone());
            places.push(selected);
        }
    }
}

// Descend only through known constructors. A call or an opaque place
// can still supply any of its loans to the selected field.
fn pattern_source<'a>(mut x: &'a Expr, path: &[u32]) -> &'a Expr {
    for &field in path {
        let next = match &x.kind {
            ExprKind::Tuple(parts) => parts.get(field as usize),
            ExprKind::Struct(_, fields) => fields.iter().find(|(i, _)| *i == field).map(|(_, e)| e),
            ExprKind::Variant(_, v, fields) => {
                fields.iter().find(|(i, _)| crate::ir::variant_field(*v, *i) == field).map(|(_, e)| e)
            }
            _ => None,
        };
        let Some(part) = next else { break };
        x = part;
    }
    x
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
