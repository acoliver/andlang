//! Statements and bindings, with statement termination by line breaks ([gram.stmt], [lex.semi]).

use super::*;

impl Parser {
    // ----------------------------------------------------------- statements

    pub(super) fn block(&mut self) -> PResult<Block> {
        let open = self.expect_punct("{")?;
        let mut stmts = Vec::new();
        self.with_no_struct(false, |p| {
            loop {
                let t = p.tok();
                if t.is_punct("}") {
                    break;
                }
                if matches!(t.kind, TokenKind::Eof) {
                    p.error("E0203", open, "unclosed `{`");
                    return Err(());
                }
                if t.is_punct(";") {
                    p.bump();
                    continue;
                }
                let start = p.pos;
                match p.statement() {
                    Ok(s) => stmts.push(s),
                    Err(()) => p.recover_statement(start),
                }
            }
            Ok(())
        })?;
        let close = self.bump().span;
        Ok(Block { stmts, span: open.to(close) })
    }

    /// After a statement failed to parse at `start`: skip to the next one,
    /// always making progress.
    fn recover_statement(&mut self, start: usize) {
        if self.pos == start && !self.tok().is_punct("}") {
            self.bump();
        }
        self.skip_statement();
    }

    pub(super) fn statement(&mut self) -> PResult<Stmt> {
        let t = self.tok().clone();
        match &t.kind {
            TokenKind::Kw(Kw::Const) | TokenKind::Kw(Kw::Var) => return self.binding(),
            TokenKind::Kw(Kw::Ref) => return self.ref_binding(),
            TokenKind::Kw(Kw::Mut) if self.nth(1).is_kw(Kw::Ref) => return self.ref_binding(),
            TokenKind::Kw(Kw::Defer) => {
                let kw = self.bump().span;
                let body = if self.tok().is_punct("{") {
                    self.block()?
                } else {
                    let e = self.expr_no_assign()?;
                    let span = e.span;
                    self.end_of_statement()?;
                    Block { stmts: vec![Stmt::Expr { expr: e, semi: true }], span }
                };
                let span = kw.to(body.span);
                return Ok(Stmt::Defer { body, span });
            }
            TokenKind::Kw(
                Kw::Fn
                | Kw::Struct
                | Kw::Enum
                | Kw::Trait
                | Kw::Impl
                | Kw::Static
                | Kw::Type
                | Kw::Copy
                | Kw::Extern,
            ) => return self.unsupported("local items are"),
            TokenKind::Kw(Kw::Unsafe | Kw::Comptime)
                if self.nth(1).is_kw(Kw::Fn)
                    || self.nth(1).is_kw(Kw::Impl)
                    || self.nth(1).is_kw(Kw::Trait) =>
            {
                return self.unsupported("local items are")
            }
            TokenKind::Ident(s)
                if (s == "scoped" || s == "pure")
                    && !self.nth(1).nl_before
                    && matches!(
                        self.nth(1).kind,
                        TokenKind::Kw(Kw::Struct | Kw::Enum | Kw::Fn | Kw::Copy | Kw::Unsafe)
                    ) =>
            {
                return self.unsupported("local items are")
            }
            TokenKind::Punct("@") if !(self.nth(1).is_ident("unchecked") && self.nth(2).is_punct("{")) => {
                return self.unsupported("attributes on statements are")
            }
            TokenKind::Ident(s)
                if s == "lock"
                    && matches!(self.nth(1).kind, TokenKind::Ident(_))
                    && !self.nth(1).nl_before =>
            {
                return self.unsupported("`lock` statements are")
            }
            _ => {}
        }

        // A statement that starts with a block-like expression ends at its
        // closing `}` ([gram.stmt]). A label (`name:` before a loop) is only
        // possible here ([gram.ambiguity]).
        let labeled = matches!(t.kind, TokenKind::Ident(_))
            && self.nth(1).is_punct(":")
            && matches!(self.nth(2).kind, TokenKind::Kw(Kw::Loop | Kw::While | Kw::For));
        if labeled
            || matches!(t.kind, TokenKind::Kw(Kw::If | Kw::Loop | Kw::While | Kw::For | Kw::Match))
            || t.is_punct("{")
        {
            let expr = self.block_like()?;
            let semi = self.eat_punct(";");
            return Ok(Stmt::Expr { expr, semi });
        }

        let expr = self.expr()?;
        if let Some(op) = assign_op(self.tok()) {
            let op_span = self.bump().span;
            let value = self.expr_no_assign()?;
            self.end_of_statement()?;
            return Ok(Stmt::Assign { place: expr, op, op_span, value });
        }
        let semi = self.tok().is_punct(";");
        self.end_of_statement()?;
        Ok(Stmt::Expr { expr, semi })
    }

    /// `ref name = place` / `mut ref name = place` ([stmt.ref]).
    pub(super) fn ref_binding(&mut self) -> PResult<Stmt> {
        let start = self.tok().span;
        let mutable = self.tok().is_kw(Kw::Mut);
        if mutable {
            self.bump();
        }
        self.bump(); // ref
        let name = self.ident("a binding name")?;
        if self.tok().is_punct(":") {
            return self.unsupported("type annotations on `ref` bindings are");
        }
        self.expect_punct("=")?;
        let init = self.expr_no_assign()?;
        let span = start.to(self.prev_span());
        self.end_of_statement()?;
        Ok(Stmt::Ref { mutable, name, init, span })
    }

    pub(super) fn binding(&mut self) -> PResult<Stmt> {
        let kw = self.bump();
        let mutable = kw.is_kw(Kw::Var);
        if self.tok().is_kw(Kw::Mut) {
            let t = self.tok().clone();
            self.error(
                "E0203",
                t.span,
                "`mut` is not used in bindings; `var` already declares a mutable binding",
            );
            return Err(());
        }
        let pat = self.pattern()?;
        let ty = if self.eat_punct(":") { Some(self.type_expr()?) } else { None };
        let init = if self.eat_punct("=") { Some(self.expr_no_assign()?) } else { None };
        let else_ = if self.tok().is_kw(Kw::Else) {
            self.bump();
            if !self.tok().is_punct("{") {
                return self.unexpected("`{` after `else`");
            }
            Some(self.block()?)
        } else {
            None
        };
        let span = kw.span.to(self.prev_span());
        self.end_of_statement()?;
        Ok(Stmt::Bind { mutable, pat: Box::new(pat), ty, init, else_, span })
    }
}
