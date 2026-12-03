//! Function contracts: `requires`, `requires(safety)` and `ensures`, checked
//! at run time ([contract]).
//!
//! A function with contracts is checked as
//!
//! ```text
//! { <requires checks>; <old values>; const result = <body>; <ensures checks>; result }
//! ```
//!
//! where every `return` in the body leaves `<body>` (a one-pass loop) rather
//! than the function, so postconditions see every normal return. Each check
//! is `if <contracts on> { if !(clause) { <fail> } }`; whether contracts are
//! on is decided when the final program is compiled ([contract.check]).

use super::*;
use crate::ast::{Contract, ContractKind};
use crate::ir::{ContractFailure, ContractLevel, ContractSide};

/// The contract being checked, for `result` and `old`.
pub(super) struct ContractCtx {
    /// `result` in an `ensures` clause; `None` in a `requires` clause.
    result: Option<LocalId>,
    /// The `old(...)` values, evaluated on entry.
    olds: Vec<ir::Stmt>,
}

/// What a function's body checks besides its own clauses.
pub(super) struct ContractPlan {
    /// Clauses of the trait method it implements.
    pub(super) inherited: Vec<Contract>,
    pub(super) invariants: super::invariants::InvariantPlan,
}

impl ContractPlan {
    pub(super) fn any(&self) -> bool {
        !self.inherited.is_empty() || !self.invariants.checks.is_empty()
    }
}

impl Globals<'_> {
    pub(super) fn contract_plan(&mut self, i: usize) -> ContractPlan {
        ContractPlan { inherited: self.inherited_contracts(i), invariants: self.invariant_plan(i) }
    }

    /// The clauses that method `i` inherits from the trait declaration it
    /// implements ([contract.interface]). An impl may weaken `requires`,
    /// never strengthen it: a `requires` clause of its own that the trait
    /// does not have is E1104. (Its own `ensures` only strengthen, and the
    /// trait's are checked too.)
    pub(super) fn inherited_contracts(&mut self, i: usize) -> Vec<Contract> {
        let Some(t) = self.fns[i].implements else { return Vec::new() };
        let (imp, tr) = (self.fns[i].decl, self.fns[t].decl);
        let text = |c: &Contract| {
            let file = &self.sources.get(c.span.source).text;
            file.get(c.span.start..c.span.end).unwrap_or("").to_string()
        };
        let trait_requires: Vec<String> =
            tr.contracts.iter().filter(|c| c.kind != ContractKind::Ensures).map(text).collect();
        let mut diags = Vec::new();
        if self.fns[i].inst.is_none() {
            for c in imp.contracts.iter().filter(|c| c.kind != ContractKind::Ensures) {
                if !trait_requires.contains(&text(c)) {
                    let msg = format!(
                        "`{}` adds a precondition that the trait method does not have: an impl may weaken `requires`, not strengthen it",
                        imp.name.name
                    );
                    diags.push(Diagnostic::error("E1104", c.span, msg));
                }
            }
        }
        // The clauses name the trait's parameters.
        let names = |f: &ast::FnDecl| f.params.iter().map(|p| p.name.name.clone()).collect::<Vec<_>>();
        let renamed = !tr.contracts.is_empty() && names(imp) != names(tr);
        if renamed && self.fns[i].inst.is_none() {
            let msg = "stage0 needs an impl of a method with contracts to use the trait's parameter names";
            diags.push(Diagnostic::error("E0200", imp.name.span, msg));
        }
        self.diags.items.extend(diags);
        if renamed {
            return Vec::new();
        }
        tr.contracts.clone()
    }
}

impl FnChecker<'_, '_> {
    /// The body of a function with contracts.
    pub(super) fn contract_body(
        &mut self,
        f: &ast::FnDecl,
        plan: &ContractPlan,
        body: &ast::Block,
        ret: Ty,
    ) -> ir::Block {
        let name = self.contract_fn_name(f);
        let inherited = &plan.inherited;
        let inv = &plan.invariants;
        let receiver = self.lookup("self");
        // The trait's clauses, then the impl's own that differ from them.
        let texts: Vec<String> = inherited.iter().map(|c| self.source_text(c.span)).collect();
        let own = f.contracts.iter().filter(|c| !texts.contains(&self.source_text(c.span)));
        let contracts: Vec<&Contract> = inherited.iter().chain(own).collect();
        let mut stmts = Vec::new();
        for &c in contracts.iter().filter(|c| c.kind != ContractKind::Ensures) {
            if c.kind == ContractKind::RequiresSafety && !f.unsafe_ {
                self.err("E1103", c.span, "`requires(safety)` applies only to an `unsafe fn`");
            }
            self.contract = Some(ContractCtx { result: None, olds: Vec::new() });
            stmts.push(self.contract_check(c, &name));
            self.contract = None;
        }
        if let (true, Some(s)) = (inv.entry, receiver) {
            stmts.extend(self.invariant_checks(inv, s, true, &name));
        }
        let ensures: Vec<&Contract> =
            contracts.into_iter().filter(|c| c.kind == ContractKind::Ensures).collect();
        self.unsafe_depth = u32::from(f.unsafe_);
        self.unchecked_depth = u32::from(f.unchecked);
        if ensures.is_empty() && !inv.exits() {
            let b = self.block_hint(body, Some(ret));
            self.unchecked_depth = 0;
            self.check_body_type(&b, body.span, &f.name.name);
            let loc = self.loc(body.span);
            let ty = b.ty;
            return ir::Block {
                stmts,
                tail: Some(Box::new(ir::Expr { kind: ir::ExprKind::Block(b), ty, loc })),
                ty,
            };
        }
        // Every `return` in the body breaks out of this one-pass loop.
        let exit = self.n_loops;
        self.n_loops += 1;
        let saved_exit = self.ret_loop.replace(exit);
        let b = self.block_hint(body, Some(ret));
        self.check_body_type(&b, body.span, &f.name.name);
        self.ret_loop = saved_exit;
        self.unsafe_depth = 0;
        self.unchecked_depth = 0;
        let loc = self.loc(body.span);
        let value = ir::Expr { kind: ir::ExprKind::Block(b), ty: ret, loc };
        let brk = ir::Expr { kind: ir::ExprKind::Break(exit, Some(Box::new(value))), ty: Ty::Never, loc };
        let once = ir::Block { stmts: Vec::new(), tail: Some(Box::new(brk)), ty: Ty::Never };
        let once = ir::Expr { kind: ir::ExprKind::Loop(exit, once), ty: ret, loc };
        self.scopes.push(Vec::new());
        let result = self.declare("result", f.sig_span, ret, LocalKind::Const);
        self.contract = Some(ContractCtx { result: Some(result), olds: Vec::new() });
        let checks: Vec<ir::Stmt> = ensures.iter().map(|c| self.contract_check(c, &name)).collect();
        let ctx = self.contract.take().expect("set above");
        self.scopes.pop();
        stmts.extend(ctx.olds);
        stmts.push(ir::Stmt::Let(result, Some(once)));
        stmts.extend(checks);
        if let (true, Some(s)) = (inv.exit_self, receiver) {
            stmts.extend(self.invariant_checks(inv, s, false, &name));
        }
        if inv.exit_result {
            stmts.extend(self.invariant_checks(inv, result, false, &name));
        }
        let tail = ir::Expr { kind: ir::ExprKind::Local(result), ty: ret, loc };
        ir::Block { stmts, tail: Some(Box::new(tail)), ty: ret }
    }

    /// `return` leaves the function, or, in a body with postconditions, the
    /// loop around the body so they are checked.
    pub(super) fn leave_fn(&self, value: Option<ir::Expr>, loc: Loc) -> ir::Expr {
        let kind = match self.ret_loop {
            Some(exit) => ir::ExprKind::Break(exit, value.map(Box::new)),
            None => ir::ExprKind::Return(value.map(Box::new)),
        };
        ir::Expr { kind, ty: Ty::Never, loc }
    }

    /// `if <on> { if !(clause) { <fail> } }` for one clause.
    fn contract_check(&mut self, c: &Contract, function: &str) -> ir::Stmt {
        let loc = self.loc(c.span);
        let saved = self.purity.replace("a contract");
        let cond = self.expr_hint(&c.expr, Some(Ty::Bool));
        self.purity = saved;
        let (cond, _) = self.coerce_expr(cond, Ty::Bool, c.expr.span, "a contract clause must be");
        let failure = ContractFailure {
            side: if c.kind == ContractKind::Ensures {
                ContractSide::Postcondition
            } else {
                ContractSide::Precondition
            },
            text: self.source_text(c.expr.span),
            function: function.to_string(),
        };
        let fail = ir::Expr { kind: ir::ExprKind::ContractFail(Box::new(failure)), ty: Ty::Never, loc };
        let not = ir::Expr { kind: ir::ExprKind::Unary(ast::UnOp::Not, Box::new(cond)), ty: Ty::Bool, loc };
        let failed = ir::Block { stmts: Vec::new(), tail: Some(Box::new(fail)), ty: Ty::Never };
        let test = ir::Expr { kind: ir::ExprKind::If(Box::new(not), failed, None), ty: Ty::Unit, loc };
        let level =
            if c.kind == ContractKind::RequiresSafety { ContractLevel::Safety } else { ContractLevel::All };
        ir::Stmt::Expr(self.when_contracts_on(level, test, loc))
    }

    pub(super) fn when_contracts_on(&self, level: ContractLevel, then: ir::Expr, loc: Loc) -> ir::Expr {
        let on = ir::Expr { kind: ir::ExprKind::ContractsOn(level), ty: Ty::Bool, loc };
        let ty = then.ty;
        let block = ir::Block { stmts: Vec::new(), tail: Some(Box::new(then)), ty };
        ir::Expr { kind: ir::ExprKind::If(Box::new(on), block, None), ty: Ty::Unit, loc }
    }

    /// `old(e)` in an `ensures` clause: `e` evaluated on entry, but only when
    /// contracts are checked ([contract.syntax]). Elsewhere it is E1105.
    pub(super) fn old_call(&mut self, args: &[ast::Arg], span: Span) -> ir::Expr {
        let loc = self.loc(span);
        let result = match &self.contract {
            Some(ContractCtx { result: Some(r), .. }) => *r,
            _ => {
                self.err("E1105", span, "`old` is only valid in an `ensures` clause");
                return error_expr(loc);
            }
        };
        let [arg] = args else {
            self.err("E0402", span, "`old` takes one value");
            return error_expr(loc);
        };
        // The value is taken before the function runs, so it cannot see
        // `result`.
        let saved = std::mem::replace(&mut self.locals[result].name, "(result)".into());
        let e = self.expr(&arg.value);
        self.locals[result].name = saved;
        let ty = self.resolve(e.ty);
        // Stage0 keeps `old` values of scalar types, which have a placeholder
        // for the case where contracts are off and `e` is not evaluated.
        let zero = match ty {
            Ty::Int(_) => ir::ExprKind::Int(0),
            Ty::Float(_) => ir::ExprKind::Float(0.0),
            Ty::Bool => ir::ExprKind::Bool(false),
            Ty::Error => return error_expr(loc),
            _ => {
                let msg =
                    format!("stage0 supports `old` of integers, floats and `bool`, not `{}`", self.show(ty));
                self.err("E0200", arg.value.span, msg);
                return error_expr(loc);
            }
        };
        let zero = ir::Expr { kind: zero, ty, loc };
        let on = ir::Expr { kind: ir::ExprKind::ContractsOn(ContractLevel::All), ty: Ty::Bool, loc };
        let block = |x: ir::Expr| ir::Block { stmts: Vec::new(), tail: Some(Box::new(x)), ty };
        let value = ir::Expr { kind: ir::ExprKind::If(Box::new(on), block(e), Some(block(zero))), ty, loc };
        let id = self.declare("(old)", span, ty, LocalKind::Const);
        self.locals[id].hidden = true;
        self.contract.as_mut().expect("checked above").olds.push(ir::Stmt::Let(id, Some(value)));
        self.local_expr(id, loc)
    }

    /// A `pure fn` takes no `mut` or `take` parameters and is not `unsafe`;
    /// its body is then checked as pure code ([contract.pure]). The standard
    /// library's `pure` declarations are trusted: their bodies may use
    /// `unsafe` internally.
    pub(super) fn check_pure_sig(&mut self, f: &ast::FnDecl) {
        if let Some((mode, span)) = f.self_param {
            if mode != ast::ParamMode::Borrow {
                self.err("E1101", span, "a `pure fn` cannot take `mut self` or `take self`");
            }
        }
        for p in &f.params {
            if p.mode != ast::ParamMode::Borrow {
                self.err("E1101", p.name.span, "a `pure fn` cannot take `mut` or `take` parameters");
            }
        }
        if f.unsafe_ {
            self.err("E1101", f.name.span, "a `pure fn` cannot be `unsafe`");
        }
        // An `unsafe` one is already rejected; its unsafe operations would
        // only repeat that.
        if !f.unsafe_ && self.g.module_id().package != crate::source::PackageId::Std {
            self.purity = Some(if self.invariant_of.is_some() { "an invariant" } else { "a `pure fn`" });
        }
    }

    /// A `pub unsafe fn` states its safety condition: a `requires(safety)`
    /// clause or `@safety_doc_only` ([contract.safety]). Missing both is E1102
    /// in the standard library and W1102 elsewhere.
    pub(super) fn check_safety_contract(&mut self, f: &ast::FnDecl) {
        let stated =
            f.safety_doc_only.is_some() || f.contracts.iter().any(|c| c.kind == ContractKind::RequiresSafety);
        if !f.unsafe_ || f.extern_c || f.vis != ast::Visibility::Pub || stated {
            return;
        }
        let msg = format!("the public `unsafe fn {}` does not state its safety condition", f.name.name);
        let help = "add a `requires(safety)` clause, or `@safety_doc_only(\"reason\")` if it cannot be written as an expression";
        let d = if self.g.module_id().package == crate::source::PackageId::Std {
            Diagnostic::error("E1102", f.name.span, msg)
        } else {
            Diagnostic::warning("W1102", f.name.span, msg)
        };
        self.push(d.with_help(help));
    }

    /// `result` outside `ensures` (E1105), when no local has that name.
    pub(super) fn misplaced_result(&mut self, id: &ast::Ident) -> bool {
        let Some(ctx) = &self.contract else { return false };
        if id.name != "result" {
            return false;
        }
        let msg = if ctx.result.is_some() {
            // Only inside `old(...)`, where `result` is hidden.
            "`old` cannot refer to `result`: its value is taken before the function runs"
        } else {
            "`result` is only valid in an `ensures` clause"
        };
        self.err("E1105", id.span, msg);
        true
    }

    fn contract_fn_name(&self, f: &ast::FnDecl) -> String {
        match self.self_ty {
            Some(o) => format!("{}.{}", self.g.ty_name(self.g.nominal_template(o)), f.name.name),
            None => f.name.name.clone(),
        }
    }

    pub(super) fn source_text(&self, span: Span) -> String {
        let text = &self.g.sources.get(span.source).text;
        text.get(span.start..span.end).unwrap_or("").to_string()
    }
}
