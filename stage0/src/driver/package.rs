//! Compilation of an explicitly loaded package graph.

use super::*;
use crate::package::ModuleGraph;

pub struct CompiledPackage {
    /// Available after successful checking (including ownership analysis).
    pub program: Option<ir::Program>,
    pub c_source: Option<String>,
    pub diags: Diagnostics,
    pub sources: SourceMap,
}

impl CompiledPackage {
    pub fn render_diagnostics(&self, format: Format) -> String {
        render_diagnostics(&self.diags, &self.sources, format)
    }
}

/// Check an executable package graph, optionally emitting one C translation
/// unit. The caller selects the entry and package name; no manifest or
/// dependency packages are read. Syntax-only mode reports graph diagnostics
/// without binding imports or checking bodies.
pub fn compile_package(
    graph: &ModuleGraph,
    package: &str,
    mode: CompileMode,
    timings: &mut Timings,
) -> CompiledPackage {
    let mut loaded: Vec<_> = graph.iter().collect();
    loaded.sort_by_key(|(_, _, module)| module.source);
    let mut sources = SourceMap::default();
    for (_, source, module) in loaded {
        let id = sources.add(source.clone());
        assert_eq!(id, module.source);
    }
    let mut diags = Diagnostics { items: graph.diagnostics().map(|(_, d)| d.clone()).collect() };
    let (program, c_source) = if mode != CompileMode::SyntaxOnly && !diags.has_errors() {
        let (program, checked) = check_graph(graph, package, &mut sources, timings);
        diags.extend(checked);
        let c_source = emit_if_requested(program.as_ref(), &sources, mode, timings);
        (program, c_source)
    } else {
        (None, None)
    };
    CompiledPackage { program, c_source, diags, sources }
}

fn check_graph(
    graph: &ModuleGraph,
    package: &str,
    sources: &mut SourceMap,
    timings: &mut Timings,
) -> (Option<ir::Program>, Diagnostics) {
    let bindings = timings.measure("resolve", || graph.bind_imports().expect("valid graph"));
    let mut diags = Diagnostics {
        items: bindings.diagnostics().values().flat_map(|ds| ds.items.iter().cloned()).collect(),
    };
    if diags.has_errors() {
        return (None, diags);
    }
    let mut modules: Vec<_> = graph
        .iter()
        .map(|(name, _, module)| check::ModuleInput {
            name,
            source: module.source,
            file: module.file.as_ref().expect("valid graph"),
            bindings: bindings.module(name),
        })
        .collect();
    // Entry first, then dotted-name order, regardless of import discovery order.
    modules.sort_by_key(|m| m.name != graph.entry());
    let file_name = sources.get(modules[0].source).display_path.clone();
    let (program, checked) = check_modules(&modules, sources, package, &file_name, timings);
    diags.extend(checked);
    (program, diags)
}
