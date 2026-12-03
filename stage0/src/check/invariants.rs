//! Struct invariants ([contract.meaning]).
//!
//! Each `invariant` clause is a hidden `pure` method of the struct (built by
//! the parser) whose body may name the struct's fields directly. A `pub` or
//! `pkg` method checks the invariant of `self` on entry, of `mut self` on
//! exit, and of its result when it returns the struct (a constructor).
//! `pure` methods (including the invariants themselves) check nothing: they
//! cannot change the value, and an invariant may call them.

use super::*;
use crate::ir::{ContractFailure, ContractLevel, ContractSide};

/// The invariant checks a method needs.
#[derive(Default)]
pub(super) struct InvariantPlan {
    /// The struct's invariant methods (indices in `fns`).
    pub(super) checks: Vec<usize>,
    pub(super) entry: bool,
    pub(super) exit_self: bool,
    pub(super) exit_result: bool,
}

impl InvariantPlan {
    pub(super) fn exits(&self) -> bool {
        self.exit_self || self.exit_result
    }
}

impl Globals<'_> {
    /// Registers the hidden method of each `invariant` clause. Stage0 checks
    /// invariants of non-generic structs only.
    pub(super) fn register_invariants(&mut self) {
        for sid in 0..self.structs.len() {
            let decl = self.structs[sid].decl;
            if decl.invariants.is_empty() || self.structs[sid].generic.is_some() {
                continue;
            }
            if !decl.generics.is_empty() {
                let msg = "invariants of generic structs are not yet supported by stage0";
                self.diags.push(Diagnostic::error("E0200", decl.invariants[0].sig_span, msg));
                continue;
            }
            for inv in &decl.invariants {
                let mut info = FnInfo::new(inv, Some(Ty::Struct(sid as u32)), Vec::new());
                info.invariant_of = Some(sid as u32);
                self.fns.push(info);
                let idx = self.fns.len() - 1;
                self.structs[sid].invariants.push(idx);
            }
        }
    }

    /// The invariant checks of function `i`: a `pub` or `pkg` method (visible
    /// outside the module) of a struct with
    /// invariants, other than an invariant itself.
    pub(super) fn invariant_plan(&self, i: usize) -> InvariantPlan {
        let info = &self.fns[i];
        let Some(owner @ Ty::Struct(sid)) = info.owner else { return InvariantPlan::default() };
        let checks = self.structs[sid as usize].invariants.clone();
        // A `pure` method cannot change the value, and an invariant may call
        // it: checking there would recurse.
        if checks.is_empty() || info.decl.pure_ || info.decl.vis == ast::Visibility::Private {
            return InvariantPlan::default();
        }
        let receiver = info.decl.self_param.map(|(mode, _)| mode);
        InvariantPlan {
            checks,
            entry: receiver.is_some(),
            exit_self: receiver == Some(ast::ParamMode::Mut),
            exit_result: self.sigs[i].ret == owner,
        }
    }
}

impl FnChecker<'_, '_> {
    /// In an invariant, a bare field name is that field of `self`
    /// ([contract.meaning]); an inner binding of the same name shadows it.
    pub(super) fn invariant_field(&mut self, id: &ast::Ident) -> Option<ir::Expr> {
        let sid = self.invariant_of?;
        if self.lookup(&id.name).is_some()
            || !self.g.structs[sid as usize].fields.iter().any(|f| f.name == id.name)
        {
            return None;
        }
        let self_name =
            ast::Expr { kind: A::Name(ast::Ident { name: "self".into(), span: id.span }), span: id.span };
        let field =
            ast::Expr { kind: A::Field { base: Box::new(self_name), name: id.clone() }, span: id.span };
        Some(self.expr(&field))
    }

    /// E1106 for a name an invariant cannot see: anything other than the
    /// fields, `self`, and items such as `pure` functions.
    pub(super) fn misplaced_in_invariant(&mut self, id: &ast::Ident) -> bool {
        let Some(sid) = self.invariant_of else { return false };
        let name = self.g.structs[sid as usize].decl.name.name.clone();
        let msg = format!(
            "an invariant of `{name}` can refer only to its fields, `self` and `pure` functions, not `{}`",
            id.name
        );
        self.err("E1106", id.span, msg);
        true
    }

    /// `if <on> { if !inv(subject) { <fail> } }` for each invariant.
    pub(super) fn invariant_checks(
        &mut self,
        plan: &InvariantPlan,
        subject: LocalId,
        entry: bool,
        function: &str,
    ) -> Vec<ir::Stmt> {
        let mut out = Vec::new();
        for &inv in &plan.checks {
            let clause = self.g.fns[inv].decl;
            let loc = self.loc(clause.sig_span);
            let Some(ast::Stmt::Expr { expr, .. }) = clause.body.as_ref().and_then(|b| b.stmts.first())
            else {
                continue;
            };
            let arg = ir::CallArg::Borrow(self.local_expr(subject, loc));
            let call = ir::Expr { kind: ir::ExprKind::Call(inv, vec![arg]), ty: Ty::Bool, loc };
            let side = if entry { ContractSide::InvariantOnEntry } else { ContractSide::InvariantOnExit };
            let failure =
                ContractFailure { side, text: self.source_text(expr.span), function: function.to_string() };
            let fail = ir::Expr { kind: ir::ExprKind::ContractFail(Box::new(failure)), ty: Ty::Never, loc };
            let not =
                ir::Expr { kind: ir::ExprKind::Unary(ast::UnOp::Not, Box::new(call)), ty: Ty::Bool, loc };
            let failed = ir::Block { stmts: Vec::new(), tail: Some(Box::new(fail)), ty: Ty::Never };
            let test = ir::Expr { kind: ir::ExprKind::If(Box::new(not), failed, None), ty: Ty::Unit, loc };
            out.push(ir::Stmt::Expr(self.when_contracts_on(ContractLevel::All, test, loc)));
        }
        out
    }
}
