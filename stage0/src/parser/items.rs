//! Items: functions, structs, enums, traits, impls, `extern` blocks and attributes ([gram.items]).

use super::*;

impl Parser {
    // --------------------------------------------------------------- items

    pub(super) fn file(&mut self) -> File {
        let mut file = File::default();
        while !self.at_eof() {
            let start = self.pos;
            match self.items() {
                Ok(items) => file.items.extend(items),
                Err(()) => {
                    if self.pos == start {
                        self.bump();
                    }
                    self.skip_item();
                }
            }
        }
        file
    }

    /// An item, or the functions of an `extern "C" { ... }` block.
    pub(super) fn items(&mut self) -> PResult<Vec<Item>> {
        if self.tok().is_kw(Kw::Extern)
            && matches!(self.nth(1).kind, TokenKind::Str(_))
            && self.nth(2).is_punct("{")
        {
            return self.extern_block();
        }
        Ok(vec![self.item()?])
    }

    /// `extern "C" { fn name(params) -> T ... }` ([ffi.extern]).
    pub(super) fn extern_block(&mut self) -> PResult<Vec<Item>> {
        self.bump(); // extern
        let abi_tok = self.bump();
        let abi = match &abi_tok.kind {
            TokenKind::Str(lit) => match lit.parts.as_slice() {
                [StrPart::Text(t)] if lit.kind == StrKind::Plain => t.clone(),
                _ => String::new(),
            },
            _ => unreachable!(),
        };
        match abi.as_str() {
            "C" => {}
            "system" => {
                self.error("E0200", abi_tok.span, "the `\"system\"` ABI is not yet supported by stage0");
                return Err(());
            }
            _ => {
                self.error("E0203", abi_tok.span, "unknown ABI: the core profile supports `extern \"C\"`");
                return Err(());
            }
        }
        self.bump(); // {
        let mut items = Vec::new();
        loop {
            let t = self.tok().clone();
            let start = t.span;
            let mut safe = false;
            match &t.kind {
                TokenKind::Punct("}") => {
                    self.bump();
                    break;
                }
                TokenKind::Punct("@") => {
                    self.bump();
                    let name = self.ident("an attribute name")?;
                    if name.name != "safe" {
                        let msg = format!("the attribute `@{}` is not yet supported by stage0", name.name);
                        self.error("E0200", start.to(name.span), &msg);
                        return Err(());
                    }
                    safe = true;
                }
                _ => {}
            }
            let vis = if self.tok().is_kw(Kw::Pub) {
                self.bump();
                Visibility::Pub
            } else if self.tok().is_kw(Kw::Pkg) {
                self.bump();
                Visibility::Pkg
            } else {
                Visibility::Private
            };
            if self.tok().is_kw(Kw::Static) {
                return self.unsupported("foreign statics are");
            }
            if !self.tok().is_kw(Kw::Fn) {
                return self.unexpected("`fn` or `}` in an `extern` block");
            }
            let mut f = self.fn_decl()?;
            if let Some(b) = &f.body {
                self.error("E0203", b.span, "a foreign function has no body; it is defined in C");
                return Err(());
            }
            f.extern_c = true;
            f.safe = safe;
            items.push(Item { vis, kind: ItemKind::Fn(f), span: start.to(self.prev_span()), lang: None });
        }
        Ok(items)
    }

    pub(super) fn item(&mut self) -> PResult<Item> {
        let start = self.tok().span;
        let Attrs { derives, lang } = self.attributes()?;
        let mut item = self.item_inner(start)?;
        item.lang = lang;
        if let Some((d, span)) = derives {
            match &mut item.kind {
                ItemKind::Struct(s) => s.derives = d,
                ItemKind::Enum(e) => e.derives = d,
                _ => {
                    self.error("E0203", span, "`@derive` applies only to structs and enums");
                    return Err(());
                }
            }
        }
        Ok(item)
    }

    /// The attributes before an item: `@derive(A, B)` ([trait.derive]) and
    /// `@lang("name")` ([attr.lang]); others are not yet supported.
    pub(super) fn attributes(&mut self) -> PResult<Attrs> {
        let mut attrs = Attrs::default();
        while self.tok().is_punct("@") {
            let at = self.bump().span;
            let name = self.ident("an attribute name")?;
            match name.name.as_str() {
                "derive" => {
                    let (names, close) = self.derive_list()?;
                    let entry = attrs.derives.get_or_insert((Vec::new(), at.to(close)));
                    entry.0.extend(names);
                }
                "lang" => attrs.lang = Some(self.lang_name(at)?),
                _ => {
                    let msg = format!("the attribute `@{}` is not yet supported by stage0", name.name);
                    self.error("E0200", at.to(name.span), &msg);
                    return Err(());
                }
            }
        }
        Ok(attrs)
    }

    /// `(A, B)` after `@derive`, and the span of the closing parenthesis.
    pub(super) fn derive_list(&mut self) -> PResult<(Vec<Ident>, Span)> {
        self.expect_punct("(")?;
        let mut names = Vec::new();
        while !self.tok().is_punct(")") {
            names.push(self.ident("a trait name")?);
            if !self.eat_punct(",") && !self.tok().is_punct(")") {
                return self.unexpected("`,` or `)`");
            }
        }
        Ok((names, self.bump().span))
    }

    /// `("name")` after `@lang`.
    pub(super) fn lang_name(&mut self, at: Span) -> PResult<Ident> {
        self.expect_punct("(")?;
        let name = match &self.tok().kind {
            TokenKind::Str(lit) if lit.kind == StrKind::Plain => match lit.parts.as_slice() {
                [StrPart::Text(t)] => t.clone(),
                _ => return self.unexpected("a plain string literal"),
            },
            _ => return self.unexpected("a string literal"),
        };
        self.bump();
        let close = self.tok().span;
        self.expect_punct(")")?;
        Ok(Ident { name, span: at.to(close) })
    }

    #[allow(clippy::too_many_lines)] // size debt: split this function
    pub(super) fn item_inner(&mut self, start: Span) -> PResult<Item> {
        let vis = if self.tok().is_kw(Kw::Pub) {
            self.bump();
            Visibility::Pub
        } else if self.tok().is_kw(Kw::Pkg) {
            self.bump();
            Visibility::Pkg
        } else {
            Visibility::Private
        };
        let t = self.tok().clone();
        match &t.kind {
            TokenKind::Kw(Kw::Fn) => {
                let f = self.fn_decl()?;
                Ok(Item { vis, kind: ItemKind::Fn(f), span: start.to(self.prev_span()), lang: None })
            }
            TokenKind::Kw(Kw::Unsafe) if self.nth(1).is_kw(Kw::Fn) => {
                self.bump();
                let mut f = self.fn_decl()?;
                f.unsafe_ = true;
                Ok(Item { vis, kind: ItemKind::Fn(f), span: start.to(self.prev_span()), lang: None })
            }
            TokenKind::Kw(Kw::Extern) => {
                self.unsupported("exported `extern \"C\"` functions (with `@export`, v0.08) are")
            }
            TokenKind::Kw(k @ (Kw::Comptime | Kw::Unsafe)) => {
                self.unsupported(&format!("`{}` functions and blocks are", k.as_str()))
            }
            TokenKind::Ident(s) if s == "pure" => self.unsupported("`pure` functions are"),
            TokenKind::Ident(s)
                if s == "scoped" && matches!(self.nth(1).kind, TokenKind::Kw(Kw::Struct | Kw::Enum)) =>
            {
                self.bump();
                if self.tok().is_kw(Kw::Struct) {
                    let s = self.struct_decl(false, true)?;
                    Ok(Item { vis, kind: ItemKind::Struct(s), span: start.to(self.prev_span()), lang: None })
                } else {
                    let e = self.enum_decl(false, true)?;
                    Ok(Item { vis, kind: ItemKind::Enum(e), span: start.to(self.prev_span()), lang: None })
                }
            }
            TokenKind::Kw(Kw::Copy)
                if self.nth(1).is_ident("scoped")
                    && matches!(self.nth(2).kind, TokenKind::Kw(Kw::Struct | Kw::Enum)) =>
            {
                self.bump();
                self.bump();
                if self.tok().is_kw(Kw::Struct) {
                    let s = self.struct_decl(true, true)?;
                    Ok(Item { vis, kind: ItemKind::Struct(s), span: start.to(self.prev_span()), lang: None })
                } else {
                    let e = self.enum_decl(true, true)?;
                    Ok(Item { vis, kind: ItemKind::Enum(e), span: start.to(self.prev_span()), lang: None })
                }
            }
            TokenKind::Kw(Kw::Struct) => {
                let s = self.struct_decl(false, false)?;
                Ok(Item { vis, kind: ItemKind::Struct(s), span: start.to(self.prev_span()), lang: None })
            }
            TokenKind::Kw(Kw::Copy) if self.nth(1).is_kw(Kw::Struct) => {
                self.bump();
                let s = self.struct_decl(true, false)?;
                Ok(Item { vis, kind: ItemKind::Struct(s), span: start.to(self.prev_span()), lang: None })
            }
            TokenKind::Kw(Kw::Impl) => {
                let i = self.impl_decl()?;
                Ok(Item { vis, kind: ItemKind::Impl(i), span: start.to(self.prev_span()), lang: None })
            }
            TokenKind::Kw(Kw::Static) => {
                let s = self.static_decl()?;
                Ok(Item { vis, kind: ItemKind::Static(s), span: start.to(self.prev_span()), lang: None })
            }
            TokenKind::Kw(Kw::Import) => self.unsupported("imports are"),
            TokenKind::Kw(Kw::Copy) if self.nth(1).is_kw(Kw::Enum) => {
                self.bump();
                let e = self.enum_decl(true, false)?;
                Ok(Item { vis, kind: ItemKind::Enum(e), span: start.to(self.prev_span()), lang: None })
            }
            TokenKind::Kw(Kw::Copy) => {
                self.bump();
                self.unexpected("`struct` or `enum` after `copy`")
            }
            TokenKind::Kw(Kw::Enum) => {
                let e = self.enum_decl(false, false)?;
                Ok(Item { vis, kind: ItemKind::Enum(e), span: start.to(self.prev_span()), lang: None })
            }
            TokenKind::Kw(Kw::Trait) => {
                let t = self.trait_decl()?;
                Ok(Item { vis, kind: ItemKind::Trait(t), span: start.to(self.prev_span()), lang: None })
            }
            TokenKind::Kw(Kw::Const) => {
                let c = self.const_decl()?;
                Ok(Item { vis, kind: ItemKind::Const(c), span: start.to(self.prev_span()), lang: None })
            }
            TokenKind::Kw(Kw::Type) => self.unsupported("type aliases are"),
            _ => self.unexpected("an item (`fn`, `struct`, `import`, ...)"),
        }
    }

    #[allow(clippy::excessive_nesting, clippy::too_many_lines)] // size debt: split this function
    pub(super) fn fn_decl(&mut self) -> PResult<FnDecl> {
        let fn_span = self.bump().span; // fn
        let name = self.ident("a function name")?;
        let mut generics = self.generics()?;
        self.expect_punct("(")?;
        let mut params = Vec::new();
        let mut self_param = None;
        self.with_no_struct(false, |p| {
            while !p.tok().is_punct(")") {
                if p.tok().is_punct("@") {
                    return p.unsupported("parameter attributes are");
                }
                if p.tok().is_punct("...") {
                    return p.unsupported("variadic functions are");
                }
                let mode = if p.tok().is_kw(Kw::Mut) {
                    p.bump();
                    ParamMode::Mut
                } else if p.tok().is_kw(Kw::Take) {
                    p.bump();
                    ParamMode::Take
                } else {
                    ParamMode::Borrow
                };
                if p.tok().is_kw(Kw::SelfValue) {
                    let span = p.bump().span;
                    if !params.is_empty() || self_param.is_some() {
                        p.error("E0203", span, "`self` must be the first parameter");
                        return Err(());
                    }
                    if p.tok().is_punct(":") {
                        return p.unsupported("explicit `self` types are");
                    }
                    self_param = Some((mode, span));
                    if !p.eat_punct(",") && !p.tok().is_punct(")") {
                        return p.unexpected("`,` or `)`");
                    }
                    continue;
                }
                let name = p.ident("a parameter name")?;
                p.expect_punct(":")?;
                let ty = p.type_expr()?;
                params.push(Param { mode, name, ty });
                if !p.eat_punct(",") && !p.tok().is_punct(")") {
                    return p.unexpected("`,` or `)`");
                }
            }
            Ok(())
        })?;
        self.bump(); // )
        let ret = if self.eat_punct("->") { Some(self.type_expr()?) } else { None };
        let sig_span = fn_span.to(self.prev_span());
        let mut outer_bounds = Vec::new();
        self.where_clause_outer(&mut generics, Some(&mut outer_bounds))?;
        let t = self.tok().clone();
        if t.is_ident("requires") || t.is_ident("ensures") {
            return self.unsupported("contracts are");
        }
        if t.is_punct("{") {
            let body = self.block()?;
            return Ok(FnDecl {
                name,
                generics,
                unsafe_: false,
                extern_c: false,
                safe: false,
                params,
                ret,
                self_param,
                body: Some(body),
                sig_span,
                outer_bounds,
            });
        }
        if t.is_punct(";") || t.nl_before || t.is_punct("}") || matches!(t.kind, TokenKind::Eof) {
            self.eat_punct(";");
            return Ok(FnDecl {
                name,
                generics,
                unsafe_: false,
                extern_c: false,
                safe: false,
                params,
                ret,
                self_param,
                body: None,
                sig_span,
                outer_bounds,
            });
        }
        self.unexpected("`{` to start the function body")
    }

    /// [gram.item] `struct_decl`, after `copy`.
    pub(super) fn struct_decl(&mut self, copy: bool, scoped: bool) -> PResult<StructDecl> {
        let kw = self.bump(); // struct
        let name = self.ident("a struct name")?;
        let mut generics = self.generics()?;
        self.where_clause(&mut generics)?;
        let t = self.tok().clone();
        let kind = if t.is_punct("{") && !t.nl_before {
            self.bump();
            let mut fields = Vec::new();
            loop {
                let t = self.tok().clone();
                if t.is_punct("}") {
                    self.bump();
                    break;
                }
                if t.is_punct("@") {
                    return self.unsupported("field attributes are");
                }
                if t.is_kw(Kw::Pub) || t.is_kw(Kw::Pkg) {
                    self.bump();
                }
                let fname = self.ident("a field name")?;
                self.expect_punct(":")?;
                let ty = self.type_expr()?;
                let default = if self.eat_punct("=") { Some(self.expr_no_assign()?) } else { None };
                fields.push(FieldDecl { name: fname, ty, default });
                let n = self.tok().clone();
                if self.eat_punct(",") || n.is_punct("}") || n.nl_before {
                    continue;
                }
                return self.unexpected("`,`, a new line or `}` after a field");
            }
            StructKind::Named(fields)
        } else if t.is_punct("(") && !t.nl_before {
            self.bump();
            let mut tys = Vec::new();
            while !self.tok().is_punct(")") {
                if self.tok().is_kw(Kw::Pub) || self.tok().is_kw(Kw::Pkg) {
                    self.bump();
                }
                tys.push(self.type_expr()?);
                if !self.eat_punct(",") && !self.tok().is_punct(")") {
                    return self.unexpected("`,` or `)`");
                }
            }
            self.bump(); // )
            self.end_of_statement()?;
            StructKind::Tuple(tys)
        } else {
            self.end_of_statement()?;
            StructKind::Unit
        };
        if self.tok().is_ident("invariant") {
            return self.unsupported("struct invariants are");
        }
        Ok(StructDecl {
            generics,
            derives: Vec::new(),
            copy,
            scoped,
            name,
            kind,
            span: kw.span.to(self.prev_span()),
        })
    }

    /// [gram.item] `enum_decl`, after `copy`.
    #[allow(clippy::excessive_nesting)] // size debt: split this function
    pub(super) fn enum_decl(&mut self, copy: bool, scoped: bool) -> PResult<EnumDecl> {
        let kw = self.bump(); // enum
        let name = self.ident("an enum name")?;
        let mut generics = self.generics()?;
        let tag_ty = if self.eat_punct(":") { Some(self.type_expr()?) } else { None };
        self.where_clause(&mut generics)?;
        if !self.tok().is_punct("{") {
            return self.unexpected("`{` to start the enum body");
        }
        self.bump();
        let mut variants = Vec::new();
        loop {
            let t = self.tok().clone();
            if t.is_punct("}") {
                self.bump();
                break;
            }
            if t.is_punct("@") {
                return self.unsupported("variant attributes are");
            }
            let vname = self.ident("a variant name")?;
            let fields = if self.tok().is_punct("(") && !self.tok().nl_before {
                let open = self.bump().span;
                let mut fs = Vec::new();
                while !self.tok().is_punct(")") {
                    let fname = if matches!(self.tok().kind, TokenKind::Ident(_)) && self.nth(1).is_punct(":")
                    {
                        let n = self.ident("a field name")?;
                        self.bump(); // :
                        Some(n)
                    } else {
                        None
                    };
                    let ty = self.type_expr()?;
                    fs.push(VariantField { name: fname, ty });
                    if !self.eat_punct(",") && !self.tok().is_punct(")") {
                        return self.unexpected("`,` or `)`");
                    }
                }
                let close = self.bump().span;
                if fs.is_empty() {
                    let d = Diagnostic::error(
                        "E0203",
                        open.to(close),
                        "a variant payload needs at least one field",
                    )
                    .with_help(format!("write `{}` for a variant without payload", vname.name));
                    self.diags.push(d);
                    return Err(());
                }
                Some(fs)
            } else {
                None
            };
            let tag = if self.eat_punct("=") { Some(self.expr_no_assign()?) } else { None };
            variants.push(VariantDecl { name: vname, fields, tag });
            let n = self.tok().clone();
            if self.eat_punct(",") || n.is_punct("}") || n.nl_before {
                continue;
            }
            return self.unexpected("`,`, a new line or `}` after a variant");
        }
        if self.tok().is_ident("invariant") {
            return self.unsupported("enum invariants are");
        }
        Ok(EnumDecl {
            generics,
            derives: Vec::new(),
            copy,
            scoped,
            name,
            tag_ty,
            variants,
            span: kw.span.to(self.prev_span()),
        })
    }

    /// `[T, U: Ord + Clone]` after a name ([gen.decl]).
    pub(super) fn generics(&mut self) -> PResult<Vec<GenericParam>> {
        let mut out = Vec::new();
        if !self.tok().is_punct("[") || self.tok().nl_before {
            return Ok(out);
        }
        self.bump();
        while !self.tok().is_punct("]") {
            if self.tok().is_kw(Kw::Comptime) {
                return self.unsupported("`comptime` generic parameters are");
            }
            let name = self.ident("a generic parameter name")?;
            let bounds = if self.eat_punct(":") { self.bounds()? } else { Vec::new() };
            out.push(GenericParam { name, bounds });
            if !self.eat_punct(",") && !self.tok().is_punct("]") {
                return self.unexpected("`,` or `]`");
            }
        }
        let close = self.bump().span;
        if out.is_empty() {
            self.error("E0203", close, "expected at least one generic parameter");
            return Err(());
        }
        Ok(out)
    }

    /// `A + B[X] + C`.
    pub(super) fn bounds(&mut self) -> PResult<Vec<TypeExpr>> {
        let mut out = vec![self.type_expr()?];
        while self.eat_punct("+") {
            out.push(self.type_expr()?);
        }
        Ok(out)
    }

    /// `where T: A + B, U: C`: adds the bounds to the named parameters.
    pub(super) fn where_clause(&mut self, generics: &mut [GenericParam]) -> PResult<()> {
        self.where_clause_outer(generics, None)
    }

    /// `outer`: where a function's bounds on other names go.
    pub(super) fn where_clause_outer(
        &mut self,
        generics: &mut [GenericParam],
        mut outer: Option<&mut Vec<GenericParam>>,
    ) -> PResult<()> {
        if !self.tok().is_kw(Kw::Where) {
            return Ok(());
        }
        self.bump();
        loop {
            let name = self.ident("a generic parameter name")?;
            self.expect_punct(":")?;
            let bounds = self.bounds()?;
            match generics.iter_mut().find(|g| g.name.name == name.name) {
                Some(g) => g.bounds.extend(bounds),
                None if outer.is_some() => outer.as_mut().unwrap().push(GenericParam { name, bounds }),
                None => {
                    let msg = format!("`{}` is not a generic parameter of this item", name.name);
                    self.error("E0305", name.span, &msg);
                    return Err(());
                }
            }
            if !self.eat_punct(",") {
                return Ok(());
            }
            if self.tok().is_punct("{") {
                return Ok(());
            }
        }
    }

    /// After `impl`, whether `[...]` is the self type (a slice) rather than
    /// generic parameters ([gram.ambiguity]).
    pub(super) fn impl_bracket_is_self_type(&self) -> bool {
        let mut depth = 0usize;
        let mut i = self.pos;
        while i < self.toks.len() {
            match &self.toks[i].kind {
                TokenKind::Punct("[") => depth += 1,
                TokenKind::Punct("]") => {
                    depth -= 1;
                    if depth == 0 {
                        return self
                            .toks
                            .get(i + 1)
                            .is_some_and(|t| t.is_punct("{") || t.is_kw(Kw::For) || t.is_kw(Kw::Where));
                    }
                }
                TokenKind::Eof => return false,
                _ => {}
            }
            i += 1;
        }
        false
    }

    /// [gram.item] `impl_block`: `impl[T: B] Trait[A] for Type[T] where ... { ... }`.
    pub(super) fn impl_decl(&mut self) -> PResult<ImplDecl> {
        let kw = self.bump(); // impl
        let mut generics = if self.tok().is_punct("[") && !self.impl_bracket_is_self_type() {
            self.generics()?
        } else {
            Vec::new()
        };
        let first = self.type_expr()?;
        let (trait_ref, self_ty) = if self.tok().is_kw(Kw::For) {
            self.bump();
            (Some(first), self.type_expr()?)
        } else {
            (None, first)
        };
        self.where_clause(&mut generics)?;
        self.expect_punct("{")?;
        let mut fns = Vec::new();
        let mut assoc = Vec::new();
        loop {
            let t = self.tok().clone();
            match &t.kind {
                TokenKind::Punct("}") => {
                    self.bump();
                    break;
                }
                TokenKind::Punct("@") => return self.unsupported("attributes are"),
                TokenKind::Kw(Kw::Pub | Kw::Pkg) => {
                    self.bump();
                }
                TokenKind::Kw(Kw::Fn) => fns.push(self.fn_decl()?),
                TokenKind::Kw(Kw::Type) => {
                    self.bump();
                    let name = self.ident("an associated type name")?;
                    self.expect_punct("=")?;
                    let ty = self.type_expr()?;
                    self.end_of_statement()?;
                    assoc.push((name, ty));
                }
                TokenKind::Kw(Kw::Const) => return self.unsupported("associated constants are"),
                TokenKind::Kw(Kw::Unsafe) if self.nth(1).is_kw(Kw::Fn) => {
                    self.bump();
                    let mut f = self.fn_decl()?;
                    f.unsafe_ = true;
                    fns.push(f);
                }
                TokenKind::Kw(k @ (Kw::Comptime | Kw::Unsafe | Kw::Extern)) => {
                    return self.unsupported(&format!("`{}` functions are", k.as_str()))
                }
                TokenKind::Ident(s) if s == "pure" => return self.unsupported("`pure` functions are"),
                _ => return self.unexpected("`fn` or `}` in an impl block"),
            }
        }
        Ok(ImplDecl { generics, trait_ref, self_ty, fns, assoc, span: kw.span.to(self.prev_span()) })
    }

    /// [gram.item] `trait_decl` ([trait.decl]).
    pub(super) fn trait_decl(&mut self) -> PResult<TraitDecl> {
        let kw = self.bump(); // trait
        let name = self.ident("a trait name")?;
        let mut generics = self.generics()?;
        let supers = if self.eat_punct(":") { self.bounds()? } else { Vec::new() };
        self.where_clause(&mut generics)?;
        self.expect_punct("{")?;
        let mut fns = Vec::new();
        let mut assoc = Vec::new();
        loop {
            let t = self.tok().clone();
            match &t.kind {
                TokenKind::Punct("}") => {
                    self.bump();
                    break;
                }
                TokenKind::Kw(Kw::Fn) => fns.push(self.fn_decl()?),
                TokenKind::Kw(Kw::Type) => {
                    self.bump();
                    let n = self.ident("an associated type name")?;
                    let bounds = if self.eat_punct(":") { self.bounds()? } else { Vec::new() };
                    self.end_of_statement()?;
                    assoc.push((n, bounds));
                }
                TokenKind::Kw(Kw::Const) => return self.unsupported("associated constants are"),
                TokenKind::Punct("@") => return self.unsupported("attributes are"),
                TokenKind::Kw(Kw::Unsafe | Kw::Comptime) => {
                    return self.unsupported("`unsafe` and `comptime` trait methods are")
                }
                _ => return self.unexpected("`fn`, `type` or `}` in a trait"),
            }
        }
        Ok(TraitDecl { name, generics, supers, fns, assoc, span: kw.span.to(self.prev_span()) })
    }

    /// `static NAME: T = expr` ([items.static]).
    pub(super) fn static_decl(&mut self) -> PResult<StaticDecl> {
        self.bump(); // static
        if self.tok().is_kw(Kw::Mut) {
            return self.unsupported("`static mut` (it needs `unsafe`) is");
        }
        let name = self.ident("a static name")?;
        self.expect_punct(":")?;
        let ty = self.type_expr()?;
        self.expect_punct("=")?;
        let value = self.expr_no_assign()?;
        self.end_of_statement()?;
        Ok(StaticDecl { name, ty, value })
    }

    /// `const NAME: T = expr` at module level ([items.const]).
    pub(super) fn const_decl(&mut self) -> PResult<ConstDecl> {
        self.bump(); // const
        let name = match &self.tok().kind {
            TokenKind::Ident(_) => self.ident("a constant name")?,
            TokenKind::Punct("(") => return self.unsupported("destructuring constants are"),
            _ => return self.unexpected("a constant name"),
        };
        let ty = if self.eat_punct(":") { Some(self.type_expr()?) } else { None };
        self.expect_punct("=")?;
        let value = self.expr_no_assign()?;
        self.end_of_statement()?;
        Ok(ConstDecl { name, ty, value })
    }
}
