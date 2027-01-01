//! Type paths and associated calls (`T.default()`, `Ord.cmp(a, b)`, `zero[i32]()`, [gen.explicit]), and derive checks ([trait.derive]).

use super::gen::*;
use super::*;

impl<'g, 'a> FnChecker<'g, 'a> {
    /// The type named by the receiver of an associated call (`Point.new`,
    /// `T.default`, `Pair[i32, str].new`, `Self.zero`), if it names one.
    pub(super) fn type_path(&mut self, base: &ast::Expr) -> Option<Ty> {
        match &base.kind {
            ast::ExprKind::Name(id) if self.lookup(&id.name).is_none() => {
                if id.name == "Self" {
                    return self.self_ty;
                }
                if let Some(t) = self.g.env_lookup(&id.name) {
                    return Some(t);
                }
                if let Some(it) = ir::IntTy::from_name(&id.name) {
                    return Some(Ty::Int(it));
                }
                match id.name.as_str() {
                    "f32" => return Some(Ty::Float(ir::FloatTy::F32)),
                    "f64" => return Some(Ty::Float(ir::FloatTy::F64)),
                    "bool" => return Some(Ty::Bool),
                    "char" => return Some(Ty::Char),
                    "str" => return Some(Ty::Str),
                    _ => {}
                }
                match self.g.items.get(&id.name).copied() {
                    Some(Item::Struct(s)) => Some(self.fresh_nominal(Ty::Struct(s))),
                    Some(Item::Alias(i)) => Some(self.g.alias_type(i, &[], id.span)),
                    _ => None,
                }
            }
            ast::ExprKind::Instantiate { base: b, .. } | ast::ExprKind::Index { base: b, .. } => {
                let ast::ExprKind::Name(id) = &b.kind else { return None };
                if self.lookup(&id.name).is_some()
                    || !matches!(
                        self.g.items.get(&id.name),
                        Some(Item::Struct(_) | Item::Enum(_) | Item::Alias(_))
                    )
                {
                    return None;
                }
                let t = expr_to_type(base)?;
                let st = self.self_ty;
                Some(self.g.resolve_type(&t, st))
            }
            _ => None,
        }
    }

    /// `T.name(args)` for a type `t`: an inherent associated function or
    /// method of the type, else one of a trait it implements.
    pub(super) fn assoc_call(&mut self, t: Ty, name: &ast::Ident, args: &[ast::Arg], span: Span) -> ir::Expr {
        let loc = self.loc(span);
        if t == Ty::Error {
            for a in args {
                self.expr(&a.value);
            }
            return error_expr(loc);
        }
        let tr = self.resolve(t);
        let tpl = self.g.nominal_template(tr);
        if let Some(&f) = self.g.methods(tpl).and_then(|m| m.get(&name.name)) {
            if self.check_method_access(f, name).is_none() {
                self.skip_args(Some(args));
                return error_expr(loc);
            }
            let mut binds = Vec::new();
            if let Some(owner) = self.g.fns[f].owner {
                let gens = self.g.fns[f].generics.clone();
                self.g.match_ty(owner, tr, &gens, &mut binds);
            }
            return self.user_call_known(f, &binds, None, args, span);
        }
        if let Some((f, known)) = self.trait_method(tr, &name.name, Some(name.span)) {
            return self.user_call_known(f, &known, None, args, span);
        }
        let msg = format!("`{}` has no associated function `{}`", self.show(tr), name.name);
        self.err("E0403", name.span, msg);
        for a in args {
            self.expr(&a.value);
        }
        error_expr(loc)
    }

    /// `Trait.method(args)`: path syntax for a trait method ([trait.scope]);
    /// `Self` and the trait's parameters are inferred from the arguments.
    pub(super) fn trait_path_call(
        &mut self,
        tid: u32,
        name: &ast::Ident,
        args: &[ast::Arg],
        span: Span,
    ) -> ir::Expr {
        let found =
            self.g.traits[tid as usize].methods.iter().find(|(n, _)| *n == name.name).map(|(_, f)| *f);
        let Some(f) = found else {
            let tname = self.g.traits[tid as usize].decl.name.name.clone();
            self.err("E0403", name.span, format!("the trait `{}` has no method `{}`", tname, name.name));
            for a in args {
                self.expr(&a.value);
            }
            return error_expr(self.loc(span));
        };
        self.user_call_known(f, &[], None, args, span)
    }

    /// `f[T, U](args)`: a generic function with explicit arguments
    /// ([gen.explicit]).
    pub(super) fn explicit_call(
        &mut self,
        f: usize,
        targs: &[ast::Expr],
        args: &[ast::Arg],
        span: Span,
    ) -> ir::Expr {
        let loc = self.loc(span);
        let generics = self.g.fns[f].generics.clone();
        let mut tys = Vec::new();
        for a in targs {
            match expr_to_type(a) {
                Some(t) => {
                    let st = self.self_ty;
                    tys.push(self.g.resolve_type(&t, st));
                }
                None => {
                    self.err("E0401", a.span, "expected a type argument");
                    return error_expr(loc);
                }
            }
        }
        if tys.len() != generics.len() {
            let name = self.g.fns[f].decl.name.name.clone();
            let msg = format!(
                "`{}` takes {} type argument{} but {} {} given",
                name,
                generics.len(),
                if generics.len() == 1 { "" } else { "s" },
                tys.len(),
                if tys.len() == 1 { "was" } else { "were" }
            );
            self.err("E0402", span, msg);
            for a in args {
                self.expr(&a.value);
            }
            return error_expr(loc);
        }
        let known: Vec<(u32, Ty)> = generics.into_iter().zip(tys).collect();
        self.user_call_known(f, &known, None, args, span)
    }
}

impl<'a> Globals<'a> {
    /// The fields a derive of `role` on `t` combines, described for
    /// messages; None (reported) if the derive cannot apply.
    fn derive_fields(&mut self, t: Ty, role: Lang, tname: &str, d: &ast::Ident) -> Option<Vec<(String, Ty)>> {
        match t {
            Ty::Struct(s) => Some(
                self.structs[s as usize]
                    .fields
                    .iter()
                    .map(|f| (format!("the field `{}`", f.name), f.ty))
                    .collect(),
            ),
            Ty::Enum(e) => {
                let vs = &self.enums[e as usize].variants;
                if role == Lang::Default && vs.first().is_some_and(|v| !v.fields.is_empty()) {
                    let msg = format!(
                        "cannot derive `Default` for `{}`: its first variant `{}` has a payload",
                        tname, vs[0].name
                    );
                    self.diags.push(Diagnostic::error("E0715", d.span, msg).with_help(
                        "a derived `Default` is the first variant; put a variant without payload first, or write the impl",
                    ));
                    return None;
                }
                Some(
                    vs.iter()
                        .flat_map(|v| {
                            v.fields.iter().enumerate().map(move |(i, f)| {
                                let fname = f.name.clone().unwrap_or_else(|| i.to_string());
                                (format!("the field `{}` of `{}`", fname, v.name), f.ty)
                            })
                        })
                        .collect(),
                )
            }
            _ => unreachable!(),
        }
    }

    /// E0715 for the first field whose type does not implement the derived
    /// trait `tid`. Parameters get the trait as a bound in the derived impl.
    fn check_derived_fields(&mut self, fields: &[(String, Ty)], tid: u32, tname: &str, d: &ast::Ident) {
        for (what, ft) in fields {
            if *ft == Ty::Error || self.has_params(*ft) {
                continue;
            }
            if !self.implements(*ft, &Bound { trait_id: tid, args: Vec::new() }) {
                let msg = format!(
                    "cannot derive `{}` for `{}`: {} has type `{}`, which does not implement `{}`",
                    d.name,
                    tname,
                    what,
                    self.ty_name(*ft),
                    d.name
                );
                self.diags.push(Diagnostic::error("E0715", d.span, msg));
                return;
            }
        }
    }

    /// The rules of `@derive` that need resolved types ([trait.derive]):
    /// the trait must be derivable and every field must implement it.
    pub(super) fn check_derives(&mut self) {
        let mut work: Vec<(Ty, Vec<ast::Ident>)> = Vec::new();
        for (i, s) in self.structs.iter().enumerate() {
            if s.generic.is_none() && !s.decl.derives.is_empty() {
                work.push((Ty::Struct(i as u32), s.decl.derives.clone()));
            }
        }
        for (i, e) in self.enums.iter().enumerate() {
            if let (Some(d), None) = (e.decl, &e.generic) {
                if !d.derives.is_empty() {
                    work.push((Ty::Enum(i as u32), d.derives.clone()));
                }
            }
        }
        for (t, derives) in work {
            let tname = self.ty_name(t);
            for d in derives {
                if !crate::derive::DERIVABLE.contains(&d.name.as_str()) {
                    let msg = format!("`{}` cannot be derived", d.name);
                    self.diags.push(Diagnostic::error("E0715", d.span, msg).with_help(
                        "the derivable traits are Eq, PartialEq, Ord, PartialOrd, Hash, Clone, Debug and Default; write an `impl` for others",
                    ));
                    continue;
                }
                let Some(role) = Lang::derivable(&d.name) else { continue };
                let Some(tid) = self.lang_trait(role) else { continue };
                let Some(fields) = self.derive_fields(t, role, &tname, &d) else { continue };
                self.check_derived_fields(&fields, tid, &tname, &d);
            }
        }
    }
}

impl<'g, 'a> FnChecker<'g, 'a> {
    /// Whether `t` still contains unresolved inference variables.
    pub(super) fn has_infer(&self, t: Ty) -> bool {
        self.any_infer(t, &mut |_| true)
    }

    /// Visit unresolved variables by identity, including those in type arguments.
    pub(super) fn any_infer(&self, t: Ty, visit: &mut impl FnMut(u32) -> bool) -> bool {
        let t = self.resolve(t);
        match t {
            Ty::Infer(v) => visit(v),
            Ty::Tuple(id) => self.g.tuples[id as usize].iter().any(|&e| self.any_infer(e, visit)),
            Ty::Array(a) => self.any_infer(self.g.arrays[a as usize].0, visit),
            Ty::Slice(s) => self.any_infer(self.g.slices[s as usize], visit),
            Ty::Boxed(b) => self.any_infer(self.g.boxes[b as usize], visit),
            Ty::Ref(r) | Ty::Ptr(r) => self.any_infer(self.g.refs[r as usize].0, visit),
            Ty::Fn(f) => {
                let ft = &self.g.fn_types[f as usize];
                self.any_infer(ft.ret, visit) || ft.params.iter().any(|&(_, t)| self.any_infer(t, visit))
            }
            Ty::Struct(_) | Ty::Enum(_) => self.g.type_args(t).1.iter().any(|&a| self.any_infer(a, visit)),
            _ => false,
        }
    }

    /// Whether `t` implements `b`, or may once its inference variables are
    /// resolved (then the call's bound check decides, when it is zonked).
    pub(super) fn may_implement(&mut self, t: Ty, b: &Bound) -> bool {
        let r = self.resolve(t);
        if !self.has_infer(r) {
            // Variables bound inside the type's arguments are substituted.
            let r = self.final_ty(r);
            return self.g.implements(r, b);
        }
        match r {
            Ty::Struct(_) | Ty::Enum(_) => {
                if self.generic_of(r).is_some() {
                    return true;
                }
                let ctor = self.g.type_args(r).0;
                self.g.impls.iter().any(|i| {
                    i.trait_.as_ref().is_some_and(|x| x.trait_id == b.trait_id)
                        && self.g.type_args(i.self_ty).0 == ctor
                })
            }
            _ => true,
        }
    }
}
