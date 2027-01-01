//! Checking a whole program: collecting items, resolving declarations, and checking every function reachable from `main`.

use super::*;

/// One user module, with its original AST and file-local import bindings.
#[derive(Clone, Copy)]
pub(crate) struct ModuleInput<'a> {
    pub id: &'a ModuleId,
    pub source: SourceId,
    pub file: &'a ast::File,
    pub bindings: Option<&'a crate::resolve::ModuleBindings<'a>>,
}

/// Checks an executable's modules: collect declarations, attach import aliases
/// to those declarations, then check signatures and bodies in their own views.
pub(crate) fn check(
    modules: &[ModuleInput<'_>],
    derived: Option<(SourceId, &ast::File)>,
    prelude: &[(SourceId, ast::File)],
    sources: &SourceMap,
    names: [&str; 2],
    depth: ir::Depth,
    no_main: bool,
) -> (Option<ir::Program>, Diagnostics) {
    let [package, file_name] = names;
    let mut g = Globals::new(sources, modules, derived.map(|(id, _)| id), prelude);
    g.collect_modules(modules, derived, prelude);
    for module in modules {
        g.diags.extend(crate::resolve::exposure::check(module.file, module.bindings));
    }
    // Unsupported package declarations cannot be lowered. Ordinary item errors
    // still allow subsequent phases to report independent diagnostics.
    if g.diags.items.iter().any(|d| d.code == "E0200") {
        return (None, g.diags);
    }
    g.list_tpl = g.lang_struct(Lang::List);
    g.register_traits();
    g.set_view(0);
    g.resolve_item_bounds();
    g.resolve_types();
    g.check_aliases();
    for sid in 0..g.structs.len() {
        g.struct_rules(sid);
    }
    for eid in 0..g.enums.len() {
        g.enum_rules(eid);
    }
    g.check_scoped_fields();
    g.check_repr_c();
    if depth == ir::Depth::Types {
        let program =
            (!g.diags.has_errors()).then(|| g.types_program([package, &modules[0].id.name, file_name]));
        return (program, std::mem::take(&mut g.diags));
    }
    // Impl blocks, then every signature: calls may refer to functions
    // declared later.
    for file in modules.iter().map(|module| module.file).chain(derived.map(|(_, file)| file)) {
        g.register_impls(file);
    }
    for (_, file) in prelude {
        g.register_impls(file);
    }
    g.set_view(0);
    g.register_invariants();
    g.check_assoc_bounds();
    g.check_supertraits();
    g.check_derives();
    for i in 0..g.fns.len() {
        g.compute_sig(i);
    }
    g.check_impl_sigs();
    // A library package checked on its own has no entry point and needs
    // none. Function 0 stands in for it; nothing reads it, since `check`
    // emits nothing.
    let main = if no_main { Some(0) } else { g.find_main() };
    g.eval_items();
    let fns = match depth {
        ir::Depth::Types => unreachable!("returned above"),
        ir::Depth::Declarations => (0..g.fns.len()).map(|i| g.declaration(i)).collect(),
        ir::Depth::Bodies => g.check_bodies(),
    };
    g.set_view(0);
    // Without `main` there is an error (E0001).
    match main {
        Some(main) if !g.diags.has_errors() => {
            let diags = std::mem::take(&mut g.diags);
            (Some(g.into_program(fns, main, [package, &modules[0].id.name, file_name])), diags)
        }
        _ => (None, g.diags),
    }
}

impl<'a> Globals<'a> {
    fn new(
        sources: &'a SourceMap,
        modules: &[ModuleInput<'a>],
        derived: Option<SourceId>,
        prelude: &[(SourceId, ast::File)],
    ) -> Self {
        let mut source_views = HashMap::new();
        for (view, module) in modules.iter().enumerate() {
            source_views.insert(module.source, view);
        }
        source_views.extend(derived.map(|id| (id, 0)));
        source_views.extend(prelude.iter().map(|(id, _)| (*id, modules.len())));
        Globals {
            params: Vec::new(),
            env: Vec::new(),
            traits: Vec::new(),
            hidden_ok: false,
            hidden: Vec::new(),
            impls: Vec::new(),
            lang: HashMap::new(),
            slice_methods: HashMap::new(),
            std_view: modules.len(),
            source_views,
            module_ids: modules.iter().map(|m| m.id).collect(),
            module_bindings: modules.iter().map(|m| m.bindings).collect(),
            declared: HashMap::new(),
            struct_ids: HashMap::new(),
            list_tpl: None,
            views: vec![HashMap::new(); modules.len() + 1],
            view: 0,
            prelude_exports: HashMap::new(),
            generic_drops: Vec::new(),
            fn_instances: HashMap::new(),
            unit_closures: std::collections::HashSet::new(),
            sources,
            items: HashMap::new(),
            item_spans: HashMap::new(),
            fns: Vec::new(),
            sigs: Vec::new(),
            consts: Vec::new(),
            const_state: Vec::new(),
            structs: Vec::new(),
            statics: Vec::new(),
            static_state: Vec::new(),
            aliases: Vec::new(),
            tuples: Vec::new(),
            tuple_ids: HashMap::new(),
            enums: Vec::new(),
            enum_ids: HashMap::new(),
            arrays: Vec::new(),
            array_ids: HashMap::new(),
            slices: Vec::new(),
            slice_ids: HashMap::new(),
            boxes: Vec::new(),
            fn_types: Vec::new(),
            fn_type_ids: HashMap::new(),
            refs: Vec::new(),
            ref_ids: HashMap::new(),
            box_ids: HashMap::new(),
            diags: Diagnostics::default(),
        }
    }

    pub(super) fn collect_item(&mut self, item: &'a ast::Item) {
        let Some(name) = crate::resolve::declared_name(item) else { return };
        if self.items.contains_key(&name.name) && !self.is_std(name.span) {
            let mut d = Diagnostic::error(
                "E0301",
                name.span,
                format!("the name `{}` is defined more than once", name.name),
            );
            if let Some(&first) = self.item_spans.get(&name.name) {
                d = d.with_related(first, "first defined here");
            }
            self.diags.push(d);
            return;
        }
        let entry = self.item_entry(item);
        self.register_lang(item, entry);
        self.items.insert(name.name.clone(), entry);
        self.item_spans.insert(name.name.clone(), name.span);
        if self.is_std(name.span) && item.vis != ast::Visibility::Private {
            self.prelude_exports.insert(name.name.clone(), entry);
        }
    }

    /// The table entry for a declaration.
    fn item_entry(&mut self, item: &'a ast::Item) -> Item {
        match &item.kind {
            ItemKind::Fn(f) => {
                if let Some((_, span)) = f.self_param {
                    self.diags.push(
                        Diagnostic::error("E0203", span, "a `self` parameter is only allowed in a method")
                            .with_help("methods are functions inside an `impl Type { ... }` block"),
                    );
                }
                let generics = self.new_params(&f.generics);
                self.fns.push(FnInfo::new(f, None, generics));
                Item::Fn(self.fns.len() - 1)
            }
            ItemKind::Const(c) => {
                self.consts.push(c);
                self.const_state.push(ConstState::Pending);
                Item::Const(self.consts.len() - 1)
            }
            ItemKind::Struct(s) => self.struct_item(s),
            ItemKind::Static(s) => {
                self.statics.push(s);
                self.static_state.push(ConstState::Pending);
                Item::Static(self.statics.len() - 1)
            }
            ItemKind::Enum(e) => self.enum_item(e),
            ItemKind::Trait(t) => self.trait_item(t),
            ItemKind::Alias(a) => {
                self.aliases.push(AliasInfo { decl: a, state: AliasState::Idle });
                Item::Alias(self.aliases.len() - 1)
            }
            ItemKind::Impl(_) => unreachable!(),
        }
    }

    fn struct_item(&mut self, s: &'a ast::StructDecl) -> Item {
        let params = self.new_params(&s.generics);
        self.structs.push(StructInfo {
            decl: s,
            fields: Vec::new(),
            methods: HashMap::new(),
            defaults: Vec::new(),
            drop_fn: None,
            invariants: Vec::new(),
            params,
            generic: None,
            state: 0,
        });
        Item::Struct(self.structs.len() as u32 - 1)
    }

    fn enum_item(&mut self, e: &'a ast::EnumDecl) -> Item {
        let params = self.new_params(&e.generics);
        self.enums.push(EnumInfo {
            params,
            resolved: false,
            decl: Some(e),
            name: e.name.name.clone(),
            copy: e.copy,
            generic: None,
            tag_ty: IntTy::U8,
            explicit_tag: e.tag_ty.is_some(),
            variants: Vec::new(),
            methods: HashMap::new(),
            tag_state: Vec::new(),
            drop_fn: None,
        });
        Item::Enum(self.enums.len() as u32 - 1)
    }

    fn trait_item(&mut self, t: &'a ast::TraitDecl) -> Item {
        self.params.push(ParamInfo { name: "Self".into(), bounds: Vec::new() });
        let self_param = self.params.len() as u32 - 1;
        let mut params = self.new_params(&t.generics);
        let declared = params.len();
        // Associated types are parameters of the trait that each
        // impl fixes ([trait.decl]); `Self.Item` names one.
        let mut assoc = Vec::new();
        for (n, _) in &t.assoc {
            if assoc.iter().any(|(m, _): &(String, u32)| *m == n.name) {
                self.diags.push(Diagnostic::error(
                    "E0301",
                    n.span,
                    format!("the associated type `{}` is declared more than once", n.name),
                ));
                continue;
            }
            self.params.push(ParamInfo { name: format!("Self.{}", n.name), bounds: Vec::new() });
            let p = self.params.len() as u32 - 1;
            assoc.push((n.name.clone(), p));
            params.push(p);
        }
        let tid = self.traits.len() as u32;
        self.traits.push(TraitInfo {
            decl: t,
            self_param,
            params,
            declared,
            assoc,
            supers: Vec::new(),
            methods: Vec::new(),
        });
        Item::Trait(tid)
    }

    /// Field and variant types of every declaration.
    fn resolve_types(&mut self) {
        for sid in 0..self.structs.len() {
            self.resolve_struct(sid);
        }
        // Field types may create `Option`/`Result` instances, which have no
        // declaration to resolve.
        for eid in 0..self.enums.len() {
            if self.enums[eid].decl.is_some() {
                self.resolve_enum(eid);
            }
        }
    }

    /// `copy` fields and infinite size of struct `sid` (E0501, E0411).
    fn struct_rules(&mut self, sid: usize) {
        let decl = self.structs[sid].decl;
        if decl.copy {
            for i in 0..self.structs[sid].fields.len() {
                let f = &self.structs[sid].fields[i];
                if !self.is_copy_with(f.ty, true) {
                    let (span, fname, tname) = (f.span, f.name.clone(), self.ty_name(f.ty));
                    self.diags.push(
                        Diagnostic::error(
                            "E0501",
                            span,
                            format!(
                                "`{}` is a `copy struct`, but its field `{}` has the non-copy type `{}`",
                                decl.name.name, fname, tname
                            ),
                        )
                        .with_help(format!("declare `{}` as `copy struct`, or remove `copy` here", tname)),
                    );
                }
            }
        }
        if self.contains(Ty::Struct(sid as u32), Ty::Struct(sid as u32), &mut Vec::new()) {
            self.diags.push(
                Diagnostic::error(
                    "E0411",
                    decl.name.span,
                    format!(
                        "the struct `{}` contains itself, so it would have infinite size",
                        decl.name.name
                    ),
                )
                .with_help(
                    "store the inner value behind a pointer such as `Box` (from v0.06), or use an index",
                ),
            );
            // Break the cycle so later passes terminate.
            for f in &mut self.structs[sid].fields {
                f.ty = Ty::Error;
            }
        }
    }

    /// `copy` payloads and infinite size of enum `eid` (E0501, E0411).
    fn enum_rules(&mut self, eid: usize) {
        let Some(decl) = self.enums[eid].decl else { return };
        if decl.copy {
            for v in 0..self.enums[eid].variants.len() {
                self.copy_variant_fields(eid, v, &decl.name.name);
            }
        }
        if self.contains(Ty::Enum(eid as u32), Ty::Enum(eid as u32), &mut Vec::new()) {
            self.diags.push(
                Diagnostic::error(
                    "E0411",
                    decl.name.span,
                    format!("the enum `{}` contains itself, so it would have infinite size", decl.name.name),
                )
                .with_help(
                    "store the inner value behind a pointer such as `Box` (from v0.06), or use an index",
                ),
            );
            for v in &mut self.enums[eid].variants {
                for f in &mut v.fields {
                    f.ty = Ty::Error;
                }
            }
        }
    }

    /// Borrows only in scoped types ([own.ref.where], [own.scoped]).
    fn check_scoped_fields(&mut self) {
        for sid in 0..self.structs.len() {
            let decl = self.structs[sid].decl;
            if decl.scoped {
                continue;
            }
            for i in 0..self.structs[sid].fields.len() {
                let f = &self.structs[sid].fields[i];
                if f.static_ref || !self.is_scoped(f.ty) {
                    continue;
                }
                let (span, fname, tname) = (f.span, f.name.clone(), self.ty_name(f.ty));
                self.diags.push(not_scoped_field(span, "struct", &decl.name.name, &fname, &tname));
            }
        }
        for eid in 0..self.enums.len() {
            let Some(decl) = self.enums[eid].decl else { continue };
            if decl.scoped {
                continue;
            }
            for v in 0..self.enums[eid].variants.len() {
                self.scoped_variant_fields(eid, v, &decl.name.name);
            }
        }
    }

    /// E0501 for each non-copy payload field of variant `v` of the `copy`
    /// enum `eid`, named `ename`.
    fn copy_variant_fields(&mut self, eid: usize, v: usize, ename: &str) {
        for f in 0..self.enums[eid].variants[v].fields.len() {
            let field = &self.enums[eid].variants[v].fields[f];
            if self.is_copy_with(field.ty, true) {
                continue;
            }
            let (span, vname, tname) =
                (field.span, self.enums[eid].variants[v].name.clone(), self.ty_name(field.ty));
            self.diags.push(
                Diagnostic::error(
                    "E0501",
                    span,
                    format!(
                        "`{}` is a `copy enum`, but its variant `{}` has a field of the non-copy type `{}`",
                        ename, vname, tname
                    ),
                )
                .with_help(format!("declare `{}` as `copy`, or remove `copy` here", tname)),
            );
        }
    }

    /// E0611 for each borrowed payload field of variant `v` of the
    /// non-scoped enum `eid`, named `ename`.
    fn scoped_variant_fields(&mut self, eid: usize, v: usize, ename: &str) {
        for f in 0..self.enums[eid].variants[v].fields.len() {
            let field = &self.enums[eid].variants[v].fields[f];
            if field.static_ref || !self.is_scoped(field.ty) {
                continue;
            }
            let fname = field.name.clone().unwrap_or_else(|| f.to_string());
            let (span, tname) = (field.span, self.ty_name(field.ty));
            let vname = format!("{}.{}", ename, self.enums[eid].variants[v].name);
            self.diags.push(not_scoped_field(span, "enum variant", &vname, &fname, &tname));
        }
    }

    /// The entry point and its signature ([items.fn]).
    fn find_main(&mut self) -> Option<usize> {
        match self.items.get("main") {
            Some(&Item::Fn(i))
                if self.source_views[&self.fns[i].decl.name.span.source] == 0
                    && self.fns[i].decl.name.name == "main" =>
            {
                let m = self.fns[i].decl;
                // `fn main()` or `fn main() -> Result[(), E]` with a
                // displayable `E` ([items.fn]).
                let mut not_display = None;
                let ret_ok = match self.sigs[i].ret {
                    Ty::Unit | Ty::Error => true,
                    Ty::Enum(e) => match &self.enums[e as usize].generic {
                        Some((ir::Generic::Result, args)) if args[0] == Ty::Unit => {
                            if !matches!(args[1], Ty::Int(_) | Ty::Float(_) | Ty::Bool | Ty::Str | Ty::Error)
                            {
                                not_display = Some(args[1]);
                            }
                            true
                        }
                        _ => false,
                    },
                    _ => false,
                };
                if let (Some(t), Some(ret)) = (not_display, m.ret.as_ref()) {
                    let name = self.ty_name(t);
                    let msg =
                        format!("`main` returns `Result[(), {}]`, but `{}` cannot be displayed", name, name);
                    self.diags.push(Diagnostic::error("E0703", ret.span(), msg).with_help(
                        "the error of `main` is printed as `error: {e}`; use a displayable type such as `str`",
                    ));
                }
                if !m.params.is_empty() || !ret_ok {
                    self.diags.push(
                        Diagnostic::error("E0004", m.sig_span, "`main` must have the signature `fn main()`")
                            .with_help("or `fn main() -> Result[(), E]` where `E` can be displayed"),
                    );
                }
                Some(i)
            }
            _ => {
                self.diags.push(
                    Diagnostic::error("E0001", Span::new(0, 0), "no `main` function")
                        .with_help("add `fn main() { ... }` to the file being run"),
                );
                None
            }
        }
    }

    /// Constants, statics, field defaults and enum tags.
    fn eval_items(&mut self) {
        for i in 0..self.consts.len() {
            self.eval_const(i);
        }
        for i in 0..self.statics.len() {
            self.eval_static(i);
        }
        for sid in 0..self.structs.len() {
            for f in 0..self.structs[sid].fields.len() {
                self.field_default(sid as u32, f);
            }
        }
        for eid in 0..self.enums.len() {
            if self.enums[eid].decl.is_some() {
                self.enum_tags(eid);
            }
        }
    }

    /// Checks every function. A worklist: checking a function may create
    /// instances of generic functions, which are checked in turn
    /// ([gen.compile]).
    fn check_bodies(&mut self) -> Vec<ir::Function> {
        let mut fns = Vec::new();
        let mut next_struct = 0;
        loop {
            self.instance_drops(&mut next_struct);
            if fns.len() >= self.fns.len() {
                return fns;
            }
            let i = fns.len();
            fns.push(self.check_fn(i));
        }
    }

    /// Checks function `i` (a declared function or an instance) into IR.
    fn check_fn(&mut self, i: usize) -> ir::Function {
        self.view_for(self.fns[i].decl.name.span);
        let FnInfo { decl: f, owner, ref generics, ref inst, .. } = self.fns[i];
        let kind = if f.extern_c { ir::FnKind::Extern } else { self.fns[i].kind() };
        let generics = generics.clone();
        let tys = inst.as_ref().map(|(_, t)| t.clone());
        let template = inst.as_ref().map_or(i, |(f, _)| *f);
        let borrows_first = matches!(self.fn_lang(template), Some(Lang::OptionExpect | Lang::ResultExpect));
        // A trait method without a default body has nothing to check.
        if self.fns[i].trait_.is_some() && f.body.is_none() {
            return template_stub(f, self.module_id());
        }
        if std::env::var("ANDLANG_TRACE").is_ok() {
            eprintln!("checking {} {:?} {:?}", f.name.name, owner, tys);
        }
        let ret = self.sigs[i].ret;
        let params = self.sigs[i].params.clone();
        let mark = self.push_env(&generics, tys.as_deref());
        // An instance repeats its template's checks; its diagnostics would
        // be duplicates.
        let ndiags = self.diags.items.len();
        let mut c = FnChecker::new(self, ret, false);
        c.current_fn = Some(i);
        c.self_ty = owner;
        c.scopes.push(Vec::new());
        let mut param_ids = Vec::new();
        for p in &params {
            let id = c.declare(&p.name, p.span, p.ty, LocalKind::Param(p.mode));
            param_ids.push(id);
        }
        c.invariant_of = c.g.fns[i].invariant_of;
        if kind != ir::FnKind::Instance {
            c.check_safety_contract(f);
        }
        let plan = c.g.contract_plan(i);
        let body = c.fn_body(f, &plan, &params, ret);
        let name = c.g.fn_ir_name(f, owner, kind, i);
        let mut func = ir::Function {
            kind,
            name,
            impl_method: c.g.impl_method(i),
            module: c.g.module_id(),
            source: f.name.span.source,
            params: param_ids,
            ret,
            locals: Vec::new(),
            body,
            receiver_moves: std::mem::take(&mut c.receiver_moves),
            loops: 0,
            borrows_first,
            export: f.export.as_ref().map(|e| e.name.clone()),
            preconditions: f
                .contracts
                .iter()
                .chain(&plan.inherited)
                .any(|c| c.kind != ast::ContractKind::Ensures),
            inline: f.inline,
        };
        c.finish(&mut func);
        self.pop_env(mark);
        if kind == ir::FnKind::Instance {
            self.keep_instance_diags(ndiags, f, &generics, tys.as_deref().unwrap_or(&[]));
        }
        func
    }

    /// Function `i` as declared: its signature, with its parameters as its
    /// only locals, and an empty body.
    fn declaration(&mut self, i: usize) -> ir::Function {
        self.view_for(self.fns[i].decl.name.span);
        let FnInfo { decl: f, owner, .. } = self.fns[i];
        // As in `check_fn`, a trait method without a default body is a stub.
        if self.fns[i].trait_.is_some() && f.body.is_none() {
            return template_stub(f, self.module_id());
        }
        let kind = if f.extern_c { ir::FnKind::Extern } else { self.fns[i].kind() };
        let template = self.fns[i].inst.as_ref().map_or(i, |(f, _)| *f);
        let plan = self.contract_plan(i);
        let locals: Vec<ir::Local> = self.sigs[i]
            .params
            .iter()
            .map(|p| ir::Local {
                name: p.name.clone(),
                ty: p.ty,
                kind: LocalKind::Param(p.mode),
                decl: p.span,
                pattern: false,
                ref_temporary: false,
            })
            .collect();
        ir::Function {
            kind,
            name: self.fn_ir_name(f, owner, kind, i),
            impl_method: self.impl_method(i),
            module: self.module_id(),
            source: f.name.span.source,
            params: (0..locals.len()).collect(),
            ret: self.sigs[i].ret,
            locals,
            body: ir::Block { stmts: Vec::new(), tail: None, ty: Ty::Unit },
            receiver_moves: Vec::new(),
            loops: 0,
            borrows_first: matches!(self.fn_lang(template), Some(Lang::OptionExpect | Lang::ResultExpect)),
            export: f.export.as_ref().map(|e| e.name.clone()),
            preconditions: f
                .contracts
                .iter()
                .chain(&plan.inherited)
                .any(|c| c.kind != ast::ContractKind::Ensures),
            inline: f.inline,
        }
    }

    /// The IR name of function `i`: `Type.method`, with the instance
    /// number for an instance, or `@symbol` for a foreign function.
    fn fn_ir_name(&self, f: &ast::FnDecl, owner: Option<Ty>, kind: ir::FnKind, i: usize) -> String {
        let mut name = match owner {
            Some(o) => format!("{}.{}", self.ty_name(self.nominal_template(o)), f.name.name),
            None => f.name.name.clone(),
        };
        if kind == ir::FnKind::Instance {
            name = format!("{}.g{}", name, i);
        }
        if kind == ir::FnKind::Extern {
            // The C symbol; `@` cannot start an Andlang name.
            name = format!("@{}", f.name.name);
        }
        name
    }

    /// `i` for a method of a trait impl that is not an instance
    /// (`ir::Function::impl_method`).
    fn impl_method(&self, i: usize) -> Option<usize> {
        let f = &self.fns[i];
        (f.implements.is_some() && f.inst.is_none()).then_some(i)
    }

    /// An instance repeats its template's checks; the template reported
    /// its own errors, so an instance keeps only new ones (from `ndiags`).
    fn keep_instance_diags(&mut self, ndiags: usize, f: &ast::FnDecl, generics: &[u32], tys: &[Ty]) {
        // The template reported its own errors; an instance's other
        // errors depend on the concrete types (a limitation of stage0,
        // or a missing impl for a primitive) and must not be lost, or
        // the instance would be emitted with error values in it.
        let what = format!("in `{}` with {}", f.name.name, inst_desc(self, generics, tys));
        let mut kept: Vec<Diagnostic> = self.diags.items.drain(ndiags..).collect();
        kept.retain(|d| !self.diags.items.iter().any(|x| x.code == d.code && x.span == d.span));
        for d in &mut kept {
            d.help = Some(match d.help.take() {
                Some(h) => format!("{} ({})", h, what),
                None => what.clone(),
            });
        }
        self.diags.items.extend(kept);
    }

    /// The checked program as IR ([ir]), consuming the tables.
    fn into_program(self, fns: Vec<ir::Function>, main: usize, names: [&str; 3]) -> ir::Program {
        let structs = self.struct_defs();
        let statics = self.static_defs();
        let enums = self.enum_defs();
        let [package, module, file_name] = names;
        let link_libraries: std::collections::BTreeSet<String> =
            self.fns.iter().filter_map(|f| Some(f.decl.link.as_ref()?.name.clone())).collect();
        ir::Program {
            package: package.to_string(),
            module: module.to_string(),
            file_name: file_name.to_string(),
            fns,
            main,
            structs,
            tuples: self.tuples,
            enums,
            statics,
            arrays: self.arrays,
            slices: self.slices,
            boxes: self.boxes,
            fn_types: self.fn_types,
            refs: self.refs,
            link_libraries: link_libraries.into_iter().collect(),
        }
    }

    /// The program at `ir::Depth::Types`: the type tables alone.
    fn types_program(&self, names: [&str; 3]) -> ir::Program {
        let [package, module, file_name] = names;
        ir::Program {
            package: package.to_string(),
            module: module.to_string(),
            file_name: file_name.to_string(),
            fns: Vec::new(),
            main: 0,
            structs: self.struct_defs(),
            tuples: self.tuples.clone(),
            enums: self.enum_defs(),
            statics: Vec::new(),
            arrays: self.arrays.clone(),
            slices: self.slices.clone(),
            boxes: self.boxes.clone(),
            fn_types: self.fn_types.clone(),
            refs: self.refs.clone(),
            link_libraries: Vec::new(),
        }
    }

    fn struct_defs(&self) -> Vec<ir::StructDef> {
        self.structs
            .iter()
            .enumerate()
            .map(|(i, s)| ir::StructDef {
                name: self.ty_name(Ty::Struct(i as u32)),
                module: self.module_id_at(self.source_views[&s.decl.name.span.source]),
                template: !s.params.is_empty()
                    || !self.concrete(Ty::Struct(i as u32))
                    || self.has_params(Ty::Struct(i as u32)),
                instance: s.generic.is_some(),
                copy: self.is_copy(Ty::Struct(i as u32)),
                scoped: self.is_scoped(Ty::Struct(i as u32)),
                drop_fn: s.drop_fn,
                tuple: matches!(s.decl.kind, ast::StructKind::Tuple(_)),
                seq: self.list_tpl.is_some()
                    && self.nominal_template(Ty::Struct(i as u32)) == Ty::Struct(self.list_tpl.unwrap()),
                fields: s
                    .fields
                    .iter()
                    .map(|f| ir::FieldDef { name: f.name.clone(), ty: f.ty, static_ref: f.static_ref })
                    .collect(),
            })
            .collect()
    }

    fn static_defs(&self) -> Vec<ir::StaticDef> {
        (0..self.statics.len())
            .map(|i| {
                let ConstState::Done(ty, v) = &self.static_state[i] else {
                    unreachable!("static not evaluated")
                };
                ir::StaticDef { name: self.statics[i].name.name.clone(), ty: *ty, value: v.clone() }
            })
            .collect()
    }

    fn enum_defs(&self) -> Vec<ir::EnumDef> {
        (0..self.enums.len())
            .map(|e| {
                let info = &self.enums[e];
                let concrete = self.concrete(Ty::Enum(e as u32));
                ir::EnumDef {
                    name: self.ty_name(Ty::Enum(e as u32)),
                    module: info.decl.map_or_else(
                        || self.module_id_at(self.std_view),
                        |d| self.module_id_at(self.source_views[&d.name.span.source]),
                    ),
                    template: !info.params.is_empty() || !concrete || self.has_params(Ty::Enum(e as u32)),
                    copy: concrete && self.is_copy(Ty::Enum(e as u32)),
                    scoped: concrete && self.is_scoped(Ty::Enum(e as u32)),
                    drop_fn: info.drop_fn,
                    tag_ty: info.tag_ty,
                    variants: info
                        .variants
                        .iter()
                        .map(|v| ir::VariantDef {
                            name: v.name.clone(),
                            tag: v.tag,
                            fields: v
                                .fields
                                .iter()
                                .enumerate()
                                .map(|(i, f)| ir::FieldDef {
                                    name: f.name.clone().unwrap_or_else(|| i.to_string()),
                                    ty: f.ty,
                                    static_ref: f.static_ref,
                                })
                                .collect(),
                        })
                        .collect(),
                    generic: info.generic.clone(),
                }
            })
            .collect()
    }
}

impl FnChecker<'_, '_> {
    /// The checked body of `f`: a block, or nothing for a foreign
    /// function (whose signature is checked instead, E0910).
    fn fn_body(
        &mut self,
        f: &ast::FnDecl,
        plan: &contracts::ContractPlan,
        params: &[SigParam],
        ret: Ty,
    ) -> ir::Block {
        match &f.body {
            Some(b) => {
                if f.c_abi {
                    self.check_ffi_sig(f, params, ret);
                }
                if f.pure_ {
                    self.check_pure_sig(f);
                }
                if !f.contracts.is_empty() || plan.any() {
                    return self.contract_body(f, plan, b, ret);
                }
                self.unsafe_depth = u32::from(f.unsafe_);
                self.unchecked_depth = u32::from(f.unchecked);
                self.function_block(f, b, ret)
            }
            None if !f.contracts.is_empty() => {
                let msg = "contracts on functions without a body (trait methods, foreign functions) are not yet supported by stage0";
                self.err("E0200", f.contracts[0].span, msg);
                ir::Block { stmts: Vec::new(), tail: None, ty: Ty::Unit }
            }
            None if f.extern_c => {
                self.check_ffi_sig(f, params, ret);
                ir::Block { stmts: Vec::new(), tail: None, ty: Ty::Unit }
            }
            None => {
                self.err("E0203", f.sig_span, "expected a function body");
                ir::Block { stmts: Vec::new(), tail: None, ty: Ty::Unit }
            }
        }
    }
}

/// A trait method without a default body: it has nothing to check.
fn template_stub(f: &ast::FnDecl, module: ModuleId) -> ir::Function {
    ir::Function {
        kind: ir::FnKind::Template,
        name: f.name.name.clone(),
        impl_method: None,
        module,
        source: f.name.span.source,
        params: Vec::new(),
        ret: Ty::Unit,
        locals: Vec::new(),
        body: ir::Block { stmts: Vec::new(), tail: None, ty: Ty::Unit },
        receiver_moves: Vec::new(),
        loops: 0,
        borrows_first: false,
        export: None,
        preconditions: false,
        inline: None,
    }
}
