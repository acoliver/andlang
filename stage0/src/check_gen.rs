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
}

/// Built-in traits the compiler knows by name ([trait.builtin]).
pub(super) const DISPLAY: &str = "Display";
pub(super) const DEBUG: &str = "Debug";

impl<'a> Globals<'a> {
    pub(super) fn is_std(&self, span: Span) -> bool {
        span.start >= self.std_base
    }

    /// Resolves names as the code at `span` sees them (the library or the
    /// user's program); returns the previous view for `set_view`.
    pub(super) fn view_for(&mut self, span: Span) -> bool {
        let prev = self.in_std;
        self.set_view(self.is_std(span));
        prev
    }

    pub(super) fn set_view(&mut self, std: bool) {
        if self.in_std != std {
            std::mem::swap(&mut self.items, &mut self.other_items);
            self.in_std = std;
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

    /// `Ord`, `PartialEq[T]`: a trait reference.
    #[allow(clippy::too_many_lines)] // size debt: split this function
    pub(super) fn resolve_bound(&mut self, t: &ast::TypeExpr) -> Option<Bound> {
        let (path, args, span) = match t {
            ast::TypeExpr::Path(p, s) => (p, &[][..], *s),
            ast::TypeExpr::Generic(p, a, s) => (p, &a[..], *s),
            other => {
                self.diags.push(Diagnostic::error("E0401", other.span(), "expected a trait"));
                return None;
            }
        };
        let name = path.iter().map(|i| i.name.as_str()).collect::<Vec<_>>().join(".");
        let tid = match self.items.get(&name) {
            Some(Item::Trait(t)) => *t,
            Some(_) => {
                self.diags.push(Diagnostic::error("E0401", span, format!("`{}` is not a trait", name)));
                return None;
            }
            None => {
                self.diags.push(Diagnostic::error("E0305", span, format!("unknown trait `{}`", name)));
                return None;
            }
        };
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
        // Open associated types: parameters of the bounded item.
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
            out.push(t);
        }
        // An open associated type has the bounds the trait declares for it.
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

    pub(super) fn trait_id(&self, name: &str) -> Option<u32> {
        self.std_traits.get(name).copied()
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
                self.intern_fn(ir::FnTy { params, ret })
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
                _ => t,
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
        let tname = self.traits[b.trait_id as usize].decl.name.name.clone();
        let std_trait = self.std_traits.get(&tname) == Some(&b.trait_id);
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
        if std_trait {
            if let Some(r) = self.builtin_impl(t, &tname) {
                return r;
            }
        }
        self.find_impl(t, b).is_some()
    }

    /// Built-in implementations of the standard traits for the types that
    /// have no `impl` blocks. None for user types.
    fn builtin_impl(&mut self, t: Ty, tr: &str) -> Option<bool> {
        let cmp = matches!(tr, "PartialEq" | "Eq" | "PartialOrd" | "Ord");
        let elems: Vec<Ty> = match t {
            Ty::Int(_) | Ty::Bool | Ty::Char | Ty::Str | Ty::String => {
                return Some(
                    matches!(
                        tr,
                        "PartialEq"
                            | "Eq"
                            | "PartialOrd"
                            | "Ord"
                            | "Clone"
                            | "Display"
                            | "Debug"
                            | "Hash"
                            | "Default"
                    ) && !(t == Ty::Str && tr == "Default"),
                );
            }
            Ty::Float(_) => {
                return Some(matches!(
                    tr,
                    "PartialEq" | "PartialOrd" | "Clone" | "Display" | "Debug" | "Default"
                ));
            }
            Ty::Unit => return Some(cmp || matches!(tr, "Clone" | "Debug" | "Default" | "Hash")),
            Ty::Tuple(id) => self.tuples[id as usize].clone(),
            Ty::Array(a) => vec![self.arrays[a as usize].0],
            Ty::Slice(s) => vec![self.slices[s as usize]],
            Ty::Boxed(b) => vec![self.boxes[b as usize]],
            Ty::Enum(e) => match self.enums[e as usize].generic.clone() {
                Some((ir::Generic::Option | ir::Generic::Result, args)) => {
                    if tr == "Default" {
                        return Some(matches!(
                            self.enums[e as usize].generic,
                            Some((ir::Generic::Option, _))
                        ));
                    }
                    args
                }
                _ => return None,
            },
            _ => return None,
        };
        if !(cmp || matches!(tr, "Clone" | "Debug" | "Hash")) {
            return Some(false);
        }
        let tid = self.std_traits[tr];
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

    /// The impl of `b`'s trait for `t` with `b`'s declared arguments.
    #[allow(clippy::excessive_nesting)] // size debt: split this function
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
            let mut ok = true;
            for &p in &params {
                let Some(&(_, pt)) = binds.iter().find(|(q, _)| *q == p) else { continue };
                for pb in self.params[p as usize].bounds.clone() {
                    let pb = Bound {
                        trait_id: pb.trait_id,
                        args: pb.args.iter().map(|&a| self.subst(a, &binds)).collect(),
                    };
                    if !self.implements(pt, &pb) {
                        ok = false;
                    }
                }
            }
            if ok {
                return Some((i, binds));
            }
        }
        None
    }
}

impl<'a> Globals<'a> {
    /// Trait bounds of `Self` and supertraits, and the trait methods as
    /// functions generic over `Self` ([trait.decl]).
    #[allow(clippy::excessive_nesting)] // size debt: split this function
    pub(super) fn register_traits(&mut self) {
        for tid in 0..self.traits.len() {
            self.set_view(self.is_std(self.traits[tid].decl.name.span));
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
                let mut bs = Vec::new();
                for b in bounds {
                    if let Some(b) = self.resolve_bound(b) {
                        bs.push(b);
                    }
                }
                self.params[ap as usize].bounds = bs;
            }
            let mut supers = Vec::new();
            for s in &decl.supers {
                if let Some(b) = self.resolve_bound(s) {
                    supers.push(b);
                }
            }
            self.traits[tid].supers = supers;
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
            self.set_view(self.is_std(self.fns[i].decl.name.span));
            self.resolve_fn_bounds(i);
        }
        for s in 0..self.structs.len() {
            let params = self.structs[s].params.clone();
            let decl = self.structs[s].decl;
            self.set_view(self.is_std(decl.name.span));
            let mark = self.push_env(&params, None);
            self.resolve_bounds(&params, &decl.generics);
            self.pop_env(mark);
        }
        for e in 0..self.enums.len() {
            let Some(decl) = self.enums[e].decl else { continue };
            self.set_view(self.is_std(decl.name.span));
            let params = self.enums[e].params.clone();
            let mark = self.push_env(&params, None);
            self.resolve_bounds(&params, &decl.generics);
            self.pop_env(mark);
        }
        self.set_view(false);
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
            self.set_view(self.is_std(imp.span));
            let std = self.is_std(imp.span);
            let params = self.new_params(&imp.generics);
            let mark = self.push_env(&params, None);
            self.resolve_bounds(&params, &imp.generics);
            let is_drop = matches!(&imp.trait_ref, Some(ast::TypeExpr::Path(p, _)) if p.len() == 1 && p[0].name == "Drop");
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
        if !std && trait_std && self.foreign_type(self_ty) {
            let msg = format!(
                "cannot implement `{}` for `{}`: both belong to the standard library",
                tname,
                self.ty_name(self_ty)
            );
            self.diags.push(
                Diagnostic::error("E0713", tspan, msg).with_help(
                    "implement the trait for a type of this package, or define a trait of your own",
                ),
            );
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
            let _ = decl_fn;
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
        self.impls.push(ImplInfo { params, trait_: Some(b), self_ty, methods });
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
                    let mut mtys: Vec<Ty> = self.impls[imp]
                        .params
                        .iter()
                        .map(|p| binds.iter().find(|(q, _)| q == p).map(|(_, t)| *t).unwrap_or(Ty::Error))
                        .collect();
                    mtys.extend_from_slice(&tys[1 + np..]);
                    return self.instantiate(m, mtys, span);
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
        // The library's handle types (`Id[T]`) use a parameter only to
        // distinguish handles.
        let phantom_ok = self.is_std(decl.name.span);
        for (&p, gp) in params.iter().zip(&decl.generics) {
            if !phantom_ok && !fields.iter().any(|f| self.param_in(f.ty, p)) {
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
                    // The library's helper behind `std.mem.take_out`.
                    let fname = if fname == "mem_take_out" { "std.mem.take_out" } else { fname.as_str() };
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
    /// The `fmt` method of the prelude trait `tr` (`Display` or `Debug`) if
    /// `t` implements it.
    pub(super) fn user_fmt(&mut self, t: Ty, tr: &str) -> Option<usize> {
        let tid = self.g.trait_id(tr)?;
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
        let (tr, m) = match op {
            ast::BinOp::Eq => ("PartialEq", "eq"),
            ast::BinOp::Ne => ("PartialEq", "ne"),
            ast::BinOp::Lt => ("PartialOrd", "lt"),
            ast::BinOp::Le => ("PartialOrd", "le"),
            ast::BinOp::Gt => ("PartialOrd", "gt"),
            _ => ("PartialOrd", "ge"),
        };
        let loc = self.loc(span);
        let Some(tid) = self.g.trait_id(tr) else { return Err(Box::new((l, r))) };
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

/// An expression that is syntactically a type (`Pair[i32, bool]`, `T`,
/// `std.Thing`), as a type expression ([gen.explicit]: name resolution
/// decides between indexing and instantiation).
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
        _ => None,
    }
}

fn path_idents(e: &ast::Expr) -> Option<Vec<ast::Ident>> {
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
                    _ => None,
                }
            }
            ast::ExprKind::Instantiate { base: b, .. } | ast::ExprKind::Index { base: b, .. } => {
                let ast::ExprKind::Name(id) = &b.kind else { return None };
                if self.lookup(&id.name).is_some()
                    || !matches!(self.g.items.get(&id.name), Some(Item::Struct(_) | Item::Enum(_)))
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
    /// The rules of `@derive` that need resolved types ([trait.derive]):
    /// the trait must be derivable and every field must implement it.
    #[allow(clippy::excessive_nesting)] // size debt: split this function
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
                let Some(tid) = self.trait_id(&d.name) else { continue };
                let fields: Vec<(String, Ty)> = match t {
                    Ty::Struct(s) => self.structs[s as usize]
                        .fields
                        .iter()
                        .map(|f| (format!("the field `{}`", f.name), f.ty))
                        .collect(),
                    Ty::Enum(e) => {
                        let vs = &self.enums[e as usize].variants;
                        if d.name == "Default" && vs.first().is_some_and(|v| !v.fields.is_empty()) {
                            let msg = format!(
                                "cannot derive `Default` for `{}`: its first variant `{}` has a payload",
                                tname, vs[0].name
                            );
                            self.diags.push(Diagnostic::error("E0715", d.span, msg).with_help(
                                "a derived `Default` is the first variant; put a variant without payload first, or write the impl",
                            ));
                            continue;
                        }
                        vs.iter()
                            .flat_map(|v| {
                                v.fields.iter().enumerate().map(move |(i, f)| {
                                    let fname = f.name.clone().unwrap_or_else(|| i.to_string());
                                    (format!("the field `{}` of `{}`", fname, v.name), f.ty)
                                })
                            })
                            .collect()
                    }
                    _ => unreachable!(),
                };
                for (what, ft) in fields {
                    // Parameters get the trait as a bound in the derived impl.
                    if ft == Ty::Error || self.has_params(ft) {
                        continue;
                    }
                    if !self.implements(ft, &Bound { trait_id: tid, args: Vec::new() }) {
                        let msg = format!(
                            "cannot derive `{}` for `{}`: {} has type `{}`, which does not implement `{}`",
                            d.name,
                            tname,
                            what,
                            self.ty_name(ft),
                            d.name
                        );
                        self.diags.push(Diagnostic::error("E0715", d.span, msg));
                        break;
                    }
                }
            }
        }
    }
}

impl<'g, 'a> FnChecker<'g, 'a> {
    /// Whether `t` still contains unresolved inference variables.
    pub(super) fn has_infer(&self, t: Ty) -> bool {
        let t = self.resolve(t);
        match t {
            Ty::Infer(_) => true,
            Ty::Tuple(id) => self.g.tuples[id as usize].clone().iter().any(|&e| self.has_infer(e)),
            Ty::Array(a) => self.has_infer(self.g.arrays[a as usize].0),
            Ty::Slice(s) => self.has_infer(self.g.slices[s as usize]),
            Ty::Boxed(b) => self.has_infer(self.g.boxes[b as usize]),
            Ty::Ref(r) | Ty::Ptr(r) => self.has_infer(self.g.refs[r as usize].0),
            Ty::Fn(f) => {
                let ft = self.g.fn_types[f as usize].clone();
                self.has_infer(ft.ret) || ft.params.iter().any(|&(_, t)| self.has_infer(t))
            }
            Ty::Struct(_) | Ty::Enum(_) => self.g.type_args(t).1.iter().any(|&a| self.has_infer(a)),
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

impl<'g, 'a> FnChecker<'g, 'a> {
    /// A closure ([expr.closure]). Parameter and result types come from the
    /// annotations, else from the expected function type, else inference.
    pub(super) fn closure(
        &mut self,
        params: &[ast::ClosureParam],
        ret: Option<&ast::TypeExpr>,
        body: &ast::Expr,
        hint: Option<Ty>,
        span: Span,
    ) -> ir::Expr {
        let loc = self.loc(span);
        let expected = match hint.map(|h| self.resolve(h)) {
            Some(Ty::Fn(f)) => Some(self.g.fn_types[f as usize].clone()),
            _ => None,
        }
        .filter(|f| f.params.len() == params.len());
        let start = self.locals.len();
        self.closures.borrow_mut().push((start, Vec::new()));
        let saved_ret = self.ret;
        let saved_loops = std::mem::take(&mut self.loops);
        let saved_barrier = self.defer_barrier.take();
        self.scopes.push(Vec::new());
        let mut ids = Vec::new();
        let mut pts = Vec::new();
        for (k, p) in params.iter().enumerate() {
            let (emode, ety) = match &expected {
                Some(f) => (Some(f.params[k].0), Some(f.params[k].1)),
                None => (None, None),
            };
            let mode = if p.mode != ParamMode::Borrow { p.mode } else { emode.unwrap_or(ParamMode::Borrow) };
            if emode.is_some_and(|m| m != mode) {
                let msg = format!(
                    "the closure parameter `{}` is `{}` but the expected type `{}` passes it differently",
                    p.name.name,
                    mode_name(mode),
                    self.show(hint.unwrap())
                );
                self.err("E0401", p.name.span, msg);
            }
            let ty = match &p.ty {
                Some(t) => {
                    let st = self.self_ty;
                    let t = self.g.resolve_type(t, st);
                    if let Some(e) = ety {
                        self.coerce(e, t, p.name.span, "the expected function type has");
                    }
                    t
                }
                None => ety.unwrap_or_else(|| self.fresh(Class::Any)),
            };
            ids.push(self.declare(&p.name.name, p.name.span, ty, LocalKind::Param(mode)));
            pts.push((mode, ty));
        }
        let rt = match ret {
            Some(t) => {
                let st = self.self_ty;
                let t = self.g.resolve_type(t, st);
                if let Some(e) = &expected {
                    self.coerce(t, e.ret, span, "the expected function type returns");
                }
                t
            }
            None => expected.as_ref().map(|f| f.ret).unwrap_or_else(|| self.fresh(Class::Any)),
        };
        self.ret = rt;
        let b = self.expr_hint(body, Some(rt));
        let (b, _) = self.coerce_expr(b, rt, body.span, "the closure returns");
        self.ret = saved_ret;
        self.loops = saved_loops;
        self.defer_barrier = saved_barrier;
        self.scopes.pop();
        let (_, captures) = self.closures.borrow_mut().pop().unwrap();
        let end = self.locals.len();
        let ty = self.g.intern_fn(ir::FnTy { params: pts, ret: rt });
        ir::Expr {
            kind: ir::ExprKind::Closure { params: ids, body: Box::new(b), captures, locals: (start, end) },
            ty,
            loc,
        }
    }

    /// A function item used as a value ([types.fn]).
    pub(super) fn fn_value(&mut self, id: &ast::Ident, span: Span) -> ir::Expr {
        let loc = self.loc(span);
        let Some(Item::Fn(i)) = self.g.items.get(&id.name).copied() else { unreachable!() };
        if !self.g.fns[i].generics.is_empty() {
            let msg =
                format!("using the generic function `{}` as a value is not yet supported by stage0", id.name);
            self.push(
                Diagnostic::error("E0200", span, msg)
                    .with_help(format!("wrap it in a closure: `x => {}(x)`", id.name)),
            );
            return error_expr(loc);
        }
        let sig = self.g.sigs[i].clone();
        let params = sig.params.iter().map(|p| (p.mode, p.ty)).collect();
        let ty = self.g.intern_fn(ir::FnTy { params, ret: sig.ret });
        ir::Expr { kind: ir::ExprKind::FnRef(i), ty, loc }
    }

    /// `f(args)` where `f` is a value of a function type.
    pub(super) fn call_value(
        &mut self,
        callee: ir::Expr,
        name: &str,
        args: &[ast::Arg],
        span: Span,
    ) -> ir::Expr {
        let loc = self.loc(span);
        let ft = match self.resolve(callee.ty) {
            Ty::Fn(f) => self.g.fn_types[f as usize].clone(),
            Ty::Error => {
                for a in args {
                    self.expr(&a.value);
                }
                return error_expr(loc);
            }
            t => {
                for a in args {
                    self.expr(&a.value);
                }
                let msg = format!("`{}` is not a function: its type is `{}`", name, self.show(t));
                self.err("E0401", callee.loc.span, msg);
                return error_expr(loc);
            }
        };
        if let Some(l) = args.iter().find_map(|a| a.label.as_ref()) {
            for a in args {
                self.expr(&a.value);
            }
            self.err("E0430", l.span, "arguments of a function value have no labels");
            return error_expr(loc);
        }
        let explicit: Vec<SigParam> = ft
            .params
            .iter()
            .enumerate()
            .map(|(k, &(mode, ty))| SigParam { name: format!("#{}", k + 1), mode, ty, span: callee.loc.span })
            .collect();
        let mut out = Vec::new();
        if !self.call_args(name, &explicit, args, false, &mut out, span) {
            return error_expr(loc);
        }
        ir::Expr { kind: ir::ExprKind::CallValue(Box::new(callee), out), ty: ft.ret, loc }
    }
}

fn mode_name(m: ParamMode) -> &'static str {
    match m {
        ParamMode::Borrow => "borrowed",
        ParamMode::Mut => "mut",
        ParamMode::Take => "take",
    }
}
