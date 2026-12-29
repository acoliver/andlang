//! Supertraits ([trait.decl], [trait.impl]): the bounds a bound implies,
//! the ban on cycles (E0717), and the impls a trait's impl requires (E0703).

use super::gen::Bound;
use super::*;

impl Globals<'_> {
    /// The traits that `b` implies of `t`: itself and its supertraits,
    /// transitively, in terms of `t` and `b`'s arguments. It ends because
    /// no trait is its own supertrait.
    pub(super) fn bound_closure(&mut self, t: Ty, b: &Bound, out: &mut Vec<Bound>) {
        if out.contains(b) {
            return;
        }
        out.push(b.clone());
        for s in self.supers_of(t, b) {
            self.bound_closure(t, &s, out);
        }
    }

    /// The direct supertraits of `b`'s trait, for `t` implementing `b`.
    fn supers_of(&mut self, t: Ty, b: &Bound) -> Vec<Bound> {
        let tr = &self.traits[b.trait_id as usize];
        let supers = tr.supers.clone();
        let mut map = vec![(tr.self_param, t)];
        map.extend(tr.params.iter().copied().zip(b.args.iter().copied()));
        supers.iter().map(|s| self.subst_bound(s, &map)).collect()
    }

    /// The supertraits trait `tid` declares, without any that would make
    /// it its own supertrait (E0717).
    pub(super) fn resolve_supers(&mut self, tid: usize) -> Vec<Bound> {
        let decl = self.traits[tid].decl;
        let mut supers = Vec::new();
        for s in &decl.supers {
            let Some(b) = self.resolve_bound(s) else { continue };
            if self.reaches(b.trait_id, tid as u32) {
                let msg = format!("the trait `{}` is its own supertrait", decl.name.name);
                self.diags.push(Diagnostic::error("E0717", s.span(), msg));
                continue;
            }
            supers.push(b);
        }
        supers
    }

    /// Whether trait `from` is `to` or has it among its supertraits.
    fn reaches(&self, from: u32, to: u32) -> bool {
        from == to || self.traits[from as usize].supers.iter().any(|s| self.reaches(s.trait_id, to))
    }

    /// A type that implements a trait implements its supertraits, under the
    /// impl's own bounds (E0703). Run once every impl is known.
    pub(super) fn check_supertraits(&mut self) {
        for i in 0..self.impls.len() {
            let Some(b) = self.impls[i].trait_.clone() else { continue };
            let (t, span) = (self.impls[i].self_ty, self.impls[i].span);
            for want in self.supers_of(t, &b) {
                if want.args.iter().any(|&a| self.has_error(a)) || self.implements(t, &want) {
                    continue;
                }
                let msg = format!(
                    "the type `{}` does not implement `{}`, which the trait `{}` requires",
                    self.ty_name(t),
                    self.trait_name(&want),
                    self.trait_name(&b)
                );
                self.diags.push(
                    Diagnostic::error("E0703", span, msg).with_help(
                        "an impl of a trait needs an impl of each supertrait, under the same bounds",
                    ),
                );
            }
        }
    }
}
