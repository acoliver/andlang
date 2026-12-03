//! Diagnostics: error codes from docs/spec/errors.md, source locations, and
//! human, short and versioned JSON output.

use crate::source::{SourceFile, Span};
use std::fmt::Write as _;

#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum Severity {
    Error,
    Warning,
}

#[derive(Clone, Copy, Debug)]
pub enum BorrowOperation {
    Move,
    Assign,
    MutableArgument,
    /// A read (shared use) of a place with a live exclusive borrow (E0602).
    Read,
}

#[derive(Clone, Debug)]
pub struct BorrowConflict {
    pub operation: BorrowOperation,
    pub owner: String,
    pub live_borrow: String,
    pub binding: Option<String>,
    pub owner_decl: Span,
    pub binding_decl: Option<Span>,
    pub creation: Option<Span>,
    pub later_use: Option<Span>,
}

/// A secondary span: another place that explains the diagnostic.
#[derive(Clone, Debug)]
pub struct Related {
    pub span: Span,
    pub message: String,
}

/// A suggested edit: replace `span` with `replacement`. Machine-applicable
/// fixes are guaranteed to compile and keep the meaning ([tooling]).
#[derive(Clone, Debug)]
pub struct Fix {
    pub span: Span,
    pub replacement: String,
    pub machine_applicable: bool,
}

#[derive(Clone, Debug)]
pub struct Diagnostic {
    pub severity: Severity,
    pub code: &'static str,
    pub message: String,
    pub span: Span,
    pub help: Option<String>,
    pub borrow: Option<BorrowConflict>,
    pub related: Vec<Related>,
    pub fixes: Vec<Fix>,
}

impl Diagnostic {
    pub fn error(code: &'static str, span: Span, message: impl Into<String>) -> Self {
        Diagnostic {
            severity: Severity::Error,
            code,
            message: message.into(),
            span,
            help: None,
            borrow: None,
            related: Vec::new(),
            fixes: Vec::new(),
        }
    }

    pub fn warning(code: &'static str, span: Span, message: impl Into<String>) -> Self {
        Diagnostic {
            severity: Severity::Warning,
            code,
            message: message.into(),
            span,
            help: None,
            borrow: None,
            related: Vec::new(),
            fixes: Vec::new(),
        }
    }

    pub fn with_help(mut self, help: impl Into<String>) -> Self {
        self.help = Some(help.into());
        self
    }

    /// Adds a secondary span.
    pub fn with_related(mut self, span: Span, message: impl Into<String>) -> Self {
        self.related.push(Related { span, message: message.into() });
        self
    }

    /// Adds a suggested replacement of `span`.
    pub fn with_fix(mut self, span: Span, replacement: impl Into<String>, machine_applicable: bool) -> Self {
        self.fixes.push(Fix { span, replacement: replacement.into(), machine_applicable });
        self
    }

    /// Attaches a borrow conflict; where the borrow was created and is used
    /// later become secondary spans.
    pub fn with_borrow(mut self, borrow: BorrowConflict) -> Self {
        if let Some(span) = borrow.creation {
            self = self.with_related(span, format!("`{}` is borrowed here", borrow.owner));
        }
        if let Some(span) = borrow.later_use {
            self = self.with_related(span, "the borrow is used later here");
        }
        self.borrow = Some(borrow);
        self
    }

    /// Applies `remap` to every span after the primary one.
    pub fn remap_secondary(&mut self, remap: impl Fn(Span) -> Span) {
        if let Some(b) = &mut self.borrow {
            b.owner_decl = remap(b.owner_decl);
            b.binding_decl = b.binding_decl.map(&remap);
            b.creation = b.creation.map(&remap);
            b.later_use = b.later_use.map(&remap);
        }
        for r in &mut self.related {
            r.span = remap(r.span);
        }
        for f in &mut self.fixes {
            f.span = remap(f.span);
        }
    }
}

#[derive(Default, Debug)]
pub struct Diagnostics {
    pub items: Vec<Diagnostic>,
}

impl Diagnostics {
    pub fn push(&mut self, d: Diagnostic) {
        self.items.push(d);
    }

    pub fn has_errors(&self) -> bool {
        self.items.iter().any(|d| d.severity == Severity::Error)
    }

    pub fn error_count(&self) -> usize {
        self.items.iter().filter(|d| d.severity == Severity::Error).count()
    }

    pub fn extend(&mut self, other: Diagnostics) {
        self.items.extend(other.items);
    }
}

#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum Format {
    Human,
    /// `path:line:col: error[E0305]: message`, one per line.
    Short,
    /// One versioned JSON object per line.
    Json,
}

pub fn render(d: &Diagnostic, file: &SourceFile, format: Format) -> String {
    render_with_locations(d, file, format, |span| location_in(file, span))
}

pub(crate) struct Location<'a> {
    pub path: &'a str,
    pub span: Span,
    pub line: u32,
    pub column: u32,
}

pub(crate) fn location_in(file: &SourceFile, span: Span) -> Option<Location<'_>> {
    if span.start >= span.end || span.end > file.text.len() {
        return None;
    }
    let (line, column) = file.line_col(span.start);
    Some(Location { path: &file.display_path, span, line, column })
}

pub(crate) fn render_with_locations<'a>(
    d: &Diagnostic,
    file: &SourceFile,
    format: Format,
    locate: impl Fn(Span) -> Option<Location<'a>>,
) -> String {
    let (line, col) = file.line_col(d.span.start);
    let sev = match d.severity {
        Severity::Error => "error",
        Severity::Warning => "warning",
    };
    match format {
        Format::Json => {
            let tail = json_tail(d, &locate);
            render_json(
                sev,
                d.code,
                &d.message,
                d.help.as_deref(),
                &file.display_path,
                Some((d.span, line, col)),
                &tail,
            )
        }
        Format::Short => {
            format!("{}:{}:{}: {}[{}]: {}\n", file.display_path, line, col, sev, d.code, d.message)
        }
        Format::Human => render_human(d, file, sev, &locate),
    }
}

fn render_human<'a>(
    d: &Diagnostic,
    file: &SourceFile,
    sev: &str,
    locate: &impl Fn(Span) -> Option<Location<'a>>,
) -> String {
    let (line, col) = file.line_col(d.span.start);
    let gutter = line.to_string();
    let pad = " ".repeat(gutter.len());
    let mut out = String::new();
    let _ = writeln!(out, "{}[{}]: {}", sev, d.code, d.message);
    let _ = writeln!(out, "{}--> {}:{}:{}", pad, file.display_path, line, col);
    if let Some(text) = file.line_text(line) {
        let _ = writeln!(out, "{} |", pad);
        let _ = writeln!(out, "{} | {}", gutter, text);
        let width = d.span.end.saturating_sub(d.span.start).max(1);
        let width = width.min(text.len().saturating_sub(col as usize - 1).max(1));
        let caret_pad: String =
            text.chars().take(col as usize - 1).map(|c| if c == '\t' { '\t' } else { ' ' }).collect();
        let _ = writeln!(out, "{} | {}{}", pad, caret_pad, "^".repeat(width));
    }
    for r in &d.related {
        if let Some(l) = locate(r.span) {
            let _ = writeln!(out, "{} = note: {}:{}:{}: {}", pad, l.path, l.line, l.column, r.message);
        }
    }
    if let Some(help) = &d.help {
        let _ = writeln!(out, "{} = help: {}", pad, help);
    }
    for f in &d.fixes {
        let original = file.text.get(f.span.start..f.span.end).filter(|_| f.span.source == d.span.source);
        match original {
            Some(o) => {
                let _ = writeln!(out, "{} = fix: replace `{}` with `{}`", pad, o, f.replacement);
            }
            None => {
                let _ = writeln!(out, "{} = fix: write `{}`", pad, f.replacement);
            }
        }
    }
    out.push('\n');
    out
}

/// The optional JSON members after `help`: `borrow`, `related`, `fixes`.
fn json_tail<'a>(d: &Diagnostic, locate: &impl Fn(Span) -> Option<Location<'a>>) -> String {
    let mut out = String::new();
    if let Some(b) = &d.borrow {
        let locations = [
            locate(b.owner_decl),
            b.binding_decl.and_then(locate),
            b.creation.and_then(locate),
            b.later_use.and_then(locate),
        ];
        json_borrow(&mut out, b, locations);
    }
    let related: Vec<(&Related, Location<'_>)> =
        d.related.iter().filter_map(|r| locate(r.span).map(|l| (r, l))).collect();
    if !related.is_empty() {
        out.push_str(r#","related":["#);
        for (i, (r, l)) in related.iter().enumerate() {
            out.push_str(if i == 0 { "{" } else { ",{" });
            json_location(&mut out, l);
            out.push_str(r#","message":"#);
            json_string(&mut out, &r.message);
            out.push('}');
        }
        out.push(']');
    }
    let fixes: Vec<(&Fix, Location<'_>)> =
        d.fixes.iter().filter_map(|f| locate_fix(f, locate).map(|l| (f, l))).collect();
    if !fixes.is_empty() {
        out.push_str(r#","fixes":["#);
        for (i, (f, l)) in fixes.iter().enumerate() {
            out.push_str(if i == 0 { "{" } else { ",{" });
            json_location(&mut out, l);
            out.push_str(r#","replacement":"#);
            json_string(&mut out, &f.replacement);
            let applicability = if f.machine_applicable { "machine-applicable" } else { "maybe-incorrect" };
            let _ = write!(out, r#","applicability":"{applicability}"}}"#);
        }
        out.push(']');
    }
    out
}

/// A fix may insert text (an empty span), which `locate` does not accept.
fn locate_fix<'a>(f: &Fix, locate: &impl Fn(Span) -> Option<Location<'a>>) -> Option<Location<'a>> {
    if f.span.start < f.span.end {
        return locate(f.span);
    }
    let wider = Span { end: f.span.start + 1, ..f.span };
    locate(wider).map(|l| Location { span: f.span, ..l })
}

fn json_location(out: &mut String, l: &Location<'_>) {
    out.push_str(r#""path":"#);
    json_string(out, l.path);
    let _ = write!(
        out,
        r#","start":{},"end":{},"line":{},"column":{}"#,
        l.span.start, l.span.end, l.line, l.column
    );
}

/// `text` with the machine-applicable `fixes` applied, and how many were
/// applied. A fix that overlaps an earlier one is skipped.
pub fn apply_fixes(text: &str, fixes: &[Fix]) -> (String, usize) {
    let mut chosen: Vec<&Fix> =
        fixes.iter().filter(|f| f.machine_applicable && f.span.end <= text.len()).collect();
    chosen.sort_by_key(|f| (f.span.start, f.span.end));
    let mut out = String::with_capacity(text.len());
    let mut at = 0;
    let mut applied = 0;
    for f in chosen {
        if f.span.start < at {
            continue;
        }
        out.push_str(&text[at..f.span.start]);
        out.push_str(&f.replacement);
        at = f.span.end;
        applied += 1;
    }
    out.push_str(&text[at..]);
    (out, applied)
}

/// Driver failures have a path but no source span.
pub fn render_driver_error(code: &str, message: &str, path: &str, format: Format) -> String {
    match format {
        Format::Json => render_json("error", code, message, None, path, None, ""),
        Format::Human | Format::Short => format!("error[{}]: {}\n", code, message),
    }
}

fn render_json(
    severity: &str,
    code: &str,
    message: &str,
    help: Option<&str>,
    path: &str,
    span: Option<(Span, u32, u32)>,
    tail: &str,
) -> String {
    let mut out = String::from(r#"{"version":1,"severity":"#);
    json_string(&mut out, severity);
    out.push_str(r#","code":"#);
    json_string(&mut out, code);
    out.push_str(r#","message":"#);
    json_string(&mut out, message);
    out.push_str(r#","path":"#);
    json_string(&mut out, path);
    out.push_str(r#","span":"#);
    if let Some((span, line, col)) = span {
        let _ =
            write!(out, r#"{{"start":{},"end":{},"line":{},"column":{}}}"#, span.start, span.end, line, col);
    } else {
        out.push_str("null");
    }
    out.push_str(r#","help":"#);
    if let Some(help) = help {
        json_string(&mut out, help);
    } else {
        out.push_str("null");
    }
    out.push_str(tail);
    out.push_str("}\n");
    out
}

fn json_borrow(out: &mut String, borrow: &BorrowConflict, locations: [Option<Location<'_>>; 4]) {
    let operation = match borrow.operation {
        BorrowOperation::Move => "move",
        BorrowOperation::Assign => "assign",
        BorrowOperation::MutableArgument => "mutable_argument",
        BorrowOperation::Read => "read",
    };
    out.push_str(r#","borrow":{"rule":"own.excl","operation":"#);
    json_string(out, operation);
    out.push_str(r#","owner":"#);
    json_string(out, &borrow.owner);
    out.push_str(r#","live_borrow":"#);
    json_string(out, &borrow.live_borrow);
    out.push_str(r#","binding":"#);
    if let Some(binding) = &borrow.binding {
        json_string(out, binding);
    } else {
        out.push_str("null");
    }
    for (key, location) in ["owner_decl", "binding_decl", "creation", "later_use"].into_iter().zip(locations)
    {
        if let Some(Location { path, span, line, column }) = location {
            let _ = write!(out, r#","{key}":{{"path":"#);
            json_string(out, path);
            let _ = write!(
                out,
                r#","start":{},"end":{},"line":{line},"column":{column}}}"#,
                span.start, span.end
            );
        }
    }
    out.push('}');
}

fn json_string(out: &mut String, text: &str) {
    out.push('"');
    for c in text.chars() {
        match c {
            '"' => out.push_str(r#"\""#),
            '\\' => out.push_str(r"\\"),
            '\n' => out.push_str(r"\n"),
            '\r' => out.push_str(r"\r"),
            '\t' => out.push_str(r"\t"),
            '\0'..='\u{1f}' => {
                let _ = write!(out, "\\u{:04x}", u32::from(c));
            }
            _ => out.push(c),
        }
    }
    out.push('"');
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn json_escapes_strings_and_uses_scalar_columns() {
        let file = SourceFile::new("é\"\\\t.and", "αβ\nλxyz".into());
        let d =
            Diagnostic::error("E1234", Span::new(7, 10), "bad\n\r\x08\x0c").with_help("try \"é\"\0\u{1f}");
        let expected = concat!(
            r#"{"version":1,"severity":"error","code":"E1234","message":"bad\n\r\u0008\u000c","path":"é\"\\\t.and","span":{"start":7,"end":10,"line":2,"column":2},"help":"try \"é\"\u0000\u001f"}"#,
            "\n",
        );
        assert_eq!(render(&d, &file, Format::Json), expected);
    }
}
