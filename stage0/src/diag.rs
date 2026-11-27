//! Diagnostics: error codes from docs/spec/errors.md, source locations, and
//! two output formats (human, and a one-line `short` format used by tests).

use crate::source::{SourceFile, Span};
use std::fmt::Write as _;

#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum Severity {
    Error,
    Warning,
}

#[derive(Clone, Debug)]
pub struct Diagnostic {
    pub severity: Severity,
    pub code: &'static str,
    pub message: String,
    pub span: Span,
    pub help: Option<String>,
}

impl Diagnostic {
    pub fn error(code: &'static str, span: Span, message: impl Into<String>) -> Self {
        Diagnostic { severity: Severity::Error, code, message: message.into(), span, help: None }
    }

    pub fn warning(code: &'static str, span: Span, message: impl Into<String>) -> Self {
        Diagnostic { severity: Severity::Warning, code, message: message.into(), span, help: None }
    }

    pub fn with_help(mut self, help: impl Into<String>) -> Self {
        self.help = Some(help.into());
        self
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
}

pub fn render(d: &Diagnostic, file: &SourceFile, format: Format) -> String {
    let (line, col) = file.line_col(d.span.start);
    let sev = match d.severity {
        Severity::Error => "error",
        Severity::Warning => "warning",
    };
    let mut out = String::new();
    match format {
        Format::Short => {
            let _ =
                writeln!(out, "{}:{}:{}: {}[{}]: {}", file.display_path, line, col, sev, d.code, d.message);
        }
        Format::Human => {
            let gutter = line.to_string();
            let pad = " ".repeat(gutter.len());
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
            if let Some(help) = &d.help {
                let _ = writeln!(out, "{} = help: {}", pad, help);
            }
            out.push('\n');
        }
    }
    out
}
