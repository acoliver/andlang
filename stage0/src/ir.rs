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
    /// An enum: index into `Program::enums`. User enums come first; each
    /// distinct instance of `Option[T]` / `Result[T, E]` is interned there
    /// too.
    Enum(u32),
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
            Ty::Enum(_) => "enum",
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

/// The prelude generic enums, implemented specially until generics
/// arrive (v0.07).
#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash)]
pub enum Generic {
    /// `enum Option[T] { None, Some(T) }`
    Option,
    /// `enum Result[T, E] { Ok(T), Err(E) }`
    Result,
}

/// An enum ([items.enum]): a user enum or an `Option`/`Result` instance.
#[derive(Debug)]
pub struct EnumDef {
    pub name: String,
    pub copy: bool,
    /// The C type of the tag. Tags are stored as their values.
    pub tag_ty: IntTy,
    pub variants: Vec<VariantDef>,
    /// For `Option`/`Result` instances, the type arguments.
    pub generic: Option<(Generic, Vec<Ty>)>,
}

#[derive(Debug)]
pub struct VariantDef {
    pub name: String,
    pub tag: i128,
    /// Positional fields are named `0`, `1`, ...
    pub fields: Vec<FieldDef>,
}

/// A pattern ([pat.forms]), resolved against the type of the value it
/// matches. Integer values are those of that type.
#[derive(Debug, Clone)]
pub enum Pat {
    Wild,
    /// Binds the matched value (`x`, `var x`), or `x @ sub`.
    Bind(LocalId, Option<Box<Pat>>),
    Int(i128),
    /// Inclusive bounds.
    Range(i128, i128),
    Bool(bool),
    Str(String),
    Tuple(Vec<Pat>),
    /// Struct fields by index; fields not listed are not tested.
    Struct(u32, Vec<(u32, Pat)>),
    /// Enum, variant, and payload fields by index.
    Variant(u32, u32, Vec<(u32, Pat)>),
    Or(Vec<Pat>),
}

#[derive(Debug)]
pub struct Arm {
    pub pat: Pat,
    pub guard: Option<Expr>,
    pub body: Expr,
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

/// Built-in methods of `str` supported by stage0 ([types.string]).
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum StrFn {
    /// `s.len()`: the length in bytes.
    Len,
    IsEmpty,
    /// `s.byte_at(i)`: panics if `i >= s.len()`.
    ByteAt,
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
    /// Bound by a pattern (`match`, `is`, destructuring): assigned where the
    /// pattern matches rather than declared by a `Let`.
    pub pattern: bool,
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
    /// Formatted with `Display`.
    Value(Expr),
    /// Formatted with `Debug` (strings quoted and escaped).
    Debug(Expr),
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
    /// Enum construction: enum, variant, and the payload values in
    /// evaluation (source) order with their field indices.
    Variant(u32, u32, Vec<(u32, Expr)>),
    /// `match`: arms are tried in order; the checker guarantees that one
    /// matches. `moves` is true when the scrutinee is consumed even if it
    /// is a place (`x?`, `x.unwrap()`); otherwise matching a place only
    /// borrows it ([pat.bind]).
    Match {
        scrutinee: Box<Expr>,
        arms: Vec<Arm>,
        moves: bool,
    },
    /// A method of `str`: the receiver, then the arguments.
    StrCall(StrFn, Vec<Expr>),
    /// `expr is pattern`: true if it matches, binding the pattern's names.
    /// Also the lowering of binding statements with patterns, which move
    /// the parts they bind (`moves`), as `Match` does.
    Is(Box<Expr>, Pat, bool),
    /// The tag of a C-like enum value (`c as u8`), with the tag of each
    /// variant.
    Tag(Box<Expr>, Vec<i128>),
    /// `Enum.from_tag(x)`: `Some` of the variant with tag `x`, else `None`.
    FromTag(u32, Box<Expr>),
    /// A panic with its message ([err.panic]).
    Panic(Vec<FmtPart>),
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
    pub enums: Vec<EnumDef>,
}

impl Program {
    /// [own.copy]: primitives, `copy struct`s, and tuples of copy types.
    pub fn is_copy(&self, t: Ty) -> bool {
        match t {
            Ty::Struct(s) => self.structs[s as usize].copy,
            Ty::Tuple(t) => self.tuples[t as usize].iter().all(|&e| self.is_copy(e)),
            Ty::Enum(e) => self.enums[e as usize].copy,
            _ => true,
        }
    }

    /// Type of field `i` of a struct or tuple type, or of the enum payload
    /// field encoded by `variant_field`.
    pub fn field_ty(&self, t: Ty, i: u32) -> Ty {
        match t {
            Ty::Enum(e) => {
                let (v, f) = decode_variant_field(i);
                self.enums[e as usize].variants[v as usize].fields[f as usize].ty
            }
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
            Ty::Enum(e) => self.enums[e as usize].name.clone(),
            Ty::Tuple(t) => {
                let elems: Vec<String> = self.tuples[t as usize].iter().map(|&e| self.ty_name(e)).collect();
                format!("({})", elems.join(", "))
            }
            t => t.name().to_string(),
        }
    }
}

/// Path element for field `f` of the payload of variant `v`: a part of an
/// enum value in a pattern-bound path ([own.move] tracks moves per path).
pub fn variant_field(v: u32, f: u32) -> u32 {
    debug_assert!(v < 0x8000 && f < 0x1_0000);
    0x8000_0000 | (v << 16) | f
}

pub fn decode_variant_field(i: u32) -> (u32, u32) {
    ((i >> 16) & 0x7fff, i & 0xffff)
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
