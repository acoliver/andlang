//! `is`, loops, slices and `for` iteration.

use super::*;

impl<'a> FnEmitter<'a> {
    /// `val is pat` as a bool temporary.
    pub(super) fn is_code(
        &mut self,
        val: &str,
        ty: Ty,
        pat: &Pat,
        binds: &[(LocalId, Path)],
        place: Option<&Place>,
        moves: bool,
    ) -> String {
        let t = self.temp();
        let fail = self.label();
        self.line(&format!("bool {} = false;", t));
        self.line("{");
        self.indent += 1;
        let outer = std::mem::replace(&mut self.alias_binds, place.is_some() && !moves);
        let may_fail = self.pat_code(pat, val, ty, &fail);
        self.alias_binds = outer;
        self.line(&format!("{} = true;", t));
        self.bound(binds);
        if let (Some(p), true) = (place, moves) {
            self.moved_parts(p, binds);
        }
        self.indent -= 1;
        self.line("}");
        if may_fail {
            self.line(&format!("{}: ;", fail));
        }
        t
    }

    /// Starts emitting loop `id`: a fresh label number and its frame.
    pub(super) fn enter_loop(&mut self, id: usize) -> usize {
        self.tmp += 1;
        self.loop_label[id] = self.tmp;
        self.frames.push(Frame::Loop(id));
        self.tmp
    }

    /// Emits a block nested one level deeper, assigning its value to
    /// `result`. Returns true if the block diverges.
    pub(super) fn branch(&mut self, b: &Block, result: Option<&str>) -> bool {
        self.indent += 1;
        self.line("{");
        self.indent += 1;
        let v = self.block(b);
        let diverges = match v {
            Val::Never => true,
            Val::C(v) => {
                if let Some(r) = result {
                    self.line(&format!("{} = {};", r, v));
                }
                false
            }
            Val::Unit => false,
        };
        self.indent -= 1;
        self.line("}");
        self.indent -= 1;
        diverges
    }

    pub(super) fn slice(
        &mut self,
        e: &Expr,
        base: &Expr,
        lo: Option<&Expr>,
        hi: Option<&Expr>,
        inclusive: bool,
    ) -> Val {
        let la = self.loc_args(e);
        // The viewed sequence: (pointer, length) or a `str`.
        let (seq, s) = match base.ty {
            Ty::Str | Ty::String => {
                let v = v!(self.expr(base));
                let s = if base.ty == Ty::String { format!("and_string_as_str({})", v) } else { v };
                let t = self.temp();
                self.line(&format!("const and_str {} = {};", t, s));
                (None, Some(t))
            }
            _ => match self.seq_view(base) {
                Some(x) => (Some(x), None),
                None => return Val::Never,
            },
        };
        let len = match (&seq, &s) {
            (Some((_, len)), _) => len.clone(),
            (_, Some(s)) => format!("{}.len", s),
            _ => unreachable!(),
        };
        let lo_v = match lo {
            Some(x) => v!(self.expr(x)),
            None => "(size_t)0".into(),
        };
        let hi_v = match hi {
            Some(x) => {
                let h = v!(self.expr(x));
                if inclusive {
                    format!("and_add_usize({}, 1, {})", h, la)
                } else {
                    h
                }
            }
            None => len.clone(),
        };
        let (lt, ht) = (self.temp(), self.temp());
        self.line(&format!("const size_t {} = {};", lt, lo_v));
        self.line(&format!("const size_t {} = {};", ht, hi_v));
        let (has_lo, has_hi) = (lo.is_some(), hi.is_some());
        match (seq, s) {
            (_, Some(s)) => self.bind(
                Ty::Str,
                &format!("and_str_slice({}, {}, {}, {}, {}, {})", s, lt, ht, has_lo, has_hi, la),
            ),
            (Some((ptr, len)), _) => {
                self.line(&format!(
                    "and_check_range({}, {}, {}, {}, {}, {});",
                    lt, ht, len, has_lo, has_hi, la
                ));
                let ct = c_type(self.prog, e.ty).unwrap();
                let et = c_type(self.prog, self.elem_ty(e.ty)).unwrap();
                self.bind(e.ty, &format!("({}){{ ({} *){} + {}, {} - {} }}", ct, et, ptr, lt, ht, lt))
            }
            _ => unreachable!(),
        }
    }

    /// The value of an argument of a built-in, or a pointer for `mut`.
    pub(super) fn arg(&mut self, a: &CallArg) -> Option<String> {
        match a {
            CallArg::Borrow(v) | CallArg::Take(v) => match self.expr(v) {
                Val::C(c) => Some(c),
                Val::Unit => Some(String::new()),
                Val::Never => None,
            },
            CallArg::Mut(p, _) => self.pointer(p),
            CallArg::MutView(..) => unreachable!("mutable views are only passed to user functions"),
        }
    }

    /// A call of a compiler-provided operation ([ir::Intrinsic]).
    pub(super) fn intrinsic(&mut self, e: &Expr, f: In, args: &[CallArg]) -> Val {
        if f == In::AsPtr {
            return self.as_ptr(e, args);
        }
        // Sequence receivers are viewed in place.
        if matches!(f, In::SliceLen | In::SliceIsEmpty | In::SliceContains) {
            return self.slice_query(e, f, args);
        }
        if matches!(f, In::SliceSwap | In::SliceReverse | In::SliceFill) {
            return self.slice_update(e, f, args);
        }
        let mut vs = Vec::new();
        for (i, a) in args.iter().enumerate() {
            // `std.x86.set_vector`'s handler is an `@interrupt` function whose
            // name decays to a pointer in C. It is emitted as its own name by
            // `x86_intrinsic`, so the argument is not lowered here: routing it
            // through `self.arg` would build a C-ABI thunk that the vector must
            // not use (and would drag in the thunk's environment pointer).
            if f == In::X86SetVector
                && i == 1
                && matches!(
                    a,
                    CallArg::Borrow(v) | CallArg::Take(v) if matches!(v.kind, ExprKind::FnRef(_))
                )
            {
                continue;
            }
            match self.arg(a) {
                Some(v) => vs.push(v),
                None => return Val::Never,
            }
        }
        if matches!(f, In::IsAlphabetic | In::IsNumeric | In::IsAlphanumeric | In::ToUpper | In::ToLower) {
            self.glue.borrow_mut().unicode = true;
        }
        // Each family claims its own operations.
        let found = self
            .ptr_intrinsic(e, f, args, &vs)
            .or_else(|| self.x86_intrinsic(e, f, args, &vs))
            .or_else(|| self.int_intrinsic(e, f, args, &vs))
            .or_else(|| self.text_intrinsic(e, f, &vs))
            .or_else(|| self.char_intrinsic(e, f, &vs))
            .or_else(|| self.boxed_intrinsic(e, f, &vs));
        found.unwrap_or_else(|| unreachable!("intrinsic {:?} has no emitter", f))
    }

    /// `as_ptr`: the data pointer of the receiver itself, not of a copy.
    fn as_ptr(&mut self, e: &Expr, args: &[CallArg]) -> Val {
        // The data pointer of the receiver itself, not of a copy.
        let ct = c_type(self.prog, e.ty).unwrap();
        let ptr = match &args[0] {
            CallArg::Borrow(recv) if matches!(recv.ty, Ty::Str | Ty::String) => {
                format!("{}.ptr", v!(self.expr(recv)))
            }
            CallArg::Borrow(recv) => match self.seq_view(recv) {
                Some((ptr, _)) => ptr,
                None => return Val::Never,
            },
            CallArg::Mut(pl, _) => {
                let (lv, t) = lv!(self.lvalue(pl));
                self.seq_parts(&lv, t).0
            }
            CallArg::Take(_) | CallArg::MutView(..) => unreachable!(),
        };
        self.bind(e.ty, &format!("(({}){})", ct, ptr))
    }

    /// `len`, `is_empty` and `contains` of a sequence, viewed in place.
    fn slice_query(&mut self, e: &Expr, f: In, args: &[CallArg]) -> Val {
        let CallArg::Borrow(recv) = &args[0] else { unreachable!() };
        let Some((ptr, len)) = self.seq_view(recv) else { return Val::Never };
        match f {
            In::SliceLen => self.bind(e.ty, &len),
            In::SliceIsEmpty => self.bind(e.ty, &format!("({} == 0)", len)),
            _ => {
                let CallArg::Borrow(x) = &args[1] else { unreachable!() };
                let v = v!(self.expr(x));
                let (r, i) = (self.temp(), self.temp());
                let eq = match x.ty {
                    Ty::Str => format!("and_str_eq({}[{}], {})", ptr, i, v),
                    _ => format!("{}[{}] == {}", ptr, i, v),
                };
                self.line(&format!("bool {} = false;", r));
                self.line(&format!(
                    "for (size_t {} = 0; {} < {}; {}++) if ({}) {{ {} = true; break; }}",
                    i, i, len, i, eq, r
                ));
                Val::C(r)
            }
        }
    }

    /// `swap`, `reverse` and `fill` of a sequence, in place.
    fn slice_update(&mut self, e: &Expr, f: In, args: &[CallArg]) -> Val {
        let la = self.loc_args(e);
        let CallArg::Mut(p, _) = &args[0] else { unreachable!() };
        let (lv, t) = lv!(self.lvalue(p));
        let (ptr, len) = self.seq_parts(&lv, t);
        let et = c_type(self.prog, self.elem_ty(t)).unwrap();
        let rest: Vec<String> = match args[1..].iter().map(|a| self.arg(a)).collect::<Option<Vec<_>>>() {
            Some(v) => v,
            None => return Val::Never,
        };
        let (pt, n) = (self.temp(), self.temp());
        self.line(&format!("{} *{} = {};", et, pt, ptr));
        self.line(&format!("const size_t {} = {};", n, len));
        match f {
            In::SliceSwap => {
                let (a, b, x) = (self.temp(), self.temp(), self.temp());
                self.line(&format!("const size_t {} = and_index({}, {}, {});", a, rest[0], n, la));
                self.line(&format!("const size_t {} = and_index({}, {}, {});", b, rest[1], n, la));
                self.line(&format!(
                    "const {} {} = {}[{}]; {}[{}] = {}[{}]; {}[{}] = {};",
                    et, x, pt, a, pt, a, pt, b, pt, b, x
                ));
            }
            In::SliceReverse => {
                let (i, x) = (self.temp(), self.temp());
                self.line(&format!(
                    "for (size_t {i} = 0; {i} < {n} / 2; {i}++) {{ const {et} {x} = {pt}[{i}]; {pt}[{i}] = {pt}[{n} - 1 - {i}]; {pt}[{n} - 1 - {i}] = {x}; }}"
                ));
            }
            _ => {
                let i = self.temp();
                self.line(&format!("for (size_t {i} = 0; {i} < {n}; {i}++) {pt}[{i}] = {};", rest[0]));
            }
        }
        Val::Unit
    }

    /// The type of an intrinsic's receiver (its first argument).
    fn recv_ty(&self, args: &[CallArg]) -> Ty {
        match args.first() {
            Some(CallArg::Borrow(v) | CallArg::Take(v)) => v.ty,
            Some(CallArg::Mut(p, _)) => self.prog.place_ty(self.func, p),
            Some(CallArg::MutView(v, _, _)) => v.ty,
            None => Ty::Unit,
        }
    }

    /// `checked_*` arithmetic: the operation's C helper writes the result
    /// and reports overflow; the value is an option ([types.int]).
    fn checked(&mut self, e: &Expr, recv_ty: Ty, name: &str, args: String) -> Val {
        let r = self.temp();
        self.line(&format!("{} {};", c_type(self.prog, recv_ty).unwrap(), r));
        let ok = self.temp();
        self.line(&format!("const bool {} = and_{}_{}({}, &{});", ok, name, int_sfx(recv_ty), args, r));
        let some = self.opt(e.ty, Some(&r));
        let none = self.opt(e.ty, None);
        self.bind(e.ty, &format!("{} ? {} : {}", ok, some, none))
    }

    /// The C type a raw pointer type points to.
    fn pointee(&self, t: Ty) -> Option<String> {
        match t {
            Ty::Ptr(r) => c_type(self.prog, self.prog.refs[r as usize].0),
            _ => None,
        }
    }

    /// Raw pointers and `std.mem` ([unsafe.ptr], [mem.manual]). None if `f` is not one of them.
    fn ptr_intrinsic(&mut self, e: &Expr, f: In, args: &[CallArg], vs: &[String]) -> Option<Val> {
        let recv_ty = self.recv_ty(args);
        let la = self.loc_args(e);
        let c = match f {
            In::PtrNull => format!("(({})NULL)", c_type(self.prog, e.ty).unwrap()),
            In::PtrIsNull => format!("({} == NULL)", vs[0]),
            In::PtrAdd | In::PtrOffset => format!("({} + {})", vs[0], vs[1]),
            In::PtrAddrOf => vs[0].clone(),
            In::PtrRead => {
                if c_type(self.prog, e.ty).is_none() {
                    return Some(Val::Unit);
                }
                format!("*{}", vs[0])
            }
            In::PtrWrite => {
                if self.pointee(recv_ty).is_some() {
                    self.line(&format!("*{} = {};", vs[0], vs[1]));
                }
                return Some(Val::Unit);
            }
            In::PtrCopy | In::PtrCopyNonoverlapping => {
                if let Some(ct) = self.pointee(recv_ty) {
                    let func = if f == In::PtrCopy { "memmove" } else { "memcpy" };
                    self.line(&format!("{}({}, {}, {} * sizeof({}));", func, vs[1], vs[0], vs[2], ct));
                }
                return Some(Val::Unit);
            }
            In::MemSwap => {
                if let Some(ct) = c_type(self.prog, recv_ty) {
                    let t = self.temp();
                    self.line(&format!(
                        "{{ {} {} = *{}; *{} = *{}; *{} = {}; }}",
                        ct, t, vs[0], vs[0], vs[1], vs[1], t
                    ));
                }
                return Some(Val::Unit);
            }
            In::MemReplace => {
                let Some(ct) = c_type(self.prog, recv_ty) else { return Some(Val::Unit) };
                let t = self.temp();
                self.line(&format!("{} {} = *{};", ct, t, vs[0]));
                self.line(&format!("*{} = {};", vs[0], vs[1]));
                return Some(Val::C(t));
            }
            In::MemAlloc | In::MemRealloc => {
                let ct = c_type(self.prog, e.ty).unwrap();
                let et = self.pointee(e.ty);
                let size = et.map(|t| format!("sizeof({})", t)).unwrap_or_else(|| "0".into());
                let (old, n) = if f == In::MemAlloc { ("NULL", &vs[0]) } else { (vs[0].as_str(), &vs[1]) };
                format!("({})and_mem_realloc({}, {}, {}, {})", ct, old, n, size, la)
            }
            In::MemFree => {
                self.line(&format!("and_free({});", vs[0]));
                return Some(Val::Unit);
            }
            In::MemForget => {
                if !vs[0].is_empty() {
                    self.line(&format!("(void){};", vs[0]));
                }
                return Some(Val::Unit);
            }
            _ => return None,
        };
        Some(self.bind(e.ty, &c))
    }

    /// 8086 real-mode instructions ([unsafe.x86], issue #96). None if `f` is
    /// not one of them. Each lowers to the target's instruction interface: on
    /// the DOS target these are OpenWatcom's `int86x`, `inp`/`outp`,
    /// `_dos_setvect`/`_dos_getvect` and `_disable`/`_enable`, declared by the
    /// kernel prelude. The register frame is an opaque pointer the caller
    /// passes, so the emitted call casts it to the target's register type.
    fn x86_intrinsic(&mut self, e: &Expr, f: In, args: &[CallArg], vs: &[String]) -> Option<Val> {
        let c = match f {
            In::X86Interrupt => {
                // Keep the live segment registers in the interrupt call. DOS
                // services such as AH=4Ah consume ES, which int86 does not
                // expose; int86x carries those registers explicitly. The
                // input and output register frames remain separate because a
                // shared frame is clobbered before the results are read.
                let out = self.temp();
                self.line(&format!("union REGS {};", out));
                self.line(&format!("{} = *({} *){};", out, "union REGS", vs[1]));
                let status = self.declare_temp(Ty::Int(IntTy::U8), "0");
                self.line(&format!("{} = and_x86_interrupt((int){}, (union REGS *){}, &{});", status, vs[0], vs[1], out));
                self.line(&format!("*({} *){} = {};", "union REGS", vs[1], out));
                return Some(self.bind(e.ty, &status));
            }
            In::X86Inb => format!("inp({})", vs[0]),
            In::X86Outb => {
                self.line(&format!("(void)outp({}, {});", vs[0], vs[1]));
                return Some(Val::Unit);
            }
            In::X86Inw => format!("inpw({})", vs[0]),
            In::X86Outw => {
                self.line(&format!("(void)outpw({}, {});", vs[0], vs[1]));
                return Some(Val::Unit);
            }
            In::X86SetVector => {
                // The handler is an `@interrupt` function: its name decays to
                // a pointer in C. The bare-metal kernel has no DOS, so we write
                // the IVT entry directly via `and_x86_set_vector` instead of
                // `_dos_setvect` (INT 21h AH=25h), which silently does nothing
                // without DOS. The handler offset and the kernel CS are stored
                // by the helper; the handler pointer is passed as a C argument.
                let handler = self.vector_handler(args, vs);
                self.line(&format!("and_x86_set_vector({}, (void (*)(void)){});", vs[0], handler));
                return Some(Val::Unit);
            }
            In::X86GetVector => format!("(void *)_dos_getvect({})", vs[0]),
            In::X86ReadVector => format!("and_x86_read_vector({})", vs[0]),
            In::X86Cli => {
                self.line("(void)_disable();");
                return Some(Val::Unit);
            }
            In::X86Sti => {
                self.line("(void)_enable();");
                return Some(Val::Unit);
            }
            In::X86SetDs => {
                // wcc's inline assembler takes a bare symbol or constant, not
                // a C cast expression, so the value is staged through a
                // temporary before it is loaded into the register.
                let tmp = self.declare_temp(Ty::Int(IntTy::U16), &vs[0]);
                self.line(&format!("_asm mov ax, {};", tmp));
                self.line("_asm mov ds, ax;");
                return Some(Val::Unit);
            }
            In::X86SetEs => {
                let tmp = self.declare_temp(Ty::Int(IntTy::U16), &vs[0]);
                self.line(&format!("and_x86_input_es = {};", tmp));
                self.line("and_x86_es_explicit = 1;");
                self.line(&format!("_asm mov ax, {};", tmp));
                self.line("_asm mov es, ax;");
                return Some(Val::Unit);
            }
            In::X86SetSsSp => {
                // SS:SP must be loaded together with interrupts disabled and
                // in the right order (SP before SS avoids a transient bad
                // stack); the caller is responsible for `cli`. Both values
                // are staged into file-scope statics (DS-relative, so they
                // survive the SS change) and loaded from there: reading a
                // stack local through [bp+...] after `mov ss, ax` would
                // read the NEW stack, not the caller's frame. The caller
                // must not touch stack locals after this intrinsic.
                self.line(&format!("and_x86_ss_tmp = {};", vs[0]));
                self.line(&format!("and_x86_sp_tmp = {};", vs[1]));
                self.line("_asm mov ax, and_x86_sp_tmp;");
                self.line("_asm mov sp, ax;");
                self.line("_asm mov ax, and_x86_ss_tmp;");
                self.line("_asm mov ss, ax;");
                return Some(Val::Unit);
            }
            In::X86GetSp => {
                // wcc's assembler cannot move SP into a C local directly, so
                // the value is staged through a file-scope static: the inline
                // write names a symbol, which wcc resolves, and the C code
                // then reads it back.
                self.line("_asm mov ax, sp;");
                self.line("_asm mov word ptr [and_sp_tmp], ax;");
                return Some(self.bind(e.ty, "and_sp_tmp"));
            }
            In::X86GetBp => {
                // Read BP the same way `get_sp` reads SP: stage through a
                // file-scope static. A loader reads [bp+2] for the near
                // return address before switching SS:SP.
                self.line("_asm mov ax, bp;");
                self.line("_asm mov word ptr [and_bp_tmp], ax;");
                return Some(self.bind(e.ty, "and_bp_tmp"));
            }
            In::X86GetDs => {
                // Read the data segment register the same way `get_sp` reads
                // SP: wcc's assembler cannot move a segment register into a C
                // local directly, so it is staged through a file-scope static.
                self.line("_asm mov ax, ds;");
                self.line("_asm mov word ptr [and_ds_tmp], ax;");
                return Some(self.bind(e.ty, "and_ds_tmp"));
            }
            In::X86GetEs => {
                self.line("_asm mov ax, es;");
                self.line("_asm mov word ptr [and_es_tmp], ax;");
                return Some(self.bind(e.ty, "and_es_tmp"));
            }
            In::X86GetSs => {
                // Read the stack segment register the same way `get_ds`
                // reads DS: stage through a file-scope static.
                self.line("_asm mov ax, ss;");
                self.line("_asm mov word ptr [and_ss_tmp], ax;");
                return Some(self.bind(e.ty, "and_ss_tmp"));
            }
            In::X86FarCall => {
                // wcc's assembler rejects `call far ptr <expr>` (E1156) but
                // accepts `call dword ptr [<array>]` over a far pointer staged
                // into a file-scope array. The prelude helper does the
                // staging; the arguments are passed through as C values.
                self.far_transfer("and_x86_far_call", vs);
                return Some(Val::Unit);
            }
            In::X86FarJump => {
                self.far_transfer("and_x86_far_jump", vs);
                return Some(Val::Unit);
            }
            In::X86PushWord => {
                // Push a word onto the current stack. The value is staged
                // into a file-scope static first: after a set_ss_sp the
                // caller's stack locals are unreachable through [bp+...]
                // (SS now names the new stack), so a stack temp would read
                // the wrong memory. Used by the COM loader to lay down the
                // 0 / PSP / 100h return frame before the far return.
                self.line(&format!("and_x86_push_tmp = {};", vs[0]));
                self.line("_asm mov ax, and_x86_push_tmp;");
                self.line("_asm push ax;");
                return Some(Val::Unit);
            }
            In::X86PopAxFarRet => {
                self.line("_asm pop ax;");
                self.line("_asm retf;");
                return Some(Val::Unit);
            }
            In::X86FarRet => {
                // Far return: pop IP:CS from the current stack. COMLOAD
                // pushes 0, PSP, 100h and far-returns into PSP:100h.
                self.line("_asm retf;");
                return Some(Val::Unit);
            }
            In::X86FarCopyFromSeg => {
                self.line(&format!("and_x86_far_copy_from_seg({}, {}, (uint8_t *){}, {});", vs[0], vs[1], vs[2], vs[3]));
                return Some(Val::Unit);
            }
            In::X86FarCopyToSeg => {
                self.line(&format!("and_x86_far_copy_to_seg({}, {}, (const uint8_t *){}, {});", vs[0], vs[1], vs[2], vs[3]));
                return Some(Val::Unit);
            }
            In::X86MemProbe => {
                self.line(&format!("and_probe_ok = and_x86_mem_probe({}, {});", vs[0], vs[1]));
                return Some(self.bind(e.ty, "and_probe_ok"));
            }
            _ => return None,
        };
        Some(self.bind(e.ty, &c))
    }

    /// A far control transfer (`far_call`/`far_jump`): each argument is staged
    /// through a temporary (wcc's assembler takes a bare symbol, not a C cast
    /// expression) and passed to the named prelude helper, which stages the
    /// segment and offset into the far-pointer array before the transfer.
    fn far_transfer(&mut self, helper: &str, vs: &[String]) {
        let seg = self.declare_temp(Ty::Int(IntTy::U16), &vs[0]);
        let off = self.declare_temp(Ty::Int(IntTy::U16), &vs[1]);
        self.line(&format!("{helper}({seg}, {off});"));
    }

    /// The C name of the handler `_dos_setvect` installs. An `@interrupt`
    /// function reference decays to its own mangled name, not through a
    /// C-ABI thunk, so the interrupt calling convention is preserved; the
    /// argument is skipped during value lowering (see `intrinsic`), so the
    /// name is read from the argument expression directly.
    fn vector_handler(&self, args: &[CallArg], vs: &[String]) -> String {
        match args.get(1) {
            Some(CallArg::Borrow(v) | CallArg::Take(v)) if matches!(v.kind, ExprKind::FnRef(_)) => {
                super::mangle(
                    self.prog,
                    &self.prog.fns[match v.kind {
                        ExprKind::FnRef(f) => f,
                        _ => unreachable!(),
                    }],
                )
            }
            _ => vs.get(1).cloned().unwrap_or_default(),
        }
    }

    /// Integer and float methods ([types.int]). None if `f` is not one of them.
    fn int_intrinsic(&mut self, e: &Expr, f: In, args: &[CallArg], vs: &[String]) -> Option<Val> {
        let recv_ty = self.recv_ty(args);
        let la = self.loc_args(e);
        let c = match f {
            In::IntAbs => format!("and_abs_{}({}, {})", int_sfx(recv_ty), vs[0], la),
            In::IntPow => format!("and_pow_{}({}, {}, {})", int_sfx(recv_ty), vs[0], vs[1], la),
            In::IntMin => format!("({} < {} ? {} : {})", vs[0], vs[1], vs[0], vs[1]),
            In::IntMax => format!("({} > {} ? {} : {})", vs[0], vs[1], vs[0], vs[1]),
            In::WrappingAdd => format!("and_wrapping_add_{}({}, {})", int_sfx(recv_ty), vs[0], vs[1]),
            In::WrappingSub => format!("and_wrapping_sub_{}({}, {})", int_sfx(recv_ty), vs[0], vs[1]),
            In::WrappingMul => format!("and_wrapping_mul_{}({}, {})", int_sfx(recv_ty), vs[0], vs[1]),
            In::WrappingNeg => format!("and_wrapping_neg_{}({})", int_sfx(recv_ty), vs[0]),
            In::WrappingShl => format!("and_wrapping_shl_{}({}, {})", int_sfx(recv_ty), vs[0], vs[1]),
            In::WrappingShr => format!("and_wrapping_shr_{}({}, {})", int_sfx(recv_ty), vs[0], vs[1]),
            In::CheckedAdd => {
                return Some(self.checked(e, recv_ty, "checked_add", format!("{}, {}", vs[0], vs[1])))
            }
            In::CheckedSub => {
                return Some(self.checked(e, recv_ty, "checked_sub", format!("{}, {}", vs[0], vs[1])))
            }
            In::CheckedMul => {
                return Some(self.checked(e, recv_ty, "checked_mul", format!("{}, {}", vs[0], vs[1])))
            }
            In::CheckedDiv => {
                return Some(self.checked(e, recv_ty, "checked_div", format!("{}, {}", vs[0], vs[1])))
            }
            In::CheckedRem => {
                return Some(self.checked(e, recv_ty, "checked_rem", format!("{}, {}", vs[0], vs[1])))
            }
            In::CheckedNeg => return Some(self.checked(e, recv_ty, "checked_neg", vs[0].clone())),
            In::CheckedShl => {
                return Some(self.checked(e, recv_ty, "checked_shl", format!("{}, {}", vs[0], vs[1])))
            }
            In::SaturatingAdd => format!("and_saturating_add_{}({}, {})", int_sfx(recv_ty), vs[0], vs[1]),
            In::SaturatingSub => format!("and_saturating_sub_{}({}, {})", int_sfx(recv_ty), vs[0], vs[1]),
            In::SaturatingMul => format!("and_saturating_mul_{}({}, {})", int_sfx(recv_ty), vs[0], vs[1]),
            In::CountOnes => format!("and_count_ones_{}({})", int_sfx(recv_ty), vs[0]),
            In::LeadingZeros => format!("and_leading_zeros_{}({})", int_sfx(recv_ty), vs[0]),
            In::TrailingZeros => format!("and_trailing_zeros_{}({})", int_sfx(recv_ty), vs[0]),
            In::IntToString | In::FloatToString => {
                let r = self.temp();
                self.line(&format!("and_string {} = and_string_new();", r));
                let out = format!("((and_out){{0, &{}}})", r);
                let w = match recv_ty {
                    Ty::Int(t) if t.signed() => format!("and_write_i64({}, (int64_t){});", out, vs[0]),
                    Ty::Int(_) => format!("and_write_u64({}, (uint64_t){});", out, vs[0]),
                    Ty::Float(FloatTy::F32) => format!("and_write_f32({}, {});", out, vs[0]),
                    _ => format!("and_write_f64({}, {});", out, vs[0]),
                };
                self.line(&w);
                return Some(Val::C(r));
            }
            In::Powi => format!("and_powi{}({}, {})", float_sfx(recv_ty), vs[0], vs[1]),
            In::Powf => format!("pow{}({}, {})", float_sfx(recv_ty), vs[0], vs[1]),
            _ => return None,
        };
        Some(self.bind(e.ty, &c))
    }

    /// `String` and `str` methods, and the formatter ([types.string]). None if `f` is not one of them.
    fn text_intrinsic(&mut self, e: &Expr, f: In, vs: &[String]) -> Option<Val> {
        let la = self.loc_args(e);
        let c = match f {
            In::StringNew => "and_string_new()".to_string(),
            In::StringFrom => format!("and_string_from({})", vs[0]),
            In::StringWithCapacity => format!("and_string_with_capacity({})", vs[0]),
            In::StringPush => format!("and_string_push({}, {})", vs[0], vs[1]),
            In::StringPushStr => format!("and_string_push_str({}, {})", vs[0], vs[1]),
            In::StringAsStr => format!("and_string_as_str({})", vs[0]),
            In::StringClear => format!("({})->len = 0", vs[0]),
            In::StringTruncate => format!("and_string_truncate({}, {}, {})", vs[0], vs[1], la),
            In::StringPop => {
                let c = self.temp();
                self.line(&format!("const uint32_t {} = and_string_pop({});", c, vs[0]));
                let some = self.opt(e.ty, Some(&c));
                let none = self.opt(e.ty, None);
                format!("{} == 0x110000U ? {} : {}", c, none, some)
            }
            In::StringClone => format!("and_string_clone({})", vs[0]),
            In::FormatterWriteStr => {
                self.line(&format!("and_write_str(*{}, {});", vs[0], vs[1]));
                let Ty::Enum(r) = e.ty else { unreachable!() };
                let def = &self.prog.enums[r as usize];
                format!(
                    "({}){{ .tag = {} }}",
                    c_type(self.prog, e.ty).unwrap(),
                    c_int_literal(def.variants[0].tag, def.tag_ty)
                )
            }
            In::StartsWith => format!("and_str_starts_with({}, {})", vs[0], vs[1]),
            In::EndsWith => format!("and_str_ends_with({}, {})", vs[0], vs[1]),
            In::Contains => format!("and_str_contains({}, {})", vs[0], vs[1]),
            In::Find => {
                let r = self.temp();
                self.line(&format!("const size_t {} = and_str_find({}, {});", r, vs[0], vs[1]));
                let some = self.opt(e.ty, Some(&r));
                let none = self.opt(e.ty, None);
                format!("{} == SIZE_MAX ? {} : {}", r, none, some)
            }
            In::Trim => format!("and_str_trim({})", vs[0]),
            In::TrimStart => format!("and_str_trim_start({})", vs[0]),
            In::TrimEnd => format!("and_str_trim_end({})", vs[0]),
            In::StripPrefix => {
                let (r, ok) = (self.temp(), self.temp());
                self.line(&format!("and_str {} = {{ NULL, 0 }};", r));
                self.line(&format!(
                    "const bool {} = and_str_strip_prefix({}, {}, &{});",
                    ok, vs[0], vs[1], r
                ));
                let some = self.opt(e.ty, Some(&r));
                let none = self.opt(e.ty, None);
                format!("{} ? {} : {}", ok, some, none)
            }
            In::ToString => format!("and_string_from({})", vs[0]),
            In::ToUpper => format!("and_str_map_case({}, true)", vs[0]),
            In::ToLower => format!("and_str_map_case({}, false)", vs[0]),
            In::EqIgnoreAsciiCase => format!("and_str_eq_ignore_ascii_case({}, {})", vs[0], vs[1]),
            _ => return None,
        };
        Some(self.bind(e.ty, &c))
    }

    /// `char` methods ([types.char]). None if `f` is not one of them.
    fn char_intrinsic(&mut self, e: &Expr, f: In, vs: &[String]) -> Option<Val> {
        let la = self.loc_args(e);
        let c = match f {
            In::IsAlphabetic => format!("and_char_is_alphabetic({})", vs[0]),
            In::IsNumeric => format!("and_char_is_numeric({})", vs[0]),
            In::IsAlphanumeric => format!("and_char_is_alphanumeric({})", vs[0]),
            In::IsWhitespace => format!("and_char_is_whitespace({})", vs[0]),
            In::IsAscii => format!("({} < 0x80U)", vs[0]),
            In::IsAsciiDigit => format!("({} - 0x30U < 10U)", vs[0]),
            In::IsAsciiAlphabetic => format!("(({} | 0x20U) - 0x61U < 26U)", vs[0]),
            In::ToDigit => {
                let r = self.temp();
                self.line(&format!(
                    "const uint32_t {} = and_char_to_digit({}, {}, {});",
                    r, vs[0], vs[1], la
                ));
                let some = self.opt(e.ty, Some(&r));
                let none = self.opt(e.ty, None);
                format!("{} == UINT32_MAX ? {} : {}", r, none, some)
            }
            In::ToAsciiLowercase => format!("and_char_to_ascii_lowercase({})", vs[0]),
            In::ToAsciiUppercase => format!("and_char_to_ascii_uppercase({})", vs[0]),
            In::LenUtf8 => format!("and_char_len_utf8({})", vs[0]),
            In::CharFromU32 => {
                let r = self.temp();
                self.line(&format!("const uint32_t {} = and_char_from_u32({});", r, vs[0]));
                let some = self.opt(e.ty, Some(&r));
                let none = self.opt(e.ty, None);
                format!("{} == 0x110000U ? {} : {}", r, none, some)
            }
            _ => return None,
        };
        Some(self.bind(e.ty, &c))
    }

    /// `Box.new` and `Box.into_inner` ([mem.box]). None if `f` is not one of them.
    fn boxed_intrinsic(&mut self, e: &Expr, f: In, vs: &[String]) -> Option<Val> {
        match f {
            In::BoxNew => {
                let inner = match e.ty {
                    Ty::Boxed(b) => self.prog.boxes[b as usize],
                    _ => unreachable!(),
                };
                let bt = c_type(self.prog, e.ty).unwrap();
                let t = self.temp();
                match c_type(self.prog, inner) {
                    Some(ict) => {
                        self.line(&format!("{} {} = ({})and_alloc(sizeof({}));", bt, t, bt, ict));
                        self.line(&format!("*{} = {};", t, vs[0]));
                    }
                    None => self.line(&format!("{} {} = ({})and_alloc(1);", bt, t, bt)),
                }
                Some(Val::C(t))
            }
            In::BoxIntoInner => {
                let Some(ct) = c_type(self.prog, e.ty) else {
                    self.line(&format!("and_free({});", vs[0]));
                    return Some(Val::Unit);
                };
                let t = self.temp();
                self.line(&format!("{} {} = *{};", ct, t, vs[0]));
                self.line(&format!("and_free({});", vs[0]));
                Some(Val::C(t))
            }
            _ => None,
        }
    }

    /// `for` over the elements of an array or slice, or the pieces of a
    /// string: a C `for (;;)` whose head steps the source and binds the
    /// variable ([expr.loop]).
    pub(super) fn for_each(
        &mut self,
        id: usize,
        index: Option<LocalId>,
        var: LocalId,
        src: &IterSrc,
        body: &Block,
    ) -> Val {
        // The source, evaluated once before the loop.
        enum S {
            Seq(String, String, String),
            Str(String, Option<String>),
        }
        let s = match src {
            IterSrc::Elems(p, ..) => {
                let (lv, t) = lv!(self.lvalue(p));
                let (ptr, len) = self.seq_parts(&lv, t);
                let et = c_type(self.prog, self.func.locals[var].ty);
                match et {
                    Some(et) => S::Seq(ptr, len, et),
                    None => S::Seq(ptr, len, "char".into()),
                }
            }
            IterSrc::Split(x, sep) => {
                let v = v!(self.expr(x));
                let s = v!(self.expr(sep));
                S::Str(v, Some(s))
            }
            IterSrc::Chars(x) | IterSrc::Bytes(x) | IterSrc::CharIndices(x) | IterSrc::Lines(x) => {
                S::Str(v!(self.expr(x)), None)
            }
        };
        let l = self.enter_loop(id);
        let pos = self.temp();
        let count = self.temp();
        self.line("{");
        self.indent += 1;
        let mut head = match &s {
            S::Seq(ptr, len, et) => self.seq_head(ptr, len, et, &pos, var, l),
            S::Str(v, Some(sep)) => self.split_head(v, sep, &pos, var, l),
            S::Str(v, None) => self.piece_head(src, v, &pos, var, index, l),
        };
        let enumerate = index.is_some() && !matches!(src, IterSrc::CharIndices(_));
        if enumerate {
            self.line(&format!("size_t {} = 0;", count));
            head.push(format!("const size_t {} = {};", self.local_name(index.unwrap()), count));
        }
        self.line("for (;;) {");
        self.indent += 1;
        for h in head {
            self.line(&h);
        }
        self.indent -= 1;
        self.branch(body, None);
        self.indent += 1;
        self.line(&format!("cont{}: ;", l));
        if matches!(s, S::Seq(..)) {
            self.line(&format!("{}++;", pos));
        }
        if enumerate {
            self.line(&format!("{}++;", count));
        }
        self.indent -= 1;
        self.line("}");
        self.indent -= 1;
        self.line("}");
        self.line(&format!("brk{}: ;", l));
        self.frames.pop();
        Val::Unit
    }

    /// Declares a pointer to the elements and their count; the head
    /// stops at the end and points the variable at the element.
    fn seq_head(&mut self, ptr: &str, len: &str, et: &str, pos: &str, var: LocalId, l: usize) -> Vec<String> {
        let (b, n) = (self.temp(), self.temp());
        self.line(&format!("{} *{} = ({} *){};", et, b, et, ptr));
        self.line(&format!("const size_t {} = {};", n, len));
        self.line(&format!("size_t {} = 0;", pos));
        let mut head = vec![format!("if ({} >= {}) goto brk{};", pos, n, l)];
        if c_type(self.prog, self.func.locals[var].ty).is_some() {
            head.push(format!("{} *{} = &{}[{}];", et, self.local_name(var), b, pos));
        }
        head
    }

    /// `s.split(sep)`: the head finds the next piece or stops.
    fn split_head(&mut self, v: &str, sep: &str, pos: &str, var: LocalId, l: usize) -> Vec<String> {
        let (st, sp) = (self.temp(), self.temp());
        self.line(&format!("const and_str {} = {};", st, v));
        self.line(&format!("const and_str {} = {};", sp, sep));
        self.line(&format!("size_t {} = 0;", pos));
        let var_name = self.local_name(var);
        vec![
            format!("and_str {};", var_name),
            format!("if (!and_str_next_split({}, {}, &{}, &{})) goto brk{};", st, sp, pos, var_name, l),
        ]
    }

    /// `chars()`, `char_indices()`, `bytes()` and `lines()`: the head
    /// decodes the next character, byte or line, or stops.
    fn piece_head(
        &mut self,
        src: &IterSrc,
        v: &str,
        pos: &str,
        var: LocalId,
        index: Option<LocalId>,
        l: usize,
    ) -> Vec<String> {
        let st = self.temp();
        self.line(&format!("const and_str {} = {};", st, v));
        self.line(&format!("size_t {} = 0;", pos));
        let var_name = self.local_name(var);
        let mut head = Vec::new();
        match src {
            IterSrc::Chars(_) | IterSrc::CharIndices(_) => {
                head.push(format!("if ({} >= {}.len) goto brk{};", pos, st, l));
                if let (IterSrc::CharIndices(_), Some(i)) = (src, index) {
                    head.push(format!("const size_t {} = {};", self.local_name(i), pos));
                }
                head.push(format!("const uint32_t {} = and_utf8_next({}.ptr, &{});", var_name, st, pos));
            }
            IterSrc::Bytes(_) => {
                head.push(format!("if ({} >= {}.len) goto brk{};", pos, st, l));
                head.push(format!("const uint8_t {} = {}.ptr[{}++];", var_name, st, pos));
            }
            _ => {
                head.push(format!("and_str {};", var_name));
                head.push(format!("if (!and_str_next_line({}, &{}, &{})) goto brk{};", st, pos, var_name, l));
            }
        }
        head
    }
}

/// The C suffix of an integer type's runtime helpers (`i32`, `u8`, ...).
fn int_sfx(t: Ty) -> &'static str {
    int_ty(t).name()
}

/// The C math suffix of a float type: `f` for `f32`.
fn float_sfx(t: Ty) -> &'static str {
    if t == Ty::Float(FloatTy::F32) {
        "f"
    } else {
        ""
    }
}
