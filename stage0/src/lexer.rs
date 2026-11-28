//! Lexer for the full Andlang token set ([lex.*], docs/spec/full/02-grammar.md
//! [gram.lex]). Each token records whether a line break precedes it; the
//! parser applies statement termination ([lex.semi]).

use crate::diag::{Diagnostic, Diagnostics};
use crate::source::Span;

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

/// Moves tokens lexed from a text that will sit at `base` in a larger
/// source, including the spans of interpolated expressions.
pub fn shift(toks: &mut [Token], base: usize) {
    let sh = |s: Span| Span::new(s.start + base, s.end + base);
    for t in toks {
        t.span = sh(t.span);
        if let TokenKind::Str(lit) = &mut t.kind {
            for p in &mut lit.parts {
                if let StrPart::Interp { span, .. } = p {
                    *span = sh(*span);
                }
            }
        }
    }
}

pub fn lex(text: &str) -> (Vec<Token>, Diagnostics) {
    let mut lx =
        Lexer { src: text, bytes: text.as_bytes(), pos: 0, diags: Diagnostics::default(), toks: Vec::new() };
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
    fn peek(&self) -> Option<char> {
        self.src[self.pos..].chars().next()
    }

    fn peek_at(&self, n: usize) -> Option<char> {
        self.src[self.pos..].chars().nth(n)
    }

    fn byte_at(&self, i: usize) -> Option<u8> {
        self.bytes.get(i).copied()
    }

    fn bump(&mut self) -> Option<char> {
        let c = self.peek()?;
        self.pos += c.len_utf8();
        Some(c)
    }

    fn err(&mut self, code: &'static str, start: usize, end: usize, msg: impl Into<String>) {
        self.diags.push(Diagnostic::error(code, Span::new(start, end), msg));
    }

    fn push(&mut self, kind: TokenKind, start: usize, nl_before: bool) {
        self.toks.push(Token { kind, span: Span::new(start, self.pos), nl_before });
    }

    fn run(&mut self) {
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
    #[allow(clippy::excessive_nesting)] // size debt: split this function
    fn skip_trivia(&mut self) -> bool {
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
                    while let Some(b) = self.byte_at(self.pos) {
                        if b == b'\n' {
                            break;
                        }
                        self.pos += 1;
                    }
                }
                Some(b'/') if self.byte_at(self.pos + 1) == Some(b'*') => {
                    let start = self.pos;
                    self.pos += 2;
                    let mut depth = 1;
                    while depth > 0 {
                        match self.byte_at(self.pos) {
                            None => {
                                self.err("E0103", start, start + 2, "unterminated block comment");
                                return nl;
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
                }
                _ => return nl,
            }
        }
    }

    fn token(&mut self, c: char, start: usize) -> Option<TokenKind> {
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
        for set in [PUNCT3, PUNCT2, PUNCT1] {
            for p in set {
                if self.src[self.pos..].starts_with(p) {
                    self.pos += p.len();
                    return Some(TokenKind::Punct(p));
                }
            }
        }
        self.bump();
        self.err("E0203", start, self.pos, format!("unexpected character `{}`", c.escape_default()));
        None
    }

    fn raw_string_ahead(&self) -> bool {
        let rest = &self.bytes[self.pos + 1..];
        let hashes = rest.iter().take_while(|&&b| b == b'#').count();
        rest.get(hashes) == Some(&b'"')
    }

    fn ident(&mut self, start: usize) -> TokenKind {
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
                self.diags.push(
                    Diagnostic::error("E0108", Span::new(start, self.pos), "`let` is not an Andlang keyword")
                        .with_help("use `const` for an immutable binding or `var` for a mutable one"),
                );
            } else {
                self.err("E0104", start, self.pos, format!("`{}` is reserved for future use", word));
            }
        }
        TokenKind::Ident(word.to_string())
    }

    fn digits(&mut self, valid: impl Fn(char) -> bool, start: usize) -> String {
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

    fn suffix(&mut self) -> Option<String> {
        let s = self.pos;
        if !self.peek().is_some_and(|c| c.is_ascii_alphabetic()) {
            return None;
        }
        while self.peek().is_some_and(|c| c.is_ascii_alphanumeric()) {
            self.bump();
        }
        Some(self.src[s..self.pos].to_string())
    }

    fn number(&mut self, start: usize) -> TokenKind {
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

    fn check_int_suffix(&mut self, suffix: &Option<String>, start: usize) {
        if let Some(s) = suffix {
            if !INT_SUFFIXES.contains(&s.as_str()) {
                self.err("E0203", start, self.pos, format!("invalid suffix `{}` on an integer literal", s));
            }
        }
    }

    /// Parses an escape after the backslash. Returns the decoded char.
    fn escape(&mut self, allow_braces: bool) -> Option<char> {
        let start = self.pos - 1;
        let c = self.bump()?;
        let out = match c {
            'n' => '\n',
            'r' => '\r',
            't' => '\t',
            '\\' => '\\',
            '0' => '\0',
            '"' => '"',
            '\'' => '\'',
            '{' | '}' if allow_braces => c,
            'u' => {
                if self.peek() != Some('{') {
                    self.err("E0106", start, self.pos, "expected `{` after `\\u`");
                    return None;
                }
                self.bump();
                let hs = self.pos;
                while self.peek().is_some_and(|c| c.is_ascii_hexdigit()) {
                    self.bump();
                }
                let hex = &self.src[hs..self.pos];
                if self.peek() != Some('}') || hex.is_empty() || hex.len() > 6 {
                    self.err(
                        "E0106",
                        start,
                        self.pos,
                        "invalid unicode escape (expected `\\u{` 1 to 6 hex digits `}`)",
                    );
                    return None;
                }
                self.bump();
                let v = u32::from_str_radix(hex, 16).unwrap();
                match char::from_u32(v) {
                    Some(ch) => ch,
                    None => {
                        self.err("E0106", start, self.pos, "unicode escape is not a scalar value");
                        return None;
                    }
                }
            }
            other => {
                self.err(
                    "E0106",
                    start,
                    self.pos,
                    format!("invalid escape sequence `\\{}`", other.escape_default()),
                );
                return None;
            }
        };
        Some(out)
    }

    fn char_literal(&mut self, start: usize) -> TokenKind {
        self.bump(); // '
        let value = match self.peek() {
            None | Some('\n') | Some('\'') => {
                self.err("E0107", start, self.pos, "unterminated or empty character literal");
                return TokenKind::Char('\0');
            }
            Some('\\') => {
                self.bump();
                self.escape(true).unwrap_or('\0')
            }
            Some(_) => self.bump().unwrap(),
        };
        if self.peek() != Some('\'') {
            self.err("E0107", start, self.pos, "unterminated character literal");
            return TokenKind::Char(value);
        }
        self.bump();
        TokenKind::Char(value)
    }

    fn byte_escape(&mut self) -> Option<u8> {
        let start = self.pos - 1;
        if self.peek() == Some('x') {
            self.bump();
            let hs = self.pos;
            for _ in 0..2 {
                if self.peek().is_some_and(|c| c.is_ascii_hexdigit()) {
                    self.bump();
                }
            }
            if self.pos - hs != 2 {
                self.err("E0106", start, self.pos, "expected two hex digits after `\\x`");
                return None;
            }
            return Some(u8::from_str_radix(&self.src[hs..self.pos], 16).unwrap());
        }
        let c = self.escape(false)?;
        if c.is_ascii() {
            Some(c as u8)
        } else {
            self.err("E0106", start, self.pos, "byte escapes must be ASCII");
            None
        }
    }

    fn byte_literal(&mut self, start: usize) -> TokenKind {
        self.bump(); // '
        let value = match self.peek() {
            None | Some('\n') | Some('\'') => {
                self.err("E0107", start, self.pos, "unterminated or empty byte literal");
                return TokenKind::Byte(0);
            }
            Some('\\') => {
                self.bump();
                self.byte_escape().unwrap_or(0)
            }
            Some(c) => {
                self.bump();
                if !c.is_ascii() {
                    self.err("E0106", start, self.pos, "byte literals must be ASCII");
                }
                c as u8
            }
        };
        if self.peek() != Some('\'') {
            self.err("E0107", start, self.pos, "unterminated byte literal");
        } else {
            self.bump();
        }
        TokenKind::Byte(value)
    }

    fn byte_string(&mut self, start: usize) -> TokenKind {
        self.bump(); // "
        let mut text = String::new();
        loop {
            match self.peek() {
                None | Some('\n') => {
                    self.err("E0107", start, self.pos, "unterminated byte string literal");
                    break;
                }
                Some('"') => {
                    self.bump();
                    break;
                }
                Some('\\') => {
                    self.bump();
                    if let Some(b) = self.byte_escape() {
                        text.push(b as char);
                    }
                }
                Some(c) => {
                    self.bump();
                    if !c.is_ascii() {
                        self.err("E0106", self.pos - c.len_utf8(), self.pos, "byte strings must be ASCII");
                    }
                    text.push(c);
                }
            }
        }
        TokenKind::Str(StrLit { kind: StrKind::Bytes, parts: vec![StrPart::Text(text)] })
    }

    fn raw_string(&mut self, start: usize) -> TokenKind {
        self.bump(); // r
        let mut hashes = 0;
        while self.peek() == Some('#') {
            hashes += 1;
            self.bump();
        }
        self.bump(); // "
        let body_start = self.pos;
        let closing = format!("\"{}", "#".repeat(hashes));
        match self.src[self.pos..].find(&closing) {
            Some(i) => {
                let body = self.src[body_start..body_start + i].to_string();
                self.pos = body_start + i + closing.len();
                TokenKind::Str(StrLit { kind: StrKind::Raw, parts: vec![StrPart::Text(body)] })
            }
            None => {
                self.pos = self.src.len();
                self.err("E0107", start, start + 1 + hashes + 1, "unterminated raw string literal");
                TokenKind::Str(StrLit { kind: StrKind::Raw, parts: vec![] })
            }
        }
    }

    /// Plain and C strings: escapes, `{{`/`}}`, interpolation.
    #[allow(clippy::excessive_nesting)] // size debt: split this function
    fn quoted_string(&mut self, start: usize, kind: StrKind) -> TokenKind {
        self.bump(); // "
        let mut parts = Vec::new();
        let mut text = String::new();
        loop {
            match self.peek() {
                None | Some('\n') | Some('\r') => {
                    self.err("E0107", start, start + 1, "unterminated string literal");
                    break;
                }
                Some('"') => {
                    self.bump();
                    break;
                }
                Some('\\') => {
                    self.bump();
                    if let Some(c) = self.escape(true) {
                        if kind == StrKind::C && c == '\0' {
                            self.err("E0106", self.pos - 2, self.pos, "C strings may not contain NUL");
                        }
                        text.push(c);
                    }
                }
                Some('{') if self.peek_at(1) == Some('{') => {
                    self.pos += 2;
                    text.push('{');
                }
                Some('}') if self.peek_at(1) == Some('}') => {
                    self.pos += 2;
                    text.push('}');
                }
                Some('{') => {
                    if kind == StrKind::C {
                        self.err(
                            "E0106",
                            self.pos,
                            self.pos + 1,
                            "C strings cannot interpolate; write `\\{` or `{{`",
                        );
                        self.bump();
                        continue;
                    }
                    if !text.is_empty() {
                        parts.push(StrPart::Text(std::mem::take(&mut text)));
                    }
                    if let Some(p) = self.interpolation() {
                        parts.push(p);
                    } else {
                        break;
                    }
                }
                Some('}') => {
                    self.err(
                        "E0106",
                        self.pos,
                        self.pos + 1,
                        "unmatched `}` in string literal; write `}}` or `\\}`",
                    );
                    self.bump();
                }
                Some(c) => {
                    self.bump();
                    text.push(c);
                }
            }
        }
        if !text.is_empty() || parts.is_empty() {
            parts.push(StrPart::Text(text));
        }
        TokenKind::Str(StrLit { kind, parts })
    }

    /// Scans `{expr[:spec]}` starting at `{`. Returns None if the string ends.
    fn interpolation(&mut self) -> Option<StrPart> {
        let open = self.pos;
        self.bump(); // {
        let expr_start = self.pos;
        let mut depth = 0i32;
        let mut colon: Option<usize> = None;
        loop {
            match self.peek() {
                None | Some('\n') | Some('"') => {
                    self.err("E0107", open, open + 1, "unterminated interpolation in string literal");
                    return None;
                }
                Some('(') | Some('[') | Some('{') => depth += 1,
                Some(')') | Some(']') => depth -= 1,
                Some('}') if depth == 0 => break,
                Some('}') => depth -= 1,
                Some(':') if depth == 0 && colon.is_none() => colon = Some(self.pos),
                _ => {}
            }
            self.bump();
        }
        let end = self.pos;
        self.bump(); // }
        let (src, spec) = match colon {
            Some(c) => (self.src[expr_start..c].to_string(), Some(self.src[c + 1..end].to_string())),
            None => (self.src[expr_start..end].to_string(), None),
        };
        if src.trim().is_empty() {
            self.err("E0106", open, self.pos, "empty interpolation `{}`; write `{{}}` for literal braces");
        }
        Some(StrPart::Interp { src, spec, span: Span::new(expr_start, end) })
    }

    /// `"""` multi-line strings: the opening `"""` must end its line; the
    /// first and last line breaks are removed and so is the common leading
    /// indentation of the non-blank lines ([lex.literal.string]).
    #[allow(clippy::too_many_lines)] // size debt: split this function
    fn multiline_string(&mut self, start: usize) -> TokenKind {
        self.pos += 3;
        let after_open = self.pos;
        let line_end = self.src[self.pos..].find('\n').map(|i| self.pos + i);
        match line_end {
            Some(e) if self.src[self.pos..e].trim_end_matches('\r').trim().is_empty() => self.pos = e + 1,
            _ => {
                self.err("E0203", start, after_open, "the opening `\"\"\"` must be followed by a line break");
            }
        }
        let body_start = self.pos;
        let Some(rel) = self.src[body_start..].find("\"\"\"") else {
            self.pos = self.src.len();
            self.err("E0107", start, after_open, "unterminated multi-line string literal");
            return TokenKind::Str(StrLit { kind: StrKind::Multiline, parts: vec![] });
        };
        let raw = &self.src[body_start..body_start + rel];
        self.pos = body_start + rel + 3;
        // Lines of the body; the line holding the closing quotes counts for
        // indentation only if it is blank.
        let mut lines: Vec<&str> = raw.split('\n').map(|l| l.trim_end_matches('\r')).collect();
        let last_blank = lines.last().is_some_and(|l| l.trim().is_empty());
        let indent = lines
            .iter()
            .filter(|l| !l.trim().is_empty())
            .map(|l| l.len() - l.trim_start_matches([' ', '\t']).len())
            .min()
            .unwrap_or(0);
        if last_blank {
            lines.pop();
        }
        let dedented: Vec<&str> =
            lines.iter().map(|l| if l.len() >= indent { &l[indent..] } else { l.trim_start() }).collect();
        let body = dedented.join("\n");
        // Re-scan the dedented body for escapes and interpolation.
        let mut sub = Lexer {
            src: &body,
            bytes: body.as_bytes(),
            pos: 0,
            diags: Diagnostics::default(),
            toks: Vec::new(),
        };
        let mut parts = Vec::new();
        let mut text = String::new();
        while let Some(c) = sub.peek() {
            match c {
                '\\' => {
                    sub.bump();
                    if let Some(c) = sub.escape(true) {
                        text.push(c);
                    }
                }
                '{' if sub.peek_at(1) == Some('{') => {
                    sub.pos += 2;
                    text.push('{');
                }
                '}' if sub.peek_at(1) == Some('}') => {
                    sub.pos += 2;
                    text.push('}');
                }
                '{' => {
                    if !text.is_empty() {
                        parts.push(StrPart::Text(std::mem::take(&mut text)));
                    }
                    match sub.interpolation() {
                        Some(StrPart::Interp { src, spec, .. }) => {
                            parts.push(StrPart::Interp { src, spec, span: Span::new(start, self.pos) })
                        }
                        _ => break,
                    }
                }
                _ => {
                    sub.bump();
                    text.push(c);
                }
            }
        }
        for mut d in sub.diags.items {
            d.span = Span::new(start, after_open);
            self.diags.push(d);
        }
        if !text.is_empty() || parts.is_empty() {
            parts.push(StrPart::Text(text));
        }
        TokenKind::Str(StrLit { kind: StrKind::Multiline, parts })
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
