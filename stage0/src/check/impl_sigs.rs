//! Impl methods against the trait methods they implement ([trait.impl],
//! E0716). A call is typed from the trait's signature and then goes to the
//! impl's method, so the two must agree.

use super::gen::Bound;
use super::*;

impl Globals<'_> {
    pub(super) fn check_impl_sigs(&mut self) {
        for i in 0..self.impls.len() {
            let Some(bound) = self.impls[i].trait_.clone() else { continue };
            let mut methods: Vec<usize> = self.impls[i].methods.values().copied().collect();
            methods.sort_unstable();
            for m in methods {
                if let Some((span, msg)) = self.sig_difference(i, &bound, m) {
                    self.diags.push(Diagnostic::error("E0716", span, msg).with_help(
                        "an impl's method has the signature its trait declares; only parameter names may differ, and bounds may be weaker",
                    ));
                }
            }
        }
    }

    /// The first difference between method `m` of impl `i` and the method
    /// of the trait `bound` that it implements. Types are compared in terms
    /// of the trait method's own generic parameters.
    fn sig_difference(&mut self, i: usize, bound: &Bound, m: usize) -> Option<(Span, String)> {
        let t = self.fns[m].implements?;
        let (decl, tdecl) = (self.fns[m].decl, self.fns[t].decl);
        let (name, tname) = (&decl.name.name, self.trait_name(bound));
        let at = decl.name.span;
        let (n, want) = (decl.generics.len(), tdecl.generics.len());
        if n != want {
            let msg = format!(
                "the method `{name}` has {n} generic parameter(s), but the trait `{tname}` declares {want}"
            );
            return Some((at, msg));
        }
        let (sig, tsig) = (self.sigs[m].clone(), self.sigs[t].clone());
        if sig.has_self != tsig.has_self {
            let (has, declares) = if sig.has_self { ("takes", "without") } else { ("does not take", "with") };
            let msg = format!(
                "the method `{name}` {has} `self`, but the trait `{tname}` declares it {declares} `self`"
            );
            return Some((at, msg));
        }
        let (n, want) = (decl.params.len(), tdecl.params.len());
        if n != want {
            let msg =
                format!("the method `{name}` has {n} parameter(s), but the trait `{tname}` declares {want}");
            return Some((at, msg));
        }
        let trait_ = &self.traits[bound.trait_id as usize];
        let mut tmap = vec![(trait_.self_param, self.impls[i].self_ty)];
        tmap.extend(trait_.params.iter().copied().zip(bound.args.iter().copied()));
        let map = match self.own_params_map(i, m, t, &tmap) {
            Ok(map) => map,
            Err((p, b)) => {
                let (b, p) = (self.trait_name(&b), &self.params[p as usize].name);
                let msg =
                    format!("the method `{name}` requires `{b}` of `{p}`, but the trait `{tname}` does not");
                return Some((at, msg));
            }
        };
        for (p, tp) in sig.params.iter().zip(&tsig.params) {
            if p.mode != tp.mode {
                let (have, want) = (mode_words(p.mode), mode_words(tp.mode));
                let msg = format!(
                    "the parameter `{}` of `{name}` is {have}, but the trait `{tname}` declares it as {want}",
                    p.name
                );
                return Some((p.span, msg));
            }
            if let Some((have, want)) = self.types_differ(p.ty, &map, tp.ty, &tmap) {
                let msg = format!(
                    "the parameter `{}` of `{name}` has type `{have}`, but the trait `{tname}` declares `{want}`",
                    p.name
                );
                return Some((p.span, msg));
            }
        }
        let (have, want) = self.types_differ(sig.ret, &map, tsig.ret, &tmap)?;
        Some((at, format!("the method `{name}` returns `{have}`, but the trait `{tname}` declares `{want}`")))
    }

    /// What the own generic parameters of impl method `m` stand for in the
    /// trait method `t`: its parameters by position, and for an associated
    /// type a bound leaves open, the one the trait's bound has. `Err` is a
    /// parameter with a bound that the trait's bounds do not imply.
    fn own_params_map(
        &mut self,
        i: usize,
        m: usize,
        t: usize,
        tmap: &[(u32, Ty)],
    ) -> Result<Vec<(u32, Ty)>, (u32, Bound)> {
        let n = self.fns[m].decl.generics.len();
        let first = self.impls[i].params.len();
        let own = self.fns[m].generics[first..first + n].to_vec();
        let hidden = self.fns[m].generics[first + n..].to_vec();
        let town = self.fns[t].generics[tmap.len()..tmap.len() + n].to_vec();
        let mut map: Vec<(u32, Ty)> = own.iter().copied().zip(town.iter().map(|&p| Ty::Param(p))).collect();
        for (&p, &tp) in own.iter().zip(&town) {
            let mut implied = Vec::new();
            for b in self.params[tp as usize].bounds.clone() {
                let b = self.subst_bound(&b, tmap);
                self.bound_closure(Ty::Param(tp), &b, &mut implied);
            }
            for b in self.params[p as usize].bounds.clone() {
                let want = self.subst_bound(&b, &map);
                let Some(found) = implied.iter().find(|x| self.gives(x, &b, &want, &hidden)) else {
                    return Err((p, want));
                };
                let open = b.args.iter().zip(&found.args);
                map.extend(open.filter_map(|(&a, &have)| open_param(a, &hidden).map(|h| (h, have))));
            }
        }
        Ok(map)
    }

    /// Whether the implied bound `x` gives `b` (`want` once substituted); an
    /// associated type that `b` leaves open can be anything.
    fn gives(&self, x: &Bound, b: &Bound, want: &Bound, hidden: &[u32]) -> bool {
        let declared = self.traits[b.trait_id as usize].declared;
        let open = |k: usize| k >= declared && open_param(b.args[k], hidden).is_some();
        x.trait_id == b.trait_id && (0..b.args.len()).all(|k| open(k) || x.args[k] == want.args[k])
    }

    /// The types for every generic parameter of method `m`, given those of
    /// its impl's and its own: an associated type a bound leaves open comes
    /// from the impl that applies to the bounded type.
    pub(super) fn with_open_assoc(&mut self, m: usize, mut tys: Vec<Ty>) -> Vec<Ty> {
        let generics = self.fns[m].generics.clone();
        let (given, hidden) = generics.split_at(tys.len());
        let map: Vec<(u32, Ty)> = given.iter().copied().zip(tys.iter().copied()).collect();
        for &(p, t) in &map {
            for b in self.params[p as usize].bounds.clone() {
                let open: Vec<usize> =
                    (0..b.args.len()).filter(|&k| open_param(b.args[k], hidden).is_some()).collect();
                if open.is_empty() {
                    continue;
                }
                let b = self.subst_bound(&b, &map);
                // No impl: E0703 was reported where the bound was checked.
                let actual = self.impl_args(t, &b);
                tys.extend(open.iter().map(|&k| actual.as_ref().map_or(Ty::Error, |a| a[k])));
            }
        }
        tys
    }

    pub(super) fn subst_bound(&mut self, b: &Bound, map: &[(u32, Ty)]) -> Bound {
        Bound { trait_id: b.trait_id, args: b.args.iter().map(|&a| self.subst(a, map)).collect() }
    }

    /// The names of the two types if they differ once substituted. A type
    /// with an error in it was reported already.
    fn types_differ(
        &mut self,
        a: Ty,
        map: &[(u32, Ty)],
        b: Ty,
        tmap: &[(u32, Ty)],
    ) -> Option<(String, String)> {
        let (a, b) = (self.subst(a, map), self.subst(b, tmap));
        (a != b && !self.has_error(a) && !self.has_error(b)).then(|| (self.ty_name(a), self.ty_name(b)))
    }

    pub(super) fn has_error(&self, t: Ty) -> bool {
        match t {
            Ty::Error => true,
            Ty::Tuple(i) => self.tuples[i as usize].iter().any(|&x| self.has_error(x)),
            Ty::Array(i) => self.has_error(self.arrays[i as usize].0),
            Ty::Slice(i) => self.has_error(self.slices[i as usize]),
            Ty::Boxed(i) => self.has_error(self.boxes[i as usize]),
            Ty::Ref(i) | Ty::Ptr(i) => self.has_error(self.refs[i as usize].0),
            Ty::Fn(i) => {
                let f = &self.fn_types[i as usize];
                self.has_error(f.ret) || f.params.iter().any(|&(_, x)| self.has_error(x))
            }
            Ty::Struct(_) | Ty::Enum(_) => self.type_args(t).1.iter().any(|&x| self.has_error(x)),
            _ => false,
        }
    }
}

/// The parameter among `hidden` that `t` is.
fn open_param(t: Ty, hidden: &[u32]) -> Option<u32> {
    match t {
        Ty::Param(h) if hidden.contains(&h) => Some(h),
        _ => None,
    }
}

fn mode_words(m: ParamMode) -> &'static str {
    match m {
        ParamMode::Borrow => "a borrow",
        ParamMode::Mut => "`mut`",
        ParamMode::Take => "`take`",
    }
}
