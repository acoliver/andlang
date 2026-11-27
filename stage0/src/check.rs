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
    self, Builtin, CallArg, Conversion, FloatTy, FmtPart, IntTy, Loc, LocalId, LocalKind, LoopId, Ty,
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
        diags: Diagnostics::default(),
    };

    for item in &file.items {
        let name = match &item.kind {
            ItemKind::Fn(f) => &f.name,
            ItemKind::Const(c) => &c.name,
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
                g.fns.push(f);
                Item::Fn(g.fns.len() - 1)
            }
            ItemKind::Const(c) => {
                g.consts.push(c);
                g.const_state.push(ConstState::Pending);
                Item::Const(g.consts.len() - 1)
            }
        };
        g.items.insert(name.name.clone(), entry);
    }

    // Signatures first: calls may refer to functions declared later.
    for i in 0..g.fns.len() {
        let f = g.fns[i];
        let mut params: Vec<SigParam> = Vec::new();
        for p in &f.params {
            if params.iter().any(|q| q.name == p.name.name) {
                g.diags.push(Diagnostic::error(
                    "E0301",
                    p.name.span,
                    format!("the parameter `{}` is declared more than once", p.name.name),
                ));
            }
            let ty = resolve_type(&mut g.diags, &p.ty);
            params.push(SigParam { name: p.name.name.clone(), mode: p.mode, ty, span: p.name.span });
        }
        let ret = f.ret.as_ref().map(|t| resolve_type(&mut g.diags, t)).unwrap_or(Ty::Unit);
        g.sigs.push(Sig { params, ret });
    }

    let main = match g.items.get("main") {
        Some(&Item::Fn(i)) => {
            let m = g.fns[i];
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

    let mut fns = Vec::new();
    for i in 0..g.fns.len() {
        let f = g.fns[i];
        let ret = g.sigs[i].ret;
        let params = g.sigs[i].params.clone();
        let mut c = FnChecker::new(&mut g, ret, false);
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
        let mut func = ir::Function {
            name: f.name.name.clone(),
            params: param_ids,
            ret,
            locals: Vec::new(),
            body,
            loops: 0,
        };
        c.finish(&mut func);
        fns.push(func);
    }

    if g.diags.has_errors() {
        return (None, g.diags);
    }
    let program = ir::Program {
        package: package.to_string(),
        module: module.to_string(),
        file_name: file_name.to_string(),
        fns,
        main: main.unwrap(),
    };
    (Some(program), g.diags)
}

#[derive(Clone, Copy)]
enum Item {
    Fn(usize),
    Const(usize),
}

#[derive(Clone)]
struct SigParam {
    name: String,
    mode: ParamMode,
    ty: Ty,
    span: Span,
}

struct Sig {
    params: Vec<SigParam>,
    ret: Ty,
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
    fns: Vec<&'a ast::FnDecl>,
    sigs: Vec<Sig>,
    consts: Vec<&'a ast::ConstDecl>,
    const_state: Vec<ConstState>,
    diags: Diagnostics,
}

fn resolve_type(diags: &mut Diagnostics, t: &ast::TypeExpr) -> Ty {
    match t {
        ast::TypeExpr::Unit(_) => Ty::Unit,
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
                    "i128" | "u128" => {
                        diags.push(Diagnostic::error(
                            "E0200",
                            *span,
                            "128-bit integers are not yet supported by stage0",
                        ));
                        return Ty::Error;
                    }
                    "String" | "char" => {
                        diags.push(Diagnostic::error(
                            "E0200",
                            *span,
                            format!("the type `{}` is not yet supported by stage0", name),
                        ));
                        return Ty::Error;
                    }
                    _ => {}
                }
            }
            let name: Vec<&str> = path.iter().map(|i| i.name.as_str()).collect();
            diags.push(Diagnostic::error("E0305", *span, format!("unknown type `{}`", name.join("."))));
            Ty::Error
        }
    }
}

impl Globals<'_> {
    /// Evaluates constant `i` (once), detecting cycles. Returns its type and
    /// value, or None if it is erroneous (already reported).
    fn eval_const(&mut self, i: usize) -> Option<(Ty, Value)> {
        match &self.const_state[i] {
            ConstState::Done(t, v) => return Some((*t, v.clone())),
            ConstState::Failed => return None,
            ConstState::Running => {
                let name = &self.consts[i].name;
                self.diags.push(Diagnostic::error(
                    "E1003",
                    name.span,
                    format!("the constant `{}` depends on itself", name.name),
                ));
                self.const_state[i] = ConstState::Failed;
                return None;
            }
            ConstState::Pending => {}
        }
        self.const_state[i] = ConstState::Running;
        let decl = self.consts[i];
        let ty = match &decl.ty {
            Some(t) => resolve_type(&mut self.diags, t),
            None => {
                self.diags.push(
                    Diagnostic::error(
                        "E0404",
                        decl.name.span,
                        format!("the constant `{}` needs a type annotation", decl.name.name),
                    )
                    .with_help(format!("write `const {}: i64 = ...`", decl.name.name)),
                );
                Ty::Error
            }
        };
        let errors_before = self.diags.error_count();
        let mut c = FnChecker::new(self, Ty::Unit, true);
        c.scopes.push(Vec::new());
        let mut e = c.expr(&decl.value);
        c.coerce(e.ty, ty, decl.value.span, "expected");
        c.zonk(&mut e);
        let ok = self.diags.error_count() == errors_before && ty != Ty::Error;
        if matches!(self.const_state[i], ConstState::Failed) || !ok {
            self.const_state[i] = ConstState::Failed;
            return None;
        }
        match consteval::eval(&e) {
            Ok(v) => {
                self.const_state[i] = ConstState::Done(ty, v.clone());
                Some((ty, v))
            }
            Err(err) => {
                let d = match err {
                    EvalError::Panic(msg, span) => Diagnostic::error(
                        "E1002",
                        span,
                        format!("evaluating the constant `{}` would panic: {}", decl.name.name, msg),
                    ),
                    EvalError::NotConstant(span) => Diagnostic::error(
                        "E1004",
                        span,
                        "not a constant expression: constants may use literals, other constants, operators and `as`",
                    ),
                };
                self.diags.push(d);
                self.const_state[i] = ConstState::Failed;
                None
            }
        }
    }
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
            t => t.name().into(),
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
                candidates.push(self.locals[id].name.clone());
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
            if let Some(stmt) = self.stmt(s) {
                let ty = match &stmt {
                    ir::Stmt::Let(_, Some(e)) | ir::Stmt::Assign(_, e) | ir::Stmt::Expr(e) => e.ty,
                    ir::Stmt::CompoundAssign(_, _, e, _) => e.ty,
                    ir::Stmt::Let(_, None) => Ty::Unit,
                };
                if self.resolve(ty) == Ty::Never {
                    diverges = true;
                }
                stmts.push(stmt);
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

    fn stmt(&mut self, s: &ast::Stmt) -> Option<ir::Stmt> {
        match s {
            // The value of an expression statement is discarded.
            ast::Stmt::Expr { expr, .. } => Some(ir::Stmt::Expr(self.expr(expr))),
            ast::Stmt::Bind { mutable, name, ty, init, span } => {
                let annotated = ty.as_ref().map(|t| resolve_type(&mut self.g.diags, t));
                let init = init.as_ref().map(|e| {
                    let v = self.expr(e);
                    if let Some(t) = annotated {
                        self.coerce(v.ty, t, e.span, "expected");
                    }
                    v
                });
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
                let kind = if *mutable { LocalKind::Var } else { LocalKind::Const };
                let id = self.declare(&name.name, name.span, local_ty, kind);
                Some(ir::Stmt::Let(id, init))
            }
            ast::Stmt::Assign { place, op, op_span, value } => {
                let value_ir = self.expr(value);
                let ast::ExprKind::Name(id) = &place.kind else {
                    self.err(
                        "E0200",
                        place.span,
                        "assignment to this kind of place is not yet supported by stage0",
                    );
                    return None;
                };
                let local = self.assignable_local(id, place.span, "assign to")?;
                let local_ty = self.locals[local].ty;
                match op {
                    None => {
                        self.coerce(value_ir.ty, local_ty, value.span, "expected");
                        Some(ir::Stmt::Assign(local, value_ir))
                    }
                    Some(op) => {
                        let loc = self.loc(place.span.to(value.span));
                        self.binary_types(*op, local_ty, value_ir.ty, *op_span);
                        Some(ir::Stmt::CompoundAssign(local, *op, value_ir, loc))
                    }
                }
            }
        }
    }

    /// Resolves a place that is assigned or passed as `mut`: a `var` binding
    /// or a `mut` parameter ([stmt.assign]).
    fn assignable_local(&mut self, id: &ast::Ident, span: Span, verb: &str) -> Option<LocalId> {
        let Some(local) = self.lookup(&id.name) else {
            if self.g.items.contains_key(&id.name) {
                self.err("E0503", span, format!("cannot {} `{}`, which is not a variable", verb, id.name));
            } else {
                self.unknown_name(id);
            }
            return None;
        };
        let (msg, help) = match self.locals[local].kind {
            LocalKind::Var | LocalKind::Param(ParamMode::Mut) => return Some(local),
            LocalKind::Const => (
                format!("cannot {} `{}`, which is a `const` binding", verb, id.name),
                format!("declare `{}` with `var` to make it mutable", id.name),
            ),
            LocalKind::Param(ParamMode::Borrow) => (
                format!("cannot {} `{}`, which is a borrowed parameter", verb, id.name),
                format!("declare the parameter as `mut {}` to modify the caller's value", id.name),
            ),
            LocalKind::Param(ParamMode::Take) => (
                format!("cannot {} `{}`: `take` parameters are immutable bindings", verb, id.name),
                format!("rebind it as mutable: `var {} = {}`", id.name, id.name),
            ),
        };
        self.push(Diagnostic::error("E0503", span, msg).with_help(help));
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
            A::Field { .. } => {
                if path_of(e).is_some_and(|p| p.first().is_some_and(|s| s == "std")) {
                    self.err("E0200", e.span, "this standard library item is not yet supported by stage0");
                } else {
                    self.err("E0200", e.span, "field access is not yet supported by stage0");
                }
                error_expr(loc)
            }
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
        match self.g.items.get(&id.name).copied() {
            Some(Item::Const(i)) => match self.g.eval_const(i) {
                Some((ty, v)) => {
                    let kind = match v {
                        Value::Int(i) => ir::ExprKind::Int(i),
                        Value::Float(f) => ir::ExprKind::Float(f),
                        Value::Bool(b) => ir::ExprKind::Bool(b),
                        Value::Str(s) => ir::ExprKind::Str(s),
                        Value::Unit => ir::ExprKind::Unit,
                    };
                    ir::Expr { kind, ty, loc }
                }
                None => error_expr(loc),
            },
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
        let A::Name(id) = &inner.kind else {
            self.err("E0200", inner.span, "`take` of this kind of place is not yet supported by stage0");
            return error_expr(loc);
        };
        let Some(local) = self.lookup(&id.name) else {
            if self.g.items.contains_key(&id.name) {
                self.err(
                    "E0503",
                    inner.span,
                    format!("`take` needs a `var` binding, and `{}` is not a variable", id.name),
                );
            } else {
                self.unknown_name(id);
            }
            return error_expr(loc);
        };
        let (code, msg, help) = match self.locals[local].kind {
            LocalKind::Var => {
                let ty = self.locals[local].ty;
                return ir::Expr { kind: ir::ExprKind::Take(local), ty, loc };
            }
            LocalKind::Const | LocalKind::Param(ParamMode::Take) => (
                "E0503",
                format!("`take` needs a `var` binding, and `{}` is immutable", id.name),
                format!("use `{}` directly to move or copy it; `take` is for `var` bindings", id.name),
            ),
            LocalKind::Param(_) => (
                "E0530",
                format!("cannot move out of `{}`, which is borrowed from the caller", id.name),
                "copy the value instead, or declare the parameter `take`".to_string(),
            ),
        };
        self.push(Diagnostic::error(code, inner.span, msg).with_help(help));
        error_expr(loc)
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
        let target_ty = resolve_type(&mut self.g.diags, target);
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
            self.err(
                "E1004",
                span,
                "not a constant expression: function calls need `comptime` (not in the core profile)",
            );
            return error_expr(loc);
        }
        let path = path_of(callee);
        let path_refs: Option<Vec<&str>> = path.as_ref().map(|p| p.iter().map(|s| s.as_str()).collect());
        let item = match path_refs.as_deref() {
            Some([name]) if self.lookup(name).is_none() => self.g.items.get(*name).copied(),
            _ => None,
        };
        if let Some(Item::Fn(i)) = item {
            return self.user_call(i, args, span);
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
            Some([name]) if matches!(item, Some(Item::Const(_))) => {
                self.err("E0401", callee.span, format!("`{}` is a constant, not a function", name));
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

    /// A call to a function of this module ([expr.call], [own.param]).
    fn user_call(&mut self, idx: usize, args: &[ast::Arg], span: Span) -> ir::Expr {
        let loc = self.loc(span);
        let name = self.g.fns[idx].name.name.clone();
        let params = self.g.sigs[idx].params.clone();
        let ret = self.g.sigs[idx].ret;
        if args.len() != params.len() {
            for a in args {
                self.expr(&a.value);
            }
            let s = if params.len() == 1 { "" } else { "s" };
            self.err(
                "E0402",
                span,
                format!("`{}` takes {} argument{} but {} were given", name, params.len(), s, args.len()),
            );
            return error_expr(loc);
        }
        let mut out = Vec::new();
        let mut ok = true;
        for (a, p) in args.iter().zip(&params) {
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
                    let A::Name(id) = &a.value.kind else {
                        self.err(
                            "E0503",
                            a.value.span,
                            "a `mut` argument must be a `var` binding or a `mut` parameter",
                        );
                        ok = false;
                        continue;
                    };
                    let Some(local) = self.assignable_local(id, a.value.span, "pass as `mut`") else {
                        ok = false;
                        continue;
                    };
                    let lt = self.locals[local].ty;
                    if !self.unify(lt, p.ty) {
                        let msg = format!(
                            "mismatched types: the parameter `{}` is `mut {}`, but `{}` is `{}`",
                            p.name,
                            self.show(p.ty),
                            id.name,
                            self.show(lt)
                        );
                        self.err("E0401", a.value.span, msg);
                        ok = false;
                    }
                    out.push(CallArg::Mut(local, self.loc(a.value.span)));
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
                _ => {
                    let v = self.expr(&a.value);
                    if !self.coerce(v.ty, p.ty, a.value.span, "expected") {
                        ok = false;
                    }
                    out.push(CallArg::Value(v));
                }
            }
        }
        if !ok {
            return error_expr(loc);
        }
        // Exclusivity within one call ([own.excl]): a local passed as `mut`
        // cannot be used by any other argument.
        for (i, a) in out.iter().enumerate() {
            let CallArg::Mut(local, mloc) = a else { continue };
            let conflict = out.iter().enumerate().any(|(j, b)| {
                j != i
                    && match b {
                        CallArg::Mut(other, _) => other == local,
                        CallArg::Value(v) => mentions(v, *local),
                    }
            });
            if conflict {
                let n = self.locals[*local].name.clone();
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
                            let msg = format!("a value of type `{}` cannot be formatted", self.show(v.ty));
                            self.err("E0401", expr.span, msg);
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
                    if let CallArg::Value(v) = a {
                        self.zonk(v);
                    }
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
            | ir::ExprKind::Take(_)
            | ir::ExprKind::Break(_, None)
            | ir::ExprKind::Return(None)
            | ir::ExprKind::Continue(_) => {}
        }
    }
}

/// Whether `e` reads or moves `local` anywhere.
fn mentions(e: &ir::Expr, local: LocalId) -> bool {
    use ir::ExprKind as K;
    let block = |b: &ir::Block| {
        b.stmts.iter().any(|s| match s {
            ir::Stmt::Let(_, Some(e)) | ir::Stmt::Expr(e) => mentions(e, local),
            ir::Stmt::Assign(id, e) | ir::Stmt::CompoundAssign(id, _, e, _) => {
                *id == local || mentions(e, local)
            }
            ir::Stmt::Let(_, None) => false,
        }) || b.tail.as_ref().is_some_and(|t| mentions(t, local))
    };
    match &e.kind {
        K::Local(id) | K::Take(id) => *id == local,
        K::Unary(_, x) | K::Convert(_, x) | K::Exit(x) => mentions(x, local),
        K::Binary(_, l, r) => mentions(l, local) || mentions(r, local),
        K::If(c, t, el) => mentions(c, local) || block(t) || el.as_ref().is_some_and(block),
        K::Block(b) | K::Loop(_, b) => block(b),
        K::While(_, c, b) => mentions(c, local) || block(b),
        K::For { start, end, body, .. } => mentions(start, local) || mentions(end, local) || block(body),
        K::Break(_, Some(v)) | K::Return(Some(v)) => mentions(v, local),
        K::Call(_, args) => args.iter().any(|a| match a {
            CallArg::Value(v) => mentions(v, local),
            CallArg::Mut(id, _) => *id == local,
        }),
        K::Print(_, parts) => parts.iter().any(|p| matches!(p, FmtPart::Value(v) if mentions(v, local))),
        _ => false,
    }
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
