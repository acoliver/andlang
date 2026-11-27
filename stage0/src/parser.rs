//! Recursive-descent parser ([gram.*]). Statement termination by line
//! breaks ([lex.semi]) is applied here using each token's `nl_before` flag.
//!
//! Stage0 grows milestone by milestone. Constructs that are valid Andlang but
//! not implemented yet are reported as E0200 ("not yet supported by stage0")
//! and skipped, never as syntax errors, so the parser can be tested against
//! the tree-sitter corpus and the doc examples from the start ([gram.check]).

use crate::ast::*;
use crate::diag::{Diagnostic, Diagnostics};
use crate::lexer::{Kw, StrKind, Token, TokenKind};
use crate::source::Span;

/// Err means a diagnostic was already reported and the caller should
/// recover by skipping.
type PResult<T> = Result<T, ()>;

pub fn parse(tokens: Vec<Token>) -> (File, Diagnostics) {
    let mut p = Parser { toks: tokens, pos: 0, diags: Diagnostics::default() };
    let file = p.file();
    (file, p.diags)
}

struct Parser {
    toks: Vec<Token>,
    pos: usize,
    diags: Diagnostics,
}

/// Tokens that, at the start of a line, continue the previous line
/// ([lex.semi]).
fn is_continuation(t: &Token) -> bool {
    match &t.kind {
        TokenKind::Punct(p) => {
            !matches!(*p, "-" | "*" | "(" | "[" | "{" | "!" | "~" | "@" | ";" | ".." | "..=" | "...")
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

const BINARY_OPS: &[&str] = &[
    "+", "-", "*", "/", "%", "&", "|", "^", "<<", ">>", "==", "!=", "<", ">", "<=", ">=", "&&", "||", "..",
    "..=",
];
const ASSIGN_OPS: &[&str] = &["=", "+=", "-=", "*=", "/=", "%=", "&=", "|=", "^=", "<<=", ">>="];

impl Parser {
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
            match self.item() {
                Ok(item) => file.items.push(item),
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

    fn item(&mut self) -> PResult<Item> {
        let start = self.tok().span;
        if self.tok().is_punct("@") {
            return self.unsupported("attributes are");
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
        let t = self.tok().clone();
        match &t.kind {
            TokenKind::Kw(Kw::Fn) => {
                let f = self.fn_decl()?;
                Ok(Item { vis, kind: ItemKind::Fn(f), span: start.to(self.prev_span()) })
            }
            TokenKind::Kw(k @ (Kw::Comptime | Kw::Unsafe | Kw::Extern)) => {
                self.unsupported(&format!("`{}` functions and blocks are", k.as_str()))
            }
            TokenKind::Ident(s) if s == "pure" => self.unsupported("`pure` functions are"),
            TokenKind::Ident(s) if s == "scoped" => self.unsupported("`scoped` types are"),
            TokenKind::Kw(Kw::Import) => self.unsupported("imports are"),
            TokenKind::Kw(Kw::Struct | Kw::Copy) => self.unsupported("structs are"),
            TokenKind::Kw(Kw::Enum) => self.unsupported("enums are"),
            TokenKind::Kw(Kw::Trait) => self.unsupported("traits are"),
            TokenKind::Kw(Kw::Impl) => self.unsupported("impl blocks are"),
            TokenKind::Kw(Kw::Const) => self.unsupported("constants are"),
            TokenKind::Kw(Kw::Static) => self.unsupported("statics are"),
            TokenKind::Kw(Kw::Type) => self.unsupported("type aliases are"),
            _ => self.unexpected("an item (`fn`, `struct`, `import`, ...)"),
        }
    }

    fn fn_decl(&mut self) -> PResult<FnDecl> {
        let fn_span = self.bump().span; // fn
        let name = self.ident("a function name")?;
        if self.tok().is_punct("[") {
            return self.unsupported("generic functions are");
        }
        self.expect_punct("(")?;
        if !self.tok().is_punct(")") {
            return self.unsupported("function parameters are");
        }
        self.bump();
        let params = Vec::new();
        if self.tok().is_punct("->") && !self.tok().nl_before {
            return self.unsupported("return types are");
        }
        let sig_span = fn_span.to(self.prev_span());
        let t = self.tok();
        if t.is_kw(Kw::Where) {
            return self.unsupported("`where` clauses are");
        }
        if t.is_ident("requires") || t.is_ident("ensures") {
            return self.unsupported("contracts are");
        }
        if t.is_punct("{") {
            let body = self.block()?;
            return Ok(FnDecl { name, params, ret: None, body: Some(body), sig_span });
        }
        if t.is_punct(";") || t.nl_before || matches!(t.kind, TokenKind::Eof) {
            self.eat_punct(";");
            return Ok(FnDecl { name, params, ret: None, body: None, sig_span });
        }
        self.unexpected("`{` to start the function body")
    }

    // ----------------------------------------------------------- statements

    fn block(&mut self) -> PResult<Block> {
        let open = self.expect_punct("{")?;
        let mut stmts = Vec::new();
        loop {
            let t = self.tok();
            if t.is_punct("}") {
                break;
            }
            if matches!(t.kind, TokenKind::Eof) {
                self.error("E0203", open, "unclosed `{`");
                return Err(());
            }
            if t.is_punct(";") {
                self.bump();
                continue;
            }
            let start = self.pos;
            match self.statement() {
                Ok(Some(s)) => stmts.push(s),
                Ok(None) => {}
                Err(()) => {
                    if self.pos == start && !self.tok().is_punct("}") {
                        self.bump();
                    }
                    self.skip_statement();
                }
            }
        }
        let close = self.bump().span;
        Ok(Block { stmts, span: open.to(close) })
    }

    fn statement(&mut self) -> PResult<Option<Stmt>> {
        let t = self.tok().clone();
        match &t.kind {
            TokenKind::Kw(Kw::Const) | TokenKind::Kw(Kw::Var) => {
                return self.unsupported("`const`/`var` bindings are")
            }
            TokenKind::Kw(Kw::Ref) => return self.unsupported("`ref` bindings are"),
            TokenKind::Kw(Kw::Mut) if self.nth(1).is_kw(Kw::Ref) => {
                return self.unsupported("`ref` bindings are")
            }
            TokenKind::Kw(Kw::Defer) => return self.unsupported("`defer` is"),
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
            TokenKind::Ident(_)
                if self.nth(1).is_punct(":")
                    && (self.nth(2).is_kw(Kw::Loop)
                        || self.nth(2).is_kw(Kw::While)
                        || self.nth(2).is_kw(Kw::For)) =>
            {
                return self.unsupported("loops are")
            }
            _ => {}
        }
        let expr = self.expr()?;
        let t = self.tok();
        if let TokenKind::Punct(p) = &t.kind {
            if ASSIGN_OPS.contains(p) {
                return self.unsupported("assignment is");
            }
        }
        self.end_of_statement()?;
        Ok(Some(Stmt::Expr(expr)))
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

    fn expr(&mut self) -> PResult<Expr> {
        let e = self.unary()?;
        let t = self.tok();
        // A line starting with `-` or `*` begins a new statement.
        if t.nl_before && !is_continuation(t) {
            return Ok(e);
        }
        match &t.kind {
            TokenKind::Punct(p) if BINARY_OPS.contains(p) => self.unsupported("operators are"),
            TokenKind::Punct("=>") => self.unsupported("closures are"),
            TokenKind::Kw(Kw::As | Kw::AsQ | Kw::AsBang) => self.unsupported("`as` conversions are"),
            TokenKind::Kw(Kw::Is) => self.unsupported("`is` tests are"),
            _ => Ok(e),
        }
    }

    fn unary(&mut self) -> PResult<Expr> {
        let t = self.tok();
        match &t.kind {
            TokenKind::Punct("-" | "!" | "~" | "*") => self.unsupported("prefix operators are"),
            TokenKind::Kw(Kw::Take) => self.unsupported("`take` is"),
            TokenKind::Punct(".." | "..=") => self.unsupported("ranges are"),
            _ => self.postfix(),
        }
    }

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
                    if matches!(self.tok().kind, TokenKind::Int { .. }) {
                        return self.unsupported("tuple fields are");
                    }
                    let name = self.ident("a field or method name")?;
                    let span = e.span.to(name.span);
                    e = Expr { kind: ExprKind::Field { base: Box::new(e), name }, span };
                }
                TokenKind::Punct("[") if !t.nl_before => {
                    return self.unsupported("indexing and generic arguments are")
                }
                TokenKind::Punct("?") if !t.nl_before => return self.unsupported("`?` is"),
                TokenKind::Punct("?.") => return self.unsupported("optional chaining is"),
                TokenKind::Punct("{")
                    if !t.nl_before && matches!(e.kind, ExprKind::Name(_) | ExprKind::Field { .. }) =>
                {
                    return self.unsupported("struct literals are")
                }
                _ => return Ok(e),
            }
        }
    }

    fn call_args(&mut self) -> PResult<(Vec<Arg>, Span)> {
        self.bump(); // (
        let mut args = Vec::new();
        loop {
            if self.tok().is_punct(")") {
                break;
            }
            let label = if matches!(self.tok().kind, TokenKind::Ident(_)) && self.nth(1).is_punct(":") {
                let l = self.ident("a label")?;
                self.bump(); // :
                Some(l)
            } else {
                None
            };
            let mode = if self.tok().is_kw(Kw::Mut) {
                self.bump();
                ParamMode::Mut
            } else if self.tok().is_kw(Kw::Take) {
                self.bump();
                ParamMode::Take
            } else {
                ParamMode::Borrow
            };
            let value = self.expr()?;
            args.push(Arg { label, mode, value });
            if self.eat_punct(",") {
                continue;
            }
            if !self.tok().is_punct(")") {
                return self.unexpected("`,` or `)`");
            }
        }
        let close = self.bump().span;
        Ok((args, close))
    }

    fn primary(&mut self) -> PResult<Expr> {
        let t = self.tok().clone();
        match &t.kind {
            TokenKind::Str(lit) => match lit.kind {
                StrKind::Plain | StrKind::Raw | StrKind::Multiline => match lit.plain_text() {
                    Some(s) => {
                        self.bump();
                        Ok(Expr { kind: ExprKind::Str(s), span: t.span })
                    }
                    None => self.unsupported("string interpolation is"),
                },
                StrKind::Bytes => self.unsupported("byte strings are"),
                StrKind::C => self.unsupported("C strings are"),
            },
            TokenKind::Ident(name) => {
                self.bump();
                Ok(Expr { kind: ExprKind::Name(Ident { name: name.clone(), span: t.span }), span: t.span })
            }
            TokenKind::Int { .. } | TokenKind::Float { .. } => self.unsupported("numbers are"),
            TokenKind::Char(_) | TokenKind::Byte(_) => self.unsupported("character literals are"),
            TokenKind::Kw(Kw::True | Kw::False) => self.unsupported("booleans are"),
            TokenKind::Kw(Kw::If) => self.unsupported("`if` is"),
            TokenKind::Kw(Kw::Match) => self.unsupported("`match` is"),
            TokenKind::Kw(Kw::Loop | Kw::While | Kw::For) => self.unsupported("loops are"),
            TokenKind::Kw(Kw::Return) => self.unsupported("`return` is"),
            TokenKind::Kw(Kw::Break | Kw::Continue) => self.unsupported("`break`/`continue` are"),
            TokenKind::Kw(Kw::Unsafe) => self.unsupported("`unsafe` blocks are"),
            TokenKind::Kw(Kw::Comptime) => self.unsupported("`comptime` is"),
            TokenKind::Kw(Kw::Asm) => self.unsupported("inline assembly is"),
            TokenKind::Kw(Kw::SelfValue | Kw::SelfType) => self.unsupported("`self` is"),
            TokenKind::Punct("(") => self.unsupported("parenthesized expressions and tuples are"),
            TokenKind::Punct("[") => self.unsupported("arrays are"),
            TokenKind::Punct("{") => self.unsupported("block expressions are"),
            TokenKind::Punct(".") => self.unsupported("inferred enum variants are"),
            _ => self.unexpected("an expression"),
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

    #[test]
    fn hello() {
        let (f, codes) = parse_src("fn main() {\n    println(\"Hello\")\n}\n");
        assert!(codes.is_empty());
        let ItemKind::Fn(main) = &f.items[0].kind;
        assert_eq!(main.body.as_ref().unwrap().stmts.len(), 1);
    }

    #[test]
    fn statements_on_one_line_need_semicolons() {
        let (_, codes) = parse_src("fn main() { a() b() }");
        assert_eq!(codes, vec!["E0203"]);
        let (f, codes) = parse_src("fn main() { a(); b() }");
        assert!(codes.is_empty());
        let ItemKind::Fn(main) = &f.items[0].kind;
        assert_eq!(main.body.as_ref().unwrap().stmts.len(), 2);
    }

    #[test]
    fn call_on_next_line_is_new_statement() {
        let (_, codes) = parse_src("fn main() {\n    a\n    (b)\n}");
        assert_eq!(codes, vec!["E0200"]); // tuple/paren expression, not a call
    }

    #[test]
    fn method_chain_continues() {
        let (f, codes) = parse_src("fn main() {\n    io\n        .println(\"x\")\n}");
        assert!(codes.is_empty());
        let ItemKind::Fn(main) = &f.items[0].kind;
        assert_eq!(main.body.as_ref().unwrap().stmts.len(), 1);
    }

    #[test]
    fn unsupported_is_reported_once_and_recovered() {
        let (f, codes) = parse_src(
            "fn main() {\n    const x = 1 + 2\n    println(\"ok\")\n}\nstruct S { a: i32 }\nfn other() {}\n",
        );
        assert_eq!(codes, vec!["E0200", "E0200"]);
        assert_eq!(f.items.len(), 2);
    }
}
