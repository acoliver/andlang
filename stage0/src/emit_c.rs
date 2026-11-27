//! C11 code generation. The output is one self-contained translation unit:
//! the runtime header inlined, then the program.
//!
//! Every operation's result is stored in a fresh C local, in source order, so
//! the generated code follows [expr.order] exactly (C leaves the order of
//! operand evaluation unspecified). The C compiler removes the temporaries.
//!
//! Output is deterministic: no timestamps, no absolute paths, and source
//! order everywhere.

use crate::ir::{
    BinOp, Block, Conversion, Expr, ExprKind, FmtPart, Function, IntTy, Program, Stmt, Ty, UnOp,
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

fn mangle(p: &Program, name: &str) -> String {
    format!("and_{}_{}_{}", sanitize(&p.package), sanitize(&p.module), name)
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

/// C type of a value, or None for types with no runtime representation.
fn c_type(t: Ty) -> Option<&'static str> {
    match t {
        Ty::Int(i) => Some(c_int_type(i)),
        Ty::Bool => Some("bool"),
        Ty::Str => Some("and_str"),
        Ty::Unit | Ty::Never => None,
        Ty::Infer(_) | Ty::Error => unreachable!("unresolved type reached the C emitter"),
    }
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

/// The result of emitting an expression.
enum Val {
    /// A C expression (a temporary, local or constant) holding the value.
    C(String),
    /// A value of type `()`: nothing to hold.
    Unit,
    /// Evaluation diverged (panic or exit); code after this is unreachable.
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
        match c_type(ty) {
            Some(ct) => {
                let t = self.temp();
                self.line(&format!("const {} {} = {};", ct, t, init));
                Val::C(t)
            }
            None => {
                if !init.is_empty() {
                    self.line(&format!("{};", init));
                }
                Val::Unit
            }
        }
    }

    fn local_name(&self, id: usize) -> String {
        format!("l{}_{}", id, sanitize(&self.func.locals[id].name))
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
                if let Some(ct) = c_type(ty) {
                    match value {
                        Some(v) => self.line(&format!("{} {} = {};", ct, name, v)),
                        None => self.line(&format!("{} {};", ct, name)),
                    }
                }
                Val::Unit
            }
            Stmt::Assign(id, e) => {
                let v = v!(self.expr(e));
                if c_type(self.func.locals[*id].ty).is_some() {
                    let name = self.local_name(*id);
                    self.line(&format!("{} = {};", name, v));
                }
                Val::Unit
            }
            Stmt::CompoundAssign(id, op, e, loc) => {
                let v = v!(self.expr(e));
                let ty = self.func.locals[*id].ty;
                let name = self.local_name(*id);
                let loc_args = format!("AND_FILE, {}, {}", loc.line, loc.col);
                let r = self.binary_op(*op, ty, e.ty, &name, &v, &loc_args);
                self.line(&format!("{} = {};", name, r));
                Val::Unit
            }
        }
    }

    /// The C expression for a non-short-circuit binary operator applied to
    /// two already-evaluated operands.
    fn binary_op(&self, op: BinOp, lt: Ty, rt: Ty, l: &str, r: &str, loc: &str) -> String {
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
                let sym = op.symbol();
                format!("({})({} {} {})", c_int_type(int_ty(lt)), l, sym, r)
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

    fn expr(&mut self, e: &Expr) -> Val {
        match &e.kind {
            ExprKind::Int(v) => Val::C(c_int_literal(*v, int_ty(e.ty))),
            ExprKind::Bool(b) => Val::C(if *b { "true".into() } else { "false".into() }),
            ExprKind::Str(s) => Val::C(self.str_const(s)),
            ExprKind::Unit => Val::Unit,
            ExprKind::Local(id) => match c_type(self.func.locals[*id].ty) {
                Some(_) => Val::C(self.local_name(*id)),
                None => Val::Unit,
            },
            ExprKind::Unary(op, x) => {
                let v = v!(self.expr(x));
                let c = match op {
                    UnOp::Neg => format!("and_neg_{}({}, {})", int_ty(e.ty).name(), v, self.loc_args(e)),
                    UnOp::Not => format!("!{}", v),
                    UnOp::BitNot => format!("({})~{}", c_int_type(int_ty(e.ty)), v),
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
                let target = c_int_type(int_ty(e.ty));
                let c = match conv {
                    Conversion::Lossless => format!("({}){}", target, v),
                    // Converting through the unsigned type of the target
                    // makes the wrap well-defined in C.
                    Conversion::Wrapping => {
                        let unsigned = match int_ty(e.ty) {
                            IntTy::I8 => "uint8_t",
                            IntTy::I16 => "uint16_t",
                            IntTy::I32 => "uint32_t",
                            IntTy::I64 => "uint64_t",
                            IntTy::Isize => "size_t",
                            other => c_int_type(other),
                        };
                        format!("({})({}){}", target, unsigned, v)
                    }
                };
                self.bind(e.ty, &c)
            }
            ExprKind::If(cond, then, els) => {
                let c = v!(self.expr(cond));
                let result = c_type(e.ty).map(|ct| {
                    let t = self.temp();
                    self.line(&format!("{} {};", ct, t));
                    t
                });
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
                match result {
                    Some(t) => Val::C(t),
                    None => Val::Unit,
                }
            }
            ExprKind::Block(b) => {
                let result = c_type(e.ty).map(|ct| {
                    let t = self.temp();
                    self.line(&format!("{} {};", ct, t));
                    t
                });
                self.line("{");
                let diverges = self.branch(b, result.as_deref());
                self.line("}");
                if diverges {
                    return Val::Never;
                }
                match result {
                    Some(t) => Val::C(t),
                    None => Val::Unit,
                }
            }
            ExprKind::Call(target) => {
                let name = mangle(self.prog, &self.prog.fns[*target].name);
                self.line(&format!("{}();", name));
                Val::Unit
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
                        _ => unreachable!(),
                    };
                    self.line(&call);
                }
                if builtin.newline() {
                    self.line(&format!("and_write_newline({});", stream));
                }
                Val::Unit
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
        ExprKind::Unary(_, x) | ExprKind::Convert(_, x) | ExprKind::Exit(x) => collect_strings(x, out),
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
        ExprKind::Block(b) => collect_block_strings(b, out),
        ExprKind::Int(_) | ExprKind::Bool(_) | ExprKind::Unit | ExprKind::Local(_) | ExprKind::Call(_) => {}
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

    for f in &p.fns {
        let _ = writeln!(out, "static void {}(void);", mangle(p, &f.name));
    }
    out.push('\n');

    for f in &p.fns {
        let mut fe = FnEmitter { prog: p, func: f, strings: &strings, out: String::new(), indent: 1, tmp: 0 };
        fe.block(&f.body);
        let _ = writeln!(out, "static void {}(void) {{", mangle(p, &f.name));
        out.push_str(&fe.out);
        out.push_str("}\n\n");
    }

    let _ = writeln!(out, "int main(void) {{");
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
}
