//! The function checker: its state, type variables and unification ([types.infer]), and scopes.

use super::*;

impl<'g, 'a> FnChecker<'g, 'a> {
    pub(super) fn new(g: &'g mut Globals<'a>, ret: Ty, const_ctx: bool) -> Self {
        FnChecker {
            g,
            vars: Vec::new(),
            locals: Vec::new(),
            scopes: Vec::new(),
            loops: Vec::new(),
            n_loops: 0,
            current_fn: None,
            ret,
            const_ctx,
            self_ty: None,
            cond_names: Vec::new(),
            uninferred: Vec::new(),
            pending_inference: Vec::new(),
            ignored_results: Vec::new(),
            defer_barrier: None,
            mut_views: Vec::new(),
            closures: std::cell::RefCell::new(Vec::new()),
            unsafe_depth: 0,
            unchecked_depth: 0,
            std_callee: false,
            recv_let: Vec::new(),
            assign_lets: None,
            ret_loop: None,
            contract: None,
            purity: None,
            invariant_of: None,
            receiver_moves: Vec::new(),
        }
    }

    pub(super) fn err(&mut self, code: &'static str, span: Span, msg: impl Into<String>) {
        self.g.diags.push(Diagnostic::error(code, span, msg));
    }

    pub(super) fn push(&mut self, d: Diagnostic) {
        self.g.diags.push(d);
    }

    pub(super) fn loc(&self, span: Span) -> Loc {
        let (line, col) = self.g.sources.get(span.source).line_col(span.start);
        Loc { span, line, col }
    }

    // ------------------------------------------------------------ inference

    pub(super) fn fresh(&mut self, class: Class) -> Ty {
        self.vars.push(Var { binding: None, class });
        Ty::Infer(self.vars.len() as u32 - 1)
    }

    pub(super) fn resolve(&self, mut t: Ty) -> Ty {
        while let Ty::Infer(v) = t {
            match self.vars[v as usize].binding {
                Some(b) => t = b,
                None => return t,
            }
        }
        t
    }

    pub(super) fn class_of(&self, t: Ty) -> Option<Class> {
        match self.resolve(t) {
            Ty::Infer(v) => Some(self.vars[v as usize].class),
            _ => None,
        }
    }

    pub(super) fn class_accepts(c: Class, t: Ty) -> bool {
        match c {
            Class::Any => true,
            Class::Num => matches!(t, Ty::Int(_) | Ty::Float(_)),
            Class::Int => matches!(t, Ty::Int(_)),
            Class::Float => matches!(t, Ty::Float(_)),
        }
    }

    pub(super) fn meet(a: Class, b: Class) -> Option<Class> {
        use Class::*;
        Some(match (a, b) {
            (Any, x) | (x, Any) => x,
            (Num, x) | (x, Num) => x,
            (Int, Int) => Int,
            (Float, Float) => Float,
            _ => return None,
        })
    }

    /// Unifies `a` with `b` if they fit, and otherwise leaves every
    /// variable as it was (a failed `unify` may bind some parts of a
    /// compound type before it finds the mismatch).
    pub(super) fn try_unify(&mut self, a: Ty, b: Ty) -> bool {
        let saved = self.vars.clone();
        let ok = self.unify(a, b);
        if !ok {
            self.vars = saved;
        }
        ok
    }

    pub(super) fn unify(&mut self, a: Ty, b: Ty) -> bool {
        let (a, b) = (self.resolve(a), self.resolve(b));
        if a == b {
            return true;
        }
        match (a, b) {
            (Ty::Error, _) | (_, Ty::Error) => true,
            (Ty::Infer(v), Ty::Infer(w)) => {
                let Some(c) = Self::meet(self.vars[v as usize].class, self.vars[w as usize].class) else {
                    return false;
                };
                self.vars[w as usize].class = c;
                self.vars[v as usize].binding = Some(Ty::Infer(w));
                true
            }
            (Ty::Infer(v), t) | (t, Ty::Infer(v)) => {
                if !Self::class_accepts(self.vars[v as usize].class, t) {
                    return false;
                }
                self.vars[v as usize].binding = Some(t);
                true
            }
            (Ty::Tuple(x), Ty::Tuple(y)) => {
                let (xs, ys) = (self.g.tuples[x as usize].clone(), self.g.tuples[y as usize].clone());
                xs.len() == ys.len() && xs.iter().zip(&ys).all(|(&a, &b)| self.unify(a, b))
            }
            (Ty::Array(x), Ty::Array(y)) => {
                let ((ex, nx), (ey, ny)) = (self.g.arrays[x as usize], self.g.arrays[y as usize]);
                nx == ny && self.unify(ex, ey)
            }
            (Ty::Slice(x), Ty::Slice(y)) => {
                let (ex, ey) = (self.g.slices[x as usize], self.g.slices[y as usize]);
                self.unify(ex, ey)
            }
            (Ty::Boxed(x), Ty::Boxed(y)) => {
                let (ex, ey) = (self.g.boxes[x as usize], self.g.boxes[y as usize]);
                self.unify(ex, ey)
            }
            (Ty::Ref(x), Ty::Ref(y)) | (Ty::Ptr(x), Ty::Ptr(y)) => {
                let ((tx, mx), (ty, my)) = (self.g.refs[x as usize], self.g.refs[y as usize]);
                mx == my && self.unify(tx, ty)
            }
            (Ty::Fn(x), Ty::Fn(y)) => {
                let (fx, fy) = (self.g.fn_types[x as usize].clone(), self.g.fn_types[y as usize].clone());
                // A C function pointer is not a closure ([ffi.fnptr]).
                fx.c_abi == fy.c_abi
                    && fx.params.len() == fy.params.len()
                    && fx.params.iter().zip(&fy.params).all(|(a, b)| a.0 == b.0 && self.unify(a.1, b.1))
                    && self.unify(fx.ret, fy.ret)
            }
            (Ty::Struct(_), Ty::Struct(_)) | (Ty::Enum(_), Ty::Enum(_)) => self.unify_nominal(a, b),
            _ => false,
        }
    }

    /// Restricts `t` to the class `c` (an integer, a float, or a number).
    pub(super) fn require(&mut self, t: Ty, c: Class) -> bool {
        match self.resolve(t) {
            Ty::Error | Ty::Never => true,
            Ty::Infer(v) => match Self::meet(self.vars[v as usize].class, c) {
                Some(m) => {
                    self.vars[v as usize].class = m;
                    true
                }
                None => false,
            },
            t => Self::class_accepts(c, t),
        }
    }

    pub(super) fn show(&self, t: Ty) -> String {
        match self.resolve(t) {
            Ty::Infer(v) => match self.vars[v as usize].class {
                Class::Int => "integer".into(),
                Class::Float => "float".into(),
                Class::Num => "number".into(),
                Class::Any => "_".into(),
            },
            Ty::Tuple(t) => {
                let elems: Vec<String> =
                    self.g.tuples[t as usize].clone().into_iter().map(|e| self.show(e)).collect();
                format!("({})", elems.join(", "))
            }
            Ty::Array(a) => {
                let (e, n) = self.g.arrays[a as usize];
                format!("[{}; {}]", self.show(e), n)
            }
            Ty::Slice(s) => format!("[{}]", self.show(self.g.slices[s as usize])),
            Ty::Boxed(b) => format!("Box[{}]", self.show(self.g.boxes[b as usize])),
            Ty::Fn(f) => ir::fn_ty_name(&self.g.fn_types[f as usize].clone(), &|t| self.show(t)),
            Ty::Ref(r) => {
                let (t, m) = self.g.refs[r as usize];
                format!("{}ref {}", if m { "mut " } else { "" }, self.show(t))
            }
            Ty::Ptr(r) => {
                let (t, m) = self.g.refs[r as usize];
                format!("*{}{}", if m { "mut " } else { "" }, self.show(t))
            }
            t => self.g.ty_name(t),
        }
    }

    /// Checks that a value of type `actual` can be used where `expected` is
    /// required (`Never` coerces to everything, [types.conv]).
    pub(super) fn coerce(&mut self, actual: Ty, expected: Ty, span: Span, what: &str) -> bool {
        if self.resolve(actual) == Ty::Never {
            return true;
        }
        if self.unify(actual, expected) {
            return true;
        }
        let msg =
            format!("mismatched types: {} `{}`, found `{}`", what, self.show(expected), self.show(actual));
        let mut d = Diagnostic::error("E0401", span, msg);
        if self.class_of(actual) == Some(Class::Int) && matches!(self.resolve(expected), Ty::Float(_)) {
            d = d.with_help(
                "integers do not convert to floats implicitly; write a float literal such as `1.0`",
            );
        }
        self.push(d);
        false
    }

    // ---------------------------------------------------------------- scopes

    pub(super) fn lookup(&self, name: &str) -> Option<LocalId> {
        let id = self
            .scopes
            .iter()
            .rev()
            .flat_map(|s| s.iter().rev())
            .copied()
            .find(|&id| self.locals[id].name == name)?;
        self.capture(id, false);
        Some(id)
    }

    /// A use of local `id`: inside closures declared after it, a capture.
    pub(super) fn capture(&self, id: LocalId, mutable: bool) {
        for (start, caps) in self.closures.borrow_mut().iter_mut() {
            if id >= *start {
                continue;
            }
            match caps.iter_mut().find(|(c, _)| *c == id) {
                Some(c) => c.1 |= mutable,
                None => caps.push((id, mutable)),
            }
        }
    }

    pub(super) fn declare(&mut self, name: &str, decl: Span, ty: Ty, kind: LocalKind) -> LocalId {
        let id = self.locals.len();
        self.locals.push(LocalInfo {
            name: name.to_string(),
            ty,
            kind,
            decl,
            pattern: false,
            hidden: false,
            ref_temporary: false,
            iterates: false,
        });
        self.scopes.last_mut().unwrap().push(id);
        id
    }

    /// A hidden local holding the borrow `v`, and the statement that binds
    /// it. It is in no scope: nothing can name it.
    pub(super) fn hold(&mut self, v: ir::Expr, span: Span) -> (LocalId, ir::Stmt) {
        let id = self.locals.len();
        self.locals.push(LocalInfo {
            name: "(recv)".to_string(),
            ty: v.ty,
            kind: LocalKind::Const,
            decl: span,
            pattern: false,
            hidden: true,
            ref_temporary: false,
            iterates: false,
        });
        (id, ir::Stmt::Let(id, Some(v)))
    }

    pub(super) fn unknown_name(&mut self, id: &ast::Ident) {
        if self.cond_names.contains(&id.name) {
            let d = Diagnostic::error(
                "E0310",
                id.span,
                format!("`{}` is bound by an `is` test and is not in scope here", id.name),
            )
            .with_help("`is` bindings are visible only in the rest of an `&&` chain and the block it guards");
            self.push(d);
            return;
        }
        if self.misplaced_result(id) || self.misplaced_in_invariant(id) {
            return;
        }
        let mut d = Diagnostic::error("E0305", id.span, format!("unknown name `{}`", id.name));
        if let Some(s) = self.suggest(&id.name) {
            d = d.with_help(format!("a similar name exists: `{}`", s));
        }
        self.push(d);
    }

    pub(super) fn suggest(&self, name: &str) -> Option<String> {
        let mut candidates: Vec<String> = self.g.items.keys().cloned().collect();
        candidates.extend(["print", "println", "eprint", "eprintln"].iter().map(|s| s.to_string()));
        for s in &self.scopes {
            for &id in s {
                if !self.locals[id].name.starts_with('(') {
                    candidates.push(self.locals[id].name.clone());
                }
            }
        }
        candidates.sort();
        candidates.dedup();
        candidates.into_iter().filter(|c| edit_distance(c, name) <= 2).min_by_key(|c| edit_distance(c, name))
    }
}
