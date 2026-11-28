//! Expressions by precedence climbing, and interpolated strings ([gram.expr]).

use super::*;

impl Parser {
    // ---------------------------------------------------------- expressions

    /// An expression where an assignment operator may not follow (E0201).
    pub(super) fn expr_no_assign(&mut self) -> PResult<Expr> {
        let e = self.expr()?;
        let t = self.tok().clone();
        if assign_op(&t).is_some() && (!t.nl_before || is_continuation(&t)) {
            self.error("E0201", t.span, "assignment is a statement and cannot be used as a value");
            return Err(());
        }
        Ok(e)
    }

    pub(super) fn expr(&mut self) -> PResult<Expr> {
        let t = self.tok().clone();
        match &t.kind {
            TokenKind::Kw(Kw::Return | Kw::Break | Kw::Continue) => return self.jump(),
            TokenKind::Kw(Kw::Take) if self.nth(1).is_punct("(") && self.closure_after_take() => {
                return self.unsupported("`take` closures are");
            }
            TokenKind::Kw(Kw::Take) if self.nth(2).is_punct("=>") => {
                return self.unsupported("`take` closures are");
            }
            TokenKind::Ident(_) if self.nth(1).is_punct("=>") => return self.closure(),
            TokenKind::Punct("(") if self.parens_then_arrow(self.pos + 1) => return self.closure(),
            TokenKind::Punct(op @ (".." | "..=")) => {
                let inclusive = *op == "..=";
                self.bump();
                if self.range_end_absent() {
                    if inclusive {
                        self.error("E0203", t.span, "an inclusive range needs an end: `..=end`");
                        return Err(());
                    }
                    return Ok(Expr {
                        kind: ExprKind::Range { start: None, end: None, inclusive },
                        span: t.span,
                    });
                }
                let end = self.binary(0)?;
                let span = t.span.to(end.span);
                return Ok(Expr {
                    kind: ExprKind::Range { start: None, end: Some(Box::new(end)), inclusive },
                    span,
                });
            }
            _ => {}
        }
        let e = self.binary(0)?;
        let t = self.tok().clone();
        if t.nl_before && !is_continuation(&t) {
            return Ok(e);
        }
        match &t.kind {
            TokenKind::Punct(op @ (".." | "..=")) => {
                let inclusive = *op == "..=";
                let op_span = self.bump().span;
                if self.range_end_absent() {
                    if inclusive {
                        self.error("E0203", op_span, "an inclusive range needs an end: `start..=end`");
                        return Err(());
                    }
                    let span = e.span.to(op_span);
                    return Ok(Expr {
                        kind: ExprKind::Range { start: Some(Box::new(e)), end: None, inclusive },
                        span,
                    });
                }
                let end = self.binary(0)?;
                if self.tok().is_punct("..") || self.tok().is_punct("..=") {
                    let t = self.tok().clone();
                    self.error("E0202", t.span, "range operators cannot be chained");
                    return Err(());
                }
                let span = e.span.to(end.span);
                Ok(Expr {
                    kind: ExprKind::Range { start: Some(Box::new(e)), end: Some(Box::new(end)), inclusive },
                    span,
                })
            }
            TokenKind::Punct("=>") => self.unsupported("closures are"),
            _ => Ok(e),
        }
    }

    /// After `..`: true if no end operand follows.
    pub(super) fn range_end_absent(&self) -> bool {
        let t = self.tok();
        if t.nl_before && !is_continuation(t) {
            return true;
        }
        match &t.kind {
            TokenKind::Punct(p) => {
                matches!(*p, ")" | "]" | "}" | "," | ";" | "=" | "=>") || (*p == "{" && self.no_struct)
            }
            TokenKind::Eof => true,
            TokenKind::Kw(Kw::Else) => true,
            _ => false,
        }
    }

    /// `take (a, b) => ...`: scans past the parenthesized list.
    pub(super) fn closure_after_take(&self) -> bool {
        let mut depth = 0usize;
        let mut i = self.pos + 1;
        while i < self.toks.len() {
            match &self.toks[i].kind {
                TokenKind::Punct("(") => depth += 1,
                TokenKind::Punct(")") => {
                    depth -= 1;
                    if depth == 0 {
                        return self.toks.get(i + 1).is_some_and(|t| t.is_punct("=>") || t.is_punct("->"));
                    }
                }
                TokenKind::Eof => return false,
                _ => {}
            }
            i += 1;
        }
        false
    }

    /// `return [expr]`, `break [label] [expr]`, `continue [label]`
    /// ([gram.expr]). An operand is present only if it starts on the same
    /// line.
    pub(super) fn jump(&mut self) -> PResult<Expr> {
        let kw = self.bump();
        let value_follows = |p: &Self| {
            let t = p.tok();
            (!t.nl_before || is_continuation(t))
                && !matches!(t.kind, TokenKind::Eof)
                && !matches!(&t.kind, TokenKind::Punct(")" | "]" | "}" | "," | ";"))
                && !t.is_kw(Kw::Else)
        };
        let mut label = None;
        if !kw.is_kw(Kw::Return) {
            if let TokenKind::Ident(name) = &self.tok().kind {
                if value_follows(self) && self.labels.iter().any(|l| l == name) {
                    label = Some(self.ident("a label")?);
                }
            }
        }
        let mut end = kw.span.to(self.prev_span());
        let kind = if kw.is_kw(Kw::Continue) {
            ExprKind::Continue { label }
        } else {
            let value = if value_follows(self) {
                let v = self.expr_no_assign()?;
                end = kw.span.to(v.span);
                Some(Box::new(v))
            } else {
                None
            };
            if kw.is_kw(Kw::Return) {
                ExprKind::Return(value)
            } else {
                ExprKind::Break { label, value }
            }
        };
        Ok(Expr { kind, span: end })
    }

    /// `if`, blocks and loops, with an optional loop label.
    pub(super) fn block_like(&mut self) -> PResult<Expr> {
        let t = self.tok().clone();
        let label = if matches!(t.kind, TokenKind::Ident(_)) && self.nth(1).is_punct(":") {
            let l = self.ident("a label")?;
            self.bump(); // :
            Some(l)
        } else {
            None
        };
        let start = label.as_ref().map(|l| l.span).unwrap_or(self.tok().span);
        let t = self.tok().clone();
        match &t.kind {
            TokenKind::Kw(Kw::If) => self.if_expr(),
            TokenKind::Kw(Kw::Match) => self.match_expr(),
            TokenKind::Punct("{") => self.block_expr(),
            TokenKind::Kw(Kw::Loop) => {
                self.bump();
                let body = self.loop_body(&label)?;
                let span = start.to(body.span);
                Ok(Expr { kind: ExprKind::Loop { label, body }, span })
            }
            TokenKind::Kw(Kw::While) => {
                self.bump();
                if self.tok().is_kw(Kw::Const) || self.tok().is_kw(Kw::Var) {
                    return self.unsupported("`while const` is");
                }
                let cond = self.with_no_struct(true, |p| p.expr_no_assign())?;
                self.loop_specs()?;
                let body = self.loop_body(&label)?;
                let span = start.to(body.span);
                Ok(Expr { kind: ExprKind::While { label, cond: Box::new(cond), body }, span })
            }
            TokenKind::Kw(Kw::For) => {
                self.bump();
                let pat = self.pattern()?;
                if !self.tok().is_kw(Kw::In) {
                    return self.unexpected("`in`");
                }
                self.bump();
                let mode = if self.tok().is_kw(Kw::Mut) {
                    self.bump();
                    ParamMode::Mut
                } else if self.tok().is_kw(Kw::Take) {
                    self.bump();
                    ParamMode::Take
                } else {
                    ParamMode::Borrow
                };
                let iter = self.with_no_struct(true, |p| p.expr_no_assign())?;
                self.loop_specs()?;
                let body = self.loop_body(&label)?;
                let span = start.to(body.span);
                Ok(Expr {
                    kind: ExprKind::For { label, pat: Box::new(pat), mode, iter: Box::new(iter), body },
                    span,
                })
            }
            _ => self.unexpected("`loop`, `while` or `for` after a label"),
        }
    }

    pub(super) fn loop_specs(&mut self) -> PResult<()> {
        if self.tok().is_ident("invariant") || self.tok().is_ident("decreases") {
            return self.unsupported("loop contracts are");
        }
        Ok(())
    }

    pub(super) fn loop_body(&mut self, label: &Option<Ident>) -> PResult<Block> {
        if !self.tok().is_punct("{") {
            return self.unexpected("`{` to start the loop body");
        }
        self.labels.push(label.as_ref().map(|l| l.name.clone()).unwrap_or_default());
        let body = self.block();
        self.labels.pop();
        body
    }

    /// Precedence climbing over [gram.expr] levels 4 to 12.
    #[allow(clippy::excessive_nesting)] // size debt: split this function
    pub(super) fn binary(&mut self, min_prec: u8) -> PResult<Expr> {
        let mut lhs = self.cast()?;
        loop {
            let t = self.tok().clone();
            if t.nl_before && !is_continuation(&t) {
                return Ok(lhs);
            }
            // `expr is pattern` has the precedence of a comparison
            // ([gram.expr] `cmp_expr`).
            if t.is_kw(Kw::Is) {
                if 4 < min_prec {
                    return Ok(lhs);
                }
                self.bump();
                let pat = self.pattern()?;
                let span = lhs.span.to(pat.span());
                lhs = Expr { kind: ExprKind::Is { expr: Box::new(lhs), pat: Box::new(pat) }, span };
                continue;
            }
            let Some((op, prec)) = binary_op(&t) else { return Ok(lhs) };
            if prec < min_prec {
                return Ok(lhs);
            }
            if op.is_comparison() {
                if let ExprKind::Binary { op: prev, .. } = &lhs.kind {
                    if prev.is_comparison() {
                        self.error(
                            "E0202",
                            t.span,
                            "comparison operators cannot be chained; use `&&` (`a < b && b < c`)",
                        );
                        return Err(());
                    }
                }
            }
            self.bump();
            let rhs = self.binary(prec + 1)?;
            if op.is_comparison() {
                for side in [&lhs, &rhs] {
                    if let ExprKind::Binary { op: inner, .. } = &side.kind {
                        if inner.is_bitwise() {
                            let span = self.span_override.unwrap_or(side.span);
                            self.diags.push(
                                Diagnostic::warning(
                                    "W0201",
                                    span,
                                    format!(
                                        "`{}` mixed with `{}` without parentheses",
                                        inner.symbol(),
                                        op.symbol()
                                    ),
                                )
                                .with_help("add parentheses to make the intended grouping explicit"),
                            );
                        }
                    }
                }
            }
            let span = lhs.span.to(rhs.span);
            lhs = Expr {
                kind: ExprKind::Binary { op, op_span: t.span, lhs: Box::new(lhs), rhs: Box::new(rhs) },
                span,
            };
        }
    }

    pub(super) fn cast(&mut self) -> PResult<Expr> {
        let mut e = self.unary()?;
        loop {
            let t = self.tok().clone();
            if t.nl_before && !is_continuation(&t) {
                return Ok(e);
            }
            let kind = match &t.kind {
                TokenKind::Kw(Kw::As) => CastKind::Lossless,
                TokenKind::Kw(Kw::AsQ) => CastKind::Checked,
                TokenKind::Kw(Kw::AsBang) => CastKind::Wrapping,
                _ => return Ok(e),
            };
            self.bump();
            let ty = self.type_expr()?;
            let span = e.span.to(ty.span());
            e = Expr { kind: ExprKind::Cast { kind, expr: Box::new(e), ty }, span };
        }
    }

    pub(super) fn unary(&mut self) -> PResult<Expr> {
        let t = self.tok().clone();
        let op = match &t.kind {
            TokenKind::Punct("-") => UnOp::Neg,
            TokenKind::Punct("!") => UnOp::Not,
            TokenKind::Punct("~") => UnOp::BitNot,
            TokenKind::Punct("*") => UnOp::Deref,
            TokenKind::Kw(Kw::Take) => {
                self.bump();
                let operand = self.unary()?;
                let span = t.span.to(operand.span);
                return Ok(Expr { kind: ExprKind::Take(Box::new(operand)), span });
            }
            _ => return self.postfix(),
        };
        self.bump();
        let operand = self.unary()?;
        let span = t.span.to(operand.span);
        Ok(Expr { kind: ExprKind::Unary { op, operand: Box::new(operand) }, span })
    }

    #[allow(clippy::excessive_nesting, clippy::too_many_lines)] // size debt: split this function
    pub(super) fn postfix(&mut self) -> PResult<Expr> {
        let mut e = self.primary()?;
        loop {
            let t = self.tok().clone();
            match &t.kind {
                TokenKind::Punct("(") if !t.nl_before => {
                    let (args, close) = self.call_args()?;
                    let span = e.span.to(close);
                    e = Expr { kind: ExprKind::Call { callee: Box::new(e), args }, span };
                }
                TokenKind::Punct(".") => {
                    self.bump();
                    if let TokenKind::Int { digits, suffix } = &self.tok().kind {
                        let it = self.tok().clone();
                        let index = match (suffix, digits.parse::<u32>()) {
                            (None, Ok(i))
                                if !digits.starts_with("0x")
                                    && (digits == "0" || !digits.starts_with('0')) =>
                            {
                                i
                            }
                            _ => {
                                self.error(
                                    "E0203",
                                    it.span,
                                    "a tuple field is a plain decimal number such as `0` or `1`",
                                );
                                return Err(());
                            }
                        };
                        self.bump();
                        let span = e.span.to(it.span);
                        e = Expr {
                            kind: ExprKind::TupleField { base: Box::new(e), index, index_span: it.span },
                            span,
                        };
                        continue;
                    }
                    if self.tok().is_kw(Kw::SelfType) {
                        let st = self.bump();
                        let name = Ident { name: "Self".into(), span: st.span };
                        let span = e.span.to(st.span);
                        e = Expr { kind: ExprKind::Field { base: Box::new(e), name }, span };
                        continue;
                    }
                    let name = self.ident("a field or method name")?;
                    let span = e.span.to(name.span);
                    e = Expr { kind: ExprKind::Field { base: Box::new(e), name }, span };
                }
                TokenKind::Punct("[") if !t.nl_before => {
                    self.bump();
                    let index = self.with_no_struct(false, |p| p.expr_no_assign())?;
                    // `Map[K, V]`: explicit generic arguments, the other
                    // reading of the index-or-instantiate node ([gram.ambiguity]).
                    if self.tok().is_punct(",") {
                        let mut args = vec![index];
                        self.with_no_struct(false, |p| {
                            while p.eat_punct(",") {
                                if p.tok().is_punct("]") {
                                    break;
                                }
                                args.push(p.expr_no_assign()?);
                            }
                            Ok(())
                        })?;
                        let close = self.expect_punct("]")?;
                        let span = e.span.to(close);
                        e = Expr { kind: ExprKind::Instantiate { base: Box::new(e), args }, span };
                        continue;
                    }
                    let close = self.expect_punct("]")?;
                    let span = e.span.to(close);
                    e = Expr { kind: ExprKind::Index { base: Box::new(e), index: Box::new(index) }, span };
                }
                TokenKind::Punct("?") if !t.nl_before => {
                    let q = self.bump().span;
                    let span = e.span.to(q);
                    e = Expr { kind: ExprKind::Try(Box::new(e)), span };
                }
                TokenKind::Punct("?.") => return self.unsupported("optional chaining is"),
                TokenKind::Punct("{")
                    if !t.nl_before
                        && !self.no_struct
                        && matches!(e.kind, ExprKind::Name(_) | ExprKind::Field { .. }) =>
                {
                    e = self.struct_lit(e)?;
                }
                _ => return Ok(e),
            }
        }
    }

    /// [types.tuple]: tuples have two or more elements.
    pub(super) fn one_tuple<T>(&mut self, span: Span) -> PResult<T> {
        let span = self.span_override.unwrap_or(span);
        let d = Diagnostic::error("E0203", span, "a tuple has at least two elements")
            .with_help("remove the trailing comma for a parenthesized value; a struct with one field wraps a single value");
        self.diags.push(d);
        Err(())
    }

    /// `..base` at the end of a struct literal.
    fn struct_base(&mut self) -> PResult<Expr> {
        self.bump(); // ..
        let base = self.expr_no_assign()?;
        self.eat_punct(",");
        if !self.tok().is_punct("}") {
            return self.unexpected("`}` after the `..` base expression");
        }
        Ok(base)
    }

    /// `Path { field: value, shorthand, ..base }` ([gram.expr] `struct_lit`).
    pub(super) fn struct_lit(&mut self, path_expr: Expr) -> PResult<Expr> {
        fn path_of(e: Expr, out: &mut Vec<Ident>) -> bool {
            match e.kind {
                ExprKind::Name(i) => {
                    out.push(i);
                    true
                }
                ExprKind::Field { base, name } => {
                    let ok = path_of(*base, out);
                    out.push(name);
                    ok
                }
                _ => false,
            }
        }
        let start = path_expr.span;
        let mut path = Vec::new();
        if !path_of(path_expr, &mut path) {
            return self.unexpected("a struct name before `{`");
        }
        self.bump(); // {
        let mut fields = Vec::new();
        let mut base = None;
        self.with_no_struct(false, |p| {
            loop {
                let t = p.tok().clone();
                if t.is_punct("}") {
                    break;
                }
                if t.is_punct("..") {
                    base = Some(Box::new(p.struct_base()?));
                    break;
                }
                let name = p.ident("a field name")?;
                let value = if p.eat_punct(":") { Some(p.expr_no_assign()?) } else { None };
                fields.push(FieldInit { name, value });
                let n = p.tok().clone();
                if p.eat_punct(",") || n.is_punct("}") || n.nl_before {
                    continue;
                }
                return p.unexpected("`,` or `}` in a struct literal");
            }
            Ok(())
        })?;
        let close = self.bump().span;
        Ok(Expr { kind: ExprKind::StructLit { path, fields, base }, span: start.to(close) })
    }

    pub(super) fn call_args(&mut self) -> PResult<(Vec<Arg>, Span)> {
        self.bump(); // (
        let mut args = Vec::new();
        self.with_no_struct(false, |p| {
            loop {
                if p.tok().is_punct(")") {
                    break;
                }
                let label = if matches!(p.tok().kind, TokenKind::Ident(_)) && p.nth(1).is_punct(":") {
                    let l = p.ident("a label")?;
                    p.bump(); // :
                    Some(l)
                } else {
                    None
                };
                // `take x` in an argument is the explicit-move expression
                // ([own.move.explicit]), parsed by `unary`.
                let mode = if p.tok().is_kw(Kw::Mut) {
                    p.bump();
                    ParamMode::Mut
                } else {
                    ParamMode::Borrow
                };
                let value = p.expr_no_assign()?;
                args.push(Arg { label, mode, value });
                if p.eat_punct(",") {
                    continue;
                }
                if !p.tok().is_punct(")") {
                    return p.unexpected("`,` or `)`");
                }
            }
            Ok(())
        })?;
        let close = self.bump().span;
        Ok((args, close))
    }

    pub(super) fn if_expr(&mut self) -> PResult<Expr> {
        let if_span = self.bump().span; // if
        let cond = self.with_no_struct(true, |p| p.expr_no_assign())?;
        if !self.tok().is_punct("{") {
            return self.unexpected("`{` after the `if` condition");
        }
        let then = self.block()?;
        let mut end = then.span;
        let else_ = if self.tok().is_kw(Kw::Else) {
            self.bump();
            let e = if self.tok().is_kw(Kw::If) {
                self.if_expr()?
            } else if self.tok().is_punct("{") {
                self.block_expr()?
            } else {
                return self.unexpected("`{` or `if` after `else`");
            };
            end = e.span;
            Some(Box::new(e))
        } else {
            None
        };
        Ok(Expr { kind: ExprKind::If { cond: Box::new(cond), then, else_ }, span: if_span.to(end) })
    }

    /// [gram.expr] `match_expr`. Arms are separated by commas; an arm whose
    /// body is a block needs none.
    pub(super) fn match_expr(&mut self) -> PResult<Expr> {
        let kw = self.bump(); // match
        let scrutinee = self.with_no_struct(true, |p| p.expr_no_assign())?;
        if !self.tok().is_punct("{") {
            return self.unexpected("`{` after the `match` value");
        }
        self.bump();
        let mut arms = Vec::new();
        self.with_no_struct(false, |p| {
            loop {
                if p.tok().is_punct("}") {
                    break;
                }
                if matches!(p.tok().kind, TokenKind::Eof) {
                    return p.unexpected("`}` to close the `match`");
                }
                match p.match_arm() {
                    Ok(arm) => arms.push(arm),
                    // Report one error per arm and continue with the next.
                    Err(()) => p.skip_arm(),
                }
            }
            Ok(())
        })?;
        let close = self.bump().span;
        Ok(Expr { kind: ExprKind::Match { scrutinee: Box::new(scrutinee), arms }, span: kw.span.to(close) })
    }

    pub(super) fn match_arm(&mut self) -> PResult<MatchArm> {
        let pat = self.pattern()?;
        // A guard ends at `=>`, so it is parsed below the level where
        // `name =>` would start a closure.
        let guard = if self.tok().is_kw(Kw::If) {
            self.bump();
            Some(self.binary(0)?)
        } else {
            None
        };
        self.expect_punct("=>")?;
        let body = if self.tok().is_punct("{") {
            let b = self.block_expr()?;
            self.eat_punct(",");
            b
        } else {
            let e = self.expr()?;
            let t = self.tok().clone();
            if assign_op(&t).is_some() && (!t.nl_before || is_continuation(&t)) {
                self.diags.push(
                    Diagnostic::error(
                        "E0201",
                        t.span,
                        "assignment is a statement and cannot be used as a value",
                    )
                    .with_help("put the assignment in a block: `pattern => { x += 1 }`"),
                );
                return Err(());
            }
            if !self.eat_punct(",") && !self.tok().is_punct("}") {
                return self.unexpected("`,` or `}` after a match arm");
            }
            e
        };
        Ok(MatchArm { pat, guard, body })
    }

    /// Error recovery in a `match`: skips to the `,` after the arm (or
    /// the `}` that closes the match), at the same nesting depth.
    pub(super) fn skip_arm(&mut self) {
        let mut depth = 0usize;
        loop {
            let t = self.tok();
            if matches!(t.kind, TokenKind::Eof) {
                return;
            }
            if depth == 0 && t.is_punct("}") {
                return;
            }
            if depth == 0 && t.is_punct(",") {
                self.bump();
                return;
            }
            if t.is_punct("(") || t.is_punct("[") || t.is_punct("{") {
                depth += 1;
            } else if t.is_punct(")") || t.is_punct("]") || t.is_punct("}") {
                depth = depth.saturating_sub(1);
            }
            self.bump();
        }
    }

    pub(super) fn block_expr(&mut self) -> PResult<Expr> {
        let b = self.block()?;
        let span = b.span;
        Ok(Expr { kind: ExprKind::Block(b), span })
    }

    #[allow(clippy::excessive_nesting, clippy::too_many_lines)] // size debt: split this function
    pub(super) fn primary(&mut self) -> PResult<Expr> {
        let t = self.tok().clone();
        match &t.kind {
            TokenKind::Str(lit) => {
                let kind = lit.kind;
                match kind {
                    StrKind::Bytes => return self.unsupported("byte strings are"),
                    StrKind::C => return self.unsupported("C strings are"),
                    _ => {}
                }
                self.bump();
                let mut pieces = Vec::new();
                for part in &lit.parts {
                    match part {
                        StrPart::Text(s) => pieces.push(StrPiece::Text(s.clone())),
                        StrPart::Interp { src, spec, span } => {
                            let exact = kind != StrKind::Multiline;
                            let expr = self.interpolation(src, *span, exact)?;
                            pieces.push(StrPiece::Interp { expr: Box::new(expr), spec: spec.clone() });
                        }
                    }
                }
                Ok(Expr { kind: ExprKind::Str(pieces), span: t.span })
            }
            // A labeled loop used as a value: `const x = name: loop { ... }`.
            TokenKind::Ident(_)
                if self.nth(1).is_punct(":")
                    && matches!(self.nth(2).kind, TokenKind::Kw(Kw::Loop | Kw::While | Kw::For)) =>
            {
                self.block_like()
            }
            TokenKind::Ident(name) => {
                self.bump();
                Ok(Expr { kind: ExprKind::Name(Ident { name: name.clone(), span: t.span }), span: t.span })
            }
            TokenKind::Int { digits, suffix } => {
                self.bump();
                Ok(Expr {
                    kind: ExprKind::Int { digits: digits.clone(), suffix: suffix.clone() },
                    span: t.span,
                })
            }
            TokenKind::Kw(Kw::True | Kw::False) => {
                self.bump();
                Ok(Expr { kind: ExprKind::Bool(t.is_kw(Kw::True)), span: t.span })
            }
            TokenKind::Punct("(") => {
                self.bump();
                if self.tok().is_punct(")") {
                    let close = self.bump().span;
                    return Ok(Expr { kind: ExprKind::Unit, span: t.span.to(close) });
                }
                let inner = self.with_no_struct(false, |p| p.expr_no_assign())?;
                if self.tok().is_punct(",") {
                    let mut elems = vec![inner];
                    self.with_no_struct(false, |p| {
                        while p.eat_punct(",") {
                            if p.tok().is_punct(")") {
                                break;
                            }
                            elems.push(p.expr_no_assign()?);
                        }
                        Ok(())
                    })?;
                    let close = self.expect_punct(")")?;
                    if elems.len() == 1 {
                        return self.one_tuple(t.span.to(close));
                    }
                    return Ok(Expr { kind: ExprKind::Tuple(elems), span: t.span.to(close) });
                }
                let close = self.expect_punct(")")?;
                Ok(Expr { kind: ExprKind::Paren(Box::new(inner)), span: t.span.to(close) })
            }
            TokenKind::Kw(Kw::If) => self.if_expr(),
            TokenKind::Punct("{") => self.block_expr(),
            TokenKind::Float { text, suffix } => {
                self.bump();
                Ok(Expr {
                    kind: ExprKind::Float { text: text.clone(), suffix: suffix.clone() },
                    span: t.span,
                })
            }
            // A byte literal is a `u8` ([lex.literal.char]).
            TokenKind::Byte(v) => {
                self.bump();
                Ok(Expr {
                    kind: ExprKind::Int { digits: v.to_string(), suffix: Some("u8".into()) },
                    span: t.span,
                })
            }
            TokenKind::Char(c) => {
                self.bump();
                Ok(Expr { kind: ExprKind::Char(*c), span: t.span })
            }
            TokenKind::Kw(Kw::Match) => self.match_expr(),
            TokenKind::Kw(Kw::Loop | Kw::While | Kw::For) => self.block_like(),
            TokenKind::Kw(Kw::Return | Kw::Break | Kw::Continue) => self.jump(),
            TokenKind::Kw(Kw::Unsafe) if self.nth(1).is_punct("{") => {
                self.bump();
                let b = self.block()?;
                let span = t.span.to(b.span);
                Ok(Expr { kind: ExprKind::Unsafe(b), span })
            }
            TokenKind::Kw(Kw::Unsafe) => self.unexpected("`{` after `unsafe`"),
            TokenKind::Kw(Kw::Comptime) => self.unsupported("`comptime` is"),
            TokenKind::Kw(Kw::Asm) => self.unsupported("inline assembly is"),
            TokenKind::Kw(Kw::SelfValue | Kw::SelfType) => {
                self.bump();
                let name = if t.is_kw(Kw::SelfValue) { "self" } else { "Self" };
                Ok(Expr { kind: ExprKind::Name(Ident { name: name.into(), span: t.span }), span: t.span })
            }
            TokenKind::Kw(Kw::Mut) => self.unsupported("closures are"),
            TokenKind::Punct("[") => {
                self.bump();
                self.with_no_struct(false, |p| {
                    if p.tok().is_punct("]") {
                        let close = p.bump().span;
                        return Ok(Expr { kind: ExprKind::Array(Vec::new()), span: t.span.to(close) });
                    }
                    let first = p.expr_no_assign()?;
                    if p.eat_punct(";") {
                        let count = p.expr_no_assign()?;
                        let close = p.expect_punct("]")?;
                        return Ok(Expr {
                            kind: ExprKind::Repeat { value: Box::new(first), count: Box::new(count) },
                            span: t.span.to(close),
                        });
                    }
                    let mut elems = vec![first];
                    while p.eat_punct(",") {
                        if p.tok().is_punct("]") {
                            break;
                        }
                        elems.push(p.expr_no_assign()?);
                    }
                    let close = p.expect_punct("]")?;
                    Ok(Expr { kind: ExprKind::Array(elems), span: t.span.to(close) })
                })
            }
            TokenKind::Punct(".") if matches!(self.nth(1).kind, TokenKind::Ident(_)) => {
                self.bump();
                let name = self.ident("a variant name")?;
                let span = t.span.to(name.span);
                Ok(Expr { kind: ExprKind::InferredVariant(name), span })
            }
            _ => self.unexpected("an expression"),
        }
    }

    /// After `(` with an identifier next: scans to the matching `)` and
    /// reports whether `=>` follows (a closure parameter list,
    /// [gram.ambiguity]).
    /// A closure: `x => e` or `(a, mut b: T) -> R => e` ([expr.closure]).
    pub(super) fn closure(&mut self) -> PResult<Expr> {
        let start = self.tok().span;
        let mut params = Vec::new();
        if self.eat_punct("(") {
            while !self.tok().is_punct(")") {
                let mode = if self.tok().is_kw(Kw::Mut) {
                    self.bump();
                    ParamMode::Mut
                } else if self.tok().is_kw(Kw::Take) {
                    self.bump();
                    ParamMode::Take
                } else {
                    ParamMode::Borrow
                };
                let name = self.ident("a closure parameter")?;
                let ty = if self.eat_punct(":") { Some(self.type_expr()?) } else { None };
                params.push(ClosureParam { mode, name, ty });
                if !self.eat_punct(",") && !self.tok().is_punct(")") {
                    return self.unexpected("`,` or `)`");
                }
            }
            self.bump();
        } else {
            let name = self.ident("a closure parameter")?;
            params.push(ClosureParam { mode: ParamMode::Borrow, name, ty: None });
        }
        let ret = if self.eat_punct("->") { Some(self.type_expr()?) } else { None };
        self.expect_punct("=>")?;
        let body = self.with_no_struct(false, |p| p.expr_no_assign())?;
        let span = start.to(body.span);
        Ok(Expr { kind: ExprKind::Closure { params, ret, body: Box::new(body) }, span })
    }

    /// Whether the parenthesized list whose contents start at token `i` is
    /// followed by `=>` or `->` (a closure parameter list).
    pub(super) fn parens_then_arrow(&self, start: usize) -> bool {
        let mut depth = 1usize;
        let mut i = start;
        while i < self.toks.len() {
            match &self.toks[i].kind {
                TokenKind::Punct("(") => depth += 1,
                TokenKind::Punct(")") => {
                    depth -= 1;
                    if depth == 0 {
                        return self.toks.get(i + 1).is_some_and(|t| t.is_punct("=>") || t.is_punct("->"));
                    }
                }
                TokenKind::Eof => return false,
                _ => {}
            }
            i += 1;
        }
        false
    }

    /// Parses the expression inside `{...}` of an interpolated string.
    /// `span` is the expression's position in the file; if the position is
    /// not exact (multi-line strings), every diagnostic points at `span`.
    pub(super) fn interpolation(&mut self, src: &str, span: Span, exact: bool) -> PResult<Expr> {
        let (mut toks, ldiags) = lexer::lex(src);
        for t in &mut toks {
            t.span = if exact { Span::new(t.span.start + span.start, t.span.end + span.start) } else { span };
            t.nl_before = false;
        }
        for mut d in ldiags.items {
            d.span = if exact { Span::new(d.span.start + span.start, d.span.end + span.start) } else { span };
            self.diags.push(d);
        }
        let mut sub = Parser::new(toks);
        if !exact {
            sub.span_override = Some(span);
        }
        let result = sub.expr_no_assign();
        let trailing = !sub.at_eof();
        if result.is_ok() && trailing {
            let t = sub.tok().clone();
            sub.error("E0203", t.span, format!("unexpected {} in interpolation", t.describe()));
        }
        self.diags.extend(sub.diags);
        match result {
            Ok(e) if !trailing => Ok(e),
            _ => Err(()),
        }
    }
}
