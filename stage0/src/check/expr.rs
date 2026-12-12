//! Expressions: names, literals with expected types, borrows where a borrow is expected ([expr.*]).

use super::*;

impl<'g, 'a> FnChecker<'g, 'a> {
    // ----------------------------------------------------------- expressions

    /// Checks an expression and lowers it to typed IR.
    pub(super) fn expr(&mut self, e: &ast::Expr) -> ir::Expr {
        let loc = self.loc(e.span);
        match &e.kind {
            A::Int { digits, suffix } => self.int_literal(digits, suffix.as_deref(), false, e.span),
            A::Float { text, suffix } => self.float_literal(text, suffix.as_deref(), e.span),
            A::Bool(b) => ir::Expr { kind: ir::ExprKind::Bool(*b), ty: Ty::Bool, loc },
            A::Unit => ir::Expr { kind: ir::ExprKind::Unit, ty: Ty::Unit, loc },
            A::Str(pieces) => self.str_lit(pieces, e.span),
            A::CStr(text) => self.cstr_lit(text, e.span),
            A::Char(c) => ir::Expr { kind: ir::ExprKind::Char(*c as u32), ty: Ty::Char, loc },
            A::Array(elems) => self.array_lit(elems, None, e.span),
            A::Repeat { value, count } => self.repeat_lit(value, count, None, e.span),
            A::Index { base, index } => self.index_expr(base, index, e.span),
            A::Paren(inner) => self.expr(inner),
            A::Name(id) => self.name(id, loc),
            A::Field { base, name } => self.field_expr(e, base, name),
            A::TupleField { base, index, index_span } => {
                let b = self.expr(base);
                let b = self.auto_deref(b);
                let Some(ty) = self.tuple_field(b.ty, *index, *index_span) else { return error_expr(loc) };
                ir::Expr { kind: ir::ExprKind::Field(Box::new(b), *index), ty, loc }
            }
            A::Tuple(elems) => {
                let vals: Vec<ir::Expr> = elems.iter().map(|x| self.expr(x)).collect();
                let ty = self.g.intern_tuple(vals.iter().map(|v| v.ty).collect());
                ir::Expr { kind: ir::ExprKind::Tuple(vals), ty, loc }
            }
            A::StructLit { path, fields, base } => self.struct_lit(path, fields, base.as_deref(), e.span),
            A::InferredVariant(name) => self.inferred_variant(name, None, None, e.span),
            A::Match { scrutinee, arms } => self.match_expr(scrutinee, arms, None, e.span),
            A::Is { expr, pat } => self.is_expr(expr, pat, false, e.span),
            A::Try(inner) => self.try_expr(inner, e.span),
            A::Instantiate { base, args } => {
                // A generic item applied to explicit arguments, used as a
                // value (not called).
                let args: Vec<&ast::Expr> = args.iter().collect();
                if let Some(e) = self.generic_fn_value(base, &args, e.span) {
                    return e;
                }
                // Otherwise the base is not a generic function; its own error,
                // such as a type used as a value, is the one to report, and
                // a value in its own right is indexed with several indices.
                let before = self.g.diags.error_count();
                let b = self.expr(base);
                if self.g.diags.error_count() == before {
                    self.multi_index_error(b, args.len(), e.span);
                }
                error_expr(self.loc(e.span))
            }
            A::Closure { params, ret, body } => self.closure(params, ret.as_ref(), body, None, e.span),
            A::Unsafe(b) => self.unsafe_block(b, None, e.span),
            A::Unchecked(b) => self.unchecked_block(b, None, e.span),
            A::Call { callee, args } => self.call(callee, args, None, e.span),
            A::Unary { op, operand } => self.unary(*op, operand, e.span),
            // `x is P && uses(p)` outside a condition: the bindings are in
            // scope in the rest of the chain only ([expr.is]).
            A::Binary { op: BinOp::And, lhs, .. } if is_chain(lhs) => {
                self.scopes.push(Vec::new());
                let c = self.cond(e);
                self.pop_cond_scope();
                c
            }
            A::Binary { op, op_span, lhs, rhs } => self.binary_expr(*op, *op_span, lhs, rhs, loc),
            A::Cast { kind, expr, ty } => self.cast(*kind, expr, ty, e.span),
            A::If { cond, then, else_ } => self.if_expr(cond, then, else_.as_deref(), None, e.span),
            A::Block(b) => {
                let block = self.block(b);
                let ty = block.ty;
                ir::Expr { kind: ir::ExprKind::Block(block), ty, loc }
            }
            A::Take(inner) => self.take(inner, loc),
            A::Loop { label, body } => self.loop_expr(label, body, loc),
            A::While { label, cond, body } => self.while_expr(label, cond, body, loc),
            A::For { label, pat, mode, iter, body } => self.for_loop(label, pat, *mode, iter, body, loc),
            A::Range { .. } => {
                self.err("E0200", e.span, "ranges are only supported in `for` and in slicing in stage0");
                error_expr(loc)
            }
            A::Break { label, value } => self.break_expr(label.as_ref(), value.as_deref(), e.span),
            A::Continue { label } => self.continue_expr(label.as_ref(), e.span),
            A::Return(value) => self.return_expr(value.as_deref(), e.span),
            A::Asm(template) => self.asm_expr(template, e.span),
        }
    }

    /// An inline-assembly escape ([hw.asm]): the template is emitted verbatim
    /// on the target. It is only allowed inside an `unsafe` block, like the
    /// other operations that touch hardware the type system cannot describe
    /// ([unsafe.ops]). The result is `()`; an escape hatch that produced a
    /// value would need an operand model stage0 does not have yet.
    fn asm_expr(&mut self, template: &str, span: Span) -> ir::Expr {
        let loc = self.loc(span);
        self.require_unsafe(span, "inline assembly");
        ir::Expr { kind: ir::ExprKind::Asm(template.to_string()), ty: Ty::Unit, loc }
    }

    /// `continue`, resolving its label to a loop.
    fn continue_expr(&mut self, label: Option<&ast::Ident>, span: Span) -> ir::Expr {
        let loc = self.loc(span);
        let Some(i) = self.jump_target(label, span, "continue") else {
            return error_expr(loc);
        };
        let id = self.loops[i].id;
        ir::Expr { kind: ir::ExprKind::Continue(id), ty: Ty::Never, loc }
    }

    /// `base.name`: a module function, a field, or a member named through
    /// a type ([mod.resolve], [expr.method]).
    fn field_expr(&mut self, e: &ast::Expr, base: &ast::Expr, name: &ast::Ident) -> ir::Expr {
        let loc = self.loc(e.span);
        if let Some(function) = self.qualified_function(base, name) {
            return match function {
                Ok(i) => self.fn_value(i, e.span),
                Err(d) => {
                    self.push(*d);
                    error_expr(loc)
                }
            };
        }
        if path_of(e).is_some_and(|p| p[0] == "std" && self.unbound_path_root(&p[0])) {
            self.err("E0200", e.span, "this standard library item is not yet supported by stage0");
            return error_expr(loc);
        }
        if let Some(eid) = self.enum_name(base) {
            let Ty::Enum(eid) = self.fresh_nominal(Ty::Enum(eid)) else { unreachable!() };
            return self.enum_path(eid, name, None, e.span);
        }
        if let Some(v) = self.int_const(base, name, loc) {
            return v;
        }
        if let Some(sid) = self.type_name(base) {
            let tname = self.g.structs[sid as usize].decl.name.name.clone();
            let msg = if self.g.structs[sid as usize].methods.contains_key(&name.name) {
                format!("using `{}.{}` as a value is not yet supported by stage0; call it", tname, name.name)
            } else {
                format!("`{}` has no associated function `{}`", tname, name.name)
            };
            let code = if msg.contains("stage0") { "E0200" } else { "E0403" };
            self.err(code, name.span, msg);
            return error_expr(loc);
        }
        let b = self.expr(base);
        let b = self.auto_deref(b);
        let Some((i, ty)) = self.field_index(b.ty, name) else { return error_expr(loc) };
        ir::Expr { kind: ir::ExprKind::Field(Box::new(b), i), ty, loc }
    }

    /// `lhs op rhs`: a built-in operator, or a user comparison through
    /// `PartialEq`/`PartialOrd` ([expr.op]).
    fn binary_expr(
        &mut self,
        op: BinOp,
        op_span: Span,
        lhs: &ast::Expr,
        rhs: &ast::Expr,
        loc: Loc,
    ) -> ir::Expr {
        let l = self.expr(lhs);
        let l = self.deref_value(l);
        let r = self.expr_hint(rhs, Some(l.ty));
        let r = self.deref_value(r);
        let (l, r) = match self.user_comparison(op, l, r, op_span) {
            Ok(call) => return ir::Expr { loc, ..call },
            Err(lr) => *lr,
        };
        let ty = self.binary_types(op, l.ty, r.ty, op_span);
        let op = self.arith_op(op);
        ir::Expr { kind: ir::ExprKind::Binary(op, Box::new(l), Box::new(r)), ty, loc }
    }

    /// `loop { ... }`: its type is that of its `break` values, or `Never`
    /// without one ([expr.loop]).
    fn loop_expr(&mut self, label: &Option<ast::Ident>, body: &ast::Block, loc: Loc) -> ir::Expr {
        let id = self.enter_loop(label, true);
        let body = self.loop_body(body);
        let ctx = self.loops.pop().unwrap();
        let ty = if ctx.has_break { ctx.break_ty } else { Ty::Never };
        ir::Expr { kind: ir::ExprKind::Loop(id, body), ty, loc }
    }

    /// `while cond { ... }` ([expr.loop]).
    fn while_expr(
        &mut self,
        label: &Option<ast::Ident>,
        cond: &ast::Expr,
        body: &ast::Block,
        loc: Loc,
    ) -> ir::Expr {
        self.scopes.push(Vec::new());
        let c = self.cond(cond);
        let id = self.enter_loop(label, false);
        let body = self.loop_body(body);
        self.loops.pop();
        self.pop_cond_scope();
        ir::Expr { kind: ir::ExprKind::While(id, Box::new(c), body), ty: Ty::Unit, loc }
    }

    /// `break` or `break value`; only a `loop` takes a value (E0441,
    /// [expr.jump]).
    fn break_expr(&mut self, label: Option<&ast::Ident>, value: Option<&ast::Expr>, span: Span) -> ir::Expr {
        let loc = self.loc(span);
        let Some(i) = self.jump_target(label, span, "break") else {
            if let Some(v) = value {
                self.expr(v);
            }
            return error_expr(loc);
        };
        let bt = self.loops[i].break_ty;
        let v = value.as_ref().map(|v| self.expr_hint(v, Some(bt)));
        if self.loops[i].is_loop {
            let bt = self.loops[i].break_ty;
            match &v {
                Some(v) => {
                    let span = value.as_ref().unwrap().span;
                    self.coerce(v.ty, bt, span, "`break` values of this `loop` have type");
                }
                None => {
                    self.coerce(Ty::Unit, bt, span, "`break` values of this `loop` have type");
                }
            }
        } else if v.is_some() {
            self.push(
                Diagnostic::error("E0441", span, "`break` with a value is only allowed in `loop`")
                    .with_help("`while` and `for` loops have type `()`"),
            );
        }
        self.loops[i].has_break = true;
        let id = self.loops[i].id;
        ir::Expr { kind: ir::ExprKind::Break(id, v.map(Box::new)), ty: Ty::Never, loc }
    }

    /// `return` or `return value` ([expr.jump]).
    fn return_expr(&mut self, value: Option<&ast::Expr>, span: Span) -> ir::Expr {
        let loc = self.loc(span);
        if self.const_ctx {
            self.err("E1004", span, "not a constant expression: `return`");
            return error_expr(loc);
        }
        if self.jump_out_of_defer(None, span, "return") {
            return error_expr(loc);
        }
        let ret = self.ret;
        let v = value.as_ref().map(|v| self.expr_hint(v, Some(ret)));
        let v = v.map(|x| self.coerce_expr(x, ret, value.as_ref().unwrap().span, "the function returns").0);
        match &v {
            Some(_) => {}
            None => {
                if !self.unify(Ty::Unit, ret) {
                    let msg = format!("`return` needs a value: the function returns `{}`", self.show(ret));
                    self.err("E0401", span, msg);
                }
            }
        }
        self.leave_fn(v, loc)
    }

    pub(super) fn name(&mut self, id: &ast::Ident, loc: Loc) -> ir::Expr {
        if let Some(field) = self.invariant_field(id) {
            return field;
        }
        if let Some(local) = self.lookup(&id.name) {
            let ty = self.locals[local].ty;
            return ir::Expr { kind: ir::ExprKind::Local(local), ty, loc };
        }
        if id.name == "Self" {
            if let Some(Ty::Struct(sid)) = self.self_ty {
                return self.struct_name_value(sid, id.span, loc);
            }
        }
        if self.prelude_variant(&id.name).is_some() {
            return self.prelude_ctor(id, None, None, id.span);
        }
        match self.g.items.get(&id.name).copied() {
            Some(Item::Module(_)) => {
                self.err("E0401", id.span, format!("`{}` is a module, not a value", id.name));
                error_expr(loc)
            }
            Some(Item::Trait(_)) => {
                self.err("E0401", id.span, format!("`{}` is a trait, not a value", id.name));
                error_expr(loc)
            }
            Some(Item::Alias(_)) => {
                self.err("E0401", id.span, format!("`{}` is a type alias, not a value", id.name));
                error_expr(loc)
            }
            Some(Item::Enum(e)) => {
                let name = self.g.enums[e as usize].name.clone();
                self.push(
                    Diagnostic::error("E0401", id.span, format!("`{}` is an enum type, not a value", name))
                        .with_help(format!("name a variant: `{}.Variant`", name)),
                );
                error_expr(loc)
            }
            Some(Item::Const(i)) => match self.g.eval_const(i) {
                Some((ty, v)) => self.value_expr(ty, v, loc),
                None => error_expr(loc),
            },
            Some(Item::Static(i)) => match self.g.eval_static(i) {
                // A constant initializer may read a static's value.
                Some((ty, v)) if self.const_ctx => self.value_expr(ty, v, loc),
                Some((ty, _)) => ir::Expr { kind: ir::ExprKind::Static(i), ty, loc },
                None => error_expr(loc),
            },
            Some(Item::Struct(sid)) => self.struct_name_value(sid, id.span, loc),
            Some(Item::Fn(i)) => self.fn_value(i, id.span),
            None if Builtin::from_name(&id.name).is_some() => {
                self.err(
                    "E0200",
                    id.span,
                    format!("using the function `{}` as a value is not yet supported by stage0", id.name),
                );
                error_expr(loc)
            }
            None => {
                self.unknown_name(id);
                error_expr(loc)
            }
        }
    }

    pub(super) fn take(&mut self, inner: &ast::Expr, loc: Loc) -> ir::Expr {
        let Some((p, ty)) = self.place(inner) else { return error_expr(loc) };
        let local = match p.root {
            ir::Root::Local(l) => l,
            ir::Root::Static(i) => {
                let name = self.g.statics[i].name.name.clone();
                self.err("E0530", inner.span, format!("cannot move out of the static `{}`", name));
                return error_expr(loc);
            }
        };
        let name = self.locals[local].name.clone();
        let (code, msg, help) = match self.locals[local].kind {
            // Any binding that owns its value can be moved out of (D027);
            // only assigning to it again needs `var`.
            LocalKind::Var | LocalKind::Const | LocalKind::Param(ParamMode::Take) => {
                return ir::Expr { kind: ir::ExprKind::Take(p), ty, loc };
            }
            LocalKind::Param(_) => (
                "E0530",
                format!("cannot move out of `{}`, which is borrowed from the caller", name),
                "copy the value instead, or declare the parameter `take`".to_string(),
            ),
            LocalKind::Ref(_) => (
                "E0530",
                format!("cannot move out of `{}`, which is a `ref` binding", name),
                "a `ref` binding borrows its place; move out of the place itself".to_string(),
            ),
        };
        self.push(Diagnostic::error(code, inner.span, msg).with_help(help));
        error_expr(loc)
    }

    /// If `e` names a struct type (not a value), returns it: the base of an
    /// associated function call such as `Point.new(...)`.
    pub(super) fn type_name(&self, e: &ast::Expr) -> Option<u32> {
        let A::Name(id) = &e.kind else { return None };
        if self.lookup(&id.name).is_some() {
            return None;
        }
        if id.name == "Self" {
            if let Some(Ty::Struct(s)) = self.self_ty {
                return Some(s);
            }
        }
        match self.g.items.get(&id.name) {
            Some(Item::Struct(s)) => Some(*s),
            _ => None,
        }
    }

    /// If `e` names an enum type, returns it (`Color` in `Color.Red`).
    pub(super) fn enum_name(&self, e: &ast::Expr) -> Option<u32> {
        let A::Name(id) = &e.kind else { return None };
        if self.lookup(&id.name).is_some() {
            return None;
        }
        if id.name == "Self" {
            if let Some(Ty::Enum(x)) = self.self_ty {
                return Some(x);
            }
        }
        match self.g.items.get(&id.name) {
            Some(Item::Enum(x)) => Some(*x),
            _ => None,
        }
    }

    /// An expression whose type is expected to be `hint`: the expected type
    /// determines the enum of `.Variant` and the instance of `None`,
    /// `Some(x)`, `Ok(x)` and `Err(e)` ([types.infer]).
    pub(super) fn expr_hint(&mut self, e: &ast::Expr, hint: Option<Ty>) -> ir::Expr {
        let v = self.expr_hint_inner(e, hint);
        self.borrow_hint(v, hint)
    }

    /// A place where a borrow of its type is expected is borrowed: the
    /// branches of `if a.len() > b.len() { a } else { b }` returning `ref T`.
    pub(super) fn borrow_hint(&mut self, v: ir::Expr, hint: Option<Ty>) -> ir::Expr {
        let Some(Ty::Ref(r)) = hint.map(|h| self.resolve(h)) else { return v };
        if matches!(self.resolve(v.ty), Ty::Ref(_) | Ty::Never | Ty::Error) {
            return v;
        }
        let (inner, mutable) = self.g.refs[r as usize];
        match ir::place_of(&v) {
            Some(p) if self.unify(v.ty, inner) => {
                if mutable && !self.place_is_mutable(&p) {
                    // A shared parameter: the returned borrow's derivation
                    // is reported by the borrow check (E0612).
                    let param = matches!(p.root, ir::Root::Local(l)
                        if self.locals[l].kind == LocalKind::Param(ParamMode::Borrow) && p.path.iter().all(|x| !matches!(x, ir::Proj::Deref)));
                    if !param {
                        let n = self.place_name(&p);
                        self.push(
                            Diagnostic::error(
                                "E0604",
                                v.loc.span,
                                format!("cannot borrow `{}` as `mut ref`: it is not mutable", n),
                            )
                            .with_help("declare it with `var`, or take it as a `mut` parameter"),
                        );
                    }
                }
                let loc = v.loc;
                ir::Expr { kind: ir::ExprKind::AddrOf(p, mutable), ty: hint.unwrap(), loc }
            }
            _ => {
                let span = v.loc.span;
                self.coerce_pointer(v, hint.unwrap(), span).0
            }
        }
    }

    /// `unsafe { ... }` ([unsafe.ops]).
    /// `@unchecked { ... }`: its integer `+ - * << >>` and negation wrap
    /// ([attr.unchecked]).
    pub(super) fn unchecked_block(&mut self, b: &ast::Block, hint: Option<Ty>, span: Span) -> ir::Expr {
        self.unchecked_depth += 1;
        let block = self.block_hint(b, hint);
        self.unchecked_depth -= 1;
        let ty = block.ty;
        ir::Expr { kind: ir::ExprKind::Block(block), ty, loc: self.loc(span) }
    }

    /// An operator as written, or its wrapping form in `@unchecked` code.
    pub(super) fn arith_op(&self, op: BinOp) -> BinOp {
        if self.unchecked_depth > 0 {
            op.unchecked()
        } else {
            op
        }
    }

    pub(super) fn unsafe_block(&mut self, b: &ast::Block, hint: Option<Ty>, span: Span) -> ir::Expr {
        self.unsafe_depth += 1;
        let block = self.block_hint(b, hint);
        self.unsafe_depth -= 1;
        let ty = block.ty;
        ir::Expr { kind: ir::ExprKind::Block(block), ty, loc: self.loc(span) }
    }

    pub(super) fn expr_hint_inner(&mut self, e: &ast::Expr, hint: Option<Ty>) -> ir::Expr {
        if hint.is_none() {
            return self.expr(e);
        }
        match &e.kind {
            A::Paren(inner) => self.expr_hint(inner, hint),
            A::Unsafe(b) => self.unsafe_block(b, hint, e.span),
            A::Unchecked(b) => self.unchecked_block(b, hint, e.span),
            A::InferredVariant(name) => self.inferred_variant(name, None, hint, e.span),
            A::Name(id) if self.prelude_variant(&id.name).is_some() => {
                self.prelude_ctor(id, None, hint, e.span)
            }
            A::Call { callee, args } => match &callee.kind {
                A::InferredVariant(name) => self.inferred_variant(name, Some(args), hint, e.span),
                A::Name(id) if self.prelude_variant(&id.name).is_some() => {
                    self.prelude_ctor(id, Some(args), hint, e.span)
                }
                _ => {
                    let v = self.call(callee, args, hint, e.span);
                    ir::Expr { loc: self.loc(e.span), ..v }
                }
            },
            A::Match { scrutinee, arms } => self.match_expr(scrutinee, arms, hint, e.span),
            A::Tuple(elems) => {
                // An expected tuple type gives each element its hint.
                let hints = match hint.map(|h| self.resolve(h)) {
                    Some(Ty::Tuple(id)) if self.g.tuples[id as usize].len() == elems.len() => {
                        self.g.tuples[id as usize].clone()
                    }
                    _ => return self.expr(e),
                };
                let mut vals = Vec::new();
                for (x, h) in elems.iter().zip(hints) {
                    let v = self.expr_hint(x, Some(h));
                    // A borrow where the borrowed type is expected is read
                    // as the value ([own.ref]).
                    let v = if matches!(self.resolve(v.ty), Ty::Ref(_))
                        && !matches!(self.resolve(h), Ty::Ref(_))
                    {
                        self.deref_value(v)
                    } else {
                        v
                    };
                    vals.push(v);
                }
                let ty = self.g.intern_tuple(vals.iter().map(|v| v.ty).collect());
                ir::Expr { kind: ir::ExprKind::Tuple(vals), ty, loc: self.loc(e.span) }
            }
            A::Array(elems) => self.array_lit(elems, hint, e.span),
            A::Closure { params, ret, body } => self.closure(params, ret.as_ref(), body, hint, e.span),
            A::Repeat { value, count } => self.repeat_lit(value, count, hint, e.span),
            A::If { cond, then, else_ } => self.if_expr(cond, then, else_.as_deref(), hint, e.span),
            A::Block(b) => {
                let block = self.block_hint(b, hint);
                let ty = block.ty;
                ir::Expr { kind: ir::ExprKind::Block(block), ty, loc: self.loc(e.span) }
            }
            _ => self.expr(e),
        }
    }

    /// `None`, `Some(x)`, `Ok(x)`, `Err(e)`.
    pub(super) fn prelude_ctor(
        &mut self,
        id: &ast::Ident,
        args: Option<&[ast::Arg]>,
        hint: Option<Ty>,
        span: Span,
    ) -> ir::Expr {
        let (g, v) = self.prelude_variant(&id.name).unwrap();
        if hint.map(|h| self.resolve(h)) == Some(Ty::Error) {
            self.skip_args(args);
            return error_expr(self.loc(span));
        }
        let eid = self.generic_instance(g, hint);
        self.variant_value(eid, v, args, span)
    }

    /// The condition of `if`/`while` (or a match guard): `is` tests in it,
    /// also as operands of `&&`, bind names in the current scope
    /// ([expr.is]).
    pub(super) fn cond(&mut self, e: &ast::Expr) -> ir::Expr {
        match &e.kind {
            A::Paren(inner) => self.cond(inner),
            A::Is { expr, pat } => self.is_expr(expr, pat, true, e.span),
            A::Binary { op: BinOp::And, op_span, lhs, rhs } => {
                let loc = self.loc(e.span);
                let l = self.cond(lhs);
                let r = self.cond(rhs);
                let ty = self.binary_types(BinOp::And, l.ty, r.ty, *op_span);
                ir::Expr { kind: ir::ExprKind::Binary(BinOp::And, Box::new(l), Box::new(r)), ty, loc }
            }
            _ => self.condition(e),
        }
    }

    /// A struct name used as a value: the value of a unit struct.
    pub(super) fn struct_name_value(&mut self, sid: u32, span: Span, loc: Loc) -> ir::Expr {
        let info = &self.g.structs[sid as usize];
        let name = info.decl.name.name.clone();
        match info.decl.kind {
            ast::StructKind::Unit => {
                ir::Expr { kind: ir::ExprKind::Struct(sid, Vec::new()), ty: Ty::Struct(sid), loc }
            }
            ast::StructKind::Tuple(_) => {
                self.err(
                    "E0200",
                    span,
                    format!("using the constructor `{}` as a value is not yet supported by stage0", name),
                );
                error_expr(loc)
            }
            ast::StructKind::Named(_) => {
                self.push(
                    Diagnostic::error("E0401", span, format!("`{}` is a struct type, not a value", name))
                        .with_help(format!("construct a value with `{} {{ ... }}`", name)),
                );
                error_expr(loc)
            }
        }
    }

    /// The IR expression for a compile-time value of type `ty` (constants
    /// are inlined where they are used). A `char` is held as its scalar
    /// value, and is a `char` literal again here.
    pub(super) fn value_expr(&mut self, ty: Ty, v: Value, loc: Loc) -> ir::Expr {
        let kind = match v {
            Value::Int(i) if ty == Ty::Char => ir::ExprKind::Char(i as u32),
            Value::Int(i) => ir::ExprKind::Int(i),
            Value::Float(f) => ir::ExprKind::Float(f),
            Value::Bool(b) => ir::ExprKind::Bool(b),
            Value::Str(s) => ir::ExprKind::Str(s),
            Value::Unit => ir::ExprKind::Unit,
            Value::Variant(v, vals) => {
                let Ty::Enum(eid) = ty else { unreachable!("variant constant of a non-enum type") };
                let tys: Vec<Ty> = self.variant_fields(eid, v).into_iter().map(|(_, t)| t).collect();
                let fields = vals
                    .into_iter()
                    .zip(tys)
                    .enumerate()
                    .map(|(i, (x, t))| (i as u32, self.value_expr(t, x, loc)))
                    .collect();
                ir::ExprKind::Variant(eid, v, fields)
            }
            Value::Agg(vals) => match ty {
                Ty::Struct(sid) => {
                    let tys: Vec<Ty> = self.g.structs[sid as usize].fields.iter().map(|f| f.ty).collect();
                    let fields = vals
                        .into_iter()
                        .zip(tys)
                        .enumerate()
                        .map(|(i, (v, t))| (i as u32, self.value_expr(t, v, loc)))
                        .collect();
                    ir::ExprKind::Struct(sid, fields)
                }
                Ty::Tuple(id) => {
                    let tys = self.g.tuples[id as usize].clone();
                    ir::ExprKind::Tuple(
                        vals.into_iter().zip(tys).map(|(v, t)| self.value_expr(t, v, loc)).collect(),
                    )
                }
                Ty::Array(a) => {
                    let elem = self.g.arrays[a as usize].0;
                    ir::ExprKind::Array(vals.into_iter().map(|v| self.value_expr(elem, v, loc)).collect())
                }
                other => unreachable!("aggregate constant of type {:?}", other),
            },
        };
        ir::Expr { kind, ty, loc }
    }
}

/// Whether `e` is an `is` test, possibly in parentheses or in an `&&` chain.
fn is_chain(e: &ast::Expr) -> bool {
    match &e.kind {
        A::Is { .. } => true,
        A::Paren(inner) => is_chain(inner),
        A::Binary { op: BinOp::And, lhs, rhs, .. } => is_chain(lhs) || is_chain(rhs),
        _ => false,
    }
}
