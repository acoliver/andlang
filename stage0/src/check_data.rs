//! Checking of the memory and text features: array literals, indexing and
//! slicing ([types.array], [types.slice]), strings and characters
//! ([types.string], [types.char]), interpolated strings as values and format
//! specs ([lex.literal.interp], [std.fmt.spec]), boxes ([mem.box]), `ref`
//! bindings ([stmt.ref]), `defer` ([stmt.defer]), and the built-in methods
//! of the standard types (core/stdlib.md).
//!
//! A child module of `check`, so it extends `FnChecker` directly.

use super::*;
use crate::ir::{FmtSpec, Intrinsic as In, IterSrc, Proj};

const USIZE: Ty = Ty::Int(IntTy::Usize);
const U32: Ty = Ty::Int(IntTy::U32);

/// Parses `[[fill]align][sign][#][0][width][.precision][type]`.
pub(super) fn parse_spec(s: &str) -> Option<FmtSpec> {
    let cs: Vec<char> = s.chars().collect();
    let mut i = 0;
    let mut spec = FmtSpec {
        fill: ' ',
        align: None,
        plus: false,
        alt: false,
        zero: false,
        width: None,
        precision: None,
        kind: ' ',
    };
    let is_align = |c: char| matches!(c, '<' | '>' | '^');
    if cs.len() >= 2 && is_align(cs[1]) {
        spec.fill = cs[0];
        spec.align = Some(cs[1]);
        i = 2;
    } else if !cs.is_empty() && is_align(cs[0]) {
        spec.align = Some(cs[0]);
        i = 1;
    }
    if i < cs.len() && (cs[i] == '+' || cs[i] == '-') {
        spec.plus = cs[i] == '+';
        i += 1;
    }
    if i < cs.len() && cs[i] == '#' {
        spec.alt = true;
        i += 1;
    }
    if i < cs.len() && cs[i] == '0' {
        spec.zero = true;
        i += 1;
    }
    let digits = |i: &mut usize| -> Option<u32> {
        let start = *i;
        while *i < cs.len() && cs[*i].is_ascii_digit() {
            *i += 1;
        }
        if *i == start {
            return None;
        }
        cs[start..*i].iter().collect::<String>().parse().ok()
    };
    let w = digits(&mut i);
    if w.is_some() {
        spec.width = w;
    }
    if i < cs.len() && cs[i] == '.' {
        i += 1;
        spec.precision = Some(digits(&mut i)?);
    }
    if i < cs.len() && matches!(cs[i], '?' | 'x' | 'X' | 'o' | 'b' | 'e') {
        spec.kind = cs[i];
        i += 1;
    }
    (i == cs.len()).then_some(spec)
}

/// The source of a `for` loop: built in, or the iteration protocol.
pub(super) enum Src {
    Builtin((IterSrc, Ty, bool, Option<ir::Stmt>)),
    Proto(Recv),
}

impl FnChecker<'_, '_> {
    /// Element type of an array or slice type.
    pub(super) fn elem_of(&self, t: Ty) -> Option<Ty> {
        match self.resolve(t) {
            Ty::Array(a) => Some(self.g.arrays[a as usize].0),
            Ty::Slice(s) => Some(self.g.slices[s as usize]),
            t @ Ty::Struct(_) => self.g.list_elem(t),
            _ => None,
        }
    }

    pub(super) fn boxed_of(&self, t: Ty) -> Option<Ty> {
        match self.resolve(t) {
            Ty::Boxed(b) => Some(self.g.boxes[b as usize]),
            _ => None,
        }
    }

    /// The type a box or a borrow points to.
    pub(super) fn pointee_of(&self, t: Ty) -> Option<Ty> {
        match self.resolve(t) {
            Ty::Boxed(b) => Some(self.g.boxes[b as usize]),
            Ty::Ref(r) => Some(self.g.refs[r as usize].0),
            _ => None,
        }
    }

    /// The target of a `Deref` projection: a box, a borrow or a raw pointer.
    pub(super) fn deref_target(&self, t: Ty) -> Option<Ty> {
        match self.resolve(t) {
            Ty::Ptr(r) => Some(self.g.refs[r as usize].0),
            _ => self.pointee_of(t),
        }
    }

    /// A borrow read as the value it borrows (operands, formatting, and
    /// where the borrowed type is expected).
    pub(super) fn deref_value(&mut self, e: ir::Expr) -> ir::Expr {
        match self.resolve(e.ty) {
            Ty::Ref(r) => {
                let inner = self.g.refs[r as usize].0;
                let loc = e.loc;
                ir::Expr { kind: ir::ExprKind::Deref(Box::new(e)), ty: inner, loc }
            }
            _ => e,
        }
    }

    /// Field and method access go through boxes and borrows ([mem.box],
    /// [expr.method]).
    pub(super) fn auto_deref(&mut self, mut e: ir::Expr) -> ir::Expr {
        while let Some(inner) = self.pointee_of(e.ty) {
            let loc = e.loc;
            e = ir::Expr { kind: ir::ExprKind::Deref(Box::new(e)), ty: inner, loc };
        }
        e
    }

    /// Adds `Deref` projections while the place holds a box.
    pub(super) fn deref_place(&mut self, p: &mut ir::Place, t: &mut Ty) {
        while let Some(inner) = self.pointee_of(*t) {
            p.path.push(Proj::Deref);
            *t = inner;
        }
    }

    /// `e` used where `expected` is required: also accepts a `String` where
    /// a `str` is expected, by borrowing it ([types.conv]).
    #[allow(clippy::excessive_nesting)] // size debt: split this function
    pub(super) fn coerce_expr(
        &mut self,
        e: ir::Expr,
        expected: Ty,
        span: Span,
        what: &str,
    ) -> (ir::Expr, bool) {
        if self.resolve(e.ty) == Ty::String && self.resolve(expected) == Ty::Str {
            return (self.as_str(e), true);
        }
        let (e, converted) = self.coerce_pointer(e, expected, span);
        if converted {
            return (e, true);
        }
        let (at, et) = (self.resolve(e.ty), self.resolve(expected));
        // A place where a borrow of it is expected is borrowed ([own.ref]).
        if let (Ty::Ref(r), false) = (et, matches!(at, Ty::Ref(_) | Ty::Never | Ty::Error)) {
            let (inner, mutable) = self.g.refs[r as usize];
            if let Some(p) = ir::place_of(&e) {
                if self.unify(at, inner) {
                    if mutable && !self.place_is_mutable(&p) {
                        let n = self.place_name(&p);
                        self.push(
                            Diagnostic::error(
                                "E0604",
                                span,
                                format!("cannot borrow `{}` as `mut ref`: it is not mutable", n),
                            )
                            .with_help("declare it with `var`, or take it as a `mut` parameter"),
                        );
                        return (e, false);
                    }
                    let loc = e.loc;
                    return (ir::Expr { kind: ir::ExprKind::AddrOf(p, mutable), ty: expected, loc }, true);
                }
            } else if self.unify(at, inner) {
                let d = Diagnostic::error("E0614", span, "a borrow of a temporary value cannot be kept")
                    .with_help("bind the value first: `const v = ...`, then borrow `v`");
                self.push(d);
                return (e, false);
            }
        }
        // A borrow where the borrowed type is expected is read through.
        if let (Ty::Ref(r), false) = (at, matches!(et, Ty::Ref(_) | Ty::Infer(_))) {
            let inner = self.g.refs[r as usize].0;
            if self.unify(inner, expected) {
                return (self.deref_value(e), true);
            }
        }
        let ok = self.coerce(e.ty, expected, span, what);
        (e, ok)
    }

    pub(super) fn as_str(&mut self, e: ir::Expr) -> ir::Expr {
        let loc = e.loc;
        ir::Expr {
            kind: ir::ExprKind::Intrinsic(In::StringAsStr, vec![CallArg::Borrow(e)]),
            ty: Ty::Str,
            loc,
        }
    }

    /// A `str` view of a `str` or `String` value.
    fn str_view(&mut self, e: ir::Expr) -> ir::Expr {
        if self.resolve(e.ty) == Ty::String {
            self.as_str(e)
        } else {
            e
        }
    }

    // ------------------------------------------------------------ literals

    pub(super) fn array_lit(&mut self, elems: &[ast::Expr], hint: Option<Ty>, span: Span) -> ir::Expr {
        let loc = self.loc(span);
        let et = match hint.and_then(|h| self.elem_of(h)) {
            Some(t) => t,
            None => self.fresh(Class::Any),
        };
        let mut vals = Vec::new();
        for x in elems {
            let v = self.expr_hint(x, Some(et));
            let (v, _) = self.coerce_expr(v, et, x.span, "the array's elements have type");
            vals.push(v);
        }
        let ty = self.g.intern_array(et, vals.len() as u64);
        ir::Expr { kind: ir::ExprKind::Array(vals), ty, loc }
    }

    pub(super) fn repeat_lit(
        &mut self,
        value: &ast::Expr,
        count: &ast::Expr,
        hint: Option<Ty>,
        span: Span,
    ) -> ir::Expr {
        let loc = self.loc(span);
        let elem_hint = hint.and_then(|h| self.elem_of(h));
        let v = self.expr_hint(value, elem_hint);
        if let Some(t) = elem_hint {
            self.coerce(v.ty, t, value.span, "expected");
        }
        let c = self.expr_hint(count, Some(USIZE));
        if !self.coerce(c.ty, USIZE, count.span, "the length of an array has type") {
            return error_expr(loc);
        }
        let n = match c.kind {
            ir::ExprKind::Int(n) if (0..=u32::MAX as i128).contains(&n) => n as u64,
            ir::ExprKind::Int(_) => {
                self.err("E0105", count.span, "the array length is too large");
                return error_expr(loc);
            }
            _ if self.resolve(c.ty) == Ty::Error => return error_expr(loc),
            _ => {
                self.push(
                    Diagnostic::error(
                        "E1004",
                        count.span,
                        "the length in `[value; length]` must be a constant",
                    )
                    .with_help("use a literal or a `const`"),
                );
                return error_expr(loc);
            }
        };
        let vt = self.resolve(v.ty);
        if !matches!(vt, Ty::Infer(_) | Ty::Error) && !self.g.is_copy(vt) {
            let msg =
                format!("`[value; length]` copies the value, but `{}` is not a copy type", self.show(vt));
            self.push(
                Diagnostic::error("E0501", value.span, msg)
                    .with_help("write the elements out, or build the array with a loop"),
            );
            return error_expr(loc);
        }
        let ty = self.g.intern_array(v.ty, n);
        ir::Expr { kind: ir::ExprKind::Repeat(Box::new(v), n), ty, loc }
    }

    /// A string literal used as a value: `str`, or a new `String` if it
    /// interpolates ([lex.literal.interp]).
    pub(super) fn str_lit(&mut self, pieces: &[StrPiece], span: Span) -> ir::Expr {
        let loc = self.loc(span);
        if let [StrPiece::Text(s)] = pieces {
            return ir::Expr { kind: ir::ExprKind::Str(s.clone()), ty: Ty::Str, loc };
        }
        if pieces.is_empty() {
            return ir::Expr { kind: ir::ExprKind::Str(String::new()), ty: Ty::Str, loc };
        }
        if self.const_ctx {
            self.err("E1004", span, "not a constant expression: an interpolated string allocates a `String`");
            return error_expr(loc);
        }
        match self.interp_parts(pieces) {
            Some(parts) => ir::Expr { kind: ir::ExprKind::Format(parts), ty: Ty::String, loc },
            None => error_expr(loc),
        }
    }

    /// The parts of an interpolated string, with their types checked for
    /// `Display` or the format spec.
    pub(super) fn interp_parts(&mut self, pieces: &[StrPiece]) -> Option<Vec<FmtPart>> {
        let mut parts = Vec::new();
        let mut ok = true;
        for p in pieces {
            match p {
                StrPiece::Text(s) => parts.push(FmtPart::Text(s.clone())),
                StrPiece::Interp { expr, spec } => {
                    let v = self.expr(expr);
                    match self.fmt_part(v, spec.as_deref(), expr.span) {
                        Some(part) => parts.push(part),
                        None => ok = false,
                    }
                }
            }
        }
        ok.then_some(parts)
    }

    fn fmt_part(&mut self, v: ir::Expr, spec: Option<&str>, span: Span) -> Option<FmtPart> {
        let v = self.deref_value(v);
        let t = self.resolve(v.ty);
        let class = self.class_of(v.ty);
        let int = matches!(t, Ty::Int(_)) || matches!(class, Some(Class::Int | Class::Num));
        let float = matches!(t, Ty::Float(_)) || class == Some(Class::Float);
        let any = matches!(t, Ty::Never | Ty::Error);
        let display = int || float || any || matches!(t, Ty::Bool | Ty::Str | Ty::String | Ty::Char);
        // A user type or a generic parameter formats with its `Display`
        // or `Debug` implementation ([trait.builtin]).
        if !display && (spec.is_none() || spec == Some("?")) {
            let tr = if spec.is_none() { super::gen::DISPLAY } else { super::gen::DEBUG };
            if let Some(f) = self.user_fmt(t, tr) {
                return Some(FmtPart::User(v, f, vec![t]));
            }
        }
        let Some(text) = spec else {
            if !display {
                let msg = format!(
                    "`{}` does not implement `Display`, so it cannot be formatted with `{{}}`",
                    self.show(v.ty)
                );
                if matches!(t, Ty::Param(_)) {
                    self.push(
                        Diagnostic::error("E0702", span, msg).with_help("add the bound: `[T: Display]`"),
                    );
                } else {
                    self.push(Diagnostic::error("E0703", span, msg).with_help(
                        "implement `Display` for the type, or format its fields, for example `{p.x}`",
                    ));
                }
                return None;
            }
            return Some(FmtPart::Value(v));
        };
        let Some(s) = parse_spec(text) else {
            let d = Diagnostic::error("E0203", span, format!("invalid format specification `{}`", text))
                .with_help(
                "the form is `[[fill]align][sign][#][0][width][.precision][type]`, for example `{x:>8.2}`",
            );
            self.push(d);
            return None;
        };
        let (allowed, tr) = match s.kind {
            ' ' => (display, "Display"),
            '?' => (display, "Debug"),
            'x' => (int || any, "LowerHex"),
            'X' => (int || any, "UpperHex"),
            'o' => (int || any, "Octal"),
            'b' => (int || any, "Binary"),
            _ => (int || float || any, "LowerExp"),
        };
        if !allowed {
            let msg = format!(
                "`{}` does not implement `{}`, so it cannot be formatted with `{{:{}}}`",
                self.show(v.ty),
                tr,
                text
            );
            self.push(Diagnostic::error("E0703", span, msg));
            return None;
        }
        let plain = FmtSpec { kind: s.kind, ..parse_spec("").unwrap() };
        Some(if s == plain && s.kind == ' ' {
            FmtPart::Value(v)
        } else if s == plain && s.kind == '?' {
            FmtPart::Debug(v)
        } else {
            FmtPart::Spec(v, s)
        })
    }

    // ------------------------------------------------- indexing and slicing

    /// `base[index]` and slicing `base[a..b]`.
    pub(super) fn index_expr(&mut self, base: &ast::Expr, index: &ast::Expr, span: Span) -> ir::Expr {
        let loc = self.loc(span);
        if let Some(e) = self.index_method(base, index, span) {
            return self.deref_value(e);
        }
        let b = self.expr(base);
        let b = self.auto_deref(b);
        if let A::Range { start, end, inclusive } = &index.kind {
            return self.slice_of(b, start.as_deref(), end.as_deref(), *inclusive, span);
        }
        let i = self.expr_hint(index, Some(USIZE));
        let it = self.resolve(b.ty);
        if matches!(it, Ty::Str | Ty::String) {
            self.push(
                Diagnostic::error("E0410", span, format!("a `{}` cannot be indexed by an integer", self.show(it)))
                    .with_help("use `s.byte_at(i)` for a byte, `s.chars()` for characters, or slice it with a range: `s[a..b]`"),
            );
            return error_expr(loc);
        }
        if it == Ty::Error {
            return error_expr(loc);
        }
        let Some(et) = self.elem_of(it) else {
            let msg = format!("the type `{}` cannot be indexed", self.show(it));
            self.err("E0405", span, msg);
            return error_expr(loc);
        };
        if !self.coerce(i.ty, USIZE, index.span, "indices have type") {
            return error_expr(loc);
        }
        ir::Expr { kind: ir::ExprKind::Index(Box::new(b), Box::new(i)), ty: et, loc }
    }

    /// The type of a variable or a field path of one, without checking it.
    fn simple_type(&self, e: &ast::Expr) -> Option<Ty> {
        match &e.kind {
            A::Name(id) => self.lookup(&id.name).map(|l| self.locals[l].ty),
            A::Paren(b) => self.simple_type(b),
            A::Field { base, name } => {
                let mut t = self.resolve(self.simple_type(base)?);
                while let Some(inner) = self.pointee_of(t) {
                    t = self.resolve(inner);
                }
                let Ty::Struct(s) = t else { return None };
                self.g.structs[s as usize].fields.iter().find(|f| f.name == name.name).map(|f| f.ty)
            }
            _ => None,
        }
    }

    /// Whether `base[i]` calls the `index` method of a library type (`Map`)
    /// rather than naming an element ([expr.index]).
    pub(super) fn index_hook(&self, base: &ast::Expr) -> bool {
        let Some(t) = self.simple_type(base) else { return false };
        let mut t = self.resolve(t);
        while let Some(inner) = self.pointee_of(t) {
            t = self.resolve(inner);
        }
        let Ty::Struct(s) = t else { return false };
        let tpl = self.g.nominal_template(t);
        let Ty::Struct(ts) = tpl else { return false };
        self.g.list_tpl != Some(ts)
            && self.g.is_std(self.g.structs[s as usize].decl.name.span)
            && self.g.methods(tpl).is_some_and(|m| m.contains_key("index"))
    }

    /// Whether `e` is a field path into `x[i]`, where `x` is a mutable
    /// variable of a library type with an `index_mut` method (`Arena`).
    pub(super) fn mut_index_root(&self, e: &ast::Expr) -> bool {
        match &e.kind {
            A::Paren(b) | A::Field { base: b, .. } | A::TupleField { base: b, .. } => self.mut_index_root(b),
            A::Index { base, index } if !matches!(index.kind, A::Range { .. }) && self.index_hook(base) => {
                let mut root = &**base;
                while let A::Field { base, .. } | A::Paren(base) = &root.kind {
                    root = base;
                }
                let A::Name(id) = &root.kind else { return false };
                let Some(l) = self.lookup(&id.name) else { return false };
                let mutable =
                    matches!(self.locals[l].kind, LocalKind::Var | LocalKind::Param(ParamMode::Mut));
                let t = self.simple_type(base).map(|t| self.resolve(t));
                mutable
                    && t.is_some_and(|t| {
                        self.g
                            .methods(self.g.nominal_template(t))
                            .is_some_and(|m| m.contains_key("index_mut"))
                    })
            }
            _ => false,
        }
    }

    /// `m[k]` through the `index` method: the borrow it returns.
    pub(super) fn index_method(
        &mut self,
        base: &ast::Expr,
        index: &ast::Expr,
        span: Span,
    ) -> Option<ir::Expr> {
        if matches!(index.kind, A::Range { .. }) || !self.index_hook(base) {
            return None;
        }
        self.index_method_named(base, index, "index", span)
    }

    /// `base[index]` as a call of the library method `method` (`index`, or
    /// `index_mut` for an assignment); None (reported) if there is none.
    pub(super) fn index_method_named(
        &mut self,
        base: &ast::Expr,
        index: &ast::Expr,
        method: &str,
        span: Span,
    ) -> Option<ir::Expr> {
        let t = self.simple_type(base).map(|t| self.resolve(t));
        let has = t.is_some_and(|t| {
            let mut t = t;
            while let Some(inner) = self.pointee_of(t) {
                t = self.resolve(inner);
            }
            self.g.methods(self.g.nominal_template(t)).is_some_and(|m| m.contains_key(method))
        });
        if !has {
            let tname = t.map(|t| self.show(t)).unwrap_or_default();
            self.push(
                Diagnostic::error(
                    "E0503",
                    span,
                    format!("an element of `{}` cannot be assigned through indexing", tname),
                )
                .with_help("use `get_mut(k)`, or `insert(k, v)` to replace the value"),
            );
            return None;
        }
        let name = ast::Ident { name: method.into(), span: index.span };
        let arg = ast::Arg { label: None, mode: ParamMode::Borrow, value: index.clone() };
        Some(self.method_call(base, &name, std::slice::from_ref(&arg), span))
    }

    fn slice_of(
        &mut self,
        b: ir::Expr,
        lo: Option<&ast::Expr>,
        hi: Option<&ast::Expr>,
        inclusive: bool,
        span: Span,
    ) -> ir::Expr {
        let loc = self.loc(span);
        let ty = match self.resolve(b.ty) {
            Ty::Error => return error_expr(loc),
            Ty::Str | Ty::String => Ty::Str,
            Ty::Array(a) => {
                let e = self.g.arrays[a as usize].0;
                self.g.intern_slice(e)
            }
            t @ Ty::Slice(_) => t,
            t @ Ty::Struct(_) if self.g.list_elem(t).is_some() => {
                let e = self.g.list_elem(t).unwrap();
                self.g.intern_slice(e)
            }
            other => {
                let msg = format!("the type `{}` cannot be sliced", self.show(other));
                self.err("E0405", span, msg);
                return error_expr(loc);
            }
        };
        let bound = |c: &mut Self, e: Option<&ast::Expr>| -> Option<Box<ir::Expr>> {
            let e = e?;
            let v = c.expr_hint(e, Some(USIZE));
            c.coerce(v.ty, USIZE, e.span, "slice bounds have type");
            Some(Box::new(v))
        };
        let lo = bound(self, lo);
        let hi = bound(self, hi);
        ir::Expr { kind: ir::ExprKind::Slice { base: Box::new(b), lo, hi, inclusive }, ty, loc }
    }

    /// A slicing expression `place[a..b]` passed to a `mut` slice parameter:
    /// a mutable view of the place's elements ([types.slice]).
    pub(super) fn mut_view(&mut self, e: &ast::Expr, param_ty: Ty) -> Option<CallArg> {
        let A::Index { base, index } = &e.kind else { return None };
        let A::Range { start, end, inclusive } = &index.kind else { return None };
        self.elem_of(param_ty)?;
        let (mut p, mut t) = self.mutable_place(base, "pass a mutable view of")?;
        self.deref_place(&mut p, &mut t);
        let rloc = self.loc(base.span);
        let b = self.place_expr(&p, rloc);
        let view = self.slice_of(b, start.as_deref(), end.as_deref(), *inclusive, e.span);
        if view.ty == Ty::Error {
            return Some(CallArg::Borrow(view));
        }
        if !self.unify(view.ty, param_ty) {
            let msg = format!(
                "mismatched types: expected `{}`, found `{}`",
                self.show(param_ty),
                self.show(view.ty)
            );
            self.err("E0401", e.span, msg);
        }
        Some(CallArg::MutView(view, p, self.loc(e.span)))
    }

    // ----------------------------------------------------------- statements

    /// `ref x = place` / `mut ref x = place` ([stmt.ref]). A temporary bound
    /// by `ref` lives until the end of the block: it is a `const` (or, for
    /// `mut ref`, a `var`) binding.
    pub(super) fn ref_stmt(
        &mut self,
        mutable: bool,
        name: &ast::Ident,
        init: &ast::Expr,
        out: &mut Vec<ir::Stmt>,
    ) {
        if self.is_place_expr(init) {
            let place = if mutable {
                self.mutable_place_code(init, "take a `mut ref` to", "E0604")
            } else {
                self.place(init)
            };
            let Some((p, ty)) = place else {
                // Declared anyway, so later uses are not reported as unknown.
                self.declare(&name.name, name.span, Ty::Error, LocalKind::Var);
                return;
            };
            let id = self.declare(&name.name, name.span, ty, LocalKind::Ref(mutable));
            out.push(ir::Stmt::LetRef(id, p));
            return;
        }
        // `mut ref v = xs[a..b]`: a mutable view of a mutable place.
        if let (true, A::Index { base, index }) = (mutable, &init.kind) {
            if let A::Range { start, end, inclusive } = &index.kind {
                let Some((mut p, mut t)) = self.mutable_place_code(base, "bind a mutable view of", "E0604")
                else {
                    self.declare(&name.name, name.span, Ty::Error, LocalKind::Var);
                    return;
                };
                self.deref_place(&mut p, &mut t);
                let rloc = self.loc(base.span);
                let b = self.place_expr(&p, rloc);
                let view = self.slice_of(b, start.as_deref(), end.as_deref(), *inclusive, init.span);
                let id = self.declare(&name.name, name.span, view.ty, LocalKind::Const);
                if matches!(self.resolve(view.ty), Ty::Slice(_)) {
                    self.mut_views.push(id);
                }
                out.push(ir::Stmt::Let(id, Some(view)));
                return;
            }
        }
        let v = self.expr(init);
        if let Some(p) = ir::place_of(&v) {
            if mutable && !self.ir_place_mutable(&p, init.span, "take a `mut ref` to", "E0604") {
                return;
            }
            let id = self.declare(&name.name, name.span, v.ty, LocalKind::Ref(mutable));
            out.push(ir::Stmt::LetRef(id, p));
            return;
        }
        let kind = if mutable { LocalKind::Var } else { LocalKind::Const };
        let id = self.declare(&name.name, name.span, v.ty, kind);
        out.push(ir::Stmt::Let(id, Some(v)));
    }

    /// Whether an IR place may be modified (for places produced by calls
    /// such as `b.get_mut()`).
    pub(super) fn ir_place_mutable(
        &mut self,
        p: &ir::Place,
        span: Span,
        verb: &str,
        code: &'static str,
    ) -> bool {
        let ir::Root::Local(local) = p.root else {
            self.err(code, span, format!("cannot {} a static; statics are immutable", verb));
            return false;
        };
        match self.locals[local].kind {
            LocalKind::Var | LocalKind::Param(ParamMode::Mut) | LocalKind::Ref(true) => true,
            _ => {
                let name = self.locals[local].name.clone();
                self.push(
                    Diagnostic::error(
                        code,
                        span,
                        format!("cannot {} `{}`: it is not mutable", verb, self.place_name(p)),
                    )
                    .with_help(format!("declare `{}` with `var`", name)),
                );
                false
            }
        }
    }

    /// `defer { ... }` ([stmt.defer]). `return`, `break` and `continue` may
    /// not leave the block (E0460).
    pub(super) fn defer_stmt(&mut self, body: &ast::Block, out: &mut Vec<ir::Stmt>) {
        let saved = self.defer_barrier;
        self.defer_barrier = Some(self.loops.len());
        let b = self.block(body);
        self.defer_barrier = saved;
        out.push(ir::Stmt::Defer(b));
    }

    /// E0460 for a jump out of a `defer` block. `loop_index` is the target
    /// loop's position in the loop stack (None for `return` and `?`).
    pub(super) fn jump_out_of_defer(&mut self, loop_index: Option<usize>, span: Span, what: &str) -> bool {
        let Some(barrier) = self.defer_barrier else { return false };
        if loop_index.is_some_and(|i| i >= barrier) {
            return false;
        }
        self.push(
            Diagnostic::error("E0460", span, format!("`{}` cannot leave a `defer` block", what)).with_help(
                "a deferred block runs while its scope is already exiting; it must finish normally",
            ),
        );
        true
    }

    // --------------------------------------------------------------- `for`

    /// `for pat in [mut] iterable { body }` ([expr.for]).
    pub(super) fn for_loop(
        &mut self,
        label: &Option<ast::Ident>,
        pat: &ast::Pat,
        mode: ParamMode,
        iter: &ast::Expr,
        body: &ast::Block,
        loc: Loc,
    ) -> ir::Expr {
        if let A::Range { start: Some(start), end: Some(end), inclusive } = &iter.kind {
            if mode == ParamMode::Mut {
                self.err("E0504", iter.span, "unexpected `mut`: a range yields values, not places");
                return error_expr(loc);
            }
            return self.range_for(label, pat, start, end, *inclusive, iter.span, body, loc);
        }
        if let A::Range { .. } = &iter.kind {
            self.err("E0200", iter.span, "`for` over an open range is not yet supported by stage0");
            return error_expr(loc);
        }
        // `xs.enumerate()`, `s.chars()`, `s.bytes()`, ...
        let mut enumerate = false;
        let mut source = iter;
        if let A::Call { callee, args } = &iter.kind {
            if let A::Field { base, name } = &callee.kind {
                if args.is_empty() && name.name == "enumerate" {
                    enumerate = true;
                    source = base;
                }
            }
        }
        let (src, elem, is_ref, init) = match self.iter_source(source, mode) {
            Some(Src::Builtin((a, b, c, d))) => (a, b, c, d),
            Some(Src::Proto(recv)) => {
                return self.protocol_for(label, pat, mode, recv, source, enumerate, body, loc);
            }
            None => return error_expr(loc),
        };
        let char_indices = matches!(src, IterSrc::CharIndices(_));
        let indexed = enumerate || char_indices;
        if enumerate && matches!(src, IterSrc::CharIndices(_)) {
            self.err("E0200", iter.span, "`char_indices().enumerate()` is not yet supported by stage0");
            return error_expr(loc);
        }
        let id = self.enter_loop(label, false);
        self.scopes.push(Vec::new());
        // The loop variables: (index, element), bound by the pattern.
        let (index_pat, elem_pat) = if indexed {
            match pat {
                ast::Pat::Tuple(ps, _) if ps.len() == 2 => (Some(&ps[0]), &ps[1]),
                _ => {
                    self.push(
                        Diagnostic::error("E0401", pat.span(), "this loop yields `(index, value)` pairs")
                            .with_help("bind both: `for (i, x) in ...`"),
                    );
                    self.scopes.pop();
                    self.loops.pop();
                    return error_expr(loc);
                }
            }
        } else {
            (None, pat)
        };
        let mut prelude = Vec::new();
        let index = index_pat.map(|p| self.loop_var(p, USIZE, LocalKind::Const, &mut prelude));
        let kind = if is_ref { LocalKind::Ref(mode == ParamMode::Mut) } else { LocalKind::Const };
        let var = self.loop_var(elem_pat, elem, kind, &mut prelude);
        let mut b = self.loop_body(body);
        if !prelude.is_empty() {
            prelude.append(&mut b.stmts);
            b.stmts = prelude;
        }
        self.scopes.pop();
        self.loops.pop();
        let e = ir::Expr { kind: ir::ExprKind::ForEach { id, index, var, src, body: b }, ty: Ty::Unit, loc };
        match init {
            // A temporary iterable is held in a hidden local for the loop.
            Some(s) => {
                let b = ir::Block { stmts: vec![s], tail: Some(Box::new(e)), ty: Ty::Unit };
                ir::Expr { kind: ir::ExprKind::Block(b), ty: Ty::Unit, loc }
            }
            None => e,
        }
    }

    /// A loop variable bound by a pattern: a name binds directly; any other
    /// pattern binds a hidden variable, destructured at the start of the
    /// body.
    pub(super) fn loop_var(
        &mut self,
        p: &ast::Pat,
        ty: Ty,
        kind: LocalKind,
        prelude: &mut Vec<ir::Stmt>,
    ) -> LocalId {
        match p {
            ast::Pat::Bind { name, var: false, sub: None, .. } if self.name_is_binding(&name.name) => {
                self.declare(&name.name, name.span, ty, kind)
            }
            ast::Pat::Wild(span) => {
                let id = self.declare("_", *span, ty, kind);
                self.scopes.last_mut().unwrap().pop();
                id
            }
            _ => {
                let id = self.declare("(item)", p.span(), ty, kind);
                self.scopes.last_mut().unwrap().pop();
                let loc = self.loc(p.span());
                let init = ir::Expr { kind: ir::ExprKind::Local(id), ty, loc };
                self.pattern_binding(p, init, LocalKind::Const, None, prelude);
                id
            }
        }
    }

    /// Whether a bare name in a pattern binds (it does not name a constant or
    /// a unit variant).
    fn name_is_binding(&self, name: &str) -> bool {
        self.prelude_variant(name).is_none() && !matches!(self.g.items.get(name), Some(Item::Const(_)))
    }

    /// The source of a `for` loop that is not a range: (source, element
    /// type, whether the variable borrows the element).
    #[allow(clippy::excessive_nesting, clippy::too_many_lines)] // size debt: split this function
    fn iter_source(&mut self, e: &ast::Expr, mode: ParamMode) -> Option<Src> {
        if mode == ParamMode::Take {
            // `for x in take coll`: the collection is moved into the loop
            // (an explicit `take` for a `var`, which stays usable after a
            // new assignment; any other binding is simply moved).
            let is_var = matches!(&e.kind, A::Name(id) if self.lookup(&id.name).is_some_and(|l| self.locals[l].kind == LocalKind::Var));
            let v = if is_var { self.take(e, self.loc(e.span)) } else { self.expr(e) };
            if self.resolve(v.ty) == Ty::Error {
                return None;
            }
            let rt = self.resolve(v.ty);
            if matches!(rt, Ty::Array(_) | Ty::Slice(_) | Ty::Str | Ty::String) {
                self.err(
                    "E0200",
                    e.span,
                    "`for ... in take` over an array, slice or string is not yet supported by stage0",
                );
                return None;
            }
            return Some(Src::Proto(Recv::Value(v)));
        }
        if let A::Call { callee, args } = &e.kind {
            if let A::Field { base, name } = &callee.kind {
                let which = name.name.as_str();
                if matches!(which, "chars" | "bytes" | "char_indices" | "split" | "lines") {
                    let recv = self.expr(base);
                    let recv = self.auto_deref(recv);
                    let rt = self.resolve(recv.ty);
                    if matches!(rt, Ty::Str | Ty::String) {
                        if mode == ParamMode::Mut {
                            self.err("E0504", e.span, "unexpected `mut`: string pieces cannot be modified");
                            return None;
                        }
                        let s = Box::new(self.str_view(recv));
                        let want = if which == "split" { 1 } else { 0 };
                        if args.len() != want {
                            self.err(
                                "E0402",
                                e.span,
                                format!(
                                    "`{}` takes {} argument{}",
                                    which,
                                    want,
                                    if want == 1 { "" } else { "s" }
                                ),
                            );
                            return None;
                        }
                        return Some(Src::Builtin(match which {
                            "chars" => (IterSrc::Chars(s), Ty::Char, false, None),
                            "bytes" => (IterSrc::Bytes(s), Ty::Int(IntTy::U8), false, None),
                            "char_indices" => (IterSrc::CharIndices(s), Ty::Char, false, None),
                            "lines" => (IterSrc::Lines(s), Ty::Str, false, None),
                            _ => {
                                let sep = self.expr(&args[0].value);
                                let (sep, ok) =
                                    self.coerce_expr(sep, Ty::Str, args[0].value.span, "expected");
                                if !ok {
                                    return None;
                                }
                                (IterSrc::Split(s, Box::new(sep)), Ty::Str, false, None)
                            }
                        }));
                    }
                    if rt == Ty::Error {
                        return None;
                    }
                }
            }
        }
        // Arrays and slices: the elements, borrowed.
        if self.is_place_expr(e) {
            let (mut p, mut t) = if mode == ParamMode::Mut {
                self.mutable_place(e, "iterate with `mut` over")?
            } else {
                self.place(e)?
            };
            self.deref_place(&mut p, &mut t);
            let Some(et) = self.elem_of(t) else {
                if matches!(self.resolve(t), Ty::Str | Ty::String | Ty::Error) {
                    return self.not_iterable(t, e.span);
                }
                return Some(Src::Proto(Recv::Place(p, t)));
            };
            return Some(Src::Builtin((IterSrc::Elems(p, mode == ParamMode::Mut), et, true, None)));
        }
        if mode == ParamMode::Mut {
            if let A::Index { .. } = &e.kind {
                let v = self.expr(e);
                let _ = v;
                self.err(
                    "E0200",
                    e.span,
                    "`for x in mut xs[a..b]` is not yet supported by stage0; loop over the indices",
                );
                return None;
            }
            self.err("E0503", e.span, "`for ... in mut` needs a place that can be modified");
            return None;
        }
        // A temporary (or a view): held in a hidden local for the loop.
        let v = self.expr(e);
        let t = self.resolve(v.ty);
        if t == Ty::Error {
            return None;
        }
        let Some(et) = self.elem_of(t) else {
            if matches!(t, Ty::Str | Ty::String) {
                return self.not_iterable(t, e.span);
            }
            return Some(Src::Proto(Recv::Value(v)));
        };
        let hidden = self.declare("(iterable)", e.span, v.ty, LocalKind::Const);
        self.scopes.last_mut().unwrap().pop();
        Some(Src::Builtin((
            IterSrc::Elems(ir::Place::local(hidden), false),
            et,
            true,
            Some(ir::Stmt::Let(hidden, Some(v))),
        )))
    }

    fn not_iterable<T>(&mut self, t: Ty, span: Span) -> Option<T> {
        let msg = format!("cannot iterate over `{}` with `for`", self.show(t));
        self.push(Diagnostic::error("E0401", span, msg).with_help(
            "`for` iterates over ranges, arrays, slices, the `chars()`, `bytes()`, `char_indices()`, `split(sep)` and `lines()` of strings, and types that implement `Iterable` or `Iterator`",
        ));
        None
    }

    #[allow(clippy::too_many_arguments)]
    fn range_for(
        &mut self,
        label: &Option<ast::Ident>,
        pat: &ast::Pat,
        start: &ast::Expr,
        end: &ast::Expr,
        inclusive: bool,
        iter_span: Span,
        body: &ast::Block,
        loc: Loc,
    ) -> ir::Expr {
        let s = self.expr(start);
        let e = self.expr(end);
        if !self.unify(s.ty, e.ty) {
            let msg = format!(
                "the range bounds have different types: `{}` and `{}`",
                self.show(s.ty),
                self.show(e.ty)
            );
            self.err("E0401", iter_span, msg);
        } else if !self.require(s.ty, Class::Int) {
            let msg = format!("`for` ranges must have integer bounds, found `{}`", self.show(s.ty));
            self.err("E0401", iter_span, msg);
        }
        let ty = s.ty;
        let id = self.enter_loop(label, false);
        self.scopes.push(Vec::new());
        let mut prelude = Vec::new();
        let var_id = self.loop_var(pat, ty, LocalKind::Const, &mut prelude);
        let mut b = self.loop_body(body);
        if !prelude.is_empty() {
            prelude.append(&mut b.stmts);
            b.stmts = prelude;
        }
        self.scopes.pop();
        self.loops.pop();
        ir::Expr {
            kind: ir::ExprKind::For {
                id,
                var: var_id,
                start: Box::new(s),
                end: Box::new(e),
                inclusive,
                body: b,
            },
            ty: Ty::Unit,
            loc,
        }
    }

    // ------------------------------------------------------ built-in calls

    /// `String.new()`, `String.from(s)`, `String.with_capacity(n)`,
    /// `Box.new(v)`, `Box.into_inner(b)`, `char.from_u32(v)`.
    #[allow(clippy::too_many_lines)] // size debt: split this function
    pub(super) fn std_path_call(&mut self, path: &[&str], args: &[ast::Arg], span: Span) -> Option<ir::Expr> {
        if path.first() == Some(&"std") && self.lookup("std").is_none() {
            if let Some(e) = self.std_unsafe_path(path, args, span) {
                return Some(e);
            }
        }
        let loc = self.loc(span);
        // (intrinsic, parameters with their modes, result type if known)
        type PathSig = (In, Vec<(ParamMode, Option<Ty>)>, Option<Ty>);
        let (f, params, ret): PathSig = match path {
            ["String", "new"] => (In::StringNew, vec![], Some(Ty::String)),
            ["String", "from"] => {
                (In::StringFrom, vec![(ParamMode::Borrow, Some(Ty::Str))], Some(Ty::String))
            }
            ["String", "with_capacity"] => {
                (In::StringWithCapacity, vec![(ParamMode::Borrow, Some(USIZE))], Some(Ty::String))
            }
            ["Box", "new"] => (In::BoxNew, vec![(ParamMode::Take, None)], None),
            ["Box", "into_inner"] => (In::BoxIntoInner, vec![(ParamMode::Take, None)], None),
            ["char", "from_u32"] => (In::CharFromU32, vec![(ParamMode::Borrow, Some(U32))], None),
            _ => return None,
        };
        if self.lookup(path[0]).is_some() || self.g.items.contains_key(path[0]) {
            return None;
        }
        if args.len() != params.len() {
            for a in args {
                self.expr(&a.value);
            }
            let n = params.len();
            self.err(
                "E0402",
                span,
                format!(
                    "`{}` takes {} argument{} but {} {} given",
                    path.join("."),
                    n,
                    if n == 1 { "" } else { "s" },
                    args.len(),
                    if args.len() == 1 { "was" } else { "were" }
                ),
            );
            return Some(error_expr(loc));
        }
        let mut out = Vec::new();
        for (a, (mode, ty)) in args.iter().zip(&params) {
            if a.mode == ParamMode::Mut {
                self.err("E0504", a.value.span, "unexpected `mut` marker on an argument");
                return Some(error_expr(loc));
            }
            let v = self.expr_hint(&a.value, *ty);
            let v = match ty {
                Some(t) => {
                    let (v, ok) = self.coerce_expr(v, *t, a.value.span, "expected");
                    if !ok {
                        return Some(error_expr(loc));
                    }
                    v
                }
                None => v,
            };
            out.push(if *mode == ParamMode::Take { CallArg::Take(v) } else { CallArg::Borrow(v) });
        }
        let ret = match (f, ret) {
            (_, Some(t)) => t,
            (In::BoxNew, _) => {
                let CallArg::Take(v) = &out[0] else { unreachable!() };
                let t = self.resolve(v.ty);
                if t == Ty::Error {
                    return Some(error_expr(loc));
                }
                if matches!(t, Ty::Infer(_)) && self.class_of(t) == Some(Class::Any) {
                    self.err("E0404", args[0].value.span, "the type of the boxed value must be known");
                    return Some(error_expr(loc));
                }
                let t = self.final_ty(v.ty);
                if self.g.is_scoped(t) {
                    let msg = format!("`Box` cannot hold `{}`, which borrows", self.show(t));
                    self.push(Diagnostic::error("E0611", args[0].value.span, msg).with_help(
                        "a box owns its contents and may outlive any borrow; box an owned type such as `String`",
                    ));
                    return Some(error_expr(loc));
                }
                self.g.intern_box(t)
            }
            (In::BoxIntoInner, _) => {
                let CallArg::Take(v) = &out[0] else { unreachable!() };
                match self.boxed_of(v.ty) {
                    Some(t) => t,
                    None => {
                        let msg = format!("`Box.into_inner` takes a `Box`, found `{}`", self.show(v.ty));
                        self.err("E0401", args[0].value.span, msg);
                        return Some(error_expr(loc));
                    }
                }
            }
            (In::CharFromU32, _) => self.g.instance(ir::Generic::Option, vec![Ty::Char]),
            _ => unreachable!(),
        };
        Some(ir::Expr { kind: ir::ExprKind::Intrinsic(f, out), ty: ret, loc })
    }

    /// Methods of the standard types on a receiver of type `rt`. None if
    /// `name` is not one of them (the caller reports it or tries others).
    #[allow(clippy::excessive_nesting, clippy::too_many_lines)] // size debt: split this function
    pub(super) fn std_method(
        &mut self,
        recv: &mut Option<Recv>,
        base: &ast::Expr,
        name: &ast::Ident,
        args: &[ast::Arg],
        span: Span,
    ) -> Option<ir::Expr> {
        let loc = self.loc(span);
        let rt = match recv.as_ref()? {
            Recv::Place(_, t) => *t,
            Recv::Value(v) => v.ty,
        };
        let rt = self.resolve(rt);
        let class = self.class_of(rt);
        let m = name.name.as_str();
        // (intrinsic, receiver mode, parameters, result)
        type Sig = (In, ParamMode, Vec<Ty>, Ty);
        let opt = |c: &mut Self, t: Ty| c.g.instance(ir::Generic::Option, vec![t]);
        let sig: Sig = match rt {
            Ty::String => match m {
                "push" => (In::StringPush, ParamMode::Mut, vec![Ty::Char], Ty::Unit),
                "push_str" => (In::StringPushStr, ParamMode::Mut, vec![Ty::Str], Ty::Unit),
                "as_str" => (In::StringAsStr, ParamMode::Borrow, vec![], Ty::Str),
                "clear" => (In::StringClear, ParamMode::Mut, vec![], Ty::Unit),
                "truncate" => (In::StringTruncate, ParamMode::Mut, vec![USIZE], Ty::Unit),
                "pop" => (In::StringPop, ParamMode::Mut, vec![], opt(self, Ty::Char)),
                "clone" => (In::StringClone, ParamMode::Borrow, vec![], Ty::String),
                "as_ptr" => {
                    (In::AsPtr, ParamMode::Borrow, vec![], self.g.intern_ptr(Ty::Int(IntTy::U8), false))
                }
                _ => return self.str_method_on(recv, base, m, args, span, true),
            },
            Ty::Str if m == "as_ptr" => {
                (In::AsPtr, ParamMode::Borrow, vec![], self.g.intern_ptr(Ty::Int(IntTy::U8), false))
            }
            Ty::Str => return self.str_method_on(recv, base, m, args, span, false),
            Ty::Ptr(_) => self.ptr_sig(m, rt, name.span)?,
            Ty::Formatter => match m {
                "write_str" => {
                    let fmt_error = match self.g.items.get("FmtError") {
                        Some(Item::Struct(s)) => Ty::Struct(*s),
                        _ => Ty::Error,
                    };
                    let r = self.g.instance(ir::Generic::Result, vec![Ty::Unit, fmt_error]);
                    (In::FormatterWriteStr, ParamMode::Mut, vec![Ty::Str], r)
                }
                _ => return None,
            },
            Ty::Char => match m {
                "is_alphabetic" => (In::IsAlphabetic, ParamMode::Borrow, vec![], Ty::Bool),
                "is_numeric" => (In::IsNumeric, ParamMode::Borrow, vec![], Ty::Bool),
                "is_alphanumeric" => (In::IsAlphanumeric, ParamMode::Borrow, vec![], Ty::Bool),
                "is_whitespace" => (In::IsWhitespace, ParamMode::Borrow, vec![], Ty::Bool),
                "is_ascii" => (In::IsAscii, ParamMode::Borrow, vec![], Ty::Bool),
                "is_ascii_digit" => (In::IsAsciiDigit, ParamMode::Borrow, vec![], Ty::Bool),
                "is_ascii_alphabetic" => (In::IsAsciiAlphabetic, ParamMode::Borrow, vec![], Ty::Bool),
                "to_digit" => (In::ToDigit, ParamMode::Borrow, vec![U32], opt(self, U32)),
                "to_ascii_lowercase" => (In::ToAsciiLowercase, ParamMode::Borrow, vec![], Ty::Char),
                "to_ascii_uppercase" => (In::ToAsciiUppercase, ParamMode::Borrow, vec![], Ty::Char),
                "len_utf8" => (In::LenUtf8, ParamMode::Borrow, vec![], USIZE),
                _ => return None,
            },
            Ty::Int(_) => self.int_sig(m, rt)?,
            Ty::Infer(_) if matches!(class, Some(Class::Int)) => {
                if !matches!(
                    m,
                    "abs"
                        | "pow"
                        | "min"
                        | "max"
                        | "count_ones"
                        | "leading_zeros"
                        | "trailing_zeros"
                        | "to_string"
                ) && !m.starts_with("wrapping_")
                    && !m.starts_with("checked_")
                    && !m.starts_with("saturating_")
                {
                    return None;
                }
                // An unsuffixed literal receiver defaults to `i64`.
                self.unify(rt, Ty::Int(IntTy::I64));
                self.int_sig(m, Ty::Int(IntTy::I64))?
            }
            Ty::Infer(_)
                if matches!(class, Some(Class::Float)) && matches!(m, "powi" | "powf" | "to_string") =>
            {
                // An unsuffixed float literal receiver defaults to `f64`.
                let f = Ty::Float(crate::ir::FloatTy::F64);
                self.unify(rt, f);
                match m {
                    "powi" => (In::Powi, ParamMode::Borrow, vec![Ty::Int(IntTy::I32)], f),
                    "powf" => (In::Powf, ParamMode::Borrow, vec![f], f),
                    _ => (In::FloatToString, ParamMode::Borrow, vec![], Ty::String),
                }
            }
            Ty::Float(_) => match m {
                "powi" => (In::Powi, ParamMode::Borrow, vec![Ty::Int(IntTy::I32)], rt),
                "powf" => (In::Powf, ParamMode::Borrow, vec![rt], rt),
                "to_string" => (In::FloatToString, ParamMode::Borrow, vec![], Ty::String),
                _ => return None,
            },
            Ty::Array(_) | Ty::Slice(_) => {
                let et = self.elem_of(rt).unwrap();
                match m {
                    "len" => (In::SliceLen, ParamMode::Borrow, vec![], USIZE),
                    "is_empty" => (In::SliceIsEmpty, ParamMode::Borrow, vec![], Ty::Bool),
                    "contains" => (In::SliceContains, ParamMode::Borrow, vec![et], Ty::Bool),
                    "swap" => (In::SliceSwap, ParamMode::Mut, vec![USIZE, USIZE], Ty::Unit),
                    "reverse" => (In::SliceReverse, ParamMode::Mut, vec![], Ty::Unit),
                    "fill" => (In::SliceFill, ParamMode::Mut, vec![et], Ty::Unit),
                    "as_ptr" => (In::AsPtr, ParamMode::Borrow, vec![], self.g.intern_ptr(et, false)),
                    "as_mut_ptr" => (In::AsPtr, ParamMode::Mut, vec![], self.g.intern_ptr(et, true)),
                    _ => return None,
                }
            }
            Ty::Boxed(_) => {
                let inner = self.boxed_of(rt).unwrap();
                match m {
                    "get" | "get_mut" => {
                        if !args.is_empty() {
                            self.err("E0402", span, format!("`{}` takes no arguments", m));
                            return Some(error_expr(loc));
                        }
                        let r = recv.take().unwrap();
                        return Some(match r {
                            Recv::Place(mut p, _) => {
                                if m == "get_mut"
                                    && !self.ir_place_mutable(&p, base.span, "call `get_mut` on", "E0503")
                                {
                                    return Some(error_expr(loc));
                                }
                                p.path.push(Proj::Deref);
                                let pe = self.place_expr(&p, loc);
                                ir::Expr { ty: inner, ..pe }
                            }
                            Recv::Value(v) => {
                                if m == "get_mut" {
                                    self.err("E0503", base.span, "`get_mut` needs a box in a `var` binding");
                                    return Some(error_expr(loc));
                                }
                                ir::Expr { kind: ir::ExprKind::Deref(Box::new(v)), ty: inner, loc }
                            }
                        });
                    }
                    _ => return None,
                }
            }
            _ => return None,
        };
        let (f, mode, params, ret) = sig;
        // Element-type checks need known element types.
        Some(self.finish_intrinsic(recv.take().unwrap(), base, name, f, mode, &params, ret, args, span))
    }

    fn int_sig(&mut self, m: &str, rt: Ty) -> Option<(In, ParamMode, Vec<Ty>, Ty)> {
        let Ty::Int(it) = rt else { return None };
        let opt = self.g.instance(ir::Generic::Option, vec![rt]);
        let b = ParamMode::Borrow;
        Some(match m {
            "abs" if it.signed() => (In::IntAbs, b, vec![], rt),
            "pow" => (In::IntPow, b, vec![U32], rt),
            "min" => (In::IntMin, b, vec![rt], rt),
            "max" => (In::IntMax, b, vec![rt], rt),
            "wrapping_add" => (In::WrappingAdd, b, vec![rt], rt),
            "wrapping_sub" => (In::WrappingSub, b, vec![rt], rt),
            "wrapping_mul" => (In::WrappingMul, b, vec![rt], rt),
            "wrapping_neg" => (In::WrappingNeg, b, vec![], rt),
            "wrapping_shl" => (In::WrappingShl, b, vec![U32], rt),
            "wrapping_shr" => (In::WrappingShr, b, vec![U32], rt),
            "checked_add" => (In::CheckedAdd, b, vec![rt], opt),
            "checked_sub" => (In::CheckedSub, b, vec![rt], opt),
            "checked_mul" => (In::CheckedMul, b, vec![rt], opt),
            "checked_div" => (In::CheckedDiv, b, vec![rt], opt),
            "checked_rem" => (In::CheckedRem, b, vec![rt], opt),
            "checked_neg" => (In::CheckedNeg, b, vec![], opt),
            "checked_shl" => (In::CheckedShl, b, vec![U32], opt),
            "saturating_add" => (In::SaturatingAdd, b, vec![rt], rt),
            "saturating_sub" => (In::SaturatingSub, b, vec![rt], rt),
            "saturating_mul" => (In::SaturatingMul, b, vec![rt], rt),
            "count_ones" => (In::CountOnes, b, vec![], U32),
            "leading_zeros" => (In::LeadingZeros, b, vec![], U32),
            "trailing_zeros" => (In::TrailingZeros, b, vec![], U32),
            "to_string" => (In::IntToString, b, vec![], Ty::String),
            _ => return None,
        })
    }

    /// The `str` methods, on a `str` or (through `as_str`) a `String`
    /// receiver.
    fn str_method_on(
        &mut self,
        recv: &mut Option<Recv>,
        base: &ast::Expr,
        m: &str,
        args: &[ast::Arg],
        span: Span,
        string: bool,
    ) -> Option<ir::Expr> {
        let opt_usize = self.g.instance(ir::Generic::Option, vec![USIZE]);
        let opt_str = self.g.instance(ir::Generic::Option, vec![Ty::Str]);
        let b = ParamMode::Borrow;
        let (f, params, ret) = match m {
            "starts_with" => (In::StartsWith, vec![Ty::Str], Ty::Bool),
            "ends_with" => (In::EndsWith, vec![Ty::Str], Ty::Bool),
            "contains" => (In::Contains, vec![Ty::Str], Ty::Bool),
            "find" => (In::Find, vec![Ty::Str], opt_usize),
            "trim" => (In::Trim, vec![], Ty::Str),
            "trim_start" => (In::TrimStart, vec![], Ty::Str),
            "trim_end" => (In::TrimEnd, vec![], Ty::Str),
            "strip_prefix" => (In::StripPrefix, vec![Ty::Str], opt_str),
            "to_string" => (In::ToString, vec![], Ty::String),
            "to_upper" => (In::ToUpper, vec![], Ty::String),
            "to_lower" => (In::ToLower, vec![], Ty::String),
            "eq_ignore_ascii_case" => (In::EqIgnoreAsciiCase, vec![Ty::Str], Ty::Bool),
            "len" | "is_empty" | "byte_at" if string => {
                // The `StrFn` built-ins on the borrowed view.
                let r = recv.take().unwrap();
                let v = self.recv_value(r, base);
                let v = self.as_str(v);
                let name = ast::Ident { name: m.to_string(), span };
                return Some(self.str_call(v, &name, args, span));
            }
            "chars" | "bytes" | "char_indices" | "split" | "lines" => {
                self.push(
                    Diagnostic::error(
                        "E0200",
                        span,
                        format!("`{}()` can only be used as the iterable of `for` in stage0", m),
                    )
                    .with_help("collect the pieces in a `for` loop"),
                );
                return Some(error_expr(self.loc(span)));
            }
            _ => return None,
        };
        let r = recv.take().unwrap();
        let r = if string {
            let v = self.recv_value(r, base);
            Recv::Value(self.as_str(v))
        } else {
            r
        };
        let name = ast::Ident { name: m.to_string(), span };
        Some(self.finish_intrinsic(r, base, &name, f, b, &params, ret, args, span))
    }

    fn recv_value(&mut self, r: Recv, base: &ast::Expr) -> ir::Expr {
        match r {
            Recv::Place(p, _) => {
                let rloc = self.loc(base.span);
                self.place_expr(&p, rloc)
            }
            Recv::Value(v) => v,
        }
    }

    /// Checks the arguments of a built-in method and builds the call.
    #[allow(clippy::too_many_arguments)]
    #[allow(clippy::too_many_lines)] // size debt: split this function
    fn finish_intrinsic(
        &mut self,
        recv: Recv,
        base: &ast::Expr,
        name: &ast::Ident,
        f: In,
        mode: ParamMode,
        params: &[Ty],
        ret: Ty,
        args: &[ast::Arg],
        span: Span,
    ) -> ir::Expr {
        let loc = self.loc(span);
        let mut out = Vec::new();
        match (mode, recv) {
            // Reached through a hidden `mut ref` local (`arena[id].s`).
            (ParamMode::Mut, Recv::Place(p, t)) if matches!(p.root, ir::Root::Local(l) if self.locals[l].name == "(recv)") =>
            {
                let (mut p, mut t) = (p, t);
                self.deref_place(&mut p, &mut t);
                out.push(CallArg::Mut(p, self.loc(base.span)));
            }
            (ParamMode::Mut, Recv::Place(..)) => {
                let verb = format!("call `{}` (which modifies its receiver) on", name.name);
                let view = match &base.kind {
                    A::Name(id) => self.lookup(&id.name).filter(|l| self.mut_views.contains(l)),
                    _ => None,
                };
                let place = match view {
                    Some(l) => Some((ir::Place::local(l), self.locals[l].ty)),
                    None => self.mutable_place(base, &verb),
                };
                let Some((mut p, mut t)) = place else {
                    self.skip_args(Some(args));
                    return error_expr(loc);
                };
                self.deref_place(&mut p, &mut t);
                // Modifying the elements of a slice view needs a mutable
                // view ([types.slice]).
                if let (Ty::Slice(_), ir::Root::Local(l)) = (self.resolve(t), p.root) {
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
                }
                out.push(CallArg::Mut(p, self.loc(base.span)));
            }
            (ParamMode::Mut, Recv::Value(_)) => {
                self.push(
                    Diagnostic::error(
                        "E0503",
                        base.span,
                        format!(
                            "`{}` modifies its receiver, but this receiver is a temporary value",
                            name.name
                        ),
                    )
                    .with_help("store the value in a `var` first"),
                );
                self.skip_args(Some(args));
                return error_expr(loc);
            }
            (_, r) => {
                let v = self.recv_value(r, base);
                out.push(CallArg::Borrow(v));
            }
        }
        if args.len() != params.len() {
            self.skip_args(Some(args));
            let n = params.len();
            self.err(
                "E0402",
                span,
                format!(
                    "`{}` takes {} argument{} but {} {} given",
                    name.name,
                    n,
                    if n == 1 { "" } else { "s" },
                    args.len(),
                    if args.len() == 1 { "was" } else { "were" }
                ),
            );
            return error_expr(loc);
        }
        for (a, &t) in args.iter().zip(params) {
            if a.mode == ParamMode::Mut || a.label.is_some() {
                self.err(
                    "E0504",
                    a.value.span,
                    "unexpected marker or label on an argument of a built-in method",
                );
                return error_expr(loc);
            }
            let v = self.expr_hint(&a.value, Some(t));
            let (v, ok) = self.coerce_expr(v, t, a.value.span, "expected");
            if !ok {
                return error_expr(loc);
            }
            out.push(CallArg::Borrow(v));
        }
        if matches!(f, In::SliceContains | In::SliceFill) {
            let et = params[0];
            if !self.g.is_copy(self.resolve(et)) && f == In::SliceFill {
                self.err("E0501", span, "`fill` copies the value, so it needs a copy element type");
                return error_expr(loc);
            }
            let rt = self.resolve(et);
            if f == In::SliceContains
                && !matches!(
                    rt,
                    Ty::Int(_) | Ty::Float(_) | Ty::Bool | Ty::Char | Ty::Str | Ty::Infer(_) | Ty::Error
                )
            {
                let msg = format!(
                    "`contains` compares elements with `==`, which is not defined for `{}`",
                    self.show(rt)
                );
                self.err("E0405", span, msg);
                return error_expr(loc);
            }
        }
        // Two-phase borrows: a receiver modified by the call may not be used
        // by its arguments ([own.excl]).
        if let Some(CallArg::Mut(place, mloc)) = out.first() {
            if out[1..].iter().any(|a| match a {
                CallArg::Borrow(v) | CallArg::Take(v) => mentions(v, place),
                _ => false,
            }) {
                let n = self.place_name(place);
                let mloc = *mloc;
                self.push(
                    Diagnostic::error(
                        "E0601",
                        mloc.span,
                        format!("`{}` is modified by `{}` and also used by its argument", n, name.name),
                    )
                    .with_help(format!("copy the value first: `const copy = {}.clone()`", n)),
                );
                return error_expr(loc);
            }
        }
        ir::Expr { kind: ir::ExprKind::Intrinsic(f, out), ty: ret, loc }
    }

    /// `i32.MIN`, `u8.MAX`.
    pub(super) fn int_const(&mut self, base: &ast::Expr, name: &ast::Ident, loc: Loc) -> Option<ir::Expr> {
        let A::Name(id) = &base.kind else { return None };
        let it = IntTy::from_name(&id.name)?;
        if self.lookup(&id.name).is_some() {
            return None;
        }
        let v = match name.name.as_str() {
            "MIN" => it.min(),
            "MAX" => it.max(),
            _ => {
                self.err("E0403", name.span, format!("`{}` has no constant `{}`", id.name, name.name));
                return Some(error_expr(loc));
            }
        };
        Some(ir::Expr { kind: ir::ExprKind::Int(v), ty: Ty::Int(it), loc })
    }
}
