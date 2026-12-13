//! Calls and method calls: callee resolution and receivers ([expr.call], [expr.method]).

use super::*;

impl<'g, 'a> FnChecker<'g, 'a> {
    /// A call `callee(args)`: a special form, a function value, a library
    /// or user function, a tuple struct, or a built-in ([expr.call]).
    /// `hint` is the expected type of the result, if known.
    pub(super) fn call(
        &mut self,
        callee: &ast::Expr,
        args: &[ast::Arg],
        hint: Option<Ty>,
        span: Span,
    ) -> ir::Expr {
        if let Some(e) = self.std_generic_call(callee, args, span) {
            return e;
        }
        if let Some(e) = self.special_call(callee, args, span) {
            return e;
        }
        if self.const_ctx {
            return self.const_call(callee, args, span);
        }
        // A local of a function type.
        if let A::Name(id) = &callee.kind {
            if self.lookup(&id.name).is_some() {
                let c = self.expr(callee);
                return self.call_value(c, &id.name, args, span);
            }
        }
        let path = path_of(callee);
        let path_refs: Option<Vec<&str>> = path.as_ref().map(|p| p.iter().map(|s| s.as_str()).collect());
        let intrinsic_path = path_refs.as_deref().filter(|p| self.unbound_path_root(p[0]));
        if let Some(p) = intrinsic_path {
            if let Some(e) = self.std_path_call(p, args, hint, span) {
                return e;
            }
        }
        if let A::Field { base, name } = &callee.kind {
            if let Some(f) = self.qualified_function(base, name) {
                return self.call_named(f, None, args, span);
            }
            if !matches!(intrinsic_path, Some(["std", ..])) {
                return self.method_call(base, name, args, span);
            }
        }
        let item = match path_refs.as_deref() {
            Some([name]) if self.lookup(name).is_none() => self.g.items.get(*name).copied(),
            _ => None,
        };
        match item {
            Some(Item::Fn(i)) => return self.user_call(i, None, args, span),
            Some(Item::Struct(sid)) => return self.tuple_struct(sid, args, span),
            Some(Item::Module(_)) => return self.expr(callee),
            _ => {}
        }
        if let (Some(["Self"]), Some(Ty::Struct(sid))) = (path_refs.as_deref(), self.self_ty) {
            return self.tuple_struct(sid, args, span);
        }
        self.builtin_call(callee, path_refs.as_deref(), item, args, span)
    }

    /// The unshadowed function item named by a bare or qualified expression.
    pub(super) fn fn_named(&self, base: &ast::Expr) -> Option<Result<usize, Box<Diagnostic>>> {
        if let A::Field { base, name } = &base.kind {
            return self.qualified_function(base, name);
        }
        let A::Name(id) = &base.kind else { return None };
        if self.lookup(&id.name).is_some() {
            return None;
        }
        match self.g.items.get(&id.name).copied() {
            Some(Item::Fn(f)) => Some(Ok(f)),
            _ => None,
        }
    }

    fn call_named(
        &mut self,
        function: Result<usize, Box<Diagnostic>>,
        targs: Option<&[ast::Expr]>,
        args: &[ast::Arg],
        span: Span,
    ) -> ir::Expr {
        match (function, targs) {
            (Ok(f), None) => self.user_call(f, None, args, span),
            (Ok(f), Some(targs)) => self.explicit_call(f, targs, args, span),
            (Err(d), _) => {
                self.push(*d);
                self.skip_args(Some(args));
                error_expr(self.loc(span))
            }
        }
    }

    /// Calls with their own syntax: explicit generic arguments, variant
    /// constructors, and the panicking built-ins ([err.panic]).
    fn special_call(&mut self, callee: &ast::Expr, args: &[ast::Arg], span: Span) -> Option<ir::Expr> {
        match &callee.kind {
            A::Instantiate { base, args: targs } => {
                if let Some(f) = self.fn_named(base) {
                    return Some(self.call_named(f, Some(targs), args, span));
                }
            }
            A::Index { base, index } => {
                if let Some(f) = self.fn_named(base) {
                    return Some(self.call_named(f, Some(std::slice::from_ref(index)), args, span));
                }
            }
            A::InferredVariant(name) => return Some(self.inferred_variant(name, Some(args), None, span)),
            // `old` is a keyword in `ensures`; elsewhere only an unbound `old`.
            A::Name(id)
                if id.name == "old"
                    && (self.contract.is_some()
                        || (self.lookup("old").is_none() && !self.g.items.contains_key("old"))) =>
            {
                return Some(self.old_call(args, span));
            }
            A::Name(id) if self.prelude_variant(&id.name).is_some() => {
                return Some(self.prelude_ctor(id, Some(args), None, span));
            }
            A::Field { base, name } => {
                if let Some(eid) = self.enum_name(base) {
                    let Ty::Enum(eid) = self.fresh_nominal(Ty::Enum(eid)) else { unreachable!() };
                    return Some(self.enum_path(eid, name, Some(args), span));
                }
            }
            A::Name(id)
                if matches!(
                    id.name.as_str(),
                    "panic" | "assert" | "debug_assert" | "assert_eq" | "assert_ne" | "unreachable" | "todo"
                ) && self.lookup(&id.name).is_none()
                    && !self.g.items.contains_key(&id.name)
                    && !self.const_ctx =>
            {
                return Some(self.panic_builtin(&id.name, args, span));
            }
            _ => {}
        }
        None
    }

    /// A call in a constant: only a tuple struct constructor (E1004).
    fn const_call(&mut self, callee: &ast::Expr, args: &[ast::Arg], span: Span) -> ir::Expr {
        let loc = self.loc(span);
        if let A::Name(id) = &callee.kind {
            if let Some(Item::Struct(sid)) = self.g.items.get(&id.name).copied() {
                return self.tuple_struct(sid, args, span);
            }
        }
        self.err(
            "E1004",
            span,
            "not a constant expression: function calls need `comptime` (not in the core profile)",
        );
        error_expr(loc)
    }

    /// The built-in functions (`print`, `println`, `std.process.exit`),
    /// which take plain positional arguments, and the errors for any other
    /// callee.
    fn builtin_call(
        &mut self,
        callee: &ast::Expr,
        path_refs: Option<&[&str]>,
        item: Option<Item>,
        args: &[ast::Arg],
        span: Span,
    ) -> ir::Expr {
        let loc = self.loc(span);
        for a in args {
            if let Some(l) = &a.label {
                self.err("E0430", l.span, format!("argument label `{}` does not match a parameter", l.name));
                return error_expr(loc);
            }
            if a.mode != ParamMode::Borrow {
                self.err("E0504", a.value.span, "unexpected `mut` marker on an argument");
                return error_expr(loc);
            }
        }
        match path_refs {
            Some([name]) if self.lookup(name).is_some() => {
                self.err("E0200", callee.span, "calling a local value is not yet supported by stage0");
                error_expr(loc)
            }
            Some([name]) if matches!(item, Some(Item::Const(_) | Item::Static(_))) => {
                self.err("E0401", callee.span, format!("`{}` is a value, not a function", name));
                error_expr(loc)
            }
            Some([name]) if Builtin::from_name(name).is_some() => {
                self.print_call(Builtin::from_name(name).unwrap(), name, args, span)
            }
            Some(["std", "process", "exit"]) => self.exit_call(args, span),
            Some(["std", ..]) => {
                self.err(
                    "E0200",
                    callee.span,
                    "this standard library function is not yet supported by stage0",
                );
                error_expr(loc)
            }
            Some([name]) => {
                let id = ast::Ident { name: name.to_string(), span: callee.span };
                self.unknown_name(&id);
                error_expr(loc)
            }
            _ => {
                self.err(
                    "E0200",
                    callee.span,
                    "calling this kind of expression is not yet supported by stage0",
                );
                error_expr(loc)
            }
        }
    }

    /// `print(...)` and the other printing built-ins: one format string.
    fn print_call(&mut self, b: Builtin, name: &str, args: &[ast::Arg], span: Span) -> ir::Expr {
        let loc = self.loc(span);
        self.require_pure(span, &format!("output (`{name}`)"));
        if args.len() != 1 {
            self.err("E0402", span, format!("`{}` takes 1 argument but {} were given", name, args.len()));
            return error_expr(loc);
        }
        match self.format_parts(&args[0].value) {
            Some(parts) => ir::Expr { kind: ir::ExprKind::Print(b, parts), ty: Ty::Unit, loc },
            None => error_expr(loc),
        }
    }

    /// `std.process.exit(code)`.
    fn exit_call(&mut self, args: &[ast::Arg], span: Span) -> ir::Expr {
        let loc = self.loc(span);
        if args.len() != 1 {
            self.err(
                "E0402",
                span,
                format!("`std.process.exit` takes 1 argument but {} were given", args.len()),
            );
            return error_expr(loc);
        }
        self.require_pure(span, "`std.process.exit`");
        let code = self.expr(&args[0].value);
        self.coerce(code.ty, Ty::Int(IntTy::I32), args[0].value.span, "expected");
        ir::Expr { kind: ir::ExprKind::Exit(Box::new(code)), ty: Ty::Never, loc }
    }

    /// `Meters(3.0)`: construction of a tuple struct ([expr.construct]).
    pub(super) fn tuple_struct(&mut self, sid: u32, args: &[ast::Arg], span: Span) -> ir::Expr {
        let loc = self.loc(span);
        let info = &self.g.structs[sid as usize];
        let name = info.decl.name.name.clone();
        if !matches!(info.decl.kind, ast::StructKind::Tuple(_)) {
            let help = match info.decl.kind {
                ast::StructKind::Unit => {
                    format!("`{}` is a unit struct; write `{}` without parentheses", name, name)
                }
                _ => format!("construct it with braces: `{} {{ ... }}`", name),
            };
            self.push(
                Diagnostic::error("E0401", span, format!("`{}` is a struct type, not a function", name))
                    .with_help(help),
            );
            for a in args {
                self.expr(&a.value);
            }
            return error_expr(loc);
        }
        let tys: Vec<Ty> = info.fields.iter().map(|f| f.ty).collect();
        if args.len() != tys.len() {
            for a in args {
                self.expr(&a.value);
            }
            let s = if tys.len() == 1 { "" } else { "s" };
            self.err(
                "E0402",
                span,
                format!(
                    "`{}` has {} field{} but {} {} given",
                    name,
                    tys.len(),
                    s,
                    args.len(),
                    if args.len() == 1 { "was" } else { "were" }
                ),
            );
            return error_expr(loc);
        }
        let mut fields = Vec::new();
        let mut ok = true;
        for (i, (a, t)) in args.iter().zip(tys).enumerate() {
            if let Some(l) = &a.label {
                self.err("E0430", l.span, "the fields of a tuple struct have no names; remove the label");
                ok = false;
            }
            if a.mode == ParamMode::Mut {
                self.err(
                    "E0504",
                    a.value.span,
                    "unexpected `mut` marker: constructors take their fields by value",
                );
                ok = false;
            }
            let v = self.expr(&a.value);
            ok &= self.coerce(v.ty, t, a.value.span, "expected");
            fields.push((i as u32, v));
        }
        if !ok {
            return error_expr(loc);
        }
        ir::Expr { kind: ir::ExprKind::Struct(sid, fields), ty: Ty::Struct(sid), loc }
    }

    /// Whether `e` is a place expression rooted at a local or a static.
    pub(super) fn is_place_expr(&self, e: &ast::Expr) -> bool {
        match &e.kind {
            A::Paren(x) => self.is_place_expr(x),
            A::Name(id) => {
                self.lookup(&id.name).is_some() || matches!(self.g.items.get(&id.name), Some(Item::Static(_)))
            }
            A::Field { base, .. } | A::TupleField { base, .. } => self.is_place_expr(base),
            A::Unary { op: UnOp::Deref, operand } => self.is_place_expr(operand),
            A::Index { base, index } => {
                !matches!(index.kind, A::Range { .. }) && self.is_place_expr(base) && !self.index_hook(base)
            }
            _ => false,
        }
    }

    /// Retains the resolved method that consumes a local receiver place.
    pub(super) fn record_receiver_move(&mut self, place: &ir::Place, span: Span, method: &str) {
        let ir::Root::Local(local) = place.root else { return };
        self.receiver_moves.push(ir::ReceiverMove {
            local,
            path: place.field_prefix(),
            span,
            method: method.to_string(),
        });
    }

    /// `x.m(args)` and `Type.f(args)` ([expr.method]).
    pub(super) fn method_call(
        &mut self,
        base: &ast::Expr,
        name: &ast::Ident,
        args: &[ast::Arg],
        span: Span,
    ) -> ir::Expr {
        let outer = std::mem::take(&mut self.recv_let);
        let e = self.method_call_inner(base, name, args, span);
        let stmts = std::mem::replace(&mut self.recv_let, outer);
        if stmts.is_empty() {
            return e;
        }
        // `{ const (recv) = make_ref(); (*recv).m(args) }`
        let (ty, loc) = (e.ty, e.loc);
        ir::Expr { kind: ir::ExprKind::Block(ir::Block { stmts, tail: Some(Box::new(e)), ty }), ty, loc }
    }

    pub(super) fn method_call_inner(
        &mut self,
        base: &ast::Expr,
        name: &ast::Ident,
        args: &[ast::Arg],
        span: Span,
    ) -> ir::Expr {
        let loc = self.loc(span);
        // `Point.new(...)`, `T.default()`: an associated function (or a
        // method called with an explicit `self` argument).
        if let Some(t) = self.type_path(base) {
            return self.assoc_call(t, name, args, span);
        }
        // `Ord.cmp(a, b)`: a trait method by path.
        if let Some(tid) = self.trait_named(base) {
            return self.trait_path_call(tid, name, args, span);
        }
        let Some(recv) = self.receiver(base) else {
            self.skip_args(Some(args));
            return error_expr(loc);
        };
        let recv = self.through_borrows(recv, base);
        let mut slot = Some(recv);
        if let Some(e) = self.std_method(&mut slot, base, name, args, span) {
            return e;
        }
        let mut recv = slot.unwrap();
        // Methods of the boxed value ([mem.box]).
        recv = match recv {
            Recv::Place(mut p, mut t) => {
                self.deref_place(&mut p, &mut t);
                Recv::Place(p, t)
            }
            Recv::Value(v) => Recv::Value(self.auto_deref(v)),
        };
        let rt = match &recv {
            Recv::Place(_, t) => *t,
            Recv::Value(v) => v.ty,
        };
        // Inherent methods take precedence over trait methods ([expr.method]).
        let inherent = self
            .g
            .methods(self.g.nominal_template(self.resolve(rt)))
            .is_some_and(|m| m.contains_key(&name.name));
        if !inherent {
            let before = self.g.diags.error_count();
            if let Some((f, known)) = self.trait_method(rt, &name.name, Some(name.span)) {
                return self.method_with(f, known, recv, base, name, args, span);
            }
            if self.g.diags.error_count() > before {
                // Ambiguous (E0720): reported.
                self.skip_args(Some(args));
                return error_expr(self.loc(span));
            }
        }
        let mut slot = Some(recv);
        if !inherent {
            if let Some(e) = self.builtin_receiver_call(&mut slot, rt, base, name, args, span) {
                return e;
            }
        }
        let recv = slot.unwrap();
        let known = self.receiver_binds(rt, name);
        let Some(idx) =
            self.user_method(rt, name).filter(|&idx| self.check_method_access(idx, name).is_some())
        else {
            self.skip_args(Some(args));
            return error_expr(loc);
        };
        self.method_with(idx, known, recv, base, name, args, span)
    }

    /// The trait a call's base names (`Ord` in `Ord.cmp(a, b)`), unless a
    /// local shadows it.
    fn trait_named(&self, base: &ast::Expr) -> Option<u32> {
        let A::Name(id) = &base.kind else { return None };
        if self.lookup(&id.name).is_some() {
            return None;
        }
        match self.g.items.get(&id.name).copied() {
            Some(Item::Trait(tid)) => Some(tid),
            _ => None,
        }
    }

    /// The receiver of a method call: a place, an element reached through
    /// `index_mut`, or a value. None (reported) if the place is invalid.
    fn receiver(&mut self, base: &ast::Expr) -> Option<Recv> {
        if self.is_place_expr(base) {
            self.place(base).map(|(p, t)| Recv::Place(p, t))
        } else if self.mut_index_root(base) {
            // `arena[id].name.push_str(s)`: the element through `index_mut`.
            let saved = self.assign_lets.replace(Vec::new());
            let r = self.place(base);
            let lets = std::mem::replace(&mut self.assign_lets, saved).unwrap();
            self.recv_let.extend(lets);
            r.map(|(p, t)| Recv::Place(p, t))
        } else {
            Some(Recv::Value(self.expr(base)))
        }
    }

    /// Methods of a borrowed value act on what it borrows ([expr.method]).
    fn through_borrows(&mut self, recv: Recv, base: &ast::Expr) -> Recv {
        match recv {
            Recv::Place(mut p, mut t) if matches!(self.resolve(t), Ty::Ref(_)) => {
                while let Some(Ty::Ref(r)) = Some(self.resolve(t)) {
                    p.path.push(ir::Proj::Deref);
                    t = self.g.refs[r as usize].0;
                }
                Recv::Place(p, t)
            }
            // A `mut ref` result can receive a `mut self` call: it is held
            // in a hidden local whose target is the receiver place.
            Recv::Value(v)
                if matches!(self.resolve(v.ty), Ty::Ref(r) if self.g.refs[r as usize].1
                    && !matches!(self.resolve(self.g.refs[r as usize].0), Ty::Ref(_))) =>
            {
                let Ty::Ref(r) = self.resolve(v.ty) else { unreachable!() };
                let inner = self.g.refs[r as usize].0;
                let (tmp, stmt) = self.hold(v, base.span);
                self.recv_let.push(stmt);
                Recv::Place(ir::Place { root: ir::Root::Local(tmp), path: vec![ir::Proj::Deref] }, inner)
            }
            Recv::Value(v) if matches!(self.resolve(v.ty), Ty::Ref(_)) => {
                let mut v = v;
                while matches!(self.resolve(v.ty), Ty::Ref(_)) {
                    v = self.deref_value(v);
                }
                Recv::Value(v)
            }
            r => r,
        }
    }

    /// Methods the compiler provides for floats, `str` and the prelude's
    /// `Option`/`Result`. For any other type, None, leaving the receiver
    /// in `slot`.
    fn builtin_receiver_call(
        &mut self,
        slot: &mut Option<Recv>,
        rt: Ty,
        base: &ast::Expr,
        name: &ast::Ident,
        args: &[ast::Arg],
        span: Span,
    ) -> Option<ir::Expr> {
        if matches!(self.resolve(rt), Ty::Float(_)) || self.class_of(rt) == Some(Class::Float) {
            let v = self.recv_value(slot.take().unwrap(), base);
            return Some(self.float_call(v, name, args, span));
        }
        if self.resolve(rt) == Ty::Str {
            let v = self.recv_value(slot.take().unwrap(), base);
            return Some(self.str_call(v, name, args, span));
        }
        if self.generic_of(rt).is_some() {
            let v = self.recv_value(slot.take().unwrap(), base);
            return Some(self.prelude_method(v, name, args, span));
        }
        None
    }

    /// For a method of a generic type: the impl's parameters the
    /// receiver's type arguments bind.
    fn receiver_binds(&mut self, rt: Ty, name: &ast::Ident) -> Vec<(u32, Ty)> {
        let rt_r = self.resolve(rt);
        let tpl = self.g.nominal_template(rt_r);
        let mut binds = Vec::new();
        if let Some(&f) = self.g.methods(tpl).and_then(|m| m.get(&name.name)) {
            let info = &self.g.fns[f];
            if let Some(owner) = info.owner {
                self.g.match_ty(owner, rt_r, &info.generics, &mut binds);
            }
        }
        binds
    }

    /// The inherent method `name` of `rt`'s type, or None (reported).
    fn user_method(&mut self, rt: Ty, name: &ast::Ident) -> Option<usize> {
        match self.g.nominal_template(self.resolve(rt)) {
            Ty::Error => None,
            Ty::Enum(eid) => self.enum_method(eid, rt, name),
            Ty::Struct(sid) => self.struct_method(sid, name),
            Ty::Slice(_) if self.g.slice_methods.contains_key(&name.name) => {
                Some(self.g.slice_methods[&name.name])
            }
            other => {
                self.no_method(other, name);
                None
            }
        }
    }

    /// E0403 for a method `rt` does not have. If a trait that `rt`
    /// implements without an `impl` block (tuples, arrays and boxes,
    /// [trait.builtin]) declares it, stage0 knows the type has the method but
    /// has nothing to call (E0200), as for a call through a bound.
    fn no_method(&mut self, rt: Ty, name: &ast::Ident) {
        use Lang as L;
        let traits: Vec<(Lang, u32)> =
            [L::PartialEq, L::PartialOrd, L::Ord, L::Clone, L::Debug, L::Display, L::Hash]
                .into_iter()
                .filter_map(|l| self.g.lang_trait(l).map(|tid| (l, tid)))
                .collect();
        let builtin = traits.into_iter().find(|&(l, tid)| {
            self.g.traits[tid as usize].methods.iter().any(|(n, _)| *n == name.name)
                && self.g.builtin_impl(rt, l) == Some(true)
        });
        let t = self.show(rt);
        match builtin {
            Some((_, tid)) => {
                let tr = self.g.traits[tid as usize].decl.name.name.clone();
                let msg = format!(
                    "stage0 cannot call `{}.{}` for `{}`: the type has no implementation it can call",
                    tr, name.name, t
                );
                self.err("E0200", name.span, msg);
            }
            None => self.err("E0403", name.span, format!("the type `{}` has no method `{}`", t, name.name)),
        }
    }

    /// A method of enum `eid` (E0403 if there is none, or it is an
    /// associated function or `drop`).
    fn enum_method(&mut self, eid: u32, rt: Ty, name: &ast::Ident) -> Option<usize> {
        let tname = self.show(rt);
        match self.g.enums[eid as usize].methods.get(&name.name).copied() {
            Some(idx) if self.g.sigs[idx].has_self => Some(idx),
            Some(_) => {
                self.push(
                    Diagnostic::error(
                        "E0403",
                        name.span,
                        format!("`{}` is an associated function of `{}`, not a method", name.name, tname),
                    )
                    .with_help(format!("call it as `{}.{}(...)`", tname, name.name)),
                );
                None
            }
            None if name.name == "drop" && self.has_drop_impl(rt) => {
                self.push(
                    Diagnostic::error(
                        "E0403",
                        name.span,
                        format!("`drop` of `{}` cannot be called directly", tname),
                    )
                    .with_help("the compiler calls `drop` when the value is destroyed ([own.drop])"),
                );
                None
            }
            None => {
                self.err("E0403", name.span, format!("`{}` has no method `{}`", tname, name.name));
                None
            }
        }
    }

    /// A method of struct `sid` (E0403 if there is none, or it is an
    /// associated function, a field or `drop`).
    fn struct_method(&mut self, sid: u32, name: &ast::Ident) -> Option<usize> {
        let info = &self.g.structs[sid as usize];
        let tname = info.decl.name.name.clone();
        match info.methods.get(&name.name) {
            Some(&idx) if self.g.sigs[idx].has_self => Some(idx),
            Some(_) => {
                self.push(
                    Diagnostic::error(
                        "E0403",
                        name.span,
                        format!("`{}` is an associated function of `{}`, not a method", name.name, tname),
                    )
                    .with_help(format!("call it as `{}.{}(...)`", tname, name.name)),
                );
                None
            }
            None => {
                let mut d = Diagnostic::error(
                    "E0403",
                    name.span,
                    format!("`{}` has no method `{}`", tname, name.name),
                );
                if info.fields.iter().any(|f| f.name == name.name) {
                    d = d.with_help(format!("`{}` is a field; read it without parentheses", name.name));
                } else if name.name == "drop" && info.drop_fn.is_some() {
                    d = Diagnostic::error(
                        "E0403",
                        name.span,
                        format!("`drop` of `{}` cannot be called directly", tname),
                    )
                    .with_help("the compiler calls `drop` when the value is destroyed ([own.drop])");
                }
                self.push(d);
                None
            }
        }
    }

    /// Calls method `idx` on the receiver; `known` are the generic
    /// arguments the receiver's type determines.
    #[allow(clippy::too_many_arguments)]
    pub(super) fn method_with(
        &mut self,
        idx: usize,
        known: Vec<(u32, Ty)>,
        recv: Recv,
        base: &ast::Expr,
        name: &ast::Ident,
        args: &[ast::Arg],
        span: Span,
    ) -> ir::Expr {
        let loc = self.loc(span);
        if !self.g.sigs[idx].has_self {
            let msg = format!("`{}` is an associated function, not a method", name.name);
            self.err("E0403", name.span, msg);
            for a in args {
                self.expr(&a.value);
            }
            return error_expr(loc);
        }
        // A `mut self` receiver must be a mutable place.
        let recv = if self.g.sigs[idx].params[0].mode == ParamMode::Mut {
            match recv {
                // A slice method that modifies the elements needs a mutable
                // view ([types.slice]).
                Recv::Place(p, t) if matches!(self.resolve(t), Ty::Slice(_)) => {
                    let ir::Root::Local(l) = p.root else { unreachable!("a slice static") };
                    let mutable_view = p.path.is_empty()
                        && (matches!(self.locals[l].kind, LocalKind::Param(ParamMode::Mut))
                            || self.mut_views.contains(&l));
                    if !mutable_view {
                        self.push(
                            Diagnostic::error(
                                "E0503",
                                base.span,
                                format!("cannot call `{}` on `{}`: slice views are read-only", name.name, self.place_name(&p)),
                            )
                            .with_help("bind a mutable view with `mut ref v = xs[..]`, or pass one to a `mut` parameter"),
                        );
                        self.skip_args(Some(args));
                        return error_expr(loc);
                    }
                    self.capture(l, true);
                    Recv::Place(p, t)
                }
                Recv::Place(p, t) if matches!(p.root, ir::Root::Local(l) if self.locals[l].hidden) => {
                    Recv::Place(p, t)
                }
                Recv::Place(..) => {
                    let verb = if name.name == "index_mut" {
                        // `arena[id] = v`, `arena[id].x += 1`.
                        "modify an element of".to_string()
                    } else {
                        format!("call `{}` (which takes `mut self`) on", name.name)
                    };
                    match self.mutable_place(base, &verb) {
                        Some((mut p, mut t)) => {
                            self.deref_place(&mut p, &mut t);
                            Recv::Place(p, t)
                        }
                        None => {
                            self.skip_args(Some(args));
                            return error_expr(loc);
                        }
                    }
                }
                Recv::Value(_) => {
                    self.push(
                        Diagnostic::error(
                            "E0503",
                            base.span,
                            format!(
                                "`{}` takes `mut self`, but this receiver is a temporary value",
                                name.name
                            ),
                        )
                        .with_help("store the value in a `var` first"),
                    );
                    for a in args {
                        self.expr(&a.value);
                    }
                    return error_expr(loc);
                }
            }
        } else {
            recv
        };
        self.user_call_known(idx, &known, Some((recv, base.span)), args, span)
    }

    /// `x.sqrt()`, `a.min(b)`, ...: the built-in float methods.
    /// `s.len()`, `s.is_empty()`, `s.byte_at(i)`.
    pub(super) fn str_call(
        &mut self,
        recv: ir::Expr,
        name: &ast::Ident,
        args: &[ast::Arg],
        span: Span,
    ) -> ir::Expr {
        let loc = self.loc(span);
        let (f, arity, ty) = match name.name.as_str() {
            "len" => (ir::StrFn::Len, 0, Ty::Int(IntTy::Usize)),
            "is_empty" => (ir::StrFn::IsEmpty, 0, Ty::Bool),
            "byte_at" => (ir::StrFn::ByteAt, 1, Ty::Int(IntTy::U8)),
            _ => {
                self.skip_args(Some(args));
                self.push(
                    Diagnostic::error("E0403", name.span, format!("`str` has no method `{}`", name.name))
                        .with_help(
                            "stage0 supports `len`, `is_empty` and `byte_at`; the rest arrive in v0.06",
                        ),
                );
                return error_expr(loc);
            }
        };
        if args.len() != arity {
            self.skip_args(Some(args));
            let s = if arity == 1 { "" } else { "s" };
            let w = if args.len() == 1 { "was" } else { "were" };
            let msg = format!("`{}` takes {} argument{} but {} {} given", name.name, arity, s, args.len(), w);
            self.err("E0402", span, msg);
            return error_expr(loc);
        }
        let mut xs = vec![recv];
        for a in args {
            let usize_ty = Ty::Int(IntTy::Usize);
            let v = self.expr_hint(&a.value, Some(usize_ty));
            if !self.coerce(v.ty, usize_ty, a.value.span, "expected") {
                return error_expr(loc);
            }
            xs.push(v);
        }
        ir::Expr { kind: ir::ExprKind::StrCall(f, xs), ty, loc }
    }

    pub(super) fn float_call(
        &mut self,
        recv: ir::Expr,
        name: &ast::Ident,
        args: &[ast::Arg],
        span: Span,
    ) -> ir::Expr {
        let loc = self.loc(span);
        let Some(f) = FloatFn::from_name(&name.name) else {
            let msg = format!("the type `{}` has no method `{}`", self.show(recv.ty), name.name);
            let mut d = Diagnostic::error("E0403", name.span, msg);
            if matches!(name.name.as_str(), "powi" | "powf" | "to_string" | "parse") {
                d = d.with_help(format!("`{}` is not yet supported by stage0", name.name));
            }
            self.push(d);
            for a in args {
                self.expr(&a.value);
            }
            return error_expr(loc);
        };
        if !matches!(self.resolve(recv.ty), Ty::Float(_)) {
            // An unsuffixed literal: the method needs to know its type.
            self.push(
                Diagnostic::error(
                    "E0404",
                    recv.loc.span,
                    "the float type of this value must be known to call a method",
                )
                .with_help("add a suffix such as `2.0f64`, or give the value a type"),
            );
            return error_expr(loc);
        }
        if args.len() != f.arity() {
            for a in args {
                self.expr(&a.value);
            }
            let s = if f.arity() == 1 { "" } else { "s" };
            let n = if args.len() == 1 { "was" } else { "were" };
            self.err(
                "E0402",
                span,
                format!("`{}` takes {} argument{} but {} {} given", name.name, f.arity(), s, args.len(), n),
            );
            return error_expr(loc);
        }
        let mut vals = vec![recv];
        for a in args {
            if let Some(l) = &a.label {
                self.err("E0430", l.span, format!("argument label `{}` does not match a parameter", l.name));
            }
            let v = self.expr(&a.value);
            let rt = vals[0].ty;
            self.coerce(v.ty, rt, a.value.span, "expected");
            vals.push(v);
        }
        let ty = if f.returns_bool() { Ty::Bool } else { vals[0].ty };
        ir::Expr { kind: ir::ExprKind::FloatCall(f, vals), ty, loc }
    }

    /// Whether `t` has a `Drop` implementation.
    pub(super) fn has_drop_impl(&self, t: Ty) -> bool {
        match self.resolve(t) {
            Ty::Struct(s) => self.g.structs[s as usize].drop_fn.is_some(),
            Ty::Enum(e) => self.g.enums[e as usize].drop_fn.is_some(),
            _ => false,
        }
    }

    /// The IR expression reading a place.
    pub(super) fn place_expr(&mut self, p: &ir::Place, loc: Loc) -> ir::Expr {
        let (mut e, mut t) = match p.root {
            ir::Root::Local(id) => (ir::ExprKind::Local(id), self.locals[id].ty),
            ir::Root::Static(i) => {
                let t = self.g.eval_static(i).map(|(t, _)| t).unwrap_or(Ty::Error);
                (ir::ExprKind::Static(i), t)
            }
        };
        for pr in &p.path {
            let base = Box::new(ir::Expr { kind: e, ty: t, loc });
            match pr {
                ir::Proj::Field(i) => {
                    let i = *i;
                    t = match self.resolve(t) {
                        Ty::Struct(s) => self.g.structs[s as usize].fields[i as usize].ty,
                        Ty::Tuple(id) => self.g.tuples[id as usize][i as usize],
                        Ty::Enum(en) => {
                            let (v, f) = ir::decode_variant_field(i);
                            self.g.enums[en as usize].variants[v as usize].fields[f as usize].ty
                        }
                        _ => Ty::Error,
                    };
                    e = ir::ExprKind::Field(base, i);
                }
                ir::Proj::Index(idx, _) => {
                    t = self.elem_of(t).unwrap_or(Ty::Error);
                    e = ir::ExprKind::Index(base, idx.clone());
                }
                ir::Proj::Deref => {
                    t = self.deref_target(t).unwrap_or(Ty::Error);
                    e = ir::ExprKind::Deref(base);
                }
            }
        }
        ir::Expr { kind: e, ty: t, loc }
    }
}
