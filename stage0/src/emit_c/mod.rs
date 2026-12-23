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
//! Output is deterministic for the same inputs, including source paths.

use crate::ast::InlineHint;
use crate::consteval::Value;
use crate::flow::pat_binds;
use crate::ir::{
    decode_variant_field, place_of, Arm, BinOp, Block, CallArg, Conversion, Expr, ExprKind, FloatFn, FloatTy,
    FmtPart, FmtSpec, Function, IntTy, Intrinsic as In, IterSrc, LocalId, LocalKind, ParamMode, Pat, Place,
    Program, Proj, Root, Stmt, StrFn, Ty, UnOp,
};
use crate::source::{ModuleId, PackageId};
use std::cell::RefCell;
use std::collections::HashMap;
use std::fmt::Write as _;
use std::rc::Rc;

pub const RUNTIME_H: &str = include_str!("../../runtime/andlang_rt.h");
pub const UNICODE_H: &str = include_str!("../../runtime/andlang_unicode.h");
/// The freestanding kernel prelude, emitted in place of [`RUNTIME_H`] when
/// compiling with `--kernel` (a kernel has no C library). See
/// [`crate::driver`] and issue #96.
pub const KERNEL_H: &str = include_str!("../../runtime/andlang_kernel.h");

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
fn mangle(p: &Program, f: &Function) -> String {
    let name = &f.name;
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
    qualified(p, &f.module, &local)
}

/// `and_<pkg>_<module>_<local>`, qualified by the declaring module unless it
/// is the entry module (whose names stay unqualified, as before packages).
fn qualified(p: &Program, module: &ModuleId, local: &str) -> String {
    let prefix = prefix(p);
    match module.package {
        PackageId::Std if module.name == "std" => format!("{prefix}_0s_{local}"),
        PackageId::Std => format!("{prefix}_0b_{}_{local}", encode_module(&module.name)),
        PackageId::ROOT if module.name == p.module => format!("{prefix}_{local}"),
        PackageId::ROOT => format!("{prefix}_0m_{}_{local}", encode_module(&module.name)),
        PackageId::User(id) => format!("{prefix}_0d_{id}_{}_{local}", encode_module(&module.name)),
    }
}

fn encode_module(name: &str) -> String {
    // Segment lengths distinguish dotted names from names with underscores.
    let module = name.split('.').map(|s| format!("{}{}", s.len(), s)).collect::<Vec<_>>().join("_");
    format!("{}_{module}", module.len())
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
    qualified(p, &def.module, &format!("T{}{}", name.len(), sanitize(name)))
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
                let def = &p.enums[e as usize];
                qualified(p, &def.module, &format!("E{}{}", def.name.len(), sanitize(&def.name)))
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

/// True when a compile-time value is the all-zero (default) value of its type.
///
/// A `static` whose initializer is entirely zero can be emitted without an
/// initializer (`static T name;`), which the C compiler places in `.bss`
/// instead of `.data`. For a 16-bit DOS target that is the difference between
/// costing file bytes and costing none: a COM program is capped at 64 KB and
/// every initialized byte counts against it, while `.bss` is zeroed at load by
/// the runtime startup and occupies no file space. Only aggregates and integer
/// /bool/float zero values qualify; a zero-length string or a non-zero element
/// keeps its explicit initializer.
pub fn is_all_zero(p: &Program, t: Ty, v: &Value) -> bool {
    match (t, v) {
        (Ty::Int(_), Value::Int(x)) => *x == 0,
        (Ty::Float(_), Value::Float(x)) => *x == 0.0,
        (Ty::Bool, Value::Bool(b)) => !*b,
        (Ty::Array(a), Value::Agg(vals)) => {
            let et = p.arrays[a as usize].0;
            vals.iter().all(|x| is_all_zero(p, et, x))
        }
        (Ty::Struct(_) | Ty::Tuple(_), Value::Agg(vals)) => vals
            .iter()
            .enumerate()
            .all(|(i, x)| is_all_zero(p, p.field_ty(t, i as u32), x)),
        // Str/String/Ptr/Slice/Boxed/Fn and any other shape keep an explicit
        // initializer: a zero-length string still needs its `{ ptr, len }`
        // pair, and the rest are not zero-initialized buffers.
        _ => false,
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

mod block;
mod c89;
mod control;
mod expr;
mod frames;
mod pat;
mod program;
pub use c89::transform as c89_transform;
pub use program::emit;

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

pub type SourceLocation<'a> = dyn Fn(crate::source::Span) -> Option<(String, u32, u32)> + 'a;

struct FnEmitter<'a> {
    source_location: &'a SourceLocation<'a>,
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
    /// While emitting a pattern whose bindings borrow ([pat.bind]): a
    /// match or `is` on a place that does not move it, or beneath a
    /// dereference.
    alias_binds: bool,
    /// Bindings that borrow a matched part, held as a pointer to it
    /// (declared in `top`, since the part's lvalue may name temporaries of
    /// a C block that ends before the binding's uses). The binding is the
    /// part itself, so its address is the part's, valid as long as the
    /// matched place is, not that of a copy that ends with the function
    /// ([own.ref.return]).
    aliases: HashMap<LocalId, String>,
    /// Whether the enclosing C function is an `@interrupt` handler: a
    /// `return` in it must write the value to the saved-AX slot rather
    /// than hand it to a C `return`, which the `iret` epilogue discards
    /// (see [`Self::emit_interrupt_return`]).
    interrupt: bool,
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
    pub(super) fn line(&mut self, s: &str) {
        for _ in 0..self.indent {
            self.out.push_str("    ");
        }
        self.out.push_str(s);
        self.out.push('\n');
    }

    pub(super) fn temp(&mut self) -> String {
        self.tmp += 1;
        format!("t{}", self.tmp)
    }

    /// The exit of an `@interrupt` handler carrying a value: the value is
    /// the AX register the interrupted program sees on `iret`. OpenWatcom's
    /// handler epilogue restores every register from the saved frame after
    /// the body runs, so a C `return` (or a write to the by-value frame
    /// parameter) is overwritten before `iret`. The value is therefore
    /// written straight into the frame's saved-AX slot: wcc's prologue
    /// pushes a fixed register set before `mov bp, sp`, and the slot ends
    /// up at a fixed `bp` offset (+22) regardless of the handler body, so
    /// the inline write survives the epilogue. The value is staged through
    /// a local first, because wcc's inline assembler takes a bare symbol
    /// rather than a C cast expression. The handler owns any stack switch:
    /// a C helper cannot return through a different stack. Both explicit
    /// and tail returns use the original interrupt frame.
    pub(super) fn emit_interrupt_return(&mut self, value: Option<&str>) {
        // A valueless return preserves AX.
        if let Some(c) = value {
            let tmp = self.declare_temp(Ty::Int(IntTy::U16), c);
            self.line(&format!("_asm mov ax, {};", tmp));
            self.line("_asm mov word ptr [bp+22], ax;");
        }
    }

    /// Declares a fresh temporary of type `ty` initialized with `init`, and
    /// returns its name. Used where a value must be staged into a bare C
    /// local before it is consumed by inline assembly (wcc's assembler takes
    /// a symbol, not a C cast expression).
    pub(super) fn declare_temp(&mut self, ty: Ty, init: &str) -> String {
        let ct = c_type(self.prog, ty).unwrap_or_else(|| "unsigned".into());
        let t = self.temp();
        self.line(&format!("{} {} = {};", ct, t, init));
        t
    }

    pub(super) fn label(&mut self) -> String {
        self.tmp += 1;
        format!("m{}", self.tmp)
    }

    /// An inline-assembly escape ([hw.asm]): the template is emitted verbatim
    /// on the target. On the DOS target each `;`-separated instruction becomes
    /// one OpenWatcom `_asm` statement, which wcc's inline assembler accepts
    /// as long as each operand is a bare symbol or constant (never a C cast
    /// expression). The template text is the kernel author's responsibility;
    /// the emitter only splits it and wraps each piece.
    pub(super) fn asm_code(&mut self, template: &str) {
        for instr in template.split(';') {
            let instr = instr.trim();
            if instr.is_empty() {
                continue;
            }
            self.line(&format!("_asm {};", instr));
        }
    }

    pub(super) fn needs_drop(&self, t: Ty) -> bool {
        self.prog.needs_drop(t)
    }

    /// Declares a temporary initialized with `init` and returns its name.
    pub(super) fn bind(&mut self, ty: Ty, init: &str) -> Val {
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

    pub(super) fn local_name(&self, id: LocalId) -> String {
        format!("l{}_{}", id, sanitize(&self.func.locals[id].name))
    }

    /// Locals held as C pointers: `mut` parameters, `ref` bindings and
    /// loop variables, and borrowed array parameters.
    pub(super) fn is_ptr_local(&self, id: LocalId) -> bool {
        let l = &self.func.locals[id];
        l.kind == LocalKind::Ref(true)
            || l.kind == LocalKind::Ref(false)
            || param_by_pointer(l.kind, l.ty, self.ret_borrows)
    }

    /// Whether the local owns its value (and has a drop flag).
    pub(super) fn owned(&self, id: LocalId) -> bool {
        if self.captures.contains_key(&id) {
            return false;
        }
        let l = &self.func.locals[id];
        matches!(l.kind, LocalKind::Const | LocalKind::Var | LocalKind::Param(ParamMode::Take))
            && self.needs_drop(l.ty)
    }

    pub(super) fn flag(&self, id: LocalId) -> String {
        format!("d{}", id)
    }

    /// The C lvalue of a local.
    pub(super) fn root(&self, id: LocalId) -> String {
        if let Some(&k) = self.captures.get(&id) {
            let ct = c_type(self.prog, self.func.locals[id].ty).unwrap();
            return format!("(*({} *)envp[{}])", ct, k);
        }
        if let Some(ptr) = self.aliases.get(&id) {
            return format!("(*{})", ptr);
        }
        if self.is_ptr_local(id) {
            format!("(*{})", self.local_name(id))
        } else {
            self.local_name(id)
        }
    }

    /// The C lvalue of a place, and its type. Emits the bounds checks of its
    /// indices; None if an index expression diverges.
    pub(super) fn lvalue(&mut self, p: &Place) -> Option<(String, Ty)> {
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

    pub(super) fn elem_ty(&self, t: Ty) -> Ty {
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
    pub(super) fn seq_parts(&self, lv: &str, t: Ty) -> (String, String) {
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
    pub(super) fn pointer(&mut self, p: &Place) -> Option<String> {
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
    pub(super) fn addr_of(&mut self, e: &Expr) -> Val {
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
    pub(super) fn seq_view(&mut self, e: &Expr) -> Option<(String, String)> {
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
}

pub(super) fn collect_strings(e: &Expr, out: &mut Vec<String>) {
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

pub(super) fn collect_pat_strings(p: &Pat, out: &mut Vec<String>) {
    match p {
        Pat::Str(s) => out.push(s.clone()),
        Pat::Bind(_, Some(sub)) | Pat::Deref(sub) => collect_pat_strings(sub, out),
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

pub(super) fn collect_block_strings(b: &Block, out: &mut Vec<String>) {
    b.for_each_expr(&mut |e| collect_strings(e, out));
}

/// The parts of locals that may be moved out: each gets a drop flag.
pub(super) fn collect_moved_paths(p: &Program, f: &Function, e: &Expr, out: &mut Vec<(LocalId, Path)>) {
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
pub(super) fn param_by_pointer(kind: LocalKind, ty: Ty, ret_borrows: bool) -> bool {
    match kind {
        LocalKind::Param(ParamMode::Mut) => !matches!(ty, Ty::Slice(_)),
        LocalKind::Param(ParamMode::Borrow) => matches!(ty, Ty::Array(_)) || ret_borrows,
        _ => false,
    }
}

/// Whether values of `t` may point into a parameter's storage: a `ref`
/// borrow or a slice view (of an array field, say).
pub(super) fn holds_ref(p: &Program, t: Ty) -> bool {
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

pub(super) fn signature(p: &Program, f: &Function) -> String {
    // An `@interrupt` handler ([unsafe.x86]) uses the target's interrupt
    // calling convention: OpenWatcom's `interrupt` keyword, which saves the
    // registers the handler may clobber and returns with `iret`. The hardware
    // pushes the flag, CS and IP (and, on a fault, an error code) onto the
    // stack before the handler runs. A handler may declare a single parameter
    // of a `@repr(C)` struct laid out like the target's saved-register frame
    // (OpenWatcom's `INTPACKW`); the C emitter passes it by value and the
    // target fills it from the frame, so the handler can read the incoming
    // registers. The return value (when present) is written to the frame's
    // saved AX slot by the handler's epilogue (see `fn_definition`).
    if f.interrupt {
        let mut params = Vec::new();
        for &id in &f.params {
            let l = &f.locals[id];
            if let Some(ct) = c_type(p, l.ty) {
                let name = format!("l{}_{}", id, sanitize(&l.name));
                params.push(format!("{} {}", ct, name));
            }
        }
        let params = if params.is_empty() { "void".to_string() } else { params.join(", ") };
        return format!("static AND_UNUSED interrupt {}({})", mangle(p, f), params);
    }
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
    // Hints from `@inline`, `@inline(never)` and `@cold` ([attr]).
    let hints = match f.inline {
        Some(InlineHint::Cold) => "AND_COLD ",
        Some(InlineHint::Never) => "AND_NOINLINE ",
        // C99 `inline` on an external definition would not emit it.
        Some(InlineHint::Inline) if f.export.is_none() => "inline ",
        _ => "",
    };
    if f.export.is_some() {
        // Exported with C linkage under its `@export` symbol ([ffi.extern]).
        return format!("{hints}{} {}({})", ret, mangle(p, f), params);
    }
    // Unused functions and methods are normal (a type's API is rarely used
    // in full by one program); C should not warn about them.
    format!("static AND_UNUSED {hints}{} {}({})", ret, mangle(p, f), params)
}

/// Whether a type is defined with a C struct by `emit_types`.
pub(super) fn is_aggregate(p: &Program, t: Ty) -> bool {
    match t {
        Ty::Struct(_) | Ty::Tuple(_) | Ty::Enum(_) => is_concrete(p, t),
        Ty::Array(_) | Ty::Slice(_) => is_concrete(p, t) && c_type(p, t).is_some(),
        Ty::Fn(_) => is_concrete(p, t),
        _ => false,
    }
}

/// The C return type and parameter list (after the environment) of a
/// function type, with the calling convention of user functions.
pub(super) fn fn_c_parts(
    p: &Program,
    f: &crate::ir::FnTy,
    names: Option<&[String]>,
) -> (String, Vec<String>) {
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
