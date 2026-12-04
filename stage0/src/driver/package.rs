//! Compilation of an explicitly loaded package graph.

use super::*;
use crate::package::ModuleGraph;

pub struct CompiledPackage {
    /// Available after successful checking (including ownership analysis,
    /// except in `CompileMode::Ir`).
    pub program: Option<ir::Program>,
    pub output: Option<String>,
    pub diags: Diagnostics,
    pub sources: SourceMap,
}

impl CompiledPackage {
    /// Libraries to link the executable with ([ffi.extern]).
    pub fn link_libraries(&self) -> &[String] {
        self.program.as_ref().map_or(&[], |p| &p.link_libraries)
    }
}

impl CompiledPackage {
    pub fn render_diagnostics(&self, format: Format) -> String {
        render_diagnostics(&self.diags, &self.sources, format)
    }
}

/// Check an executable package graph, optionally emitting one C translation
/// unit. The graph includes any reachable dependency modules; this phase
/// performs no module or manifest I/O. Syntax-only mode reports graph diagnostics
/// without binding imports or checking bodies.
pub fn compile_package(
    graph: &ModuleGraph,
    package: &str,
    mode: CompileMode,
    timings: &mut Timings,
) -> CompiledPackage {
    compile_graph(graph, package, None, mode, timings)
}

/// Like [`compile_package`], for a standalone file loaded as a graph so it
/// can import standard library modules. Panic locations name the entry by
/// `file_name`, as for any standalone file.
pub fn compile_graph(
    graph: &ModuleGraph,
    package: &str,
    file_name: Option<&str>,
    mode: CompileMode,
    timings: &mut Timings,
) -> CompiledPackage {
    let mut sources = graph.sources.clone();
    let mut diags = Diagnostics { items: graph.diagnostics().map(|(_, d)| d.clone()).collect() };
    let (program, output) = if mode != CompileMode::SyntaxOnly && !diags.has_errors() {
        let (program, checked) = check_graph(graph, package, file_name, &mut sources, mode, timings);
        diags.extend(checked);
        let output = output(program.as_ref(), &sources, mode, timings);
        (program, output)
    } else {
        (None, None)
    };
    CompiledPackage { program, output, diags, sources }
}

fn check_graph(
    graph: &ModuleGraph,
    package: &str,
    file_name: Option<&str>,
    sources: &mut SourceMap,
    mode: CompileMode,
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
        .map(|(id, _, module)| check::ModuleInput {
            id,
            source: module.source,
            file: module.file.as_ref().expect("valid graph"),
            bindings: bindings.module(id),
        })
        .collect();
    // Entry first, then qualified module order, regardless of import discovery order.
    modules.sort_by_key(|m| m.id != graph.entry());
    let file_name =
        file_name.map_or_else(|| sources.get(modules[0].source).display_path.clone(), str::to_owned);
    let (program, checked) =
        check_modules(&modules, sources, package, &file_name, graph.config(), mode, timings);
    diags.extend(checked);
    (program, diags)
}
