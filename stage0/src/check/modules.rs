//! Checker name views and the supported subset of bound imports ([mod.resolve]).

use super::*;

impl<'a> Globals<'a> {
    pub(super) fn collect_modules(
        &mut self,
        modules: &[ModuleInput<'a>],
        derived: Option<(SourceId, &'a ast::File)>,
        prelude: &'a [(SourceId, ast::File)],
    ) {
        for (view, module) in modules.iter().enumerate() {
            self.set_view(view);
            for item in &module.file.items {
                if let Some(reason) = unsupported_item(item, view, modules.len() > 1) {
                    self.diags.push(Diagnostic::error("E0200", item.span, reason));
                } else {
                    self.collect_item(item);
                }
            }
        }
        self.set_view(0);
        if let Some((_, file)) = derived {
            for item in &file.items {
                self.collect_item(item);
            }
        }
        // All direct declarations must be indexed before aliases are installed,
        // including when two modules import from each other.
        self.bind_functions(modules);
        self.set_view(self.std_view);
        for (_, file) in prelude {
            for item in &file.items {
                self.collect_item(item);
            }
        }
        for view in 0..modules.len() {
            self.set_view(view);
            for (name, &item) in &self.prelude_exports {
                self.items.entry(name.clone()).or_insert(item);
            }
        }
        self.set_view(0);
    }

    fn bind_functions(&mut self, modules: &[ModuleInput<'_>]) {
        // The resolver gave us the original declaration. Its name span is
        // unique in this compilation (including the source ID), so imports
        // can refer directly to the allocated function ID, never to an alias.
        let functions: HashMap<_, _> =
            self.fns.iter().enumerate().map(|(i, f)| (f.decl.name.span, Item::Fn(i))).collect();
        for (view, module) in modules.iter().enumerate() {
            self.set_view(view);
            for decl in &module.file.imports {
                self.bind_import(decl, module.bindings, &functions);
            }
        }
    }

    fn bind_import(
        &mut self,
        decl: &ast::ImportDecl,
        bindings: Option<&crate::resolve::ModuleBindings<'_>>,
        functions: &HashMap<Span, Item>,
    ) {
        let Some(bindings) = bindings else {
            self.diags.push(Diagnostic::error(
                "E0200",
                decl.span,
                "module loading and import resolution require the package API",
            ));
            return;
        };
        for selected in &decl.items {
            let local = &selected.alias.as_ref().unwrap_or(&selected.name).name;
            let def = bindings.imports()[local];
            match &def.item.kind {
                // The resolver already checked access from the importing module.
                ItemKind::Fn(fun) if !fun.extern_c => {
                    self.items.insert(local.clone(), functions[&fun.name.span]);
                }
                _ => self.diags.push(Diagnostic::error(
                    "E0200",
                    selected.name.span,
                    "stage0 only supports importing Andlang functions",
                )),
            }
        }
    }
}

fn unsupported_item(item: &ast::Item, view: usize, multiple_modules: bool) -> Option<&'static str> {
    if multiple_modules && matches!(item.kind, ItemKind::Impl(_)) {
        Some("explicit impl blocks in multi-module packages are not yet supported by stage0")
    } else if view != 0 && !matches!(&item.kind, ItemKind::Fn(fun) if !fun.extern_c) {
        Some("only Andlang function declarations are supported outside the entry module")
    } else {
        None
    }
}
