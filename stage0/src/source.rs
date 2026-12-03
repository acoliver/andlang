//! Source files and byte spans.

/// Compilation-local package identity. User packages are numbered by canonical
/// directory, not by manifest name or import alias.
#[derive(Clone, Copy, Debug, PartialEq, Eq, PartialOrd, Ord, Hash)]
pub enum PackageId {
    User(usize),
    Std,
}

impl PackageId {
    pub const ROOT: Self = Self::User(0);
}

/// A dotted module name is unique only within its declaring package.
#[derive(Clone, Debug, PartialEq, Eq, PartialOrd, Ord, Hash)]
pub struct ModuleId {
    pub package: PackageId,
    pub name: String,
}

/// Index into a compilation's source table. Zero is the entry source.
#[derive(Clone, Copy, Debug, PartialEq, Eq, PartialOrd, Ord, Hash, Default)]
pub struct SourceId(pub usize);

#[derive(Clone, Copy, Debug, PartialEq, Eq, PartialOrd, Ord, Hash, Default)]
pub struct Span {
    pub source: SourceId,
    pub start: usize,
    pub end: usize,
}

impl Span {
    pub fn new(start: usize, end: usize) -> Self {
        Span { source: SourceId(0), start, end }
    }

    pub(crate) fn rebase(self, source: SourceId, offset: usize) -> Self {
        Span { source, start: self.start + offset, end: self.end + offset }
    }

    pub fn to(self, other: Span) -> Span {
        debug_assert_eq!(self.source, other.source, "cannot join spans from different sources");
        Span { source: self.source, start: self.start.min(other.start), end: self.end.max(other.end) }
    }
}

#[derive(Clone)]
pub struct SourceFile {
    /// Path as shown in diagnostics (as given on the command line).
    pub display_path: String,
    pub text: String,
    /// Relocatable name for generated runtime frames when diagnostics use a physical path.
    pub(crate) runtime_path: Option<String>,
    line_starts: Vec<usize>,
}

impl SourceFile {
    pub fn new(display_path: impl Into<String>, text: String) -> Self {
        let mut line_starts = vec![0];
        for (i, b) in text.bytes().enumerate() {
            if b == b'\n' {
                line_starts.push(i + 1);
            }
        }
        SourceFile { display_path: display_path.into(), text, line_starts, runtime_path: None }
    }

    /// 1-based line and column (column counts Unicode scalar values).
    pub fn line_col(&self, offset: usize) -> (u32, u32) {
        let offset = offset.min(self.text.len());
        let line = match self.line_starts.binary_search(&offset) {
            Ok(i) => i,
            Err(i) => i - 1,
        };
        let start = self.line_starts[line];
        let col = self.text[start..offset].chars().count() + 1;
        (line as u32 + 1, col as u32)
    }

    pub fn line_text(&self, line: u32) -> Option<&str> {
        let i = line.checked_sub(1)? as usize;
        let start = *self.line_starts.get(i)?;
        let end = self.line_starts.get(i + 1).copied().unwrap_or(self.text.len());
        Some(self.text[start..end].trim_end_matches(['\n', '\r']))
    }
}

/// Retains independent source buffers for span lookup after parsing.
#[derive(Clone, Default)]
pub struct SourceMap(Vec<SourceFile>);

impl SourceMap {
    pub fn add(&mut self, file: SourceFile) -> SourceId {
        let id = SourceId(self.0.len());
        self.0.push(file);
        id
    }

    pub fn get(&self, id: SourceId) -> &SourceFile {
        &self.0[id.0]
    }
}
