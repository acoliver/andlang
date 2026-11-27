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
use crate::ir::{
    self, Builtin, CallArg, Conversion, FloatFn, FloatTy, FmtPart, IntTy, Loc, LocalId, LocalKind, LoopId, Ty,
};
use crate::source::{SourceFile, Span};
use std::collections::HashMap;

pub fn check(
    file: &ast::File,
    src: &SourceFile,
    package: &str,
    module: &str,
    file_name: &str,
) -> (Option<ir::Program>, Diagnostics) {
    let mut g = Globals {
        src,
        items: HashMap::new(),
        fns: Vec::new(),
        sigs: Vec::new(),
        consts: Vec::new(),
        const_state: Vec::new(),
        structs: Vec::new(),
        statics: Vec::new(),
        static_state: Vec::new(),
        tuples: Vec::new(),
        tuple_ids: HashMap::new(),
        diags: Diagnostics::default(),
    };

    for item in &file.items {
        let name = match &item.kind {
            ItemKind::Fn(f) => &f.name,
            ItemKind::Const(c) => &c.name,
            ItemKind::Struct(s) => &s.name,
            ItemKind::Static(s) => &s.name,
            ItemKind::Impl(_) => continue,
        };
        if g.items.contains_key(&name.name) {
            g.diags.push(Diagnostic::error(
                "E0301",
                name.span,
                format!("the name `{}` is defined more than once", name.name),
            ));
            continue;
        }
        let entry = match &item.kind {
            ItemKind::Fn(f) => {
                if let Some((_, span)) = f.self_param {
                    g.diags.push(
                        Diagnostic::error("E0203", span, "a `self` parameter is only allowed in a method")
                            .with_help("methods are functions inside an `impl Type { ... }` block"),
                    );
                }
                g.fns.push(FnInfo { decl: f, owner: None });
                Item::Fn(g.fns.len() - 1)
            }
            ItemKind::Const(c) => {
                g.consts.push(c);
                g.const_state.push(ConstState::Pending);
                Item::Const(g.consts.len() - 1)
            }
            ItemKind::Struct(s) => {
                g.structs.push(StructInfo {
                    decl: s,
                    fields: Vec::new(),
                    methods: HashMap::new(),
                    defaults: Vec::new(),
                });
                Item::Struct(g.structs.len() as u32 - 1)
            }
            ItemKind::Static(s) => {
                g.statics.push(s);
                g.static_state.push(ConstState::Pending);
                Item::Static(g.statics.len() - 1)
            }
            ItemKind::Impl(_) => unreachable!(),
        };
        g.items.insert(name.name.clone(), entry);
    }

    // Field types, then the rules that need all of them.
    for sid in 0..g.structs.len() {
        let decl = g.structs[sid].decl;
        let self_ty = Some(Ty::Struct(sid as u32));
        let mut fields: Vec<FieldInfo> = Vec::new();
        match &decl.kind {
            ast::StructKind::Named(fs) => {
                for f in fs {
                    if fields.iter().any(|x| x.name == f.name.name) {
                        g.diags.push(Diagnostic::error(
                            "E0412",
                            f.name.span,
                            format!("the field `{}` is declared more than once", f.name.name),
                        ));
                        continue;
                    }
                    let ty = g.resolve_type(&f.ty, self_ty);
                    fields.push(FieldInfo {
                        name: f.name.name.clone(),
                        ty,
                        span: f.name.span,
                        default: f.default.as_ref(),
                    });
                }
            }
            ast::StructKind::Tuple(ts) => {
                for (i, t) in ts.iter().enumerate() {
                    let ty = g.resolve_type(t, self_ty);
                    fields.push(FieldInfo { name: i.to_string(), ty, span: t.span(), default: None });
                }
            }
            ast::StructKind::Unit => {}
        }
        g.structs[sid].defaults = fields.iter().map(|_| ConstState::Pending).collect();
        g.structs[sid].fields = fields;
    }
    for sid in 0..g.structs.len() {
        let decl = g.structs[sid].decl;
        if decl.copy {
            for i in 0..g.structs[sid].fields.len() {
                let f = &g.structs[sid].fields[i];
                if !g.is_copy(f.ty) {
                    let (span, fname, tname) = (f.span, f.name.clone(), g.ty_name(f.ty));
                    g.diags.push(
                        Diagnostic::error(
                            "E0501",
                            span,
                            format!(
                                "`{}` is a `copy struct`, but its field `{}` has the non-copy type `{}`",
                                decl.name.name, fname, tname
                            ),
                        )
                        .with_help(format!("declare `{}` as `copy struct`, or remove `copy` here", tname)),
                    );
                }
            }
        }
        if g.contains(Ty::Struct(sid as u32), sid as u32, &mut Vec::new()) {
            g.diags.push(
                Diagnostic::error(
                    "E0411",
                    decl.name.span,
                    format!(
                        "the struct `{}` contains itself, so it would have infinite size",
                        decl.name.name
                    ),
                )
                .with_help(
                    "store the inner value behind a pointer such as `Box` (from v0.06), or use an index",
                ),
            );
            // Break the cycle so later passes terminate.
            for f in &mut g.structs[sid].fields {
                f.ty = Ty::Error;
            }
        }
    }

    // Inherent impl blocks: methods and associated functions.
    for item in &file.items {
        let ItemKind::Impl(imp) = &item.kind else { continue };
        let owner = match g.items.get(&imp.ty.name) {
            Some(Item::Struct(s)) => *s,
            _ => {
                let builtin = IntTy::from_name(&imp.ty.name).is_some()
                    || matches!(imp.ty.name.as_str(), "f32" | "f64" | "bool" | "str");
                let d = if builtin {
                    Diagnostic::error(
                        "E0710",
                        imp.ty.span,
                        format!(
                            "cannot define methods on `{}`, which belongs to the standard library",
                            imp.ty.name
                        ),
                    )
                    .with_help("define a function, or wrap the value in a struct of this package")
                } else {
                    Diagnostic::error("E0305", imp.ty.span, format!("unknown type `{}`", imp.ty.name))
                };
                g.diags.push(d);
                continue;
            }
        };
        for f in &imp.fns {
            let sinfo = &g.structs[owner as usize];
            if sinfo.methods.contains_key(&f.name.name) {
                let msg = format!(
                    "`{}` already has a method or function named `{}`",
                    sinfo.decl.name.name, f.name.name
                );
                g.diags.push(Diagnostic::error("E0301", f.name.span, msg));
                continue;
            }
            g.fns.push(FnInfo { decl: f, owner: Some(owner) });
            let idx = g.fns.len() - 1;
            g.structs[owner as usize].methods.insert(f.name.name.clone(), idx);
        }
    }

    // Signatures first: calls may refer to functions declared later.
    for i in 0..g.fns.len() {
        let FnInfo { decl: f, owner } = g.fns[i];
        let self_ty = owner.map(Ty::Struct);
        let mut params: Vec<SigParam> = Vec::new();
        if let (Some((mode, span)), Some(t)) = (f.self_param, self_ty) {
            params.push(SigParam { name: "self".into(), mode, ty: t, span });
        }
        for p in &f.params {
            if params.iter().any(|q| q.name == p.name.name) {
                g.diags.push(Diagnostic::error(
                    "E0301",
                    p.name.span,
                    format!("the parameter `{}` is declared more than once", p.name.name),
                ));
            }
            let ty = g.resolve_type(&p.ty, self_ty);
            params.push(SigParam { name: p.name.name.clone(), mode: p.mode, ty, span: p.name.span });
        }
        let ret = f.ret.as_ref().map(|t| g.resolve_type(t, self_ty)).unwrap_or(Ty::Unit);
        let has_self = f.self_param.is_some() && owner.is_some();
        g.sigs.push(Sig { params, ret, has_self });
    }

    let main = match g.items.get("main") {
        Some(&Item::Fn(i)) => {
            let m = g.fns[i].decl;
            if !m.params.is_empty() || !matches!(g.sigs[i].ret, Ty::Unit | Ty::Error) {
                g.diags.push(Diagnostic::error(
                    "E0004",
                    m.sig_span,
                    "`main` must have the signature `fn main()`",
                ));
            }
            Some(i)
        }
        _ => {
            g.diags.push(
                Diagnostic::error("E0001", Span::new(0, 0), "no `main` function")
                    .with_help("add `fn main() { ... }` to the file being run"),
            );
            None
        }
    };

    for i in 0..g.consts.len() {
        g.eval_const(i);
    }
    for i in 0..g.statics.len() {
        g.eval_static(i);
    }
    for sid in 0..g.structs.len() {
        for f in 0..g.structs[sid].fields.len() {
            g.field_default(sid as u32, f);
        }
    }

    let mut fns = Vec::new();
    for i in 0..g.fns.len() {
        let FnInfo { decl: f, owner } = g.fns[i];
        let ret = g.sigs[i].ret;
        let params = g.sigs[i].params.clone();
        let mut c = FnChecker::new(&mut g, ret, false);
        c.self_ty = owner.map(Ty::Struct);
        c.scopes.push(Vec::new());
        let mut param_ids = Vec::new();
        for p in &params {
            let id = c.declare(&p.name, p.span, p.ty, LocalKind::Param(p.mode));
            param_ids.push(id);
        }
        let body = match &f.body {
            Some(b) => {
                let body = c.block(b);
                c.check_body_type(&body, b.span, &f.name.name);
                body
            }
            None => {
                c.err("E0203", f.sig_span, "expected a function body");
                ir::Block { stmts: Vec::new(), tail: None, ty: Ty::Unit }
            }
        };
        let name = match owner {
            Some(o) => format!("{}.{}", c.g.structs[o as usize].decl.name.name, f.name.name),
            None => f.name.name.clone(),
        };
        let mut func = ir::Function { name, params: param_ids, ret, locals: Vec::new(), body, loops: 0 };
        c.finish(&mut func);
        fns.push(func);
    }

    if g.diags.has_errors() {
        return (None, g.diags);
    }
    let structs = g
        .structs
        .iter()
        .map(|s| ir::StructDef {
            name: s.decl.name.name.clone(),
            copy: s.decl.copy,
            tuple: matches!(s.decl.kind, ast::StructKind::Tuple(_)),
            fields: s.fields.iter().map(|f| ir::FieldDef { name: f.name.clone(), ty: f.ty }).collect(),
        })
        .collect();
    let statics = (0..g.statics.len())
        .map(|i| {
            let ConstState::Done(ty, v) = &g.static_state[i] else { unreachable!("static not evaluated") };
            ir::StaticDef { name: g.statics[i].name.name.clone(), ty: *ty, value: v.clone() }
        })
        .collect();
    let program = ir::Program {
        package: package.to_string(),
        module: module.to_string(),
        file_name: file_name.to_string(),
        fns,
        main: main.unwrap(),
        structs,
        tuples: g.tuples,
        statics,
    };
    (Some(program), g.diags)
}

#[derive(Clone, Copy)]
enum Item {
    Fn(usize),
    Const(usize),
    Struct(u32),
    Static(usize),
}

#[derive(Clone)]
struct SigParam {
    name: String,
    mode: ParamMode,
    ty: Ty,
    span: Span,
}

struct Sig {
    /// Includes `self` (first) for methods.
    params: Vec<SigParam>,
    ret: Ty,
    has_self: bool,
}

#[derive(Clone, Copy)]
struct FnInfo<'a> {
    decl: &'a ast::FnDecl,
    /// The struct of an `impl` block.
    owner: Option<u32>,
}

struct FieldInfo<'a> {
    name: String,
    ty: Ty,
    span: Span,
    default: Option<&'a ast::Expr>,
}

struct StructInfo<'a> {
    decl: &'a ast::StructDecl,
    fields: Vec<FieldInfo<'a>>,
    /// Methods and associated functions: name to index in `fns`.
    methods: HashMap<String, usize>,
    /// Evaluation state of each field default.
    defaults: Vec<ConstState>,
}

enum ConstState {
    Pending,
    Running,
    Done(Ty, Value),
    Failed,
}

struct Globals<'a> {
    src: &'a SourceFile,
    items: HashMap<String, Item>,
    fns: Vec<FnInfo<'a>>,
    sigs: Vec<Sig>,
    consts: Vec<&'a ast::ConstDecl>,
    const_state: Vec<ConstState>,
    structs: Vec<StructInfo<'a>>,
    statics: Vec<&'a ast::StaticDecl>,
    static_state: Vec<ConstState>,
    /// Interned tuple types ([types.tuple]); entries created during
    /// inference may contain inference variables and are re-interned once
    /// resolved.
    tuples: Vec<Vec<Ty>>,
    tuple_ids: HashMap<Vec<Ty>, u32>,
    diags: Diagnostics,
}

/// Whether evaluation of a compile-time value is for a constant, a static
/// or a field default (for messages).
#[derive(Clone, Copy)]
enum ConstKind {
    Const,
    Static,
    Default,
}

impl<'a> Globals<'a> {
    fn intern_tuple(&mut self, elems: Vec<Ty>) -> Ty {
        if let Some(&id) = self.tuple_ids.get(&elems) {
            return Ty::Tuple(id);
        }
        let id = self.tuples.len() as u32;
        self.tuples.push(elems.clone());
        self.tuple_ids.insert(elems, id);
        Ty::Tuple(id)
    }

    fn is_copy(&self, t: Ty) -> bool {
        match t {
            Ty::Struct(s) => self.structs[s as usize].decl.copy,
            Ty::Tuple(t) => self.tuples[t as usize].iter().all(|&e| self.is_copy(e)),
            _ => true,
        }
    }

    fn ty_name(&self, t: Ty) -> String {
        match t {
            Ty::Struct(s) => self.structs[s as usize].decl.name.name.clone(),
            Ty::Tuple(t) => {
                let elems: Vec<String> = self.tuples[t as usize].iter().map(|&e| self.ty_name(e)).collect();
                format!("({})", elems.join(", "))
            }
            t => t.name().to_string(),
        }
    }

    /// Whether a value of type `t` contains (by value) the struct `target`.
    fn contains(&self, t: Ty, target: u32, seen: &mut Vec<u32>) -> bool {
        match t {
            Ty::Struct(s) => {
                if seen.contains(&s) {
                    return s == target;
                }
                seen.push(s);
                self.structs[s as usize].fields.iter().any(|f| {
                    matches!(f.ty, Ty::Struct(x) if x == target) || self.contains(f.ty, target, seen)
                })
            }
            Ty::Tuple(id) => self.tuples[id as usize]
                .clone()
                .into_iter()
                .any(|e| matches!(e, Ty::Struct(x) if x == target) || self.contains(e, target, seen)),
            _ => false,
        }
    }

    fn resolve_type(&mut self, t: &ast::TypeExpr, self_ty: Option<Ty>) -> Ty {
        match t {
            ast::TypeExpr::Unit(_) => Ty::Unit,
            ast::TypeExpr::Tuple(elems, _) => {
                let tys = elems.iter().map(|e| self.resolve_type(e, self_ty)).collect();
                self.intern_tuple(tys)
            }
            ast::TypeExpr::Path(path, span) => {
                if path.len() == 1 {
                    let name = path[0].name.as_str();
                    if let Some(it) = IntTy::from_name(name) {
                        return Ty::Int(it);
                    }
                    match name {
                        "f32" => return Ty::Float(FloatTy::F32),
                        "f64" => return Ty::Float(FloatTy::F64),
                        "bool" => return Ty::Bool,
                        "str" => return Ty::Str,
                        "Never" => return Ty::Never,
                        "Self" => {
                            if let Some(t) = self_ty {
                                return t;
                            }
                            self.diags.push(
                                Diagnostic::error("E0305", *span, "unknown type `Self`")
                                    .with_help("`Self` names the type of an `impl` block"),
                            );
                            return Ty::Error;
                        }
                        "i128" | "u128" => {
                            self.diags.push(Diagnostic::error(
                                "E0200",
                                *span,
                                "128-bit integers are not yet supported by stage0",
                            ));
                            return Ty::Error;
                        }
                        "String" | "char" => {
                            self.diags.push(Diagnostic::error(
                                "E0200",
                                *span,
                                format!("the type `{}` is not yet supported by stage0", name),
                            ));
                            return Ty::Error;
                        }
                        _ => {}
                    }
                    if let Some(Item::Struct(s)) = self.items.get(name) {
                        return Ty::Struct(*s);
                    }
                }
                let name: Vec<&str> = path.iter().map(|i| i.name.as_str()).collect();
                self.diags.push(Diagnostic::error(
                    "E0305",
                    *span,
                    format!("unknown type `{}`", name.join(".")),
                ));
                Ty::Error
            }
        }
    }

    /// Evaluates constant `i` (once), detecting cycles. Returns its type and
    /// value, or None if it is erroneous (already reported).
    fn eval_const(&mut self, i: usize) -> Option<(Ty, Value)> {
        let decl = self.consts[i];
        self.eval_item(ConstKind::Const, i, &decl.name, decl.ty.as_ref(), &decl.value, None)
    }

    fn eval_static(&mut self, i: usize) -> Option<(Ty, Value)> {
        let decl = self.statics[i];
        self.eval_item(ConstKind::Static, i, &decl.name, Some(&decl.ty), &decl.value, None)
    }

    /// The default of field `f` of struct `sid`, if it has one.
    fn field_default(&mut self, sid: u32, f: usize) -> Option<(Ty, Value)> {
        let info = &self.structs[sid as usize].fields[f];
        let expr = info.default?;
        let (name, ty) = (ast::Ident { name: info.name.clone(), span: info.span }, info.ty);
        self.eval_item(ConstKind::Default, (sid as usize) << 16 | f, &name, None, expr, Some(ty))
    }

    fn state(&mut self, kind: ConstKind, i: usize) -> &mut ConstState {
        match kind {
            ConstKind::Const => &mut self.const_state[i],
            ConstKind::Static => &mut self.static_state[i],
            ConstKind::Default => &mut self.structs[i >> 16].defaults[i & 0xffff],
        }
    }

    #[allow(clippy::too_many_arguments)]
    fn eval_item(
        &mut self,
        kind: ConstKind,
        i: usize,
        name: &ast::Ident,
        ty_expr: Option<&ast::TypeExpr>,
        value: &ast::Expr,
        known_ty: Option<Ty>,
    ) -> Option<(Ty, Value)> {
        let what = match kind {
            ConstKind::Const => format!("the constant `{}`", name.name),
            ConstKind::Static => format!("the static `{}`", name.name),
            ConstKind::Default => format!("the default of the field `{}`", name.name),
        };
        match self.state(kind, i) {
            ConstState::Done(t, v) => return Some((*t, v.clone())),
            ConstState::Failed => return None,
            ConstState::Running => {
                self.diags.push(Diagnostic::error("E1003", name.span, format!("{} depends on itself", what)));
                *self.state(kind, i) = ConstState::Failed;
                return None;
            }
            ConstState::Pending => {}
        }
        *self.state(kind, i) = ConstState::Running;
        let ty = match (known_ty, ty_expr) {
            (Some(t), _) => t,
            (None, Some(t)) => self.resolve_type(t, None),
            (None, None) => {
                self.diags.push(
                    Diagnostic::error("E0404", name.span, format!("{} needs a type annotation", what))
                        .with_help(format!("write `const {}: i64 = ...`", name.name)),
                );
                Ty::Error
            }
        };
        let errors_before = self.diags.error_count();
        let mut c = FnChecker::new(self, Ty::Unit, true);
        c.scopes.push(Vec::new());
        let mut e = c.expr(value);
        c.coerce(e.ty, ty, value.span, "expected");
        c.zonk(&mut e);
        let ok = self.diags.error_count() == errors_before && ty != Ty::Error;
        if matches!(self.state(kind, i), ConstState::Failed) || !ok {
            *self.state(kind, i) = ConstState::Failed;
            return None;
        }
        match consteval::eval(&e) {
            Ok(v) => {
                *self.state(kind, i) = ConstState::Done(ty, v.clone());
                Some((ty, v))
            }
            Err(err) => {
                let d = match err {
                    EvalError::Panic(msg, span) => {
                        Diagnostic::error("E1002", span, format!("evaluating {} would panic: {}", what, msg))
                    }
                    EvalError::NotConstant(span) => Diagnostic::error(
                        "E1004",
                        span,
                        "not a constant expression: constants may use literals, other constants, operators, `as` and struct and tuple values",
                    ),
                };
                self.diags.push(d);
                *self.state(kind, i) = ConstState::Failed;
                None
            }
        }
    }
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

struct Var {
    binding: Option<Ty>,
    class: Class,
}

struct LocalInfo {
    name: String,
    ty: Ty,
    kind: LocalKind,
    decl: Span,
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
    ret: Ty,
    /// Checking a constant initializer: no locals, no calls.
    const_ctx: bool,
    /// The type of the enclosing `impl` block (`Self`).
    self_ty: Option<Ty>,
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

impl<'g, 'a> FnChecker<'g, 'a> {
    fn new(g: &'g mut Globals<'a>, ret: Ty, const_ctx: bool) -> Self {
        FnChecker {
            g,
            vars: Vec::new(),
            locals: Vec::new(),
            scopes: Vec::new(),
            loops: Vec::new(),
            n_loops: 0,
            ret,
            const_ctx,
            self_ty: None,
        }
    }

    fn err(&mut self, code: &'static str, span: Span, msg: impl Into<String>) {
        self.g.diags.push(Diagnostic::error(code, span, msg));
    }

    fn push(&mut self, d: Diagnostic) {
        self.g.diags.push(d);
    }

    fn loc(&self, span: Span) -> Loc {
        let (line, col) = self.g.src.line_col(span.start);
        Loc { span, line, col }
    }

    // ------------------------------------------------------------ inference

    fn fresh(&mut self, class: Class) -> Ty {
        self.vars.push(Var { binding: None, class });
        Ty::Infer(self.vars.len() as u32 - 1)
    }

    fn resolve(&self, mut t: Ty) -> Ty {
        while let Ty::Infer(v) = t {
            match self.vars[v as usize].binding {
                Some(b) => t = b,
                None => return t,
            }
        }
        t
    }

    fn class_of(&self, t: Ty) -> Option<Class> {
        match self.resolve(t) {
            Ty::Infer(v) => Some(self.vars[v as usize].class),
            _ => None,
        }
    }

    fn class_accepts(c: Class, t: Ty) -> bool {
        match c {
            Class::Any => true,
            Class::Num => matches!(t, Ty::Int(_) | Ty::Float(_)),
            Class::Int => matches!(t, Ty::Int(_)),
            Class::Float => matches!(t, Ty::Float(_)),
        }
    }

    fn meet(a: Class, b: Class) -> Option<Class> {
        use Class::*;
        Some(match (a, b) {
            (Any, x) | (x, Any) => x,
            (Num, x) | (x, Num) => x,
            (Int, Int) => Int,
            (Float, Float) => Float,
            _ => return None,
        })
    }

    fn unify(&mut self, a: Ty, b: Ty) -> bool {
        let (a, b) = (self.resolve(a), self.resolve(b));
        if a == b {
            return true;
        }
        match (a, b) {
            (Ty::Error, _) | (_, Ty::Error) => true,
            (Ty::Infer(v), Ty::Infer(w)) => {
                let Some(c) = Self::meet(self.vars[v as usize].class, self.vars[w as usize].class) else {
                    return false;
                };
                self.vars[w as usize].class = c;
                self.vars[v as usize].binding = Some(Ty::Infer(w));
                true
            }
            (Ty::Infer(v), t) | (t, Ty::Infer(v)) => {
                if !Self::class_accepts(self.vars[v as usize].class, t) {
                    return false;
                }
                self.vars[v as usize].binding = Some(t);
                true
            }
            (Ty::Tuple(x), Ty::Tuple(y)) => {
                let (xs, ys) = (self.g.tuples[x as usize].clone(), self.g.tuples[y as usize].clone());
                xs.len() == ys.len() && xs.iter().zip(&ys).all(|(&a, &b)| self.unify(a, b))
            }
            _ => false,
        }
    }

    /// Restricts `t` to the class `c` (an integer, a float, or a number).
    fn require(&mut self, t: Ty, c: Class) -> bool {
        match self.resolve(t) {
            Ty::Error | Ty::Never => true,
            Ty::Infer(v) => match Self::meet(self.vars[v as usize].class, c) {
                Some(m) => {
                    self.vars[v as usize].class = m;
                    true
                }
                None => false,
            },
            t => Self::class_accepts(c, t),
        }
    }

    fn show(&self, t: Ty) -> String {
        match self.resolve(t) {
            Ty::Infer(v) => match self.vars[v as usize].class {
                Class::Int => "integer".into(),
                Class::Float => "float".into(),
                Class::Num => "number".into(),
                Class::Any => "_".into(),
            },
            Ty::Tuple(t) => {
                let elems: Vec<String> =
                    self.g.tuples[t as usize].clone().into_iter().map(|e| self.show(e)).collect();
                format!("({})", elems.join(", "))
            }
            t => self.g.ty_name(t),
        }
    }

    /// Checks that a value of type `actual` can be used where `expected` is
    /// required (`Never` coerces to everything, [types.conv]).
    fn coerce(&mut self, actual: Ty, expected: Ty, span: Span, what: &str) -> bool {
        if self.resolve(actual) == Ty::Never {
            return true;
        }
        if self.unify(actual, expected) {
            return true;
        }
        let msg =
            format!("mismatched types: {} `{}`, found `{}`", what, self.show(expected), self.show(actual));
        let mut d = Diagnostic::error("E0401", span, msg);
        if self.class_of(actual) == Some(Class::Int) && matches!(self.resolve(expected), Ty::Float(_)) {
            d = d.with_help(
                "integers do not convert to floats implicitly; write a float literal such as `1.0`",
            );
        }
        self.push(d);
        false
    }

    // ---------------------------------------------------------------- scopes

    fn lookup(&self, name: &str) -> Option<LocalId> {
        self.scopes
            .iter()
            .rev()
            .flat_map(|s| s.iter().rev())
            .copied()
            .find(|&id| self.locals[id].name == name)
    }

    fn declare(&mut self, name: &str, decl: Span, ty: Ty, kind: LocalKind) -> LocalId {
        let id = self.locals.len();
        self.locals.push(LocalInfo { name: name.to_string(), ty, kind, decl });
        self.scopes.last_mut().unwrap().push(id);
        id
    }

    fn unknown_name(&mut self, id: &ast::Ident) {
        let mut d = Diagnostic::error("E0305", id.span, format!("unknown name `{}`", id.name));
        if let Some(s) = self.suggest(&id.name) {
            d = d.with_help(format!("a similar name exists: `{}`", s));
        }
        self.push(d);
    }

    fn suggest(&self, name: &str) -> Option<String> {
        let mut candidates: Vec<String> = self.g.items.keys().cloned().collect();
        candidates.extend(["print", "println", "eprint", "eprintln"].iter().map(|s| s.to_string()));
        for s in &self.scopes {
            for &id in s {
                if !self.locals[id].name.starts_with('(') {
                    candidates.push(self.locals[id].name.clone());
                }
            }
        }
        candidates.sort();
        candidates.dedup();
        candidates.into_iter().filter(|c| edit_distance(c, name) <= 2).min_by_key(|c| edit_distance(c, name))
    }

    // ---------------------------------------------------------------- blocks

    fn block(&mut self, b: &ast::Block) -> ir::Block {
        self.scopes.push(Vec::new());
        let mut stmts = Vec::new();
        let mut tail = None;
        let mut diverges = false;
        let n = b.stmts.len();
        for (i, s) in b.stmts.iter().enumerate() {
            if let ast::Stmt::Expr { expr, semi: false } = s {
                if i + 1 == n {
                    let e = self.expr(expr);
                    tail = Some(Box::new(e));
                    continue;
                }
            }
            let first = stmts.len();
            self.stmt(s, &mut stmts);
            for stmt in &stmts[first..] {
                let ty = match stmt {
                    ir::Stmt::Let(_, Some(e)) | ir::Stmt::Assign(_, e) | ir::Stmt::Expr(e) => e.ty,
                    ir::Stmt::CompoundAssign(_, _, e, _) => e.ty,
                    ir::Stmt::Let(_, None) => Ty::Unit,
                };
                if self.resolve(ty) == Ty::Never {
                    diverges = true;
                }
            }
        }
        self.scopes.pop();
        let ty = match &tail {
            _ if diverges => Ty::Never,
            Some(t) => t.ty,
            None => Ty::Unit,
        };
        ir::Block { stmts, tail, ty }
    }

    /// The body's value is the function's return value ([items.fn]).
    fn check_body_type(&mut self, body: &ir::Block, span: Span, name: &str) {
        let (bt, rt) = (self.resolve(body.ty), self.resolve(self.ret));
        if bt == Ty::Never || self.unify(body.ty, self.ret) {
            return;
        }
        let end = Span::new(span.end.saturating_sub(1), span.end);
        if body.tail.is_none() && bt == Ty::Unit {
            let d = Diagnostic::error(
                "E0401",
                end,
                format!(
                    "the function `{}` must return `{}`, but its body ends without a value",
                    name,
                    rt.name()
                ),
            )
            .with_help("end the body with an expression (no `;`), or use `return`");
            self.push(d);
        } else {
            let span = body.tail.as_ref().map(|t| t.loc.span).unwrap_or(end);
            let msg = format!(
                "mismatched types: the function `{}` returns `{}`, but its body has type `{}`",
                name,
                self.show(self.ret),
                self.show(body.ty)
            );
            let mut d = Diagnostic::error("E0401", span, msg);
            if rt == Ty::Unit {
                d = d.with_help("the last expression of a body is its value; end it with `;` to discard it");
            }
            self.push(d);
        }
    }

    fn stmt(&mut self, s: &ast::Stmt, out: &mut Vec<ir::Stmt>) {
        match s {
            // The value of an expression statement is discarded.
            ast::Stmt::Expr { expr, .. } => out.push(ir::Stmt::Expr(self.expr(expr))),
            ast::Stmt::Bind { mutable, pat, ty, init, span } => {
                let self_ty = self.self_ty;
                let annotated = ty.as_ref().map(|t| self.g.resolve_type(t, self_ty));
                let init = init.as_ref().map(|e| {
                    let v = self.expr(e);
                    if let Some(t) = annotated {
                        self.coerce(v.ty, t, e.span, "expected");
                    }
                    v
                });
                let kind = if *mutable { LocalKind::Var } else { LocalKind::Const };
                match pat {
                    ast::Pat::Name(name) => {
                        if !mutable && init.is_none() {
                            self.push(
                                Diagnostic::error(
                                    "E0503",
                                    *span,
                                    format!("`const` binding `{}` needs an initializer", name.name),
                                )
                                .with_help("declare it with `var` to assign it later"),
                            );
                        }
                        let local_ty = match (annotated, &init) {
                            (Some(t), _) => t,
                            (None, Some(e)) => e.ty,
                            (None, None) => self.fresh(Class::Any),
                        };
                        let id = self.declare(&name.name, name.span, local_ty, kind);
                        out.push(ir::Stmt::Let(id, init));
                    }
                    ast::Pat::Wild(_) => match init {
                        Some(e) => out.push(ir::Stmt::Expr(e)),
                        None => self.err("E0503", *span, "a `_` binding needs an initializer"),
                    },
                    ast::Pat::Tuple(..) => {
                        let Some(init) = init else {
                            self.err("E0503", *span, "a destructuring binding needs an initializer");
                            return;
                        };
                        let ty = annotated.unwrap_or(init.ty);
                        // Destructure directly from a place, so `(a, _)`
                        // moves only what it binds; otherwise through a
                        // hidden local.
                        let src = match ir::place_of(&init) {
                            Some(_) => init,
                            None => {
                                let loc = init.loc;
                                let tmp = self.declare("(tuple)", loc.span, ty, LocalKind::Const);
                                out.push(ir::Stmt::Let(tmp, Some(init)));
                                ir::Expr { kind: ir::ExprKind::Local(tmp), ty, loc }
                            }
                        };
                        self.destructure(pat, src, kind, out);
                    }
                }
            }
            ast::Stmt::Assign { place, op, op_span, value } => {
                let value_ir = self.expr(value);
                let Some((p, pty)) = self.mutable_place(place, "assign to") else { return };
                match op {
                    None => {
                        self.coerce(value_ir.ty, pty, value.span, "expected");
                        out.push(ir::Stmt::Assign(p, value_ir));
                    }
                    Some(op) => {
                        let loc = self.loc(place.span.to(value.span));
                        self.binary_types(*op, pty, value_ir.ty, *op_span);
                        out.push(ir::Stmt::CompoundAssign(p, *op, value_ir, loc));
                    }
                }
            }
        }
    }

    /// Binds the names of a tuple pattern to the fields of `src` (a place
    /// expression).
    fn destructure(&mut self, pat: &ast::Pat, src: ir::Expr, kind: LocalKind, out: &mut Vec<ir::Stmt>) {
        match pat {
            ast::Pat::Name(name) => {
                let id = self.declare(&name.name, name.span, src.ty, kind);
                out.push(ir::Stmt::Let(id, Some(src)));
            }
            ast::Pat::Wild(_) => {}
            ast::Pat::Tuple(elems, span) => {
                let t = self.resolve(src.ty);
                let tys = match t {
                    Ty::Tuple(id) => self.g.tuples[id as usize].clone(),
                    Ty::Error => vec![Ty::Error; elems.len()],
                    _ => {
                        let msg =
                            format!("this pattern needs a tuple, but the value has type `{}`", self.show(t));
                        self.err("E0401", *span, msg);
                        vec![Ty::Error; elems.len()]
                    }
                };
                if tys.len() != elems.len() {
                    let msg = format!(
                        "this pattern has {} elements, but the tuple `{}` has {}",
                        elems.len(),
                        self.show(t),
                        tys.len()
                    );
                    self.err("E0401", *span, msg);
                    return;
                }
                for (i, (p, ty)) in elems.iter().zip(tys).enumerate() {
                    let loc = src.loc;
                    let field = ir::Expr {
                        kind: ir::ExprKind::Field(Box::new(clone_place_expr(&src)), i as u32),
                        ty,
                        loc,
                    };
                    self.destructure(p, field, kind, out);
                }
            }
        }
    }

    /// Resolves a place expression: a name with a path of fields. Returns
    /// the IR place and its type, or None (reported) if it is not a place.
    fn place(&mut self, e: &ast::Expr) -> Option<(ir::Place, Ty)> {
        match &e.kind {
            A::Paren(inner) => self.place(inner),
            A::Name(id) => {
                if let Some(local) = self.lookup(&id.name) {
                    return Some((
                        ir::Place { root: ir::Root::Local(local), path: Vec::new() },
                        self.locals[local].ty,
                    ));
                }
                match self.g.items.get(&id.name).copied() {
                    Some(Item::Static(i)) => {
                        let ty = self.g.eval_static(i).map(|(t, _)| t).unwrap_or(Ty::Error);
                        Some((ir::Place { root: ir::Root::Static(i), path: Vec::new() }, ty))
                    }
                    Some(_) => {
                        self.err("E0503", e.span, format!("`{}` is not a variable", id.name));
                        None
                    }
                    None => {
                        self.unknown_name(id);
                        None
                    }
                }
            }
            A::Field { base, name } => {
                let (mut p, t) = self.place(base)?;
                let (i, ft) = self.field_index(t, name)?;
                p.path.push(i);
                Some((p, ft))
            }
            A::TupleField { base, index, index_span } => {
                let (mut p, t) = self.place(base)?;
                let ft = self.tuple_field(t, *index, *index_span)?;
                p.path.push(*index);
                Some((p, ft))
            }
            _ => {
                self.err(
                    "E0503",
                    e.span,
                    "this expression is not a place that can be assigned or passed as `mut`",
                );
                None
            }
        }
    }

    /// A place that may be assigned or passed as `mut`: rooted at a `var`
    /// binding or a `mut` parameter ([stmt.assign]).
    fn mutable_place(&mut self, e: &ast::Expr, verb: &str) -> Option<(ir::Place, Ty)> {
        let (p, ty) = self.place(e)?;
        let local = match p.root {
            ir::Root::Local(l) => l,
            ir::Root::Static(i) => {
                let name = self.g.statics[i].name.name.clone();
                self.push(
                    Diagnostic::error(
                        "E0503",
                        e.span,
                        format!("cannot {} the static `{}`; statics are immutable", verb, name),
                    )
                    .with_help("keep the state in a `var` and pass it as `mut`"),
                );
                return None;
            }
        };
        let name = self.locals[local].name.clone();
        let what = format!("`{}`", self.place_name(&p));
        // `x`, or `x.f` with the binding named separately.
        let (of, the) = if p.path.is_empty() {
            (what.clone(), String::new())
        } else {
            (what.clone(), format!(" `{}`", name))
        };
        let (msg, help) = match self.locals[local].kind {
            LocalKind::Var | LocalKind::Param(ParamMode::Mut) => return Some((p, ty)),
            LocalKind::Const => (
                format!("cannot {} {}: the binding{} is `const`", verb, of, the),
                format!("declare `{}` with `var` to make it mutable", name),
            ),
            LocalKind::Param(ParamMode::Borrow) if name == "self" => (
                format!("cannot {} {}: the method borrows `self` immutably", verb, of),
                "declare the method with `mut self`".to_string(),
            ),
            LocalKind::Param(ParamMode::Borrow) => (
                format!("cannot {} {}: the parameter{} is borrowed immutably", verb, of, the),
                format!("declare the parameter as `mut {}` to modify the caller's value", name),
            ),
            LocalKind::Param(ParamMode::Take) => (
                format!("cannot {} {}: `take` parameters are immutable bindings", verb, of),
                format!("rebind it as mutable: `var {} = {}`", name, name),
            ),
        };
        self.push(Diagnostic::error("E0503", e.span, msg).with_help(help));
        None
    }

    // ----------------------------------------------------------- expressions

    fn expr(&mut self, e: &ast::Expr) -> ir::Expr {
        let loc = self.loc(e.span);
        match &e.kind {
            A::Int { digits, suffix } => self.int_literal(digits, suffix.as_deref(), false, e.span),
            A::Float { text, suffix } => self.float_literal(text, suffix.as_deref(), e.span),
            A::Bool(b) => ir::Expr { kind: ir::ExprKind::Bool(*b), ty: Ty::Bool, loc },
            A::Unit => ir::Expr { kind: ir::ExprKind::Unit, ty: Ty::Unit, loc },
            A::Str(pieces) => match pieces.as_slice() {
                [StrPiece::Text(s)] => ir::Expr { kind: ir::ExprKind::Str(s.clone()), ty: Ty::Str, loc },
                _ => {
                    self.err(
                        "E0200",
                        e.span,
                        "interpolated strings (owned `String` values) can only be passed directly to print functions in stage0",
                    );
                    error_expr(loc)
                }
            },
            A::Paren(inner) => self.expr(inner),
            A::Name(id) => self.name(id, loc),
            A::Field { base, name } => {
                if path_of(e).is_some_and(|p| p.first().is_some_and(|s| s == "std")) {
                    self.err("E0200", e.span, "this standard library item is not yet supported by stage0");
                    return error_expr(loc);
                }
                if let Some(sid) = self.type_name(base) {
                    let tname = self.g.structs[sid as usize].decl.name.name.clone();
                    let msg = if self.g.structs[sid as usize].methods.contains_key(&name.name) {
                        format!(
                            "using `{}.{}` as a value is not yet supported by stage0; call it",
                            tname, name.name
                        )
                    } else {
                        format!("`{}` has no associated function `{}`", tname, name.name)
                    };
                    let code = if msg.contains("stage0") { "E0200" } else { "E0403" };
                    self.err(code, name.span, msg);
                    return error_expr(loc);
                }
                let b = self.expr(base);
                let Some((i, ty)) = self.field_index(b.ty, name) else { return error_expr(loc) };
                ir::Expr { kind: ir::ExprKind::Field(Box::new(b), i), ty, loc }
            }
            A::TupleField { base, index, index_span } => {
                let b = self.expr(base);
                let Some(ty) = self.tuple_field(b.ty, *index, *index_span) else { return error_expr(loc) };
                ir::Expr { kind: ir::ExprKind::Field(Box::new(b), *index), ty, loc }
            }
            A::Tuple(elems) => {
                let vals: Vec<ir::Expr> = elems.iter().map(|x| self.expr(x)).collect();
                let ty = self.g.intern_tuple(vals.iter().map(|v| v.ty).collect());
                ir::Expr { kind: ir::ExprKind::Tuple(vals), ty, loc }
            }
            A::StructLit { path, fields, base } => self.struct_lit(path, fields, base.as_deref(), e.span),
            A::Call { callee, args } => self.call(callee, args, e.span),
            A::Unary { op, operand } => self.unary(*op, operand, e.span),
            A::Binary { op, op_span, lhs, rhs } => {
                let l = self.expr(lhs);
                let r = self.expr(rhs);
                let ty = self.binary_types(*op, l.ty, r.ty, *op_span);
                ir::Expr { kind: ir::ExprKind::Binary(*op, Box::new(l), Box::new(r)), ty, loc }
            }
            A::Cast { kind, expr, ty } => self.cast(*kind, expr, ty, e.span),
            A::If { cond, then, else_ } => self.if_expr(cond, then, else_.as_deref(), e.span),
            A::Block(b) => {
                let block = self.block(b);
                let ty = block.ty;
                ir::Expr { kind: ir::ExprKind::Block(block), ty, loc }
            }
            A::Take(inner) => self.take(inner, loc),
            A::Loop { label, body } => {
                let id = self.enter_loop(label, true);
                let body = self.loop_body(body);
                let ctx = self.loops.pop().unwrap();
                let ty = if ctx.has_break { ctx.break_ty } else { Ty::Never };
                ir::Expr { kind: ir::ExprKind::Loop(id, body), ty, loc }
            }
            A::While { label, cond, body } => {
                let c = self.condition(cond);
                let id = self.enter_loop(label, false);
                let body = self.loop_body(body);
                self.loops.pop();
                ir::Expr { kind: ir::ExprKind::While(id, Box::new(c), body), ty: Ty::Unit, loc }
            }
            A::For { label, var, iter, body } => self.for_loop(label, var.as_ref(), iter, body, loc),
            A::Range { .. } => {
                self.err("E0200", e.span, "ranges are only supported as the iterable of `for` in stage0");
                error_expr(loc)
            }
            A::Break { label, value } => {
                let Some(i) = self.jump_target(label.as_ref(), e.span, "break") else {
                    if let Some(v) = value {
                        self.expr(v);
                    }
                    return error_expr(loc);
                };
                let v = value.as_ref().map(|v| self.expr(v));
                if self.loops[i].is_loop {
                    let bt = self.loops[i].break_ty;
                    match &v {
                        Some(v) => {
                            let span = value.as_ref().unwrap().span;
                            self.coerce(v.ty, bt, span, "`break` values of this `loop` have type");
                        }
                        None => {
                            self.coerce(Ty::Unit, bt, e.span, "`break` values of this `loop` have type");
                        }
                    }
                } else if v.is_some() {
                    self.push(
                        Diagnostic::error("E0441", e.span, "`break` with a value is only allowed in `loop`")
                            .with_help("`while` and `for` loops have type `()`"),
                    );
                }
                self.loops[i].has_break = true;
                let id = self.loops[i].id;
                ir::Expr { kind: ir::ExprKind::Break(id, v.map(Box::new)), ty: Ty::Never, loc }
            }
            A::Continue { label } => {
                let Some(i) = self.jump_target(label.as_ref(), e.span, "continue") else {
                    return error_expr(loc);
                };
                let id = self.loops[i].id;
                ir::Expr { kind: ir::ExprKind::Continue(id), ty: Ty::Never, loc }
            }
            A::Return(value) => {
                if self.const_ctx {
                    self.err("E1004", e.span, "not a constant expression: `return`");
                    return error_expr(loc);
                }
                let v = value.as_ref().map(|v| self.expr(v));
                let ret = self.ret;
                match &v {
                    Some(x) => {
                        self.coerce(x.ty, ret, value.as_ref().unwrap().span, "the function returns");
                    }
                    None => {
                        if !self.unify(Ty::Unit, ret) {
                            let msg =
                                format!("`return` needs a value: the function returns `{}`", self.show(ret));
                            self.err("E0401", e.span, msg);
                        }
                    }
                }
                ir::Expr { kind: ir::ExprKind::Return(v.map(Box::new)), ty: Ty::Never, loc }
            }
        }
    }

    fn name(&mut self, id: &ast::Ident, loc: Loc) -> ir::Expr {
        if let Some(local) = self.lookup(&id.name) {
            let ty = self.locals[local].ty;
            return ir::Expr { kind: ir::ExprKind::Local(local), ty, loc };
        }
        if id.name == "Self" {
            if let Some(Ty::Struct(sid)) = self.self_ty {
                return self.struct_name_value(sid, id.span, loc);
            }
        }
        match self.g.items.get(&id.name).copied() {
            Some(Item::Const(i)) => match self.g.eval_const(i) {
                Some((ty, v)) => self.value_expr(ty, v, loc),
                None => error_expr(loc),
            },
            Some(Item::Static(i)) => match self.g.eval_static(i) {
                // A constant initializer may read a static's value.
                Some((ty, v)) if self.const_ctx => self.value_expr(ty, v, loc),
                Some((ty, _)) => ir::Expr { kind: ir::ExprKind::Static(i), ty, loc },
                None => error_expr(loc),
            },
            Some(Item::Struct(sid)) => self.struct_name_value(sid, id.span, loc),
            Some(Item::Fn(_)) => {
                self.err(
                    "E0200",
                    id.span,
                    format!("using the function `{}` as a value is not yet supported by stage0", id.name),
                );
                error_expr(loc)
            }
            None if Builtin::from_name(&id.name).is_some() => {
                self.err(
                    "E0200",
                    id.span,
                    format!("using the function `{}` as a value is not yet supported by stage0", id.name),
                );
                error_expr(loc)
            }
            None => {
                self.unknown_name(id);
                error_expr(loc)
            }
        }
    }

    fn take(&mut self, inner: &ast::Expr, loc: Loc) -> ir::Expr {
        let Some((p, ty)) = self.place(inner) else { return error_expr(loc) };
        let local = match p.root {
            ir::Root::Local(l) => l,
            ir::Root::Static(i) => {
                let name = self.g.statics[i].name.name.clone();
                self.err("E0530", inner.span, format!("cannot move out of the static `{}`", name));
                return error_expr(loc);
            }
        };
        let name = self.locals[local].name.clone();
        let (code, msg, help) = match self.locals[local].kind {
            LocalKind::Var => return ir::Expr { kind: ir::ExprKind::Take(p), ty, loc },
            LocalKind::Const | LocalKind::Param(ParamMode::Take) => (
                "E0503",
                format!("`take` needs a `var` binding, and `{}` is immutable", name),
                format!("use `{}` directly to move or copy it; `take` is for `var` bindings", name),
            ),
            LocalKind::Param(_) => (
                "E0530",
                format!("cannot move out of `{}`, which is borrowed from the caller", name),
                "copy the value instead, or declare the parameter `take`".to_string(),
            ),
        };
        self.push(Diagnostic::error(code, inner.span, msg).with_help(help));
        error_expr(loc)
    }

    /// If `e` names a struct type (not a value), returns it: the base of an
    /// associated function call such as `Point.new(...)`.
    fn type_name(&self, e: &ast::Expr) -> Option<u32> {
        let A::Name(id) = &e.kind else { return None };
        if self.lookup(&id.name).is_some() {
            return None;
        }
        if id.name == "Self" {
            if let Some(Ty::Struct(s)) = self.self_ty {
                return Some(s);
            }
        }
        match self.g.items.get(&id.name) {
            Some(Item::Struct(s)) => Some(*s),
            _ => None,
        }
    }

    /// A struct name used as a value: the value of a unit struct.
    fn struct_name_value(&mut self, sid: u32, span: Span, loc: Loc) -> ir::Expr {
        let info = &self.g.structs[sid as usize];
        let name = info.decl.name.name.clone();
        match info.decl.kind {
            ast::StructKind::Unit => {
                ir::Expr { kind: ir::ExprKind::Struct(sid, Vec::new()), ty: Ty::Struct(sid), loc }
            }
            ast::StructKind::Tuple(_) => {
                self.err(
                    "E0200",
                    span,
                    format!("using the constructor `{}` as a value is not yet supported by stage0", name),
                );
                error_expr(loc)
            }
            ast::StructKind::Named(_) => {
                self.push(
                    Diagnostic::error("E0401", span, format!("`{}` is a struct type, not a value", name))
                        .with_help(format!("construct a value with `{} {{ ... }}`", name)),
                );
                error_expr(loc)
            }
        }
    }

    /// The IR expression for a compile-time value of type `ty` (constants
    /// are inlined where they are used).
    fn value_expr(&mut self, ty: Ty, v: Value, loc: Loc) -> ir::Expr {
        let kind = match v {
            Value::Int(i) => ir::ExprKind::Int(i),
            Value::Float(f) => ir::ExprKind::Float(f),
            Value::Bool(b) => ir::ExprKind::Bool(b),
            Value::Str(s) => ir::ExprKind::Str(s),
            Value::Unit => ir::ExprKind::Unit,
            Value::Agg(vals) => match ty {
                Ty::Struct(sid) => {
                    let tys: Vec<Ty> = self.g.structs[sid as usize].fields.iter().map(|f| f.ty).collect();
                    let fields = vals
                        .into_iter()
                        .zip(tys)
                        .enumerate()
                        .map(|(i, (v, t))| (i as u32, self.value_expr(t, v, loc)))
                        .collect();
                    ir::ExprKind::Struct(sid, fields)
                }
                Ty::Tuple(id) => {
                    let tys = self.g.tuples[id as usize].clone();
                    ir::ExprKind::Tuple(
                        vals.into_iter().zip(tys).map(|(v, t)| self.value_expr(t, v, loc)).collect(),
                    )
                }
                other => unreachable!("aggregate constant of type {:?}", other),
            },
        };
        ir::Expr { kind, ty, loc }
    }

    /// Looks up a named field of a struct type; E0403 if there is none.
    fn field_index(&mut self, t: Ty, name: &ast::Ident) -> Option<(u32, Ty)> {
        match self.resolve(t) {
            Ty::Error => None,
            Ty::Struct(sid) => {
                let info = &self.g.structs[sid as usize];
                if let Some(i) = info.fields.iter().position(|f| f.name == name.name) {
                    if matches!(info.decl.kind, ast::StructKind::Named(_)) {
                        return Some((i as u32, info.fields[i].ty));
                    }
                }
                let tname = info.decl.name.name.clone();
                let mut d = Diagnostic::error(
                    "E0403",
                    name.span,
                    format!("`{}` has no field `{}`", tname, name.name),
                );
                if info.methods.contains_key(&name.name) {
                    d = d.with_help(format!("`{}` is a method; call it: `.{}(...)`", name.name, name.name));
                } else if let Some(s) = info
                    .fields
                    .iter()
                    .map(|f| f.name.clone())
                    .filter(|f| edit_distance(f, &name.name) <= 2)
                    .min_by_key(|f| edit_distance(f, &name.name))
                {
                    d = d.with_help(format!("a similar field exists: `{}`", s));
                }
                self.push(d);
                None
            }
            Ty::Infer(_) if self.class_of(t) == Some(Class::Any) => {
                self.err("E0404", name.span, "the type of this value must be known to access a field");
                None
            }
            other => {
                let msg = format!("the type `{}` has no field `{}`", self.show(other), name.name);
                self.err("E0403", name.span, msg);
                None
            }
        }
    }

    /// `t.0`: a tuple element or a tuple struct field.
    fn tuple_field(&mut self, t: Ty, index: u32, span: Span) -> Option<Ty> {
        let (elems, what) = match self.resolve(t) {
            Ty::Error => return None,
            Ty::Tuple(id) => (self.g.tuples[id as usize].clone(), self.show(t)),
            Ty::Struct(sid)
                if matches!(self.g.structs[sid as usize].decl.kind, ast::StructKind::Tuple(_)) =>
            {
                let info = &self.g.structs[sid as usize];
                (info.fields.iter().map(|f| f.ty).collect(), info.decl.name.name.clone())
            }
            other => {
                let msg = format!("the type `{}` has no field `{}`", self.show(other), index);
                self.err("E0403", span, msg);
                return None;
            }
        };
        match elems.get(index as usize) {
            Some(&ty) => Some(ty),
            None => {
                let s = if elems.len() == 1 { "" } else { "s" };
                let msg = format!("`{}` has {} field{}; there is no field `{}`", what, elems.len(), s, index);
                self.err("E0403", span, msg);
                None
            }
        }
    }

    /// `Name { field: value, shorthand, ..base }` ([items.struct]).
    fn struct_lit(
        &mut self,
        path: &[ast::Ident],
        fields: &[ast::FieldInit],
        base: Option<&ast::Expr>,
        span: Span,
    ) -> ir::Expr {
        let loc = self.loc(span);
        let sid = match path {
            [id] if id.name == "Self" && matches!(self.self_ty, Some(Ty::Struct(_))) => {
                let Some(Ty::Struct(s)) = self.self_ty else { unreachable!() };
                Some(s)
            }
            [id] => match self.g.items.get(&id.name) {
                Some(Item::Struct(s)) => Some(*s),
                _ => None,
            },
            _ => None,
        };
        let Some(sid) = sid else {
            let names: Vec<&str> = path.iter().map(|i| i.name.as_str()).collect();
            let pspan = path[0].span.to(path.last().unwrap().span);
            self.err("E0305", pspan, format!("unknown struct `{}`", names.join(".")));
            for f in fields {
                if let Some(v) = &f.value {
                    self.expr(v);
                }
            }
            return error_expr(loc);
        };
        let (tname, is_named) = {
            let info = &self.g.structs[sid as usize];
            (info.decl.name.name.clone(), !matches!(info.decl.kind, ast::StructKind::Tuple(_)))
        };
        if !is_named {
            self.push(
                Diagnostic::error("E0403", path[0].span, format!("`{}` is a tuple struct", tname))
                    .with_help(format!("construct it by calling it: `{}(...)`", tname)),
            );
            return error_expr(loc);
        }
        let decl_fields: Vec<(String, Ty)> =
            self.g.structs[sid as usize].fields.iter().map(|f| (f.name.clone(), f.ty)).collect();
        let mut out: Vec<(u32, ir::Expr)> = Vec::new();
        let mut ok = true;
        for f in fields {
            let value = match &f.value {
                Some(v) => self.expr(v),
                None => {
                    let floc = self.loc(f.name.span);
                    self.name(&f.name, floc)
                }
            };
            let Some(i) = decl_fields.iter().position(|(n, _)| *n == f.name.name) else {
                self.err("E0403", f.name.span, format!("`{}` has no field `{}`", tname, f.name.name));
                ok = false;
                continue;
            };
            if out.iter().any(|(j, _)| *j == i as u32) {
                self.err(
                    "E0412",
                    f.name.span,
                    format!("the field `{}` is given more than once", f.name.name),
                );
                ok = false;
                continue;
            }
            let vspan = f.value.as_ref().map(|v| v.span).unwrap_or(f.name.span);
            if !self.coerce(value.ty, decl_fields[i].1, vspan, "expected") {
                ok = false;
            }
            out.push((i as u32, value));
        }
        let mut stmts = Vec::new();
        let base_expr = base.map(|b| {
            let v = self.expr(b);
            self.coerce(v.ty, Ty::Struct(sid), b.span, "the base of the struct literal must be");
            v
        });
        let base_src = match base_expr {
            Some(b) if ir::place_of(&b).is_some() => Some(b),
            Some(b) => {
                // A temporary base: evaluate the explicit fields first
                // (source order), then the base, into hidden locals.
                let mut named = Vec::new();
                for (i, v) in out.drain(..) {
                    let (vty, vloc) = (v.ty, v.loc);
                    let tmp = self.declare("(field)", vloc.span, vty, LocalKind::Const);
                    stmts.push(ir::Stmt::Let(tmp, Some(v)));
                    named.push((i, ir::Expr { kind: ir::ExprKind::Local(tmp), ty: vty, loc: vloc }));
                }
                out = named;
                let (bty, bloc) = (b.ty, b.loc);
                let tmp = self.declare("(base)", bloc.span, bty, LocalKind::Const);
                stmts.push(ir::Stmt::Let(tmp, Some(b)));
                Some(ir::Expr { kind: ir::ExprKind::Local(tmp), ty: bty, loc: bloc })
            }
            None => None,
        };
        let mut missing = Vec::new();
        for (i, (fname, fty)) in decl_fields.iter().enumerate() {
            if out.iter().any(|(j, _)| *j == i as u32) {
                continue;
            }
            if let Some(b) = &base_src {
                let field = ir::Expr {
                    kind: ir::ExprKind::Field(Box::new(clone_place_expr(b)), i as u32),
                    ty: *fty,
                    loc: b.loc,
                };
                out.push((i as u32, field));
            } else if let Some((t, v)) = self.g.field_default(sid, i) {
                let d = self.value_expr(t, v, loc);
                out.push((i as u32, d));
            } else if self.g.structs[sid as usize].fields[i].default.is_none() {
                missing.push(format!("`{}`", fname));
            } else {
                ok = false; // erroneous default, already reported
            }
        }
        if !missing.is_empty() {
            let s = if missing.len() == 1 { "" } else { "s" };
            let pspan = path[0].span;
            self.push(
                Diagnostic::error(
                    "E0511",
                    pspan,
                    format!("missing field{} {} in the struct literal of `{}`", s, missing.join(", "), tname),
                )
                .with_help("give every field a value, or use `..base` to take the rest from another value"),
            );
            ok = false;
        }
        if !ok {
            return error_expr(loc);
        }
        let ty = Ty::Struct(sid);
        let lit = ir::Expr { kind: ir::ExprKind::Struct(sid, out), ty, loc };
        if stmts.is_empty() {
            lit
        } else {
            ir::Expr {
                kind: ir::ExprKind::Block(ir::Block { stmts, tail: Some(Box::new(lit)), ty }),
                ty,
                loc,
            }
        }
    }

    fn enter_loop(&mut self, label: &Option<ast::Ident>, is_loop: bool) -> LoopId {
        let id = self.n_loops;
        self.n_loops += 1;
        if let Some(l) = label {
            if self.loops.iter().any(|c| c.label.as_deref() == Some(l.name.as_str())) {
                self.err(
                    "E0301",
                    l.span,
                    format!("the label `{}` is already used by an enclosing loop", l.name),
                );
            }
        }
        let break_ty = if is_loop { self.fresh(Class::Any) } else { Ty::Unit };
        self.loops.push(LoopCtx {
            label: label.as_ref().map(|l| l.name.clone()),
            id,
            is_loop,
            break_ty,
            has_break: false,
        });
        id
    }

    /// Loop bodies have type `()`; their value is discarded each iteration.
    fn loop_body(&mut self, body: &ast::Block) -> ir::Block {
        let b = self.block(body);
        let t = self.resolve(b.ty);
        if !matches!(t, Ty::Unit | Ty::Never | Ty::Error) && !self.unify(b.ty, Ty::Unit) {
            let span = b.tail.as_ref().map(|t| t.loc.span).unwrap_or(body.span);
            let msg = format!("a loop body must have type `()`, but this one has type `{}`", self.show(b.ty));
            self.push(
                Diagnostic::error("E0401", span, msg)
                    .with_help("end the last expression with `;`, or use `break value` in a `loop`"),
            );
        }
        b
    }

    fn jump_target(&mut self, label: Option<&ast::Ident>, span: Span, kw: &str) -> Option<usize> {
        if self.loops.is_empty() {
            self.err("E0442", span, format!("`{}` outside of a loop", kw));
            return None;
        }
        let Some(l) = label else { return Some(self.loops.len() - 1) };
        if self.lookup(&l.name).is_some() {
            self.push(
                Diagnostic::error(
                    "E0311",
                    l.span,
                    format!("`{}` names both a loop label and a variable in scope", l.name),
                )
                .with_help("rename the label or the variable"),
            );
            return None;
        }
        // The parser only treats `name` as a label if an enclosing loop has
        // that label, so this search succeeds.
        self.loops.iter().rposition(|c| c.label.as_deref() == Some(l.name.as_str()))
    }

    fn condition(&mut self, cond: &ast::Expr) -> ir::Expr {
        let c = self.expr(cond);
        let ct = self.resolve(c.ty);
        if !matches!(ct, Ty::Never | Ty::Error) && !self.unify(c.ty, Ty::Bool) {
            let msg = format!("the condition must be `bool`, found `{}`", self.show(c.ty));
            self.push(
                Diagnostic::error("E0440", cond.span, msg)
                    .with_help("compare explicitly, for example `x != 0`"),
            );
        }
        c
    }

    fn for_loop(
        &mut self,
        label: &Option<ast::Ident>,
        var: Option<&ast::Ident>,
        iter: &ast::Expr,
        body: &ast::Block,
        loc: Loc,
    ) -> ir::Expr {
        let A::Range { start, end, inclusive } = &iter.kind else {
            self.err(
                "E0200",
                iter.span,
                "`for` over this kind of value is not yet supported by stage0 (only `a..b` and `a..=b`)",
            );
            return error_expr(loc);
        };
        let s = self.expr(start);
        let e = self.expr(end);
        if !self.unify(s.ty, e.ty) {
            let msg = format!(
                "the range bounds have different types: `{}` and `{}`",
                self.show(s.ty),
                self.show(e.ty)
            );
            self.err("E0401", iter.span, msg);
        } else if !self.require(s.ty, Class::Int) {
            let msg = format!("`for` ranges must have integer bounds, found `{}`", self.show(s.ty));
            self.err("E0401", iter.span, msg);
        }
        let ty = s.ty;
        let id = self.enter_loop(label, false);
        self.scopes.push(Vec::new());
        let (name, decl) = match var {
            Some(v) => (v.name.as_str(), v.span),
            None => ("_", iter.span),
        };
        let var_id = self.declare(name, decl, ty, LocalKind::Const);
        if var.is_none() {
            // `_` is not a name that can be referred to.
            self.scopes.last_mut().unwrap().pop();
        }
        let body = self.loop_body(body);
        self.scopes.pop();
        self.loops.pop();
        ir::Expr {
            kind: ir::ExprKind::For {
                id,
                var: var_id,
                start: Box::new(s),
                end: Box::new(e),
                inclusive: *inclusive,
                body,
            },
            ty: Ty::Unit,
            loc,
        }
    }

    fn int_literal(&mut self, digits: &str, suffix: Option<&str>, negative: bool, span: Span) -> ir::Expr {
        let loc = self.loc(span);
        let ty = match suffix {
            Some(s) => match IntTy::from_name(s) {
                Some(t) => Ty::Int(t),
                None => {
                    self.err("E0200", span, "128-bit integers are not yet supported by stage0");
                    return error_expr(loc);
                }
            },
            None => self.fresh(Class::Int),
        };
        let Some(v) = parse_int(digits).filter(|&v| v <= u64::MAX as u128 + 1) else {
            self.err("E0105", span, "integer literal is too large for any integer type");
            return error_expr(loc);
        };
        let value = if negative { -(v as i128) } else { v as i128 };
        ir::Expr { kind: ir::ExprKind::Int(value), ty, loc }
    }

    fn float_literal(&mut self, text: &str, suffix: Option<&str>, span: Span) -> ir::Expr {
        let loc = self.loc(span);
        match suffix {
            Some(s) => {
                let t = if s == "f32" { FloatTy::F32 } else { FloatTy::F64 };
                match parse_float(text, t) {
                    Some(v) => ir::Expr { kind: ir::ExprKind::Float(v), ty: Ty::Float(t), loc },
                    None => {
                        self.err("E0105", span, format!("the literal does not fit in `{}`", t.name()));
                        error_expr(loc)
                    }
                }
            }
            None => {
                let ty = self.fresh(Class::Float);
                ir::Expr { kind: ir::ExprKind::FloatLit(text.to_string()), ty, loc }
            }
        }
    }

    fn unary(&mut self, op: UnOp, operand: &ast::Expr, span: Span) -> ir::Expr {
        // `-` directly applied to an integer literal is part of the literal,
        // so `-128i8` is in range ([lex.literal.int]).
        if op == UnOp::Neg {
            if let A::Int { digits, suffix } = &operand.kind {
                return self.int_literal(digits, suffix.as_deref(), true, span);
            }
        }
        let loc = self.loc(span);
        let v = self.expr(operand);
        let ok = match op {
            UnOp::Not => {
                let r = self.resolve(v.ty);
                matches!(r, Ty::Never | Ty::Error) || self.unify(v.ty, Ty::Bool)
            }
            UnOp::Neg => self.require(v.ty, Class::Num),
            UnOp::BitNot => self.require(v.ty, Class::Int),
        };
        if !ok {
            let sym = match op {
                UnOp::Neg => "-",
                UnOp::Not => "!",
                UnOp::BitNot => "~",
            };
            let mut d = Diagnostic::error(
                "E0405",
                span,
                format!("the operator `{}` is not defined for `{}`", sym, self.show(v.ty)),
            );
            let t = self.resolve(v.ty);
            if op == UnOp::Not && (matches!(t, Ty::Int(_)) || self.class_of(v.ty) == Some(Class::Int)) {
                d = d.with_help("use `~` for bitwise NOT of an integer");
            } else if op == UnOp::BitNot && t == Ty::Bool {
                d = d.with_help("use `!` for logical NOT");
            }
            self.push(d);
            return error_expr(loc);
        }
        let ty = v.ty;
        ir::Expr { kind: ir::ExprKind::Unary(op, Box::new(v)), ty, loc }
    }

    /// Type rules of binary operators ([expr.op], [types.int],
    /// [types.float]). Returns the result type.
    fn binary_types(&mut self, op: BinOp, l: Ty, r: Ty, op_span: Span) -> Ty {
        let (rl, rr) = (self.resolve(l), self.resolve(r));
        let never = |t: Ty| t == Ty::Never;
        let not_defined = |me: &mut Self, t: Ty| {
            let mut d = Diagnostic::error(
                "E0405",
                op_span,
                format!("the operator `{}` is not defined for `{}`", op.symbol(), me.show(t)),
            );
            let rt = me.resolve(t);
            if rt == Ty::Bool && matches!(op, BinOp::BitAnd | BinOp::BitOr) {
                d = d.with_help(format!("use `{}{}` for logical operators", op.symbol(), op.symbol()));
            }
            me.push(d);
            Ty::Error
        };
        match op {
            BinOp::And | BinOp::Or => {
                for t in [l, r] {
                    if !never(self.resolve(t)) && !self.unify(t, Ty::Bool) {
                        let msg =
                            format!("`{}` needs `bool` operands, found `{}`", op.symbol(), self.show(t));
                        self.err("E0401", op_span, msg);
                        return Ty::Error;
                    }
                }
                Ty::Bool
            }
            BinOp::Shl | BinOp::Shr => {
                if !self.require(l, Class::Int) {
                    return not_defined(self, l);
                }
                if !self.require(r, Class::Int) {
                    return not_defined(self, r);
                }
                if never(rl) || never(rr) {
                    Ty::Never
                } else {
                    l
                }
            }
            _ => {
                // Both operands have the same type (no implicit promotion).
                let joined = if never(rl) {
                    r
                } else if never(rr) || self.unify(l, r) {
                    l
                } else {
                    let msg = format!(
                        "mismatched types: `{}` operands are `{}` and `{}`",
                        op.symbol(),
                        self.show(l),
                        self.show(r)
                    );
                    self.push(Diagnostic::error("E0401", op_span, msg).with_help(
                        "convert one operand with `as` (lossless) or `as!` (wrapping or rounding)",
                    ));
                    return Ty::Error;
                };
                let t = self.resolve(joined);
                let defined = match op {
                    BinOp::Add | BinOp::Sub | BinOp::Mul | BinOp::Div | BinOp::Rem => {
                        self.require(joined, Class::Num)
                    }
                    BinOp::BitAnd | BinOp::BitOr | BinOp::BitXor => self.require(joined, Class::Int),
                    _ => matches!(
                        t,
                        Ty::Int(_) | Ty::Float(_) | Ty::Bool | Ty::Str | Ty::Infer(_) | Ty::Never | Ty::Error
                    ),
                };
                if !defined {
                    return not_defined(self, joined);
                }
                if op.is_comparison() {
                    Ty::Bool
                } else if never(rl) && never(rr) {
                    Ty::Never
                } else {
                    joined
                }
            }
        }
    }

    fn cast(&mut self, kind: CastKind, inner: &ast::Expr, target: &ast::TypeExpr, span: Span) -> ir::Expr {
        let loc = self.loc(span);
        let mut v = self.expr(inner);
        let target_ty = self.g.resolve_type(target, self.self_ty);
        if kind == CastKind::Checked {
            self.err("E0200", span, "`as?` is not yet supported by stage0 (it needs optional types)");
            return error_expr(loc);
        }
        let wrapping = kind == CastKind::Wrapping;
        // Unsuffixed literals take the target type directly when that loses
        // nothing ([types.conv]).
        match (self.class_of(v.ty), target_ty) {
            (Some(Class::Int), Ty::Int(_)) | (Some(Class::Float), Ty::Float(_)) if !wrapping => {
                self.unify(v.ty, target_ty);
                return ir::Expr { kind: v.kind, ty: target_ty, loc: v.loc };
            }
            (Some(Class::Int), Ty::Float(f)) => {
                if let ir::ExprKind::Int(i) = v.kind {
                    let limit = 1i128 << f.mantissa_digits();
                    if -limit <= i && i <= limit {
                        self.unify(v.ty, Ty::Int(IntTy::I64));
                        return ir::Expr { kind: ir::ExprKind::Float(i as f64), ty: target_ty, loc };
                    }
                }
                self.unify(v.ty, Ty::Int(IntTy::I64));
            }
            (Some(Class::Float), _) => {
                self.unify(v.ty, Ty::Float(FloatTy::F64));
            }
            (Some(_), _) => {
                self.unify(v.ty, Ty::Int(IntTy::I64));
            }
            _ => {}
        }
        let src = self.resolve(v.ty);
        let lossless = match (src, target_ty) {
            (Ty::Error, _) | (_, Ty::Error) => return error_expr(loc),
            (Ty::Never, _) => return v,
            (s, t) if s == t => {
                v.ty = target_ty;
                return v;
            }
            (Ty::Int(s), Ty::Int(t)) => s.converts_losslessly_to(t),
            (Ty::Bool, Ty::Int(_)) => true,
            (Ty::Int(s), Ty::Float(f)) => s.converts_losslessly_to_float(f),
            (Ty::Float(FloatTy::F32), Ty::Float(FloatTy::F64)) => true,
            (Ty::Float(_), Ty::Float(_)) | (Ty::Float(_), Ty::Int(_)) => false,
            _ => {
                let msg =
                    format!("cannot convert `{}` to `{}` with `as`", self.show(v.ty), self.show(target_ty));
                self.err("E0401", span, msg);
                return error_expr(loc);
            }
        };
        let conv = if wrapping {
            Conversion::Wrapping
        } else if lossless {
            Conversion::Lossless
        } else {
            let help = match (src, target_ty) {
                (Ty::Float(_), Ty::Int(_)) => {
                    "use `as!` to truncate toward zero (saturating at the limits, NaN to 0)"
                }
                (_, Ty::Float(_)) => "use `as!` to round to the nearest representable value",
                _ => "use `as!` to truncate or wrap; `as?` (checked) comes with optional types",
            };
            self.push(
                Diagnostic::error(
                    "E0420",
                    span,
                    format!(
                        "`{}` cannot be converted to `{}` without possible loss",
                        self.show(v.ty),
                        target_ty.name()
                    ),
                )
                .with_help(help),
            );
            return error_expr(loc);
        };
        ir::Expr { kind: ir::ExprKind::Convert(conv, Box::new(v)), ty: target_ty, loc }
    }

    fn if_expr(
        &mut self,
        cond: &ast::Expr,
        then: &ast::Block,
        else_: Option<&ast::Expr>,
        span: Span,
    ) -> ir::Expr {
        let loc = self.loc(span);
        let c = self.condition(cond);
        let then_b = self.block(then);
        let Some(else_e) = else_ else {
            let tt = self.resolve(then_b.ty);
            if !matches!(tt, Ty::Unit | Ty::Never | Ty::Error) && !self.unify(then_b.ty, Ty::Unit) {
                let msg = format!(
                    "`if` without `else` must have type `()`, but its block has type `{}`",
                    self.show(then_b.ty)
                );
                self.push(
                    Diagnostic::error("E0401", then.span, msg)
                        .with_help("add an `else` branch, or end the block's last expression with `;`"),
                );
            }
            return ir::Expr { kind: ir::ExprKind::If(Box::new(c), then_b, None), ty: Ty::Unit, loc };
        };
        let else_b = match &else_e.kind {
            A::Block(b) => self.block(b),
            _ => {
                let e = self.expr(else_e);
                let ty = e.ty;
                ir::Block { stmts: Vec::new(), tail: Some(Box::new(e)), ty }
            }
        };
        let (tt, et) = (self.resolve(then_b.ty), self.resolve(else_b.ty));
        let ty = if tt == Ty::Never {
            else_b.ty
        } else if et == Ty::Never || self.unify(then_b.ty, else_b.ty) {
            then_b.ty
        } else {
            let msg = format!(
                "`if` and `else` have different types: `{}` and `{}`",
                self.show(then_b.ty),
                self.show(else_b.ty)
            );
            self.err("E0401", else_e.span, msg);
            Ty::Error
        };
        ir::Expr { kind: ir::ExprKind::If(Box::new(c), then_b, Some(else_b)), ty, loc }
    }

    fn call(&mut self, callee: &ast::Expr, args: &[ast::Arg], span: Span) -> ir::Expr {
        let loc = self.loc(span);
        if self.const_ctx {
            if let A::Name(id) = &callee.kind {
                if let Some(Item::Struct(sid)) = self.g.items.get(&id.name).copied() {
                    return self.tuple_struct(sid, args, span);
                }
            }
            self.err(
                "E1004",
                span,
                "not a constant expression: function calls need `comptime` (not in the core profile)",
            );
            return error_expr(loc);
        }
        let path = path_of(callee);
        let path_refs: Option<Vec<&str>> = path.as_ref().map(|p| p.iter().map(|s| s.as_str()).collect());
        if let A::Field { base, name } = &callee.kind {
            if !matches!(path_refs.as_deref(), Some(["std", ..])) {
                return self.method_call(base, name, args, span);
            }
        }
        let item = match path_refs.as_deref() {
            Some([name]) if self.lookup(name).is_none() => self.g.items.get(*name).copied(),
            _ => None,
        };
        match item {
            Some(Item::Fn(i)) => return self.user_call(i, None, args, span),
            Some(Item::Struct(sid)) => return self.tuple_struct(sid, args, span),
            _ => {}
        }
        if let (Some(["Self"]), Some(Ty::Struct(sid))) = (path_refs.as_deref(), self.self_ty) {
            return self.tuple_struct(sid, args, span);
        }
        // Built-ins: plain positional arguments.
        for a in args {
            if let Some(l) = &a.label {
                self.err("E0430", l.span, format!("argument label `{}` does not match a parameter", l.name));
                return error_expr(loc);
            }
            if a.mode != ParamMode::Borrow {
                self.err("E0504", a.value.span, "unexpected `mut` marker on an argument");
                return error_expr(loc);
            }
        }
        match path_refs.as_deref() {
            Some([name]) if self.lookup(name).is_some() => {
                self.err("E0200", callee.span, "calling a local value is not yet supported by stage0");
                error_expr(loc)
            }
            Some([name]) if matches!(item, Some(Item::Const(_) | Item::Static(_))) => {
                self.err("E0401", callee.span, format!("`{}` is a value, not a function", name));
                error_expr(loc)
            }
            Some([name]) if Builtin::from_name(name).is_some() => {
                let b = Builtin::from_name(name).unwrap();
                if args.len() != 1 {
                    self.err(
                        "E0402",
                        span,
                        format!("`{}` takes 1 argument but {} were given", name, args.len()),
                    );
                    return error_expr(loc);
                }
                match self.format_parts(&args[0].value) {
                    Some(parts) => ir::Expr { kind: ir::ExprKind::Print(b, parts), ty: Ty::Unit, loc },
                    None => error_expr(loc),
                }
            }
            Some(["std", "process", "exit"]) => {
                if args.len() != 1 {
                    self.err(
                        "E0402",
                        span,
                        format!("`std.process.exit` takes 1 argument but {} were given", args.len()),
                    );
                    return error_expr(loc);
                }
                let code = self.expr(&args[0].value);
                self.coerce(code.ty, Ty::Int(IntTy::I32), args[0].value.span, "expected");
                ir::Expr { kind: ir::ExprKind::Exit(Box::new(code)), ty: Ty::Never, loc }
            }
            Some(["std", ..]) => {
                self.err(
                    "E0200",
                    callee.span,
                    "this standard library function is not yet supported by stage0",
                );
                error_expr(loc)
            }
            Some([name]) => {
                let id = ast::Ident { name: name.to_string(), span: callee.span };
                self.unknown_name(&id);
                error_expr(loc)
            }
            _ => {
                self.err(
                    "E0200",
                    callee.span,
                    "calling this kind of expression is not yet supported by stage0",
                );
                error_expr(loc)
            }
        }
    }

    /// `Meters(3.0)`: construction of a tuple struct ([expr.construct]).
    fn tuple_struct(&mut self, sid: u32, args: &[ast::Arg], span: Span) -> ir::Expr {
        let loc = self.loc(span);
        let info = &self.g.structs[sid as usize];
        let name = info.decl.name.name.clone();
        if !matches!(info.decl.kind, ast::StructKind::Tuple(_)) {
            let help = match info.decl.kind {
                ast::StructKind::Unit => {
                    format!("`{}` is a unit struct; write `{}` without parentheses", name, name)
                }
                _ => format!("construct it with braces: `{} {{ ... }}`", name),
            };
            self.push(
                Diagnostic::error("E0401", span, format!("`{}` is a struct type, not a function", name))
                    .with_help(help),
            );
            for a in args {
                self.expr(&a.value);
            }
            return error_expr(loc);
        }
        let tys: Vec<Ty> = info.fields.iter().map(|f| f.ty).collect();
        if args.len() != tys.len() {
            for a in args {
                self.expr(&a.value);
            }
            let s = if tys.len() == 1 { "" } else { "s" };
            self.err(
                "E0402",
                span,
                format!(
                    "`{}` has {} field{} but {} {} given",
                    name,
                    tys.len(),
                    s,
                    args.len(),
                    if args.len() == 1 { "was" } else { "were" }
                ),
            );
            return error_expr(loc);
        }
        let mut fields = Vec::new();
        let mut ok = true;
        for (i, (a, t)) in args.iter().zip(tys).enumerate() {
            if let Some(l) = &a.label {
                self.err("E0430", l.span, "the fields of a tuple struct have no names; remove the label");
                ok = false;
            }
            if a.mode == ParamMode::Mut {
                self.err(
                    "E0504",
                    a.value.span,
                    "unexpected `mut` marker: constructors take their fields by value",
                );
                ok = false;
            }
            let v = self.expr(&a.value);
            ok &= self.coerce(v.ty, t, a.value.span, "expected");
            fields.push((i as u32, v));
        }
        if !ok {
            return error_expr(loc);
        }
        ir::Expr { kind: ir::ExprKind::Struct(sid, fields), ty: Ty::Struct(sid), loc }
    }

    /// Whether `e` is a place expression rooted at a local or a static.
    fn is_place_expr(&self, e: &ast::Expr) -> bool {
        match &e.kind {
            A::Paren(x) => self.is_place_expr(x),
            A::Name(id) => {
                self.lookup(&id.name).is_some() || matches!(self.g.items.get(&id.name), Some(Item::Static(_)))
            }
            A::Field { base, .. } | A::TupleField { base, .. } => self.is_place_expr(base),
            _ => false,
        }
    }

    /// `x.m(args)` and `Type.f(args)` ([expr.method]).
    fn method_call(
        &mut self,
        base: &ast::Expr,
        name: &ast::Ident,
        args: &[ast::Arg],
        span: Span,
    ) -> ir::Expr {
        let loc = self.loc(span);
        // `Point.new(...)`: an associated function (or a method called with
        // an explicit `self` argument).
        if let Some(sid) = self.type_name(base) {
            let Some(&idx) = self.g.structs[sid as usize].methods.get(&name.name) else {
                let tname = self.g.structs[sid as usize].decl.name.name.clone();
                self.err(
                    "E0403",
                    name.span,
                    format!("`{}` has no associated function `{}`", tname, name.name),
                );
                for a in args {
                    self.expr(&a.value);
                }
                return error_expr(loc);
            };
            return self.user_call(idx, None, args, span);
        }
        let recv = if self.is_place_expr(base) {
            match self.place(base) {
                Some((p, t)) => Recv::Place(p, t),
                None => {
                    for a in args {
                        self.expr(&a.value);
                    }
                    return error_expr(loc);
                }
            }
        } else {
            Recv::Value(self.expr(base))
        };
        let rt = match &recv {
            Recv::Place(_, t) => *t,
            Recv::Value(v) => v.ty,
        };
        if matches!(self.resolve(rt), Ty::Float(_)) || self.class_of(rt) == Some(Class::Float) {
            let v = match recv {
                Recv::Place(p, _) => {
                    let rloc = self.loc(base.span);
                    self.place_expr(&p, rloc)
                }
                Recv::Value(v) => v,
            };
            return self.float_call(v, name, args, span);
        }
        let method = match self.resolve(rt) {
            Ty::Error => None,
            Ty::Struct(sid) => {
                let info = &self.g.structs[sid as usize];
                let tname = info.decl.name.name.clone();
                match info.methods.get(&name.name) {
                    Some(&idx) if self.g.sigs[idx].has_self => Some(idx),
                    Some(_) => {
                        self.push(
                            Diagnostic::error(
                                "E0403",
                                name.span,
                                format!(
                                    "`{}` is an associated function of `{}`, not a method",
                                    name.name, tname
                                ),
                            )
                            .with_help(format!("call it as `{}.{}(...)`", tname, name.name)),
                        );
                        None
                    }
                    None => {
                        let mut d = Diagnostic::error(
                            "E0403",
                            name.span,
                            format!("`{}` has no method `{}`", tname, name.name),
                        );
                        if info.fields.iter().any(|f| f.name == name.name) {
                            d = d.with_help(format!(
                                "`{}` is a field; read it without parentheses",
                                name.name
                            ));
                        }
                        self.push(d);
                        None
                    }
                }
            }
            other => {
                let msg = format!("the type `{}` has no method `{}`", self.show(other), name.name);
                self.err("E0403", name.span, msg);
                None
            }
        };
        let Some(idx) = method else {
            for a in args {
                self.expr(&a.value);
            }
            return error_expr(loc);
        };
        // A `mut self` receiver must be a mutable place.
        let recv = if self.g.sigs[idx].params[0].mode == ParamMode::Mut {
            match recv {
                Recv::Place(..) => {
                    let verb = format!("call `{}` (which takes `mut self`) on", name.name);
                    match self.mutable_place(base, &verb) {
                        Some((p, t)) => Recv::Place(p, t),
                        None => {
                            for a in args {
                                self.expr(&a.value);
                            }
                            return error_expr(loc);
                        }
                    }
                }
                Recv::Value(_) => {
                    self.push(
                        Diagnostic::error(
                            "E0503",
                            base.span,
                            format!(
                                "`{}` takes `mut self`, but this receiver is a temporary value",
                                name.name
                            ),
                        )
                        .with_help("store the value in a `var` first"),
                    );
                    for a in args {
                        self.expr(&a.value);
                    }
                    return error_expr(loc);
                }
            }
        } else {
            recv
        };
        self.user_call(idx, Some((recv, base.span)), args, span)
    }

    /// `x.sqrt()`, `a.min(b)`, ...: the built-in float methods.
    fn float_call(&mut self, recv: ir::Expr, name: &ast::Ident, args: &[ast::Arg], span: Span) -> ir::Expr {
        let loc = self.loc(span);
        let Some(f) = FloatFn::from_name(&name.name) else {
            let msg = format!("the type `{}` has no method `{}`", self.show(recv.ty), name.name);
            let mut d = Diagnostic::error("E0403", name.span, msg);
            if matches!(name.name.as_str(), "powi" | "powf" | "to_string" | "parse") {
                d = d.with_help(format!("`{}` is not yet supported by stage0", name.name));
            }
            self.push(d);
            for a in args {
                self.expr(&a.value);
            }
            return error_expr(loc);
        };
        if !matches!(self.resolve(recv.ty), Ty::Float(_)) {
            // An unsuffixed literal: the method needs to know its type.
            self.push(
                Diagnostic::error(
                    "E0404",
                    recv.loc.span,
                    "the float type of this value must be known to call a method",
                )
                .with_help("add a suffix such as `2.0f64`, or give the value a type"),
            );
            return error_expr(loc);
        }
        if args.len() != f.arity() {
            for a in args {
                self.expr(&a.value);
            }
            let s = if f.arity() == 1 { "" } else { "s" };
            let n = if args.len() == 1 { "was" } else { "were" };
            self.err(
                "E0402",
                span,
                format!("`{}` takes {} argument{} but {} {} given", name.name, f.arity(), s, args.len(), n),
            );
            return error_expr(loc);
        }
        let mut vals = vec![recv];
        for a in args {
            if let Some(l) = &a.label {
                self.err("E0430", l.span, format!("argument label `{}` does not match a parameter", l.name));
            }
            let v = self.expr(&a.value);
            let rt = vals[0].ty;
            self.coerce(v.ty, rt, a.value.span, "expected");
            vals.push(v);
        }
        let ty = if f.returns_bool() { Ty::Bool } else { vals[0].ty };
        ir::Expr { kind: ir::ExprKind::FloatCall(f, vals), ty, loc }
    }

    /// The IR expression reading a place.
    fn place_expr(&mut self, p: &ir::Place, loc: Loc) -> ir::Expr {
        let (mut e, mut t) = match p.root {
            ir::Root::Local(id) => (ir::ExprKind::Local(id), self.locals[id].ty),
            ir::Root::Static(i) => {
                let t = self.g.eval_static(i).map(|(t, _)| t).unwrap_or(Ty::Error);
                (ir::ExprKind::Static(i), t)
            }
        };
        for &i in &p.path {
            let ft = match self.resolve(t) {
                Ty::Struct(s) => self.g.structs[s as usize].fields[i as usize].ty,
                Ty::Tuple(id) => self.g.tuples[id as usize][i as usize],
                _ => Ty::Error,
            };
            e = ir::ExprKind::Field(Box::new(ir::Expr { kind: e, ty: t, loc }), i);
            t = ft;
        }
        ir::Expr { kind: e, ty: t, loc }
    }

    /// A call to a function or method of this module ([expr.call],
    /// [own.param]). `recv` is the receiver of a method call, which is the
    /// `self` argument.
    fn user_call(
        &mut self,
        idx: usize,
        recv: Option<(Recv, Span)>,
        args: &[ast::Arg],
        span: Span,
    ) -> ir::Expr {
        let loc = self.loc(span);
        let name = self.g.fns[idx].decl.name.name.clone();
        let params = self.g.sigs[idx].params.clone();
        let ret = self.g.sigs[idx].ret;
        let mut out = Vec::new();
        let two_phase = recv.as_ref().is_some_and(|_| params[0].mode == ParamMode::Mut);
        let explicit = if recv.is_some() { &params[1..] } else { &params[..] };
        if let Some((r, rspan)) = recv {
            let p = &params[0];
            let rloc = self.loc(rspan);
            match (p.mode, r) {
                (ParamMode::Mut, Recv::Place(pl, _)) => out.push(CallArg::Mut(pl, rloc)),
                (ParamMode::Mut, Recv::Value(_)) => unreachable!("checked by method_call"),
                (mode, r) => {
                    let v = match r {
                        Recv::Place(pl, _) => self.place_expr(&pl, rloc),
                        Recv::Value(v) => v,
                    };
                    out.push(if mode == ParamMode::Take { CallArg::Take(v) } else { CallArg::Borrow(v) });
                }
            }
        }
        if args.len() != explicit.len() {
            for a in args {
                self.expr(&a.value);
            }
            let s = if explicit.len() == 1 { "" } else { "s" };
            self.err(
                "E0402",
                span,
                format!(
                    "`{}` takes {} argument{} but {} {} given",
                    name,
                    explicit.len(),
                    s,
                    args.len(),
                    if args.len() == 1 { "was" } else { "were" }
                ),
            );
            return error_expr(loc);
        }
        let mut ok = true;
        for (a, p) in args.iter().zip(explicit) {
            if let Some(l) = &a.label {
                if l.name != p.name {
                    self.push(
                        Diagnostic::error(
                            "E0430",
                            l.span,
                            format!("argument label `{}` does not match the parameter `{}`", l.name, p.name),
                        )
                        .with_help("labels must name the parameters in order"),
                    );
                    ok = false;
                }
            }
            match (p.mode, a.mode) {
                (ParamMode::Mut, ParamMode::Mut) => {
                    let Some((place, lt)) = self.mutable_place(&a.value, "pass as `mut`") else {
                        ok = false;
                        continue;
                    };
                    if !self.unify(lt, p.ty) {
                        let msg = format!(
                            "mismatched types: the parameter `{}` is `mut {}`, but the argument is `{}`",
                            p.name,
                            self.show(p.ty),
                            self.show(lt)
                        );
                        self.err("E0401", a.value.span, msg);
                        ok = false;
                    }
                    out.push(CallArg::Mut(place, self.loc(a.value.span)));
                }
                (ParamMode::Mut, _) => {
                    self.expr(&a.value);
                    self.push(
                        Diagnostic::error(
                            "E0504",
                            a.value.span,
                            format!(
                                "`{}` takes `{}` as `mut`; the argument needs the `mut` marker",
                                name, p.name
                            ),
                        )
                        .with_help("write `mut` before the argument: `f(mut x)`"),
                    );
                    ok = false;
                }
                (_, ParamMode::Mut) => {
                    self.expr(&a.value);
                    self.err(
                        "E0504",
                        a.value.span,
                        format!(
                            "unexpected `mut` marker: the parameter `{}` of `{}` is not `mut`",
                            p.name, name
                        ),
                    );
                    ok = false;
                }
                (mode, _) => {
                    let v = self.expr(&a.value);
                    if !self.coerce(v.ty, p.ty, a.value.span, "expected") {
                        ok = false;
                    }
                    out.push(if mode == ParamMode::Take { CallArg::Take(v) } else { CallArg::Borrow(v) });
                }
            }
        }
        if !ok {
            return error_expr(loc);
        }
        // Exclusivity within one call ([own.excl]): a place passed as `mut`
        // cannot be used by any other argument; disjoint fields are
        // different places.
        for (i, a) in out.iter().enumerate() {
            let CallArg::Mut(place, mloc) = a else { continue };
            let conflict = out.iter().enumerate().any(|(j, b)| {
                j != i
                    && match b {
                        CallArg::Mut(other, _) => other.overlaps(place),
                        // Two-phase borrows: a `mut self` receiver's borrow
                        // begins after the arguments are evaluated, so
                        // values computed from it (`v.push(v.len())`) do
                        // not conflict; a borrowed non-copy place stays
                        // live during the call and does.
                        CallArg::Borrow(v) if i == 0 && two_phase => {
                            ir::place_of(v).is_some_and(|p| p.overlaps(place))
                                && !self.g.is_copy(self.resolve(v.ty))
                        }
                        CallArg::Borrow(v) | CallArg::Take(v) => mentions(v, place),
                    }
            });
            if conflict {
                let n = self.place_name(place);
                self.push(
                    Diagnostic::error(
                        "E0601",
                        mloc.span,
                        format!(
                            "`{}` is passed as `mut` and also used by another argument of the same call",
                            n
                        ),
                    )
                    .with_help(format!("copy the value first: `const copy = {}`", n)),
                );
                return error_expr(loc);
            }
        }
        ir::Expr { kind: ir::ExprKind::Call(idx, out), ty: ret, loc }
    }

    /// `x.field.0` for diagnostics.
    fn place_name(&self, p: &ir::Place) -> String {
        let (mut s, mut t) = match p.root {
            ir::Root::Local(id) => (self.locals[id].name.clone(), self.locals[id].ty),
            ir::Root::Static(i) => (self.g.statics[i].name.name.clone(), Ty::Error),
        };
        for &i in &p.path {
            match self.resolve(t) {
                Ty::Struct(sid) => {
                    let f = &self.g.structs[sid as usize].fields[i as usize];
                    s = format!("{}.{}", s, f.name);
                    t = f.ty;
                }
                Ty::Tuple(id) => {
                    s = format!("{}.{}", s, i);
                    t = self.g.tuples[id as usize][i as usize];
                }
                _ => s = format!("{}.{}", s, i),
            }
        }
        s
    }

    /// The argument of a print built-in: a `str`, or an interpolated string
    /// whose values are numbers, `bool` or `str` ([lex.literal.interp]).
    fn format_parts(&mut self, arg: &ast::Expr) -> Option<Vec<FmtPart>> {
        if let A::Str(pieces) = &arg.kind {
            let mut parts = Vec::new();
            for p in pieces {
                match p {
                    StrPiece::Text(s) => parts.push(FmtPart::Text(s.clone())),
                    StrPiece::Interp { expr, spec } => {
                        if spec.is_some() {
                            self.err(
                                "E0200",
                                expr.span,
                                "format specifications (`{x:...}`) are not yet supported by stage0",
                            );
                            return None;
                        }
                        let v = self.expr(expr);
                        let t = self.resolve(v.ty);
                        let printable =
                            matches!(
                                t,
                                Ty::Int(_) | Ty::Float(_) | Ty::Bool | Ty::Str | Ty::Never | Ty::Error
                            ) || matches!(self.class_of(v.ty), Some(Class::Int | Class::Float | Class::Num));
                        if !printable {
                            let msg = format!(
                                "`{}` does not implement `Display`, so it cannot be formatted with `{{}}`",
                                self.show(v.ty)
                            );
                            self.push(Diagnostic::error("E0703", expr.span, msg).with_help(
                                "format the fields instead, for example `{p.x}`; implementing `Display` arrives with traits (v0.07)",
                            ));
                            return None;
                        }
                        parts.push(FmtPart::Value(v));
                    }
                }
            }
            return Some(parts);
        }
        let v = self.expr(arg);
        if !self.coerce(v.ty, Ty::Str, arg.span, "expected") {
            return None;
        }
        Some(vec![FmtPart::Value(v)])
    }

    // ------------------------------------------------------------ finishing

    /// Resolves every inference variable in the function (unconstrained
    /// literals default to `i64` / `f64`), checks literal ranges and the
    /// remaining type-dependent rules, and records the locals.
    fn finish(&mut self, f: &mut ir::Function) {
        let mut body =
            std::mem::replace(&mut f.body, ir::Block { stmts: Vec::new(), tail: None, ty: Ty::Unit });
        self.zonk_block(&mut body);
        f.body = body;
        f.loops = self.n_loops;
        let mut locals = Vec::new();
        for i in 0..self.locals.len() {
            let ty = self.final_ty(self.locals[i].ty);
            if let Ty::Infer(_) = ty {
                let name = self.locals[i].name.clone();
                let decl = self.locals[i].decl;
                self.push(
                    Diagnostic::error("E0404", decl, format!("the type of `{}` cannot be inferred", name))
                        .with_help(format!("add a type: `var {}: i64`", name)),
                );
            }
            let l = &self.locals[i];
            locals.push(ir::Local { name: l.name.clone(), ty, kind: l.kind, decl: l.decl });
        }
        f.locals = locals;
    }

    fn final_ty(&mut self, t: Ty) -> Ty {
        let r = self.resolve(t);
        if let Ty::Tuple(id) = r {
            let elems: Vec<Ty> =
                self.g.tuples[id as usize].clone().into_iter().map(|e| self.final_ty(e)).collect();
            return self.g.intern_tuple(elems);
        }
        if let Ty::Infer(v) = r {
            let d = match self.vars[v as usize].class {
                Class::Int | Class::Num => Ty::Int(IntTy::I64),
                Class::Float => Ty::Float(FloatTy::F64),
                Class::Any => return r,
            };
            self.vars[v as usize].binding = Some(d);
            return d;
        }
        r
    }

    fn zonk_block(&mut self, b: &mut ir::Block) {
        for s in &mut b.stmts {
            match s {
                ir::Stmt::Let(_, Some(e)) | ir::Stmt::Assign(_, e) | ir::Stmt::Expr(e) => self.zonk(e),
                ir::Stmt::CompoundAssign(_, _, e, _) => self.zonk(e),
                ir::Stmt::Let(_, None) => {}
            }
        }
        if let Some(t) = &mut b.tail {
            self.zonk(t);
        }
        b.ty = self.final_ty(b.ty);
    }

    fn zonk(&mut self, e: &mut ir::Expr) {
        e.ty = self.final_ty(e.ty);
        match &mut e.kind {
            ir::ExprKind::Int(v) => {
                if let Ty::Int(t) = e.ty {
                    if *v < 0 && !t.signed() {
                        self.push(Diagnostic::error(
                            "E0405",
                            e.loc.span,
                            format!("the operator `-` is not defined for the unsigned type `{}`", t.name()),
                        ));
                    } else if *v < t.min() || *v > t.max() {
                        let msg = format!("the literal `{}` does not fit in `{}`", v, t.name());
                        self.push(Diagnostic::error("E0105", e.loc.span, msg).with_help(format!(
                            "the range of `{}` is {} to {}",
                            t.name(),
                            t.min(),
                            t.max()
                        )));
                    }
                }
            }
            ir::ExprKind::FloatLit(text) => {
                let t = match e.ty {
                    Ty::Float(t) => t,
                    _ => FloatTy::F64,
                };
                match parse_float(text, t) {
                    Some(v) => e.kind = ir::ExprKind::Float(v),
                    None => {
                        let span = e.loc.span;
                        self.err("E0105", span, format!("the literal does not fit in `{}`", t.name()));
                        e.kind = ir::ExprKind::Float(0.0);
                    }
                }
            }
            ir::ExprKind::Unary(op, x) => {
                self.zonk(x);
                if *op == UnOp::Neg {
                    if let Ty::Int(t) = e.ty {
                        if !t.signed() {
                            self.push(Diagnostic::error(
                                "E0405",
                                e.loc.span,
                                format!(
                                    "the operator `-` is not defined for the unsigned type `{}`",
                                    t.name()
                                ),
                            ));
                        }
                    }
                }
            }
            ir::ExprKind::Binary(_, l, r) => {
                self.zonk(l);
                self.zonk(r);
            }
            ir::ExprKind::Convert(_, x) | ir::ExprKind::Exit(x) => self.zonk(x),
            ir::ExprKind::If(c, t, el) => {
                self.zonk(c);
                self.zonk_block(t);
                if let Some(el) = el {
                    self.zonk_block(el);
                }
            }
            ir::ExprKind::Block(b) | ir::ExprKind::Loop(_, b) => self.zonk_block(b),
            ir::ExprKind::While(_, c, b) => {
                self.zonk(c);
                self.zonk_block(b);
            }
            ir::ExprKind::For { start, end, body, .. } => {
                self.zonk(start);
                self.zonk(end);
                self.zonk_block(body);
            }
            ir::ExprKind::Break(_, Some(v)) | ir::ExprKind::Return(Some(v)) => self.zonk(v),
            ir::ExprKind::Call(_, args) => {
                for a in args {
                    if let CallArg::Borrow(v) | CallArg::Take(v) = a {
                        self.zonk(v);
                    }
                }
            }
            ir::ExprKind::Field(b, _) => self.zonk(b),
            ir::ExprKind::Struct(_, fs) => {
                for (_, v) in fs {
                    self.zonk(v);
                }
            }
            ir::ExprKind::Tuple(xs) | ir::ExprKind::FloatCall(_, xs) => {
                for v in xs {
                    self.zonk(v);
                }
            }
            ir::ExprKind::Print(_, parts) => {
                for p in parts {
                    if let FmtPart::Value(v) = p {
                        self.zonk(v);
                    }
                }
            }
            ir::ExprKind::Float(_)
            | ir::ExprKind::Bool(_)
            | ir::ExprKind::Str(_)
            | ir::ExprKind::Unit
            | ir::ExprKind::Local(_)
            | ir::ExprKind::Static(_)
            | ir::ExprKind::Take(_)
            | ir::ExprKind::Break(_, None)
            | ir::ExprKind::Return(None)
            | ir::ExprKind::Continue(_) => {}
        }
    }
}

/// Whether `e` reads, moves or assigns a place overlapping `place`.
fn mentions(e: &ir::Expr, place: &ir::Place) -> bool {
    use ir::ExprKind as K;
    if let Some(p) = ir::place_of(e) {
        return p.overlaps(place);
    }
    let block = |b: &ir::Block| {
        b.stmts.iter().any(|s| match s {
            ir::Stmt::Let(_, Some(e)) | ir::Stmt::Expr(e) => mentions(e, place),
            ir::Stmt::Assign(p, e) | ir::Stmt::CompoundAssign(p, _, e, _) => {
                p.overlaps(place) || mentions(e, place)
            }
            ir::Stmt::Let(_, None) => false,
        }) || b.tail.as_ref().is_some_and(|t| mentions(t, place))
    };
    match &e.kind {
        K::Take(p) => p.overlaps(place),
        K::Unary(_, x) | K::Convert(_, x) | K::Exit(x) | K::Field(x, _) => mentions(x, place),
        K::Binary(_, l, r) => mentions(l, place) || mentions(r, place),
        K::If(c, t, el) => mentions(c, place) || block(t) || el.as_ref().is_some_and(block),
        K::Block(b) | K::Loop(_, b) => block(b),
        K::While(_, c, b) => mentions(c, place) || block(b),
        K::For { start, end, body, .. } => mentions(start, place) || mentions(end, place) || block(body),
        K::Break(_, Some(v)) | K::Return(Some(v)) => mentions(v, place),
        K::Struct(_, fs) => fs.iter().any(|(_, v)| mentions(v, place)),
        K::Tuple(xs) | K::FloatCall(_, xs) => xs.iter().any(|v| mentions(v, place)),
        K::Call(_, args) => args.iter().any(|a| match a {
            CallArg::Borrow(v) | CallArg::Take(v) => mentions(v, place),
            CallArg::Mut(p, _) => p.overlaps(place),
        }),
        K::Print(_, parts) => parts.iter().any(|p| matches!(p, FmtPart::Value(v) if mentions(v, place))),
        _ => false,
    }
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
