//! Recursive-descent parser ([gram.*]). Statement termination by line
//! breaks ([lex.semi]) is applied here using each token's `nl_before` flag.
//!
//! Stage0 grows milestone by milestone. Constructs that are valid Andlang but
//! not implemented yet are reported as E0200 ("not yet supported by stage0")
//! and skipped, never as syntax errors, so the parser can be tested against
//! the tree-sitter corpus and the doc examples from the start ([gram.check]).

use crate::ast::*;
use crate::diag::{Diagnostic, Diagnostics};
use crate::lexer::{self, Kw, StrKind, StrPart, Token, TokenKind};
use crate::source::Span;

/// Err means a diagnostic was already reported and the caller should
/// recover by skipping.
type PResult<T> = Result<T, ()>;

pub fn parse(tokens: Vec<Token>) -> (File, Diagnostics) {
    let mut p = Parser::new(tokens);
    let file = p.file();
    (file, p.diags)
}

struct Parser {
    toks: Vec<Token>,
    pos: usize,
    diags: Diagnostics,
    /// In a condition position ([gram.constraints]) a `{` after a path
    /// starts the body, never a struct literal.
    no_struct: bool,
    /// Span override for tokens re-lexed from a multi-line string, whose
    /// positions inside the source are not tracked.
    span_override: Option<Span>,
    /// Labels of the enclosing loops ("" for unlabeled loops). `break name`
    /// takes a label only if `name` is one of them ([gram.expr]).
    labels: Vec<String>,
}

/// Tokens that, at the start of a line, continue the previous line
/// ([lex.semi]). Must agree with grammar/tree-sitter-andlang/src/scanner.c.
pub fn is_continuation(t: &Token) -> bool {
    match &t.kind {
        TokenKind::Punct(p) => {
            matches!(
                p.as_bytes()[0],
                b'+' | b'%' | b'^' | b'=' | b'<' | b'>' | b'&' | b'|' | b',' | b')' | b']' | b'/'
            ) || matches!(*p, "-=" | "->" | "*=" | "!=" | "." | "?.")
        }
        TokenKind::Kw(k) => matches!(k, Kw::As | Kw::AsQ | Kw::AsBang | Kw::Is | Kw::Else | Kw::Where),
        TokenKind::Ident(s) => matches!(s.as_str(), "requires" | "ensures" | "invariant" | "decreases"),
        _ => false,
    }
}

fn is_item_start(t: &Token) -> bool {
    match &t.kind {
        TokenKind::Kw(k) => matches!(
            k,
            Kw::Fn
                | Kw::Struct
                | Kw::Enum
                | Kw::Trait
                | Kw::Impl
                | Kw::Const
                | Kw::Static
                | Kw::Type
                | Kw::Extern
                | Kw::Import
                | Kw::Pub
                | Kw::Pkg
                | Kw::Comptime
                | Kw::Unsafe
                | Kw::Copy
        ),
        TokenKind::Punct("@") => true,
        TokenKind::Ident(s) => s == "scoped" || s == "pure",
        TokenKind::Eof => true,
        _ => false,
    }
}

/// Binary operators and their binding power (higher binds tighter),
/// [gram.expr] levels 4 to 12.
fn binary_op(t: &Token) -> Option<(BinOp, u8)> {
    let TokenKind::Punct(p) = &t.kind else { return None };
    Some(match *p {
        "*" => (BinOp::Mul, 10),
        "/" => (BinOp::Div, 10),
        "%" => (BinOp::Rem, 10),
        "+" => (BinOp::Add, 9),
        "-" => (BinOp::Sub, 9),
        "<<" => (BinOp::Shl, 8),
        ">>" => (BinOp::Shr, 8),
        "&" => (BinOp::BitAnd, 7),
        "^" => (BinOp::BitXor, 6),
        "|" => (BinOp::BitOr, 5),
        "==" => (BinOp::Eq, 4),
        "!=" => (BinOp::Ne, 4),
        "<" => (BinOp::Lt, 4),
        ">" => (BinOp::Gt, 4),
        "<=" => (BinOp::Le, 4),
        ">=" => (BinOp::Ge, 4),
        "&&" => (BinOp::And, 3),
        "||" => (BinOp::Or, 2),
        _ => return None,
    })
}

/// An integer literal's digits (with a `0x`/`0o`/`0b` prefix, no `_`) as
/// a `u64`.
fn parse_u64(digits: &str) -> Option<u64> {
    let (radix, body) = match digits.get(..2) {
        Some("0x") => (16, &digits[2..]),
        Some("0o") => (8, &digits[2..]),
        Some("0b") => (2, &digits[2..]),
        _ => (10, digits),
    };
    u64::from_str_radix(body, radix).ok()
}

fn assign_op(t: &Token) -> Option<Option<BinOp>> {
    let TokenKind::Punct(p) = &t.kind else { return None };
    Some(match *p {
        "=" => None,
        "+=" => Some(BinOp::Add),
        "-=" => Some(BinOp::Sub),
        "*=" => Some(BinOp::Mul),
        "/=" => Some(BinOp::Div),
        "%=" => Some(BinOp::Rem),
        "&=" => Some(BinOp::BitAnd),
        "|=" => Some(BinOp::BitOr),
        "^=" => Some(BinOp::BitXor),
        "<<=" => Some(BinOp::Shl),
        ">>=" => Some(BinOp::Shr),
        _ => return None,
    })
}

impl Parser {
    fn new(toks: Vec<Token>) -> Self {
        Parser {
            toks,
            pos: 0,
            diags: Diagnostics::default(),
            no_struct: false,
            span_override: None,
            labels: Vec::new(),
        }
    }

    fn tok(&self) -> &Token {
        &self.toks[self.pos]
    }

    fn nth(&self, n: usize) -> &Token {
        let i = (self.pos + n).min(self.toks.len() - 1);
        &self.toks[i]
    }

    fn at_eof(&self) -> bool {
        matches!(self.tok().kind, TokenKind::Eof)
    }

    fn bump(&mut self) -> Token {
        let t = self.toks[self.pos].clone();
        if self.pos < self.toks.len() - 1 {
            self.pos += 1;
        }
        t
    }

    fn prev_span(&self) -> Span {
        self.toks[self.pos.saturating_sub(1)].span
    }

    fn eat_punct(&mut self, p: &str) -> bool {
        if self.tok().is_punct(p) {
            self.bump();
            true
        } else {
            false
        }
    }

    fn error(&mut self, code: &'static str, span: Span, msg: impl Into<String>) {
        let span = self.span_override.unwrap_or(span);
        self.diags.push(Diagnostic::error(code, span, msg));
    }

    /// Reports E0200 at the current token.
    fn unsupported<T>(&mut self, what: &str) -> PResult<T> {
        let span = self.tok().span;
        self.error("E0200", span, format!("{} not yet supported by stage0", what));
        Err(())
    }

    fn unexpected<T>(&mut self, expected: &str) -> PResult<T> {
        let t = self.tok().clone();
        self.error("E0203", t.span, format!("expected {}, found {}", expected, t.describe()));
        Err(())
    }

    fn expect_punct(&mut self, p: &str) -> PResult<Span> {
        if self.tok().is_punct(p) {
            Ok(self.bump().span)
        } else {
            self.unexpected(&format!("`{}`", p))
        }
    }

    fn ident(&mut self, what: &str) -> PResult<Ident> {
        match &self.tok().kind {
            TokenKind::Ident(name) => {
                let name = name.clone();
                let span = self.bump().span;
                Ok(Ident { name, span })
            }
            _ => self.unexpected(what),
        }
    }

    /// Runs `f` with the struct-literal restriction set to `no_struct`.
    fn with_no_struct<T>(&mut self, no_struct: bool, f: impl FnOnce(&mut Self) -> T) -> T {
        let saved = self.no_struct;
        self.no_struct = no_struct;
        let r = f(self);
        self.no_struct = saved;
        r
    }

    // ------------------------------------------------------------ recovery

    /// Skips to the end of the current statement: a line break (not before a
    /// continuation token), `;`, or a `}` closing the enclosing block. Bracket
    /// nesting is respected.
    fn skip_statement(&mut self) {
        let mut depth = 0usize;
        let mut first = true;
        loop {
            let t = self.tok();
            if matches!(t.kind, TokenKind::Eof) {
                return;
            }
            if depth == 0 && !first {
                if t.is_punct("}") {
                    return;
                }
                if t.nl_before && !is_continuation(t) {
                    return;
                }
            }
            if depth == 0 && t.is_punct(";") {
                self.bump();
                return;
            }
            match &t.kind {
                TokenKind::Punct("(") | TokenKind::Punct("[") | TokenKind::Punct("{") => depth += 1,
                TokenKind::Punct(")") | TokenKind::Punct("]") => depth = depth.saturating_sub(1),
                TokenKind::Punct("}") => {
                    if depth == 0 {
                        return;
                    }
                    depth -= 1;
                }
                _ => {}
            }
            first = false;
            self.bump();
        }
    }

    /// Skips to the next item that starts at the beginning of a line.
    fn skip_item(&mut self) {
        let mut depth = 0usize;
        let mut first = true;
        loop {
            let t = self.tok();
            if matches!(t.kind, TokenKind::Eof) {
                return;
            }
            if depth == 0 && !first && t.nl_before && is_item_start(t) {
                return;
            }
            match &t.kind {
                TokenKind::Punct("(") | TokenKind::Punct("[") | TokenKind::Punct("{") => depth += 1,
                TokenKind::Punct(")") | TokenKind::Punct("]") | TokenKind::Punct("}") => {
                    depth = depth.saturating_sub(1)
                }
                _ => {}
            }
            first = false;
            self.bump();
        }
    }

    // --------------------------------------------------------------- items

    fn file(&mut self) -> File {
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
    fn items(&mut self) -> PResult<Vec<Item>> {
        if self.tok().is_kw(Kw::Extern)
            && matches!(self.nth(1).kind, TokenKind::Str(_))
            && self.nth(2).is_punct("{")
        {
            return self.extern_block();
        }
        Ok(vec![self.item()?])
    }

    /// `extern "C" { fn name(params) -> T ... }` ([ffi.extern]).
    fn extern_block(&mut self) -> PResult<Vec<Item>> {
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
            items.push(Item { vis, kind: ItemKind::Fn(f), span: start.to(self.prev_span()) });
        }
        Ok(items)
    }

    fn item(&mut self) -> PResult<Item> {
        let start = self.tok().span;
        let derives = self.attributes()?;
        let mut item = self.item_inner(start)?;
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

    /// `@derive(A, B)` before an item ([trait.derive]); other attributes are
    /// not yet supported. Returns the derived traits and the span of the
    /// attribute.
    fn attributes(&mut self) -> PResult<Option<(Vec<Ident>, Span)>> {
        let mut derives: Option<(Vec<Ident>, Span)> = None;
        while self.tok().is_punct("@") {
            let at = self.bump().span;
            let name = self.ident("an attribute name")?;
            if name.name != "derive" {
                let msg = format!("the attribute `@{}` is not yet supported by stage0", name.name);
                self.error("E0200", at.to(name.span), &msg);
                return Err(());
            }
            self.expect_punct("(")?;
            let mut names = Vec::new();
            while !self.tok().is_punct(")") {
                names.push(self.ident("a trait name")?);
                if !self.eat_punct(",") && !self.tok().is_punct(")") {
                    return self.unexpected("`,` or `)`");
                }
            }
            let close = self.bump().span;
            let entry = derives.get_or_insert((Vec::new(), at.to(close)));
            entry.0.extend(names);
        }
        Ok(derives)
    }

    #[allow(clippy::too_many_lines)] // size debt: split this function
    fn item_inner(&mut self, start: Span) -> PResult<Item> {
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
                Ok(Item { vis, kind: ItemKind::Fn(f), span: start.to(self.prev_span()) })
            }
            TokenKind::Kw(Kw::Unsafe) if self.nth(1).is_kw(Kw::Fn) => {
                self.bump();
                let mut f = self.fn_decl()?;
                f.unsafe_ = true;
                Ok(Item { vis, kind: ItemKind::Fn(f), span: start.to(self.prev_span()) })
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
                    Ok(Item { vis, kind: ItemKind::Struct(s), span: start.to(self.prev_span()) })
                } else {
                    let e = self.enum_decl(false, true)?;
                    Ok(Item { vis, kind: ItemKind::Enum(e), span: start.to(self.prev_span()) })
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
                    Ok(Item { vis, kind: ItemKind::Struct(s), span: start.to(self.prev_span()) })
                } else {
                    let e = self.enum_decl(true, true)?;
                    Ok(Item { vis, kind: ItemKind::Enum(e), span: start.to(self.prev_span()) })
                }
            }
            TokenKind::Kw(Kw::Struct) => {
                let s = self.struct_decl(false, false)?;
                Ok(Item { vis, kind: ItemKind::Struct(s), span: start.to(self.prev_span()) })
            }
            TokenKind::Kw(Kw::Copy) if self.nth(1).is_kw(Kw::Struct) => {
                self.bump();
                let s = self.struct_decl(true, false)?;
                Ok(Item { vis, kind: ItemKind::Struct(s), span: start.to(self.prev_span()) })
            }
            TokenKind::Kw(Kw::Impl) => {
                let i = self.impl_decl()?;
                Ok(Item { vis, kind: ItemKind::Impl(i), span: start.to(self.prev_span()) })
            }
            TokenKind::Kw(Kw::Static) => {
                let s = self.static_decl()?;
                Ok(Item { vis, kind: ItemKind::Static(s), span: start.to(self.prev_span()) })
            }
            TokenKind::Kw(Kw::Import) => self.unsupported("imports are"),
            TokenKind::Kw(Kw::Copy) if self.nth(1).is_kw(Kw::Enum) => {
                self.bump();
                let e = self.enum_decl(true, false)?;
                Ok(Item { vis, kind: ItemKind::Enum(e), span: start.to(self.prev_span()) })
            }
            TokenKind::Kw(Kw::Copy) => {
                self.bump();
                self.unexpected("`struct` or `enum` after `copy`")
            }
            TokenKind::Kw(Kw::Enum) => {
                let e = self.enum_decl(false, false)?;
                Ok(Item { vis, kind: ItemKind::Enum(e), span: start.to(self.prev_span()) })
            }
            TokenKind::Kw(Kw::Trait) => {
                let t = self.trait_decl()?;
                Ok(Item { vis, kind: ItemKind::Trait(t), span: start.to(self.prev_span()) })
            }
            TokenKind::Kw(Kw::Const) => {
                let c = self.const_decl()?;
                Ok(Item { vis, kind: ItemKind::Const(c), span: start.to(self.prev_span()) })
            }
            TokenKind::Kw(Kw::Type) => self.unsupported("type aliases are"),
            _ => self.unexpected("an item (`fn`, `struct`, `import`, ...)"),
        }
    }

    #[allow(clippy::excessive_nesting, clippy::too_many_lines)] // size debt: split this function
    fn fn_decl(&mut self) -> PResult<FnDecl> {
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
    fn struct_decl(&mut self, copy: bool, scoped: bool) -> PResult<StructDecl> {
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
    fn enum_decl(&mut self, copy: bool, scoped: bool) -> PResult<EnumDecl> {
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
    fn generics(&mut self) -> PResult<Vec<GenericParam>> {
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
    fn bounds(&mut self) -> PResult<Vec<TypeExpr>> {
        let mut out = vec![self.type_expr()?];
        while self.eat_punct("+") {
            out.push(self.type_expr()?);
        }
        Ok(out)
    }

    /// `where T: A + B, U: C`: adds the bounds to the named parameters.
    fn where_clause(&mut self, generics: &mut [GenericParam]) -> PResult<()> {
        self.where_clause_outer(generics, None)
    }

    /// `outer`: where a function's bounds on other names go.
    fn where_clause_outer(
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
    fn impl_bracket_is_self_type(&self) -> bool {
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
    fn impl_decl(&mut self) -> PResult<ImplDecl> {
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
    fn trait_decl(&mut self) -> PResult<TraitDecl> {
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
    fn static_decl(&mut self) -> PResult<StaticDecl> {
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
    fn const_decl(&mut self) -> PResult<ConstDecl> {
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

    // ---------------------------------------------------------------- types

    fn type_expr(&mut self) -> PResult<TypeExpr> {
        let base = self.base_type()?;
        if self.tok().is_punct("?") && !self.tok().nl_before {
            let q = self.bump().span;
            let span = base.span().to(q);
            return Ok(TypeExpr::Optional(Box::new(base), span));
        }
        Ok(base)
    }

    #[allow(clippy::excessive_nesting, clippy::too_many_lines)] // size debt: split this function
    fn base_type(&mut self) -> PResult<TypeExpr> {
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

    // ----------------------------------------------------------- statements

    #[allow(clippy::excessive_nesting)] // size debt: split this function
    fn block(&mut self) -> PResult<Block> {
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
                    Err(()) => {
                        if p.pos == start && !p.tok().is_punct("}") {
                            p.bump();
                        }
                        p.skip_statement();
                    }
                }
            }
            Ok(())
        })?;
        let close = self.bump().span;
        Ok(Block { stmts, span: open.to(close) })
    }

    fn statement(&mut self) -> PResult<Stmt> {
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
            TokenKind::Punct("@") => return self.unsupported("attributes are"),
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
    fn ref_binding(&mut self) -> PResult<Stmt> {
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

    fn binding(&mut self) -> PResult<Stmt> {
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

    // ------------------------------------------------------------- patterns

    /// [gram.pat] `pattern`: alternatives separated by `|`.
    fn pattern(&mut self) -> PResult<Pat> {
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
    fn literal_pat(&mut self) -> PResult<Expr> {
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

    fn starts_literal(&self) -> bool {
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
    fn pattern_alt(&mut self) -> PResult<Pat> {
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
    fn binding_pat(&mut self, name: Ident, var: bool, start: Span) -> PResult<Pat> {
        let sub = if self.eat_punct("@") { Some(Box::new(self.pattern_alt()?)) } else { None };
        let span = start.to(self.prev_span());
        Ok(Pat::Bind { name, var, sub, span })
    }

    /// The rest of a variant pattern after its name: an optional
    /// parenthesized list of (possibly named) field patterns and `..`.
    #[allow(clippy::excessive_nesting)] // size debt: split this function
    fn variant_pat(&mut self, path: Vec<Ident>, dot: bool, name: Ident, start: Span) -> PResult<Pat> {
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
    fn struct_pat(&mut self, path: Vec<Ident>, start: Span) -> PResult<Pat> {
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
    fn end_of_statement(&mut self) -> PResult<()> {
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

    // ---------------------------------------------------------- expressions

    /// An expression where an assignment operator may not follow (E0201).
    fn expr_no_assign(&mut self) -> PResult<Expr> {
        let e = self.expr()?;
        let t = self.tok().clone();
        if assign_op(&t).is_some() && (!t.nl_before || is_continuation(&t)) {
            self.error("E0201", t.span, "assignment is a statement and cannot be used as a value");
            return Err(());
        }
        Ok(e)
    }

    fn expr(&mut self) -> PResult<Expr> {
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
    fn range_end_absent(&self) -> bool {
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
    fn closure_after_take(&self) -> bool {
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
    fn jump(&mut self) -> PResult<Expr> {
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
    fn block_like(&mut self) -> PResult<Expr> {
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

    fn loop_specs(&mut self) -> PResult<()> {
        if self.tok().is_ident("invariant") || self.tok().is_ident("decreases") {
            return self.unsupported("loop contracts are");
        }
        Ok(())
    }

    fn loop_body(&mut self, label: &Option<Ident>) -> PResult<Block> {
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
    fn binary(&mut self, min_prec: u8) -> PResult<Expr> {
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

    fn cast(&mut self) -> PResult<Expr> {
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

    fn unary(&mut self) -> PResult<Expr> {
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
    fn postfix(&mut self) -> PResult<Expr> {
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
    fn one_tuple<T>(&mut self, span: Span) -> PResult<T> {
        let span = self.span_override.unwrap_or(span);
        let d = Diagnostic::error("E0203", span, "a tuple has at least two elements")
            .with_help("remove the trailing comma for a parenthesized value; a struct with one field wraps a single value");
        self.diags.push(d);
        Err(())
    }

    /// `Path { field: value, shorthand, ..base }` ([gram.expr] `struct_lit`).
    #[allow(clippy::excessive_nesting)] // size debt: split this function
    fn struct_lit(&mut self, path_expr: Expr) -> PResult<Expr> {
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
                    p.bump();
                    base = Some(Box::new(p.expr_no_assign()?));
                    p.eat_punct(",");
                    if !p.tok().is_punct("}") {
                        return p.unexpected("`}` after the `..` base expression");
                    }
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

    fn call_args(&mut self) -> PResult<(Vec<Arg>, Span)> {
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

    fn if_expr(&mut self) -> PResult<Expr> {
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
    fn match_expr(&mut self) -> PResult<Expr> {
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

    fn match_arm(&mut self) -> PResult<MatchArm> {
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
    fn skip_arm(&mut self) {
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

    fn block_expr(&mut self) -> PResult<Expr> {
        let b = self.block()?;
        let span = b.span;
        Ok(Expr { kind: ExprKind::Block(b), span })
    }

    #[allow(clippy::excessive_nesting, clippy::too_many_lines)] // size debt: split this function
    fn primary(&mut self) -> PResult<Expr> {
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
    fn closure(&mut self) -> PResult<Expr> {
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
    fn parens_then_arrow(&self, start: usize) -> bool {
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
    fn interpolation(&mut self, src: &str, span: Span, exact: bool) -> PResult<Expr> {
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

#[cfg(test)]
mod tests {
    use super::*;
    use crate::lexer::lex;

    fn parse_src(s: &str) -> (File, Vec<&'static str>) {
        let (toks, d) = lex(s);
        assert!(!d.has_errors(), "{:?}", d.items);
        let (f, d) = parse(toks);
        (f, d.items.iter().map(|d| d.code).collect())
    }

    fn body(f: &File) -> &Block {
        let ItemKind::Fn(main) = &f.items[0].kind else { panic!("expected a function") };
        main.body.as_ref().unwrap()
    }

    fn first_expr(f: &File) -> &Expr {
        match &body(f).stmts[0] {
            Stmt::Expr { expr, .. } => expr,
            Stmt::Bind { init: Some(e), .. } => e,
            other => panic!("{:?}", other),
        }
    }

    #[test]
    fn hello() {
        let (f, codes) = parse_src("fn main() {\n    println(\"Hello\")\n}\n");
        assert!(codes.is_empty());
        assert_eq!(body(&f).stmts.len(), 1);
    }

    #[test]
    fn statements_on_one_line_need_semicolons() {
        let (_, codes) = parse_src("fn main() { a() b() }");
        assert_eq!(codes, vec!["E0203"]);
        let (f, codes) = parse_src("fn main() { a(); b() }");
        assert!(codes.is_empty());
        assert_eq!(body(&f).stmts.len(), 2);
    }

    #[test]
    fn call_on_next_line_is_new_statement() {
        let (f, codes) = parse_src("fn main() {\n    a\n    (b)\n}");
        assert!(codes.is_empty());
        assert_eq!(body(&f).stmts.len(), 2);
    }

    #[test]
    fn line_break_rules() {
        // Binary operator at line start continues; `-` starts a new statement.
        let (f, codes) = parse_src("fn main() {\n    const x = a\n        + b\n    -c\n}");
        assert!(codes.is_empty());
        assert_eq!(body(&f).stmts.len(), 2);
        let (f, codes) = parse_src("fn main() {\n    io\n        .println(\"x\")\n}");
        assert!(codes.is_empty());
        assert_eq!(body(&f).stmts.len(), 1);
    }

    #[test]
    fn precedence() {
        let (f, codes) = parse_src("fn main() { const x = 1 + 2 * 3 << 1 == 4 && !b || c }");
        assert_eq!(codes, vec!["W0201"]); // `<<` next to `==` without parentheses
        let ExprKind::Binary { op: BinOp::Or, lhs, .. } = &first_expr(&f).kind else { panic!() };
        let ExprKind::Binary { op: BinOp::And, lhs, .. } = &lhs.kind else { panic!() };
        let ExprKind::Binary { op: BinOp::Eq, lhs, .. } = &lhs.kind else { panic!() };
        let ExprKind::Binary { op: BinOp::Shl, lhs, .. } = &lhs.kind else { panic!() };
        let ExprKind::Binary { op: BinOp::Add, rhs, .. } = &lhs.kind else { panic!() };
        assert!(matches!(rhs.kind, ExprKind::Binary { op: BinOp::Mul, .. }));
    }

    #[test]
    fn chained_comparison_and_assignment_errors() {
        let (_, codes) = parse_src("fn main() { const x = a < b < c }");
        assert_eq!(codes, vec!["E0202"]);
        let (_, codes) = parse_src("fn main() { const x = (a < b) == c }");
        assert!(codes.is_empty());
        let (_, codes) = parse_src("fn main() { x = y = 0 }");
        assert_eq!(codes, vec!["E0201"]);
        let (_, codes) = parse_src("fn main() { const t = a & b == c }");
        assert_eq!(codes, vec!["W0201"]);
    }

    #[test]
    fn if_else_and_blocks() {
        let (f, codes) =
            parse_src("fn main() {\n    const s = if x < 0 { 1 } else if x == 0 { 0 } else { 2 }\n    if a { b() }\n    else { c() }\n    { d() }\n}");
        assert!(codes.is_empty(), "{:?}", codes);
        assert_eq!(body(&f).stmts.len(), 3);
    }

    #[test]
    fn interpolation_is_parsed() {
        let (f, codes) = parse_src("fn main() { println(\"a {x + 1} b\") }");
        assert!(codes.is_empty());
        let ExprKind::Call { args, .. } = &first_expr(&f).kind else { panic!() };
        let ExprKind::Str(pieces) = &args[0].value.kind else { panic!() };
        assert_eq!(pieces.len(), 3);
        assert!(
            matches!(&pieces[1], StrPiece::Interp { expr, .. } if matches!(expr.kind, ExprKind::Binary { .. }))
        );
    }

    #[test]
    fn unsupported_is_reported_once_and_recovered() {
        let (f, codes) =
            parse_src("fn main() {\n    lock m { }\n    println(\"ok\")\n}\ntype A = i32\nfn other() {}\n");
        assert_eq!(codes, vec!["E0200", "E0200"]);
        assert_eq!(f.items.len(), 2);
    }
}
