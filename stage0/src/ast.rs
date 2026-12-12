//! Abstract syntax tree. Shaped after docs/spec/full/02-grammar.md; stage0
//! fills in only the constructs supported by the current milestone.

use crate::source::Span;

#[derive(Clone, Debug, PartialEq)]
pub struct Ident {
    pub name: String,
    pub span: Span,
}

#[derive(Debug, Default, Clone)]
pub struct File {
    pub imports: Vec<ImportDecl>,
    pub items: Vec<Item>,
}

/// A file-scoped import of a module or selected declarations from it.
#[derive(Debug, Clone)]
pub struct ImportDecl {
    /// True if the path starts with the `self` keyword, not a raw identifier.
    pub same_package: bool,
    pub path: Vec<Ident>,
    pub kind: ImportKind,
    pub span: Span,
}

#[derive(Debug, Clone)]
pub enum ImportKind {
    Module { alias: Option<Ident> },
    Selective(Vec<ImportItem>),
}

#[derive(Debug, Clone)]
pub struct ImportItem {
    pub name: Ident,
    pub alias: Option<Ident>,
    pub span: Span,
}

#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum Visibility {
    Private,
    Pkg,
    Pub,
}

#[derive(Debug, Clone)]
pub struct Item {
    pub vis: Visibility,
    pub kind: ItemKind,
    pub span: Span,
    /// `@lang("name")` ([attr.lang]).
    pub lang: Option<Ident>,
    /// `@cfg(...)` predicates, all of which must hold ([ct.cfg]).
    pub cfg: Vec<CfgPred>,
}

/// A `@cfg` predicate ([ct.cfg]).
#[derive(Debug, Clone)]
pub enum CfgPred {
    /// `test` or `debug_assertions`.
    Flag(Ident),
    /// `target_os = "linux"` and the like.
    Is(Ident, String),
    All(Vec<CfgPred>),
    Any(Vec<CfgPred>),
    Not(Box<CfgPred>),
}

#[derive(Debug, Clone)]
pub enum ItemKind {
    /// Boxed: a function declaration is much larger than the other items.
    Fn(Box<FnDecl>),
    Const(ConstDecl),
    Struct(StructDecl),
    Impl(ImplDecl),
    Static(StaticDecl),
    Enum(EnumDecl),
    Trait(TraitDecl),
    Alias(AliasDecl),
}

/// An inlining hint on a function ([attr]).
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum InlineHint {
    /// `@inline`: inline calls where reasonable.
    Inline,
    /// `@inline(never)`.
    Never,
    /// `@cold`: unlikely to be called, so never inlined (it overrides
    /// `@inline`).
    Cold,
}

/// What a `@test` function is expected to do ([items.test]).
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum TestKind {
    /// Return normally (or `Ok`).
    Pass,
    /// `@test(should_panic)`: panic.
    ShouldPanic,
}

/// `type Name[T] = Type` ([items.alias]): another name for a type.
#[derive(Debug, Clone)]
pub struct AliasDecl {
    pub name: Ident,
    pub generics: Vec<GenericParam>,
    pub ty: TypeExpr,
}

/// A generic parameter and its bounds ([gen.decl]); bounds from a `where`
/// clause are added to the parameter's own.
#[derive(Debug, Clone)]
pub struct GenericParam {
    pub name: Ident,
    pub bounds: Vec<TypeExpr>,
}

/// `trait Name[T]: Super { fn m(self); type Item }` ([trait.decl]).
#[derive(Debug, Clone)]
pub struct TraitDecl {
    pub name: Ident,
    pub generics: Vec<GenericParam>,
    pub supers: Vec<TypeExpr>,
    pub fns: Vec<FnDecl>,
    /// Associated types with their bounds.
    pub assoc: Vec<(Ident, Vec<TypeExpr>)>,
    pub span: Span,
}

/// `[copy] enum Name[: Tag] { Variant, Variant(T, name: U), Variant = 3 }`
/// ([items.enum]).
#[derive(Debug, Clone)]
pub struct EnumDecl {
    pub generics: Vec<GenericParam>,
    /// `@derive(...)` ([trait.derive]).
    pub derives: Vec<Ident>,
    pub copy: bool,
    /// `scoped enum`: may hold borrows ([own.scoped]).
    pub scoped: bool,
    pub name: Ident,
    pub tag_ty: Option<TypeExpr>,
    pub variants: Vec<VariantDecl>,
    pub span: Span,
}

#[derive(Debug, Clone)]
pub struct VariantDecl {
    pub name: Ident,
    /// None for a variant without payload.
    pub fields: Option<Vec<VariantField>>,
    /// Explicit tag value (`Red = 1`).
    pub tag: Option<Expr>,
}

#[derive(Debug, Clone)]
pub struct VariantField {
    pub name: Option<Ident>,
    pub ty: TypeExpr,
}

/// `[copy] struct Name { ... }`, `struct Name(T, U)` or `struct Name`
/// ([items.struct]).
#[derive(Debug, Clone)]
pub struct StructDecl {
    pub generics: Vec<GenericParam>,
    /// `@derive(...)` ([trait.derive]).
    pub derives: Vec<Ident>,
    pub copy: bool,
    /// `scoped struct`: may hold borrows ([own.scoped]).
    pub scoped: bool,
    /// `@repr(C)`: C layout, so the struct can cross the C ABI ([abi.layout]).
    pub repr_c: bool,
    /// One hidden `pure fn (invariantN)(self) -> bool` per `invariant` clause
    /// ([contract.meaning]): its body is the clause, and its `sig_span` the
    /// whole clause.
    pub invariants: Vec<FnDecl>,
    pub name: Ident,
    pub kind: StructKind,
    pub span: Span,
}

#[derive(Debug, Clone)]
pub enum StructKind {
    Named(Vec<FieldDecl>),
    Tuple(Vec<TypeExpr>),
    Unit,
}

#[derive(Debug, Clone)]
pub struct FieldDecl {
    pub vis: Visibility,
    pub name: Ident,
    pub ty: TypeExpr,
    /// Field default ([items.struct]); a constant expression.
    pub default: Option<Expr>,
}

/// An inherent `impl Type { ... }` block ([items.impl]), or
/// `impl Drop for Type { ... }` (the one trait stage0 implements before
/// traits arrive in v0.07).
#[derive(Debug, Clone)]
pub struct ImplDecl {
    pub generics: Vec<GenericParam>,
    /// The implemented trait (`impl Trait for T`), or None for an inherent
    /// impl.
    pub trait_ref: Option<TypeExpr>,
    pub self_ty: TypeExpr,
    pub fns: Vec<FnDecl>,
    /// `type Item = T` ([trait.decl]).
    pub assoc: Vec<(Ident, TypeExpr)>,
    pub span: Span,
}

/// `static NAME: T = expr` ([items.static]).
#[derive(Debug, Clone)]
pub struct StaticDecl {
    pub name: Ident,
    pub ty: TypeExpr,
    pub value: Expr,
    /// `static mut`: the global is mutable ([items.static]). The kernel's
    /// drive tables, current-drive index and FAT pointer are written as the
    /// system runs, so they are not compile-time constants.
    pub mut_: bool,
}

/// Patterns ([gram.pat], [pat.forms]).
#[derive(Debug, Clone)]
pub enum Pat {
    Wild(Span),
    /// `x`, `var x` or `x @ sub`. A bare name may also resolve to a
    /// constant or a unit variant (`None`); the checker decides.
    Bind {
        name: Ident,
        var: bool,
        sub: Option<Box<Pat>>,
        span: Span,
    },
    /// A literal: an integer, float, string or `true`/`false` expression,
    /// possibly negated.
    Lit(Expr),
    /// `lo..hi`, `lo..=hi` or `lo..`.
    Range {
        lo: Expr,
        hi: Option<Expr>,
        inclusive: bool,
        span: Span,
    },
    Tuple(Vec<Pat>, Span),
    Unit(Span),
    /// `Type.Variant`, `Type.Variant(...)`, `.Variant(...)` (`dot`) or
    /// `Some(x)`. `path` is the qualifier before the variant name.
    Variant {
        path: Vec<Ident>,
        dot: bool,
        name: Ident,
        fields: Option<Vec<FieldPat>>,
        rest: bool,
        span: Span,
    },
    /// `Point { x, y: 0, .. }`
    Struct {
        path: Vec<Ident>,
        fields: Vec<FieldPat>,
        rest: bool,
        span: Span,
    },
    Or(Vec<Pat>, Span),
}

impl Pat {
    pub fn span(&self) -> Span {
        match self {
            Pat::Lit(e) => e.span,
            Pat::Wild(s)
            | Pat::Unit(s)
            | Pat::Tuple(_, s)
            | Pat::Or(_, s)
            | Pat::Bind { span: s, .. }
            | Pat::Range { span: s, .. }
            | Pat::Variant { span: s, .. }
            | Pat::Struct { span: s, .. } => *s,
        }
    }
}

/// A field of a variant or struct pattern. Struct fields are always named
/// (`x` alone is the shorthand for `x: x`); variant fields may be
/// positional.
#[derive(Debug, Clone)]
pub struct FieldPat {
    pub name: Option<Ident>,
    pub pat: Pat,
}

#[derive(Debug, Clone)]
pub struct FieldInit {
    pub name: Ident,
    /// None for the shorthand `Point { x, y }`.
    pub value: Option<Expr>,
}

/// Module-level `const NAME: T = expr` ([items.const]).
#[derive(Debug, Clone)]
pub struct ConstDecl {
    pub name: Ident,
    pub ty: Option<TypeExpr>,
    pub value: Expr,
}

#[derive(Clone, Copy, Debug, PartialEq, Eq, Hash)]
pub enum ParamMode {
    Borrow,
    Mut,
    Take,
}

#[derive(Debug, Clone)]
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
    /// `Option[T]`, `Result[T, E]`
    Generic(Vec<Ident>, Vec<TypeExpr>, Span),
    /// `T?`
    Optional(Box<TypeExpr>, Span),
    /// `[T; N]`
    Array(Box<TypeExpr>, ArrayLen, Span),
    /// `[T]`
    Slice(Box<TypeExpr>, Span),
    /// `ref T` / `mut ref T` (in return types, [own.ref.return]).
    Ref(bool, Box<TypeExpr>, Span),
    /// `ref(static) T` ([own.ref.where]).
    StaticRef(Box<TypeExpr>, Span),
    /// `fn(A, mut B) -> R` ([types.fn]), or with `true`, the C function
    /// pointer `extern "C" fn(A) -> R` ([ffi.fnptr]).
    Fn(Vec<(ParamMode, TypeExpr)>, Option<Box<TypeExpr>>, bool, Span),
    /// `*T` / `*mut T` ([types.ptr]).
    Ptr(bool, Box<TypeExpr>, Span),
    /// `Item = T` in the arguments of a bound (`Iterator[Item = T]`).
    Assoc(Ident, Box<TypeExpr>, Span),
}

/// The length of an array type: a literal or the name of a constant (other
/// constant expressions are not yet supported by stage0).
#[derive(Debug, Clone)]
pub enum ArrayLen {
    Lit(u64),
    Name(Ident),
    /// Reported by the parser as unsupported.
    Other,
}

impl TypeExpr {
    pub fn span(&self) -> Span {
        match self {
            TypeExpr::Path(_, s)
            | TypeExpr::Unit(s)
            | TypeExpr::Tuple(_, s)
            | TypeExpr::Generic(_, _, s)
            | TypeExpr::Optional(_, s)
            | TypeExpr::Array(_, _, s)
            | TypeExpr::Slice(_, s)
            | TypeExpr::Ref(_, _, s)
            | TypeExpr::StaticRef(_, s)
            | TypeExpr::Fn(_, _, _, s)
            | TypeExpr::Ptr(_, _, s)
            | TypeExpr::Assoc(_, _, s) => *s,
        }
    }
}

/// The mode and span of a method's `self` parameter.
pub type SelfParam = (ParamMode, Span);

#[derive(Debug, Clone)]
pub struct FnDecl {
    /// Matches the item's visibility for a free function. A method has its
    /// own; methods of a trait impl are as visible as the trait ([items.vis]).
    pub vis: Visibility,
    pub name: Ident,
    pub generics: Vec<GenericParam>,
    /// `unsafe fn` ([unsafe.ops]).
    pub unsafe_: bool,
    /// `pure fn`: no observable effects, callable from contracts
    /// ([contract.pure]).
    pub pure_: bool,
    /// `@unchecked`: integer arithmetic in the body wraps ([attr.unchecked]).
    pub unchecked: bool,
    /// `@test` or `@test(should_panic)` ([items.test]).
    pub test: Option<TestKind>,
    /// `@inline`, `@inline(never)` or `@cold` ([attr]).
    pub inline: Option<InlineHint>,
    /// `@safety_doc_only("reason")`: the safety condition of this `unsafe fn`
    /// is documented, not written as a contract ([contract.safety]).
    pub safety_doc_only: Option<Ident>,
    /// Declared in an `extern "C"` block ([ffi.extern]); `safe`: `@safe`.
    pub extern_c: bool,
    /// The library named by `@link` on the foreign function's `extern` block.
    pub link: Option<Ident>,
    /// Defined with the C calling convention: `extern "C" fn f() { ... }`
    /// ([ffi.extern]). Its value is an `extern "C" fn` pointer.
    pub c_abi: bool,
    /// `@interrupt`: an 8086 interrupt handler with the target's interrupt
    /// calling convention and an `iret` epilogue ([unsafe.x86]).
    pub interrupt: bool,
    /// The C symbol from `@export("name")`, for a `c_abi` function.
    pub export: Option<Ident>,
    pub safe: bool,
    pub params: Vec<Param>,
    pub ret: Option<TypeExpr>,
    /// `self`, `mut self` or `take self` as the first parameter.
    pub self_param: Option<SelfParam>,
    pub body: Option<Block>,
    /// Span of the signature, from `fn` to the end of the return type.
    pub sig_span: Span,
    /// `where` bounds on names that are not the function's own parameters
    /// (in a method: the impl's parameters).
    pub outer_bounds: Vec<GenericParam>,
    /// `requires` and `ensures` clauses, in order ([contract.syntax]).
    pub contracts: Vec<Contract>,
}

/// One contract clause of a function ([contract.syntax]).
#[derive(Debug, Clone)]
pub struct Contract {
    pub kind: ContractKind,
    pub expr: Expr,
    /// From the keyword to the end of the expression.
    pub span: Span,
}

#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum ContractKind {
    Requires,
    /// `requires(safety)` ([contract.safety]).
    RequiresSafety,
    Ensures,
}

#[derive(Debug, Clone)]
pub struct Block {
    pub stmts: Vec<Stmt>,
    pub span: Span,
}

#[derive(Debug, Clone)]
pub enum Stmt {
    /// `const x: T = e` / `var x: T = e` (type and initializer optional),
    /// and `const pat = e else { ... }`.
    Bind {
        mutable: bool,
        pat: Box<Pat>,
        ty: Option<TypeExpr>,
        init: Option<Expr>,
        else_: Option<Block>,
        span: Span,
    },
    /// `place = value` or `place op= value`.
    Assign { place: Expr, op: Option<BinOp>, op_span: Span, value: Expr },
    /// `ref name = place` / `mut ref name = place` ([stmt.ref]).
    Ref { mutable: bool, name: Ident, init: Expr, span: Span },
    /// `defer { ... }` or `defer expr` ([stmt.defer]).
    Defer { body: Block, span: Span },
    /// An expression statement. `semi` is true when it ended with `;`; the
    /// last expression statement of a block without `;` is the block's value.
    Expr { expr: Expr, semi: bool },
}

#[derive(Debug, Clone)]
pub struct Expr {
    pub kind: ExprKind,
    pub span: Span,
}

#[derive(Debug, Clone)]
pub struct Arg {
    pub label: Option<Ident>,
    pub mode: ParamMode,
    pub value: Expr,
}

#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum UnOp {
    Neg,
    /// `-` in `@unchecked` code: wraps instead of panicking ([attr.unchecked]).
    /// Produced by the checker, never parsed.
    WrappingNeg,
    Not,
    BitNot,
    /// `*p`, dereferencing a raw pointer ([unsafe.ops]).
    Deref,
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
    /// `+ - * << >>` in `@unchecked` code: they wrap, and a shift count is
    /// masked, instead of panicking ([attr.unchecked]). Produced by the
    /// checker, never parsed.
    WrappingAdd,
    WrappingSub,
    WrappingMul,
    WrappingShl,
    WrappingShr,
}

impl BinOp {
    pub fn symbol(self) -> &'static str {
        use BinOp::*;
        match self {
            Add | WrappingAdd => "+",
            Sub | WrappingSub => "-",
            Mul | WrappingMul => "*",
            Div => "/",
            Rem => "%",
            Shl | WrappingShl => "<<",
            Shr | WrappingShr => ">>",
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
        matches!(
            self,
            BinOp::BitAnd
                | BinOp::BitOr
                | BinOp::BitXor
                | BinOp::Shl
                | BinOp::Shr
                | BinOp::WrappingShl
                | BinOp::WrappingShr
        )
    }

    /// The operator as it behaves in `@unchecked` code ([attr.unchecked]).
    pub fn unchecked(self) -> BinOp {
        match self {
            BinOp::Add => BinOp::WrappingAdd,
            BinOp::Sub => BinOp::WrappingSub,
            BinOp::Mul => BinOp::WrappingMul,
            BinOp::Shl => BinOp::WrappingShl,
            BinOp::Shr => BinOp::WrappingShr,
            other => other,
        }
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

#[derive(Debug, Clone)]
pub enum StrPiece {
    Text(String),
    Interp { expr: Box<Expr>, spec: Option<String> },
}

#[derive(Debug, Clone)]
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
    /// `c"..."`: the text, without its NUL ([ffi.cstr]).
    CStr(String),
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
    /// `for pat in [mut | take] iter { body }`.
    For {
        label: Option<Ident>,
        pat: Box<Pat>,
        mode: ParamMode,
        iter: Box<Expr>,
        body: Block,
    },
    /// `a..b`, `a..=b`, `a..`, `..b`, `..`.
    Range {
        start: Option<Box<Expr>>,
        end: Option<Box<Expr>>,
        inclusive: bool,
    },
    /// `'a'`
    Char(char),
    /// `[a, b, c]`
    Array(Vec<Expr>),
    /// `[value; count]`
    Repeat {
        value: Box<Expr>,
        count: Box<Expr>,
    },
    /// `base[index]`, also slicing with a range index.
    Index {
        base: Box<Expr>,
        index: Box<Expr>,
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
    /// `.Variant`, an enum variant whose type comes from the context.
    InferredVariant(Ident),
    Match {
        scrutinee: Box<Expr>,
        arms: Vec<MatchArm>,
    },
    /// `expr is pattern`
    Is {
        expr: Box<Expr>,
        pat: Box<Pat>,
    },
    /// `expr?`
    Try(Box<Expr>),
    /// `x => e`, `(a, b: T) -> R => e` ([expr.closure]).
    Closure {
        params: Vec<ClosureParam>,
        ret: Option<TypeExpr>,
        body: Box<Expr>,
    },
    /// `a[b, c]`: explicit generic arguments (an index has one argument;
    /// `a[b]` is `Index`, resolved by name resolution, [gen.explicit]).
    Instantiate {
        base: Box<Expr>,
        args: Vec<Expr>,
    },
    /// `unsafe { ... }` ([unsafe.ops]).
    Unsafe(Block),
    /// `@unchecked { ... }`: integer arithmetic in the block wraps
    /// ([attr.unchecked]).
    Unchecked(Block),
    /// An inline-assembly escape (`asm "..."`), a statement that emits the
    /// template's instructions verbatim on the target ([hw.asm]). Only
    /// allowed inside an `unsafe` block: it bypasses the type system's
    /// account of what the surrounding code does.
    Asm(String),
}

#[derive(Debug, Clone)]
pub struct ClosureParam {
    pub mode: ParamMode,
    pub name: Ident,
    pub ty: Option<TypeExpr>,
}

#[derive(Debug, Clone)]
pub struct MatchArm {
    pub pat: Pat,
    pub guard: Option<Expr>,
    pub body: Expr,
}
