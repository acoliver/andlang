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

    /// A type without a trailing `?` ([gram.types]).
    pub(super) fn base_type(&mut self) -> PResult<TypeExpr> {
        let t = self.tok().clone();
        match &t.kind {
            TokenKind::Ident(_) | TokenKind::Kw(Kw::SelfType) => self.named_type(&t),
            TokenKind::Punct("(") if self.nth(1).is_punct(")") => {
                let a = self.bump().span;
                let b = self.bump().span;
                Ok(TypeExpr::Unit(a.to(b)))
            }
            TokenKind::Punct("(") => self.tuple_type(),
            TokenKind::Punct("[") => self.bracket_type(),
            TokenKind::Punct("*") => self.ptr_type(),
            TokenKind::Kw(Kw::Fn) => self.fn_type(false),
            TokenKind::Kw(Kw::Extern) if matches!(self.nth(1).kind, TokenKind::Str(_)) => {
                self.bump();
                self.abi()?;
                if !self.tok().is_kw(Kw::Fn) {
                    return self.unexpected("`fn` after `extern \"C\"`");
                }
                self.fn_type(true)
            }
            TokenKind::Kw(Kw::Ref) | TokenKind::Kw(Kw::Mut)
                if t.is_kw(Kw::Ref) || self.nth(1).is_kw(Kw::Ref) =>
            {
                self.ref_type(&t)
            }
            TokenKind::Kw(Kw::Ref | Kw::Mut) => self.unexpected("a type"),
            TokenKind::Kw(Kw::Dyn) => self.unsupported("trait objects are"),
            _ => self.unexpected("a type"),
        }
    }

    /// `Name`, `Self`, `a.B`, with type arguments `Name[T, Item = U]`.
    fn named_type(&mut self, t: &Token) -> PResult<TypeExpr> {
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
            return self.type_args(path, span);
        }
        Ok(TypeExpr::Path(path, span))
    }

    /// `[T, Item = U]` after a type name.
    fn type_args(&mut self, path: Vec<Ident>, span: Span) -> PResult<TypeExpr> {
        self.bump();
        let mut args = Vec::new();
        while !self.tok().is_punct("]") {
            if matches!(self.tok().kind, TokenKind::Int { .. }) {
                // `Simd[f32, 8]`: const generics are full-profile ([gen.const]).
                return self.unsupported("const generic arguments are");
            }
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
        Ok(TypeExpr::Generic(path, args, span.to(close)))
    }

    /// `(T, U)`, or a parenthesized type `(T)`.
    fn tuple_type(&mut self) -> PResult<TypeExpr> {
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

    /// `[T]` or `[T; n]`.
    fn bracket_type(&mut self) -> PResult<TypeExpr> {
        let open = self.bump().span;
        let elem = self.type_expr()?;
        if self.eat_punct(";") {
            let len = self.array_len()?;
            let close = self.expect_punct("]")?;
            return Ok(TypeExpr::Array(Box::new(elem), len, open.to(close)));
        }
        let close = self.expect_punct("]")?;
        Ok(TypeExpr::Slice(Box::new(elem), open.to(close)))
    }

    /// The length of an array type: a literal or a constant name.
    fn array_len(&mut self) -> PResult<ArrayLen> {
        let lt = self.tok().clone();
        Ok(match &lt.kind {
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
            TokenKind::Ident(_) if self.nth(1).is_punct("]") => ArrayLen::Name(self.ident("a length")?),
            _ => return self.unsupported("array lengths other than a literal or a constant name are"),
        })
    }

    /// `*T` or `*mut T`.
    fn ptr_type(&mut self) -> PResult<TypeExpr> {
        let star = self.bump().span;
        let mutable = self.tok().is_kw(Kw::Mut);
        if mutable {
            self.bump();
        }
        let inner = self.base_type()?;
        let span = star.to(inner.span());
        Ok(TypeExpr::Ptr(mutable, Box::new(inner), span))
    }

    /// `fn(T, mut U, take V) -> R`; `c_abi` after `extern "C"`.
    fn fn_type(&mut self, c_abi: bool) -> PResult<TypeExpr> {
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
        Ok(TypeExpr::Fn(params, ret, c_abi, kw.to(end)))
    }

    /// `ref T`, `mut ref T` and `ref(static) T`; `ref T?` is `(ref T)?`.
    fn ref_type(&mut self, t: &Token) -> PResult<TypeExpr> {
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
        // `ref T?` is `(ref T)?` ([gram.types]).
        let inner = self.base_type()?;
        let span = t.span.to(inner.span());
        Ok(TypeExpr::Ref(mutable, Box::new(inner), span))
    }
}
