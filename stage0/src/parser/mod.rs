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
mod attrs;
mod cfg;
mod contracts;
mod dump;
mod expr;
mod items;
mod pat;
mod stmt;
mod types;

pub use dump::dump;

type PResult<T> = Result<T, ()>;

pub fn parse(tokens: Vec<Token>) -> (File, Diagnostics) {
    let mut p = Parser::new(tokens);
    let file = p.file();
    (file, p.diags)
}

/// The attributes before an item.
#[derive(Default)]
struct Attrs {
    derives: Option<(Vec<Ident>, Span)>,
    lang: Option<Ident>,
    /// `@link("name")`, with the span of the whole attribute.
    link: Option<(Ident, Span)>,
    /// `@export("name")`.
    export: Option<Ident>,
    /// The span of `@repr(C)`.
    repr_c: Option<Span>,
    /// `@safety_doc_only("reason")`.
    safety_doc_only: Option<Ident>,
    /// `@cfg(...)`, each of which must hold.
    cfg: Vec<CfgPred>,
    /// The span of `@unchecked`.
    unchecked: Option<Span>,
    /// `@test` or `@test(should_panic)`, with the attribute's span.
    test: Option<(TestKind, Span)>,
    /// `@inline` or `@inline(never)`, with the attribute's span.
    inline: Option<(InlineHint, Span)>,
    /// The span of `@cold`.
    cold: Option<Span>,
    /// The span of `@interrupt`: an 8086 interrupt handler ([unsafe.x86]).
    interrupt: Option<Span>,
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
pub(crate) fn parse_u64(digits: &str) -> Option<u64> {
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
    pub(super) fn new(toks: Vec<Token>) -> Self {
        Parser {
            toks,
            pos: 0,
            diags: Diagnostics::default(),
            no_struct: false,
            span_override: None,
            labels: Vec::new(),
        }
    }

    pub(super) fn tok(&self) -> &Token {
        &self.toks[self.pos]
    }

    pub(super) fn nth(&self, n: usize) -> &Token {
        let i = (self.pos + n).min(self.toks.len() - 1);
        &self.toks[i]
    }

    pub(super) fn at_eof(&self) -> bool {
        matches!(self.tok().kind, TokenKind::Eof)
    }

    pub(super) fn bump(&mut self) -> Token {
        let t = self.toks[self.pos].clone();
        if self.pos < self.toks.len() - 1 {
            self.pos += 1;
        }
        t
    }

    pub(super) fn prev_span(&self) -> Span {
        self.toks[self.pos.saturating_sub(1)].span
    }

    pub(super) fn eat_punct(&mut self, p: &str) -> bool {
        if self.tok().is_punct(p) {
            self.bump();
            true
        } else {
            false
        }
    }

    pub(super) fn error(&mut self, code: &'static str, span: Span, msg: impl Into<String>) {
        let span = self.span_override.unwrap_or(span);
        self.diags.push(Diagnostic::error(code, span, msg));
    }

    /// Reports E0200 at the current token.
    pub(super) fn unsupported<T>(&mut self, what: &str) -> PResult<T> {
        let span = self.tok().span;
        self.error("E0200", span, format!("{} not yet supported by stage0", what));
        Err(())
    }

    pub(super) fn unexpected<T>(&mut self, expected: &str) -> PResult<T> {
        let t = self.tok().clone();
        self.error("E0203", t.span, format!("expected {}, found {}", expected, t.describe()));
        Err(())
    }

    pub(super) fn expect_punct(&mut self, p: &str) -> PResult<Span> {
        if self.tok().is_punct(p) {
            Ok(self.bump().span)
        } else {
            self.unexpected(&format!("`{}`", p))
        }
    }

    pub(super) fn ident(&mut self, what: &str) -> PResult<Ident> {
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
    pub(super) fn with_no_struct<T>(&mut self, no_struct: bool, f: impl FnOnce(&mut Self) -> T) -> T {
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
    pub(super) fn skip_statement(&mut self) {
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
    pub(super) fn skip_item(&mut self) {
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
    fn named_struct_fields_keep_independent_visibility() {
        let (file, errors) = parse_src("pub struct Record { x: i32, pub y: i32, pkg z: i32 }");
        assert!(errors.is_empty());
        let ItemKind::Struct(record) = &file.items[0].kind else { panic!("expected struct") };
        let StructKind::Named(fields) = &record.kind else { panic!("expected named fields") };
        assert_eq!(
            fields.iter().map(|field| field.vis).collect::<Vec<_>>(),
            [Visibility::Private, Visibility::Pub, Visibility::Pkg]
        );
    }

    #[test]
    fn selective_self_import_keeps_name_and_source_spans() {
        let src = "import self.helpers.{answer}\nimport self.helpers.{answer as result, other}\nfn main() {}";
        let (f, codes) = parse_src(src);
        assert!(codes.is_empty());
        let import = &f.imports[0];
        assert_eq!(
            import.path.iter().map(|id| id.name.as_str()).collect::<Vec<_>>(),
            vec!["self", "helpers"]
        );
        let ImportKind::Selective(items) = &import.kind else { panic!("expected selective import") };
        assert_eq!(items[0].name.name, "answer");
        assert!(items[0].alias.is_none());
        assert_eq!(&src[import.span.start..import.span.end], "import self.helpers.{answer}");
        assert_eq!(&src[import.path[0].span.start..import.path[0].span.end], "self");
        assert_eq!(&src[import.path[1].span.start..import.path[1].span.end], "helpers");

        let ImportKind::Selective(items) = &f.imports[1].kind else { panic!("expected selective import") };
        assert_eq!(items[0].alias.as_ref().unwrap().name, "result");
        assert_eq!(items[1].name.name, "other");
        assert_eq!(&src[items[0].span.start..items[0].span.end], "answer as result");
        assert_eq!(f.items.len(), 1);
    }

    #[test]
    fn import_uses_normal_statement_boundaries() {
        let (f, errors) = parse_src("import self.a.{x}; import self.b.{y}; fn main() {}");
        assert!(errors.is_empty());
        assert_eq!(f.imports.len(), 2);
        assert_eq!(f.items.len(), 1);
        let (_, errors) = parse_src("import self.a.{x} fn main() {}");
        assert_eq!(errors, ["E0203"]);
    }

    #[test]
    fn module_import_aliases_and_statement_boundaries() {
        let src = "import self.helpers; import helper.lib as r#match\nfn main() {}";
        let (f, errors) = parse_src(src);
        assert!(errors.is_empty());
        let [local, external] = f.imports.as_slice() else { panic!("expected two imports") };
        assert!(local.same_package);
        assert!(!external.same_package);
        assert!(matches!(local.kind, ImportKind::Module { alias: None }));
        let ImportKind::Module { alias: Some(alias) } = &external.kind else { panic!("expected alias") };
        assert_eq!(alias.name, "match");
        assert_eq!(&src[alias.span.start..alias.span.end], "r#match");
        assert_eq!(f.items.len(), 1);
        for invalid in ["import self.a fn main() {}", "import self.a as", "import self.a.*"] {
            let (_, errors) = parse_src(invalid);
            assert_eq!(errors, ["E0203"], "{invalid}");
        }
    }

    #[test]
    fn imports_must_precede_items() {
        let (f, codes) = parse_src("fn main() {}\nimport self.helpers.{answer}\nfn later() {}");
        assert_eq!(codes, vec!["E0203"]);
        assert_eq!(f.imports.len(), 1);
        assert_eq!(f.items.len(), 2);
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
    fn full_profile_imports_and_const_arguments_are_unsupported() {
        let (_, codes) = parse_src("import c \"stdio.h\"\ntype V = Simd[f32, 8]\nfn main() {}\n");
        assert_eq!(codes, vec!["E0200", "E0200"]);
    }

    #[test]
    fn unsupported_is_reported_once_and_recovered() {
        let (f, codes) = parse_src(
            "fn main() {\n    lock m { }\n    println(\"ok\")\n}\ncomptime fn c() {}\nfn other() {}\n",
        );
        assert_eq!(codes, vec!["E0200", "E0200"]);
        assert_eq!(f.items.len(), 2);
    }
}
