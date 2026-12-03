//! A visible item's signature must not mention less-visible types (E0302,
//! [items.vis]): a `pub` function returning a private struct could not be
//! used outside its module.

use super::{declared_name, Binding, ModuleBindings};
use crate::ast::{self, GenericParam, Ident, ItemKind, TypeExpr, Visibility};
use crate::diag::{Diagnostic, Diagnostics};
use std::collections::BTreeMap;

fn rank(vis: Visibility) -> u8 {
    match vis {
        Visibility::Private => 0,
        Visibility::Pkg => 1,
        Visibility::Pub => 2,
    }
}

fn narrower(a: Visibility, b: Visibility) -> Visibility {
    if rank(a) <= rank(b) {
        a
    } else {
        b
    }
}

fn describe(vis: Visibility) -> &'static str {
    match vis {
        Visibility::Private => "private",
        Visibility::Pkg => "`pkg`",
        Visibility::Pub => "`pub`",
    }
}

/// Reports E0302 for each signature in `file` that mentions a type less
/// visible than the item. Names resolve through `bindings` when the module
/// has them (packages), else through the file's own declarations.
pub(crate) fn check(file: &ast::File, bindings: Option<&ModuleBindings<'_>>) -> Diagnostics {
    let local: BTreeMap<&str, Visibility> = file
        .items
        .iter()
        .filter_map(|item| declared_name(item).map(|name| (name.name.as_str(), item.vis)))
        .collect();
    let mut walk = Exposure { local, bindings, generics: Vec::new(), diags: Diagnostics::default() };
    for item in &file.items {
        walk.item(item);
    }
    walk.diags
}

/// The kind and name of the item whose signature is checked.
type Owner<'x> = (&'static str, &'x Ident);

struct Exposure<'a, 'b> {
    local: BTreeMap<&'a str, Visibility>,
    bindings: Option<&'b ModuleBindings<'b>>,
    /// Generic parameter names in scope; they are never less visible.
    generics: Vec<String>,
    diags: Diagnostics,
}

impl Exposure<'_, '_> {
    fn item(&mut self, item: &ast::Item) {
        let vis = item.vis;
        match &item.kind {
            ItemKind::Fn(f) => self.function(f, vis, &[]),
            ItemKind::Const(c) => {
                if let Some(ty) = &c.ty {
                    self.ty(ty, vis, ("constant", &c.name));
                }
            }
            ItemKind::Static(s) => self.ty(&s.ty, vis, ("static", &s.name)),
            ItemKind::Struct(s) => self.with_generics(&s.generics, |me| match &s.kind {
                ast::StructKind::Named(fields) => {
                    for field in fields {
                        me.ty(&field.ty, narrower(vis, field.vis), ("field", &field.name));
                    }
                }
                ast::StructKind::Tuple(types) => {
                    for ty in types {
                        me.ty(ty, vis, ("struct", &s.name));
                    }
                }
                ast::StructKind::Unit => {}
            }),
            ItemKind::Enum(e) => self.with_generics(&e.generics, |me| {
                for variant in &e.variants {
                    for field in variant.fields.iter().flatten() {
                        me.ty(&field.ty, vis, ("variant", &variant.name));
                    }
                }
            }),
            ItemKind::Trait(t) => self.with_generics(&t.generics, |me| {
                for f in &t.fns {
                    me.function(f, vis, &[]);
                }
            }),
            ItemKind::Impl(i) => self.impl_block(i),
            ItemKind::Alias(a) => {
                self.with_generics(&a.generics, |me| me.ty(&a.ty, vis, ("type alias", &a.name)))
            }
        }
    }

    /// Methods of an inherent impl are as visible as both the method and its
    /// type; a trait impl's methods follow the trait, checked at the trait.
    fn impl_block(&mut self, i: &ast::ImplDecl) {
        if i.trait_ref.is_some() {
            return;
        }
        let self_vis = self.with_generics(&i.generics, |me| me.type_visibility(&i.self_ty));
        let Some(self_vis) = self_vis else { return };
        for f in &i.fns {
            self.function(f, narrower(self_vis, f.vis), &i.generics);
        }
    }

    fn function(&mut self, f: &ast::FnDecl, vis: Visibility, outer: &[GenericParam]) {
        self.with_generics(outer, |me| {
            me.with_generics(&f.generics, |me| {
                let bounds = f.generics.iter().flat_map(|g| &g.bounds);
                let params = f.params.iter().map(|p| &p.ty);
                for ty in bounds.chain(params).chain(&f.ret) {
                    me.ty(ty, vis, ("function", &f.name));
                }
            })
        });
    }

    fn with_generics<R>(&mut self, generics: &[GenericParam], body: impl FnOnce(&mut Self) -> R) -> R {
        let depth = self.generics.len();
        self.generics.extend(generics.iter().map(|g| g.name.name.clone()));
        let result = body(self);
        self.generics.truncate(depth);
        result
    }

    /// The visibility of the named type `ty`, if it names a declared item.
    fn type_visibility(&self, ty: &TypeExpr) -> Option<Visibility> {
        match ty {
            TypeExpr::Path(path, _) | TypeExpr::Generic(path, _, _) => self.name_visibility(path),
            _ => None,
        }
    }

    fn name_visibility(&self, path: &[Ident]) -> Option<Visibility> {
        let [name] = path else { return None };
        if self.generics.contains(&name.name) {
            return None;
        }
        match self.bindings.and_then(|b| b.get(&name.name)) {
            Some(Binding::Item(definition)) => Some(definition.item.vis),
            Some(Binding::Module(_)) => None,
            None => self.local.get(name.name.as_str()).copied(),
        }
    }

    /// E0302 for each type in `ty` less visible than `vis`, which is the
    /// visibility of `owner` (its kind and name), the item that mentions it.
    fn ty(&mut self, ty: &TypeExpr, vis: Visibility, owner: Owner<'_>) {
        if vis == Visibility::Private {
            return;
        }
        match ty {
            TypeExpr::Path(path, span) => self.name(path, *span, vis, owner),
            TypeExpr::Generic(path, args, span) => {
                self.name(path, *span, vis, owner);
                for arg in args {
                    self.ty(arg, vis, owner);
                }
            }
            TypeExpr::Tuple(types, _) => {
                for t in types {
                    self.ty(t, vis, owner);
                }
            }
            TypeExpr::Fn(params, ret, _, _) => {
                for (_, t) in params {
                    self.ty(t, vis, owner);
                }
                if let Some(ret) = ret {
                    self.ty(ret, vis, owner);
                }
            }
            TypeExpr::Optional(t, _)
            | TypeExpr::Array(t, _, _)
            | TypeExpr::Slice(t, _)
            | TypeExpr::Ref(_, t, _)
            | TypeExpr::StaticRef(t, _)
            | TypeExpr::Ptr(_, t, _)
            | TypeExpr::Assoc(_, t, _) => self.ty(t, vis, owner),
            TypeExpr::Unit(_) => {}
        }
    }

    fn name(&mut self, path: &[Ident], span: crate::source::Span, vis: Visibility, owner: Owner<'_>) {
        let Some(declared) = self.name_visibility(path) else { return };
        if rank(declared) >= rank(vis) {
            return;
        }
        let (kind, owner) = (owner.0, &owner.1.name);
        let name = &path[0].name;
        let msg =
            format!("{} type `{name}` is part of the {} {kind} `{owner}`", describe(declared), describe(vis));
        let help = format!("make `{name}` at least as visible as `{owner}`, or make `{owner}` less visible");
        self.diags.push(Diagnostic::error("E0302", span, msg).with_help(help));
    }
}
