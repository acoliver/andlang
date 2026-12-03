//! I/O-free binding of selective imports ([mod.import], [mod.resolve]).

use crate::ast::{self, ImportItem, ItemKind, Visibility};
use crate::diag::{Diagnostic, Diagnostics};
use crate::package::ModuleGraph;
use crate::source::ModuleId;
use std::collections::BTreeMap;

/// An original declaration. An import alias changes only the importing name.
#[derive(Clone, Copy, Debug)]
pub struct Definition<'a> {
    pub module: &'a ModuleId,
    pub item: &'a ast::Item,
}

/// The direct declarations and imported names visible in one module.
#[derive(Debug, Default)]
pub struct ModuleBindings<'a> {
    definitions: BTreeMap<String, Definition<'a>>,
    imports: BTreeMap<String, Definition<'a>>,
}

impl<'a> ModuleBindings<'a> {
    /// The module's direct declarations, not including imports.
    pub fn definitions(&self) -> &BTreeMap<String, Definition<'a>> {
        &self.definitions
    }

    /// Successfully bound imports, keyed by their local name or alias.
    pub fn imports(&self) -> &BTreeMap<String, Definition<'a>> {
        &self.imports
    }

    /// Look up a direct declaration or an imported binding.
    pub fn get(&self, name: &str) -> Option<&Definition<'a>> {
        self.definitions.get(name).or_else(|| self.imports.get(name))
    }
}

/// Bindings and diagnostics keyed by the qualified modules of a source graph.
#[derive(Debug, Default)]
pub struct GraphBindings<'a> {
    modules: BTreeMap<&'a ModuleId, ModuleBindings<'a>>,
    diagnostics: BTreeMap<&'a ModuleId, Diagnostics>,
}

impl<'a> GraphBindings<'a> {
    pub fn module(&self, module: &ModuleId) -> Option<&ModuleBindings<'a>> {
        self.modules.get(module)
    }

    pub fn diagnostics(&self) -> &BTreeMap<&'a ModuleId, Diagnostics> {
        &self.diagnostics
    }

    fn bind(&mut self, from: &'a ModuleId, target: &ModuleId, selected: &ImportItem) {
        let definition = self.resolve_selected(from, target, selected);
        let local = selected.alias.as_ref().unwrap_or(&selected.name);
        let bindings = self.modules.get_mut(from).expect("collected importing module");
        let conflict = bindings.get(&local.name).is_some();
        match definition {
            Ok(definition) if !conflict => {
                bindings.imports.insert(local.name.clone(), definition);
            }
            Ok(_) => {}
            Err(error) => self.diagnostics.entry(from).or_default().push(*error),
        }
        if conflict {
            self.diagnostics.entry(from).or_default().push(Diagnostic::error(
                "E0303",
                selected.span,
                format!("the imported name `{}` conflicts with another name in this module", local.name),
            ));
        }
    }

    fn resolve_selected(
        &self,
        from: &ModuleId,
        target: &ModuleId,
        selected: &ImportItem,
    ) -> Result<Definition<'a>, Box<Diagnostic>> {
        let name = &selected.name.name;
        let span = selected.name.span;
        // Only declarations are exported, never names imported by the target.
        let Some(&definition) = self.modules[target].definitions.get(name) else {
            return Err(Diagnostic::error(
                "E0305",
                span,
                format!("no item named `{name}` in module `{}`", target.name),
            )
            .into());
        };
        let denied = match definition.item.vis {
            Visibility::Pub => None,
            Visibility::Pkg if from.package != definition.module.package => {
                Some("not public outside its package")
            }
            Visibility::Private if from != definition.module => Some("private to its declaring module"),
            _ => None,
        };
        if let Some(reason) = denied {
            return Err(Diagnostic::error("E0306", span, format!("item `{name}` is {reason}")).into());
        }
        Ok(definition)
    }
}

impl ModuleGraph {
    /// Bind only on a complete graph. Collect all declarations before following
    /// its edges, so cycles between modules of one package are harmless.
    pub fn bind_imports(&self) -> Option<GraphBindings<'_>> {
        if self.has_errors() {
            return None;
        }
        let mut result = GraphBindings::default();
        for (id, _, module) in self.iter() {
            let file = module.file.as_ref().expect("valid graph");
            result.modules.insert(id, collect_module(id, file));
        }
        for (id, _, module) in self.iter() {
            let file = module.file.as_ref().expect("valid graph");
            for edge in &module.imports {
                for selected in &file.imports[edge.declaration].items {
                    result.bind(id, &edge.target, selected);
                }
            }
        }
        Some(result)
    }
}

fn collect_module<'a>(module: &'a ModuleId, file: &'a ast::File) -> ModuleBindings<'a> {
    let mut bindings = ModuleBindings::default();
    for item in &file.items {
        let Some(name) = declared_name(item) else { continue };
        bindings.definitions.entry(name.name.clone()).or_insert(Definition { module, item });
    }
    bindings
}

pub(crate) fn declared_name(item: &ast::Item) -> Option<&ast::Ident> {
    match &item.kind {
        ItemKind::Fn(decl) => Some(&decl.name),
        ItemKind::Const(decl) => Some(&decl.name),
        ItemKind::Struct(decl) => Some(&decl.name),
        ItemKind::Static(decl) => Some(&decl.name),
        ItemKind::Enum(decl) => Some(&decl.name),
        ItemKind::Trait(decl) => Some(&decl.name),
        ItemKind::Impl(_) => None,
    }
}
