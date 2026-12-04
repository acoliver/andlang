//! Typed, checked program. Every expression carries its resolved type and
//! source location. This grows into the core language of [sem.core]
//! (monomorphized, explicit drops and checks) over the following milestones.

pub use crate::ast::{BinOp, ParamMode, UnOp};
use crate::source::Span;

pub mod dump;
mod walk;
pub use walk::*;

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
    /// A Unicode scalar value ([types.char]).
    Char,
    /// The owned, growable string ([types.string]).
    String,
    /// `std.fmt.Formatter`, the sink a `fmt` implementation writes to
    /// ([trait.builtin]); always borrowed.
    Formatter,
    /// `[T; N]`: index into `Program::arrays`.
    Array(u32),
    /// `[T]`, a borrowed view: index into `Program::slices`.
    Slice(u32),
    /// `Box[T]`: index into `Program::boxes`.
    Boxed(u32),
    /// `fn(A, mut B) -> R` ([types.fn]): index into `Program::fn_types`.
    Fn(u32),
    /// `ref T` / `mut ref T` ([own.ref]): index into `Program::refs`.
    Ref(u32),
    /// `*T` / `*mut T` ([unsafe.ptr]): also an index into `Program::refs`.
    Ptr(u32),
    /// A generic parameter ([gen.decl]); only in templates, which are not
    /// emitted.
    Param(u32),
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
            Ty::Char => "char",
            Ty::String => "String",
            Ty::Formatter => "Formatter",
            Ty::Array(_) => "array",
            Ty::Slice(_) => "slice",
            Ty::Boxed(_) => "Box",
            Ty::Fn(_) => "fn",
            Ty::Ref(_) => "ref",
            Ty::Ptr(_) => "*",
            Ty::Unit => "()",
            Ty::Never => "Never",
            Ty::Struct(_) => "struct",
            Ty::Tuple(_) => "tuple",
            Ty::Enum(_) => "enum",
            Ty::Infer(_) => "_",
            Ty::Param(_) => "type parameter",
            Ty::Error => "{error}",
        }
    }
}

/// A struct declaration ([items.struct]). Field types are resolved.
#[derive(Debug)]
pub struct StructDef {
    pub name: String,
    /// The declaring module; C names of types from other modules are qualified by it.
    pub module: crate::source::ModuleId,
    /// A generic struct's definition (its fields mention parameters); only
    /// its instances are emitted.
    pub template: bool,
    /// An instance of a generic struct.
    pub instance: bool,
    pub copy: bool,
    /// `scoped struct` ([own.scoped]).
    pub scoped: bool,
    /// The `Drop.drop` implementation (index into `Program::fns`).
    pub drop_fn: Option<usize>,
    /// Tuple structs have fields named `0`, `1`, ...
    pub tuple: bool,
    /// The standard `List`: indexed and iterated through its first two
    /// fields (data pointer, length).
    pub seq: bool,
    pub fields: Vec<FieldDef>,
}

#[derive(Debug)]
pub struct FieldDef {
    pub name: String,
    pub ty: Ty,
    /// Declared `ref(static) str`: holds only static strings.
    pub static_ref: bool,
}

/// The prelude generic enums, implemented specially until generics
/// arrive (v0.07).
#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash)]
pub enum Generic {
    /// `enum Option[T] { None, Some(T) }`
    Option,
    /// `enum Result[T, E] { Ok(T), Err(E) }`
    Result,
    /// A user generic enum: its template (index into `enums`).
    User(u32),
}

/// An enum ([items.enum]): a user enum or an `Option`/`Result` instance.
#[derive(Debug)]
pub struct EnumDef {
    pub name: String,
    /// The declaring module (the standard library for built-in instances).
    pub module: crate::source::ModuleId,
    /// A generic enum's definition; only its instances are emitted.
    pub template: bool,
    pub copy: bool,
    /// `scoped enum` ([own.scoped]).
    pub scoped: bool,
    /// The `Drop.drop` implementation (index into `Program::fns`).
    pub drop_fn: Option<usize>,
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
    /// Matches what a borrow points to ([pat.bind]: bindings beneath it
    /// borrow).
    Deref(Box<Pat>),
}

#[derive(Debug, Clone)]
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

/// A place: a local or static and a path of projections into it.
#[derive(Debug, Clone, PartialEq)]
pub struct Place {
    pub root: Root,
    pub path: Vec<Proj>,
}

/// One step of a place's path.
#[derive(Debug, Clone)]
pub enum Proj {
    /// Field `i` of a struct or tuple, or a `variant_field` of an enum
    /// payload.
    Field(u32),
    /// Element of an array or slice; the index is evaluated (and checked)
    /// when the place is used. The location is that of the indexing
    /// expression, for the out-of-bounds panic.
    Index(Box<Expr>, Loc),
    /// The value owned by a `Box`.
    Deref,
}

/// Index projections compare equal to each other: indices are not tracked
/// ([own.excl]), so two element places may overlap.
impl PartialEq for Proj {
    fn eq(&self, other: &Proj) -> bool {
        match (self, other) {
            (Proj::Field(a), Proj::Field(b)) => a == b,
            (Proj::Index(..), Proj::Index(..)) | (Proj::Deref, Proj::Deref) => true,
            _ => false,
        }
    }
}

impl Place {
    pub fn local(id: LocalId) -> Place {
        Place { root: Root::Local(id), path: Vec::new() }
    }

    /// The leading field indices of the path, up to the first index or
    /// dereference: the part of the place that move tracking follows.
    pub fn field_prefix(&self) -> Vec<u32> {
        self.path
            .iter()
            .map_while(|p| match p {
                Proj::Field(i) => Some(*i),
                _ => None,
            })
            .collect()
    }

    /// Whether every step is a field (no index or dereference).
    pub fn is_fields_only(&self) -> bool {
        self.path.iter().all(|p| matches!(p, Proj::Field(_)))
    }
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
    /// `ref x = place` / `mut ref x = place`, and the element variable of
    /// `for x in xs` / `for x in mut xs`: a pointer to a place
    /// ([stmt.ref]). `true` if the borrow is exclusive.
    Ref(bool),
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

#[derive(Debug, Clone, Copy, PartialEq)]
pub struct Loc {
    pub span: Span,
    pub line: u32,
    pub col: u32,
}

#[derive(Debug, Clone)]
pub struct Expr {
    pub kind: ExprKind,
    pub ty: Ty,
    pub loc: Loc,
}

#[derive(Debug, Clone)]
pub enum FmtPart {
    Text(String),
    /// Formatted with `Display`.
    Value(Expr),
    /// Formatted with `Debug` (strings quoted and escaped).
    Debug(Expr),
    /// Formatted with a format specification ([std.fmt.spec]).
    Spec(Expr, FmtSpec),
    /// Formatted by a user `Display.fmt` or `Debug.fmt` implementation:
    /// the function, and (in a template, until resolved) the type
    /// arguments of the trait method it stands for.
    User(Expr, usize, Vec<Ty>),
}

/// `[[fill]align][sign][#][0][width][.precision][type]` ([std.fmt.spec]).
#[derive(Debug, Clone, Copy, PartialEq)]
pub struct FmtSpec {
    pub fill: char,
    /// `<`, `>`, `^`, or None for the type's default.
    pub align: Option<char>,
    pub plus: bool,
    pub alt: bool,
    pub zero: bool,
    pub width: Option<u32>,
    pub precision: Option<u32>,
    /// `' '` (Display), `?`, `x`, `X`, `o`, `b`, `e` or `E`.
    pub kind: char,
}

/// The sources a `for` loop can iterate over before the iteration
/// protocol arrives with traits (v0.07).
#[derive(Debug, Clone)]
pub enum IterSrc {
    /// The elements of an array or slice place, by pointer (`true`:
    /// exclusive, `for x in mut xs`). The span is present for a source
    /// written as a place, not for a temporary lowered to a hidden local.
    Elems(Place, bool, Option<Span>),
    /// `s.chars()`, `s.bytes()`, `s.char_indices()` on a `str` value.
    Chars(Box<Expr>),
    Bytes(Box<Expr>),
    CharIndices(Box<Expr>),
    /// `s.split(sep)`.
    Split(Box<Expr>, Box<Expr>),
    Lines(Box<Expr>),
}

/// Built-in functions and methods of the standard types ([std.modules]).
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum Intrinsic {
    // `std.ptr` and raw pointer methods ([unsafe.ptr])
    PtrNull,
    PtrIsNull,
    PtrAdd,
    PtrOffset,
    PtrRead,
    PtrWrite,
    PtrCopy,
    PtrCopyNonoverlapping,
    /// `std.ptr.addr_of(x)` / `addr_of_mut(mut x)` (the place argument).
    PtrAddrOf,
    /// `xs.as_ptr()` / `as_mut_ptr()` of an array, slice, `str` or `String`.
    AsPtr,
    // `std.mem` ([mem.manual])
    MemSwap,
    MemReplace,
    MemForget,
    MemAlloc,
    MemRealloc,
    MemFree,
    // `String`
    StringNew,
    StringFrom,
    StringWithCapacity,
    StringPush,
    StringPushStr,
    StringAsStr,
    StringClear,
    StringTruncate,
    StringPop,
    StringClone,
    // `str`
    StartsWith,
    EndsWith,
    Contains,
    Find,
    Trim,
    TrimStart,
    TrimEnd,
    StripPrefix,
    ToString,
    ToUpper,
    ToLower,
    EqIgnoreAsciiCase,
    // `char`
    IsAlphabetic,
    IsNumeric,
    IsAlphanumeric,
    IsWhitespace,
    IsAscii,
    IsAsciiDigit,
    IsAsciiAlphabetic,
    ToDigit,
    ToAsciiLowercase,
    ToAsciiUppercase,
    LenUtf8,
    CharFromU32,
    // arrays and slices
    SliceLen,
    SliceIsEmpty,
    SliceContains,
    SliceSwap,
    SliceReverse,
    SliceFill,
    // integers
    IntAbs,
    IntPow,
    IntMin,
    IntMax,
    WrappingAdd,
    WrappingSub,
    WrappingMul,
    WrappingNeg,
    WrappingShl,
    WrappingShr,
    CheckedAdd,
    CheckedSub,
    CheckedMul,
    CheckedDiv,
    CheckedRem,
    CheckedNeg,
    CheckedShl,
    SaturatingAdd,
    SaturatingSub,
    SaturatingMul,
    CountOnes,
    LeadingZeros,
    TrailingZeros,
    IntToString,
    // floats
    Powi,
    Powf,
    FloatToString,
    // `Box`
    BoxNew,
    BoxIntoInner,
    /// `f.write_str(s)` on a `Formatter`.
    FormatterWriteStr,
}

#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum Conversion {
    /// Value-preserving (checked at compile time).
    Lossless,
    /// `as!`: integers wrap, floats to integers saturate (NaN to 0),
    /// everything else rounds to nearest.
    Wrapping,
}

#[derive(Debug, Clone)]
pub enum CallArg {
    /// To a borrow parameter: read-only, not moved. Passed by value in C
    /// (the callee cannot modify it and nothing is destroyed yet).
    Borrow(Expr),
    /// To a `take` parameter: moved if not copy.
    Take(Expr),
    /// `mut place`: exclusive borrow, passed by pointer.
    Mut(Place, Loc),
    /// `mut place[a..b]` to a `mut` slice parameter: the view (a `Slice`
    /// expression of the place) is materialized and passed by pointer; the
    /// place is exclusively borrowed for the call.
    MutView(Expr, Place, Loc),
}

/// Identifies a loop within its function, for `break`/`continue` targets.
pub type LoopId = usize;

#[derive(Debug, Clone)]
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
    /// A read of a place that moves it (inserted by move checking for
    /// every consumed non-copy place, [own.move]).
    Move(Place),
    /// A temporary that is only borrowed: destroyed at the end of the
    /// enclosing statement ([own.drop]). Inserted by move checking around
    /// borrowed non-place values whose type has a destructor.
    Temp(Box<Expr>),
    /// `base[index]` (bounds-checked).
    Index(Box<Expr>, Box<Expr>),
    /// The value inside a `Box` (auto-dereference, [expr.method]).
    Deref(Box<Expr>),
    /// A `char` value (a Unicode scalar value).
    Char(u32),
    /// `[a, b, c]`
    Array(Vec<Expr>),
    /// `[value; count]` (the value is a copy type).
    Repeat(Box<Expr>, u64),
    /// A view `base[lo..hi]` (`hi` inclusive if `inclusive`) of an array,
    /// slice, `str` or `String`. `base` is a place or a borrowed value.
    Slice {
        base: Box<Expr>,
        lo: Option<Box<Expr>>,
        hi: Option<Box<Expr>>,
        inclusive: bool,
    },
    /// An interpolated string: a new `String` ([lex.literal.interp]).
    Format(Vec<FmtPart>),
    /// A built-in function or method.
    Intrinsic(Intrinsic, Vec<CallArg>),
    /// `for` over the elements of a collection or the pieces of a string.
    /// `index` is the position for `enumerate()` and `char_indices()`.
    ForEach {
        id: LoopId,
        index: Option<LocalId>,
        var: LocalId,
        src: IterSrc,
        body: Block,
    },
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
    /// A call of a generic function whose type arguments mention generic
    /// parameters; only in templates.
    GenericCall(usize, Vec<Ty>, Vec<CallArg>),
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
    /// Whether contract checks of this level run in the final build
    /// ([contract.check]); a constant of the build, not of the program.
    ContractsOn(ContractLevel),
    /// A contract check that failed ([contract.check]).
    ContractFail(Box<ContractFailure>),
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
    /// A non-escaping closure ([expr.closure]): its parameters, its body,
    /// the enclosing function's locals it captures (by pointer; `true`: it
    /// assigns or mutably borrows them), and the range of locals declared
    /// in it, parameters included.
    Closure {
        params: Vec<LocalId>,
        body: Box<Expr>,
        captures: Vec<(LocalId, bool)>,
        locals: (usize, usize),
    },
    /// A function item used as a value of a function type ([types.fn]).
    FnRef(usize),
    /// A call of a value of a function type.
    CallValue(Box<Expr>, Vec<CallArg>),
    /// A borrow of a place as a value of type `ref T` (`true`: `mut ref`).
    AddrOf(Place, bool),
    /// A pointer-like value reinterpreted as another pointer-like type of
    /// the same representation: pointer casts, `*mut T` to `*T`, and a
    /// borrow of the value a raw pointer points to ([unsafe.ptr]).
    PtrCast(Box<Expr>),
    /// `std.mem.size_of[T]()` (`false`) and `align_of[T]()` (`true`).
    SizeOf(Ty, bool),
}

#[derive(Debug, Clone)]
pub enum Stmt {
    Let(LocalId, Option<Expr>),
    /// `ref x = place` / `mut ref x = place` ([stmt.ref]).
    LetRef(LocalId, Place),
    /// `defer { ... }` ([stmt.defer]): runs when the enclosing block exits.
    Defer(Block),
    Assign(Place, Expr),
    /// `x op= value`: `value` is evaluated first, then `x op value` is
    /// stored ([expr.order]).
    CompoundAssign(Place, BinOp, Expr, Loc),
    /// An expression statement; its value is discarded (and, being a
    /// discarded value, not moved).
    Expr(Expr),
}

#[derive(Debug, Clone)]
pub struct Block {
    pub stmts: Vec<Stmt>,
    pub tail: Option<Box<Expr>>,
    pub ty: Ty,
}

/// How a function relates to generics ([gen.compile]).
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum FnKind {
    Normal,
    /// A generic function checked with opaque parameters; not emitted.
    Template,
    /// A generic function specialized to concrete types; its diagnostics
    /// were reported by the template.
    Instance,
    /// A foreign function declared in an `extern "C"` block ([ffi.extern]);
    /// `name` is its C symbol.
    Extern,
}

#[derive(Debug)]
pub struct Function {
    pub kind: FnKind,
    pub name: String,
    /// Declaring package and module, never the module or alias at a use site.
    pub module: crate::source::ModuleId,
    pub source: crate::source::SourceId,
    /// Parameters, in order; each is a local.
    pub params: Vec<LocalId>,
    pub ret: Ty,
    pub locals: Vec<Local>,
    pub body: Block,
    /// Number of loops (loop ids are `0..loops`).
    pub loops: usize,
    /// Only the first argument can contribute to a returned borrow.
    pub borrows_first: bool,
    /// The C symbol of a function exported with `@export` ([ffi.extern]).
    pub export: Option<String>,
    /// Has `requires` clauses: a failed one reports the call site, so calls
    /// record it ([contract.check]).
    pub preconditions: bool,
    /// `@inline`, `@inline(never)` or `@cold`: a hint for the C compiler.
    pub inline: Option<crate::ast::InlineHint>,
}

impl Function {
    /// Standard library panics report the user call site.
    pub fn is_std(&self) -> bool {
        self.module.package == crate::source::PackageId::Std
    }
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
    /// Interned `[T; N]` types: element type and length.
    pub arrays: Vec<(Ty, u64)>,
    /// Interned `[T]` types: element type.
    pub slices: Vec<Ty>,
    /// Interned `Box[T]` types: the boxed type.
    pub boxes: Vec<Ty>,
    /// Interned function types.
    pub fn_types: Vec<FnTy>,
    /// Libraries named by `@link` on foreign functions, sorted and without
    /// duplicates; the program is linked with each ([ffi.extern]).
    pub link_libraries: Vec<String>,
    /// Interned borrow types: the borrowed type, and whether exclusive.
    pub refs: Vec<(Ty, bool)>,
}

/// Which contract checks run: `requires(safety)` clauses run unless
/// contracts are off; the others only with `--contracts=all`.
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum ContractLevel {
    Safety = 1,
    All = 2,
}

/// Which kind of contract check failed, and so whose bug it is.
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum ContractSide {
    /// The caller's bug: reported at the call.
    Precondition,
    /// The function's bug: reported at the clause.
    Postcondition,
    /// A type invariant, on entry to or exit from a `pub` method.
    InvariantOnEntry,
    InvariantOnExit,
}

#[derive(Debug, Clone)]
pub struct ContractFailure {
    pub side: ContractSide,
    /// The clause's source text.
    pub text: String,
    /// The function, as written in source.
    pub function: String,
}

/// A function type: parameter modes and types, and the result type.
#[derive(Debug, Clone, PartialEq, Eq, Hash)]
pub struct FnTy {
    pub params: Vec<(ParamMode, Ty)>,
    pub ret: Ty,
    /// An `extern "C" fn` pointer ([ffi.fnptr]): a bare C function pointer,
    /// called with FFI-safe arguments by value, instead of a closure.
    pub c_abi: bool,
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
