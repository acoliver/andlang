//! A text form of the token stream and lexical errors (`andlang lex`), one
//! token per line, so that another lexer can be compared with this one.
//!
//! ```text
//! START END NL KIND [VALUE...]
//! error CODE START END
//! ```
//!
//! `START`/`END` are byte offsets and `NL` is 1 if a line break precedes the
//! token. Kinds and values: `ident NAME`, `kw WORD`, `int DIGITS [SUFFIX]`,
//! `float TEXT [SUFFIX]`, `char HEX`, `byte DEC`, `punct P`, `underscore`,
//! `eof`, and `str KIND` followed by the parts: `text "ESCAPED"` and
//! `interp START END "SOURCE" ["SPEC"]`. Strings escape `\`, `"` and
//! characters below U+0020 or at U+007F as `\u{HEX}`. Errors follow the
//! tokens, in report order.

use super::{StrKind, StrPart, Token, TokenKind};
use crate::diag::Diagnostics;
use std::fmt::Write as _;

pub fn dump(tokens: &[Token], diags: &Diagnostics) -> String {
    let mut out = String::new();
    for t in tokens {
        let _ = write!(out, "{} {} {} ", t.span.start, t.span.end, u8::from(t.nl_before));
        kind(&mut out, &t.kind);
        out.push('\n');
    }
    for d in &diags.items {
        let _ = writeln!(out, "error {} {} {}", d.code, d.span.start, d.span.end);
    }
    out
}

fn kind(out: &mut String, k: &TokenKind) {
    let _ = match k {
        TokenKind::Ident(name) => write!(out, "ident {name}"),
        TokenKind::Kw(kw) => write!(out, "kw {}", kw.as_str()),
        TokenKind::Int { digits, suffix } => number(out, "int", digits, suffix.as_deref()),
        TokenKind::Float { text, suffix } => number(out, "float", text, suffix.as_deref()),
        TokenKind::Char(c) => write!(out, "char {:x}", u32::from(*c)),
        TokenKind::Byte(b) => write!(out, "byte {b}"),
        TokenKind::Punct(p) => write!(out, "punct {p}"),
        TokenKind::Underscore => write!(out, "underscore"),
        TokenKind::Eof => write!(out, "eof"),
        TokenKind::Str(lit) => {
            let name = match lit.kind {
                StrKind::Plain => "plain",
                StrKind::Multiline => "multiline",
                StrKind::Raw => "raw",
                StrKind::Bytes => "bytes",
                StrKind::C => "c",
            };
            out.push_str("str ");
            out.push_str(name);
            for part in &lit.parts {
                string_part(out, part);
            }
            Ok(())
        }
    };
}

fn number(out: &mut String, kind: &str, text: &str, suffix: Option<&str>) -> std::fmt::Result {
    match suffix {
        Some(s) => write!(out, "{kind} {text} {s}"),
        None => write!(out, "{kind} {text}"),
    }
}

fn string_part(out: &mut String, part: &StrPart) {
    match part {
        StrPart::Text(text) => {
            out.push_str(" text ");
            quoted(out, text);
        }
        StrPart::Interp { src, spec, span } => {
            let _ = write!(out, " interp {} {} ", span.start, span.end);
            quoted(out, src);
            if let Some(spec) = spec {
                out.push(' ');
                quoted(out, spec);
            }
        }
    }
}

pub(crate) fn quoted(out: &mut String, s: &str) {
    out.push('"');
    for c in s.chars() {
        match c {
            '\\' => out.push_str("\\\\"),
            '"' => out.push_str("\\\""),
            c if c < ' ' || c == '\u{7f}' => {
                let _ = write!(out, "\\u{{{:x}}}", u32::from(c));
            }
            c => out.push(c),
        }
    }
    out.push('"');
}
