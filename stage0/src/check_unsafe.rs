//! Checking of raw pointers, `unsafe` and foreign functions ([unsafe.ops],
//! [unsafe.ptr], [ffi.extern]) and of `std.ptr` / `std.mem`.

use super::*;
use crate::ir::{Intrinsic as In, Proj};

const USIZE: Ty = Ty::Int(IntTy::Usize);
const ISIZE: Ty = Ty::Int(IntTy::Isize);

/// How a `std` function takes an argument.
#[derive(Clone, Copy)]
enum P {
    /// A value of the given type (None: any).
    Val(Option<Ty>),
    /// A value moved in (`take`).
    Take,
    /// A raw pointer (to any type).
    Ptr,
    /// A place, passed as a pointer without borrowing (`addr_of`).
    Place,
    /// A mutable place (`mut x`).
    Mut,
}

impl FnChecker<'_, '_> {
    /// E0901 unless inside an `unsafe` block or function.
    pub(super) fn require_unsafe(&mut self, span: Span, what: &str) {
        if self.unsafe_depth == 0 {
            self.push(
                Diagnostic::error("E0901", span, format!("{} requires an `unsafe` block", what))
                    .with_help("wrap it in `unsafe { ... }` after checking the conditions it relies on"),
            );
        }
    }

    pub(super) fn ptr_parts(&self, t: Ty) -> Option<(Ty, bool)> {
        match self.resolve(t) {
            Ty::Ptr(r) => Some(self.g.refs[r as usize]),
            _ => None,
        }
    }

    /// `*operand` as a place ([unsafe.ptr]).
    pub(super) fn deref_place_of(&mut self, operand: &ast::Expr, span: Span) -> Option<(ir::Place, Ty)> {
        let (mut p, t) = self.place(operand)?;
        match self.ptr_parts(t) {
            Some((inner, _)) => {
                self.require_unsafe(span, "dereferencing a raw pointer");
                p.path.push(Proj::Deref);
                Some((p, inner))
            }
            None => {
                self.not_a_pointer(t, span);
                None
            }
        }
    }

    fn not_a_pointer(&mut self, t: Ty, span: Span) {
        if matches!(self.resolve(t), Ty::Error) {
            return;
        }
        let msg = format!("`*` dereferences raw pointers, not `{}`", self.show(t));
        self.push(Diagnostic::error("E0401", span, msg).with_help(
            "boxes and borrows are dereferenced automatically: use `b.field`, `b.method()` or `b.get()`",
        ));
    }

    /// `*e` ([unsafe.ptr]).
    pub(super) fn deref_expr(&mut self, operand: &ast::Expr, span: Span) -> ir::Expr {
        let loc = self.loc(span);
        if self.is_place_expr(operand) {
            return match self.deref_place_of(operand, span) {
                Some((p, _)) => self.place_expr(&p, loc),
                None => error_expr(loc),
            };
        }
        let v = self.expr(operand);
        match self.ptr_parts(v.ty) {
            Some((inner, _)) => {
                self.require_unsafe(span, "dereferencing a raw pointer");
                ir::Expr { kind: ir::ExprKind::Deref(Box::new(v)), ty: inner, loc }
            }
            None => {
                self.not_a_pointer(v.ty, span);
                error_expr(loc)
            }
        }
    }

    /// A pointer-like value with another pointer-like type.
    pub(super) fn ptr_cast(&mut self, v: ir::Expr, to: Ty) -> ir::Expr {
        let loc = v.loc;
        ir::Expr { kind: ir::ExprKind::PtrCast(Box::new(v)), ty: to, loc }
    }

    /// Coercions of pointer values: `*mut T` to `*T`, and the value a raw
    /// pointer points to (`*p.add(i)`) where a borrow of it is expected.
    /// Returns the expression and whether it was converted.
    pub(super) fn coerce_pointer(&mut self, e: ir::Expr, expected: Ty, span: Span) -> (ir::Expr, bool) {
        let et = self.resolve(expected);
        if let (Some((a, true)), Ty::Ptr(r)) = (self.ptr_parts(e.ty), et) {
            let (b, false) = self.g.refs[r as usize] else { return (e, false) };
            if self.unify(a, b) {
                return (self.ptr_cast(e, expected), true);
            }
            return (e, false);
        }
        if let (ir::ExprKind::Deref(inner), Ty::Ref(r)) = (&e.kind, et) {
            if let Some((pointee, pm)) = self.ptr_parts(inner.ty) {
                let (want, mutable) = self.g.refs[r as usize];
                if self.unify(pointee, want) {
                    if mutable && !pm {
                        self.push(
                            Diagnostic::error(
                                "E0604",
                                span,
                                "cannot borrow through a `*T` pointer as `mut ref`",
                            )
                            .with_help("use a `*mut T` pointer"),
                        );
                    }
                    let ir::ExprKind::Deref(inner) = e.kind else { unreachable!() };
                    return (self.ptr_cast(*inner, expected), true);
                }
            }
        }
        (e, false)
    }

    /// `v as T` where either side is a raw pointer ([types.conv]).
    pub(super) fn pointer_cast(&mut self, v: ir::Expr, target: Ty, kind: CastKind, span: Span) -> ir::Expr {
        let loc = self.loc(span);
        if kind != CastKind::Lossless {
            self.err("E0401", span, "pointers are converted with `as`");
            return error_expr(loc);
        }
        let src = self.resolve(v.ty);
        let ok = match (src, target) {
            (Ty::Ptr(_), Ty::Ptr(_)) => true,
            (Ty::Ref(a), Ty::Ptr(b)) => {
                let ((x, m), (y, n)) = (self.g.refs[a as usize], self.g.refs[b as usize]);
                (m || !n) && self.unify(x, y)
            }
            (Ty::Ptr(_), Ty::Int(IntTy::Usize | IntTy::Isize)) => {
                self.require_unsafe(span, "converting a pointer to an integer");
                true
            }
            (Ty::Int(IntTy::Usize | IntTy::Isize), Ty::Ptr(_)) => {
                self.require_unsafe(span, "converting an integer to a pointer");
                true
            }
            (Ty::Infer(_), Ty::Ptr(_)) if self.class_of(src) == Some(Class::Int) => {
                self.unify(src, USIZE);
                self.require_unsafe(span, "converting an integer to a pointer");
                true
            }
            (Ty::Error, _) => return error_expr(loc),
            _ => false,
        };
        if !ok {
            let msg = format!("cannot convert `{}` to `{}` with `as`", self.show(v.ty), self.show(target));
            self.push(Diagnostic::error("E0401", span, msg).with_help(
                "`as` converts between pointer types, from a borrow to a pointer, and (unsafe) between pointers and `usize`",
            ));
            return error_expr(loc);
        }
        ir::Expr { kind: ir::ExprKind::PtrCast(Box::new(v)), ty: target, loc }
    }

    /// Methods of raw pointers.
    pub(super) fn ptr_sig(&mut self, m: &str, rt: Ty, span: Span) -> Option<(In, ParamMode, Vec<Ty>, Ty)> {
        Some(match m {
            "is_null" => (In::PtrIsNull, ParamMode::Borrow, vec![], Ty::Bool),
            "add" => {
                self.require_unsafe(span, "pointer arithmetic");
                (In::PtrAdd, ParamMode::Borrow, vec![USIZE], rt)
            }
            "offset" => {
                self.require_unsafe(span, "pointer arithmetic");
                (In::PtrOffset, ParamMode::Borrow, vec![ISIZE], rt)
            }
            _ => return None,
        })
    }

    /// `std.ptr.null[T]()`, `std.mem.size_of[T]()`, `std.mem.align_of[T]()`.
    pub(super) fn std_generic_call(
        &mut self,
        callee: &ast::Expr,
        args: &[ast::Arg],
        span: Span,
    ) -> Option<ir::Expr> {
        let (base, targs): (&ast::Expr, &[ast::Expr]) = match &callee.kind {
            A::Instantiate { base, args } => (base, args),
            A::Index { base, index } => (base, std::slice::from_ref(&**index)),
            _ => return None,
        };
        let path = path_of(base)?;
        let path: Vec<&str> = path.iter().map(|s| s.as_str()).collect();
        if !matches!(path.as_slice(), ["std", "ptr", "null"] | ["std", "mem", "size_of" | "align_of"]) {
            return None;
        }
        if self.lookup("std").is_some() {
            return None;
        }
        let loc = self.loc(span);
        let name = path.join(".");
        if targs.len() != 1 {
            self.err("E0402", span, format!("`{}` takes one type argument", name));
            return Some(error_expr(loc));
        }
        if !args.is_empty() {
            for a in args {
                self.expr(&a.value);
            }
            self.err("E0402", span, format!("`{}` takes no arguments", name));
            return Some(error_expr(loc));
        }
        let t = match super::gen::expr_to_type(&targs[0]) {
            Some(t) => {
                let st = self.self_ty;
                self.g.resolve_type(&t, st)
            }
            None => {
                self.err("E0401", targs[0].span, "expected a type argument");
                return Some(error_expr(loc));
            }
        };
        if t == Ty::Error {
            return Some(error_expr(loc));
        }
        Some(match path[2] {
            "null" => {
                let ty = self.g.intern_ptr(t, true);
                ir::Expr { kind: ir::ExprKind::Intrinsic(In::PtrNull, Vec::new()), ty, loc }
            }
            m => ir::Expr { kind: ir::ExprKind::SizeOf(t, m == "align_of"), ty: USIZE, loc },
        })
    }

    /// The other `std.ptr` and `std.mem` functions.
    pub(super) fn std_unsafe_path(
        &mut self,
        path: &[&str],
        args: &[ast::Arg],
        span: Span,
    ) -> Option<ir::Expr> {
        let (f, params, unsafe_): (In, Vec<P>, bool) = match path {
            ["std", "ptr", "read"] => (In::PtrRead, vec![P::Ptr], true),
            ["std", "ptr", "write"] => (In::PtrWrite, vec![P::Ptr, P::Take], true),
            ["std", "ptr", "copy"] => (In::PtrCopy, vec![P::Ptr, P::Ptr, P::Val(Some(USIZE))], true),
            ["std", "ptr", "copy_nonoverlapping"] => {
                (In::PtrCopyNonoverlapping, vec![P::Ptr, P::Ptr, P::Val(Some(USIZE))], true)
            }
            ["std", "ptr", "addr_of"] => (In::PtrAddrOf, vec![P::Place], false),
            ["std", "ptr", "addr_of_mut"] => (In::PtrAddrOf, vec![P::Mut], false),
            ["std", "mem", "swap"] => (In::MemSwap, vec![P::Mut, P::Mut], false),
            ["std", "mem", "replace"] => (In::MemReplace, vec![P::Mut, P::Take], false),
            ["std", "mem", "forget"] => (In::MemForget, vec![P::Take], false),
            ["std", "ptr" | "mem", ..] => {
                let msg = format!("`{}` is not in stage0's standard library", path.join("."));
                self.err("E0305", span, msg);
                for a in args {
                    self.expr(&a.value);
                }
                return Some(error_expr(self.loc(span)));
            }
            _ => return None,
        };
        let loc = self.loc(span);
        let name = path.join(".");
        if unsafe_ {
            self.require_unsafe(span, &format!("calling `{}`", name));
        }
        if args.len() != params.len() {
            for a in args {
                self.expr(&a.value);
            }
            let n = params.len();
            let msg = format!(
                "`{}` takes {} argument{} but {} {} given",
                name,
                n,
                if n == 1 { "" } else { "s" },
                args.len(),
                if args.len() == 1 { "was" } else { "were" }
            );
            self.err("E0402", span, msg);
            return Some(error_expr(loc));
        }
        let mut out = Vec::new();
        let mut tys = Vec::new();
        for (a, p) in args.iter().zip(&params) {
            let wants_mut = matches!(p, P::Mut);
            if (a.mode == ParamMode::Mut) != wants_mut {
                let msg = if wants_mut {
                    format!("`{}` modifies this argument: write `mut` before it", name)
                } else {
                    "unexpected `mut` marker on an argument".to_string()
                };
                self.err("E0504", a.value.span, msg);
                return Some(error_expr(loc));
            }
            let arg_loc = self.loc(a.value.span);
            match p {
                P::Place | P::Mut => {
                    let r = if wants_mut {
                        self.mutable_place_code(&a.value, "pass as `mut`", "E0503")
                    } else if self.is_place_expr(&a.value) {
                        self.place(&a.value)
                    } else {
                        self.expr(&a.value);
                        self.err(
                            "E0503",
                            a.value.span,
                            "`std.ptr.addr_of` needs a place (a variable, field or element)",
                        );
                        None
                    };
                    let Some((pl, t)) = r else { return Some(error_expr(loc)) };
                    tys.push(t);
                    out.push(CallArg::Mut(pl, arg_loc));
                }
                P::Ptr => {
                    let v = self.expr(&a.value);
                    if self.ptr_parts(v.ty).is_none() {
                        if self.resolve(v.ty) != Ty::Error {
                            let msg = format!("expected a raw pointer, found `{}`", self.show(v.ty));
                            self.err("E0401", a.value.span, msg);
                        }
                        return Some(error_expr(loc));
                    }
                    tys.push(v.ty);
                    out.push(CallArg::Borrow(v));
                }
                P::Val(t) => {
                    let v = self.expr_hint(&a.value, *t);
                    let v = match t {
                        Some(t) => {
                            let (v, ok) = self.coerce_expr(v, *t, a.value.span, "expected");
                            if !ok {
                                return Some(error_expr(loc));
                            }
                            v
                        }
                        None => v,
                    };
                    tys.push(v.ty);
                    out.push(CallArg::Borrow(v));
                }
                P::Take => {
                    // The expected type is the pointee or the place's type.
                    let hint = match f {
                        In::PtrWrite => self.ptr_parts(tys[0]).map(|(t, _)| t),
                        In::MemReplace => Some(tys[0]),
                        _ => None,
                    };
                    let v = self.expr_hint(&a.value, hint);
                    let v = match hint {
                        Some(t) => {
                            let (v, ok) = self.coerce_expr(v, t, a.value.span, "expected");
                            if !ok {
                                return Some(error_expr(loc));
                            }
                            v
                        }
                        None => v,
                    };
                    tys.push(v.ty);
                    out.push(CallArg::Take(v));
                }
            }
        }
        let ret = match f {
            In::PtrRead => self.ptr_parts(tys[0]).unwrap().0,
            In::PtrWrite => {
                let (_, m) = self.ptr_parts(tys[0]).unwrap();
                if !m {
                    self.err("E0401", args[0].value.span, "`std.ptr.write` needs a `*mut T` pointer");
                    return Some(error_expr(loc));
                }
                Ty::Unit
            }
            In::PtrCopy | In::PtrCopyNonoverlapping => {
                let (a, _) = self.ptr_parts(tys[0]).unwrap();
                let (b, m) = self.ptr_parts(tys[1]).unwrap();
                if !m {
                    self.err("E0401", args[1].value.span, "the destination must be a `*mut T` pointer");
                    return Some(error_expr(loc));
                }
                if !self.unify(a, b) {
                    let msg = format!(
                        "the source and destination point to different types: `{}` and `{}`",
                        self.show(a),
                        self.show(b)
                    );
                    self.err("E0401", args[1].value.span, msg);
                    return Some(error_expr(loc));
                }
                Ty::Unit
            }
            In::PtrAddrOf => {
                let t = self.final_ty(tys[0]);
                self.g.intern_ptr(t, path[2] == "addr_of_mut")
            }
            In::MemSwap => {
                if !self.unify(tys[0], tys[1]) {
                    let msg = format!(
                        "`std.mem.swap` exchanges values of one type, found `{}` and `{}`",
                        self.show(tys[0]),
                        self.show(tys[1])
                    );
                    self.err("E0401", args[1].value.span, msg);
                    return Some(error_expr(loc));
                }
                Ty::Unit
            }
            In::MemReplace => tys[0],
            _ => Ty::Unit,
        };
        Some(ir::Expr { kind: ir::ExprKind::Intrinsic(f, out), ty: ret, loc })
    }

    /// Foreign function signatures use FFI-safe types only (E0910).
    pub(super) fn check_ffi_sig(&mut self, decl: &ast::FnDecl, params: &[SigParam], ret: Ty) {
        if !decl.generics.is_empty() {
            self.err("E0910", decl.name.span, "a foreign function cannot be generic");
        }
        let safe = |c: &Self, t: Ty| {
            matches!(c.resolve(t), Ty::Int(_) | Ty::Float(_) | Ty::Bool | Ty::Char | Ty::Ptr(_) | Ty::Error)
        };
        for (p, ap) in params.iter().zip(&decl.params) {
            if p.mode == ParamMode::Mut {
                self.err(
                    "E0910",
                    ap.name.span,
                    "parameters of foreign functions are passed by value, not `mut`",
                );
            } else if !safe(self, p.ty) {
                let msg = format!("`{}` is not FFI-safe", self.show(p.ty));
                self.push(
                    Diagnostic::error("E0910", ap.ty.span(), msg).with_help(
                        "foreign functions take integers, floats, `bool`, `char` and raw pointers",
                    ),
                );
            }
        }
        if !matches!(self.resolve(ret), Ty::Unit | Ty::Never) && !safe(self, ret) {
            let span = decl.ret.as_ref().map(|r| r.span()).unwrap_or(decl.sig_span);
            let msg = format!("`{}` is not FFI-safe", self.show(ret));
            self.push(Diagnostic::error("E0910", span, msg).with_help(
                "foreign functions return integers, floats, `bool`, `char`, raw pointers or `()`",
            ));
        }
    }
}
