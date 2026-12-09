//! Low-level scanning helpers for the C89 post-processor: literal/comment
//! masking, brace matching, top-level splitting, the type-name set, and the
//! struct layout map. Everything here operates on plain text with no knowledge
//! of the IR; the rewriting passes in [`super::cl`] and [`super::hoist`] build
//! on these primitives.
//!
//! Masking replaces the contents of string/char literals and comments with
//! spaces while preserving byte length, so a pattern matched against the
//! masked text can be applied back to the original at the same offsets.

/// C keywords and runtime typedefs that can start a declaration. Used to tell
/// a declaration from an expression statement.
pub const C_KEYWORDS: &[&str] = &[
    "void", "char", "short", "int", "long", "float", "double", "signed", "unsigned", "const", "static",
    "extern", "struct", "union", "enum", "bool", "_Bool", "volatile", "register", "auto",
];

pub const RUNTIME_TYPES: &[&str] = &[
    "size_t",
    "ptrdiff_t",
    "wchar_t",
    "int8_t",
    "int16_t",
    "int32_t",
    "int64_t",
    "uint8_t",
    "uint16_t",
    "uint32_t",
    "uint64_t",
    "intptr_t",
    "uintptr_t",
    "pid_t",
    "rlim_t",
    "ssize_t",
    "stack_t",
    "posix_spawn_file_actions_t",
    "FILE",
    "off_t",
    "time_t",
];

/// Words that begin a control statement; never a declaration.
pub const CONTROL: &[&str] = &[
    "if", "for", "while", "switch", "return", "goto", "case", "default", "break", "continue", "else", "do",
    "typedef", "sizeof",
];

pub fn is_control(word: &str) -> bool {
    CONTROL.contains(&word)
}

/// The set of identifiers that may begin a type in a declaration. Built from
/// the keywords plus every `typedef` name found in the text.
pub fn build_type_set(text: &str) -> Vec<String> {
    let mut types: Vec<String> =
        C_KEYWORDS.iter().chain(RUNTIME_TYPES.iter()).map(|s| s.to_string()).collect();
    // `} NAME;` closes a typedef (struct/union/enum or anonymous).
    for name in closing_typedef_names(text) {
        push_unique(&mut types, name);
    }
    // Forward decls: `typedef struct TAG NAME;`, `typedef union/enum ... NAME;`.
    for name in forward_typedef_names(text) {
        push_unique(&mut types, name);
    }
    // Simple aliases: `typedef <type> NAME;`.
    for name in simple_typedef_names(text) {
        push_unique(&mut types, name);
    }
    types
}

fn push_unique(types: &mut Vec<String>, name: String) {
    if !types.contains(&name) {
        types.push(name);
    }
}

/// Identifiers immediately before a `;` that closes a `}` (typedef closers).
fn closing_typedef_names(text: &str) -> Vec<String> {
    let bytes = text.as_bytes();
    let mut out = Vec::new();
    let mut i = 0;
    while i < bytes.len() {
        if bytes[i] == b'}' {
            // Scan forward for an identifier then `;`.
            let mut j = i + 1;
            while j < bytes.len() && (bytes[j] as char).is_ascii_whitespace() {
                j += 1;
            }
            let start = j;
            while j < bytes.len() && is_ident_char(bytes[j]) {
                j += 1;
            }
            if j > start {
                let mut k = j;
                while k < bytes.len() && (bytes[k] as char).is_ascii_whitespace() {
                    k += 1;
                }
                if k < bytes.len() && bytes[k] == b';' {
                    out.push(text[start..j].to_string());
                }
            }
        }
        i += 1;
    }
    out
}

/// Names in `typedef struct|union|enum [TAG] NAME;`.
fn forward_typedef_names(text: &str) -> Vec<String> {
    let mut out = Vec::new();
    for line in text.lines() {
        let t = line.trim();
        let Some(rest) = t.strip_prefix("typedef") else { continue };
        let rest = rest.trim_start();
        let is_aggregate = ["struct", "union", "enum"]
            .iter()
            .any(|kw| rest.starts_with(kw) && rest[kw.len()..].starts_with(|c: char| c.is_whitespace()));
        if is_aggregate {
            if let Some(name) = last_ident_before_semi(rest) {
                out.push(name);
            }
        }
    }
    out
}

/// The last identifier in `s` that appears before a `;` (if any).
fn last_ident_before_semi(s: &str) -> Option<String> {
    let semi = s.find(';')?;
    let head = &s[..semi];
    let bytes = head.as_bytes();
    let mut j = bytes.len();
    while j > 0 && (bytes[j - 1] as char).is_ascii_whitespace() {
        j -= 1;
    }
    let end = j;
    let mut start = end;
    while start > 0 && is_ident_char(bytes[start - 1]) {
        start -= 1;
    }
    if start < end {
        Some(head[start..end].to_string())
    } else {
        None
    }
}

/// Names in `typedef <type> NAME;` (single-token or pointer type).
fn simple_typedef_names(text: &str) -> Vec<String> {
    let mut out = Vec::new();
    for line in text.lines() {
        let t = line.trim();
        let Some(rest) = t.strip_prefix("typedef") else { continue };
        let rest = rest.trim_start();
        let is_aggregate = ["struct", "union", "enum"]
            .iter()
            .any(|kw| rest.starts_with(kw) && rest[kw.len()..].starts_with(|c: char| c.is_whitespace()));
        if !is_aggregate {
            if let Some(name) = last_ident_before_semi(rest) {
                out.push(name);
            }
        }
    }
    out
}

pub fn is_ident_char(b: u8) -> bool {
    b.is_ascii_alphanumeric() || b == b'_'
}

/// The first identifier in `s`, if it starts with one.
pub fn first_ident(s: &str) -> Option<&str> {
    let bytes = s.as_bytes();
    let mut i = 0;
    while i < bytes.len() && (bytes[i] as char).is_ascii_whitespace() {
        i += 1;
    }
    if i >= bytes.len() || !is_ident_char(bytes[i]) {
        return None;
    }
    let start = i;
    while i < bytes.len() && is_ident_char(bytes[i]) {
        i += 1;
    }
    Some(&s[start..i])
}

/// Given the index of a `{`, return the index of the matching `}`, tracking
/// string and char literals. Returns `None` if unbalanced.
pub fn match_brace(text: &str, open_idx: usize) -> Option<usize> {
    let bytes = text.as_bytes();
    let mut depth = 0i32;
    let mut i = open_idx;
    let mut in_str: Option<u8> = None;
    while i < bytes.len() {
        let ch = bytes[i];
        if let Some(q) = in_str {
            if ch == b'\\' {
                i += 2;
                continue;
            }
            if ch == q {
                in_str = None;
            }
            i += 1;
            continue;
        }
        if ch == b'"' || ch == b'\'' {
            in_str = Some(ch);
            i += 1;
            continue;
        }
        if ch == b'{' {
            depth += 1;
        } else if ch == b'}' {
            depth -= 1;
            if depth == 0 {
                return Some(i);
            }
        }
        i += 1;
    }
    None
}

/// Split `body` on top-level commas (not inside parens/brackets/braces or
/// literals). Returns the trimmed pieces.
pub fn split_top(body: &str) -> Vec<&str> {
    let bytes = body.as_bytes();
    let mut parts = Vec::new();
    let mut depth = 0i32;
    let mut start = 0;
    let mut in_str: Option<u8> = None;
    let mut i = 0;
    while i < bytes.len() {
        let ch = bytes[i];
        if let Some(q) = in_str {
            if ch == b'\\' {
                i += 2;
                continue;
            }
            if ch == q {
                in_str = None;
            }
            i += 1;
            continue;
        }
        if ch == b'"' || ch == b'\'' {
            in_str = Some(ch);
            i += 1;
            continue;
        }
        match ch {
            b'(' | b'[' | b'{' => depth += 1,
            b')' | b']' | b'}' => depth -= 1,
            b',' if depth == 0 => {
                parts.push(body[start..i].trim());
                start = i + 1;
            }
            _ => {}
        }
        i += 1;
    }
    parts.push(body[start..].trim());
    parts
}

/// Find the index of the first top-level occurrence of `ch` (not inside
/// parens/brackets/braces or literals).
pub fn find_top_char(s: &str, ch: u8) -> Option<usize> {
    let bytes = s.as_bytes();
    let mut depth = 0i32;
    let mut in_str: Option<u8> = None;
    let mut i = 0;
    while i < bytes.len() {
        let c = bytes[i];
        if let Some(q) = in_str {
            if c == b'\\' {
                i += 2;
                continue;
            }
            if c == q {
                in_str = None;
            }
            i += 1;
            continue;
        }
        if c == b'"' || c == b'\'' {
            in_str = Some(c);
            i += 1;
            continue;
        }
        if c == ch && depth == 0 {
            return Some(i);
        }
        match c {
            b'(' | b'[' | b'{' => depth += 1,
            b')' | b']' | b'}' => depth -= 1,
            _ => {}
        }
        i += 1;
    }
    None
}

/// Mask one line: replace string/char literal contents and comment text with
/// spaces, preserving length. Returns the masked line and whether a block
/// comment is still open at end of line.
pub fn mask_line(line: &str, in_block_comment: bool) -> (String, bool) {
    let bytes = line.as_bytes();
    let mut out: Vec<u8> = vec![b' '; bytes.len()];
    let mut in_bc = in_block_comment;
    let mut i = 0;
    while i < bytes.len() {
        let ch = bytes[i];
        if in_bc {
            if ch == b'*' && i + 1 < bytes.len() && bytes[i + 1] == b'/' {
                in_bc = false;
                i += 2;
            } else {
                i += 1;
            }
            continue;
        }
        if ch == b'/' && i + 1 < bytes.len() && bytes[i + 1] == b'/' {
            break;
        }
        if ch == b'/' && i + 1 < bytes.len() && bytes[i + 1] == b'*' {
            in_bc = true;
            i += 2;
            continue;
        }
        if ch == b'"' || ch == b'\'' {
            let quote = ch;
            i += 1;
            while i < bytes.len() {
                if bytes[i] == b'\\' {
                    i += 2;
                    continue;
                }
                if bytes[i] == quote {
                    i += 1;
                    break;
                }
                i += 1;
            }
            continue;
        }
        out[i] = ch;
        i += 1;
    }
    (String::from_utf8_lossy(&out).into_owned(), in_bc)
}

/// Mask every line of `text`, returning the masked lines.
pub fn mask_all(text: &str) -> Vec<String> {
    let mut masked = Vec::new();
    let mut in_bc = false;
    for line in text.split('\n') {
        let (m, nb) = mask_line(line, in_bc);
        in_bc = nb;
        masked.push(m);
    }
    masked
}

/// True for lines that are part of a preprocessor directive (including
/// backslash-continued `#define` blocks).
pub fn preprocessor_flags(lines: &[String]) -> Vec<bool> {
    let mut flags = Vec::with_capacity(lines.len());
    let mut in_define = false;
    for l in lines {
        let stripped = l.trim_end();
        if in_define {
            flags.push(true);
            if !stripped.ends_with('\\') {
                in_define = false;
            }
            continue;
        }
        if l.trim_start().starts_with('#') {
            flags.push(true);
            if stripped.ends_with('\\') {
                in_define = true;
            }
        } else {
            flags.push(false);
        }
    }
    flags
}

/// A struct field: its name, the type it was declared with, and the ordered
/// field names of that type when it is a known nested aggregate struct (so a
/// braced initializer can be flattened into full field-path assignments).
#[derive(Clone)]
pub struct Field {
    pub name: String,
    pub ty: String,
    pub sub: Option<Vec<String>>,
}

/// A struct layout: the ordered top-level fields of a `struct NAME { ... }` or
/// a `typedef struct { ... } NAME;`.
pub type Layout = Vec<Field>;

/// Map every `struct NAME { ... }` and `typedef struct { ... } NAME;` to its
/// ordered fields. Bodies that cannot be parsed (e.g. a top-level union, as in
/// an enum) are skipped.
pub fn build_struct_layouts(text: &str) -> Vec<(String, Layout)> {
    let mut layouts = Vec::new();
    let bytes = text.as_bytes();
    let mut i = 0;
    while i < bytes.len() {
        if bytes[i] == b's' && i + 6 <= bytes.len() && &text[i..i + 6] == "struct" {
            if let Some((name, next_i)) = struct_at(text, i) {
                layouts.extend(struct_at_layouts(text, i, &name));
                i = next_i;
                continue;
            }
        }
        if bytes[i] == b't' && i + 7 <= bytes.len() && &text[i..i + 7] == "typedef" {
            if let Some((name, next_i)) = typedef_struct_at(text, i) {
                layouts.extend(typedef_struct_layouts(text, i, &name));
                i = next_i;
                continue;
            }
        }
        i += 1;
    }
    layouts
}

/// The layouts with nested struct types resolved: for each field whose type is
/// another known struct, its field names are recorded so a braced initializer
/// can be flattened to full field-path assignments. Runs to a fixed point so
/// chains of nested structs resolve.
pub fn resolve_nested(layouts: &[(String, Layout)]) -> Vec<(String, Layout)> {
    let mut map: Vec<(String, Layout)> = layouts.to_vec();
    for _ in 0..4 {
        let mut changed = false;
        // Snapshot the current (name -> field names) pairs so the lookup does
        // not borrow `map` while it is being mutated.
        let snapshot: Vec<(String, Vec<String>)> =
            map.iter().map(|(n, l)| (n.clone(), l.iter().map(|f| f.name.clone()).collect())).collect();
        for (_, layout) in map.iter_mut() {
            for field in layout.iter_mut() {
                if field.sub.is_some() || field.ty.is_empty() {
                    continue;
                }
                if let Some((_, names)) = snapshot.iter().find(|(n, _)| *n == field.ty) {
                    field.sub = Some(names.clone());
                    changed = true;
                }
            }
        }
        if !changed {
            break;
        }
    }
    map
}

/// If an anonymous `typedef struct { ... } NAME;` starts at the `typedef`
/// keyword at `start`, return the typedef name and the index to resume from.
/// Named `typedef struct TAG { ... } NAME;` forms are handled by `struct_at`.
fn typedef_struct_at(text: &str, start: usize) -> Option<(String, usize)> {
    let bytes = text.as_bytes();
    let mut j = skip_ws_bs(bytes, start + 7);
    if j >= bytes.len() || &text[j..j + 6] != "struct" {
        return None;
    }
    j = skip_ws_bs(bytes, j + 6);
    if j >= bytes.len() || bytes[j] != b'{' {
        return None;
    }
    let close = match_brace(text, j)?;
    // The typedef name is the identifier between `}` and the terminating `;`.
    let after = &text[close + 1..];
    let semi = after.find(';')?;
    let name = last_ident(&after[..semi])?;
    Some((name, close + 1 + semi + 1))
}

/// The layout of the anonymous struct whose body opens inside `typedef_struct_at`'s scan.
fn typedef_struct_layouts(text: &str, start: usize, name: &str) -> Vec<(String, Layout)> {
    let bytes = text.as_bytes();
    let mut j = skip_ws_bs(bytes, start + 7);
    j = skip_ws_bs(bytes, j + 6);
    let close = match match_brace(text, j) {
        Some(c) => c,
        None => return Vec::new(),
    };
    let body = &text[j + 1..close];
    match parse_fields(body) {
        Some(fields) => vec![(name.to_string(), fields)],
        None => Vec::new(),
    }
}

/// If a named struct definition starts at the `struct` keyword at `start`,
/// return its name and the index to resume scanning from (just past its body).
fn struct_at(text: &str, start: usize) -> Option<(String, usize)> {
    let bytes = text.as_bytes();
    let mut j = skip_ws_bs(bytes, start + 6);
    let name_start = j;
    while j < bytes.len() && is_ident_char(bytes[j]) {
        j += 1;
    }
    if j == name_start {
        return None;
    }
    let k = skip_ws_bs(bytes, j);
    if k >= bytes.len() || bytes[k] != b'{' {
        return None;
    }
    let name = text[name_start..j].to_string();
    let close = match_brace(text, k)?;
    Some((name, close + 1))
}

/// The layout (field list) of the struct whose body opens inside `struct_at`'s
/// scan, if its fields parse.
fn struct_at_layouts(text: &str, start: usize, name: &str) -> Vec<(String, Layout)> {
    let bytes = text.as_bytes();
    let mut j = skip_ws_bs(bytes, start + 6);
    while j < bytes.len() && is_ident_char(bytes[j]) {
        j += 1;
    }
    let k = skip_ws_bs(bytes, j);
    let close = match match_brace(text, k) {
        Some(c) => c,
        None => return Vec::new(),
    };
    let body = &text[k + 1..close];
    match parse_fields(body) {
        Some(fields) => vec![(name.to_string(), fields)],
        None => Vec::new(),
    }
}

/// The index of the first non-whitespace byte at or after `from` (byte slice).
fn skip_ws_bs(bytes: &[u8], from: usize) -> usize {
    let mut i = from;
    while i < bytes.len() && (bytes[i] as char).is_ascii_whitespace() {
        i += 1;
    }
    i
}

/// Parse a struct body into ordered top-level fields. Returns `None` if the
/// body has a top-level union (an enum) or no fields. A field whose type is a
/// known nested aggregate struct records that struct's fields, so a braced
/// initializer for it can be flattened to full field-path assignments.
pub fn parse_fields(body: &str) -> Option<Layout> {
    let bytes = body.as_bytes();
    let mut fields: Layout = Vec::new();
    let mut depth = 0i32;
    let mut cur = String::new();
    let mut decl_ty = String::new();
    let mut in_str: Option<u8> = None;
    let mut i = 0;
    while i < bytes.len() {
        let ch = bytes[i] as char;
        if let Some(q) = in_str {
            cur.push(ch);
            if ch == '\\' && i + 1 < bytes.len() {
                cur.push(bytes[i + 1] as char);
                i += 2;
                continue;
            }
            if (ch as u8) == q {
                in_str = None;
            }
            i += 1;
            continue;
        }
        if ch == '"' || ch == '\'' {
            in_str = Some(ch as u8);
            cur.push(ch);
            i += 1;
            continue;
        }
        match ch {
            '(' | '[' | '{' => depth += 1,
            ')' | ']' | '}' => depth -= 1,
            ';' if depth == 0 => {
                fields.extend(make_fields(&cur, &decl_ty));
                cur.clear();
                decl_ty.clear();
            }
            ',' if depth == 0 => {
                // A comma-separated declarator list: `and_location caller, library`.
                // The type prefix is captured once (on the first declarator) and
                // shared by every declarator in the list.
                if decl_ty.is_empty() {
                    decl_ty = leading_type(&cur);
                }
                fields.extend(make_fields_named(&cur, &decl_ty));
                cur.clear();
            }
            _ => {}
        }
        cur.push(ch);
        i += 1;
    }
    fields.extend(make_fields(&cur, &decl_ty));
    fields.retain(|f| !f.name.is_empty());
    if fields.is_empty() {
        None
    } else {
        Some(fields)
    }
}

/// The type prefix of a field declaration: everything before the declarator
/// name, including pointer stars and qualifiers. Used so each declarator in a
/// comma-separated list (`and_location caller, library`) shares one type.
fn leading_type(decl: &str) -> String {
    let cleaned = decl.trim().trim_end_matches(';').trim();
    let bytes = cleaned.as_bytes();
    // The declarator name is the identifier immediately after the last top-level
    // `*`; with no star it is the final identifier.
    let mut star = None;
    for (i, &b) in bytes.iter().enumerate() {
        if b == b'*' {
            star = Some(i);
        }
    }
    if let Some(s) = star {
        let after = &cleaned[s + 1..];
        let name_off = after.len() - after.trim_start().len();
        return cleaned[..s + 1 + name_off].trim().to_string();
    }
    let words: Vec<&str> = cleaned.split_whitespace().collect();
    if words.len() <= 1 {
        return String::new();
    }
    words[..words.len() - 1].join(" ")
}

/// Build the field(s) for one declarator piece, sharing `prefix` as its type.
fn make_fields_named(decl: &str, prefix: &str) -> Layout {
    let piece = decl.trim().trim_end_matches(';').trim();
    if piece.is_empty() {
        return Vec::new();
    }
    let name = last_ident(piece).unwrap_or_default();
    if name.is_empty() {
        return Vec::new();
    }
    let ty = if prefix.is_empty() {
        let idx = piece.rfind(&name).unwrap_or(0);
        piece[..idx].trim().trim_end_matches('*').trim().to_string()
    } else {
        prefix.to_string()
    };
    vec![Field { name, ty, sub: None }]
}

/// Build the field(s) of one complete top-level field declaration (ending at a
/// `;`). `decl_ty` is the type prefix captured for a multi-declarator list; when
/// empty it is derived from `decl`.
fn make_fields(decl: &str, decl_ty: &str) -> Layout {
    if !decl_ty.is_empty() {
        return make_fields_named(decl, decl_ty);
    }
    let prefix = leading_type(decl);
    make_fields_named(decl, &prefix)
}

/// The last identifier of a field declaration, ignoring array dimensions and
/// trailing pointer stars.
pub fn last_ident(decl: &str) -> Option<String> {
    // Strip array dimensions `[...]`.
    let mut cleaned = String::new();
    let bytes = decl.as_bytes();
    let mut skip = false;
    for &b in bytes {
        let c = b as char;
        if c == '[' {
            skip = true;
        } else if c == ']' {
            skip = false;
        } else if !skip {
            cleaned.push(c);
        }
    }
    let cleaned = cleaned.trim().trim_end_matches('*').trim();
    first_ident_words(cleaned).pop().map(|s| s.to_string())
}

fn first_ident_words(s: &str) -> Vec<&str> {
    let bytes = s.as_bytes();
    let mut out = Vec::new();
    let mut i = 0;
    while i < bytes.len() {
        if is_ident_char(bytes[i]) {
            let start = i;
            while i < bytes.len() && is_ident_char(bytes[i]) {
                i += 1;
            }
            out.push(&s[start..i]);
        } else {
            i += 1;
        }
    }
    out
}

/// The leading whitespace of a line.
pub fn line_indent(line: &str) -> &str {
    let end = line.len() - line.trim_start().len();
    &line[..end]
}
/// The trailing identifier of `s`, skipping trailing pointer stars and
/// whitespace (the declarator name in `TYPE *name`).
pub fn trailing_ident(s: &str) -> Option<&str> {
    let trimmed = s.trim_end();
    let bytes = trimmed.as_bytes();
    let mut end = bytes.len();
    while end > 0 && (bytes[end - 1] as char).is_ascii_whitespace() {
        end -= 1;
    }
    let mut name_end = end;
    while name_end > 0 && bytes[name_end - 1] == b'*' {
        name_end -= 1;
    }
    let mut start = name_end;
    while start > 0 && is_ident_char(bytes[start - 1]) {
        start -= 1;
    }
    if start == name_end {
        return None;
    }
    Some(&trimmed[start..end])
}

/// `(paren, bracket, init, prev_nonws)` after scanning a masked line. A `{`
/// is an initializer brace when inside parens/brackets/init, or when the
/// preceding non-whitespace character is `=`, `,`, `(`, or `{`.
pub fn net_depth(mline: &str, prev_ch: char) -> (i32, i32, i32, char) {
    let (mut paren, mut bracket, mut init) = (0, 0, 0);
    let mut prev = prev_ch;
    for ch in mline.chars() {
        match ch {
            '(' => paren += 1,
            ')' => paren -= 1,
            '[' => bracket += 1,
            ']' => bracket -= 1,
            '{' if paren > 0 || bracket > 0 || init > 0 || matches!(prev, '=' | ',' | '(' | '{') => init += 1,
            '}' if init > 0 => init -= 1,
            _ => {}
        }
        if !ch.is_whitespace() {
            prev = ch;
        }
    }
    (paren, bracket, init, prev)
}

/// True when accumulated masked statement lines form a complete statement:
/// delimiters balance and the text ends with `;`, `{`, or `}`.
pub fn stmt_complete(masked_acc: &[String], pd: i32, bd: i32, idt: i32) -> bool {
    if pd > 0 || bd > 0 || idt > 0 {
        return false;
    }
    let joined = masked_acc.join("\n");
    let trimmed = joined.trim_end();
    matches!(trimmed.chars().last(), Some(';') | Some('{') | Some('}'))
}

/// Join continuation lines starting at `i` until the statement is complete.
/// Returns the statement, its masked form, and the index just past the last
/// consumed line.
pub fn accumulate_stmt(
    lines: &[String],
    masked: &[String],
    pp: &[bool],
    i: usize,
) -> (String, String, usize) {
    let n = lines.len();
    let mut stmt_lines = vec![lines[i].clone()];
    let mut stmt_masked = vec![masked[i].clone()];
    let (mut pd, mut bd, mut idt, mut prev) = net_depth(&masked[i], '\0');
    let mut j = i;
    while !stmt_complete(&stmt_masked, pd, bd, idt) && j + 1 < n && !pp[j + 1] {
        j += 1;
        stmt_lines.push(lines[j].clone());
        stmt_masked.push(masked[j].clone());
        let (np, nb, ni, nprev) = net_depth(&masked[j], prev);
        pd += np;
        bd += nb;
        idt += ni;
        prev = nprev;
    }
    (stmt_lines.join("\n"), stmt_masked.join("\n"), j + 1)
}
