//! Patterns ([gram.pat]).

use super::*;

impl Parser {
    // ------------------------------------------------------------- patterns

    /// [gram.pat] `pattern`: alternatives separated by `|`.
    pub(super) fn pattern(&mut self) -> PResult<Pat> {
        let first = self.pattern_alt()?;
        if !self.tok().is_punct("|") {
            return Ok(first);
        }
        let mut alts = vec![first];
        while self.tok().is_punct("|") {
            self.bump();
            alts.push(self.pattern_alt()?);
        }
        let span = alts[0].span().to(alts.last().unwrap().span());
        Ok(Pat::Or(alts, span))
    }

    /// A literal pattern: integer, float, string or bool, optionally negated.
    pub(super) fn literal_pat(&mut self) -> PResult<Expr> {
        let t = self.tok().clone();
        match &t.kind {
            TokenKind::Punct("-")
                if matches!(self.nth(1).kind, TokenKind::Int { .. } | TokenKind::Float { .. }) =>
            {
                self.bump();
                let inner = self.literal_pat()?;
                let span = t.span.to(inner.span);
                Ok(Expr { kind: ExprKind::Unary { op: UnOp::Neg, operand: Box::new(inner) }, span })
            }
            TokenKind::Int { .. } | TokenKind::Float { .. } | TokenKind::Kw(Kw::True | Kw::False) => {
                self.primary()
            }
            TokenKind::Str(lit) => {
                if lit.parts.iter().any(|p| matches!(p, StrPart::Interp { .. })) {
                    self.error("E0203", t.span, "a string pattern cannot contain interpolation");
                    return Err(());
                }
                self.primary()
            }
            TokenKind::Byte(_) | TokenKind::Char(_) => self.primary(),
            _ => self.unexpected("a literal"),
        }
    }

    pub(super) fn starts_literal(&self) -> bool {
        match &self.tok().kind {
            TokenKind::Int { .. } | TokenKind::Float { .. } | TokenKind::Str(_) => true,
            TokenKind::Char(_) | TokenKind::Byte(_) => true,
            TokenKind::Kw(Kw::True | Kw::False) => true,
            TokenKind::Punct("-") => {
                matches!(self.nth(1).kind, TokenKind::Int { .. } | TokenKind::Float { .. })
            }
            _ => false,
        }
    }

    #[allow(clippy::too_many_lines)] // size debt: split this function
    pub(super) fn pattern_alt(&mut self) -> PResult<Pat> {
        let t = self.tok().clone();
        if self.starts_literal() {
            let lo = self.literal_pat()?;
            let n = self.tok().clone();
            if (n.is_punct("..") || n.is_punct("..=")) && !n.nl_before {
                let inclusive = n.is_punct("..=");
                self.bump();
                let hi = if self.starts_literal() { Some(self.literal_pat()?) } else { None };
                if hi.is_none() && inclusive {
                    self.error("E0203", n.span, "a `..=` range pattern needs an end");
                    return Err(());
                }
                let span = lo.span.to(self.prev_span());
                return Ok(Pat::Range { lo, hi, inclusive, span });
            }
            return Ok(Pat::Lit(lo));
        }
        match &t.kind {
            TokenKind::Underscore => {
                self.bump();
                Ok(Pat::Wild(t.span))
            }
            TokenKind::Punct("(") => {
                self.bump();
                let mut elems = Vec::new();
                let mut comma = false;
                while !self.tok().is_punct(")") {
                    elems.push(self.pattern()?);
                    if self.eat_punct(",") {
                        comma = true;
                    } else if !self.tok().is_punct(")") {
                        return self.unexpected("`,` or `)`");
                    }
                }
                let close = self.bump().span;
                let span = t.span.to(close);
                match elems.len() {
                    0 => Ok(Pat::Unit(span)),
                    1 if comma => self.one_tuple(span),
                    1 => Ok(elems.pop().unwrap()),
                    _ => Ok(Pat::Tuple(elems, span)),
                }
            }
            TokenKind::Punct("[") => self.unsupported("slice patterns are"),
            TokenKind::Punct(".") if matches!(self.nth(1).kind, TokenKind::Ident(_)) => {
                self.bump();
                let name = self.ident("a variant name")?;
                self.variant_pat(Vec::new(), true, name, t.span)
            }
            TokenKind::Kw(Kw::Ref) => self.unsupported("`ref` bindings are"),
            TokenKind::Kw(Kw::Mut) if self.nth(1).is_kw(Kw::Ref) => self.unsupported("`ref` bindings are"),
            TokenKind::Kw(Kw::Var) => {
                self.bump();
                let name = self.ident("a name")?;
                self.binding_pat(name, true, t.span)
            }
            TokenKind::Ident(_) | TokenKind::Kw(Kw::SelfType) => {
                let mut path = if t.is_kw(Kw::SelfType) {
                    self.bump();
                    vec![Ident { name: "Self".into(), span: t.span }]
                } else {
                    vec![self.ident("a name")?]
                };
                while self.tok().is_punct(".") && matches!(self.nth(1).kind, TokenKind::Ident(_)) {
                    self.bump();
                    path.push(self.ident("a name")?);
                }
                let n = self.tok().clone();
                if n.is_punct("(") && !n.nl_before {
                    let name = path.pop().unwrap();
                    return self.variant_pat(path, false, name, t.span);
                }
                if n.is_punct("{") && !n.nl_before && !self.no_struct {
                    return self.struct_pat(path, t.span);
                }
                if path.len() > 1 {
                    let name = path.pop().unwrap();
                    let span = t.span.to(name.span);
                    return Ok(Pat::Variant { path, dot: false, name, fields: None, rest: false, span });
                }
                if path[0].name == "Self" {
                    return self.unexpected("`.Variant` or `{` after `Self` in a pattern");
                }
                let name = path.pop().unwrap();
                self.binding_pat(name, false, t.span)
            }
            _ => self.unexpected("a pattern"),
        }
    }

    /// `name` or `name @ subpattern`, after `var` if `var`.
    pub(super) fn binding_pat(&mut self, name: Ident, var: bool, start: Span) -> PResult<Pat> {
        let sub = if self.eat_punct("@") { Some(Box::new(self.pattern_alt()?)) } else { None };
        let span = start.to(self.prev_span());
        Ok(Pat::Bind { name, var, sub, span })
    }

    /// The rest of a variant pattern after its name: an optional
    /// parenthesized list of (possibly named) field patterns and `..`.
    #[allow(clippy::excessive_nesting)] // size debt: split this function
    pub(super) fn variant_pat(
        &mut self,
        path: Vec<Ident>,
        dot: bool,
        name: Ident,
        start: Span,
    ) -> PResult<Pat> {
        if !self.tok().is_punct("(") || self.tok().nl_before {
            let span = start.to(name.span);
            return Ok(Pat::Variant { path, dot, name, fields: None, rest: false, span });
        }
        self.bump(); // (
        let mut fields = Vec::new();
        let mut rest = false;
        self.with_no_struct(false, |p| {
            while !p.tok().is_punct(")") {
                if p.tok().is_punct("..") {
                    p.bump();
                    rest = true;
                    p.eat_punct(",");
                    if !p.tok().is_punct(")") {
                        return p.unexpected("`)` after `..`");
                    }
                    break;
                }
                let fname = if matches!(p.tok().kind, TokenKind::Ident(_)) && p.nth(1).is_punct(":") {
                    let n = p.ident("a field name")?;
                    p.bump(); // :
                    Some(n)
                } else {
                    None
                };
                let pat = p.pattern()?;
                fields.push(FieldPat { name: fname, pat });
                if !p.eat_punct(",") && !p.tok().is_punct(")") {
                    return p.unexpected("`,` or `)`");
                }
            }
            Ok(())
        })?;
        let close = self.bump().span;
        Ok(Pat::Variant { path, dot, name, fields: Some(fields), rest, span: start.to(close) })
    }

    /// `Path { field, field: pattern, .. }`
    #[allow(clippy::excessive_nesting)] // size debt: split this function
    pub(super) fn struct_pat(&mut self, path: Vec<Ident>, start: Span) -> PResult<Pat> {
        self.bump(); // {
        let mut fields = Vec::new();
        let mut rest = false;
        self.with_no_struct(false, |p| {
            loop {
                let t = p.tok().clone();
                if t.is_punct("}") {
                    break;
                }
                if t.is_punct("..") {
                    p.bump();
                    rest = true;
                    p.eat_punct(",");
                    if !p.tok().is_punct("}") {
                        return p.unexpected("`}` after `..`");
                    }
                    break;
                }
                let is_var = p.tok().is_kw(Kw::Var);
                if is_var {
                    p.bump();
                }
                let name = p.ident("a field name")?;
                let pat = if !is_var && p.eat_punct(":") {
                    p.pattern()?
                } else {
                    Pat::Bind { name: name.clone(), var: is_var, sub: None, span: t.span.to(name.span) }
                };
                fields.push(FieldPat { name: Some(name), pat });
                let n = p.tok().clone();
                if p.eat_punct(",") || n.is_punct("}") || n.nl_before {
                    continue;
                }
                return p.unexpected("`,` or `}` in a struct pattern");
            }
            Ok(())
        })?;
        let close = self.bump().span;
        Ok(Pat::Struct { path, fields, rest, span: start.to(close) })
    }

    /// [lex.semi]: a statement ends at `;`, before `}`, at end of file, or at
    /// a line break.
    pub(super) fn end_of_statement(&mut self) -> PResult<()> {
        let t = self.tok();
        if t.is_punct(";") {
            self.bump();
            return Ok(());
        }
        if t.is_punct("}") || matches!(t.kind, TokenKind::Eof) || t.nl_before {
            return Ok(());
        }
        let t = t.clone();
        self.error("E0203", t.span, format!("expected the end of the statement, found {}", t.describe()));
        Err(())
    }
}
