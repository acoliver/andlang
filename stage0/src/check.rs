//! Name resolution, type checking with local inference ([types.infer]),
//! definite-assignment checking ([own.init]) and lowering to `ir`.
//!
//! Inference: unsuffixed integer literals get an inference variable that may
//! only be bound to an integer type; it is resolved by unification with the
//! types it meets anywhere in the function, and defaults to `i64` if nothing
//! constrains it. Ranges of literals are checked after resolution (E0105).

use crate::ast::{self, BinOp, CastKind, ExprKind as A, ItemKind, ParamMode, StrPiece, UnOp};
use crate::diag::{Diagnostic, Diagnostics};
use crate::ir::{self, Builtin, Conversion, FmtPart, IntTy, Loc, LocalId, Ty};
use crate::source::{SourceFile, Span};
use std::collections::HashMap;

pub fn check(
    file: &ast::File,
    src: &SourceFile,
    package: &str,
    module: &str,
    file_name: &str,
) -> (Option<ir::Program>, Diagnostics) {
    let mut diags = Diagnostics::default();
    let mut fn_index: HashMap<String, usize> = HashMap::new();
    let mut decls: Vec<&ast::FnDecl> = Vec::new();
    for item in &file.items {
        let ItemKind::Fn(f) = &item.kind;
        if fn_index.contains_key(&f.name.name) {
            diags.push(Diagnostic::error(
                "E0301",
                f.name.span,
                format!("the name `{}` is defined more than once", f.name.name),
            ));
            continue;
        }
        fn_index.insert(f.name.name.clone(), decls.len());
        decls.push(f);
    }

    let main = match fn_index.get("main") {
        Some(&i) => {
            let m = decls[i];
            if !m.params.is_empty() || m.ret.is_some() {
                diags.push(Diagnostic::error(
                    "E0004",
                    m.sig_span,
                    "`main` must have the signature `fn main()`",
                ));
            }
            Some(i)
        }
        None => {
            diags.push(
                Diagnostic::error("E0001", Span::new(0, 0), "no `main` function")
                    .with_help("add `fn main() { ... }` to the file being run"),
            );
            None
        }
    };

    let mut fns = Vec::new();
    for f in &decls {
        let mut c = FnChecker::new(src, &fn_index, &mut diags);
        let body = match &f.body {
            Some(b) => c.block(b),
            None => {
                c.err("E0203", f.sig_span, "expected a function body");
                ir::Block { stmts: Vec::new(), tail: None, ty: Ty::Unit }
            }
        };
        if !matches!(c.resolve(body.ty), Ty::Unit | Ty::Never | Ty::Error) {
            let span = f.body.as_ref().map(|b| b.span).unwrap_or(f.sig_span);
            c.err(
                "E0401",
                span,
                format!(
                    "mismatched types: function `{}` returns `()`, but its body has type `{}`",
                    f.name.name,
                    c.show(body.ty)
                ),
            );
        }
        let mut func = ir::Function { name: f.name.name.clone(), locals: Vec::new(), body };
        c.finish(&mut func);
        fns.push(func);
    }

    if diags.has_errors() {
        return (None, diags);
    }
    let program = ir::Program {
        package: package.to_string(),
        module: module.to_string(),
        file_name: file_name.to_string(),
        fns,
        main: main.unwrap(),
    };
    (Some(program), diags)
}

struct Var {
    binding: Option<Ty>,
    int_only: bool,
}

struct LocalInfo {
    name: String,
    ty: Ty,
    mutable: bool,
    decl: Span,
}

struct FnChecker<'a> {
    src: &'a SourceFile,
    fns: &'a HashMap<String, usize>,
    diags: &'a mut Diagnostics,
    vars: Vec<Var>,
    locals: Vec<LocalInfo>,
    scopes: Vec<Vec<LocalId>>,
    /// Definite assignment state per local.
    init: Vec<bool>,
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

impl<'a> FnChecker<'a> {
    fn new(src: &'a SourceFile, fns: &'a HashMap<String, usize>, diags: &'a mut Diagnostics) -> Self {
        FnChecker {
            src,
            fns,
            diags,
            vars: Vec::new(),
            locals: Vec::new(),
            scopes: Vec::new(),
            init: Vec::new(),
        }
    }

    fn err(&mut self, code: &'static str, span: Span, msg: impl Into<String>) {
        self.diags.push(Diagnostic::error(code, span, msg));
    }

    fn loc(&self, span: Span) -> Loc {
        let (line, col) = self.src.line_col(span.start);
        Loc { span, line, col }
    }

    // ------------------------------------------------------------ inference

    fn fresh(&mut self, int_only: bool) -> Ty {
        self.vars.push(Var { binding: None, int_only });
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

    fn is_int_var(&self, t: Ty) -> bool {
        matches!(self.resolve(t), Ty::Infer(v) if self.vars[v as usize].int_only)
    }

    fn unify(&mut self, a: Ty, b: Ty) -> bool {
        let (a, b) = (self.resolve(a), self.resolve(b));
        if a == b {
            return true;
        }
        match (a, b) {
            (Ty::Error, _) | (_, Ty::Error) => true,
            (Ty::Infer(v), Ty::Infer(w)) => {
                let int_only = self.vars[v as usize].int_only || self.vars[w as usize].int_only;
                self.vars[w as usize].int_only = int_only;
                self.vars[v as usize].binding = Some(Ty::Infer(w));
                true
            }
            (Ty::Infer(v), t) | (t, Ty::Infer(v)) => {
                if self.vars[v as usize].int_only && !matches!(t, Ty::Int(_)) {
                    return false;
                }
                self.vars[v as usize].binding = Some(t);
                true
            }
            _ => false,
        }
    }

    /// Requires `t` to be an integer type. Returns false if it is not.
    fn require_int(&mut self, t: Ty) -> bool {
        match self.resolve(t) {
            Ty::Int(_) | Ty::Error | Ty::Never => true,
            Ty::Infer(v) => {
                self.vars[v as usize].int_only = true;
                true
            }
            _ => false,
        }
    }

    fn show(&self, t: Ty) -> String {
        match self.resolve(t) {
            Ty::Infer(v) if self.vars[v as usize].int_only => "integer".into(),
            Ty::Infer(_) => "_".into(),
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
        self.err("E0401", span, msg);
        false
    }

    fn type_expr(&mut self, t: &ast::TypeExpr) -> Ty {
        match t {
            ast::TypeExpr::Unit(_) => Ty::Unit,
            ast::TypeExpr::Path(path, span) => {
                if path.len() == 1 {
                    let name = path[0].name.as_str();
                    if let Some(it) = IntTy::from_name(name) {
                        return Ty::Int(it);
                    }
                    match name {
                        "bool" => return Ty::Bool,
                        "str" => return Ty::Str,
                        "Never" => return Ty::Never,
                        "i128" | "u128" => {
                            self.err("E0200", *span, "128-bit integers are not yet supported by stage0");
                            return Ty::Error;
                        }
                        "String" | "char" | "f32" | "f64" => {
                            self.err(
                                "E0200",
                                *span,
                                format!("the type `{}` is not yet supported by stage0", name),
                            );
                            return Ty::Error;
                        }
                        _ => {}
                    }
                }
                let name: Vec<&str> = path.iter().map(|i| i.name.as_str()).collect();
                self.err("E0305", *span, format!("unknown type `{}`", name.join(".")));
                Ty::Error
            }
        }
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

    fn declare(&mut self, name: &ast::Ident, ty: Ty, mutable: bool, initialized: bool) -> LocalId {
        let id = self.locals.len();
        self.locals.push(LocalInfo { name: name.name.clone(), ty, mutable, decl: name.span });
        self.init.push(initialized);
        self.scopes.last_mut().unwrap().push(id);
        id
    }

    fn unknown_name(&mut self, id: &ast::Ident) {
        let mut d = Diagnostic::error("E0305", id.span, format!("unknown name `{}`", id.name));
        if let Some(s) = self.suggest(&id.name) {
            d = d.with_help(format!("a similar name exists: `{}`", s));
        }
        self.diags.push(d);
    }

    fn suggest(&self, name: &str) -> Option<String> {
        let mut candidates: Vec<String> = self.fns.keys().cloned().collect();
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
            let stmt = self.stmt(s);
            if let Some(stmt) = stmt {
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

    fn stmt(&mut self, s: &ast::Stmt) -> Option<ir::Stmt> {
        match s {
            ast::Stmt::Expr { expr, .. } => {
                // The value of an expression statement is discarded.
                Some(ir::Stmt::Expr(self.expr(expr)))
            }
            ast::Stmt::Bind { mutable, name, ty, init, span } => {
                let annotated = ty.as_ref().map(|t| self.type_expr(t));
                let init = init.as_ref().map(|e| {
                    let v = self.expr(e);
                    if let Some(t) = annotated {
                        self.coerce(v.ty, t, e.span, "expected");
                    }
                    v
                });
                if !mutable && init.is_none() {
                    self.diags.push(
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
                    (None, None) => self.fresh(false),
                };
                let id = self.declare(name, local_ty, *mutable, init.is_some());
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
                let Some(local) = self.lookup(&id.name) else {
                    self.unknown_name(id);
                    return None;
                };
                if !self.locals[local].mutable {
                    let d = Diagnostic::error(
                        "E0503",
                        place.span,
                        format!("cannot assign to `{}`, which is a `const` binding", id.name),
                    )
                    .with_help(format!("declare `{}` with `var` to make it mutable", id.name));
                    self.diags.push(d);
                    return None;
                }
                let local_ty = self.locals[local].ty;
                match op {
                    None => {
                        self.coerce(value_ir.ty, local_ty, value.span, "expected");
                        self.init[local] = true;
                        Some(ir::Stmt::Assign(local, value_ir))
                    }
                    Some(op) => {
                        self.check_initialized(local, id.span);
                        let loc = self.loc(place.span.to(value.span));
                        self.binary_types(*op, local_ty, value_ir.ty, *op_span);
                        Some(ir::Stmt::CompoundAssign(local, *op, value_ir, loc))
                    }
                }
            }
        }
    }

    /// Sets the definite-assignment state of the locals that existed when
    /// `saved` was taken; locals declared since are out of scope.
    fn restore(&mut self, saved: &[bool]) {
        self.init[..saved.len()].copy_from_slice(saved);
    }

    fn check_initialized(&mut self, local: LocalId, span: Span) {
        if !self.init[local] {
            let name = self.locals[local].name.clone();
            let decl = self.locals[local].decl;
            let (line, _) = self.src.line_col(decl.start);
            self.diags.push(
                Diagnostic::error(
                    "E0510",
                    span,
                    format!("`{}` is used before it is definitely assigned", name),
                )
                .with_help(format!("`{}` is declared on line {} without a value", name, line)),
            );
            // Report once per variable.
            self.init[local] = true;
        }
    }

    // ----------------------------------------------------------- expressions

    fn expr(&mut self, e: &ast::Expr) -> ir::Expr {
        let loc = self.loc(e.span);
        match &e.kind {
            A::Int { digits, suffix } => self.int_literal(digits, suffix.as_deref(), false, e.span),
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
            A::Name(id) => {
                if let Some(local) = self.lookup(&id.name) {
                    self.check_initialized(local, id.span);
                    let ty = self.locals[local].ty;
                    return ir::Expr { kind: ir::ExprKind::Local(local), ty, loc };
                }
                if self.fns.contains_key(&id.name) || Builtin::from_name(&id.name).is_some() {
                    self.err(
                        "E0200",
                        id.span,
                        format!("using the function `{}` as a value is not yet supported by stage0", id.name),
                    );
                } else {
                    self.unknown_name(id);
                }
                error_expr(loc)
            }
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
                let r = if matches!(op, BinOp::And | BinOp::Or) {
                    // The right operand may not run: its assignments do not
                    // count for definite assignment.
                    let saved = self.init.clone();
                    let r = self.expr(rhs);
                    self.restore(&saved);
                    r
                } else {
                    self.expr(rhs)
                };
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
            None => self.fresh(true),
        };
        let Some(v) = parse_int(digits).filter(|&v| v <= u64::MAX as u128 + 1) else {
            self.err("E0105", span, "integer literal is too large for any integer type");
            return error_expr(loc);
        };
        let value = if negative { -(v as i128) } else { v as i128 };
        ir::Expr { kind: ir::ExprKind::Int(value), ty, loc }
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
            UnOp::Neg | UnOp::BitNot => self.require_int(v.ty),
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
            if op == UnOp::Not && (matches!(self.resolve(v.ty), Ty::Int(_)) || self.is_int_var(v.ty)) {
                d = d.with_help("use `~` for bitwise NOT of an integer");
            } else if op == UnOp::BitNot && self.resolve(v.ty) == Ty::Bool {
                d = d.with_help("use `!` for logical NOT");
            }
            self.diags.push(d);
            return error_expr(loc);
        }
        let ty = v.ty;
        ir::Expr { kind: ir::ExprKind::Unary(op, Box::new(v)), ty, loc }
    }

    /// Type rules of binary operators ([expr.op], [types.int]). Returns the
    /// result type.
    fn binary_types(&mut self, op: BinOp, l: Ty, r: Ty, op_span: Span) -> Ty {
        let (rl, rr) = (self.resolve(l), self.resolve(r));
        let never = |t: Ty| t == Ty::Never;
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
                let ok_l = self.require_int(l);
                let ok_r = self.require_int(r);
                if !ok_l || !ok_r {
                    let bad = if !ok_l { l } else { r };
                    let msg =
                        format!("the operator `{}` is not defined for `{}`", op.symbol(), self.show(bad));
                    self.err("E0405", op_span, msg);
                    return Ty::Error;
                }
                if never(rl) {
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
                    self.diags.push(
                        Diagnostic::error("E0401", op_span, msg)
                            .with_help("convert one operand with `as` (lossless) or `as!` (wrapping)"),
                    );
                    return Ty::Error;
                };
                let t = self.resolve(joined);
                let defined = match op {
                    BinOp::Add | BinOp::Sub | BinOp::Mul | BinOp::Div | BinOp::Rem => {
                        self.require_int(joined)
                    }
                    BinOp::BitAnd | BinOp::BitOr | BinOp::BitXor => self.require_int(joined),
                    _ => matches!(t, Ty::Int(_) | Ty::Bool | Ty::Str | Ty::Infer(_) | Ty::Never | Ty::Error),
                };
                if !defined {
                    let mut d = Diagnostic::error(
                        "E0405",
                        op_span,
                        format!("the operator `{}` is not defined for `{}`", op.symbol(), self.show(joined)),
                    );
                    if t == Ty::Bool && matches!(op, BinOp::BitAnd | BinOp::BitOr) {
                        d = d.with_help(format!(
                            "use `{}{}` for logical operators",
                            op.symbol(),
                            op.symbol()
                        ));
                    }
                    self.diags.push(d);
                    return Ty::Error;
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
        let v = self.expr(inner);
        let target_ty = self.type_expr(target);
        if kind == CastKind::Checked {
            self.err("E0200", span, "`as?` is not yet supported by stage0 (it needs optional types)");
            return error_expr(loc);
        }
        let src = self.resolve(v.ty);
        match (src, target_ty) {
            (Ty::Error, _) | (_, Ty::Error) => error_expr(loc),
            (Ty::Never, _) => v,
            (Ty::Infer(_), Ty::Int(_)) if kind == CastKind::Lossless => {
                // An unsuffixed literal simply takes the target type.
                self.unify(v.ty, target_ty);
                ir::Expr { kind: v.kind, ty: target_ty, loc: v.loc }
            }
            (Ty::Int(_) | Ty::Infer(_) | Ty::Bool, Ty::Int(t)) => {
                if src == Ty::Int(t) {
                    return v;
                }
                let conv = match kind {
                    CastKind::Wrapping => Conversion::Wrapping,
                    _ => {
                        let lossless = match src {
                            Ty::Int(s) => s.converts_losslessly_to(t),
                            _ => true, // bool: 0 or 1
                        };
                        if !lossless {
                            self.diags.push(
                                Diagnostic::error(
                                    "E0420",
                                    span,
                                    format!(
                                        "`{}` cannot be converted to `{}` without possible loss",
                                        self.show(v.ty),
                                        t.name()
                                    ),
                                )
                                .with_help("use `as!` to truncate or wrap; `as?` (checked) comes with optional types"),
                            );
                            return error_expr(loc);
                        }
                        Conversion::Lossless
                    }
                };
                ir::Expr { kind: ir::ExprKind::Convert(conv, Box::new(v)), ty: target_ty, loc }
            }
            _ => {
                let msg =
                    format!("cannot convert `{}` to `{}` with `as`", self.show(v.ty), self.show(target_ty));
                self.err("E0401", span, msg);
                error_expr(loc)
            }
        }
    }

    fn if_expr(
        &mut self,
        cond: &ast::Expr,
        then: &ast::Block,
        else_: Option<&ast::Expr>,
        span: Span,
    ) -> ir::Expr {
        let loc = self.loc(span);
        let c = self.expr(cond);
        let ct = self.resolve(c.ty);
        if !matches!(ct, Ty::Never | Ty::Error) && !self.unify(c.ty, Ty::Bool) {
            let msg = format!("the condition must be `bool`, found `{}`", self.show(c.ty));
            self.diags.push(
                Diagnostic::error("E0440", cond.span, msg)
                    .with_help("compare explicitly, for example `x != 0`"),
            );
        }
        let before = self.init.clone();
        let then_b = self.block(then);
        let after_then = self.init.clone();
        self.restore(&before);
        let Some(else_e) = else_ else {
            let tt = self.resolve(then_b.ty);
            if !matches!(tt, Ty::Unit | Ty::Never | Ty::Error) && !self.unify(then_b.ty, Ty::Unit) {
                let msg = format!(
                    "`if` without `else` must have type `()`, but its block has type `{}`",
                    self.show(then_b.ty)
                );
                self.diags.push(
                    Diagnostic::error("E0401", then.span, msg)
                        .with_help("add an `else` branch, or end the block's last expression with `;`"),
                );
            }
            self.restore(&before);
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
        let after_else = self.init.clone();
        let (tt, et) = (self.resolve(then_b.ty), self.resolve(else_b.ty));
        let n = before.len();
        let merged: Vec<bool> = match (tt == Ty::Never, et == Ty::Never) {
            (true, _) => after_else[..n].to_vec(),
            (_, true) => after_then[..n].to_vec(),
            _ => (0..n).map(|i| after_then[i] && after_else[i]).collect(),
        };
        self.restore(&merged);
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
        for a in args {
            if let Some(l) = &a.label {
                self.err("E0430", l.span, format!("argument label `{}` does not match a parameter", l.name));
                return error_expr(loc);
            }
            if a.mode != ParamMode::Borrow {
                let kw = if a.mode == ParamMode::Mut { "mut" } else { "take" };
                self.err("E0504", a.value.span, format!("unexpected `{}` marker on an argument", kw));
                return error_expr(loc);
            }
        }
        let path = path_of(callee);
        let path_refs: Option<Vec<&str>> = path.as_ref().map(|p| p.iter().map(|s| s.as_str()).collect());
        match path_refs.as_deref() {
            Some([name]) if self.lookup(name).is_some() => {
                self.err("E0200", callee.span, "calling a local value is not yet supported by stage0");
                error_expr(loc)
            }
            Some([name]) if self.fns.contains_key(*name) => {
                let target = self.fns[*name];
                if !args.is_empty() {
                    self.err(
                        "E0402",
                        span,
                        format!("`{}` takes 0 arguments but {} were given", name, args.len()),
                    );
                    return error_expr(loc);
                }
                ir::Expr { kind: ir::ExprKind::Call(target), ty: Ty::Unit, loc }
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

    /// The argument of a print built-in: a `str`, or an interpolated string
    /// whose values are integers, `bool` or `str` ([lex.literal.interp]).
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
                        if !matches!(
                            t,
                            Ty::Int(_) | Ty::Bool | Ty::Str | Ty::Infer(_) | Ty::Never | Ty::Error
                        ) {
                            let msg = format!("a value of type `{}` cannot be formatted", self.show(v.ty));
                            self.err("E0401", expr.span, msg);
                            return None;
                        }
                        if let Ty::Infer(_) = t {
                            self.require_int(v.ty);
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
    /// integer literals default to `i64`), checks literal ranges and the
    /// remaining type-dependent rules, and records the locals.
    fn finish(&mut self, f: &mut ir::Function) {
        let mut body =
            std::mem::replace(&mut f.body, ir::Block { stmts: Vec::new(), tail: None, ty: Ty::Unit });
        self.zonk_block(&mut body);
        f.body = body;
        let mut locals = Vec::new();
        for i in 0..self.locals.len() {
            let ty = self.final_ty(self.locals[i].ty);
            if let Ty::Infer(_) = ty {
                let name = self.locals[i].name.clone();
                let decl = self.locals[i].decl;
                self.diags.push(
                    Diagnostic::error("E0404", decl, format!("the type of `{}` cannot be inferred", name))
                        .with_help(format!("add a type: `var {}: i64`", name)),
                );
            }
            locals.push(ir::Local { name: self.locals[i].name.clone(), ty });
        }
        f.locals = locals;
    }

    fn final_ty(&mut self, t: Ty) -> Ty {
        let r = self.resolve(t);
        if let Ty::Infer(v) = r {
            if self.vars[v as usize].int_only {
                self.vars[v as usize].binding = Some(Ty::Int(IntTy::I64));
                return Ty::Int(IntTy::I64);
            }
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
                        self.diags.push(Diagnostic::error(
                            "E0405",
                            e.loc.span,
                            format!("the operator `-` is not defined for the unsigned type `{}`", t.name()),
                        ));
                    } else if *v < t.min() || *v > t.max() {
                        let msg = format!("the literal `{}` does not fit in `{}`", v, t.name());
                        self.diags.push(Diagnostic::error("E0105", e.loc.span, msg).with_help(format!(
                            "the range of `{}` is {} to {}",
                            t.name(),
                            t.min(),
                            t.max()
                        )));
                    }
                }
            }
            ir::ExprKind::Unary(op, x) => {
                self.zonk(x);
                if *op == UnOp::Neg {
                    if let Ty::Int(t) = e.ty {
                        if !t.signed() {
                            self.diags.push(Diagnostic::error(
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
            ir::ExprKind::Block(b) => self.zonk_block(b),
            ir::ExprKind::Print(_, parts) => {
                for p in parts {
                    if let FmtPart::Value(v) = p {
                        self.zonk(v);
                    }
                }
            }
            ir::ExprKind::Bool(_)
            | ir::ExprKind::Str(_)
            | ir::ExprKind::Unit
            | ir::ExprKind::Local(_)
            | ir::ExprKind::Call(_) => {}
        }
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
