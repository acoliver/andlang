//! Finishing a function: defaulting type variables, zonking, and the checked IR.

use super::*;

impl<'g, 'a> FnChecker<'g, 'a> {
    // ------------------------------------------------------------ finishing

    /// Resolves every inference variable in the function (unconstrained
    /// literals default to `i64` / `f64`), checks literal ranges and the
    /// remaining type-dependent rules, and records the locals.
    pub(super) fn finish(&mut self, f: &mut ir::Function) {
        let mut body =
            std::mem::replace(&mut f.body, ir::Block { stmts: Vec::new(), tail: None, ty: Ty::Unit });
        self.zonk_block(&mut body);
        f.body = body;
        for (ty, span) in std::mem::take(&mut self.ignored_results) {
            if matches!(self.generic_of(ty), Some((_, ir::Generic::Result, _))) {
                self.push(
                    Diagnostic::warning("W1001", span, "this `Result` is ignored; its error is lost")
                        .with_help(
                            "handle it with `match` or `?`, or discard it explicitly: `const _ = ...`",
                        ),
                );
            }
        }
        f.loops = self.n_loops;
        let mut locals = Vec::new();
        let mut reported_locals = Vec::new();
        for i in 0..self.locals.len() {
            let ty = self.final_ty(self.locals[i].ty);
            let uninferred = std::mem::take(&mut self.uninferred);
            let reported = uninferred.iter().any(|&u| self.final_ty(u) == ty);
            self.uninferred = uninferred;
            if !self.g.concrete(ty) && ty != Ty::Error && !self.contains_error(ty) && !reported {
                let name = self.locals[i].name.clone();
                let decl = self.locals[i].decl;
                self.push(
                    Diagnostic::error("E0404", decl, format!("the type of `{}` cannot be inferred", name))
                        .with_help(format!("add a type: `var {}: i64`", name)),
                );
                reported_locals.push(ty);
            }
            let l = &self.locals[i];
            locals.push(ir::Local {
                name: l.name.clone(),
                ty,
                kind: l.kind,
                decl: l.decl,
                pattern: l.pattern,
                ref_temporary: l.ref_temporary,
                iterates: l.iterates,
            });
        }
        f.locals = locals;
        self.report_uninferred(&reported_locals);
    }

    /// An unresolved expression can be the only evidence of an unknown type.
    /// Prefer existing variant and binding sites, even when the variable is nested.
    fn report_uninferred(&mut self, locals: &[Ty]) {
        if self.pending_inference.is_empty() {
            return;
        }
        let mut reported = std::collections::HashSet::new();
        for &ty in self.uninferred.iter().chain(locals) {
            self.any_infer(ty, &mut |v| {
                reported.insert(v);
                false
            });
        }
        for (tys, diagnostic) in std::mem::take(&mut self.pending_inference) {
            let mut missing = false;
            for ty in tys {
                self.any_infer(ty, &mut |v| {
                    missing |= reported.insert(v);
                    false
                });
            }
            if missing {
                self.push(diagnostic);
            }
        }
    }

    pub(super) fn final_ty(&mut self, t: Ty) -> Ty {
        let r = self.resolve(t);
        if let Ty::Tuple(id) = r {
            let elems: Vec<Ty> =
                self.g.tuples[id as usize].clone().into_iter().map(|e| self.final_ty(e)).collect();
            return self.g.intern_tuple(elems);
        }
        if let Some((_, g, args)) = self.generic_of(r) {
            let args: Vec<Ty> = args.into_iter().map(|a| self.final_ty(a)).collect();
            return self.g.instance(g, args);
        }
        if matches!(r, Ty::Struct(_) | Ty::Enum(_)) {
            return self.final_nominal(r);
        }
        match r {
            Ty::Array(a) => {
                let (e, n) = self.g.arrays[a as usize];
                let e = self.final_ty(e);
                return self.g.intern_array(e, n);
            }
            Ty::Slice(s) => {
                let e = self.final_ty(self.g.slices[s as usize]);
                return self.g.intern_slice(e);
            }
            Ty::Boxed(b) => {
                let e = self.final_ty(self.g.boxes[b as usize]);
                return self.g.intern_box(e);
            }
            Ty::Ref(r) => {
                let (t, m) = self.g.refs[r as usize];
                let t = self.final_ty(t);
                return self.g.intern_ref(t, m);
            }
            Ty::Ptr(r) => {
                let (t, m) = self.g.refs[r as usize];
                let t = self.final_ty(t);
                return self.g.intern_ptr(t, m);
            }
            Ty::Fn(f) => {
                let ft = self.g.fn_types[f as usize].clone();
                let params = ft.params.iter().map(|&(m, t)| (m, self.final_ty(t))).collect();
                let ret = self.final_ty(ft.ret);
                return self.g.intern_fn(ir::FnTy { params, ret, c_abi: ft.c_abi });
            }
            _ => {}
        }
        if let Ty::Infer(v) = r {
            let d = match self.vars[v as usize].class {
                Class::Int | Class::Num => Ty::Int(IntTy::I64),
                Class::Float => Ty::Float(FloatTy::F64),
                Class::Any => return r,
            };
            self.vars[v as usize].binding = Some(d);
            return d;
        }
        r
    }

    /// Whether a type contains an error type (already reported).
    /// Whether a final type argument can specialize a generic function:
    /// fully known, without parameters of the template being checked.
    pub(super) fn instantiable(&self, t: Ty) -> bool {
        !self.g.has_params(t) && !self.contains_error(t) && self.g.concrete(t)
    }

    pub(super) fn contains_error(&self, t: Ty) -> bool {
        match self.resolve(t) {
            Ty::Error => true,
            Ty::Tuple(id) => self.g.tuples[id as usize].iter().any(|&e| self.contains_error(e)),
            Ty::Array(a) => self.contains_error(self.g.arrays[a as usize].0),
            Ty::Slice(s) => self.contains_error(self.g.slices[s as usize]),
            Ty::Boxed(b) => self.contains_error(self.g.boxes[b as usize]),
            Ty::Ref(r) | Ty::Ptr(r) => self.contains_error(self.g.refs[r as usize].0),
            Ty::Fn(f) => {
                let ft = &self.g.fn_types[f as usize];
                self.contains_error(ft.ret) || ft.params.iter().any(|&(_, t)| self.contains_error(t))
            }
            Ty::Enum(e) => self.g.enums[e as usize]
                .generic
                .as_ref()
                .is_some_and(|(_, a)| a.iter().any(|&x| self.contains_error(x))),
            _ => false,
        }
    }

    /// Resolves the types in a pattern; `t` is the type of the value it
    /// matches. Enum indices follow the final instances of `Option` and
    /// `Result`.
    pub(super) fn zonk_pat(&mut self, p: &mut ir::Pat, t: Ty) {
        let t = self.final_ty(t);
        match p {
            ir::Pat::Variant(eid, v, fs) => {
                if let Ty::Enum(n) = t {
                    *eid = n;
                }
                let tys: Vec<Ty> =
                    self.g.enums[*eid as usize].variants[*v as usize].fields.iter().map(|f| f.ty).collect();
                for (i, sp) in fs {
                    self.zonk_pat(sp, tys[*i as usize]);
                }
            }
            ir::Pat::Struct(sid, fs) => {
                let tys: Vec<Ty> = self.g.structs[*sid as usize].fields.iter().map(|f| f.ty).collect();
                for (i, sp) in fs {
                    self.zonk_pat(sp, tys[*i as usize]);
                }
            }
            ir::Pat::Tuple(ps) => {
                if let Ty::Tuple(id) = t {
                    let tys = self.g.tuples[id as usize].clone();
                    for (sp, et) in ps.iter_mut().zip(tys) {
                        self.zonk_pat(sp, et);
                    }
                }
            }
            ir::Pat::Bind(_, Some(sub)) => self.zonk_pat(sub, t),
            ir::Pat::Deref(sub) => {
                if let Ty::Ref(r) = t {
                    let inner = self.g.refs[r as usize].0;
                    self.zonk_pat(sub, inner);
                }
            }
            ir::Pat::Or(ps) => {
                for sp in ps {
                    self.zonk_pat(sp, t);
                }
            }
            _ => {}
        }
    }

    /// Resolves the types of a block's expressions and of the block.
    pub(super) fn zonk_block(&mut self, b: &mut ir::Block) {
        b.for_each_expr_mut(&mut |e| self.zonk(e));
        self.zonk_block_ty(b);
    }

    /// The type of block `b` and of the `defer` blocks in it: the IR walker
    /// reaches the blocks' expressions, not the blocks.
    fn zonk_block_ty(&mut self, b: &mut ir::Block) {
        for s in &mut b.stmts {
            if let ir::Stmt::Defer(d) = s {
                self.zonk_block_ty(d);
            }
        }
        b.ty = self.final_ty(b.ty);
    }

    /// Replaces inference variables in `e` with their final types and
    /// checks what needed them: literal ranges, generic calls ([types.infer]).
    /// The children are visited by the IR walker, in evaluation order
    /// ([expr.order]); the work for `e` itself comes before them (a variant,
    /// reported before its fields) or after (everything else).
    pub(super) fn zonk(&mut self, e: &mut ir::Expr) {
        e.ty = self.final_ty(e.ty);
        if let ir::ExprKind::Variant(..) = e.kind {
            self.zonk_variant(e);
        }
        e.for_each_child_mut(&mut |c| self.zonk(c));
        match e.kind {
            ir::ExprKind::Int(..) | ir::ExprKind::FloatLit(..) => self.zonk_literal(e),
            ir::ExprKind::GenericCall(..) => self.zonk_generic_call(e),
            _ => self.zonk_node(e),
        }
        self.zonk_unresolved_value(e);
    }

    /// The types and checks of `e` itself, after its children.
    fn zonk_node(&mut self, e: &mut ir::Expr) {
        let (ty, span) = (e.ty, e.loc.span);
        match &mut e.kind {
            ir::ExprKind::Unary(UnOp::Neg | UnOp::WrappingNeg, _) => self.unsigned_neg(ty, span),
            ir::ExprKind::If(_, t, el) => {
                self.zonk_block_ty(t);
                if let Some(el) = el {
                    self.zonk_block_ty(el);
                }
            }
            ir::ExprKind::Block(b)
            | ir::ExprKind::Loop(_, b)
            | ir::ExprKind::While(_, _, b)
            | ir::ExprKind::For { body: b, .. }
            | ir::ExprKind::ForEach { body: b, .. } => self.zonk_block_ty(b),
            ir::ExprKind::Call(_, args)
            | ir::ExprKind::Intrinsic(_, args)
            | ir::ExprKind::CallValue(_, args) => self.zonk_view_places(args),
            ir::ExprKind::Format(parts) | ir::ExprKind::Panic(parts) | ir::ExprKind::Print(_, parts) => {
                self.zonk_fmt_parts(parts, span)
            }
            ir::ExprKind::SizeOf(t, _) => *t = self.final_ty(*t),
            ir::ExprKind::Match { scrutinee, arms, .. } => {
                let st = scrutinee.ty;
                for a in arms {
                    self.zonk_pat(&mut a.pat, st);
                }
            }
            ir::ExprKind::Is(x, p, _) => {
                let st = x.ty;
                self.zonk_pat(p, st);
            }
            _ => {}
        }
    }

    /// Any typed value that survives checking needs a concrete representation
    /// before lowering. Keep variant and generic-call diagnostics at their
    /// specific locations, and leave template parameters alone.
    fn zonk_unresolved_value(&mut self, e: &ir::Expr) {
        if matches!(e.kind, ir::ExprKind::Variant(..) | ir::ExprKind::GenericCall(..)) {
            return;
        }
        let ty = e.ty;
        if self.g.concrete(ty) || self.contains_error(ty) {
            return;
        }
        let msg = format!("the type of this `{}` cannot be inferred", self.show(ty));
        self.pending_inference.push((
            vec![ty],
            Diagnostic::error("E0404", e.loc.span, msg).with_help("add a type annotation to this expression"),
        ));
    }

    /// `-x` of an unsigned type, known once the type is final.
    fn unsigned_neg(&mut self, ty: Ty, span: Span) {
        if let Ty::Int(t) = ty {
            if !t.signed() {
                self.push(Diagnostic::error(
                    "E0405",
                    span,
                    format!("the operator `-` is not defined for the unsigned type `{}`", t.name()),
                ));
            }
        }
    }

    /// The index expressions of a `mut` view's place are copies of those in
    /// the view's base (`mut_view`), already checked there: they need their
    /// final types too, but not a second report. The IR walker skips them,
    /// so that the other passes see each index once.
    fn zonk_view_places(&mut self, args: &mut [CallArg]) {
        for a in args {
            if let CallArg::MutView(_, p, _) = a {
                let reported = self.g.diags.items.len();
                let pending = self.pending_inference.len();
                p.for_each_index_mut(&mut |i| self.zonk(i));
                self.pending_inference.truncate(pending);
                self.g.diags.items.truncate(reported);
            }
        }
    }

    /// A generic call becomes a call of its instance ([gen.compile]).
    fn zonk_generic_call(&mut self, e: &mut ir::Expr) {
        let ir::ExprKind::GenericCall(f, tys, args) = &mut e.kind else { unreachable!() };
        self.zonk_view_places(args);
        for t in tys.iter_mut() {
            *t = self.final_ty(*t);
        }
        let (f, tys) = (*f, tys.clone());
        let ok = self.check_call_bounds(f, &tys, e.loc.span);
        // In a template, a call that depends on its parameters stays
        // generic; otherwise it calls a specialized instance. Arguments
        // left uninferred after an error (a call of an unknown function)
        // make no instance: its body would see the caller's variables.
        if !ok {
            return;
        }
        if tys.iter().all(|&t| self.instantiable(t)) {
            let target = self.g.instantiate(f, tys, e.loc.span);
            let ir::ExprKind::GenericCall(_, _, args) = std::mem::replace(&mut e.kind, ir::ExprKind::Unit)
            else {
                unreachable!()
            };
            e.kind = ir::ExprKind::Call(target, args);
        } else {
            let unresolved: Vec<_> =
                tys.into_iter().filter(|&t| !self.g.concrete(t) && !self.contains_error(t)).collect();
            if !unresolved.is_empty() {
                let name = &self.g.fns[f].decl.name.name;
                let msg = format!("the type arguments of `{name}` cannot be inferred");
                let diagnostic = Diagnostic::error("E0404", e.loc.span, msg)
                    .with_help("provide the generic type arguments explicitly");
                self.pending_inference.push((unresolved, diagnostic));
            }
        }
    }

    /// A variant's enum is the final instance of its type, which must be
    /// known.
    fn zonk_variant(&mut self, e: &mut ir::Expr) {
        let ir::ExprKind::Variant(eid, _, _) = &mut e.kind else { unreachable!() };
        match e.ty {
            Ty::Enum(n) => *eid = n,
            Ty::Error => {}
            _ => unreachable!("variant of a non-enum type"),
        }
        if !self.g.concrete(e.ty) && !self.contains_error(e.ty) {
            self.uninferred.push(e.ty);
            let msg = format!("the type of this `{}` cannot be inferred", self.show(e.ty));
            self.push(
                Diagnostic::error("E0404", e.loc.span, msg)
                    .with_help("add a type annotation: `const x: T? = None`"),
            );
        }
    }

    /// Integer and float literals: their final type must hold them.
    fn zonk_literal(&mut self, e: &mut ir::Expr) {
        match &mut e.kind {
            ir::ExprKind::Int(v) => {
                if let Ty::Int(t) = e.ty {
                    if *v < 0 && !t.signed() {
                        self.push(Diagnostic::error(
                            "E0405",
                            e.loc.span,
                            format!("the operator `-` is not defined for the unsigned type `{}`", t.name()),
                        ));
                    } else if *v < t.min() || *v > t.max() {
                        let msg = format!("the literal `{}` does not fit in `{}`", v, t.name());
                        self.push(Diagnostic::error("E0105", e.loc.span, msg).with_help(format!(
                            "the range of `{}` is {} to {}",
                            t.name(),
                            t.min(),
                            t.max()
                        )));
                    }
                }
            }
            ir::ExprKind::FloatLit(text) => {
                let t = match e.ty {
                    Ty::Float(t) => t,
                    _ => FloatTy::F64,
                };
                match parse_float(text, t) {
                    Some(v) => e.kind = ir::ExprKind::Float(v),
                    None => {
                        let span = e.loc.span;
                        self.err("E0105", span, format!("the literal does not fit in `{}`", t.name()));
                        e.kind = ir::ExprKind::Float(0.0);
                    }
                }
            }
            _ => unreachable!("`zonk` sends only its own kinds to `zonk_literal`"),
        }
    }
}
