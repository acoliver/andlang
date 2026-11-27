//! Abstract syntax tree. Shaped after docs/spec/full/02-grammar.md; stage0
//! fills in only the constructs supported by the current milestone.

use crate::source::Span;

#[derive(Clone, Debug, PartialEq)]
pub struct Ident {
    pub name: String,
    pub span: Span,
}

#[derive(Debug, Default)]
pub struct File {
    pub items: Vec<Item>,
}

#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum Visibility {
    Private,
    Pkg,
    Pub,
}

#[derive(Debug)]
pub struct Item {
    pub vis: Visibility,
    pub kind: ItemKind,
    pub span: Span,
}

#[derive(Debug)]
pub enum ItemKind {
    Fn(FnDecl),
    Const(ConstDecl),
    Struct(StructDecl),
    Impl(ImplDecl),
    Static(StaticDecl),
}

/// `[copy] struct Name { ... }`, `struct Name(T, U)` or `struct Name`
/// ([items.struct]).
#[derive(Debug)]
pub struct StructDecl {
    pub copy: bool,
    pub name: Ident,
    pub kind: StructKind,
    pub span: Span,
}

#[derive(Debug)]
pub enum StructKind {
    Named(Vec<FieldDecl>),
    Tuple(Vec<TypeExpr>),
    Unit,
}

#[derive(Debug)]
pub struct FieldDecl {
    pub name: Ident,
    pub ty: TypeExpr,
    /// Field default ([items.struct]); a constant expression.
    pub default: Option<Expr>,
}

/// An inherent `impl Type { ... }` block ([items.impl]).
#[derive(Debug)]
pub struct ImplDecl {
    pub ty: Ident,
    pub fns: Vec<FnDecl>,
}

/// `static NAME: T = expr` ([items.static]).
#[derive(Debug)]
pub struct StaticDecl {
    pub name: Ident,
    pub ty: TypeExpr,
    pub value: Expr,
}

/// Binding patterns of `const`/`var` ([pat]): stage0 supports names, `_`
/// and tuples of these.
#[derive(Debug)]
pub enum Pat {
    Name(Ident),
    Wild(Span),
    Tuple(Vec<Pat>, Span),
}

impl Pat {
    pub fn span(&self) -> Span {
        match self {
            Pat::Name(i) => i.span,
            Pat::Wild(s) | Pat::Tuple(_, s) => *s,
        }
    }
}

#[derive(Debug)]
pub struct FieldInit {
    pub name: Ident,
    /// None for the shorthand `Point { x, y }`.
    pub value: Option<Expr>,
}

/// Module-level `const NAME: T = expr` ([items.const]).
#[derive(Debug)]
pub struct ConstDecl {
    pub name: Ident,
    pub ty: Option<TypeExpr>,
    pub value: Expr,
}

#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum ParamMode {
    Borrow,
    Mut,
    Take,
}

#[derive(Debug)]
pub struct Param {
    pub mode: ParamMode,
    pub name: Ident,
    pub ty: TypeExpr,
}

#[derive(Debug, Clone)]
pub enum TypeExpr {
    /// `i32`, `std.io.File`, ...
    Path(Vec<Ident>, Span),
    /// `()`
    Unit(Span),
    /// `(A, B, ...)`, two or more elements.
    Tuple(Vec<TypeExpr>, Span),
}

impl TypeExpr {
    pub fn span(&self) -> Span {
        match self {
            TypeExpr::Path(_, s) | TypeExpr::Unit(s) | TypeExpr::Tuple(_, s) => *s,
        }
    }
}

#[derive(Debug)]
pub struct FnDecl {
    pub name: Ident,
    pub params: Vec<Param>,
    pub ret: Option<TypeExpr>,
    /// `self`, `mut self` or `take self` as the first parameter.
    pub self_param: Option<(ParamMode, Span)>,
    pub body: Option<Block>,
    /// Span of the signature, from `fn` to the end of the return type.
    pub sig_span: Span,
}

#[derive(Debug)]
pub struct Block {
    pub stmts: Vec<Stmt>,
    pub span: Span,
}

#[derive(Debug)]
pub enum Stmt {
    /// `const x: T = e` / `var x: T = e` (type and initializer optional).
    Bind { mutable: bool, pat: Pat, ty: Option<TypeExpr>, init: Option<Expr>, span: Span },
    /// `place = value` or `place op= value`.
    Assign { place: Expr, op: Option<BinOp>, op_span: Span, value: Expr },
    /// An expression statement. `semi` is true when it ended with `;`; the
    /// last expression statement of a block without `;` is the block's value.
    Expr { expr: Expr, semi: bool },
}

#[derive(Debug)]
pub struct Expr {
    pub kind: ExprKind,
    pub span: Span,
}

#[derive(Debug)]
pub struct Arg {
    pub label: Option<Ident>,
    pub mode: ParamMode,
    pub value: Expr,
}

#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum UnOp {
    Neg,
    Not,
    BitNot,
}

#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum BinOp {
    Add,
    Sub,
    Mul,
    Div,
    Rem,
    Shl,
    Shr,
    BitAnd,
    BitOr,
    BitXor,
    Eq,
    Ne,
    Lt,
    Gt,
    Le,
    Ge,
    And,
    Or,
}

impl BinOp {
    pub fn symbol(self) -> &'static str {
        use BinOp::*;
        match self {
            Add => "+",
            Sub => "-",
            Mul => "*",
            Div => "/",
            Rem => "%",
            Shl => "<<",
            Shr => ">>",
            BitAnd => "&",
            BitOr => "|",
            BitXor => "^",
            Eq => "==",
            Ne => "!=",
            Lt => "<",
            Gt => ">",
            Le => "<=",
            Ge => ">=",
            And => "&&",
            Or => "||",
        }
    }

    pub fn is_comparison(self) -> bool {
        matches!(self, BinOp::Eq | BinOp::Ne | BinOp::Lt | BinOp::Gt | BinOp::Le | BinOp::Ge)
    }

    pub fn is_bitwise(self) -> bool {
        matches!(self, BinOp::BitAnd | BinOp::BitOr | BinOp::BitXor | BinOp::Shl | BinOp::Shr)
    }
}

#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum CastKind {
    /// `as`: lossless only.
    Lossless,
    /// `as?`: checked, returns `T?`.
    Checked,
    /// `as!`: truncating / wrapping.
    Wrapping,
}

#[derive(Debug)]
pub enum StrPiece {
    Text(String),
    Interp { expr: Box<Expr>, spec: Option<String> },
}

#[derive(Debug)]
pub enum ExprKind {
    Int {
        digits: String,
        suffix: Option<String>,
    },
    Float {
        text: String,
        suffix: Option<String>,
    },
    Bool(bool),
    /// A string literal. One `Text` piece and no interpolation for plain
    /// literals.
    Str(Vec<StrPiece>),
    Unit,
    Name(Ident),
    Field {
        base: Box<Expr>,
        name: Ident,
    },
    Call {
        callee: Box<Expr>,
        args: Vec<Arg>,
    },
    /// Parenthesized expression; kept for diagnostics (E0202, W0201).
    Paren(Box<Expr>),
    Unary {
        op: UnOp,
        operand: Box<Expr>,
    },
    Binary {
        op: BinOp,
        op_span: Span,
        lhs: Box<Expr>,
        rhs: Box<Expr>,
    },
    Cast {
        kind: CastKind,
        expr: Box<Expr>,
        ty: TypeExpr,
    },
    If {
        cond: Box<Expr>,
        then: Block,
        else_: Option<Box<Expr>>,
    },
    Block(Block),
    Loop {
        label: Option<Ident>,
        body: Block,
    },
    While {
        label: Option<Ident>,
        cond: Box<Expr>,
        body: Block,
    },
    /// `for var in iter { body }`; `var` is None for `_`.
    For {
        label: Option<Ident>,
        var: Option<Ident>,
        iter: Box<Expr>,
        body: Block,
    },
    /// `a..b` / `a..=b` (both ends required in stage0).
    Range {
        start: Box<Expr>,
        end: Box<Expr>,
        inclusive: bool,
    },
    Break {
        label: Option<Ident>,
        value: Option<Box<Expr>>,
    },
    Continue {
        label: Option<Ident>,
    },
    Return(Option<Box<Expr>>),
    /// `take place`: explicit move ([own.move.explicit]).
    Take(Box<Expr>),
    /// `Path { field: value, shorthand, ..base }`
    StructLit {
        path: Vec<Ident>,
        fields: Vec<FieldInit>,
        base: Option<Box<Expr>>,
    },
    /// `(a, b, ...)`, two or more elements.
    Tuple(Vec<Expr>),
    /// `t.0`
    TupleField {
        base: Box<Expr>,
        index: u32,
        index_span: Span,
    },
}
