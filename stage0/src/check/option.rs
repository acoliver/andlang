//! The built-in methods of `Option` and `Result`, `?`, and panics ([err.*]).

use super::*;

impl<'g, 'a> FnChecker<'g, 'a> {
    // ------------------------------------------------- Option, Result, panic

    /// Whether values of `t` can be shown with `Debug` in a panic message.
    pub(super) fn debuggable(&self, t: Ty) -> bool {
        matches!(self.resolve(t), Ty::Int(_) | Ty::Float(_) | Ty::Bool | Ty::Str | Ty::Char | Ty::String)
            || matches!(self.class_of(t), Some(Class::Int | Class::Float | Class::Num))
    }

    pub(super) fn panic_expr(&self, parts: Vec<FmtPart>, loc: Loc) -> ir::Expr {
        ir::Expr { kind: ir::ExprKind::Panic(parts), ty: Ty::Never, loc }
    }

    pub(super) fn local_expr(&self, id: LocalId, loc: Loc) -> ir::Expr {
        ir::Expr { kind: ir::ExprKind::Local(id), ty: self.locals[id].ty, loc }
    }

    /// The pattern `Variant(x)` of a payload variant, binding the payload to
    /// a hidden local.
    pub(super) fn payload_arm(&mut self, eid: u32, v: u32, ty: Ty, loc: Loc) -> (ir::Pat, LocalId) {
        let id = self.declare_pat("(payload)", loc.span, ty, LocalKind::Const);
        (ir::Pat::Variant(eid, v, vec![(0, ir::Pat::Bind(id, None))]), id)
    }

    fn success_arm(&mut self, eid: u32, variant: u32, ty: Ty, loc: Loc) -> ir::Arm {
        let (pat, id) = self.payload_arm(eid, variant, ty, loc);
        ir::Arm { pat, guard: None, body: self.local_expr(id, loc) }
    }

    /// `expr?` ([expr.try]).
    pub(super) fn try_expr(&mut self, inner: &ast::Expr, span: Span) -> ir::Expr {
        let loc = self.loc(span);
        if self.const_ctx {
            self.err("E1004", span, "not a constant expression: `?`");
            return error_expr(loc);
        }
        if self.jump_out_of_defer(None, span, "?") {
            return error_expr(loc);
        }
        let v = self.expr(inner);
        if self.resolve(v.ty) == Ty::Error {
            return error_expr(loc);
        }
        let Some((eid, g, args)) = self.generic_of(v.ty) else {
            let msg =
                format!("`?` needs an `Option` or a `Result`, but the value has type `{}`", self.show(v.ty));
            self.err("E0401", span, msg);
            return error_expr(loc);
        };
        let ret = self.ret;
        let mut conversion = None;
        let reid = match self.generic_of(ret) {
            Some((r, rg, rargs)) if rg == g => {
                if g == ir::Generic::Result && !self.unify(rargs[1], args[1]) {
                    conversion = self.error_conversion(args[1], rargs[1]);
                    if conversion.is_none() {
                        let msg = format!(
                            "`?` would return the error type `{}`, but the function's error type is `{}`",
                            self.show(args[1]),
                            self.show(rargs[1])
                        );
                        self.push(Diagnostic::error("E0450", span, msg).with_help(
                            "implement `From` for the result error type or convert the error with `match`",
                        ));
                        return error_expr(loc);
                    }
                }
                r
            }
            // The return type is already reported as an error.
            _ if self.resolve(ret) == Ty::Error => return error_expr(loc),
            _ => {
                let (early, want) = match g {
                    ir::Generic::Option => ("`None`", "an `Option` (`T?`)"),
                    ir::Generic::Result | ir::Generic::User(_) => ("an `Err`", "a `Result`"),
                };
                let msg = format!(
                    "`?` returns {} early, but the function returns `{}`, not {}",
                    early,
                    self.show(ret),
                    want
                );
                self.push(
                    Diagnostic::error("E0450", span, msg)
                        .with_help("change the function's return type, or handle the value with `match`"),
                );
                return error_expr(loc);
            }
        };
        let val_ty = args[0];
        let (ok_v, bad_v) = outcome_variants(g);
        let ok_arm = self.success_arm(eid, ok_v, val_ty, loc);
        let bad_arm = match g {
            ir::Generic::Option => {
                let none =
                    ir::Expr { kind: ir::ExprKind::Variant(reid, 0, Vec::new()), ty: Ty::Enum(reid), loc };
                let ret = self.leave_fn(Some(none), loc);
                ir::Arm { pat: ir::Pat::Variant(eid, bad_v, Vec::new()), guard: None, body: ret }
            }
            ir::Generic::Result | ir::Generic::User(_) => {
                let (pat, err_id) = self.payload_arm(eid, bad_v, args[1], loc);
                let mut e = self.local_expr(err_id, loc);
                if let Some((f, known)) = conversion {
                    e = self.user_call_known(f, &known, Some((Recv::Value(e), span)), &[], span);
                }
                let err =
                    ir::Expr { kind: ir::ExprKind::Variant(reid, 1, vec![(0, e)]), ty: Ty::Enum(reid), loc };
                let ret = self.leave_fn(Some(err), loc);
                ir::Arm { pat, guard: None, body: ret }
            }
        };
        outcome_match(v, ok_arm, bad_arm, loc)
    }

    /// Resolve the prelude trait by identity. Coherence rejects overlapping
    /// impls before this lookup. Never chain conversions or search by name.
    fn error_conversion(&mut self, src: Ty, dst: Ty) -> Option<(usize, Vec<(u32, Ty)>)> {
        let trait_id = self.g.lang_trait(Lang::From)?;
        let b = gen::Bound { trait_id, args: vec![self.resolve(src)] };
        let (i, known) = self.g.find_impl(self.resolve(dst), &b)?;
        let f = *self.g.impls[i].methods.get("from")?;
        (self.g.sigs[f].params.len() == 1).then_some((f, known))
    }

    /// Library-only panic formatting. A generic error is inspected during
    /// specialization; lack of formatting support never imposes a bound.
    pub(super) fn panic_with_error(&mut self, args: &[ast::Arg], span: Span) -> ir::Expr {
        let loc = self.loc(span);
        let [message, error] = args else {
            self.skip_args(Some(args));
            self.err("E0402", span, "`std.panic.with_error` takes two arguments");
            return error_expr(loc);
        };
        let parts = self.format_parts(&message.value);
        let error = self.expr(&error.value);
        let Some(mut parts) = parts else { return error_expr(loc) };
        self.append_error_debug(&mut parts, error);
        self.panic_expr(parts, loc)
    }

    fn append_error_debug(&self, parts: &mut Vec<FmtPart>, error: ir::Expr) {
        if self.debuggable(error.ty) {
            parts.push(FmtPart::Text(": ".into()));
            parts.push(FmtPart::Debug(error));
        }
    }

    /// Methods of `Option` and `Result` ([types.option], [types.result]).
    pub(super) fn prelude_method(
        &mut self,
        recv: ir::Expr,
        name: &ast::Ident,
        args: &[ast::Arg],
        span: Span,
    ) -> ir::Expr {
        let loc = self.loc(span);
        let (eid, g, targs) = self.generic_of(recv.ty).unwrap();
        let tname = self.show(recv.ty);
        if !self.prelude_method_ok(g, name, &tname, args, span) {
            return error_expr(loc);
        }
        if let Some(place) = ir::place_of(&recv) {
            self.record_receiver_move(&place, recv.loc.span, &name.name);
        }
        let message = &args[0].value;
        if !matches!(&message.kind, A::Str(pieces) if pieces.iter().any(|p| matches!(p, StrPiece::Interp { .. })))
        {
            return self.expect_string(recv, message, g, targs, loc);
        }
        self.expect_interpolated(recv, message, (eid, g, targs), loc)
    }

    fn expect_string(
        &mut self,
        recv: ir::Expr,
        message: &ast::Expr,
        g: ir::Generic,
        tys: Vec<Ty>,
        loc: Loc,
    ) -> ir::Expr {
        let role = if g == ir::Generic::Option { Lang::OptionExpect } else { Lang::ResultExpect };
        let target = self.g.lang_fn(role).expect("prelude expect implementation");
        let msg = self.expr(message);
        let (msg, ok) = self.coerce_expr(msg, Ty::Str, message.span, "expected");
        if !ok {
            return error_expr(loc);
        }
        ir::Expr {
            ty: tys[0],
            kind: ir::ExprKind::GenericCall(target, tys, vec![CallArg::Take(recv), CallArg::Borrow(msg)]),
            loc,
        }
    }

    // Keep deferred interpolations in the caller: they can contain jumps
    // that target the caller, and must not run on the success path.
    fn expect_interpolated(
        &mut self,
        recv: ir::Expr,
        message: &ast::Expr,
        (eid, g, targs): (u32, ir::Generic, Vec<Ty>),
        loc: Loc,
    ) -> ir::Expr {
        let (some_v, none_v) = outcome_variants(g);
        let none_pat =
            |n: usize| ir::Pat::Variant(eid, none_v, (0..n).map(|i| (i as u32, ir::Pat::Wild)).collect());
        let bad_fields = if g == ir::Generic::Result { 1 } else { 0 };
        let val_ty = targs[0];
        let mut stmts = Vec::new();
        // The argument of `expect` is evaluated before the
        // receiver is examined, like any argument of a call.
        let r = self.declare("(receiver)", loc.span, recv.ty, LocalKind::Const);
        stmts.push(ir::Stmt::Let(r, Some(recv)));
        let scrut = self.local_expr(r, loc);
        let ok_arm = self.success_arm(eid, some_v, val_ty, loc);
        let Some(mut msg) = self.expect_message(message, &mut stmts) else {
            return error_expr(loc);
        };
        let bad_arm = if g == ir::Generic::Result && self.debuggable(targs[1]) {
            let (pat, e) = self.payload_arm(eid, none_v, targs[1], loc);
            self.append_error_debug(&mut msg, self.local_expr(e, loc));
            ir::Arm { pat, guard: None, body: self.panic_expr(msg, loc) }
        } else {
            ir::Arm { pat: none_pat(bad_fields), guard: None, body: self.panic_expr(msg, loc) }
        };
        let m = outcome_match(scrut, ok_arm, bad_arm, loc);
        let block = ir::Block { stmts, tail: Some(Box::new(m)), ty: val_ty };
        ir::Expr { kind: ir::ExprKind::Block(block), ty: val_ty, loc }
    }

    /// Whether `name` is a method of the prelude enum `g` that stage0
    /// provides (E0403), given the right number of arguments (E0402).
    fn prelude_method_ok(
        &mut self,
        g: ir::Generic,
        name: &ast::Ident,
        tname: &str,
        args: &[ast::Arg],
        span: Span,
    ) -> bool {
        let arity = match name.name.as_str() {
            "expect" => 1,
            _ => usize::MAX,
        };
        if arity == usize::MAX {
            self.skip_args(Some(args));
            let help = match g {
                ir::Generic::Option => {
                    "stage0 supports `unwrap`, `expect`, `unwrap_or`, `is_some` and `is_none`"
                }
                ir::Generic::Result | ir::Generic::User(_) => {
                    "stage0 supports `unwrap`, `expect`, `unwrap_or`, `is_ok` and `is_err`"
                }
            };
            self.push(
                Diagnostic::error("E0403", name.span, format!("`{}` has no method `{}`", tname, name.name))
                    .with_help(help),
            );
            return false;
        }
        if args.len() != arity {
            self.skip_args(Some(args));
            let s = if arity == 1 { "" } else { "s" };
            let w = if args.len() == 1 { "was" } else { "were" };
            let msg = format!("`{}` takes {} argument{} but {} {} given", name.name, arity, s, args.len(), w);
            self.err("E0402", span, msg);
            return false;
        }
        true
    }

    /// Evaluate interpolated values before examining the receiver, like
    /// any argument of a call. Defer writing them until a panic occurs.
    fn expect_message(&mut self, arg: &ast::Expr, stmts: &mut Vec<ir::Stmt>) -> Option<Vec<FmtPart>> {
        let mut msg = Vec::new();
        for p in self.format_parts(arg)? {
            match p {
                FmtPart::Value(v) => {
                    let (vty, vloc) = (v.ty, v.loc);
                    let l = self.declare("(message)", vloc.span, vty, LocalKind::Const);
                    stmts.push(ir::Stmt::Let(l, Some(v)));
                    msg.push(FmtPart::Value(self.local_expr(l, vloc)));
                }
                other => msg.push(other),
            }
        }
        Some(msg)
    }

    /// `panic`, `assert`, `assert_eq`, `assert_ne`, `unreachable`, `todo`
    /// ([err.panic]), and `debug_assert`.
    pub(super) fn panic_builtin(&mut self, name: &str, args: &[ast::Arg], span: Span) -> ir::Expr {
        let loc = self.loc(span);
        let arity = match name {
            "panic" | "assert" | "debug_assert" => 1,
            "assert_eq" | "assert_ne" => 2,
            _ => 0,
        };
        if args.len() != arity {
            self.skip_args(Some(args));
            let s = if arity == 1 { "" } else { "s" };
            let w = if args.len() == 1 { "was" } else { "were" };
            let msg = format!("`{}` takes {} argument{} but {} {} given", name, arity, s, args.len(), w);
            self.err("E0402", span, msg);
            return error_expr(loc);
        }
        let src = |me: &Self, e: &ast::Expr| {
            me.g.sources.get(e.span.source).text[e.span.start..e.span.end].to_string()
        };
        let unit_if = |cond: ir::Expr, then: ir::Expr| {
            let b = ir::Block { stmts: Vec::new(), tail: Some(Box::new(then)), ty: Ty::Never };
            ir::Expr { kind: ir::ExprKind::If(Box::new(cond), b, None), ty: Ty::Unit, loc }
        };
        match name {
            "panic" => match self.format_parts(&args[0].value) {
                Some(parts) => self.panic_expr(parts, loc),
                None => error_expr(loc),
            },
            "unreachable" => self.panic_expr(vec![FmtPart::Text("entered unreachable code".into())], loc),
            "todo" => self.panic_expr(vec![FmtPart::Text("not yet implemented".into())], loc),
            "assert" | "debug_assert" => {
                let c = self.condition(&args[0].value);
                let msg = format!("assertion failed: `{}`", src(self, &args[0].value));
                let not = ir::Expr { kind: ir::ExprKind::Unary(UnOp::Not, Box::new(c)), ty: Ty::Bool, loc };
                let p = self.panic_expr(vec![FmtPart::Text(msg)], loc);
                let check = unit_if(not, p);
                // Checked with all contracts on: debug builds, not `--release`
                // ([contract.loop]).
                if name == "debug_assert" {
                    return self.when_contracts_on(crate::ir::ContractLevel::All, check, loc);
                }
                check
            }
            _ => {
                let eq = name == "assert_eq";
                let a = self.expr(&args[0].value);
                let b = self.expr_hint(&args[1].value, Some(a.ty));
                let op_span = args[0].value.span.to(args[1].value.span);
                if self.binary_types(BinOp::Eq, a.ty, b.ty, op_span) == Ty::Error {
                    return error_expr(loc);
                }
                let (at, bt) = (a.ty, b.ty);
                let l = self.declare("(left)", loc.span, at, LocalKind::Const);
                let r = self.declare("(right)", loc.span, bt, LocalKind::Const);
                let (sa, sb) = (src(self, &args[0].value), src(self, &args[1].value));
                let (op, msg) = if eq {
                    let msg = vec![
                        FmtPart::Text(format!("assertion failed: `{} == {}`: left is ", sa, sb)),
                        FmtPart::Debug(self.local_expr(l, loc)),
                        FmtPart::Text(", right is ".into()),
                        FmtPart::Debug(self.local_expr(r, loc)),
                    ];
                    (BinOp::Ne, msg)
                } else {
                    let msg = vec![
                        FmtPart::Text(format!("assertion failed: `{} != {}`: both are ", sa, sb)),
                        FmtPart::Debug(self.local_expr(l, loc)),
                    ];
                    (BinOp::Eq, msg)
                };
                let (le, re) = (self.local_expr(l, loc), self.local_expr(r, loc));
                let cond = ir::Expr {
                    kind: ir::ExprKind::Binary(op, Box::new(le), Box::new(re)),
                    ty: Ty::Bool,
                    loc,
                };
                let p = self.panic_expr(msg, loc);
                let stmts = vec![ir::Stmt::Let(l, Some(a)), ir::Stmt::Let(r, Some(b))];
                let tail = unit_if(cond, p);
                let block = ir::Block { stmts, tail: Some(Box::new(tail)), ty: Ty::Unit };
                ir::Expr { kind: ir::ExprKind::Block(block), ty: Ty::Unit, loc }
            }
        }
    }
}

fn outcome_variants(g: ir::Generic) -> (u32, u32) {
    match g {
        ir::Generic::Option => (1, 0),
        ir::Generic::Result | ir::Generic::User(_) => (0, 1),
    }
}

fn outcome_match(scrutinee: ir::Expr, ok: ir::Arm, bad: ir::Arm, loc: Loc) -> ir::Expr {
    let ty = ok.body.ty;
    let arms = vec![ok, bad];
    ir::Expr { kind: ir::ExprKind::Match { scrutinee: Box::new(scrutinee), arms, moves: true }, ty, loc }
}
