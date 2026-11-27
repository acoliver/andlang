//! Typed, checked program. Every expression carries its resolved type and
//! source location. This grows into the core language of [sem.core]
//! (monomorphized, explicit drops and checks) over the following milestones.

pub use crate::ast::{BinOp, UnOp};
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
pub enum Ty {
    Int(IntTy),
    Bool,
    Str,
    Unit,
    Never,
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
            Ty::Bool => "bool",
            Ty::Str => "str",
            Ty::Unit => "()",
            Ty::Never => "Never",
            Ty::Infer(_) => "_",
            Ty::Error => "{error}",
        }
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

#[derive(Debug)]
pub struct Local {
    pub name: String,
    pub ty: Ty,
}

#[derive(Debug)]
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
    /// Truncating / wrapping (`as!`).
    Wrapping,
}

#[derive(Debug)]
pub enum ExprKind {
    Int(i128),
    Bool(bool),
    Str(String),
    Unit,
    Local(LocalId),
    Unary(UnOp, Box<Expr>),
    Binary(BinOp, Box<Expr>, Box<Expr>),
    Convert(Conversion, Box<Expr>),
    If(Box<Expr>, Block, Option<Block>),
    Block(Block),
    /// Call a user function (index into `Program::fns`) with no arguments.
    Call(usize),
    /// A printing built-in with its (already formatted) pieces.
    Print(Builtin, Vec<FmtPart>),
    /// `std.process.exit(code)`.
    Exit(Box<Expr>),
}

#[derive(Debug)]
pub enum Stmt {
    Let(LocalId, Option<Expr>),
    Assign(LocalId, Expr),
    /// `x op= value`: `value` is evaluated first, then `x op value` is
    /// stored ([expr.order]).
    CompoundAssign(LocalId, BinOp, Expr, Loc),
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
    pub locals: Vec<Local>,
    pub body: Block,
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
