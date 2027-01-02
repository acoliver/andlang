//! Blocks, statements and closures.

use super::*;

impl<'a> FnEmitter<'a> {
    // -------------------------------------------------------- statements

    pub(super) fn block(&mut self, b: &Block) -> Val {
        let depth = self.frames.len();
        // What the loop iterates is destroyed before the temporaries it
        // may view.
        if self.func.holds_loop_source(b) {
            self.push_temps();
        }
        self.push_scope();
        for s in &b.stmts {
            if let Val::Never = self.stmt(s) {
                self.frames.truncate(depth);
                return Val::Never;
            }
        }
        let v = match &b.tail {
            Some(t) => {
                let td = self.push_temps();
                let v = self.expr(t);
                if !matches!(v, Val::Never) {
                    self.close(td);
                }
                v
            }
            None => Val::Unit,
        };
        if let Val::Never = v {
            self.frames.truncate(depth);
            return Val::Never;
        }
        self.close(depth);
        v
    }

    pub(super) fn stmt(&mut self, s: &Stmt) -> Val {
        if let Stmt::Defer(b) = s {
            for f in self.frames.iter_mut().rev() {
                if let Frame::Scope { defers, .. } = f {
                    defers.push(Rc::new(b.clone()));
                    break;
                }
            }
            return Val::Unit;
        }
        let depth = self.frames.len();
        if !self.func.is_loop_source(s) {
            self.push_temps();
        }
        // Bindings made while evaluating a discarded expression end with
        // that full expression. Moving destructures and `const ... else`
        // deliberately keep their bindings in the surrounding scope.
        if let Stmt::Expr(e) = s {
            let binding = match &e.kind {
                ExprKind::Is(_, _, true) => true,
                ExprKind::If(cond, _, None) => matches!(
                    &cond.kind, ExprKind::Unary(UnOp::Not, test)
                        if matches!(test.kind, ExprKind::Is(_, _, true))
                ),
                _ => false,
            };
            if !binding {
                self.push_scope();
            }
        }
        let v = self.stmt_inner(s);
        if !matches!(v, Val::Never) {
            self.close(depth);
        }
        self.frames.truncate(depth);
        v
    }

    /// One statement other than `defer` ([expr.block]).
    pub(super) fn stmt_inner(&mut self, s: &Stmt) -> Val {
        match s {
            // Only a moving binding must match. A discarded `is` can be false.
            Stmt::Expr(Expr { kind: ExprKind::Is(x, pat, true), loc, .. }) => self.destructure(x, pat, *loc),
            Stmt::Expr(e) => match self.expr(e) {
                Val::Never => Val::Never,
                _ => Val::Unit,
            },
            Stmt::Let(id, init) => self.let_stmt(*id, init.as_ref()),
            Stmt::LetRef(id, p) => {
                let ty = self.func.locals[*id].ty;
                if let Some(ct) = c_type(self.prog, ty) {
                    let ptr = lv!(self.pointer(p));
                    let name = self.local_name(*id);
                    self.line(&format!("{} *{} = {};", ct, name, ptr));
                } else if !self.eval_erased_place(p) {
                    return Val::Never;
                }
                Val::Unit
            }
            Stmt::Assign(p, e) => self.assign_stmt(p, e),
            Stmt::CompoundAssign(p, op, e, loc) => {
                let v = v!(self.expr(e));
                let (place, ty) = lv!(self.lvalue(p));
                let loc_args = self.loc_c(loc);
                let r = self.binary_op(*op, ty, e.ty, &place, &v, &loc_args);
                self.line(&format!("{} = {};", place, r));
                Val::Unit
            }
            Stmt::Defer(_) => unreachable!("handled by stmt"),
        }
    }

    /// A destructuring binding (`const (a, b) = t`): the pattern always
    /// matches, so a failed test is an internal error. The bound parts
    /// move out of the scrutinee; the rest of a temporary is dropped.
    fn destructure(&mut self, x: &Expr, pat: &Pat, loc: crate::ir::Loc) -> Val {
        let Some((val, ty, place)) = self.scrutinee(x, true) else { return Val::Never };
        let binds = self.owned_binds(pat);
        let fail = self.label();
        self.line("{");
        self.indent += 1;
        let may_fail = self.pat_code(pat, &val, ty, &fail);
        self.indent -= 1;
        self.line("}");
        if may_fail {
            let ok = self.label();
            self.line(&format!("goto {};", ok));
            self.line(&format!("{}: {}", fail, self.internal_panic(&loc)));
            self.line(&format!("{}: ;", ok));
        }
        self.bound(&binds);
        match &place {
            Some(p) => self.moved_parts(p, &binds),
            None => {
                self.register_temp(TempDrop { val, ty, except: Except::Static(except_rules(&binds)) });
            }
        }
        Val::Unit
    }

    /// `let`: declares the local, initializes it if it has a value, and
    /// sets its drop flag.
    fn let_stmt(&mut self, id: LocalId, init: Option<&Expr>) -> Val {
        let ty = self.func.locals[id].ty;
        let name = self.local_name(id);
        let value = match init {
            Some(e) => Some(v!(self.expr(e))),
            None => None,
        };
        if let Some(ct) = c_type(self.prog, ty) {
            match &value {
                Some(v) => self.line(&format!("{} {} = {};", ct, name, v)),
                None => self.line(&format!("{} {};", ct, name)),
            }
        }
        if self.owned(id) {
            if value.is_some() {
                self.init_place(&Place::local(id));
            } else {
                let f = self.flag(id);
                self.line(&format!("{} = false;", f));
            }
            self.scope_add(id);
        }
        Val::Unit
    }

    /// `p = e`: the new value is computed, then the old one destroyed
    /// (under the drop flag of an owned local), then stored.
    fn assign_stmt(&mut self, p: &Place, e: &Expr) -> Val {
        let v = v!(self.expr(e));
        let held = self.operands();
        self.hold(&v, e.ty);
        let (place, ty) = lv!(self.lvalue(p));
        self.release(held);
        if c_type(self.prog, ty).is_none() {
            return Val::Unit;
        }
        // The old value is destroyed after the new one is computed.
        if self.needs_drop(ty) {
            match p.root {
                Root::Local(id) if self.owned(id) && p.is_fields_only() => {
                    let rules: Vec<(Path, Option<String>)> = self
                        .path_flags
                        .get(&id)
                        .map(|v| v.iter().map(|(q, f)| (q.clone(), Some(f.clone()))).collect())
                        .unwrap_or_default();
                    let f = self.flag(id);
                    self.line(&format!("if ({}) {{", f));
                    self.indent += 1;
                    self.drop_at(&place, ty, &mut p.field_prefix(), &rules);
                    self.indent -= 1;
                    self.line("}");
                }
                _ => self.drop_value(&place, ty),
            }
        }
        self.line(&format!("{} = {};", place, v));
        self.init_place(p);
        Val::Unit
    }

    /// A closure value: its environment (pointers to the captured locals)
    /// and a C function lifted from its body ([abi.closure]).
    pub(super) fn closure(
        &mut self,
        e: &Expr,
        params: &[LocalId],
        body: &Expr,
        captures: &[(LocalId, bool)],
        locals: (usize, usize),
    ) -> Val {
        let prog = self.prog;
        let func = self.func;
        let caps: Vec<LocalId> =
            captures.iter().map(|c| c.0).filter(|&c| c_type(prog, func.locals[c].ty).is_some()).collect();
        let Some(env) = self.closure_env(&caps) else { return Val::Never };
        let name = {
            let mut l = self.lifted.borrow_mut();
            l.count += 1;
            format!("{}_closure{}", prefix(prog), l.count)
        };
        let mut child = FnEmitter {
            source_location: self.source_location,
            prog,
            func,
            strings: self.strings,
            glue: self.glue,
            out: String::new(),
            indent: 1,
            tmp: 0,
            loop_result: vec![None; func.loops],
            loop_label: vec![0; func.loops],
            frames: Vec::new(),
            path_flags: HashMap::new(),
            captures: caps.iter().enumerate().map(|(k, &c)| (c, k)).collect(),
            lifted: self.lifted,
            top: String::new(),
            ret_borrows: match e.ty {
                Ty::Fn(f) => holds_ref(prog, prog.fn_types[f as usize].ret),
                _ => false,
            },
            alias_binds: false,
            aliases: HashMap::new(),
            origins: HashMap::new(),
        };
        child.closure_prelude(params, body, locals);
        let depth = child.push_scope();
        for &p in params {
            child.scope_add(p);
        }
        child.push_temps();
        let v = child.expr(body);
        if !matches!(v, Val::Never) {
            child.close(depth);
        }
        if let Val::C(c) = v {
            child.line(&format!("return {};", c));
        }
        let sig = child.closure_signature(e.ty, params, &name);
        {
            let mut l = self.lifted.borrow_mut();
            let _ = writeln!(l.protos, "{};", sig);
            let body_text = format!("{} {{\n{}{}}}\n\n", sig, child.top, child.out);
            l.defs.push_str(&body_text);
        }
        let ct = c_type(prog, e.ty).unwrap();
        self.bind(e.ty, &format!("({}){{ .code = {}, .env = {} }}", ct, name, env))
    }

    /// The environment of a closure: an array of pointers to the captured
    /// locals that have storage, or `NULL`. None if a place diverges.
    fn closure_env(&mut self, caps: &[LocalId]) -> Option<String> {
        Some(if caps.is_empty() {
            "NULL".to_string()
        } else {
            let t = self.temp();
            let _ = writeln!(self.top, "    void *{}[{}];", t, caps.len());
            for (k, &c) in caps.iter().enumerate() {
                let ptr = self.pointer(&Place::local(c))?;
                self.line(&format!("{}[{}] = (void *){};", t, k, ptr));
            }
            format!("(void *){}", t)
        })
    }

    /// The start of a lifted closure's body: the environment pointer, the
    /// pattern-bound locals declared up front, and the drop flags of the
    /// locals (and moved-out paths) the closure owns.
    fn closure_prelude(&mut self, params: &[LocalId], body: &Expr, locals: (usize, usize)) {
        let (prog, func) = (self.prog, self.func);
        self.line("void **envp = (void **)env;");
        self.line("(void)envp;");
        for &p in params {
            if c_type(prog, func.locals[p].ty).is_some() {
                self.line(&format!("(void){};", self.local_name(p)));
            }
        }
        for (id, l) in func.locals.iter().enumerate().take(locals.1).skip(locals.0) {
            if l.pattern {
                if let Some(ct) = c_type(prog, l.ty) {
                    self.line(&format!("{} {};", ct, self.local_name(id)));
                }
            }
        }
        let mut moved = Vec::new();
        collect_moved_paths(prog, func, body, &mut moved);
        for (id, l) in func.locals.iter().enumerate().take(locals.1).skip(locals.0) {
            if self.owned(id) {
                let init = matches!(l.kind, LocalKind::Param(_));
                self.line(&format!("bool {} = {};", self.flag(id), init));
            }
        }
        for (k, (id, path)) in moved.into_iter().enumerate() {
            if id < locals.0 || id >= locals.1 || !self.owned(id) {
                continue;
            }
            let fname = format!("d{}_{}", id, k);
            let init = matches!(func.locals[id].kind, LocalKind::Param(_));
            self.line(&format!("bool {} = {};", fname, init));
            self.path_flags.entry(id).or_default().push((path, fname));
        }
    }

    /// The C signature of the function lifted from a closure of type `ty`,
    /// named `name`, with the environment as its first parameter.
    fn closure_signature(&mut self, ty: Ty, params: &[LocalId], name: &str) -> String {
        let (prog, func) = (self.prog, self.func);
        let Ty::Fn(f) = ty else { unreachable!("closure of a non-function type") };
        let names: Vec<String> = params
            .iter()
            .filter(|&&p| c_type(prog, func.locals[p].ty).is_some())
            .map(|&p| self.local_name(p))
            .collect();
        let ft = &prog.fn_types[f as usize];
        let mut all_names = Vec::new();
        let mut it = names.into_iter();
        for &(_, t) in &ft.params {
            all_names.push(if c_type(prog, t).is_some() { it.next().unwrap() } else { String::new() });
        }
        let (ret, ps) = fn_c_parts(prog, ft, Some(&all_names));
        let mut sig_params = vec!["void *env".to_string()];
        sig_params.extend(ps);
        let sig = format!("static AND_UNUSED {} {}({})", ret, name, sig_params.join(", "));
        sig
    }

    /// The C expression for a non-short-circuit binary operator applied to
    /// two already-evaluated operands.
    pub(super) fn binary_op(&self, op: BinOp, lt: Ty, rt: Ty, l: &str, r: &str, loc: &str) -> String {
        if let Ty::Float(f) = lt {
            return match op {
                BinOp::Rem => {
                    let fmod = if f == FloatTy::F32 { "fmodf" } else { "fmod" };
                    format!("{}({}, {})", fmod, l, r)
                }
                _ => format!("({} {} {})", l, op.symbol(), r),
            };
        }
        if matches!(lt, Ty::Str | Ty::String) {
            let view = |t: Ty, v: &str| {
                if t == Ty::String {
                    format!("and_string_as_str({})", v)
                } else {
                    v.to_string()
                }
            };
            let (l, r) = (view(lt, l), view(rt, r));
            let sym = op.symbol();
            return if matches!(op, BinOp::Eq | BinOp::Ne) {
                let neg = if op == BinOp::Ne { "!" } else { "" };
                format!("{}and_str_eq({}, {})", neg, l, r)
            } else {
                format!("(and_str_cmp({}, {}) {} 0)", l, r, sym)
            };
        }
        if matches!(lt, Ty::Bool | Ty::Char) {
            return format!("({} {} {})", l, op.symbol(), r);
        }
        let suffix = |t: Ty| int_ty(t).name();
        match op {
            BinOp::Add => format!("and_add_{}({}, {}, {})", suffix(lt), l, r, loc),
            BinOp::Sub => format!("and_sub_{}({}, {}, {})", suffix(lt), l, r, loc),
            BinOp::Mul => format!("and_mul_{}({}, {}, {})", suffix(lt), l, r, loc),
            BinOp::Div => format!("and_div_{}({}, {}, {})", suffix(lt), l, r, loc),
            BinOp::Rem => format!("and_rem_{}({}, {}, {})", suffix(lt), l, r, loc),
            BinOp::WrappingAdd => format!("and_wrapping_add_{}({}, {})", suffix(lt), l, r),
            BinOp::WrappingSub => format!("and_wrapping_sub_{}({}, {})", suffix(lt), l, r),
            BinOp::WrappingMul => format!("and_wrapping_mul_{}({}, {})", suffix(lt), l, r),
            BinOp::WrappingShl | BinOp::WrappingShr => {
                let name = if op == BinOp::WrappingShl { "shl" } else { "shr" };
                // The count is masked to the bit width, which divides 2^32,
                // so truncating it first keeps the same low bits.
                let count = if int_ty(rt).signed() {
                    format!("(uint32_t)(uint64_t)(int64_t){}", r)
                } else {
                    format!("(uint32_t){}", r)
                };
                format!("and_wrapping_{}_{}({}, {})", name, suffix(lt), l, count)
            }
            BinOp::Shl | BinOp::Shr => {
                let name = if op == BinOp::Shl { "shl" } else { "shr" };
                // Negative counts become huge unsigned values and panic like
                // any other count >= the bit width.
                let count = if int_ty(rt).signed() {
                    format!("(uint64_t)(int64_t){}", r)
                } else {
                    format!("(uint64_t){}", r)
                };
                format!("and_{}_{}({}, {}, {})", name, suffix(lt), l, count, loc)
            }
            BinOp::BitAnd | BinOp::BitOr | BinOp::BitXor => {
                format!("({})({} {} {})", c_int_type(int_ty(lt)), l, op.symbol(), r)
            }
            BinOp::Eq | BinOp::Ne | BinOp::Lt | BinOp::Gt | BinOp::Le | BinOp::Ge => {
                format!("({} {} {})", l, op.symbol(), r)
            }
            BinOp::And | BinOp::Or => unreachable!("short-circuit operators are emitted separately"),
        }
    }

    pub(super) fn convert(&self, conv: Conversion, from: Ty, to: Ty, v: &str) -> String {
        match (from, to) {
            (Ty::Float(_), Ty::Int(t)) => format!("and_f2i_{}((double){})", t.name(), v),
            (_, Ty::Float(f)) => format!("({}){}", c_float_type(f), v),
            (_, Ty::Char) => format!("(uint32_t){}", v),
            (_, Ty::Int(t)) => {
                let target = c_int_type(t);
                match conv {
                    Conversion::Lossless => format!("({}){}", target, v),
                    // Converting through the unsigned type of the target
                    // makes the wrap well-defined in C.
                    Conversion::Wrapping => format!("({})({}){}", target, c_uint_type(t), v),
                }
            }
            _ => unreachable!("unsupported conversion {:?} -> {:?}", from, to),
        }
    }
}
