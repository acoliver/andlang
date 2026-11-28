//! Checking a whole program: collecting items, resolving declarations, and checking every function reachable from `main`.

use super::*;

#[allow(clippy::cognitive_complexity, clippy::excessive_nesting, clippy::too_many_lines)] // size debt: split this function
pub fn check(
    file: &ast::File,
    src: &SourceFile,
    package: &str,
    module: &str,
    file_name: &str,
    std_base: usize,
) -> (Option<ir::Program>, Diagnostics) {
    let mut g = Globals {
        params: Vec::new(),
        env: Vec::new(),
        traits: Vec::new(),
        hidden_ok: false,
        hidden: Vec::new(),
        impls: Vec::new(),
        std_traits: HashMap::new(),
        slice_methods: HashMap::new(),
        std_base,
        struct_ids: HashMap::new(),
        list_tpl: None,
        other_items: HashMap::new(),
        in_std: false,
        generic_drops: Vec::new(),
        fn_instances: HashMap::new(),
        src,
        items: HashMap::new(),
        fns: Vec::new(),
        sigs: Vec::new(),
        consts: Vec::new(),
        const_state: Vec::new(),
        structs: Vec::new(),
        statics: Vec::new(),
        static_state: Vec::new(),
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
    };

    for item in &file.items {
        let name = match &item.kind {
            ItemKind::Fn(f) => &f.name,
            ItemKind::Const(c) => &c.name,
            ItemKind::Struct(s) => &s.name,
            ItemKind::Static(s) => &s.name,
            ItemKind::Enum(e) => &e.name,
            ItemKind::Trait(t) => &t.name,
            ItemKind::Impl(_) => continue,
        };
        // User items shadow the prelude's ([std.prelude]), for user code;
        // the library keeps seeing its own items.
        let std_item = g.is_std(name.span);
        if !std_item && g.items.contains_key(&name.name) {
            g.diags.push(Diagnostic::error(
                "E0301",
                name.span,
                format!("the name `{}` is defined more than once", name.name),
            ));
            continue;
        }
        let entry = match &item.kind {
            ItemKind::Fn(f) => {
                if let Some((_, span)) = f.self_param {
                    g.diags.push(
                        Diagnostic::error("E0203", span, "a `self` parameter is only allowed in a method")
                            .with_help("methods are functions inside an `impl Type { ... }` block"),
                    );
                }
                let generics = g.new_params(&f.generics);
                g.fns.push(FnInfo::new(f, None, generics));
                Item::Fn(g.fns.len() - 1)
            }
            ItemKind::Const(c) => {
                g.consts.push(c);
                g.const_state.push(ConstState::Pending);
                Item::Const(g.consts.len() - 1)
            }
            ItemKind::Struct(s) => {
                let params = g.new_params(&s.generics);
                g.structs.push(StructInfo {
                    decl: s,
                    fields: Vec::new(),
                    methods: HashMap::new(),
                    defaults: Vec::new(),
                    drop_fn: None,
                    params,
                    generic: None,
                    state: 0,
                });
                if s.name.name == "List" && g.is_std(s.name.span) {
                    g.list_tpl = Some(g.structs.len() as u32 - 1);
                }
                Item::Struct(g.structs.len() as u32 - 1)
            }
            ItemKind::Static(s) => {
                g.statics.push(s);
                g.static_state.push(ConstState::Pending);
                Item::Static(g.statics.len() - 1)
            }
            ItemKind::Enum(e) => {
                let params = g.new_params(&e.generics);
                g.enums.push(EnumInfo {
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
                Item::Enum(g.enums.len() as u32 - 1)
            }
            ItemKind::Trait(t) => {
                g.params.push(ParamInfo { name: "Self".into(), bounds: Vec::new() });
                let self_param = g.params.len() as u32 - 1;
                let mut params = g.new_params(&t.generics);
                let declared = params.len();
                // Associated types are parameters of the trait that each
                // impl fixes ([trait.decl]); `Self.Item` names one.
                let mut assoc = Vec::new();
                for (n, _) in &t.assoc {
                    if assoc.iter().any(|(m, _): &(String, u32)| *m == n.name) {
                        g.diags.push(Diagnostic::error(
                            "E0301",
                            n.span,
                            format!("the associated type `{}` is declared more than once", n.name),
                        ));
                        continue;
                    }
                    g.params.push(ParamInfo { name: format!("Self.{}", n.name), bounds: Vec::new() });
                    let p = g.params.len() as u32 - 1;
                    assoc.push((n.name.clone(), p));
                    params.push(p);
                }
                let tid = g.traits.len() as u32;
                g.traits.push(TraitInfo {
                    decl: t,
                    self_param,
                    params,
                    declared,
                    assoc,
                    supers: Vec::new(),
                    methods: Vec::new(),
                });
                if g.is_std(t.name.span) {
                    g.std_traits.insert(t.name.name.clone(), tid);
                }
                Item::Trait(tid)
            }
            ItemKind::Impl(_) => unreachable!(),
        };
        if std_item {
            g.other_items.insert(name.name.clone(), entry);
            // A private library item is not visible to user code.
            if item.vis != ast::Visibility::Private {
                g.items.entry(name.name.clone()).or_insert(entry);
            }
        } else {
            g.items.insert(name.name.clone(), entry);
        }
    }
    g.register_traits();
    g.set_view(false);
    g.resolve_item_bounds();

    // Field types, then the rules that need all of them.
    for sid in 0..g.structs.len() {
        g.resolve_struct(sid);
    }
    // Field types may create `Option`/`Result` instances, which have no
    // declaration to resolve.
    for eid in 0..g.enums.len() {
        if g.enums[eid].decl.is_some() {
            g.resolve_enum(eid);
        }
    }
    for sid in 0..g.structs.len() {
        let decl = g.structs[sid].decl;
        if decl.copy {
            for i in 0..g.structs[sid].fields.len() {
                let f = &g.structs[sid].fields[i];
                if !g.is_copy_with(f.ty, true) {
                    let (span, fname, tname) = (f.span, f.name.clone(), g.ty_name(f.ty));
                    g.diags.push(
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
        if g.contains(Ty::Struct(sid as u32), Ty::Struct(sid as u32), &mut Vec::new()) {
            g.diags.push(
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
            for f in &mut g.structs[sid].fields {
                f.ty = Ty::Error;
            }
        }
    }
    for eid in 0..g.enums.len() {
        let Some(decl) = g.enums[eid].decl else { continue };
        if decl.copy {
            for v in 0..g.enums[eid].variants.len() {
                for f in 0..g.enums[eid].variants[v].fields.len() {
                    let field = &g.enums[eid].variants[v].fields[f];
                    if g.is_copy_with(field.ty, true) {
                        continue;
                    }
                    let (span, vname, tname) =
                        (field.span, g.enums[eid].variants[v].name.clone(), g.ty_name(field.ty));
                    g.diags.push(
                        Diagnostic::error(
                            "E0501",
                            span,
                            format!(
                                "`{}` is a `copy enum`, but its variant `{}` has a field of the non-copy type `{}`",
                                decl.name.name, vname, tname
                            ),
                        )
                        .with_help(format!("declare `{}` as `copy`, or remove `copy` here", tname)),
                    );
                }
            }
        }
        if g.contains(Ty::Enum(eid as u32), Ty::Enum(eid as u32), &mut Vec::new()) {
            g.diags.push(
                Diagnostic::error(
                    "E0411",
                    decl.name.span,
                    format!("the enum `{}` contains itself, so it would have infinite size", decl.name.name),
                )
                .with_help(
                    "store the inner value behind a pointer such as `Box` (from v0.06), or use an index",
                ),
            );
            for v in &mut g.enums[eid].variants {
                for f in &mut v.fields {
                    f.ty = Ty::Error;
                }
            }
        }
    }

    // Borrows only in scoped types ([own.ref.where], [own.scoped]).
    for sid in 0..g.structs.len() {
        let decl = g.structs[sid].decl;
        if decl.scoped {
            continue;
        }
        for i in 0..g.structs[sid].fields.len() {
            let f = &g.structs[sid].fields[i];
            if f.static_ref || !g.is_scoped(f.ty) {
                continue;
            }
            let (span, fname, tname) = (f.span, f.name.clone(), g.ty_name(f.ty));
            g.diags.push(not_scoped_field(span, "struct", &decl.name.name, &fname, &tname));
        }
    }
    for eid in 0..g.enums.len() {
        let Some(decl) = g.enums[eid].decl else { continue };
        if decl.scoped {
            continue;
        }
        for v in 0..g.enums[eid].variants.len() {
            for f in 0..g.enums[eid].variants[v].fields.len() {
                let field = &g.enums[eid].variants[v].fields[f];
                if field.static_ref || !g.is_scoped(field.ty) {
                    continue;
                }
                let fname = field.name.clone().unwrap_or_else(|| f.to_string());
                let (span, tname) = (field.span, g.ty_name(field.ty));
                let vname = format!("{}.{}", decl.name.name, g.enums[eid].variants[v].name);
                g.diags.push(not_scoped_field(span, "enum variant", &vname, &fname, &tname));
            }
        }
    }

    // Impl blocks, then every signature: calls may refer to functions
    // declared later.
    g.register_impls(file);
    g.set_view(false);
    g.check_derives();
    for i in 0..g.fns.len() {
        g.compute_sig(i);
    }

    let main = match g.items.get("main") {
        Some(&Item::Fn(i)) => {
            let m = g.fns[i].decl;
            // `fn main()` or `fn main() -> Result[(), E]` with a
            // displayable `E` ([items.fn]).
            let mut not_display = None;
            let ret_ok = match g.sigs[i].ret {
                Ty::Unit | Ty::Error => true,
                Ty::Enum(e) => match &g.enums[e as usize].generic {
                    Some((ir::Generic::Result, args)) if args[0] == Ty::Unit => {
                        if !matches!(args[1], Ty::Int(_) | Ty::Float(_) | Ty::Bool | Ty::Str | Ty::Error) {
                            not_display = Some(args[1]);
                        }
                        true
                    }
                    _ => false,
                },
                _ => false,
            };
            if let (Some(t), Some(ret)) = (not_display, m.ret.as_ref()) {
                let name = g.ty_name(t);
                let msg =
                    format!("`main` returns `Result[(), {}]`, but `{}` cannot be displayed", name, name);
                g.diags.push(Diagnostic::error("E0703", ret.span(), msg).with_help(
                    "the error of `main` is printed as `error: {e}`; use a displayable type such as `str`",
                ));
            }
            if !m.params.is_empty() || !ret_ok {
                g.diags.push(
                    Diagnostic::error("E0004", m.sig_span, "`main` must have the signature `fn main()`")
                        .with_help("or `fn main() -> Result[(), E]` where `E` can be displayed"),
                );
            }
            Some(i)
        }
        _ => {
            g.diags.push(
                Diagnostic::error("E0001", Span::new(0, 0), "no `main` function")
                    .with_help("add `fn main() { ... }` to the file being run"),
            );
            None
        }
    };

    for i in 0..g.consts.len() {
        g.eval_const(i);
    }
    for i in 0..g.statics.len() {
        g.eval_static(i);
    }
    for sid in 0..g.structs.len() {
        for f in 0..g.structs[sid].fields.len() {
            g.field_default(sid as u32, f);
        }
    }
    for eid in 0..g.enums.len() {
        if g.enums[eid].decl.is_some() {
            g.enum_tags(eid);
        }
    }

    // A worklist: checking a function may create instances of generic
    // functions, which are checked in turn ([gen.compile]).
    let mut fns = Vec::new();
    let mut i = 0;
    let mut next_struct = 0;
    loop {
        g.instance_drops(&mut next_struct);
        if i >= g.fns.len() {
            break;
        }
        let in_std = g.is_std(g.fns[i].decl.name.span);
        g.set_view(in_std);
        let FnInfo { decl: f, owner, ref generics, ref inst, .. } = g.fns[i];
        let kind = if f.extern_c { ir::FnKind::Extern } else { g.fns[i].kind() };
        let generics = generics.clone();
        let tys = inst.as_ref().map(|(_, t)| t.clone());
        // A trait method without a default body has nothing to check.
        if g.fns[i].trait_.is_some() && f.body.is_none() {
            fns.push(ir::Function {
                kind: ir::FnKind::Template,
                name: f.name.name.clone(),
                params: Vec::new(),
                ret: Ty::Unit,
                locals: Vec::new(),
                body: ir::Block { stmts: Vec::new(), tail: None, ty: Ty::Unit },
                loops: 0,
                std: false,
            });
            i += 1;
            continue;
        }
        if std::env::var("ANDLANG_TRACE").is_ok() {
            eprintln!("checking {} {:?} {:?}", f.name.name, owner, tys);
        }
        let ret = g.sigs[i].ret;
        let params = g.sigs[i].params.clone();
        let mark = g.push_env(&generics, tys.as_deref());
        // An instance repeats its template's checks; its diagnostics would
        // be duplicates.
        let ndiags = g.diags.items.len();
        let mut c = FnChecker::new(&mut g, ret, false);
        c.self_ty = owner;
        c.scopes.push(Vec::new());
        let mut param_ids = Vec::new();
        for p in &params {
            let id = c.declare(&p.name, p.span, p.ty, LocalKind::Param(p.mode));
            param_ids.push(id);
        }
        let body = match &f.body {
            Some(b) => {
                c.unsafe_depth = u32::from(f.unsafe_);
                let body = c.block_hint(b, Some(ret));
                c.check_body_type(&body, b.span, &f.name.name);
                body
            }
            None if f.extern_c => {
                c.check_ffi_sig(f, &params, ret);
                ir::Block { stmts: Vec::new(), tail: None, ty: Ty::Unit }
            }
            None => {
                c.err("E0203", f.sig_span, "expected a function body");
                ir::Block { stmts: Vec::new(), tail: None, ty: Ty::Unit }
            }
        };
        let mut name = match owner {
            Some(o) => format!("{}.{}", c.g.ty_name(c.g.nominal_template(o)), f.name.name),
            None => f.name.name.clone(),
        };
        if kind == ir::FnKind::Instance {
            name = format!("{}.g{}", name, i);
        }
        if kind == ir::FnKind::Extern {
            // The C symbol; `@` cannot start an Andlang name.
            name = format!("@{}", f.name.name);
        }
        let mut func = ir::Function {
            kind,
            name,
            params: param_ids,
            ret,
            locals: Vec::new(),
            body,
            loops: 0,
            std: in_std,
        };
        c.finish(&mut func);
        g.pop_env(mark);
        if kind == ir::FnKind::Instance {
            // The template reported its own errors; an instance's other
            // errors depend on the concrete types (a limitation of stage0,
            // or a missing impl for a primitive) and must not be lost, or
            // the instance would be emitted with error values in it.
            let what = format!(
                "in `{}` with {}",
                f.name.name,
                inst_desc(&g, &generics, tys.as_deref().unwrap_or(&[]))
            );
            let mut kept: Vec<Diagnostic> = g.diags.items.drain(ndiags..).collect();
            kept.retain(|d| !g.diags.items.iter().any(|x| x.code == d.code && x.span == d.span));
            for d in &mut kept {
                d.help = Some(match d.help.take() {
                    Some(h) => format!("{} ({})", h, what),
                    None => what.clone(),
                });
            }
            g.diags.items.extend(kept);
        }
        fns.push(func);
        i += 1;
    }

    g.set_view(false);
    if g.diags.has_errors() {
        return (None, g.diags);
    }
    let structs = g
        .structs
        .iter()
        .enumerate()
        .map(|(i, s)| ir::StructDef {
            name: g.ty_name(Ty::Struct(i as u32)),
            template: !s.params.is_empty()
                || !g.concrete(Ty::Struct(i as u32))
                || g.has_params(Ty::Struct(i as u32)),
            instance: s.generic.is_some(),
            copy: g.is_copy(Ty::Struct(i as u32)),
            scoped: g.is_scoped(Ty::Struct(i as u32)),
            drop_fn: s.drop_fn,
            tuple: matches!(s.decl.kind, ast::StructKind::Tuple(_)),
            seq: g.list_tpl.is_some()
                && g.nominal_template(Ty::Struct(i as u32)) == Ty::Struct(g.list_tpl.unwrap()),
            fields: s
                .fields
                .iter()
                .map(|f| ir::FieldDef { name: f.name.clone(), ty: f.ty, static_ref: f.static_ref })
                .collect(),
        })
        .collect();
    let statics = (0..g.statics.len())
        .map(|i| {
            let ConstState::Done(ty, v) = &g.static_state[i] else { unreachable!("static not evaluated") };
            ir::StaticDef { name: g.statics[i].name.name.clone(), ty: *ty, value: v.clone() }
        })
        .collect();
    let enums = (0..g.enums.len())
        .map(|e| {
            let info = &g.enums[e];
            let concrete = g.concrete(Ty::Enum(e as u32));
            ir::EnumDef {
                name: g.ty_name(Ty::Enum(e as u32)),
                template: !info.params.is_empty() || !concrete || g.has_params(Ty::Enum(e as u32)),
                copy: concrete && g.is_copy(Ty::Enum(e as u32)),
                scoped: concrete && g.is_scoped(Ty::Enum(e as u32)),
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
        .collect();
    let program = ir::Program {
        package: package.to_string(),
        module: module.to_string(),
        file_name: file_name.to_string(),
        fns,
        main: main.unwrap(),
        structs,
        tuples: g.tuples,
        enums,
        statics,
        arrays: g.arrays,
        slices: g.slices,
        boxes: g.boxes,
        fn_types: g.fn_types,
        refs: g.refs,
        std_base: g.std_base,
    };
    (Some(program), g.diags)
}
