//! Patterns, `match`, `is` and binding modes ([pat.*], [expr.match], [expr.is]).

use super::*;

impl<'g, 'a> FnChecker<'g, 'a> {
    // ------------------------------------------------------------- patterns

    /// Declares a local bound by a pattern.
    pub(super) fn declare_pat(&mut self, name: &str, decl: Span, ty: Ty, kind: LocalKind) -> LocalId {
        let id = self.declare(name, decl, ty, kind);
        self.locals[id].pattern = true;
        id
    }

    /// Pops a scope of `is` bindings; their names are remembered so that a
    /// use out of scope is reported as E0310.
    pub(super) fn pop_cond_scope(&mut self) {
        for id in self.scopes.pop().unwrap() {
            if self.locals[id].pattern {
                self.cond_names.push(self.locals[id].name.clone());
            }
        }
    }

    /// The binding `name` of a pattern. In the second and later
    /// alternatives of an or-pattern (`or` is the first alternative's
    /// bindings) it is the same local.
    pub(super) fn bind_name(
        &mut self,
        name: &ast::Ident,
        t: Ty,
        kind: LocalKind,
        b: &mut Binds,
        or: Option<&Binds>,
    ) -> LocalId {
        if let Some(first) = or {
            if let Some(&(_, id, ft)) = first.iter().find(|(n, _, _)| *n == name.name) {
                if !self.unify(ft, t) {
                    let msg = format!(
                        "`{}` has type `{}` in the first alternative and `{}` in this one",
                        name.name,
                        self.show(ft),
                        self.show(t)
                    );
                    self.err("E0810", name.span, msg);
                }
                b.push((name.name.clone(), id, t));
                return id;
            }
            self.err(
                "E0810",
                name.span,
                format!("`{}` is not bound in the first alternative of the pattern", name.name),
            );
        } else if b.iter().any(|(n, _, _)| *n == name.name) {
            self.err(
                "E0301",
                name.span,
                format!("the name `{}` is bound more than once in this pattern", name.name),
            );
        }
        let id = self.declare_pat(&name.name, name.span, t, kind);
        b.push((name.name.clone(), id, t));
        id
    }

    pub(super) fn pat_mismatch(&mut self, span: Span, what: &str, t: Ty) {
        let msg = format!(
            "mismatched types: this pattern matches {}, but the value has type `{}`",
            what,
            self.show(t)
        );
        self.err("E0401", span, msg);
    }

    /// Checks that an integer pattern value fits the matched type.
    pub(super) fn pat_int_fits(&mut self, v: i128, t: Ty, span: Span) {
        if let Ty::Int(it) = self.resolve(t) {
            if v < it.min() || v > it.max() {
                let msg = format!("the literal `{}` does not fit in `{}`", v, it.name());
                self.err("E0105", span, msg);
            }
        }
    }

    /// A pattern for a compile-time value (a constant named in a pattern).
    pub(super) fn value_pat(&mut self, t: Ty, v: Value, span: Span) -> ir::Pat {
        match v {
            Value::Int(i) => ir::Pat::Int(i),
            Value::Bool(b) => ir::Pat::Bool(b),
            Value::Str(s) => ir::Pat::Str(s),
            Value::Unit => ir::Pat::Wild,
            Value::Float(_) => {
                self.err(
                    "E0811",
                    span,
                    "float constants cannot be used as patterns; compare in a guard instead",
                );
                ir::Pat::Wild
            }
            Value::Agg(vals) => match self.resolve(t) {
                Ty::Struct(sid) => {
                    let tys: Vec<Ty> = self.g.structs[sid as usize].fields.iter().map(|f| f.ty).collect();
                    let fs = vals.into_iter().zip(tys).enumerate();
                    ir::Pat::Struct(
                        sid,
                        fs.map(|(i, (v, t))| (i as u32, self.value_pat(t, v, span))).collect(),
                    )
                }
                Ty::Tuple(id) => {
                    let tys = self.g.tuples[id as usize].clone();
                    ir::Pat::Tuple(
                        vals.into_iter().zip(tys).map(|(v, t)| self.value_pat(t, v, span)).collect(),
                    )
                }
                _ => ir::Pat::Wild,
            },
            Value::Variant(var, vals) => match self.resolve(t) {
                Ty::Enum(eid) => {
                    let tys: Vec<Ty> = self.variant_fields(eid, var).into_iter().map(|(_, t)| t).collect();
                    let fs = vals.into_iter().zip(tys).enumerate();
                    ir::Pat::Variant(
                        eid,
                        var,
                        fs.map(|(i, (v, t))| (i as u32, self.value_pat(t, v, span))).collect(),
                    )
                }
                _ => ir::Pat::Wild,
            },
        }
    }

    /// Field patterns of a variant or struct pattern against the declared
    /// fields (`(name, type)`). Fields not mentioned need `..` (E0813).
    #[allow(clippy::too_many_arguments)]
    #[allow(clippy::excessive_nesting)] // size debt: split this function
    pub(super) fn field_pats(
        &mut self,
        what: &str,
        decl: &[(Option<String>, Ty)],
        fields: &[ast::FieldPat],
        rest: bool,
        span: Span,
        kind: LocalKind,
        b: &mut Binds,
        or: Option<&Binds>,
    ) -> Vec<(u32, ir::Pat)> {
        let mut out: Vec<(u32, ir::Pat)> = Vec::new();
        let mut positional = 0usize;
        for fp in fields {
            let idx = match &fp.name {
                Some(n) => match decl.iter().position(|(dn, _)| dn.as_deref() == Some(n.name.as_str())) {
                    Some(i) => i,
                    None => {
                        self.err("E0403", n.span, format!("`{}` has no field `{}`", what, n.name));
                        continue;
                    }
                },
                None => {
                    positional += 1;
                    if positional > decl.len() {
                        let s = if decl.len() == 1 { "" } else { "s" };
                        let msg =
                            format!("`{}` has {} field{}, but the pattern has more", what, decl.len(), s);
                        self.err("E0402", fp.pat.span(), msg);
                        continue;
                    }
                    positional - 1
                }
            };
            if out.iter().any(|(j, _)| *j == idx as u32) {
                let fname = decl[idx].0.clone().unwrap_or_else(|| idx.to_string());
                self.err("E0412", fp.pat.span(), format!("the field `{}` is matched more than once", fname));
                continue;
            }
            let p = self.pat(&fp.pat, decl[idx].1, kind, b, or);
            out.push((idx as u32, p));
        }
        if !rest {
            let missing: Vec<String> = (0..decl.len())
                .filter(|i| !out.iter().any(|(j, _)| *j as usize == *i))
                .map(|i| format!("`{}`", decl[i].0.clone().unwrap_or_else(|| i.to_string())))
                .collect();
            if !missing.is_empty() {
                let s = if missing.len() == 1 { "" } else { "s" };
                self.push(
                    Diagnostic::error(
                        "E0813",
                        span,
                        format!(
                            "the pattern of `{}` does not mention the field{} {}",
                            what,
                            s,
                            missing.join(", ")
                        ),
                    )
                    .with_help("match them too, or end the pattern with `..` to ignore the rest"),
                );
            }
        }
        out
    }

    /// Checks pattern `p` against a value of type `t`, declaring its
    /// bindings in the current scope ([pat.forms]). Plain bindings get
    /// `kind`; `var x` is always a `var` binding.
    pub(super) fn pat(
        &mut self,
        p: &ast::Pat,
        t: Ty,
        kind: LocalKind,
        b: &mut Binds,
        or: Option<&Binds>,
    ) -> ir::Pat {
        let start = b.len();
        let errors = self.g.diags.error_count();
        let out = self.pat_inner(p, t, kind, b, or);
        // A pattern with an error may stop before declaring its names; they
        // are still declared, with the error type, so that uses of them in
        // the arm do not report unknown names.
        let compound = matches!(p, ast::Pat::Variant { .. } | ast::Pat::Struct { .. } | ast::Pat::Tuple(..));
        if compound && (self.g.diags.error_count() != errors || self.resolve(t) == Ty::Error) {
            let mut names = Vec::new();
            ast_pat_names(p, &mut names);
            for name in names {
                // A name that is a constant or unit variant binds nothing.
                let value = self.prelude_variant(&name.name).is_some()
                    || matches!(self.g.items.get(&name.name), Some(Item::Const(_) | Item::Struct(_)));
                if value || b[start..].iter().any(|(n, _, _)| *n == name.name) {
                    continue;
                }
                let id = match or.and_then(|f| f.iter().find(|(n, _, _)| *n == name.name)) {
                    Some(&(_, id, _)) => id,
                    None if or.is_some() => continue,
                    None => self.declare_pat(&name.name, name.span, Ty::Error, kind),
                };
                b.push((name.name.clone(), id, Ty::Error));
            }
        }
        out
    }

    /// Whether `p` looks at the matched value (a literal, range, variant,
    /// struct or tuple), so that on a borrow it matches what the borrow
    /// points to. A binding, `_` and `|` take the borrow itself.
    fn tests_value(&self, p: &ast::Pat) -> bool {
        match p {
            ast::Pat::Wild(_) | ast::Pat::Or(..) => false,
            ast::Pat::Bind { name, var, sub, .. } => {
                !var && sub.is_none()
                    && (self.prelude_variant(&name.name).is_some()
                        || matches!(self.g.items.get(&name.name), Some(Item::Const(_) | Item::Struct(_))))
            }
            _ => true,
        }
    }

    /// A pattern that tests a value matches, on a borrow, what the borrow
    /// points to ([pat.bind]).
    pub(super) fn pat_inner(
        &mut self,
        p: &ast::Pat,
        t: Ty,
        kind: LocalKind,
        b: &mut Binds,
        or: Option<&Binds>,
    ) -> ir::Pat {
        if let Ty::Ref(r) = self.resolve(t) {
            if self.tests_value(p) {
                let inner = self.g.refs[r as usize].0;
                return ir::Pat::Deref(Box::new(self.pat_inner(p, inner, kind, b, or)));
            }
        }
        self.pat_form(p, t, kind, b, or)
    }

    #[allow(clippy::excessive_nesting, clippy::too_many_lines)] // size debt: split this function
    fn pat_form(
        &mut self,
        p: &ast::Pat,
        t: Ty,
        kind: LocalKind,
        b: &mut Binds,
        or: Option<&Binds>,
    ) -> ir::Pat {
        match p {
            ast::Pat::Wild(_) => ir::Pat::Wild,
            ast::Pat::Unit(span) => {
                if !self.unify(t, Ty::Unit) {
                    self.pat_mismatch(*span, "`()`", t);
                }
                ir::Pat::Wild
            }
            ast::Pat::Bind { name, var, sub, span } => {
                if !var && sub.is_none() {
                    if let Some(p) = self.name_pat(name, t, *span) {
                        return p;
                    }
                }
                let sub = sub.as_ref().map(|s| Box::new(self.pat(s, t, kind, b, or)));
                let k = if *var { LocalKind::Var } else { kind };
                let id = self.bind_name(name, t, k, b, or);
                ir::Pat::Bind(id, sub)
            }
            ast::Pat::Lit(e) => {
                let v = self.expr(e);
                match v.kind {
                    ir::ExprKind::Float(_) | ir::ExprKind::FloatLit(_) => {
                        self.push(
                            Diagnostic::error("E0811", e.span, "float literals cannot be used as patterns")
                                .with_help("compare in a guard instead: `x if x == 1.5 => ...`"),
                        );
                        ir::Pat::Wild
                    }
                    _ if v.ty == Ty::Error => ir::Pat::Wild,
                    kind => {
                        if !self.unify(v.ty, t) {
                            let what = format!("`{}`", self.show(v.ty));
                            self.pat_mismatch(e.span, &what, t);
                            return ir::Pat::Wild;
                        }
                        match kind {
                            ir::ExprKind::Int(i) => {
                                self.pat_int_fits(i, t, e.span);
                                ir::Pat::Int(i)
                            }
                            ir::ExprKind::Bool(x) => ir::Pat::Bool(x),
                            ir::ExprKind::Str(s) => ir::Pat::Str(s),
                            ir::ExprKind::Char(c) => ir::Pat::Int(c as i128),
                            _ => ir::Pat::Wild,
                        }
                    }
                }
            }
            ast::Pat::Range { lo, hi, inclusive, span } => {
                let mut ends = Vec::new();
                for e in std::iter::once(lo).chain(hi.as_ref()) {
                    let v = self.expr(e);
                    let v = match v.kind {
                        ir::ExprKind::Char(c) => ir::Expr { kind: ir::ExprKind::Int(c as i128), ..v },
                        _ => v,
                    };
                    match v.kind {
                        ir::ExprKind::Int(i) => {
                            if !self.unify(v.ty, t) {
                                let what = format!("`{}`", self.show(v.ty));
                                self.pat_mismatch(e.span, &what, t);
                                return ir::Pat::Wild;
                            }
                            self.pat_int_fits(i, t, e.span);
                            ends.push(i);
                        }
                        ir::ExprKind::Float(_) | ir::ExprKind::FloatLit(_) => {
                            self.err("E0811", e.span, "float ranges cannot be used as patterns; use a guard");
                            return ir::Pat::Wild;
                        }
                        _ => {
                            self.err("E0401", e.span, "range patterns need integer bounds");
                            return ir::Pat::Wild;
                        }
                    }
                }
                let max = match self.resolve(t) {
                    Ty::Int(it) => it.max(),
                    Ty::Char => 0x10FFFF,
                    Ty::Error => return ir::Pat::Wild,
                    _ => {
                        self.unify(t, Ty::Int(IntTy::I64));
                        IntTy::I64.max()
                    }
                };
                let lo_v = ends[0];
                let hi_v = match (ends.get(1), inclusive) {
                    (Some(&h), true) => h,
                    (Some(&h), false) => h - 1,
                    (None, _) => max,
                };
                if lo_v > hi_v {
                    self.err("E0812", *span, "this range pattern is empty: no value is in it");
                    return ir::Pat::Wild;
                }
                ir::Pat::Range(lo_v, hi_v)
            }
            ast::Pat::Tuple(elems, span) => {
                let tys = match self.resolve(t) {
                    Ty::Tuple(id) => self.g.tuples[id as usize].clone(),
                    Ty::Error => vec![Ty::Error; elems.len()],
                    Ty::Infer(_) if self.class_of(t) == Some(Class::Any) => {
                        let tys: Vec<Ty> = elems.iter().map(|_| self.fresh(Class::Any)).collect();
                        let tt = self.g.intern_tuple(tys.clone());
                        self.unify(t, tt);
                        tys
                    }
                    _ => {
                        self.pat_mismatch(*span, "a tuple", t);
                        vec![Ty::Error; elems.len()]
                    }
                };
                if tys.len() != elems.len() {
                    let msg = format!(
                        "this pattern has {} elements, but the tuple `{}` has {}",
                        elems.len(),
                        self.show(t),
                        tys.len()
                    );
                    self.err("E0401", *span, msg);
                    return ir::Pat::Wild;
                }
                ir::Pat::Tuple(elems.iter().zip(tys).map(|(p, et)| self.pat(p, et, kind, b, or)).collect())
            }
            ast::Pat::Or(alts, _) => {
                let start = b.len();
                let mut out = vec![self.pat(&alts[0], t, kind, b, or)];
                let first: Binds = b[start..].to_vec();
                for alt in &alts[1..] {
                    let mut bs = Vec::new();
                    out.push(self.pat(alt, t, kind, &mut bs, Some(&first)));
                    for (n, _, _) in &first {
                        if !bs.iter().any(|(m, _, _)| m == n) {
                            let msg =
                                format!("`{}` is bound in the first alternative but not in this one", n);
                            self.push(
                                Diagnostic::error("E0810", alt.span(), msg)
                                    .with_help("every alternative of `|` must bind the same names"),
                            );
                        }
                    }
                }
                ir::Pat::Or(out)
            }
            ast::Pat::Struct { path, fields, rest, span } => {
                let sid = match path.as_slice() {
                    [id] if id.name == "Self" => match self.self_ty {
                        Some(Ty::Struct(s)) => Some(s),
                        _ => None,
                    },
                    [id] => match self.g.items.get(&id.name) {
                        Some(Item::Struct(s)) => Some(*s),
                        _ => None,
                    },
                    _ => None,
                };
                let sid = sid.map(|s| match self.fresh_nominal(Ty::Struct(s)) {
                    Ty::Struct(x) => x,
                    _ => unreachable!(),
                });
                let Some(sid) = sid else {
                    let names: Vec<&str> = path.iter().map(|i| i.name.as_str()).collect();
                    self.err("E0305", *span, format!("unknown struct `{}`", names.join(".")));
                    return ir::Pat::Wild;
                };
                let info = &self.g.structs[sid as usize];
                let tname = info.decl.name.name.clone();
                if !matches!(info.decl.kind, ast::StructKind::Named(_)) {
                    self.push(
                        Diagnostic::error("E0403", *span, format!("`{}` has no named fields", tname))
                            .with_help(format!("match a tuple struct as `{}(...)`", tname)),
                    );
                    return ir::Pat::Wild;
                }
                let decl: Vec<(Option<String>, Ty)> =
                    info.fields.iter().map(|f| (Some(f.name.clone()), f.ty)).collect();
                if !self.unify(t, Ty::Struct(sid)) {
                    self.pat_mismatch(*span, &format!("`{}`", tname), t);
                    return ir::Pat::Wild;
                }
                let fs = self.field_pats(&tname, &decl, fields, *rest, *span, kind, b, or);
                ir::Pat::Struct(sid, fs)
            }
            ast::Pat::Variant { path, dot, name, fields, rest, span } => {
                self.variant_pat(path, *dot, name, fields.as_deref(), *rest, *span, t, kind, b, or)
            }
        }
    }

    /// A bare name in a pattern that names a constant, a unit struct or a
    /// prelude variant matches that value; otherwise it is a binding.
    pub(super) fn name_pat(&mut self, name: &ast::Ident, t: Ty, span: Span) -> Option<ir::Pat> {
        if self.prelude_variant(&name.name).is_some() {
            let mut b = Vec::new();
            return Some(self.variant_pat(
                &[],
                false,
                name,
                None,
                false,
                span,
                t,
                LocalKind::Const,
                &mut b,
                None,
            ));
        }
        match self.g.items.get(&name.name).copied() {
            Some(Item::Const(i)) => {
                let (ct, v) = self.g.eval_const(i)?;
                if !self.unify(ct, t) {
                    let what = format!("the constant `{}` of type `{}`", name.name, self.show(ct));
                    self.pat_mismatch(span, &what, t);
                    return Some(ir::Pat::Wild);
                }
                Some(self.value_pat(ct, v, span))
            }
            Some(Item::Struct(sid))
                if matches!(self.g.structs[sid as usize].decl.kind, ast::StructKind::Unit) =>
            {
                if !self.unify(t, Ty::Struct(sid)) {
                    self.pat_mismatch(span, &format!("`{}`", name.name), t);
                }
                Some(ir::Pat::Struct(sid, Vec::new()))
            }
            _ => None,
        }
    }

    #[allow(clippy::too_many_arguments)]
    #[allow(clippy::too_many_lines)] // size debt: split this function
    pub(super) fn variant_pat(
        &mut self,
        path: &[ast::Ident],
        dot: bool,
        name: &ast::Ident,
        fields: Option<&[ast::FieldPat]>,
        rest: bool,
        span: Span,
        t: Ty,
        kind: LocalKind,
        b: &mut Binds,
        or: Option<&Binds>,
    ) -> ir::Pat {
        let eid = if dot {
            match self.resolve(t) {
                Ty::Enum(e) => e,
                Ty::Error => return ir::Pat::Wild,
                other => {
                    let msg = if matches!(other, Ty::Infer(_)) {
                        format!("the enum of `.{}` cannot be inferred here", name.name)
                    } else {
                        format!(
                            "`.{}` matches an enum, but the value has type `{}`",
                            name.name,
                            self.show(other)
                        )
                    };
                    self.push(
                        Diagnostic::error("E0404", span, msg)
                            .with_help(format!("name the enum: `Type.{}`", name.name)),
                    );
                    return ir::Pat::Wild;
                }
            }
        } else if path.is_empty() {
            // `Meters(m)`: a tuple struct; `Some(x)`: a prelude variant.
            if let Some(Item::Struct(sid)) = self.g.items.get(&name.name).copied() {
                return self.tuple_struct_pat(sid, fields, rest, span, t, kind, b, or);
            }
            match self.prelude_variant(&name.name) {
                Some(_) if self.resolve(t) == Ty::Error => return ir::Pat::Wild,
                Some((g, _)) => {
                    let e = self.generic_instance(g, Some(t));
                    if !self.unify(t, Ty::Enum(e)) {
                        let what = format!("`{}`", self.g.generic_name(g));
                        self.pat_mismatch(span, &what, t);
                        return ir::Pat::Wild;
                    }
                    e
                }
                None => {
                    self.err("E0305", name.span, format!("unknown variant or tuple struct `{}`", name.name));
                    return ir::Pat::Wild;
                }
            }
        } else {
            let found = match path {
                [id] if id.name == "Self" => match self.self_ty {
                    Some(Ty::Enum(e)) => Some(e),
                    _ => None,
                },
                [id] => match self.g.items.get(&id.name) {
                    Some(Item::Enum(e)) => Some(*e),
                    _ => None,
                },
                _ => None,
            };
            let found = found.map(|e| match self.fresh_nominal(Ty::Enum(e)) {
                Ty::Enum(x) => x,
                _ => unreachable!(),
            });
            let Some(e) = found else {
                let names: Vec<&str> = path.iter().map(|i| i.name.as_str()).collect();
                self.err("E0305", path[0].span, format!("unknown enum `{}`", names.join(".")));
                return ir::Pat::Wild;
            };
            e
        };
        let Some(v) = self.variant_index(eid, &name.name) else {
            let tname = self.show(Ty::Enum(eid));
            self.err("E0403", name.span, format!("`{}` has no variant `{}`", tname, name.name));
            return ir::Pat::Wild;
        };
        let vname = self.variant_name(eid, v);
        if !self.unify(t, Ty::Enum(eid)) {
            let what = format!("`{}`", self.show(Ty::Enum(eid)));
            self.pat_mismatch(span, &what, t);
            return ir::Pat::Wild;
        }
        let decl = self.variant_fields(eid, v);
        let fs = match fields {
            None if decl.is_empty() => Vec::new(),
            None => {
                self.push(
                    Diagnostic::error("E0813", span, format!("the variant `{}` has fields", vname))
                        .with_help(format!("match them, or write `{}(..)` to ignore them", vname)),
                );
                Vec::new()
            }
            Some(_) if decl.is_empty() => {
                self.push(
                    Diagnostic::error("E0402", span, format!("`{}` has no fields", vname))
                        .with_help(format!("write `{}` without parentheses", vname)),
                );
                Vec::new()
            }
            Some(fs) => self.field_pats(&vname, &decl, fs, rest, span, kind, b, or),
        };
        ir::Pat::Variant(eid, v, fs)
    }

    #[allow(clippy::too_many_arguments)]
    pub(super) fn tuple_struct_pat(
        &mut self,
        sid: u32,
        fields: Option<&[ast::FieldPat]>,
        rest: bool,
        span: Span,
        t: Ty,
        kind: LocalKind,
        b: &mut Binds,
        or: Option<&Binds>,
    ) -> ir::Pat {
        let info = &self.g.structs[sid as usize];
        let tname = info.decl.name.name.clone();
        if !matches!(info.decl.kind, ast::StructKind::Tuple(_)) {
            self.push(
                Diagnostic::error("E0403", span, format!("`{}` is not a tuple struct", tname))
                    .with_help(format!("match its fields as `{} {{ ... }}`", tname)),
            );
            return ir::Pat::Wild;
        }
        let decl: Vec<(Option<String>, Ty)> = info.fields.iter().map(|f| (None, f.ty)).collect();
        if !self.unify(t, Ty::Struct(sid)) {
            self.pat_mismatch(span, &format!("`{}`", tname), t);
            return ir::Pat::Wild;
        }
        let fs = self.field_pats(&tname, &decl, fields.unwrap_or(&[]), rest, span, kind, b, or);
        ir::Pat::Struct(sid, fs)
    }

    /// Exhaustiveness ([pat.exhaustive]) and unreachable arms of a match on
    /// a value of type `t` (`what` is "match" or "binding").
    pub(super) fn check_arms(
        &mut self,
        arms: &[(ir::Pat, bool)],
        spans: &[Span],
        t: Ty,
        at: Span,
        what: &str,
    ) {
        if self.resolve(t) == Ty::Error {
            return;
        }
        let (unreachable, missing) = {
            let ctx = PatTypes { c: self };
            let rows: Vec<(exhaust::DPat, bool)> =
                arms.iter().map(|(p, guard)| (exhaust::lower(p, t, &ctx), *guard)).collect();
            let r = exhaust::check(&rows, t, &ctx);
            let missing: Vec<String> = r.missing.iter().map(|w| self.witness(w, t)).collect();
            (r.unreachable, missing)
        };
        for i in unreachable {
            if i < spans.len() {
                self.push(
                    Diagnostic::warning("W0801", spans[i], "unreachable match arm")
                        .with_help("the arms before it match every value this one matches"),
                );
            }
        }
        if missing.is_empty() {
            return;
        }
        let list = match missing.len() {
            1 => format!("`{}` is", missing[0]),
            n => {
                let quoted: Vec<String> = missing.iter().map(|m| format!("`{}`", m)).collect();
                format!("{} and {} are", quoted[..n - 1].join(", "), quoted[n - 1])
            }
        };
        if what == "match" {
            self.push(
                Diagnostic::error("E0801", at, format!("non-exhaustive match: {} not covered", list))
                    .with_help("add arms for them, or a `_ => ...` arm for every other value"),
            );
        } else {
            self.push(
                Diagnostic::error(
                    "E0802",
                    at,
                    format!("refutable pattern in a binding: {} not covered", list),
                )
                .with_help("add `else { ... }` that leaves the block (`const ... else`), or use `match`"),
            );
        }
    }

    /// A value that no arm matches, as source text.
    pub(super) fn witness(&self, w: &exhaust::DPat, t: Ty) -> String {
        use exhaust::{Ctor, DPat};
        let DPat::Ctor(c, args) = w else { return "_".into() };
        let t = self.resolve(t);
        let list = |me: &Self, tys: &[Ty]| -> Vec<String> {
            args.iter().zip(tys).map(|(a, &ft)| me.witness(a, ft)).collect()
        };
        match (c, t) {
            (Ctor::Variant(v), Ty::Enum(e)) => {
                let name = self.variant_name(e, *v);
                let tys: Vec<Ty> = self.variant_fields(e, *v).into_iter().map(|(_, t)| t).collect();
                if tys.is_empty() {
                    name
                } else {
                    format!("{}({})", name, list(self, &tys).join(", "))
                }
            }
            (Ctor::Bool(b), _) => b.to_string(),
            (Ctor::Range(a, b), _) => {
                let it = match t {
                    Ty::Int(it) => it,
                    _ => IntTy::I64,
                };
                // Witnesses are written as patterns: bounds are literals.
                let show = |v: i128| v.to_string();
                if *a == it.min() && *b == it.max() {
                    "_".into()
                } else if a == b {
                    show(*a)
                } else if *b == it.max() {
                    format!("{}..", show(*a))
                } else {
                    format!("{}..={}", show(*a), show(*b))
                }
            }
            (Ctor::Single, Ty::Tuple(id)) => {
                format!("({})", list(self, &self.g.tuples[id as usize]).join(", "))
            }
            (Ctor::Single, Ty::Struct(sid)) => {
                let info = &self.g.structs[sid as usize];
                let tys: Vec<Ty> = info.fields.iter().map(|f| f.ty).collect();
                let parts = list(self, &tys);
                match info.decl.kind {
                    ast::StructKind::Unit => info.decl.name.name.clone(),
                    ast::StructKind::Tuple(_) => format!("{}({})", info.decl.name.name, parts.join(", ")),
                    ast::StructKind::Named(_) => {
                        let named: Vec<String> = parts
                            .iter()
                            .zip(&info.fields)
                            .filter(|(p, _)| *p != "_")
                            .map(|(p, f)| format!("{}: {}", f.name, p))
                            .collect();
                        if named.is_empty() {
                            format!("{} {{ .. }}", info.decl.name.name)
                        } else {
                            format!("{} {{ {}, .. }}", info.decl.name.name, named.join(", "))
                        }
                    }
                }
            }
            // A borrow is matched by the pattern for what it points to.
            (Ctor::Single, Ty::Ref(r)) => self.witness(&args[0], self.g.refs[r as usize].0),
            (Ctor::Single, _) => "()".into(),
            (Ctor::Str(s), _) => format!("{:?}", s),
            _ => "_".into(),
        }
    }

    #[allow(clippy::excessive_nesting)] // size debt: split this function
    pub(super) fn match_expr(
        &mut self,
        scrut: &ast::Expr,
        arms: &[ast::MatchArm],
        hint: Option<Ty>,
        span: Span,
    ) -> ir::Expr {
        let loc = self.loc(span);
        let s = self.expr(scrut);
        let (s, held) = self.match_through_ref(s, scrut.span);
        let st = s.ty;
        let mut out = Vec::new();
        let mut ty: Option<Ty> = None;
        let mut pat_errors = false;
        for arm in arms {
            self.scopes.push(Vec::new());
            let before = self.g.diags.error_count();
            let pat = self.pat(&arm.pat, st, LocalKind::Const, &mut Vec::new(), None);
            pat_errors |= self.g.diags.error_count() != before;
            let guard = arm.guard.as_ref().map(|g| self.cond(g));
            let body = self.expr_hint(&arm.body, ty.or(hint));
            self.scopes.pop();
            if self.resolve(body.ty) != Ty::Never {
                match ty {
                    None => ty = Some(body.ty),
                    Some(t) => {
                        if !self.unify(body.ty, t) {
                            let msg = format!(
                                "`match` arms have different types: `{}` and `{}`",
                                self.show(t),
                                self.show(body.ty)
                            );
                            self.err("E0401", arm.body.span, msg);
                        }
                    }
                }
            }
            out.push(ir::Arm { pat, guard, body });
        }
        let rows: Vec<(ir::Pat, bool)> = out.iter().map(|a| (a.pat.clone(), a.guard.is_some())).collect();
        let spans: Vec<Span> = arms.iter().map(|a| a.pat.span()).collect();
        if !pat_errors {
            self.check_arms(&rows, &spans, st, scrut.span, "match");
        }
        let ty = ty.unwrap_or(Ty::Never);
        let m = ir::Expr {
            kind: ir::ExprKind::Match { scrutinee: Box::new(s), arms: out, moves: false },
            ty,
            loc,
        };
        Self::after_held(held, m)
    }

    /// `{ const (recv) = held; e }`, or `e`.
    pub(super) fn after_held(held: Option<ir::Stmt>, e: ir::Expr) -> ir::Expr {
        match held {
            Some(stmt) => {
                let (ty, loc) = (e.ty, e.loc);
                ir::Expr {
                    kind: ir::ExprKind::Block(ir::Block { stmts: vec![stmt], tail: Some(Box::new(e)), ty }),
                    ty,
                    loc,
                }
            }
            None => e,
        }
    }

    /// A borrowed scrutinee is matched as the value it borrows; the
    /// pattern's bindings borrow from it ([pat.forms]).
    pub(super) fn match_through_ref(&mut self, v: ir::Expr, span: Span) -> (ir::Expr, Option<ir::Stmt>) {
        if !matches!(self.resolve(v.ty), Ty::Ref(_)) {
            return (v, None);
        }
        // A borrow that is not in a variable is held in a hidden one, so
        // the match reads through it instead of consuming a copy.
        let (mut v, held) = if matches!(v.kind, ir::ExprKind::Local(_)) {
            (v, None)
        } else {
            let (ty, loc) = (v.ty, v.loc);
            let (tmp, stmt) = self.hold(v, span);
            (ir::Expr { kind: ir::ExprKind::Local(tmp), ty, loc }, Some(stmt))
        };
        while matches!(self.resolve(v.ty), Ty::Ref(_)) {
            v = self.deref_value(v);
        }
        (v, held)
    }

    /// `expr is pattern` ([expr.is]). In a condition (`if`, `while`, and the
    /// operands of `&&` there) the bindings stay in scope for the rest of
    /// the condition and the guarded block; elsewhere they bind nothing
    /// usable.
    pub(super) fn is_expr(&mut self, e: &ast::Expr, p: &ast::Pat, in_cond: bool, span: Span) -> ir::Expr {
        let loc = self.loc(span);
        let v = self.expr(e);
        // In a condition the bindings outlive the `is`, so a borrowed
        // temporary cannot be held in a block around it.
        let (v, held) = if in_cond && !matches!(v.kind, ir::ExprKind::Local(_)) {
            (v, None)
        } else {
            self.match_through_ref(v, e.span)
        };
        if !in_cond {
            self.scopes.push(Vec::new());
        }
        let pat = self.pat(p, v.ty, LocalKind::Const, &mut Vec::new(), None);
        if !in_cond {
            self.pop_cond_scope();
        }
        Self::after_held(
            held,
            ir::Expr { kind: ir::ExprKind::Is(Box::new(v), pat, false), ty: Ty::Bool, loc },
        )
    }

    /// A binding statement with a pattern other than a single name:
    /// destructuring, or `const pattern = value else { ... }`
    /// ([stmt.bind]).
    pub(super) fn pattern_binding(
        &mut self,
        pat: &ast::Pat,
        init: ir::Expr,
        kind: LocalKind,
        else_: Option<&ast::Block>,
        out: &mut Vec<ir::Stmt>,
    ) {
        let loc = init.loc;
        let ty = init.ty;
        // The `else` block is checked before the pattern declares its
        // names: they are not bound there.
        let else_b = else_.map(|b| {
            let blk = self.block(b);
            if self.resolve(blk.ty) != Ty::Never {
                let end = Span::new(b.span.end.saturating_sub(1), b.span.end);
                self.push(
                    Diagnostic::error(
                        "E0520",
                        end,
                        "the `else` block of `const ... else` must not finish normally",
                    )
                    .with_help("end it with `return`, `break`, `continue` or a panic"),
                );
            }
            blk
        });
        let errors = self.g.diags.error_count();
        let p = self.pat(pat, ty, kind, &mut Vec::new(), None);
        // A pattern with errors would give misleading witnesses.
        if else_b.is_none() && self.g.diags.error_count() == errors {
            self.check_arms(&[(p.clone(), false)], &[], ty, pat.span(), "binding");
        }
        let is = ir::Expr { kind: ir::ExprKind::Is(Box::new(init), p, true), ty: Ty::Bool, loc };
        match else_b {
            None => out.push(ir::Stmt::Expr(is)),
            Some(b) => {
                let not = ir::Expr { kind: ir::ExprKind::Unary(UnOp::Not, Box::new(is)), ty: Ty::Bool, loc };
                let e = ir::Expr { kind: ir::ExprKind::If(Box::new(not), b, None), ty: Ty::Unit, loc };
                out.push(ir::Stmt::Expr(e));
            }
        }
    }
}
