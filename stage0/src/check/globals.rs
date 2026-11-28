//! Program-wide tables: types, instances of generic types, interning, layouts and constants ([types.*], [items.const]).

use super::*;

impl<'a> Globals<'a> {
    /// The `Option`/`Result` instance with these type arguments.
    pub(super) fn instance(&mut self, g: ir::Generic, args: Vec<Ty>) -> Ty {
        if let ir::Generic::User(tpl) = g {
            return self.enum_instance(tpl, args);
        }
        if let Some(&id) = self.enum_ids.get(&(g, args.clone())) {
            return Ty::Enum(id);
        }
        let v = |name: &str, tag: i128, fields: Vec<Ty>| VariantInfo {
            name: name.into(),
            span: Span::new(0, 0),
            fields: fields
                .into_iter()
                .map(|ty| VFieldInfo { name: None, ty, span: Span::new(0, 0), static_ref: false })
                .collect(),
            tag,
            tag_expr: None,
        };
        let variants = match g {
            ir::Generic::Option => vec![v("None", 0, vec![]), v("Some", 1, vec![args[0]])],
            ir::Generic::Result => vec![v("Ok", 0, vec![args[0]]), v("Err", 1, vec![args[1]])],
            ir::Generic::User(_) => unreachable!("handled by enum_instance"),
        };
        let id = self.enums.len() as u32;
        self.enums.push(EnumInfo {
            params: Vec::new(),
            resolved: true,
            decl: None,
            name: generic_name(g).into(),
            copy: false,
            generic: Some((g, args.clone())),
            tag_ty: IntTy::U8,
            explicit_tag: false,
            variants,
            methods: HashMap::new(),
            tag_state: Vec::new(),
            drop_fn: None,
        });
        self.enum_ids.insert((g, args), id);
        Ty::Enum(id)
    }

    /// Whether a type contains no inference variables or errors.
    pub(super) fn concrete(&self, t: Ty) -> bool {
        match t {
            Ty::Infer(_) | Ty::Error => false,
            Ty::Tuple(id) => self.tuples[id as usize].iter().all(|&e| self.concrete(e)),
            Ty::Array(a) => self.concrete(self.arrays[a as usize].0),
            Ty::Slice(s) => self.concrete(self.slices[s as usize]),
            Ty::Boxed(b) => self.concrete(self.boxes[b as usize]),
            Ty::Fn(f) => {
                let ft = &self.fn_types[f as usize];
                self.concrete(ft.ret) && ft.params.iter().all(|&(_, t)| self.concrete(t))
            }
            Ty::Ref(r) | Ty::Ptr(r) => self.concrete(self.refs[r as usize].0),
            Ty::Enum(e) => self.enums[e as usize]
                .generic
                .as_ref()
                .is_none_or(|(_, args)| args.iter().all(|&a| self.concrete(a))),
            Ty::Struct(s) => self.structs[s as usize]
                .generic
                .as_ref()
                .is_none_or(|(_, args)| args.iter().all(|&a| self.concrete(a))),
            _ => true,
        }
    }

    pub(super) fn methods(&self, t: Ty) -> Option<&HashMap<String, usize>> {
        match t {
            Ty::Struct(s) => Some(&self.structs[s as usize].methods),
            Ty::Enum(e) => Some(&self.enums[e as usize].methods),
            Ty::Slice(_) => Some(&self.slice_methods),
            _ => None,
        }
    }

    pub(super) fn methods_mut(&mut self, t: Ty) -> &mut HashMap<String, usize> {
        match t {
            Ty::Struct(s) => &mut self.structs[s as usize].methods,
            Ty::Enum(e) => &mut self.enums[e as usize].methods,
            Ty::Slice(_) => &mut self.slice_methods,
            _ => unreachable!("methods of a non-nominal type"),
        }
    }

    /// Resolves the tag type and variant fields of user enum `eid`.
    pub(super) fn resolve_enum(&mut self, eid: usize) {
        let prev = match self.enums[eid].decl {
            Some(d) => self.view_for(d.name.span),
            None => self.in_std,
        };
        self.resolve_enum_view(eid);
        self.set_view(prev);
    }

    pub(super) fn resolve_enum_view(&mut self, eid: usize) {
        if self.enums[eid].resolved {
            return;
        }
        self.enums[eid].resolved = true;
        let params = self.enums[eid].params.clone();
        let mark = self.push_env(&params, None);
        self.resolve_enum_inner(eid);
        self.pop_env(mark);
        let decl = self.enums[eid].decl.unwrap();
        for (&p, gp) in params.iter().zip(&decl.generics) {
            if !self.enums[eid].variants.iter().any(|v| v.fields.iter().any(|f| self.param_in(f.ty, p))) {
                let msg =
                    format!("the generic parameter `{}` is not used by `{}`", gp.name.name, decl.name.name);
                self.diags.push(
                    Diagnostic::error("E0701", gp.name.span, msg)
                        .with_help("use it in a variant, or remove it"),
                );
            }
        }
    }

    #[allow(clippy::excessive_nesting)] // size debt: split this function
    pub(super) fn resolve_enum_inner(&mut self, eid: usize) {
        let decl = self.enums[eid].decl.unwrap();
        let self_ty = Some(Ty::Enum(eid as u32));
        if let Some(t) = &decl.tag_ty {
            match self.resolve_type(t, None) {
                Ty::Int(it) => self.enums[eid].tag_ty = it,
                Ty::Error => {}
                other => {
                    let msg = format!(
                        "the tag type of an enum must be an integer type, not `{}`",
                        self.ty_name(other)
                    );
                    self.diags.push(Diagnostic::error("E0401", t.span(), msg));
                }
            }
        } else {
            let n = decl.variants.len();
            self.enums[eid].tag_ty = if n <= 256 {
                IntTy::U8
            } else if n <= 65536 {
                IntTy::U16
            } else {
                IntTy::U32
            };
        }
        let mut variants: Vec<VariantInfo<'a>> = Vec::new();
        for v in &decl.variants {
            if variants.iter().any(|x| x.name == v.name.name) {
                self.diags.push(Diagnostic::error(
                    "E0301",
                    v.name.span,
                    format!("the variant `{}` is defined more than once", v.name.name),
                ));
                continue;
            }
            let mut fields: Vec<VFieldInfo> = Vec::new();
            for f in v.fields.iter().flatten() {
                if let Some(n) = &f.name {
                    if fields.iter().any(|x| x.name.as_deref() == Some(n.name.as_str())) {
                        self.diags.push(Diagnostic::error(
                            "E0412",
                            n.span,
                            format!("the field `{}` is declared more than once", n.name),
                        ));
                        continue;
                    }
                }
                let (ty, static_ref) = self.field_type(&f.ty, self_ty);
                let span = f.name.as_ref().map(|n| n.span).unwrap_or(f.ty.span());
                fields.push(VFieldInfo {
                    name: f.name.as_ref().map(|n| n.name.clone()),
                    ty,
                    span,
                    static_ref,
                });
            }
            variants.push(VariantInfo {
                name: v.name.name.clone(),
                span: v.name.span,
                fields,
                tag: 0,
                tag_expr: v.tag.as_ref(),
            });
        }
        self.enums[eid].tag_state = variants.iter().map(|_| ConstState::Pending).collect();
        self.enums[eid].variants = variants;
    }

    /// Computes the tags of user enum `eid` ([items.enum]).
    pub(super) fn enum_tags(&mut self, eid: usize) {
        let prev = match self.enums[eid].decl {
            Some(d) => self.view_for(d.name.span),
            None => self.in_std,
        };
        self.enum_tags_view(eid);
        self.set_view(prev);
    }

    pub(super) fn enum_tags_view(&mut self, eid: usize) {
        let info = &self.enums[eid];
        let (explicit, tag_ty, ename) = (info.explicit_tag, info.tag_ty, info.name.clone());
        let payloads = info.variants.iter().any(|v| !v.fields.is_empty());
        let mut next: i128 = 0;
        let mut seen: Vec<(i128, String)> = Vec::new();
        for v in 0..self.enums[eid].variants.len() {
            let (vname, vspan, texpr) = {
                let x = &self.enums[eid].variants[v];
                (x.name.clone(), x.span, x.tag_expr)
            };
            let tag = match texpr {
                Some(e) if !explicit || payloads => {
                    let help = if payloads {
                        "tag values are only allowed in enums without payloads".to_string()
                    } else {
                        format!("give the enum a tag type: `enum {}: u8 {{ ... }}`", ename)
                    };
                    self.diags.push(
                        Diagnostic::error(
                            "E0414",
                            e.span,
                            format!("the variant `{}` has an explicit tag value", vname),
                        )
                        .with_help(help),
                    );
                    next
                }
                Some(e) => {
                    let id = ast::Ident { name: vname.clone(), span: vspan };
                    match self.eval_item(ConstKind::Tag, eid << 16 | v, &id, None, e, Some(Ty::Int(tag_ty))) {
                        Some((_, Value::Int(x))) => x,
                        _ => next,
                    }
                }
                None => {
                    if next > tag_ty.max() {
                        self.diags.push(Diagnostic::error(
                            "E0105",
                            vspan,
                            format!(
                                "the tag `{}` of the variant `{}` does not fit in `{}`",
                                next,
                                vname,
                                tag_ty.name()
                            ),
                        ));
                    }
                    next
                }
            };
            if let Some((_, other)) = seen.iter().find(|(t, _)| *t == tag) {
                self.diags.push(Diagnostic::error(
                    "E0413",
                    vspan,
                    format!("the variants `{}` and `{}` both have the tag {}", other, vname, tag),
                ));
            }
            seen.push((tag, vname));
            self.enums[eid].variants[v].tag = tag;
            next = tag + 1;
        }
    }

    pub(super) fn intern_array(&mut self, elem: Ty, n: u64) -> Ty {
        if let Some(&id) = self.array_ids.get(&(elem, n)) {
            return Ty::Array(id);
        }
        let id = self.arrays.len() as u32;
        self.arrays.push((elem, n));
        self.array_ids.insert((elem, n), id);
        Ty::Array(id)
    }

    pub(super) fn intern_slice(&mut self, elem: Ty) -> Ty {
        if let Some(&id) = self.slice_ids.get(&elem) {
            return Ty::Slice(id);
        }
        let id = self.slices.len() as u32;
        self.slices.push(elem);
        self.slice_ids.insert(elem, id);
        Ty::Slice(id)
    }

    pub(super) fn intern_ref(&mut self, t: Ty, mutable: bool) -> Ty {
        Ty::Ref(self.pointer_id(t, mutable))
    }

    /// `*T` / `*mut T` ([unsafe.ptr]).
    pub(super) fn intern_ptr(&mut self, t: Ty, mutable: bool) -> Ty {
        Ty::Ptr(self.pointer_id(t, mutable))
    }

    pub(super) fn pointer_id(&mut self, t: Ty, mutable: bool) -> u32 {
        if let Some(&id) = self.ref_ids.get(&(t, mutable)) {
            return id;
        }
        let id = self.refs.len() as u32;
        self.refs.push((t, mutable));
        self.ref_ids.insert((t, mutable), id);
        id
    }

    pub(super) fn intern_fn(&mut self, f: ir::FnTy) -> Ty {
        if let Some(&id) = self.fn_type_ids.get(&f) {
            return Ty::Fn(id);
        }
        let id = self.fn_types.len() as u32;
        self.fn_types.push(f.clone());
        self.fn_type_ids.insert(f, id);
        Ty::Fn(id)
    }

    pub(super) fn intern_box(&mut self, inner: Ty) -> Ty {
        if let Some(&id) = self.box_ids.get(&inner) {
            return Ty::Boxed(id);
        }
        let id = self.boxes.len() as u32;
        self.boxes.push(inner);
        self.box_ids.insert(inner, id);
        Ty::Boxed(id)
    }

    /// Whether values of `t` hold borrows ([own.scoped.types]).
    pub(super) fn is_scoped(&self, t: Ty) -> bool {
        match t {
            Ty::Str | Ty::Slice(_) | Ty::Fn(_) | Ty::Ref(_) => true,
            // An instance of a generic type is scoped if its arguments are
            // ([own.scoped.types]: aggregates containing scoped values).
            Ty::Struct(s) => {
                let info = &self.structs[s as usize];
                info.decl.scoped
                    || info.generic.as_ref().is_some_and(|(_, a)| a.iter().any(|&x| self.is_scoped(x)))
            }
            Ty::Enum(e) => {
                let info = &self.enums[e as usize];
                info.decl.is_some_and(|d| d.scoped)
                    || info.generic.as_ref().is_some_and(|(_, a)| a.iter().any(|&x| self.is_scoped(x)))
            }
            Ty::Tuple(id) => self.tuples[id as usize].iter().any(|&e| self.is_scoped(e)),
            Ty::Array(a) => self.is_scoped(self.arrays[a as usize].0),
            _ => false,
        }
    }

    /// The type of a struct field or variant payload field, and whether it
    /// is declared `ref(static) str`.
    pub(super) fn field_type(&mut self, t: &ast::TypeExpr, self_ty: Option<Ty>) -> (Ty, bool) {
        if let ast::TypeExpr::StaticRef(inner, span) = t {
            let ty = self.resolve_type(inner, self_ty);
            if !matches!(ty, Ty::Str | Ty::Error) {
                self.diags.push(Diagnostic::error(
                    "E0200",
                    *span,
                    "only `ref(static) str` is supported as a static borrow by stage0",
                ));
                return (Ty::Error, false);
            }
            return (ty, true);
        }
        (self.resolve_type(t, self_ty), false)
    }

    /// `impl Drop for T { fn drop(mut self) { ... } }` ([own.drop]).
    pub(super) fn drop_impl(&mut self, imp: &'a ast::ImplDecl, owner: Ty, self_ty: Ty, params: Vec<u32>) {
        let tname = self.ty_name(owner);
        let method = self.lang_trait(Lang::Drop).and_then(|t| self.traits[t as usize].methods.first());
        let ok = imp.fns.len() == 1
            && method.is_some_and(|(m, _)| imp.fns[0].name.name == *m)
            && imp.fns[0].params.is_empty()
            && imp.fns[0].ret.is_none()
            && matches!(imp.fns[0].self_param, Some((ParamMode::Mut, _)));
        if !ok {
            self.diags.push(
                Diagnostic::error(
                    "E0401",
                    imp.self_ty.span(),
                    format!("`impl Drop for {}` must define exactly `fn drop(mut self)`", tname),
                )
                .with_help("`drop` takes `mut self` and returns nothing"),
            );
            return;
        }
        let (copy, existing) = match owner {
            Ty::Struct(s) => (self.structs[s as usize].decl.copy, self.structs[s as usize].drop_fn),
            Ty::Enum(e) => (self.enums[e as usize].copy, self.enums[e as usize].drop_fn),
            _ => unreachable!(),
        };
        if copy {
            self.diags.push(
                Diagnostic::error(
                    "E0502",
                    imp.self_ty.span(),
                    format!("`{}` is a `copy` type, so it cannot implement `Drop`", tname),
                )
                .with_help("copy types are duplicated bit for bit and have no destructor; remove `copy`"),
            );
            return;
        }
        if existing.is_some() {
            self.diags.push(Diagnostic::error(
                "E0301",
                imp.self_ty.span(),
                format!("`Drop` is implemented more than once for `{}`", tname),
            ));
            return;
        }
        let generic = !params.is_empty();
        self.fns.push(FnInfo::new(&imp.fns[0], Some(self_ty), params.clone()));
        let idx = self.fns.len() - 1;
        if let (true, Ty::Struct(s)) = (generic, owner) {
            self.generic_drops.push((s, idx, self_ty, params));
        }
        match owner {
            Ty::Struct(s) => self.structs[s as usize].drop_fn = Some(idx),
            Ty::Enum(e) => self.enums[e as usize].drop_fn = Some(idx),
            _ => unreachable!(),
        }
    }

    /// The generic parameters of the struct or enum named `name`.
    pub(super) fn item_params(&self, name: &str) -> Vec<u32> {
        match self.items.get(name) {
            Some(Item::Struct(s)) => self.structs[*s as usize].params.clone(),
            Some(Item::Enum(e)) => self.enums[*e as usize].params.clone(),
            _ => Vec::new(),
        }
    }

    pub(super) fn intern_tuple(&mut self, elems: Vec<Ty>) -> Ty {
        if let Some(&id) = self.tuple_ids.get(&elems) {
            return Ty::Tuple(id);
        }
        let id = self.tuples.len() as u32;
        self.tuples.push(elems.clone());
        self.tuple_ids.insert(elems, id);
        Ty::Tuple(id)
    }

    pub(super) fn is_copy(&self, t: Ty) -> bool {
        self.is_copy_with(t, false)
    }

    /// `params_copy`: count type parameters as copy (checking that a `copy`
    /// generic type's fields are copy whenever its arguments are).
    pub(super) fn is_copy_with(&self, t: Ty, params_copy: bool) -> bool {
        let all = |args: &[Ty]| args.iter().all(|&a| self.is_copy_with(a, params_copy));
        match t {
            // An instance of a `copy` struct is copy if all its fields are
            // ([own.copy], [items.struct]): `Pair[A, B]` if `A` and `B` are,
            // `Id[T]` (whose fields are integers and a pointer) always.
            Ty::Struct(s) => {
                let info = &self.structs[s as usize];
                info.decl.copy && info.fields.iter().all(|f| self.is_copy_with(f.ty, params_copy))
            }
            Ty::Enum(e) => match &self.enums[e as usize].generic {
                Some((ir::Generic::User(tpl), args)) => self.enums[*tpl as usize].copy && all(args),
                Some((_, args)) => all(args),
                None => self.enums[e as usize].copy,
            },
            Ty::Tuple(t) => all(&self.tuples[t as usize]),
            Ty::Array(a) => self.is_copy_with(self.arrays[a as usize].0, params_copy),
            Ty::Param(_) => params_copy,
            Ty::Ref(r) => !self.refs[r as usize].1,
            Ty::String | Ty::Boxed(_) => false,
            _ => true,
        }
    }

    pub(super) fn ty_name(&self, t: Ty) -> String {
        match t {
            Ty::Param(p) => self.params[p as usize].name.clone(),
            Ty::Struct(s) => match &self.structs[s as usize].generic {
                Some((_, args)) => {
                    let args: Vec<String> = args.iter().map(|&a| self.ty_name(a)).collect();
                    format!("{}[{}]", self.structs[s as usize].decl.name.name, args.join(", "))
                }
                None => self.structs[s as usize].decl.name.name.clone(),
            },
            Ty::Enum(e) => match &self.enums[e as usize].generic {
                Some((g, args)) => {
                    let args: Vec<String> = args.iter().map(|&a| self.ty_name(a)).collect();
                    let base = match g {
                        ir::Generic::User(tpl) => self.enums[*tpl as usize].name.clone(),
                        _ => generic_name(*g).to_string(),
                    };
                    format!("{}[{}]", base, args.join(", "))
                }
                None => self.enums[e as usize].name.clone(),
            },
            Ty::Tuple(t) => {
                let elems: Vec<String> = self.tuples[t as usize].iter().map(|&e| self.ty_name(e)).collect();
                format!("({})", elems.join(", "))
            }
            Ty::Array(a) => {
                let (e, n) = self.arrays[a as usize];
                format!("[{}; {}]", self.ty_name(e), n)
            }
            Ty::Slice(s) => format!("[{}]", self.ty_name(self.slices[s as usize])),
            Ty::Boxed(b) => format!("Box[{}]", self.ty_name(self.boxes[b as usize])),
            Ty::Fn(f) => ir::fn_ty_name(&self.fn_types[f as usize], &|t| self.ty_name(t)),
            Ty::Ref(r) => {
                let (t, m) = self.refs[r as usize];
                format!("{}ref {}", if m { "mut " } else { "" }, self.ty_name(t))
            }
            Ty::Ptr(r) => {
                let (t, m) = self.refs[r as usize];
                format!("*{}{}", if m { "mut " } else { "" }, self.ty_name(t))
            }
            t => t.name().to_string(),
        }
    }

    /// Whether a value of type `t` contains (by value) a value of the
    /// struct or enum type `target`.
    pub(super) fn contains(&self, t: Ty, target: Ty, seen: &mut Vec<Ty>) -> bool {
        let children: Vec<Ty> = match t {
            Ty::Struct(s) => self.structs[s as usize].fields.iter().map(|f| f.ty).collect(),
            Ty::Enum(e) => {
                self.enums[e as usize].variants.iter().flat_map(|v| v.fields.iter().map(|f| f.ty)).collect()
            }
            Ty::Tuple(id) => self.tuples[id as usize].clone(),
            // Elements are stored inline; a box or a slice is a pointer.
            Ty::Array(a) => vec![self.arrays[a as usize].0],
            _ => return false,
        };
        if seen.contains(&t) {
            return false;
        }
        seen.push(t);
        children.into_iter().any(|c| c == target || self.contains(c, target, seen))
    }

    #[allow(clippy::excessive_nesting, clippy::too_many_lines)] // size debt: split this function
    pub(super) fn resolve_type(&mut self, t: &ast::TypeExpr, self_ty: Option<Ty>) -> Ty {
        match t {
            ast::TypeExpr::Unit(_) => Ty::Unit,
            ast::TypeExpr::Array(elem, len, span) => {
                let e = self.resolve_type(elem, self_ty);
                let n = match len {
                    ast::ArrayLen::Lit(n) => *n,
                    ast::ArrayLen::Name(id) => match self.items.get(&id.name).copied() {
                        Some(Item::Const(i)) => match self.eval_const(i) {
                            Some((Ty::Int(_), Value::Int(v))) if v >= 0 && v <= u32::MAX as i128 => v as u64,
                            Some((Ty::Int(_), Value::Int(_))) => {
                                self.diags.push(Diagnostic::error(
                                    "E0105",
                                    id.span,
                                    format!("the array length `{}` is out of range", id.name),
                                ));
                                return Ty::Error;
                            }
                            None => return Ty::Error,
                            Some((t, _)) => {
                                let msg = format!(
                                    "an array length must be an integer constant, but `{}` has type `{}`",
                                    id.name,
                                    self.ty_name(t)
                                );
                                self.diags.push(Diagnostic::error("E0401", id.span, msg));
                                return Ty::Error;
                            }
                        },
                        _ => {
                            self.diags.push(Diagnostic::error(
                                "E0305",
                                id.span,
                                format!("unknown constant `{}`", id.name),
                            ));
                            return Ty::Error;
                        }
                    },
                    ast::ArrayLen::Other => return Ty::Error,
                };
                if n > u32::MAX as u64 {
                    self.diags.push(Diagnostic::error("E0105", *span, "the array length is too large"));
                    return Ty::Error;
                }
                if e == Ty::Error {
                    return Ty::Error;
                }
                self.intern_array(e, n)
            }
            ast::TypeExpr::Slice(elem, _) => {
                let e = self.resolve_type(elem, self_ty);
                if e == Ty::Error {
                    return Ty::Error;
                }
                self.intern_slice(e)
            }
            ast::TypeExpr::Ref(mutable, inner, _) => {
                let t = self.resolve_type(inner, self_ty);
                if t == Ty::Error {
                    return Ty::Error;
                }
                self.intern_ref(t, *mutable)
            }
            ast::TypeExpr::Fn(params, ret, _) => {
                let params = params.iter().map(|(m, t)| (*m, self.resolve_type(t, self_ty))).collect();
                let ret = match ret {
                    Some(r) => self.resolve_type(r, self_ty),
                    None => Ty::Unit,
                };
                self.intern_fn(ir::FnTy { params, ret })
            }
            ast::TypeExpr::Ptr(mutable, inner, _) => {
                let t = self.resolve_type(inner, self_ty);
                if t == Ty::Error {
                    return Ty::Error;
                }
                self.intern_ptr(t, *mutable)
            }
            ast::TypeExpr::Assoc(_, _, span) => {
                self.diags.push(Diagnostic::error(
                    "E0401",
                    *span,
                    "`Name = T` is only allowed in the arguments of a trait bound",
                ));
                Ty::Error
            }
            ast::TypeExpr::StaticRef(_, span) => {
                self.diags.push(Diagnostic::error(
                    "E0200",
                    *span,
                    "`ref(static) str` is only supported as the type of a struct or variant field by stage0",
                ));
                Ty::Error
            }
            ast::TypeExpr::Optional(inner, _) => {
                let t = self.resolve_type(inner, self_ty);
                self.instance(ir::Generic::Option, vec![t])
            }
            ast::TypeExpr::Generic(path, args, span) => {
                let name: Vec<&str> = path.iter().map(|i| i.name.as_str()).collect();
                let tys: Vec<Ty> = args.iter().map(|a| self.resolve_type(a, self_ty)).collect();
                if name.as_slice() == ["Box"] {
                    if tys.len() != 1 {
                        self.diags.push(Diagnostic::error("E0402", *span, "`Box` takes 1 type argument"));
                        return Ty::Error;
                    }
                    if tys[0] == Ty::Error {
                        return Ty::Error;
                    }
                    if self.is_scoped(tys[0]) {
                        let msg = format!("`Box` cannot hold `{}`, which borrows", self.ty_name(tys[0]));
                        self.diags.push(Diagnostic::error("E0611", *span, msg).with_help(
                            "a box owns its contents and may outlive any borrow; box an owned type such as `String`",
                        ));
                        return Ty::Error;
                    }
                    return self.intern_box(tys[0]);
                }
                if let [n] = name.as_slice() {
                    let params = self.item_params(n);
                    if !params.is_empty() {
                        if tys.len() != params.len() {
                            let msg = format!(
                                "`{}` takes {} type argument{} but {} {} given",
                                n,
                                params.len(),
                                if params.len() == 1 { "" } else { "s" },
                                tys.len(),
                                if tys.len() == 1 { "was" } else { "were" }
                            );
                            self.diags.push(Diagnostic::error("E0402", *span, msg));
                            return Ty::Error;
                        }
                        if tys.contains(&Ty::Error) {
                            return Ty::Error;
                        }
                        return match self.items.get(*n).copied() {
                            Some(Item::Struct(s)) => self.struct_instance(s, tys),
                            Some(Item::Enum(e)) => self.enum_instance(e, tys),
                            _ => unreachable!(),
                        };
                    }
                }
                let (g, n) = match name.as_slice() {
                    ["Option"] => (ir::Generic::Option, 1),
                    ["Result"] => (ir::Generic::Result, 2),
                    [n] if self.items.contains_key(*n) => {
                        self.diags.push(Diagnostic::error("E0401", *span, format!("`{}` is not generic", n)));
                        return Ty::Error;
                    }
                    [n] => {
                        self.diags.push(Diagnostic::error("E0305", *span, format!("unknown type `{}`", n)));
                        return Ty::Error;
                    }
                    _ => {
                        let d = Diagnostic::error(
                            "E0200",
                            *span,
                            format!("the generic type `{}` is not yet supported by stage0", name.join(".")),
                        )
                        .with_help("stage0 has no modules yet; name the type without a path");
                        self.diags.push(d);
                        return Ty::Error;
                    }
                };
                if tys.len() != n {
                    let msg = format!(
                        "`{}` takes {} type argument{} but {} {} given",
                        name[0],
                        n,
                        if n == 1 { "" } else { "s" },
                        tys.len(),
                        if tys.len() == 1 { "was" } else { "were" }
                    );
                    self.diags.push(Diagnostic::error("E0402", *span, msg));
                    return Ty::Error;
                }
                self.instance(g, tys)
            }
            ast::TypeExpr::Tuple(elems, _) => {
                let tys = elems.iter().map(|e| self.resolve_type(e, self_ty)).collect();
                self.intern_tuple(tys)
            }
            ast::TypeExpr::Path(path, span) => {
                if path.len() == 1 {
                    let name = path[0].name.as_str();
                    if let Some(t) = self.env_lookup(name) {
                        return t;
                    }
                    if let Some(it) = IntTy::from_name(name) {
                        return Ty::Int(it);
                    }
                    match name {
                        "f32" => return Ty::Float(FloatTy::F32),
                        "f64" => return Ty::Float(FloatTy::F64),
                        "bool" => return Ty::Bool,
                        "str" => return Ty::Str,
                        "Never" => return Ty::Never,
                        "Self" => {
                            if let Some(t) = self_ty {
                                return t;
                            }
                            self.diags.push(
                                Diagnostic::error("E0305", *span, "unknown type `Self`")
                                    .with_help("`Self` names the type of an `impl` block"),
                            );
                            return Ty::Error;
                        }
                        "i128" | "u128" => {
                            self.diags.push(Diagnostic::error(
                                "E0200",
                                *span,
                                "128-bit integers are not yet supported by stage0",
                            ));
                            return Ty::Error;
                        }
                        "String" => return Ty::String,
                        "Formatter" => return Ty::Formatter,
                        "char" => return Ty::Char,
                        "Box" => {
                            self.diags.push(Diagnostic::error(
                                "E0402",
                                *span,
                                "`Box` needs a type argument: `Box[T]`",
                            ));
                            return Ty::Error;
                        }
                        _ => {}
                    }
                    match self.items.get(name).copied() {
                        Some(Item::Struct(s)) | Some(Item::Enum(s)) if !self.item_params(name).is_empty() => {
                            let n = self.item_params(name).len();
                            let msg = format!(
                                "`{}` needs {} type argument{}",
                                name,
                                n,
                                if n == 1 { "" } else { "s" }
                            );
                            let _ = s;
                            self.diags.push(Diagnostic::error("E0402", *span, msg));
                            return Ty::Error;
                        }
                        Some(Item::Struct(s)) => return Ty::Struct(s),
                        Some(Item::Enum(e)) => return Ty::Enum(e),
                        Some(Item::Trait(_)) => {
                            let msg = format!("`{}` is a trait, not a type", name);
                            self.diags.push(Diagnostic::error("E0401", *span, msg).with_help(
                                "use a generic parameter bounded by the trait: `fn f[T: Trait](x: T)`; trait objects (`dyn`) are not in the core profile",
                            ));
                            return Ty::Error;
                        }
                        _ => {}
                    }
                    if name == "Option" || name == "Result" {
                        let args = if name == "Option" { "T" } else { "T, E" };
                        self.diags.push(Diagnostic::error(
                            "E0402",
                            *span,
                            format!("`{}` needs type arguments: `{}[{}]`", name, name, args),
                        ));
                        return Ty::Error;
                    }
                }
                if path.len() == 2 {
                    let base = match path[0].name.as_str() {
                        "Self" => self_ty.or_else(|| self.env_lookup("Self")),
                        n => self.env_lookup(n),
                    };
                    if let Some(b) = base {
                        return self.assoc_type(b, &path[1], *span);
                    }
                }
                let name: Vec<&str> = path.iter().map(|i| i.name.as_str()).collect();
                self.diags.push(Diagnostic::error(
                    "E0305",
                    *span,
                    format!("unknown type `{}`", name.join(".")),
                ));
                Ty::Error
            }
        }
    }

    /// Evaluates constant `i` (once), detecting cycles. Returns its type and
    /// value, or None if it is erroneous (already reported).
    pub(super) fn eval_const(&mut self, i: usize) -> Option<(Ty, Value)> {
        let decl = self.consts[i];
        self.eval_item(ConstKind::Const, i, &decl.name, decl.ty.as_ref(), &decl.value, None)
    }

    pub(super) fn eval_static(&mut self, i: usize) -> Option<(Ty, Value)> {
        let decl = self.statics[i];
        self.eval_item(ConstKind::Static, i, &decl.name, Some(&decl.ty), &decl.value, None)
    }

    /// The default of field `f` of struct `sid`, if it has one.
    pub(super) fn field_default(&mut self, sid: u32, f: usize) -> Option<(Ty, Value)> {
        let info = &self.structs[sid as usize].fields[f];
        let expr = info.default?;
        let (name, ty) = (ast::Ident { name: info.name.clone(), span: info.span }, info.ty);
        self.eval_item(ConstKind::Default, (sid as usize) << 16 | f, &name, None, expr, Some(ty))
    }

    pub(super) fn state(&mut self, kind: ConstKind, i: usize) -> &mut ConstState {
        match kind {
            ConstKind::Const => &mut self.const_state[i],
            ConstKind::Static => &mut self.static_state[i],
            ConstKind::Default => &mut self.structs[i >> 16].defaults[i & 0xffff],
            ConstKind::Tag => &mut self.enums[i >> 16].tag_state[i & 0xffff],
        }
    }

    #[allow(clippy::too_many_arguments)]
    pub(super) fn eval_item(
        &mut self,
        kind: ConstKind,
        i: usize,
        name: &ast::Ident,
        ty_expr: Option<&ast::TypeExpr>,
        value: &ast::Expr,
        known_ty: Option<Ty>,
    ) -> Option<(Ty, Value)> {
        let what = match kind {
            ConstKind::Const => format!("the constant `{}`", name.name),
            ConstKind::Static => format!("the static `{}`", name.name),
            ConstKind::Default => format!("the default of the field `{}`", name.name),
            ConstKind::Tag => format!("the tag of the variant `{}`", name.name),
        };
        match self.state(kind, i) {
            ConstState::Done(t, v) => return Some((*t, v.clone())),
            ConstState::Failed => return None,
            ConstState::Running => {
                self.diags.push(Diagnostic::error("E1003", name.span, format!("{} depends on itself", what)));
                *self.state(kind, i) = ConstState::Failed;
                return None;
            }
            ConstState::Pending => {}
        }
        *self.state(kind, i) = ConstState::Running;
        let ty = match (known_ty, ty_expr) {
            (Some(t), _) => t,
            (None, Some(t)) => self.resolve_type(t, None),
            (None, None) => {
                self.diags.push(
                    Diagnostic::error("E0404", name.span, format!("{} needs a type annotation", what))
                        .with_help(format!("write `const {}: i64 = ...`", name.name)),
                );
                Ty::Error
            }
        };
        let errors_before = self.diags.error_count();
        let mut c = FnChecker::new(self, Ty::Unit, true);
        c.scopes.push(Vec::new());
        let mut e = c.expr(value);
        c.coerce(e.ty, ty, value.span, "expected");
        c.zonk(&mut e);
        let ok = self.diags.error_count() == errors_before && ty != Ty::Error;
        if matches!(self.state(kind, i), ConstState::Failed) || !ok {
            *self.state(kind, i) = ConstState::Failed;
            return None;
        }
        match consteval::eval(&e) {
            Ok(v) => {
                *self.state(kind, i) = ConstState::Done(ty, v.clone());
                Some((ty, v))
            }
            Err(err) => {
                let d = match err {
                    EvalError::Panic(msg, span) => {
                        Diagnostic::error("E1002", span, format!("evaluating {} would panic: {}", what, msg))
                    }
                    EvalError::NotConstant(span) => Diagnostic::error(
                        "E1004",
                        span,
                        "not a constant expression: constants may use literals, other constants, operators, `as` and struct and tuple values",
                    ),
                };
                self.diags.push(d);
                *self.state(kind, i) = ConstState::Failed;
                None
            }
        }
    }
}
