//! I/O-free same-package selective import binding ([mod.import], [mod.resolve]).
//!
//! The caller supplies every parsed module, so all declarations are collected
//! before imports are considered and package-local import cycles are harmless.

use crate::ast::{self, ImportDecl, ImportItem, ItemKind, Visibility};
use crate::diag::{Diagnostic, Diagnostics};
use crate::package::ModuleGraph;
use crate::source::Span;
use std::collections::BTreeMap;

/// The original declaration selected by an import. `module` and `item`
/// identify the declaration itself; an alias changes only the importing name.
#[derive(Clone, Copy, Debug)]
pub struct Definition<'a> {
    pub module: &'a str,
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

/// Bindings and module-keyed diagnostics for one parsed package.
#[derive(Debug, Default)]
pub struct PackageBindings<'a> {
    modules: BTreeMap<String, ModuleBindings<'a>>,
    diagnostics: BTreeMap<String, Diagnostics>,
}

impl<'a> PackageBindings<'a> {
    /// Bindings for a parsed module, if it was included in the package input.
    pub fn module(&self, name: &str) -> Option<&ModuleBindings<'a>> {
        self.modules.get(name)
    }

    /// Diagnostics grouped by the importing module name.
    pub fn diagnostics(&self) -> &BTreeMap<String, Diagnostics> {
        &self.diagnostics
    }
}

impl ModuleGraph {
    /// Bind imports only on a complete, successfully parsed graph. Graph
    /// diagnostics already identify any unreadable or unsupported module.
    pub fn bind_imports(&self) -> Option<PackageBindings<'_>> {
        if self.has_errors() {
            return None;
        }
        Some(bind_same_package_imports(self.iter().map(|(name, _, module)| {
            (name, module.file.as_ref().expect("a valid module graph contains parsed files"))
        })))
    }
}

/// Collect module-level declarations and bind `self` selective imports.
///
/// Imports from dependencies are intentionally left to the caller, which has
/// their package interfaces. Same-package imports may name private items only
/// within their declaring module; `pkg` and `pub` items are available to all
/// modules in this package. Imports are not declarations and cannot be
/// re-exported by importing them from another module.
fn bind_same_package_imports<'a>(
    modules: impl IntoIterator<Item = (&'a str, &'a ast::File)>,
) -> PackageBindings<'a> {
    let mut package = PackageBindings::default();
    let mut files = BTreeMap::new();
    for (name, file) in modules {
        files.insert(name, file);
        collect_module(&mut package, name, file);
    }
    bind_imports(&mut package, &files);
    package
}

fn collect_module<'a>(package: &mut PackageBindings<'a>, module: &'a str, file: &'a ast::File) {
    let mut bindings = ModuleBindings::default();
    for item in &file.items {
        let Some(name) = declared_name(item) else { continue };
        bindings.definitions.entry(name.name.clone()).or_insert(Definition { module, item });
    }
    package.modules.insert(module.to_owned(), bindings);
}

fn bind_imports<'a>(package: &mut PackageBindings<'a>, files: &BTreeMap<&'a str, &'a ast::File>) {
    for (&module, file) in files {
        for import in &file.imports {
            debug_assert!(import.same_package && import.path.len() > 1);
            let target = import.path[1..].iter().map(|part| part.name.as_str()).collect::<Vec<_>>().join(".");
            for selected in &import.items {
                let definition = resolve_selected(package, module, &target, import, selected);
                let local_name = selected.alias.as_ref().unwrap_or(&selected.name).name.clone();
                bind_import(package, module, local_name, selected.span, definition);
            }
        }
    }
}

fn resolve_selected<'a>(
    package: &mut PackageBindings<'a>,
    module: &str,
    target: &str,
    import: &ImportDecl,
    selected: &ImportItem,
) -> Option<Definition<'a>> {
    let Some(source) = package.modules.get(target) else {
        push_error(
            &mut package.diagnostics,
            module,
            Diagnostic::error(
                "E0305",
                import.path.last().map_or(import.span, |part| part.span),
                format!("no module named `{target}` in this package"),
            ),
        );
        return None;
    };
    let Some(definition) = source.definitions.get(&selected.name.name).copied() else {
        push_error(
            &mut package.diagnostics,
            module,
            Diagnostic::error(
                "E0305",
                selected.name.span,
                format!("no item named `{}` in module `{target}`", selected.name.name),
            ),
        );
        return None;
    };
    if definition.module != module && definition.item.vis == Visibility::Private {
        push_error(
            &mut package.diagnostics,
            module,
            Diagnostic::error(
                "E0306",
                selected.name.span,
                format!("item `{}` is private to module `{target}`", selected.name.name),
            ),
        );
        return None;
    }
    Some(definition)
}

fn bind_import<'a>(
    package: &mut PackageBindings<'a>,
    module: &str,
    name: String,
    span: Span,
    definition: Option<Definition<'a>>,
) {
    let conflict = package.modules.get(module).is_some_and(|bindings| {
        bindings.definitions.contains_key(&name) || bindings.imports.contains_key(&name)
    });
    if conflict {
        push_error(
            &mut package.diagnostics,
            module,
            Diagnostic::error(
                "E0303",
                span,
                format!("the imported name `{name}` conflicts with another name in this module"),
            ),
        );
    } else if let (Some(bindings), Some(definition)) = (package.modules.get_mut(module), definition) {
        bindings.imports.insert(name, definition);
    }
}

fn push_error(diagnostics: &mut BTreeMap<String, Diagnostics>, module: &str, error: Diagnostic) {
    diagnostics.entry(module.to_owned()).or_default().push(error);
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

#[cfg(test)]
mod tests {
    use super::*;
    use crate::{lexer, parser};

    fn parse(text: &str) -> ast::File {
        let (tokens, lex_diags) = lexer::lex(text);
        assert!(!lex_diags.has_errors(), "{lex_diags:?}");
        let (file, parse_diags) = parser::parse(tokens);
        assert!(!parse_diags.has_errors(), "{parse_diags:?}");
        file
    }

    #[test]
    fn imports_public_and_package_helpers_but_not_private_helpers() {
        let helpers =
            parse("pub fn public_helper() {}\npkg fn package_helper() {}\nfn private_helper() {}\n");
        let app = parse(
            "import self.helpers.{public_helper as public, package_helper as package, private_helper}\nfn main() {}\n",
        );
        let result = bind_same_package_imports([("helpers", &helpers), ("app", &app)]);
        let imports = result.module("app").unwrap().imports();
        assert_eq!(imports["public"].module, "helpers");
        assert_eq!(imports["public"].item as *const _, &helpers.items[0] as *const _);
        assert_eq!(imports["package"].item as *const _, &helpers.items[1] as *const _);
        assert!(!imports.contains_key("private_helper"));
        let diagnostics = &result.diagnostics()["app"].items;
        assert_eq!(diagnostics.len(), 1);
        assert_eq!(diagnostics[0].code, "E0306");
        assert_eq!(diagnostics[0].span, app.imports[0].items[2].name.span);
    }

    #[test]
    fn cycles_bind_after_all_module_definitions_are_collected() {
        let first = parse("import self.second.{from_second}\npub fn from_first() {}\n");
        let second = parse("import self.first.{from_first}\npub fn from_second() {}\n");
        let result = bind_same_package_imports([("first", &first), ("second", &second)]);
        assert_eq!(result.module("first").unwrap().get("from_second").unwrap().module, "second");
        assert_eq!(result.module("second").unwrap().get("from_first").unwrap().module, "first");
        assert!(result.diagnostics().is_empty());
    }

    #[test]
    fn imported_names_are_not_reexported() {
        let origin = parse("pub fn helper() {}\n");
        let middle = parse("import self.origin.{helper as renamed}\n");
        let consumer = parse("import self.middle.{renamed}\n");
        let result =
            bind_same_package_imports([("origin", &origin), ("middle", &middle), ("consumer", &consumer)]);
        let binding = result.module("middle").unwrap().get("renamed").unwrap();
        assert_eq!(binding.module, "origin");
        assert!(!result.module("middle").unwrap().definitions().contains_key("renamed"));
        let diagnostic = &result.diagnostics()["consumer"].items[0];
        assert_eq!(diagnostic.code, "E0305");
        assert_eq!(diagnostic.span, consumer.imports[0].items[0].name.span);
    }

    #[test]
    fn conflicts_and_missing_modules_report_in_the_importing_module() {
        let source = parse("pub fn available() {}\n");
        let importer =
            parse("import self.source.{available}\nimport self.absent.{missing}\nfn available() {}\n");
        let result = bind_same_package_imports([("source", &source), ("importer", &importer)]);
        let diagnostics = &result.diagnostics()["importer"].items;
        assert_eq!(diagnostics.len(), 2);
        assert_eq!(diagnostics[0].code, "E0303");
        assert_eq!(diagnostics[0].span, importer.imports[0].items[0].span);
        assert_eq!(diagnostics[1].code, "E0305");
        assert_eq!(diagnostics[1].span, importer.imports[1].path[1].span);
        assert!(!result.diagnostics().contains_key("source"));
    }
}
