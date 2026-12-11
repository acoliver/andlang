//! Attributes before items and methods ([attr]).

use super::*;

const METHOD_ATTRS: &str = "only `@unchecked`, `@inline` and `@cold` are supported on methods by stage0";

impl Parser {
    /// `(C)` after `@repr` ([abi.layout]); the span of the attribute.
    pub(super) fn repr(&mut self, at: Span) -> PResult<Span> {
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
    pub(super) fn export_name(&mut self, name: Ident) -> PResult<Ident> {
        let mut chars = name.name.chars();
        let valid = chars.next().is_some_and(|c| c == '_' || c.is_ascii_alphabetic())
            && chars.all(|c| c == '_' || c.is_ascii_alphanumeric());
        if !valid {
            self.error("E0203", name.span, format!("`@export` needs a C identifier, not {:?}", name.name));
            return Err(());
        }
        Ok(name)
    }

    /// The library in `@link("name")`: what follows `-l` when linking, so
    /// not empty, not an option and without whitespace ([ffi.extern]).
    pub(super) fn library_name(&mut self, name: Ident) -> PResult<Ident> {
        if name.name.is_empty() || name.name.starts_with('-') || name.name.chars().any(char::is_whitespace) {
            self.error("E0203", name.span, format!("invalid library name {:?}", name.name));
            return Err(());
        }
        Ok(name)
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
                "cfg" => attrs.cfg.push(self.cfg_attr()?),
                "unchecked" => attrs.unchecked = Some(at.to(name.span)),
                "inline" => attrs.inline = Some(self.inline_attr(at.to(name.span))?),
                "cold" => attrs.cold = Some(at.to(name.span)),
                "interrupt" => attrs.interrupt = Some(at.to(name.span)),
                "test" => attrs.test = Some(self.test_attr(at.to(name.span))?),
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

    /// The optional `(should_panic)` after `@test` ([items.test]).
    pub(super) fn test_attr(&mut self, mut span: Span) -> PResult<(TestKind, Span)> {
        if !self.eat_punct("(") {
            return Ok((TestKind::Pass, span));
        }
        let arg = self.ident("`should_panic`")?;
        if arg.name != "should_panic" {
            let msg = format!("unknown test option `{}`; expected `should_panic`", arg.name);
            self.error("E0203", arg.span, &msg);
            return Err(());
        }
        span = span.to(self.tok().span);
        self.expect_punct(")")?;
        Ok((TestKind::ShouldPanic, span))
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

    /// The optional `(never)` after `@inline`.
    fn inline_attr(&mut self, mut span: Span) -> PResult<(InlineHint, Span)> {
        if !self.eat_punct("(") {
            return Ok((InlineHint::Inline, span));
        }
        let arg = self.ident("`never`")?;
        if arg.name != "never" {
            let msg = format!("unknown inline option `{}`; expected `never`", arg.name);
            self.error("E0203", arg.span, &msg);
            return Err(());
        }
        span = span.to(self.tok().span);
        self.expect_punct(")")?;
        Ok((InlineHint::Never, span))
    }

    /// A method after its attributes: stage0 supports the function
    /// attributes `@unchecked`, `@inline` and `@cold` there.
    /// `vis` was declared before the attributes; a trait impl's methods
    /// have the trait's visibility, `trait_vis`.
    pub(super) fn attributed_method(
        &mut self,
        vis: Visibility,
        trait_vis: Option<Visibility>,
    ) -> PResult<FnDecl> {
        let at = self.tok().span;
        let attrs = self.attributes()?;
        let Attrs {
            unchecked,
            inline,
            cold,
            derives: None,
            lang: None,
            link: None,
            export: None,
            repr_c: None,
            safety_doc_only: None,
            test: None,
            cfg,
            interrupt: None,
        } = attrs
        else {
            self.error("E0200", at, METHOD_ATTRS);
            return Err(());
        };
        if !cfg.is_empty() {
            self.error("E0200", at, METHOD_ATTRS);
            return Err(());
        }
        let vis = match (trait_vis, self.visibility()) {
            (Some(fixed), _) => fixed,
            (None, Visibility::Private) => vis,
            (None, declared) => declared,
        };
        if !self.tok().is_kw(Kw::Fn) {
            return self.unexpected("`fn` after the method's attributes");
        }
        let mut f = self.fn_decl()?;
        f.vis = vis;
        f.unchecked = unchecked.is_some();
        f.inline = if cold.is_some() { Some(InlineHint::Cold) } else { inline.map(|(hint, _)| hint) };
        Ok(f)
    }
}
