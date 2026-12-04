//! The types of the IR: integers, floats, and `Ty`, whose compound types
//! are indices into the program's interning tables.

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
