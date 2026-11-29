//! Calls of built-in types and functions: `String`, `Box`, `char`, slices and the std paths ([std.*]).

use super::data::*;
use super::*;

/// A built-in method: intrinsic, receiver mode, parameters, result.
type Sig = (In, ParamMode, Vec<Ty>, Ty);

impl FnChecker<'_, '_> {
    // ------------------------------------------------------ built-in calls

    /// `String.new()`, `String.from(s)`, `String.with_capacity(n)`,
    /// `Box.new(v)`, `Box.into_inner(b)`, `char.from_u32(v)`.
    /// `String.new()`, `String.from(s)`, `String.with_capacity(n)`,
    /// `Box.new(v)`, `Box.into_inner(b)`, `char.from_u32(v)`.
    pub(super) fn std_path_call(
        &mut self,
        path: &[&str],
        args: &[ast::Arg],
        hint: Option<Ty>,
        span: Span,
    ) -> Option<ir::Expr> {
        if path.first() == Some(&"std") && self.lookup("std").is_none() {
            if path == ["std", "panic", "with_error"] && self.g.is_std(span) {
                return Some(self.panic_with_error(args, span));
            }
            if let Some(e) = self.std_unsafe_path(path, args, span) {
                return Some(e);
            }
        }
        let loc = self.loc(span);
        let (f, params, ret) = path_sig(path)?;
        if self.lookup(path[0]).is_some() || self.g.items.contains_key(path[0]) {
            return None;
        }
        let Some(out) = self.path_args(path, f, &params, args, hint, span) else {
            return Some(error_expr(loc));
        };
        let Some(ret) = self.path_ret(f, ret, &out, args) else {
            return Some(error_expr(loc));
        };
        Some(ir::Expr { kind: ir::ExprKind::Intrinsic(f, out), ty: ret, loc })
    }

    /// The arguments of a standard path call (E0402, E0504), with an
    /// expected `Box[T]` giving `Box.new`'s argument the type `T`. None if
    /// an error was reported.
    fn path_args(
        &mut self,
        path: &[&str],
        f: In,
        params: &[(ParamMode, Option<Ty>)],
        args: &[ast::Arg],
        hint: Option<Ty>,
        span: Span,
    ) -> Option<Vec<CallArg>> {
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
            return None;
        }
        let mut out = Vec::new();
        for (a, (mode, ty)) in args.iter().zip(params) {
            if a.mode == ParamMode::Mut {
                self.err("E0504", a.value.span, "unexpected `mut` marker on an argument");
                return None;
            }
            // An expected `Box[T]` gives `Box.new`'s argument the type `T`
            // (an unsuffixed literal is not defaulted to `i64` first).
            let arg_hint = match (f, ty) {
                (In::BoxNew, None) => hint.and_then(|h| self.boxed_of(h)),
                _ => *ty,
            };
            let v = self.expr_hint(&a.value, arg_hint);
            if let (None, Some(h)) = (ty, arg_hint) {
                // On a mismatch the result's coercion reports it.
                self.try_unify(v.ty, h);
            }
            let v = match ty {
                Some(t) => {
                    let (v, ok) = self.coerce_expr(v, *t, a.value.span, "expected");
                    if !ok {
                        return None;
                    }
                    v
                }
                None => v,
            };
            out.push(if *mode == ParamMode::Take { CallArg::Take(v) } else { CallArg::Borrow(v) });
        }
        Some(out)
    }

    /// The result type: given by the signature, or from the argument for
    /// `Box.new` (E0404, E0611) and `Box.into_inner` (E0401). None if an
    /// error was reported.
    fn path_ret(&mut self, f: In, ret: Option<Ty>, out: &[CallArg], args: &[ast::Arg]) -> Option<Ty> {
        Some(match (f, ret) {
            (_, Some(t)) => t,
            (In::BoxNew, _) => {
                let CallArg::Take(v) = &out[0] else { unreachable!() };
                let t = self.resolve(v.ty);
                if t == Ty::Error {
                    return None;
                }
                if matches!(t, Ty::Infer(_)) && self.class_of(t) == Some(Class::Any) {
                    self.err("E0404", args[0].value.span, "the type of the boxed value must be known");
                    return None;
                }
                let t = self.final_ty(v.ty);
                if self.g.is_scoped(t) {
                    let msg = format!("`Box` cannot hold `{}`, which borrows", self.show(t));
                    self.push(Diagnostic::error("E0611", args[0].value.span, msg).with_help(
                        "a box owns its contents and may outlive any borrow; box an owned type such as `String`",
                    ));
                    return None;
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
                        return None;
                    }
                }
            }
            (In::CharFromU32, _) => self.g.instance(ir::Generic::Option, vec![Ty::Char]),
            _ => unreachable!(),
        })
    }

    /// Methods of the standard types on a receiver of type `rt`. None if
    /// `name` is not one of them (the caller reports it or tries others).
    pub(super) fn std_method(
        &mut self,
        recv: &mut Option<Recv>,
        base: &ast::Expr,
        name: &ast::Ident,
        args: &[ast::Arg],
        span: Span,
    ) -> Option<ir::Expr> {
        let rt = match recv.as_ref()? {
            Recv::Place(_, t) => *t,
            Recv::Value(v) => v.ty,
        };
        let rt = self.resolve(rt);
        let m = name.name.as_str();
        let (f, mode, params, ret) = match rt {
            Ty::String => match self.string_sig(m) {
                Some(sig) => sig,
                None => return self.str_method_on(recv, base, m, args, span, true),
            },
            Ty::Str if m == "as_ptr" => {
                (In::AsPtr, ParamMode::Borrow, vec![], self.g.intern_ptr(Ty::Int(IntTy::U8), false))
            }
            Ty::Str => return self.str_method_on(recv, base, m, args, span, false),
            Ty::Boxed(_) if matches!(m, "get" | "get_mut") => {
                return Some(self.box_get(recv, base, m, rt, args, span))
            }
            _ => self.value_sig(m, rt, name.span)?,
        };
        Some(self.finish_intrinsic(recv.take().unwrap(), base, name, f, mode, &params, ret, args, span))
    }

    /// The methods of `String` that are not those of `str`.
    fn string_sig(&mut self, m: &str) -> Option<Sig> {
        let opt = |c: &mut Self, t: Ty| c.g.instance(ir::Generic::Option, vec![t]);
        Some(match m {
            "push" => (In::StringPush, ParamMode::Mut, vec![Ty::Char], Ty::Unit),
            "push_str" => (In::StringPushStr, ParamMode::Mut, vec![Ty::Str], Ty::Unit),
            "as_str" => (In::StringAsStr, ParamMode::Borrow, vec![], Ty::Str),
            "clear" => (In::StringClear, ParamMode::Mut, vec![], Ty::Unit),
            "truncate" => (In::StringTruncate, ParamMode::Mut, vec![USIZE], Ty::Unit),
            "pop" => (In::StringPop, ParamMode::Mut, vec![], opt(self, Ty::Char)),
            "clone" => (In::StringClone, ParamMode::Borrow, vec![], Ty::String),
            "as_ptr" => (In::AsPtr, ParamMode::Borrow, vec![], self.g.intern_ptr(Ty::Int(IntTy::U8), false)),
            _ => return None,
        })
    }

    /// The methods of the other value types: pointers, `Formatter`,
    /// characters, numbers and arrays or slices.
    fn value_sig(&mut self, m: &str, rt: Ty, span: Span) -> Option<Sig> {
        match rt {
            Ty::Ptr(_) => self.ptr_sig(m, rt, span),
            Ty::Formatter if m == "write_str" => {
                let fmt_error = self.g.lang_struct(Lang::FmtError).map_or(Ty::Error, Ty::Struct);
                let r = self.g.instance(ir::Generic::Result, vec![Ty::Unit, fmt_error]);
                Some((In::FormatterWriteStr, ParamMode::Mut, vec![Ty::Str], r))
            }
            Ty::Char => self.char_sig(m),
            Ty::Int(_) => self.int_sig(m, rt),
            Ty::Infer(_) => self.literal_sig(m, rt),
            Ty::Float(_) => float_sig(m, rt),
            Ty::Array(_) | Ty::Slice(_) => self.slice_sig(m, rt),
            _ => None,
        }
    }

    /// The methods of `char`.
    fn char_sig(&mut self, m: &str) -> Option<Sig> {
        let opt = |c: &mut Self, t: Ty| c.g.instance(ir::Generic::Option, vec![t]);
        Some(match m {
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
        })
    }

    /// Methods on an unsuffixed literal, whose type defaults to `i64` or
    /// `f64` ([types.infer]).
    fn literal_sig(&mut self, m: &str, rt: Ty) -> Option<Sig> {
        let class = self.class_of(rt);
        match rt {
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
                self.int_sig(m, Ty::Int(IntTy::I64))
            }
            Ty::Infer(_)
                if matches!(class, Some(Class::Float)) && matches!(m, "powi" | "powf" | "to_string") =>
            {
                // An unsuffixed float literal receiver defaults to `f64`.
                let f = Ty::Float(crate::ir::FloatTy::F64);
                self.unify(rt, f);
                float_sig(m, f)
            }
            _ => None,
        }
    }

    /// The methods of arrays and slices.
    fn slice_sig(&mut self, m: &str, rt: Ty) -> Option<Sig> {
        let et = self.elem_of(rt).unwrap();
        Some(match m {
            "len" => (In::SliceLen, ParamMode::Borrow, vec![], USIZE),
            "is_empty" => (In::SliceIsEmpty, ParamMode::Borrow, vec![], Ty::Bool),
            "contains" => (In::SliceContains, ParamMode::Borrow, vec![et], Ty::Bool),
            "swap" => (In::SliceSwap, ParamMode::Mut, vec![USIZE, USIZE], Ty::Unit),
            "reverse" => (In::SliceReverse, ParamMode::Mut, vec![], Ty::Unit),
            "fill" => (In::SliceFill, ParamMode::Mut, vec![et], Ty::Unit),
            "as_ptr" => (In::AsPtr, ParamMode::Borrow, vec![], self.g.intern_ptr(et, false)),
            "as_mut_ptr" => (In::AsPtr, ParamMode::Mut, vec![], self.g.intern_ptr(et, true)),
            _ => return None,
        })
    }

    /// Borrow the value inside a box ([mem.box]).
    fn box_get(
        &mut self,
        recv: &mut Option<Recv>,
        base: &ast::Expr,
        m: &str,
        rt: Ty,
        args: &[ast::Arg],
        span: Span,
    ) -> ir::Expr {
        let loc = self.loc(span);
        if !args.is_empty() {
            self.err("E0402", span, format!("`{}` takes no arguments", m));
            return error_expr(loc);
        }
        let mutable = m == "get_mut";
        let mut p = match recv.take().unwrap() {
            Recv::Place(p, _) => p,
            Recv::Value(v) if !mutable => {
                // A shared borrow of a box borrowed by an earlier `get`.
                if let ir::ExprKind::Deref(borrow) = v.kind {
                    if let ir::ExprKind::AddrOf(mut p, _) = borrow.kind {
                        p.path.push(Proj::Deref);
                        let ty = self.g.intern_ref(self.boxed_of(rt).unwrap(), false);
                        return ir::Expr { kind: ir::ExprKind::AddrOf(p, false), ty, loc };
                    }
                }
                self.err("E0614", base.span, "bind the box to a local before borrowing its contents");
                return error_expr(loc);
            }
            Recv::Value(_) => {
                self.err("E0503", base.span, "`get_mut` needs a mutable box place");
                return error_expr(loc);
            }
        };
        if mutable && !self.box_receiver_mutable(&p, base.span) {
            return error_expr(loc);
        }
        p.path.push(Proj::Deref);
        let ty = self.g.intern_ref(self.boxed_of(rt).unwrap(), mutable);
        ir::Expr { kind: ir::ExprKind::AddrOf(p, mutable), ty, loc }
    }

    pub(super) fn int_sig(&mut self, m: &str, rt: Ty) -> Option<(In, ParamMode, Vec<Ty>, Ty)> {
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
    pub(super) fn str_method_on(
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

    pub(super) fn recv_value(&mut self, r: Recv, base: &ast::Expr) -> ir::Expr {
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
    pub(super) fn finish_intrinsic(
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
        let Some(r) = self.intrinsic_receiver(mode, recv, base, name) else {
            self.skip_args(Some(args));
            return error_expr(loc);
        };
        let mut out = vec![r];
        let ok = self.intrinsic_args(name, params, args, span, &mut out)
            && self.slice_elem_ok(f, params, span)
            && self.receiver_unused_by_args(&out, name);
        if !ok {
            return error_expr(loc);
        }
        ir::Expr { kind: ir::ExprKind::Intrinsic(f, out), ty: ret, loc }
    }

    /// The receiver of a built-in method, as the call's first argument:
    /// a mutable place for a method that modifies it (E0503 otherwise),
    /// else a value. None if an error was reported.
    fn intrinsic_receiver(
        &mut self,
        mode: ParamMode,
        recv: Recv,
        base: &ast::Expr,
        name: &ast::Ident,
    ) -> Option<CallArg> {
        match (mode, recv) {
            // Reached through a hidden `mut ref` local (`arena[id].s`).
            (ParamMode::Mut, Recv::Place(p, t)) if matches!(p.root, ir::Root::Local(l) if self.locals[l].hidden) =>
            {
                let (mut p, mut t) = (p, t);
                self.deref_place(&mut p, &mut t);
                Some(CallArg::Mut(p, self.loc(base.span)))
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
                let (mut p, mut t) = place?;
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
                        return None;
                    }
                }
                Some(CallArg::Mut(p, self.loc(base.span)))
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
                None
            }
            (_, r) => {
                let v = self.recv_value(r, base);
                Some(CallArg::Borrow(v))
            }
        }
    }

    /// The other arguments of a built-in method: plain values of the
    /// parameter types (E0402, E0504). False if an error was reported.
    fn intrinsic_args(
        &mut self,
        name: &ast::Ident,
        params: &[Ty],
        args: &[ast::Arg],
        span: Span,
        out: &mut Vec<CallArg>,
    ) -> bool {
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
            return false;
        }
        for (a, &t) in args.iter().zip(params) {
            if a.mode == ParamMode::Mut || a.label.is_some() {
                self.err(
                    "E0504",
                    a.value.span,
                    "unexpected marker or label on an argument of a built-in method",
                );
                return false;
            }
            let v = self.expr_hint(&a.value, Some(t));
            let (v, ok) = self.coerce_expr(v, t, a.value.span, "expected");
            if !ok {
                return false;
            }
            out.push(CallArg::Borrow(v));
        }
        true
    }

    /// `fill` needs a copy element type (E0501) and `contains` one with
    /// `==` (E0405).
    fn slice_elem_ok(&mut self, f: In, params: &[Ty], span: Span) -> bool {
        if matches!(f, In::SliceContains | In::SliceFill) {
            let et = params[0];
            if !self.g.is_copy(self.resolve(et)) && f == In::SliceFill {
                self.err("E0501", span, "`fill` copies the value, so it needs a copy element type");
                return false;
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
                return false;
            }
        }
        true
    }

    /// Two-phase borrows: a receiver modified by the call may not be used
    /// by its arguments ([own.excl], E0601).
    fn receiver_unused_by_args(&mut self, out: &[CallArg], name: &ast::Ident) -> bool {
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
                return false;
            }
        }
        true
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

/// The methods of `f32` and `f64` (`rt`).
fn float_sig(m: &str, rt: Ty) -> Option<Sig> {
    Some(match m {
        "powi" => (In::Powi, ParamMode::Borrow, vec![Ty::Int(IntTy::I32)], rt),
        "powf" => (In::Powf, ParamMode::Borrow, vec![rt], rt),
        "to_string" => (In::FloatToString, ParamMode::Borrow, vec![], Ty::String),
        _ => return None,
    })
}

/// A standard path call: (intrinsic, parameters with their modes, result
/// type if known).
type PathSig = (In, Vec<(ParamMode, Option<Ty>)>, Option<Ty>);

/// The signature of `path` if it names a standard path call.
fn path_sig(path: &[&str]) -> Option<PathSig> {
    Some(match path {
        ["String", "new"] => (In::StringNew, vec![], Some(Ty::String)),
        ["String", "from"] => (In::StringFrom, vec![(ParamMode::Borrow, Some(Ty::Str))], Some(Ty::String)),
        ["String", "with_capacity"] => {
            (In::StringWithCapacity, vec![(ParamMode::Borrow, Some(USIZE))], Some(Ty::String))
        }
        ["Box", "new"] => (In::BoxNew, vec![(ParamMode::Take, None)], None),
        ["Box", "into_inner"] => (In::BoxIntoInner, vec![(ParamMode::Take, None)], None),
        ["char", "from_u32"] => (In::CharFromU32, vec![(ParamMode::Borrow, Some(U32))], None),
        _ => return None,
    })
}
