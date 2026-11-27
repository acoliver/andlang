//! C11 code generation. The output is one self-contained translation unit:
//! the runtime header inlined, then the program.
//!
//! Every operation's result, and every read of a local, is stored in a
//! fresh C local in source order, so the generated code follows
//! [expr.order] exactly (C leaves the order of operand evaluation
//! unspecified). The C compiler removes the temporaries.
//!
//! Control flow: loops are `for (;;)` with `goto` to per-loop labels for
//! `break` and `continue`, which handles labeled jumps and `break value`
//! uniformly.
//!
//! Output is deterministic: no timestamps, no absolute paths, and source
//! order everywhere.

use crate::consteval::Value;
use crate::ir::{
    place_of, BinOp, Block, CallArg, Conversion, Expr, ExprKind, FloatFn, FloatTy, FmtPart, Function, IntTy,
    LocalId, LocalKind, ParamMode, Place, Program, Root, Stmt, Ty, UnOp,
};
use std::collections::HashMap;
use std::fmt::Write as _;

pub const RUNTIME_H: &str = include_str!("../runtime/andlang_rt.h");

/// Turns an arbitrary name into a C identifier fragment.
pub fn sanitize(name: &str) -> String {
    let s: String = name.chars().map(|c| if c.is_ascii_alphanumeric() { c } else { '_' }).collect();
    if s.is_empty() {
        "_".into()
    } else {
        s
    }
}

/// Free functions are `and_<pkg>_<module>_<name>`. Methods (`Type.m`) are
/// `and_<pkg>_<module>_<len><Type>_<m>`: the length prefix starts with a
/// digit, which no free function name does, so the two never collide.
fn mangle(p: &Program, name: &str) -> String {
    let local = match name.split_once('.') {
        Some((ty, m)) => format!("{}{}_{}", ty.len(), sanitize(ty), sanitize(m)),
        None => sanitize(name),
    };
    format!("and_{}_{}_{}", sanitize(&p.package), sanitize(&p.module), local)
}

fn struct_c_name(p: &Program, s: u32) -> String {
    let name = &p.structs[s as usize].name;
    format!("and_{}_{}_T{}{}", sanitize(&p.package), sanitize(&p.module), name.len(), sanitize(name))
}

fn static_c_name(p: &Program, i: usize) -> String {
    format!("and_{}_{}_S_{}", sanitize(&p.package), sanitize(&p.module), sanitize(&p.statics[i].name))
}

/// The C member name of field `i` of a struct or tuple type. The index
/// prefix keeps C keywords (`int`, `double`) usable as field names.
fn field_c_name(p: &Program, t: Ty, i: u32) -> String {
    match t {
        Ty::Struct(s) if !p.structs[s as usize].tuple => {
            format!("f{}_{}", i, sanitize(&p.structs[s as usize].fields[i as usize].name))
        }
        _ => format!("f{}", i),
    }
}

/// A C string literal for arbitrary bytes. Non-printable bytes use octal
/// escapes (always three digits, so a following digit is never absorbed).
fn c_string(bytes: &[u8]) -> String {
    let mut s = String::from("\"");
    for &b in bytes {
        match b {
            b'"' => s.push_str("\\\""),
            b'\\' => s.push_str("\\\\"),
            b'?' => s.push_str("\\?"), // avoid trigraphs
            0x20..=0x7e => s.push(b as char),
            _ => {
                let _ = write!(s, "\\{:03o}", b);
            }
        }
    }
    s.push('"');
    s
}

fn c_int_type(t: IntTy) -> &'static str {
    match t {
        IntTy::I8 => "int8_t",
        IntTy::I16 => "int16_t",
        IntTy::I32 => "int32_t",
        IntTy::I64 => "int64_t",
        IntTy::Isize => "ptrdiff_t",
        IntTy::U8 => "uint8_t",
        IntTy::U16 => "uint16_t",
        IntTy::U32 => "uint32_t",
        IntTy::U64 => "uint64_t",
        IntTy::Usize => "size_t",
    }
}

fn c_float_type(t: FloatTy) -> &'static str {
    match t {
        FloatTy::F32 => "float",
        FloatTy::F64 => "double",
    }
}

/// C type of a value, or None for types with no runtime representation.
fn c_type(p: &Program, t: Ty) -> Option<String> {
    match t {
        Ty::Int(i) => Some(c_int_type(i).into()),
        Ty::Float(f) => Some(c_float_type(f).into()),
        Ty::Bool => Some("bool".into()),
        Ty::Str => Some("and_str".into()),
        Ty::Struct(s) => Some(struct_c_name(p, s)),
        Ty::Tuple(t) => Some(format!("and_{}_{}_tuple{}", sanitize(&p.package), sanitize(&p.module), t)),
        Ty::Unit | Ty::Never => None,
        Ty::Infer(_) | Ty::Error => unreachable!("unresolved type reached the C emitter"),
    }
}

/// Whether a type contains no inference variables or errors (entries of
/// the tuple table created during inference may not).
fn is_concrete(p: &Program, t: Ty) -> bool {
    match t {
        Ty::Infer(_) | Ty::Error => false,
        Ty::Tuple(id) => p.tuples[id as usize].iter().all(|&e| is_concrete(p, e)),
        _ => true,
    }
}

/// A C constant initializer for a compile-time value (statics).
fn c_init(p: &Program, t: Ty, v: &Value, strings: &HashMap<String, usize>) -> Option<String> {
    Some(match (t, v) {
        (Ty::Int(i), Value::Int(x)) => c_int_literal(*x, i),
        (Ty::Float(f), Value::Float(x)) => c_float_literal(*x, f),
        (Ty::Bool, Value::Bool(b)) => b.to_string(),
        (Ty::Str, Value::Str(s)) => {
            let _ = strings;
            format!("{{ (const uint8_t *){}, {} }}", c_string(s.as_bytes()), s.len())
        }
        (Ty::Unit | Ty::Never, _) => return None,
        (Ty::Struct(_) | Ty::Tuple(_), Value::Agg(vals)) => {
            let parts: Vec<String> = vals
                .iter()
                .enumerate()
                .filter_map(|(i, x)| c_init(p, p.field_ty(t, i as u32), x, strings))
                .collect();
            if parts.is_empty() {
                "{ 0 }".to_string()
            } else {
                format!("{{ {} }}", parts.join(", "))
            }
        }
        (t, v) => unreachable!("constant {:?} of type {:?}", v, t),
    })
}

fn int_ty(t: Ty) -> IntTy {
    match t {
        Ty::Int(i) => i,
        other => unreachable!("expected an integer type, found {:?}", other),
    }
}

/// A C expression for an integer constant of type `t`.
fn c_int_literal(v: i128, t: IntTy) -> String {
    let ty = c_int_type(t);
    if v >= 0 {
        format!("(({}){}ULL)", ty, v)
    } else if v > i64::MIN as i128 {
        format!("(({}){}LL)", ty, v)
    } else {
        // `-9223372036854775808` is not a valid C literal (the literal is
        // parsed before the minus); build it from a representable value.
        format!("(({})(-{}LL - 1))", ty, (-v) - 1)
    }
}

/// A C expression for a float constant. Rust's `{:e}` prints the shortest
/// decimal that round-trips, and C compilers convert decimal literals with
/// correct rounding, so the C value is bit-identical.
fn c_float_literal(v: f64, t: FloatTy) -> String {
    let suffix = if t == FloatTy::F32 { "f" } else { "" };
    if v.is_nan() {
        format!("(({})NAN)", c_float_type(t))
    } else if v.is_infinite() {
        let inf = if t == FloatTy::F32 { "HUGE_VALF" } else { "HUGE_VAL" };
        if v < 0.0 {
            format!("(-{})", inf)
        } else {
            inf.to_string()
        }
    } else {
        let digits = if t == FloatTy::F32 { format!("{:e}", v as f32) } else { format!("{:e}", v) };
        // `-0e0` parses as -(0e0) = -0.0, which is what we want.
        format!("({}{})", digits, suffix)
    }
}

/// The result of emitting an expression.
enum Val {
    /// A C expression (a temporary, local or constant) holding the value.
    C(String),
    /// A value of type `()`: nothing to hold.
    Unit,
    /// Evaluation diverged (panic, exit, jump); code after this is
    /// unreachable.
    Never,
}

/// Propagates divergence: `v!(expr)` yields the C expression or returns
/// `Val::Never` from the enclosing function.
macro_rules! v {
    ($e:expr) => {
        match $e {
            Val::C(s) => s,
            Val::Unit => String::new(),
            Val::Never => return Val::Never,
        }
    };
}

struct FnEmitter<'a> {
    prog: &'a Program,
    func: &'a Function,
    strings: &'a HashMap<String, usize>,
    out: String,
    indent: usize,
    tmp: usize,
    /// Result temporary of each `loop` whose `break` carries a value.
    loop_result: Vec<Option<String>>,
}

impl<'a> FnEmitter<'a> {
    fn line(&mut self, s: &str) {
        for _ in 0..self.indent {
            self.out.push_str("    ");
        }
        self.out.push_str(s);
        self.out.push('\n');
    }

    fn temp(&mut self) -> String {
        self.tmp += 1;
        format!("t{}", self.tmp)
    }

    /// Declares a temporary initialized with `init` and returns its name.
    fn bind(&mut self, ty: Ty, init: &str) -> Val {
        match c_type(self.prog, ty) {
            Some(ct) => {
                let t = self.temp();
                self.line(&format!("const {} {} = {};", ct, t, init));
                Val::C(t)
            }
            None => {
                if !init.is_empty() {
                    self.line(&format!("{};", init));
                }
                if ty == Ty::Never {
                    Val::Never
                } else {
                    Val::Unit
                }
            }
        }
    }

    fn local_name(&self, id: LocalId) -> String {
        format!("l{}_{}", id, sanitize(&self.func.locals[id].name))
    }

    fn is_ref_param(&self, id: LocalId) -> bool {
        self.func.locals[id].kind == LocalKind::Param(ParamMode::Mut)
    }

    /// The C lvalue of a local (`mut` parameters are pointers).
    fn place(&self, id: LocalId) -> String {
        if self.is_ref_param(id) {
            format!("(*{})", self.local_name(id))
        } else {
            self.local_name(id)
        }
    }

    /// The C lvalue of a place, and its type.
    fn lvalue(&self, p: &Place) -> (String, Ty) {
        let (mut s, mut t) = match p.root {
            Root::Local(id) => (self.place(id), self.func.locals[id].ty),
            Root::Static(i) => (static_c_name(self.prog, i), self.prog.statics[i].ty),
        };
        for &i in &p.path {
            s = format!("{}.{}", s, field_c_name(self.prog, t, i));
            t = self.prog.field_ty(t, i);
        }
        (s, t)
    }

    /// A pointer to a place, for a `mut` argument.
    fn pointer(&self, p: &Place) -> String {
        match (p.root, p.path.is_empty()) {
            (Root::Local(id), true) if self.is_ref_param(id) => self.local_name(id),
            _ => format!("&{}", self.lvalue(p).0),
        }
    }

    fn loc_args(&self, e: &Expr) -> String {
        format!("AND_FILE, {}, {}", e.loc.line, e.loc.col)
    }

    fn str_const(&self, s: &str) -> String {
        format!("and_str_{}", self.strings[s])
    }

    fn block(&mut self, b: &Block) -> Val {
        for s in &b.stmts {
            if let Val::Never = self.stmt(s) {
                return Val::Never;
            }
        }
        match &b.tail {
            Some(t) => self.expr(t),
            None => Val::Unit,
        }
    }

    fn stmt(&mut self, s: &Stmt) -> Val {
        match s {
            Stmt::Expr(e) => match self.expr(e) {
                Val::Never => Val::Never,
                _ => Val::Unit,
            },
            Stmt::Let(id, init) => {
                let ty = self.func.locals[*id].ty;
                let name = self.local_name(*id);
                let value = match init {
                    Some(e) => Some(v!(self.expr(e))),
                    None => None,
                };
                if let Some(ct) = c_type(self.prog, ty) {
                    match value {
                        Some(v) => self.line(&format!("{} {} = {};", ct, name, v)),
                        None => self.line(&format!("{} {};", ct, name)),
                    }
                }
                Val::Unit
            }
            Stmt::Assign(p, e) => {
                let v = v!(self.expr(e));
                let (place, ty) = self.lvalue(p);
                if c_type(self.prog, ty).is_some() {
                    self.line(&format!("{} = {};", place, v));
                }
                Val::Unit
            }
            Stmt::CompoundAssign(p, op, e, loc) => {
                let v = v!(self.expr(e));
                let (place, ty) = self.lvalue(p);
                let loc_args = format!("AND_FILE, {}, {}", loc.line, loc.col);
                let r = self.binary_op(*op, ty, e.ty, &place, &v, &loc_args);
                self.line(&format!("{} = {};", place, r));
                Val::Unit
            }
        }
    }

    /// The C expression for a non-short-circuit binary operator applied to
    /// two already-evaluated operands.
    fn binary_op(&self, op: BinOp, lt: Ty, rt: Ty, l: &str, r: &str, loc: &str) -> String {
        if let Ty::Float(f) = lt {
            return match op {
                BinOp::Rem => {
                    let fmod = if f == FloatTy::F32 { "fmodf" } else { "fmod" };
                    format!("{}({}, {})", fmod, l, r)
                }
                _ => format!("({} {} {})", l, op.symbol(), r),
            };
        }
        let suffix = |t: Ty| int_ty(t).name();
        match op {
            BinOp::Add => format!("and_add_{}({}, {}, {})", suffix(lt), l, r, loc),
            BinOp::Sub => format!("and_sub_{}({}, {}, {})", suffix(lt), l, r, loc),
            BinOp::Mul => format!("and_mul_{}({}, {}, {})", suffix(lt), l, r, loc),
            BinOp::Div => format!("and_div_{}({}, {}, {})", suffix(lt), l, r, loc),
            BinOp::Rem => format!("and_rem_{}({}, {}, {})", suffix(lt), l, r, loc),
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
                let sym = op.symbol();
                if lt == Ty::Str {
                    if matches!(op, BinOp::Eq | BinOp::Ne) {
                        let neg = if op == BinOp::Ne { "!" } else { "" };
                        format!("{}and_str_eq({}, {})", neg, l, r)
                    } else {
                        format!("(and_str_cmp({}, {}) {} 0)", l, r, sym)
                    }
                } else {
                    format!("({} {} {})", l, sym, r)
                }
            }
            BinOp::And | BinOp::Or => unreachable!("short-circuit operators are emitted separately"),
        }
    }

    fn convert(&self, conv: Conversion, from: Ty, to: Ty, v: &str) -> String {
        match (from, to) {
            (Ty::Float(_), Ty::Int(t)) => format!("and_f2i_{}((double){})", t.name(), v),
            (_, Ty::Float(f)) => format!("({}){}", c_float_type(f), v),
            (_, Ty::Int(t)) => {
                let target = c_int_type(t);
                match conv {
                    Conversion::Lossless => format!("({}){}", target, v),
                    // Converting through the unsigned type of the target
                    // makes the wrap well-defined in C.
                    Conversion::Wrapping => {
                        let unsigned = match t {
                            IntTy::I8 => "uint8_t",
                            IntTy::I16 => "uint16_t",
                            IntTy::I32 => "uint32_t",
                            IntTy::I64 => "uint64_t",
                            IntTy::Isize => "size_t",
                            other => c_int_type(other),
                        };
                        format!("({})({}){}", target, unsigned, v)
                    }
                }
            }
            _ => unreachable!("unsupported conversion {:?} -> {:?}", from, to),
        }
    }

    /// Declares an uninitialized result variable for a value-producing
    /// control-flow expression.
    fn result_var(&mut self, ty: Ty) -> Option<String> {
        c_type(self.prog, ty).map(|ct| {
            let t = self.temp();
            self.line(&format!("{} {};", ct, t));
            t
        })
    }

    fn expr(&mut self, e: &Expr) -> Val {
        // A place (a local or static, or a field path into one) is read
        // once, into a temporary ([expr.order]).
        if let Some(p) = place_of(e) {
            let (lv, ty) = self.lvalue(&p);
            return self.bind(ty, &lv);
        }
        match &e.kind {
            ExprKind::Int(v) => Val::C(c_int_literal(*v, int_ty(e.ty))),
            ExprKind::Float(v) => match e.ty {
                Ty::Float(f) => Val::C(c_float_literal(*v, f)),
                _ => unreachable!(),
            },
            ExprKind::FloatLit(_) => unreachable!("unresolved float literal reached the C emitter"),
            ExprKind::Bool(b) => Val::C(if *b { "true".into() } else { "false".into() }),
            ExprKind::Str(s) => Val::C(self.str_const(s)),
            ExprKind::Unit => Val::Unit,
            ExprKind::Local(_) | ExprKind::Static(_) => unreachable!("read as places"),
            ExprKind::Take(p) => {
                let (lv, ty) = self.lvalue(p);
                self.bind(ty, &lv)
            }
            ExprKind::Field(base, i) => {
                let b = v!(self.expr(base));
                if c_type(self.prog, e.ty).is_none() {
                    return Val::Unit;
                }
                let f = field_c_name(self.prog, base.ty, *i);
                self.bind(e.ty, &format!("{}.{}", b, f))
            }
            ExprKind::Struct(_, fields) => {
                // Field values in source order, then the value.
                let mut vals = Vec::new();
                for (i, f) in fields {
                    if let Val::C(c) = self.expr(f) {
                        vals.push((*i, c));
                    } else if f.ty == Ty::Never {
                        return Val::Never;
                    }
                }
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
                let mut vals = Vec::new();
                for (i, x) in elems.iter().enumerate() {
                    if let Val::C(c) = self.expr(x) {
                        vals.push(format!(".f{} = {}", i, c));
                    } else if x.ty == Ty::Never {
                        return Val::Never;
                    }
                }
                let ct = c_type(self.prog, e.ty).unwrap();
                let body = if vals.is_empty() { "0".to_string() } else { vals.join(", ") };
                self.bind(e.ty, &format!("({}){{ {} }}", ct, body))
            }
            ExprKind::Unary(op, x) => {
                let v = v!(self.expr(x));
                let c = match (op, e.ty) {
                    (UnOp::Neg, Ty::Float(_)) => format!("(-{})", v),
                    (UnOp::Neg, _) => format!("and_neg_{}({}, {})", int_ty(e.ty).name(), v, self.loc_args(e)),
                    (UnOp::Not, _) => format!("!{}", v),
                    (UnOp::BitNot, _) => format!("({})~{}", c_int_type(int_ty(e.ty)), v),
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
                if let Val::C(rv) = self.expr(r) {
                    self.line(&format!("{} = {};", t, rv));
                }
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
            ExprKind::If(cond, then, els) => {
                let c = v!(self.expr(cond));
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
                    return Val::Never;
                }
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
                let result = self.result_var(e.ty);
                self.loop_result[*id] = result.clone();
                self.line("for (;;) {");
                self.branch(body, None);
                self.line(&format!("    cont{}: ;", id));
                self.line("}");
                self.line(&format!("brk{}: ;", id));
                if e.ty == Ty::Never {
                    return Val::Never;
                }
                result.map(Val::C).unwrap_or(Val::Unit)
            }
            ExprKind::While(id, cond, body) => {
                self.line("for (;;) {");
                self.indent += 1;
                if let Val::C(c) = self.expr(cond) {
                    self.line(&format!("if (!{}) goto brk{};", c, id));
                    self.indent -= 1;
                    self.branch(body, None);
                    self.indent += 1;
                    self.line(&format!("cont{}: ;", id));
                }
                self.indent -= 1;
                self.line("}");
                self.line(&format!("brk{}: ;", id));
                Val::Unit
            }
            ExprKind::For { id, var, start, end, inclusive, body } => {
                let s = v!(self.expr(start));
                let en = v!(self.expr(end));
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
                self.line(&format!("cont{}: ;", id));
                // The counter is advanced only while it is below the last
                // value, so it never overflows, even for `0..=255u8`.
                if *inclusive {
                    self.line(&format!("if ({} == {}) goto brk{};", it, last, id));
                    self.line(&format!("{} = ({})({} + 1);", it, ct, it));
                } else {
                    self.line(&format!("{} = ({})({} + 1);", it, ct, it));
                    self.line(&format!("if (!({} < {})) goto brk{};", it, last, id));
                }
                self.indent -= 1;
                self.line("}");
                self.indent -= 1;
                self.line("}");
                self.line(&format!("brk{}: ;", id));
                Val::Unit
            }
            ExprKind::Break(id, value) => {
                if let Some(v) = value {
                    let v = v!(self.expr(v));
                    if let Some(r) = self.loop_result[*id].clone() {
                        if !v.is_empty() {
                            self.line(&format!("{} = {};", r, v));
                        }
                    }
                }
                self.line(&format!("goto brk{};", id));
                Val::Never
            }
            ExprKind::Continue(id) => {
                self.line(&format!("goto cont{};", id));
                Val::Never
            }
            ExprKind::Return(value) => {
                match value {
                    Some(v) => match self.expr(v) {
                        Val::C(c) => self.line(&format!("return {};", c)),
                        Val::Unit => self.line("return;"),
                        Val::Never => return Val::Never,
                    },
                    None => self.line("return;"),
                }
                Val::Never
            }
            ExprKind::Call(target, args) => {
                let mut cargs = Vec::new();
                for a in args {
                    match a {
                        CallArg::Borrow(v) | CallArg::Take(v) => {
                            if let Val::C(c) = self.expr(v) {
                                cargs.push(c);
                            } else if v.ty == Ty::Never {
                                return Val::Never;
                            }
                        }
                        CallArg::Mut(p, _) => {
                            if c_type(self.prog, self.lvalue(p).1).is_some() {
                                cargs.push(self.pointer(p));
                            }
                        }
                    }
                }
                let name = mangle(self.prog, &self.prog.fns[*target].name);
                let call = format!("{}({})", name, cargs.join(", "));
                self.bind(e.ty, &call)
            }
            ExprKind::Print(builtin, parts) => {
                // The whole string is formatted before anything is written
                // ([lex.literal.interp]), so a panic while computing a value
                // prints nothing of this line.
                let mut values = Vec::new();
                for p in parts {
                    match p {
                        FmtPart::Text(s) => values.push((Ty::Str, self.str_const(s))),
                        FmtPart::Value(x) => {
                            let v = v!(self.expr(x));
                            values.push((x.ty, v));
                        }
                    }
                }
                let stream = if builtin.to_stderr() { "AND_STDERR" } else { "AND_STDOUT" };
                if builtin.to_stderr() {
                    self.line("and_begin_stderr();");
                }
                for (ty, v) in values {
                    let call = match ty {
                        Ty::Str => format!("and_write_str({}, {});", stream, v),
                        Ty::Bool => format!("and_write_bool({}, {});", stream, v),
                        Ty::Int(t) if t.signed() => format!("and_write_i64({}, (int64_t){});", stream, v),
                        Ty::Int(_) => format!("and_write_u64({}, (uint64_t){});", stream, v),
                        Ty::Float(FloatTy::F64) => format!("and_write_f64({}, {});", stream, v),
                        Ty::Float(FloatTy::F32) => format!("and_write_f32({}, {});", stream, v),
                        _ => unreachable!(),
                    };
                    self.line(&call);
                }
                if builtin.newline() {
                    self.line(&format!("and_write_newline({});", stream));
                }
                Val::Unit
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
        }
    }

    /// Emits a block nested one level deeper, assigning its value to
    /// `result`. Returns true if the block diverges.
    fn branch(&mut self, b: &Block, result: Option<&str>) -> bool {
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
}

fn collect_strings<'p>(e: &'p Expr, out: &mut Vec<&'p str>) {
    match &e.kind {
        ExprKind::Str(s) => out.push(s),
        ExprKind::Print(_, parts) => {
            for p in parts {
                match p {
                    FmtPart::Text(s) => out.push(s),
                    FmtPart::Value(v) => collect_strings(v, out),
                }
            }
        }
        ExprKind::Unary(_, x) | ExprKind::Convert(_, x) | ExprKind::Exit(x) | ExprKind::Field(x, _) => {
            collect_strings(x, out)
        }
        ExprKind::Struct(_, fs) => {
            for (_, v) in fs {
                collect_strings(v, out);
            }
        }
        ExprKind::Tuple(xs) | ExprKind::FloatCall(_, xs) => {
            for v in xs {
                collect_strings(v, out);
            }
        }
        ExprKind::Break(_, Some(x)) | ExprKind::Return(Some(x)) => collect_strings(x, out),
        ExprKind::Binary(_, l, r) => {
            collect_strings(l, out);
            collect_strings(r, out);
        }
        ExprKind::If(c, t, el) => {
            collect_strings(c, out);
            collect_block_strings(t, out);
            if let Some(el) = el {
                collect_block_strings(el, out);
            }
        }
        ExprKind::Block(b) | ExprKind::Loop(_, b) => collect_block_strings(b, out),
        ExprKind::While(_, c, b) => {
            collect_strings(c, out);
            collect_block_strings(b, out);
        }
        ExprKind::For { start, end, body, .. } => {
            collect_strings(start, out);
            collect_strings(end, out);
            collect_block_strings(body, out);
        }
        ExprKind::Call(_, args) => {
            for a in args {
                if let CallArg::Borrow(v) | CallArg::Take(v) = a {
                    collect_strings(v, out);
                }
            }
        }
        _ => {}
    }
}

fn collect_block_strings<'p>(b: &'p Block, out: &mut Vec<&'p str>) {
    for s in &b.stmts {
        match s {
            Stmt::Let(_, Some(e)) | Stmt::Assign(_, e) | Stmt::Expr(e) | Stmt::CompoundAssign(_, _, e, _) => {
                collect_strings(e, out)
            }
            Stmt::Let(_, None) => {}
        }
    }
    if let Some(t) = &b.tail {
        collect_strings(t, out);
    }
}

fn signature(p: &Program, f: &Function) -> String {
    let ret = match f.ret {
        Ty::Never => "AND_NORETURN void".to_string(),
        t => c_type(p, t).unwrap_or_else(|| "void".into()),
    };
    let mut params = Vec::new();
    for &id in &f.params {
        let l = &f.locals[id];
        if let Some(ct) = c_type(p, l.ty) {
            let name = format!("l{}_{}", id, sanitize(&l.name));
            if l.kind == LocalKind::Param(ParamMode::Mut) {
                params.push(format!("{} *{}", ct, name));
            } else {
                params.push(format!("{} {}", ct, name));
            }
        }
    }
    let params = if params.is_empty() { "void".to_string() } else { params.join(", ") };
    // Unused functions and methods are normal (a type's API is rarely used
    // in full by one program); C should not warn about them.
    format!("static AND_UNUSED {} {}({})", ret, mangle(p, &f.name), params)
}

/// Struct and tuple type definitions, each after the types it contains by
/// value (source order otherwise, so the output is deterministic).
fn emit_types(p: &Program, out: &mut String) {
    fn visit(p: &Program, t: Ty, done: &mut Vec<Ty>, out: &mut String) {
        if done.contains(&t) || !matches!(t, Ty::Struct(_) | Ty::Tuple(_)) || !is_concrete(p, t) {
            return;
        }
        done.push(t);
        let n = match t {
            Ty::Struct(s) => p.structs[s as usize].fields.len(),
            Ty::Tuple(id) => p.tuples[id as usize].len(),
            _ => unreachable!(),
        };
        for i in 0..n {
            visit(p, p.field_ty(t, i as u32), done, out);
        }
        let ct = c_type(p, t).unwrap();
        let _ = writeln!(out, "typedef struct {} {{", ct);
        let mut any = false;
        for i in 0..n {
            let ft = p.field_ty(t, i as u32);
            if let Some(fc) = c_type(p, ft) {
                let _ = writeln!(out, "    {} {};", fc, field_c_name(p, t, i as u32));
                any = true;
            }
        }
        if !any {
            // C has no empty structs.
            out.push_str("    char unused;\n");
        }
        let _ = writeln!(out, "}} {};", ct);
    }
    let mut done = Vec::new();
    for s in 0..p.structs.len() {
        visit(p, Ty::Struct(s as u32), &mut done, out);
    }
    for t in 0..p.tuples.len() {
        visit(p, Ty::Tuple(t as u32), &mut done, out);
    }
    if !done.is_empty() {
        out.push('\n');
    }
}

pub fn emit(p: &Program) -> String {
    let mut out = String::new();
    out.push_str("/* Generated by andlang stage0. Do not edit. */\n");
    out.push_str(RUNTIME_H);
    out.push('\n');
    let _ = writeln!(out, "static const char AND_FILE[] = {};", c_string(p.file_name.as_bytes()));

    // String constants, deduplicated in order of first use.
    let mut all = Vec::new();
    for f in &p.fns {
        collect_block_strings(&f.body, &mut all);
    }
    let mut strings: HashMap<String, usize> = HashMap::new();
    for s in all {
        if !strings.contains_key(s) {
            let i = strings.len();
            strings.insert(s.to_string(), i);
            let _ = writeln!(
                out,
                "static const and_str and_str_{} = {{ (const uint8_t *){}, {} }};",
                i,
                c_string(s.as_bytes()),
                s.len()
            );
        }
    }
    out.push('\n');

    emit_types(p, &mut out);
    for (i, st) in p.statics.iter().enumerate() {
        if let (Some(ct), Some(init)) = (c_type(p, st.ty), c_init(p, st.ty, &st.value, &strings)) {
            let _ = writeln!(out, "static const {} {} = {};", ct, static_c_name(p, i), init);
        }
    }
    out.push('\n');

    for f in &p.fns {
        let _ = writeln!(out, "{};", signature(p, f));
    }
    out.push('\n');

    for f in &p.fns {
        let mut fe = FnEmitter {
            prog: p,
            func: f,
            strings: &strings,
            out: String::new(),
            indent: 1,
            tmp: 0,
            loop_result: vec![None; f.loops],
        };
        let v = fe.block(&f.body);
        if let Val::C(c) = v {
            fe.line(&format!("return {};", c));
        }
        let _ = writeln!(out, "{} {{", signature(p, f));
        out.push_str(&fe.out);
        out.push_str("}\n\n");
    }

    let _ = writeln!(out, "int main(void) {{");
    out.push_str("    and_runtime_init();\n");
    let _ = writeln!(out, "    {}();", mangle(p, &p.fns[p.main].name));
    out.push_str("    return and_exit_ok();\n}\n");
    out
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn c_strings_escape_everything_unusual() {
        assert_eq!(c_string(b"a\"b\\c"), "\"a\\\"b\\\\c\"");
        assert_eq!(c_string("é\n1".as_bytes()), "\"\\303\\251\\0121\"");
        assert_eq!(c_string(b"??="), "\"\\?\\?=\"");
    }

    #[test]
    fn int_literals() {
        assert_eq!(c_int_literal(5, IntTy::U8), "((uint8_t)5ULL)");
        assert_eq!(c_int_literal(i64::MIN as i128, IntTy::I64), "((int64_t)(-9223372036854775807LL - 1))");
        assert_eq!(c_int_literal(-1, IntTy::I8), "((int8_t)-1LL)");
    }

    #[test]
    fn float_literals() {
        assert_eq!(c_float_literal(0.1, FloatTy::F64), "(1e-1)");
        assert_eq!(c_float_literal(1.5, FloatTy::F32), "(1.5e0f)");
        assert_eq!(c_float_literal(-0.0, FloatTy::F64), "(-0e0)");
        assert_eq!(c_float_literal(f64::INFINITY, FloatTy::F64), "HUGE_VAL");
        assert_eq!(c_float_literal(f32::MAX as f64, FloatTy::F32), "(3.4028235e38f)");
    }
}
