//! Reachable modules and their qualified import edges ([mod.file], [mod.import]).

use super::{DependencyGraph, LoadError, PackageSources};
use crate::ast::{File, ImportDecl};
use crate::cfg::Config;
use crate::diag::{self, Diagnostic, Diagnostics, Format};
use crate::source::{ModuleId, PackageId, SourceFile, SourceId, SourceMap};
use crate::{lexer, parser};
use std::collections::{btree_map::Entry, BTreeMap, VecDeque};
use std::path::Path;

/// The sources, per-file ASTs and import edges reachable from one entry.
/// This stage finds module files, not the declarations named by imports.
pub struct ModuleGraph {
    entry: ModuleId,
    pub(crate) sources: SourceMap,
    modules: BTreeMap<ModuleId, Module>,
    diagnostics: Diagnostics,
    /// The configuration the files were loaded for; items it excludes are
    /// already removed ([ct.cfg]).
    config: Config,
}

pub struct Module {
    pub source: SourceId,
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
    pub target: ModuleId,
}

impl ModuleGraph {
    /// Load the entry and follow `self` imports, without a manifest.
    pub fn load(sources: PackageSources, entry: &str, config: Config) -> Result<Self, LoadError> {
        Loader::new(sources, None, config).load(entry)
    }

    /// Load the entry and follow imports breadth-first, in source
    /// order. Only aliases from the importing package's own manifest are in
    /// scope. An unreadable entry returns a `LoadError`; other failures are
    /// attached to the source graph.
    pub fn load_with_dependencies(
        dependencies: &DependencyGraph,
        entry: &str,
        config: Config,
    ) -> Result<Self, LoadError> {
        let sources = PackageSources::new(dependencies.root())?;
        Loader::new(sources, Some(PackageScope::new(dependencies)), config).load(entry)
    }

    pub fn config(&self) -> Config {
        self.config
    }

    pub fn entry(&self) -> &ModuleId {
        &self.entry
    }

    pub fn get(&self, id: &ModuleId) -> Option<(&SourceFile, &Module)> {
        self.modules.get(id).map(|module| (self.sources.get(module.source), module))
    }

    /// Iterate in package then dotted-name order, not discovery order.
    pub fn iter(&self) -> impl Iterator<Item = (&ModuleId, &SourceFile, &Module)> {
        self.modules.iter().map(|(id, module)| (id, self.sources.get(module.source), module))
    }

    pub fn has_errors(&self) -> bool {
        self.diagnostics.has_errors()
    }

    /// Diagnostics paired with the source their spans refer to, in worklist order.
    pub fn diagnostics(&self) -> impl Iterator<Item = (&SourceFile, &Diagnostic)> {
        self.diagnostics.items.iter().map(|d| (self.sources.get(d.span.source), d))
    }

    pub fn render_diagnostics(&self, format: Format) -> String {
        self.diagnostics().map(|(source, d)| diag::render(d, source, format)).collect()
    }
}

/// Number canonical roots deterministically, independent of aliases and
/// module discovery. Reverse postorder starts with the root package.
struct PackageScope<'a> {
    graph: &'a DependencyGraph,
    roots: Vec<&'a Path>,
    ids: BTreeMap<&'a Path, PackageId>,
}

impl<'a> PackageScope<'a> {
    fn new(graph: &'a DependencyGraph) -> Self {
        let roots: Vec<_> = graph.dependency_order().iter().rev().map(|p| p.as_path()).collect();
        let ids: BTreeMap<_, _> =
            roots.iter().enumerate().map(|(i, &path)| (path, PackageId::User(i))).collect();
        debug_assert_eq!(ids[graph.root()], PackageId::ROOT);
        Self { graph, roots, ids }
    }

    fn root(&self, package: PackageId) -> &'a Path {
        let PackageId::User(i) = package else { unreachable!("only user packages have manifests here") };
        self.roots[i]
    }

    fn dependency(&self, from: PackageId, alias: &str) -> Option<PackageId> {
        let node = self.graph.get(self.root(from)).expect("loaded manifest");
        node.dependencies.get(alias).map(|path| self.ids[path.as_path()])
    }
}

struct Loader<'a> {
    scope: Option<PackageScope<'a>>,
    root_sources: PackageSources,
    scheduled: BTreeMap<ModuleId, SourceId>,
    pending: VecDeque<ModuleId>,
    config: Config,
}

impl<'a> Loader<'a> {
    fn new(sources: PackageSources, scope: Option<PackageScope<'a>>, config: Config) -> Self {
        Self { scope, root_sources: sources, scheduled: BTreeMap::new(), pending: VecDeque::new(), config }
    }

    fn load(mut self, entry: &str) -> Result<ModuleGraph, LoadError> {
        let entry = ModuleId { package: PackageId::ROOT, name: entry.into() };
        let mut graph = ModuleGraph {
            entry: entry.clone(),
            sources: SourceMap::default(),
            modules: BTreeMap::new(),
            diagnostics: Diagnostics::default(),
            config: self.config,
        };
        self.schedule(entry, &mut graph.sources)?;
        while let Some(id) = self.pending.pop_front() {
            let source = self.scheduled[&id];
            let (mut file, diags) = parse_source(graph.sources.get(source), source);
            if let Some(file) = &mut file {
                // `andlang test` tests the root package. Everything else
                // is compiled as `build` compiles it, the bundled standard
                // modules included: without its `@test` functions and its
                // `cfg(test)` items ([items.test]).
                let mut config = self.config;
                config.test = config.test && id.package == PackageId::ROOT;
                config.configure(file);
            }
            let syntax_ok = !diags.has_errors();
            graph.diagnostics.extend(diags);
            let imports = match &file {
                Some(file) if syntax_ok => self.load_imports(id.package, file, &mut graph),
                _ => Vec::new(),
            };
            graph.modules.insert(id, Module { source, file, imports });
        }
        Ok(graph)
    }

    fn schedule(&mut self, id: ModuleId, sources: &mut SourceMap) -> Result<(), LoadError> {
        let Entry::Vacant(slot) = self.scheduled.entry(id.clone()) else { return Ok(()) };
        let source = if id.package == PackageId::ROOT {
            self.root_sources.take(&id.name)?
        } else if id.package == PackageId::Std {
            let text = super::bundled::source(&id.name)
                .ok_or_else(|| LoadError::InvalidModulePath(format!("std.{}", id.name)))?;
            SourceFile::new(format!("std/{}.and", id.name.replace('.', "/")), text.into())
        } else {
            let root = self.scope.as_ref().expect("dependency import").root(id.package);
            let mut source = super::read_source(root, &id.name)?;
            let PackageId::User(number) = id.package else {
                unreachable!("a path dependency is a user package")
            };
            let name = &self.scope.as_ref().unwrap().graph.get(root).unwrap().manifest.package.name;
            let label: String =
                name.chars().map(|c| if c.is_ascii_alphanumeric() || c == '_' { c } else { '_' }).collect();
            source.runtime_path = Some(format!("deps/{number}/{label}/{}", source.display_path));
            source.display_path = root.join(&source.display_path).to_string_lossy().into_owned();
            source
        };
        slot.insert(sources.add(source));
        self.pending.push_back(id);
        Ok(())
    }

    fn load_imports(&mut self, from: PackageId, file: &File, graph: &mut ModuleGraph) -> Vec<ModuleImport> {
        let mut imports = Vec::new();
        for (declaration, decl) in file.imports.iter().enumerate() {
            match self.load_import(from, decl, &mut graph.sources) {
                Ok(target) => imports.push(ModuleImport { declaration, target }),
                Err(diagnostic) => graph.diagnostics.push(*diagnostic),
            }
        }
        imports
    }

    fn load_import(
        &mut self,
        from: PackageId,
        decl: &ImportDecl,
        sources: &mut SourceMap,
    ) -> Result<ModuleId, Box<Diagnostic>> {
        let (root, segments) = decl.path.split_first().expect("parsed imports have a root");
        let span = root.span.to(decl.path.last().unwrap().span);
        let package = if decl.same_package {
            if segments.is_empty() {
                return Err(Diagnostic::error(
                    "E0203",
                    span,
                    "expected a module name after `self` in an import",
                )
                .into());
            }
            from
        } else if root.name == "std" {
            PackageId::Std
        } else if let Some(scope) = self.scope.as_ref().filter(|_| from != PackageId::Std) {
            scope.dependency(from, &root.name).ok_or_else(|| {
                Diagnostic::error(
                    "E0305",
                    root.span,
                    format!("no direct dependency alias `{}` in this package", root.name),
                )
            })?
        } else {
            return Err(Diagnostic::error(
                "E0200",
                span,
                "external package imports require a dependency graph",
            )
            .into());
        };
        let name = if segments.is_empty() {
            "lib".to_owned()
        } else {
            segments.iter().map(|segment| segment.name.as_str()).collect::<Vec<_>>().join(".")
        };
        if package == PackageId::Std && super::bundled::source(&name).is_none() {
            return Err(Diagnostic::error(
                "E0200",
                span,
                format!("standard module `std.{name}` is not yet bundled"),
            )
            .into());
        }
        let target = ModuleId { package, name };
        self.schedule(target.clone(), sources).map_err(|error| {
            let code = match error {
                LoadError::InvalidModulePath(_) => "E0203",
                LoadError::Standalone => "E0200",
                LoadError::NotUtf8 { .. } => "E0101",
                _ => "E0003",
            };
            Diagnostic::error(code, span, format!("cannot import module `{}`: {error}", target.name))
        })?;
        Ok(target)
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
