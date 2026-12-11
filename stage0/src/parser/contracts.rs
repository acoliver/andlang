//! Contract clauses, `invariant`s and `pure fn` ([contract.syntax]).

use super::*;

impl Parser {
    /// `requires`, `requires(safety)` and `ensures` clauses before a body
    /// ([contract.syntax]). Each clause is one expression; a `{` after it
    /// starts the body, not a struct literal.
    pub(super) fn contracts(&mut self) -> PResult<Vec<Contract>> {
        let mut out = Vec::new();
        loop {
            let t = self.tok().clone();
            let kind = if t.is_ident("requires") {
                ContractKind::Requires
            } else if t.is_ident("ensures") {
                ContractKind::Ensures
            } else {
                return Ok(out);
            };
            self.bump();
            // `requires (a || b)` is an ordinary clause.
            let safety = kind == ContractKind::Requires
                && self.tok().is_punct("(")
                && self.nth(1).is_ident("safety")
                && self.nth(2).is_punct(")");
            let kind = if safety {
                self.bump();
                self.bump();
                self.bump();
                ContractKind::RequiresSafety
            } else {
                kind
            };
            let expr = self.with_no_struct(true, |p| p.expr_no_assign())?;
            out.push(Contract { kind, span: t.span.to(expr.span), expr });
        }
    }

    /// `invariant` clauses after a struct, each as the body of a hidden
    /// `pure` method of the struct ([contract.syntax]).
    pub(super) fn invariants(&mut self) -> PResult<Vec<FnDecl>> {
        let mut out = Vec::new();
        while self.tok().is_ident("invariant") {
            let kw = self.bump().span;
            let expr = self.with_no_struct(true, |p| p.expr_no_assign())?;
            let span = kw.to(expr.span);
            let body = Block { span: expr.span, stmts: vec![Stmt::Expr { expr, semi: false }] };
            out.push(FnDecl {
                vis: Visibility::Private,
                // Unnameable in source, and distinct in C.
                name: Ident { name: format!("(invariant{})", out.len()), span },
                generics: Vec::new(),
                unsafe_: false,
                pure_: true,
                unchecked: false,
                test: None,
                inline: None,
                safety_doc_only: None,
                extern_c: false,
                link: None,
                c_abi: false,
                interrupt: false,
                export: None,
                safe: false,
                params: Vec::new(),
                ret: Some(TypeExpr::Path(vec![Ident { name: "bool".into(), span }], span)),
                self_param: Some((ParamMode::Borrow, span)),
                body: Some(body),
                sig_span: span,
                outer_bounds: Vec::new(),
                contracts: Vec::new(),
            });
            self.end_of_statement()?;
        }
        Ok(out)
    }

    /// `pure fn ...` ([contract.pure]).
    pub(super) fn pure_fn(&mut self) -> PResult<FnDecl> {
        self.bump(); // pure
                     // `pure unsafe fn` parses, to be rejected as E1101 by the checker.
        let unsafe_ = self.tok().is_kw(Kw::Unsafe);
        if unsafe_ {
            self.bump();
        }
        if !self.tok().is_kw(Kw::Fn) {
            return self.unexpected("`fn` after `pure`");
        }
        let mut f = self.fn_decl()?;
        f.pure_ = true;
        f.unsafe_ = unsafe_;
        Ok(f)
    }
}
