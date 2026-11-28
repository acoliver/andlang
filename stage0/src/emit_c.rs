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
    place_of, Arm, BinOp, Block, CallArg, Conversion, Expr, ExprKind, FloatFn, FloatTy, FmtPart, Function,
    IntTy, LocalId, LocalKind, ParamMode, Pat, Place, Program, Root, Stmt, StrFn, Ty, UnOp,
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
        Ty::Enum(e) => {
            let (pkg, m) = (sanitize(&p.package), sanitize(&p.module));
            Some(match p.enums[e as usize].generic {
                // Instances of `Option`/`Result` are numbered.
                Some(_) => format!("and_{}_{}_enum{}", pkg, m, e),
                None => {
                    let name = &p.enums[e as usize].name;
                    format!("and_{}_{}_E{}{}", pkg, m, name.len(), sanitize(name))
                }
            })
        }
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
        Ty::Enum(e) => p.enums[e as usize]
            .generic
            .as_ref()
            .is_none_or(|(_, args)| args.iter().all(|&a| is_concrete(p, a))),
        _ => true,
    }
}

/// The C type of an enum's tag.
fn tag_c_type(p: &Program, e: u32) -> &'static str {
    c_int_type(p.enums[e as usize].tag_ty)
}

/// The type of field `i` of variant `v` of enum `e`.
fn variant_field_ty(p: &Program, e: u32, v: u32, i: u32) -> Ty {
    p.enums[e as usize].variants[v as usize].fields[i as usize].ty
}

/// Whether variant `v` of enum `e` has a payload member in the C union.
fn has_payload(p: &Program, e: u32, v: u32) -> bool {
    p.enums[e as usize].variants[v as usize].fields.iter().any(|f| c_type(p, f.ty).is_some())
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
        (Ty::Enum(e), Value::Variant(v, vals)) => {
            let tag =
                c_int_literal(p.enums[e as usize].variants[*v as usize].tag, p.enums[e as usize].tag_ty);
            let fields: Vec<String> = vals
                .iter()
                .enumerate()
                .filter_map(|(i, x)| {
                    c_init(p, variant_field_ty(p, e, *v, i as u32), x, strings)
                        .map(|c| format!(".f{} = {}", i, c))
                })
                .collect();
            if fields.is_empty() {
                format!("{{ .tag = {} }}", tag)
            } else {
                format!("{{ .tag = {}, .u.v{} = {{ {} }} }}", tag, v, fields.join(", "))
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

    fn label(&mut self) -> String {
        self.tmp += 1;
        format!("m{}", self.tmp)
    }

    /// A statement for a match that no arm matched: a compiler bug, since
    /// matches are checked to be exhaustive.
    fn internal_panic(&self, line: u32, col: u32) -> String {
        format!("and_panic(\"internal compiler error: no match arm matched\", AND_FILE, {}, {});", line, col)
    }

    /// Emits code that tests `val` (a C expression without side effects, of
    /// type `ty`) against `pat`, jumping to `fail` if it does not match and
    /// assigning the pattern's bindings otherwise. Returns whether a jump
    /// to `fail` was emitted.
    fn pat_code(&mut self, pat: &Pat, val: &str, ty: Ty, fail: &str) -> bool {
        let test = |me: &mut Self, cond: String| {
            me.line(&format!("if (!({})) goto {};", cond, fail));
            true
        };
        match pat {
            Pat::Wild => false,
            Pat::Bind(id, sub) => {
                let f = match sub {
                    Some(sub) => self.pat_code(sub, val, ty, fail),
                    None => false,
                };
                if c_type(self.prog, ty).is_some() {
                    let name = self.local_name(*id);
                    self.line(&format!("{} = {};", name, val));
                }
                f
            }
            Pat::Int(i) => {
                let lit = c_int_literal(*i, int_ty(ty));
                test(self, format!("{} == {}", val, lit))
            }
            Pat::Range(lo, hi) => {
                let it = int_ty(ty);
                let mut conds = Vec::new();
                if *lo > it.min() {
                    conds.push(format!("{} >= {}", val, c_int_literal(*lo, it)));
                }
                if *hi < it.max() {
                    conds.push(format!("{} <= {}", val, c_int_literal(*hi, it)));
                }
                if conds.is_empty() {
                    return false;
                }
                test(self, conds.join(" && "))
            }
            Pat::Bool(b) => test(self, if *b { val.to_string() } else { format!("!{}", val) }),
            Pat::Str(st) => {
                let c = self.str_const(st);
                test(self, format!("and_str_eq({}, {})", val, c))
            }
            Pat::Tuple(ps) => {
                let mut f = false;
                for (i, sp) in ps.iter().enumerate() {
                    let et = self.prog.field_ty(ty, i as u32);
                    f |= self.pat_code(sp, &format!("{}.f{}", val, i), et, fail);
                }
                f
            }
            Pat::Struct(sid, fs) => {
                let mut f = false;
                for (i, sp) in fs {
                    let ft = self.prog.structs[*sid as usize].fields[*i as usize].ty;
                    let name = field_c_name(self.prog, Ty::Struct(*sid), *i);
                    f |= self.pat_code(sp, &format!("{}.{}", val, name), ft, fail);
                }
                f
            }
            Pat::Variant(e, v, fs) => {
                let def = &self.prog.enums[*e as usize];
                let f = if def.variants.len() > 1 {
                    let tag = c_int_literal(def.variants[*v as usize].tag, def.tag_ty);
                    test(self, format!("{}.tag == {}", val, tag))
                } else {
                    false
                };
                let mut f = f;
                for (i, sp) in fs {
                    let ft = variant_field_ty(self.prog, *e, *v, *i);
                    f |= self.pat_code(sp, &format!("{}.u.v{}.f{}", val, v, i), ft, fail);
                }
                f
            }
            Pat::Or(alts) => {
                let ok = self.label();
                let mut f = false;
                let mut jumped = false;
                for (k, alt) in alts.iter().enumerate() {
                    let last = k + 1 == alts.len();
                    let next = if last { fail.to_string() } else { self.label() };
                    self.line("{");
                    self.indent += 1;
                    let alt_fails = self.pat_code(alt, val, ty, &next);
                    if !last {
                        self.line(&format!("goto {};", ok));
                        jumped = true;
                    }
                    self.indent -= 1;
                    self.line("}");
                    if last {
                        f = alt_fails;
                    } else if alt_fails {
                        self.line(&format!("{}: ;", next));
                    } else {
                        // This alternative always matches; the rest are
                        // unreachable.
                        break;
                    }
                }
                if jumped {
                    self.line(&format!("{}: ;", ok));
                }
                f
            }
        }
    }

    /// The matched value of a `match` or `is`: a place is matched in place.
    fn scrutinee(&mut self, x: &Expr) -> Option<(String, Ty)> {
        match place_of(x) {
            Some(p) => Some(self.lvalue(&p)),
            None => match self.expr(x) {
                Val::C(c) => Some((c, x.ty)),
                Val::Unit => Some((String::new(), x.ty)),
                Val::Never => None,
            },
        }
    }

    fn match_code(&mut self, e: &Expr, scrut: &Expr, arms: &[Arm]) -> Val {
        let Some((val, st)) = self.scrutinee(scrut) else { return Val::Never };
        let result = self.result_var(e.ty);
        let end = self.label();
        let mut reaches_end = false;
        for (k, arm) in arms.iter().enumerate() {
            let fail = self.label();
            self.line("{");
            self.indent += 1;
            let mut may_fail = self.pat_code(&arm.pat, &val, st, &fail);
            let mut diverges = false;
            if let Some(g) = &arm.guard {
                match self.expr(g) {
                    Val::C(c) => {
                        self.line(&format!("if (!{}) goto {};", c, fail));
                        may_fail = true;
                    }
                    _ => diverges = true,
                }
            }
            if !diverges {
                match self.expr(&arm.body) {
                    Val::C(c) => {
                        if let Some(r) = &result {
                            self.line(&format!("{} = {};", r, c));
                        }
                        self.line(&format!("goto {};", end));
                        reaches_end = true;
                    }
                    Val::Unit => {
                        self.line(&format!("goto {};", end));
                        reaches_end = true;
                    }
                    Val::Never => {}
                }
            }
            self.indent -= 1;
            self.line("}");
            if !may_fail {
                // Later arms are unreachable.
                break;
            }
            if k + 1 == arms.len() {
                self.line(&format!("{}: {}", fail, self.internal_panic(e.loc.line, e.loc.col)));
            } else {
                self.line(&format!("{}: ;", fail));
            }
        }
        if !reaches_end {
            return Val::Never;
        }
        self.line(&format!("{}: ;", end));
        result.map(Val::C).unwrap_or(Val::Unit)
    }

    /// Evaluates the values of a formatted message, in order: (type, C
    /// value, Debug). The whole message is computed before anything is
    /// written ([lex.literal.interp]), so a panic while computing a value
    /// writes nothing. None if a value diverges.
    fn eval_parts(&mut self, parts: &[FmtPart]) -> Option<Vec<(Ty, String, bool)>> {
        let mut values = Vec::new();
        for p in parts {
            match p {
                FmtPart::Text(s) => values.push((Ty::Str, self.str_const(s), false)),
                FmtPart::Value(x) | FmtPart::Debug(x) => {
                    let v = match self.expr(x) {
                        Val::C(c) => c,
                        Val::Unit => String::new(),
                        Val::Never => return None,
                    };
                    values.push((x.ty, v, matches!(p, FmtPart::Debug(_))));
                }
            }
        }
        Some(values)
    }

    fn write_values(&mut self, stream: &str, values: Vec<(Ty, String, bool)>) {
        for (ty, v, debug) in values {
            let call = match (ty, debug) {
                (Ty::Str, false) => format!("and_write_str({}, {});", stream, v),
                (Ty::Str, true) => format!("and_write_debug_str({}, {});", stream, v),
                (Ty::Bool, _) => format!("and_write_bool({}, {});", stream, v),
                (Ty::Int(t), _) if t.signed() => format!("and_write_i64({}, (int64_t){});", stream, v),
                (Ty::Int(_), _) => format!("and_write_u64({}, (uint64_t){});", stream, v),
                (Ty::Float(FloatTy::F64), false) => format!("and_write_f64({}, {});", stream, v),
                (Ty::Float(FloatTy::F32), false) => format!("and_write_f32({}, {});", stream, v),
                (Ty::Float(FloatTy::F64), true) => format!("and_write_debug_f64({}, {});", stream, v),
                (Ty::Float(FloatTy::F32), true) => format!("and_write_debug_f32({}, {});", stream, v),
                (t, _) => unreachable!("formatting a value of type {:?}", t),
            };
            self.line(&call);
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
            // A destructuring binding: the pattern always matches.
            Stmt::Expr(Expr { kind: ExprKind::Is(x, pat, _), loc, .. }) => {
                let (val, ty) = match place_of(x) {
                    Some(p) => self.lvalue(&p),
                    None => (v!(self.expr(x)), x.ty),
                };
                let fail = self.label();
                self.line("{");
                self.indent += 1;
                let may_fail = self.pat_code(pat, &val, ty, &fail);
                self.indent -= 1;
                self.line("}");
                if may_fail {
                    let ok = self.label();
                    self.line(&format!("goto {};", ok));
                    self.line(&format!("{}: {}", fail, self.internal_panic(loc.line, loc.col)));
                    self.line(&format!("{}: ;", ok));
                }
                Val::Unit
            }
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
            // A unit place (`()` bound by a pattern) has no C variable.
            if c_type(self.prog, e.ty).is_none() {
                return Val::Unit;
            }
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
                let Some(values) = self.eval_parts(parts) else { return Val::Never };
                let stream = if builtin.to_stderr() { "AND_STDERR" } else { "AND_STDOUT" };
                if builtin.to_stderr() {
                    self.line("and_begin_stderr();");
                }
                self.write_values(stream, values);
                if builtin.newline() {
                    self.line(&format!("and_write_newline({});", stream));
                }
                Val::Unit
            }
            ExprKind::Panic(parts) => {
                let Some(values) = self.eval_parts(parts) else { return Val::Never };
                self.line("and_panic_begin();");
                self.write_values("AND_STDERR", values);
                self.line(&format!("and_panic_end({});", self.loc_args(e)));
                Val::Never
            }
            ExprKind::Variant(eid, v, fields) => {
                let mut vals = Vec::new();
                for (i, f) in fields {
                    match self.expr(f) {
                        Val::C(c) => vals.push((*i, c)),
                        Val::Never => return Val::Never,
                        Val::Unit => {}
                    }
                }
                vals.sort_by_key(|(i, _)| *i);
                let def = &self.prog.enums[*eid as usize];
                let tag = c_int_literal(def.variants[*v as usize].tag, def.tag_ty);
                let ct = c_type(self.prog, e.ty).unwrap();
                let init = if vals.is_empty() {
                    format!("({}){{ .tag = {} }}", ct, tag)
                } else {
                    let fs: Vec<String> = vals.iter().map(|(i, c)| format!(".f{} = {}", i, c)).collect();
                    format!("({}){{ .tag = {}, .u.v{} = {{ {} }} }}", ct, tag, v, fs.join(", "))
                };
                self.bind(e.ty, &init)
            }
            ExprKind::Match { scrutinee, arms, .. } => self.match_code(e, scrutinee, arms),
            ExprKind::Is(x, pat, _) => {
                let Some((val, ty)) = self.scrutinee(x) else { return Val::Never };
                let t = self.temp();
                let fail = self.label();
                self.line(&format!("bool {} = false;", t));
                self.line("{");
                self.indent += 1;
                let may_fail = self.pat_code(pat, &val, ty, &fail);
                self.line(&format!("{} = true;", t));
                self.indent -= 1;
                self.line("}");
                if may_fail {
                    self.line(&format!("{}: ;", fail));
                }
                Val::C(t)
            }
            ExprKind::Tag(x, _) => {
                let v = v!(self.expr(x));
                self.bind(e.ty, &format!("{}.tag", v))
            }
            ExprKind::FromTag(eid, x) => {
                let v = v!(self.expr(x));
                let def = &self.prog.enums[*eid as usize];
                let tag_ty = def.tag_ty;
                let conds: Vec<String> = def
                    .variants
                    .iter()
                    .map(|var| format!("{} == {}", v, c_int_literal(var.tag, tag_ty)))
                    .collect();
                let ot = c_type(self.prog, e.ty).unwrap();
                let et = c_type(self.prog, Ty::Enum(*eid)).unwrap();
                let Ty::Enum(oid) = e.ty else { unreachable!() };
                let odef = &self.prog.enums[oid as usize];
                let (none, some) = (odef.variants[0].tag, odef.variants[1].tag);
                let r = self.temp();
                let cond = if conds.is_empty() { "false".to_string() } else { conds.join(" || ") };
                self.line(&format!(
                    "const {} {} = ({}) ? ({}){{ .tag = {}, .u.v1 = {{ .f0 = ({}){{ .tag = {} }} }} }} : ({}){{ .tag = {} }};",
                    ot,
                    r,
                    cond,
                    ot,
                    c_int_literal(some, odef.tag_ty),
                    et,
                    v,
                    ot,
                    c_int_literal(none, odef.tag_ty)
                ));
                Val::C(r)
            }
            ExprKind::StrCall(f, xs) => {
                let mut vs = Vec::new();
                for x in xs {
                    vs.push(v!(self.expr(x)));
                }
                let c = match f {
                    StrFn::Len => format!("{}.len", vs[0]),
                    StrFn::IsEmpty => format!("({}.len == 0)", vs[0]),
                    StrFn::ByteAt => format!("and_str_byte_at({}, {}, {})", vs[0], vs[1], self.loc_args(e)),
                };
                self.bind(e.ty, &c)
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
        ExprKind::Print(_, parts) | ExprKind::Panic(parts) => {
            for p in parts {
                match p {
                    FmtPart::Text(s) => out.push(s),
                    FmtPart::Value(v) | FmtPart::Debug(v) => collect_strings(v, out),
                }
            }
        }
        ExprKind::Unary(_, x)
        | ExprKind::Convert(_, x)
        | ExprKind::Exit(x)
        | ExprKind::Field(x, _)
        | ExprKind::Tag(x, _)
        | ExprKind::FromTag(_, x) => collect_strings(x, out),
        ExprKind::Variant(_, _, fs) => {
            for (_, v) in fs {
                collect_strings(v, out);
            }
        }
        ExprKind::Is(x, p, _) => {
            collect_strings(x, out);
            collect_pat_strings(p, out);
        }
        ExprKind::Match { scrutinee, arms, .. } => {
            collect_strings(scrutinee, out);
            for a in arms {
                collect_pat_strings(&a.pat, out);
                if let Some(g) = &a.guard {
                    collect_strings(g, out);
                }
                collect_strings(&a.body, out);
            }
        }
        ExprKind::Struct(_, fs) => {
            for (_, v) in fs {
                collect_strings(v, out);
            }
        }
        ExprKind::Tuple(xs) | ExprKind::FloatCall(_, xs) | ExprKind::StrCall(_, xs) => {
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

fn collect_pat_strings<'p>(p: &'p Pat, out: &mut Vec<&'p str>) {
    match p {
        Pat::Str(s) => out.push(s),
        Pat::Bind(_, Some(sub)) => collect_pat_strings(sub, out),
        Pat::Tuple(ps) | Pat::Or(ps) => {
            for sp in ps {
                collect_pat_strings(sp, out);
            }
        }
        Pat::Struct(_, fs) | Pat::Variant(_, _, fs) => {
            for (_, sp) in fs {
                collect_pat_strings(sp, out);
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
        if done.contains(&t) || !matches!(t, Ty::Struct(_) | Ty::Tuple(_) | Ty::Enum(_)) || !is_concrete(p, t)
        {
            return;
        }
        done.push(t);
        if let Ty::Enum(e) = t {
            let def = &p.enums[e as usize];
            for v in &def.variants {
                for f in &v.fields {
                    visit(p, f.ty, done, out);
                }
            }
            // A tagged union: the tag, and a struct per variant with a
            // payload ([items.enum]).
            let ct = c_type(p, t).unwrap();
            let _ = writeln!(out, "typedef struct {} {{", ct);
            let _ = writeln!(out, "    {} tag;", tag_c_type(p, e));
            let payloads: Vec<u32> =
                (0..def.variants.len() as u32).filter(|&v| has_payload(p, e, v)).collect();
            if !payloads.is_empty() {
                out.push_str("    union {\n");
                for v in payloads {
                    out.push_str("        struct {\n");
                    for (i, f) in def.variants[v as usize].fields.iter().enumerate() {
                        if let Some(fc) = c_type(p, f.ty) {
                            let _ = writeln!(out, "            {} f{};", fc, i);
                        }
                    }
                    let _ = writeln!(out, "        }} v{};", v);
                }
                out.push_str("    } u;\n");
            }
            let _ = writeln!(out, "}} {};", ct);
            return;
        }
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
    for e in 0..p.enums.len() {
        visit(p, Ty::Enum(e as u32), &mut done, out);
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
        // An unused parameter (`self` of a method that ignores it) is not
        // a C warning.
        for &id in &f.params {
            if c_type(p, f.locals[id].ty).is_some() {
                fe.line(&format!("(void){};", fe.local_name(id)));
            }
        }
        // Pattern bindings are assigned where they match, so they are
        // declared up front, visible wherever their names are.
        for (id, l) in f.locals.iter().enumerate() {
            if l.pattern {
                if let Some(ct) = c_type(p, l.ty) {
                    fe.line(&format!("{} {};", ct, fe.local_name(id)));
                }
            }
        }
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
    let main_fn = &p.fns[p.main];
    match main_fn.ret {
        Ty::Enum(e) => {
            // `main` returning `Err(e)` prints `error: {e}` and exits with
            // 1 ([err.exit]).
            let def = &p.enums[e as usize];
            let err_ty = def.variants[1].fields[0].ty;
            let _ = writeln!(
                out,
                "    const {} r = {}();",
                c_type(p, main_fn.ret).unwrap(),
                mangle(p, &main_fn.name)
            );
            let _ = writeln!(out, "    if (r.tag == {}) {{", c_int_literal(def.variants[1].tag, def.tag_ty));
            out.push_str("        and_begin_stderr();\n");
            out.push_str("        and_write_bytes(AND_STDERR, \"error: \", 7);\n");
            let v = "r.u.v1.f0";
            let w = match err_ty {
                Ty::Str => format!("and_write_str(AND_STDERR, {});", v),
                Ty::Bool => format!("and_write_bool(AND_STDERR, {});", v),
                Ty::Int(t) if t.signed() => format!("and_write_i64(AND_STDERR, (int64_t){});", v),
                Ty::Int(_) => format!("and_write_u64(AND_STDERR, (uint64_t){});", v),
                Ty::Float(FloatTy::F64) => format!("and_write_f64(AND_STDERR, {});", v),
                Ty::Float(FloatTy::F32) => format!("and_write_f32(AND_STDERR, {});", v),
                _ => unreachable!("checked: the error type of `main` is displayable"),
            };
            let _ = writeln!(out, "        {}", w);
            out.push_str("        and_write_newline(AND_STDERR);\n");
            out.push_str("        and_exit(1);\n    }\n");
        }
        _ => {
            let _ = writeln!(out, "    {}();", mangle(p, &main_fn.name));
        }
    }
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
