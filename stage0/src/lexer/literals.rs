//! Character, byte and string literals: escapes, raw and multi-line strings, and interpolation ([lex.literal]).

use super::*;

impl<'a> Lexer<'a> {
    /// Parses an escape after the backslash. Returns the decoded char.
    pub(super) fn escape(&mut self, allow_braces: bool) -> Option<char> {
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

    pub(super) fn char_literal(&mut self, start: usize) -> TokenKind {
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

    pub(super) fn byte_escape(&mut self) -> Option<u8> {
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

    pub(super) fn byte_literal(&mut self, start: usize) -> TokenKind {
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

    pub(super) fn byte_string(&mut self, start: usize) -> TokenKind {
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

    pub(super) fn raw_string(&mut self, start: usize) -> TokenKind {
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
    pub(super) fn quoted_string(&mut self, start: usize, kind: StrKind) -> TokenKind {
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
                    let Some(c) = self.escape(true) else { continue };
                    if kind == StrKind::C && c == '\0' {
                        self.err("E0106", self.pos - 2, self.pos, "C strings may not contain NUL");
                    }
                    text.push(c);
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
    pub(super) fn interpolation(&mut self) -> Option<StrPart> {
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
    pub(super) fn multiline_string(&mut self, start: usize) -> TokenKind {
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
        let body = dedent(raw);
        let parts = self.multiline_parts(&body, start, after_open);
        TokenKind::Str(StrLit { kind: StrKind::Multiline, parts })
    }

    /// Scans the dedented body of a multi-line string at `start` for
    /// escapes and interpolation. Its diagnostics point at the opening
    /// `"""` (`start..after_open`), since the body's offsets no longer
    /// match the source.
    fn multiline_parts(&mut self, body: &str, start: usize, after_open: usize) -> Vec<StrPart> {
        let mut sub = Lexer {
            src: body,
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
        parts
    }
}

/// The body of a multi-line string without the common leading
/// indentation of its non-blank lines; a last line holding only the
/// closing quotes' indentation is dropped ([lex.literal.string]).
fn dedent(raw: &str) -> String {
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
    dedented.join("\n")
}
