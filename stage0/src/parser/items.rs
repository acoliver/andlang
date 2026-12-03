//! Items: functions, structs, enums, traits, impls, `extern` blocks and attributes ([gram.items]).

use super::*;

impl Parser {
    // --------------------------------------------------------------- items

    pub(super) fn file(&mut self) -> File {
        let mut file = File::default();
        let mut seen_item = false;
        while !self.at_eof() {
            if self.tok().is_kw(Kw::Import) {
                self.file_import(&mut file, seen_item);
                continue;
            }
            seen_item = true;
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

    fn file_import(&mut self, file: &mut File, seen_item: bool) {
        // import_decl always consumes the import keyword, even on error.
        match self.import_decl() {
            Ok(import) => {
                if seen_item {
                    self.error("E0203", import.span, "imports must appear before items");
                }
                file.imports.push(import);
            }
            Err(()) if !(self.tok().nl_before && is_item_start(self.tok())) => self.skip_item(),
            Err(()) => {}
        }
    }

    fn import_decl(&mut self) -> PResult<ImportDecl> {
        let start = self.bump().span;
        let same_package = self.tok().is_kw(Kw::SelfValue);
        let (path, kind) = self.import_path(same_package)?;
        let span = start.to(self.prev_span());
        self.end_of_statement()?;
        Ok(ImportDecl { same_package, path, kind, span })
    }

    fn import_alias(&mut self) -> PResult<Option<Ident>> {
        if self.tok().is_kw(Kw::As) {
            self.bump();
            return Ok(Some(self.ident("an import alias")?));
        }
        Ok(None)
    }

    fn import_path(&mut self, same_package: bool) -> PResult<(Vec<Ident>, ImportKind)> {
        let root = if same_package {
            let span = self.bump().span;
            Ident { name: "self".into(), span }
        } else {
            self.ident("a package name or `self`")?
        };
        let mut path = vec![root];
        while self.eat_punct(".") {
            if self.tok().is_punct("{") {
                return Ok((path, ImportKind::Selective(self.import_items()?)));
            }
            path.push(self.ident("a module name")?);
        }
        Ok((path, ImportKind::Module { alias: self.import_alias()? }))
    }

    fn import_items(&mut self) -> PResult<Vec<ImportItem>> {
        self.expect_punct("{")?;
        let mut items = Vec::new();
        while !self.tok().is_punct("}") {
            let name = self.ident("an imported item name")?;
            let alias = self.import_alias()?;
            let span = alias.as_ref().map_or(name.span, |alias| name.span.to(alias.span));
            items.push(ImportItem { name, alias, span });
            if !self.eat_punct(",") && !self.tok().is_punct("}") {
                return self.unexpected("`,` or `}` in an import list");
            }
        }
        if items.is_empty() {
            return self.unexpected("an imported item name");
        }
        self.bump();
        Ok(items)
    }

    /// An item, or the functions of an `extern "C" { ... }` block.
    pub(super) fn items(&mut self) -> PResult<Vec<Item>> {
        let start = self.tok().span;
        let attrs = self.attributes()?;
        if self.tok().is_kw(Kw::Extern)
            && matches!(self.nth(1).kind, TokenKind::Str(_))
            && self.nth(2).is_punct("{")
        {
            if let Some((_, span)) = attrs.derives.as_ref() {
                self.error("E0203", *span, "`@derive` applies only to structs and enums");
                return Err(());
            }
            if let Some(lang) = &attrs.lang {
                self.error("E0203", lang.span, "`@lang` does not apply to `extern` blocks");
                return Err(());
            }
            return self.extern_block(attrs.link.map(|(name, _)| name));
        }
        if let Some((_, span)) = attrs.link {
            self.error("E0203", span, "`@link` applies only to `extern` blocks");
            return Err(());
        }
        Ok(vec![self.item(start, attrs)?])
    }

    /// `(C)` after `@repr` ([abi.layout]); the span of the attribute.
    fn repr(&mut self, at: Span) -> PResult<Span> {
        self.expect_punct("(")?;
        let kind = self.ident("a representation such as `C`")?;
        let close = self.tok().span;
        self.expect_punct(")")?;
        let span = at.to(close);
        match kind.name.as_str() {
            "C" => Ok(span),
            "transparent" | "packed" | "align" => {
                let msg = format!("`@repr({})` is not yet supported by stage0", kind.name);
                self.error("E0200", span, msg);
                Err(())
            }
            other => {
                self.error("E0203", kind.span, format!("unknown representation `{other}`; expected `C`"));
                Err(())
            }
        }
    }

    /// The symbol in `@export("name")`: a C identifier ([ffi.extern]).
    fn export_name(&mut self, name: Ident) -> PResult<Ident> {
        let mut chars = name.name.chars();
        let valid = chars.next().is_some_and(|c| c == '_' || c.is_ascii_alphabetic())
            && chars.all(|c| c == '_' || c.is_ascii_alphanumeric());
        if !valid {
            self.error("E0203", name.span, format!("`@export` needs a C identifier, not {:?}", name.name));
            return Err(());
        }
        Ok(name)
    }

    /// `"C"` after `extern`: the only ABI in the core profile.
    pub(super) fn abi(&mut self) -> PResult<()> {
        let abi_tok = self.bump();
        let abi = match &abi_tok.kind {
            TokenKind::Str(lit) => match lit.parts.as_slice() {
                [StrPart::Text(t)] if lit.kind == StrKind::Plain => t.clone(),
                _ => String::new(),
            },
            _ => return self.unexpected("an ABI string such as `\"C\"`"),
        };
        match abi.as_str() {
            "C" => Ok(()),
            "system" => {
                self.error("E0200", abi_tok.span, "the `\"system\"` ABI is not yet supported by stage0");
                Err(())
            }
            _ => {
                self.error("E0203", abi_tok.span, "unknown ABI: the core profile supports `extern \"C\"`");
                Err(())
            }
        }
    }

    /// The library in `@link("name")`: what follows `-l` when linking, so
    /// not empty, not an option and without whitespace ([ffi.extern]).
    fn library_name(&mut self, name: Ident) -> PResult<Ident> {
        if name.name.is_empty() || name.name.starts_with('-') || name.name.chars().any(char::is_whitespace) {
            self.error("E0203", name.span, format!("invalid library name {:?}", name.name));
            return Err(());
        }
        Ok(name)
    }

    /// `extern "C" { fn name(params) -> T ... }` ([ffi.extern]).
    pub(super) fn extern_block(&mut self, link: Option<Ident>) -> PResult<Vec<Item>> {
        self.bump(); // extern
        self.abi()?;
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
            f.vis = vis;
            f.link = link.clone();
            items.push(Item { vis, kind: ItemKind::Fn(f), span: start.to(self.prev_span()), lang: None });
        }
        Ok(items)
    }

    fn item(&mut self, start: Span, attrs: Attrs) -> PResult<Item> {
        let Attrs { derives, lang, link: _, export, repr_c, safety_doc_only } = attrs;
        let mut item = self.item_inner(start)?;
        item.lang = lang;
        if let Some(span) = repr_c {
            match &mut item.kind {
                ItemKind::Struct(s) => s.repr_c = true,
                ItemKind::Enum(_) => {
                    self.error("E0200", span, "`@repr(C)` enums are not yet supported by stage0")
                }
                _ => self.error("E0203", span, "`@repr` applies only to structs and enums"),
            }
        }
        if let Some(export) = export {
            match &mut item.kind {
                ItemKind::Fn(f) if f.c_abi => f.export = Some(export),
                // The item itself parsed, so later items are still checked.
                _ => self.error("E0203", export.span, "`@export` applies only to `extern \"C\"` functions"),
            }
        }
        if let Some(reason) = safety_doc_only {
            match &mut item.kind {
                ItemKind::Fn(f) if f.unsafe_ => f.safety_doc_only = Some(reason),
                _ => self.error("E0203", reason.span, "`@safety_doc_only` applies only to `unsafe fn`s"),
            }
        }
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
                "repr" => attrs.repr_c = Some(self.repr(at)?),
                "safety_doc_only" => attrs.safety_doc_only = Some(self.lang_name(at)?),
                "export" => {
                    let name = self.lang_name(at)?;
                    attrs.export = Some(self.export_name(name)?);
                }
                "link" => {
                    let name = self.lang_name(at)?;
                    let span = name.span;
                    attrs.link = Some((self.library_name(name)?, span));
                }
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

    pub(super) fn item_inner(&mut self, start: Span) -> PResult<Item> {
        let vis = self.visibility();
        let mut kind = self.item_kind()?;
        if let ItemKind::Fn(f) = &mut kind {
            f.vis = vis;
        }
        Ok(Item { vis, kind, span: start.to(self.prev_span()), lang: None })
    }

    /// `pub`, `pkg` or nothing ([items.vis]).
    fn visibility(&mut self) -> Visibility {
        if self.tok().is_kw(Kw::Pub) {
            self.bump();
            Visibility::Pub
        } else if self.tok().is_kw(Kw::Pkg) {
            self.bump();
            Visibility::Pkg
        } else {
            Visibility::Private
        }
    }

    /// The item after its visibility.
    fn item_kind(&mut self) -> PResult<ItemKind> {
        let t = self.tok().clone();
        match &t.kind {
            TokenKind::Kw(Kw::Fn) => Ok(ItemKind::Fn(self.fn_decl()?)),
            TokenKind::Kw(Kw::Unsafe) if self.nth(1).is_kw(Kw::Fn) => {
                self.bump();
                let mut f = self.fn_decl()?;
                f.unsafe_ = true;
                Ok(ItemKind::Fn(f))
            }
            TokenKind::Kw(Kw::Extern) => {
                self.bump();
                self.abi()?;
                if !self.tok().is_kw(Kw::Fn) {
                    return self.unexpected("`fn` after `extern \"C\"`");
                }
                let mut f = self.fn_decl()?;
                if f.body.is_none() {
                    let msg = "an `extern \"C\"` function needs a body; declare foreign functions in an `extern \"C\" { ... }` block";
                    self.error("E0203", f.sig_span, msg);
                    return Err(());
                }
                f.c_abi = true;
                Ok(ItemKind::Fn(f))
            }
            TokenKind::Kw(k @ (Kw::Comptime | Kw::Unsafe)) => {
                self.unsupported(&format!("`{}` functions and blocks are", k.as_str()))
            }
            TokenKind::Ident(s) if s == "pure" => Ok(ItemKind::Fn(self.pure_fn()?)),
            TokenKind::Ident(s)
                if s == "scoped" && matches!(self.nth(1).kind, TokenKind::Kw(Kw::Struct | Kw::Enum)) =>
            {
                self.type_item()
            }
            TokenKind::Kw(Kw::Copy | Kw::Struct | Kw::Enum) => self.type_item(),
            TokenKind::Kw(Kw::Impl) => Ok(ItemKind::Impl(self.impl_decl()?)),
            TokenKind::Kw(Kw::Static) => Ok(ItemKind::Static(self.static_decl()?)),
            TokenKind::Kw(Kw::Import) => self.unsupported("imports are"),
            TokenKind::Kw(Kw::Trait) => Ok(ItemKind::Trait(self.trait_decl()?)),
            TokenKind::Kw(Kw::Const) => Ok(ItemKind::Const(self.const_decl()?)),
            TokenKind::Kw(Kw::Type) => self.unsupported("type aliases are"),
            _ => self.unexpected("an item (`fn`, `struct`, `import`, ...)"),
        }
    }

    /// `[copy] [scoped] struct ...` or `[copy] [scoped] enum ...`
    /// ([items.struct], [own.scoped]).
    fn type_item(&mut self) -> PResult<ItemKind> {
        let copy = self.tok().is_kw(Kw::Copy);
        if copy {
            self.bump();
        }
        let scoped =
            self.tok().is_ident("scoped") && matches!(self.nth(1).kind, TokenKind::Kw(Kw::Struct | Kw::Enum));
        if scoped {
            self.bump();
        }
        if self.tok().is_kw(Kw::Struct) {
            Ok(ItemKind::Struct(self.struct_decl(copy, scoped)?))
        } else if self.tok().is_kw(Kw::Enum) {
            Ok(ItemKind::Enum(self.enum_decl(copy, scoped)?))
        } else {
            self.unexpected("`struct` or `enum` after `copy`")
        }
    }

    /// `fn name[T](params) -> R where ... { body }`, or without a body in
    /// a trait or `extern` block ([items.fn]).
    pub(super) fn fn_decl(&mut self) -> PResult<FnDecl> {
        let fn_span = self.bump().span; // fn
        let name = self.ident("a function name")?;
        let mut generics = self.generics()?;
        self.expect_punct("(")?;
        let (params, self_param) = self.param_list()?;
        self.bump(); // )
        let ret = if self.eat_punct("->") { Some(self.type_expr()?) } else { None };
        let sig_span = fn_span.to(self.prev_span());
        let mut outer_bounds = Vec::new();
        self.where_clause_outer(&mut generics, Some(&mut outer_bounds))?;
        let contracts = self.contracts()?;
        let t = self.tok().clone();
        let body = if t.is_punct("{") {
            Some(self.block()?)
        } else if t.is_punct(";") || t.nl_before || t.is_punct("}") || matches!(t.kind, TokenKind::Eof) {
            self.eat_punct(";");
            None
        } else {
            return self.unexpected("`{` to start the function body");
        };
        Ok(FnDecl {
            vis: Visibility::Private,
            name,
            generics,
            unsafe_: false,
            pure_: false,
            safety_doc_only: None,
            extern_c: false,
            link: None,
            c_abi: false,
            export: None,
            safe: false,
            params,
            ret,
            self_param,
            body,
            sig_span,
            outer_bounds,
            contracts,
        })
    }

    /// `requires`, `requires(safety)` and `ensures` clauses before a body
    /// ([contract.syntax]). Each clause is one expression; a `{` after it
    /// starts the body, not a struct literal.
    fn contracts(&mut self) -> PResult<Vec<Contract>> {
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
    fn invariants(&mut self) -> PResult<Vec<FnDecl>> {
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
                safety_doc_only: None,
                extern_c: false,
                link: None,
                c_abi: false,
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
    fn pure_fn(&mut self) -> PResult<FnDecl> {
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

    /// The parameters up to the closing `)`, which is not consumed.
    fn param_list(&mut self) -> PResult<(Vec<Param>, Option<SelfParam>)> {
        let mut params = Vec::new();
        let mut self_param = None;
        self.with_no_struct(false, |p| {
            while !p.tok().is_punct(")") {
                p.param(&mut params, &mut self_param)?;
                if !p.eat_punct(",") && !p.tok().is_punct(")") {
                    return p.unexpected("`,` or `)`");
                }
            }
            Ok(())
        })?;
        Ok((params, self_param))
    }

    /// One parameter: `[mut | take] name: T`, or `[mut | take] self`,
    /// which must come first.
    fn param(&mut self, params: &mut Vec<Param>, self_param: &mut Option<SelfParam>) -> PResult<()> {
        if self.tok().is_punct("@") {
            return self.unsupported("parameter attributes are");
        }
        if self.tok().is_punct("...") {
            return self.unsupported("variadic functions are");
        }
        let mode = if self.tok().is_kw(Kw::Mut) {
            self.bump();
            ParamMode::Mut
        } else if self.tok().is_kw(Kw::Take) {
            self.bump();
            ParamMode::Take
        } else {
            ParamMode::Borrow
        };
        if self.tok().is_kw(Kw::SelfValue) {
            let span = self.bump().span;
            if !params.is_empty() || self_param.is_some() {
                self.error("E0203", span, "`self` must be the first parameter");
                return Err(());
            }
            if self.tok().is_punct(":") {
                return self.unsupported("explicit `self` types are");
            }
            *self_param = Some((mode, span));
            return Ok(());
        }
        let name = self.ident("a parameter name")?;
        self.expect_punct(":")?;
        let ty = self.type_expr()?;
        params.push(Param { mode, name, ty });
        Ok(())
    }

    /// [gram.items] `struct_decl`, after `copy`.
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
                let vis = self.visibility();
                let fname = self.ident("a field name")?;
                self.expect_punct(":")?;
                let ty = self.type_expr()?;
                let default = if self.eat_punct("=") { Some(self.expr_no_assign()?) } else { None };
                fields.push(FieldDecl { vis, name: fname, ty, default });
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
        let invariants = self.invariants()?;
        Ok(StructDecl {
            invariants,
            generics,
            derives: Vec::new(),
            copy,
            scoped,
            repr_c: false,
            name,
            kind,
            span: kw.span.to(self.prev_span()),
        })
    }

    /// [gram.items] `enum_decl`, after `copy`.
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
                Some(self.variant_payload(&vname)?)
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

    /// `(T, name: U)` after a variant name: its payload fields.
    fn variant_payload(&mut self, vname: &Ident) -> PResult<Vec<VariantField>> {
        let open = self.bump().span;
        let mut fs = Vec::new();
        while !self.tok().is_punct(")") {
            let fname = if matches!(self.tok().kind, TokenKind::Ident(_)) && self.nth(1).is_punct(":") {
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
            let d = Diagnostic::error("E0203", open.to(close), "a variant payload needs at least one field")
                .with_help(format!("write `{}` for a variant without payload", vname.name));
            self.diags.push(d);
            return Err(());
        }
        Ok(fs)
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

    /// [gram.items] `impl_block`: `impl[T: B] Trait[A] for Type[T] where ... { ... }`.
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
        let trait_vis = trait_ref.as_ref().map(|_| Visibility::Pub);
        loop {
            // In a trait impl, a visibility modifier is redundant but allowed.
            let declared = self.visibility();
            let vis = trait_vis.unwrap_or(declared);
            let t = self.tok().clone();
            match &t.kind {
                TokenKind::Punct("}") if declared == Visibility::Private => {
                    self.bump();
                    break;
                }
                TokenKind::Punct("@") => return self.unsupported("attributes are"),
                TokenKind::Kw(Kw::Fn) => {
                    let mut f = self.fn_decl()?;
                    f.vis = vis;
                    fns.push(f);
                }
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
                    f.vis = vis;
                    fns.push(f);
                }
                TokenKind::Kw(k @ (Kw::Comptime | Kw::Unsafe | Kw::Extern)) => {
                    return self.unsupported(&format!("`{}` functions are", k.as_str()))
                }
                TokenKind::Ident(s) if s == "pure" => {
                    let mut f = self.pure_fn()?;
                    f.vis = vis;
                    fns.push(f);
                }
                _ => return self.unexpected("`fn` or `}` in an impl block"),
            }
        }
        Ok(ImplDecl { generics, trait_ref, self_ty, fns, assoc, span: kw.span.to(self.prev_span()) })
    }

    /// [gram.items] `trait_decl` ([trait.decl]).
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
