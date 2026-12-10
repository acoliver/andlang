//! The compound-literal rewriting pass: the first half of [`super::transform`].
//!
//! Walks the emitted text statement by statement and rewrites each C99-only
//! construct into its C89 equivalent. Compound literals become a declared
//! variable plus field assignments (or a block-local temporary when the
//! literal is an inline call argument); `for` initializer declarations are
//! wrapped in a block; the `inline` keyword is stripped; the
//! `AND_STDOUT`/`AND_STDERR` macros become file-scope statics.
//!
//! Statements are accumulated across continuation lines (unbalanced parens)
//! before being classified, so a multi-line initializer is handled as one unit.

use super::scan;
use super::Ctx;
use std::collections::HashSet;

/// A parsed compound literal: its type and the text between its braces.
struct Cl {
    ty: String,
    body: String,
}

/// A designated initializer list: `(path, value)` pairs, in source order.
type Designators = Vec<(String, String)>;

pub fn transform(text: &str, ctx: &mut Ctx) -> String {
    let lines: Vec<String> = text.split('\n').map(String::from).collect();
    let masked = scan::mask_all(text);
    let pp = scan::preprocessor_flags(&lines);
    let types: HashSet<String> = scan::build_type_set(text).into_iter().collect();

    let mut out: Vec<String> = Vec::new();
    let mut wrapper_stack: Vec<usize> = Vec::new();
    let mut brace_depth = 0i32;

    let n = lines.len();
    let mut i = 0;
    while i < n {
        if pp[i] {
            if !handle_std_macro(&lines[i], &mut out) {
                out.push(lines[i].clone());
            }
            i += 1;
            continue;
        }

        let start_line = i;
        let (stmt, stmt_masked, next_i) = scan::accumulate_stmt(&lines, &masked, &pp, i);
        i = next_i;

        let rewritten = rewrite_statement(&stmt, &stmt_masked, &types, ctx);
        let opened_wrapper = rewritten.iter().any(|l| l == WRAPPER_OPEN);
        let emitted: Vec<&String> = rewritten.iter().filter(|l| *l != WRAPPER_OPEN).collect();

        let emit_delta = brace_delta_emitted(&emitted);
        let prev_depth = brace_depth;
        brace_depth += emit_delta;
        if opened_wrapper {
            wrapper_stack.push(prev_depth as usize + 1);
        }
        for l in emitted {
            out.push(l.clone());
        }
        while let Some(&top) = wrapper_stack.last() {
            if (brace_depth as usize) <= top {
                wrapper_stack.pop();
                out.push(format!("{}{}", scan::line_indent(&lines[start_line]), "}"));
            } else {
                break;
            }
        }
    }

    out.join("\n")
}

const WRAPPER_OPEN: &str = "__C89_WRAPPER_OPEN__";

fn brace_delta_emitted(emitted: &[&String]) -> i32 {
    let mut delta = 0;
    let mut in_bc = false;
    for l in emitted {
        let (m, nb) = scan::mask_line(l, in_bc);
        in_bc = nb;
        delta += m.matches('{').count() as i32 - m.matches('}').count() as i32;
    }
    delta
}

/// Replace the `AND_STDOUT`/`AND_STDERR` compound-literal macros with
/// file-scope statics. Returns true if the line was handled.
fn handle_std_macro(line: &str, out: &mut Vec<String>) -> bool {
    for (macro_name, static_name) in [("AND_STDOUT", "and_c89_stdout"), ("AND_STDERR", "and_c89_stderr")] {
        let prefix = format!("#define {macro_name} ((");
        if let Some(rest) = line.strip_prefix(&prefix) {
            // `and_out){fd, buf})`
            if let Some(close) = rest.find("})") {
                let inner = &rest[..close]; // `and_out){fd, buf`
                if let Some(brace) = inner.find('{') {
                    let fields = &inner[brace + 1..];
                    out.push(format!("static and_out {static_name} = {{{fields}}};"));
                    out.push(format!("#define {macro_name} {static_name}"));
                    return true;
                }
            }
        }
    }
    false
}

/// Rewrite one statement (possibly multi-line). Returns the output lines,
/// which may include the [`WRAPPER_OPEN`] marker when a `for` wrapper block
/// is opened.
fn rewrite_statement(stmt: &str, smask: &str, types: &HashSet<String>, ctx: &mut Ctx) -> Vec<String> {
    if let Some(lines) = rewrite_ffi_alias(stmt) {
        return lines;
    }
    if let Some(lines) = rewrite_and_caller(stmt) {
        return lines;
    }
    if let Some(decl) = parse_decl_init(stmt, types) {
        return rewrite_decl_init(decl, stmt, smask, types, ctx);
    }
    if has_inline_cl(smask) {
        return block_wrap(stmt, smask, ctx);
    }
    if let Some(fw) = rewrite_for_init(stmt, types) {
        return fw;
    }
    vec![strip_inline(stmt)]
}

/// A foreign function declaration carries a GNU `__asm__` label that binds
/// the mangled name to the real C symbol:
///
/// ```c
/// extern size_t and_ext_fopen(size_t, size_t) __asm__(AND_SYM("fopen"));
/// ```
///
/// `__asm__` is a GNU extension that strict-C89 compilers (OpenWatcom wcc)
/// reject. The portable equivalent is a macro: `#define` the mangled name
/// to the real symbol, so every call site `and_ext_fopen(...)` expands to
/// `fopen(...)`, which resolves against the real prototype the runtime's
/// standard headers already provide. The declaration is kept under the
/// mangled name (never the real one): declaring `fopen` again with the
/// FFI's `size_t` parameter types would clash with the `FILE *fopen(const
/// char *, const char *)` prototype in `<stdio.h>`. Because the `#define`
/// is emitted after the declaration, the declaration itself is not
/// macro-expanded, and it becomes a harmless unused declaration. Returns
/// the replacement lines, or `None` when the statement is not such a
/// declaration.
fn rewrite_ffi_alias(stmt: &str) -> Option<Vec<String>> {
    let trimmed = stmt.trim();
    let asm_at = trimmed.find("__asm__(AND_SYM(")?;
    let before = trimmed[..asm_at].trim_end();
    if !before.ends_with(')') {
        return None;
    }
    // The symbol name is the string literal inside AND_SYM("...").
    let after = &trimmed[asm_at + "__asm__(AND_SYM(".len()..];
    let sym = after.split('"').nth(1)?;
    if !sym.chars().all(|c| c.is_ascii_alphanumeric() || c == '_') {
        return None;
    }
    // `before` is `extern RET and_ext_NAME(params)`. Split at the first
    // top-level `(` to recover the declarator head, then drop the trailing
    // mangled name; what remains (after an optional `extern`) is the return
    // type.
    let paren = scan::find_top_char(before, b'(')?;
    let head = &before[..paren];
    let params = &before[paren..];
    let mut words: Vec<&str> = head.split_whitespace().collect();
    let is_extern = words.first() == Some(&"extern");
    if is_extern {
        words.remove(0);
    }
    let mangled = words.pop()?;
    if !mangled.starts_with("and_ext_") {
        // Exported functions (`RET NAME(params) __asm__(...)`) are library
        // entry points; renaming them is a linker concern, not a C89 one.
        return None;
    }
    let ret = words.join(" ");
    if ret.is_empty() {
        return None;
    }
    Some(vec![format!("extern {ret} {mangled}{params};"), format!("#define {mangled} {sym}")])
}

/// `and_caller = (and_location){f, l, c};` becomes three field assignments.
fn rewrite_and_caller(stmt: &str) -> Option<Vec<String>> {
    let trimmed = stmt.trim();
    let rest = trimmed.strip_prefix("and_caller")?.trim_start();
    let rest = rest.strip_prefix('=')?.trim_start();
    let ty = rest.strip_prefix("(and_location)")?.trim_start();
    let body = ty.strip_prefix('{')?.strip_suffix("};")?;
    let parts = scan::split_top(body);
    if parts.len() != 3 {
        return None;
    }
    let indent = scan::line_indent(stmt);
    Some(vec![
        format!("{indent}and_caller.file = {};", parts[0]),
        format!("{indent}and_caller.line = {};", parts[1]),
        format!("{indent}and_caller.col = {};", parts[2]),
    ])
}

/// Strip the C99 `inline` keyword (word-boundary, case-sensitive).
fn strip_inline(stmt: &str) -> String {
    let mut out = String::with_capacity(stmt.len());
    for word in split_keep_whitespace(stmt) {
        if word == "inline" {
            out.push(' ');
        } else {
            out.push_str(&word);
        }
    }
    out
}

/// Split `s` into identifier/whitespace/other tokens, keeping every byte.
fn split_keep_whitespace(s: &str) -> Vec<String> {
    let bytes = s.as_bytes();
    let mut out = Vec::new();
    let mut i = 0;
    while i < bytes.len() {
        if scan::is_ident_char(bytes[i]) {
            let start = i;
            while i < bytes.len() && scan::is_ident_char(bytes[i]) {
                i += 1;
            }
            out.push(s[start..i].to_string());
        } else {
            out.push(s[i..i + 1].to_string());
            i += 1;
        }
    }
    out
}

/// A parsed declaration with an initializer.
struct DeclInit<'a> {
    indent: &'a str,
    const_kw: &'a str,
    ty: String,
    name: &'a str,
    init: &'a str,
}

/// Parse `[const ]TYPE name = init;` where TYPE starts with a known type.
fn parse_decl_init<'a>(stmt: &'a str, types: &HashSet<String>) -> Option<DeclInit<'a>> {
    let indent = scan::line_indent(stmt);
    let body = stmt[indent.len()..].trim_end_matches(';').trim_end();
    // Find the last top-level `=`.
    let eq = scan::find_top_char(body, b'=')?;
    let lhs = body[..eq].trim_end();
    let init = body[eq + 1..].trim();
    // lhs is `[const ]TYPE name`.
    let (const_kw, lhs2) = split_const(lhs);
    let name = scan::trailing_ident(lhs2)?;
    let ty = lhs2[..lhs2.len() - name.len()].trim();
    if ty.is_empty() {
        return None;
    }
    let ty_first = scan::first_ident(ty)?;
    if !types.contains(ty_first) && !types.contains(ty) {
        return None;
    }
    if scan::is_control(name) {
        return None;
    }
    Some(DeclInit { indent, const_kw, ty: ty.to_string(), name, init })
}

fn split_const(s: &str) -> (&str, &str) {
    if let Some(rest) = s.strip_prefix("const ") {
        ("const", rest.trim_start())
    } else {
        ("", s)
    }
}

/// Rewrite a declaration-with-initializer that contains compound literals.
fn rewrite_decl_init(
    decl: DeclInit,
    stmt: &str,
    smask: &str,
    types: &HashSet<String>,
    ctx: &mut Ctx,
) -> Vec<String> {
    // Ternary of two compound literals: cond ? (T){..} : (T){..}
    if let Some(tern) = parse_ternary_cl(decl.init, types) {
        return rewrite_ternary_cl(&tern, &decl);
    }
    // Single compound-literal initializer: (T){..}
    if let Some(cl) = extract_single_cl(decl.init) {
        return rewrite_cl_decl(&cl, &decl, ctx);
    }
    // No CL at the top level, but the initializer may hold an inline CL.
    if has_inline_cl(&scan::mask_line(stmt, false).0) {
        return block_wrap(stmt, smask, ctx);
    }
    vec![stmt.to_string()]
}

/// Rewrite a decl whose initializer is a single compound literal.
fn rewrite_cl_decl(cl: &Cl, decl: &DeclInit, ctx: &Ctx) -> Vec<String> {
    let parts = scan::split_top(&cl.body);
    let designators = parse_designators(&parts);
    let kind = classify_cl(designators.as_deref());
    match kind {
        "enum" => enum_field_assigns(decl, &cl.ty, designators.unwrap()),
        "positional" => positional_decl(decl, cl, ctx),
        _ => struct_field_assigns(decl, &cl.ty, designators.unwrap()),
    }
}

/// A positional CL: use field assignments when a layout is known (a braced
/// initializer with runtime values is not valid C89), else keep the braces.
fn positional_decl(decl: &DeclInit, cl: &Cl, ctx: &Ctx) -> Vec<String> {
    let body = cl.body.trim();
    let layout = ctx.layout(&cl.ty);
    if body == "0" {
        if let Some(lay) = layout {
            return zero_assigns(decl, lay);
        }
    }
    if let Some(lay) = layout {
        let mut out = vec![format!("{}{} {};", decl.indent, decl.ty, decl.name)];
        emit_positional_assigns(&mut out, decl.indent, decl.name, body, lay);
        return out;
    }
    let const_kw = if decl.const_kw.is_empty() { "" } else { "const " };
    vec![format!("{}{}{} {} = {{{}}};", decl.indent, const_kw, decl.ty, decl.name, cl.body)]
}

/// Classify a CL by its designator paths: `enum`, `fn`, `struct`, or
/// `positional` (no designators).
fn classify_cl(designators: Option<&[(String, String)]>) -> &'static str {
    let Some(fields) = designators else { return "positional" };
    let paths: Vec<&str> = fields.iter().map(|(p, _)| p.as_str()).collect();
    if paths.iter().any(|p| *p == "tag" || p.starts_with("tag.") || p.starts_with("u.")) {
        return "enum";
    }
    if paths.iter().any(|p| *p == "code" || p.starts_with("code.") || p.starts_with("env.")) {
        return "fn";
    }
    "struct"
}

/// Parse `.path = value` designators. Returns None if any part is positional.
fn parse_designators(parts: &[&str]) -> Option<Designators> {
    let mut out = Vec::with_capacity(parts.len());
    for p in parts {
        let p = p.trim();
        let rest = p.strip_prefix('.')?;
        let eq = rest.find('=')?;
        let path = rest[..eq].trim();
        let value = rest[eq + 1..].trim();
        if !is_designator_path(path) {
            return None;
        }
        out.push((path.to_string(), value.to_string()));
    }
    Some(out)
}

fn is_designator_path(s: &str) -> bool {
    !s.is_empty()
        && s.split('.').all(|seg| {
            let mut chars = seg.chars();
            matches!(chars.next(), Some(c) if c.is_ascii_alphabetic() || c == '_')
                && chars.all(|c| c.is_ascii_alphanumeric() || c == '_')
        })
}

/// Enum CL: declare, then assign `.tag` and flatten `.u.vN = { .fM = x }`.
fn enum_field_assigns(decl: &DeclInit, _ty: &str, fields: Designators) -> Vec<String> {
    let mut out = vec![format!("{}{} {};", decl.indent, decl.ty, decl.name)];
    emit_field_assigns(&mut out, decl.indent, decl.name, &fields);
    out
}

/// Struct/tuple/fn CL: declare, then assign each designated field.
fn struct_field_assigns(decl: &DeclInit, _ty: &str, fields: Designators) -> Vec<String> {
    let mut out = vec![format!("{}{} {};", decl.indent, decl.ty, decl.name)];
    emit_field_assigns(&mut out, decl.indent, decl.name, &fields);
    out
}

/// Emit `name.path = value;` for each designator, flattening a nested
/// braced designated initializer (`.u.vN = { .fM = x }` -> `.u.vN.fM = x`).
fn emit_field_assigns(out: &mut Vec<String>, indent: &str, name: &str, fields: &Designators) {
    for (path, value) in fields {
        if path.starts_with("u.") {
            let inner_parts = scan::split_top(strip_braces(value));
            if let Some(inner) = parse_designators(&inner_parts) {
                for (ipath, iv) in inner {
                    out.push(format!("{indent}{name}.{path}.{ipath} = {iv};"));
                }
                continue;
            }
        }
        out.push(format!("{indent}{name}.{path} = {value};"));
    }
}

fn strip_braces(s: &str) -> &str {
    let s = s.trim();
    if let Some(rest) = s.strip_prefix('{') {
        if let Some(inner) = rest.strip_suffix('}') {
            return inner;
        }
    }
    s
}

/// Assign each top-level positional value to the matching layout field,
/// flattening a braced value whose field type is a known nested struct into
/// full field-path assignments (a braced aggregate assigned with `=` is not
/// valid C89). A bare `0` value zeroes every field of a nested struct.
fn emit_positional_assigns(
    out: &mut Vec<String>,
    indent: &str,
    name: &str,
    body: &str,
    layout: &[scan::Field],
) {
    for (idx, value) in scan::split_top(body).into_iter().enumerate() {
        let Some(field) = layout.get(idx) else { continue };
        match &field.sub {
            Some(sub) => emit_nested_assigns(out, indent, &format!("{name}.{}", field.name), value, sub),
            None => out.push(format!("{indent}{name}.{} = {};", field.name, value.trim())),
        }
    }
}

/// Assign one nested-aggregate field. The nested layout is the list of field
/// NAMES (a braced value is flattened against it; a bare `0` zeroes every
/// nested field; anything else is assigned directly).
fn emit_nested_assigns(out: &mut Vec<String>, indent: &str, path: &str, value: &str, names: &[String]) {
    let value = value.trim();
    if value == "0" {
        for f in names {
            out.push(format!("{indent}{path}.{f} = 0;"));
        }
        return;
    }
    if let Some(inner) = strip_braces_opt(value) {
        emit_positional_names(out, indent, path, inner, names);
        return;
    }
    out.push(format!("{indent}{path} = {value};"));
}

/// Assign each top-level positional value to the matching field name, flattening
/// a braced value whose field has a known nested layout.
fn emit_positional_names(out: &mut Vec<String>, indent: &str, name: &str, body: &str, names: &[String]) {
    for (idx, value) in scan::split_top(body).into_iter().enumerate() {
        let Some(field) = names.get(idx) else { continue };
        out.push(format!("{indent}{name}.{field} = {};", value.trim()));
    }
}

fn strip_braces_opt(s: &str) -> Option<&str> {
    let s = s.trim();
    let inner = s.strip_prefix('{')?.strip_suffix('}')?;
    Some(inner)
}

/// `{ 0 }` CL: assign 0 to every layout field.
fn zero_assigns(decl: &DeclInit, layout: &[scan::Field]) -> Vec<String> {
    let mut out = vec![format!("{}{} {};", decl.indent, decl.ty, decl.name)];
    for field in layout {
        out.push(format!("{}{}.{} = 0;", decl.indent, decl.name, field.name));
    }
    out
}

/// If `init` is exactly `(TYPE){...}` (braces balanced), return the CL.
fn extract_single_cl(init: &str) -> Option<Cl> {
    let init = init.trim();
    let rest = init.strip_prefix('(')?.trim_start();
    let paren_close = rest.find(')')?;
    let ty = rest[..paren_close].trim();
    if !is_plain_ident(ty) {
        return None;
    }
    let after = rest[paren_close + 1..].trim_start();
    let body = after.strip_prefix('{')?;
    let body = body.strip_suffix('}')?;
    if brace_balance(body) != 0 {
        return None;
    }
    Some(Cl { ty: ty.to_string(), body: body.to_string() })
}

fn is_plain_ident(s: &str) -> bool {
    let mut chars = s.chars();
    matches!(chars.next(), Some(c) if c.is_ascii_alphabetic() || c == '_')
        && chars.all(|c| c.is_ascii_alphanumeric() || c == '_')
}

/// Net `{ - }` balance of `s`, tracking literals.
fn brace_balance(s: &str) -> i32 {
    let bytes = s.as_bytes();
    let mut d = 0;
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
        } else if ch == b'{' {
            d += 1;
        } else if ch == b'}' {
            d -= 1;
        }
        i += 1;
    }
    d
}

/// A parsed ternary of two compound literals of the same type.
struct TernaryCl {
    cond: String,
    then_body: String,
    else_body: String,
}

/// Parse `cond ? (T){..} : (T){..}` with the same T in both arms.
fn parse_ternary_cl(init: &str, types: &HashSet<String>) -> Option<TernaryCl> {
    let q = scan::find_top_char(init, b'?')?;
    let c = find_top_char_after(init, b':', q + 1)?;
    let cond = init[..q].trim().to_string();
    let then_arm = init[q + 1..c].trim();
    let else_arm = init[c + 1..].trim();
    let then_cl = extract_single_cl(then_arm)?;
    let else_cl = extract_single_cl(else_arm)?;
    if then_cl.ty != else_cl.ty || !types.contains(&then_cl.ty) {
        return None;
    }
    Some(TernaryCl { cond, then_body: then_cl.body, else_body: else_cl.body })
}

fn find_top_char_after(s: &str, ch: u8, start: usize) -> Option<usize> {
    if start >= s.len() {
        return None;
    }
    scan::find_top_char(&s[start..], ch).map(|r| start + r)
}

/// Rewrite a ternary of CLs into `T x; if (cond) { assigns } else { assigns }`.
fn rewrite_ternary_cl(tern: &TernaryCl, decl: &DeclInit) -> Vec<String> {
    let mut out = vec![format!("{}{} {};", decl.indent, decl.ty, decl.name)];
    let inner = format!("{}    ", decl.indent);
    out.push(format!("{}if ({}) {{", decl.indent, tern.cond));
    emit_arm_assigns(&mut out, &inner, decl.name, &tern.then_body);
    out.push(format!("{}}} else {{", decl.indent));
    emit_arm_assigns(&mut out, &inner, decl.name, &tern.else_body);
    out.push(format!("{}{}", decl.indent, "}"));
    out
}

fn emit_arm_assigns(out: &mut Vec<String>, indent: &str, name: &str, body: &str) {
    let fields_parts = scan::split_top(body);
    if let Some(fields) = parse_designators(&fields_parts) {
        emit_field_assigns(out, indent, name, &fields);
    }
}

/// True if `smask` holds a CL used as a call argument (preceded by `,` or `(`,
/// not by `=`).
fn has_inline_cl(smask: &str) -> bool {
    for (start, ty) in cl_spans(smask) {
        let _ = ty;
        let pre = smask[..start].trim_end();
        if pre.ends_with('=') {
            continue;
        }
        if pre.ends_with(',') || pre.ends_with('(') {
            return true;
        }
    }
    false
}

/// Each compound literal in `masked`: (start index, type).
fn cl_spans(masked: &str) -> Vec<(usize, String)> {
    let bytes = masked.as_bytes();
    let mut out = Vec::new();
    let mut i = 0;
    while i < bytes.len() {
        if bytes[i] == b'(' {
            if let Some((name, brace)) = cl_at(masked, i) {
                out.push((i, name));
                i = brace;
                continue;
            }
        }
        i += 1;
    }
    out
}

/// If a compound literal starts at the `(` at `start`, return its type name
/// and the index of its `{`.
fn cl_at(masked: &str, start: usize) -> Option<(String, usize)> {
    let bytes = masked.as_bytes();
    let mut j = skip_ws(bytes, start + 1);
    let name_start = j;
    while j < bytes.len() && scan::is_ident_char(bytes[j]) {
        j += 1;
    }
    if j == name_start {
        return None;
    }
    let name = masked[name_start..j].to_string();
    let k = skip_ws(bytes, j);
    if k >= bytes.len() || bytes[k] != b')' {
        return None;
    }
    let m = skip_ws(bytes, k + 1);
    if m >= bytes.len() || bytes[m] != b'{' {
        return None;
    }
    Some((name, m))
}

/// The index of the first non-whitespace byte at or after `from`.
fn skip_ws(bytes: &[u8], from: usize) -> usize {
    let mut i = from;
    while i < bytes.len() && (bytes[i] as char).is_ascii_whitespace() {
        i += 1;
    }
    i
}

/// Rewrite a statement holding an inline CL. A labeled statement is wrapped
/// in a block with the label outside (a goto to the label enters the block,
/// so the temporary is always initialized). Otherwise a uniquely named
/// temporary is declared before the statement.
fn block_wrap(stmt: &str, smask: &str, ctx: &mut Ctx) -> Vec<String> {
    for (start, ty) in cl_spans(smask) {
        let pre = smask[..start].trim_end();
        if pre.ends_with('=') || !(pre.ends_with(',') || pre.ends_with('(')) {
            continue;
        }
        let Some(brace_open) = find_cl_brace(smask, start) else { continue };
        let Some(close) = scan::match_brace(smask, brace_open) else { continue };
        let body = &stmt[brace_open + 1..close];
        let line_start = stmt[..start].rfind('\n').map(|p| p + 1).unwrap_or(0);
        let prefix = &stmt[line_start..start];
        let (indent, label) = split_label(prefix);
        let replaced = replace_cl_with_temp(stmt, start, close + 1, None);
        let layout = ctx.layout(&ty).map(|l| l.to_vec());
        // Without a known layout, fall back to a braced initializer (only valid
        // when every value is a compile-time constant).
        let Some(layout) = layout else {
            let init_body = cl_init_body(body, &ty, ctx);
            if let Some(label) = label {
                let stripped = strip_leading_label(&replaced);
                return vec![format!("{indent}{label}{{ {ty} and_c89_t = {{{init_body}}}; {stripped} }}")];
            }
            ctx.temp += 1;
            let temp = format!("and_c89_t{}", ctx.temp);
            let replaced = replace_cl_with_temp(stmt, start, close + 1, Some(&temp));
            return vec![format!("{indent}{ty} {temp} = {{{init_body}}};"), replaced];
        };
        // With a layout, build the temporary by field assignment so runtime
        // values stay valid C89 (a braced aggregate initializer must be constant).
        if let Some(label) = label {
            let stripped = strip_leading_label(&replaced);
            let mut lines = vec![format!("{indent}{label}{{"), format!("{indent}    {ty} and_c89_t;")];
            emit_positional_assigns(&mut lines, &format!("{indent}    "), "and_c89_t", body, &layout);
            lines.push(format!("{indent}    {stripped}"));
            lines.push(format!("{indent}}}"));
            return lines;
        }
        ctx.temp += 1;
        let temp = format!("and_c89_t{}", ctx.temp);
        let replaced = replace_cl_with_temp(stmt, start, close + 1, Some(&temp));
        let mut lines = vec![format!("{indent}{ty} {temp};")];
        emit_positional_assigns(&mut lines, indent, &temp, body, &layout);
        lines.push(replaced);
        return lines;
    }
    vec![stmt.to_string()]
}

fn find_cl_brace(smask: &str, start: usize) -> Option<usize> {
    let after = &smask[start..];
    let close_paren = after.find(')')?;
    let rest = &after[close_paren + 1..];
    let brace = rest.find('{')?;
    Some(start + close_paren + 1 + brace)
}

/// The positional initializer body for a CL: reorder designators to match the
/// layout, or keep positional values as-is.
fn cl_init_body(body: &str, ty: &str, ctx: &Ctx) -> String {
    let fields_parts = scan::split_top(body);
    if let Some(fields) = parse_designators(&fields_parts) {
        if let Some(lay) = ctx.layout(ty) {
            return positional_from_designators(&fields, lay);
        }
    }
    body.to_string()
}

fn positional_from_designators(fields: &Designators, layout: &[scan::Field]) -> String {
    let mut vals = vec!["0"; layout.len()];
    for (path, v) in fields {
        if let Some(idx) = layout.iter().position(|f| f.name == *path) {
            vals[idx] = v;
        }
    }
    vals.join(", ")
}

/// Split a prefix into its indentation and optional `label: ` prefix.
fn split_label(prefix: &str) -> (&str, Option<String>) {
    let indent = scan::line_indent(prefix);
    let rest = prefix[indent.len()..].trim_start();
    if let Some(colon) = rest.find(':') {
        let name = rest[..colon].trim();
        if is_plain_ident(name) && rest[colon + 1..].trim_start().starts_with(|c: char| !c.is_alphabetic()) {
            return (indent, Some(format!("{name}: ")));
        }
    }
    (indent, None)
}

fn strip_leading_label(s: &str) -> String {
    let trimmed = s.trim_start();
    if let Some(colon) = trimmed.find(':') {
        let name = trimmed[..colon].trim();
        if is_plain_ident(name) {
            return trimmed[colon + 1..].trim_start().to_string();
        }
    }
    s.to_string()
}

/// Replace the CL span `[start, end)` in `stmt` with `temp` (or nothing when
/// `temp` is None, which keeps the surrounding grouping parens).
fn replace_cl_with_temp(stmt: &str, start: usize, end: usize, temp: Option<&str>) -> String {
    let mut out = String::with_capacity(stmt.len());
    out.push_str(&stmt[..start]);
    if let Some(t) = temp {
        out.push_str(t);
    }
    out.push_str(&stmt[end..]);
    out
}

/// Rewrite `for (TYPE i = E; C; I)` into a wrapper block so the initializer
/// declaration is scoped to the block (C89 has no for-init declaration).
fn rewrite_for_init(stmt: &str, types: &HashSet<String>) -> Option<Vec<String>> {
    let indent = scan::line_indent(stmt);
    let rest = stmt[indent.len()..].trim_start();
    let after_for = rest.strip_prefix("for")?.trim_start();
    let after_paren = after_for.strip_prefix('(')?;
    let semi = after_paren.find(';')?;
    let decl_part = after_paren[..semi].trim();
    let (ty, name, init) = split_for_init(decl_part)?;
    let ty_first = scan::first_ident(ty)?;
    if !types.contains(ty_first) {
        return None;
    }
    let after_init = &after_paren[semi..];
    let inner = format!("{indent}    ");
    Some(vec![
        format!("{indent}{{"),
        format!("{inner}{ty} {name} = {init};"),
        format!("{inner}for ({after_init}"),
        WRAPPER_OPEN.to_string(),
    ])
}

/// Split `TYPE name = init` into its parts.
fn split_for_init(s: &str) -> Option<(&str, &str, &str)> {
    let eq = s.find('=')?;
    let lhs = s[..eq].trim_end();
    let init = s[eq + 1..].trim();
    let name = scan::trailing_ident(lhs)?;
    let ty = lhs[..lhs.len() - name.len()].trim();
    if ty.is_empty() {
        return None;
    }
    Some((ty, name, init))
}
