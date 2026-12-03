//! Checker name views and the supported subset of bound imports ([mod.resolve]).

use super::*;
use crate::ast::ImportKind;
use crate::resolve::Binding;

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
                if let Some(reason) = unsupported_item(item, view) {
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
        self.bind_imports(modules);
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

    fn bind_imports(&mut self, modules: &[ModuleInput<'_>]) {
        // The resolver gave us the original declaration. Its name span is
        // unique in this compilation (including the source ID), so imports
        // can refer directly to the allocated function ID, never to an alias.
        let fns = self.fns.iter().enumerate().map(|(i, f)| (f.decl.name.span, Item::Fn(i)));
        let structs =
            self.structs.iter().enumerate().map(|(i, s)| (s.decl.name.span, Item::Struct(i as u32)));
        let enums = self
            .enums
            .iter()
            .enumerate()
            .filter_map(|(i, e)| Some((e.decl?.name.span, Item::Enum(i as u32))));
        let consts = self.consts.iter().enumerate().map(|(i, c)| (c.name.span, Item::Const(i)));
        let aliases = self.aliases.iter().enumerate().map(|(i, a)| (a.decl.name.span, Item::Alias(i)));
        self.declared = fns.chain(structs).chain(enums).chain(consts).chain(aliases).collect();
        let views: HashMap<_, _> = modules.iter().enumerate().map(|(i, m)| (m.id, i)).collect();
        for (view, module) in modules.iter().enumerate() {
            self.set_view(view);
            for decl in &module.file.imports {
                self.bind_import(decl, module.bindings, &views);
            }
        }
    }

    fn bind_import(
        &mut self,
        decl: &ast::ImportDecl,
        bindings: Option<&crate::resolve::ModuleBindings<'_>>,
        views: &HashMap<&ModuleId, usize>,
    ) {
        let Some(bindings) = bindings else {
            self.diags.push(Diagnostic::error(
                "E0200",
                decl.span,
                "module loading and import resolution require the package API",
            ));
            return;
        };
        let selected = match &decl.kind {
            ImportKind::Module { alias } => {
                let local = &alias.as_ref().unwrap_or_else(|| decl.path.last().unwrap()).name;
                let Binding::Module(target) = bindings.imports()[local] else { unreachable!() };
                self.items.insert(local.clone(), Item::Module(views[target]));
                return;
            }
            ImportKind::Selective(selected) => selected,
        };
        for selected in selected {
            let local = &selected.alias.as_ref().unwrap_or(&selected.name).name;
            let Binding::Item(def) = bindings.imports()[local] else { unreachable!() };
            // The resolver already checked access from the importing module.
            match self.importable(def.item) {
                Some(item) => {
                    self.items.insert(local.clone(), item);
                }
                None => self.diags.push(Diagnostic::error(
                    "E0200",
                    selected.name.span,
                    "stage0 only supports importing Andlang functions, constants, structs, enums and type aliases",
                )),
            }
        }
    }

    /// The checker entry for an imported declaration, if stage0 supports importing it.
    fn importable(&self, item: &ast::Item) -> Option<Item> {
        match &item.kind {
            ItemKind::Fn(fun) if fun.extern_c => None,
            ItemKind::Fn(_)
            | ItemKind::Struct(_)
            | ItemKind::Enum(_)
            | ItemKind::Const(_)
            | ItemKind::Alias(_) => self.declared.get(&crate::resolve::declared_name(item)?.span).copied(),
            _ => None,
        }
    }

    pub(super) fn is_module_type_path(&self, path: &[ast::Ident]) -> bool {
        matches!(path, [root, _, ..]
            if self.env_lookup(&root.name).is_none()
                && matches!(self.items.get(&root.name), Some(Item::Module(_))))
    }

    fn module_function(&self, target: usize, name: &ast::Ident) -> Result<usize, Box<Diagnostic>> {
        let bindings = self.module_bindings[target].expect("bound module import");
        let def = bindings.member(self.module_ids[self.view], self.module_ids[target], name)?;
        match (&def.item.kind, self.importable(def.item)) {
            (ItemKind::Fn(_), Some(Item::Fn(i))) => Ok(i),
            _ => Err(Diagnostic::error(
                "E0200",
                name.span,
                "stage0 only supports qualifying Andlang functions",
            )
            .into()),
        }
    }
}

impl FnChecker<'_, '_> {
    /// Only an unshadowed module binding can qualify a function. Otherwise
    /// the checker handles the expression as ordinary field or method syntax.
    pub(super) fn qualified_function(
        &self,
        base: &ast::Expr,
        name: &ast::Ident,
    ) -> Option<Result<usize, Box<Diagnostic>>> {
        let A::Name(id) = &base.kind else { return None };
        if self.lookup(&id.name).is_some() || self.g.env_lookup(&id.name).is_some() {
            return None;
        }
        let Some(Item::Module(target)) = self.g.items.get(&id.name).copied() else { return None };
        Some(self.g.module_function(target, name))
    }

    /// Intrinsic spellings are fallback paths, not replacements for bindings.
    pub(super) fn unbound_path_root(&self, name: &str) -> bool {
        self.lookup(name).is_none() && self.g.env_lookup(name).is_none() && !self.g.items.contains_key(name)
    }
}

fn unsupported_item(item: &ast::Item, view: usize) -> Option<&'static str> {
    if view == 0 {
        None
    } else {
        match &item.kind {
            // Foreign functions are callable only within their declaring module.
            ItemKind::Fn(_) => None,
            // `@derive` generates impls from the entry module's text only.
            ItemKind::Struct(s) if !s.derives.is_empty() => Some(DERIVE_OUTSIDE_ENTRY),
            ItemKind::Enum(e) if !e.derives.is_empty() => Some(DERIVE_OUTSIDE_ENTRY),
            ItemKind::Struct(_) | ItemKind::Enum(_) | ItemKind::Impl(_) | ItemKind::Const(_) | ItemKind::Alias(_) => None,
            _ => Some(
                "only functions, constants, structs, enums, type aliases and impl blocks are supported outside the entry module",
            ),
        }
    }
}

const DERIVE_OUTSIDE_ENTRY: &str = "`@derive` outside the entry module is not yet supported by stage0";
