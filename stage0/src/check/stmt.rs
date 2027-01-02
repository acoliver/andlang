//! Blocks, statements, bindings and places ([stmt.*], [stmt.assign]).

use super::*;

// An expected type (even unit) does not turn a value block into a statement.
enum Tail {
    Value(Option<Ty>),
    Statement,
}

impl<'g, 'a> FnChecker<'g, 'a> {
    // ---------------------------------------------------------------- blocks

    pub(super) fn block(&mut self, b: &ast::Block) -> ir::Block {
        self.block_hint(b, None)
    }

    /// A block whose value is expected to have type `hint` (which guides
    /// `.Variant` and `None` in its tail).
    pub(super) fn block_hint(&mut self, b: &ast::Block, hint: Option<Ty>) -> ir::Block {
        self.block_mode(b, Tail::Value(hint))
    }

    pub(super) fn block_statement(&mut self, b: &ast::Block) -> ir::Block {
        self.block_mode(b, Tail::Statement)
    }

    fn block_mode(&mut self, b: &ast::Block, mode: Tail) -> ir::Block {
        self.scopes.push(Vec::new());
        let mut stmts = Vec::new();
        let mut tail = None;
        let mut diverges = false;
        let n = b.stmts.len();
        for (i, s) in b.stmts.iter().enumerate() {
            if let (Tail::Value(hint), ast::Stmt::Expr { expr, semi: false }) = (&mode, s) {
                if i + 1 == n {
                    tail = Some(Box::new(self.expr_hint(expr, *hint)));
                    continue;
                }
            }
            let first = stmts.len();
            self.stmt(s, &mut stmts);
            for stmt in &stmts[first..] {
                let ty = match stmt {
                    ir::Stmt::Let(_, Some(e)) | ir::Stmt::Assign(_, e) | ir::Stmt::Expr(e) => e.ty,
                    ir::Stmt::CompoundAssign(_, _, e, _) => e.ty,
                    ir::Stmt::Let(_, None) | ir::Stmt::LetRef(..) | ir::Stmt::Defer(_) => Ty::Unit,
                };
                if self.resolve(ty) == Ty::Never {
                    diverges = true;
                }
            }
        }
        self.scopes.pop();
        let ty = match &tail {
            _ if diverges => Ty::Never,
            Some(t) => t.ty,
            None => Ty::Unit,
        };
        ir::Block { stmts, tail, ty }
    }

    /// Type the whole expression without a result hint. Only a block
    /// statement passes statement context on to its own tail ([stmt.expr]).
    fn statement_expr(&mut self, expr: &ast::Expr) -> ir::Expr {
        let mut inner = expr;
        while let A::Paren(value) = &inner.kind {
            inner = value;
        }
        match &inner.kind {
            A::Block(b) => {
                let block = self.block_statement(b);
                ir::Expr { ty: block.ty, kind: ir::ExprKind::Block(block), loc: self.loc(expr.span) }
            }
            _ => {
                let e = self.expr(expr);
                // A later statement can still constrain a discarded value to Result.
                if matches!(self.resolve(e.ty), Ty::Infer(_) | Ty::Enum(_)) {
                    self.ignored_results.push((e.ty, expr.span));
                }
                e
            }
        }
    }

    /// In a closure expected to return unit, `=> e` means `=> { e; }`.
    pub(super) fn unit_closure_body(&mut self, body: &ast::Expr) -> ir::Expr {
        let e = self.statement_expr(body);
        if matches!(self.resolve(e.ty), Ty::Unit | Ty::Never | Ty::Error) {
            return e;
        }
        let loc = e.loc;
        let block = ir::Block { stmts: vec![ir::Stmt::Expr(e)], tail: None, ty: Ty::Unit };
        ir::Expr { kind: ir::ExprKind::Block(block), ty: Ty::Unit, loc }
    }

    /// Use the declared result, not a generic result instantiated as `()`.
    pub(super) fn function_block(&mut self, f: &ast::FnDecl, b: &ast::Block, ret: Ty) -> ir::Block {
        let unit_decl = matches!(f.ret, None | Some(ast::TypeExpr::Unit(_)));
        let body = if unit_decl { self.block_statement(b) } else { self.block_hint(b, Some(ret)) };
        if f.ret.is_none() && body.ty != Ty::Never {
            if let (Some(ast::Stmt::Expr { expr, semi: false }), Some(ir::Stmt::Expr(typed))) =
                (b.stmts.last(), body.stmts.last())
            {
                self.warn_discarded_value(expr, typed);
            }
        }
        self.check_body_type(&body, b.span, &f.name.name);
        body
    }

    fn warn_discarded_value(&mut self, mut expr: &ast::Expr, typed: &ir::Expr) {
        let ty = typed.ty;
        if matches!(self.resolve(ty), Ty::Unit | Ty::Never | Ty::Error) {
            return;
        }
        while let A::Paren(inner) = &expr.kind {
            expr = inner;
        }
        // Tuple structs and payload variants also use call syntax.
        let constructor = matches!(expr.kind, A::Call { .. })
            && matches!(typed.kind, ir::ExprKind::Struct(..) | ir::ExprKind::Variant(..));
        if constructor
            || matches!(
                expr.kind,
                A::Int { .. }
                    | A::Float { .. }
                    | A::Bool(_)
                    | A::Str(_)
                    | A::CStr(_)
                    | A::Char(_)
                    | A::Name(_)
                    | A::Field { .. }
                    | A::TupleField { .. }
                    | A::Index { .. }
                    | A::Unary { .. }
                    | A::Binary { .. }
                    | A::Cast { .. }
                    | A::StructLit { .. }
                    | A::Tuple(_)
                    | A::Array(_)
                    | A::Repeat { .. }
                    | A::InferredVariant(_)
            )
        {
            let message = format!(
                "this `{}` is discarded; add an explicit return type if it should be returned",
                self.show(ty)
            );
            self.push(Diagnostic::warning("W0501", expr.span, message));
        }
    }

    /// The body's value is the function's return value ([items.fn]).
    pub(super) fn check_body_type(&mut self, body: &ir::Block, span: Span, name: &str) {
        let (bt, rt) = (self.resolve(body.ty), self.resolve(self.ret));
        if bt == Ty::Never || self.unify(body.ty, self.ret) {
            return;
        }
        let end = Span { start: span.end.saturating_sub(1), ..span };
        if body.tail.is_none() && bt == Ty::Unit {
            let d = Diagnostic::error(
                "E0401",
                end,
                format!(
                    "the function `{}` must return `{}`, but its body ends without a value",
                    name,
                    rt.name()
                ),
            )
            .with_help("end the body with an expression (no `;`), or use `return`");
            self.push(d);
        } else {
            let span = body.tail.as_ref().map(|t| t.loc.span).unwrap_or(end);
            let msg = format!(
                "mismatched types: the function `{}` returns `{}`, but its body has type `{}`",
                name,
                self.show(self.ret),
                self.show(body.ty)
            );
            let mut d = Diagnostic::error("E0401", span, msg);
            if rt == Ty::Unit {
                d = d.with_help("the last expression of a body is its value; end it with `;` to discard it");
            }
            self.push(d);
        }
    }

    /// Checks a statement, appending its IR to `out`.
    pub(super) fn stmt(&mut self, s: &ast::Stmt, out: &mut Vec<ir::Stmt>) {
        match s {
            // The value of an expression statement is discarded.
            ast::Stmt::Expr { expr, .. } => out.push(ir::Stmt::Expr(self.statement_expr(expr))),
            ast::Stmt::Bind { mutable, pat, ty, init, else_, span } => {
                let (annotated, init) = self.typed_init(ty.as_ref(), init.as_ref());
                let kind = if *mutable { LocalKind::Var } else { LocalKind::Const };
                match (&**pat, else_) {
                    // A single name is always a new binding ([pat.forms]).
                    (ast::Pat::Bind { name, sub: None, .. }, None) => {
                        self.name_binding(name, kind, annotated, init, *span, out)
                    }
                    (ast::Pat::Wild(_), None) => match init {
                        Some(e) => out.push(ir::Stmt::Expr(e)),
                        None => self.err("E0503", *span, "a `_` binding needs an initializer"),
                    },
                    _ => {
                        let Some(init) = init else {
                            self.err("E0503", *span, "a binding with a pattern needs an initializer");
                            return;
                        };
                        self.pattern_binding(pat, init, kind, else_.as_ref(), out);
                    }
                }
            }
            ast::Stmt::Ref { mutable, name, init, .. } => self.ref_stmt(*mutable, name, init, out),
            ast::Stmt::Defer { body, .. } => self.defer_stmt(body, out),
            ast::Stmt::Assign { place, op, op_span, value } => self.assign(place, *op, *op_span, value, out),
        }
    }

    /// The annotated type of a binding, if any, and its initializer
    /// checked against it ([stmt.bind]).
    fn typed_init(
        &mut self,
        ty: Option<&ast::TypeExpr>,
        init: Option<&ast::Expr>,
    ) -> (Option<Ty>, Option<ir::Expr>) {
        let self_ty = self.self_ty;
        let annotated = ty.map(|t| self.g.resolve_type(t, self_ty));
        let init = init.map(|e| {
            let v = self.expr_hint(e, annotated);
            match annotated {
                Some(t) => self.coerce_expr(v, t, e.span, "expected").0,
                None => v,
            }
        });
        (annotated, init)
    }

    /// `const x = e` or `var x: T`: declares the local, whose type is the
    /// annotation's, the initializer's, or inferred from later uses. A
    /// `const` needs an initializer (E0503).
    fn name_binding(
        &mut self,
        name: &ast::Ident,
        kind: LocalKind,
        annotated: Option<Ty>,
        init: Option<ir::Expr>,
        span: Span,
        out: &mut Vec<ir::Stmt>,
    ) {
        if kind == LocalKind::Const && init.is_none() {
            self.push(
                Diagnostic::error(
                    "E0503",
                    span,
                    format!("`const` binding `{}` needs an initializer", name.name),
                )
                .with_help("declare it with `var` to assign it later"),
            );
        }
        let local_ty = match (annotated, &init) {
            (Some(t), _) => t,
            (None, Some(e)) => e.ty,
            (None, None) => self.fresh(Class::Any),
        };
        let id = self.declare(&name.name, name.span, local_ty, kind);
        out.push(ir::Stmt::Let(id, init));
    }

    /// `place = value` or `place op= value` ([stmt.assign]). Indexing a
    /// library type on the left may first bind a `mut ref` to the
    /// element (`assign_lets`).
    fn assign(
        &mut self,
        place: &ast::Expr,
        op: Option<BinOp>,
        op_span: Span,
        value: &ast::Expr,
        out: &mut Vec<ir::Stmt>,
    ) {
        let saved = self.assign_lets.replace(Vec::new());
        let target = self.mutable_place(place, "assign to");
        let lets = std::mem::replace(&mut self.assign_lets, saved).unwrap();
        out.extend(lets);
        let Some((p, pty)) = target else {
            self.expr(value);
            return;
        };
        let value_ir = self.expr_hint(value, if op.is_none() { Some(pty) } else { None });
        match op {
            None => {
                let (value_ir, _) = self.coerce_expr(value_ir, pty, value.span, "expected");
                out.push(ir::Stmt::Assign(p, value_ir));
            }
            Some(op) => {
                let value_ir = self.deref_value(value_ir);
                let loc = self.loc(place.span.to(value.span));
                self.binary_types(op, pty, value_ir.ty, op_span);
                out.push(ir::Stmt::CompoundAssign(p, self.arith_op(op), value_ir, loc));
            }
        }
    }

    /// Resolves a place expression: a name with a path of fields. Returns
    /// the IR place and its type, or None (reported) if it is not a place.
    pub(super) fn place(&mut self, e: &ast::Expr) -> Option<(ir::Place, Ty)> {
        match &e.kind {
            A::Paren(inner) => self.place(inner),
            A::Name(id) => self.name_place(id, e.span),
            A::Unary { op: UnOp::Deref, operand } => self.deref_place_of(operand, e.span),
            A::Field { base, name } => {
                let (mut p, mut t) = self.place(base)?;
                self.deref_place(&mut p, &mut t);
                let (i, ft) = self.field_index(t, name)?;
                p.path.push(ir::Proj::Field(i));
                Some((p, ft))
            }
            A::TupleField { base, index, index_span } => {
                let (mut p, mut t) = self.place(base)?;
                self.deref_place(&mut p, &mut t);
                let ft = self.tuple_field(t, *index, *index_span)?;
                p.path.push(ir::Proj::Field(*index));
                Some((p, ft))
            }
            A::Index { base, index }
                if self.assign_lets.is_some()
                    && !matches!(index.kind, A::Range { .. })
                    && self.index_hook(base) =>
            {
                let v = self.index_method_named(base, index, Lang::IndexMut, e.span)?;
                self.hold_mut_ref(v, e.span)
            }
            A::Call { .. } => {
                let v = self.expr(e);
                self.hold_mut_ref(v, e.span)
            }
            A::Index { base, index } if !matches!(index.kind, A::Range { .. }) => {
                self.element_place(base, index, e.span)
            }
            _ => {
                self.err(
                    "E0503",
                    e.span,
                    "this expression is not a place that can be assigned or passed as `mut`",
                );
                None
            }
        }
    }

    /// A local or a static named as a place (E0503 for any other item).
    fn name_place(&mut self, id: &ast::Ident, span: Span) -> Option<(ir::Place, Ty)> {
        if let Some(local) = self.lookup(&id.name) {
            return Some((
                ir::Place { root: ir::Root::Local(local), path: Vec::new() },
                self.locals[local].ty,
            ));
        }
        match self.g.items.get(&id.name).copied() {
            Some(Item::Static(i)) => {
                let ty = self.g.eval_static(i).map(|(t, _)| t).unwrap_or(Ty::Error);
                Some((ir::Place { root: ir::Root::Static(i), path: Vec::new() }, ty))
            }
            Some(_) => {
                self.err("E0503", span, format!("`{}` is not a variable", id.name));
                None
            }
            None => {
                self.unknown_name(id);
                None
            }
        }
    }

    /// A `mut self` box receiver must be mutable through its entire path.
    pub(super) fn box_receiver_mutable(&mut self, p: &ir::Place, span: Span) -> bool {
        let verb = "call `get_mut` on";
        let ir::Root::Local(local) = p.root else {
            return self.ir_place_mutable(p, span, verb, "E0503");
        };
        self.capture(local, true);
        match self.path_mutability(p, local, verb, "E0503", span) {
            Some(true) => true,
            Some(false) => self.binding_mutable(p, local, verb, "E0503", span),
            None => false,
        }
    }

    /// `a[i]`: an element of an array, slice or list (E0410 for a string,
    /// E0405 for a type without elements, [expr.index]).
    fn element_place(&mut self, base: &ast::Expr, index: &ast::Expr, span: Span) -> Option<(ir::Place, Ty)> {
        let (mut p, mut t) = self.place(base)?;
        self.deref_place(&mut p, &mut t);
        let loc = self.loc(span);
        let i = self.expr_hint(index, Some(Ty::Int(IntTy::Usize)));
        let rt = self.resolve(t);
        if matches!(rt, Ty::Str | Ty::String) {
            self.push(
                Diagnostic::error("E0410", span, format!("a `{}` cannot be indexed by an integer", self.show(rt)))
                    .with_help("use `s.byte_at(i)` for a byte, `s.chars()` for characters, or slice it with a range: `s[a..b]`"),
            );
            return None;
        }
        if rt == Ty::Error {
            return None;
        }
        let Some(et) = self.elem_of(rt) else {
            let msg = format!("the type `{}` cannot be indexed", self.show(rt));
            self.err("E0405", span, msg);
            return None;
        };
        if !self.coerce(i.ty, Ty::Int(IntTy::Usize), index.span, "indices have type") {
            return None;
        }
        p.path.push(ir::Proj::Index(Box::new(i), loc));
        Some((p, et))
    }

    /// The target of a `mut ref` value, held in a hidden local for the
    /// assignment being checked.
    pub(super) fn hold_mut_ref(&mut self, v: ir::Expr, span: Span) -> Option<(ir::Place, Ty)> {
        let t = self.resolve(v.ty);
        match t {
            Ty::Ref(r) if self.g.refs[r as usize].1 => {
                let inner = self.g.refs[r as usize].0;
                if let ir::ExprKind::AddrOf(p, true) = v.kind {
                    return Some((p, inner));
                }
                if self.assign_lets.is_none() {
                    self.err("E0503", span, "bind the `mut ref` before passing its target as `mut`");
                    return None;
                }
                let (tmp, stmt) = self.hold(v, span);
                self.assign_lets.as_mut().unwrap().push(stmt);
                Some((ir::Place { root: ir::Root::Local(tmp), path: vec![ir::Proj::Deref] }, inner))
            }
            Ty::Error => None,
            _ => {
                let msg = if matches!(t, Ty::Ref(_)) {
                    "cannot assign through a shared borrow"
                } else {
                    "this expression is not a place that can be assigned or passed as `mut`"
                };
                self.push(
                    Diagnostic::error("E0503", span, msg)
                        .with_help("a call can be assigned through only if it returns a `mut ref`"),
                );
                None
            }
        }
    }

    /// A place that may be assigned or passed as `mut`: rooted at a `var`
    /// binding or a `mut` parameter ([stmt.assign]).
    pub(super) fn mutable_place(&mut self, e: &ast::Expr, verb: &str) -> Option<(ir::Place, Ty)> {
        self.mutable_place_code(e, verb, "E0503")
    }

    /// Whether `p` may be borrowed as `mut ref` (no diagnostics).
    pub(super) fn place_is_mutable(&self, p: &ir::Place) -> bool {
        let ir::Root::Local(l) = p.root else { return false };
        let mut t = self.locals[l].ty;
        for pr in &p.path {
            let rt = self.resolve(t);
            match (pr, rt) {
                (ir::Proj::Deref, Ty::Ref(r) | Ty::Ptr(r)) => return self.g.refs[r as usize].1,
                (ir::Proj::Index(..), Ty::Slice(_)) => {
                    return matches!(self.locals[l].kind, LocalKind::Param(ParamMode::Mut))
                        || self.mut_views.contains(&l)
                }
                (ir::Proj::Field(i), Ty::Struct(sid)) => {
                    t = self.g.structs[sid as usize].fields[*i as usize].ty
                }
                (ir::Proj::Field(i), Ty::Tuple(id)) => t = self.g.tuples[id as usize][*i as usize],
                (ir::Proj::Index(..), _) => t = self.elem_of(rt).unwrap_or(Ty::Error),
                (ir::Proj::Deref, _) => t = self.deref_target(rt).unwrap_or(Ty::Error),
                _ => t = Ty::Error,
            }
        }
        matches!(
            self.locals[l].kind,
            LocalKind::Var | LocalKind::Param(ParamMode::Mut) | LocalKind::Ref(true)
        )
    }

    /// The place `e` names, if it may be modified (`verb` describes how,
    /// for the error, which has the code `code`): through a `var` or `mut`
    /// binding, a `mut ref`, a `*mut T` or a mutable slice view
    /// ([own.ref], [types.slice]).
    pub(super) fn mutable_place_code(
        &mut self,
        e: &ast::Expr,
        verb: &str,
        code: &'static str,
    ) -> Option<(ir::Place, Ty)> {
        let (mut p, mut ty) = self.place(e)?;
        if let ir::Root::Local(l) = p.root {
            self.capture(l, true);
            self.write_through_mut_ref(l, &mut p, &mut ty);
        }
        let local = match p.root {
            ir::Root::Local(l) => l,
            ir::Root::Static(i) => {
                let name = self.g.statics[i].name.name.clone();
                self.push(
                    Diagnostic::error(
                        code,
                        e.span,
                        format!("cannot {} the static `{}`; statics are immutable", verb, name),
                    )
                    .with_help("keep the state in a `var` and pass it as `mut`"),
                );
                return None;
            }
        };
        if self.path_mutability(&p, local, verb, code, e.span)? {
            return Some((p, ty));
        }
        // The elements of a mutable view.
        if self.mut_views.contains(&local) && matches!(p.path.first(), Some(ir::Proj::Index(..))) {
            return Some((p, ty));
        }
        self.binding_mutable(&p, local, verb, code, e.span).then_some((p, ty))
    }

    /// A `const` holding a `mut ref T` names the borrowed place: an
    /// assignment writes through it ([own.ref]).
    fn write_through_mut_ref(&mut self, l: LocalId, p: &mut ir::Place, ty: &mut Ty) {
        if !p.path.is_empty() || self.locals[l].kind == LocalKind::Var {
            return;
        }
        if let Ty::Ref(r) = self.resolve(*ty) {
            if self.g.refs[r as usize].1 {
                p.path.push(ir::Proj::Deref);
                *ty = self.g.refs[r as usize].0;
            }
        }
    }

    /// Walks the projections of `p`: an element of a read-only slice view,
    /// or a place behind a `*T` or a shared borrow, may not be modified;
    /// one behind a `*mut T` or a `mut ref` may, whatever the binding.
    /// Some(true) if a projection makes the place mutable, Some(false) if
    /// the binding decides, None if an error was reported.
    fn path_mutability(
        &mut self,
        p: &ir::Place,
        local: LocalId,
        verb: &str,
        code: &'static str,
        span: Span,
    ) -> Option<bool> {
        let what = format!("`{}`", self.place_name(p));
        // Writing an element through a slice view needs a `mut` view
        // ([types.slice]).
        let mut t = self.locals[local].ty;
        for (k, pr) in p.path.iter().enumerate() {
            let rt = self.resolve(t);
            if matches!(pr, ir::Proj::Index(..)) && matches!(rt, Ty::Slice(_)) {
                let view_is_mut = k == 0
                    && (matches!(self.locals[local].kind, LocalKind::Param(ParamMode::Mut))
                        || self.mut_views.contains(&local));
                let through_mut_param = matches!(self.locals[local].kind, LocalKind::Param(ParamMode::Mut));
                if !view_is_mut && !through_mut_param {
                    self.push(
                        Diagnostic::error(code, span, format!("cannot {} {}: slice views are read-only", verb, what))
                            .with_help("modify the array itself, or pass a mutable view to a `mut` parameter: `f(mut xs[..])`"),
                    );
                    return None;
                }
            }
            // Through a raw pointer, mutability is the pointer's.
            if let (ir::Proj::Deref, Ty::Ptr(r)) = (pr, rt) {
                if self.g.refs[r as usize].1 {
                    return Some(true);
                }
                self.push(
                    Diagnostic::error(
                        code,
                        span,
                        format!("cannot {} {}: it is reached through a `*T` pointer", verb, what),
                    )
                    .with_help("use a `*mut T` pointer to modify what it points to"),
                );
                return None;
            }
            // Through a borrow, mutability is the borrow's ([own.ref]).
            if let (ir::Proj::Deref, Ty::Ref(r)) = (pr, rt) {
                if self.g.refs[r as usize].1 {
                    return Some(true);
                }
                self.push(
                    Diagnostic::error(
                        code,
                        span,
                        format!("cannot {} {}: it is reached through a shared borrow", verb, what),
                    )
                    .with_help("the borrow must be a `mut ref` to modify what it names"),
                );
                return None;
            }
            t = match (pr, rt) {
                (ir::Proj::Field(i), _) => match rt {
                    Ty::Struct(sid) => self.g.structs[sid as usize].fields[*i as usize].ty,
                    Ty::Tuple(id) => self.g.tuples[id as usize][*i as usize],
                    _ => Ty::Error,
                },
                (ir::Proj::Index(..), _) => self.elem_of(rt).unwrap_or(Ty::Error),
                (ir::Proj::Deref, _) => self.deref_target(rt).unwrap_or(Ty::Error),
            };
        }
        Some(false)
    }

    /// E0503 if `p` is a `var` binding of an arm whose guard is being
    /// checked, or a part of one: a later arm may still use the matched
    /// value ([own.move]). True if reported.
    pub(super) fn guard_change(&mut self, p: &ir::Place, verb: &str, span: Span) -> bool {
        let ir::Root::Local(local) = p.root else { return false };
        if self.locals[local].kind != LocalKind::Var || !self.guard_binds.iter().any(|r| r.contains(&local)) {
            return false;
        }
        let msg = format!(
            "cannot {} `{}`: a guard may not change a binding of its own arm's pattern",
            verb,
            self.place_name(p)
        );
        let name = &self.locals[local].name;
        let help = format!("change `{}` in the arm's body, or change a copy made in the guard", name);
        self.push(Diagnostic::error("E0503", span, msg).with_help(help));
        true
    }

    /// Whether the binding `local` lets `p` be modified (E0503 or `code`
    /// otherwise, with what to change).
    fn binding_mutable(
        &mut self,
        p: &ir::Place,
        local: LocalId,
        verb: &str,
        code: &'static str,
        span: Span,
    ) -> bool {
        if self.guard_change(p, verb, span) {
            return false;
        }
        let name = self.locals[local].name.clone();
        let what = format!("`{}`", self.place_name(p));
        // `x`, or `x.f` with the binding named separately.
        let (of, the) = if p.path.is_empty() {
            (what.clone(), String::new())
        } else {
            (what.clone(), format!(" `{}`", name))
        };
        let (msg, help) = match self.locals[local].kind {
            LocalKind::Var | LocalKind::Param(ParamMode::Mut) | LocalKind::Ref(true) => return true,
            LocalKind::Ref(false) => (
                format!("cannot {} {}: `{}` is a shared `ref` binding", verb, of, name),
                format!("bind it with `mut ref {} = ...` to modify the place it names", name),
            ),
            LocalKind::Const => (
                format!("cannot {} {}: the binding{} is `const`", verb, of, the),
                format!("declare `{}` with `var` to make it mutable", name),
            ),
            LocalKind::Param(ParamMode::Borrow) if name == "self" => (
                format!("cannot {} {}: the method borrows `self` immutably", verb, of),
                "declare the method with `mut self`".to_string(),
            ),
            LocalKind::Param(ParamMode::Borrow) => (
                format!("cannot {} {}: the parameter{} is borrowed immutably", verb, of, the),
                format!("declare the parameter as `mut {}` to modify the caller's value", name),
            ),
            LocalKind::Param(ParamMode::Take) => (
                format!("cannot {} {}: `take` parameters are immutable bindings", verb, of),
                format!("rebind it as mutable: `var {} = {}`", name, name),
            ),
        };
        self.push(Diagnostic::error(code, span, msg).with_help(help));
        false
    }
}
