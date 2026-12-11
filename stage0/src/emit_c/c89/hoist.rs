//! The declaration-hoisting pass: the second half of [`super::transform`].
//!
//! C89 requires every declaration in a block to precede its statements. The
//! emitter interleaves declarations and statements freely, so this pass builds
//! a tree of blocks and statements, then moves each block-local declaration to
//! the top of its block.
//!
//! A declaration with a non-constant initializer is split: the declaration
//! (`T x;`) hoists to the block top while the assignment (`x = init;`) stays
//! at the original position, preserving evaluation order. Declarations whose
//! initializer is braced or constant, and arrays, hoist whole. File scope is
//! never reordered, and a block containing a preprocessor conditional is left
//! alone (the conditional selects between same-named declarations).

use super::scan;
use std::collections::HashSet;

/// One item in the flat statement/brace stream.
enum Item {
    /// A `{` line that opens a block.
    Open(String),
    /// A `}` line that closes a block: the line text.
    Close(String),
    /// A statement: (is_declaration, lines, in-place assignment or None).
    Stmt(bool, Vec<String>, Option<String>),
    /// A line passed through untouched (preprocessor directive).
    Raw(String),
}

/// A node in the block tree. A block carries its opening and closing brace
/// lines so they are re-emitted around the (possibly reordered) children.
enum Node {
    Block(String, Option<String>, Vec<Node>),
    Stmt(bool, Vec<String>, Option<String>),
    Raw(String),
}

pub fn hoist_decls(text: &str, types: &[String]) -> String {
    let types: HashSet<String> = types.iter().cloned().collect();
    let lines: Vec<String> = text.split('\n').map(String::from).collect();
    let masked = scan::mask_all(text);
    let pp = scan::preprocessor_flags(&lines);

    let items = build_items(&lines, &masked, &pp, &types);
    let (tree, _, _) = build_tree(&items, 0);
    let mut out = Vec::new();
    emit_tree(&tree, &mut out, true);
    out.join("\n")
}

/// Phase 1: split the text into a flat list of items.
fn build_items(lines: &[String], masked: &[String], pp: &[bool], types: &HashSet<String>) -> Vec<Item> {
    let mut items = Vec::new();
    let n = lines.len();
    let mut i = 0;
    while i < n {
        if pp[i] {
            items.push(Item::Raw(lines[i].clone()));
            i += 1;
            continue;
        }
        let (stmt, smask, next_i) = scan::accumulate_stmt(lines, masked, pp, i);
        i = next_i;
        split_braces(&stmt, &smask, &mut items, types);
    }
    items
}

/// Split one statement at top-level block braces, appending items. Initializer
/// braces (a braced init-list) are not block braces and are kept inside the
/// statement.
fn split_braces(stmt: &str, smask: &str, items: &mut Vec<Item>, types: &HashSet<String>) {
    let bytes = smask.as_bytes();
    let mut pos = 0;
    let mut frag_start = 0;
    let (mut paren, mut bracket, mut init) = (0i32, 0i32, 0i32);
    let mut prev = ' ';
    while pos < bytes.len() {
        let ch = bytes[pos] as char;
        match ch {
            '(' => {
                paren += 1;
                pos += 1;
            }
            ')' => {
                paren -= 1;
                pos += 1;
            }
            '[' => {
                bracket += 1;
                pos += 1;
            }
            ']' => {
                bracket -= 1;
                pos += 1;
            }
            '{' if is_init_brace(paren, bracket, init, prev) => {
                init += 1;
                pos += 1;
                if !ch.is_whitespace() {
                    prev = ch;
                }
                continue;
            }
            '}' if init > 0 => {
                init -= 1;
                pos += 1;
                if !ch.is_whitespace() {
                    prev = ch;
                }
                continue;
            }
            '{' => {
                let frag = &stmt[frag_start..pos];
                if frag.trim_end().ends_with(';') {
                    flush_fragment(frag, &smask[frag_start..pos], items, types);
                    frag_start = pos;
                }
                items.push(Item::Open(stmt[frag_start..pos + 1].to_string()));
                frag_start = pos + 1;
                pos += 1;
                continue;
            }
            '}' => {
                let frag = &stmt[frag_start..pos];
                if frag.trim_end().ends_with(';') {
                    flush_fragment(frag, &smask[frag_start..pos], items, types);
                    frag_start = pos;
                }
                items.push(Item::Close(stmt[frag_start..pos + 1].to_string()));
                frag_start = pos + 1;
                pos += 1;
                continue;
            }
            _ => pos += 1,
        }
        if !ch.is_whitespace() {
            prev = ch;
        }
    }
    flush_fragment(&stmt[frag_start..], &smask[frag_start..], items, types);
}

fn is_init_brace(paren: i32, bracket: i32, init: i32, prev: char) -> bool {
    paren > 0 || bracket > 0 || init > 0 || matches!(prev, '=' | ',' | '(' | '{')
}

/// Add the text between braces as a statement item, classifying it for
/// hoisting. A declaration is split into a hoisted declaration and an in-place
/// assignment; anything else is kept whole.
fn flush_fragment(text: &str, masked_text: &str, items: &mut Vec<Item>, types: &HashSet<String>) {
    if text.trim().is_empty() {
        return;
    }
    match classify_hoist(text, masked_text, types) {
        Classified::Decl(hoisted, inplace) => {
            items.push(Item::Stmt(true, vec![hoisted], None));
            if let Some(assignment) = inplace {
                items.push(Item::Stmt(false, vec![assignment], None));
            }
        }
        Classified::Keep => items.push(Item::Stmt(false, vec![text.to_string()], None)),
    }
}

/// The classification of a statement for hoisting.
enum Classified {
    /// A declaration: the hoisted declaration line and the optional in-place
    /// assignment line.
    Decl(String, Option<String>),
    /// Not a declaration; keep as-is.
    Keep,
}

/// Classify a statement as a declaration (and how to split it) or keep it.
fn classify_hoist(stmt: &str, smask: &str, types: &HashSet<String>) -> Classified {
    let indent = scan::line_indent(stmt);
    let s = strip_leading_comments(stmt);
    if s.is_empty() || s.starts_with('#') {
        return Classified::Keep;
    }
    let Some(first) = scan::first_ident(&s) else { return Classified::Keep };
    if scan::is_control(first) {
        return Classified::Keep;
    }
    let Some(parsed) = parse_decl(&s) else { return Classified::Keep };
    if !types.contains(&parsed.ty_first) {
        return Classified::Keep;
    }
    if scan::is_control(parsed.name) {
        return Classified::Keep;
    }
    if has_top_comma(smask) {
        return Classified::Keep;
    }
    split_declaration(indent, parsed)
}

/// A parsed declaration: type, name, array dimensions, and initializer.
struct ParsedDecl<'a> {
    ty: &'a str,
    ty_first: String,
    name: &'a str,
    arr: &'a str,
    init: Option<&'a str>,
}

/// Parse `TYPE name [dims] [= init] ;` (trailing comment allowed).
fn parse_decl(s: &str) -> Option<ParsedDecl<'_>> {
    let body = s.strip_suffix(';')?;
    // Find the last top-level `=` (the initializer separator), if any.
    let eq = scan::find_top_char(body, b'=');
    let (lhs, init) = match eq {
        Some(e) => (&body[..e], Some(body[e + 1..].trim())),
        None => (body, None),
    };
    let lhs = lhs.trim_end();
    // The declarator is `NAME` possibly followed by `[dim]` groups (a C89
    // array declarator). Peel the trailing bracket groups first, then the name.
    let (lhs, arr) = split_trailing_array(lhs);
    let name = scan::trailing_ident(lhs)?;
    let ty = &lhs[..lhs.len() - name.len()];
    if ty.trim().is_empty() {
        return None;
    }
    let ty_first = scan::first_ident(ty)?.to_string();
    Some(ParsedDecl { ty: ty.trim(), ty_first, name, arr, init })
}

/// Split a declarator's left-hand side into the part before any trailing
/// `[dim]` array groups and those groups themselves. A C89 array declarator
/// is `NAME[dim]`; the `[` must directly follow an identifier character.
fn split_trailing_array(lhs: &str) -> (&str, &str) {
    let trimmed = lhs.trim_end();
    if !trimmed.ends_with(']') {
        return (lhs, "");
    }
    if let Some(open) = scan::find_top_char(trimmed, b'[') {
        let before = trimmed[..open].trim_end();
        let prev_is_ident = before.chars().next_back().is_some_and(|c| scan::is_ident_char(c as u8));
        if prev_is_ident {
            return (&trimmed[..open], &trimmed[open..]);
        }
    }
    (lhs, "")
}

/// Separate trailing `[...]` array dimensions from the type and name.
/// True if the masked statement has a comma at nesting depth 0 (a
/// multi-declarator declaration, which this pass does not split).
fn has_top_comma(smask: &str) -> bool {
    let mut depth = 0;
    for ch in smask.chars() {
        match ch {
            '(' | '[' | '{' => depth += 1,
            ')' | ']' | '}' => depth -= 1,
            ',' if depth == 0 => return true,
            _ => {}
        }
    }
    false
}

/// Remove leading whitespace, block comments, and line comments.
fn strip_leading_comments(stmt: &str) -> String {
    let mut s = stmt;
    loop {
        s = s.trim_start();
        if let Some(rest) = s.strip_prefix("/*") {
            match rest.find("*/") {
                Some(end) => s = &rest[end + 2..],
                None => return String::new(),
            }
        } else if let Some(rest) = s.strip_prefix("//") {
            s = match rest.find('\n') {
                Some(end) => &rest[end + 1..],
                None => "",
            };
        } else {
            return s.trim().to_string();
        }
    }
}
/// Build the hoisted declaration and in-place assignment for a declaration.
///
/// Trailing pointer stars attach to the declarator name (`T *x;`), matching
/// the emitter's output. A declaration whose initializer is braced or belongs
/// to an array hoists whole (it cannot be split into a declaration and an
/// assignment); a non-const declaration with a scalar initializer splits into
/// a hoisted declaration and an in-place assignment, preserving evaluation
/// order. A const variable with a non-constant initializer drops its `const`
/// so it can be split; a const variable with a constant initializer hoists
/// whole (a const cannot be assigned after declaration).
fn split_declaration(indent: &str, parsed: ParsedDecl) -> Classified {
    let name = parsed.name;
    let arr = parsed.arr;
    let (base, stars) = split_stars(parsed.ty);
    let Some(init) = parsed.init else {
        return Classified::Decl(format!("{indent}{base} {stars}{name}{arr};"), None);
    };
    let whole =
        |base: &str, st: &str| Classified::Decl(format!("{indent}{base} {st}{name}{arr} = {init};"), None);
    // Arrays and braced initializers cannot be split: hoist whole.
    if !arr.is_empty() || init.starts_with('{') {
        return whole(&base, &stars);
    }
    // A `static` definition at file scope keeps its initializer: splitting it
    // would leave an assignment at file scope, which C89 does not allow. Only
    // block-local declarations are split.
    if parsed.ty.split_whitespace().next() == Some("static") {
        return whole(&base, &stars);
    }
    if var_is_const(parsed.ty) {
        if is_constant_init(init) {
            return whole(&base, &stars);
        }
        let ty_nc = drop_var_const(parsed.ty);
        let (base_nc, stars_nc) = split_stars(&ty_nc);
        return Classified::Decl(
            format!("{indent}{base_nc} {stars_nc}{name}{arr};"),
            Some(format!("{indent}{name} = {init};")),
        );
    }
    Classified::Decl(format!("{indent}{base} {stars}{name}{arr};"), Some(format!("{indent}{name} = {init};")))
}

/// Split a type into its base (trailing `*`s removed) and the trailing stars.
fn split_stars(ty: &str) -> (String, String) {
    let trimmed = ty.trim_end();
    let star_count = trimmed.chars().rev().take_while(|c| *c == '*').count();
    let base = trimmed[..trimmed.len() - star_count].trim().to_string();
    (base, "*".repeat(star_count))
}

/// True if the variable itself is const (the last `*` segment contains const).
fn var_is_const(ty: &str) -> bool {
    let segments: Vec<&str> = ty.split('*').collect();
    let last = segments.last().copied().unwrap_or("");
    last.split_whitespace().any(|w| w == "const")
}

/// Remove the `const` that qualifies the variable (the last `*` segment).
fn drop_var_const(ty: &str) -> String {
    let mut segments: Vec<String> = ty.split('*').map(|s| s.to_string()).collect();
    if let Some(last) = segments.last_mut() {
        let cleaned: Vec<&str> = last.split_whitespace().filter(|w| *w != "const").collect();
        *last = cleaned.join(" ");
    }
    segments.join("*")
}

/// True if the initializer can be evaluated without reading any variable,
/// so the declaration may be hoisted whole (a `const` cannot be assigned
/// after declaration, so a non-constant initializer must instead be split
/// into a hoisted declaration plus an in-place assignment). An initializer
/// is constant when every identifier token in it is a C keyword, a runtime
/// type name, or one of `true` / `false` / `NULL`; anything else (a local
/// variable, a macro that names a variable, a field access) reads a value
/// that may not be assigned yet at hoist time. A type or keyword followed
/// by `(` is a cast, not a call, and is constant-safe; any other identifier
/// followed by `(` is a function call and is not. String and character
/// literal contents are skipped so their text is never scanned as code.
fn is_constant_init(init: &str) -> bool {
    const LITERALS: &[&str] = &["true", "false", "NULL"];
    let bytes = init.as_bytes();
    let mut i = 0;
    while i < bytes.len() {
        let c = bytes[i];
        if c == b'"' || c == b'\'' {
            // Skip the literal's contents, honouring backslash escapes.
            let quote = c;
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
        if c.is_ascii_digit() {
            // A numeric literal: consume the digits, an optional exponent,
            // and the integer/floating suffixes (`u`, `l`, `ll`, `f`, ...),
            // so the suffix letters are never mistaken for identifiers.
            while i < bytes.len()
                && (bytes[i].is_ascii_digit()
                    || bytes[i] == b'.'
                    || bytes[i] == b'e'
                    || bytes[i] == b'E'
                    || ((bytes[i] == b'+' || bytes[i] == b'-')
                        && i > 0
                        && (bytes[i - 1] == b'e' || bytes[i - 1] == b'E')))
            {
                i += 1;
            }
            while i < bytes.len()
                && (bytes[i] == b'u'
                    || bytes[i] == b'U'
                    || bytes[i] == b'l'
                    || bytes[i] == b'L'
                    || bytes[i] == b'f'
                    || bytes[i] == b'F')
            {
                i += 1;
            }
            continue;
        }
        if scan::is_ident_char(c) {
            let start = i;
            while i < bytes.len() && scan::is_ident_char(bytes[i]) {
                i += 1;
            }
            let word = &init[start..i];
            // A following `(` makes it a call, unless it names a type or a
            // control/keyword construct (a cast such as `(uint8_t)`).
            let mut j = i;
            while j < bytes.len() && (bytes[j] as char).is_ascii_whitespace() {
                j += 1;
            }
            let followed_by_paren = j < bytes.len() && bytes[j] == b'(';
            if followed_by_paren
                && !(scan::C_KEYWORDS.contains(&word)
                    || scan::CONTROL.contains(&word)
                    || scan::RUNTIME_TYPES.contains(&word))
            {
                return false;
            }
            if !(scan::C_KEYWORDS.contains(&word)
                || scan::RUNTIME_TYPES.contains(&word)
                || LITERALS.contains(&word))
            {
                return false;
            }
            continue;
        }
        i += 1;
    }
    true
}

/// Phase 2: nest the flat items into a tree. Returns the children, the index
/// just past the consumed items, and the closing brace line (`None` if the
/// block ran to end of input).
fn build_tree(items: &[Item], idx: usize) -> (Vec<Node>, usize, Option<String>) {
    let mut children = Vec::new();
    let mut i = idx;
    while i < items.len() {
        match &items[i] {
            Item::Close(line) => return (children, i + 1, Some(line.clone())),
            Item::Open(line) => {
                let (block, next, close_line) = build_tree(items, i + 1);
                children.push(Node::Block(line.clone(), close_line, block));
                i = next;
            }
            Item::Raw(line) => {
                children.push(Node::Raw(line.clone()));
                i += 1;
            }
            Item::Stmt(is_decl, lines, inplace) => {
                children.push(Node::Stmt(*is_decl, lines.clone(), inplace.clone()));
                i += 1;
            }
        }
    }
    (children, i, None)
}

/// Phase 3: emit a block's children with declarations hoisted to the top.
/// File scope is not reordered; a block with a preprocessor conditional is
/// left unhoisted.
fn emit_tree(children: &[Node], out: &mut Vec<String>, top: bool) {
    if top || children.iter().any(|c| matches!(c, Node::Raw(l) if is_conditional(l))) {
        for c in children {
            emit_child(c, out);
        }
        return;
    }
    let mut decls = Vec::new();
    let mut others = Vec::new();
    for c in children {
        if let Node::Stmt(true, _, _) = c {
            decls.push(c);
        } else {
            others.push(c);
        }
    }
    for c in decls.iter().chain(others.iter()) {
        emit_child(c, out);
    }
}

fn is_conditional(line: &str) -> bool {
    let s = line.trim();
    let Some(rest) = s.strip_prefix('#') else { return false };
    let rest = rest.trim_start();
    ["if", "ifdef", "ifndef", "elif", "else", "endif"]
        .iter()
        .any(|kw| rest == *kw || rest.starts_with(&format!("{kw} ")))
}

fn emit_child(child: &Node, out: &mut Vec<String>) {
    match child {
        Node::Stmt(_, lines, inplace) => {
            out.extend(lines.iter().cloned());
            if let Some(assignment) = inplace {
                out.push(assignment.clone());
            }
        }
        Node::Block(open, close, block) => {
            out.push(open.clone());
            emit_tree(block, out, false);
            if let Some(close) = close {
                out.push(close.clone());
            }
        }
        Node::Raw(line) => out.push(line.clone()),
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn hoist_array_decl_after_statements() {
        let src =
            "void f(void) {\n    int x;\n    if (x) {\n        g();\n    }\n    char buf[40];\n    h();\n}\n";
        let mut types: Vec<String> = vec!["char".into(), "int".into(), "void".into()];
        types.extend(scan::C_KEYWORDS.iter().map(|s| s.to_string()));
        let out = hoist_decls(src, &types);
        eprintln!("OUTPUT:\n{out}");
        // The array decl should be hoisted to the top of the function block.
        let buf_pos = out.find("char buf[40];").expect("buf decl present");
        let if_pos = out.find("if (x)").expect("if present");
        assert!(buf_pos < if_pos, "buf decl should be hoisted before the if statement");
    }

    #[test]
    fn const_with_variable_init_is_split_not_hoisted_whole() {
        // The emitter writes `uint8_t l0_a = 10;` followed by
        // `const uint8_t t1 = l0_a;`. The hoist pass splits both into
        // hoisted declarations plus in-place assignments; the in-place
        // assignments keep their relative order, so `t1 = l0_a;` still runs
        // after `l0_a = 10;`. Hoisting the const declaration WHOLE would run
        // its initialiser at the top of the block, before `l0_a` is assigned,
        // reading garbage.
        let src = "void f(void) {\n    uint8_t l0_a = ((uint8_t)10ULL);\n    const uint8_t t1 = l0_a;\n    g(t1);\n}\n";
        let types = scan::build_type_set(src);
        let out = hoist_decls(src, &types);
        eprintln!("OUTPUT:\n{out}");
        // The const qualifier must be dropped so the declaration can be split.
        assert!(
            !out.contains("const uint8_t t1 = l0_a;"),
            "const-with-variable-init must not be hoisted whole"
        );
        // Both declarations are hoisted to the top of the block.
        out.find("uint8_t l0_a;").expect("l0_a decl present");
        let decl_t1 = out.find("uint8_t t1;").expect("t1 decl present");
        // The in-place assignments follow, in the emitter's original order.
        let assign_a = out.find("l0_a = ((uint8_t)10ULL);").expect("source assignment present");
        let assign_t1 = out.find("t1 = l0_a;").expect("t1 assignment present");
        assert!(decl_t1 < assign_a, "t1 declaration should be hoisted above the in-place assignments");
        assert!(assign_a < assign_t1, "t1 = l0_a must run after l0_a is assigned, not before");
    }

    #[test]
    fn const_with_constant_init_is_hoisted_whole() {
        // A `const` temporary initialised from a literal stays const and is
        // hoisted whole (it cannot be assigned after declaration).
        let src = "void f(void) {\n    const uint8_t t1 = ((uint8_t)10ULL);\n    g(t1);\n}\n";
        let types = scan::build_type_set(src);
        let out = hoist_decls(src, &types);
        eprintln!("OUTPUT:\n{out}");
        assert!(
            out.contains("const uint8_t t1 = ((uint8_t)10ULL);"),
            "const-with-constant-init should be hoisted whole"
        );
    }
}
