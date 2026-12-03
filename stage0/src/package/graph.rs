//! Reachable same-package modules ([mod.file], [mod.import], [mod.cycles]).

use super::{LoadError, PackageSources};
use crate::ast::{File, ImportDecl};
use crate::diag::{self, Diagnostic, Diagnostics, Format, Severity};
use crate::source::{SourceFile, SourceId};
use crate::{lexer, parser};
use std::collections::{BTreeMap, BTreeSet, VecDeque};

/// The sources, per-file ASTs and import edges reachable from one entry.
/// This stage finds module files, not the declarations named by imports.
pub struct ModuleGraph {
    entry: String,
    sources: PackageSources,
    modules: BTreeMap<String, Module>,
    diagnostics: Vec<(String, Diagnostic)>,
}

pub struct Module {
    pub(crate) source: SourceId,
    /// The original file AST (possibly recovered after a parse error), or
    /// `None` if lexing failed. Spans are byte offsets into this module's source.
    pub file: Option<File>,
    /// Imports with a readable target, in declaration order. Files with
    /// lexing or parsing errors do not contribute outgoing edges.
    pub imports: Vec<ModuleImport>,
}

pub struct ModuleImport {
    /// Index in the importing module's `File.imports`.
    pub declaration: usize,
    /// Package-local dotted name of the target module.
    pub target: String,
}

impl ModuleGraph {
    /// Load the requested entry (e.g. `main` or `lib`) and follow its selective
    /// `self` imports breadth-first, in source order. An unreadable entry has
    /// no import site, so it returns a `LoadError`. Other failures are reported
    /// as source diagnostics on the partial graph.
    pub fn load(mut sources: PackageSources, entry: &str) -> Result<Self, LoadError> {
        sources.load(entry)?;
        let mut graph =
            Self { entry: entry.into(), sources, modules: BTreeMap::new(), diagnostics: Vec::new() };
        let mut pending = VecDeque::from([entry.to_owned()]);
        let mut scheduled = BTreeSet::from([entry.to_owned()]);
        while let Some(name) = pending.pop_front() {
            let module = graph.parse_module(&name);
            for edge in &module.imports {
                if scheduled.insert(edge.target.clone()) {
                    pending.push_back(edge.target.clone());
                }
            }
            graph.modules.insert(name, module);
        }
        Ok(graph)
    }

    pub fn entry(&self) -> &str {
        &self.entry
    }

    pub fn get(&self, name: &str) -> Option<(&SourceFile, &Module)> {
        self.modules.get(name).map(|module| (self.source(name), module))
    }

    /// Iterate in dotted-name order, not discovery or filesystem order.
    pub fn iter(&self) -> impl Iterator<Item = (&str, &SourceFile, &Module)> {
        self.modules.iter().map(|(name, module)| (name.as_str(), self.source(name), module))
    }

    pub fn has_errors(&self) -> bool {
        self.diagnostics.iter().any(|(_, d)| d.severity == Severity::Error)
    }

    /// Diagnostics paired with the source their spans refer to, in worklist order.
    pub fn diagnostics(&self) -> impl Iterator<Item = (&SourceFile, &Diagnostic)> {
        self.diagnostics.iter().map(|(name, d)| (self.source(name), d))
    }

    pub fn render_diagnostics(&self, format: Format) -> String {
        self.diagnostics().map(|(source, d)| diag::render(d, source, format)).collect()
    }

    fn source(&self, name: &str) -> &SourceFile {
        self.sources.get(name).expect("graph modules and diagnostics have loaded sources")
    }

    fn parse_module(&mut self, name: &str) -> Module {
        let source = SourceId(self.modules.len());
        let (file, diags) = parse_source(self.source(name), source);
        let syntax_ok = !diags.has_errors();
        self.diagnostics.extend(diags.items.into_iter().map(|d| (name.to_owned(), d)));
        let mut imports = Vec::new();
        if let Some(file) = file.as_ref().filter(|_| syntax_ok) {
            for (declaration, decl) in file.imports.iter().enumerate() {
                if let Some(target) = self.load_import(name, decl) {
                    imports.push(ModuleImport { declaration, target });
                }
            }
        }
        Module { source, file, imports }
    }

    fn load_import(&mut self, from: &str, decl: &ImportDecl) -> Option<String> {
        let (root, segments) = decl.path.split_first().expect("parsed imports have a root");
        let span = root.span.to(decl.path.last().unwrap().span);
        let diagnostic = if !decl.same_package {
            let message =
                format!("external package imports are not yet supported by stage0 (`{}`)", root.name);
            Diagnostic::error("E0200", span, message)
        } else if segments.is_empty() {
            Diagnostic::error("E0203", span, "expected a module name after `self` in an import")
        } else {
            let target = segments.iter().map(|segment| segment.name.as_str()).collect::<Vec<_>>().join(".");
            let error = match self.sources.load(&target) {
                Ok(_) => return Some(target),
                Err(error) => error,
            };
            let code = match error {
                LoadError::InvalidModulePath(_) => "E0203",
                LoadError::NotUtf8 { .. } => "E0101",
                _ => "E0003",
            };
            Diagnostic::error(code, span, format!("cannot import module `{target}`: {error}"))
        };
        self.diagnostics.push((from.to_owned(), diagnostic));
        None
    }
}

fn parse_source(source: &SourceFile, id: SourceId) -> (Option<File>, Diagnostics) {
    // Ignore a leading BOM without stripping it from the retained source.
    let start = if source.text.starts_with('\u{feff}') { '\u{feff}'.len_utf8() } else { 0 };
    let (mut tokens, mut diags) = lexer::lex_from(&source.text, start);
    for d in &mut diags.items {
        d.span.source = id;
    }
    lexer::rebase(&mut tokens, id, 0);
    if diags.has_errors() {
        return (None, diags);
    }
    let (file, parse_diags) = parser::parse(tokens);
    diags.extend(parse_diags);
    (Some(file), diags)
}
