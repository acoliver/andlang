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
        let may_fail = self.pat_code(pat, val, ty, &fail);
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

    #[allow(clippy::too_many_lines)] // size debt: split this function
    pub(super) fn intrinsic(&mut self, e: &Expr, f: In, args: &[CallArg]) -> Val {
        if f == In::AsPtr {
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
            return self.bind(e.ty, &format!("(({}){})", ct, ptr));
        }
        let la = self.loc_args(e);
        // Sequence receivers are viewed in place.
        if matches!(f, In::SliceLen | In::SliceIsEmpty | In::SliceContains) {
            let CallArg::Borrow(recv) = &args[0] else { unreachable!() };
            let Some((ptr, len)) = self.seq_view(recv) else { return Val::Never };
            return match f {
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
            };
        }
        if matches!(f, In::SliceSwap | In::SliceReverse | In::SliceFill) {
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
            return Val::Unit;
        }
        let mut vs = Vec::new();
        for a in args {
            match self.arg(a) {
                Some(v) => vs.push(v),
                None => return Val::Never,
            }
        }
        let recv_ty = match args.first() {
            Some(CallArg::Borrow(v) | CallArg::Take(v)) => v.ty,
            Some(CallArg::Mut(p, _)) => self.prog.place_ty(self.func, p),
            Some(CallArg::MutView(v, _, _)) => v.ty,
            None => Ty::Unit,
        };
        let sfx = |t: Ty| int_ty(t).name();
        let fsfx = |t: Ty| if t == Ty::Float(FloatTy::F32) { "f" } else { "" };
        if matches!(f, In::IsAlphabetic | In::IsNumeric | In::IsAlphanumeric | In::ToUpper | In::ToLower) {
            self.glue.borrow_mut().unicode = true;
        }
        let checked = |me: &mut Self, name: &str, args: String| -> Val {
            let r = me.temp();
            me.line(&format!("{} {};", c_type(me.prog, recv_ty).unwrap(), r));
            let ok = me.temp();
            me.line(&format!("const bool {} = and_{}_{}({}, &{});", ok, name, sfx(recv_ty), args, r));
            let some = me.opt(e.ty, Some(&r));
            let none = me.opt(e.ty, None);
            me.bind(e.ty, &format!("{} ? {} : {}", ok, some, none))
        };
        let pointee = |me: &Self, t: Ty| match t {
            Ty::Ptr(r) => c_type(me.prog, me.prog.refs[r as usize].0),
            _ => None,
        };
        let c = match f {
            In::PtrNull => format!("(({})NULL)", c_type(self.prog, e.ty).unwrap()),
            In::PtrIsNull => format!("({} == NULL)", vs[0]),
            In::PtrAdd | In::PtrOffset => format!("({} + {})", vs[0], vs[1]),
            In::PtrAddrOf => vs[0].clone(),
            In::PtrRead => {
                if c_type(self.prog, e.ty).is_none() {
                    return Val::Unit;
                }
                format!("*{}", vs[0])
            }
            In::PtrWrite => {
                if pointee(self, recv_ty).is_some() {
                    self.line(&format!("*{} = {};", vs[0], vs[1]));
                }
                return Val::Unit;
            }
            In::PtrCopy | In::PtrCopyNonoverlapping => {
                if let Some(ct) = pointee(self, recv_ty) {
                    let func = if f == In::PtrCopy { "memmove" } else { "memcpy" };
                    self.line(&format!("{}({}, {}, {} * sizeof({}));", func, vs[1], vs[0], vs[2], ct));
                }
                return Val::Unit;
            }
            In::MemSwap => {
                if let Some(ct) = c_type(self.prog, recv_ty) {
                    let t = self.temp();
                    self.line(&format!(
                        "{{ {} {} = *{}; *{} = *{}; *{} = {}; }}",
                        ct, t, vs[0], vs[0], vs[1], vs[1], t
                    ));
                }
                return Val::Unit;
            }
            In::MemReplace => {
                let Some(ct) = c_type(self.prog, recv_ty) else { return Val::Unit };
                let t = self.temp();
                self.line(&format!("{} {} = *{};", ct, t, vs[0]));
                self.line(&format!("*{} = {};", vs[0], vs[1]));
                return Val::C(t);
            }
            In::MemAlloc | In::MemRealloc => {
                let ct = c_type(self.prog, e.ty).unwrap();
                let et = pointee(self, e.ty);
                let size = et.map(|t| format!("sizeof({})", t)).unwrap_or_else(|| "0".into());
                let (old, n) = if f == In::MemAlloc { ("NULL", &vs[0]) } else { (vs[0].as_str(), &vs[1]) };
                format!("({})and_mem_realloc({}, {}, {}, {})", ct, old, n, size, la)
            }
            In::MemFree => {
                self.line(&format!("and_free({});", vs[0]));
                return Val::Unit;
            }
            In::MemForget => {
                if !vs[0].is_empty() {
                    self.line(&format!("(void){};", vs[0]));
                }
                return Val::Unit;
            }
            In::AsPtr => unreachable!("handled above"),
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
            In::IntAbs => format!("and_abs_{}({}, {})", sfx(recv_ty), vs[0], la),
            In::IntPow => format!("and_pow_{}({}, {}, {})", sfx(recv_ty), vs[0], vs[1], la),
            In::IntMin => format!("({} < {} ? {} : {})", vs[0], vs[1], vs[0], vs[1]),
            In::IntMax => format!("({} > {} ? {} : {})", vs[0], vs[1], vs[0], vs[1]),
            In::WrappingAdd => format!("and_wrapping_add_{}({}, {})", sfx(recv_ty), vs[0], vs[1]),
            In::WrappingSub => format!("and_wrapping_sub_{}({}, {})", sfx(recv_ty), vs[0], vs[1]),
            In::WrappingMul => format!("and_wrapping_mul_{}({}, {})", sfx(recv_ty), vs[0], vs[1]),
            In::WrappingNeg => format!("and_wrapping_neg_{}({})", sfx(recv_ty), vs[0]),
            In::WrappingShl => format!("and_wrapping_shl_{}({}, {})", sfx(recv_ty), vs[0], vs[1]),
            In::WrappingShr => format!("and_wrapping_shr_{}({}, {})", sfx(recv_ty), vs[0], vs[1]),
            In::CheckedAdd => return checked(self, "checked_add", format!("{}, {}", vs[0], vs[1])),
            In::CheckedSub => return checked(self, "checked_sub", format!("{}, {}", vs[0], vs[1])),
            In::CheckedMul => return checked(self, "checked_mul", format!("{}, {}", vs[0], vs[1])),
            In::CheckedDiv => return checked(self, "checked_div", format!("{}, {}", vs[0], vs[1])),
            In::CheckedRem => return checked(self, "checked_rem", format!("{}, {}", vs[0], vs[1])),
            In::CheckedNeg => return checked(self, "checked_neg", vs[0].clone()),
            In::CheckedShl => return checked(self, "checked_shl", format!("{}, {}", vs[0], vs[1])),
            In::SaturatingAdd => format!("and_saturating_add_{}({}, {})", sfx(recv_ty), vs[0], vs[1]),
            In::SaturatingSub => format!("and_saturating_sub_{}({}, {})", sfx(recv_ty), vs[0], vs[1]),
            In::SaturatingMul => format!("and_saturating_mul_{}({}, {})", sfx(recv_ty), vs[0], vs[1]),
            In::CountOnes => format!("and_count_ones_{}({})", sfx(recv_ty), vs[0]),
            In::LeadingZeros => format!("and_leading_zeros_{}({})", sfx(recv_ty), vs[0]),
            In::TrailingZeros => format!("and_trailing_zeros_{}({})", sfx(recv_ty), vs[0]),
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
                return Val::C(r);
            }
            In::Powi => format!("and_powi{}({}, {})", fsfx(recv_ty), vs[0], vs[1]),
            In::Powf => format!("pow{}({}, {})", fsfx(recv_ty), vs[0], vs[1]),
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
                return Val::C(t);
            }
            In::BoxIntoInner => {
                let Some(ct) = c_type(self.prog, e.ty) else {
                    self.line(&format!("and_free({});", vs[0]));
                    return Val::Unit;
                };
                let t = self.temp();
                self.line(&format!("{} {} = *{};", ct, t, vs[0]));
                self.line(&format!("and_free({});", vs[0]));
                return Val::C(t);
            }
            In::SliceLen
            | In::SliceIsEmpty
            | In::SliceContains
            | In::SliceSwap
            | In::SliceReverse
            | In::SliceFill => {
                unreachable!("handled above")
            }
        };
        self.bind(e.ty, &c)
    }

    #[allow(clippy::excessive_nesting, clippy::too_many_lines)] // size debt: split this function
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
            IterSrc::Elems(p, _) => {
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
        let var_name = self.local_name(var);
        let var_ct = c_type(self.prog, self.func.locals[var].ty);
        let mut head = Vec::new();
        match &s {
            S::Seq(ptr, len, et) => {
                let (b, n) = (self.temp(), self.temp());
                self.line(&format!("{} *{} = ({} *){};", et, b, et, ptr));
                self.line(&format!("const size_t {} = {};", n, len));
                self.line(&format!("size_t {} = 0;", pos));
                head.push(format!("if ({} >= {}) goto brk{};", pos, n, l));
                if var_ct.is_some() {
                    head.push(format!("{} *{} = &{}[{}];", et, var_name, b, pos));
                }
            }
            S::Str(v, sep) => {
                let st = self.temp();
                self.line(&format!("const and_str {} = {};", st, v));
                if let Some(sep) = sep {
                    let sp = self.temp();
                    self.line(&format!("const and_str {} = {};", sp, sep));
                    self.line(&format!("size_t {} = 0;", pos));
                    head.push(format!("and_str {};", var_name));
                    head.push(format!(
                        "if (!and_str_next_split({}, {}, &{}, &{})) goto brk{};",
                        st, sp, pos, var_name, l
                    ));
                } else {
                    self.line(&format!("size_t {} = 0;", pos));
                    match src {
                        IterSrc::Chars(_) | IterSrc::CharIndices(_) => {
                            head.push(format!("if ({} >= {}.len) goto brk{};", pos, st, l));
                            if let (IterSrc::CharIndices(_), Some(i)) = (src, index) {
                                head.push(format!("const size_t {} = {};", self.local_name(i), pos));
                            }
                            head.push(format!(
                                "const uint32_t {} = and_utf8_next({}.ptr, &{});",
                                var_name, st, pos
                            ));
                        }
                        IterSrc::Bytes(_) => {
                            head.push(format!("if ({} >= {}.len) goto brk{};", pos, st, l));
                            head.push(format!("const uint8_t {} = {}.ptr[{}++];", var_name, st, pos));
                        }
                        _ => {
                            head.push(format!("and_str {};", var_name));
                            head.push(format!(
                                "if (!and_str_next_line({}, &{}, &{})) goto brk{};",
                                st, pos, var_name, l
                            ));
                        }
                    }
                }
            }
        }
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
}
