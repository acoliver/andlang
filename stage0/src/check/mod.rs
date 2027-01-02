//! Name resolution, type checking with local inference ([types.infer]),
//! constant evaluation of module-level constants ([items.const]) and
//! lowering to `ir`. Definite assignment and moves are checked afterwards on
//! the IR (`flow.rs`).
//!
//! Inference: unsuffixed integer literals get an inference variable that may
//! only be bound to an integer type (float literals: a float type). Variables
//! are resolved by unification with the types they meet anywhere in the
//! function and default to `i64` / `f64` if nothing constrains them. Ranges
//! of literals are checked after resolution (E0105).

use crate::ast::{self, BinOp, CastKind, ExprKind as A, ItemKind, ParamMode, StrPiece, UnOp};
use crate::consteval::{self, EvalError, Value};
use crate::diag::{Diagnostic, Diagnostics};
use crate::exhaust;
use crate::ir::{
    self, Builtin, CallArg, Conversion, FloatFn, FloatTy, FmtPart, IntTy, Loc, LocalId, LocalKind, LoopId, Ty,
};
use crate::source::{ModuleId, PackageId, SourceId, SourceMap, Span};
use std::collections::HashMap;

mod aliases;
mod args;
mod bounds;
mod builtins;
mod call;
mod closure;
mod contracts;
mod data;
mod enums;
mod expr;
mod finish;
mod for_loop;
mod gen;
mod globals;
mod impl_sigs;
mod impls;
mod index;
mod infer;
mod invariants;
mod lang;
mod matching;
mod modules;
mod ops;
mod option;
mod pat;
mod paths;
mod program;
mod stmt;
mod supertraits;
mod unsafe_;
use gen::{ImplInfo, ParamInfo, TraitInfo};
use lang::Lang;
pub(crate) use program::{check, ModuleInput};

/// `T = i64, U = bool` for messages about an instance.
fn inst_desc(g: &Globals, generics: &[u32], tys: &[Ty]) -> String {
    let parts: Vec<String> = generics
        .iter()
        .zip(tys)
        .map(|(&p, &t)| format!("`{} = {}`", g.params[p as usize].name, g.ty_name(t)))
        .collect();
    parts.join(", ")
}

#[derive(Clone, Copy)]
enum Item {
    Module(usize),
    Fn(usize),
    Const(usize),
    Struct(u32),
    Static(usize),
    Enum(u32),
    Trait(u32),
    Alias(usize),
}

/// A type alias, and whether its target is being resolved (to detect a
/// cycle) or was found to be cyclic.
struct AliasInfo<'a> {
    decl: &'a ast::AliasDecl,
    state: AliasState,
}

#[derive(Clone, Copy, PartialEq, Eq)]
enum AliasState {
    Idle,
    Resolving,
    Cyclic,
}

#[derive(Clone)]
struct SigParam {
    name: String,
    mode: ParamMode,
    ty: Ty,
    span: Span,
}

#[derive(Clone)]
struct Sig {
    /// Includes `self` (first) for methods.
    params: Vec<SigParam>,
    ret: Ty,
    has_self: bool,
}

#[derive(Clone)]
struct FnInfo<'a> {
    decl: &'a ast::FnDecl,
    /// The type of an `impl` block (`Self` for a method declared in a
    /// trait).
    owner: Option<Ty>,
    /// Generic parameters in scope: the impl's or trait's, then the
    /// function's own ([gen.decl]).
    generics: Vec<u32>,
    /// For an instance: its template and the types of `generics`.
    inst: Option<(usize, Vec<Ty>)>,
    /// The trait that declares this method.
    trait_: Option<u32>,
    /// For a method of a trait impl: the trait's declaration of it, whose
    /// contracts the method inherits ([contract.interface]).
    implements: Option<usize>,
    /// The hidden method of an `invariant` clause of this struct.
    invariant_of: Option<u32>,
}

impl<'a> FnInfo<'a> {
    fn new(decl: &'a ast::FnDecl, owner: Option<Ty>, generics: Vec<u32>) -> Self {
        FnInfo { decl, owner, generics, inst: None, trait_: None, implements: None, invariant_of: None }
    }

    fn kind(&self) -> ir::FnKind {
        if self.inst.is_some() {
            ir::FnKind::Instance
        } else if self.generics.is_empty() {
            ir::FnKind::Normal
        } else {
            ir::FnKind::Template
        }
    }
}

struct VFieldInfo {
    /// Named payload fields (`Circle(radius: f64)`).
    name: Option<String>,
    ty: Ty,
    span: Span,
    /// Declared `ref(static) str`.
    static_ref: bool,
}

struct VariantInfo<'a> {
    name: String,
    span: Span,
    fields: Vec<VFieldInfo>,
    tag: i128,
    tag_expr: Option<&'a ast::Expr>,
}

/// A user enum, or an instance of `Option`/`Result` (`decl` is None).
struct EnumInfo<'a> {
    /// Generic parameters of a template.
    params: Vec<u32>,
    /// Variants resolved.
    resolved: bool,
    decl: Option<&'a ast::EnumDecl>,
    name: String,
    /// Declared `copy` (instances: computed from the arguments).
    copy: bool,
    generic: Option<(ir::Generic, Vec<Ty>)>,
    tag_ty: IntTy,
    /// Declared with a tag type (`enum E: u8`).
    explicit_tag: bool,
    variants: Vec<VariantInfo<'a>>,
    methods: HashMap<String, usize>,
    tag_state: Vec<ConstState>,
    /// The `Drop.drop` implementation (index in `fns`).
    drop_fn: Option<usize>,
}

struct FieldInfo<'a> {
    name: String,
    ty: Ty,
    span: Span,
    default: Option<&'a ast::Expr>,
    /// Declared `ref(static) str`.
    static_ref: bool,
}

struct StructInfo<'a> {
    decl: &'a ast::StructDecl,
    fields: Vec<FieldInfo<'a>>,
    /// Methods and associated functions: name to index in `fns`.
    methods: HashMap<String, usize>,
    /// Evaluation state of each field default.
    defaults: Vec<ConstState>,
    /// The `Drop.drop` implementation (index in `fns`).
    drop_fn: Option<usize>,
    /// The hidden method of each `invariant` clause (index in `fns`).
    invariants: Vec<usize>,
    /// Generic parameters of a template.
    params: Vec<u32>,
    /// For an instance of a generic struct: the template and arguments.
    generic: Option<(u32, Vec<Ty>)>,
    /// Field resolution: 0 pending, 1 running, 2 done.
    state: u8,
}

enum ConstState {
    Pending,
    Running,
    Done(Ty, Value),
    Failed,
}

struct Globals<'a> {
    /// Generic parameters of every item ([gen.decl]).
    params: Vec<ParamInfo>,
    /// Generic parameters in scope for type resolution, with what they stand
    /// for (themselves in a template, concrete types in an instance).
    env: Vec<(String, Ty)>,
    traits: Vec<TraitInfo<'a>>,
    /// Where bounds that leave a trait's associated types open may create
    /// parameters for them (`hidden`): a function's own bounds. Elsewhere
    /// the associated types must be given (`Iterator[Item = T]`).
    hidden_ok: bool,
    hidden: Vec<u32>,
    impls: Vec<ImplInfo>,
    /// The prelude's traits by name; the compiler gives some of them
    /// meaning ([trait.builtin]).
    /// The library items marked `@lang` ([attr.lang]).
    lang: HashMap<Lang, Item>,
    /// Methods of `[T]` written in the standard library (core/stdlib.md).
    slice_methods: HashMap<String, usize>,
    /// The standard library shares a view, but each user module has its own.
    std_view: usize,
    source_views: HashMap<SourceId, usize>,
    module_ids: Vec<&'a ModuleId>,
    module_bindings: Vec<Option<&'a crate::resolve::ModuleBindings<'a>>>,
    /// Top-level function declarations, identified by their original source spans.
    /// Functions, structs and enums by the span of their declared name.
    declared: HashMap<Span, Item>,
    /// `items` holds the active view, swapped out when entering another one.
    views: Vec<HashMap<String, Item>>,
    view: usize,
    prelude_exports: HashMap<String, Item>,
    /// Interned instances of generic structs.
    struct_ids: HashMap<(u32, Vec<Ty>), u32>,
    /// The standard `List` struct: indexed, sliced and iterated like a
    /// slice (its first two fields are the data pointer and the length).
    list_tpl: Option<u32>,
    /// `impl[..] Drop for S[..]` of generic structs: (template, drop
    /// function, the impl's type, the impl's parameters).
    generic_drops: Vec<(u32, usize, Ty, Vec<u32>)>,
    /// Instances of generic functions.
    fn_instances: HashMap<(usize, Vec<Ty>), usize>,
    /// Closure sites checked as statements in each generic template.
    unit_closures: std::collections::HashSet<(usize, Span)>,
    sources: &'a SourceMap,
    items: HashMap<String, Item>,
    /// Where each item's name is declared, for E0301's secondary span.
    item_spans: HashMap<String, Span>,
    fns: Vec<FnInfo<'a>>,
    sigs: Vec<Sig>,
    consts: Vec<&'a ast::ConstDecl>,
    const_state: Vec<ConstState>,
    structs: Vec<StructInfo<'a>>,
    statics: Vec<&'a ast::StaticDecl>,
    aliases: Vec<AliasInfo<'a>>,
    static_state: Vec<ConstState>,
    /// Interned tuple types ([types.tuple]); entries created during
    /// inference may contain inference variables and are re-interned once
    /// resolved.
    tuples: Vec<Vec<Ty>>,
    tuple_ids: HashMap<Vec<Ty>, u32>,
    enums: Vec<EnumInfo<'a>>,
    /// Interned `Option`/`Result` instances.
    enum_ids: HashMap<(ir::Generic, Vec<Ty>), u32>,
    /// Interned `[T; N]`, `[T]` and `Box[T]` types (like tuples).
    arrays: Vec<(Ty, u64)>,
    array_ids: HashMap<(Ty, u64), u32>,
    slices: Vec<Ty>,
    slice_ids: HashMap<Ty, u32>,
    boxes: Vec<Ty>,
    fn_types: Vec<ir::FnTy>,
    fn_type_ids: HashMap<ir::FnTy, u32>,
    refs: Vec<(Ty, bool)>,
    ref_ids: HashMap<(Ty, bool), u32>,
    box_ids: HashMap<Ty, u32>,
    diags: Diagnostics,
}

/// Whether evaluation of a compile-time value is for a constant, a static
/// or a field default (for messages).
#[derive(Clone, Copy)]
enum ConstKind {
    Const,
    Static,
    Default,
    Tag,
}

/// The receiver of a method call: a place (borrowed, mutably borrowed or
/// moved according to the method's `self` mode) or a temporary value.
enum Recv {
    Place(ir::Place, Ty),
    Value(ir::Expr),
}

#[derive(Clone, Copy, PartialEq, Eq, Debug)]
enum Class {
    Any,
    /// Integer or float (an operand of arithmetic whose type is unknown).
    Num,
    Int,
    Float,
}

#[derive(Clone)]
struct Var {
    binding: Option<Ty>,
    class: Class,
}

struct LocalInfo {
    name: String,
    ty: Ty,
    kind: LocalKind,
    decl: Span,
    pattern: bool,
    /// A temporary the checker introduced (a borrow held across an
    /// assignment, a method call or a match); not a name the user wrote.
    hidden: bool,
    /// A temporary bound by `ref` or `mut ref`: stored like a `const` or a
    /// `var`, but it owns nothing to move ([own.move.explicit]).
    ref_temporary: bool,
}

struct LoopCtx {
    label: Option<String>,
    id: LoopId,
    /// `loop` (as opposed to `while`/`for`): `break` may carry a value.
    is_loop: bool,
    break_ty: Ty,
    has_break: bool,
}

struct FnChecker<'g, 'a> {
    g: &'g mut Globals<'a>,
    vars: Vec<Var>,
    locals: Vec<LocalInfo>,
    scopes: Vec<Vec<LocalId>>,
    loops: Vec<LoopCtx>,
    n_loops: usize,
    /// Function being checked, if this is a function body.
    current_fn: Option<usize>,
    ret: Ty,
    /// Checking a constant initializer: no locals, no calls.
    const_ctx: bool,
    /// The type of the enclosing `impl` block (`Self`).
    self_ty: Option<Ty>,
    /// Names bound by `is` tests whose scope has ended (for E0310).
    cond_names: Vec<String>,
    /// Types of `None`-like values already reported as not inferred
    /// (E0404), so the local they initialize is not reported again.
    uninferred: Vec<Ty>,
    /// Expressions with unresolved types that may already have a diagnostic on a binding.
    pending_inference: Vec<(Vec<Ty>, Diagnostic)>,
    /// Discarded expression types, checked for W1001 after inference settles.
    ignored_results: Vec<(Ty, Span)>,
    /// Inside a `defer` block: the loop stack depth at its start (jumps to
    /// outer loops, `return` and `?` are E0460).
    defer_barrier: Option<usize>,
    /// The closures being checked, innermost last: the first local
    /// declared in each, and the outer locals it captures (`true`:
    /// assigned or mutably borrowed).
    closures: std::cell::RefCell<Vec<ClosureScope>>,
    /// Nesting depth of `unsafe` blocks; 1 in an `unsafe fn` ([unsafe.ops]).
    unsafe_depth: u32,
    /// Nesting depth of `@unchecked` blocks; 1 in an `@unchecked fn`, whose
    /// contracts are still checked ([attr.unchecked]).
    unchecked_depth: u32,
    /// Checking the arguments of a standard library function: a `str`
    /// argument is accepted for a borrowed `String` parameter (map keys,
    /// `Borrow` in core/stdlib.md).
    std_callee: bool,
    /// The `Let` of a `mut ref` receiver held in a hidden local while its
    /// method call is checked (see `method_call`).
    recv_let: Vec<ir::Stmt>,
    /// Checking the target of an assignment: a `mut ref` result
    /// (`a.get_mut(id).x = v`, `arena[id].x += 1`) is held in a hidden local
    /// whose `Let` is collected here and emitted before the assignment.
    assign_lets: Option<Vec<ir::Stmt>>,
    /// In a body with postconditions: the loop that `return` leaves, so
    /// they are checked ([contract.syntax]).
    ret_loop: Option<LoopId>,
    /// Checking a contract clause.
    contract: Option<contracts::ContractCtx>,
    /// Checking code that must be free of effects: a `pure fn` or a
    /// contract clause, named for E1101 ([contract.pure]).
    purity: Option<&'static str>,
    /// Checking an `invariant` clause of this struct: bare names are its
    /// fields ([contract.meaning]).
    invariant_of: Option<u32>,
    /// `mut ref` bindings of slice views: views that allow writing.
    mut_views: Vec<LocalId>,
    /// The bindings of each arm whose guard is being checked, outermost
    /// first: the guard may not change them ([own.move]).
    guard_binds: Vec<std::ops::Range<LocalId>>,
    /// Resolved method identities for receiver moves in this body.
    receiver_moves: Vec<ir::ReceiverMove>,
}

/// A closure being checked: its first local and its captures.
type ClosureScope = (usize, Vec<(LocalId, bool)>);

/// The names a pattern binds: name, local and type.
type Binds = Vec<(String, LocalId, Ty)>;

/// The names a pattern binds (those of its first alternative, for `|`).
fn ast_pat_names<'a>(p: &'a ast::Pat, out: &mut Vec<&'a ast::Ident>) {
    match p {
        ast::Pat::Bind { name, sub, .. } => {
            out.push(name);
            if let Some(s) = sub {
                ast_pat_names(s, out);
            }
        }
        ast::Pat::Tuple(ps, _) => ps.iter().for_each(|p| ast_pat_names(p, out)),
        ast::Pat::Variant { fields: Some(fs), .. } | ast::Pat::Struct { fields: fs, .. } => {
            fs.iter().for_each(|f| ast_pat_names(&f.pat, out))
        }
        ast::Pat::Or(alts, _) => {
            if let Some(first) = alts.first() {
                ast_pat_names(first, out)
            }
        }
        _ => {}
    }
}

/// The view of the checker's types that the exhaustiveness check needs.
struct PatTypes<'x, 'g, 'a> {
    c: &'x FnChecker<'g, 'a>,
}

impl exhaust::Types for PatTypes<'_, '_, '_> {
    fn shape(&self, t: Ty) -> exhaust::Shape {
        match self.c.resolve(t) {
            Ty::Enum(e) => exhaust::Shape::Variants(self.c.g.enums[e as usize].variants.len()),
            Ty::Bool => exhaust::Shape::Bool,
            Ty::Struct(_) | Ty::Tuple(_) | Ty::Unit | Ty::Ref(_) => exhaust::Shape::Single,
            Ty::Int(it) => exhaust::Shape::Ints(it.min(), it.max()),
            _ => exhaust::Shape::Infinite,
        }
    }

    fn fields(&self, t: Ty, c: &exhaust::Ctor) -> Vec<Ty> {
        match (self.c.resolve(t), c) {
            (Ty::Enum(e), exhaust::Ctor::Variant(v)) => {
                self.c.g.enums[e as usize].variants[*v as usize].fields.iter().map(|f| f.ty).collect()
            }
            (Ty::Tuple(id), exhaust::Ctor::Single) => self.c.g.tuples[id as usize].clone(),
            (Ty::Struct(s), exhaust::Ctor::Single) => {
                self.c.g.structs[s as usize].fields.iter().map(|f| f.ty).collect()
            }
            (Ty::Ref(r), exhaust::Ctor::Single) => vec![self.c.g.refs[r as usize].0],
            _ => Vec::new(),
        }
    }
}

fn error_expr(loc: Loc) -> ir::Expr {
    ir::Expr { kind: ir::ExprKind::Unit, ty: Ty::Error, loc }
}

fn parse_int(digits: &str) -> Option<u128> {
    let (radix, body) = match digits.get(..2) {
        Some("0x") => (16, &digits[2..]),
        Some("0o") => (8, &digits[2..]),
        Some("0b") => (2, &digits[2..]),
        _ => (10, digits),
    };
    u128::from_str_radix(body, radix).ok()
}

/// Parses float literal text (without `_`) to the nearest value of `t`.
fn parse_float(text: &str, t: FloatTy) -> Option<f64> {
    let clean: String = text.chars().filter(|&c| c != '_').collect();
    let v = match t {
        FloatTy::F64 => clean.parse::<f64>().ok()?,
        FloatTy::F32 => clean.parse::<f32>().ok()? as f64,
    };
    v.is_finite().then_some(v)
}

/// Whether `e` reads, moves or assigns a place overlapping `place`.
fn mentions(e: &ir::Expr, place: &ir::Place) -> bool {
    ir::mentions(e, place)
}

/// E0611 for a borrow in a field of a non-scoped type.
fn not_scoped_field(span: Span, kind: &str, owner: &str, field: &str, ty: &str) -> Diagnostic {
    Diagnostic::error(
        "E0611",
        span,
        format!("the field `{}` of the {} `{}` has type `{}`, which borrows", field, kind, owner, ty),
    )
    .with_help(
        "declare it `scoped`, use an owned type such as `String`, or `ref(static) str` for string literals",
    )
}

/// Copies a place expression (a local or static with fields).
fn clone_place_expr(e: &ir::Expr) -> ir::Expr {
    let kind = match &e.kind {
        ir::ExprKind::Local(id) => ir::ExprKind::Local(*id),
        ir::ExprKind::Static(s) => ir::ExprKind::Static(*s),
        ir::ExprKind::Field(b, i) => ir::ExprKind::Field(Box::new(clone_place_expr(b)), *i),
        _ => unreachable!("not a place expression"),
    };
    ir::Expr { kind, ty: e.ty, loc: e.loc }
}

/// `a.b.c` as a list of names, if the expression is a plain path.
fn path_of(e: &ast::Expr) -> Option<Vec<String>> {
    match &e.kind {
        A::Name(id) => Some(vec![id.name.clone()]),
        A::Field { base, name } => {
            let mut p = path_of(base)?;
            p.push(name.name.clone());
            Some(p)
        }
        _ => None,
    }
}

fn edit_distance(a: &str, b: &str) -> usize {
    let a: Vec<char> = a.chars().collect();
    let b: Vec<char> = b.chars().collect();
    let mut prev: Vec<usize> = (0..=b.len()).collect();
    for i in 1..=a.len() {
        let mut cur = vec![i; b.len() + 1];
        for j in 1..=b.len() {
            let sub = prev[j - 1] + usize::from(a[i - 1] != b[j - 1]);
            cur[j] = sub.min(prev[j] + 1).min(cur[j - 1] + 1);
        }
        prev = cur;
    }
    prev[b.len()]
}
