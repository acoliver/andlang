//! Lexer for the full Andlang token set ([lex.*], docs/spec/full/02-grammar.md
//! [gram.lex]). Each token records whether a line break precedes it; the
//! parser applies statement termination ([lex.semi]).

use crate::diag::{Diagnostic, Diagnostics};
use crate::source::{SourceId, Span};

mod dump;
mod literals;

pub use dump::dump;
pub(crate) use dump::quoted;

#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum Kw {
    As,
    AsQ,
    AsBang,
    Asm,
    Break,
    Comptime,
    Const,
    Continue,
    Copy,
    Defer,
    Dyn,
    Else,
    Enum,
    Extern,
    False,
    Fn,
    For,
    If,
    Impl,
    Import,
    In,
    Is,
    Loop,
    Match,
    Mut,
    Pkg,
    Pub,
    Ref,
    Return,
    SelfValue,
    SelfType,
    Static,
    Struct,
    Take,
    Trait,
    True,
    Type,
    Unsafe,
    Var,
    Where,
    While,
}

impl Kw {
    pub fn from_word(s: &str) -> Option<Kw> {
        use Kw::*;
        Some(match s {
            "as" => As,
            "asm" => Asm,
            "break" => Break,
            "comptime" => Comptime,
            "const" => Const,
            "continue" => Continue,
            "copy" => Copy,
            "defer" => Defer,
            "dyn" => Dyn,
            "else" => Else,
            "enum" => Enum,
            "extern" => Extern,
            "false" => False,
            "fn" => Fn,
            "for" => For,
            "if" => If,
            "impl" => Impl,
            "import" => Import,
            "in" => In,
            "is" => Is,
            "loop" => Loop,
            "match" => Match,
            "mut" => Mut,
            "pkg" => Pkg,
            "pub" => Pub,
            "ref" => Ref,
            "return" => Return,
            "self" => SelfValue,
            "Self" => SelfType,
            "static" => Static,
            "struct" => Struct,
            "take" => Take,
            "trait" => Trait,
            "true" => True,
            "type" => Type,
            "unsafe" => Unsafe,
            "var" => Var,
            "where" => Where,
            "while" => While,
            _ => return None,
        })
    }

    pub fn as_str(self) -> &'static str {
        use Kw::*;
        match self {
            As => "as",
            AsQ => "as?",
            AsBang => "as!",
            Asm => "asm",
            Break => "break",
            Comptime => "comptime",
            Const => "const",
            Continue => "continue",
            Copy => "copy",
            Defer => "defer",
            Dyn => "dyn",
            Else => "else",
            Enum => "enum",
            Extern => "extern",
            False => "false",
            Fn => "fn",
            For => "for",
            If => "if",
            Impl => "impl",
            Import => "import",
            In => "in",
            Is => "is",
            Loop => "loop",
            Match => "match",
            Mut => "mut",
            Pkg => "pkg",
            Pub => "pub",
            Ref => "ref",
            Return => "return",
            SelfValue => "self",
            SelfType => "Self",
            Static => "static",
            Struct => "struct",
            Take => "take",
            Trait => "trait",
            True => "true",
            Type => "type",
            Unsafe => "unsafe",
            Var => "var",
            Where => "where",
            While => "while",
        }
    }
}

/// Words reserved for future use ([lex.keyword]); E0104 (E0108 for `let`).
const RESERVED: &[&str] = &[
    "async", "await", "gen", "yield", "macro", "move", "try", "union", "virtual", "override", "final",
    "abstract", "do", "typeof", "let", "ghost", "proof",
];

#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum StrKind {
    Plain,
    Multiline,
    Raw,
    Bytes,
    C,
}

#[derive(Clone, Debug, PartialEq)]
pub enum StrPart {
    Text(String),
    /// `{expr}` or `{expr:spec}`: raw source of the expression, re-lexed by
    /// the parser when interpolation is supported.
    Interp {
        src: String,
        spec: Option<String>,
        span: Span,
    },
}

#[derive(Clone, Debug, PartialEq)]
pub struct StrLit {
    pub kind: StrKind,
    pub parts: Vec<StrPart>,
}

impl StrLit {
    /// The literal's text if it has no interpolation.
    pub fn plain_text(&self) -> Option<String> {
        let mut s = String::new();
        for p in &self.parts {
            match p {
                StrPart::Text(t) => s.push_str(t),
                StrPart::Interp { .. } => return None,
            }
        }
        Some(s)
    }
}

#[derive(Clone, Debug, PartialEq)]
pub enum TokenKind {
    Ident(String),
    Kw(Kw),
    /// Integer literal: digits (prefix kept, underscores removed) and suffix.
    Int {
        digits: String,
        suffix: Option<String>,
    },
    Float {
        text: String,
        suffix: Option<String>,
    },
    Char(char),
    Byte(u8),
    Str(StrLit),
    Punct(&'static str),
    Underscore,
    Eof,
}

#[derive(Clone, Debug, PartialEq)]
pub struct Token {
    pub kind: TokenKind,
    pub span: Span,
    /// A line break occurs between the previous token and this one.
    pub nl_before: bool,
}

impl Token {
    pub fn is_punct(&self, p: &str) -> bool {
        matches!(&self.kind, TokenKind::Punct(q) if *q == p)
    }

    pub fn is_kw(&self, k: Kw) -> bool {
        matches!(&self.kind, TokenKind::Kw(q) if *q == k)
    }

    pub fn is_ident(&self, name: &str) -> bool {
        matches!(&self.kind, TokenKind::Ident(q) if q == name)
    }

    pub fn describe(&self) -> String {
        match &self.kind {
            TokenKind::Ident(s) => format!("identifier `{}`", s),
            TokenKind::Kw(k) => format!("keyword `{}`", k.as_str()),
            TokenKind::Int { .. } | TokenKind::Float { .. } => "number".into(),
            TokenKind::Char(_) | TokenKind::Byte(_) => "character literal".into(),
            TokenKind::Str(_) => "string literal".into(),
            TokenKind::Punct(p) => format!("`{}`", p),
            TokenKind::Underscore => "`_`".into(),
            TokenKind::Eof => "end of file".into(),
        }
    }
}

const PUNCT3: &[&str] = &["<<=", ">>=", "...", "..="];
const PUNCT2: &[&str] = &[
    "<<", ">>", "+=", "-=", "*=", "/=", "%=", "&=", "|=", "^=", "==", "!=", "<=", ">=", "&&", "||", "..",
    "->", "=>", "?.",
];
const PUNCT1: &[&str] = &[
    "+", "-", "*", "/", "%", "&", "|", "^", "!", "~", "<", ">", "=", ".", ",", ":", ";", "?", "@", "(", ")",
    "[", "]", "{", "}",
];

const INT_SUFFIXES: &[&str] =
    &["i8", "i16", "i32", "i64", "i128", "isize", "u8", "u16", "u32", "u64", "u128", "usize"];
const FLOAT_SUFFIXES: &[&str] = &["f32", "f64"];

/// Locates tokens and their interpolations in the containing source.
pub(crate) fn rebase(toks: &mut [Token], source: SourceId, base: usize) {
    map_spans(toks, |s| s.rebase(source, base));
}

pub(crate) fn map_spans(toks: &mut [Token], map: impl Fn(Span) -> Span) {
    for t in toks {
        t.span = map(t.span);
        if let TokenKind::Str(lit) = &mut t.kind {
            for p in &mut lit.parts {
                if let StrPart::Interp { span, .. } = p {
                    *span = map(*span);
                }
            }
        }
    }
}

pub fn lex(text: &str) -> (Vec<Token>, Diagnostics) {
    lex_from(text, 0)
}

/// Start at a UTF-8 boundary without rebasing token or diagnostic spans.
pub(crate) fn lex_from(text: &str, pos: usize) -> (Vec<Token>, Diagnostics) {
    let mut lx =
        Lexer { src: text, bytes: text.as_bytes(), pos, diags: Diagnostics::default(), toks: Vec::new() };
    lx.run();
    (lx.toks, lx.diags)
}

struct Lexer<'a> {
    src: &'a str,
    bytes: &'a [u8],
    pos: usize,
    diags: Diagnostics,
    toks: Vec<Token>,
}

fn is_ident_start(c: char) -> bool {
    c.is_ascii_alphabetic() || c == '_'
}

fn is_ident_continue(c: char) -> bool {
    c.is_ascii_alphanumeric() || c == '_'
}

impl<'a> Lexer<'a> {
    pub(super) fn peek(&self) -> Option<char> {
        self.src[self.pos..].chars().next()
    }

    pub(super) fn peek_at(&self, n: usize) -> Option<char> {
        self.src[self.pos..].chars().nth(n)
    }

    pub(super) fn byte_at(&self, i: usize) -> Option<u8> {
        self.bytes.get(i).copied()
    }

    /// E0108 for `let` at `start..pos`, with its machine-applicable fix
    /// ([lex.keyword]): `let mut` becomes `var`, and `let` becomes `const`.
    fn let_error(&self, start: usize) -> Diagnostic {
        let rest = &self.src[self.pos..];
        let gap = rest.len() - rest.trim_start_matches([' ', '\t']).len();
        let after = &rest[gap..];
        let is_mut = gap > 0
            && after.starts_with("mut")
            && !after[3..].starts_with(|c: char| c.is_ascii_alphanumeric() || c == '_');
        let (end, replacement) = if is_mut { (self.pos + gap + 3, "var") } else { (self.pos, "const") };
        Diagnostic::error("E0108", Span::new(start, self.pos), "`let` is not an Andlang keyword")
            .with_help("use `const` for an immutable binding or `var` for a mutable one")
            .with_fix(Span::new(start, end), replacement, true)
    }

    pub(super) fn bump(&mut self) -> Option<char> {
        let c = self.peek()?;
        self.pos += c.len_utf8();
        Some(c)
    }

    pub(super) fn err(&mut self, code: &'static str, start: usize, end: usize, msg: impl Into<String>) {
        self.diags.push(Diagnostic::error(code, Span::new(start, end), msg));
    }

    pub(super) fn push(&mut self, kind: TokenKind, start: usize, nl_before: bool) {
        self.toks.push(Token { kind, span: Span::new(start, self.pos), nl_before });
    }

    pub(super) fn run(&mut self) {
        let mut nl = false;
        loop {
            nl |= self.skip_trivia();
            let start = self.pos;
            let Some(c) = self.peek() else {
                self.push(TokenKind::Eof, start, nl);
                return;
            };
            let kind = self.token(c, start);
            if let Some(kind) = kind {
                self.push(kind, start, nl);
                nl = false;
            }
        }
    }

    /// Skips whitespace and comments; returns true if a line break was seen.
    pub(super) fn skip_trivia(&mut self) -> bool {
        let mut nl = false;
        loop {
            match self.byte_at(self.pos) {
                Some(b' ') | Some(b'\t') => self.pos += 1,
                Some(b'\n') => {
                    nl = true;
                    self.pos += 1;
                }
                Some(b'\r') => {
                    if self.byte_at(self.pos + 1) == Some(b'\n') {
                        self.pos += 2;
                        nl = true;
                    } else {
                        self.err(
                            "E0102",
                            self.pos,
                            self.pos + 1,
                            "lone carriage return (use LF or CR LF line endings)",
                        );
                        self.pos += 1;
                    }
                }
                Some(b'/') if self.byte_at(self.pos + 1) == Some(b'/') => {
                    while self.byte_at(self.pos).is_some_and(|b| b != b'\n') {
                        self.pos += 1;
                    }
                }
                Some(b'/') if self.byte_at(self.pos + 1) == Some(b'*') => {
                    let (had_nl, closed) = self.block_comment();
                    nl |= had_nl;
                    if !closed {
                        return nl;
                    }
                }
                _ => return nl,
            }
        }
    }

    /// A (nested) block comment at `pos`. Returns whether it contained a
    /// line break, and whether it was closed (E0103 if not).
    fn block_comment(&mut self) -> (bool, bool) {
        let start = self.pos;
        self.pos += 2;
        let mut depth = 1;
        let mut nl = false;
        while depth > 0 {
            match self.byte_at(self.pos) {
                None => {
                    self.err("E0103", start, start + 2, "unterminated block comment");
                    return (nl, false);
                }
                Some(b'/') if self.byte_at(self.pos + 1) == Some(b'*') => {
                    depth += 1;
                    self.pos += 2;
                }
                Some(b'*') if self.byte_at(self.pos + 1) == Some(b'/') => {
                    depth -= 1;
                    self.pos += 2;
                }
                Some(b'\n') => {
                    nl = true;
                    self.pos += 1;
                }
                Some(_) => self.pos += 1,
            }
        }
        (nl, true)
    }

    pub(super) fn token(&mut self, c: char, start: usize) -> Option<TokenKind> {
        // String-like literals with prefixes.
        if c == 'r'
            && (self.peek_at(1) == Some('"') || (self.peek_at(1) == Some('#') && self.raw_string_ahead()))
        {
            return Some(self.raw_string(start));
        }
        if c == 'b' && self.peek_at(1) == Some('\'') {
            self.pos += 1;
            return Some(self.byte_literal(start));
        }
        if c == 'b' && self.peek_at(1) == Some('"') {
            self.pos += 1;
            return Some(self.byte_string(start));
        }
        if c == 'c' && self.peek_at(1) == Some('"') {
            self.pos += 1;
            return Some(self.quoted_string(start, StrKind::C));
        }
        if c == '"' {
            if self.src[self.pos..].starts_with("\"\"\"") {
                return Some(self.multiline_string(start));
            }
            return Some(self.quoted_string(start, StrKind::Plain));
        }
        if c == '\'' {
            return Some(self.char_literal(start));
        }
        if c.is_ascii_digit() {
            return Some(self.number(start));
        }
        if is_ident_start(c) || (c == 'r' && self.peek_at(1) == Some('#')) {
            return Some(self.ident(start));
        }
        if !c.is_ascii() && c.is_alphabetic() {
            // Non-ASCII identifiers are full-profile ([lex.ident]).
            while let Some(c) = self.peek() {
                if c.is_alphanumeric() || c == '_' {
                    self.bump();
                } else {
                    break;
                }
            }
            self.err("E0200", start, self.pos, "non-ASCII identifiers are not yet supported by stage0");
            return Some(TokenKind::Ident(self.src[start..self.pos].to_string()));
        }
        let rest = &self.bytes[self.pos..];
        for set in [PUNCT3, PUNCT2, PUNCT1] {
            // Comparing the first byte first skips most of the table.
            for p in set.iter().filter(|p| p.as_bytes()[0] == rest[0]) {
                if rest.starts_with(p.as_bytes()) {
                    self.pos += p.len();
                    return Some(TokenKind::Punct(p));
                }
            }
        }
        self.bump();
        self.err("E0203", start, self.pos, format!("unexpected character `{}`", c.escape_default()));
        None
    }

    pub(super) fn raw_string_ahead(&self) -> bool {
        let rest = &self.bytes[self.pos + 1..];
        let hashes = rest.iter().take_while(|&&b| b == b'#').count();
        rest.get(hashes) == Some(&b'"')
    }

    pub(super) fn ident(&mut self, start: usize) -> TokenKind {
        let raw = self.src[self.pos..].starts_with("r#");
        if raw {
            self.pos += 2;
        }
        let name_start = self.pos;
        while let Some(c) = self.peek() {
            if is_ident_continue(c) {
                self.bump();
            } else {
                break;
            }
        }
        let word = &self.src[name_start..self.pos];
        if raw {
            if word.is_empty() {
                self.err("E0203", start, self.pos, "expected an identifier after `r#`");
            }
            return TokenKind::Ident(word.to_string());
        }
        if word == "_" {
            return TokenKind::Underscore;
        }
        if let Some(kw) = Kw::from_word(word) {
            if kw == Kw::As {
                match self.peek() {
                    Some('?') if self.peek_at(1) != Some('.') => {
                        self.pos += 1;
                        return TokenKind::Kw(Kw::AsQ);
                    }
                    Some('!') if self.peek_at(1) != Some('=') => {
                        self.pos += 1;
                        return TokenKind::Kw(Kw::AsBang);
                    }
                    _ => {}
                }
            }
            return TokenKind::Kw(kw);
        }
        if RESERVED.contains(&word) {
            if word == "let" {
                self.diags.push(self.let_error(start));
            } else {
                self.err("E0104", start, self.pos, format!("`{}` is reserved for future use", word));
            }
        }
        TokenKind::Ident(word.to_string())
    }

    pub(super) fn digits(&mut self, valid: impl Fn(char) -> bool, start: usize) -> String {
        let mut out = String::new();
        let mut last_underscore = false;
        let mut first = true;
        while let Some(c) = self.peek() {
            if c == '_' {
                if first {
                    self.err("E0203", self.pos, self.pos + 1, "`_` may not start a number's digits");
                }
                last_underscore = true;
                first = false;
                self.bump();
            } else if valid(c) {
                out.push(c);
                last_underscore = false;
                first = false;
                self.bump();
            } else {
                break;
            }
        }
        if last_underscore {
            self.err("E0203", start, self.pos, "`_` may not end a number");
        }
        out
    }

    pub(super) fn suffix(&mut self) -> Option<String> {
        let s = self.pos;
        if !self.peek().is_some_and(|c| c.is_ascii_alphabetic()) {
            return None;
        }
        while self.peek().is_some_and(|c| c.is_ascii_alphanumeric()) {
            self.bump();
        }
        Some(self.src[s..self.pos].to_string())
    }

    pub(super) fn number(&mut self, start: usize) -> TokenKind {
        let after_dot = self.toks.last().is_some_and(|t| t.is_punct("."));
        let radix = match (self.peek(), self.peek_at(1)) {
            (Some('0'), Some('x')) => 16,
            (Some('0'), Some('o')) => 8,
            (Some('0'), Some('b')) => 2,
            _ => 10,
        };
        if radix != 10 {
            self.pos += 2;
            let d = self.digits(|c| c.is_digit(radix), start);
            if d.is_empty() {
                self.err("E0203", start, self.pos, "expected digits after the radix prefix");
            }
            let prefix = match radix {
                16 => "0x",
                8 => "0o",
                _ => "0b",
            };
            let suffix = self.suffix();
            self.check_int_suffix(&suffix, start);
            return TokenKind::Int { digits: format!("{}{}", prefix, d), suffix };
        }
        let mut text = self.digits(|c| c.is_ascii_digit(), start);
        let mut is_float = false;
        // A float needs a digit after '.', and `x.0.1` is two tuple fields.
        if !after_dot && self.peek() == Some('.') && self.peek_at(1).is_some_and(|c| c.is_ascii_digit()) {
            self.bump();
            text.push('.');
            text.push_str(&self.digits(|c| c.is_ascii_digit(), start));
            is_float = true;
        }
        if matches!(self.peek(), Some('e') | Some('E')) {
            let sign = matches!(self.peek_at(1), Some('+') | Some('-'));
            let digit_at = if sign { 2 } else { 1 };
            if self.peek_at(digit_at).is_some_and(|c| c.is_ascii_digit()) {
                text.push('e');
                self.bump();
                if sign {
                    text.push(self.bump().unwrap());
                }
                text.push_str(&self.digits(|c| c.is_ascii_digit(), start));
                is_float = true;
            }
        }
        let suffix = self.suffix();
        if let Some(s) = &suffix {
            if FLOAT_SUFFIXES.contains(&s.as_str()) {
                return TokenKind::Float { text, suffix };
            }
        }
        if is_float {
            if suffix.is_some() {
                self.err(
                    "E0203",
                    start,
                    self.pos,
                    "invalid suffix on a float literal (expected `f32` or `f64`)",
                );
            }
            return TokenKind::Float { text, suffix: None };
        }
        self.check_int_suffix(&suffix, start);
        TokenKind::Int { digits: text, suffix }
    }

    pub(super) fn check_int_suffix(&mut self, suffix: &Option<String>, start: usize) {
        if let Some(s) = suffix {
            if !INT_SUFFIXES.contains(&s.as_str()) {
                self.err("E0203", start, self.pos, format!("invalid suffix `{}` on an integer literal", s));
            }
        }
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    fn kinds(s: &str) -> Vec<TokenKind> {
        let (t, d) = lex(s);
        assert!(!d.has_errors(), "unexpected diagnostics: {:?}", d.items);
        t.into_iter().map(|t| t.kind).collect()
    }

    #[test]
    fn numbers_and_ranges() {
        assert_eq!(
            kinds("1..10"),
            vec![
                TokenKind::Int { digits: "1".into(), suffix: None },
                TokenKind::Punct(".."),
                TokenKind::Int { digits: "10".into(), suffix: None },
                TokenKind::Eof
            ]
        );
        assert_eq!(
            kinds("1_000.25f32")[0],
            TokenKind::Float { text: "1000.25".into(), suffix: Some("f32".into()) }
        );
        assert_eq!(
            kinds("0xFF_FFu64")[0],
            TokenKind::Int { digits: "0xFFFF".into(), suffix: Some("u64".into()) }
        );
        // x.0.1 is two tuple-field accesses.
        let k = kinds("x.0.1");
        assert_eq!(k[2], TokenKind::Int { digits: "0".into(), suffix: None });
        assert_eq!(k[3], TokenKind::Punct("."));
    }

    #[test]
    fn newline_flags() {
        let (t, _) = lex("a\n  + b // c\n/* x\n */ d");
        assert!(!t[0].nl_before);
        assert!(t[1].nl_before);
        assert!(!t[2].nl_before);
        assert!(t[3].nl_before);
    }

    #[test]
    fn strings() {
        let k = kinds(r#""a\tb {x + 1:.2} {{c}}""#);
        let TokenKind::Str(s) = &k[0] else { panic!() };
        assert_eq!(s.parts.len(), 3);
        assert_eq!(s.parts[0], StrPart::Text("a\tb ".into()));
        assert!(
            matches!(&s.parts[1], StrPart::Interp { src, spec: Some(sp), .. } if src == "x + 1" && sp == ".2")
        );
        assert_eq!(s.parts[2], StrPart::Text(" {c}".into()));
        let k = kinds("r#\"C:\\p \"q\"\"#");
        let TokenKind::Str(s) = &k[0] else { panic!() };
        assert_eq!(s.plain_text().unwrap(), "C:\\p \"q\"");
        let k = kinds("\"\"\"\n    one\n      two\n    \"\"\"");
        let TokenKind::Str(s) = &k[0] else { panic!() };
        assert_eq!(s.plain_text().unwrap(), "one\n  two");
    }

    #[test]
    fn keywords_and_reserved() {
        assert_eq!(kinds("as? as!")[..2], [TokenKind::Kw(Kw::AsQ), TokenKind::Kw(Kw::AsBang)]);
        let (_, d) = lex("let x");
        assert_eq!(d.items[0].code, "E0108");
        let (_, d) = lex("yield");
        assert_eq!(d.items[0].code, "E0104");
        assert_eq!(kinds("r#match")[0], TokenKind::Ident("match".into()));
    }

    #[test]
    fn errors() {
        let (_, d) = lex("\"abc");
        assert_eq!(d.items[0].code, "E0107");
        let (_, d) = lex("/* /* */");
        assert_eq!(d.items[0].code, "E0103");
        let (_, d) = lex("\"\\q\"");
        assert_eq!(d.items[0].code, "E0106");
        let (_, d) = lex("a\rb");
        assert_eq!(d.items[0].code, "E0102");
    }
}
