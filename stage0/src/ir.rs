//! Typed, checked program. Every expression carries its resolved type and
//! source location. This grows into the core language of [sem.core]
//! (monomorphized, explicit drops and checks) over the following milestones.

pub use crate::ast::{BinOp, ParamMode, UnOp};
use crate::source::Span;

#[derive(Clone, Copy, Debug, PartialEq, Eq, Hash)]
pub enum IntTy {
    I8,
    I16,
    I32,
    I64,
    Isize,
    U8,
    U16,
    U32,
    U64,
    Usize,
}

impl IntTy {
    pub const ALL: [IntTy; 10] = [
        IntTy::I8,
        IntTy::I16,
        IntTy::I32,
        IntTy::I64,
        IntTy::Isize,
        IntTy::U8,
        IntTy::U16,
        IntTy::U32,
        IntTy::U64,
        IntTy::Usize,
    ];

    pub fn name(self) -> &'static str {
        match self {
            IntTy::I8 => "i8",
            IntTy::I16 => "i16",
            IntTy::I32 => "i32",
            IntTy::I64 => "i64",
            IntTy::Isize => "isize",
            IntTy::U8 => "u8",
            IntTy::U16 => "u16",
            IntTy::U32 => "u32",
            IntTy::U64 => "u64",
            IntTy::Usize => "usize",
        }
    }

    pub fn from_name(s: &str) -> Option<IntTy> {
        IntTy::ALL.into_iter().find(|t| t.name() == s)
    }

    pub fn signed(self) -> bool {
        matches!(self, IntTy::I8 | IntTy::I16 | IntTy::I32 | IntTy::I64 | IntTy::Isize)
    }

    /// Width in bits. `isize`/`usize` are pointer-sized; for compile-time
    /// range checks they are treated as 64 bits, and for lossless `as`
    /// conversions as "at least 32 and at most 64" ([types.conv]).
    pub fn bits(self) -> u32 {
        match self {
            IntTy::I8 | IntTy::U8 => 8,
            IntTy::I16 | IntTy::U16 => 16,
            IntTy::I32 | IntTy::U32 => 32,
            IntTy::I64 | IntTy::U64 | IntTy::Isize | IntTy::Usize => 64,
        }
    }

    pub fn is_pointer_sized(self) -> bool {
        matches!(self, IntTy::Isize | IntTy::Usize)
    }

    pub fn min(self) -> i128 {
        if self.signed() {
            -(1i128 << (self.bits() - 1))
        } else {
            0
        }
    }

    pub fn max(self) -> i128 {
        if self.signed() {
            (1i128 << (self.bits() - 1)) - 1
        } else {
            (1i128 << self.bits()) - 1
        }
    }

    /// Every value of this type is exactly representable in `f`.
    pub fn converts_losslessly_to_float(self, f: FloatTy) -> bool {
        let (lo, hi) = self.widest_range();
        let limit = 1i128 << f.mantissa_digits();
        -limit <= lo && hi <= limit
    }

    /// Range of values representable on every supported target (pointer
    /// width 32 or 64 bits).
    fn portable_range(self) -> (i128, i128) {
        match self {
            IntTy::Isize => (IntTy::I32.min(), IntTy::I32.max()),
            IntTy::Usize => (0, IntTy::U32.max()),
            t => (t.min(), t.max()),
        }
    }

    /// Largest possible range on any supported target.
    fn widest_range(self) -> (i128, i128) {
        match self {
            IntTy::Isize => (IntTy::I64.min(), IntTy::I64.max()),
            IntTy::Usize => (0, IntTy::U64.max()),
            t => (t.min(), t.max()),
        }
    }

    /// `self as target` is lossless on every target ([types.conv]).
    pub fn converts_losslessly_to(self, target: IntTy) -> bool {
        let (lo, hi) = self.widest_range();
        let (tlo, thi) = target.portable_range();
        tlo <= lo && hi <= thi
    }
}

#[derive(Clone, Copy, Debug, PartialEq, Eq, Hash)]
pub enum FloatTy {
    F32,
    F64,
}

impl FloatTy {
    pub fn name(self) -> &'static str {
        match self {
            FloatTy::F32 => "f32",
            FloatTy::F64 => "f64",
        }
    }

    /// Number of significand bits including the implicit bit: integers up
    /// to 2^digits are exactly representable.
    pub fn mantissa_digits(self) -> u32 {
        match self {
            FloatTy::F32 => 24,
            FloatTy::F64 => 53,
        }
    }
}

#[derive(Clone, Copy, Debug, PartialEq, Eq, Hash)]
pub enum Ty {
    Int(IntTy),
    Float(FloatTy),
    Bool,
    Str,
    Unit,
    Never,
    /// A struct type: index into `Program::structs`.
    Struct(u32),
    /// A tuple type: index into the tuple table (`Program::tuples`), which
    /// interns each distinct list of element types.
    Tuple(u32),
    /// Inference variable; only present while a function is being checked.
    Infer(u32),
    /// Type of an expression that already produced an error; unifies with
    /// everything so that one mistake gives one diagnostic.
    Error,
}

impl Ty {
    pub fn name(self) -> &'static str {
        match self {
            Ty::Int(t) => t.name(),
            Ty::Float(t) => t.name(),
            Ty::Bool => "bool",
            Ty::Str => "str",
            Ty::Unit => "()",
            Ty::Never => "Never",
            Ty::Struct(_) => "struct",
            Ty::Tuple(_) => "tuple",
            Ty::Infer(_) => "_",
            Ty::Error => "{error}",
        }
    }
}

/// A struct declaration ([items.struct]). Field types are resolved.
#[derive(Debug)]
pub struct StructDef {
    pub name: String,
    pub copy: bool,
    /// Tuple structs have fields named `0`, `1`, ...
    pub tuple: bool,
    pub fields: Vec<FieldDef>,
}

#[derive(Debug)]
pub struct FieldDef {
    pub name: String,
    pub ty: Ty,
}

/// A `static` item ([items.static]): a single immutable object.
#[derive(Debug)]
pub struct StaticDef {
    pub name: String,
    pub ty: Ty,
    pub value: crate::consteval::Value,
}

/// A place: a local or static and a path of field indices into it.
#[derive(Debug, Clone, PartialEq)]
pub struct Place {
    pub root: Root,
    pub path: Vec<u32>,
}

#[derive(Debug, Clone, Copy, PartialEq)]
pub enum Root {
    Local(LocalId),
    Static(usize),
}

/// Built-in methods of `f32`/`f64` ([types.float], `std.math`). All are
/// exact or correctly rounded, so results are identical on every target.
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum FloatFn {
    Sqrt,
    Abs,
    Floor,
    Ceil,
    Round,
    Trunc,
    Min,
    Max,
    IsNan,
    IsFinite,
}

impl FloatFn {
    pub fn from_name(name: &str) -> Option<FloatFn> {
        Some(match name {
            "sqrt" => FloatFn::Sqrt,
            "abs" => FloatFn::Abs,
            "floor" => FloatFn::Floor,
            "ceil" => FloatFn::Ceil,
            "round" => FloatFn::Round,
            "trunc" => FloatFn::Trunc,
            "min" => FloatFn::Min,
            "max" => FloatFn::Max,
            "is_nan" => FloatFn::IsNan,
            "is_finite" => FloatFn::IsFinite,
            _ => return None,
        })
    }

    /// Number of arguments besides the receiver.
    pub fn arity(self) -> usize {
        match self {
            FloatFn::Min | FloatFn::Max => 1,
            _ => 0,
        }
    }

    pub fn returns_bool(self) -> bool {
        matches!(self, FloatFn::IsNan | FloatFn::IsFinite)
    }
}

#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum Builtin {
    Print,
    Println,
    Eprint,
    Eprintln,
}

impl Builtin {
    pub fn from_name(name: &str) -> Option<Builtin> {
        Some(match name {
            "print" => Builtin::Print,
            "println" => Builtin::Println,
            "eprint" => Builtin::Eprint,
            "eprintln" => Builtin::Eprintln,
            _ => return None,
        })
    }

    pub fn to_stderr(self) -> bool {
        matches!(self, Builtin::Eprint | Builtin::Eprintln)
    }

    pub fn newline(self) -> bool {
        matches!(self, Builtin::Println | Builtin::Eprintln)
    }
}

pub type LocalId = usize;

#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum LocalKind {
    /// `const` binding (also the variable of a `for` loop).
    Const,
    /// `var` binding.
    Var,
    /// Function parameter with its mode. `mut` parameters are passed by
    /// reference.
    Param(ParamMode),
}

#[derive(Debug)]
pub struct Local {
    pub name: String,
    pub ty: Ty,
    pub kind: LocalKind,
    pub decl: Span,
}

#[derive(Debug, Clone, Copy)]
pub struct Loc {
    pub span: Span,
    pub line: u32,
    pub col: u32,
}

#[derive(Debug)]
pub struct Expr {
    pub kind: ExprKind,
    pub ty: Ty,
    pub loc: Loc,
}

#[derive(Debug)]
pub enum FmtPart {
    Text(String),
    Value(Expr),
}

#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum Conversion {
    /// Value-preserving (checked at compile time).
    Lossless,
    /// `as!`: integers wrap, floats to integers saturate (NaN to 0),
    /// everything else rounds to nearest.
    Wrapping,
}

#[derive(Debug)]
pub enum CallArg {
    /// To a borrow parameter: read-only, not moved. Passed by value in C
    /// (the callee cannot modify it and nothing is destroyed yet).
    Borrow(Expr),
    /// To a `take` parameter: moved if not copy.
    Take(Expr),
    /// `mut place`: exclusive borrow, passed by pointer.
    Mut(Place, Loc),
}

/// Identifies a loop within its function, for `break`/`continue` targets.
pub type LoopId = usize;

#[derive(Debug)]
pub enum ExprKind {
    Int(i128),
    /// For `f32`, the value is exactly representable as `f32`.
    Float(f64),
    /// An unsuffixed float literal whose type is not known yet. Only exists
    /// during checking: it is parsed for its final type (rounding once,
    /// directly from the decimal text) before the IR leaves the checker.
    FloatLit(String),
    Bool(bool),
    Str(String),
    Unit,
    Local(LocalId),
    /// Read of a static.
    Static(usize),
    /// `take place`: read the place and leave it uninitialized.
    Take(Place),
    /// Field `i` of a struct or tuple value (declaration order).
    Field(Box<Expr>, u32),
    /// Struct construction: the field values in evaluation (source) order,
    /// each with its field index. Every field appears exactly once.
    Struct(u32, Vec<(u32, Expr)>),
    Tuple(Vec<Expr>),
    Unary(UnOp, Box<Expr>),
    Binary(BinOp, Box<Expr>, Box<Expr>),
    Convert(Conversion, Box<Expr>),
    If(Box<Expr>, Block, Option<Block>),
    Block(Block),
    /// Call a user function (index into `Program::fns`).
    Call(usize, Vec<CallArg>),
    /// A printing built-in with its (already formatted) pieces.
    Print(Builtin, Vec<FmtPart>),
    /// `std.process.exit(code)`.
    Exit(Box<Expr>),
    /// A float method: the receiver, then the arguments.
    FloatCall(FloatFn, Vec<Expr>),
    Loop(LoopId, Block),
    While(LoopId, Box<Expr>, Block),
    /// `for var in start..end` (or `..=` if inclusive).
    For {
        id: LoopId,
        var: LocalId,
        start: Box<Expr>,
        end: Box<Expr>,
        inclusive: bool,
        body: Block,
    },
    Break(LoopId, Option<Box<Expr>>),
    Continue(LoopId),
    Return(Option<Box<Expr>>),
}

#[derive(Debug)]
pub enum Stmt {
    Let(LocalId, Option<Expr>),
    Assign(Place, Expr),
    /// `x op= value`: `value` is evaluated first, then `x op value` is
    /// stored ([expr.order]).
    CompoundAssign(Place, BinOp, Expr, Loc),
    /// An expression statement; its value is discarded (and, being a
    /// discarded value, not moved).
    Expr(Expr),
}

#[derive(Debug)]
pub struct Block {
    pub stmts: Vec<Stmt>,
    pub tail: Option<Box<Expr>>,
    pub ty: Ty,
}

#[derive(Debug)]
pub struct Function {
    pub name: String,
    /// Parameters, in order; each is a local.
    pub params: Vec<LocalId>,
    pub ret: Ty,
    pub locals: Vec<Local>,
    pub body: Block,
    /// Number of loops (loop ids are `0..loops`).
    pub loops: usize,
}

#[derive(Debug)]
pub struct Program {
    /// Package name used in symbol mangling.
    pub package: String,
    /// Module name used in symbol mangling.
    pub module: String,
    /// Source path relative to the package root, used in panic locations.
    pub file_name: String,
    pub fns: Vec<Function>,
    pub main: usize,
    pub structs: Vec<StructDef>,
    pub tuples: Vec<Vec<Ty>>,
    pub statics: Vec<StaticDef>,
}

impl Program {
    /// [own.copy]: primitives, `copy struct`s, and tuples of copy types.
    pub fn is_copy(&self, t: Ty) -> bool {
        match t {
            Ty::Struct(s) => self.structs[s as usize].copy,
            Ty::Tuple(t) => self.tuples[t as usize].iter().all(|&e| self.is_copy(e)),
            _ => true,
        }
    }

    /// Type of field `i` of a struct or tuple type.
    pub fn field_ty(&self, t: Ty, i: u32) -> Ty {
        match t {
            Ty::Struct(s) => self.structs[s as usize].fields[i as usize].ty,
            Ty::Tuple(t) => self.tuples[t as usize][i as usize],
            other => unreachable!("field of non-aggregate type {:?}", other),
        }
    }

    /// The type of a place.
    pub fn place_ty(&self, f: &Function, p: &Place) -> Ty {
        let mut t = match p.root {
            Root::Local(id) => f.locals[id].ty,
            Root::Static(s) => self.statics[s].ty,
        };
        for &i in &p.path {
            t = self.field_ty(t, i);
        }
        t
    }

    /// Human-readable name of a type.
    pub fn ty_name(&self, t: Ty) -> String {
        match t {
            Ty::Struct(s) => self.structs[s as usize].name.clone(),
            Ty::Tuple(t) => {
                let elems: Vec<String> = self.tuples[t as usize].iter().map(|&e| self.ty_name(e)).collect();
                format!("({})", elems.join(", "))
            }
            t => t.name().to_string(),
        }
    }
}

/// If `e` is a place expression (a local or static, or a field path into
/// one), returns the place.
pub fn place_of(e: &Expr) -> Option<Place> {
    match &e.kind {
        ExprKind::Local(id) => Some(Place { root: Root::Local(*id), path: Vec::new() }),
        ExprKind::Static(s) => Some(Place { root: Root::Static(*s), path: Vec::new() }),
        ExprKind::Field(base, i) => {
            let mut p = place_of(base)?;
            p.path.push(*i);
            Some(p)
        }
        _ => None,
    }
}

impl Place {
    /// Whether two places overlap (one is a prefix of the other).
    pub fn overlaps(&self, other: &Place) -> bool {
        self.root == other.root && {
            let n = self.path.len().min(other.path.len());
            self.path[..n] == other.path[..n]
        }
    }
}

#[cfg(test)]
mod tests {
    use super::IntTy::*;

    #[test]
    fn lossless_conversions() {
        assert!(U8.converts_losslessly_to(I16));
        assert!(!I8.converts_losslessly_to(U64));
        assert!(U32.converts_losslessly_to(Usize));
        assert!(!U64.converts_losslessly_to(Usize));
        assert!(Usize.converts_losslessly_to(U64));
        assert!(!Usize.converts_losslessly_to(I64));
        assert!(I32.converts_losslessly_to(Isize));
        assert!(!I64.converts_losslessly_to(Isize));
        assert!(Isize.converts_losslessly_to(I64));
    }
}
