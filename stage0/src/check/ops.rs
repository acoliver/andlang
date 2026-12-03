//! Fields, struct literals, loops, literals, operators, casts and `if` ([expr.method], [expr.op], [types.conv]).

use super::*;

/// How `literal_cast` resolves an unsuffixed literal operand.
enum LitCast {
    /// The literal takes the target type.
    Retyped,
    /// An integer literal exactly representable in the target float type.
    AsFloat(f64),
    /// The literal has its default type; convert it like any value.
    Convert,
}

impl<'g, 'a> FnChecker<'g, 'a> {
    /// Looks up a named field of a struct type; E0403 if there is none.
    pub(super) fn field_index(&mut self, t: Ty, name: &ast::Ident) -> Option<(u32, Ty)> {
        match self.resolve(t) {
            Ty::Error => None,
            Ty::Struct(sid) => {
                let info = &self.g.structs[sid as usize];
                if let Some(i) = info.fields.iter().position(|f| f.name == name.name) {
                    if matches!(info.decl.kind, ast::StructKind::Named(_)) {
                        let ty = info.fields[i].ty;
                        self.check_struct_field(sid, i, name)?;
                        return Some((i as u32, ty));
                    }
                }
                let tname = info.decl.name.name.clone();
                let mut d = Diagnostic::error(
                    "E0403",
                    name.span,
                    format!("`{}` has no field `{}`", tname, name.name),
                );
                if info.methods.contains_key(&name.name) {
                    d = d.with_help(format!("`{}` is a method; call it: `.{}(...)`", name.name, name.name));
                } else if let Some(s) = info
                    .fields
                    .iter()
                    .map(|f| f.name.clone())
                    .filter(|f| edit_distance(f, &name.name) <= 2)
                    .min_by_key(|f| edit_distance(f, &name.name))
                {
                    d = d.with_help(format!("a similar field exists: `{}`", s));
                }
                self.push(d);
                None
            }
            Ty::Infer(_) if self.class_of(t) == Some(Class::Any) => {
                self.err("E0404", name.span, "the type of this value must be known to access a field");
                None
            }
            other => {
                let msg = format!("the type `{}` has no field `{}`", self.show(other), name.name);
                self.err("E0403", name.span, msg);
                None
            }
        }
    }

    /// Why a named field of `sid` is not accessible here, if it is not ([items.vis]).
    fn field_denial(&self, sid: u32, i: usize) -> Option<&'static str> {
        let info = &self.g.structs[sid as usize];
        let ast::StructKind::Named(fields) = &info.decl.kind else { return None };
        self.denial(info.decl.name.span, fields[i].vis)
    }

    /// Why a member declared at `declaration` with `vis` is not accessible
    /// from the current module, if it is not ([items.vis]).
    fn denial(&self, declaration: Span, vis: ast::Visibility) -> Option<&'static str> {
        let owner = self.g.source_views[&declaration.source];
        if owner == self.g.view {
            return None;
        }
        crate::resolve::visibility_denial(vis, &self.g.module_id_at(owner), &self.g.module_id())
    }

    /// E0306 unless method or associated function `f` is accessible here.
    pub(super) fn check_method_access(&mut self, f: usize, name: &ast::Ident) -> Option<()> {
        let decl = self.g.fns[f].decl;
        if let Some(reason) = self.denial(decl.name.span, decl.vis) {
            self.err("E0306", name.span, format!("method `{}` is {reason}", name.name));
            return None;
        }
        Some(())
    }

    /// E0306 unless the named field is accessible from the current module.
    pub(super) fn check_struct_field(&mut self, sid: u32, i: usize, name: &ast::Ident) -> Option<()> {
        if let Some(reason) = self.field_denial(sid, i) {
            self.err("E0306", name.span, format!("field `{}` is {reason}", name.name));
            return None;
        }
        Some(())
    }

    /// A literal cannot fill inaccessible fields implicitly, from a default
    /// or `..base` ([items.vis]). False if an error was reported.
    fn omitted_fields_accessible(&mut self, sid: u32, given: &[(u32, ir::Expr)], path: Span) -> bool {
        let n = self.g.structs[sid as usize].fields.len();
        let hidden: Vec<String> = (0..n)
            .filter(|&i| !given.iter().any(|(j, _)| *j as usize == i) && self.field_denial(sid, i).is_some())
            .map(|i| format!("`{}`", self.g.structs[sid as usize].fields[i].name))
            .collect();
        if hidden.is_empty() {
            return true;
        }
        let tname = &self.g.structs[sid as usize].decl.name.name;
        let (what, verb) = if hidden.len() == 1 { ("field", "is") } else { ("fields", "are") };
        let msg = format!(
            "`{tname}` cannot be constructed here: {what} {} {verb} not accessible",
            hidden.join(", ")
        );
        self.err("E0306", path, msg);
        false
    }

    /// `t.0`: a tuple element or a tuple struct field.
    pub(super) fn tuple_field(&mut self, t: Ty, index: u32, span: Span) -> Option<Ty> {
        let (elems, what) = match self.resolve(t) {
            Ty::Error => return None,
            Ty::Tuple(id) => (self.g.tuples[id as usize].clone(), self.show(t)),
            Ty::Struct(sid)
                if matches!(self.g.structs[sid as usize].decl.kind, ast::StructKind::Tuple(_)) =>
            {
                let info = &self.g.structs[sid as usize];
                (info.fields.iter().map(|f| f.ty).collect(), info.decl.name.name.clone())
            }
            other => {
                let msg = format!("the type `{}` has no field `{}`", self.show(other), index);
                self.err("E0403", span, msg);
                return None;
            }
        };
        match elems.get(index as usize) {
            Some(&ty) => Some(ty),
            None => {
                let s = if elems.len() == 1 { "" } else { "s" };
                let msg = format!("`{}` has {} field{}; there is no field `{}`", what, elems.len(), s, index);
                self.err("E0403", span, msg);
                None
            }
        }
    }

    /// `Name { field: value, shorthand, ..base }` ([items.struct]).
    pub(super) fn struct_lit(
        &mut self,
        path: &[ast::Ident],
        fields: &[ast::FieldInit],
        base: Option<&ast::Expr>,
        span: Span,
    ) -> ir::Expr {
        let loc = self.loc(span);
        let Some((sid, tname)) = self.struct_lit_target(path, fields) else {
            return error_expr(loc);
        };
        let decl_fields: Vec<(String, Ty)> =
            self.g.structs[sid as usize].fields.iter().map(|f| (f.name.clone(), f.ty)).collect();
        let mut out: Vec<(u32, ir::Expr)> = Vec::new();
        let mut ok = self.explicit_fields(sid, &tname, &decl_fields, fields, &mut out);
        ok &= self.omitted_fields_accessible(sid, &out, path[0].span);
        let mut stmts = Vec::new();
        let base_expr = base.map(|b| {
            let v = self.expr(b);
            self.coerce(v.ty, Ty::Struct(sid), b.span, "the base of the struct literal must be");
            v
        });
        let base_src = match base_expr {
            Some(b) if ir::place_of(&b).is_some() => Some(b),
            Some(b) => Some(self.hold_base(b, &mut out, &mut stmts)),
            None => None,
        };
        ok &= self.remaining_fields(sid, base_src.as_ref(), path[0].span, loc, &mut out);
        if !ok {
            return error_expr(loc);
        }
        let ty = Ty::Struct(sid);
        let lit = ir::Expr { kind: ir::ExprKind::Struct(sid, out), ty, loc };
        if stmts.is_empty() {
            lit
        } else {
            ir::Expr {
                kind: ir::ExprKind::Block(ir::Block { stmts, tail: Some(Box::new(lit)), ty }),
                ty,
                loc,
            }
        }
    }

    /// The struct a literal names (E0305), which must have named fields
    /// (E0403); with its name. None if an error was reported.
    fn struct_lit_target(&mut self, path: &[ast::Ident], fields: &[ast::FieldInit]) -> Option<(u32, String)> {
        let sid = match path {
            [id] if id.name == "Self" && matches!(self.self_ty, Some(Ty::Struct(_))) => {
                let Some(Ty::Struct(s)) = self.self_ty else { unreachable!() };
                Some(s)
            }
            [id] => match self.g.items.get(&id.name).copied() {
                Some(Item::Struct(s)) => Some(s),
                Some(Item::Alias(i)) => self.g.alias_struct(i, id.span),
                _ => None,
            },
            _ => None,
        };
        let Some(sid) = sid else {
            let names: Vec<&str> = path.iter().map(|i| i.name.as_str()).collect();
            let pspan = path[0].span.to(path.last().unwrap().span);
            self.err("E0305", pspan, format!("unknown struct `{}`", names.join(".")));
            for f in fields {
                if let Some(v) = &f.value {
                    self.expr(v);
                }
            }
            return None;
        };
        let Ty::Struct(sid) = self.fresh_nominal(Ty::Struct(sid)) else { unreachable!() };
        let (tname, is_named) = {
            let info = &self.g.structs[sid as usize];
            (info.decl.name.name.clone(), !matches!(info.decl.kind, ast::StructKind::Tuple(_)))
        };
        if !is_named {
            self.push(
                Diagnostic::error("E0403", path[0].span, format!("`{}` is a tuple struct", tname))
                    .with_help(format!("construct it by calling it: `{}(...)`", tname)),
            );
            return None;
        }
        Some((sid, tname))
    }

    /// The fields given explicitly, into `out` (E0403 for an unknown field,
    /// E0412 for a repeated one). False if an error was reported.
    fn explicit_fields(
        &mut self,
        sid: u32,
        tname: &str,
        decl_fields: &[(String, Ty)],
        fields: &[ast::FieldInit],
        out: &mut Vec<(u32, ir::Expr)>,
    ) -> bool {
        let mut ok = true;
        for f in fields {
            let fty = decl_fields.iter().find(|(n, _)| *n == f.name.name).map(|x| x.1);
            let value = match &f.value {
                Some(v) => self.expr_hint(v, fty),
                None => {
                    let floc = self.loc(f.name.span);
                    self.name(&f.name, floc)
                }
            };
            let Some(i) = decl_fields.iter().position(|(n, _)| *n == f.name.name) else {
                self.err("E0403", f.name.span, format!("`{}` has no field `{}`", tname, f.name.name));
                ok = false;
                continue;
            };
            if out.iter().any(|(j, _)| *j == i as u32) {
                self.err(
                    "E0412",
                    f.name.span,
                    format!("the field `{}` is given more than once", f.name.name),
                );
                ok = false;
                continue;
            }
            // Keep the value so an access error does not also report the field as missing.
            if self.check_struct_field(sid, i, &f.name).is_none() {
                ok = false;
            }
            let vspan = f.value.as_ref().map(|v| v.span).unwrap_or(f.name.span);
            if !self.coerce(value.ty, decl_fields[i].1, vspan, "expected") {
                ok = false;
            }
            out.push((i as u32, value));
        }
        ok
    }

    /// A temporary `..base`: the explicit fields are evaluated first, in
    /// source order, then the base, each into a hidden local. Returns the
    /// base's local.
    fn hold_base(
        &mut self,
        b: ir::Expr,
        out: &mut Vec<(u32, ir::Expr)>,
        stmts: &mut Vec<ir::Stmt>,
    ) -> ir::Expr {
        // A temporary base: evaluate the explicit fields first
        // (source order), then the base, into hidden locals.
        let mut named = Vec::new();
        for (i, v) in out.drain(..) {
            let (vty, vloc) = (v.ty, v.loc);
            let tmp = self.declare("(field)", vloc.span, vty, LocalKind::Const);
            stmts.push(ir::Stmt::Let(tmp, Some(v)));
            named.push((i, ir::Expr { kind: ir::ExprKind::Local(tmp), ty: vty, loc: vloc }));
        }
        *out = named;
        let (bty, bloc) = (b.ty, b.loc);
        let tmp = self.declare("(base)", bloc.span, bty, LocalKind::Const);
        stmts.push(ir::Stmt::Let(tmp, Some(b)));
        ir::Expr { kind: ir::ExprKind::Local(tmp), ty: bty, loc: bloc }
    }

    /// The fields not given explicitly: from `..base`, from the field's
    /// default, or E0511. False if an error was reported.
    fn remaining_fields(
        &mut self,
        sid: u32,
        base_src: Option<&ir::Expr>,
        pspan: Span,
        loc: Loc,
        out: &mut Vec<(u32, ir::Expr)>,
    ) -> bool {
        let info = &self.g.structs[sid as usize];
        let tname = info.decl.name.name.clone();
        let decl_fields: Vec<(String, Ty)> = info.fields.iter().map(|f| (f.name.clone(), f.ty)).collect();
        let mut ok = true;
        let mut missing = Vec::new();
        for (i, (fname, fty)) in decl_fields.iter().enumerate() {
            if out.iter().any(|(j, _)| *j == i as u32) {
                continue;
            }
            if let Some(b) = base_src {
                let field = ir::Expr {
                    kind: ir::ExprKind::Field(Box::new(clone_place_expr(b)), i as u32),
                    ty: *fty,
                    loc: b.loc,
                };
                out.push((i as u32, field));
            } else if let Some((t, v)) = self.g.field_default(sid, i) {
                let d = self.value_expr(t, v, loc);
                out.push((i as u32, d));
            } else if self.g.structs[sid as usize].fields[i].default.is_none() {
                missing.push(format!("`{}`", fname));
            } else {
                ok = false; // erroneous default, already reported
            }
        }
        if !missing.is_empty() {
            let s = if missing.len() == 1 { "" } else { "s" };
            self.push(
                Diagnostic::error(
                    "E0511",
                    pspan,
                    format!("missing field{} {} in the struct literal of `{}`", s, missing.join(", "), tname),
                )
                .with_help("give every field a value, or use `..base` to take the rest from another value"),
            );
            return false;
        }
        ok
    }

    pub(super) fn enter_loop(&mut self, label: &Option<ast::Ident>, is_loop: bool) -> LoopId {
        let id = self.n_loops;
        self.n_loops += 1;
        if let Some(l) = label {
            if self.loops.iter().any(|c| c.label.as_deref() == Some(l.name.as_str())) {
                self.err(
                    "E0301",
                    l.span,
                    format!("the label `{}` is already used by an enclosing loop", l.name),
                );
            }
        }
        let break_ty = if is_loop { self.fresh(Class::Any) } else { Ty::Unit };
        self.loops.push(LoopCtx {
            label: label.as_ref().map(|l| l.name.clone()),
            id,
            is_loop,
            break_ty,
            has_break: false,
        });
        id
    }

    /// Loop bodies have type `()`; their value is discarded each iteration.
    pub(super) fn loop_body(&mut self, body: &ast::Block) -> ir::Block {
        let b = self.block(body);
        let t = self.resolve(b.ty);
        if !matches!(t, Ty::Unit | Ty::Never | Ty::Error) && !self.unify(b.ty, Ty::Unit) {
            let span = b.tail.as_ref().map(|t| t.loc.span).unwrap_or(body.span);
            let msg = format!("a loop body must have type `()`, but this one has type `{}`", self.show(b.ty));
            self.push(
                Diagnostic::error("E0401", span, msg)
                    .with_help("end the last expression with `;`, or use `break value` in a `loop`"),
            );
        }
        b
    }

    pub(super) fn jump_target(&mut self, label: Option<&ast::Ident>, span: Span, kw: &str) -> Option<usize> {
        if self.loops.is_empty() {
            if self.jump_out_of_defer(None, span, kw) {
                return None;
            }
            self.err("E0442", span, format!("`{}` outside of a loop", kw));
            return None;
        }
        let Some(l) = label else {
            let i = self.loops.len() - 1;
            if self.jump_out_of_defer(Some(i), span, kw) {
                return None;
            }
            return Some(i);
        };
        if self.lookup(&l.name).is_some() {
            self.push(
                Diagnostic::error(
                    "E0311",
                    l.span,
                    format!("`{}` names both a loop label and a variable in scope", l.name),
                )
                .with_help("rename the label or the variable"),
            );
            return None;
        }
        // The parser only treats `name` as a label if an enclosing loop has
        // that label, so this search succeeds.
        let i = self.loops.iter().rposition(|c| c.label.as_deref() == Some(l.name.as_str()))?;
        if self.jump_out_of_defer(Some(i), span, kw) {
            return None;
        }
        Some(i)
    }

    pub(super) fn condition(&mut self, cond: &ast::Expr) -> ir::Expr {
        let c = self.expr(cond);
        let ct = self.resolve(c.ty);
        if !matches!(ct, Ty::Never | Ty::Error) && !self.unify(c.ty, Ty::Bool) {
            let msg = format!("the condition must be `bool`, found `{}`", self.show(c.ty));
            self.push(
                Diagnostic::error("E0440", cond.span, msg)
                    .with_help("compare explicitly, for example `x != 0`"),
            );
        }
        c
    }

    pub(super) fn int_literal(
        &mut self,
        digits: &str,
        suffix: Option<&str>,
        negative: bool,
        span: Span,
    ) -> ir::Expr {
        let loc = self.loc(span);
        let ty = match suffix {
            Some(s) => match IntTy::from_name(s) {
                Some(t) => Ty::Int(t),
                None => {
                    self.err("E0200", span, "128-bit integers are not yet supported by stage0");
                    return error_expr(loc);
                }
            },
            None => self.fresh(Class::Int),
        };
        let Some(v) = parse_int(digits).filter(|&v| v <= u64::MAX as u128 + 1) else {
            self.err("E0105", span, "integer literal is too large for any integer type");
            return error_expr(loc);
        };
        let value = if negative { -(v as i128) } else { v as i128 };
        ir::Expr { kind: ir::ExprKind::Int(value), ty, loc }
    }

    pub(super) fn float_literal(&mut self, text: &str, suffix: Option<&str>, span: Span) -> ir::Expr {
        let loc = self.loc(span);
        match suffix {
            Some(s) => {
                let t = if s == "f32" { FloatTy::F32 } else { FloatTy::F64 };
                match parse_float(text, t) {
                    Some(v) => ir::Expr { kind: ir::ExprKind::Float(v), ty: Ty::Float(t), loc },
                    None => {
                        self.err("E0105", span, format!("the literal does not fit in `{}`", t.name()));
                        error_expr(loc)
                    }
                }
            }
            None => {
                let ty = self.fresh(Class::Float);
                ir::Expr { kind: ir::ExprKind::FloatLit(text.to_string()), ty, loc }
            }
        }
    }

    pub(super) fn unary(&mut self, op: UnOp, operand: &ast::Expr, span: Span) -> ir::Expr {
        // `-` directly applied to an integer literal is part of the literal,
        // so `-128i8` is in range ([lex.literal.int]).
        if op == UnOp::Neg {
            if let A::Int { digits, suffix } = &operand.kind {
                return self.int_literal(digits, suffix.as_deref(), true, span);
            }
        }
        let loc = self.loc(span);
        if op == UnOp::Deref {
            return self.deref_expr(operand, span);
        }
        let v = self.expr(operand);
        let ok = match op {
            UnOp::Deref => unreachable!(),
            UnOp::Not => {
                let r = self.resolve(v.ty);
                matches!(r, Ty::Never | Ty::Error) || self.unify(v.ty, Ty::Bool)
            }
            UnOp::Neg | UnOp::WrappingNeg => self.require(v.ty, Class::Num),
            UnOp::BitNot => self.require(v.ty, Class::Int),
        };
        if !ok {
            let sym = match op {
                UnOp::Neg | UnOp::WrappingNeg => "-",
                UnOp::Not => "!",
                UnOp::BitNot => "~",
                UnOp::Deref => "*",
            };
            let mut d = Diagnostic::error(
                "E0405",
                span,
                format!("the operator `{}` is not defined for `{}`", sym, self.show(v.ty)),
            );
            let t = self.resolve(v.ty);
            if op == UnOp::Not && (matches!(t, Ty::Int(_)) || self.class_of(v.ty) == Some(Class::Int)) {
                d = d.with_help("use `~` for bitwise NOT of an integer");
            } else if op == UnOp::BitNot && t == Ty::Bool {
                d = d.with_help("use `!` for logical NOT");
            }
            self.push(d);
            return error_expr(loc);
        }
        let ty = v.ty;
        let op = if op == UnOp::Neg && self.unchecked_depth > 0 { UnOp::WrappingNeg } else { op };
        ir::Expr { kind: ir::ExprKind::Unary(op, Box::new(v)), ty, loc }
    }

    /// Type rules of binary operators ([expr.op], [types.int],
    /// [types.float]). Returns the result type.
    pub(super) fn binary_types(&mut self, op: BinOp, l: Ty, r: Ty, op_span: Span) -> Ty {
        let (rl, rr) = (self.resolve(l), self.resolve(r));
        let never = |t: Ty| t == Ty::Never;
        match op {
            BinOp::And | BinOp::Or => {
                for t in [l, r] {
                    if !never(self.resolve(t)) && !self.unify(t, Ty::Bool) {
                        let msg =
                            format!("`{}` needs `bool` operands, found `{}`", op.symbol(), self.show(t));
                        self.err("E0401", op_span, msg);
                        return Ty::Error;
                    }
                }
                Ty::Bool
            }
            BinOp::Shl | BinOp::Shr => {
                if !self.require(l, Class::Int) {
                    return self.op_not_defined(op, l, op_span);
                }
                if !self.require(r, Class::Int) {
                    return self.op_not_defined(op, r, op_span);
                }
                if never(rl) || never(rr) {
                    Ty::Never
                } else {
                    l
                }
            }
            _ if op.is_comparison()
                && matches!(rl, Ty::Str | Ty::String)
                && matches!(rr, Ty::Str | Ty::String)
                && rl != rr =>
            {
                // A `String` compares with a `str` by its contents ([expr.op]).
                Ty::Bool
            }
            _ => self.same_type_operator(op, l, r, op_span),
        }
    }

    /// E0405 for `op` on `t`, pointing `bool & bool` at `&&`; returns
    /// `Error`.
    fn op_not_defined(&mut self, op: BinOp, t: Ty, op_span: Span) -> Ty {
        let mut d = Diagnostic::error(
            "E0405",
            op_span,
            format!("the operator `{}` is not defined for `{}`", op.symbol(), self.show(t)),
        );
        let rt = self.resolve(t);
        if rt == Ty::Bool && matches!(op, BinOp::BitAnd | BinOp::BitOr) {
            d = d.with_help(format!("use `{}{}` for logical operators", op.symbol(), op.symbol()));
        }
        self.push(d);
        Ty::Error
    }

    /// The operators whose operands share one type (no implicit
    /// promotion): arithmetic needs numbers, bitwise operators integers,
    /// and comparisons a primitive, string or (for `==`) pointer type.
    fn same_type_operator(&mut self, op: BinOp, l: Ty, r: Ty, op_span: Span) -> Ty {
        let (rl, rr) = (self.resolve(l), self.resolve(r));
        let never = |t: Ty| t == Ty::Never;
        // Both operands have the same type (no implicit promotion).
        let joined = if never(rl) {
            r
        } else if never(rr) || self.unify(l, r) {
            l
        } else {
            let msg = format!(
                "mismatched types: `{}` operands are `{}` and `{}`",
                op.symbol(),
                self.show(l),
                self.show(r)
            );
            self.push(
                Diagnostic::error("E0401", op_span, msg)
                    .with_help("convert one operand with `as` (lossless) or `as!` (wrapping or rounding)"),
            );
            return Ty::Error;
        };
        let t = self.resolve(joined);
        let defined = match op {
            BinOp::Add | BinOp::Sub | BinOp::Mul | BinOp::Div | BinOp::Rem => {
                self.require(joined, Class::Num)
            }
            BinOp::BitAnd | BinOp::BitOr | BinOp::BitXor => self.require(joined, Class::Int),
            _ => {
                matches!(
                    t,
                    Ty::Int(_)
                        | Ty::Float(_)
                        | Ty::Bool
                        | Ty::Str
                        | Ty::String
                        | Ty::Char
                        | Ty::Infer(_)
                        | Ty::Never
                        | Ty::Error
                ) || (matches!(t, Ty::Ptr(_)) && matches!(op, BinOp::Eq | BinOp::Ne))
            }
        };
        if !defined {
            return self.op_not_defined(op, joined, op_span);
        }
        if op.is_comparison() {
            Ty::Bool
        } else if never(rl) && never(rr) {
            Ty::Never
        } else {
            joined
        }
    }

    /// `v as T` and `v as! T` ([types.conv]).
    pub(super) fn cast(
        &mut self,
        kind: CastKind,
        inner: &ast::Expr,
        target: &ast::TypeExpr,
        span: Span,
    ) -> ir::Expr {
        let loc = self.loc(span);
        let mut v = self.expr(inner);
        let target_ty = self.g.resolve_type(target, self.self_ty);
        if matches!(self.resolve(v.ty), Ty::Ptr(_)) || matches!(target_ty, Ty::Ptr(_)) {
            return self.pointer_cast(v, target_ty, kind, span);
        }
        // A borrow converts as the value it borrows.
        while matches!(self.resolve(v.ty), Ty::Ref(_)) {
            v = self.deref_value(v);
        }
        if kind == CastKind::Checked {
            self.err("E0200", span, "`as?` is not yet supported by stage0 (it needs optional types)");
            return error_expr(loc);
        }
        let wrapping = kind == CastKind::Wrapping;
        // Unsuffixed literals take the target type directly when that loses
        // nothing ([types.conv]).
        match self.literal_cast(&v, target_ty, wrapping) {
            LitCast::Retyped => return ir::Expr { kind: v.kind, ty: target_ty, loc: v.loc },
            LitCast::AsFloat(x) => return ir::Expr { kind: ir::ExprKind::Float(x), ty: target_ty, loc },
            LitCast::Convert => {}
        }
        let src = self.resolve(v.ty);
        if let (Ty::Enum(eid), Ty::Int(t)) = (src, target_ty) {
            return self.enum_cast(v, src, eid, t, wrapping, span);
        }
        let lossless = match (src, target_ty) {
            (Ty::Error, _) | (_, Ty::Error) => return error_expr(loc),
            (Ty::Never, _) => return v,
            (s, t) if s == t => {
                v.ty = target_ty;
                return v;
            }
            (Ty::Int(s), Ty::Int(t)) => s.converts_losslessly_to(t),
            (Ty::Bool, Ty::Int(_)) => true,
            // A char is a scalar value, at most 0x10FFFF ([types.char]).
            (Ty::Char, Ty::Int(t)) => IntTy::U32.converts_losslessly_to(t) || t == IntTy::I32,
            (Ty::Int(IntTy::U8), Ty::Char) => true,
            (Ty::Int(_), Ty::Char) => {
                let msg = format!("cannot convert `{}` to `char` with `as`", self.show(v.ty));
                self.push(Diagnostic::error("E0401", span, msg).with_help(
                    "only `u8` converts to `char` with `as`; use `char.from_u32(v)`, which returns `char?`",
                ));
                return error_expr(loc);
            }
            (Ty::Int(s), Ty::Float(f)) => s.converts_losslessly_to_float(f),
            (Ty::Float(FloatTy::F32), Ty::Float(FloatTy::F64)) => true,
            (Ty::Float(_), Ty::Float(_)) | (Ty::Float(_), Ty::Int(_)) => false,
            _ => {
                let msg =
                    format!("cannot convert `{}` to `{}` with `as`", self.show(v.ty), self.show(target_ty));
                self.err("E0401", span, msg);
                return error_expr(loc);
            }
        };
        let conv = if wrapping {
            Conversion::Wrapping
        } else if lossless {
            Conversion::Lossless
        } else {
            self.lossy_cast(v.ty, src, target_ty, span);
            return error_expr(loc);
        };
        ir::Expr { kind: ir::ExprKind::Convert(conv, Box::new(v)), ty: target_ty, loc }
    }

    /// An unsuffixed literal operand: takes the target type when nothing
    /// is lost, otherwise its default type (`i64`, `f64`) first
    /// ([types.conv]).
    fn literal_cast(&mut self, v: &ir::Expr, target_ty: Ty, wrapping: bool) -> LitCast {
        match (self.class_of(v.ty), target_ty) {
            (Some(Class::Int), Ty::Int(_)) | (Some(Class::Float), Ty::Float(_)) if !wrapping => {
                self.unify(v.ty, target_ty);
                return LitCast::Retyped;
            }
            (Some(Class::Int), Ty::Float(f)) => {
                if let ir::ExprKind::Int(i) = &v.kind {
                    let (i, limit) = (*i, 1i128 << f.mantissa_digits());
                    if -limit <= i && i <= limit {
                        self.unify(v.ty, Ty::Int(IntTy::I64));
                        return LitCast::AsFloat(i as f64);
                    }
                }
                self.unify(v.ty, Ty::Int(IntTy::I64));
            }
            (Some(Class::Float), _) => {
                self.unify(v.ty, Ty::Float(FloatTy::F64));
            }
            (Some(_), _) => {
                self.unify(v.ty, Ty::Int(IntTy::I64));
            }
            _ => {}
        }
        LitCast::Convert
    }

    /// A C-like enum (one with a tag type and no payloads) converted to
    /// an integer through its tag (E0420 if that may lose, E0401 for any
    /// other enum).
    fn enum_cast(
        &mut self,
        v: ir::Expr,
        src: Ty,
        eid: u32,
        t: IntTy,
        wrapping: bool,
        span: Span,
    ) -> ir::Expr {
        let loc = self.loc(span);
        if self.c_like(eid) {
            let e = &self.g.enums[eid as usize];
            let tag_ty = e.tag_ty;
            let tags = e.variants.iter().map(|v| v.tag).collect();
            let tag = ir::Expr { kind: ir::ExprKind::Tag(Box::new(v), tags), ty: Ty::Int(tag_ty), loc };
            if tag_ty == t {
                return tag;
            }
            if !wrapping && !tag_ty.converts_losslessly_to(t) {
                let msg = format!(
                    "the tags of `{}` are `{}`, which cannot be converted to `{}` without possible loss",
                    self.show(src),
                    tag_ty.name(),
                    t.name()
                );
                self.push(Diagnostic::error("E0420", span, msg).with_help("use `as!` to wrap"));
                return error_expr(loc);
            }
            let conv = if wrapping { Conversion::Wrapping } else { Conversion::Lossless };
            return ir::Expr { kind: ir::ExprKind::Convert(conv, Box::new(tag)), ty: Ty::Int(t), loc };
        }
        let name = self.show(src);
        self.push(
            Diagnostic::error(
                "E0401",
                span,
                format!("cannot convert `{}` to `{}` with `as`", name, t.name()),
            )
            .with_help(
                "only enums with a tag type and no payloads convert to integers: `enum E: u8 { ... }`",
            ),
        );
        error_expr(loc)
    }

    /// E0420 for a conversion that may lose information without `as!`.
    fn lossy_cast(&mut self, vty: Ty, src: Ty, target_ty: Ty, span: Span) {
        let help = match (src, target_ty) {
            (Ty::Float(_), Ty::Int(_)) => {
                "use `as!` to truncate toward zero (saturating at the limits, NaN to 0)"
            }
            (_, Ty::Float(_)) => "use `as!` to round to the nearest representable value",
            _ => "use `as!` to truncate or wrap; `as?` (checked) comes with optional types",
        };
        self.push(
            Diagnostic::error(
                "E0420",
                span,
                format!(
                    "`{}` cannot be converted to `{}` without possible loss",
                    self.show(vty),
                    target_ty.name()
                ),
            )
            .with_help(help),
        );
    }

    pub(super) fn if_expr(
        &mut self,
        cond: &ast::Expr,
        then: &ast::Block,
        else_: Option<&ast::Expr>,
        hint: Option<Ty>,
        span: Span,
    ) -> ir::Expr {
        let loc = self.loc(span);
        self.scopes.push(Vec::new());
        let c = self.cond(cond);
        let then_b = self.block_hint(then, hint);
        self.pop_cond_scope();
        let hint = hint.or(Some(then_b.ty));
        let Some(else_e) = else_ else {
            let tt = self.resolve(then_b.ty);
            if !matches!(tt, Ty::Unit | Ty::Never | Ty::Error) && !self.unify(then_b.ty, Ty::Unit) {
                let msg = format!(
                    "`if` without `else` must have type `()`, but its block has type `{}`",
                    self.show(then_b.ty)
                );
                self.push(
                    Diagnostic::error("E0401", then.span, msg)
                        .with_help("add an `else` branch, or end the block's last expression with `;`"),
                );
            }
            return ir::Expr { kind: ir::ExprKind::If(Box::new(c), then_b, None), ty: Ty::Unit, loc };
        };
        let else_b = match &else_e.kind {
            A::Block(b) => self.block_hint(b, hint),
            _ => {
                let e = self.expr_hint(else_e, hint);
                let ty = e.ty;
                ir::Block { stmts: Vec::new(), tail: Some(Box::new(e)), ty }
            }
        };
        let (mut then_b, mut else_b) = (then_b, else_b);
        let (tt, et) = (self.resolve(then_b.ty), self.resolve(else_b.ty));
        // A borrow in one branch and a value in the other: the borrow is
        // read as the value ([own.ref]).
        if tt != Ty::Never && et != Ty::Never && matches!(tt, Ty::Ref(_)) != matches!(et, Ty::Ref(_)) {
            let b = if matches!(tt, Ty::Ref(_)) { &mut then_b } else { &mut else_b };
            if let Some(tail) = b.tail.take() {
                let v = self.deref_value(*tail);
                b.ty = v.ty;
                b.tail = Some(Box::new(v));
            }
        }
        let (tt, et) = (self.resolve(then_b.ty), self.resolve(else_b.ty));
        let ty = if tt == Ty::Never {
            else_b.ty
        } else if et == Ty::Never || self.unify(then_b.ty, else_b.ty) {
            then_b.ty
        } else {
            let msg = format!(
                "`if` and `else` have different types: `{}` and `{}`",
                self.show(then_b.ty),
                self.show(else_b.ty)
            );
            self.err("E0401", else_e.span, msg);
            Ty::Error
        };
        ir::Expr { kind: ir::ExprKind::If(Box::new(c), then_b, Some(else_b)), ty, loc }
    }
}
