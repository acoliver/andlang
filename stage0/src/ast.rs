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

#[derive(Debug)]
pub enum TypeExpr {
    Path(Vec<Ident>, Span),
}

#[derive(Debug)]
pub struct FnDecl {
    pub name: Ident,
    pub params: Vec<Param>,
    pub ret: Option<TypeExpr>,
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
    Expr(Expr),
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

#[derive(Debug)]
pub enum ExprKind {
    /// A string literal without interpolation (escapes already decoded).
    Str(String),
    Name(Ident),
    Field {
        base: Box<Expr>,
        name: Ident,
    },
    Call {
        callee: Box<Expr>,
        args: Vec<Arg>,
    },
}
