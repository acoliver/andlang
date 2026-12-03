//! I/O-free binding of module and selective imports ([mod.import], [mod.resolve]).

use crate::ast::{self, Ident, ImportDecl, ImportKind, ItemKind, Visibility};
use crate::diag::{Diagnostic, Diagnostics};
use crate::package::ModuleGraph;
use crate::source::{ModuleId, Span};
use std::collections::BTreeMap;

pub(crate) mod exposure;

/// An original declaration. An import alias changes only the importing name.
#[derive(Clone, Copy, Debug)]
pub struct Definition<'a> {
    pub module: &'a ModuleId,
    pub item: &'a ast::Item,
}

/// An imported module namespace or an alias for a declaration.
#[derive(Clone, Copy, Debug)]
pub enum Binding<'a> {
    Module(&'a ModuleId),
    Item(Definition<'a>),
}

/// The direct declarations and imported names visible in one module.
#[derive(Debug, Default)]
pub struct ModuleBindings<'a> {
    definitions: BTreeMap<String, Definition<'a>>,
    imports: BTreeMap<String, Binding<'a>>,
}

impl<'a> ModuleBindings<'a> {
    /// The module's direct declarations, not including imports.
    pub fn definitions(&self) -> &BTreeMap<String, Definition<'a>> {
        &self.definitions
    }

    /// Successfully bound imports, keyed by their local name or alias.
    pub fn imports(&self) -> &BTreeMap<String, Binding<'a>> {
        &self.imports
    }

    /// Look up a direct declaration or an imported binding.
    pub fn get(&self, name: &str) -> Option<Binding<'a>> {
        self.definitions.get(name).copied().map(Binding::Item).or_else(|| self.imports.get(name).copied())
    }

    /// Look up a member from another module's scope. Imported names are never exported.
    pub(crate) fn member(
        &self,
        from: &ModuleId,
        target: &ModuleId,
        member: &Ident,
    ) -> Result<Definition<'a>, Box<Diagnostic>> {
        let Ident { name, span } = member;
        let Some(&definition) = self.definitions.get(name) else {
            return Err(Diagnostic::error(
                "E0305",
                *span,
                format!("no item named `{name}` in module `{}`", target.name),
            )
            .into());
        };
        if let Some(reason) = visibility_denial(definition.item.vis, definition.module, from) {
            return Err(Diagnostic::error("E0306", *span, format!("item `{name}` is {reason}")).into());
        }
        Ok(definition)
    }
}

pub(crate) fn visibility_denial(vis: Visibility, owner: &ModuleId, from: &ModuleId) -> Option<&'static str> {
    match vis {
        Visibility::Pkg if owner.package != from.package => Some("not public outside its package"),
        Visibility::Private if owner != from => Some("private to its declaring module"),
        _ => None,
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

    fn bind_import(&mut self, from: &'a ModuleId, target: &ModuleId, decl: &ImportDecl) {
        let (&target, _) = self.modules.get_key_value(target).expect("collected target module");
        match &decl.kind {
            ImportKind::Module { alias } => {
                let local = alias.as_ref().unwrap_or_else(|| decl.path.last().expect("nonempty path"));
                self.bind(from, local, local.span, Ok(Binding::Module(target)));
            }
            ImportKind::Selective(items) => {
                for selected in items {
                    let local = selected.alias.as_ref().unwrap_or(&selected.name);
                    let binding =
                        self.modules[target].member(from, target, &selected.name).map(Binding::Item);
                    self.bind(from, local, selected.span, binding);
                }
            }
        }
    }

    fn bind(
        &mut self,
        from: &'a ModuleId,
        local: &Ident,
        span: Span,
        binding: Result<Binding<'a>, Box<Diagnostic>>,
    ) {
        let bindings = self.modules.get_mut(from).expect("collected importing module");
        let conflict = bindings.get(&local.name).is_some();
        match binding {
            Ok(binding) if !conflict => {
                bindings.imports.insert(local.name.clone(), binding);
            }
            Ok(_) => {}
            Err(error) => self.diagnostics.entry(from).or_default().push(*error),
        }
        if conflict {
            self.diagnostics.entry(from).or_default().push(Diagnostic::error(
                "E0303",
                span,
                format!("the imported name `{}` conflicts with another name in this module", local.name),
            ));
        }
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
                result.bind_import(id, &edge.target, &file.imports[edge.declaration]);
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
        ItemKind::Alias(decl) => Some(&decl.name),
        ItemKind::Impl(_) => None,
    }
}
