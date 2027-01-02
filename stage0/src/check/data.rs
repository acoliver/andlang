//! Array literals ([types.array]), string and character literals
//! ([types.string], [types.char]), interpolated strings as values and format
//! specs ([lex.literal.interp], [std.fmt.spec]), boxes and borrows read as
//! values ([mem.box], [own.ref]). Indexing, `for` and the built-in methods
//! are in `index`, `for_loop` and `builtins`.

use super::*;
pub(super) use crate::ir::{FmtSpec, Intrinsic as In, IterSrc, Proj};

pub(super) const USIZE: Ty = Ty::Int(IntTy::Usize);
pub(super) const U32: Ty = Ty::Int(IntTy::U32);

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
            if self.unify(at, inner) {
                return self.borrow_for(e, expected, mutable, span);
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

    /// `e` (of the borrowed type) where `expected`, a borrow, is wanted: a
    /// place is borrowed; a temporary cannot be (E0614).
    fn borrow_for(&mut self, e: ir::Expr, expected: Ty, mutable: bool, span: Span) -> (ir::Expr, bool) {
        let Some(p) = ir::place_of(&e) else {
            let d = Diagnostic::error("E0614", span, "a borrow of a temporary value cannot be kept")
                .with_help("bind the value first: `const v = ...`, then borrow `v`");
            self.push(d);
            return (e, false);
        };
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
        if mutable && self.borrow_changes_guard(&p, span) {
            return (e, false);
        }
        let loc = e.loc;
        (ir::Expr { kind: ir::ExprKind::AddrOf(p, mutable), ty: expected, loc }, true)
    }

    /// `guard_change` for a `mut ref` to `p`; one to what a reference or
    /// pointer in the binding refers to leaves the binding as it is.
    pub(super) fn borrow_changes_guard(&mut self, p: &ir::Place, span: Span) -> bool {
        !self.through_pointer(p) && self.guard_change(p, "take a `mut ref` to", span)
    }

    /// Whether `p` is reached through a reference or a raw pointer.
    fn through_pointer(&self, p: &ir::Place) -> bool {
        let ir::Root::Local(l) = p.root else { return false };
        let mut t = self.locals[l].ty;
        for pr in &p.path {
            t = match (pr, self.resolve(t)) {
                (ir::Proj::Deref, Ty::Ref(_) | Ty::Ptr(_)) => return true,
                (ir::Proj::Field(i), Ty::Struct(s)) => self.g.structs[s as usize].fields[*i as usize].ty,
                (ir::Proj::Field(i), Ty::Tuple(id)) => self.g.tuples[id as usize][*i as usize],
                (ir::Proj::Index(..), rt) => self.elem_of(rt).unwrap_or(Ty::Error),
                (ir::Proj::Deref, rt) => self.deref_target(rt).unwrap_or(Ty::Error),
                _ => Ty::Error,
            };
        }
        false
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
    pub(super) fn str_view(&mut self, e: ir::Expr) -> ir::Expr {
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
    /// `c"text"`: the library's `CStr` for the static bytes of `text` and a
    /// NUL ([ffi.cstr]).
    pub(super) fn cstr_lit(&mut self, text: &str, span: Span) -> ir::Expr {
        let loc = self.loc(span);
        let (Some(f), Some(sid)) = (self.g.lang_fn(Lang::CStrLiteral), self.g.lang_struct(Lang::CStr)) else {
            self.err("E0200", span, "C strings need the standard library's `CStr`");
            return error_expr(loc);
        };
        let bytes = ir::Expr { kind: ir::ExprKind::Str(format!("{text}\0")), ty: Ty::Str, loc };
        ir::Expr { kind: ir::ExprKind::Call(f, vec![ir::CallArg::Borrow(bytes)]), ty: Ty::Struct(sid), loc }
    }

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

    pub(super) fn fmt_part(&mut self, v: ir::Expr, spec: Option<&str>, span: Span) -> Option<FmtPart> {
        let v = self.deref_value(v);
        // An array formats as its slice, which has the `Debug` impl.
        let v = match self.resolve(v.ty) {
            Ty::Array(_) if spec == Some("?") => self.slice_of(v, None, None, false, span),
            _ => v,
        };
        let t = self.resolve(v.ty);
        let class = self.class_of(v.ty);
        let int = matches!(t, Ty::Int(_)) || matches!(class, Some(Class::Int | Class::Num));
        let float = matches!(t, Ty::Float(_)) || class == Some(Class::Float);
        let any = matches!(t, Ty::Never | Ty::Error);
        let display = int || float || any || matches!(t, Ty::Bool | Ty::Str | Ty::String | Ty::Char);
        // A user type or a generic parameter formats with its `Display`
        // or `Debug` implementation ([trait.builtin]).
        if !display && (spec.is_none() || spec == Some("?")) {
            let tr = if spec.is_none() { Lang::Display } else { Lang::Debug };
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
}
