//! Checking of raw pointers, `unsafe` and foreign functions ([unsafe.ops],
//! [unsafe.ptr], [ffi.extern]) and of `std.ptr` / `std.mem`.

use super::*;
use crate::ir::{Intrinsic as In, Proj};

const USIZE: Ty = Ty::Int(IntTy::Usize);
const ISIZE: Ty = Ty::Int(IntTy::Isize);
const U8: Ty = Ty::Int(IntTy::U8);
const U16: Ty = Ty::Int(IntTy::U16);
const U32: Ty = Ty::Int(IntTy::U32);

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
    /// E1101 for an effect in a `pure fn` or a contract clause
    /// ([contract.pure]).
    pub(super) fn require_pure(&mut self, span: Span, what: &str) {
        if let Some(context) = self.purity {
            self.err("E1101", span, format!("{what} is not allowed in {context}"));
        }
    }

    /// E0901 unless inside an `unsafe` block or function; never in pure code.
    pub(super) fn require_unsafe(&mut self, span: Span, what: &str) {
        self.require_pure(span, what);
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
        let (ir::ExprKind::Deref(inner), Ty::Ref(r)) = (&e.kind, et) else { return (e, false) };
        let Some((pointee, pm)) = self.ptr_parts(inner.ty) else { return (e, false) };
        let (want, mutable) = self.g.refs[r as usize];
        if !self.unify(pointee, want) {
            return (e, false);
        }
        if mutable && !pm {
            self.push(
                Diagnostic::error("E0604", span, "cannot borrow through a `*T` pointer as `mut ref`")
                    .with_help("use a `*mut T` pointer"),
            );
        }
        let ir::ExprKind::Deref(inner) = e.kind else { unreachable!() };
        (self.ptr_cast(*inner, expected), true)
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
        if !self.unbound_path_root(path[0])
            || !matches!(
                path.as_slice(),
                ["std", "ptr", "null"] | ["std", "mem", "size_of" | "align_of" | "alloc"]
            )
        {
            return None;
        }
        let loc = self.loc(span);
        let name = path.join(".");
        if targs.len() != 1 {
            self.err("E0402", span, format!("`{}` takes one type argument", name));
            return Some(error_expr(loc));
        }
        let want = usize::from(path[2] == "alloc");
        if args.len() != want {
            for a in args {
                self.expr(&a.value);
            }
            let msg = if want == 0 {
                format!("`{}` takes no arguments", name)
            } else {
                format!("`{}` takes one argument (the number of elements)", name)
            };
            self.err("E0402", span, msg);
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
            "alloc" => {
                self.require_unsafe(span, "calling `std.mem.alloc`");
                let n = self.expr_hint(&args[0].value, Some(USIZE));
                let (n, _) = self.coerce_expr(n, USIZE, args[0].value.span, "expected");
                let ty = self.g.intern_ptr(t, true);
                ir::Expr { kind: ir::ExprKind::Intrinsic(In::MemAlloc, vec![CallArg::Borrow(n)]), ty, loc }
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
        let Some((f, params, unsafe_)) = unsafe_std_sig(path) else {
            return self.other_std_path(path, args, span);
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
            let Some((arg, t)) = self.unsafe_std_arg(f, a, p, &name, &tys) else {
                return Some(error_expr(loc));
            };
            tys.push(t);
            out.push(arg);
        }
        let Some(ret) = self.unsafe_std_ret(f, path, &tys, args) else {
            return Some(error_expr(loc));
        };
        Some(ir::Expr { kind: ir::ExprKind::Intrinsic(f, out), ty: ret, loc })
    }

    /// `std.mem.take_out`, written in the library; any other unknown
    /// `std.ptr`/`std.mem` name is E0305. None if `path` is not in them.
    fn other_std_path(&mut self, path: &[&str], args: &[ast::Arg], span: Span) -> Option<ir::Expr> {
        match path {
            ["std", "mem", "take_out"] => {
                let f = self.g.lang_fn(Lang::MemTakeOut)?;
                Some(self.user_call_known(f, &[], None, args, span))
            }
            ["std", "ptr" | "mem", ..] => {
                let msg = format!("`{}` is not in stage0's standard library", path.join("."));
                self.err("E0305", span, msg);
                self.skip_args(Some(args));
                Some(error_expr(self.loc(span)))
            }
            _ => None,
        }
    }

    /// One argument of a `std.ptr`/`std.mem` function, checked against
    /// its kind of parameter; `tys` holds the earlier arguments' types.
    fn unsafe_std_arg(
        &mut self,
        f: In,
        a: &ast::Arg,
        p: &P,
        name: &str,
        tys: &[Ty],
    ) -> Option<(CallArg, Ty)> {
        let wants_mut = matches!(p, P::Mut);
        if (a.mode == ParamMode::Mut) != wants_mut {
            let msg = if wants_mut {
                format!("`{}` modifies this argument: write `mut` before it", name)
            } else {
                "unexpected `mut` marker on an argument".to_string()
            };
            self.err("E0504", a.value.span, msg);
            return None;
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
                let (pl, t) = r?;
                Some((CallArg::Mut(pl, arg_loc), t))
            }
            P::Ptr => {
                let v = self.expr(&a.value);
                if self.ptr_parts(v.ty).is_none() {
                    if self.resolve(v.ty) != Ty::Error {
                        let msg = format!("expected a raw pointer, found `{}`", self.show(v.ty));
                        self.err("E0401", a.value.span, msg);
                    }
                    return None;
                }
                let t = v.ty;
                Some((CallArg::Borrow(v), t))
            }
            P::Val(t) => {
                let v = self.typed_arg(a, *t)?;
                let t = v.ty;
                Some((CallArg::Borrow(v), t))
            }
            P::Take => {
                // The expected type is the pointee or the place's type.
                let hint = match f {
                    In::PtrWrite => self.ptr_parts(tys[0]).map(|(t, _)| t),
                    In::MemReplace => Some(tys[0]),
                    _ => None,
                };
                let v = self.typed_arg(a, hint)?;
                let t = v.ty;
                Some((CallArg::Take(v), t))
            }
        }
    }

    /// An argument checked against `want`, if given (E0401 if it does not
    /// fit).
    fn typed_arg(&mut self, a: &ast::Arg, want: Option<Ty>) -> Option<ir::Expr> {
        let v = self.expr_hint(&a.value, want);
        let Some(t) = want else { return Some(v) };
        let (v, ok) = self.coerce_expr(v, t, a.value.span, "expected");
        ok.then_some(v)
    }

    /// The result type of a `std.ptr`/`std.mem` function, given its
    /// arguments' types; None (reported) if they do not fit.
    fn unsafe_std_ret(&mut self, f: In, path: &[&str], tys: &[Ty], args: &[ast::Arg]) -> Option<Ty> {
        let name = path.join(".");
        Some(match f {
            In::PtrRead => self.ptr_parts(tys[0]).unwrap().0,
            In::PtrWrite => {
                let (_, m) = self.ptr_parts(tys[0]).unwrap();
                if !m {
                    self.err("E0401", args[0].value.span, "`std.ptr.write` needs a `*mut T` pointer");
                    return None;
                }
                Ty::Unit
            }
            In::PtrCopy | In::PtrCopyNonoverlapping => {
                let (a, _) = self.ptr_parts(tys[0]).unwrap();
                let (b, m) = self.ptr_parts(tys[1]).unwrap();
                if !m {
                    self.err("E0401", args[1].value.span, "the destination must be a `*mut T` pointer");
                    return None;
                }
                if !self.unify(a, b) {
                    let msg = format!(
                        "the source and destination point to different types: `{}` and `{}`",
                        self.show(a),
                        self.show(b)
                    );
                    self.err("E0401", args[1].value.span, msg);
                    return None;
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
                    return None;
                }
                Ty::Unit
            }
            In::MemReplace => tys[0],
            In::MemRealloc | In::MemFree => {
                let (t, m) = self.ptr_parts(tys[0]).unwrap();
                if !m {
                    let msg = format!("`{}` needs a `*mut T` pointer", name);
                    self.err("E0401", args[0].value.span, msg);
                    return None;
                }
                if f == In::MemFree {
                    Ty::Unit
                } else {
                    self.g.intern_ptr(t, true)
                }
            }
            // 8086 instructions ([unsafe.x86]). `interrupt` yields the
            // interrupt's exit status (an `u8`, the high byte of AX); the
            // port reads yield the byte or word read; `get_vector` yields a
            // code pointer; the rest yield nothing.
            In::X86Interrupt => U8,
            In::X86Inb => U8,
            In::X86Inw => U16,
            In::X86GetVector => self.g.intern_ptr(Ty::Unit, true),
            In::X86ReadVector => U32,
        In::X86GetSp | In::X86GetBp => U16,
        In::X86GetDs | In::X86GetEs | In::X86GetSs => U16,
        In::X86SetKernelStack => U16,
            In::X86MemProbe => U8,
            _ => Ty::Unit,
        })
    }

    /// Signatures of foreign functions and of functions defined with the C
    /// ABI use FFI-safe types only (E0910).
    pub(super) fn check_ffi_sig(&mut self, decl: &ast::FnDecl, params: &[SigParam], ret: Ty) {
        let what = if decl.c_abi { "an `extern \"C\"` function" } else { "a foreign function" };
        if !decl.generics.is_empty() {
            self.err("E0910", decl.name.span, format!("{what} cannot be generic"));
        }
        let safe = |c: &Self, t: Ty| c.g.ffi_safe(c.resolve(t));
        for (p, ap) in params.iter().zip(&decl.params) {
            if p.mode == ParamMode::Mut {
                self.err("E0910", ap.name.span, "parameters of C functions are passed by value, not `mut`");
            } else if !safe(self, p.ty) {
                let msg = format!("`{}` is not FFI-safe", self.show(p.ty));
                self.push(
                    Diagnostic::error("E0910", ap.ty.span(), msg).with_help(
                        "C functions take integers, floats, `bool`, `char`, raw pointers and `extern \"C\" fn` pointers",
                    ),
                );
            }
        }
        if !matches!(self.resolve(ret), Ty::Unit | Ty::Never) && !safe(self, ret) {
            let span = decl.ret.as_ref().map(|r| r.span()).unwrap_or(decl.sig_span);
            let msg = format!("`{}` is not FFI-safe", self.show(ret));
            self.push(Diagnostic::error("E0910", span, msg).with_help(
                "C functions return integers, floats, `bool`, `char`, raw pointers, `extern \"C\" fn` pointers or `()`",
            ));
        }
    }
}

/// The intrinsic, parameter kinds and unsafety of a `std.ptr`/`std.mem`
/// function ([unsafe.ptr], [mem.manual]).
fn unsafe_std_sig(path: &[&str]) -> Option<(In, Vec<P>, bool)> {
    Some(match path {
        ["std", "ptr", "read"] => (In::PtrRead, vec![P::Ptr], true),
        ["std", "ptr", "write"] => (In::PtrWrite, vec![P::Ptr, P::Take], true),
        ["std", "ptr", "copy_overlapping"] => (In::PtrCopy, vec![P::Ptr, P::Ptr, P::Val(Some(USIZE))], true),
        ["std", "ptr", "copy_nonoverlapping"] => {
            (In::PtrCopyNonoverlapping, vec![P::Ptr, P::Ptr, P::Val(Some(USIZE))], true)
        }
        ["std", "ptr", "addr_of"] => (In::PtrAddrOf, vec![P::Place], false),
        ["std", "ptr", "addr_of_mut"] => (In::PtrAddrOf, vec![P::Mut], false),
        ["std", "mem", "swap"] => (In::MemSwap, vec![P::Mut, P::Mut], false),
        ["std", "mem", "replace"] => (In::MemReplace, vec![P::Mut, P::Take], false),
        ["std", "mem", "forget"] => (In::MemForget, vec![P::Take], false),
        ["std", "mem", "realloc"] => (In::MemRealloc, vec![P::Ptr, P::Val(Some(USIZE))], true),
        ["std", "mem", "free"] => (In::MemFree, vec![P::Ptr], true),
        // 8086 real-mode instructions ([unsafe.x86], issue #96). All are
        // unsafe: they touch hardware state the type system cannot describe.
        // The register frame is an opaque pointer (the kernel's `@repr(C)`
        // struct matches the target's register layout); the port number and
        // value are plain integers.
        ["std", "x86", "interrupt"] => (In::X86Interrupt, vec![P::Val(Some(U8)), P::Ptr], true),
        ["std", "x86", "inb"] => (In::X86Inb, vec![P::Val(Some(U16))], true),
        ["std", "x86", "outb"] => (In::X86Outb, vec![P::Val(Some(U16)), P::Val(Some(U8))], true),
        ["std", "x86", "inw"] => (In::X86Inw, vec![P::Val(Some(U16))], true),
        ["std", "x86", "outw"] => (In::X86Outw, vec![P::Val(Some(U16)), P::Val(Some(U16))], true),
        ["std", "x86", "set_vector"] => (In::X86SetVector, vec![P::Val(Some(U8)), P::Take], true),
        ["std", "x86", "get_vector"] => (In::X86GetVector, vec![P::Val(Some(U8))], true),
        ["std", "x86", "read_vector"] => (In::X86ReadVector, vec![P::Val(Some(U16))], true),
        ["std", "x86", "cli"] => (In::X86Cli, vec![], true),
        ["std", "x86", "sti"] => (In::X86Sti, vec![], true),
        ["std", "x86", "set_ds"] => (In::X86SetDs, vec![P::Val(Some(U16))], true),
        ["std", "x86", "set_es"] => (In::X86SetEs, vec![P::Val(Some(U16))], true),
        ["std", "x86", "set_ss_sp"] => (In::X86SetSsSp, vec![P::Val(Some(U16)), P::Val(Some(U16))], true),
        ["std", "x86", "get_sp"] => (In::X86GetSp, vec![], true),
        ["std", "x86", "get_bp"] => (In::X86GetBp, vec![], true),
        ["std", "x86", "set_kernel_stack"] => (In::X86SetKernelStack, vec![], true),
        ["std", "x86", "get_ds"] => (In::X86GetDs, vec![], true),
        ["std", "x86", "get_es"] => (In::X86GetEs, vec![], true),
        ["std", "x86", "get_ss"] => (In::X86GetSs, vec![], true),
        ["std", "x86", "far_call"] => (In::X86FarCall, vec![P::Val(Some(U16)), P::Val(Some(U16))], true),
        ["std", "x86", "push_word"] => (In::X86PushWord, vec![P::Val(Some(U16))], true),
        ["std", "x86", "far_ret"] => (In::X86FarRet, vec![], true),
        ["std", "x86", "pop_ax_far_ret"] => (In::X86PopAxFarRet, vec![], true),
        ["std", "x86", "far_jump"] => (In::X86FarJump, vec![P::Val(Some(U16)), P::Val(Some(U16))], true),
        ["std", "x86", "far_copy_from_seg"] => (In::X86FarCopyFromSeg, vec![P::Val(Some(U16)), P::Val(Some(U16)), P::Ptr, P::Val(Some(U16))], true),
        ["std", "x86", "far_copy_to_seg"] => (In::X86FarCopyToSeg, vec![P::Val(Some(U16)), P::Val(Some(U16)), P::Ptr, P::Val(Some(U16))], true),
        ["std", "x86", "mem_probe"] => (In::X86MemProbe, vec![P::Val(Some(U16)), P::Val(Some(U16))], true),
        _ => return None,
    })
}

impl Globals<'_> {
    /// Whether values of `t` cross the C ABI unchanged ([ffi.extern]).
    pub(super) fn ffi_safe(&self, t: Ty) -> bool {
        match t {
            Ty::Int(_) | Ty::Float(_) | Ty::Bool | Ty::Char | Ty::Ptr(_) | Ty::Error => true,
            Ty::Fn(f) => self.fn_types[f as usize].c_abi,
            Ty::Struct(s) => self.structs[s as usize].decl.repr_c,
            _ => false,
        }
    }

    /// A `@repr(C)` struct is a C struct: not generic, at least one field
    /// (C has no empty structs), and only FFI-safe fields (E0910).
    pub(super) fn check_repr_c(&mut self) {
        for sid in 0..self.structs.len() {
            let decl = self.structs[sid].decl;
            if !decl.repr_c {
                continue;
            }
            let name = &decl.name;
            if !decl.generics.is_empty() {
                self.diags.push(Diagnostic::error(
                    "E0910",
                    name.span,
                    "a `@repr(C)` struct cannot be generic",
                ));
                continue;
            }
            if self.structs[sid].fields.is_empty() {
                let msg = "a `@repr(C)` struct needs at least one field: C has no empty structs";
                self.diags.push(Diagnostic::error("E0910", name.span, msg));
            }
            for i in 0..self.structs[sid].fields.len() {
                let (ty, span) = (self.structs[sid].fields[i].ty, self.structs[sid].fields[i].span);
                if !self.ffi_safe(ty) {
                    let msg = format!(
                        "`{}` is not FFI-safe, so it cannot be a field of a `@repr(C)` struct",
                        self.ty_name(ty)
                    );
                    self.diags.push(Diagnostic::error("E0910", span, msg));
                }
            }
        }
    }

    /// An `extern "C" fn` type takes FFI-safe values by value and returns
    /// one, or `()` (E0910).
    pub(super) fn c_fn_type_ok(&mut self, f: &ir::FnTy, t: &ast::TypeExpr) -> bool {
        let ast::TypeExpr::Fn(params, ret, _, span) = t else { unreachable!("not a function type") };
        let mut ok = true;
        for (&(mode, ty), (_, te)) in f.params.iter().zip(params) {
            let msg = if mode != ParamMode::Borrow {
                "`extern \"C\" fn` parameters are passed by value, not `mut` or `take`".to_string()
            } else if !self.ffi_safe(ty) {
                format!("`{}` is not FFI-safe", self.ty_name(ty))
            } else {
                continue;
            };
            self.diags.push(Diagnostic::error("E0910", te.span(), msg));
            ok = false;
        }
        if !matches!(f.ret, Ty::Unit | Ty::Never) && !self.ffi_safe(f.ret) {
            let at = ret.as_ref().map_or(*span, |r| r.span());
            self.diags.push(Diagnostic::error(
                "E0910",
                at,
                format!("`{}` is not FFI-safe", self.ty_name(f.ret)),
            ));
            ok = false;
        }
        ok
    }
}
