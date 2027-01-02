//! Closures and function values ([expr.closure], [types.fn]).

use super::*;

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
        // `return` in a closure leaves the closure.
        let saved_exit = self.ret_loop.take();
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
        let unit_expected =
            ret.is_none() && expected.as_ref().is_some_and(|f| self.resolve(f.ret) == Ty::Unit);
        self.ret = rt;
        let b = if unit_expected && self.discards_closure_tail(span) {
            self.unit_closure_body(body)
        } else {
            self.expr_hint(body, Some(rt))
        };
        let (b, _) = self.coerce_expr(b, rt, body.span, "the closure returns");
        self.ret = saved_ret;
        self.loops = saved_loops;
        self.defer_barrier = saved_barrier;
        self.ret_loop = saved_exit;
        self.scopes.pop();
        let (_, captures) = self.closures.borrow_mut().pop().unwrap();
        let end = self.locals.len();
        let ty = self.g.intern_fn(ir::FnTy { params: pts, ret: rt, c_abi: false });
        ir::Expr {
            kind: ir::ExprKind::Closure { params: ids, body: Box::new(b), captures, locals: (start, end) },
            ty,
            loc,
        }
    }

    /// The worklist checks a template before its instances. Substituting
    /// `()` for `T` must not turn `fn() -> T` into a discard context.
    fn discards_closure_tail(&mut self, span: Span) -> bool {
        if let Some(i) = self.current_fn {
            if let Some((template, _)) = &self.g.fns[i].inst {
                return self.g.unit_closures.contains(&(*template, span));
            }
            if self.g.fns[i].kind() == ir::FnKind::Template {
                self.g.unit_closures.insert((i, span));
            }
        }
        true
    }

    /// A function item used as a value ([types.fn]).
    pub(super) fn fn_value(&mut self, i: usize, span: Span, name_span: Span) -> ir::Expr {
        let loc = self.loc(span);
        if !self.g.fns[i].generics.is_empty() {
            let name = &self.g.fns[i].decl.name.name;
            let msg =
                format!("using the generic function `{name}` as a value is not yet supported by stage0");
            self.push(Diagnostic::error("E0200", span, msg).with_help("wrap the function call in a closure"));
            return error_expr(loc);
        }
        // The function type does not say that a call needs `unsafe`
        // ([unsafe.ops]).
        let decl = self.g.fns[i].decl;
        if decl.unsafe_ || (decl.extern_c && !decl.safe) {
            let what = if decl.extern_c { "foreign" } else { "unsafe" };
            let name = &decl.name.name;
            let msg = format!("using the {what} function `{name}` as a value");
            self.require_unsafe_context(name_span, &msg);
        }
        let sig = self.g.sigs[i].clone();
        let params = sig.params.iter().map(|p| (p.mode, p.ty)).collect();
        // A function defined with the C ABI is a bare C function pointer.
        let c_abi = decl.c_abi;
        let ty = self.g.intern_fn(ir::FnTy { params, ret: sig.ret, c_abi });
        ir::Expr { kind: ir::ExprKind::FnRef(i), ty, loc }
    }

    /// `f[T, ...]` not called: a generic function instantiated as a value
    /// ([gen.explicit]), if `base` names one and every argument reads as a
    /// type. None otherwise, for the caller to check as indexing.
    pub(super) fn generic_fn_value(
        &mut self,
        base: &ast::Expr,
        args: &[&ast::Expr],
        span: Span,
    ) -> Option<ir::Expr> {
        let i = match self.fn_named(base)? {
            Ok(i) => i,
            Err(d) => {
                self.push(*d);
                return Some(error_expr(self.loc(span)));
            }
        };
        if self.g.fns[i].generics.is_empty() || !args.iter().all(|a| gen::expr_to_type(a).is_some()) {
            return None;
        }
        Some(self.fn_value(i, span, base.span))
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
        // Any function could be behind the value.
        self.require_pure(span, "calling a function value");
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
