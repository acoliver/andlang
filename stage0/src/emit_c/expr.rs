//! Expressions.

use super::*;

impl<'a> FnEmitter<'a> {
    /// Declares an uninitialized result variable for a value-producing
    /// control-flow expression.
    pub(super) fn result_var(&mut self, ty: Ty) -> Option<String> {
        c_type(self.prog, ty).map(|ct| {
            let t = self.temp();
            self.line(&format!("{} {};", ct, t));
            t
        })
    }

    /// A field, element or boxed value of a temporary (`make().name`,
    /// `make_array()[i]`). The temporary is destroyed at the end of the
    /// statement, without the part if the part is moved out (`borrowed` is
    /// false and the part is not copy).
    pub(super) fn part_of_temp(&mut self, e: &Expr, borrowed: bool) -> Val {
        enum P<'x> {
            F(u32, Ty),
            I(&'x Expr, Ty, crate::ir::Loc),
            D,
        }
        let mut chain = Vec::new();
        let mut cur = e;
        loop {
            match &cur.kind {
                ExprKind::Field(b, i) => {
                    chain.push(P::F(*i, b.ty));
                    cur = b;
                }
                ExprKind::Index(b, i) => {
                    chain.push(P::I(i, b.ty, cur.loc));
                    cur = b;
                }
                ExprKind::Deref(b) => {
                    chain.push(P::D);
                    cur = b;
                }
                _ => break,
            }
        }
        let root = v!(self.expr(cur));
        let mut lv = String::new();
        if let Some(ct) = c_type(self.prog, cur.ty) {
            lv = self.temp();
            self.line(&format!("{} {} = {};", ct, lv, root));
            let fields: Option<Path> =
                chain.iter().rev().map(|p| if let P::F(i, _) = p { Some(*i) } else { None }).collect();
            let except = match fields {
                Some(path) if !borrowed && !self.prog.is_copy(e.ty) => Except::Static(vec![(path, None)]),
                _ => Except::None,
            };
            self.register_temp(TempDrop { val: lv.clone(), ty: cur.ty, except });
        }
        for p in chain.iter().rev() {
            lv = match p {
                P::F(i, t) => format!("{}.{}", lv, field_c_name(self.prog, *t, *i)),
                P::I(idx, t, loc) => lv!(self.indexed(&lv, *t, idx, loc)),
                P::D => format!("(*{})", lv),
            };
        }
        if c_type(self.prog, e.ty).is_none() {
            return Val::Unit;
        }
        self.bind(e.ty, &lv)
    }

    pub(super) fn eval_erased_place(&mut self, p: &Place) -> bool {
        // A bare unit place has no C root. A projected index still needs its
        // effects and bounds check, which `lvalue` emits in source order.
        !p.path.iter().any(|proj| matches!(proj, Proj::Index(..))) || self.lvalue(p).is_some()
    }

    pub(super) fn expr(&mut self, e: &Expr) -> Val {
        // A place (a local or static, or a field path into one) is read
        // once, into a temporary ([expr.order]).
        if let Some(p) = place_of(e) {
            if c_type(self.prog, e.ty).is_none() {
                return if self.eval_erased_place(&p) { Val::Unit } else { Val::Never };
            }
            let (lv, ty) = lv!(self.lvalue(&p));
            return self.bind(ty, &lv);
        }
        match &e.kind {
            ExprKind::Int(v) => Val::C(c_int_literal(*v, int_ty(e.ty))),
            ExprKind::Char(c) => Val::C(format!("((uint32_t){}U)", c)),
            ExprKind::Float(v) => match e.ty {
                Ty::Float(f) => Val::C(c_float_literal(*v, f)),
                _ => unreachable!(),
            },
            ExprKind::FloatLit(_) => unreachable!("unresolved float literal reached the C emitter"),
            ExprKind::Bool(b) => Val::C(if *b { "true".into() } else { "false".into() }),
            ExprKind::Str(s) => Val::C(self.str_const(s)),
            ExprKind::Unit => Val::Unit,
            ExprKind::Local(_) | ExprKind::Static(_) => unreachable!("read as places"),
            ExprKind::Take(..)
            | ExprKind::Move(..)
            | ExprKind::Temp(..)
            | ExprKind::Struct(..)
            | ExprKind::Tuple(..) => self.value_expr(e),
            ExprKind::Array(..) | ExprKind::Repeat(..) => self.array_expr(e),
            ExprKind::Field(..) | ExprKind::Index(..) | ExprKind::Deref(_) => self.part_of_temp(e, false),
            ExprKind::Slice { base, lo, hi, inclusive } => {
                self.slice(e, base, lo.as_deref(), hi.as_deref(), *inclusive)
            }
            ExprKind::Format(parts) => {
                let Some(values) = self.eval_parts(parts) else { return Val::Never };
                let t = self.temp();
                self.line(&format!("and_string {} = and_string_new();", t));
                self.write_values(&format!("((and_out){{0, &{}}})", t), values);
                Val::C(t)
            }
            ExprKind::Intrinsic(f, args) => self.intrinsic(e, *f, args),
            ExprKind::Unary(..) | ExprKind::Binary(..) | ExprKind::Convert(..) => self.operator_expr(e),
            ExprKind::If(..) | ExprKind::Block(..) | ExprKind::Loop(..) => self.branch_expr(e),
            ExprKind::While(..) | ExprKind::For { .. } => self.loop_expr(e),
            ExprKind::ForEach { id, index, var, src, body } => self.for_each(*id, *index, *var, src, body),
            ExprKind::Break(..) | ExprKind::Continue(..) | ExprKind::Return(..) => self.jump_expr(e),
            ExprKind::GenericCall(..) => unreachable!("generic calls are only in templates"),
            ExprKind::Closure { .. }
            | ExprKind::PtrCast(..)
            | ExprKind::AddrOf(..)
            | ExprKind::FnRef(..)
            | ExprKind::CallValue(..) => self.closure_expr(e),
            ExprKind::SizeOf(..) | ExprKind::StrCall(..) | ExprKind::FloatCall(..) | ExprKind::Exit(..) => {
                self.builtin_expr(e)
            }
            ExprKind::Call(..) | ExprKind::Print(..) | ExprKind::Panic(..) => self.call_expr(e),
            // `AND_CONTRACTS` is set when the C is compiled, so the checking
            // mode belongs to the final build ([contract.check]).
            ExprKind::ContractsOn(level) => self.bind(e.ty, &format!("(AND_CONTRACTS >= {})", *level as u8)),
            ExprKind::ContractFail(f) => {
                use crate::ir::ContractSide as S;
                // A precondition names the caller's call site; the others the
                // clause, since the function or type broke it.
                let (what, how) = match f.side {
                    S::Precondition => ("precondition", "called at"),
                    S::Postcondition => ("postcondition", "at"),
                    S::InvariantOnEntry => ("invariant", "on entry, at"),
                    S::InvariantOnExit => ("invariant", "on exit, at"),
                };
                let at = if f.side == S::Precondition {
                    "and_caller".to_string()
                } else {
                    let file = self.file_c(e.loc.span);
                    format!("(and_location){{ {file}, {}, {} }}", e.loc.line, e.loc.col)
                };
                let strings = [what, how, &f.text, &f.function].map(|s| super::c_string(s.as_bytes()));
                self.line(&format!("and_contract_failed({}, {at});", strings.join(", ")));
                Val::Never
            }
            ExprKind::Variant(..) | ExprKind::Is(..) | ExprKind::Tag(..) | ExprKind::FromTag(..) => {
                self.enum_expr(e)
            }
            ExprKind::Match { scrutinee, arms, moves } => self.match_code(e, scrutinee, arms, *moves),
        }
    }

    /// Moves, temporaries, and struct and tuple values.
    fn value_expr(&mut self, e: &Expr) -> Val {
        match &e.kind {
            ExprKind::Take(p) | ExprKind::Move(p) => {
                let (lv, ty) = lv!(self.lvalue(p));
                // A unit place (`take v` of a `()`) has no C variable; its
                // indices have run.
                if c_type(self.prog, e.ty).is_none() {
                    self.moved(p);
                    return Val::Unit;
                }
                let v = self.bind(ty, &lv);
                self.moved(p);
                v
            }
            ExprKind::Temp(x) => {
                if matches!(x.kind, ExprKind::Field(..) | ExprKind::Index(..) | ExprKind::Deref(_)) {
                    return self.part_of_temp(x, true);
                }
                let v = v!(self.expr(x));
                let Some(ct) = c_type(self.prog, x.ty) else { return Val::Unit };
                let t = self.temp();
                self.line(&format!("{} {} = {};", ct, t, v));
                self.register_temp(TempDrop { val: t.clone(), ty: x.ty, except: Except::None });
                Val::C(t)
            }
            ExprKind::Struct(_, fields) => {
                // Field values in source order, then the value.
                let held = self.operands();
                let mut vals = Vec::new();
                for (i, f) in fields {
                    match self.expr(f) {
                        Val::C(c) => {
                            self.hold(&c, f.ty);
                            vals.push((*i, c));
                        }
                        Val::Never => return Val::Never,
                        Val::Unit => {}
                    }
                }
                self.release(held);
                vals.sort_by_key(|(i, _)| *i);
                let inits: Vec<String> = vals
                    .iter()
                    .map(|(i, c)| format!(".{} = {}", field_c_name(self.prog, e.ty, *i), c))
                    .collect();
                let ct = c_type(self.prog, e.ty).unwrap();
                let body = if inits.is_empty() { "0".to_string() } else { inits.join(", ") };
                self.bind(e.ty, &format!("({}){{ {} }}", ct, body))
            }
            ExprKind::Tuple(elems) => {
                let held = self.operands();
                let mut vals = Vec::new();
                for (i, x) in elems.iter().enumerate() {
                    match self.expr(x) {
                        Val::C(c) => {
                            self.hold(&c, x.ty);
                            vals.push(format!(".f{} = {}", i, c));
                        }
                        Val::Never => return Val::Never,
                        Val::Unit => {}
                    }
                }
                self.release(held);
                let ct = c_type(self.prog, e.ty).unwrap();
                let body = if vals.is_empty() { "0".to_string() } else { vals.join(", ") };
                self.bind(e.ty, &format!("({}){{ {} }}", ct, body))
            }
            _ => unreachable!("`expr` sends only its own kinds to `value_expr`"),
        }
    }

    /// Array values: element lists and `[v; n]`.
    fn array_expr(&mut self, e: &Expr) -> Val {
        match &e.kind {
            ExprKind::Array(elems) => {
                let held = self.operands();
                let mut vals = Vec::new();
                for x in elems {
                    match self.expr(x) {
                        Val::C(c) => {
                            self.hold(&c, x.ty);
                            vals.push(c);
                        }
                        Val::Never => return Val::Never,
                        Val::Unit => {}
                    }
                }
                self.release(held);
                let Some(ct) = c_type(self.prog, e.ty) else { return Val::Unit };
                let t = self.temp();
                if vals.is_empty() {
                    self.line(&format!("{} {};", ct, t));
                    self.line(&format!("memset(&{}, 0, sizeof {});", t, t));
                } else {
                    self.line(&format!("{} {} = {{ {{ {} }} }};", ct, t, vals.join(", ")));
                }
                Val::C(t)
            }
            ExprKind::Repeat(x, n) => {
                let v = v!(self.expr(x));
                let Some(ct) = c_type(self.prog, e.ty) else { return Val::Unit };
                let t = self.temp();
                self.line(&format!("{} {};", ct, t));
                if *n == 0 {
                    self.line(&format!("memset(&{}, 0, sizeof {});", t, t));
                } else {
                    let i = self.temp();
                    self.line(&format!(
                        "for (size_t {} = 0; {} < {}; {}++) {}.a[{}] = {};",
                        i, i, n, i, t, i, v
                    ));
                }
                Val::C(t)
            }
            _ => unreachable!("`expr` sends only its own kinds to `array_expr`"),
        }
    }

    /// Unary and binary operators and conversions ([expr.op]).
    fn operator_expr(&mut self, e: &Expr) -> Val {
        match &e.kind {
            ExprKind::Unary(op, x) => {
                let v = v!(self.expr(x));
                let c = match (op, e.ty) {
                    (UnOp::Neg | UnOp::WrappingNeg, Ty::Float(_)) => format!("(-{})", v),
                    (UnOp::Neg, _) => format!("and_neg_{}({}, {})", int_ty(e.ty).name(), v, self.loc_args(e)),
                    (UnOp::WrappingNeg, _) => format!("and_wrapping_neg_{}({})", int_ty(e.ty).name(), v),
                    (UnOp::Not, _) => format!("!{}", v),
                    (UnOp::BitNot, _) => format!("({})~{}", c_int_type(int_ty(e.ty)), v),
                    (UnOp::Deref, _) => unreachable!("raw pointers are not yet supported"),
                };
                self.bind(e.ty, &c)
            }
            ExprKind::Binary(op @ (BinOp::And | BinOp::Or), l, r) => {
                let lv = v!(self.expr(l));
                let t = self.temp();
                self.line(&format!("bool {} = {};", t, lv));
                let cond = if *op == BinOp::And { t.clone() } else { format!("!{}", t) };
                self.line(&format!("if ({}) {{", cond));
                self.indent += 1;
                let td = self.push_temps();
                if let Val::C(rv) = self.expr(r) {
                    self.close(td);
                    self.line(&format!("{} = {};", t, rv));
                }
                self.frames.truncate(td);
                self.indent -= 1;
                self.line("}");
                Val::C(t)
            }
            ExprKind::Binary(op, l, r) => {
                let lv = v!(self.expr(l));
                let rv = v!(self.expr(r));
                let c = self.binary_op(*op, l.ty, r.ty, &lv, &rv, &self.loc_args(e));
                self.bind(e.ty, &c)
            }
            ExprKind::Convert(conv, x) => {
                let v = v!(self.expr(x));
                let c = self.convert(*conv, x.ty, e.ty, &v);
                self.bind(e.ty, &c)
            }
            _ => unreachable!("`expr` sends only its own kinds to `operator_expr`"),
        }
    }

    /// `if`, blocks and `loop`.
    fn branch_expr(&mut self, e: &Expr) -> Val {
        match &e.kind {
            ExprKind::If(cond, then, els) => {
                // `const P = x else { ... }` binds after the `if`; other
                // `is` bindings end with it.
                let negated = matches!(&cond.kind, ExprKind::Unary(UnOp::Not, _));
                let depth = self.frames.len();
                if !negated {
                    self.push_scope();
                }
                let td = self.push_temps();
                let c = match self.expr(cond) {
                    Val::C(c) => c,
                    _ => {
                        self.frames.truncate(depth);
                        return Val::Never;
                    }
                };
                self.close(td);
                let result = self.result_var(e.ty);
                self.line(&format!("if ({}) {{", c));
                let then_diverges = self.branch(then, result.as_deref());
                let else_diverges = match els {
                    Some(b) => {
                        self.line("} else {");
                        self.branch(b, result.as_deref())
                    }
                    None => false,
                };
                self.line("}");
                if then_diverges && else_diverges {
                    self.frames.truncate(depth);
                    return Val::Never;
                }
                self.close(depth);
                result.map(Val::C).unwrap_or(Val::Unit)
            }
            ExprKind::Block(b) => {
                let result = self.result_var(e.ty);
                self.line("{");
                let diverges = self.branch(b, result.as_deref());
                self.line("}");
                if diverges {
                    return Val::Never;
                }
                result.map(Val::C).unwrap_or(Val::Unit)
            }
            ExprKind::Loop(id, body) => {
                let l = self.enter_loop(*id);
                let result = self.result_var(e.ty);
                self.loop_result[*id] = result.clone();
                self.line("for (;;) {");
                self.branch(body, None);
                self.line(&format!("    cont{}: ;", l));
                self.line("}");
                self.line(&format!("brk{}: ;", l));
                self.frames.pop();
                if e.ty == Ty::Never {
                    return Val::Never;
                }
                result.map(Val::C).unwrap_or(Val::Unit)
            }
            _ => unreachable!("`expr` sends only its own kinds to `branch_expr`"),
        }
    }

    /// `while` and counted `for` loops.
    fn loop_expr(&mut self, e: &Expr) -> Val {
        match &e.kind {
            ExprKind::While(id, cond, body) => {
                let l = self.enter_loop(*id);
                self.line("for (;;) {");
                self.indent += 1;
                let depth = self.push_scope();
                let td = self.push_temps();
                if let Val::C(c) = self.expr(cond) {
                    self.close(td);
                    self.line(&format!("if (!{}) {{", c));
                    self.indent += 1;
                    let steps = self.steps(depth);
                    self.run_steps(steps);
                    self.line(&format!("goto brk{};", l));
                    self.indent -= 1;
                    self.line("}");
                    self.indent -= 1;
                    self.branch(body, None);
                    self.indent += 1;
                    self.line(&format!("cont{}: ;", l));
                    self.close(depth);
                }
                self.frames.truncate(depth);
                self.indent -= 1;
                self.line("}");
                self.line(&format!("brk{}: ;", l));
                self.frames.pop();
                Val::Unit
            }
            ExprKind::For { id, var, start, end, inclusive, body } => {
                let s = v!(self.expr(start));
                let en = v!(self.expr(end));
                let l = self.enter_loop(*id);
                let ct = c_int_type(int_ty(start.ty));
                let it = self.temp();
                let last = self.temp();
                self.line("{");
                self.indent += 1;
                self.line(&format!("{} {} = {};", ct, it, s));
                self.line(&format!("const {} {} = {};", ct, last, en));
                let cmp = if *inclusive { "<=" } else { "<" };
                self.line(&format!("if ({} {} {}) for (;;) {{", it, cmp, last));
                self.indent += 1;
                let var_name = self.local_name(*var);
                self.line(&format!("const {} {} = {};", ct, var_name, it));
                self.indent -= 1;
                self.branch(body, None);
                self.indent += 1;
                self.line(&format!("cont{}: ;", l));
                // The counter is advanced only while it is below the last
                // value, so it never overflows, even for `0..=255u8`.
                if *inclusive {
                    self.line(&format!("if ({} == {}) goto brk{};", it, last, l));
                    self.line(&format!("{} = ({})({} + 1);", it, ct, it));
                } else {
                    self.line(&format!("{} = ({})({} + 1);", it, ct, it));
                    self.line(&format!("if (!({} < {})) goto brk{};", it, last, l));
                }
                self.indent -= 1;
                self.line("}");
                self.indent -= 1;
                self.line("}");
                self.line(&format!("brk{}: ;", l));
                self.frames.pop();
                Val::Unit
            }
            _ => unreachable!("`expr` sends only its own kinds to `loop_expr`"),
        }
    }

    /// `break`, `continue` and `return`, running the frames they leave.
    fn jump_expr(&mut self, e: &Expr) -> Val {
        match &e.kind {
            ExprKind::Break(id, value) => {
                if let Some(v) = value {
                    let v = v!(self.expr(v));
                    if let (Some(r), false) = (self.loop_result[*id].clone(), v.is_empty()) {
                        self.line(&format!("{} = {};", r, v));
                    }
                }
                self.unwind(Some(*id));
                self.line(&format!("goto brk{};", self.loop_label[*id]));
                Val::Never
            }
            ExprKind::Continue(id) => {
                self.unwind(Some(*id));
                self.line(&format!("goto cont{};", self.loop_label[*id]));
                Val::Never
            }
            ExprKind::Return(value) => {
                let v = match value {
                    Some(v) => match self.expr(v) {
                        Val::Never => return Val::Never,
                        other => other,
                    },
                    None => Val::Unit,
                };
                self.unwind(None);
                match v {
                    Val::C(c) => self.line(&format!("return {};", c)),
                    _ => self.line("return;"),
                }
                Val::Never
            }
            _ => unreachable!("`expr` sends only its own kinds to `jump_expr`"),
        }
    }

    /// Closures, function values and calls through them, borrows and pointer casts.
    fn closure_expr(&mut self, e: &Expr) -> Val {
        match &e.kind {
            ExprKind::Closure { params, body, captures, locals } => {
                self.closure(e, params, body, captures, *locals)
            }
            ExprKind::PtrCast(x) => {
                let v = v!(self.expr(x));
                let ct = c_type(self.prog, e.ty).unwrap();
                self.bind(e.ty, &format!("(({}){})", ct, v))
            }
            ExprKind::AddrOf(pl, _) => {
                if c_type(self.prog, self.prog.place_ty(self.func, pl)).is_none() {
                    if !self.eval_erased_place(pl) {
                        return Val::Never;
                    }
                    return self.bind(e.ty, "(char *)\"\"");
                }
                let ptr = lv!(self.pointer(pl));
                self.bind(e.ty, &ptr)
            }
            ExprKind::FnRef(f) if matches!(e.ty, Ty::Fn(t) if self.prog.fn_types[t as usize].c_abi) => {
                // A function defined with the C ABI is its own pointer.
                let name = super::mangle(self.prog, &self.prog.fns[*f]);
                self.bind(e.ty, &name)
            }
            ExprKind::FnRef(f) => {
                let thunk = format!("{}_thunk{}", prefix(self.prog), f);
                {
                    let mut l = self.lifted.borrow_mut();
                    if !l.thunks.contains(f) {
                        l.thunks.push(*f);
                    }
                }
                let ct = c_type(self.prog, e.ty).unwrap();
                self.bind(e.ty, &format!("({}){{ .code = {}, .env = NULL }}", ct, thunk))
            }
            ExprKind::CallValue(c, args) => {
                let cv = v!(self.expr(c));
                let Ty::Fn(f) = c.ty else { unreachable!("call of a non-function value") };
                let ft = self.prog.fn_types[f as usize].clone();
                // A C function pointer takes no environment ([ffi.fnptr]).
                let mut cargs = if ft.c_abi { Vec::new() } else { vec![format!("{}.env", cv)] };
                let ret_ref = holds_ref(self.prog, ft.ret);
                let held = self.operands();
                for (k, a) in args.iter().enumerate() {
                    let (mode, pty) = ft.params[k];
                    if let Val::Never = self.call_arg(a, mode, pty, ret_ref, &mut cargs) {
                        return Val::Never;
                    }
                }
                self.release(held);
                let call = if ft.c_abi {
                    format!("{}({})", cv, cargs.join(", "))
                } else {
                    format!("{}.code({})", cv, cargs.join(", "))
                };
                let v = self.bind(e.ty, &call);
                if ft.ret == Ty::Never {
                    self.line("for (;;) {}");
                    return Val::Never;
                }
                v
            }
            _ => unreachable!("`expr` sends only its own kinds to `closure_expr`"),
        }
    }

    /// Adds argument `a` of a call to `out`, for a parameter passed as
    /// `mode` with type `pty`; `Val::Never` if evaluating it diverges. The
    /// caller releases the values this holds for the callee.
    fn call_arg(
        &mut self,
        a: &CallArg,
        mode: ParamMode,
        pty: Ty,
        ret_ref: bool,
        out: &mut Vec<String>,
    ) -> Val {
        match a {
            CallArg::Borrow(v)
                if param_by_pointer(LocalKind::Param(mode), pty, ret_ref)
                    && c_type(self.prog, pty).is_some() =>
            {
                out.push(v!(self.addr_of(v)));
            }
            CallArg::Borrow(v) | CallArg::Take(v) => match self.expr(v) {
                Val::C(c) => {
                    if matches!(a, CallArg::Take(_)) {
                        self.hold(&c, v.ty);
                    }
                    out.push(c);
                }
                Val::Unit => {}
                Val::Never => return Val::Never,
            },
            CallArg::Mut(p, _) => {
                let pt = self.prog.place_ty(self.func, p);
                if c_type(self.prog, pt).is_some() {
                    if matches!(pt, Ty::Slice(_)) {
                        let (lv, _) = lv!(self.lvalue(p));
                        out.push(lv);
                    } else {
                        out.push(lv!(self.pointer(p)));
                    }
                } else if !self.eval_erased_place(p) {
                    return Val::Never;
                }
            }
            CallArg::MutView(view, _, _) => {
                let v = v!(self.expr(view));
                if c_type(self.prog, view.ty).is_some() {
                    out.push(v);
                }
            }
        }
        Val::Unit
    }

    /// Calls of functions, printing and panics.
    fn call_expr(&mut self, e: &Expr) -> Val {
        match &e.kind {
            ExprKind::Call(target, args) => {
                let callee = &self.prog.fns[*target];
                let mut cargs = Vec::new();
                let ret_ref = holds_ref(self.prog, callee.ret);
                let held = self.operands();
                for (k, a) in args.iter().enumerate() {
                    let param_ty = callee.locals[callee.params[k]].ty;
                    if let Val::Never = self.call_arg(a, ParamMode::Borrow, param_ty, ret_ref, &mut cargs) {
                        return Val::Never;
                    }
                }
                self.release(held);
                let name = mangle(self.prog, &self.prog.fns[*target]);
                let call = format!("{}({})", name, cargs.join(", "));
                if (callee.is_std() && !self.func.is_std()) || callee.preconditions {
                    self.library_call(e, &call)
                } else {
                    self.bind(e.ty, &call)
                }
            }
            ExprKind::Print(builtin, parts) => {
                let Some(values) = self.eval_parts(parts) else { return Val::Never };
                let stream = if builtin.to_stderr() { "AND_STDERR" } else { "AND_STDOUT" };
                let values = self.buffer_user_parts(values);
                if builtin.to_stderr() {
                    self.line("and_begin_stderr();");
                }
                self.write_values(stream, values);
                if builtin.newline() {
                    self.line(&format!("and_write_newline({});", stream));
                }
                Val::Unit
            }
            ExprKind::Panic(parts) => {
                let Some(values) = self.eval_parts(parts) else { return Val::Never };
                let values = self.buffer_user_parts(values);
                self.line("and_panic_begin();");
                self.write_values("AND_STDERR", values);
                self.line(&format!("and_panic_end({});", self.loc_args(e)));
                Val::Never
            }
            _ => unreachable!("`expr` sends only its own kinds to `call_expr`"),
        }
    }

    /// A library call can re-enter user code, which can in turn call the
    /// library. Restore the outer call site when that nested call returns.
    fn library_call(&mut self, e: &Expr, call: &str) -> Val {
        let saved = (e.ty != Ty::Never).then(|| {
            let saved = self.temp();
            self.line(&format!("const and_location {} = and_caller;", saved));
            saved
        });
        let file = self.file_c(e.loc.span);
        self.line(&format!("and_caller = (and_location){{ {file}, {}, {} }};", e.loc.line, e.loc.col));
        let value = self.bind(e.ty, call);
        if let Some(saved) = saved {
            self.line(&format!("and_caller = {};", saved));
        }
        value
    }

    /// Variant values, `is`, and tags.
    fn enum_expr(&mut self, e: &Expr) -> Val {
        match &e.kind {
            ExprKind::Variant(eid, v, fields) => {
                let held = self.operands();
                let mut vals = Vec::new();
                for (i, f) in fields {
                    match self.expr(f) {
                        Val::C(c) => {
                            self.hold(&c, f.ty);
                            vals.push((*i, c));
                        }
                        Val::Never => return Val::Never,
                        Val::Unit => {}
                    }
                }
                self.release(held);
                vals.sort_by_key(|(i, _)| *i);
                let def = &self.prog.enums[*eid as usize];
                let tag = c_int_literal(def.variants[*v as usize].tag, def.tag_ty);
                let ct = c_type(self.prog, e.ty).unwrap();
                let init = if null_option(self.prog, *eid) {
                    format!("({}){}", ct, null_init(vals.first().map(|x| x.1.as_str())))
                } else if vals.is_empty() {
                    format!("({}){{ .tag = {} }}", ct, tag)
                } else {
                    let fs: Vec<String> = vals.iter().map(|(i, c)| format!(".f{} = {}", i, c)).collect();
                    format!("({}){{ .tag = {}, .u.v{} = {{ {} }} }}", ct, tag, v, fs.join(", "))
                };
                self.bind(e.ty, &init)
            }
            ExprKind::Is(x, pat, moves) => {
                let Some((val, ty, place)) = self.scrutinee(x, *moves) else { return Val::Never };
                let owned = place.is_none() || *moves;
                let binds = if owned { self.owned_binds(pat) } else { Vec::new() };
                if place.is_none() && self.needs_drop(ty) {
                    let t0 = self.temp();
                    self.line(&format!("int {} = -1;", t0));
                    self.register_temp(TempDrop {
                        val: val.clone(),
                        ty,
                        except: Except::Dynamic(t0.clone(), vec![except_rules(&binds)]),
                    });
                    let t = self.is_code(&val, ty, pat, &binds, place.as_ref(), *moves);
                    self.line(&format!("if ({}) {} = 0;", t, t0));
                    return Val::C(t);
                }
                Val::C(self.is_code(&val, ty, pat, &binds, place.as_ref(), *moves))
            }
            ExprKind::Tag(x, _) => {
                let v = v!(self.expr(x));
                self.bind(e.ty, &format!("{}.tag", v))
            }
            ExprKind::FromTag(eid, x) => {
                let v = v!(self.expr(x));
                let def = &self.prog.enums[*eid as usize];
                let tag_ty = def.tag_ty;
                let conds: Vec<String> = def
                    .variants
                    .iter()
                    .map(|var| format!("{} == {}", v, c_int_literal(var.tag, tag_ty)))
                    .collect();
                let et = c_type(self.prog, Ty::Enum(*eid)).unwrap();
                let cond = if conds.is_empty() { "false".to_string() } else { conds.join(" || ") };
                let some = self.opt(e.ty, Some(&format!("({}){{ .tag = {} }}", et, v)));
                let none = self.opt(e.ty, None);
                self.bind(e.ty, &format!("({}) ? {} : {}", cond, some, none))
            }
            _ => unreachable!("`expr` sends only its own kinds to `enum_expr`"),
        }
    }

    /// String and float methods, `process.exit` and `size_of`.
    fn builtin_expr(&mut self, e: &Expr) -> Val {
        match &e.kind {
            ExprKind::SizeOf(t, align) => Val::C(match (c_type(self.prog, *t), align) {
                (Some(ct), false) => format!("((size_t)sizeof({}))", ct),
                (Some(ct), true) => format!("((size_t)_Alignof({}))", ct),
                (None, false) => "((size_t)0)".into(),
                (None, true) => "((size_t)1)".into(),
            }),
            ExprKind::StrCall(f, xs) => {
                let mut vs = Vec::new();
                for x in xs {
                    vs.push(v!(self.expr(x)));
                }
                let c = match f {
                    StrFn::Len => format!("{}.len", vs[0]),
                    StrFn::IsEmpty => format!("({}.len == 0)", vs[0]),
                    StrFn::ByteAt => format!("and_str_byte_at({}, {}, {})", vs[0], vs[1], self.loc_args(e)),
                };
                self.bind(e.ty, &c)
            }
            ExprKind::FloatCall(f, xs) => {
                let mut vs = Vec::new();
                for x in xs {
                    vs.push(v!(self.expr(x)));
                }
                let Ty::Float(ft) = xs[0].ty else { unreachable!() };
                let (sfx, tn) = if ft == FloatTy::F32 { ("f", "f32") } else { ("", "f64") };
                let c = match f {
                    FloatFn::Sqrt => format!("sqrt{}({})", sfx, vs[0]),
                    FloatFn::Abs => format!("fabs{}({})", sfx, vs[0]),
                    FloatFn::Floor => format!("floor{}({})", sfx, vs[0]),
                    FloatFn::Ceil => format!("ceil{}({})", sfx, vs[0]),
                    FloatFn::Round => format!("round{}({})", sfx, vs[0]),
                    FloatFn::Trunc => format!("trunc{}({})", sfx, vs[0]),
                    FloatFn::Min => format!("and_min_{}({}, {})", tn, vs[0], vs[1]),
                    FloatFn::Max => format!("and_max_{}({}, {})", tn, vs[0], vs[1]),
                    FloatFn::IsNan => format!("(bool)isnan({})", vs[0]),
                    FloatFn::IsFinite => format!("(bool)isfinite({})", vs[0]),
                };
                self.bind(e.ty, &c)
            }
            ExprKind::Exit(code) => {
                let c = v!(self.expr(code));
                self.line(&format!("and_exit({});", c));
                Val::Never
            }
            _ => unreachable!("`expr` sends only its own kinds to `builtin_expr`"),
        }
    }
}
