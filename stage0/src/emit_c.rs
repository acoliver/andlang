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
//! Destruction ([own.drop]): each type that needs it gets a drop function
//! ("glue"). The emitter keeps a stack of frames (block scopes with their
//! owned locals and `defer`s, statement temporaries, loops); leaving a frame
//! normally or by a jump emits its cleanup. A local that may be moved has a
//! drop flag (`dN`), and parts of it that may be moved have their own flags,
//! so destruction follows the moves made at run time.
//!
//! Output is deterministic: no timestamps, no absolute paths, and source
//! order everywhere.

use crate::consteval::Value;
use crate::flow::pat_binds;
use crate::ir::{
    decode_variant_field, place_of, Arm, BinOp, Block, CallArg, Conversion, Expr, ExprKind, FloatFn, FloatTy,
    FmtPart, FmtSpec, Function, IntTy, Intrinsic as In, IterSrc, LocalId, LocalKind, ParamMode, Pat, Place,
    Program, Proj, Root, Stmt, StrFn, Ty, UnOp,
};
use std::cell::RefCell;
use std::collections::HashMap;
use std::fmt::Write as _;
use std::rc::Rc;

pub const RUNTIME_H: &str = include_str!("../runtime/andlang_rt.h");
pub const UNICODE_H: &str = include_str!("../runtime/andlang_unicode.h");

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
    // A foreign function ([ffi.extern]). The C allocator goes through the
    // runtime, which counts allocations in debug builds.
    if let Some(c) = name.strip_prefix('@') {
        return if matches!(c, "malloc" | "calloc" | "realloc" | "free") {
            format!("and_c_{}", c)
        } else {
            format!("and_ext_{}", sanitize(c))
        };
    }
    let local = match name.split_once('.') {
        Some((ty, m)) => format!("{}{}_{}", ty.len(), sanitize(ty), sanitize(m)),
        None => sanitize(name),
    };
    format!("and_{}_{}_{}", sanitize(&p.package), sanitize(&p.module), local)
}

fn prefix(p: &Program) -> String {
    format!("and_{}_{}", sanitize(&p.package), sanitize(&p.module))
}

fn struct_c_name(p: &Program, s: u32) -> String {
    let def = &p.structs[s as usize];
    let name = &def.name;
    if def.instance {
        // Instances are numbered: their names contain type arguments.
        return format!("{}_struct{}", prefix(p), s);
    }
    format!("{}_T{}{}", prefix(p), name.len(), sanitize(name))
}

fn static_c_name(p: &Program, i: usize) -> String {
    format!("{}_S_{}", prefix(p), sanitize(&p.statics[i].name))
}

/// The C member name of field `i` of a struct or tuple type. The index
/// prefix keeps C keywords (`int`, `double`) usable as field names.
fn field_c_name(p: &Program, t: Ty, i: u32) -> String {
    match t {
        Ty::Struct(s) if !p.structs[s as usize].tuple => {
            format!("f{}_{}", i, sanitize(&p.structs[s as usize].fields[i as usize].name))
        }
        Ty::Enum(_) => {
            let (v, f) = decode_variant_field(i);
            format!("u.v{}.f{}", v, f)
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

/// The unsigned C type of the same width.
fn c_uint_type(t: IntTy) -> &'static str {
    match t {
        IntTy::I8 => "uint8_t",
        IntTy::I16 => "uint16_t",
        IntTy::I32 => "uint32_t",
        IntTy::I64 => "uint64_t",
        IntTy::Isize => "size_t",
        other => c_int_type(other),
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
        Ty::Char => Some("uint32_t".into()),
        Ty::String => Some("and_string".into()),
        Ty::Formatter => Some("and_out".into()),
        Ty::Struct(s) => Some(struct_c_name(p, s)),
        Ty::Tuple(t) => Some(format!("{}_tuple{}", prefix(p), t)),
        Ty::Array(a) => {
            c_type(p, p.arrays[a as usize].0)?;
            Some(format!("{}_arr{}", prefix(p), a))
        }
        Ty::Slice(s) => {
            c_type(p, p.slices[s as usize])?;
            Some(format!("{}_slice{}", prefix(p), s))
        }
        Ty::Boxed(b) => {
            Some(format!("{} *", c_type(p, p.boxes[b as usize]).unwrap_or_else(|| "char".into())))
        }
        Ty::Enum(e) => Some(match p.enums[e as usize].generic {
            // Instances of `Option`/`Result` are numbered.
            Some(_) => format!("{}_enum{}", prefix(p), e),
            None => {
                let name = &p.enums[e as usize].name;
                format!("{}_E{}{}", prefix(p), name.len(), sanitize(name))
            }
        }),
        Ty::Fn(f) => Some(format!("{}_fn{}", prefix(p), f)),
        Ty::Ref(r) | Ty::Ptr(r) => {
            Some(format!("{} *", c_type(p, p.refs[r as usize].0).unwrap_or_else(|| "char".into())))
        }
        Ty::Unit | Ty::Never => None,
        Ty::Param(_) | Ty::Infer(_) | Ty::Error => unreachable!("unresolved type reached the C emitter"),
    }
}

/// Whether a type contains no inference variables or errors (entries of
/// the type tables created during inference may not).
fn is_concrete(p: &Program, t: Ty) -> bool {
    match t {
        Ty::Param(_) | Ty::Infer(_) | Ty::Error => false,
        Ty::Struct(s) if p.structs[s as usize].template => false,
        Ty::Enum(e) if p.enums[e as usize].template => false,
        Ty::Tuple(id) => p.tuples[id as usize].iter().all(|&e| is_concrete(p, e)),
        Ty::Array(a) => is_concrete(p, p.arrays[a as usize].0),
        Ty::Slice(s) => is_concrete(p, p.slices[s as usize]),
        Ty::Boxed(b) => is_concrete(p, p.boxes[b as usize]),
        Ty::Ref(r) | Ty::Ptr(r) => is_concrete(p, p.refs[r as usize].0),
        Ty::Fn(f) => {
            let ft = &p.fn_types[f as usize];
            is_concrete(p, ft.ret) && ft.params.iter().all(|&(_, t)| is_concrete(p, t))
        }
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
fn c_init(p: &Program, t: Ty, v: &Value) -> Option<String> {
    Some(match (t, v) {
        (Ty::Int(i), Value::Int(x)) => c_int_literal(*x, i),
        (Ty::Char, Value::Int(x)) => format!("((uint32_t){}U)", x),
        (Ty::Float(f), Value::Float(x)) => c_float_literal(*x, f),
        (Ty::Bool, Value::Bool(b)) => b.to_string(),
        (Ty::Str, Value::Str(s)) => format!("{{ (const uint8_t *){}, {} }}", c_string(s.as_bytes()), s.len()),
        (Ty::Unit | Ty::Never, _) => return None,
        (Ty::Array(a), Value::Agg(vals)) => {
            let et = p.arrays[a as usize].0;
            let parts: Vec<String> = vals.iter().filter_map(|x| c_init(p, et, x)).collect();
            if parts.is_empty() {
                "{ { 0 } }".to_string()
            } else {
                format!("{{ {{ {} }} }}", parts.join(", "))
            }
        }
        (Ty::Struct(_) | Ty::Tuple(_), Value::Agg(vals)) => {
            let parts: Vec<String> =
                vals.iter().enumerate().filter_map(|(i, x)| c_init(p, p.field_ty(t, i as u32), x)).collect();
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
                    c_init(p, variant_field_ty(p, e, *v, i as u32), x).map(|c| format!(".f{} = {}", i, c))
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

/// A C literal for a pattern constant of an integer or `char` type.
fn c_pat_literal(v: i128, t: Ty) -> String {
    match t {
        Ty::Char => format!("((uint32_t){}U)", v),
        t => c_int_literal(v, int_ty(t)),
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

/// The C initializer of a format spec.
fn c_fmt(s: &FmtSpec) -> String {
    format!(
        "(and_fmt){{ {}U, {}, {}, {}, {}, {}, {}, '{}' }}",
        s.fill as u32,
        match s.align {
            Some(c) => format!("'{}'", c),
            None => "0".into(),
        },
        s.plus,
        s.alt,
        s.zero,
        s.width.map(|w| w as i64).unwrap_or(-1),
        s.precision.map(|w| w as i64).unwrap_or(-1),
        if s.kind == 'E' { 'e' } else { s.kind }
    )
}

/// The types that need drop functions, numbered in order of first use.
#[derive(Default)]
struct Glue {
    types: Vec<Ty>,
    index: HashMap<Ty, usize>,
    unicode: bool,
}

impl Glue {
    fn name(&mut self, p: &Program, t: Ty) -> String {
        let n = self.types.len();
        let i = *self.index.entry(t).or_insert(n);
        if i == n {
            self.types.push(t);
        }
        format!("{}_drop{}", prefix(p), i)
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

/// `lv!(self.lvalue(p))`: the lvalue, or `Val::Never` if an index diverges.
macro_rules! lv {
    ($e:expr) => {
        match $e {
            Some(x) => x,
            None => return Val::Never,
        }
    };
}

type Path = Vec<u32>;

/// Parts of a temporary that are not destroyed with it: they were moved
/// into pattern bindings.
#[derive(Clone)]
enum Except {
    None,
    Static(Vec<Path>),
    /// Selected at run time by the arm that matched (`sel` holds its
    /// index, or -1 if none did).
    Dynamic(String, Vec<Vec<Path>>),
}

#[derive(Clone)]
struct TempDrop {
    val: String,
    ty: Ty,
    except: Except,
}

#[derive(Clone)]
enum Frame {
    /// A block (or the bindings of an `if`, `while` iteration or match
    /// arm): owned locals in declaration order and registered `defer`s.
    Scope {
        locals: Vec<LocalId>,
        defers: Vec<Rc<Block>>,
    },
    /// Temporaries of the current statement, destroyed at its end.
    Temps(Vec<TempDrop>),
    Loop(usize),
}

#[derive(Clone)]
enum Step {
    Defer(Rc<Block>),
    Local(LocalId),
    Temp(TempDrop),
}

/// How a formatted value is written.
#[derive(Clone, Copy)]
enum Mode {
    Display,
    Debug,
    Spec(FmtSpec),
    /// A user `fmt` function.
    User(usize),
}

struct FnEmitter<'a> {
    prog: &'a Program,
    func: &'a Function,
    strings: &'a HashMap<String, usize>,
    glue: &'a RefCell<Glue>,
    out: String,
    indent: usize,
    tmp: usize,
    /// Result temporary of each `loop` whose `break` carries a value.
    loop_result: Vec<Option<String>>,
    /// The label number of each loop's current emission (a `defer` body
    /// is emitted at every exit of its scope).
    loop_label: Vec<usize>,
    frames: Vec<Frame>,
    /// Drop flags of the parts of locals that may be moved.
    path_flags: HashMap<LocalId, Vec<(Path, String)>>,
    /// In a closure's C function: the captured locals and their slots in
    /// the environment.
    captures: HashMap<LocalId, usize>,
    /// Closure functions and thunks generated so far.
    lifted: &'a RefCell<Lifted>,
    /// Declarations at the top of the C function (closure environments,
    /// which must outlive the C block that creates the closure).
    top: String,
    /// The function's (or closure's) result may borrow its parameters, so
    /// borrowed parameters are pointers.
    ret_borrows: bool,
}

/// C functions lifted out of the program's functions ([abi.closure]).
#[derive(Default)]
struct Lifted {
    protos: String,
    defs: String,
    count: usize,
    /// Functions used as values: each gets a thunk with the closure
    /// calling convention.
    thunks: Vec<usize>,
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

    fn label(&mut self) -> String {
        self.tmp += 1;
        format!("m{}", self.tmp)
    }

    fn needs_drop(&self, t: Ty) -> bool {
        self.prog.needs_drop(t)
    }

    /// Declares a temporary initialized with `init` and returns its name.
    fn bind(&mut self, ty: Ty, init: &str) -> Val {
        match c_type(self.prog, ty) {
            Some(ct) => {
                let t = self.temp();
                // Values that are destroyed or addressed are not `const`.
                let constant = !self.needs_drop(ty) && !matches!(ty, Ty::Array(_));
                if constant && ct.ends_with('*') {
                    // A constant pointer, not a pointer to constant data.
                    self.line(&format!("{}const {} = {};", ct, t, init));
                } else {
                    let q = if constant { "const " } else { "" };
                    self.line(&format!("{}{} {} = {};", q, ct, t, init));
                }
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

    /// Locals held as C pointers: `mut` parameters, `ref` bindings and
    /// loop variables, and borrowed array parameters.
    fn is_ptr_local(&self, id: LocalId) -> bool {
        let l = &self.func.locals[id];
        l.kind == LocalKind::Ref(true)
            || l.kind == LocalKind::Ref(false)
            || param_by_pointer(l.kind, l.ty, self.ret_borrows)
    }

    /// Whether the local owns its value (and has a drop flag).
    fn owned(&self, id: LocalId) -> bool {
        if self.captures.contains_key(&id) {
            return false;
        }
        let l = &self.func.locals[id];
        matches!(l.kind, LocalKind::Const | LocalKind::Var | LocalKind::Param(ParamMode::Take))
            && self.needs_drop(l.ty)
    }

    fn flag(&self, id: LocalId) -> String {
        format!("d{}", id)
    }

    /// The C lvalue of a local.
    fn root(&self, id: LocalId) -> String {
        if let Some(&k) = self.captures.get(&id) {
            let ct = c_type(self.prog, self.func.locals[id].ty).unwrap();
            return format!("(*({} *)envp[{}])", ct, k);
        }
        if self.is_ptr_local(id) {
            format!("(*{})", self.local_name(id))
        } else {
            self.local_name(id)
        }
    }

    /// The C lvalue of a place, and its type. Emits the bounds checks of its
    /// indices; None if an index expression diverges.
    fn lvalue(&mut self, p: &Place) -> Option<(String, Ty)> {
        let (mut s, mut t) = match p.root {
            Root::Local(id) => (self.root(id), self.func.locals[id].ty),
            Root::Static(i) => (static_c_name(self.prog, i), self.prog.statics[i].ty),
        };
        for pr in &p.path {
            match pr {
                Proj::Field(i) => {
                    s = format!("{}.{}", s, field_c_name(self.prog, t, *i));
                    t = self.prog.field_ty(t, *i);
                }
                Proj::Index(idx, loc) => {
                    let i = match self.expr(idx) {
                        Val::C(c) => c,
                        _ => return None,
                    };
                    let (ptr, len) = self.seq_parts(&s, t);
                    let k = self.temp();
                    let at = self.loc_c(loc);
                    self.line(&format!("const size_t {} = and_index({}, {}, {});", k, i, len, at));
                    s = format!("{}[{}]", ptr, k);
                    t = self.prog.proj_ty(t, pr);
                }
                Proj::Deref => {
                    s = format!("(*{})", s);
                    t = self.prog.proj_ty(t, pr);
                }
            }
        }
        Some((s, t))
    }

    fn elem_ty(&self, t: Ty) -> Ty {
        match t {
            Ty::Array(a) => self.prog.arrays[a as usize].0,
            Ty::Slice(s) => self.prog.slices[s as usize],
            Ty::Struct(s) => match self.prog.structs[s as usize].fields[0].ty {
                Ty::Ptr(r) => self.prog.refs[r as usize].0,
                other => unreachable!("list data of type {:?}", other),
            },
            other => unreachable!("elements of {:?}", other),
        }
    }

    /// The element pointer and length of an array or slice lvalue.
    fn seq_parts(&self, lv: &str, t: Ty) -> (String, String) {
        match t {
            Ty::Array(a) => (format!("{}.a", lv), format!("(size_t){}", self.prog.arrays[a as usize].1)),
            Ty::Slice(_) => (format!("{}.ptr", lv), format!("{}.len", lv)),
            Ty::Struct(_) => (
                format!("{}.{}", lv, field_c_name(self.prog, t, 0)),
                format!("{}.{}", lv, field_c_name(self.prog, t, 1)),
            ),
            other => unreachable!("sequence of type {:?}", other),
        }
    }

    /// A pointer to a place, for a `mut` argument or a `ref` binding.
    fn pointer(&mut self, p: &Place) -> Option<String> {
        if let (Root::Local(id), true) = (p.root, p.path.is_empty()) {
            if self.is_ptr_local(id) && !self.captures.contains_key(&id) {
                return Some(self.local_name(id));
            }
        }
        let (lv, t) = self.lvalue(p)?;
        match c_type(self.prog, t) {
            Some(ct) => Some(format!("({} *)&{}", ct, lv)),
            // A `()` place has no storage; nothing reads the pointer.
            None => Some("NULL".into()),
        }
    }

    /// A pointer to a value: the place itself, or a copy of a temporary.
    fn addr_of(&mut self, e: &Expr) -> Val {
        if let Some(p) = place_of(e) {
            return match self.pointer(&p) {
                Some(s) => Val::C(s),
                None => Val::Never,
            };
        }
        let v = v!(self.expr(e));
        let ct = c_type(self.prog, e.ty).unwrap();
        let t = self.temp();
        self.line(&format!("{} {} = {};", ct, t, v));
        Val::C(format!("&{}", t))
    }

    /// The element pointer and length of an array or slice value, without
    /// copying an array place.
    fn seq_view(&mut self, e: &Expr) -> Option<(String, String)> {
        if let Some(p) = place_of(e) {
            let (lv, t) = self.lvalue(&p)?;
            return Some(self.seq_parts(&lv, t));
        }
        let v = match self.expr(e) {
            Val::C(c) => c,
            _ => return None,
        };
        let ct = c_type(self.prog, e.ty).unwrap();
        let t = self.temp();
        self.line(&format!("{} {} = {};", ct, t, v));
        Some(self.seq_parts(&t, e.ty))
    }

    // ------------------------------------------------------------ frames

    fn push_scope(&mut self) -> usize {
        let d = self.frames.len();
        self.frames.push(Frame::Scope { locals: Vec::new(), defers: Vec::new() });
        d
    }

    fn push_temps(&mut self) -> usize {
        let d = self.frames.len();
        self.frames.push(Frame::Temps(Vec::new()));
        d
    }

    /// Adds an owned local to the innermost scope.
    fn scope_add(&mut self, id: LocalId) {
        if !self.owned(id) {
            return;
        }
        for f in self.frames.iter_mut().rev() {
            if let Frame::Scope { locals, .. } = f {
                locals.push(id);
                return;
            }
        }
        unreachable!("no scope frame");
    }

    fn register_temp(&mut self, t: TempDrop) {
        if !self.needs_drop(t.ty) {
            return;
        }
        for f in self.frames.iter_mut().rev() {
            if let Frame::Temps(ts) = f {
                ts.push(t);
                return;
            }
        }
        unreachable!("no temporaries frame");
    }

    /// The cleanup of the frames from `from` up, innermost first.
    fn steps(&self, from: usize) -> Vec<Step> {
        let mut out = Vec::new();
        for f in self.frames[from..].iter().rev() {
            match f {
                Frame::Scope { locals, defers } => {
                    out.extend(defers.iter().rev().map(|d| Step::Defer(d.clone())));
                    out.extend(locals.iter().rev().map(|&l| Step::Local(l)));
                }
                Frame::Temps(ts) => out.extend(ts.iter().rev().cloned().map(Step::Temp)),
                Frame::Loop(_) => {}
            }
        }
        out
    }

    fn run_steps(&mut self, steps: Vec<Step>) {
        for s in steps {
            match s {
                Step::Defer(b) => {
                    self.line("{");
                    self.indent += 1;
                    self.block(&b);
                    self.indent -= 1;
                    self.line("}");
                }
                Step::Local(id) => self.drop_local(id),
                Step::Temp(t) => self.drop_temp(&t),
            }
        }
    }

    /// Leaves the frames from `depth` up normally.
    fn close(&mut self, depth: usize) {
        let steps = self.steps(depth);
        // A `defer` body may register its own frames; it sees the frames
        // being closed (they are still live while it runs).
        self.run_steps(steps);
        self.frames.truncate(depth);
    }

    /// The cleanup for a jump out of the frames above loop `id` (all
    /// frames for `return`).
    fn unwind(&mut self, target: Option<usize>) {
        let from = match target {
            None => 0,
            Some(id) => {
                self.frames.iter().rposition(|f| matches!(f, Frame::Loop(l) if *l == id)).expect("loop frame")
                    + 1
            }
        };
        let steps = self.steps(from);
        self.run_steps(steps);
    }

    // ------------------------------------------------------------- drops

    fn drop_value(&mut self, lv: &str, ty: Ty) {
        if !self.needs_drop(ty) {
            return;
        }
        let g = self.glue.borrow_mut().name(self.prog, ty);
        self.line(&format!("{}(&{});", g, lv));
    }

    /// Destroys the value at `lv` (the part at `path` of a value), except
    /// the parts listed in `rules` with no flag, and the parts listed with
    /// a flag only if the flag is set.
    fn drop_at(&mut self, lv: &str, ty: Ty, path: &mut Path, rules: &[(Path, Option<String>)]) {
        if !self.needs_drop(ty) {
            return;
        }
        if let Some((_, f)) = rules.iter().find(|(p, _)| p == path) {
            match f {
                None => return,
                Some(flag) => {
                    let flag = flag.clone();
                    self.line(&format!("if ({}) {{", flag));
                    self.indent += 1;
                    let rest: Vec<(Path, Option<String>)> =
                        rules.iter().filter(|(p, _)| p != path).cloned().collect();
                    self.drop_parts(lv, ty, path, &rest);
                    self.indent -= 1;
                    self.line("}");
                    return;
                }
            }
        }
        self.drop_parts(lv, ty, path, rules);
    }

    fn drop_parts(&mut self, lv: &str, ty: Ty, path: &mut Path, rules: &[(Path, Option<String>)]) {
        let deeper = rules.iter().any(|(p, _)| p.len() > path.len() && p[..path.len()] == path[..]);
        if !deeper {
            self.drop_value(lv, ty);
            return;
        }
        match ty {
            Ty::Struct(_) | Ty::Tuple(_) => {
                let n = match ty {
                    Ty::Struct(s) => self.prog.structs[s as usize].fields.len(),
                    Ty::Tuple(t) => self.prog.tuples[t as usize].len(),
                    _ => unreachable!(),
                };
                for i in 0..n as u32 {
                    let ft = self.prog.field_ty(ty, i);
                    let flv = format!("{}.{}", lv, field_c_name(self.prog, ty, i));
                    path.push(i);
                    self.drop_at(&flv, ft, path, rules);
                    path.pop();
                }
            }
            Ty::Enum(e) => {
                // Moved payload fields belong to one variant (the one the
                // pattern matched).
                let mut variants: Vec<u32> = rules
                    .iter()
                    .filter(|(p, _)| p.len() > path.len() && p[..path.len()] == path[..])
                    .map(|(p, _)| decode_variant_field(p[path.len()]).0)
                    .collect();
                variants.sort();
                variants.dedup();
                let def = &self.prog.enums[e as usize];
                let tag_ty = def.tag_ty;
                for (k, &v) in variants.iter().enumerate() {
                    let tag = c_int_literal(def.variants[v as usize].tag, tag_ty);
                    let kw = if k == 0 { "if" } else { "} else if" };
                    self.line(&format!("{} ({}.tag == {}) {{", kw, lv, tag));
                    self.indent += 1;
                    let nf = self.prog.enums[e as usize].variants[v as usize].fields.len() as u32;
                    for f in 0..nf {
                        let ft = variant_field_ty(self.prog, e, v, f);
                        let flv = format!("{}.u.v{}.f{}", lv, v, f);
                        path.push(crate::ir::variant_field(v, f));
                        self.drop_at(&flv, ft, path, rules);
                        path.pop();
                    }
                    self.indent -= 1;
                }
                self.line("} else {");
                self.indent += 1;
                self.drop_value(lv, ty);
                self.indent -= 1;
                self.line("}");
            }
            _ => self.drop_value(lv, ty),
        }
    }

    fn drop_local(&mut self, id: LocalId) {
        let ty = self.func.locals[id].ty;
        let flag = self.flag(id);
        let rules: Vec<(Path, Option<String>)> = self
            .path_flags
            .get(&id)
            .map(|v| v.iter().map(|(p, f)| (p.clone(), Some(f.clone()))).collect())
            .unwrap_or_default();
        let lv = self.root(id);
        self.line(&format!("if ({}) {{", flag));
        self.indent += 1;
        self.line(&format!("{} = false;", flag));
        self.drop_at(&lv, ty, &mut Vec::new(), &rules);
        self.indent -= 1;
        self.line("}");
    }

    fn drop_temp(&mut self, t: &TempDrop) {
        match &t.except {
            Except::None => self.drop_value(&t.val, t.ty),
            Except::Static(paths) => {
                let rules: Vec<(Path, Option<String>)> = paths.iter().map(|p| (p.clone(), None)).collect();
                self.drop_at(&t.val, t.ty, &mut Vec::new(), &rules);
            }
            Except::Dynamic(sel, arms) => {
                let mut first = true;
                for (k, paths) in arms.iter().enumerate() {
                    if paths.is_empty() {
                        continue;
                    }
                    let kw = if first { "if" } else { "} else if" };
                    first = false;
                    self.line(&format!("{} ({} == {}) {{", kw, sel, k));
                    self.indent += 1;
                    let rules: Vec<(Path, Option<String>)> =
                        paths.iter().map(|p| (p.clone(), None)).collect();
                    self.drop_at(&t.val, t.ty, &mut Vec::new(), &rules);
                    self.indent -= 1;
                }
                if first {
                    self.drop_value(&t.val, t.ty);
                } else {
                    self.line("} else {");
                    self.indent += 1;
                    self.drop_value(&t.val, t.ty);
                    self.indent -= 1;
                    self.line("}");
                }
            }
        }
    }

    /// A local (or part of one) was initialized.
    fn init_place(&mut self, p: &Place) {
        let Root::Local(id) = p.root else { return };
        if !self.owned(id) || !p.is_fields_only() {
            return;
        }
        let path = p.field_prefix();
        if path.is_empty() {
            let f = self.flag(id);
            self.line(&format!("{} = true;", f));
        }
        let flags: Vec<String> = self
            .path_flags
            .get(&id)
            .map(|v| {
                v.iter()
                    .filter(|(q, _)| q.len() >= path.len() && q[..path.len()] == path[..])
                    .map(|(_, f)| f.clone())
                    .collect()
            })
            .unwrap_or_default();
        for f in flags {
            self.line(&format!("{} = true;", f));
        }
    }

    /// A local (or part of one) was moved out of.
    fn moved(&mut self, p: &Place) {
        let Root::Local(id) = p.root else { return };
        if !self.owned(id) {
            return;
        }
        let path = p.field_prefix();
        if path.is_empty() {
            let f = self.flag(id);
            self.line(&format!("{} = false;", f));
            return;
        }
        let flag =
            self.path_flags.get(&id).and_then(|v| v.iter().find(|(q, _)| *q == path)).map(|(_, f)| f.clone());
        if let Some(f) = flag {
            self.line(&format!("{} = false;", f));
        }
    }

    // ---------------------------------------------------------- patterns

    /// A statement for a match that no arm matched: a compiler bug, since
    /// matches are checked to be exhaustive.
    fn internal_panic(&self, line: u32, col: u32) -> String {
        format!("and_panic(\"internal compiler error: no match arm matched\", AND_FILE, {}, {});", line, col)
    }

    /// Emits code that tests `val` (a C expression without side effects, of
    /// type `ty`) against `pat`, jumping to `fail` if it does not match and
    /// assigning the pattern's bindings otherwise. Returns whether a jump
    /// to `fail` was emitted.
    #[allow(clippy::too_many_lines)] // size debt: split this function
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
                let lit = c_pat_literal(*i, ty);
                test(self, format!("{} == {}", val, lit))
            }
            Pat::Range(lo, hi) => {
                let (min, max) = match ty {
                    Ty::Char => (0, 0x10FFFF),
                    t => (int_ty(t).min(), int_ty(t).max()),
                };
                let mut conds = Vec::new();
                if *lo > min {
                    conds.push(format!("{} >= {}", val, c_pat_literal(*lo, ty)));
                }
                if *hi < max {
                    conds.push(format!("{} <= {}", val, c_pat_literal(*hi, ty)));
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

    /// The owned, needs-drop bindings of a pattern and their paths.
    fn owned_binds(&self, pat: &Pat) -> Vec<(LocalId, Path)> {
        let mut binds = Vec::new();
        pat_binds(pat, &mut Vec::new(), &mut binds);
        binds.retain(|(id, _)| self.owned(*id));
        binds
    }

    /// After a pattern matched an owned value: the bindings own their parts.
    fn bound(&mut self, binds: &[(LocalId, Path)]) {
        for (id, _) in binds {
            let f = self.flag(*id);
            self.line(&format!("{} = true;", f));
            self.scope_add(*id);
        }
    }

    /// The matched value of a `match` or `is`: a place is matched in place;
    /// any other value is held in a variable. Also returns whether the
    /// bindings own the parts they bind.
    fn scrutinee(&mut self, x: &Expr, moves: bool) -> Option<(String, Ty, Option<Place>)> {
        if let Some(p) = place_of(x) {
            let (lv, t) = self.lvalue(&p)?;
            return Some((lv, t, Some(p)));
        }
        match self.expr(x) {
            Val::C(c) => {
                let _ = moves;
                if self.needs_drop(x.ty) {
                    let t = self.temp();
                    self.line(&format!("{} {} = {};", c_type(self.prog, x.ty).unwrap(), t, c));
                    Some((t, x.ty, None))
                } else {
                    Some((c, x.ty, None))
                }
            }
            Val::Unit => Some((String::new(), x.ty, None)),
            Val::Never => None,
        }
    }

    /// After a pattern matched a place and moved parts out of it.
    fn moved_parts(&mut self, place: &Place, binds: &[(LocalId, Path)]) {
        for (_, path) in binds {
            let mut part = place.clone();
            part.path.extend(path.iter().map(|&i| Proj::Field(i)));
            self.moved(&part);
        }
    }

    #[allow(clippy::excessive_nesting, clippy::too_many_lines)] // size debt: split this function
    fn match_code(&mut self, e: &Expr, scrut: &Expr, arms: &[Arm], moves: bool) -> Val {
        let Some((val, st, place)) = self.scrutinee(scrut, moves) else { return Val::Never };
        let owned = place.is_none() || moves;
        let binds: Vec<Vec<(LocalId, Path)>> =
            arms.iter().map(|a| if owned { self.owned_binds(&a.pat) } else { Vec::new() }).collect();
        let sel = if place.is_none() && self.needs_drop(st) {
            let s = self.temp();
            self.line(&format!("int {} = -1;", s));
            let paths = binds.iter().map(|b| b.iter().map(|(_, p)| p.clone()).collect()).collect();
            self.register_temp(TempDrop {
                val: val.clone(),
                ty: st,
                except: Except::Dynamic(s.clone(), paths),
            });
            Some(s)
        } else {
            None
        };
        let result = self.result_var(e.ty);
        let end = self.label();
        let mut reaches_end = false;
        for (k, arm) in arms.iter().enumerate() {
            let fail = self.label();
            self.line("{");
            self.indent += 1;
            let depth = self.push_scope();
            let mut may_fail = self.pat_code(&arm.pat, &val, st, &fail);
            let mut diverges = false;
            if let Some(g) = &arm.guard {
                let td = self.push_temps();
                match self.expr(g) {
                    Val::C(c) => {
                        self.close(td);
                        self.line(&format!("if (!{}) goto {};", c, fail));
                        may_fail = true;
                    }
                    _ => diverges = true,
                }
            }
            if !diverges {
                if let Some(s) = &sel {
                    let s = s.clone();
                    self.line(&format!("{} = {};", s, k));
                }
                self.bound(&binds[k]);
                if let Some(p) = &place {
                    if moves {
                        let p = p.clone();
                        self.moved_parts(&p, &binds[k]);
                    }
                }
                let td = self.push_temps();
                match self.expr(&arm.body) {
                    Val::C(c) => {
                        if let Some(r) = &result {
                            self.line(&format!("{} = {};", r, c));
                        }
                        self.close(depth);
                        self.line(&format!("goto {};", end));
                        reaches_end = true;
                    }
                    Val::Unit => {
                        self.close(depth);
                        self.line(&format!("goto {};", end));
                        reaches_end = true;
                    }
                    Val::Never => {}
                }
                let _ = td;
            }
            self.frames.truncate(depth);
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

    // -------------------------------------------------------- formatting

    /// Evaluates the values of a formatted message, in order: (type, C
    /// value, mode). The whole message is computed before anything is
    /// written ([lex.literal.interp]), so a panic while computing a value
    /// writes nothing. None if a value diverges.
    fn eval_parts(&mut self, parts: &[FmtPart]) -> Option<Vec<(Ty, String, Mode)>> {
        let mut values = Vec::new();
        for p in parts {
            let (x, mode) = match p {
                FmtPart::Text(s) => {
                    values.push((Ty::Str, self.str_const(s), Mode::Display));
                    continue;
                }
                FmtPart::Value(x) => (x, Mode::Display),
                FmtPart::Debug(x) => (x, Mode::Debug),
                FmtPart::Spec(x, s) => (x, Mode::Spec(*s)),
                FmtPart::User(x, f, _) => (x, Mode::User(*f)),
            };
            let v = match self.expr(x) {
                Val::C(c) => c,
                Val::Unit => String::new(),
                Val::Never => return None,
            };
            values.push((x.ty, v, mode));
        }
        Some(values)
    }

    fn write_values(&mut self, out: &str, values: Vec<(Ty, String, Mode)>) {
        for (ty, v, mode) in values {
            if let Mode::User(f) = mode {
                // `fmt(self, mut f: Formatter)`: the formatter by pointer.
                let o = self.temp();
                let name = mangle(self.prog, &self.prog.fns[f].name);
                let arg = if c_type(self.prog, ty).is_some() { format!("{}, ", v) } else { String::new() };
                self.line(&format!("{{ and_out {} = {}; (void){}({}&{}); }}", o, out, name, arg, o));
                continue;
            }
            let call = match (ty, mode) {
                (_, Mode::Spec(s)) => {
                    let f = c_fmt(&s);
                    match ty {
                        Ty::Int(t) if t.signed() && !matches!(s.kind, 'x' | 'X' | 'o' | 'b') => {
                            format!("and_fmt_i64({}, &{}, (int64_t){});", out, f, v)
                        }
                        Ty::Int(t) => {
                            format!("and_fmt_u64({}, &{}, (uint64_t)({}){});", out, f, c_uint_type(t), v)
                        }
                        Ty::Float(ft) => {
                            format!("and_fmt_float({}, &{}, (double){}, {});", out, f, v, ft == FloatTy::F32)
                        }
                        Ty::Str => format!("and_fmt_str({}, &{}, {});", out, f, v),
                        Ty::String => format!("and_fmt_str({}, &{}, and_string_as_str({}));", out, f, v),
                        Ty::Bool => format!("and_fmt_bool({}, &{}, {});", out, f, v),
                        Ty::Char => format!("and_fmt_char({}, &{}, {});", out, f, v),
                        t => unreachable!("formatting a value of type {:?}", t),
                    }
                }
                (Ty::Str, Mode::Display) => format!("and_write_str({}, {});", out, v),
                (Ty::Str, _) => format!("and_write_debug_str({}, {});", out, v),
                (Ty::String, Mode::Display) => format!("and_write_str({}, and_string_as_str({}));", out, v),
                (Ty::String, _) => format!("and_write_debug_str({}, and_string_as_str({}));", out, v),
                (Ty::Char, Mode::Display) => format!("and_write_char({}, {});", out, v),
                (Ty::Char, _) => format!("and_write_debug_char({}, {});", out, v),
                (Ty::Bool, _) => format!("and_write_bool({}, {});", out, v),
                (Ty::Int(t), _) if t.signed() => format!("and_write_i64({}, (int64_t){});", out, v),
                (Ty::Int(_), _) => format!("and_write_u64({}, (uint64_t){});", out, v),
                (Ty::Float(FloatTy::F64), Mode::Display) => format!("and_write_f64({}, {});", out, v),
                (Ty::Float(FloatTy::F32), Mode::Display) => format!("and_write_f32({}, {});", out, v),
                (Ty::Float(FloatTy::F64), _) => format!("and_write_debug_f64({}, {});", out, v),
                (Ty::Float(FloatTy::F32), _) => format!("and_write_debug_f32({}, {});", out, v),
                (t, _) => unreachable!("formatting a value of type {:?}", t),
            };
            self.line(&call);
        }
    }

    /// A message with user `fmt` parts is formatted into a string first:
    /// user code may panic, and the message is written whole or not at all
    /// ([lex.literal.interp]). The string is the message's only part.
    fn buffer_user_parts(&mut self, values: Vec<(Ty, String, Mode)>) -> Vec<(Ty, String, Mode)> {
        if !values.iter().any(|(_, _, m)| matches!(m, Mode::User(_))) {
            return values;
        }
        let t = self.temp();
        self.line(&format!("and_string {} = and_string_new();", t));
        self.write_values(&format!("((and_out){{0, &{}}})", t), values);
        self.register_temp(TempDrop { val: t.clone(), ty: Ty::String, except: Except::None });
        vec![(Ty::String, t, Mode::Display)]
    }

    fn loc_args(&self, e: &Expr) -> String {
        self.loc_c(&e.loc)
    }

    /// The location arguments of a runtime check. In the standard library
    /// it is the user code's call into the library (`and_caller`).
    fn loc_c(&self, loc: &crate::ir::Loc) -> String {
        if self.func.std {
            "AND_FILE, and_caller.line, and_caller.col".into()
        } else {
            format!("AND_FILE, {}, {}", loc.line, loc.col)
        }
    }

    fn str_const(&self, s: &str) -> String {
        format!("and_str_{}", self.strings[s])
    }

    /// `Some(v)` / `None` of an `Option` type.
    fn opt(&self, t: Ty, v: Option<&str>) -> String {
        let Ty::Enum(e) = t else { unreachable!("option of a non-enum type") };
        let def = &self.prog.enums[e as usize];
        let ct = c_type(self.prog, t).unwrap();
        match v {
            None => format!("({}){{ .tag = {} }}", ct, c_int_literal(def.variants[0].tag, def.tag_ty)),
            Some(v) => format!(
                "({}){{ .tag = {}, .u.v1 = {{ .f0 = {} }} }}",
                ct,
                c_int_literal(def.variants[1].tag, def.tag_ty),
                v
            ),
        }
    }

    // -------------------------------------------------------- statements

    fn block(&mut self, b: &Block) -> Val {
        let depth = self.push_scope();
        for s in &b.stmts {
            if let Val::Never = self.stmt(s) {
                self.frames.truncate(depth);
                return Val::Never;
            }
        }
        let v = match &b.tail {
            Some(t) => {
                let td = self.push_temps();
                let v = self.expr(t);
                if !matches!(v, Val::Never) {
                    self.close(td);
                }
                v
            }
            None => Val::Unit,
        };
        if let Val::Never = v {
            self.frames.truncate(depth);
            return Val::Never;
        }
        self.close(depth);
        v
    }

    fn stmt(&mut self, s: &Stmt) -> Val {
        if let Stmt::Defer(b) = s {
            for f in self.frames.iter_mut().rev() {
                if let Frame::Scope { defers, .. } = f {
                    defers.push(Rc::new(b.clone()));
                    break;
                }
            }
            return Val::Unit;
        }
        let depth = self.push_temps();
        let v = self.stmt_inner(s);
        if !matches!(v, Val::Never) {
            self.close(depth);
        }
        self.frames.truncate(depth);
        v
    }

    #[allow(clippy::too_many_lines)] // size debt: split this function
    fn stmt_inner(&mut self, s: &Stmt) -> Val {
        match s {
            // A destructuring binding: the pattern always matches.
            Stmt::Expr(Expr { kind: ExprKind::Is(x, pat, moves), loc, .. }) => {
                let Some((val, ty, place)) = self.scrutinee(x, *moves) else { return Val::Never };
                let owned = place.is_none() || *moves;
                let binds = if owned { self.owned_binds(pat) } else { Vec::new() };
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
                self.bound(&binds);
                match &place {
                    Some(p) => self.moved_parts(p, &binds),
                    None => {
                        let paths = binds.iter().map(|(_, p)| p.clone()).collect();
                        self.register_temp(TempDrop { val, ty, except: Except::Static(paths) });
                    }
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
                    match &value {
                        Some(v) => self.line(&format!("{} {} = {};", ct, name, v)),
                        None => self.line(&format!("{} {};", ct, name)),
                    }
                }
                if self.owned(*id) {
                    if value.is_some() {
                        self.init_place(&Place::local(*id));
                    } else {
                        let f = self.flag(*id);
                        self.line(&format!("{} = false;", f));
                    }
                    self.scope_add(*id);
                }
                Val::Unit
            }
            Stmt::LetRef(id, p) => {
                let ty = self.func.locals[*id].ty;
                if let Some(ct) = c_type(self.prog, ty) {
                    let ptr = lv!(self.pointer(p));
                    let name = self.local_name(*id);
                    self.line(&format!("{} *{} = {};", ct, name, ptr));
                }
                Val::Unit
            }
            Stmt::Assign(p, e) => {
                let v = v!(self.expr(e));
                let (place, ty) = lv!(self.lvalue(p));
                if c_type(self.prog, ty).is_none() {
                    return Val::Unit;
                }
                // The old value is destroyed after the new one is computed.
                if self.needs_drop(ty) {
                    match p.root {
                        Root::Local(id) if self.owned(id) && p.is_fields_only() => {
                            let rules: Vec<(Path, Option<String>)> = self
                                .path_flags
                                .get(&id)
                                .map(|v| v.iter().map(|(q, f)| (q.clone(), Some(f.clone()))).collect())
                                .unwrap_or_default();
                            let f = self.flag(id);
                            self.line(&format!("if ({}) {{", f));
                            self.indent += 1;
                            self.drop_at(&place, ty, &mut p.field_prefix(), &rules);
                            self.indent -= 1;
                            self.line("}");
                        }
                        _ => self.drop_value(&place, ty),
                    }
                }
                self.line(&format!("{} = {};", place, v));
                self.init_place(p);
                Val::Unit
            }
            Stmt::CompoundAssign(p, op, e, loc) => {
                let v = v!(self.expr(e));
                let (place, ty) = lv!(self.lvalue(p));
                let loc_args = self.loc_c(loc);
                let r = self.binary_op(*op, ty, e.ty, &place, &v, &loc_args);
                self.line(&format!("{} = {};", place, r));
                Val::Unit
            }
            Stmt::Defer(_) => unreachable!("handled by stmt"),
        }
    }

    /// A closure value: its environment (pointers to the captured locals)
    /// and a C function lifted from its body ([abi.closure]).
    #[allow(clippy::too_many_lines)] // size debt: split this function
    fn closure(
        &mut self,
        e: &Expr,
        params: &[LocalId],
        body: &Expr,
        captures: &[(LocalId, bool)],
        locals: (usize, usize),
    ) -> Val {
        let prog = self.prog;
        let func = self.func;
        let caps: Vec<LocalId> =
            captures.iter().map(|c| c.0).filter(|&c| c_type(prog, func.locals[c].ty).is_some()).collect();
        let env = if caps.is_empty() {
            "NULL".to_string()
        } else {
            let t = self.temp();
            let _ = writeln!(self.top, "    void *{}[{}];", t, caps.len());
            for (k, &c) in caps.iter().enumerate() {
                let ptr = lv!(self.pointer(&Place::local(c)));
                self.line(&format!("{}[{}] = (void *){};", t, k, ptr));
            }
            format!("(void *){}", t)
        };
        let name = {
            let mut l = self.lifted.borrow_mut();
            l.count += 1;
            format!("{}_closure{}", prefix(prog), l.count)
        };
        let mut child = FnEmitter {
            prog,
            func,
            strings: self.strings,
            glue: self.glue,
            out: String::new(),
            indent: 1,
            tmp: 0,
            loop_result: vec![None; func.loops],
            loop_label: vec![0; func.loops],
            frames: Vec::new(),
            path_flags: HashMap::new(),
            captures: caps.iter().enumerate().map(|(k, &c)| (c, k)).collect(),
            lifted: self.lifted,
            top: String::new(),
            ret_borrows: match e.ty {
                Ty::Fn(f) => holds_ref(prog, prog.fn_types[f as usize].ret),
                _ => false,
            },
        };
        child.line("void **envp = (void **)env;");
        child.line("(void)envp;");
        for &p in params {
            if c_type(prog, func.locals[p].ty).is_some() {
                child.line(&format!("(void){};", child.local_name(p)));
            }
        }
        for (id, l) in func.locals.iter().enumerate().take(locals.1).skip(locals.0) {
            if l.pattern {
                if let Some(ct) = c_type(prog, l.ty) {
                    child.line(&format!("{} {};", ct, child.local_name(id)));
                }
            }
        }
        let mut moved = Vec::new();
        collect_moved_paths(prog, func, body, &mut moved);
        for (id, l) in func.locals.iter().enumerate().take(locals.1).skip(locals.0) {
            if child.owned(id) {
                let init = matches!(l.kind, LocalKind::Param(_));
                child.line(&format!("bool {} = {};", child.flag(id), init));
            }
        }
        for (k, (id, path)) in moved.into_iter().enumerate() {
            if id < locals.0 || id >= locals.1 || !child.owned(id) {
                continue;
            }
            let fname = format!("d{}_{}", id, k);
            let init = matches!(func.locals[id].kind, LocalKind::Param(_));
            child.line(&format!("bool {} = {};", fname, init));
            child.path_flags.entry(id).or_default().push((path, fname));
        }
        let depth = child.push_scope();
        for &p in params {
            child.scope_add(p);
        }
        child.push_temps();
        let v = child.expr(body);
        if !matches!(v, Val::Never) {
            child.close(depth);
        }
        if let Val::C(c) = v {
            child.line(&format!("return {};", c));
        }
        let Ty::Fn(f) = e.ty else { unreachable!("closure of a non-function type") };
        let names: Vec<String> = params
            .iter()
            .filter(|&&p| c_type(prog, func.locals[p].ty).is_some())
            .map(|&p| child.local_name(p))
            .collect();
        let ft = &prog.fn_types[f as usize];
        let mut all_names = Vec::new();
        let mut it = names.into_iter();
        for &(_, t) in &ft.params {
            all_names.push(if c_type(prog, t).is_some() { it.next().unwrap() } else { String::new() });
        }
        let (ret, ps) = fn_c_parts(prog, ft, Some(&all_names));
        let mut sig_params = vec!["void *env".to_string()];
        sig_params.extend(ps);
        let sig = format!("static AND_UNUSED {} {}({})", ret, name, sig_params.join(", "));
        {
            let mut l = self.lifted.borrow_mut();
            let _ = writeln!(l.protos, "{};", sig);
            let body_text = format!("{} {{\n{}{}}}\n\n", sig, child.top, child.out);
            l.defs.push_str(&body_text);
        }
        let ct = c_type(prog, e.ty).unwrap();
        self.bind(e.ty, &format!("({}){{ .code = {}, .env = {} }}", ct, name, env))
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
        if matches!(lt, Ty::Str | Ty::String) {
            let view = |t: Ty, v: &str| {
                if t == Ty::String {
                    format!("and_string_as_str({})", v)
                } else {
                    v.to_string()
                }
            };
            let (l, r) = (view(lt, l), view(rt, r));
            let sym = op.symbol();
            return if matches!(op, BinOp::Eq | BinOp::Ne) {
                let neg = if op == BinOp::Ne { "!" } else { "" };
                format!("{}and_str_eq({}, {})", neg, l, r)
            } else {
                format!("(and_str_cmp({}, {}) {} 0)", l, r, sym)
            };
        }
        if matches!(lt, Ty::Bool | Ty::Char) {
            return format!("({} {} {})", l, op.symbol(), r);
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
                format!("({} {} {})", l, op.symbol(), r)
            }
            BinOp::And | BinOp::Or => unreachable!("short-circuit operators are emitted separately"),
        }
    }

    fn convert(&self, conv: Conversion, from: Ty, to: Ty, v: &str) -> String {
        match (from, to) {
            (Ty::Float(_), Ty::Int(t)) => format!("and_f2i_{}((double){})", t.name(), v),
            (_, Ty::Float(f)) => format!("({}){}", c_float_type(f), v),
            (_, Ty::Char) => format!("(uint32_t){}", v),
            (_, Ty::Int(t)) => {
                let target = c_int_type(t);
                match conv {
                    Conversion::Lossless => format!("({}){}", target, v),
                    // Converting through the unsigned type of the target
                    // makes the wrap well-defined in C.
                    Conversion::Wrapping => format!("({})({}){}", target, c_uint_type(t), v),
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

    /// A field, element or boxed value of a temporary (`make().name`,
    /// `make_array()[i]`). The temporary is destroyed at the end of the
    /// statement, without the part if the part is moved out (`borrowed` is
    /// false and the part is not copy).
    fn part_of_temp(&mut self, e: &Expr, borrowed: bool) -> Val {
        enum P<'x> {
            F(u32, Ty),
            I(&'x Expr, Ty, crate::ir::Loc),
            D,
        }
        let mut chain = Vec::new();
        let mut cur = e;
        loop {
            match &cur.kind {
                ExprKind::Field(b, i) => {
                    chain.push(P::F(*i, b.ty));
                    cur = b;
                }
                ExprKind::Index(b, i) => {
                    chain.push(P::I(i, b.ty, cur.loc));
                    cur = b;
                }
                ExprKind::Deref(b) => {
                    chain.push(P::D);
                    cur = b;
                }
                _ => break,
            }
        }
        let root = v!(self.expr(cur));
        if c_type(self.prog, cur.ty).is_none() {
            return Val::Unit;
        }
        let r = self.temp();
        self.line(&format!("{} {} = {};", c_type(self.prog, cur.ty).unwrap(), r, root));
        let fields: Option<Path> =
            chain.iter().rev().map(|p| if let P::F(i, _) = p { Some(*i) } else { None }).collect();
        let except = match fields {
            Some(path) if !borrowed && !self.prog.is_copy(e.ty) => Except::Static(vec![path]),
            _ => Except::None,
        };
        self.register_temp(TempDrop { val: r.clone(), ty: cur.ty, except });
        let mut lv = r;
        for p in chain.iter().rev() {
            match p {
                P::F(i, t) => lv = format!("{}.{}", lv, field_c_name(self.prog, *t, *i)),
                P::I(idx, t, loc) => {
                    let i = v!(self.expr(idx));
                    let (ptr, len) = self.seq_parts(&lv, *t);
                    let k = self.temp();
                    let at = self.loc_c(loc);
                    self.line(&format!("const size_t {} = and_index({}, {}, {});", k, i, len, at));
                    lv = format!("{}[{}]", ptr, k);
                }
                P::D => lv = format!("(*{})", lv),
            }
        }
        if c_type(self.prog, e.ty).is_none() {
            return Val::Unit;
        }
        self.bind(e.ty, &lv)
    }

    #[allow(clippy::cognitive_complexity, clippy::excessive_nesting, clippy::too_many_lines)] // size debt: split this function
    fn expr(&mut self, e: &Expr) -> Val {
        // A place (a local or static, or a field path into one) is read
        // once, into a temporary ([expr.order]).
        if let Some(p) = place_of(e) {
            // A unit place (`()` bound by a pattern) has no C variable.
            if c_type(self.prog, e.ty).is_none() {
                return Val::Unit;
            }
            let (lv, ty) = lv!(self.lvalue(&p));
            return self.bind(ty, &lv);
        }
        match &e.kind {
            ExprKind::Int(v) => Val::C(c_int_literal(*v, int_ty(e.ty))),
            ExprKind::Char(c) => Val::C(format!("((uint32_t){}U)", c)),
            ExprKind::Float(v) => match e.ty {
                Ty::Float(f) => Val::C(c_float_literal(*v, f)),
                _ => unreachable!(),
            },
            ExprKind::FloatLit(_) => unreachable!("unresolved float literal reached the C emitter"),
            ExprKind::Bool(b) => Val::C(if *b { "true".into() } else { "false".into() }),
            ExprKind::Str(s) => Val::C(self.str_const(s)),
            ExprKind::Unit => Val::Unit,
            ExprKind::Local(_) | ExprKind::Static(_) => unreachable!("read as places"),
            ExprKind::Take(p) | ExprKind::Move(p) => {
                let (lv, ty) = lv!(self.lvalue(p));
                let v = self.bind(ty, &lv);
                self.moved(p);
                v
            }
            ExprKind::Temp(x) => {
                if matches!(x.kind, ExprKind::Field(..) | ExprKind::Index(..) | ExprKind::Deref(_)) {
                    return self.part_of_temp(x, true);
                }
                let v = v!(self.expr(x));
                let Some(ct) = c_type(self.prog, x.ty) else { return Val::Unit };
                let t = self.temp();
                self.line(&format!("{} {} = {};", ct, t, v));
                self.register_temp(TempDrop { val: t.clone(), ty: x.ty, except: Except::None });
                Val::C(t)
            }
            ExprKind::Field(..) | ExprKind::Index(..) | ExprKind::Deref(_) => self.part_of_temp(e, false),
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
            ExprKind::Array(elems) => {
                let mut vals = Vec::new();
                for x in elems {
                    match self.expr(x) {
                        Val::C(c) => vals.push(c),
                        Val::Never => return Val::Never,
                        Val::Unit => {}
                    }
                }
                let Some(ct) = c_type(self.prog, e.ty) else { return Val::Unit };
                let t = self.temp();
                if vals.is_empty() {
                    self.line(&format!("{} {};", ct, t));
                    self.line(&format!("memset(&{}, 0, sizeof {});", t, t));
                } else {
                    self.line(&format!("{} {} = {{ {{ {} }} }};", ct, t, vals.join(", ")));
                }
                Val::C(t)
            }
            ExprKind::Repeat(x, n) => {
                let v = v!(self.expr(x));
                let Some(ct) = c_type(self.prog, e.ty) else { return Val::Unit };
                let t = self.temp();
                self.line(&format!("{} {};", ct, t));
                if *n == 0 {
                    self.line(&format!("memset(&{}, 0, sizeof {});", t, t));
                } else {
                    let i = self.temp();
                    self.line(&format!(
                        "for (size_t {} = 0; {} < {}; {}++) {}.a[{}] = {};",
                        i, i, n, i, t, i, v
                    ));
                }
                Val::C(t)
            }
            ExprKind::Slice { base, lo, hi, inclusive } => {
                self.slice(e, base, lo.as_deref(), hi.as_deref(), *inclusive)
            }
            ExprKind::Format(parts) => {
                let Some(values) = self.eval_parts(parts) else { return Val::Never };
                let t = self.temp();
                self.line(&format!("and_string {} = and_string_new();", t));
                self.write_values(&format!("((and_out){{0, &{}}})", t), values);
                Val::C(t)
            }
            ExprKind::Intrinsic(f, args) => self.intrinsic(e, *f, args),
            ExprKind::Unary(op, x) => {
                let v = v!(self.expr(x));
                let c = match (op, e.ty) {
                    (UnOp::Neg, Ty::Float(_)) => format!("(-{})", v),
                    (UnOp::Neg, _) => format!("and_neg_{}({}, {})", int_ty(e.ty).name(), v, self.loc_args(e)),
                    (UnOp::Not, _) => format!("!{}", v),
                    (UnOp::BitNot, _) => format!("({})~{}", c_int_type(int_ty(e.ty)), v),
                    (UnOp::Deref, _) => unreachable!("raw pointers are not yet supported"),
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
                let td = self.push_temps();
                if let Val::C(rv) = self.expr(r) {
                    self.close(td);
                    self.line(&format!("{} = {};", t, rv));
                }
                self.frames.truncate(td);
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
                // `const P = x else { ... }` binds after the `if`; other
                // `is` bindings end with it.
                let negated = matches!(&cond.kind, ExprKind::Unary(UnOp::Not, _));
                let depth = self.frames.len();
                if !negated {
                    self.push_scope();
                }
                let td = self.push_temps();
                let c = match self.expr(cond) {
                    Val::C(c) => c,
                    _ => {
                        self.frames.truncate(depth);
                        return Val::Never;
                    }
                };
                self.close(td);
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
                    self.frames.truncate(depth);
                    return Val::Never;
                }
                self.close(depth);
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
                let l = self.enter_loop(*id);
                let result = self.result_var(e.ty);
                self.loop_result[*id] = result.clone();
                self.line("for (;;) {");
                self.branch(body, None);
                self.line(&format!("    cont{}: ;", l));
                self.line("}");
                self.line(&format!("brk{}: ;", l));
                self.frames.pop();
                if e.ty == Ty::Never {
                    return Val::Never;
                }
                result.map(Val::C).unwrap_or(Val::Unit)
            }
            ExprKind::While(id, cond, body) => {
                let l = self.enter_loop(*id);
                self.line("for (;;) {");
                self.indent += 1;
                let depth = self.push_scope();
                let td = self.push_temps();
                if let Val::C(c) = self.expr(cond) {
                    self.close(td);
                    self.line(&format!("if (!{}) {{", c));
                    self.indent += 1;
                    let steps = self.steps(depth);
                    self.run_steps(steps);
                    self.line(&format!("goto brk{};", l));
                    self.indent -= 1;
                    self.line("}");
                    self.indent -= 1;
                    self.branch(body, None);
                    self.indent += 1;
                    self.line(&format!("cont{}: ;", l));
                    self.close(depth);
                }
                self.frames.truncate(depth);
                self.indent -= 1;
                self.line("}");
                self.line(&format!("brk{}: ;", l));
                self.frames.pop();
                Val::Unit
            }
            ExprKind::For { id, var, start, end, inclusive, body } => {
                let s = v!(self.expr(start));
                let en = v!(self.expr(end));
                let l = self.enter_loop(*id);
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
                self.line(&format!("cont{}: ;", l));
                // The counter is advanced only while it is below the last
                // value, so it never overflows, even for `0..=255u8`.
                if *inclusive {
                    self.line(&format!("if ({} == {}) goto brk{};", it, last, l));
                    self.line(&format!("{} = ({})({} + 1);", it, ct, it));
                } else {
                    self.line(&format!("{} = ({})({} + 1);", it, ct, it));
                    self.line(&format!("if (!({} < {})) goto brk{};", it, last, l));
                }
                self.indent -= 1;
                self.line("}");
                self.indent -= 1;
                self.line("}");
                self.line(&format!("brk{}: ;", l));
                self.frames.pop();
                Val::Unit
            }
            ExprKind::ForEach { id, index, var, src, body } => self.for_each(*id, *index, *var, src, body),
            ExprKind::Break(id, value) => {
                if let Some(v) = value {
                    let v = v!(self.expr(v));
                    if let Some(r) = self.loop_result[*id].clone() {
                        if !v.is_empty() {
                            self.line(&format!("{} = {};", r, v));
                        }
                    }
                }
                self.unwind(Some(*id));
                self.line(&format!("goto brk{};", self.loop_label[*id]));
                Val::Never
            }
            ExprKind::Continue(id) => {
                self.unwind(Some(*id));
                self.line(&format!("goto cont{};", self.loop_label[*id]));
                Val::Never
            }
            ExprKind::Return(value) => {
                let v = match value {
                    Some(v) => match self.expr(v) {
                        Val::Never => return Val::Never,
                        other => other,
                    },
                    None => Val::Unit,
                };
                self.unwind(None);
                match v {
                    Val::C(c) => self.line(&format!("return {};", c)),
                    _ => self.line("return;"),
                }
                Val::Never
            }
            ExprKind::GenericCall(..) => unreachable!("generic calls are only in templates"),
            ExprKind::Closure { params, body, captures, locals } => {
                self.closure(e, params, body, captures, *locals)
            }
            ExprKind::PtrCast(x) => {
                let v = v!(self.expr(x));
                let ct = c_type(self.prog, e.ty).unwrap();
                self.bind(e.ty, &format!("(({}){})", ct, v))
            }
            ExprKind::SizeOf(t, align) => Val::C(match (c_type(self.prog, *t), align) {
                (Some(ct), false) => format!("((size_t)sizeof({}))", ct),
                (Some(ct), true) => format!("((size_t)_Alignof({}))", ct),
                (None, false) => "((size_t)0)".into(),
                (None, true) => "((size_t)1)".into(),
            }),
            ExprKind::AddrOf(pl, _) => {
                if c_type(self.prog, self.prog.place_ty(self.func, pl)).is_none() {
                    return self.bind(e.ty, "(char *)\"\"");
                }
                let ptr = lv!(self.pointer(pl));
                self.bind(e.ty, &ptr)
            }
            ExprKind::FnRef(f) => {
                let thunk = format!("{}_thunk{}", prefix(self.prog), f);
                {
                    let mut l = self.lifted.borrow_mut();
                    if !l.thunks.contains(f) {
                        l.thunks.push(*f);
                    }
                }
                let ct = c_type(self.prog, e.ty).unwrap();
                self.bind(e.ty, &format!("({}){{ .code = {}, .env = NULL }}", ct, thunk))
            }
            ExprKind::CallValue(c, args) => {
                let cv = v!(self.expr(c));
                let Ty::Fn(f) = c.ty else { unreachable!("call of a non-function value") };
                let ft = self.prog.fn_types[f as usize].clone();
                let mut cargs = vec![format!("{}.env", cv)];
                for (k, a) in args.iter().enumerate() {
                    let (mode, pty) = ft.params[k];
                    match a {
                        CallArg::Borrow(v)
                            if param_by_pointer(
                                LocalKind::Param(mode),
                                pty,
                                holds_ref(self.prog, ft.ret),
                            ) =>
                        {
                            if c_type(self.prog, pty).is_some() {
                                cargs.push(v!(self.addr_of(v)));
                            }
                        }
                        CallArg::Borrow(v) | CallArg::Take(v) => {
                            if let Val::C(c) = self.expr(v) {
                                cargs.push(c);
                            } else if v.ty == Ty::Never {
                                return Val::Never;
                            }
                        }
                        CallArg::Mut(p, _) => {
                            let pt = self.prog.place_ty(self.func, p);
                            if c_type(self.prog, pt).is_some() {
                                if matches!(pt, Ty::Slice(_)) {
                                    let (lv, _) = lv!(self.lvalue(p));
                                    cargs.push(lv);
                                } else {
                                    cargs.push(lv!(self.pointer(p)));
                                }
                            }
                        }
                        CallArg::MutView(view, _, _) => {
                            let v = v!(self.expr(view));
                            if c_type(self.prog, view.ty).is_some() {
                                cargs.push(v);
                            }
                        }
                    }
                }
                let call = format!("{}.code({})", cv, cargs.join(", "));
                let v = self.bind(e.ty, &call);
                if ft.ret == Ty::Never {
                    self.line("for (;;) {}");
                    return Val::Never;
                }
                v
            }
            ExprKind::Call(target, args) => {
                let callee = &self.prog.fns[*target];
                let mut cargs = Vec::new();
                for (k, a) in args.iter().enumerate() {
                    let param_ty = callee.locals[callee.params[k]].ty;
                    match a {
                        CallArg::Borrow(v)
                            if param_by_pointer(
                                LocalKind::Param(ParamMode::Borrow),
                                param_ty,
                                holds_ref(self.prog, callee.ret),
                            ) =>
                        {
                            if c_type(self.prog, param_ty).is_some() {
                                cargs.push(v!(self.addr_of(v)));
                            }
                        }
                        CallArg::Borrow(v) | CallArg::Take(v) => {
                            if let Val::C(c) = self.expr(v) {
                                cargs.push(c);
                            } else if v.ty == Ty::Never {
                                return Val::Never;
                            }
                        }
                        CallArg::Mut(p, _) => {
                            let pt = self.prog.place_ty(self.func, p);
                            if c_type(self.prog, pt).is_some() {
                                if matches!(pt, Ty::Slice(_)) {
                                    let (lv, _) = lv!(self.lvalue(p));
                                    cargs.push(lv);
                                } else {
                                    cargs.push(lv!(self.pointer(p)));
                                }
                            }
                        }
                        CallArg::MutView(view, _, _) => {
                            let v = v!(self.expr(view));
                            if c_type(self.prog, view.ty).is_some() {
                                cargs.push(v);
                            }
                        }
                    }
                }
                let name = mangle(self.prog, &self.prog.fns[*target].name);
                let call = format!("{}({})", name, cargs.join(", "));
                if self.prog.fns[*target].std && !self.func.std {
                    self.line(&format!("and_caller.line = {}; and_caller.col = {};", e.loc.line, e.loc.col));
                }
                self.bind(e.ty, &call)
            }
            ExprKind::Print(builtin, parts) => {
                let Some(values) = self.eval_parts(parts) else { return Val::Never };
                let stream = if builtin.to_stderr() { "AND_STDERR" } else { "AND_STDOUT" };
                let values = self.buffer_user_parts(values);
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
                let values = self.buffer_user_parts(values);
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
            ExprKind::Match { scrutinee, arms, moves } => self.match_code(e, scrutinee, arms, *moves),
            ExprKind::Is(x, pat, moves) => {
                let Some((val, ty, place)) = self.scrutinee(x, *moves) else { return Val::Never };
                let owned = place.is_none() || *moves;
                let binds = if owned { self.owned_binds(pat) } else { Vec::new() };
                if place.is_none() && self.needs_drop(ty) {
                    let paths = binds.iter().map(|(_, p)| p.clone()).collect();
                    let t0 = self.temp();
                    self.line(&format!("int {} = -1;", t0));
                    self.register_temp(TempDrop {
                        val: val.clone(),
                        ty,
                        except: Except::Dynamic(t0.clone(), vec![paths]),
                    });
                    let t = self.is_code(&val, ty, pat, &binds, place.as_ref(), *moves);
                    self.line(&format!("if ({}) {} = 0;", t, t0));
                    return Val::C(t);
                }
                Val::C(self.is_code(&val, ty, pat, &binds, place.as_ref(), *moves))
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
                let et = c_type(self.prog, Ty::Enum(*eid)).unwrap();
                let cond = if conds.is_empty() { "false".to_string() } else { conds.join(" || ") };
                let some = self.opt(e.ty, Some(&format!("({}){{ .tag = {} }}", et, v)));
                let none = self.opt(e.ty, None);
                self.bind(e.ty, &format!("({}) ? {} : {}", cond, some, none))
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

    /// `val is pat` as a bool temporary.
    fn is_code(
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
    fn enter_loop(&mut self, id: usize) -> usize {
        self.tmp += 1;
        self.loop_label[id] = self.tmp;
        self.frames.push(Frame::Loop(id));
        self.tmp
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

    fn slice(&mut self, e: &Expr, base: &Expr, lo: Option<&Expr>, hi: Option<&Expr>, inclusive: bool) -> Val {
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
    fn arg(&mut self, a: &CallArg) -> Option<String> {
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
    fn intrinsic(&mut self, e: &Expr, f: In, args: &[CallArg]) -> Val {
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
    fn for_each(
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

fn collect_strings(e: &Expr, out: &mut Vec<String>) {
    match &e.kind {
        ExprKind::Str(s) => out.push(s.clone()),
        ExprKind::Print(_, parts) | ExprKind::Panic(parts) | ExprKind::Format(parts) => {
            for p in parts {
                if let FmtPart::Text(s) = p {
                    out.push(s.clone());
                }
            }
        }
        ExprKind::Is(_, p, _) => collect_pat_strings(p, out),
        ExprKind::Match { arms, .. } => {
            for a in arms {
                collect_pat_strings(&a.pat, out);
            }
        }
        _ => {}
    }
    e.for_each_child(&mut |c| collect_strings(c, out));
    // Statement-level constructs inside child blocks are reached through
    // `for_each_child`; `defer` bodies through the block walk.
}

fn collect_pat_strings(p: &Pat, out: &mut Vec<String>) {
    match p {
        Pat::Str(s) => out.push(s.clone()),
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

fn collect_block_strings(b: &Block, out: &mut Vec<String>) {
    b.for_each_expr(&mut |e| collect_strings(e, out));
}

/// The parts of locals that may be moved out: each gets a drop flag.
fn collect_moved_paths(p: &Program, f: &Function, e: &Expr, out: &mut Vec<(LocalId, Path)>) {
    let mut add = |place: &Place, extra: &[u32], ty: Ty| {
        if let Root::Local(id) = place.root {
            if !place.is_fields_only() || !p.needs_drop(ty) {
                return;
            }
            let mut path = place.field_prefix();
            path.extend_from_slice(extra);
            if !path.is_empty() && !out.contains(&(id, path.clone())) {
                out.push((id, path));
            }
        }
    };
    match &e.kind {
        ExprKind::Move(pl) | ExprKind::Take(pl) => add(pl, &[], e.ty),
        ExprKind::Is(x, pat, true) => {
            if let Some(pl) = place_of(x) {
                let mut binds = Vec::new();
                pat_binds(pat, &mut Vec::new(), &mut binds);
                for (id, path) in binds {
                    // The type of the part is the binding's type.
                    add(&pl, &path, f.locals[id].ty);
                }
            }
        }
        _ => {}
    }
    e.for_each_child(&mut |c| collect_moved_paths(p, f, c, out));
}

/// Whether a parameter is passed as a C pointer: `mut` parameters (the
/// callee writes the caller's place) and borrowed arrays (no copy). A `mut`
/// slice view is passed by value: writing through it writes the elements,
/// and its length cannot change ([types.slice]), so the callee keeps the
/// length in a register instead of reloading it after every store.
/// Whether a parameter is passed as a pointer: `mut` parameters, borrowed
/// arrays, and every borrowed parameter of a function whose result may
/// borrow from its parameters (`ret_borrows`), so the borrow points at the
/// caller's value rather than at a copy ([own.ref.return]).
fn param_by_pointer(kind: LocalKind, ty: Ty, ret_borrows: bool) -> bool {
    match kind {
        LocalKind::Param(ParamMode::Mut) => !matches!(ty, Ty::Slice(_)),
        LocalKind::Param(ParamMode::Borrow) => matches!(ty, Ty::Array(_)) || ret_borrows,
        _ => false,
    }
}

/// Whether values of `t` may point into a parameter's storage: a `ref`
/// borrow or a slice view (of an array field, say).
fn holds_ref(p: &Program, t: Ty) -> bool {
    fn go(p: &Program, t: Ty, seen: &mut Vec<Ty>) -> bool {
        if seen.contains(&t) {
            return false;
        }
        seen.push(t);
        match t {
            Ty::Ref(_) | Ty::Slice(_) => true,
            Ty::Tuple(id) => p.tuples[id as usize].iter().any(|&e| go(p, e, seen)),
            Ty::Array(a) => go(p, p.arrays[a as usize].0, seen),
            Ty::Struct(s) => p.structs[s as usize].fields.iter().any(|f| go(p, f.ty, seen)),
            Ty::Enum(e) => {
                p.enums[e as usize].variants.iter().any(|v| v.fields.iter().any(|f| go(p, f.ty, seen)))
            }
            _ => false,
        }
    }
    go(p, t, &mut Vec::new())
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
            if param_by_pointer(l.kind, l.ty, holds_ref(p, f.ret)) {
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

/// Whether a type is defined with a C struct by `emit_types`.
fn is_aggregate(p: &Program, t: Ty) -> bool {
    match t {
        Ty::Struct(_) | Ty::Tuple(_) | Ty::Enum(_) => is_concrete(p, t),
        Ty::Array(_) | Ty::Slice(_) => is_concrete(p, t) && c_type(p, t).is_some(),
        Ty::Fn(_) => is_concrete(p, t),
        _ => false,
    }
}

/// The C return type and parameter list (after the environment) of a
/// function type, with the calling convention of user functions.
fn fn_c_parts(p: &Program, f: &crate::ir::FnTy, names: Option<&[String]>) -> (String, Vec<String>) {
    let ret = match f.ret {
        Ty::Never => "void".to_string(),
        t => c_type(p, t).unwrap_or_else(|| "void".into()),
    };
    let mut params = Vec::new();
    for (k, &(mode, ty)) in f.params.iter().enumerate() {
        if let Some(ct) = c_type(p, ty) {
            let star =
                if param_by_pointer(LocalKind::Param(mode), ty, holds_ref(p, f.ret)) { " *" } else { " " };
            let name = names.map(|n| n[k].clone()).unwrap_or_default();
            params.push(format!("{}{}{}", ct, star, name).trim_end().to_string());
        }
    }
    (ret, params)
}

/// Type definitions: forward declarations of every aggregate, then each
/// definition after the types it contains by value (source order
/// otherwise, so the output is deterministic). Boxes and slices hold
/// pointers, which need only the forward declaration.
#[allow(clippy::too_many_lines)] // size debt: split this function
fn emit_types(p: &Program, out: &mut String) {
    let mut all = Vec::new();
    all.extend((0..p.structs.len()).map(|s| Ty::Struct(s as u32)));
    all.extend((0..p.enums.len()).map(|e| Ty::Enum(e as u32)));
    all.extend((0..p.tuples.len()).map(|t| Ty::Tuple(t as u32)));
    all.extend((0..p.arrays.len()).map(|a| Ty::Array(a as u32)));
    all.extend((0..p.slices.len()).map(|s| Ty::Slice(s as u32)));
    all.extend((0..p.fn_types.len()).map(|f| Ty::Fn(f as u32)));
    all.retain(|&t| is_aggregate(p, t));
    for &t in &all {
        let ct = c_type(p, t).unwrap();
        let _ = writeln!(out, "typedef struct {} {};", ct, ct);
    }
    #[allow(clippy::excessive_nesting)] // size debt: split this function
    fn visit(p: &Program, t: Ty, done: &mut Vec<Ty>, out: &mut String) {
        if done.contains(&t) || !is_aggregate(p, t) {
            return;
        }
        done.push(t);
        let ct = c_type(p, t).unwrap();
        match t {
            // A function value: code taking the environment first, and the
            // environment ([abi.closure]).
            Ty::Fn(f) => {
                let (ret, params) = fn_c_parts(p, &p.fn_types[f as usize], None);
                let mut ps = vec!["void *".to_string()];
                ps.extend(params);
                let _ = writeln!(out, "struct {} {{ {} (*code)({}); void *env; }};", ct, ret, ps.join(", "));
            }
            Ty::Enum(e) => {
                let def = &p.enums[e as usize];
                for v in &def.variants {
                    for f in &v.fields {
                        visit(p, f.ty, done, out);
                    }
                }
                // A tagged union: the tag, and a struct per variant with a
                // payload ([items.enum]).
                let _ = writeln!(out, "struct {} {{", ct);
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
                out.push_str("};\n");
            }
            Ty::Array(a) => {
                let (et, n) = p.arrays[a as usize];
                visit(p, et, done, out);
                // C has no zero-length arrays.
                let _ = writeln!(out, "struct {} {{ {} a[{}]; }};", ct, c_type(p, et).unwrap(), n.max(1));
            }
            Ty::Slice(s) => {
                let et = c_type(p, p.slices[s as usize]).unwrap();
                let _ = writeln!(out, "struct {} {{ {} *ptr; size_t len; }};", ct, et);
            }
            _ => {
                let n = match t {
                    Ty::Struct(s) => p.structs[s as usize].fields.len(),
                    Ty::Tuple(id) => p.tuples[id as usize].len(),
                    _ => unreachable!(),
                };
                for i in 0..n {
                    visit(p, p.field_ty(t, i as u32), done, out);
                }
                let _ = writeln!(out, "struct {} {{", ct);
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
                out.push_str("};\n");
            }
        }
    }
    let mut done = Vec::new();
    for t in all {
        visit(p, t, &mut done, out);
    }
    if !done.is_empty() {
        out.push('\n');
    }
}

/// The body of the drop function of `t` ([own.drop]): the `Drop`
/// implementation first, then the fields in declaration order (an enum's
/// active payload; array elements in index order).
fn glue_body(p: &Program, t: Ty, glue: &mut Glue) -> String {
    let mut s = String::new();
    let field = |s: &mut String, lv: String, ft: Ty, glue: &mut Glue, indent: &str| {
        if p.needs_drop(ft) {
            let g = glue.name(p, ft);
            let _ = writeln!(s, "{}{}(&{});", indent, g, lv);
        }
    };
    match t {
        Ty::String => s.push_str("    and_free(p->ptr);\n"),
        Ty::Boxed(b) => {
            let inner = p.boxes[b as usize];
            field(&mut s, "**p".into(), inner, glue, "    ");
            s.push_str("    and_free(*p);\n");
        }
        Ty::Array(a) => {
            let (et, n) = p.arrays[a as usize];
            let _ = writeln!(s, "    for (size_t i = 0; i < {}; i++) {{", n);
            field(&mut s, "p->a[i]".into(), et, glue, "        ");
            s.push_str("    }\n");
        }
        Ty::Tuple(id) => {
            for (i, &ft) in p.tuples[id as usize].iter().enumerate() {
                field(&mut s, format!("p->f{}", i), ft, glue, "    ");
            }
        }
        Ty::Struct(sid) => {
            let def = &p.structs[sid as usize];
            if let Some(f) = def.drop_fn {
                let _ = writeln!(s, "    {}(p);", mangle(p, &p.fns[f].name));
            }
            for i in 0..def.fields.len() as u32 {
                field(
                    &mut s,
                    format!("p->{}", field_c_name(p, t, i)),
                    def.fields[i as usize].ty,
                    glue,
                    "    ",
                );
            }
        }
        Ty::Enum(e) => {
            let def = &p.enums[e as usize];
            if let Some(f) = def.drop_fn {
                let _ = writeln!(s, "    {}(p);", mangle(p, &p.fns[f].name));
            }
            for (v, var) in def.variants.iter().enumerate() {
                if !var.fields.iter().any(|f| p.needs_drop(f.ty)) {
                    continue;
                }
                let _ = writeln!(s, "    if (p->tag == {}) {{", c_int_literal(var.tag, def.tag_ty));
                for (i, f) in var.fields.iter().enumerate() {
                    field(&mut s, format!("p->u.v{}.f{}", v, i), f.ty, glue, "        ");
                }
                s.push_str("    }\n");
            }
        }
        other => unreachable!("drop glue for {:?}", other),
    }
    s
}

/// Writes the `Display` form of the error of `main` to stderr.
fn main_error_write(err_ty: Ty, v: &str) -> String {
    match err_ty {
        Ty::Str => format!("and_write_str(AND_STDERR, {});", v),
        Ty::String => format!("and_write_str(AND_STDERR, and_string_as_str({}));", v),
        Ty::Char => format!("and_write_char(AND_STDERR, {});", v),
        Ty::Bool => format!("and_write_bool(AND_STDERR, {});", v),
        Ty::Int(t) if t.signed() => format!("and_write_i64(AND_STDERR, (int64_t){});", v),
        Ty::Int(_) => format!("and_write_u64(AND_STDERR, (uint64_t){});", v),
        Ty::Float(FloatTy::F64) => format!("and_write_f64(AND_STDERR, {});", v),
        Ty::Float(FloatTy::F32) => format!("and_write_f32(AND_STDERR, {});", v),
        _ => unreachable!("checked: the error type of `main` is displayable"),
    }
}

/// The functions to emit: those reachable from `main` and the `Drop`
/// implementations. Templates are never reachable: calls in emitted code
/// go to instances.
fn live_fns(p: &Program) -> Vec<bool> {
    let mut live = vec![false; p.fns.len()];
    let mut work = vec![p.main];
    work.extend(p.structs.iter().filter_map(|s| s.drop_fn));
    work.extend(p.enums.iter().filter_map(|e| e.drop_fn));
    while let Some(i) = work.pop() {
        if live[i] || p.fns[i].kind == crate::ir::FnKind::Template {
            continue;
        }
        live[i] = true;
        p.fns[i].body.for_each_expr(&mut |e| calls(e, &mut work));
    }
    fn calls(e: &Expr, out: &mut Vec<usize>) {
        match &e.kind {
            ExprKind::Call(t, _) | ExprKind::FnRef(t) => out.push(*t),
            ExprKind::Print(_, parts) | ExprKind::Panic(parts) | ExprKind::Format(parts) => {
                for p in parts {
                    if let FmtPart::User(_, f, _) = p {
                        out.push(*f);
                    }
                }
            }
            _ => {}
        }
        e.for_each_child(&mut |c| calls(c, out));
    }
    live
}

/// The declaration of a foreign function, under a name that cannot clash
/// with the C library's own declarations (which may differ in pointer
/// types); the assembler label binds it to the C symbol ([ffi.extern]).
fn extern_decl(p: &Program, f: &Function) -> Option<String> {
    let sym = &f.name[1..];
    if matches!(sym, "malloc" | "calloc" | "realloc" | "free") {
        return None;
    }
    let ret = match f.ret {
        Ty::Never => "AND_NORETURN void".to_string(),
        t => c_type(p, t).unwrap_or_else(|| "void".into()),
    };
    let params: Vec<String> = f
        .params
        .iter()
        .filter_map(|&id| c_type(p, f.locals[id].ty).map(|ct| format!("{} l{}", ct, id)))
        .collect();
    let params = if params.is_empty() { "void".to_string() } else { params.join(", ") };
    Some(format!("extern {} {}({}) __asm__(AND_SYM(\"{}\"));", ret, mangle(p, &f.name), params, sym))
}

#[allow(clippy::cognitive_complexity, clippy::too_many_lines)] // size debt: split this function
pub fn emit(p: &Program) -> String {
    let live = live_fns(p);
    let mut head = String::new();
    let _ = writeln!(head, "static const char AND_FILE[] = {};", c_string(p.file_name.as_bytes()));
    let _ = writeln!(head, "static AND_UNUSED struct {{ int line, col; }} and_caller;");

    // String constants, deduplicated in order of first use.
    let mut all = Vec::new();
    for f in p.fns.iter().enumerate().filter(|(i, _)| live[*i]).map(|(_, f)| f) {
        collect_block_strings(&f.body, &mut all);
    }
    let mut strings: HashMap<String, usize> = HashMap::new();
    for s in all {
        if !strings.contains_key(&s) {
            let i = strings.len();
            strings.insert(s.clone(), i);
            let _ = writeln!(
                head,
                "static const and_str and_str_{} = {{ (const uint8_t *){}, {} }};",
                i,
                c_string(s.as_bytes()),
                s.len()
            );
        }
    }
    head.push('\n');

    emit_types(p, &mut head);
    for (i, st) in p.statics.iter().enumerate() {
        if let (Some(ct), Some(init)) = (c_type(p, st.ty), c_init(p, st.ty, &st.value)) {
            let _ = writeln!(head, "static const {} {} = {};", ct, static_c_name(p, i), init);
        }
    }
    head.push('\n');

    let glue = RefCell::new(Glue::default());
    let lifted = RefCell::new(Lifted::default());
    let mut bodies = String::new();
    for f in p.fns.iter().enumerate().filter(|(i, _)| live[*i]).map(|(_, f)| f) {
        if f.kind == crate::ir::FnKind::Extern {
            continue;
        }
        let mut fe = FnEmitter {
            prog: p,
            func: f,
            strings: &strings,
            glue: &glue,
            out: String::new(),
            indent: 1,
            tmp: 0,
            loop_result: vec![None; f.loops],
            loop_label: vec![0; f.loops],
            frames: Vec::new(),
            path_flags: HashMap::new(),
            captures: HashMap::new(),
            lifted: &lifted,
            top: String::new(),
            ret_borrows: holds_ref(p, f.ret),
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
        // Drop flags.
        let mut moved = Vec::new();
        f.body.for_each_expr(&mut |e| collect_moved_paths(p, f, e, &mut moved));
        for (id, l) in f.locals.iter().enumerate() {
            if fe.owned(id) {
                let init = matches!(l.kind, LocalKind::Param(_));
                fe.line(&format!("bool {} = {};", fe.flag(id), init));
            }
        }
        for (k, (id, path)) in moved.into_iter().enumerate() {
            if !fe.owned(id) {
                continue;
            }
            let name = format!("d{}_{}", id, k);
            let init = matches!(f.locals[id].kind, LocalKind::Param(_));
            fe.line(&format!("bool {} = {};", name, init));
            fe.path_flags.entry(id).or_default().push((path, name));
        }
        // The `take` parameters are owned by the function.
        let depth = fe.push_scope();
        for &id in &f.params {
            fe.scope_add(id);
        }
        let v = fe.block(&f.body);
        if !matches!(v, Val::Never) {
            fe.close(depth);
        }
        if let Val::C(c) = v {
            fe.line(&format!("return {};", c));
        }
        let _ = writeln!(bodies, "{} {{", signature(p, f));
        bodies.push_str(&fe.top);
        bodies.push_str(&fe.out);
        bodies.push_str("}\n\n");
    }
    // Thunks: functions used as values, with the closure convention.
    let mut lifted = lifted.into_inner();
    for &i in &lifted.thunks.clone() {
        let f = &p.fns[i];
        let ft = crate::ir::FnTy {
            params: f
                .params
                .iter()
                .map(|&id| {
                    let mode = match f.locals[id].kind {
                        LocalKind::Param(m) => m,
                        _ => ParamMode::Borrow,
                    };
                    (mode, f.locals[id].ty)
                })
                .collect(),
            ret: f.ret,
        };
        let names: Vec<String> = (0..ft.params.len()).map(|k| format!("a{}", k)).collect();
        let (ret, ps) = fn_c_parts(p, &ft, Some(&names));
        let args: Vec<String> = ft
            .params
            .iter()
            .enumerate()
            .filter(|(_, (_, t))| c_type(p, *t).is_some())
            .map(|(k, _)| format!("a{}", k))
            .collect();
        let mut sig_params = vec!["void *env".to_string()];
        sig_params.extend(ps);
        let sig = format!("static AND_UNUSED {} {}_thunk{}({})", ret, prefix(p), i, sig_params.join(", "));
        let call = format!("{}({})", mangle(p, &f.name), args.join(", "));
        let body = if ret == "void" { format!("{};", call) } else { format!("return {};", call) };
        let _ = writeln!(lifted.protos, "{};", sig);
        let _ = writeln!(lifted.defs, "{} {{\n    (void)env;\n    {}\n}}\n", sig, body);
    }

    // Drop functions: the closure of the types used by the functions.
    let mut glue = glue.into_inner();
    let mut glue_defs = String::new();
    let mut i = 0;
    while i < glue.types.len() {
        let t = glue.types[i];
        let body = glue_body(p, t, &mut glue);
        let ct = c_type(p, t).unwrap();
        let _ = writeln!(glue_defs, "static AND_UNUSED void {}_drop{}({} *p) {{", prefix(p), i, ct);
        glue_defs.push_str(&body);
        glue_defs.push_str("}\n\n");
        i += 1;
    }

    let mut out = String::new();
    out.push_str("/* Generated by andlang stage0. Do not edit. */\n");
    out.push_str(RUNTIME_H);
    if glue.unicode {
        out.push_str(UNICODE_H);
    }
    out.push('\n');
    out.push_str(&head);
    for (i, &t) in glue.types.iter().enumerate() {
        let _ =
            writeln!(out, "static AND_UNUSED void {}_drop{}({} *p);", prefix(p), i, c_type(p, t).unwrap());
    }
    for f in p.fns.iter().enumerate().filter(|(i, _)| live[*i]).map(|(_, f)| f) {
        if f.kind == crate::ir::FnKind::Extern {
            if let Some(d) = extern_decl(p, f) {
                let _ = writeln!(out, "{}", d);
            }
            continue;
        }
        let _ = writeln!(out, "{};", signature(p, f));
    }
    out.push_str(&lifted.protos);
    out.push('\n');
    out.push_str(&glue_defs);
    out.push_str(&lifted.defs);
    out.push_str(&bodies);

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
            let _ = writeln!(out, "        {}", main_error_write(err_ty, "r.u.v1.f0"));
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
