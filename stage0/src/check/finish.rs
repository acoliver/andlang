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
        f.loops = self.n_loops;
        let mut locals = Vec::new();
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
            }
            let l = &self.locals[i];
            locals.push(ir::Local {
                name: l.name.clone(),
                ty,
                kind: l.kind,
                decl: l.decl,
                pattern: l.pattern,
            });
        }
        f.locals = locals;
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
                return self.g.intern_fn(ir::FnTy { params, ret });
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

    pub(super) fn zonk_arg(&mut self, a: &mut CallArg) {
        match a {
            CallArg::Borrow(v) | CallArg::Take(v) => self.zonk(v),
            CallArg::MutView(v, p, _) => {
                self.zonk(v);
                // The place's index expressions are copies of those in the
                // view's base (`mut_view`), already checked there: they
                // need their final types too, but not a second report.
                let reported = self.g.diags.items.len();
                self.zonk_place(p);
                self.g.diags.items.truncate(reported);
            }
            CallArg::Mut(p, _) => self.zonk_place(p),
        }
    }

    /// Zonks the index expressions of a place.
    pub(super) fn zonk_place(&mut self, p: &mut ir::Place) {
        for pr in &mut p.path {
            if let ir::Proj::Index(i, _) = pr {
                self.zonk(i);
            }
        }
    }

    pub(super) fn zonk_block(&mut self, b: &mut ir::Block) {
        for s in &mut b.stmts {
            match s {
                ir::Stmt::Let(_, Some(e)) | ir::Stmt::Expr(e) => self.zonk(e),
                ir::Stmt::Assign(p, e) | ir::Stmt::CompoundAssign(p, _, e, _) => {
                    self.zonk_place(p);
                    self.zonk(e);
                }
                ir::Stmt::LetRef(_, p) => self.zonk_place(p),
                ir::Stmt::Defer(b) => self.zonk_block(b),
                ir::Stmt::Let(_, None) => {}
            }
        }
        if let Some(t) = &mut b.tail {
            self.zonk(t);
        }
        b.ty = self.final_ty(b.ty);
    }

    /// Replaces inference variables in `e` with their final types and
    /// checks what needed them: literal ranges, generic calls ([types.infer]).
    pub(super) fn zonk(&mut self, e: &mut ir::Expr) {
        e.ty = self.final_ty(e.ty);
        match &mut e.kind {
            ir::ExprKind::Int(..) | ir::ExprKind::FloatLit(..) => self.zonk_literal(e),
            ir::ExprKind::Unary(..)
            | ir::ExprKind::Binary(..)
            | ir::ExprKind::Convert(..)
            | ir::ExprKind::Exit(..)
            | ir::ExprKind::If(..)
            | ir::ExprKind::Block(..)
            | ir::ExprKind::Loop(..)
            | ir::ExprKind::While(..)
            | ir::ExprKind::For { .. } => self.zonk_control(e),
            ir::ExprKind::GenericCall(..)
            | ir::ExprKind::Closure { .. }
            | ir::ExprKind::CallValue(..)
            | ir::ExprKind::Call(..)
            | ir::ExprKind::Intrinsic(..)
            | ir::ExprKind::Format(..)
            | ir::ExprKind::Panic(..)
            | ir::ExprKind::Tuple(..)
            | ir::ExprKind::FloatCall(..)
            | ir::ExprKind::StrCall(..)
            | ir::ExprKind::Print(..) => self.zonk_call(e),
            ir::ExprKind::Array(..)
            | ir::ExprKind::Repeat(..)
            | ir::ExprKind::Slice { .. }
            | ir::ExprKind::ForEach { .. }
            | ir::ExprKind::Field(..)
            | ir::ExprKind::Tag(..)
            | ir::ExprKind::FromTag(..)
            | ir::ExprKind::Temp(..)
            | ir::ExprKind::PtrCast(..)
            | ir::ExprKind::Deref(..)
            | ir::ExprKind::SizeOf(..)
            | ir::ExprKind::Index(..)
            | ir::ExprKind::Move(..)
            | ir::ExprKind::Take(..)
            | ir::ExprKind::AddrOf(..)
            | ir::ExprKind::Struct(..) => self.zonk_data(e),
            ir::ExprKind::Variant(..) | ir::ExprKind::Match { .. } | ir::ExprKind::Is(..) => {
                self.zonk_enum(e)
            }
            ir::ExprKind::Break(_, Some(v)) | ir::ExprKind::Return(Some(v)) => self.zonk(v),
            ir::ExprKind::FnRef(_) => {}
            ir::ExprKind::Float(_)
            | ir::ExprKind::Char(_)
            | ir::ExprKind::Bool(_)
            | ir::ExprKind::Str(_)
            | ir::ExprKind::Unit
            | ir::ExprKind::Local(_)
            | ir::ExprKind::Static(_)
            | ir::ExprKind::Break(_, None)
            | ir::ExprKind::Return(None)
            | ir::ExprKind::Continue(_) => {}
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

    /// Operators, blocks, branches and loops.
    fn zonk_control(&mut self, e: &mut ir::Expr) {
        match &mut e.kind {
            ir::ExprKind::Unary(op, x) => {
                self.zonk(x);
                if let (UnOp::Neg, Ty::Int(t)) = (*op, e.ty) {
                    if !t.signed() {
                        self.push(Diagnostic::error(
                            "E0405",
                            e.loc.span,
                            format!("the operator `-` is not defined for the unsigned type `{}`", t.name()),
                        ));
                    }
                }
            }
            ir::ExprKind::Binary(_, l, r) => {
                self.zonk(l);
                self.zonk(r);
            }
            ir::ExprKind::Convert(_, x) | ir::ExprKind::Exit(x) => self.zonk(x),
            ir::ExprKind::If(c, t, el) => {
                self.zonk(c);
                self.zonk_block(t);
                if let Some(el) = el {
                    self.zonk_block(el);
                }
            }
            ir::ExprKind::Block(b) | ir::ExprKind::Loop(_, b) => self.zonk_block(b),
            ir::ExprKind::While(_, c, b) => {
                self.zonk(c);
                self.zonk_block(b);
            }
            ir::ExprKind::For { start, end, body, .. } => {
                self.zonk(start);
                self.zonk(end);
                self.zonk_block(body);
            }
            _ => unreachable!("`zonk` sends only its own kinds to `zonk_control`"),
        }
    }

    /// Calls; a generic call becomes a call of its instance ([gen.compile]).
    fn zonk_call(&mut self, e: &mut ir::Expr) {
        match &mut e.kind {
            ir::ExprKind::GenericCall(f, tys, args) => {
                for a in args.iter_mut() {
                    self.zonk_arg(a);
                }
                for t in tys.iter_mut() {
                    *t = self.final_ty(*t);
                }
                let (f, tys) = (*f, tys.clone());
                let ok = self.check_call_bounds(f, &tys, e.loc.span);
                // In a template, a call that depends on its parameters stays
                // generic; otherwise it calls a specialized instance.
                if ok && !tys.iter().any(|&t| self.g.has_params(t) || self.contains_error(t)) {
                    let target = self.g.instantiate(f, tys, e.loc.span);
                    let ir::ExprKind::GenericCall(_, _, args) =
                        std::mem::replace(&mut e.kind, ir::ExprKind::Unit)
                    else {
                        unreachable!()
                    };
                    e.kind = ir::ExprKind::Call(target, args);
                }
            }
            ir::ExprKind::Closure { body, .. } => self.zonk(body),
            ir::ExprKind::CallValue(c, args) => {
                self.zonk(c);
                for a in args {
                    self.zonk_arg(a);
                }
            }
            ir::ExprKind::Call(_, args) | ir::ExprKind::Intrinsic(_, args) => {
                for a in args {
                    self.zonk_arg(a);
                }
            }
            ir::ExprKind::Format(parts) => {
                for p in parts.iter_mut() {
                    p.for_each_expr_mut(&mut |v| self.zonk(v));
                }
                self.zonk_fmt_parts(parts, e.loc.span);
            }
            ir::ExprKind::Panic(parts) => {
                for p in parts.iter_mut() {
                    p.for_each_expr_mut(&mut |v| self.zonk(v));
                }
                self.zonk_fmt_parts(parts, e.loc.span);
            }
            ir::ExprKind::Tuple(xs) | ir::ExprKind::FloatCall(_, xs) | ir::ExprKind::StrCall(_, xs) => {
                for v in xs {
                    self.zonk(v);
                }
            }
            ir::ExprKind::Print(_, parts) => {
                for p in parts.iter_mut() {
                    p.for_each_expr_mut(&mut |v| self.zonk(v));
                }
                self.zonk_fmt_parts(parts, e.loc.span);
            }
            _ => unreachable!("`zonk` sends only its own kinds to `zonk_call`"),
        }
    }

    /// Places, aggregates, slices and `for` sources.
    fn zonk_data(&mut self, e: &mut ir::Expr) {
        match &mut e.kind {
            ir::ExprKind::Array(xs) => {
                for v in xs {
                    self.zonk(v);
                }
            }
            ir::ExprKind::Repeat(x, _) => self.zonk(x),
            ir::ExprKind::Slice { base, lo, hi, .. } => {
                self.zonk(base);
                for b in [lo, hi].into_iter().flatten() {
                    self.zonk(b);
                }
            }
            ir::ExprKind::ForEach { src, body, .. } => {
                match src {
                    ir::IterSrc::Elems(p, _) => self.zonk_place(p),
                    ir::IterSrc::Chars(x)
                    | ir::IterSrc::Bytes(x)
                    | ir::IterSrc::CharIndices(x)
                    | ir::IterSrc::Lines(x) => self.zonk(x),
                    ir::IterSrc::Split(a, b) => {
                        self.zonk(a);
                        self.zonk(b);
                    }
                }
                self.zonk_block(body);
            }
            ir::ExprKind::Field(b, _)
            | ir::ExprKind::Tag(b, _)
            | ir::ExprKind::FromTag(_, b)
            | ir::ExprKind::Temp(b)
            | ir::ExprKind::PtrCast(b)
            | ir::ExprKind::Deref(b) => self.zonk(b),
            ir::ExprKind::SizeOf(t, _) => *t = self.final_ty(*t),
            ir::ExprKind::Index(b, i) => {
                self.zonk(b);
                self.zonk(i);
            }
            ir::ExprKind::Move(p) | ir::ExprKind::Take(p) | ir::ExprKind::AddrOf(p, _) => self.zonk_place(p),
            ir::ExprKind::Struct(_, fs) => {
                for (_, v) in fs {
                    self.zonk(v);
                }
            }
            _ => unreachable!("`zonk` sends only its own kinds to `zonk_data`"),
        }
    }

    /// Variants, `match` and `is`.
    fn zonk_enum(&mut self, e: &mut ir::Expr) {
        match &mut e.kind {
            ir::ExprKind::Variant(eid, _, fs) => {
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
                for (_, v) in fs {
                    self.zonk(v);
                }
            }
            ir::ExprKind::Match { scrutinee, arms, .. } => {
                self.zonk(scrutinee);
                let st = scrutinee.ty;
                for a in arms {
                    self.zonk_pat(&mut a.pat, st);
                    if let Some(g) = &mut a.guard {
                        self.zonk(g);
                    }
                    self.zonk(&mut a.body);
                }
            }
            ir::ExprKind::Is(x, p, _) => {
                self.zonk(x);
                let st = x.ty;
                self.zonk_pat(p, st);
            }
            _ => unreachable!("`zonk` sends only its own kinds to `zonk_enum`"),
        }
    }
}
