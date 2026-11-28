//! Bounds at call sites, trait method lookup, generic nominal types, and user `Display`/`Debug`/comparison impls ([gen.decl], [trait.scope]).

use super::gen::*;
use super::*;

impl<'g, 'a> FnChecker<'g, 'a> {
    /// The bounds of generic function `f`'s parameters hold for `tys`
    /// (E0703 otherwise, [trait.impl]).
    #[allow(clippy::excessive_nesting)] // size debt: split this function
    pub(super) fn check_call_bounds(&mut self, f: usize, tys: &[Ty], span: Span) -> bool {
        let generics = self.g.fns[f].generics.clone();
        let map: Vec<(u32, Ty)> = generics.iter().copied().zip(tys.iter().copied()).collect();
        let fname = self.g.fns[f].decl.name.name.clone();
        for (&p, &t) in generics.iter().zip(tys) {
            for b in self.g.params[p as usize].bounds.clone() {
                let b = Bound {
                    trait_id: b.trait_id,
                    args: b.args.iter().map(|&a| self.g.subst(a, &map)).collect(),
                };
                let declared = self.g.traits[b.trait_id as usize].declared;
                if declared < b.args.len() {
                    if let Some(actual) = self.g.impl_args(self.resolve(t), &b) {
                        let ok = (declared..b.args.len()).all(|k| self.unify(b.args[k], actual[k]));
                        if ok {
                            continue;
                        }
                    }
                }
                if !self.g.implements(t, &b) {
                    let pname = self.g.params[p as usize].name.clone();
                    // A library function behind a `std` path is named by
                    // the path.
                    let fname = match self.g.fn_lang(f) {
                        Some(l @ Lang::MemTakeOut) => l.name(),
                        _ => fname.as_str(),
                    };
                    let msg = format!(
                        "the type `{}` does not implement `{}`, which `{}` requires of `{}`",
                        self.g.ty_name(t),
                        self.g.trait_name(&b),
                        fname,
                        pname
                    );
                    self.push(Diagnostic::error("E0703", span, msg));
                    return false;
                }
            }
        }
        true
    }

    /// The associated types in the bounds of generic function `f` are those
    /// of the argument types' impls (`I.Item` for `I = Counter` is
    /// `Counter`'s `Item`): unified as soon as the arguments are known, so
    /// the result type is known too.
    #[allow(clippy::excessive_nesting)] // size debt: split this function
    pub(super) fn unify_assoc_args(&mut self, f: usize, tys: &[Ty]) {
        let generics = self.g.fns[f].generics.clone();
        let map: Vec<(u32, Ty)> = generics.iter().copied().zip(tys.iter().copied()).collect();
        for (&p, &t) in generics.iter().zip(tys) {
            for b in self.g.params[p as usize].bounds.clone() {
                let declared = self.g.traits[b.trait_id as usize].declared;
                if declared == b.args.len() {
                    continue;
                }
                let b = Bound {
                    trait_id: b.trait_id,
                    args: b.args.iter().map(|&a| self.g.subst(a, &map)).collect(),
                };
                let t = self.resolve(t);
                if matches!(t, Ty::Infer(_)) {
                    continue;
                }
                if let Some(actual) = self.g.impl_args(t, &b) {
                    for (&want, &have) in b.args[declared..].iter().zip(&actual[declared..]) {
                        self.unify(want, have);
                    }
                }
            }
        }
    }

    /// Fresh inference variables for the generic parameters of function
    /// `f`, except those already known (`known`, from the receiver's type).
    pub(super) fn fresh_args(&mut self, f: usize, known: &[(u32, Ty)]) -> Vec<Ty> {
        let generics = self.g.fns[f].generics.clone();
        generics
            .iter()
            .map(|p| match known.iter().find(|(q, _)| q == p) {
                Some((_, t)) => *t,
                None => self.fresh(Class::Any),
            })
            .collect()
    }

    /// Function `f`'s signature with its generic parameters replaced.
    pub(super) fn sig_for(&mut self, f: usize, tys: &[Ty]) -> Sig {
        let generics = self.g.fns[f].generics.clone();
        let map: Vec<(u32, Ty)> = generics.iter().copied().zip(tys.iter().copied()).collect();
        let sig = self.g.sigs[f].clone();
        Sig {
            params: sig.params.into_iter().map(|p| SigParam { ty: self.g.subst(p.ty, &map), ..p }).collect(),
            ret: self.g.subst(sig.ret, &map),
            has_self: sig.has_self,
        }
    }
}

impl<'g, 'a> FnChecker<'g, 'a> {
    /// A trait method for a receiver of type `rt` ([trait.scope]): from the
    /// bounds of a parameter type, or from an impl that applies to the
    /// type. Returns the trait method (generic over `Self`) and the known
    /// generic arguments (`Self` and the trait's parameters).
    /// `span`: where to report an ambiguity (E0720); None only probes.
    #[allow(clippy::excessive_nesting)] // size debt: split this function
    pub(super) fn trait_method(
        &mut self,
        rt: Ty,
        name: &str,
        span: Option<Span>,
    ) -> Option<(usize, Vec<(u32, Ty)>)> {
        let rt = self.resolve(rt);
        let mut cands: Vec<Bound> = Vec::new();
        match rt {
            Ty::Param(p) => {
                for b in self.g.params[p as usize].bounds.clone() {
                    self.g.bound_closure(&b, &mut cands);
                }
            }
            Ty::Infer(_) | Ty::Error => return None,
            _ => {
                for i in 0..self.g.impls.len() {
                    let Some(b) = self.g.impls[i].trait_.clone() else { continue };
                    let params = self.g.impls[i].params.clone();
                    let mut binds = Vec::new();
                    if self.g.match_ty(self.g.impls[i].self_ty, rt, &params, &mut binds) {
                        let b = Bound {
                            trait_id: b.trait_id,
                            args: b.args.iter().map(|&a| self.g.subst(a, &binds)).collect(),
                        };
                        let mut all = Vec::new();
                        self.g.bound_closure(&b, &mut all);
                        for x in all {
                            if !cands.contains(&x) {
                                cands.push(x);
                            }
                        }
                    }
                }
            }
        }
        let mut found: Vec<(usize, Bound)> = Vec::new();
        for b in cands {
            let t = &self.g.traits[b.trait_id as usize];
            if let Some(&(_, f)) = t.methods.iter().find(|(n, _)| n == name) {
                found.push((f, b));
            }
        }
        match found.len() {
            0 => None,
            1 => {
                let (f, b) = found.pop().unwrap();
                let t = &self.g.traits[b.trait_id as usize];
                let mut known = vec![(t.self_param, rt)];
                known.extend(t.params.iter().copied().zip(b.args.iter().copied()));
                Some((f, known))
            }
            _ => {
                let names: Vec<String> =
                    found.iter().map(|(_, b)| format!("`{}`", self.g.trait_name(b))).collect();
                let msg =
                    format!("the method `{}` is ambiguous: it is provided by {}", name, names.join(" and "));
                if let Some(span) = span {
                    self.push(Diagnostic::error("E0720", span, msg).with_help(format!(
                        "call it through its trait to choose one: `{}.{}(x)`",
                        self.g.trait_name(&found[0].1),
                        name
                    )));
                }
                None
            }
        }
    }
}

impl<'g, 'a> FnChecker<'g, 'a> {
    /// A use of a generic struct or enum by its bare name (`Pair { .. }`,
    /// `Tree.Leaf`, a pattern): an instance whose arguments are inferred.
    /// Other types are returned as they are.
    pub(super) fn fresh_nominal(&mut self, t: Ty) -> Ty {
        let params = match t {
            Ty::Struct(s) if self.g.structs[s as usize].generic.is_none() => {
                self.g.structs[s as usize].params.clone()
            }
            Ty::Enum(e) if self.g.enums[e as usize].generic.is_none() => {
                self.g.enums[e as usize].params.clone()
            }
            _ => return t,
        };
        // Inside the generic item itself, the bare name means the item with
        // its own parameters (`Self`).
        if params.is_empty()
            || self.g.env.iter().any(|(_, x)| matches!(x, Ty::Param(p) if params.contains(p)))
        {
            return t;
        }
        let args: Vec<Ty> = params.iter().map(|_| self.fresh(Class::Any)).collect();
        match t {
            Ty::Struct(s) => self.g.struct_instance(s, args),
            Ty::Enum(e) => self.g.enum_instance(e, args),
            _ => unreachable!(),
        }
    }

    /// Unifies two instances of the same generic struct or enum.
    pub(super) fn unify_nominal(&mut self, a: Ty, b: Ty) -> bool {
        let ((c, xs), (d, ys)) = (self.g.type_args(a), self.g.type_args(b));
        if c != d || xs.is_empty() || xs.len() != ys.len() {
            return false;
        }
        xs.into_iter().zip(ys).all(|(x, y)| self.unify(x, y))
    }

    /// The instance with inference variables in its arguments replaced by
    /// their final types.
    pub(super) fn final_nominal(&mut self, t: Ty) -> Ty {
        let (c, args) = self.g.type_args(t);
        if args.is_empty() {
            return t;
        }
        let args: Vec<Ty> = args.into_iter().map(|a| self.final_ty(a)).collect();
        match c {
            Ty::Struct(s) => self.g.struct_instance(s, args),
            Ty::Enum(e) => self.g.enum_instance(e, args),
            _ => t,
        }
    }
}

impl<'g, 'a> FnChecker<'g, 'a> {
    /// The `fmt` method of the formatting trait `tr` (`Display` or `Debug`)
    /// if `t` implements it.
    pub(super) fn user_fmt(&mut self, t: Ty, tr: Lang) -> Option<usize> {
        let tid = self.g.lang_trait(tr)?;
        if matches!(self.resolve(t), Ty::Infer(_)) {
            return None;
        }
        if !self.may_implement(t, &Bound { trait_id: tid, args: Vec::new() }) {
            return None;
        }
        self.g.traits[tid as usize].methods.iter().find(|(n, _)| n == "fmt").map(|(_, f)| *f)
    }

    /// Resolves the user formatting parts of a message once their types are
    /// known.
    pub(super) fn zonk_fmt_parts(&mut self, parts: &mut [FmtPart], span: Span) {
        for p in parts {
            if let FmtPart::User(_, f, tys) = p {
                for t in tys.iter_mut() {
                    *t = self.final_ty(*t);
                }
                if !tys.is_empty() && !tys.iter().any(|&t| self.g.has_params(t) || self.contains_error(t)) {
                    *f = self.g.instantiate(*f, std::mem::take(tys), span);
                }
            }
        }
    }
}

impl<'g, 'a> FnChecker<'g, 'a> {
    /// A comparison of values of a user type or a generic parameter: a call
    /// of the `PartialEq` or `PartialOrd` method ([expr.op], [trait.builtin]).
    /// None if the operands are not such a type.
    pub(super) fn user_comparison(
        &mut self,
        op: ast::BinOp,
        l: ir::Expr,
        r: ir::Expr,
        span: Span,
    ) -> Result<ir::Expr, Box<(ir::Expr, ir::Expr)>> {
        let lt = self.resolve(l.ty);
        if !matches!(lt, Ty::Struct(_) | Ty::Enum(_) | Ty::Param(_) | Ty::Tuple(_)) || !op.is_comparison() {
            return Err(Box::new((l, r)));
        }
        // `Option`/`Result` and tuples of primitives keep their built-in
        // comparisons where stage0 has them.
        if self.generic_of(lt).is_some() || matches!(lt, Ty::Tuple(_)) {
            return Err(Box::new((l, r)));
        }
        let (role, m) = match op {
            ast::BinOp::Eq => (Lang::PartialEq, "eq"),
            ast::BinOp::Ne => (Lang::PartialEq, "ne"),
            ast::BinOp::Lt => (Lang::PartialOrd, "lt"),
            ast::BinOp::Le => (Lang::PartialOrd, "le"),
            ast::BinOp::Gt => (Lang::PartialOrd, "gt"),
            _ => (Lang::PartialOrd, "ge"),
        };
        let loc = self.loc(span);
        let Some(tid) = self.g.lang_trait(role) else { return Err(Box::new((l, r))) };
        let tr = self.g.traits[tid as usize].decl.name.name.clone();
        if !self.may_implement(lt, &Bound { trait_id: tid, args: Vec::new() }) {
            let msg =
                format!("the operator `{}` needs `{}` to implement `{}`", op.symbol(), self.show(lt), tr);
            let code = if matches!(lt, Ty::Param(_)) { "E0702" } else { "E0405" };
            self.push(Diagnostic::error(code, span, msg).with_help(if matches!(lt, Ty::Param(_)) {
                format!("add the bound: `[T: {}]`", tr)
            } else {
                format!("implement `{}` for the type, or derive it: `@derive({})`", tr, tr)
            }));
            return Ok(error_expr(loc));
        }
        if !self.unify(l.ty, r.ty) {
            let msg = format!("mismatched types: `{}` compared with `{}`", self.show(l.ty), self.show(r.ty));
            self.err("E0401", r.loc.span, msg);
            return Ok(error_expr(loc));
        }
        let f = self.g.traits[tid as usize].methods.iter().find(|(n, _)| n == m).map(|(_, f)| *f).unwrap();
        let self_param = self.g.traits[tid as usize].self_param;
        let tys = vec![lt];
        let _ = self_param;
        let args = vec![ir::CallArg::Borrow(l), ir::CallArg::Borrow(r)];
        Ok(ir::Expr { kind: ir::ExprKind::GenericCall(f, tys, args), ty: Ty::Bool, loc })
    }
}
