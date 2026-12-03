//! Generics and traits for the checker ([gen.decl], [trait.decl],
//! [trait.impl]): generic parameters, the trait and impl tables, instances
//! of generic items, trait method lookup and bound checks.
//!
//! Stage0 specializes generics per concrete type ([gen.compile]). A generic
//! function's body is checked once with its parameters as opaque types
//! (`Ty::Param`), which admit only the operations their bounds provide
//! (E0702). That check reports the diagnostics, and its IR is a template
//! that is never emitted. Each instance is checked again from the AST with
//! the parameters replaced by concrete types; those checks cannot fail
//! where the template passed, so they report nothing, and their IR is what
//! code generation sees.

use super::*;

pub(super) struct ParamInfo {
    pub name: String,
    pub bounds: Vec<Bound>,
}

/// `Trait` or `Trait[A, B]` as a bound or an implemented trait.
#[derive(Clone, Debug, PartialEq)]
pub(super) struct Bound {
    pub trait_id: u32,
    pub args: Vec<Ty>,
}

pub(super) struct TraitInfo<'a> {
    pub decl: &'a ast::TraitDecl,
    /// `Self`, a parameter bounded by the trait itself.
    pub self_param: u32,
    /// The trait's generic parameters: the declared ones, then one per
    /// associated type.
    pub params: Vec<u32>,
    /// How many of `params` are declared (`trait T[A, B]`).
    pub declared: usize,
    /// The associated types and their parameters.
    pub assoc: Vec<(String, u32)>,
    pub supers: Vec<Bound>,
    /// Methods in declaration order: name and function (with a body for a
    /// default method).
    pub methods: Vec<(String, usize)>,
}

pub(super) struct ImplInfo {
    pub params: Vec<u32>,
    pub trait_: Option<Bound>,
    /// The implementing type; may mention `params`.
    pub self_ty: Ty,
    pub methods: HashMap<String, usize>,
    /// Where the impl gives each of the trait's associated types, in the
    /// trait's order.
    pub assoc_spans: Vec<Span>,
}

impl<'a> Globals<'a> {
    pub(super) fn is_std(&self, span: Span) -> bool {
        self.source_views[&span.source] == self.std_view
    }

    pub(super) fn module_id(&self) -> ModuleId {
        self.module_id_at(self.view)
    }

    pub(super) fn module_id_at(&self, view: usize) -> ModuleId {
        self.module_ids
            .get(view)
            .map_or_else(|| ModuleId { package: PackageId::Std, name: "std".into() }, |id| (*id).clone())
    }

    /// Resolves names as seen at the declaration, not at its use site.
    pub(super) fn view_for(&mut self, span: Span) -> usize {
        let prev = self.view;
        self.set_view(self.source_views[&span.source]);
        prev
    }

    pub(super) fn set_view(&mut self, view: usize) {
        if self.view != view {
            std::mem::swap(&mut self.items, &mut self.views[self.view]);
            std::mem::swap(&mut self.items, &mut self.views[view]);
            self.view = view;
        }
    }

    /// Creates the parameters of a generic item (bounds are resolved later,
    /// once every trait is known).
    pub(super) fn new_params(&mut self, gs: &[ast::GenericParam]) -> Vec<u32> {
        let mut out = Vec::new();
        for g in gs {
            if out.iter().any(|&p: &u32| self.params[p as usize].name == g.name.name) {
                self.diags.push(Diagnostic::error(
                    "E0301",
                    g.name.span,
                    format!("the generic parameter `{}` is declared more than once", g.name.name),
                ));
                continue;
            }
            self.params.push(ParamInfo { name: g.name.name.clone(), bounds: Vec::new() });
            out.push(self.params.len() as u32 - 1);
        }
        out
    }

    /// Resolves the bounds of parameters created by `new_params` for `gs`.
    /// The parameters must be in scope (`env`).
    pub(super) fn resolve_bounds(&mut self, params: &[u32], gs: &[ast::GenericParam]) {
        for (&p, g) in params.iter().zip(gs) {
            let mut bounds = Vec::new();
            for b in &g.bounds {
                let first = self.hidden.len();
                if let Some(b) = self.resolve_bound(b) {
                    bounds.push(b);
                }
                // Name the parameters of open associated types `T.Item`.
                for k in first..self.hidden.len() {
                    let h = self.hidden[k] as usize;
                    let assoc = self.params[h].name.rsplit('.').next().unwrap_or("").to_string();
                    self.params[h].name = format!("{}.{}", g.name.name, assoc);
                }
            }
            self.params[p as usize].bounds = bounds;
        }
    }

    /// The associated type `name` of type `t` (`T.Item`, `Self.Iter`):
    /// from a parameter's bounds, or from the impl that applies to `t`.
    pub(super) fn assoc_type(&mut self, t: Ty, name: &ast::Ident, span: Span) -> Ty {
        let mut found: Vec<Ty> = Vec::new();
        match t {
            Ty::Param(p) => {
                let mut all = Vec::new();
                for b in self.params[p as usize].bounds.clone() {
                    self.bound_closure(&b, &mut all);
                }
                for b in all {
                    let tr = &self.traits[b.trait_id as usize];
                    if let Some(k) = tr.assoc.iter().position(|(n, _)| *n == name.name) {
                        found.push(b.args[tr.declared + k]);
                    }
                }
            }
            Ty::Error => return Ty::Error,
            _ => {
                for i in 0..self.impls.len() {
                    let Some(b) = self.impls[i].trait_.clone() else { continue };
                    let tr = &self.traits[b.trait_id as usize];
                    let Some(k) = tr.assoc.iter().position(|(n, _)| *n == name.name) else { continue };
                    let at = b.args[tr.declared + k];
                    let params = self.impls[i].params.clone();
                    let mut binds = Vec::new();
                    if self.match_ty(self.impls[i].self_ty, t, &params, &mut binds) {
                        found.push(self.subst(at, &binds));
                    }
                }
            }
        }
        found.dedup();
        match found.as_slice() {
            [one] => *one,
            [] => {
                let msg = format!("`{}` has no associated type `{}`", self.ty_name(t), name.name);
                self.diags.push(Diagnostic::error("E0305", span, msg));
                Ty::Error
            }
            _ => {
                let msg = format!(
                    "the associated type `{}.{}` is ambiguous: several traits of `{}` define `{}`",
                    self.ty_name(t),
                    name.name,
                    self.ty_name(t),
                    name.name
                );
                self.diags.push(Diagnostic::error("E0720", span, msg));
                Ty::Error
            }
        }
    }

    /// `Ord`, `PartialEq[T]`, `Iterator[Item = T]`: a trait reference
    /// ([gen.decl], [trait.decl]). The trait's declared parameters come
    /// first in the bound's arguments, then one per associated type.
    pub(super) fn resolve_bound(&mut self, t: &ast::TypeExpr) -> Option<Bound> {
        let (tid, name, args, span) = self.bound_trait(t)?;
        let (positional, named): (Vec<&ast::TypeExpr>, Vec<&ast::TypeExpr>) =
            args.iter().partition(|a| !matches!(a, ast::TypeExpr::Assoc(..)));
        let want = self.traits[tid as usize].declared;
        if positional.len() != want {
            let msg = format!(
                "the trait `{}` takes {} type argument(s) but {} were given",
                name,
                want,
                positional.len()
            );
            self.diags.push(Diagnostic::error("E0402", span, msg));
            return None;
        }
        let mut out: Vec<Ty> = positional.iter().map(|a| self.resolve_type(a, None)).collect();
        let given = self.given_assoc(tid, &name, &named)?;
        let (assoc_tys, map) = self.assoc_args(tid, &name, &given, span);
        out.extend(assoc_tys);
        // An open associated type has the bounds the trait declares for it.
        let assoc = self.traits[tid as usize].assoc.clone();
        for (k, (_, ap)) in assoc.iter().enumerate() {
            if let Ty::Param(h) = out[want + k] {
                if given[k].is_none() && self.hidden.contains(&h) {
                    let bs: Vec<Bound> = self.params[*ap as usize].bounds.clone();
                    let bs = bs
                        .into_iter()
                        .map(|b| Bound {
                            trait_id: b.trait_id,
                            args: b.args.iter().map(|&x| self.subst(x, &map)).collect(),
                        })
                        .collect();
                    self.params[h as usize].bounds = bs;
                }
            }
        }
        Some(Bound { trait_id: tid, args: out })
    }

    /// The trait a bound names, with its name, written arguments and span
    /// (E0401 if it is not a trait, E0305 if unknown).
    fn bound_trait<'t>(&mut self, t: &'t ast::TypeExpr) -> Option<(u32, String, &'t [ast::TypeExpr], Span)> {
        let (path, args, span) = match t {
            ast::TypeExpr::Path(p, s) => (p, &[][..], *s),
            ast::TypeExpr::Generic(p, a, s) => (p, &a[..], *s),
            other => {
                self.diags.push(Diagnostic::error("E0401", other.span(), "expected a trait"));
                return None;
            }
        };
        let name = path.iter().map(|i| i.name.as_str()).collect::<Vec<_>>().join(".");
        match self.items.get(&name) {
            Some(Item::Trait(t)) => Some((*t, name, args, span)),
            Some(_) => {
                self.diags.push(Diagnostic::error("E0401", span, format!("`{}` is not a trait", name)));
                None
            }
            None => {
                self.diags.push(Diagnostic::error("E0305", span, format!("unknown trait `{}`", name)));
                None
            }
        }
    }

    /// The associated types a bound fixes (`Item = T`), in the trait's
    /// order (E0305 for one the trait does not declare).
    fn given_assoc(&mut self, tid: u32, name: &str, named: &[&ast::TypeExpr]) -> Option<Vec<Option<Ty>>> {
        let assoc = self.traits[tid as usize].assoc.clone();
        let mut given: Vec<Option<Ty>> = vec![None; assoc.len()];
        for a in named {
            let ast::TypeExpr::Assoc(n, t, s) = a else { unreachable!() };
            match assoc.iter().position(|(m, _)| *m == n.name) {
                Some(k) => given[k] = Some(self.resolve_type(t, None)),
                None => {
                    let msg = format!("the trait `{}` has no associated type `{}`", name, n.name);
                    self.diags.push(Diagnostic::error("E0305", *s, msg));
                    return None;
                }
            }
        }
        Some(given)
    }

    /// The bound's associated-type arguments: the given ones, or for an
    /// open one a new hidden parameter of the bounded function (E0200
    /// where stage0 does not allow it to stay open). Also the map from
    /// the trait's associated-type parameters to them.
    fn assoc_args(
        &mut self,
        tid: u32,
        name: &str,
        given: &[Option<Ty>],
        span: Span,
    ) -> (Vec<Ty>, Vec<(u32, Ty)>) {
        let assoc = self.traits[tid as usize].assoc.clone();
        let mut tys = Vec::new();
        let mut map: Vec<(u32, Ty)> = Vec::new();
        for (k, (an, ap)) in assoc.iter().enumerate() {
            let t = match given[k] {
                Some(t) => t,
                None if self.hidden_ok => {
                    self.params.push(ParamInfo { name: format!("{}.{}", name, an), bounds: Vec::new() });
                    let h = self.params.len() as u32 - 1;
                    self.hidden.push(h);
                    Ty::Param(h)
                }
                None => {
                    self.diags.push(
                        Diagnostic::error(
                            "E0200",
                            span,
                            format!(
                                "stage0 needs the associated type `{}` of `{}` given here: `{}[{} = T]`",
                                an, name, name, an
                            ),
                        )
                        .with_help("only the bounds of a function's own parameters may leave it open"),
                    );
                    Ty::Error
                }
            };
            map.push((*ap, t));
            tys.push(t);
        }
        (tys, map)
    }

    /// The type arguments of `t`'s implementation of trait `b`, matching
    /// only the declared arguments (the associated types are the impl's).
    pub(super) fn impl_args(&mut self, t: Ty, b: &Bound) -> Option<Vec<Ty>> {
        let declared = self.traits[b.trait_id as usize].declared;
        if let Ty::Param(p) = t {
            let mut all = Vec::new();
            for pb in self.params[p as usize].bounds.clone() {
                self.bound_closure(&pb, &mut all);
            }
            return all
                .into_iter()
                .find(|x| x.trait_id == b.trait_id && x.args[..declared] == b.args[..declared])
                .map(|x| x.args);
        }
        let (i, binds) = self.find_impl_declared(t, b)?;
        let ib = self.impls[i].trait_.clone().unwrap();
        Some(ib.args.iter().map(|&a| self.subst(a, &binds)).collect())
    }

    /// Brings `params` into scope for type resolution (with `tys` as their
    /// meaning: the parameters themselves for a template, concrete types
    /// for an instance).
    pub(super) fn push_env(&mut self, params: &[u32], tys: Option<&[Ty]>) -> usize {
        let mark = self.env.len();
        for (k, &p) in params.iter().enumerate() {
            let t = match tys {
                Some(ts) => ts[k],
                None => Ty::Param(p),
            };
            self.env.push((self.params[p as usize].name.clone(), t));
        }
        mark
    }

    pub(super) fn pop_env(&mut self, mark: usize) {
        self.env.truncate(mark);
    }

    pub(super) fn env_lookup(&self, name: &str) -> Option<Ty> {
        self.env.iter().rev().find(|(n, _)| n == name).map(|(_, t)| *t)
    }

    pub(super) fn trait_name(&self, b: &Bound) -> String {
        let tr = &self.traits[b.trait_id as usize];
        let name = tr.decl.name.name.clone();
        let mut args: Vec<String> = b.args[..tr.declared].iter().map(|&a| self.ty_name(a)).collect();
        for (k, (an, _)) in tr.assoc.iter().enumerate() {
            let t = b.args[tr.declared + k];
            if !matches!(t, Ty::Param(h) if self.hidden.contains(&h)) {
                args.push(format!("{} = {}", an, self.ty_name(t)));
            }
        }
        if args.is_empty() {
            return name;
        }
        format!("{}[{}]", name, args.join(", "))
    }

    // ---------------------------------------------------------- instances

    /// The type with parameters replaced as `map` says.
    pub(super) fn subst(&mut self, t: Ty, map: &[(u32, Ty)]) -> Ty {
        if map.is_empty() {
            return t;
        }
        match t {
            Ty::Param(p) => map.iter().find(|(q, _)| *q == p).map(|(_, t)| *t).unwrap_or(t),
            Ty::Tuple(id) => {
                let elems: Vec<Ty> = self.tuples[id as usize].clone();
                let elems = elems.into_iter().map(|e| self.subst(e, map)).collect();
                self.intern_tuple(elems)
            }
            Ty::Array(a) => {
                let (e, n) = self.arrays[a as usize];
                let e = self.subst(e, map);
                self.intern_array(e, n)
            }
            Ty::Slice(s) => {
                let e = self.subst(self.slices[s as usize], map);
                self.intern_slice(e)
            }
            Ty::Boxed(b) => {
                let e = self.subst(self.boxes[b as usize], map);
                self.intern_box(e)
            }
            Ty::Ref(r) => {
                let (t, m) = self.refs[r as usize];
                let t = self.subst(t, map);
                self.intern_ref(t, m)
            }
            Ty::Ptr(r) => {
                let (t, m) = self.refs[r as usize];
                let t = self.subst(t, map);
                self.intern_ptr(t, m)
            }
            Ty::Fn(f) => {
                let ft = self.fn_types[f as usize].clone();
                let params = ft.params.iter().map(|&(m, t)| (m, self.subst(t, map))).collect();
                let ret = self.subst(ft.ret, map);
                self.intern_fn(ir::FnTy { params, ret, c_abi: ft.c_abi })
            }
            Ty::Enum(e) => match self.enums[e as usize].generic.clone() {
                Some((g @ (ir::Generic::Option | ir::Generic::Result), args)) => {
                    let args = args.into_iter().map(|a| self.subst(a, map)).collect();
                    self.instance(g, args)
                }
                _ => match self.nominal_args(t) {
                    Some((Ty::Enum(tpl), args)) => {
                        let args = args.into_iter().map(|a| self.subst(a, map)).collect();
                        self.enum_instance(tpl, args)
                    }
                    _ => t,
                },
            },
            Ty::Struct(_) => match self.nominal_args(t) {
                Some((Ty::Struct(tpl), args)) => {
                    let args = args.into_iter().map(|a| self.subst(a, map)).collect();
                    self.struct_instance(tpl, args)
                }
                _ => t,
            },
            _ => t,
        }
    }

    /// Whether `t` mentions a generic parameter.
    pub(super) fn has_params(&self, t: Ty) -> bool {
        match t {
            Ty::Param(_) => true,
            Ty::Tuple(id) => self.tuples[id as usize].iter().any(|&e| self.has_params(e)),
            Ty::Array(a) => self.has_params(self.arrays[a as usize].0),
            Ty::Slice(s) => self.has_params(self.slices[s as usize]),
            Ty::Boxed(b) => self.has_params(self.boxes[b as usize]),
            Ty::Ref(r) | Ty::Ptr(r) => self.has_params(self.refs[r as usize].0),
            Ty::Fn(f) => {
                let ft = &self.fn_types[f as usize];
                self.has_params(ft.ret) || ft.params.iter().any(|&(_, t)| self.has_params(t))
            }
            Ty::Enum(_) | Ty::Struct(_) => self.type_args(t).1.iter().any(|&x| self.has_params(x)),
            _ => false,
        }
    }

    /// A type's constructor and arguments: (template or `Option`/`Result`
    /// marker, args); for non-generic types the type and no arguments.
    pub(super) fn type_args(&self, t: Ty) -> (Ty, Vec<Ty>) {
        if let Ty::Enum(e) = t {
            if let Some((g @ (ir::Generic::Option | ir::Generic::Result), args)) =
                &self.enums[e as usize].generic
            {
                let marker = if *g == ir::Generic::Option { Ty::Unit } else { Ty::Never };
                return (marker, args.clone());
            }
        }
        self.nominal_args(t).unwrap_or((t, Vec::new()))
    }

    /// The instance of generic struct `tpl` with these arguments.
    pub(super) fn struct_instance(&mut self, tpl: u32, args: Vec<Ty>) -> Ty {
        let own: Vec<Ty> = self.structs[tpl as usize].params.iter().map(|&p| Ty::Param(p)).collect();
        if args == own {
            return Ty::Struct(tpl);
        }
        if let Some(&id) = self.struct_ids.get(&(tpl, args.clone())) {
            return Ty::Struct(id);
        }
        self.resolve_struct(tpl as usize);
        let id = self.structs.len() as u32;
        let decl = self.structs[tpl as usize].decl;
        self.structs.push(StructInfo {
            decl,
            fields: Vec::new(),
            methods: HashMap::new(),
            defaults: Vec::new(),
            drop_fn: None,
            invariants: Vec::new(),
            params: Vec::new(),
            generic: Some((tpl, args.clone())),
            state: 2,
        });
        self.struct_ids.insert((tpl, args.clone()), id);
        let map: Vec<(u32, Ty)> = self.structs[tpl as usize].params.iter().copied().zip(args).collect();
        let n = self.structs[tpl as usize].fields.len();
        let mut fields = Vec::new();
        for i in 0..n {
            let f = &self.structs[tpl as usize].fields[i];
            let (name, ty, span, default, static_ref) =
                (f.name.clone(), f.ty, f.span, f.default, f.static_ref);
            let ty = self.subst(ty, &map);
            fields.push(FieldInfo { name, ty, span, default, static_ref });
        }
        self.structs[id as usize].defaults = fields.iter().map(|_| ConstState::Pending).collect();
        self.structs[id as usize].fields = fields;
        self.structs[id as usize].drop_fn = self.structs[tpl as usize].drop_fn;
        Ty::Struct(id)
    }

    /// The element type of a `List` type.
    pub(super) fn list_elem(&self, t: Ty) -> Option<Ty> {
        let Ty::Struct(s) = t else { return None };
        if Some(self.nominal_template(t)) != self.list_tpl.map(Ty::Struct) {
            return None;
        }
        match self.structs[s as usize].fields.first()?.ty {
            Ty::Ptr(r) => Some(self.refs[r as usize].0),
            _ => None,
        }
    }

    /// The drop functions of the instances of generic structs with a
    /// generic `Drop` impl, from struct `*next` on (instances are created
    /// while functions are checked, so this runs as part of the worklist).
    pub(super) fn instance_drops(&mut self, next: &mut usize) {
        while *next < self.structs.len() {
            let s = *next;
            *next += 1;
            let Some((tpl, _)) = self.structs[s].generic.clone() else { continue };
            let t = Ty::Struct(s as u32);
            if !self.concrete(t) || self.has_params(t) {
                continue;
            }
            let Some((_, f, self_ty, params)) = self.generic_drops.iter().find(|(x, ..)| *x == tpl).cloned()
            else {
                continue;
            };
            let mut binds = Vec::new();
            if !self.match_ty(self_ty, t, &params, &mut binds) {
                continue;
            }
            let tys: Vec<Ty> = params
                .iter()
                .map(|p| binds.iter().find(|(q, _)| q == p).map(|(_, t)| *t).unwrap_or(Ty::Error))
                .collect();
            let span = self.structs[s].decl.name.span;
            let d = self.instantiate(f, tys, span);
            self.structs[s].drop_fn = Some(d);
        }
    }

    /// The template of a struct or enum instance, or the type itself.
    pub(super) fn nominal_template(&self, t: Ty) -> Ty {
        match t {
            Ty::Struct(s) => match &self.structs[s as usize].generic {
                Some((tpl, _)) => Ty::Struct(*tpl),
                None => t,
            },
            Ty::Enum(e) => match &self.enums[e as usize].generic {
                Some((ir::Generic::User(tpl), _)) => Ty::Enum(*tpl),
                Some((ir::Generic::Option, _)) => self.lang_enum(Lang::Option).map_or(t, Ty::Enum),
                Some((ir::Generic::Result, _)) => self.lang_enum(Lang::Result).map_or(t, Ty::Enum),
                None => t,
            },
            _ => t,
        }
    }

    /// Matches `pat` (which may mention `params`) against `t`, binding the
    /// parameters.
    pub(super) fn match_ty(&self, pat: Ty, t: Ty, params: &[u32], out: &mut Vec<(u32, Ty)>) -> bool {
        if let Ty::Param(p) = pat {
            if params.contains(&p) {
                if let Some((_, b)) = out.iter().find(|(q, _)| *q == p) {
                    return *b == t;
                }
                out.push((p, t));
                return true;
            }
        }
        if pat == t {
            // The parameters in an identical type match themselves (a
            // method of `List[T]` called on `self` binds `T` to `T`).
            for &p in params {
                if self.param_in(t, p) && !out.iter().any(|(q, _)| *q == p) {
                    out.push((p, Ty::Param(p)));
                }
            }
            return true;
        }
        match (pat, t) {
            (Ty::Tuple(a), Ty::Tuple(b)) => {
                let (xs, ys) = (&self.tuples[a as usize], &self.tuples[b as usize]);
                xs.len() == ys.len() && xs.iter().zip(ys).all(|(&x, &y)| self.match_ty(x, y, params, out))
            }
            (Ty::Array(a), Ty::Array(b)) => {
                let ((x, n), (y, m)) = (self.arrays[a as usize], self.arrays[b as usize]);
                n == m && self.match_ty(x, y, params, out)
            }
            (Ty::Slice(a), Ty::Slice(b)) => {
                self.match_ty(self.slices[a as usize], self.slices[b as usize], params, out)
            }
            (Ty::Boxed(a), Ty::Boxed(b)) => {
                self.match_ty(self.boxes[a as usize], self.boxes[b as usize], params, out)
            }
            (Ty::Ref(a), Ty::Ref(b)) | (Ty::Ptr(a), Ty::Ptr(b)) => {
                let ((x, m), (y, n)) = (self.refs[a as usize], self.refs[b as usize]);
                m == n && self.match_ty(x, y, params, out)
            }
            (Ty::Fn(a), Ty::Fn(b)) => {
                let (x, y) = (&self.fn_types[a as usize], &self.fn_types[b as usize]);
                x.params.len() == y.params.len()
                    && x.params
                        .iter()
                        .zip(&y.params)
                        .all(|(p, q)| p.0 == q.0 && self.match_ty(p.1, q.1, params, out))
                    && self.match_ty(x.ret, y.ret, params, out)
            }
            (Ty::Enum(_), Ty::Enum(_)) | (Ty::Struct(_), Ty::Struct(_)) => {
                let ((c, xs), (d, ys)) = (self.type_args(pat), self.type_args(t));
                c == d
                    && !xs.is_empty()
                    && xs.iter().zip(&ys).all(|(&x, &y)| self.match_ty(x, y, params, out))
            }
            _ => false,
        }
    }

    // ----------------------------------------------------------- traits

    /// The traits a bound implies: itself and its supertraits, transitively.
    pub(super) fn bound_closure(&self, b: &Bound, out: &mut Vec<Bound>) {
        if out.contains(b) {
            return;
        }
        out.push(b.clone());
        let supers = self.traits[b.trait_id as usize].supers.clone();
        for s in &supers {
            self.bound_closure(s, out);
        }
    }

    /// Whether `t` implements `b` ([trait.impl]). Parameters implement what
    /// their bounds imply; primitives implement the built-in traits;
    /// tuples, arrays, `Option` and `Result` implement the comparison and
    /// formatting traits structurally.
    pub(super) fn implements(&mut self, t: Ty, b: &Bound) -> bool {
        let role = self.trait_lang(b.trait_id);
        match t {
            Ty::Error | Ty::Never => return true,
            Ty::Param(p) => {
                let mut all = Vec::new();
                for pb in self.params[p as usize].bounds.clone() {
                    self.bound_closure(&pb, &mut all);
                }
                return all.contains(b);
            }
            _ => {}
        }
        if let Some(r) = role.and_then(|l| self.builtin_impl(t, l)) {
            return r;
        }
        self.find_impl(t, b).is_some()
    }

    /// Built-in implementations of the standard traits for the types that
    /// have no `impl` blocks. None for user types.
    pub(super) fn builtin_impl(&mut self, t: Ty, tr: Lang) -> Option<bool> {
        use Lang as L;
        let cmp = matches!(tr, L::PartialEq | L::Eq | L::PartialOrd | L::Ord);
        let elems: Vec<Ty> = match t {
            Ty::Int(_) | Ty::Bool | Ty::Char | Ty::Str | Ty::String => {
                let fmt = matches!(tr, L::Clone | L::Display | L::Debug | L::Hash);
                return Some(cmp || fmt || (tr == L::Default && t != Ty::Str));
            }
            Ty::Float(_) => {
                return Some(matches!(
                    tr,
                    L::PartialEq | L::PartialOrd | L::Clone | L::Display | L::Debug | L::Default
                ));
            }
            Ty::Unit => return Some(cmp || matches!(tr, L::Clone | L::Debug | L::Default | L::Hash)),
            // Library impls: every standard trait of tuples, and slice
            // comparisons, `Debug` and `Hash` (arrays use their slices'
            // comparisons).
            Ty::Tuple(_) if cmp || matches!(tr, L::Clone | L::Debug | L::Hash) => return None,
            Ty::Slice(_) if cmp || matches!(tr, L::Debug | L::Hash) => return None,
            Ty::Tuple(id) => self.tuples[id as usize].clone(),
            Ty::Array(a) => vec![self.arrays[a as usize].0],
            Ty::Slice(s) => vec![self.slices[s as usize]],
            // [mem.box] gives `Box[T]` no standard traits: methods of `T`,
            // such as `clone`, are reached through the box.
            Ty::Boxed(_) => return Some(false),
            Ty::Enum(e) => match self.enums[e as usize].generic.clone() {
                // Their comparisons are impls in the prelude.
                Some(_) if cmp => return None,
                Some((g @ (ir::Generic::Option | ir::Generic::Result), args)) => {
                    if tr == L::Default {
                        return Some(g == ir::Generic::Option);
                    }
                    args
                }
                _ => return None,
            },
            _ => return None,
        };
        if !(cmp || matches!(tr, L::Clone | L::Debug | L::Hash)) {
            return Some(false);
        }
        let tid = self.lang_trait(tr)?;
        let b = Bound { trait_id: tid, args: Vec::new() };
        Some(elems.into_iter().all(|e| self.implements(e, &b)))
    }

    /// The impl of `b` for `t`, with the bindings of its parameters.
    pub(super) fn find_impl(&mut self, t: Ty, b: &Bound) -> Option<(usize, Vec<(u32, Ty)>)> {
        let (i, binds) = self.find_impl_declared(t, b)?;
        let ib = self.impls[i].trait_.clone().unwrap();
        let args: Vec<Ty> = ib.args.iter().map(|&a| self.subst(a, &binds)).collect();
        (args == b.args).then_some((i, binds))
    }

    /// Whether the types bound to `params` satisfy the parameters' bounds.
    /// Every bound is checked (checking may create instances).
    fn params_satisfied(&mut self, params: &[u32], binds: &[(u32, Ty)]) -> bool {
        let mut ok = true;
        for &p in params {
            let Some(&(_, pt)) = binds.iter().find(|(q, _)| *q == p) else { continue };
            for pb in self.params[p as usize].bounds.clone() {
                let pb = Bound {
                    trait_id: pb.trait_id,
                    args: pb.args.iter().map(|&a| self.subst(a, binds)).collect(),
                };
                ok &= self.implements(pt, &pb);
            }
        }
        ok
    }

    /// The impl of `b`'s trait for `t` with `b`'s declared arguments.
    pub(super) fn find_impl_declared(&mut self, t: Ty, b: &Bound) -> Option<(usize, Vec<(u32, Ty)>)> {
        let declared = self.traits[b.trait_id as usize].declared;
        for i in 0..self.impls.len() {
            let Some(ib) = self.impls[i].trait_.clone() else { continue };
            if ib.trait_id != b.trait_id {
                continue;
            }
            let mut binds = Vec::new();
            let params = self.impls[i].params.clone();
            if !self.match_ty(self.impls[i].self_ty, t, &params, &mut binds) {
                continue;
            }
            let args: Vec<Ty> = ib.args.iter().map(|&a| self.subst(a, &binds)).collect();
            if args[..declared] != b.args[..declared] {
                continue;
            }
            // The impl applies if its parameters satisfy their bounds.
            if self.params_satisfied(&params, &binds) {
                return Some((i, binds));
            }
        }
        None
    }
}

/// An expression that is syntactically a type (`Pair[i32, bool]`, `T`,
/// `std.Thing`), as a type expression ([gen.explicit]: name resolution
/// decides between indexing and instantiation). Types written with the
/// same tokens as an expression are read back: `[T; N]` (a repeat), `[T]`
/// (a one-element array) and `T?` (a `?` operator).
pub(super) fn expr_to_type(e: &ast::Expr) -> Option<ast::TypeExpr> {
    match &e.kind {
        ast::ExprKind::Name(_) | ast::ExprKind::Field { .. } => {
            let path = path_idents(e)?;
            Some(ast::TypeExpr::Path(path, e.span))
        }
        ast::ExprKind::Instantiate { base, args } => {
            let path = path_idents(base)?;
            let args = args.iter().map(expr_to_type).collect::<Option<Vec<_>>>()?;
            Some(ast::TypeExpr::Generic(path, args, e.span))
        }
        ast::ExprKind::Index { base, index } => {
            let path = path_idents(base)?;
            Some(ast::TypeExpr::Generic(path, vec![expr_to_type(index)?], e.span))
        }
        ast::ExprKind::Unit => Some(ast::TypeExpr::Unit(e.span)),
        ast::ExprKind::Tuple(xs) => {
            Some(ast::TypeExpr::Tuple(xs.iter().map(expr_to_type).collect::<Option<Vec<_>>>()?, e.span))
        }
        ast::ExprKind::Paren(x) => expr_to_type(x),
        ast::ExprKind::Repeat { value, count } => {
            let len = match &count.kind {
                ast::ExprKind::Int { digits, suffix: None } => {
                    ast::ArrayLen::Lit(crate::parser::parse_u64(digits)?)
                }
                ast::ExprKind::Name(id) => ast::ArrayLen::Name(id.clone()),
                _ => return None,
            };
            Some(ast::TypeExpr::Array(Box::new(expr_to_type(value)?), len, e.span))
        }
        ast::ExprKind::Array(xs) if xs.len() == 1 => {
            Some(ast::TypeExpr::Slice(Box::new(expr_to_type(&xs[0])?), e.span))
        }
        ast::ExprKind::Try(x) => Some(ast::TypeExpr::Optional(Box::new(expr_to_type(x)?), e.span)),
        _ => None,
    }
}

pub(super) fn path_idents(e: &ast::Expr) -> Option<Vec<ast::Ident>> {
    match &e.kind {
        ast::ExprKind::Name(id) => Some(vec![id.clone()]),
        ast::ExprKind::Field { base, name } => {
            let mut p = path_idents(base)?;
            p.push(name.clone());
            Some(p)
        }
        _ => None,
    }
}
