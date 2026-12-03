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

    /// The field a field pattern names: by name, or the next positional
    /// one (E0403, E0402 if there is none).
    fn field_pat_index(
        &mut self,
        fp: &ast::FieldPat,
        decl: &[(Option<String>, Ty)],
        what: &str,
        positional: &mut usize,
    ) -> Option<usize> {
        if let Some(n) = &fp.name {
            let i = decl.iter().position(|(dn, _)| dn.as_deref() == Some(n.name.as_str()));
            if i.is_none() {
                self.err("E0403", n.span, format!("`{}` has no field `{}`", what, n.name));
            }
            return i;
        }
        *positional += 1;
        if *positional > decl.len() {
            let s = if decl.len() == 1 { "" } else { "s" };
            let msg = format!("`{}` has {} field{}, but the pattern has more", what, decl.len(), s);
            self.err("E0402", fp.pat.span(), msg);
            return None;
        }
        Some(*positional - 1)
    }

    /// Field patterns of a variant or struct pattern against the declared
    /// fields (`(name, type)`). Fields not mentioned need `..` (E0813).
    #[allow(clippy::too_many_arguments)]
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
            let Some(idx) = self.field_pat_index(fp, decl, what, &mut positional) else { continue };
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

    /// The pattern `p` against a value of type `t` ([pat.forms]).
    fn pat_form(
        &mut self,
        p: &ast::Pat,
        t: Ty,
        kind: LocalKind,
        b: &mut Binds,
        or: Option<&Binds>,
    ) -> ir::Pat {
        match p {
            ast::Pat::Bind { .. } => self.bind_pat(p, t, kind, b, or),
            ast::Pat::Lit(..) => self.lit_pat(p, t),
            ast::Pat::Range { .. } => self.range_pat(p, t),
            ast::Pat::Tuple(..) | ast::Pat::Or(..) => self.tuple_or_pat(p, t, kind, b, or),
            ast::Pat::Struct { .. } => self.struct_pat(p, t, kind, b, or),
            ast::Pat::Wild(_) => ir::Pat::Wild,
            ast::Pat::Unit(span) => {
                if !self.unify(t, Ty::Unit) {
                    self.pat_mismatch(*span, "`()`", t);
                }
                ir::Pat::Wild
            }
            ast::Pat::Variant { path, dot, name, fields, rest, span } => {
                self.variant_pat(path, *dot, name, fields.as_deref(), *rest, *span, t, kind, b, or)
            }
        }
    }

    /// A name: a constant or unit variant it names, or a binding.
    fn bind_pat(
        &mut self,
        p: &ast::Pat,
        t: Ty,
        kind: LocalKind,
        b: &mut Binds,
        or: Option<&Binds>,
    ) -> ir::Pat {
        match p {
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
            _ => unreachable!("`pat_form` sends only its own kinds to `bind_pat`"),
        }
    }

    /// A literal, compared for equality.
    fn lit_pat(&mut self, p: &ast::Pat, t: Ty) -> ir::Pat {
        match p {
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
            _ => unreachable!("`pat_form` sends only its own kinds to `lit_pat`"),
        }
    }

    /// One end of a range pattern: an integer or char literal of type `t`
    /// (E0811 for floats, E0401 otherwise); None if it is not one.
    fn range_end(&mut self, e: &ast::Expr, t: Ty) -> Option<i128> {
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
                    return None;
                }
                self.pat_int_fits(i, t, e.span);
                Some(i)
            }
            ir::ExprKind::Float(_) | ir::ExprKind::FloatLit(_) => {
                self.err("E0811", e.span, "float ranges cannot be used as patterns; use a guard");
                None
            }
            _ => {
                self.err("E0401", e.span, "range patterns need integer bounds");
                None
            }
        }
    }

    /// E0810 for each name the first alternative binds and `alt` does not.
    fn same_binds(&mut self, first: &Binds, alt_binds: &Binds, span: Span) {
        for (n, _, _) in first {
            if !alt_binds.iter().any(|(m, _, _)| m == n) {
                let msg = format!("`{}` is bound in the first alternative but not in this one", n);
                self.push(
                    Diagnostic::error("E0810", span, msg)
                        .with_help("every alternative of `|` must bind the same names"),
                );
            }
        }
    }

    /// A range of integers or chars.
    fn range_pat(&mut self, p: &ast::Pat, t: Ty) -> ir::Pat {
        match p {
            ast::Pat::Range { lo, hi, inclusive, span } => {
                let mut ends = Vec::new();
                for e in std::iter::once(lo).chain(hi.as_ref()) {
                    let Some(i) = self.range_end(e, t) else { return ir::Pat::Wild };
                    ends.push(i);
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
            _ => unreachable!("`pat_form` sends only its own kinds to `range_pat`"),
        }
    }

    /// Tuple patterns and alternatives (which bind the same names).
    fn tuple_or_pat(
        &mut self,
        p: &ast::Pat,
        t: Ty,
        kind: LocalKind,
        b: &mut Binds,
        or: Option<&Binds>,
    ) -> ir::Pat {
        match p {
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
                    self.same_binds(&first, &bs, alt.span());
                }
                ir::Pat::Or(out)
            }
            _ => unreachable!("`pat_form` sends only its own kinds to `tuple_or_pat`"),
        }
    }

    /// A struct pattern, by field name.
    fn struct_pat(
        &mut self,
        p: &ast::Pat,
        t: Ty,
        kind: LocalKind,
        b: &mut Binds,
        or: Option<&Binds>,
    ) -> ir::Pat {
        match p {
            ast::Pat::Struct { path, fields, rest, span } => {
                let sid = match path.as_slice() {
                    [id] if id.name == "Self" => match self.self_ty {
                        Some(Ty::Struct(s)) => Some(s),
                        _ => None,
                    },
                    [id] => match self.g.items.get(&id.name).copied() {
                        Some(Item::Struct(s)) => Some(s),
                        Some(Item::Alias(i)) => self.g.alias_struct(i, id.span),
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
                for name in fields.iter().filter_map(|fp| fp.name.as_ref()) {
                    if let Some(i) = decl.iter().position(|(n, _)| n.as_deref() == Some(name.name.as_str())) {
                        self.check_struct_field(sid, i, name);
                    }
                }
                let fs = self.field_pats(&tname, &decl, fields, *rest, *span, kind, b, or);
                ir::Pat::Struct(sid, fs)
            }
            _ => unreachable!("`pat_form` sends only its own kinds to `struct_pat`"),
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
            self.dot_pat_enum(t, name, span)
        } else if path.is_empty() {
            // `Meters(m)`: a tuple struct; `Some(x)`: a prelude variant.
            if let Some(Item::Struct(sid)) = self.g.items.get(&name.name).copied() {
                return self.tuple_struct_pat(sid, fields, rest, span, t, kind, b, or);
            }
            self.prelude_pat_enum(t, name, span)
        } else {
            self.named_pat_enum(path)
        };
        let Some(eid) = eid else { return ir::Pat::Wild };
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

    /// The enum of `.Name`: the expected type's (E0404 if it is not an
    /// enum or not known). None if reported or already an error.
    fn dot_pat_enum(&mut self, t: Ty, name: &ast::Ident, span: Span) -> Option<u32> {
        match self.resolve(t) {
            Ty::Enum(e) => Some(e),
            Ty::Error => None,
            other => {
                let msg = if matches!(other, Ty::Infer(_)) {
                    format!("the enum of `.{}` cannot be inferred here", name.name)
                } else {
                    format!("`.{}` matches an enum, but the value has type `{}`", name.name, self.show(other))
                };
                self.push(
                    Diagnostic::error("E0404", span, msg)
                        .with_help(format!("name the enum: `Type.{}`", name.name)),
                );
                None
            }
        }
    }

    /// The `Option`/`Result` instance of `Some(x)`, `None`, `Ok(x)` or
    /// `Err(e)` written without the enum (E0305 for an unknown name).
    fn prelude_pat_enum(&mut self, t: Ty, name: &ast::Ident, span: Span) -> Option<u32> {
        match self.prelude_variant(&name.name) {
            Some(_) if self.resolve(t) == Ty::Error => None,
            Some((g, _)) => {
                let e = self.generic_instance(g, Some(t));
                if !self.unify(t, Ty::Enum(e)) {
                    let what = format!("`{}`", self.g.generic_name(g));
                    self.pat_mismatch(span, &what, t);
                    return None;
                }
                Some(e)
            }
            None => {
                self.err("E0305", name.span, format!("unknown variant or tuple struct `{}`", name.name));
                None
            }
        }
    }

    /// The enum of `Type.Name` or `Self.Name` (E0305 if unknown).
    fn named_pat_enum(&mut self, path: &[ast::Ident]) -> Option<u32> {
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
        let Some(e) = found else {
            let names: Vec<&str> = path.iter().map(|i| i.name.as_str()).collect();
            self.err("E0305", path[0].span, format!("unknown enum `{}`", names.join(".")));
            return None;
        };
        match self.fresh_nominal(Ty::Enum(e)) {
            Ty::Enum(x) => Some(x),
            _ => unreachable!(),
        }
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
}
