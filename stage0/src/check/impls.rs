//! Trait and impl registration ([trait.impl], E0710-E0714), signatures, instantiation of generic functions, and struct field resolution.

use super::gen::*;
use super::*;

impl<'a> Globals<'a> {
    /// Trait bounds of `Self` and supertraits, and the trait methods as
    /// functions generic over `Self` ([trait.decl]).
    pub(super) fn register_traits(&mut self) {
        for tid in 0..self.traits.len() {
            self.view_for(self.traits[tid].decl.name.span);
            let decl = self.traits[tid].decl;
            let self_param = self.traits[tid].self_param;
            let tparams = self.traits[tid].params.clone();
            let self_bound =
                Bound { trait_id: tid as u32, args: tparams.iter().map(|&p| Ty::Param(p)).collect() };
            self.params[self_param as usize].bounds = vec![self_bound];
            let mut scope = vec![self_param];
            scope.extend(&tparams);
            let mark = self.push_env(&scope, None);
            let declared = self.traits[tid].declared;
            self.resolve_bounds(&tparams[..declared], &decl.generics);
            for (k, (_, bounds)) in decl.assoc.iter().enumerate() {
                let Some(&(_, ap)) = self.traits[tid].assoc.get(k) else { continue };
                let bs = bounds.iter().filter_map(|b| self.resolve_bound(b)).collect();
                self.params[ap as usize].bounds = bs;
            }
            self.traits[tid].supers = self.resolve_supers(tid);
            self.pop_env(mark);
            for f in &decl.fns {
                if self.traits[tid].methods.iter().any(|(n, _)| *n == f.name.name) {
                    let msg =
                        format!("the trait `{}` declares `{}` more than once", decl.name.name, f.name.name);
                    self.diags.push(Diagnostic::error("E0301", f.name.span, msg));
                    continue;
                }
                let own = self.new_params(&f.generics);
                let mut generics = scope.clone();
                generics.extend(&own);
                let mut info = FnInfo::new(f, Some(Ty::Param(self_param)), generics);
                info.trait_ = Some(tid as u32);
                self.fns.push(info);
                let idx = self.fns.len() - 1;
                self.traits[tid].methods.push((f.name.name.clone(), idx));
            }
        }
    }

    /// The bounds of the generic parameters of functions, structs and enums.
    pub(super) fn resolve_item_bounds(&mut self) {
        for i in 0..self.fns.len() {
            self.view_for(self.fns[i].decl.name.span);
            self.resolve_fn_bounds(i);
        }
        for s in 0..self.structs.len() {
            let params = self.structs[s].params.clone();
            let decl = self.structs[s].decl;
            self.view_for(decl.name.span);
            let mark = self.push_env(&params, None);
            self.resolve_bounds(&params, &decl.generics);
            self.pop_env(mark);
        }
        for e in 0..self.enums.len() {
            let Some(decl) = self.enums[e].decl else { continue };
            self.view_for(decl.name.span);
            let params = self.enums[e].params.clone();
            let mark = self.push_env(&params, None);
            self.resolve_bounds(&params, &decl.generics);
            self.pop_env(mark);
        }
        self.set_view(0);
    }

    /// The bounds of a function's own generic parameters (the last ones).
    fn resolve_fn_bounds(&mut self, i: usize) {
        let decl = self.fns[i].decl;
        let generics = self.fns[i].generics.clone();
        let own = generics[generics.len() - decl.generics.len()..].to_vec();
        let mark = self.push_env(&generics, None);
        self.hidden_ok = true;
        let first = self.hidden.len();
        self.resolve_bounds(&own, &decl.generics);
        self.hidden_ok = false;
        let new_hidden: Vec<u32> = self.hidden[first..].to_vec();
        self.fns[i].generics.extend(new_hidden);
        for b in &decl.outer_bounds {
            let d = if matches!(self.env_lookup(&b.name.name), Some(Ty::Param(_))) {
                Diagnostic::error(
                    "E0200",
                    b.name.span,
                    format!("a `where` bound on the impl's parameter `{}` for one method is not yet supported by stage0", b.name.name),
                )
                .with_help(format!("put the method in its own impl block: `impl[{}: ...] ...`", b.name.name))
            } else {
                Diagnostic::error(
                    "E0305",
                    b.name.span,
                    format!("`{}` is not a generic parameter of this item", b.name.name),
                )
            };
            self.diags.push(d);
        }
        self.pop_env(mark);
    }

    /// Impl blocks ([items.impl], [trait.impl]): inherent methods go to the
    /// type; trait impls are recorded for lookup.
    pub(super) fn register_impls(&mut self, file: &'a ast::File) {
        for item in &file.items {
            let ast::ItemKind::Impl(imp) = &item.kind else { continue };
            self.view_for(imp.span);
            let std = self.is_std(imp.span);
            let params = self.new_params(&imp.generics);
            let mark = self.push_env(&params, None);
            self.resolve_bounds(&params, &imp.generics);
            let is_drop = imp.trait_ref.as_ref().is_some_and(|t| self.names_lang_trait(t, Lang::Drop));
            let self_ty = self.resolve_type(&imp.self_ty, None);
            let trait_ =
                if is_drop { None } else { imp.trait_ref.as_ref().map(|t| self.impl_bound(t, imp, self_ty)) };
            self.pop_env(mark);
            if self_ty == Ty::Error || matches!(trait_, Some(None)) {
                continue;
            }
            for (&p, gp) in params.iter().zip(&imp.generics) {
                let in_trait = trait_
                    .as_ref()
                    .and_then(|t| t.as_ref())
                    .is_some_and(|b| b.args.iter().any(|&a| self.mentions_param(a, p)));
                if !self.mentions_param(self_ty, p) && !in_trait {
                    let msg =
                        format!("the generic parameter `{}` is not used by the impl's type", gp.name.name);
                    self.diags.push(Diagnostic::error("E0701", gp.name.span, msg));
                }
            }
            let tspan = imp.self_ty.span();
            if is_drop {
                if !std && self.orphan_impl("Drop", self_ty, tspan) {
                    continue;
                }
                let owner = self.nominal_template(self_ty);
                let ok = match owner {
                    Ty::Struct(_) => true,
                    Ty::Enum(_) => params.is_empty(),
                    _ => false,
                };
                if !ok {
                    self.diags.push(Diagnostic::error(
                        "E0200",
                        tspan,
                        "stage0 supports `impl Drop` only for structs and non-generic enums",
                    ));
                    continue;
                }
                self.drop_impl(imp, owner, self_ty, params);
                continue;
            }
            match trait_ {
                None => self.inherent_impl(imp, params, self_ty, std),
                Some(Some(b)) => self.trait_impl(imp, params, self_ty, b, std),
                Some(None) => unreachable!(),
            }
        }
    }

    /// The trait of `impl Trait for T`, with the associated types the impl
    /// gives (`type Item = i32`).
    fn impl_bound(&mut self, t: &ast::TypeExpr, imp: &'a ast::ImplDecl, self_ty: Ty) -> Option<Bound> {
        // The associated types come from the impl body, not the bound.
        self.hidden_ok = true;
        let first = self.hidden.len();
        let b = self.resolve_bound(t);
        self.hidden_ok = false;
        self.hidden.truncate(first);
        let mut b = b?;
        let tr = &self.traits[b.trait_id as usize];
        let (declared, assoc, tname) = (tr.declared, tr.assoc.clone(), tr.decl.name.name.clone());
        let mut given = vec![false; assoc.len()];
        for (n, te) in &imp.assoc {
            match assoc.iter().position(|(m, _)| *m == n.name) {
                Some(k) if !given[k] => {
                    given[k] = true;
                    b.args[declared + k] = self.resolve_type(te, Some(self_ty));
                }
                Some(_) => {
                    let msg = format!("the associated type `{}` is given more than once", n.name);
                    self.diags.push(Diagnostic::error("E0301", n.span, msg));
                }
                None => {
                    let msg = format!("`{}` is not an associated type of the trait `{}`", n.name, tname);
                    self.diags.push(Diagnostic::error("E0712", n.span, msg));
                }
            }
        }
        let missing: Vec<String> = assoc
            .iter()
            .zip(&given)
            .filter(|(_, g)| !**g)
            .map(|((n, _), _)| format!("`type {}`", n))
            .collect();
        if !missing.is_empty() {
            let msg = format!("the impl of `{}` is missing {}", tname, missing.join(", "));
            self.diags.push(Diagnostic::error("E0711", imp.self_ty.span(), msg));
            return None;
        }
        Some(b)
    }

    fn mentions_param(&self, t: Ty, p: u32) -> bool {
        self.param_in(t, p)
    }

    pub(super) fn param_in(&self, t: Ty, p: u32) -> bool {
        match t {
            Ty::Param(q) => q == p,
            Ty::Tuple(id) => self.tuples[id as usize].iter().any(|&e| self.param_in(e, p)),
            Ty::Array(a) => self.param_in(self.arrays[a as usize].0, p),
            Ty::Slice(s) => self.param_in(self.slices[s as usize], p),
            Ty::Boxed(b) => self.param_in(self.boxes[b as usize], p),
            Ty::Ref(r) | Ty::Ptr(r) => self.param_in(self.refs[r as usize].0, p),
            Ty::Fn(f) => {
                let ft = &self.fn_types[f as usize];
                self.param_in(ft.ret, p) || ft.params.iter().any(|&(_, t)| self.param_in(t, p))
            }
            Ty::Enum(_) | Ty::Struct(_) => self.type_args(t).1.iter().any(|&x| self.param_in(x, p)),
            _ => false,
        }
    }

    /// Whether a type belongs to the standard library or is built in, so a
    /// package cannot add inherent methods to it (E0710).
    fn foreign_type(&self, t: Ty) -> bool {
        match self.nominal_template(t) {
            Ty::Struct(s) => self.is_std(self.structs[s as usize].decl.name.span),
            Ty::Enum(e) => match self.enums[e as usize].decl {
                Some(d) => self.is_std(d.name.span),
                None => true,
            },
            _ => true,
        }
    }

    /// Reports a package's impl of the library trait `tname` for a type the
    /// package does not define ([trait.impl]).
    fn orphan_impl(&mut self, tname: &str, self_ty: Ty, tspan: Span) -> bool {
        if !self.foreign_type(self_ty) {
            return false;
        }
        let msg = format!(
            "cannot implement `{}` for `{}`: both belong to the standard library",
            tname,
            self.ty_name(self_ty)
        );
        self.diags.push(
            Diagnostic::error("E0713", tspan, msg)
                .with_help("implement the trait for a type of this package, or define a trait of your own"),
        );
        true
    }

    fn inherent_impl(&mut self, imp: &'a ast::ImplDecl, params: Vec<u32>, self_ty: Ty, std: bool) {
        let owner = self.nominal_template(self_ty);
        let tspan = imp.self_ty.span();
        if !std && self.foreign_type(self_ty) {
            let tname = self.ty_name(self_ty);
            self.diags.push(
                Diagnostic::error(
                    "E0710",
                    tspan,
                    format!("cannot define methods on `{}`, which belongs to the standard library", tname),
                )
                .with_help("define a function, or wrap the value in a struct of this package"),
            );
            return;
        }
        let methods_allowed =
            matches!(owner, Ty::Struct(_) | Ty::Enum(_)) || (std && matches!(owner, Ty::Slice(_)));
        if !methods_allowed {
            self.diags.push(Diagnostic::error(
                "E0200",
                tspan,
                "stage0 supports inherent methods only on structs and enums",
            ));
            return;
        }
        for f in &imp.fns {
            let tname = self.ty_name(owner);
            let is_variant = match owner {
                Ty::Enum(e) => self.enums[e as usize].variants.iter().any(|v| v.name == f.name.name),
                _ => false,
            };
            if self.methods(owner).is_some_and(|m| m.contains_key(&f.name.name)) || is_variant {
                let what = if is_variant { "a variant" } else { "a method or function" };
                let msg = format!("`{}` already has {} named `{}`", tname, what, f.name.name);
                self.diags.push(Diagnostic::error("E0301", f.name.span, msg));
                continue;
            }
            let own = self.new_params(&f.generics);
            let mut generics = params.clone();
            generics.extend(&own);
            self.fns.push(FnInfo::new(f, Some(self_ty), generics));
            let idx = self.fns.len() - 1;
            self.resolve_fn_bounds(idx);
            self.methods_mut(owner).insert(f.name.name.clone(), idx);
        }
    }

    fn trait_impl(&mut self, imp: &'a ast::ImplDecl, params: Vec<u32>, self_ty: Ty, b: Bound, std: bool) {
        let tid = b.trait_id as usize;
        let tname = self.trait_name(&b);
        let tspan = imp.self_ty.span();
        let trait_std = self.is_std(self.traits[tid].decl.name.span);
        if !std && trait_std && self.orphan_impl(&tname, self_ty, tspan) {
            return;
        }
        // Overlap: another impl of the trait that could apply to the same type.
        for j in 0..self.impls.len() {
            let Some(other) = self.impls[j].trait_.clone() else { continue };
            if other.trait_id != b.trait_id {
                continue;
            }
            let oparams = self.impls[j].params.clone();
            let mut all = params.clone();
            all.extend(&oparams);
            if self.unifiable(self.impls[j].self_ty, self_ty, &all) {
                let msg =
                    format!("conflicting implementations of `{}` for `{}`", tname, self.ty_name(self_ty));
                self.diags.push(Diagnostic::error("E0714", tspan, msg).with_help(
                    "two impls of a trait may not apply to the same type; there is no specialization",
                ));
                return;
            }
        }
        let mut methods = HashMap::new();
        for f in &imp.fns {
            let Some(&(_, decl_fn)) = self.traits[tid].methods.iter().find(|(n, _)| *n == f.name.name) else {
                let msg = format!("`{}` is not a method of the trait `{}`", f.name.name, tname);
                self.diags.push(Diagnostic::error("E0712", f.name.span, msg));
                continue;
            };
            if methods.contains_key(&f.name.name) {
                let msg = format!("`{}` is defined more than once in this impl", f.name.name);
                self.diags.push(Diagnostic::error("E0301", f.name.span, msg));
                continue;
            }
            let own = self.new_params(&f.generics);
            let mut generics = params.clone();
            generics.extend(&own);
            self.fns.push(FnInfo::new(f, Some(self_ty), generics));
            let idx = self.fns.len() - 1;
            self.resolve_fn_bounds(idx);
            methods.insert(f.name.name.clone(), idx);
            self.fns[idx].implements = Some(decl_fn);
        }
        let missing: Vec<String> = self.traits[tid]
            .methods
            .iter()
            .filter(|(n, f)| !methods.contains_key(n) && self.fns[*f].decl.body.is_none())
            .map(|(n, _)| format!("`{}`", n))
            .collect();
        if !missing.is_empty() {
            let msg = format!(
                "the impl of `{}` for `{}` is missing {}",
                tname,
                self.ty_name(self_ty),
                missing.join(", ")
            );
            self.diags.push(Diagnostic::error("E0711", tspan, msg));
        }
        let assoc_spans = self.traits[tid]
            .assoc
            .iter()
            .map(|(an, _)| imp.assoc.iter().find(|(n, _)| n.name == *an).map_or(tspan, |(_, te)| te.span()))
            .collect();
        self.impls.push(ImplInfo { params, trait_: Some(b), self_ty, methods, span: tspan, assoc_spans });
    }

    /// The types an impl gives the trait's associated types satisfy the
    /// trait's bounds on them, with `Self` and the trait's parameters read
    /// as the impl's (E0703, [trait.decl]). Run once every impl is known.
    pub(super) fn check_assoc_bounds(&mut self) {
        for i in 0..self.impls.len() {
            if let Some(b) = self.impls[i].trait_.clone() {
                self.check_impl_assoc_bounds(i, &b);
            }
        }
    }

    /// `check_assoc_bounds` for impl `i` of the trait `b`.
    fn check_impl_assoc_bounds(&mut self, i: usize, b: &Bound) {
        let tr = &self.traits[b.trait_id as usize];
        let (declared, assoc) = (tr.declared, tr.assoc.clone());
        let mut map: Vec<(u32, Ty)> = vec![(tr.self_param, self.impls[i].self_ty)];
        map.extend(tr.params.iter().copied().zip(b.args.iter().copied()));
        for (k, (an, ap)) in assoc.iter().enumerate() {
            let t = b.args[declared + k];
            for pb in self.params[*ap as usize].bounds.clone() {
                let args = pb.args.iter().map(|&a| self.subst(a, &map)).collect();
                let want = Bound { trait_id: pb.trait_id, args };
                if self.implements(t, &want) {
                    continue;
                }
                let msg = format!(
                    "the associated type `{}` is `{}`, which does not implement `{}`",
                    an,
                    self.ty_name(t),
                    self.trait_name(&want)
                );
                let help = format!(
                    "the trait `{}` requires `type {}: {}`",
                    self.traits[b.trait_id as usize].decl.name.name,
                    an,
                    self.trait_name(&pb)
                );
                let span = self.impls[i].assoc_spans[k];
                self.diags.push(Diagnostic::error("E0703", span, msg).with_help(help));
            }
        }
    }

    /// Whether two types with parameters (wildcards) can be equal.
    fn unifiable(&self, a: Ty, b: Ty, params: &[u32]) -> bool {
        if matches!(a, Ty::Param(p) if params.contains(&p))
            || matches!(b, Ty::Param(p) if params.contains(&p))
        {
            return true;
        }
        if a == b {
            return true;
        }
        let pairs: Vec<(Ty, Ty)> = match (a, b) {
            (Ty::Tuple(x), Ty::Tuple(y)) => {
                let (xs, ys) = (&self.tuples[x as usize], &self.tuples[y as usize]);
                if xs.len() != ys.len() {
                    return false;
                }
                xs.iter().copied().zip(ys.iter().copied()).collect()
            }
            (Ty::Array(x), Ty::Array(y)) => {
                let ((ex, nx), (ey, ny)) = (self.arrays[x as usize], self.arrays[y as usize]);
                if nx != ny {
                    return false;
                }
                vec![(ex, ey)]
            }
            (Ty::Slice(x), Ty::Slice(y)) => vec![(self.slices[x as usize], self.slices[y as usize])],
            (Ty::Boxed(x), Ty::Boxed(y)) => vec![(self.boxes[x as usize], self.boxes[y as usize])],
            (Ty::Enum(_), Ty::Enum(_)) | (Ty::Struct(_), Ty::Struct(_)) => {
                let ((c, xs), (d, ys)) = (self.type_args(a), self.type_args(b));
                if c != d || xs.is_empty() {
                    return false;
                }
                xs.into_iter().zip(ys).collect()
            }
            _ => return false,
        };
        pairs.into_iter().all(|(x, y)| self.unifiable(x, y, params))
    }

    /// The signature of function `i` (pushed to `sigs`, which runs parallel
    /// to `fns`).
    pub(super) fn compute_sig(&mut self, i: usize) {
        let prev = self.view_for(self.fns[i].decl.name.span);
        self.compute_sig_inner(i);
        self.set_view(prev);
    }

    fn compute_sig_inner(&mut self, i: usize) {
        let f = self.fns[i].decl;
        let generics = self.fns[i].generics.clone();
        let tys = self.fns[i].inst.as_ref().map(|(_, t)| t.clone());
        let mark = self.push_env(&generics, tys.as_deref());
        let self_ty = self.fns[i].owner;
        let mut params: Vec<SigParam> = Vec::new();
        if let (Some((mode, span)), Some(t)) = (f.self_param, self_ty) {
            params.push(SigParam { name: "self".into(), mode, ty: t, span });
        }
        for p in &f.params {
            if params.iter().any(|q| q.name == p.name.name) {
                self.diags.push(Diagnostic::error(
                    "E0301",
                    p.name.span,
                    format!("the parameter `{}` is declared more than once", p.name.name),
                ));
            }
            let ty = self.resolve_type(&p.ty, self_ty);
            params.push(SigParam { name: p.name.name.clone(), mode: p.mode, ty, span: p.name.span });
        }
        let ret = f.ret.as_ref().map(|t| self.resolve_type(t, self_ty)).unwrap_or(Ty::Unit);
        self.pop_env(mark);
        let has_self = f.self_param.is_some() && self_ty.is_some();
        if self.sigs.len() == i {
            self.sigs.push(Sig { params, ret, has_self });
        } else {
            self.sigs[i] = Sig { params, ret, has_self };
        }
    }

    /// Method `m` of impl `imp`, called through the trait method `idx`:
    /// `binds` are the types of the impl's parameters, and `rest` starts with
    /// those of the method's own.
    fn instantiate_impl(
        &mut self,
        idx: usize,
        (imp, m): (usize, usize),
        binds: &[(u32, Ty)],
        rest: &[Ty],
        span: Span,
    ) -> usize {
        let own = self.fns[idx].decl.generics.len();
        // E0716 was reported at the method; its parameters have no types here.
        if self.fns[m].decl.generics.len() != own {
            return idx;
        }
        let of = |p: &u32| binds.iter().find(|(q, _)| q == p).map_or(Ty::Error, |(_, t)| *t);
        let mut tys: Vec<Ty> = self.impls[imp].params.iter().map(of).collect();
        tys.extend_from_slice(&rest[..own]);
        let tys = self.with_open_assoc(m, tys);
        self.instantiate(m, tys, span)
    }

    /// The function to call for generic function `idx` with these types for
    /// its generic parameters. A trait method dispatches to the impl for the
    /// `Self` type; a generic function is specialized.
    pub(super) fn instantiate(&mut self, idx: usize, tys: Vec<Ty>, span: Span) -> usize {
        if let Some(tid) = self.fns[idx].trait_ {
            let np = self.traits[tid as usize].params.len();
            let b = Bound { trait_id: tid, args: tys[1..1 + np].to_vec() };
            let name = self.fns[idx].decl.name.name.clone();
            if let Some((imp, binds)) = self.find_impl_declared(tys[0], &b) {
                if let Some(&m) = self.impls[imp].methods.get(&name) {
                    return self.instantiate_impl(idx, (imp, m), &binds, &tys[1 + np..], span);
                }
            }
            // No impl method: the trait's default body, or nothing to call.
            if self.fns[idx].decl.body.is_none() {
                let msg = format!(
                    "stage0 cannot call `{}.{}` for `{}`: the type has no implementation it can call",
                    self.traits[tid as usize].decl.name.name,
                    name,
                    self.ty_name(tys[0])
                );
                // Reported even from an instance (`sticky`): the template
                // could not see it.
                self.diags.push(Diagnostic::error("E0200", span, msg));
                return idx;
            }
        }
        if self.fns[idx].generics.is_empty() {
            return idx;
        }
        if let Some(&i) = self.fn_instances.get(&(idx, tys.clone())) {
            return i;
        }
        let generics = self.fns[idx].generics.clone();
        let map: Vec<(u32, Ty)> = generics.iter().copied().zip(tys.iter().copied()).collect();
        let owner = self.fns[idx].owner.map(|o| self.subst(o, &map));
        let mut info = self.fns[idx].clone();
        info.owner = owner;
        info.inst = Some((idx, tys.clone()));
        info.trait_ = None;
        self.fns.push(info);
        let i = self.fns.len() - 1;
        self.fn_instances.insert((idx, tys), i);
        self.compute_sig(i);
        i
    }
}

impl<'a> Globals<'a> {
    /// The field types of struct template or plain struct `sid` (once; an
    /// instance gets its fields by substitution, `struct_instance`).
    pub(super) fn resolve_struct(&mut self, sid: usize) {
        let prev = self.view_for(self.structs[sid].decl.name.span);
        self.resolve_struct_inner(sid);
        self.set_view(prev);
    }

    fn resolve_struct_inner(&mut self, sid: usize) {
        if self.structs[sid].state != 0 || self.structs[sid].generic.is_some() {
            return;
        }
        self.structs[sid].state = 1;
        let decl = self.structs[sid].decl;
        let params = self.structs[sid].params.clone();
        let mark = self.push_env(&params, None);
        let self_ty = Some(Ty::Struct(sid as u32));
        let mut fields: Vec<FieldInfo> = Vec::new();
        match &decl.kind {
            ast::StructKind::Named(fs) => {
                for f in fs {
                    if fields.iter().any(|x| x.name == f.name.name) {
                        self.diags.push(Diagnostic::error(
                            "E0412",
                            f.name.span,
                            format!("the field `{}` is declared more than once", f.name.name),
                        ));
                        continue;
                    }
                    let (ty, static_ref) = self.field_type(&f.ty, self_ty);
                    fields.push(FieldInfo {
                        name: f.name.name.clone(),
                        ty,
                        span: f.name.span,
                        default: f.default.as_ref(),
                        static_ref,
                    });
                }
            }
            ast::StructKind::Tuple(ts) => {
                for (i, t) in ts.iter().enumerate() {
                    let (ty, static_ref) = self.field_type(t, self_ty);
                    fields.push(FieldInfo {
                        name: i.to_string(),
                        ty,
                        span: t.span(),
                        default: None,
                        static_ref,
                    });
                }
            }
            ast::StructKind::Unit => {}
        }
        self.pop_env(mark);
        for (&p, gp) in params.iter().zip(&decl.generics) {
            if gp.name.name.starts_with('_') {
                continue;
            }
            if !fields.iter().any(|f| self.param_in(f.ty, p)) {
                let msg =
                    format!("the generic parameter `{}` is not used by `{}`", gp.name.name, decl.name.name);
                self.diags.push(
                    Diagnostic::error("E0701", gp.name.span, msg)
                        .with_help("use it in a field, or remove it"),
                );
            }
        }
        self.structs[sid].defaults = fields.iter().map(|_| ConstState::Pending).collect();
        self.structs[sid].fields = fields;
        self.structs[sid].state = 2;
    }

    /// The template and arguments of a generic nominal type: an instance's,
    /// or a template's own parameters (a template stands for itself applied
    /// to its parameters).
    pub(super) fn nominal_args(&self, t: Ty) -> Option<(Ty, Vec<Ty>)> {
        match t {
            Ty::Struct(s) => {
                let info = &self.structs[s as usize];
                match &info.generic {
                    Some((tpl, args)) => Some((Ty::Struct(*tpl), args.clone())),
                    None if !info.params.is_empty() => {
                        Some((t, info.params.iter().map(|&p| Ty::Param(p)).collect()))
                    }
                    None => None,
                }
            }
            Ty::Enum(e) => {
                let info = &self.enums[e as usize];
                match &info.generic {
                    Some((ir::Generic::User(tpl), args)) => Some((Ty::Enum(*tpl), args.clone())),
                    None if !info.params.is_empty() => {
                        Some((t, info.params.iter().map(|&p| Ty::Param(p)).collect()))
                    }
                    _ => None,
                }
            }
            _ => None,
        }
    }

    /// The instance of user generic enum `tpl` with these arguments.
    pub(super) fn enum_instance(&mut self, tpl: u32, args: Vec<Ty>) -> Ty {
        // `Option[T]` and `Result[T, E]` are declared in the library and
        // have their own instance table, since `T?` and `?` refer to them.
        if let Some(g) = self.builtin_role(tpl) {
            return self.instance(g, args);
        }
        let own: Vec<Ty> = self.enums[tpl as usize].params.iter().map(|&p| Ty::Param(p)).collect();
        if args == own {
            return Ty::Enum(tpl);
        }
        let key = (ir::Generic::User(tpl), args.clone());
        if let Some(&id) = self.enum_ids.get(&key) {
            return Ty::Enum(id);
        }
        if !self.enums[tpl as usize].resolved {
            self.resolve_enum(tpl as usize);
        }
        let map: Vec<(u32, Ty)> =
            self.enums[tpl as usize].params.iter().copied().zip(args.iter().copied()).collect();
        let id = self.enums.len() as u32;
        let t = &self.enums[tpl as usize];
        let (decl, name, copy, tag_ty, explicit_tag, drop_fn) =
            (t.decl, t.name.clone(), t.copy, t.tag_ty, t.explicit_tag, t.drop_fn);
        type Field = (Option<String>, Ty, Span, bool);
        let vinfo: Vec<(String, Span, i128, Vec<Field>)> = t
            .variants
            .iter()
            .map(|v| {
                (
                    v.name.clone(),
                    v.span,
                    v.tag,
                    v.fields.iter().map(|f| (f.name.clone(), f.ty, f.span, f.static_ref)).collect(),
                )
            })
            .collect();
        self.enum_ids.insert(key, id);
        self.enums.push(EnumInfo {
            params: Vec::new(),
            resolved: true,
            decl,
            name,
            copy,
            generic: Some((ir::Generic::User(tpl), args)),
            tag_ty,
            explicit_tag,
            variants: Vec::new(),
            methods: HashMap::new(),
            tag_state: Vec::new(),
            drop_fn,
        });
        let mut variants = Vec::new();
        for (vname, span, tag, fields) in vinfo {
            let fields = fields
                .into_iter()
                .map(|(name, ty, span, static_ref)| VFieldInfo {
                    name,
                    ty: self.subst(ty, &map),
                    span,
                    static_ref,
                })
                .collect();
            variants.push(VariantInfo { name: vname, span, fields, tag, tag_expr: None });
        }
        self.enums[id as usize].variants = variants;
        Ty::Enum(id)
    }
}
