//! Enum variants, the prelude variants and their constructors ([items.enum]).

use super::*;

impl<'g, 'a> FnChecker<'g, 'a> {
    // ---------------------------------------------------------------- enums

    /// The prelude variants `Some`, `None`, `Ok` and `Err` named without a
    /// type, unless a local or an item of the module shadows them.
    pub(super) fn prelude_variant(&self, name: &str) -> Option<(ir::Generic, u32)> {
        if self.lookup(name).is_some() || self.g.items.contains_key(name) {
            return None;
        }
        [ir::Generic::Option, ir::Generic::Result].into_iter().find_map(|g| {
            let d = self.g.builtin_enum_decl(g)?;
            d.variants.iter().position(|v| v.name.name == name).map(|i| (g, i as u32))
        })
    }

    /// The instance of `Option`/`Result` named by the expected type, or a
    /// new one with unknown type arguments.
    pub(super) fn generic_instance(&mut self, g: ir::Generic, hint: Option<Ty>) -> u32 {
        if let Some(h) = hint {
            if let Ty::Enum(e) = self.resolve(h) {
                if matches!(&self.g.enums[e as usize].generic, Some((x, _)) if *x == g) {
                    return e;
                }
            }
        }
        let n = match g {
            ir::Generic::Option => 1,
            ir::Generic::Result | ir::Generic::User(_) => 2,
        };
        let args = (0..n).map(|_| self.fresh(Class::Any)).collect();
        let Ty::Enum(e) = self.g.instance(g, args) else { unreachable!() };
        e
    }

    /// The `Option`/`Result` instance `t` is, if it is one.
    pub(super) fn generic_of(&self, t: Ty) -> Option<(u32, ir::Generic, Vec<Ty>)> {
        match self.resolve(t) {
            Ty::Enum(e) => match self.g.enums[e as usize].generic.clone() {
                Some((g @ (ir::Generic::Option | ir::Generic::Result), args)) => Some((e, g, args)),
                _ => None,
            },
            _ => None,
        }
    }

    pub(super) fn variant_index(&self, eid: u32, name: &str) -> Option<u32> {
        self.g.enums[eid as usize].variants.iter().position(|v| v.name == name).map(|i| i as u32)
    }

    /// `Color.Red`, or `Some` for the prelude enums.
    pub(super) fn variant_name(&self, eid: u32, v: u32) -> String {
        let e = &self.g.enums[eid as usize];
        let vn = &e.variants[v as usize].name;
        if e.generic.is_some() {
            vn.clone()
        } else {
            format!("{}.{}", e.name, vn)
        }
    }

    pub(super) fn variant_fields(&self, eid: u32, v: u32) -> Vec<(Option<String>, Ty)> {
        self.g.enums[eid as usize].variants[v as usize]
            .fields
            .iter()
            .map(|f| (f.name.clone(), f.ty))
            .collect()
    }

    pub(super) fn skip_args(&mut self, args: Option<&[ast::Arg]>) {
        for a in args.unwrap_or(&[]) {
            self.expr(&a.value);
        }
    }

    /// A value of variant `v` of enum `eid`; `args` is None when the variant
    /// is named without a call (`Color.Red`). Payload fields are given in
    /// order, or all by name ([items.enum]).
    pub(super) fn variant_value(
        &mut self,
        eid: u32,
        v: u32,
        args: Option<&[ast::Arg]>,
        span: Span,
    ) -> ir::Expr {
        let loc = self.loc(span);
        let vname = self.variant_name(eid, v);
        let fields = self.variant_fields(eid, v);
        let ty = Ty::Enum(eid);
        let Some(args) = args else {
            if fields.is_empty() {
                return ir::Expr { kind: ir::ExprKind::Variant(eid, v, Vec::new()), ty, loc };
            }
            self.push(
                Diagnostic::error(
                    "E0200",
                    span,
                    format!("using the constructor `{}` as a value is not yet supported by stage0", vname),
                )
                .with_help(format!("give its fields: `{}(...)`", vname)),
            );
            return error_expr(loc);
        };
        if fields.is_empty() {
            self.skip_args(Some(args));
            self.push(
                Diagnostic::error("E0402", span, format!("`{}` has no fields", vname))
                    .with_help(format!("write `{}` without parentheses", vname)),
            );
            return error_expr(loc);
        }
        if args.len() != fields.len() {
            self.skip_args(Some(args));
            let s = if fields.len() == 1 { "" } else { "s" };
            let w = if args.len() == 1 { "was" } else { "were" };
            let msg = format!("`{}` has {} field{} but {} {} given", vname, fields.len(), s, args.len(), w);
            self.err("E0402", span, msg);
            return error_expr(loc);
        }
        let Some(out) = self.variant_args(&vname, &fields, args) else { return error_expr(loc) };
        ir::Expr { kind: ir::ExprKind::Variant(eid, v, out), ty, loc }
    }

    /// The payload of a variant: every argument positional or every one
    /// labeled (E0430), each field once (E0412), by value (E0504), and of
    /// the field's type. None if an error was reported.
    fn variant_args(
        &mut self,
        vname: &str,
        fields: &[(Option<String>, Ty)],
        args: &[ast::Arg],
    ) -> Option<Vec<(u32, ir::Expr)>> {
        let labeled = args.iter().any(|a| a.label.is_some());
        let mut out: Vec<(u32, ir::Expr)> = Vec::new();
        let mut ok = true;
        for (k, a) in args.iter().enumerate() {
            let Some(idx) = self.variant_arg_index(vname, fields, a, k, labeled, &out) else {
                self.expr(&a.value);
                ok = false;
                continue;
            };
            if a.mode == ParamMode::Mut {
                self.err(
                    "E0504",
                    a.value.span,
                    "unexpected `mut` marker: constructors take their fields by value",
                );
                ok = false;
            }
            let fty = fields[idx].1;
            let val = self.expr_hint(&a.value, Some(fty));
            let (val, good) = self.coerce_expr(val, fty, a.value.span, "expected");
            ok &= good;
            out.push((idx as u32, val));
        }
        ok.then_some(out)
    }

    /// The field argument `k` gives: its position, or the field its label
    /// names. Reports (and returns None) a missing label when others are
    /// labeled, an unknown label, or a field given twice.
    fn variant_arg_index(
        &mut self,
        vname: &str,
        fields: &[(Option<String>, Ty)],
        a: &ast::Arg,
        k: usize,
        labeled: bool,
        done: &[(u32, ir::Expr)],
    ) -> Option<usize> {
        let idx = match &a.label {
            None if labeled => {
                self.err("E0430", a.value.span, "label every field of the variant, or none");
                return None;
            }
            None => k,
            Some(l) => match fields.iter().position(|(n, _)| n.as_deref() == Some(l.name.as_str())) {
                Some(i) => i,
                None => {
                    self.err("E0430", l.span, format!("`{}` has no field named `{}`", vname, l.name));
                    return None;
                }
            },
        };
        if done.iter().any(|(j, _)| *j == idx as u32) {
            let fname = fields[idx].0.clone().unwrap_or_else(|| idx.to_string());
            self.err("E0412", a.value.span, format!("the field `{}` is given more than once", fname));
            return None;
        }
        Some(idx)
    }

    /// `.Variant` and `.Variant(args)`: the enum is the expected type.
    pub(super) fn inferred_variant(
        &mut self,
        name: &ast::Ident,
        args: Option<&[ast::Arg]>,
        hint: Option<Ty>,
        span: Span,
    ) -> ir::Expr {
        let loc = self.loc(span);
        let eid = match hint.map(|h| self.resolve(h)) {
            Some(Ty::Enum(e)) => e,
            Some(Ty::Error) => {
                self.skip_args(args);
                return error_expr(loc);
            }
            other => {
                let msg = match other {
                    Some(t) if !matches!(t, Ty::Infer(_)) => {
                        format!(
                            "`.{}` needs an enum here, but the expected type is `{}`",
                            name.name,
                            self.show(t)
                        )
                    }
                    _ => format!("the enum of `.{}` cannot be inferred here", name.name),
                };
                self.push(
                    Diagnostic::error("E0404", span, msg)
                        .with_help(format!("name the enum: `Type.{}`", name.name)),
                );
                self.skip_args(args);
                return error_expr(loc);
            }
        };
        let Some(v) = self.variant_index(eid, &name.name) else {
            let t = self.show(Ty::Enum(eid));
            self.err("E0403", name.span, format!("`{}` has no variant `{}`", t, name.name));
            self.skip_args(args);
            return error_expr(loc);
        };
        self.variant_value(eid, v, args, span)
    }

    /// `Type.name` and `Type.name(args)` where `Type` is an enum: a variant,
    /// an associated function, or the built-in `from_tag`.
    pub(super) fn enum_path(
        &mut self,
        eid: u32,
        name: &ast::Ident,
        args: Option<&[ast::Arg]>,
        span: Span,
    ) -> ir::Expr {
        let loc = self.loc(span);
        if let Some(v) = self.variant_index(eid, &name.name) {
            return self.variant_value(eid, v, args, span);
        }
        let tname = self.show(Ty::Enum(eid));
        let tpl = self.g.nominal_template(Ty::Enum(eid));
        let method = self.g.methods(tpl).and_then(|m| m.get(&name.name)).copied();
        let has_trait_fn = method.is_none() && self.trait_method(Ty::Enum(eid), &name.name, None).is_some();
        match (method, args) {
            (Some(_), Some(args)) => return self.assoc_call(Ty::Enum(eid), name, args, span),
            (None, Some(args)) if has_trait_fn => return self.assoc_call(Ty::Enum(eid), name, args, span),
            (Some(_), None) => {
                let msg = format!(
                    "using `{}.{}` as a value is not yet supported by stage0; call it",
                    tname, name.name
                );
                self.err("E0200", name.span, msg);
                return error_expr(loc);
            }
            (None, Some(args)) if name.name == "from_tag" => return self.tag_conversion(eid, args, span),
            _ => {}
        }
        self.skip_args(args);
        self.err(
            "E0403",
            name.span,
            format!("`{}` has no variant or associated function `{}`", tname, name.name),
        );
        error_expr(loc)
    }

    /// Whether enum `eid` is C-like with an explicit tag type: it converts
    /// to its tag with `as` and back with `from_tag` ([items.enum]).
    pub(super) fn c_like(&self, eid: u32) -> bool {
        let e = &self.g.enums[eid as usize];
        e.explicit_tag && e.variants.iter().all(|v| v.fields.is_empty())
    }

    pub(super) fn tag_conversion(&mut self, eid: u32, args: &[ast::Arg], span: Span) -> ir::Expr {
        let loc = self.loc(span);
        let tname = self.show(Ty::Enum(eid));
        if !self.c_like(eid) {
            self.skip_args(Some(args));
            self.push(
                Diagnostic::error(
                    "E0403",
                    span,
                    format!("`{}` has no associated function `from_tag`", tname),
                )
                .with_help(
                    "`from_tag` exists for enums with a tag type and no payloads: `enum E: u8 { ... }`",
                ),
            );
            return error_expr(loc);
        }
        if args.len() != 1 {
            self.skip_args(Some(args));
            self.err(
                "E0402",
                span,
                format!("`{}.from_tag` takes 1 argument but {} were given", tname, args.len()),
            );
            return error_expr(loc);
        }
        let tag_ty = Ty::Int(self.g.enums[eid as usize].tag_ty);
        let x = self.expr_hint(&args[0].value, Some(tag_ty));
        if !self.coerce(x.ty, tag_ty, args[0].value.span, "expected") {
            return error_expr(loc);
        }
        let ty = self.g.instance(ir::Generic::Option, vec![Ty::Enum(eid)]);
        ir::Expr { kind: ir::ExprKind::FromTag(eid, Box::new(x)), ty, loc }
    }
}
