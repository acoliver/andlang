//! Type expressions and generic parameters ([gram.types]).

use super::*;

impl Parser {
    // ---------------------------------------------------------------- types

    pub(super) fn type_expr(&mut self) -> PResult<TypeExpr> {
        let base = self.base_type()?;
        if self.tok().is_punct("?") && !self.tok().nl_before {
            let q = self.bump().span;
            let span = base.span().to(q);
            return Ok(TypeExpr::Optional(Box::new(base), span));
        }
        Ok(base)
    }

    #[allow(clippy::excessive_nesting, clippy::too_many_lines)] // size debt: split this function
    pub(super) fn base_type(&mut self) -> PResult<TypeExpr> {
        let t = self.tok().clone();
        match &t.kind {
            TokenKind::Ident(_) | TokenKind::Kw(Kw::SelfType) => {
                let mut path = if t.is_kw(Kw::SelfType) {
                    self.bump();
                    vec![Ident { name: "Self".into(), span: t.span }]
                } else {
                    vec![self.ident("a type")?]
                };
                while self.tok().is_punct(".") && matches!(self.nth(1).kind, TokenKind::Ident(_)) {
                    self.bump();
                    path.push(self.ident("a type name")?);
                }
                let span = path[0].span.to(path.last().unwrap().span);
                if self.tok().is_punct("[") && !self.tok().nl_before {
                    self.bump();
                    let mut args = Vec::new();
                    while !self.tok().is_punct("]") {
                        if matches!(self.tok().kind, TokenKind::Ident(_)) && self.nth(1).is_punct("=") {
                            let n = self.ident("an associated type name")?;
                            self.bump(); // =
                            let t = self.type_expr()?;
                            let span = n.span.to(t.span());
                            args.push(TypeExpr::Assoc(n, Box::new(t), span));
                        } else {
                            args.push(self.type_expr()?);
                        }
                        if !self.eat_punct(",") && !self.tok().is_punct("]") {
                            return self.unexpected("`,` or `]`");
                        }
                    }
                    let close = self.bump().span;
                    if args.is_empty() {
                        self.error("E0203", span.to(close), "expected at least one type argument");
                        return Err(());
                    }
                    return Ok(TypeExpr::Generic(path, args, span.to(close)));
                }
                Ok(TypeExpr::Path(path, span))
            }
            TokenKind::Punct("(") if self.nth(1).is_punct(")") => {
                let a = self.bump().span;
                let b = self.bump().span;
                Ok(TypeExpr::Unit(a.to(b)))
            }
            TokenKind::Punct("(") => {
                let open = self.bump().span;
                let mut elems = Vec::new();
                let mut comma = false;
                while !self.tok().is_punct(")") {
                    elems.push(self.type_expr()?);
                    if self.eat_punct(",") {
                        comma = true;
                    } else if !self.tok().is_punct(")") {
                        return self.unexpected("`,` or `)`");
                    }
                }
                let close = self.bump().span;
                if elems.len() == 1 && comma {
                    return self.one_tuple(open.to(close));
                }
                if elems.len() == 1 {
                    // `(T)` is a parenthesized type.
                    return Ok(elems.pop().unwrap());
                }
                Ok(TypeExpr::Tuple(elems, open.to(close)))
            }
            TokenKind::Punct("[") => {
                let open = self.bump().span;
                let elem = self.type_expr()?;
                if self.eat_punct(";") {
                    let lt = self.tok().clone();
                    let len = match &lt.kind {
                        TokenKind::Int { digits, suffix: None | Some(_) } => match parse_u64(digits) {
                            Some(n) => {
                                self.bump();
                                ArrayLen::Lit(n)
                            }
                            None => {
                                self.error("E0105", lt.span, "the array length does not fit in `usize`");
                                return Err(());
                            }
                        },
                        TokenKind::Ident(_) if self.nth(1).is_punct("]") => {
                            ArrayLen::Name(self.ident("a length")?)
                        }
                        _ => {
                            return self
                                .unsupported("array lengths other than a literal or a constant name are")
                        }
                    };
                    let close = self.expect_punct("]")?;
                    return Ok(TypeExpr::Array(Box::new(elem), len, open.to(close)));
                }
                let close = self.expect_punct("]")?;
                Ok(TypeExpr::Slice(Box::new(elem), open.to(close)))
            }
            TokenKind::Punct("*") => {
                let star = self.bump().span;
                let mutable = self.tok().is_kw(Kw::Mut);
                if mutable {
                    self.bump();
                }
                let inner = self.base_type()?;
                let span = star.to(inner.span());
                Ok(TypeExpr::Ptr(mutable, Box::new(inner), span))
            }
            TokenKind::Kw(Kw::Fn) => {
                let kw = self.bump().span;
                self.expect_punct("(")?;
                let mut params = Vec::new();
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
                    params.push((mode, self.type_expr()?));
                    if !self.eat_punct(",") && !self.tok().is_punct(")") {
                        return self.unexpected("`,` or `)`");
                    }
                }
                let close = self.bump().span;
                let ret = if self.eat_punct("->") { Some(Box::new(self.type_expr()?)) } else { None };
                let end = ret.as_ref().map(|r| r.span()).unwrap_or(close);
                Ok(TypeExpr::Fn(params, ret, kw.to(end)))
            }
            TokenKind::Kw(Kw::Ref) | TokenKind::Kw(Kw::Mut)
                if t.is_kw(Kw::Ref) || self.nth(1).is_kw(Kw::Ref) =>
            {
                let mutable = t.is_kw(Kw::Mut);
                if mutable {
                    self.bump();
                }
                self.bump(); // ref
                if self.tok().is_punct("(") {
                    if !mutable && self.nth(1).is_kw(Kw::Static) && self.nth(2).is_punct(")") {
                        self.bump();
                        self.bump();
                        self.bump();
                        let inner = self.type_expr()?;
                        let span = t.span.to(inner.span());
                        return Ok(TypeExpr::StaticRef(Box::new(inner), span));
                    }
                    return self.unsupported("explicit origins are");
                }
                // `ref T?` is `(ref T)?` ([gram.type]).
                let inner = self.base_type()?;
                let span = t.span.to(inner.span());
                Ok(TypeExpr::Ref(mutable, Box::new(inner), span))
            }
            TokenKind::Kw(Kw::Ref | Kw::Mut) => self.unexpected("a type"),
            TokenKind::Kw(Kw::Dyn) => self.unsupported("trait objects are"),
            _ => self.unexpected("a type"),
        }
    }
}
