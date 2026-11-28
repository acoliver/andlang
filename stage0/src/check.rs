//! Name resolution, type checking with local inference ([types.infer]),
//! constant evaluation of module-level constants ([items.const]) and
//! lowering to `ir`. Definite assignment and moves are checked afterwards on
//! the IR (`flow.rs`).
//!
//! Inference: unsuffixed integer literals get an inference variable that may
//! only be bound to an integer type (float literals: a float type). Variables
//! are resolved by unification with the types they meet anywhere in the
//! function and default to `i64` / `f64` if nothing constrains them. Ranges
//! of literals are checked after resolution (E0105).

use crate::ast::{self, BinOp, CastKind, ExprKind as A, ItemKind, ParamMode, StrPiece, UnOp};
use crate::consteval::{self, EvalError, Value};
use crate::diag::{Diagnostic, Diagnostics};
use crate::exhaust;
use crate::ir::{
    self, Builtin, CallArg, Conversion, FloatFn, FloatTy, FmtPart, IntTy, Loc, LocalId, LocalKind, LoopId, Ty,
};
use crate::source::{SourceFile, Span};
use std::collections::HashMap;

#[path = "check_data.rs"]
mod data;
#[path = "check_gen.rs"]
mod gen;
#[path = "check_unsafe.rs"]
mod unsafe_;
use gen::{ImplInfo, ParamInfo, TraitInfo};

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

/// `T = i64, U = bool` for messages about an instance.
fn inst_desc(g: &Globals, generics: &[u32], tys: &[Ty]) -> String {
    let parts: Vec<String> = generics
        .iter()
        .zip(tys)
        .map(|(&p, &t)| format!("`{} = {}`", g.params[p as usize].name, g.ty_name(t)))
        .collect();
    parts.join(", ")
}

#[derive(Clone, Copy)]
enum Item {
    Fn(usize),
    Const(usize),
    Struct(u32),
    Static(usize),
    Enum(u32),
    Trait(u32),
}

#[derive(Clone)]
struct SigParam {
    name: String,
    mode: ParamMode,
    ty: Ty,
    span: Span,
}

#[derive(Clone)]
struct Sig {
    /// Includes `self` (first) for methods.
    params: Vec<SigParam>,
    ret: Ty,
    has_self: bool,
}

#[derive(Clone)]
struct FnInfo<'a> {
    decl: &'a ast::FnDecl,
    /// The type of an `impl` block (`Self` for a method declared in a
    /// trait).
    owner: Option<Ty>,
    /// Generic parameters in scope: the impl's or trait's, then the
    /// function's own ([gen.decl]).
    generics: Vec<u32>,
    /// For an instance: its template and the types of `generics`.
    inst: Option<(usize, Vec<Ty>)>,
    /// The trait that declares this method.
    trait_: Option<u32>,
}

impl<'a> FnInfo<'a> {
    fn new(decl: &'a ast::FnDecl, owner: Option<Ty>, generics: Vec<u32>) -> Self {
        FnInfo { decl, owner, generics, inst: None, trait_: None }
    }

    fn kind(&self) -> ir::FnKind {
        if self.inst.is_some() {
            ir::FnKind::Instance
        } else if self.generics.is_empty() {
            ir::FnKind::Normal
        } else {
            ir::FnKind::Template
        }
    }
}

struct VFieldInfo {
    /// Named payload fields (`Circle(radius: f64)`).
    name: Option<String>,
    ty: Ty,
    span: Span,
    /// Declared `ref(static) str`.
    static_ref: bool,
}

struct VariantInfo<'a> {
    name: String,
    span: Span,
    fields: Vec<VFieldInfo>,
    tag: i128,
    tag_expr: Option<&'a ast::Expr>,
}

/// A user enum, or an instance of `Option`/`Result` (`decl` is None).
struct EnumInfo<'a> {
    /// Generic parameters of a template.
    params: Vec<u32>,
    /// Variants resolved.
    resolved: bool,
    decl: Option<&'a ast::EnumDecl>,
    name: String,
    /// Declared `copy` (instances: computed from the arguments).
    copy: bool,
    generic: Option<(ir::Generic, Vec<Ty>)>,
    tag_ty: IntTy,
    /// Declared with a tag type (`enum E: u8`).
    explicit_tag: bool,
    variants: Vec<VariantInfo<'a>>,
    methods: HashMap<String, usize>,
    tag_state: Vec<ConstState>,
    /// The `Drop.drop` implementation (index in `fns`).
    drop_fn: Option<usize>,
}

struct FieldInfo<'a> {
    name: String,
    ty: Ty,
    span: Span,
    default: Option<&'a ast::Expr>,
    /// Declared `ref(static) str`.
    static_ref: bool,
}

struct StructInfo<'a> {
    decl: &'a ast::StructDecl,
    fields: Vec<FieldInfo<'a>>,
    /// Methods and associated functions: name to index in `fns`.
    methods: HashMap<String, usize>,
    /// Evaluation state of each field default.
    defaults: Vec<ConstState>,
    /// The `Drop.drop` implementation (index in `fns`).
    drop_fn: Option<usize>,
    /// Generic parameters of a template.
    params: Vec<u32>,
    /// For an instance of a generic struct: the template and arguments.
    generic: Option<(u32, Vec<Ty>)>,
    /// Field resolution: 0 pending, 1 running, 2 done.
    state: u8,
}

enum ConstState {
    Pending,
    Running,
    Done(Ty, Value),
    Failed,
}

struct Globals<'a> {
    /// Generic parameters of every item ([gen.decl]).
    params: Vec<ParamInfo>,
    /// Generic parameters in scope for type resolution, with what they stand
    /// for (themselves in a template, concrete types in an instance).
    env: Vec<(String, Ty)>,
    traits: Vec<TraitInfo<'a>>,
    /// Where bounds that leave a trait's associated types open may create
    /// parameters for them (`hidden`): a function's own bounds. Elsewhere
    /// the associated types must be given (`Iterator[Item = T]`).
    hidden_ok: bool,
    hidden: Vec<u32>,
    impls: Vec<ImplInfo>,
    /// The prelude's traits by name; the compiler gives some of them
    /// meaning ([trait.builtin]).
    std_traits: HashMap<String, u32>,
    /// Methods of `[T]` written in the standard library (core/stdlib.md).
    slice_methods: HashMap<String, usize>,
    /// Where the prelude's spans start.
    std_base: usize,
    /// Interned instances of generic structs.
    struct_ids: HashMap<(u32, Vec<Ty>), u32>,
    /// The standard `List` struct: indexed, sliced and iterated like a
    /// slice (its first two fields are the data pointer and the length).
    list_tpl: Option<u32>,
    /// The names as the standard library sees them: user items shadow
    /// prelude items for user code only ([std.prelude]). `items` holds the
    /// view of the code being resolved; `other_items` the other one.
    other_items: HashMap<String, Item>,
    in_std: bool,
    /// `impl[..] Drop for S[..]` of generic structs: (template, drop
    /// function, the impl's type, the impl's parameters).
    generic_drops: Vec<(u32, usize, Ty, Vec<u32>)>,
    /// Instances of generic functions.
    fn_instances: HashMap<(usize, Vec<Ty>), usize>,
    src: &'a SourceFile,
    items: HashMap<String, Item>,
    fns: Vec<FnInfo<'a>>,
    sigs: Vec<Sig>,
    consts: Vec<&'a ast::ConstDecl>,
    const_state: Vec<ConstState>,
    structs: Vec<StructInfo<'a>>,
    statics: Vec<&'a ast::StaticDecl>,
    static_state: Vec<ConstState>,
    /// Interned tuple types ([types.tuple]); entries created during
    /// inference may contain inference variables and are re-interned once
    /// resolved.
    tuples: Vec<Vec<Ty>>,
    tuple_ids: HashMap<Vec<Ty>, u32>,
    enums: Vec<EnumInfo<'a>>,
    /// Interned `Option`/`Result` instances.
    enum_ids: HashMap<(ir::Generic, Vec<Ty>), u32>,
    /// Interned `[T; N]`, `[T]` and `Box[T]` types (like tuples).
    arrays: Vec<(Ty, u64)>,
    array_ids: HashMap<(Ty, u64), u32>,
    slices: Vec<Ty>,
    slice_ids: HashMap<Ty, u32>,
    boxes: Vec<Ty>,
    fn_types: Vec<ir::FnTy>,
    fn_type_ids: HashMap<ir::FnTy, u32>,
    refs: Vec<(Ty, bool)>,
    ref_ids: HashMap<(Ty, bool), u32>,
    box_ids: HashMap<Ty, u32>,
    diags: Diagnostics,
}

/// Whether evaluation of a compile-time value is for a constant, a static
/// or a field default (for messages).
#[derive(Clone, Copy)]
enum ConstKind {
    Const,
    Static,
    Default,
    Tag,
}

impl<'a> Globals<'a> {
    /// The `Option`/`Result` instance with these type arguments.
    fn instance(&mut self, g: ir::Generic, args: Vec<Ty>) -> Ty {
        if let ir::Generic::User(tpl) = g {
            return self.enum_instance(tpl, args);
        }
        if let Some(&id) = self.enum_ids.get(&(g, args.clone())) {
            return Ty::Enum(id);
        }
        let v = |name: &str, tag: i128, fields: Vec<Ty>| VariantInfo {
            name: name.into(),
            span: Span::new(0, 0),
            fields: fields
                .into_iter()
                .map(|ty| VFieldInfo { name: None, ty, span: Span::new(0, 0), static_ref: false })
                .collect(),
            tag,
            tag_expr: None,
        };
        let variants = match g {
            ir::Generic::Option => vec![v("None", 0, vec![]), v("Some", 1, vec![args[0]])],
            ir::Generic::Result => vec![v("Ok", 0, vec![args[0]]), v("Err", 1, vec![args[1]])],
            ir::Generic::User(_) => unreachable!("handled by enum_instance"),
        };
        let id = self.enums.len() as u32;
        self.enums.push(EnumInfo {
            params: Vec::new(),
            resolved: true,
            decl: None,
            name: generic_name(g).into(),
            copy: false,
            generic: Some((g, args.clone())),
            tag_ty: IntTy::U8,
            explicit_tag: false,
            variants,
            methods: HashMap::new(),
            tag_state: Vec::new(),
            drop_fn: None,
        });
        self.enum_ids.insert((g, args), id);
        Ty::Enum(id)
    }

    /// Whether a type contains no inference variables or errors.
    fn concrete(&self, t: Ty) -> bool {
        match t {
            Ty::Infer(_) | Ty::Error => false,
            Ty::Tuple(id) => self.tuples[id as usize].iter().all(|&e| self.concrete(e)),
            Ty::Array(a) => self.concrete(self.arrays[a as usize].0),
            Ty::Slice(s) => self.concrete(self.slices[s as usize]),
            Ty::Boxed(b) => self.concrete(self.boxes[b as usize]),
            Ty::Fn(f) => {
                let ft = &self.fn_types[f as usize];
                self.concrete(ft.ret) && ft.params.iter().all(|&(_, t)| self.concrete(t))
            }
            Ty::Ref(r) | Ty::Ptr(r) => self.concrete(self.refs[r as usize].0),
            Ty::Enum(e) => self.enums[e as usize]
                .generic
                .as_ref()
                .is_none_or(|(_, args)| args.iter().all(|&a| self.concrete(a))),
            Ty::Struct(s) => self.structs[s as usize]
                .generic
                .as_ref()
                .is_none_or(|(_, args)| args.iter().all(|&a| self.concrete(a))),
            _ => true,
        }
    }

    fn methods(&self, t: Ty) -> Option<&HashMap<String, usize>> {
        match t {
            Ty::Struct(s) => Some(&self.structs[s as usize].methods),
            Ty::Enum(e) => Some(&self.enums[e as usize].methods),
            Ty::Slice(_) => Some(&self.slice_methods),
            _ => None,
        }
    }

    fn methods_mut(&mut self, t: Ty) -> &mut HashMap<String, usize> {
        match t {
            Ty::Struct(s) => &mut self.structs[s as usize].methods,
            Ty::Enum(e) => &mut self.enums[e as usize].methods,
            Ty::Slice(_) => &mut self.slice_methods,
            _ => unreachable!("methods of a non-nominal type"),
        }
    }

    /// Resolves the tag type and variant fields of user enum `eid`.
    fn resolve_enum(&mut self, eid: usize) {
        let prev = match self.enums[eid].decl {
            Some(d) => self.view_for(d.name.span),
            None => self.in_std,
        };
        self.resolve_enum_view(eid);
        self.set_view(prev);
    }

    fn resolve_enum_view(&mut self, eid: usize) {
        if self.enums[eid].resolved {
            return;
        }
        self.enums[eid].resolved = true;
        let params = self.enums[eid].params.clone();
        let mark = self.push_env(&params, None);
        self.resolve_enum_inner(eid);
        self.pop_env(mark);
        let decl = self.enums[eid].decl.unwrap();
        for (&p, gp) in params.iter().zip(&decl.generics) {
            if !self.enums[eid].variants.iter().any(|v| v.fields.iter().any(|f| self.param_in(f.ty, p))) {
                let msg =
                    format!("the generic parameter `{}` is not used by `{}`", gp.name.name, decl.name.name);
                self.diags.push(
                    Diagnostic::error("E0701", gp.name.span, msg)
                        .with_help("use it in a variant, or remove it"),
                );
            }
        }
    }

    #[allow(clippy::excessive_nesting)] // size debt: split this function
    fn resolve_enum_inner(&mut self, eid: usize) {
        let decl = self.enums[eid].decl.unwrap();
        let self_ty = Some(Ty::Enum(eid as u32));
        if let Some(t) = &decl.tag_ty {
            match self.resolve_type(t, None) {
                Ty::Int(it) => self.enums[eid].tag_ty = it,
                Ty::Error => {}
                other => {
                    let msg = format!(
                        "the tag type of an enum must be an integer type, not `{}`",
                        self.ty_name(other)
                    );
                    self.diags.push(Diagnostic::error("E0401", t.span(), msg));
                }
            }
        } else {
            let n = decl.variants.len();
            self.enums[eid].tag_ty = if n <= 256 {
                IntTy::U8
            } else if n <= 65536 {
                IntTy::U16
            } else {
                IntTy::U32
            };
        }
        let mut variants: Vec<VariantInfo<'a>> = Vec::new();
        for v in &decl.variants {
            if variants.iter().any(|x| x.name == v.name.name) {
                self.diags.push(Diagnostic::error(
                    "E0301",
                    v.name.span,
                    format!("the variant `{}` is defined more than once", v.name.name),
                ));
                continue;
            }
            let mut fields: Vec<VFieldInfo> = Vec::new();
            for f in v.fields.iter().flatten() {
                if let Some(n) = &f.name {
                    if fields.iter().any(|x| x.name.as_deref() == Some(n.name.as_str())) {
                        self.diags.push(Diagnostic::error(
                            "E0412",
                            n.span,
                            format!("the field `{}` is declared more than once", n.name),
                        ));
                        continue;
                    }
                }
                let (ty, static_ref) = self.field_type(&f.ty, self_ty);
                let span = f.name.as_ref().map(|n| n.span).unwrap_or(f.ty.span());
                fields.push(VFieldInfo {
                    name: f.name.as_ref().map(|n| n.name.clone()),
                    ty,
                    span,
                    static_ref,
                });
            }
            variants.push(VariantInfo {
                name: v.name.name.clone(),
                span: v.name.span,
                fields,
                tag: 0,
                tag_expr: v.tag.as_ref(),
            });
        }
        self.enums[eid].tag_state = variants.iter().map(|_| ConstState::Pending).collect();
        self.enums[eid].variants = variants;
    }

    /// Computes the tags of user enum `eid` ([items.enum]).
    fn enum_tags(&mut self, eid: usize) {
        let prev = match self.enums[eid].decl {
            Some(d) => self.view_for(d.name.span),
            None => self.in_std,
        };
        self.enum_tags_view(eid);
        self.set_view(prev);
    }

    fn enum_tags_view(&mut self, eid: usize) {
        let info = &self.enums[eid];
        let (explicit, tag_ty, ename) = (info.explicit_tag, info.tag_ty, info.name.clone());
        let payloads = info.variants.iter().any(|v| !v.fields.is_empty());
        let mut next: i128 = 0;
        let mut seen: Vec<(i128, String)> = Vec::new();
        for v in 0..self.enums[eid].variants.len() {
            let (vname, vspan, texpr) = {
                let x = &self.enums[eid].variants[v];
                (x.name.clone(), x.span, x.tag_expr)
            };
            let tag = match texpr {
                Some(e) if !explicit || payloads => {
                    let help = if payloads {
                        "tag values are only allowed in enums without payloads".to_string()
                    } else {
                        format!("give the enum a tag type: `enum {}: u8 {{ ... }}`", ename)
                    };
                    self.diags.push(
                        Diagnostic::error(
                            "E0414",
                            e.span,
                            format!("the variant `{}` has an explicit tag value", vname),
                        )
                        .with_help(help),
                    );
                    next
                }
                Some(e) => {
                    let id = ast::Ident { name: vname.clone(), span: vspan };
                    match self.eval_item(ConstKind::Tag, eid << 16 | v, &id, None, e, Some(Ty::Int(tag_ty))) {
                        Some((_, Value::Int(x))) => x,
                        _ => next,
                    }
                }
                None => {
                    if next > tag_ty.max() {
                        self.diags.push(Diagnostic::error(
                            "E0105",
                            vspan,
                            format!(
                                "the tag `{}` of the variant `{}` does not fit in `{}`",
                                next,
                                vname,
                                tag_ty.name()
                            ),
                        ));
                    }
                    next
                }
            };
            if let Some((_, other)) = seen.iter().find(|(t, _)| *t == tag) {
                self.diags.push(Diagnostic::error(
                    "E0413",
                    vspan,
                    format!("the variants `{}` and `{}` both have the tag {}", other, vname, tag),
                ));
            }
            seen.push((tag, vname));
            self.enums[eid].variants[v].tag = tag;
            next = tag + 1;
        }
    }

    fn intern_array(&mut self, elem: Ty, n: u64) -> Ty {
        if let Some(&id) = self.array_ids.get(&(elem, n)) {
            return Ty::Array(id);
        }
        let id = self.arrays.len() as u32;
        self.arrays.push((elem, n));
        self.array_ids.insert((elem, n), id);
        Ty::Array(id)
    }

    fn intern_slice(&mut self, elem: Ty) -> Ty {
        if let Some(&id) = self.slice_ids.get(&elem) {
            return Ty::Slice(id);
        }
        let id = self.slices.len() as u32;
        self.slices.push(elem);
        self.slice_ids.insert(elem, id);
        Ty::Slice(id)
    }

    pub(super) fn intern_ref(&mut self, t: Ty, mutable: bool) -> Ty {
        Ty::Ref(self.pointer_id(t, mutable))
    }

    /// `*T` / `*mut T` ([unsafe.ptr]).
    pub(super) fn intern_ptr(&mut self, t: Ty, mutable: bool) -> Ty {
        Ty::Ptr(self.pointer_id(t, mutable))
    }

    fn pointer_id(&mut self, t: Ty, mutable: bool) -> u32 {
        if let Some(&id) = self.ref_ids.get(&(t, mutable)) {
            return id;
        }
        let id = self.refs.len() as u32;
        self.refs.push((t, mutable));
        self.ref_ids.insert((t, mutable), id);
        id
    }

    fn intern_fn(&mut self, f: ir::FnTy) -> Ty {
        if let Some(&id) = self.fn_type_ids.get(&f) {
            return Ty::Fn(id);
        }
        let id = self.fn_types.len() as u32;
        self.fn_types.push(f.clone());
        self.fn_type_ids.insert(f, id);
        Ty::Fn(id)
    }

    fn intern_box(&mut self, inner: Ty) -> Ty {
        if let Some(&id) = self.box_ids.get(&inner) {
            return Ty::Boxed(id);
        }
        let id = self.boxes.len() as u32;
        self.boxes.push(inner);
        self.box_ids.insert(inner, id);
        Ty::Boxed(id)
    }

    /// Whether values of `t` hold borrows ([own.scoped.types]).
    fn is_scoped(&self, t: Ty) -> bool {
        match t {
            Ty::Str | Ty::Slice(_) | Ty::Fn(_) | Ty::Ref(_) => true,
            // An instance of a generic type is scoped if its arguments are
            // ([own.scoped.types]: aggregates containing scoped values).
            Ty::Struct(s) => {
                let info = &self.structs[s as usize];
                info.decl.scoped
                    || info.generic.as_ref().is_some_and(|(_, a)| a.iter().any(|&x| self.is_scoped(x)))
            }
            Ty::Enum(e) => {
                let info = &self.enums[e as usize];
                info.decl.is_some_and(|d| d.scoped)
                    || info.generic.as_ref().is_some_and(|(_, a)| a.iter().any(|&x| self.is_scoped(x)))
            }
            Ty::Tuple(id) => self.tuples[id as usize].iter().any(|&e| self.is_scoped(e)),
            Ty::Array(a) => self.is_scoped(self.arrays[a as usize].0),
            _ => false,
        }
    }

    /// The type of a struct field or variant payload field, and whether it
    /// is declared `ref(static) str`.
    fn field_type(&mut self, t: &ast::TypeExpr, self_ty: Option<Ty>) -> (Ty, bool) {
        if let ast::TypeExpr::StaticRef(inner, span) = t {
            let ty = self.resolve_type(inner, self_ty);
            if !matches!(ty, Ty::Str | Ty::Error) {
                self.diags.push(Diagnostic::error(
                    "E0200",
                    *span,
                    "only `ref(static) str` is supported as a static borrow by stage0",
                ));
                return (Ty::Error, false);
            }
            return (ty, true);
        }
        (self.resolve_type(t, self_ty), false)
    }

    /// `impl Drop for T { fn drop(mut self) { ... } }` ([own.drop]).
    fn drop_impl(&mut self, imp: &'a ast::ImplDecl, owner: Ty, self_ty: Ty, params: Vec<u32>) {
        let tname = self.ty_name(owner);
        let ok = imp.fns.len() == 1
            && imp.fns[0].name.name == "drop"
            && imp.fns[0].params.is_empty()
            && imp.fns[0].ret.is_none()
            && matches!(imp.fns[0].self_param, Some((ParamMode::Mut, _)));
        if !ok {
            self.diags.push(
                Diagnostic::error(
                    "E0401",
                    imp.self_ty.span(),
                    format!("`impl Drop for {}` must define exactly `fn drop(mut self)`", tname),
                )
                .with_help("`drop` takes `mut self` and returns nothing"),
            );
            return;
        }
        let (copy, existing) = match owner {
            Ty::Struct(s) => (self.structs[s as usize].decl.copy, self.structs[s as usize].drop_fn),
            Ty::Enum(e) => (self.enums[e as usize].copy, self.enums[e as usize].drop_fn),
            _ => unreachable!(),
        };
        if copy {
            self.diags.push(
                Diagnostic::error(
                    "E0502",
                    imp.self_ty.span(),
                    format!("`{}` is a `copy` type, so it cannot implement `Drop`", tname),
                )
                .with_help("copy types are duplicated bit for bit and have no destructor; remove `copy`"),
            );
            return;
        }
        if existing.is_some() {
            self.diags.push(Diagnostic::error(
                "E0301",
                imp.self_ty.span(),
                format!("`Drop` is implemented more than once for `{}`", tname),
            ));
            return;
        }
        let generic = !params.is_empty();
        self.fns.push(FnInfo::new(&imp.fns[0], Some(self_ty), params.clone()));
        let idx = self.fns.len() - 1;
        if let (true, Ty::Struct(s)) = (generic, owner) {
            self.generic_drops.push((s, idx, self_ty, params));
        }
        match owner {
            Ty::Struct(s) => self.structs[s as usize].drop_fn = Some(idx),
            Ty::Enum(e) => self.enums[e as usize].drop_fn = Some(idx),
            _ => unreachable!(),
        }
    }

    /// The generic parameters of the struct or enum named `name`.
    fn item_params(&self, name: &str) -> Vec<u32> {
        match self.items.get(name) {
            Some(Item::Struct(s)) => self.structs[*s as usize].params.clone(),
            Some(Item::Enum(e)) => self.enums[*e as usize].params.clone(),
            _ => Vec::new(),
        }
    }

    fn intern_tuple(&mut self, elems: Vec<Ty>) -> Ty {
        if let Some(&id) = self.tuple_ids.get(&elems) {
            return Ty::Tuple(id);
        }
        let id = self.tuples.len() as u32;
        self.tuples.push(elems.clone());
        self.tuple_ids.insert(elems, id);
        Ty::Tuple(id)
    }

    fn is_copy(&self, t: Ty) -> bool {
        self.is_copy_with(t, false)
    }

    /// `params_copy`: count type parameters as copy (checking that a `copy`
    /// generic type's fields are copy whenever its arguments are).
    fn is_copy_with(&self, t: Ty, params_copy: bool) -> bool {
        let all = |args: &[Ty]| args.iter().all(|&a| self.is_copy_with(a, params_copy));
        match t {
            // An instance of a `copy` generic type is copy if its arguments
            // are ([own.copy]).
            Ty::Struct(s) => {
                let info = &self.structs[s as usize];
                // The library's handles (`Id[T]`) are copy whatever `T` is.
                let phantom = self.is_std(info.decl.name.span) && info.decl.name.name == "Id";
                info.decl.copy && (phantom || info.generic.as_ref().is_none_or(|(_, a)| all(a)))
            }
            Ty::Enum(e) => match &self.enums[e as usize].generic {
                Some((ir::Generic::User(tpl), args)) => self.enums[*tpl as usize].copy && all(args),
                Some((_, args)) => all(args),
                None => self.enums[e as usize].copy,
            },
            Ty::Tuple(t) => all(&self.tuples[t as usize]),
            Ty::Array(a) => self.is_copy_with(self.arrays[a as usize].0, params_copy),
            Ty::Param(_) => params_copy,
            Ty::Ref(r) => !self.refs[r as usize].1,
            Ty::String | Ty::Boxed(_) => false,
            _ => true,
        }
    }

    fn ty_name(&self, t: Ty) -> String {
        match t {
            Ty::Param(p) => self.params[p as usize].name.clone(),
            Ty::Struct(s) => match &self.structs[s as usize].generic {
                Some((_, args)) => {
                    let args: Vec<String> = args.iter().map(|&a| self.ty_name(a)).collect();
                    format!("{}[{}]", self.structs[s as usize].decl.name.name, args.join(", "))
                }
                None => self.structs[s as usize].decl.name.name.clone(),
            },
            Ty::Enum(e) => match &self.enums[e as usize].generic {
                Some((g, args)) => {
                    let args: Vec<String> = args.iter().map(|&a| self.ty_name(a)).collect();
                    let base = match g {
                        ir::Generic::User(tpl) => self.enums[*tpl as usize].name.clone(),
                        _ => generic_name(*g).to_string(),
                    };
                    format!("{}[{}]", base, args.join(", "))
                }
                None => self.enums[e as usize].name.clone(),
            },
            Ty::Tuple(t) => {
                let elems: Vec<String> = self.tuples[t as usize].iter().map(|&e| self.ty_name(e)).collect();
                format!("({})", elems.join(", "))
            }
            Ty::Array(a) => {
                let (e, n) = self.arrays[a as usize];
                format!("[{}; {}]", self.ty_name(e), n)
            }
            Ty::Slice(s) => format!("[{}]", self.ty_name(self.slices[s as usize])),
            Ty::Boxed(b) => format!("Box[{}]", self.ty_name(self.boxes[b as usize])),
            Ty::Fn(f) => ir::fn_ty_name(&self.fn_types[f as usize], &|t| self.ty_name(t)),
            Ty::Ref(r) => {
                let (t, m) = self.refs[r as usize];
                format!("{}ref {}", if m { "mut " } else { "" }, self.ty_name(t))
            }
            Ty::Ptr(r) => {
                let (t, m) = self.refs[r as usize];
                format!("*{}{}", if m { "mut " } else { "" }, self.ty_name(t))
            }
            t => t.name().to_string(),
        }
    }

    /// Whether a value of type `t` contains (by value) a value of the
    /// struct or enum type `target`.
    fn contains(&self, t: Ty, target: Ty, seen: &mut Vec<Ty>) -> bool {
        let children: Vec<Ty> = match t {
            Ty::Struct(s) => self.structs[s as usize].fields.iter().map(|f| f.ty).collect(),
            Ty::Enum(e) => {
                self.enums[e as usize].variants.iter().flat_map(|v| v.fields.iter().map(|f| f.ty)).collect()
            }
            Ty::Tuple(id) => self.tuples[id as usize].clone(),
            // Elements are stored inline; a box or a slice is a pointer.
            Ty::Array(a) => vec![self.arrays[a as usize].0],
            _ => return false,
        };
        if seen.contains(&t) {
            return false;
        }
        seen.push(t);
        children.into_iter().any(|c| c == target || self.contains(c, target, seen))
    }

    #[allow(clippy::excessive_nesting, clippy::too_many_lines)] // size debt: split this function
    fn resolve_type(&mut self, t: &ast::TypeExpr, self_ty: Option<Ty>) -> Ty {
        match t {
            ast::TypeExpr::Unit(_) => Ty::Unit,
            ast::TypeExpr::Array(elem, len, span) => {
                let e = self.resolve_type(elem, self_ty);
                let n = match len {
                    ast::ArrayLen::Lit(n) => *n,
                    ast::ArrayLen::Name(id) => match self.items.get(&id.name).copied() {
                        Some(Item::Const(i)) => match self.eval_const(i) {
                            Some((Ty::Int(_), Value::Int(v))) if v >= 0 && v <= u32::MAX as i128 => v as u64,
                            Some((Ty::Int(_), Value::Int(_))) => {
                                self.diags.push(Diagnostic::error(
                                    "E0105",
                                    id.span,
                                    format!("the array length `{}` is out of range", id.name),
                                ));
                                return Ty::Error;
                            }
                            None => return Ty::Error,
                            Some((t, _)) => {
                                let msg = format!(
                                    "an array length must be an integer constant, but `{}` has type `{}`",
                                    id.name,
                                    self.ty_name(t)
                                );
                                self.diags.push(Diagnostic::error("E0401", id.span, msg));
                                return Ty::Error;
                            }
                        },
                        _ => {
                            self.diags.push(Diagnostic::error(
                                "E0305",
                                id.span,
                                format!("unknown constant `{}`", id.name),
                            ));
                            return Ty::Error;
                        }
                    },
                    ast::ArrayLen::Other => return Ty::Error,
                };
                if n > u32::MAX as u64 {
                    self.diags.push(Diagnostic::error("E0105", *span, "the array length is too large"));
                    return Ty::Error;
                }
                if e == Ty::Error {
                    return Ty::Error;
                }
                self.intern_array(e, n)
            }
            ast::TypeExpr::Slice(elem, _) => {
                let e = self.resolve_type(elem, self_ty);
                if e == Ty::Error {
                    return Ty::Error;
                }
                self.intern_slice(e)
            }
            ast::TypeExpr::Ref(mutable, inner, _) => {
                let t = self.resolve_type(inner, self_ty);
                if t == Ty::Error {
                    return Ty::Error;
                }
                self.intern_ref(t, *mutable)
            }
            ast::TypeExpr::Fn(params, ret, _) => {
                let params = params.iter().map(|(m, t)| (*m, self.resolve_type(t, self_ty))).collect();
                let ret = match ret {
                    Some(r) => self.resolve_type(r, self_ty),
                    None => Ty::Unit,
                };
                self.intern_fn(ir::FnTy { params, ret })
            }
            ast::TypeExpr::Ptr(mutable, inner, _) => {
                let t = self.resolve_type(inner, self_ty);
                if t == Ty::Error {
                    return Ty::Error;
                }
                self.intern_ptr(t, *mutable)
            }
            ast::TypeExpr::Assoc(_, _, span) => {
                self.diags.push(Diagnostic::error(
                    "E0401",
                    *span,
                    "`Name = T` is only allowed in the arguments of a trait bound",
                ));
                Ty::Error
            }
            ast::TypeExpr::StaticRef(_, span) => {
                self.diags.push(Diagnostic::error(
                    "E0200",
                    *span,
                    "`ref(static) str` is only supported as the type of a struct or variant field by stage0",
                ));
                Ty::Error
            }
            ast::TypeExpr::Optional(inner, _) => {
                let t = self.resolve_type(inner, self_ty);
                self.instance(ir::Generic::Option, vec![t])
            }
            ast::TypeExpr::Generic(path, args, span) => {
                let name: Vec<&str> = path.iter().map(|i| i.name.as_str()).collect();
                let tys: Vec<Ty> = args.iter().map(|a| self.resolve_type(a, self_ty)).collect();
                if name.as_slice() == ["Box"] {
                    if tys.len() != 1 {
                        self.diags.push(Diagnostic::error("E0402", *span, "`Box` takes 1 type argument"));
                        return Ty::Error;
                    }
                    if tys[0] == Ty::Error {
                        return Ty::Error;
                    }
                    if self.is_scoped(tys[0]) {
                        let msg = format!("`Box` cannot hold `{}`, which borrows", self.ty_name(tys[0]));
                        self.diags.push(Diagnostic::error("E0611", *span, msg).with_help(
                            "a box owns its contents and may outlive any borrow; box an owned type such as `String`",
                        ));
                        return Ty::Error;
                    }
                    return self.intern_box(tys[0]);
                }
                if let [n] = name.as_slice() {
                    let params = self.item_params(n);
                    if !params.is_empty() {
                        if tys.len() != params.len() {
                            let msg = format!(
                                "`{}` takes {} type argument{} but {} {} given",
                                n,
                                params.len(),
                                if params.len() == 1 { "" } else { "s" },
                                tys.len(),
                                if tys.len() == 1 { "was" } else { "were" }
                            );
                            self.diags.push(Diagnostic::error("E0402", *span, msg));
                            return Ty::Error;
                        }
                        if tys.contains(&Ty::Error) {
                            return Ty::Error;
                        }
                        return match self.items.get(*n).copied() {
                            Some(Item::Struct(s)) => self.struct_instance(s, tys),
                            Some(Item::Enum(e)) => self.enum_instance(e, tys),
                            _ => unreachable!(),
                        };
                    }
                }
                let (g, n) = match name.as_slice() {
                    ["Option"] => (ir::Generic::Option, 1),
                    ["Result"] => (ir::Generic::Result, 2),
                    [n] if self.items.contains_key(*n) => {
                        self.diags.push(Diagnostic::error("E0401", *span, format!("`{}` is not generic", n)));
                        return Ty::Error;
                    }
                    [n] => {
                        self.diags.push(Diagnostic::error("E0305", *span, format!("unknown type `{}`", n)));
                        return Ty::Error;
                    }
                    _ => {
                        let d = Diagnostic::error(
                            "E0200",
                            *span,
                            format!("the generic type `{}` is not yet supported by stage0", name.join(".")),
                        )
                        .with_help("stage0 has no modules yet; name the type without a path");
                        self.diags.push(d);
                        return Ty::Error;
                    }
                };
                if tys.len() != n {
                    let msg = format!(
                        "`{}` takes {} type argument{} but {} {} given",
                        name[0],
                        n,
                        if n == 1 { "" } else { "s" },
                        tys.len(),
                        if tys.len() == 1 { "was" } else { "were" }
                    );
                    self.diags.push(Diagnostic::error("E0402", *span, msg));
                    return Ty::Error;
                }
                self.instance(g, tys)
            }
            ast::TypeExpr::Tuple(elems, _) => {
                let tys = elems.iter().map(|e| self.resolve_type(e, self_ty)).collect();
                self.intern_tuple(tys)
            }
            ast::TypeExpr::Path(path, span) => {
                if path.len() == 1 {
                    let name = path[0].name.as_str();
                    if let Some(t) = self.env_lookup(name) {
                        return t;
                    }
                    if let Some(it) = IntTy::from_name(name) {
                        return Ty::Int(it);
                    }
                    match name {
                        "f32" => return Ty::Float(FloatTy::F32),
                        "f64" => return Ty::Float(FloatTy::F64),
                        "bool" => return Ty::Bool,
                        "str" => return Ty::Str,
                        "Never" => return Ty::Never,
                        "Self" => {
                            if let Some(t) = self_ty {
                                return t;
                            }
                            self.diags.push(
                                Diagnostic::error("E0305", *span, "unknown type `Self`")
                                    .with_help("`Self` names the type of an `impl` block"),
                            );
                            return Ty::Error;
                        }
                        "i128" | "u128" => {
                            self.diags.push(Diagnostic::error(
                                "E0200",
                                *span,
                                "128-bit integers are not yet supported by stage0",
                            ));
                            return Ty::Error;
                        }
                        "String" => return Ty::String,
                        "Formatter" => return Ty::Formatter,
                        "char" => return Ty::Char,
                        "Box" => {
                            self.diags.push(Diagnostic::error(
                                "E0402",
                                *span,
                                "`Box` needs a type argument: `Box[T]`",
                            ));
                            return Ty::Error;
                        }
                        _ => {}
                    }
                    match self.items.get(name).copied() {
                        Some(Item::Struct(s)) | Some(Item::Enum(s)) if !self.item_params(name).is_empty() => {
                            let n = self.item_params(name).len();
                            let msg = format!(
                                "`{}` needs {} type argument{}",
                                name,
                                n,
                                if n == 1 { "" } else { "s" }
                            );
                            let _ = s;
                            self.diags.push(Diagnostic::error("E0402", *span, msg));
                            return Ty::Error;
                        }
                        Some(Item::Struct(s)) => return Ty::Struct(s),
                        Some(Item::Enum(e)) => return Ty::Enum(e),
                        Some(Item::Trait(_)) => {
                            let msg = format!("`{}` is a trait, not a type", name);
                            self.diags.push(Diagnostic::error("E0401", *span, msg).with_help(
                                "use a generic parameter bounded by the trait: `fn f[T: Trait](x: T)`; trait objects (`dyn`) are not in the core profile",
                            ));
                            return Ty::Error;
                        }
                        _ => {}
                    }
                    if name == "Option" || name == "Result" {
                        let args = if name == "Option" { "T" } else { "T, E" };
                        self.diags.push(Diagnostic::error(
                            "E0402",
                            *span,
                            format!("`{}` needs type arguments: `{}[{}]`", name, name, args),
                        ));
                        return Ty::Error;
                    }
                }
                if path.len() == 2 {
                    let base = match path[0].name.as_str() {
                        "Self" => self_ty.or_else(|| self.env_lookup("Self")),
                        n => self.env_lookup(n),
                    };
                    if let Some(b) = base {
                        return self.assoc_type(b, &path[1], *span);
                    }
                }
                let name: Vec<&str> = path.iter().map(|i| i.name.as_str()).collect();
                self.diags.push(Diagnostic::error(
                    "E0305",
                    *span,
                    format!("unknown type `{}`", name.join(".")),
                ));
                Ty::Error
            }
        }
    }

    /// Evaluates constant `i` (once), detecting cycles. Returns its type and
    /// value, or None if it is erroneous (already reported).
    fn eval_const(&mut self, i: usize) -> Option<(Ty, Value)> {
        let decl = self.consts[i];
        self.eval_item(ConstKind::Const, i, &decl.name, decl.ty.as_ref(), &decl.value, None)
    }

    fn eval_static(&mut self, i: usize) -> Option<(Ty, Value)> {
        let decl = self.statics[i];
        self.eval_item(ConstKind::Static, i, &decl.name, Some(&decl.ty), &decl.value, None)
    }

    /// The default of field `f` of struct `sid`, if it has one.
    fn field_default(&mut self, sid: u32, f: usize) -> Option<(Ty, Value)> {
        let info = &self.structs[sid as usize].fields[f];
        let expr = info.default?;
        let (name, ty) = (ast::Ident { name: info.name.clone(), span: info.span }, info.ty);
        self.eval_item(ConstKind::Default, (sid as usize) << 16 | f, &name, None, expr, Some(ty))
    }

    fn state(&mut self, kind: ConstKind, i: usize) -> &mut ConstState {
        match kind {
            ConstKind::Const => &mut self.const_state[i],
            ConstKind::Static => &mut self.static_state[i],
            ConstKind::Default => &mut self.structs[i >> 16].defaults[i & 0xffff],
            ConstKind::Tag => &mut self.enums[i >> 16].tag_state[i & 0xffff],
        }
    }

    #[allow(clippy::too_many_arguments)]
    fn eval_item(
        &mut self,
        kind: ConstKind,
        i: usize,
        name: &ast::Ident,
        ty_expr: Option<&ast::TypeExpr>,
        value: &ast::Expr,
        known_ty: Option<Ty>,
    ) -> Option<(Ty, Value)> {
        let what = match kind {
            ConstKind::Const => format!("the constant `{}`", name.name),
            ConstKind::Static => format!("the static `{}`", name.name),
            ConstKind::Default => format!("the default of the field `{}`", name.name),
            ConstKind::Tag => format!("the tag of the variant `{}`", name.name),
        };
        match self.state(kind, i) {
            ConstState::Done(t, v) => return Some((*t, v.clone())),
            ConstState::Failed => return None,
            ConstState::Running => {
                self.diags.push(Diagnostic::error("E1003", name.span, format!("{} depends on itself", what)));
                *self.state(kind, i) = ConstState::Failed;
                return None;
            }
            ConstState::Pending => {}
        }
        *self.state(kind, i) = ConstState::Running;
        let ty = match (known_ty, ty_expr) {
            (Some(t), _) => t,
            (None, Some(t)) => self.resolve_type(t, None),
            (None, None) => {
                self.diags.push(
                    Diagnostic::error("E0404", name.span, format!("{} needs a type annotation", what))
                        .with_help(format!("write `const {}: i64 = ...`", name.name)),
                );
                Ty::Error
            }
        };
        let errors_before = self.diags.error_count();
        let mut c = FnChecker::new(self, Ty::Unit, true);
        c.scopes.push(Vec::new());
        let mut e = c.expr(value);
        c.coerce(e.ty, ty, value.span, "expected");
        c.zonk(&mut e);
        let ok = self.diags.error_count() == errors_before && ty != Ty::Error;
        if matches!(self.state(kind, i), ConstState::Failed) || !ok {
            *self.state(kind, i) = ConstState::Failed;
            return None;
        }
        match consteval::eval(&e) {
            Ok(v) => {
                *self.state(kind, i) = ConstState::Done(ty, v.clone());
                Some((ty, v))
            }
            Err(err) => {
                let d = match err {
                    EvalError::Panic(msg, span) => {
                        Diagnostic::error("E1002", span, format!("evaluating {} would panic: {}", what, msg))
                    }
                    EvalError::NotConstant(span) => Diagnostic::error(
                        "E1004",
                        span,
                        "not a constant expression: constants may use literals, other constants, operators, `as` and struct and tuple values",
                    ),
                };
                self.diags.push(d);
                *self.state(kind, i) = ConstState::Failed;
                None
            }
        }
    }
}

/// The receiver of a method call: a place (borrowed, mutably borrowed or
/// moved according to the method's `self` mode) or a temporary value.
enum Recv {
    Place(ir::Place, Ty),
    Value(ir::Expr),
}

#[derive(Clone, Copy, PartialEq, Eq, Debug)]
enum Class {
    Any,
    /// Integer or float (an operand of arithmetic whose type is unknown).
    Num,
    Int,
    Float,
}

struct Var {
    binding: Option<Ty>,
    class: Class,
}

struct LocalInfo {
    name: String,
    ty: Ty,
    kind: LocalKind,
    decl: Span,
    pattern: bool,
}

struct LoopCtx {
    label: Option<String>,
    id: LoopId,
    /// `loop` (as opposed to `while`/`for`): `break` may carry a value.
    is_loop: bool,
    break_ty: Ty,
    has_break: bool,
}

struct FnChecker<'g, 'a> {
    g: &'g mut Globals<'a>,
    vars: Vec<Var>,
    locals: Vec<LocalInfo>,
    scopes: Vec<Vec<LocalId>>,
    loops: Vec<LoopCtx>,
    n_loops: usize,
    ret: Ty,
    /// Checking a constant initializer: no locals, no calls.
    const_ctx: bool,
    /// The type of the enclosing `impl` block (`Self`).
    self_ty: Option<Ty>,
    /// Names bound by `is` tests whose scope has ended (for E0310).
    cond_names: Vec<String>,
    /// Types of `None`-like values already reported as not inferred
    /// (E0404), so the local they initialize is not reported again.
    uninferred: Vec<Ty>,
    /// Inside a `defer` block: the loop stack depth at its start (jumps to
    /// outer loops, `return` and `?` are E0460).
    defer_barrier: Option<usize>,
    /// The closures being checked, innermost last: the first local
    /// declared in each, and the outer locals it captures (`true`:
    /// assigned or mutably borrowed).
    closures: std::cell::RefCell<Vec<ClosureScope>>,
    /// Nesting depth of `unsafe` blocks; 1 in an `unsafe fn` ([unsafe.ops]).
    unsafe_depth: u32,
    /// Checking the arguments of a standard library function: a `str`
    /// argument is accepted for a borrowed `String` parameter (map keys,
    /// `Borrow` in core/stdlib.md).
    std_callee: bool,
    /// The `Let` of a `mut ref` receiver held in a hidden local while its
    /// method call is checked (see `method_call`).
    recv_let: Vec<ir::Stmt>,
    /// Checking the target of an assignment: a `mut ref` result
    /// (`a.get_mut(id).x = v`, `arena[id].x += 1`) is held in a hidden local
    /// whose `Let` is collected here and emitted before the assignment.
    assign_lets: Option<Vec<ir::Stmt>>,
    /// `mut ref` bindings of slice views: views that allow writing.
    mut_views: Vec<LocalId>,
}

/// A closure being checked: its first local and its captures.
type ClosureScope = (usize, Vec<(LocalId, bool)>);

/// The names a pattern binds: name, local and type.
type Binds = Vec<(String, LocalId, Ty)>;

/// The names a pattern binds (those of its first alternative, for `|`).
fn ast_pat_names<'a>(p: &'a ast::Pat, out: &mut Vec<&'a ast::Ident>) {
    match p {
        ast::Pat::Bind { name, sub, .. } => {
            out.push(name);
            if let Some(s) = sub {
                ast_pat_names(s, out);
            }
        }
        ast::Pat::Tuple(ps, _) => ps.iter().for_each(|p| ast_pat_names(p, out)),
        ast::Pat::Variant { fields: Some(fs), .. } | ast::Pat::Struct { fields: fs, .. } => {
            fs.iter().for_each(|f| ast_pat_names(&f.pat, out))
        }
        ast::Pat::Or(alts, _) => {
            if let Some(first) = alts.first() {
                ast_pat_names(first, out)
            }
        }
        _ => {}
    }
}

/// The view of the checker's types that the exhaustiveness check needs.
struct PatTypes<'x, 'g, 'a> {
    c: &'x FnChecker<'g, 'a>,
}

impl exhaust::Types for PatTypes<'_, '_, '_> {
    fn shape(&self, t: Ty) -> exhaust::Shape {
        match self.c.resolve(t) {
            Ty::Enum(e) => exhaust::Shape::Variants(self.c.g.enums[e as usize].variants.len()),
            Ty::Bool => exhaust::Shape::Bool,
            Ty::Struct(_) | Ty::Tuple(_) | Ty::Unit => exhaust::Shape::Single,
            Ty::Int(it) => exhaust::Shape::Ints(it.min(), it.max()),
            _ => exhaust::Shape::Infinite,
        }
    }

    fn fields(&self, t: Ty, c: &exhaust::Ctor) -> Vec<Ty> {
        match (self.c.resolve(t), c) {
            (Ty::Enum(e), exhaust::Ctor::Variant(v)) => {
                self.c.g.enums[e as usize].variants[*v as usize].fields.iter().map(|f| f.ty).collect()
            }
            (Ty::Tuple(id), exhaust::Ctor::Single) => self.c.g.tuples[id as usize].clone(),
            (Ty::Struct(s), exhaust::Ctor::Single) => {
                self.c.g.structs[s as usize].fields.iter().map(|f| f.ty).collect()
            }
            _ => Vec::new(),
        }
    }
}

fn error_expr(loc: Loc) -> ir::Expr {
    ir::Expr { kind: ir::ExprKind::Unit, ty: Ty::Error, loc }
}

fn parse_int(digits: &str) -> Option<u128> {
    let (radix, body) = match digits.get(..2) {
        Some("0x") => (16, &digits[2..]),
        Some("0o") => (8, &digits[2..]),
        Some("0b") => (2, &digits[2..]),
        _ => (10, digits),
    };
    u128::from_str_radix(body, radix).ok()
}

/// Parses float literal text (without `_`) to the nearest value of `t`.
fn parse_float(text: &str, t: FloatTy) -> Option<f64> {
    let clean: String = text.chars().filter(|&c| c != '_').collect();
    let v = match t {
        FloatTy::F64 => clean.parse::<f64>().ok()?,
        FloatTy::F32 => clean.parse::<f32>().ok()? as f64,
    };
    v.is_finite().then_some(v)
}

impl<'g, 'a> FnChecker<'g, 'a> {
    fn new(g: &'g mut Globals<'a>, ret: Ty, const_ctx: bool) -> Self {
        FnChecker {
            g,
            vars: Vec::new(),
            locals: Vec::new(),
            scopes: Vec::new(),
            loops: Vec::new(),
            n_loops: 0,
            ret,
            const_ctx,
            self_ty: None,
            cond_names: Vec::new(),
            uninferred: Vec::new(),
            defer_barrier: None,
            mut_views: Vec::new(),
            closures: std::cell::RefCell::new(Vec::new()),
            unsafe_depth: 0,
            std_callee: false,
            recv_let: Vec::new(),
            assign_lets: None,
        }
    }

    fn err(&mut self, code: &'static str, span: Span, msg: impl Into<String>) {
        self.g.diags.push(Diagnostic::error(code, span, msg));
    }

    fn push(&mut self, d: Diagnostic) {
        self.g.diags.push(d);
    }

    fn loc(&self, span: Span) -> Loc {
        let (line, col) = self.g.src.line_col(span.start);
        Loc { span, line, col }
    }

    // ------------------------------------------------------------ inference

    fn fresh(&mut self, class: Class) -> Ty {
        self.vars.push(Var { binding: None, class });
        Ty::Infer(self.vars.len() as u32 - 1)
    }

    fn resolve(&self, mut t: Ty) -> Ty {
        while let Ty::Infer(v) = t {
            match self.vars[v as usize].binding {
                Some(b) => t = b,
                None => return t,
            }
        }
        t
    }

    fn class_of(&self, t: Ty) -> Option<Class> {
        match self.resolve(t) {
            Ty::Infer(v) => Some(self.vars[v as usize].class),
            _ => None,
        }
    }

    fn class_accepts(c: Class, t: Ty) -> bool {
        match c {
            Class::Any => true,
            Class::Num => matches!(t, Ty::Int(_) | Ty::Float(_)),
            Class::Int => matches!(t, Ty::Int(_)),
            Class::Float => matches!(t, Ty::Float(_)),
        }
    }

    fn meet(a: Class, b: Class) -> Option<Class> {
        use Class::*;
        Some(match (a, b) {
            (Any, x) | (x, Any) => x,
            (Num, x) | (x, Num) => x,
            (Int, Int) => Int,
            (Float, Float) => Float,
            _ => return None,
        })
    }

    fn unify(&mut self, a: Ty, b: Ty) -> bool {
        let (a, b) = (self.resolve(a), self.resolve(b));
        if a == b {
            return true;
        }
        match (a, b) {
            (Ty::Error, _) | (_, Ty::Error) => true,
            (Ty::Infer(v), Ty::Infer(w)) => {
                let Some(c) = Self::meet(self.vars[v as usize].class, self.vars[w as usize].class) else {
                    return false;
                };
                self.vars[w as usize].class = c;
                self.vars[v as usize].binding = Some(Ty::Infer(w));
                true
            }
            (Ty::Infer(v), t) | (t, Ty::Infer(v)) => {
                if !Self::class_accepts(self.vars[v as usize].class, t) {
                    return false;
                }
                self.vars[v as usize].binding = Some(t);
                true
            }
            (Ty::Tuple(x), Ty::Tuple(y)) => {
                let (xs, ys) = (self.g.tuples[x as usize].clone(), self.g.tuples[y as usize].clone());
                xs.len() == ys.len() && xs.iter().zip(&ys).all(|(&a, &b)| self.unify(a, b))
            }
            (Ty::Array(x), Ty::Array(y)) => {
                let ((ex, nx), (ey, ny)) = (self.g.arrays[x as usize], self.g.arrays[y as usize]);
                nx == ny && self.unify(ex, ey)
            }
            (Ty::Slice(x), Ty::Slice(y)) => {
                let (ex, ey) = (self.g.slices[x as usize], self.g.slices[y as usize]);
                self.unify(ex, ey)
            }
            (Ty::Boxed(x), Ty::Boxed(y)) => {
                let (ex, ey) = (self.g.boxes[x as usize], self.g.boxes[y as usize]);
                self.unify(ex, ey)
            }
            (Ty::Ref(x), Ty::Ref(y)) | (Ty::Ptr(x), Ty::Ptr(y)) => {
                let ((tx, mx), (ty, my)) = (self.g.refs[x as usize], self.g.refs[y as usize]);
                mx == my && self.unify(tx, ty)
            }
            (Ty::Fn(x), Ty::Fn(y)) => {
                let (fx, fy) = (self.g.fn_types[x as usize].clone(), self.g.fn_types[y as usize].clone());
                fx.params.len() == fy.params.len()
                    && fx.params.iter().zip(&fy.params).all(|(a, b)| a.0 == b.0 && self.unify(a.1, b.1))
                    && self.unify(fx.ret, fy.ret)
            }
            (Ty::Struct(_), Ty::Struct(_)) | (Ty::Enum(_), Ty::Enum(_)) => self.unify_nominal(a, b),
            _ => false,
        }
    }

    /// Restricts `t` to the class `c` (an integer, a float, or a number).
    fn require(&mut self, t: Ty, c: Class) -> bool {
        match self.resolve(t) {
            Ty::Error | Ty::Never => true,
            Ty::Infer(v) => match Self::meet(self.vars[v as usize].class, c) {
                Some(m) => {
                    self.vars[v as usize].class = m;
                    true
                }
                None => false,
            },
            t => Self::class_accepts(c, t),
        }
    }

    fn show(&self, t: Ty) -> String {
        match self.resolve(t) {
            Ty::Infer(v) => match self.vars[v as usize].class {
                Class::Int => "integer".into(),
                Class::Float => "float".into(),
                Class::Num => "number".into(),
                Class::Any => "_".into(),
            },
            Ty::Tuple(t) => {
                let elems: Vec<String> =
                    self.g.tuples[t as usize].clone().into_iter().map(|e| self.show(e)).collect();
                format!("({})", elems.join(", "))
            }
            Ty::Array(a) => {
                let (e, n) = self.g.arrays[a as usize];
                format!("[{}; {}]", self.show(e), n)
            }
            Ty::Slice(s) => format!("[{}]", self.show(self.g.slices[s as usize])),
            Ty::Boxed(b) => format!("Box[{}]", self.show(self.g.boxes[b as usize])),
            Ty::Fn(f) => ir::fn_ty_name(&self.g.fn_types[f as usize].clone(), &|t| self.show(t)),
            Ty::Ref(r) => {
                let (t, m) = self.g.refs[r as usize];
                format!("{}ref {}", if m { "mut " } else { "" }, self.show(t))
            }
            Ty::Ptr(r) => {
                let (t, m) = self.g.refs[r as usize];
                format!("*{}{}", if m { "mut " } else { "" }, self.show(t))
            }
            t => self.g.ty_name(t),
        }
    }

    /// Checks that a value of type `actual` can be used where `expected` is
    /// required (`Never` coerces to everything, [types.conv]).
    fn coerce(&mut self, actual: Ty, expected: Ty, span: Span, what: &str) -> bool {
        if self.resolve(actual) == Ty::Never {
            return true;
        }
        if self.unify(actual, expected) {
            return true;
        }
        let msg =
            format!("mismatched types: {} `{}`, found `{}`", what, self.show(expected), self.show(actual));
        let mut d = Diagnostic::error("E0401", span, msg);
        if self.class_of(actual) == Some(Class::Int) && matches!(self.resolve(expected), Ty::Float(_)) {
            d = d.with_help(
                "integers do not convert to floats implicitly; write a float literal such as `1.0`",
            );
        }
        self.push(d);
        false
    }

    // ---------------------------------------------------------------- scopes

    fn lookup(&self, name: &str) -> Option<LocalId> {
        let id = self
            .scopes
            .iter()
            .rev()
            .flat_map(|s| s.iter().rev())
            .copied()
            .find(|&id| self.locals[id].name == name)?;
        self.capture(id, false);
        Some(id)
    }

    /// A use of local `id`: inside closures declared after it, a capture.
    fn capture(&self, id: LocalId, mutable: bool) {
        for (start, caps) in self.closures.borrow_mut().iter_mut() {
            if id >= *start {
                continue;
            }
            match caps.iter_mut().find(|(c, _)| *c == id) {
                Some(c) => c.1 |= mutable,
                None => caps.push((id, mutable)),
            }
        }
    }

    fn declare(&mut self, name: &str, decl: Span, ty: Ty, kind: LocalKind) -> LocalId {
        let id = self.locals.len();
        self.locals.push(LocalInfo { name: name.to_string(), ty, kind, decl, pattern: false });
        self.scopes.last_mut().unwrap().push(id);
        id
    }

    fn unknown_name(&mut self, id: &ast::Ident) {
        if self.cond_names.contains(&id.name) {
            let d = Diagnostic::error(
                "E0310",
                id.span,
                format!("`{}` is bound by an `is` test and is not in scope here", id.name),
            )
            .with_help("`is` bindings are visible only in the rest of an `&&` chain and the block it guards");
            self.push(d);
            return;
        }
        let mut d = Diagnostic::error("E0305", id.span, format!("unknown name `{}`", id.name));
        if let Some(s) = self.suggest(&id.name) {
            d = d.with_help(format!("a similar name exists: `{}`", s));
        }
        self.push(d);
    }

    fn suggest(&self, name: &str) -> Option<String> {
        let mut candidates: Vec<String> = self.g.items.keys().cloned().collect();
        candidates.extend(["print", "println", "eprint", "eprintln"].iter().map(|s| s.to_string()));
        for s in &self.scopes {
            for &id in s {
                if !self.locals[id].name.starts_with('(') {
                    candidates.push(self.locals[id].name.clone());
                }
            }
        }
        candidates.sort();
        candidates.dedup();
        candidates.into_iter().filter(|c| edit_distance(c, name) <= 2).min_by_key(|c| edit_distance(c, name))
    }

    // ---------------------------------------------------------------- blocks

    fn block(&mut self, b: &ast::Block) -> ir::Block {
        self.block_hint(b, None)
    }

    /// A block whose value is expected to have type `hint` (which guides
    /// `.Variant` and `None` in its tail).
    fn block_hint(&mut self, b: &ast::Block, hint: Option<Ty>) -> ir::Block {
        self.scopes.push(Vec::new());
        let mut stmts = Vec::new();
        let mut tail = None;
        let mut diverges = false;
        let n = b.stmts.len();
        for (i, s) in b.stmts.iter().enumerate() {
            if let ast::Stmt::Expr { expr, semi: false } = s {
                if i + 1 == n {
                    let e = self.expr_hint(expr, hint);
                    tail = Some(Box::new(e));
                    continue;
                }
            }
            let first = stmts.len();
            self.stmt(s, &mut stmts);
            for stmt in &stmts[first..] {
                let ty = match stmt {
                    ir::Stmt::Let(_, Some(e)) | ir::Stmt::Assign(_, e) | ir::Stmt::Expr(e) => e.ty,
                    ir::Stmt::CompoundAssign(_, _, e, _) => e.ty,
                    ir::Stmt::Let(_, None) | ir::Stmt::LetRef(..) | ir::Stmt::Defer(_) => Ty::Unit,
                };
                if self.resolve(ty) == Ty::Never {
                    diverges = true;
                }
            }
        }
        self.scopes.pop();
        let ty = match &tail {
            _ if diverges => Ty::Never,
            Some(t) => t.ty,
            None => Ty::Unit,
        };
        ir::Block { stmts, tail, ty }
    }

    /// The body's value is the function's return value ([items.fn]).
    fn check_body_type(&mut self, body: &ir::Block, span: Span, name: &str) {
        let (bt, rt) = (self.resolve(body.ty), self.resolve(self.ret));
        if bt == Ty::Never || self.unify(body.ty, self.ret) {
            return;
        }
        let end = Span::new(span.end.saturating_sub(1), span.end);
        if body.tail.is_none() && bt == Ty::Unit {
            let d = Diagnostic::error(
                "E0401",
                end,
                format!(
                    "the function `{}` must return `{}`, but its body ends without a value",
                    name,
                    rt.name()
                ),
            )
            .with_help("end the body with an expression (no `;`), or use `return`");
            self.push(d);
        } else {
            let span = body.tail.as_ref().map(|t| t.loc.span).unwrap_or(end);
            let msg = format!(
                "mismatched types: the function `{}` returns `{}`, but its body has type `{}`",
                name,
                self.show(self.ret),
                self.show(body.ty)
            );
            let mut d = Diagnostic::error("E0401", span, msg);
            if rt == Ty::Unit {
                d = d.with_help("the last expression of a body is its value; end it with `;` to discard it");
            }
            self.push(d);
        }
    }

    #[allow(clippy::too_many_lines)] // size debt: split this function
    fn stmt(&mut self, s: &ast::Stmt, out: &mut Vec<ir::Stmt>) {
        match s {
            // The value of an expression statement is discarded.
            ast::Stmt::Expr { expr, .. } => {
                let e = self.expr(expr);
                if matches!(self.generic_of(e.ty), Some((_, ir::Generic::Result, _))) {
                    self.push(
                        Diagnostic::warning(
                            "W1001",
                            expr.span,
                            "this `Result` is ignored; its error is lost",
                        )
                        .with_help(
                            "handle it with `match` or `?`, or discard it explicitly: `const _ = ...`",
                        ),
                    );
                }
                out.push(ir::Stmt::Expr(e));
            }
            ast::Stmt::Bind { mutable, pat, ty, init, else_, span } => {
                let self_ty = self.self_ty;
                let annotated = ty.as_ref().map(|t| self.g.resolve_type(t, self_ty));
                let init = init.as_ref().map(|e| {
                    let v = self.expr_hint(e, annotated);
                    match annotated {
                        Some(t) => self.coerce_expr(v, t, e.span, "expected").0,
                        None => v,
                    }
                });
                let kind = if *mutable { LocalKind::Var } else { LocalKind::Const };
                match (&**pat, else_) {
                    // A single name is always a new binding ([pat.forms]).
                    (ast::Pat::Bind { name, sub: None, .. }, None) => {
                        if !mutable && init.is_none() {
                            self.push(
                                Diagnostic::error(
                                    "E0503",
                                    *span,
                                    format!("`const` binding `{}` needs an initializer", name.name),
                                )
                                .with_help("declare it with `var` to assign it later"),
                            );
                        }
                        let local_ty = match (annotated, &init) {
                            (Some(t), _) => t,
                            (None, Some(e)) => e.ty,
                            (None, None) => self.fresh(Class::Any),
                        };
                        let id = self.declare(&name.name, name.span, local_ty, kind);
                        out.push(ir::Stmt::Let(id, init));
                    }
                    (ast::Pat::Wild(_), None) => match init {
                        Some(e) => out.push(ir::Stmt::Expr(e)),
                        None => self.err("E0503", *span, "a `_` binding needs an initializer"),
                    },
                    _ => {
                        let Some(init) = init else {
                            self.err("E0503", *span, "a binding with a pattern needs an initializer");
                            return;
                        };
                        self.pattern_binding(pat, init, kind, else_.as_ref(), out);
                    }
                }
            }
            ast::Stmt::Ref { mutable, name, init, .. } => self.ref_stmt(*mutable, name, init, out),
            ast::Stmt::Defer { body, .. } => self.defer_stmt(body, out),
            ast::Stmt::Assign { place, op, op_span, value } => {
                self.assign_lets = Some(Vec::new());
                let target = self.mutable_place(place, "assign to");
                out.append(&mut self.assign_lets.take().unwrap());
                let Some((p, pty)) = target else {
                    self.expr(value);
                    return;
                };
                let value_ir = self.expr_hint(value, if op.is_none() { Some(pty) } else { None });
                match op {
                    None => {
                        let (value_ir, _) = self.coerce_expr(value_ir, pty, value.span, "expected");
                        out.push(ir::Stmt::Assign(p, value_ir));
                    }
                    Some(op) => {
                        let value_ir = self.deref_value(value_ir);
                        let loc = self.loc(place.span.to(value.span));
                        self.binary_types(*op, pty, value_ir.ty, *op_span);
                        out.push(ir::Stmt::CompoundAssign(p, *op, value_ir, loc));
                    }
                }
            }
        }
    }

    /// Resolves a place expression: a name with a path of fields. Returns
    /// the IR place and its type, or None (reported) if it is not a place.
    #[allow(clippy::too_many_lines)] // size debt: split this function
    fn place(&mut self, e: &ast::Expr) -> Option<(ir::Place, Ty)> {
        match &e.kind {
            A::Paren(inner) => self.place(inner),
            A::Name(id) => {
                if let Some(local) = self.lookup(&id.name) {
                    return Some((
                        ir::Place { root: ir::Root::Local(local), path: Vec::new() },
                        self.locals[local].ty,
                    ));
                }
                match self.g.items.get(&id.name).copied() {
                    Some(Item::Static(i)) => {
                        let ty = self.g.eval_static(i).map(|(t, _)| t).unwrap_or(Ty::Error);
                        Some((ir::Place { root: ir::Root::Static(i), path: Vec::new() }, ty))
                    }
                    Some(_) => {
                        self.err("E0503", e.span, format!("`{}` is not a variable", id.name));
                        None
                    }
                    None => {
                        self.unknown_name(id);
                        None
                    }
                }
            }
            A::Unary { op: UnOp::Deref, operand } => self.deref_place_of(operand, e.span),
            A::Field { base, name } => {
                let (mut p, mut t) = self.place(base)?;
                self.deref_place(&mut p, &mut t);
                let (i, ft) = self.field_index(t, name)?;
                p.path.push(ir::Proj::Field(i));
                Some((p, ft))
            }
            // `b.get_mut()` names the value inside the box `b` ([mem.box]).
            A::Call { callee, args }
                if args.is_empty()
                    && matches!(&callee.kind, A::Field { name, .. } if name.name == "get_mut") =>
            {
                let A::Field { base, .. } = &callee.kind else { unreachable!() };
                let (mut p, t) = self.place(base)?;
                match self.resolve(t) {
                    Ty::Boxed(b) => {
                        p.path.push(ir::Proj::Deref);
                        Some((p, self.g.boxes[b as usize]))
                    }
                    Ty::Error => None,
                    _ => {
                        self.err(
                            "E0503",
                            e.span,
                            "this expression is not a place that can be assigned or passed as `mut`",
                        );
                        None
                    }
                }
            }
            A::TupleField { base, index, index_span } => {
                let (mut p, mut t) = self.place(base)?;
                self.deref_place(&mut p, &mut t);
                let ft = self.tuple_field(t, *index, *index_span)?;
                p.path.push(ir::Proj::Field(*index));
                Some((p, ft))
            }
            A::Index { base, index }
                if self.assign_lets.is_some()
                    && !matches!(index.kind, A::Range { .. })
                    && self.index_hook(base) =>
            {
                let v = self.index_method_named(base, index, "index_mut", e.span)?;
                self.hold_mut_ref(v, e.span)
            }
            A::Call { .. } if self.assign_lets.is_some() => {
                let v = self.expr(e);
                self.hold_mut_ref(v, e.span)
            }
            A::Index { base, index } if !matches!(index.kind, A::Range { .. }) => {
                let (mut p, mut t) = self.place(base)?;
                self.deref_place(&mut p, &mut t);
                let loc = self.loc(e.span);
                let i = self.expr_hint(index, Some(Ty::Int(IntTy::Usize)));
                let rt = self.resolve(t);
                if matches!(rt, Ty::Str | Ty::String) {
                    self.push(
                        Diagnostic::error("E0410", e.span, format!("a `{}` cannot be indexed by an integer", self.show(rt)))
                            .with_help("use `s.byte_at(i)` for a byte, `s.chars()` for characters, or slice it with a range: `s[a..b]`"),
                    );
                    return None;
                }
                if rt == Ty::Error {
                    return None;
                }
                let Some(et) = self.elem_of(rt) else {
                    let msg = format!("the type `{}` cannot be indexed", self.show(rt));
                    self.err("E0405", e.span, msg);
                    return None;
                };
                if !self.coerce(i.ty, Ty::Int(IntTy::Usize), index.span, "indices have type") {
                    return None;
                }
                p.path.push(ir::Proj::Index(Box::new(i), loc));
                Some((p, et))
            }
            _ => {
                self.err(
                    "E0503",
                    e.span,
                    "this expression is not a place that can be assigned or passed as `mut`",
                );
                None
            }
        }
    }

    /// The target of a `mut ref` value, held in a hidden local for the
    /// assignment being checked.
    fn hold_mut_ref(&mut self, v: ir::Expr, span: Span) -> Option<(ir::Place, Ty)> {
        let t = self.resolve(v.ty);
        match t {
            Ty::Ref(r) if self.g.refs[r as usize].1 => {
                let inner = self.g.refs[r as usize].0;
                let tmp = self.declare("(recv)", span, v.ty, LocalKind::Const);
                self.scopes.last_mut().unwrap().pop();
                self.assign_lets.as_mut().unwrap().push(ir::Stmt::Let(tmp, Some(v)));
                Some((ir::Place { root: ir::Root::Local(tmp), path: vec![ir::Proj::Deref] }, inner))
            }
            Ty::Error => None,
            _ => {
                let msg = if matches!(t, Ty::Ref(_)) {
                    "cannot assign through a shared borrow"
                } else {
                    "this expression is not a place that can be assigned or passed as `mut`"
                };
                self.push(
                    Diagnostic::error("E0503", span, msg)
                        .with_help("a call can be assigned through only if it returns a `mut ref`"),
                );
                None
            }
        }
    }

    /// A place that may be assigned or passed as `mut`: rooted at a `var`
    /// binding or a `mut` parameter ([stmt.assign]).
    fn mutable_place(&mut self, e: &ast::Expr, verb: &str) -> Option<(ir::Place, Ty)> {
        self.mutable_place_code(e, verb, "E0503")
    }

    /// Whether `p` may be borrowed as `mut ref` (no diagnostics).
    pub(super) fn place_is_mutable(&self, p: &ir::Place) -> bool {
        let ir::Root::Local(l) = p.root else { return false };
        let mut t = self.locals[l].ty;
        for pr in &p.path {
            let rt = self.resolve(t);
            match (pr, rt) {
                (ir::Proj::Deref, Ty::Ref(r) | Ty::Ptr(r)) => return self.g.refs[r as usize].1,
                (ir::Proj::Index(..), Ty::Slice(_)) => {
                    return matches!(self.locals[l].kind, LocalKind::Param(ParamMode::Mut))
                        || self.mut_views.contains(&l)
                }
                (ir::Proj::Field(i), Ty::Struct(sid)) => {
                    t = self.g.structs[sid as usize].fields[*i as usize].ty
                }
                (ir::Proj::Field(i), Ty::Tuple(id)) => t = self.g.tuples[id as usize][*i as usize],
                (ir::Proj::Index(..), _) => t = self.elem_of(rt).unwrap_or(Ty::Error),
                (ir::Proj::Deref, _) => t = self.deref_target(rt).unwrap_or(Ty::Error),
                _ => t = Ty::Error,
            }
        }
        matches!(
            self.locals[l].kind,
            LocalKind::Var | LocalKind::Param(ParamMode::Mut) | LocalKind::Ref(true)
        )
    }

    #[allow(clippy::excessive_nesting, clippy::too_many_lines)] // size debt: split this function
    fn mutable_place_code(
        &mut self,
        e: &ast::Expr,
        verb: &str,
        code: &'static str,
    ) -> Option<(ir::Place, Ty)> {
        let (mut p, mut ty) = self.place(e)?;
        if let ir::Root::Local(l) = p.root {
            self.capture(l, true);
            // A `const` holding a `mut ref T` names the borrowed place: an
            // assignment writes through it ([own.ref]).
            if p.path.is_empty() && self.locals[l].kind != LocalKind::Var {
                if let Ty::Ref(r) = self.resolve(ty) {
                    if self.g.refs[r as usize].1 {
                        p.path.push(ir::Proj::Deref);
                        ty = self.g.refs[r as usize].0;
                    }
                }
            }
        }
        let local = match p.root {
            ir::Root::Local(l) => l,
            ir::Root::Static(i) => {
                let name = self.g.statics[i].name.name.clone();
                self.push(
                    Diagnostic::error(
                        code,
                        e.span,
                        format!("cannot {} the static `{}`; statics are immutable", verb, name),
                    )
                    .with_help("keep the state in a `var` and pass it as `mut`"),
                );
                return None;
            }
        };
        let name = self.locals[local].name.clone();
        let what = format!("`{}`", self.place_name(&p));
        // `x`, or `x.f` with the binding named separately.
        let (of, the) = if p.path.is_empty() {
            (what.clone(), String::new())
        } else {
            (what.clone(), format!(" `{}`", name))
        };
        // Writing an element through a slice view needs a `mut` view
        // ([types.slice]).
        let mut t = self.locals[local].ty;
        for (k, pr) in p.path.iter().enumerate() {
            let rt = self.resolve(t);
            if matches!(pr, ir::Proj::Index(..)) && matches!(rt, Ty::Slice(_)) {
                let view_is_mut = k == 0
                    && (matches!(self.locals[local].kind, LocalKind::Param(ParamMode::Mut))
                        || self.mut_views.contains(&local));
                let through_mut_param = matches!(self.locals[local].kind, LocalKind::Param(ParamMode::Mut));
                if !view_is_mut && !through_mut_param {
                    self.push(
                        Diagnostic::error(code, e.span, format!("cannot {} {}: slice views are read-only", verb, what))
                            .with_help("modify the array itself, or pass a mutable view to a `mut` parameter: `f(mut xs[..])`"),
                    );
                    return None;
                }
            }
            // Through a raw pointer, mutability is the pointer's.
            if let (ir::Proj::Deref, Ty::Ptr(r)) = (pr, rt) {
                if self.g.refs[r as usize].1 {
                    return Some((p, ty));
                }
                self.push(
                    Diagnostic::error(
                        code,
                        e.span,
                        format!("cannot {} {}: it is reached through a `*T` pointer", verb, what),
                    )
                    .with_help("use a `*mut T` pointer to modify what it points to"),
                );
                return None;
            }
            // Through a borrow, mutability is the borrow's ([own.ref]).
            if let (ir::Proj::Deref, Ty::Ref(r)) = (pr, rt) {
                if self.g.refs[r as usize].1 {
                    return Some((p, ty));
                }
                self.push(
                    Diagnostic::error(
                        code,
                        e.span,
                        format!("cannot {} {}: it is reached through a shared borrow", verb, what),
                    )
                    .with_help("the borrow must be a `mut ref` to modify what it names"),
                );
                return None;
            }
            t = match (pr, rt) {
                (ir::Proj::Field(i), _) => match rt {
                    Ty::Struct(sid) => self.g.structs[sid as usize].fields[*i as usize].ty,
                    Ty::Tuple(id) => self.g.tuples[id as usize][*i as usize],
                    _ => Ty::Error,
                },
                (ir::Proj::Index(..), _) => self.elem_of(rt).unwrap_or(Ty::Error),
                (ir::Proj::Deref, _) => self.deref_target(rt).unwrap_or(Ty::Error),
            };
        }
        // The elements of a mutable view.
        if self.mut_views.contains(&local) && matches!(p.path.first(), Some(ir::Proj::Index(..))) {
            return Some((p, ty));
        }
        let (msg, help) = match self.locals[local].kind {
            LocalKind::Var | LocalKind::Param(ParamMode::Mut) | LocalKind::Ref(true) => return Some((p, ty)),
            LocalKind::Ref(false) => (
                format!("cannot {} {}: `{}` is a shared `ref` binding", verb, of, name),
                format!("bind it with `mut ref {} = ...` to modify the place it names", name),
            ),
            LocalKind::Const => (
                format!("cannot {} {}: the binding{} is `const`", verb, of, the),
                format!("declare `{}` with `var` to make it mutable", name),
            ),
            LocalKind::Param(ParamMode::Borrow) if name == "self" => (
                format!("cannot {} {}: the method borrows `self` immutably", verb, of),
                "declare the method with `mut self`".to_string(),
            ),
            LocalKind::Param(ParamMode::Borrow) => (
                format!("cannot {} {}: the parameter{} is borrowed immutably", verb, of, the),
                format!("declare the parameter as `mut {}` to modify the caller's value", name),
            ),
            LocalKind::Param(ParamMode::Take) => (
                format!("cannot {} {}: `take` parameters are immutable bindings", verb, of),
                format!("rebind it as mutable: `var {} = {}`", name, name),
            ),
        };
        self.push(Diagnostic::error(code, e.span, msg).with_help(help));
        None
    }

    // ----------------------------------------------------------- expressions

    #[allow(clippy::too_many_lines)] // size debt: split this function
    fn expr(&mut self, e: &ast::Expr) -> ir::Expr {
        let loc = self.loc(e.span);
        match &e.kind {
            A::Int { digits, suffix } => self.int_literal(digits, suffix.as_deref(), false, e.span),
            A::Float { text, suffix } => self.float_literal(text, suffix.as_deref(), e.span),
            A::Bool(b) => ir::Expr { kind: ir::ExprKind::Bool(*b), ty: Ty::Bool, loc },
            A::Unit => ir::Expr { kind: ir::ExprKind::Unit, ty: Ty::Unit, loc },
            A::Str(pieces) => self.str_lit(pieces, e.span),
            A::Char(c) => ir::Expr { kind: ir::ExprKind::Char(*c as u32), ty: Ty::Char, loc },
            A::Array(elems) => self.array_lit(elems, None, e.span),
            A::Repeat { value, count } => self.repeat_lit(value, count, None, e.span),
            A::Index { base, index } => self.index_expr(base, index, e.span),
            A::Paren(inner) => self.expr(inner),
            A::Name(id) => self.name(id, loc),
            A::Field { base, name } => {
                if path_of(e).is_some_and(|p| p.first().is_some_and(|s| s == "std")) {
                    self.err("E0200", e.span, "this standard library item is not yet supported by stage0");
                    return error_expr(loc);
                }
                if let Some(eid) = self.enum_name(base) {
                    let Ty::Enum(eid) = self.fresh_nominal(Ty::Enum(eid)) else { unreachable!() };
                    return self.enum_path(eid, name, None, e.span);
                }
                if let Some(v) = self.int_const(base, name, loc) {
                    return v;
                }
                if let Some(sid) = self.type_name(base) {
                    let tname = self.g.structs[sid as usize].decl.name.name.clone();
                    let msg = if self.g.structs[sid as usize].methods.contains_key(&name.name) {
                        format!(
                            "using `{}.{}` as a value is not yet supported by stage0; call it",
                            tname, name.name
                        )
                    } else {
                        format!("`{}` has no associated function `{}`", tname, name.name)
                    };
                    let code = if msg.contains("stage0") { "E0200" } else { "E0403" };
                    self.err(code, name.span, msg);
                    return error_expr(loc);
                }
                let b = self.expr(base);
                let b = self.auto_deref(b);
                let Some((i, ty)) = self.field_index(b.ty, name) else { return error_expr(loc) };
                ir::Expr { kind: ir::ExprKind::Field(Box::new(b), i), ty, loc }
            }
            A::TupleField { base, index, index_span } => {
                let b = self.expr(base);
                let b = self.auto_deref(b);
                let Some(ty) = self.tuple_field(b.ty, *index, *index_span) else { return error_expr(loc) };
                ir::Expr { kind: ir::ExprKind::Field(Box::new(b), *index), ty, loc }
            }
            A::Tuple(elems) => {
                let vals: Vec<ir::Expr> = elems.iter().map(|x| self.expr(x)).collect();
                let ty = self.g.intern_tuple(vals.iter().map(|v| v.ty).collect());
                ir::Expr { kind: ir::ExprKind::Tuple(vals), ty, loc }
            }
            A::StructLit { path, fields, base } => self.struct_lit(path, fields, base.as_deref(), e.span),
            A::InferredVariant(name) => self.inferred_variant(name, None, None, e.span),
            A::Match { scrutinee, arms } => self.match_expr(scrutinee, arms, None, e.span),
            A::Is { expr, pat } => self.is_expr(expr, pat, false, e.span),
            A::Try(inner) => self.try_expr(inner, e.span),
            A::Instantiate { base, .. } => {
                // A generic item applied to explicit arguments, used as a
                // value (not called).
                self.expr(base);
                self.err("E0200", e.span, "explicit generic arguments are supported by stage0 only in calls");
                error_expr(self.loc(e.span))
            }
            A::Closure { params, ret, body } => self.closure(params, ret.as_ref(), body, None, e.span),
            A::Unsafe(b) => self.unsafe_block(b, None, e.span),
            A::Call { callee, args } => self.call(callee, args, e.span),
            A::Unary { op, operand } => self.unary(*op, operand, e.span),
            A::Binary { op, op_span, lhs, rhs } => {
                let l = self.expr(lhs);
                let l = self.deref_value(l);
                let r = self.expr_hint(rhs, Some(l.ty));
                let r = self.deref_value(r);
                let (l, r) = match self.user_comparison(*op, l, r, *op_span) {
                    Ok(call) => return ir::Expr { loc, ..call },
                    Err(lr) => *lr,
                };
                let ty = self.binary_types(*op, l.ty, r.ty, *op_span);
                ir::Expr { kind: ir::ExprKind::Binary(*op, Box::new(l), Box::new(r)), ty, loc }
            }
            A::Cast { kind, expr, ty } => self.cast(*kind, expr, ty, e.span),
            A::If { cond, then, else_ } => self.if_expr(cond, then, else_.as_deref(), None, e.span),
            A::Block(b) => {
                let block = self.block(b);
                let ty = block.ty;
                ir::Expr { kind: ir::ExprKind::Block(block), ty, loc }
            }
            A::Take(inner) => self.take(inner, loc),
            A::Loop { label, body } => {
                let id = self.enter_loop(label, true);
                let body = self.loop_body(body);
                let ctx = self.loops.pop().unwrap();
                let ty = if ctx.has_break { ctx.break_ty } else { Ty::Never };
                ir::Expr { kind: ir::ExprKind::Loop(id, body), ty, loc }
            }
            A::While { label, cond, body } => {
                self.scopes.push(Vec::new());
                let c = self.cond(cond);
                let id = self.enter_loop(label, false);
                let body = self.loop_body(body);
                self.loops.pop();
                self.pop_cond_scope();
                ir::Expr { kind: ir::ExprKind::While(id, Box::new(c), body), ty: Ty::Unit, loc }
            }
            A::For { label, pat, mode, iter, body } => self.for_loop(label, pat, *mode, iter, body, loc),
            A::Range { .. } => {
                self.err("E0200", e.span, "ranges are only supported in `for` and in slicing in stage0");
                error_expr(loc)
            }
            A::Break { label, value } => {
                let Some(i) = self.jump_target(label.as_ref(), e.span, "break") else {
                    if let Some(v) = value {
                        self.expr(v);
                    }
                    return error_expr(loc);
                };
                let bt = self.loops[i].break_ty;
                let v = value.as_ref().map(|v| self.expr_hint(v, Some(bt)));
                if self.loops[i].is_loop {
                    let bt = self.loops[i].break_ty;
                    match &v {
                        Some(v) => {
                            let span = value.as_ref().unwrap().span;
                            self.coerce(v.ty, bt, span, "`break` values of this `loop` have type");
                        }
                        None => {
                            self.coerce(Ty::Unit, bt, e.span, "`break` values of this `loop` have type");
                        }
                    }
                } else if v.is_some() {
                    self.push(
                        Diagnostic::error("E0441", e.span, "`break` with a value is only allowed in `loop`")
                            .with_help("`while` and `for` loops have type `()`"),
                    );
                }
                self.loops[i].has_break = true;
                let id = self.loops[i].id;
                ir::Expr { kind: ir::ExprKind::Break(id, v.map(Box::new)), ty: Ty::Never, loc }
            }
            A::Continue { label } => {
                let Some(i) = self.jump_target(label.as_ref(), e.span, "continue") else {
                    return error_expr(loc);
                };
                let id = self.loops[i].id;
                ir::Expr { kind: ir::ExprKind::Continue(id), ty: Ty::Never, loc }
            }
            A::Return(value) => {
                if self.const_ctx {
                    self.err("E1004", e.span, "not a constant expression: `return`");
                    return error_expr(loc);
                }
                if self.jump_out_of_defer(None, e.span, "return") {
                    return error_expr(loc);
                }
                let ret = self.ret;
                let v = value.as_ref().map(|v| self.expr_hint(v, Some(ret)));
                let v = v.map(|x| {
                    self.coerce_expr(x, ret, value.as_ref().unwrap().span, "the function returns").0
                });
                match &v {
                    Some(_) => {}
                    None => {
                        if !self.unify(Ty::Unit, ret) {
                            let msg =
                                format!("`return` needs a value: the function returns `{}`", self.show(ret));
                            self.err("E0401", e.span, msg);
                        }
                    }
                }
                ir::Expr { kind: ir::ExprKind::Return(v.map(Box::new)), ty: Ty::Never, loc }
            }
        }
    }

    fn name(&mut self, id: &ast::Ident, loc: Loc) -> ir::Expr {
        if let Some(local) = self.lookup(&id.name) {
            let ty = self.locals[local].ty;
            return ir::Expr { kind: ir::ExprKind::Local(local), ty, loc };
        }
        if id.name == "Self" {
            if let Some(Ty::Struct(sid)) = self.self_ty {
                return self.struct_name_value(sid, id.span, loc);
            }
        }
        if self.prelude_variant(&id.name).is_some() {
            return self.prelude_ctor(id, None, None, id.span);
        }
        match self.g.items.get(&id.name).copied() {
            Some(Item::Trait(_)) => {
                self.err("E0401", id.span, format!("`{}` is a trait, not a value", id.name));
                error_expr(loc)
            }
            Some(Item::Enum(e)) => {
                let name = self.g.enums[e as usize].name.clone();
                self.push(
                    Diagnostic::error("E0401", id.span, format!("`{}` is an enum type, not a value", name))
                        .with_help(format!("name a variant: `{}.Variant`", name)),
                );
                error_expr(loc)
            }
            Some(Item::Const(i)) => match self.g.eval_const(i) {
                Some((ty, v)) => self.value_expr(ty, v, loc),
                None => error_expr(loc),
            },
            Some(Item::Static(i)) => match self.g.eval_static(i) {
                // A constant initializer may read a static's value.
                Some((ty, v)) if self.const_ctx => self.value_expr(ty, v, loc),
                Some((ty, _)) => ir::Expr { kind: ir::ExprKind::Static(i), ty, loc },
                None => error_expr(loc),
            },
            Some(Item::Struct(sid)) => self.struct_name_value(sid, id.span, loc),
            Some(Item::Fn(_)) => self.fn_value(id, id.span),
            None if Builtin::from_name(&id.name).is_some() => {
                self.err(
                    "E0200",
                    id.span,
                    format!("using the function `{}` as a value is not yet supported by stage0", id.name),
                );
                error_expr(loc)
            }
            None => {
                self.unknown_name(id);
                error_expr(loc)
            }
        }
    }

    fn take(&mut self, inner: &ast::Expr, loc: Loc) -> ir::Expr {
        let Some((p, ty)) = self.place(inner) else { return error_expr(loc) };
        let local = match p.root {
            ir::Root::Local(l) => l,
            ir::Root::Static(i) => {
                let name = self.g.statics[i].name.name.clone();
                self.err("E0530", inner.span, format!("cannot move out of the static `{}`", name));
                return error_expr(loc);
            }
        };
        let name = self.locals[local].name.clone();
        let (code, msg, help) = match self.locals[local].kind {
            LocalKind::Var => return ir::Expr { kind: ir::ExprKind::Take(p), ty, loc },
            LocalKind::Const | LocalKind::Param(ParamMode::Take) => (
                "E0503",
                format!("`take` needs a `var` binding, and `{}` is immutable", name),
                format!("use `{}` directly to move or copy it; `take` is for `var` bindings", name),
            ),
            LocalKind::Param(_) => (
                "E0530",
                format!("cannot move out of `{}`, which is borrowed from the caller", name),
                "copy the value instead, or declare the parameter `take`".to_string(),
            ),
            LocalKind::Ref(_) => (
                "E0530",
                format!("cannot move out of `{}`, which is a `ref` binding", name),
                "a `ref` binding borrows its place; move out of the place itself".to_string(),
            ),
        };
        self.push(Diagnostic::error(code, inner.span, msg).with_help(help));
        error_expr(loc)
    }

    /// If `e` names a struct type (not a value), returns it: the base of an
    /// associated function call such as `Point.new(...)`.
    fn type_name(&self, e: &ast::Expr) -> Option<u32> {
        let A::Name(id) = &e.kind else { return None };
        if self.lookup(&id.name).is_some() {
            return None;
        }
        if id.name == "Self" {
            if let Some(Ty::Struct(s)) = self.self_ty {
                return Some(s);
            }
        }
        match self.g.items.get(&id.name) {
            Some(Item::Struct(s)) => Some(*s),
            _ => None,
        }
    }

    /// If `e` names an enum type, returns it (`Color` in `Color.Red`).
    fn enum_name(&self, e: &ast::Expr) -> Option<u32> {
        let A::Name(id) = &e.kind else { return None };
        if self.lookup(&id.name).is_some() {
            return None;
        }
        if id.name == "Self" {
            if let Some(Ty::Enum(x)) = self.self_ty {
                return Some(x);
            }
        }
        match self.g.items.get(&id.name) {
            Some(Item::Enum(x)) => Some(*x),
            _ => None,
        }
    }

    /// An expression whose type is expected to be `hint`: the expected type
    /// determines the enum of `.Variant` and the instance of `None`,
    /// `Some(x)`, `Ok(x)` and `Err(e)` ([types.infer]).
    fn expr_hint(&mut self, e: &ast::Expr, hint: Option<Ty>) -> ir::Expr {
        let v = self.expr_hint_inner(e, hint);
        self.borrow_hint(v, hint)
    }

    /// A place where a borrow of its type is expected is borrowed: the
    /// branches of `if a.len() > b.len() { a } else { b }` returning `ref T`.
    fn borrow_hint(&mut self, v: ir::Expr, hint: Option<Ty>) -> ir::Expr {
        let Some(Ty::Ref(r)) = hint.map(|h| self.resolve(h)) else { return v };
        if matches!(self.resolve(v.ty), Ty::Ref(_) | Ty::Never | Ty::Error) {
            return v;
        }
        let (inner, mutable) = self.g.refs[r as usize];
        match ir::place_of(&v) {
            Some(p) if self.unify(v.ty, inner) => {
                if mutable && !self.place_is_mutable(&p) {
                    // A shared parameter: the returned borrow's derivation
                    // is reported by the borrow check (E0612).
                    let param = matches!(p.root, ir::Root::Local(l)
                        if self.locals[l].kind == LocalKind::Param(ParamMode::Borrow) && p.path.iter().all(|x| !matches!(x, ir::Proj::Deref)));
                    if !param {
                        let n = self.place_name(&p);
                        self.push(
                            Diagnostic::error(
                                "E0604",
                                v.loc.span,
                                format!("cannot borrow `{}` as `mut ref`: it is not mutable", n),
                            )
                            .with_help("declare it with `var`, or take it as a `mut` parameter"),
                        );
                    }
                }
                let loc = v.loc;
                ir::Expr { kind: ir::ExprKind::AddrOf(p, mutable), ty: hint.unwrap(), loc }
            }
            _ => {
                let span = v.loc.span;
                self.coerce_pointer(v, hint.unwrap(), span).0
            }
        }
    }

    /// `unsafe { ... }` ([unsafe.ops]).
    fn unsafe_block(&mut self, b: &ast::Block, hint: Option<Ty>, span: Span) -> ir::Expr {
        self.unsafe_depth += 1;
        let block = self.block_hint(b, hint);
        self.unsafe_depth -= 1;
        let ty = block.ty;
        ir::Expr { kind: ir::ExprKind::Block(block), ty, loc: self.loc(span) }
    }

    fn expr_hint_inner(&mut self, e: &ast::Expr, hint: Option<Ty>) -> ir::Expr {
        if hint.is_none() {
            return self.expr(e);
        }
        match &e.kind {
            A::Paren(inner) => self.expr_hint(inner, hint),
            A::Unsafe(b) => self.unsafe_block(b, hint, e.span),
            A::InferredVariant(name) => self.inferred_variant(name, None, hint, e.span),
            A::Name(id) if self.prelude_variant(&id.name).is_some() => {
                self.prelude_ctor(id, None, hint, e.span)
            }
            A::Call { callee, args } => match &callee.kind {
                A::InferredVariant(name) => self.inferred_variant(name, Some(args), hint, e.span),
                A::Name(id) if self.prelude_variant(&id.name).is_some() => {
                    self.prelude_ctor(id, Some(args), hint, e.span)
                }
                _ => self.expr(e),
            },
            A::Match { scrutinee, arms } => self.match_expr(scrutinee, arms, hint, e.span),
            A::Tuple(elems) => {
                // An expected tuple type gives each element its hint.
                let hints = match hint.map(|h| self.resolve(h)) {
                    Some(Ty::Tuple(id)) if self.g.tuples[id as usize].len() == elems.len() => {
                        self.g.tuples[id as usize].clone()
                    }
                    _ => return self.expr(e),
                };
                let mut vals = Vec::new();
                for (x, h) in elems.iter().zip(hints) {
                    let v = self.expr_hint(x, Some(h));
                    // A borrow where the borrowed type is expected is read
                    // as the value ([own.ref]).
                    let v = if matches!(self.resolve(v.ty), Ty::Ref(_))
                        && !matches!(self.resolve(h), Ty::Ref(_))
                    {
                        self.deref_value(v)
                    } else {
                        v
                    };
                    vals.push(v);
                }
                let ty = self.g.intern_tuple(vals.iter().map(|v| v.ty).collect());
                ir::Expr { kind: ir::ExprKind::Tuple(vals), ty, loc: self.loc(e.span) }
            }
            A::Array(elems) => self.array_lit(elems, hint, e.span),
            A::Closure { params, ret, body } => self.closure(params, ret.as_ref(), body, hint, e.span),
            A::Name(id)
                if matches!(hint.map(|h| self.resolve(h)), Some(Ty::Fn(_)))
                    && self.lookup(&id.name).is_none()
                    && matches!(self.g.items.get(&id.name), Some(Item::Fn(_))) =>
            {
                self.fn_value(id, e.span)
            }
            A::Repeat { value, count } => self.repeat_lit(value, count, hint, e.span),
            A::If { cond, then, else_ } => self.if_expr(cond, then, else_.as_deref(), hint, e.span),
            A::Block(b) => {
                let block = self.block_hint(b, hint);
                let ty = block.ty;
                ir::Expr { kind: ir::ExprKind::Block(block), ty, loc: self.loc(e.span) }
            }
            _ => self.expr(e),
        }
    }

    /// `None`, `Some(x)`, `Ok(x)`, `Err(e)`.
    fn prelude_ctor(
        &mut self,
        id: &ast::Ident,
        args: Option<&[ast::Arg]>,
        hint: Option<Ty>,
        span: Span,
    ) -> ir::Expr {
        let (g, v) = self.prelude_variant(&id.name).unwrap();
        if hint.map(|h| self.resolve(h)) == Some(Ty::Error) {
            self.skip_args(args);
            return error_expr(self.loc(span));
        }
        let eid = self.generic_instance(g, hint);
        self.variant_value(eid, v, args, span)
    }

    /// The condition of `if`/`while` (or a match guard): `is` tests in it,
    /// also as operands of `&&`, bind names in the current scope
    /// ([expr.is]).
    fn cond(&mut self, e: &ast::Expr) -> ir::Expr {
        match &e.kind {
            A::Paren(inner) => self.cond(inner),
            A::Is { expr, pat } => self.is_expr(expr, pat, true, e.span),
            A::Binary { op: BinOp::And, op_span, lhs, rhs } => {
                let loc = self.loc(e.span);
                let l = self.cond(lhs);
                let r = self.cond(rhs);
                let ty = self.binary_types(BinOp::And, l.ty, r.ty, *op_span);
                ir::Expr { kind: ir::ExprKind::Binary(BinOp::And, Box::new(l), Box::new(r)), ty, loc }
            }
            _ => self.condition(e),
        }
    }

    /// A struct name used as a value: the value of a unit struct.
    fn struct_name_value(&mut self, sid: u32, span: Span, loc: Loc) -> ir::Expr {
        let info = &self.g.structs[sid as usize];
        let name = info.decl.name.name.clone();
        match info.decl.kind {
            ast::StructKind::Unit => {
                ir::Expr { kind: ir::ExprKind::Struct(sid, Vec::new()), ty: Ty::Struct(sid), loc }
            }
            ast::StructKind::Tuple(_) => {
                self.err(
                    "E0200",
                    span,
                    format!("using the constructor `{}` as a value is not yet supported by stage0", name),
                );
                error_expr(loc)
            }
            ast::StructKind::Named(_) => {
                self.push(
                    Diagnostic::error("E0401", span, format!("`{}` is a struct type, not a value", name))
                        .with_help(format!("construct a value with `{} {{ ... }}`", name)),
                );
                error_expr(loc)
            }
        }
    }

    /// The IR expression for a compile-time value of type `ty` (constants
    /// are inlined where they are used).
    fn value_expr(&mut self, ty: Ty, v: Value, loc: Loc) -> ir::Expr {
        let kind = match v {
            Value::Int(i) => ir::ExprKind::Int(i),
            Value::Float(f) => ir::ExprKind::Float(f),
            Value::Bool(b) => ir::ExprKind::Bool(b),
            Value::Str(s) => ir::ExprKind::Str(s),
            Value::Unit => ir::ExprKind::Unit,
            Value::Variant(v, vals) => {
                let Ty::Enum(eid) = ty else { unreachable!("variant constant of a non-enum type") };
                let tys: Vec<Ty> = self.variant_fields(eid, v).into_iter().map(|(_, t)| t).collect();
                let fields = vals
                    .into_iter()
                    .zip(tys)
                    .enumerate()
                    .map(|(i, (x, t))| (i as u32, self.value_expr(t, x, loc)))
                    .collect();
                ir::ExprKind::Variant(eid, v, fields)
            }
            Value::Agg(vals) => match ty {
                Ty::Struct(sid) => {
                    let tys: Vec<Ty> = self.g.structs[sid as usize].fields.iter().map(|f| f.ty).collect();
                    let fields = vals
                        .into_iter()
                        .zip(tys)
                        .enumerate()
                        .map(|(i, (v, t))| (i as u32, self.value_expr(t, v, loc)))
                        .collect();
                    ir::ExprKind::Struct(sid, fields)
                }
                Ty::Tuple(id) => {
                    let tys = self.g.tuples[id as usize].clone();
                    ir::ExprKind::Tuple(
                        vals.into_iter().zip(tys).map(|(v, t)| self.value_expr(t, v, loc)).collect(),
                    )
                }
                other => unreachable!("aggregate constant of type {:?}", other),
            },
        };
        ir::Expr { kind, ty, loc }
    }

    /// Looks up a named field of a struct type; E0403 if there is none.
    fn field_index(&mut self, t: Ty, name: &ast::Ident) -> Option<(u32, Ty)> {
        match self.resolve(t) {
            Ty::Error => None,
            Ty::Struct(sid) => {
                let info = &self.g.structs[sid as usize];
                if let Some(i) = info.fields.iter().position(|f| f.name == name.name) {
                    if matches!(info.decl.kind, ast::StructKind::Named(_)) {
                        return Some((i as u32, info.fields[i].ty));
                    }
                }
                let tname = info.decl.name.name.clone();
                let mut d = Diagnostic::error(
                    "E0403",
                    name.span,
                    format!("`{}` has no field `{}`", tname, name.name),
                );
                if info.methods.contains_key(&name.name) {
                    d = d.with_help(format!("`{}` is a method; call it: `.{}(...)`", name.name, name.name));
                } else if let Some(s) = info
                    .fields
                    .iter()
                    .map(|f| f.name.clone())
                    .filter(|f| edit_distance(f, &name.name) <= 2)
                    .min_by_key(|f| edit_distance(f, &name.name))
                {
                    d = d.with_help(format!("a similar field exists: `{}`", s));
                }
                self.push(d);
                None
            }
            Ty::Infer(_) if self.class_of(t) == Some(Class::Any) => {
                self.err("E0404", name.span, "the type of this value must be known to access a field");
                None
            }
            other => {
                let msg = format!("the type `{}` has no field `{}`", self.show(other), name.name);
                self.err("E0403", name.span, msg);
                None
            }
        }
    }

    /// `t.0`: a tuple element or a tuple struct field.
    fn tuple_field(&mut self, t: Ty, index: u32, span: Span) -> Option<Ty> {
        let (elems, what) = match self.resolve(t) {
            Ty::Error => return None,
            Ty::Tuple(id) => (self.g.tuples[id as usize].clone(), self.show(t)),
            Ty::Struct(sid)
                if matches!(self.g.structs[sid as usize].decl.kind, ast::StructKind::Tuple(_)) =>
            {
                let info = &self.g.structs[sid as usize];
                (info.fields.iter().map(|f| f.ty).collect(), info.decl.name.name.clone())
            }
            other => {
                let msg = format!("the type `{}` has no field `{}`", self.show(other), index);
                self.err("E0403", span, msg);
                return None;
            }
        };
        match elems.get(index as usize) {
            Some(&ty) => Some(ty),
            None => {
                let s = if elems.len() == 1 { "" } else { "s" };
                let msg = format!("`{}` has {} field{}; there is no field `{}`", what, elems.len(), s, index);
                self.err("E0403", span, msg);
                None
            }
        }
    }

    /// `Name { field: value, shorthand, ..base }` ([items.struct]).
    #[allow(clippy::too_many_lines)] // size debt: split this function
    fn struct_lit(
        &mut self,
        path: &[ast::Ident],
        fields: &[ast::FieldInit],
        base: Option<&ast::Expr>,
        span: Span,
    ) -> ir::Expr {
        let loc = self.loc(span);
        let sid = match path {
            [id] if id.name == "Self" && matches!(self.self_ty, Some(Ty::Struct(_))) => {
                let Some(Ty::Struct(s)) = self.self_ty else { unreachable!() };
                Some(s)
            }
            [id] => match self.g.items.get(&id.name) {
                Some(Item::Struct(s)) => Some(*s),
                _ => None,
            },
            _ => None,
        };
        let Some(sid) = sid else {
            let names: Vec<&str> = path.iter().map(|i| i.name.as_str()).collect();
            let pspan = path[0].span.to(path.last().unwrap().span);
            self.err("E0305", pspan, format!("unknown struct `{}`", names.join(".")));
            for f in fields {
                if let Some(v) = &f.value {
                    self.expr(v);
                }
            }
            return error_expr(loc);
        };
        let Ty::Struct(sid) = self.fresh_nominal(Ty::Struct(sid)) else { unreachable!() };
        let (tname, is_named) = {
            let info = &self.g.structs[sid as usize];
            (info.decl.name.name.clone(), !matches!(info.decl.kind, ast::StructKind::Tuple(_)))
        };
        if !is_named {
            self.push(
                Diagnostic::error("E0403", path[0].span, format!("`{}` is a tuple struct", tname))
                    .with_help(format!("construct it by calling it: `{}(...)`", tname)),
            );
            return error_expr(loc);
        }
        let decl_fields: Vec<(String, Ty)> =
            self.g.structs[sid as usize].fields.iter().map(|f| (f.name.clone(), f.ty)).collect();
        let mut out: Vec<(u32, ir::Expr)> = Vec::new();
        let mut ok = true;
        for f in fields {
            let fty = decl_fields.iter().find(|(n, _)| *n == f.name.name).map(|x| x.1);
            let value = match &f.value {
                Some(v) => self.expr_hint(v, fty),
                None => {
                    let floc = self.loc(f.name.span);
                    self.name(&f.name, floc)
                }
            };
            let Some(i) = decl_fields.iter().position(|(n, _)| *n == f.name.name) else {
                self.err("E0403", f.name.span, format!("`{}` has no field `{}`", tname, f.name.name));
                ok = false;
                continue;
            };
            if out.iter().any(|(j, _)| *j == i as u32) {
                self.err(
                    "E0412",
                    f.name.span,
                    format!("the field `{}` is given more than once", f.name.name),
                );
                ok = false;
                continue;
            }
            let vspan = f.value.as_ref().map(|v| v.span).unwrap_or(f.name.span);
            if !self.coerce(value.ty, decl_fields[i].1, vspan, "expected") {
                ok = false;
            }
            out.push((i as u32, value));
        }
        let mut stmts = Vec::new();
        let base_expr = base.map(|b| {
            let v = self.expr(b);
            self.coerce(v.ty, Ty::Struct(sid), b.span, "the base of the struct literal must be");
            v
        });
        let base_src = match base_expr {
            Some(b) if ir::place_of(&b).is_some() => Some(b),
            Some(b) => {
                // A temporary base: evaluate the explicit fields first
                // (source order), then the base, into hidden locals.
                let mut named = Vec::new();
                for (i, v) in out.drain(..) {
                    let (vty, vloc) = (v.ty, v.loc);
                    let tmp = self.declare("(field)", vloc.span, vty, LocalKind::Const);
                    stmts.push(ir::Stmt::Let(tmp, Some(v)));
                    named.push((i, ir::Expr { kind: ir::ExprKind::Local(tmp), ty: vty, loc: vloc }));
                }
                out = named;
                let (bty, bloc) = (b.ty, b.loc);
                let tmp = self.declare("(base)", bloc.span, bty, LocalKind::Const);
                stmts.push(ir::Stmt::Let(tmp, Some(b)));
                Some(ir::Expr { kind: ir::ExprKind::Local(tmp), ty: bty, loc: bloc })
            }
            None => None,
        };
        let mut missing = Vec::new();
        for (i, (fname, fty)) in decl_fields.iter().enumerate() {
            if out.iter().any(|(j, _)| *j == i as u32) {
                continue;
            }
            if let Some(b) = &base_src {
                let field = ir::Expr {
                    kind: ir::ExprKind::Field(Box::new(clone_place_expr(b)), i as u32),
                    ty: *fty,
                    loc: b.loc,
                };
                out.push((i as u32, field));
            } else if let Some((t, v)) = self.g.field_default(sid, i) {
                let d = self.value_expr(t, v, loc);
                out.push((i as u32, d));
            } else if self.g.structs[sid as usize].fields[i].default.is_none() {
                missing.push(format!("`{}`", fname));
            } else {
                ok = false; // erroneous default, already reported
            }
        }
        if !missing.is_empty() {
            let s = if missing.len() == 1 { "" } else { "s" };
            let pspan = path[0].span;
            self.push(
                Diagnostic::error(
                    "E0511",
                    pspan,
                    format!("missing field{} {} in the struct literal of `{}`", s, missing.join(", "), tname),
                )
                .with_help("give every field a value, or use `..base` to take the rest from another value"),
            );
            ok = false;
        }
        if !ok {
            return error_expr(loc);
        }
        let ty = Ty::Struct(sid);
        let lit = ir::Expr { kind: ir::ExprKind::Struct(sid, out), ty, loc };
        if stmts.is_empty() {
            lit
        } else {
            ir::Expr {
                kind: ir::ExprKind::Block(ir::Block { stmts, tail: Some(Box::new(lit)), ty }),
                ty,
                loc,
            }
        }
    }

    fn enter_loop(&mut self, label: &Option<ast::Ident>, is_loop: bool) -> LoopId {
        let id = self.n_loops;
        self.n_loops += 1;
        if let Some(l) = label {
            if self.loops.iter().any(|c| c.label.as_deref() == Some(l.name.as_str())) {
                self.err(
                    "E0301",
                    l.span,
                    format!("the label `{}` is already used by an enclosing loop", l.name),
                );
            }
        }
        let break_ty = if is_loop { self.fresh(Class::Any) } else { Ty::Unit };
        self.loops.push(LoopCtx {
            label: label.as_ref().map(|l| l.name.clone()),
            id,
            is_loop,
            break_ty,
            has_break: false,
        });
        id
    }

    /// Loop bodies have type `()`; their value is discarded each iteration.
    fn loop_body(&mut self, body: &ast::Block) -> ir::Block {
        let b = self.block(body);
        let t = self.resolve(b.ty);
        if !matches!(t, Ty::Unit | Ty::Never | Ty::Error) && !self.unify(b.ty, Ty::Unit) {
            let span = b.tail.as_ref().map(|t| t.loc.span).unwrap_or(body.span);
            let msg = format!("a loop body must have type `()`, but this one has type `{}`", self.show(b.ty));
            self.push(
                Diagnostic::error("E0401", span, msg)
                    .with_help("end the last expression with `;`, or use `break value` in a `loop`"),
            );
        }
        b
    }

    fn jump_target(&mut self, label: Option<&ast::Ident>, span: Span, kw: &str) -> Option<usize> {
        if self.loops.is_empty() {
            if self.jump_out_of_defer(None, span, kw) {
                return None;
            }
            self.err("E0442", span, format!("`{}` outside of a loop", kw));
            return None;
        }
        let Some(l) = label else {
            let i = self.loops.len() - 1;
            if self.jump_out_of_defer(Some(i), span, kw) {
                return None;
            }
            return Some(i);
        };
        if self.lookup(&l.name).is_some() {
            self.push(
                Diagnostic::error(
                    "E0311",
                    l.span,
                    format!("`{}` names both a loop label and a variable in scope", l.name),
                )
                .with_help("rename the label or the variable"),
            );
            return None;
        }
        // The parser only treats `name` as a label if an enclosing loop has
        // that label, so this search succeeds.
        let i = self.loops.iter().rposition(|c| c.label.as_deref() == Some(l.name.as_str()))?;
        if self.jump_out_of_defer(Some(i), span, kw) {
            return None;
        }
        Some(i)
    }

    fn condition(&mut self, cond: &ast::Expr) -> ir::Expr {
        let c = self.expr(cond);
        let ct = self.resolve(c.ty);
        if !matches!(ct, Ty::Never | Ty::Error) && !self.unify(c.ty, Ty::Bool) {
            let msg = format!("the condition must be `bool`, found `{}`", self.show(c.ty));
            self.push(
                Diagnostic::error("E0440", cond.span, msg)
                    .with_help("compare explicitly, for example `x != 0`"),
            );
        }
        c
    }

    fn int_literal(&mut self, digits: &str, suffix: Option<&str>, negative: bool, span: Span) -> ir::Expr {
        let loc = self.loc(span);
        let ty = match suffix {
            Some(s) => match IntTy::from_name(s) {
                Some(t) => Ty::Int(t),
                None => {
                    self.err("E0200", span, "128-bit integers are not yet supported by stage0");
                    return error_expr(loc);
                }
            },
            None => self.fresh(Class::Int),
        };
        let Some(v) = parse_int(digits).filter(|&v| v <= u64::MAX as u128 + 1) else {
            self.err("E0105", span, "integer literal is too large for any integer type");
            return error_expr(loc);
        };
        let value = if negative { -(v as i128) } else { v as i128 };
        ir::Expr { kind: ir::ExprKind::Int(value), ty, loc }
    }

    fn float_literal(&mut self, text: &str, suffix: Option<&str>, span: Span) -> ir::Expr {
        let loc = self.loc(span);
        match suffix {
            Some(s) => {
                let t = if s == "f32" { FloatTy::F32 } else { FloatTy::F64 };
                match parse_float(text, t) {
                    Some(v) => ir::Expr { kind: ir::ExprKind::Float(v), ty: Ty::Float(t), loc },
                    None => {
                        self.err("E0105", span, format!("the literal does not fit in `{}`", t.name()));
                        error_expr(loc)
                    }
                }
            }
            None => {
                let ty = self.fresh(Class::Float);
                ir::Expr { kind: ir::ExprKind::FloatLit(text.to_string()), ty, loc }
            }
        }
    }

    fn unary(&mut self, op: UnOp, operand: &ast::Expr, span: Span) -> ir::Expr {
        // `-` directly applied to an integer literal is part of the literal,
        // so `-128i8` is in range ([lex.literal.int]).
        if op == UnOp::Neg {
            if let A::Int { digits, suffix } = &operand.kind {
                return self.int_literal(digits, suffix.as_deref(), true, span);
            }
        }
        let loc = self.loc(span);
        if op == UnOp::Deref {
            return self.deref_expr(operand, span);
        }
        let v = self.expr(operand);
        let ok = match op {
            UnOp::Deref => unreachable!(),
            UnOp::Not => {
                let r = self.resolve(v.ty);
                matches!(r, Ty::Never | Ty::Error) || self.unify(v.ty, Ty::Bool)
            }
            UnOp::Neg => self.require(v.ty, Class::Num),
            UnOp::BitNot => self.require(v.ty, Class::Int),
        };
        if !ok {
            let sym = match op {
                UnOp::Neg => "-",
                UnOp::Not => "!",
                UnOp::BitNot => "~",
                UnOp::Deref => "*",
            };
            let mut d = Diagnostic::error(
                "E0405",
                span,
                format!("the operator `{}` is not defined for `{}`", sym, self.show(v.ty)),
            );
            let t = self.resolve(v.ty);
            if op == UnOp::Not && (matches!(t, Ty::Int(_)) || self.class_of(v.ty) == Some(Class::Int)) {
                d = d.with_help("use `~` for bitwise NOT of an integer");
            } else if op == UnOp::BitNot && t == Ty::Bool {
                d = d.with_help("use `!` for logical NOT");
            }
            self.push(d);
            return error_expr(loc);
        }
        let ty = v.ty;
        ir::Expr { kind: ir::ExprKind::Unary(op, Box::new(v)), ty, loc }
    }

    /// Type rules of binary operators ([expr.op], [types.int],
    /// [types.float]). Returns the result type.
    #[allow(clippy::too_many_lines)] // size debt: split this function
    fn binary_types(&mut self, op: BinOp, l: Ty, r: Ty, op_span: Span) -> Ty {
        let (rl, rr) = (self.resolve(l), self.resolve(r));
        let never = |t: Ty| t == Ty::Never;
        let not_defined = |me: &mut Self, t: Ty| {
            let mut d = Diagnostic::error(
                "E0405",
                op_span,
                format!("the operator `{}` is not defined for `{}`", op.symbol(), me.show(t)),
            );
            let rt = me.resolve(t);
            if rt == Ty::Bool && matches!(op, BinOp::BitAnd | BinOp::BitOr) {
                d = d.with_help(format!("use `{}{}` for logical operators", op.symbol(), op.symbol()));
            }
            me.push(d);
            Ty::Error
        };
        match op {
            BinOp::And | BinOp::Or => {
                for t in [l, r] {
                    if !never(self.resolve(t)) && !self.unify(t, Ty::Bool) {
                        let msg =
                            format!("`{}` needs `bool` operands, found `{}`", op.symbol(), self.show(t));
                        self.err("E0401", op_span, msg);
                        return Ty::Error;
                    }
                }
                Ty::Bool
            }
            BinOp::Shl | BinOp::Shr => {
                if !self.require(l, Class::Int) {
                    return not_defined(self, l);
                }
                if !self.require(r, Class::Int) {
                    return not_defined(self, r);
                }
                if never(rl) || never(rr) {
                    Ty::Never
                } else {
                    l
                }
            }
            _ if op.is_comparison()
                && matches!(rl, Ty::Str | Ty::String)
                && matches!(rr, Ty::Str | Ty::String)
                && rl != rr =>
            {
                // A `String` compares with a `str` by its contents ([expr.op]).
                Ty::Bool
            }
            // Comparing aggregates is defined ([expr.op]) but needs the
            // derived comparisons of v0.07.
            _ if op.is_comparison() && (self.aggregate(rl) || self.aggregate(rr)) => {
                let what = if self.aggregate(rl) { rl } else { rr };
                self.push(
                    Diagnostic::error(
                        "E0200",
                        op_span,
                        format!("comparing values of type `{}` with `{}` is not yet supported by stage0", self.show(what), op.symbol()),
                    )
                    .with_help("compare the parts (fields, elements, `is Some(x)`) instead; derived comparisons arrive in v0.07"),
                );
                Ty::Error
            }
            _ => {
                // Both operands have the same type (no implicit promotion).
                let joined = if never(rl) {
                    r
                } else if never(rr) || self.unify(l, r) {
                    l
                } else {
                    let msg = format!(
                        "mismatched types: `{}` operands are `{}` and `{}`",
                        op.symbol(),
                        self.show(l),
                        self.show(r)
                    );
                    self.push(Diagnostic::error("E0401", op_span, msg).with_help(
                        "convert one operand with `as` (lossless) or `as!` (wrapping or rounding)",
                    ));
                    return Ty::Error;
                };
                let t = self.resolve(joined);
                let defined = match op {
                    BinOp::Add | BinOp::Sub | BinOp::Mul | BinOp::Div | BinOp::Rem => {
                        self.require(joined, Class::Num)
                    }
                    BinOp::BitAnd | BinOp::BitOr | BinOp::BitXor => self.require(joined, Class::Int),
                    _ => {
                        matches!(
                            t,
                            Ty::Int(_)
                                | Ty::Float(_)
                                | Ty::Bool
                                | Ty::Str
                                | Ty::String
                                | Ty::Char
                                | Ty::Infer(_)
                                | Ty::Never
                                | Ty::Error
                        ) || (matches!(t, Ty::Ptr(_)) && matches!(op, BinOp::Eq | BinOp::Ne))
                    }
                };
                if !defined {
                    return not_defined(self, joined);
                }
                if op.is_comparison() {
                    Ty::Bool
                } else if never(rl) && never(rr) {
                    Ty::Never
                } else {
                    joined
                }
            }
        }
    }

    /// Tuples, arrays, slices, `Option` and `Result`: the built-in types
    /// whose comparisons stage0 does not implement yet.
    fn aggregate(&self, t: Ty) -> bool {
        match self.resolve(t) {
            Ty::Tuple(_) | Ty::Array(_) | Ty::Slice(_) => true,
            t => self.generic_of(t).is_some(),
        }
    }

    #[allow(clippy::too_many_lines)] // size debt: split this function
    fn cast(&mut self, kind: CastKind, inner: &ast::Expr, target: &ast::TypeExpr, span: Span) -> ir::Expr {
        let loc = self.loc(span);
        let mut v = self.expr(inner);
        let target_ty = self.g.resolve_type(target, self.self_ty);
        if matches!(self.resolve(v.ty), Ty::Ptr(_)) || matches!(target_ty, Ty::Ptr(_)) {
            return self.pointer_cast(v, target_ty, kind, span);
        }
        // A borrow converts as the value it borrows.
        while matches!(self.resolve(v.ty), Ty::Ref(_)) {
            v = self.deref_value(v);
        }
        if kind == CastKind::Checked {
            self.err("E0200", span, "`as?` is not yet supported by stage0 (it needs optional types)");
            return error_expr(loc);
        }
        let wrapping = kind == CastKind::Wrapping;
        // Unsuffixed literals take the target type directly when that loses
        // nothing ([types.conv]).
        match (self.class_of(v.ty), target_ty) {
            (Some(Class::Int), Ty::Int(_)) | (Some(Class::Float), Ty::Float(_)) if !wrapping => {
                self.unify(v.ty, target_ty);
                return ir::Expr { kind: v.kind, ty: target_ty, loc: v.loc };
            }
            (Some(Class::Int), Ty::Float(f)) => {
                if let ir::ExprKind::Int(i) = v.kind {
                    let limit = 1i128 << f.mantissa_digits();
                    if -limit <= i && i <= limit {
                        self.unify(v.ty, Ty::Int(IntTy::I64));
                        return ir::Expr { kind: ir::ExprKind::Float(i as f64), ty: target_ty, loc };
                    }
                }
                self.unify(v.ty, Ty::Int(IntTy::I64));
            }
            (Some(Class::Float), _) => {
                self.unify(v.ty, Ty::Float(FloatTy::F64));
            }
            (Some(_), _) => {
                self.unify(v.ty, Ty::Int(IntTy::I64));
            }
            _ => {}
        }
        let src = self.resolve(v.ty);
        if let (Ty::Enum(eid), Ty::Int(t)) = (src, target_ty) {
            if self.c_like(eid) {
                let e = &self.g.enums[eid as usize];
                let tag_ty = e.tag_ty;
                let tags = e.variants.iter().map(|v| v.tag).collect();
                let tag = ir::Expr { kind: ir::ExprKind::Tag(Box::new(v), tags), ty: Ty::Int(tag_ty), loc };
                if tag_ty == t {
                    return tag;
                }
                if !wrapping && !tag_ty.converts_losslessly_to(t) {
                    let msg = format!(
                        "the tags of `{}` are `{}`, which cannot be converted to `{}` without possible loss",
                        self.show(src),
                        tag_ty.name(),
                        t.name()
                    );
                    self.push(Diagnostic::error("E0420", span, msg).with_help("use `as!` to wrap"));
                    return error_expr(loc);
                }
                let conv = if wrapping { Conversion::Wrapping } else { Conversion::Lossless };
                return ir::Expr { kind: ir::ExprKind::Convert(conv, Box::new(tag)), ty: target_ty, loc };
            }
            let name = self.show(src);
            self.push(
                Diagnostic::error(
                    "E0401",
                    span,
                    format!("cannot convert `{}` to `{}` with `as`", name, t.name()),
                )
                .with_help(
                    "only enums with a tag type and no payloads convert to integers: `enum E: u8 { ... }`",
                ),
            );
            return error_expr(loc);
        }
        let lossless = match (src, target_ty) {
            (Ty::Error, _) | (_, Ty::Error) => return error_expr(loc),
            (Ty::Never, _) => return v,
            (s, t) if s == t => {
                v.ty = target_ty;
                return v;
            }
            (Ty::Int(s), Ty::Int(t)) => s.converts_losslessly_to(t),
            (Ty::Bool, Ty::Int(_)) => true,
            // A char is a scalar value, at most 0x10FFFF ([types.char]).
            (Ty::Char, Ty::Int(t)) => IntTy::U32.converts_losslessly_to(t) || t == IntTy::I32,
            (Ty::Int(IntTy::U8), Ty::Char) => true,
            (Ty::Int(_), Ty::Char) => {
                let msg = format!("cannot convert `{}` to `char` with `as`", self.show(v.ty));
                self.push(Diagnostic::error("E0401", span, msg).with_help(
                    "only `u8` converts to `char` with `as`; use `char.from_u32(v)`, which returns `char?`",
                ));
                return error_expr(loc);
            }
            (Ty::Int(s), Ty::Float(f)) => s.converts_losslessly_to_float(f),
            (Ty::Float(FloatTy::F32), Ty::Float(FloatTy::F64)) => true,
            (Ty::Float(_), Ty::Float(_)) | (Ty::Float(_), Ty::Int(_)) => false,
            _ => {
                let msg =
                    format!("cannot convert `{}` to `{}` with `as`", self.show(v.ty), self.show(target_ty));
                self.err("E0401", span, msg);
                return error_expr(loc);
            }
        };
        let conv = if wrapping {
            Conversion::Wrapping
        } else if lossless {
            Conversion::Lossless
        } else {
            let help = match (src, target_ty) {
                (Ty::Float(_), Ty::Int(_)) => {
                    "use `as!` to truncate toward zero (saturating at the limits, NaN to 0)"
                }
                (_, Ty::Float(_)) => "use `as!` to round to the nearest representable value",
                _ => "use `as!` to truncate or wrap; `as?` (checked) comes with optional types",
            };
            self.push(
                Diagnostic::error(
                    "E0420",
                    span,
                    format!(
                        "`{}` cannot be converted to `{}` without possible loss",
                        self.show(v.ty),
                        target_ty.name()
                    ),
                )
                .with_help(help),
            );
            return error_expr(loc);
        };
        ir::Expr { kind: ir::ExprKind::Convert(conv, Box::new(v)), ty: target_ty, loc }
    }

    fn if_expr(
        &mut self,
        cond: &ast::Expr,
        then: &ast::Block,
        else_: Option<&ast::Expr>,
        hint: Option<Ty>,
        span: Span,
    ) -> ir::Expr {
        let loc = self.loc(span);
        self.scopes.push(Vec::new());
        let c = self.cond(cond);
        let then_b = self.block_hint(then, hint);
        self.pop_cond_scope();
        let hint = hint.or(Some(then_b.ty));
        let Some(else_e) = else_ else {
            let tt = self.resolve(then_b.ty);
            if !matches!(tt, Ty::Unit | Ty::Never | Ty::Error) && !self.unify(then_b.ty, Ty::Unit) {
                let msg = format!(
                    "`if` without `else` must have type `()`, but its block has type `{}`",
                    self.show(then_b.ty)
                );
                self.push(
                    Diagnostic::error("E0401", then.span, msg)
                        .with_help("add an `else` branch, or end the block's last expression with `;`"),
                );
            }
            return ir::Expr { kind: ir::ExprKind::If(Box::new(c), then_b, None), ty: Ty::Unit, loc };
        };
        let else_b = match &else_e.kind {
            A::Block(b) => self.block_hint(b, hint),
            _ => {
                let e = self.expr_hint(else_e, hint);
                let ty = e.ty;
                ir::Block { stmts: Vec::new(), tail: Some(Box::new(e)), ty }
            }
        };
        let (mut then_b, mut else_b) = (then_b, else_b);
        let (tt, et) = (self.resolve(then_b.ty), self.resolve(else_b.ty));
        // A borrow in one branch and a value in the other: the borrow is
        // read as the value ([own.ref]).
        if tt != Ty::Never && et != Ty::Never && matches!(tt, Ty::Ref(_)) != matches!(et, Ty::Ref(_)) {
            let b = if matches!(tt, Ty::Ref(_)) { &mut then_b } else { &mut else_b };
            if let Some(tail) = b.tail.take() {
                let v = self.deref_value(*tail);
                b.ty = v.ty;
                b.tail = Some(Box::new(v));
            }
        }
        let (tt, et) = (self.resolve(then_b.ty), self.resolve(else_b.ty));
        let ty = if tt == Ty::Never {
            else_b.ty
        } else if et == Ty::Never || self.unify(then_b.ty, else_b.ty) {
            then_b.ty
        } else {
            let msg = format!(
                "`if` and `else` have different types: `{}` and `{}`",
                self.show(then_b.ty),
                self.show(else_b.ty)
            );
            self.err("E0401", else_e.span, msg);
            Ty::Error
        };
        ir::Expr { kind: ir::ExprKind::If(Box::new(c), then_b, Some(else_b)), ty, loc }
    }

    #[allow(clippy::cognitive_complexity, clippy::excessive_nesting, clippy::too_many_lines)] // size debt: split this function
    fn call(&mut self, callee: &ast::Expr, args: &[ast::Arg], span: Span) -> ir::Expr {
        let loc = self.loc(span);
        if let Some(e) = self.std_generic_call(callee, args, span) {
            return e;
        }
        match &callee.kind {
            A::Instantiate { base, args: targs } => {
                if let A::Name(id) = &base.kind {
                    if self.lookup(&id.name).is_none() {
                        if let Some(Item::Fn(f)) = self.g.items.get(&id.name).copied() {
                            return self.explicit_call(f, targs, args, span);
                        }
                    }
                }
            }
            A::Index { base, index } => {
                if let A::Name(id) = &base.kind {
                    if self.lookup(&id.name).is_none() {
                        if let Some(Item::Fn(f)) = self.g.items.get(&id.name).copied() {
                            return self.explicit_call(f, std::slice::from_ref(index), args, span);
                        }
                    }
                }
            }
            A::InferredVariant(name) => return self.inferred_variant(name, Some(args), None, span),
            A::Name(id) if self.prelude_variant(&id.name).is_some() => {
                return self.prelude_ctor(id, Some(args), None, span);
            }
            A::Field { base, name } => {
                if let Some(eid) = self.enum_name(base) {
                    let Ty::Enum(eid) = self.fresh_nominal(Ty::Enum(eid)) else { unreachable!() };
                    return self.enum_path(eid, name, Some(args), span);
                }
            }
            A::Name(id)
                if matches!(
                    id.name.as_str(),
                    "panic" | "assert" | "assert_eq" | "assert_ne" | "unreachable" | "todo"
                ) && self.lookup(&id.name).is_none()
                    && !self.g.items.contains_key(&id.name)
                    && !self.const_ctx =>
            {
                return self.panic_builtin(&id.name, args, span);
            }
            _ => {}
        }
        if self.const_ctx {
            if let A::Name(id) = &callee.kind {
                if let Some(Item::Struct(sid)) = self.g.items.get(&id.name).copied() {
                    return self.tuple_struct(sid, args, span);
                }
            }
            self.err(
                "E1004",
                span,
                "not a constant expression: function calls need `comptime` (not in the core profile)",
            );
            return error_expr(loc);
        }
        // A local of a function type.
        if let A::Name(id) = &callee.kind {
            if self.lookup(&id.name).is_some() {
                let c = self.expr(callee);
                return self.call_value(c, &id.name, args, span);
            }
        }
        let path = path_of(callee);
        let path_refs: Option<Vec<&str>> = path.as_ref().map(|p| p.iter().map(|s| s.as_str()).collect());
        if let Some(p) = path_refs.as_deref() {
            if let Some(e) = self.std_path_call(p, args, span) {
                return e;
            }
        }
        if let A::Field { base, name } = &callee.kind {
            if !matches!(path_refs.as_deref(), Some(["std", ..])) {
                return self.method_call(base, name, args, span);
            }
        }
        let item = match path_refs.as_deref() {
            Some([name]) if self.lookup(name).is_none() => self.g.items.get(*name).copied(),
            _ => None,
        };
        match item {
            Some(Item::Fn(i)) => return self.user_call(i, None, args, span),
            Some(Item::Struct(sid)) => return self.tuple_struct(sid, args, span),
            _ => {}
        }
        if let (Some(["Self"]), Some(Ty::Struct(sid))) = (path_refs.as_deref(), self.self_ty) {
            return self.tuple_struct(sid, args, span);
        }
        // Built-ins: plain positional arguments.
        for a in args {
            if let Some(l) = &a.label {
                self.err("E0430", l.span, format!("argument label `{}` does not match a parameter", l.name));
                return error_expr(loc);
            }
            if a.mode != ParamMode::Borrow {
                self.err("E0504", a.value.span, "unexpected `mut` marker on an argument");
                return error_expr(loc);
            }
        }
        match path_refs.as_deref() {
            Some([name]) if self.lookup(name).is_some() => {
                self.err("E0200", callee.span, "calling a local value is not yet supported by stage0");
                error_expr(loc)
            }
            Some([name]) if matches!(item, Some(Item::Const(_) | Item::Static(_))) => {
                self.err("E0401", callee.span, format!("`{}` is a value, not a function", name));
                error_expr(loc)
            }
            Some([name]) if Builtin::from_name(name).is_some() => {
                let b = Builtin::from_name(name).unwrap();
                if args.len() != 1 {
                    self.err(
                        "E0402",
                        span,
                        format!("`{}` takes 1 argument but {} were given", name, args.len()),
                    );
                    return error_expr(loc);
                }
                match self.format_parts(&args[0].value) {
                    Some(parts) => ir::Expr { kind: ir::ExprKind::Print(b, parts), ty: Ty::Unit, loc },
                    None => error_expr(loc),
                }
            }
            Some(["std", "process", "exit"]) => {
                if args.len() != 1 {
                    self.err(
                        "E0402",
                        span,
                        format!("`std.process.exit` takes 1 argument but {} were given", args.len()),
                    );
                    return error_expr(loc);
                }
                let code = self.expr(&args[0].value);
                self.coerce(code.ty, Ty::Int(IntTy::I32), args[0].value.span, "expected");
                ir::Expr { kind: ir::ExprKind::Exit(Box::new(code)), ty: Ty::Never, loc }
            }
            Some(["std", ..]) => {
                self.err(
                    "E0200",
                    callee.span,
                    "this standard library function is not yet supported by stage0",
                );
                error_expr(loc)
            }
            Some([name]) => {
                let id = ast::Ident { name: name.to_string(), span: callee.span };
                self.unknown_name(&id);
                error_expr(loc)
            }
            _ => {
                self.err(
                    "E0200",
                    callee.span,
                    "calling this kind of expression is not yet supported by stage0",
                );
                error_expr(loc)
            }
        }
    }

    /// `Meters(3.0)`: construction of a tuple struct ([expr.construct]).
    fn tuple_struct(&mut self, sid: u32, args: &[ast::Arg], span: Span) -> ir::Expr {
        let loc = self.loc(span);
        let info = &self.g.structs[sid as usize];
        let name = info.decl.name.name.clone();
        if !matches!(info.decl.kind, ast::StructKind::Tuple(_)) {
            let help = match info.decl.kind {
                ast::StructKind::Unit => {
                    format!("`{}` is a unit struct; write `{}` without parentheses", name, name)
                }
                _ => format!("construct it with braces: `{} {{ ... }}`", name),
            };
            self.push(
                Diagnostic::error("E0401", span, format!("`{}` is a struct type, not a function", name))
                    .with_help(help),
            );
            for a in args {
                self.expr(&a.value);
            }
            return error_expr(loc);
        }
        let tys: Vec<Ty> = info.fields.iter().map(|f| f.ty).collect();
        if args.len() != tys.len() {
            for a in args {
                self.expr(&a.value);
            }
            let s = if tys.len() == 1 { "" } else { "s" };
            self.err(
                "E0402",
                span,
                format!(
                    "`{}` has {} field{} but {} {} given",
                    name,
                    tys.len(),
                    s,
                    args.len(),
                    if args.len() == 1 { "was" } else { "were" }
                ),
            );
            return error_expr(loc);
        }
        let mut fields = Vec::new();
        let mut ok = true;
        for (i, (a, t)) in args.iter().zip(tys).enumerate() {
            if let Some(l) = &a.label {
                self.err("E0430", l.span, "the fields of a tuple struct have no names; remove the label");
                ok = false;
            }
            if a.mode == ParamMode::Mut {
                self.err(
                    "E0504",
                    a.value.span,
                    "unexpected `mut` marker: constructors take their fields by value",
                );
                ok = false;
            }
            let v = self.expr(&a.value);
            ok &= self.coerce(v.ty, t, a.value.span, "expected");
            fields.push((i as u32, v));
        }
        if !ok {
            return error_expr(loc);
        }
        ir::Expr { kind: ir::ExprKind::Struct(sid, fields), ty: Ty::Struct(sid), loc }
    }

    /// Whether `e` is a place expression rooted at a local or a static.
    fn is_place_expr(&self, e: &ast::Expr) -> bool {
        match &e.kind {
            A::Paren(x) => self.is_place_expr(x),
            A::Name(id) => {
                self.lookup(&id.name).is_some() || matches!(self.g.items.get(&id.name), Some(Item::Static(_)))
            }
            A::Field { base, .. } | A::TupleField { base, .. } => self.is_place_expr(base),
            A::Unary { op: UnOp::Deref, operand } => self.is_place_expr(operand),
            A::Index { base, index } => {
                !matches!(index.kind, A::Range { .. }) && self.is_place_expr(base) && !self.index_hook(base)
            }
            _ => false,
        }
    }

    /// `x.m(args)` and `Type.f(args)` ([expr.method]).
    fn method_call(
        &mut self,
        base: &ast::Expr,
        name: &ast::Ident,
        args: &[ast::Arg],
        span: Span,
    ) -> ir::Expr {
        let outer = std::mem::take(&mut self.recv_let);
        let e = self.method_call_inner(base, name, args, span);
        let stmts = std::mem::replace(&mut self.recv_let, outer);
        if stmts.is_empty() {
            return e;
        }
        // `{ const (recv) = make_ref(); (*recv).m(args) }`
        let (ty, loc) = (e.ty, e.loc);
        ir::Expr { kind: ir::ExprKind::Block(ir::Block { stmts, tail: Some(Box::new(e)), ty }), ty, loc }
    }

    #[allow(clippy::cognitive_complexity, clippy::too_many_lines)] // size debt: split this function
    fn method_call_inner(
        &mut self,
        base: &ast::Expr,
        name: &ast::Ident,
        args: &[ast::Arg],
        span: Span,
    ) -> ir::Expr {
        let loc = self.loc(span);
        // `Point.new(...)`, `T.default()`: an associated function (or a
        // method called with an explicit `self` argument).
        if let Some(t) = self.type_path(base) {
            return self.assoc_call(t, name, args, span);
        }
        // `Ord.cmp(a, b)`: a trait method by path.
        if let A::Name(id) = &base.kind {
            if self.lookup(&id.name).is_none() {
                if let Some(Item::Trait(tid)) = self.g.items.get(&id.name).copied() {
                    return self.trait_path_call(tid, name, args, span);
                }
            }
        }
        let recv = if self.is_place_expr(base) {
            match self.place(base) {
                Some((p, t)) => Recv::Place(p, t),
                None => {
                    for a in args {
                        self.expr(&a.value);
                    }
                    return error_expr(loc);
                }
            }
        } else if self.mut_index_root(base) {
            // `arena[id].name.push_str(s)`: the element through `index_mut`.
            let saved = self.assign_lets.replace(Vec::new());
            let r = self.place(base);
            let lets = std::mem::replace(&mut self.assign_lets, saved).unwrap();
            self.recv_let.extend(lets);
            match r {
                Some((p, t)) => Recv::Place(p, t),
                None => {
                    self.skip_args(Some(args));
                    return error_expr(loc);
                }
            }
        } else {
            Recv::Value(self.expr(base))
        };
        // Methods of a borrowed value ([expr.method]).
        let recv = match recv {
            Recv::Place(mut p, mut t) if matches!(self.resolve(t), Ty::Ref(_)) => {
                while let Some(Ty::Ref(r)) = Some(self.resolve(t)) {
                    p.path.push(ir::Proj::Deref);
                    t = self.g.refs[r as usize].0;
                }
                Recv::Place(p, t)
            }
            // A `mut ref` result can receive a `mut self` call: it is held
            // in a hidden local whose target is the receiver place.
            Recv::Value(v)
                if matches!(self.resolve(v.ty), Ty::Ref(r) if self.g.refs[r as usize].1
                    && !matches!(self.resolve(self.g.refs[r as usize].0), Ty::Ref(_))) =>
            {
                let Ty::Ref(r) = self.resolve(v.ty) else { unreachable!() };
                let inner = self.g.refs[r as usize].0;
                let tmp = self.declare("(recv)", base.span, v.ty, LocalKind::Const);
                self.scopes.last_mut().unwrap().pop();
                self.recv_let.push(ir::Stmt::Let(tmp, Some(v)));
                Recv::Place(ir::Place { root: ir::Root::Local(tmp), path: vec![ir::Proj::Deref] }, inner)
            }
            Recv::Value(v) if matches!(self.resolve(v.ty), Ty::Ref(_)) => {
                let mut v = v;
                while matches!(self.resolve(v.ty), Ty::Ref(_)) {
                    v = self.deref_value(v);
                }
                Recv::Value(v)
            }
            r => r,
        };
        let mut slot = Some(recv);
        if let Some(e) = self.std_method(&mut slot, base, name, args, span) {
            return e;
        }
        let mut recv = slot.unwrap();
        // Methods of the boxed value ([mem.box]).
        recv = match recv {
            Recv::Place(mut p, mut t) => {
                self.deref_place(&mut p, &mut t);
                Recv::Place(p, t)
            }
            Recv::Value(v) => Recv::Value(self.auto_deref(v)),
        };
        let rt = match &recv {
            Recv::Place(_, t) => *t,
            Recv::Value(v) => v.ty,
        };
        // Inherent methods take precedence over trait methods ([expr.method]).
        let inherent = self
            .g
            .methods(self.g.nominal_template(self.resolve(rt)))
            .is_some_and(|m| m.contains_key(&name.name));
        if !inherent {
            let before = self.g.diags.error_count();
            if let Some((f, known)) = self.trait_method(rt, &name.name, Some(name.span)) {
                return self.method_with(f, known, recv, base, name, args, span);
            }
            if self.g.diags.error_count() > before {
                // Ambiguous (E0720): reported.
                self.skip_args(Some(args));
                return error_expr(self.loc(span));
            }
        }
        if matches!(self.resolve(rt), Ty::Float(_)) || self.class_of(rt) == Some(Class::Float) {
            let v = match recv {
                Recv::Place(p, _) => {
                    let rloc = self.loc(base.span);
                    self.place_expr(&p, rloc)
                }
                Recv::Value(v) => v,
            };
            return self.float_call(v, name, args, span);
        }
        if self.resolve(rt) == Ty::Str {
            let v = match recv {
                Recv::Place(p, _) => {
                    let rloc = self.loc(base.span);
                    self.place_expr(&p, rloc)
                }
                Recv::Value(v) => v,
            };
            return self.str_call(v, name, args, span);
        }
        if name.name == "take_out" && matches!(self.generic_of(rt), Some((_, ir::Generic::Option, _))) {
            return self.option_take_out(base, args, span);
        }
        if self.generic_of(rt).is_some() {
            let v = match recv {
                Recv::Place(p, _) => {
                    let rloc = self.loc(base.span);
                    self.place_expr(&p, rloc)
                }
                Recv::Value(v) => v,
            };
            return self.prelude_method(v, name, args, span);
        }
        // A method of a generic type: the receiver's type arguments bind
        // the impl's parameters.
        let rt_r = self.resolve(rt);
        let mut known = Vec::new();
        if let Some((_, args_)) = self.g.nominal_args(rt_r).or_else(|| match rt_r {
            Ty::Slice(_) => Some((rt_r, Vec::new())),
            _ => None,
        }) {
            let tpl = self.g.nominal_template(rt_r);
            if let Some(&f) = self.g.methods(tpl).and_then(|m| m.get(&name.name)) {
                if let Some(owner) = self.g.fns[f].owner {
                    let mut binds = Vec::new();
                    let gens = self.g.fns[f].generics.clone();
                    self.g.match_ty(owner, rt_r, &gens, &mut binds);
                    known = binds;
                }
                let _ = args_;
            }
        }
        let method = match self.g.nominal_template(self.resolve(rt)) {
            Ty::Error => None,
            Ty::Enum(eid) => {
                let tname = self.show(rt);
                match self.g.enums[eid as usize].methods.get(&name.name).copied() {
                    Some(idx) if self.g.sigs[idx].has_self => Some(idx),
                    Some(_) => {
                        self.push(
                            Diagnostic::error(
                                "E0403",
                                name.span,
                                format!(
                                    "`{}` is an associated function of `{}`, not a method",
                                    name.name, tname
                                ),
                            )
                            .with_help(format!("call it as `{}.{}(...)`", tname, name.name)),
                        );
                        None
                    }
                    None if name.name == "drop" && self.has_drop_impl(rt) => {
                        self.push(
                            Diagnostic::error(
                                "E0403",
                                name.span,
                                format!("`drop` of `{}` cannot be called directly", tname),
                            )
                            .with_help("the compiler calls `drop` when the value is destroyed ([own.drop])"),
                        );
                        None
                    }
                    None => {
                        self.err("E0403", name.span, format!("`{}` has no method `{}`", tname, name.name));
                        None
                    }
                }
            }
            Ty::Struct(sid) => {
                let info = &self.g.structs[sid as usize];
                let tname = info.decl.name.name.clone();
                match info.methods.get(&name.name) {
                    Some(&idx) if self.g.sigs[idx].has_self => Some(idx),
                    Some(_) => {
                        self.push(
                            Diagnostic::error(
                                "E0403",
                                name.span,
                                format!(
                                    "`{}` is an associated function of `{}`, not a method",
                                    name.name, tname
                                ),
                            )
                            .with_help(format!("call it as `{}.{}(...)`", tname, name.name)),
                        );
                        None
                    }
                    None => {
                        let mut d = Diagnostic::error(
                            "E0403",
                            name.span,
                            format!("`{}` has no method `{}`", tname, name.name),
                        );
                        if info.fields.iter().any(|f| f.name == name.name) {
                            d = d.with_help(format!(
                                "`{}` is a field; read it without parentheses",
                                name.name
                            ));
                        } else if name.name == "drop" && info.drop_fn.is_some() {
                            d = Diagnostic::error(
                                "E0403",
                                name.span,
                                format!("`drop` of `{}` cannot be called directly", tname),
                            )
                            .with_help("the compiler calls `drop` when the value is destroyed ([own.drop])");
                        }
                        self.push(d);
                        None
                    }
                }
            }
            Ty::Slice(_) if self.g.slice_methods.contains_key(&name.name) => {
                Some(self.g.slice_methods[&name.name])
            }
            other => {
                let msg = format!("the type `{}` has no method `{}`", self.show(other), name.name);
                self.err("E0403", name.span, msg);
                None
            }
        };
        let Some(idx) = method else {
            for a in args {
                self.expr(&a.value);
            }
            return error_expr(loc);
        };
        self.method_with(idx, known, recv, base, name, args, span)
    }

    /// Calls method `idx` on the receiver; `known` are the generic
    /// arguments the receiver's type determines.
    #[allow(clippy::too_many_arguments)]
    #[allow(clippy::excessive_nesting)] // size debt: split this function
    fn method_with(
        &mut self,
        idx: usize,
        known: Vec<(u32, Ty)>,
        recv: Recv,
        base: &ast::Expr,
        name: &ast::Ident,
        args: &[ast::Arg],
        span: Span,
    ) -> ir::Expr {
        let loc = self.loc(span);
        if !self.g.sigs[idx].has_self {
            let msg = format!("`{}` is an associated function, not a method", name.name);
            self.err("E0403", name.span, msg);
            for a in args {
                self.expr(&a.value);
            }
            return error_expr(loc);
        }
        // A `mut self` receiver must be a mutable place.
        let recv = if self.g.sigs[idx].params[0].mode == ParamMode::Mut {
            match recv {
                // A slice method that modifies the elements needs a mutable
                // view ([types.slice]).
                Recv::Place(p, t) if matches!(self.resolve(t), Ty::Slice(_)) => {
                    let ir::Root::Local(l) = p.root else { unreachable!("a slice static") };
                    let mutable_view = p.path.is_empty()
                        && (matches!(self.locals[l].kind, LocalKind::Param(ParamMode::Mut))
                            || self.mut_views.contains(&l));
                    if !mutable_view {
                        self.push(
                            Diagnostic::error(
                                "E0503",
                                base.span,
                                format!("cannot call `{}` on `{}`: slice views are read-only", name.name, self.place_name(&p)),
                            )
                            .with_help("bind a mutable view with `mut ref v = xs[..]`, or pass one to a `mut` parameter"),
                        );
                        self.skip_args(Some(args));
                        return error_expr(loc);
                    }
                    self.capture(l, true);
                    Recv::Place(p, t)
                }
                Recv::Place(p, t) if matches!(p.root, ir::Root::Local(l) if self.locals[l].name == "(recv)") => {
                    Recv::Place(p, t)
                }
                Recv::Place(..) => {
                    let verb = if name.name == "index_mut" {
                        // `arena[id] = v`, `arena[id].x += 1`.
                        "modify an element of".to_string()
                    } else {
                        format!("call `{}` (which takes `mut self`) on", name.name)
                    };
                    match self.mutable_place(base, &verb) {
                        Some((mut p, mut t)) => {
                            self.deref_place(&mut p, &mut t);
                            Recv::Place(p, t)
                        }
                        None => {
                            for a in args {
                                self.expr(&a.value);
                            }
                            return error_expr(loc);
                        }
                    }
                }
                Recv::Value(_) => {
                    self.push(
                        Diagnostic::error(
                            "E0503",
                            base.span,
                            format!(
                                "`{}` takes `mut self`, but this receiver is a temporary value",
                                name.name
                            ),
                        )
                        .with_help("store the value in a `var` first"),
                    );
                    for a in args {
                        self.expr(&a.value);
                    }
                    return error_expr(loc);
                }
            }
        } else {
            recv
        };
        self.user_call_known(idx, &known, Some((recv, base.span)), args, span)
    }

    /// `x.sqrt()`, `a.min(b)`, ...: the built-in float methods.
    /// `s.len()`, `s.is_empty()`, `s.byte_at(i)`.
    fn str_call(&mut self, recv: ir::Expr, name: &ast::Ident, args: &[ast::Arg], span: Span) -> ir::Expr {
        let loc = self.loc(span);
        let (f, arity, ty) = match name.name.as_str() {
            "len" => (ir::StrFn::Len, 0, Ty::Int(IntTy::Usize)),
            "is_empty" => (ir::StrFn::IsEmpty, 0, Ty::Bool),
            "byte_at" => (ir::StrFn::ByteAt, 1, Ty::Int(IntTy::U8)),
            _ => {
                self.skip_args(Some(args));
                self.push(
                    Diagnostic::error("E0403", name.span, format!("`str` has no method `{}`", name.name))
                        .with_help(
                            "stage0 supports `len`, `is_empty` and `byte_at`; the rest arrive in v0.06",
                        ),
                );
                return error_expr(loc);
            }
        };
        if args.len() != arity {
            self.skip_args(Some(args));
            let s = if arity == 1 { "" } else { "s" };
            let w = if args.len() == 1 { "was" } else { "were" };
            let msg = format!("`{}` takes {} argument{} but {} {} given", name.name, arity, s, args.len(), w);
            self.err("E0402", span, msg);
            return error_expr(loc);
        }
        let mut xs = vec![recv];
        for a in args {
            let usize_ty = Ty::Int(IntTy::Usize);
            let v = self.expr_hint(&a.value, Some(usize_ty));
            if !self.coerce(v.ty, usize_ty, a.value.span, "expected") {
                return error_expr(loc);
            }
            xs.push(v);
        }
        ir::Expr { kind: ir::ExprKind::StrCall(f, xs), ty, loc }
    }

    fn float_call(&mut self, recv: ir::Expr, name: &ast::Ident, args: &[ast::Arg], span: Span) -> ir::Expr {
        let loc = self.loc(span);
        let Some(f) = FloatFn::from_name(&name.name) else {
            let msg = format!("the type `{}` has no method `{}`", self.show(recv.ty), name.name);
            let mut d = Diagnostic::error("E0403", name.span, msg);
            if matches!(name.name.as_str(), "powi" | "powf" | "to_string" | "parse") {
                d = d.with_help(format!("`{}` is not yet supported by stage0", name.name));
            }
            self.push(d);
            for a in args {
                self.expr(&a.value);
            }
            return error_expr(loc);
        };
        if !matches!(self.resolve(recv.ty), Ty::Float(_)) {
            // An unsuffixed literal: the method needs to know its type.
            self.push(
                Diagnostic::error(
                    "E0404",
                    recv.loc.span,
                    "the float type of this value must be known to call a method",
                )
                .with_help("add a suffix such as `2.0f64`, or give the value a type"),
            );
            return error_expr(loc);
        }
        if args.len() != f.arity() {
            for a in args {
                self.expr(&a.value);
            }
            let s = if f.arity() == 1 { "" } else { "s" };
            let n = if args.len() == 1 { "was" } else { "were" };
            self.err(
                "E0402",
                span,
                format!("`{}` takes {} argument{} but {} {} given", name.name, f.arity(), s, args.len(), n),
            );
            return error_expr(loc);
        }
        let mut vals = vec![recv];
        for a in args {
            if let Some(l) = &a.label {
                self.err("E0430", l.span, format!("argument label `{}` does not match a parameter", l.name));
            }
            let v = self.expr(&a.value);
            let rt = vals[0].ty;
            self.coerce(v.ty, rt, a.value.span, "expected");
            vals.push(v);
        }
        let ty = if f.returns_bool() { Ty::Bool } else { vals[0].ty };
        ir::Expr { kind: ir::ExprKind::FloatCall(f, vals), ty, loc }
    }

    /// Whether `t` has a `Drop` implementation.
    fn has_drop_impl(&self, t: Ty) -> bool {
        match self.resolve(t) {
            Ty::Struct(s) => self.g.structs[s as usize].drop_fn.is_some(),
            Ty::Enum(e) => self.g.enums[e as usize].drop_fn.is_some(),
            _ => false,
        }
    }

    /// The IR expression reading a place.
    fn place_expr(&mut self, p: &ir::Place, loc: Loc) -> ir::Expr {
        let (mut e, mut t) = match p.root {
            ir::Root::Local(id) => (ir::ExprKind::Local(id), self.locals[id].ty),
            ir::Root::Static(i) => {
                let t = self.g.eval_static(i).map(|(t, _)| t).unwrap_or(Ty::Error);
                (ir::ExprKind::Static(i), t)
            }
        };
        for pr in &p.path {
            let base = Box::new(ir::Expr { kind: e, ty: t, loc });
            match pr {
                ir::Proj::Field(i) => {
                    let i = *i;
                    t = match self.resolve(t) {
                        Ty::Struct(s) => self.g.structs[s as usize].fields[i as usize].ty,
                        Ty::Tuple(id) => self.g.tuples[id as usize][i as usize],
                        Ty::Enum(en) => {
                            let (v, f) = ir::decode_variant_field(i);
                            self.g.enums[en as usize].variants[v as usize].fields[f as usize].ty
                        }
                        _ => Ty::Error,
                    };
                    e = ir::ExprKind::Field(base, i);
                }
                ir::Proj::Index(idx, _) => {
                    t = self.elem_of(t).unwrap_or(Ty::Error);
                    e = ir::ExprKind::Index(base, idx.clone());
                }
                ir::Proj::Deref => {
                    t = self.deref_target(t).unwrap_or(Ty::Error);
                    e = ir::ExprKind::Deref(base);
                }
            }
        }
        ir::Expr { kind: e, ty: t, loc }
    }

    /// A call to a function or method of this module ([expr.call],
    /// [own.param]). `recv` is the receiver of a method call, which is the
    /// `self` argument.
    fn user_call(
        &mut self,
        idx: usize,
        recv: Option<(Recv, Span)>,
        args: &[ast::Arg],
        span: Span,
    ) -> ir::Expr {
        self.user_call_known(idx, &[], recv, args, span)
    }

    /// A call of function `idx`. For a generic function, `known` gives the
    /// generic parameters the receiver's type determines; the others are
    /// inferred from the arguments and the expected type ([gen.decl]).
    fn user_call_known(
        &mut self,
        idx: usize,
        known: &[(u32, Ty)],
        recv: Option<(Recv, Span)>,
        args: &[ast::Arg],
        span: Span,
    ) -> ir::Expr {
        let loc = self.loc(span);
        let name = self.g.fns[idx].decl.name.name.clone();
        let decl = self.g.fns[idx].decl;
        if decl.unsafe_ || (decl.extern_c && !decl.safe) {
            let what = if decl.extern_c { "foreign" } else { "unsafe" };
            self.require_unsafe(span, &format!("calling the {} function `{}`", what, name));
        }
        let generic = !self.g.fns[idx].generics.is_empty() && self.g.fns[idx].inst.is_none();
        let (tys, sig) = if generic {
            let tys = self.fresh_args(idx, known);
            let sig = self.sig_for(idx, &tys);
            (tys, sig)
        } else {
            (Vec::new(), self.g.sigs[idx].clone())
        };
        let params = sig.params;
        let ret = sig.ret;
        let mut out = Vec::new();
        let two_phase = recv.as_ref().is_some_and(|_| params[0].mode == ParamMode::Mut);
        let explicit = if recv.is_some() { &params[1..] } else { &params[..] };
        if let Some((r, rspan)) = recv {
            let p = &params[0];
            let rloc = self.loc(rspan);
            match (p.mode, r) {
                (ParamMode::Mut, Recv::Place(pl, _)) => out.push(CallArg::Mut(pl, rloc)),
                (ParamMode::Mut, Recv::Value(_)) => unreachable!("checked by method_call"),
                (mode, r) => {
                    let v = match r {
                        Recv::Place(pl, _) => self.place_expr(&pl, rloc),
                        Recv::Value(v) => v,
                    };
                    out.push(if mode == ParamMode::Take { CallArg::Take(v) } else { CallArg::Borrow(v) });
                }
            }
        }
        self.std_callee = self.g.is_std(decl.name.span);
        let args_ok = self.call_args(&name, explicit, args, two_phase, &mut out, span);
        self.std_callee = false;
        if !args_ok {
            return error_expr(loc);
        }
        if generic {
            self.unify_assoc_args(idx, &tys);
            return ir::Expr { kind: ir::ExprKind::GenericCall(idx, tys, out), ty: ret, loc };
        }
        ir::Expr { kind: ir::ExprKind::Call(idx, out), ty: ret, loc }
    }

    /// Checks the explicit arguments of a call against `explicit` (after
    /// any receiver already in `out`), including exclusivity within the
    /// call ([own.excl]). Returns false if an error was reported.
    #[allow(clippy::excessive_nesting, clippy::too_many_lines)] // size debt: split this function
    fn call_args(
        &mut self,
        name: &str,
        explicit: &[SigParam],
        args: &[ast::Arg],
        two_phase: bool,
        out: &mut Vec<CallArg>,
        span: Span,
    ) -> bool {
        if args.len() != explicit.len() {
            for a in args {
                self.expr(&a.value);
            }
            let s = if explicit.len() == 1 { "" } else { "s" };
            self.err(
                "E0402",
                span,
                format!(
                    "`{}` takes {} argument{} but {} {} given",
                    name,
                    explicit.len(),
                    s,
                    args.len(),
                    if args.len() == 1 { "was" } else { "were" }
                ),
            );
            return false;
        }
        let mut ok = true;
        for (a, p) in args.iter().zip(explicit) {
            if let Some(l) = &a.label {
                if l.name != p.name {
                    self.push(
                        Diagnostic::error(
                            "E0430",
                            l.span,
                            format!("argument label `{}` does not match the parameter `{}`", l.name, p.name),
                        )
                        .with_help("labels must name the parameters in order"),
                    );
                    ok = false;
                }
            }
            match (p.mode, a.mode) {
                (ParamMode::Mut, ParamMode::Mut)
                    if self.elem_of(p.ty).is_some()
                        && matches!(&a.value.kind, A::Index { index, .. } if matches!(index.kind, A::Range { .. })) =>
                {
                    match self.mut_view(&a.value, p.ty) {
                        Some(arg) => out.push(arg),
                        None => ok = false,
                    }
                }
                (ParamMode::Mut, ParamMode::Mut) => {
                    let Some((place, lt)) = self.mutable_place(&a.value, "pass as `mut`") else {
                        ok = false;
                        continue;
                    };
                    if !self.unify(lt, p.ty) {
                        let msg = format!(
                            "mismatched types: the parameter `{}` is `mut {}`, but the argument is `{}`",
                            p.name,
                            self.show(p.ty),
                            self.show(lt)
                        );
                        self.err("E0401", a.value.span, msg);
                        ok = false;
                    }
                    out.push(CallArg::Mut(place, self.loc(a.value.span)));
                }
                (ParamMode::Mut, _) => {
                    self.expr(&a.value);
                    self.push(
                        Diagnostic::error(
                            "E0504",
                            a.value.span,
                            format!(
                                "`{}` takes `{}` as `mut`; the argument needs the `mut` marker",
                                name, p.name
                            ),
                        )
                        .with_help("write `mut` before the argument: `f(mut x)`"),
                    );
                    ok = false;
                }
                (_, ParamMode::Mut) => {
                    self.expr(&a.value);
                    self.err(
                        "E0504",
                        a.value.span,
                        format!(
                            "unexpected `mut` marker: the parameter `{}` of `{}` is not `mut`",
                            p.name, name
                        ),
                    );
                    ok = false;
                }
                (mode, _) => {
                    let v = self.expr_hint(&a.value, Some(p.ty));
                    let v = if self.std_callee
                        && mode == ParamMode::Borrow
                        && self.resolve(p.ty) == Ty::String
                        && self.resolve(v.ty) == Ty::Str
                    {
                        // Looked up as a `String` with the same contents.
                        let loc = v.loc;
                        ir::Expr {
                            kind: ir::ExprKind::Intrinsic(
                                ir::Intrinsic::StringFrom,
                                vec![CallArg::Borrow(v)],
                            ),
                            ty: Ty::String,
                            loc,
                        }
                    } else {
                        v
                    };
                    let (v, good) = self.coerce_expr(v, p.ty, a.value.span, "expected");
                    ok &= good;
                    out.push(if mode == ParamMode::Take { CallArg::Take(v) } else { CallArg::Borrow(v) });
                }
            }
        }
        if !ok {
            return false;
        }
        // Exclusivity within one call ([own.excl]): a place passed as `mut`
        // cannot be used by any other argument; disjoint fields are
        // different places.
        for (i, a) in out.iter().enumerate() {
            let (CallArg::Mut(place, mloc) | CallArg::MutView(_, place, mloc)) = a else { continue };
            let conflict = out.iter().enumerate().any(|(j, b)| {
                j != i
                    && match b {
                        CallArg::Mut(other, _) | CallArg::MutView(_, other, _) => other.overlaps(place),
                        // Two-phase borrows: a `mut self` receiver's borrow
                        // begins after the arguments are evaluated, so
                        // values computed from it (`v.push(v.len())`) do
                        // not conflict; a borrowed non-copy place stays
                        // live during the call and does.
                        CallArg::Borrow(v) if i == 0 && two_phase => {
                            ir::place_of(v).is_some_and(|p| p.overlaps(place))
                                && !self.g.is_copy(self.resolve(v.ty))
                        }
                        CallArg::Borrow(v) | CallArg::Take(v) => mentions(v, place),
                    }
            });
            if conflict {
                let n = self.place_name(place);
                self.push(
                    Diagnostic::error(
                        "E0601",
                        mloc.span,
                        format!(
                            "`{}` is passed as `mut` and also used by another argument of the same call",
                            n
                        ),
                    )
                    .with_help(format!("copy the value first: `const copy = {}`", n)),
                );
                return false;
            }
        }
        // A closure argument that assigns or mutably borrows what it
        // captures conflicts with every other use of those variables.
        for (i, a) in out.iter().enumerate() {
            let CallArg::Borrow(ir::Expr { kind: ir::ExprKind::Closure { captures, .. }, .. }) = a else {
                continue;
            };
            for &(c, mutable) in captures {
                let place = ir::Place::local(c);
                let conflict = out.iter().enumerate().any(|(j, b)| {
                    j != i
                        && match b {
                            CallArg::Mut(other, _) | CallArg::MutView(_, other, _) => other.overlaps(&place),
                            CallArg::Borrow(v) | CallArg::Take(v) => mutable && mentions(v, &place),
                        }
                });
                if conflict {
                    let n = self.locals[c].name.clone();
                    let span = match a {
                        CallArg::Borrow(v) => v.loc.span,
                        _ => unreachable!(),
                    };
                    let msg = if mutable {
                        format!("the closure modifies `{}`, which another argument of the same call uses", n)
                    } else {
                        format!(
                            "the closure uses `{}`, which another argument of the same call passes as `mut`",
                            n
                        )
                    };
                    self.push(Diagnostic::error("E0601", span, msg).with_help(
                        "a closure borrows what it captures for as long as it is alive ([expr.closure])",
                    ));
                    return false;
                }
            }
        }
        true
    }

    /// `x.field.0` for diagnostics.
    fn place_name(&self, p: &ir::Place) -> String {
        let (mut s, mut t) = match p.root {
            ir::Root::Local(id) => (self.locals[id].name.clone(), self.locals[id].ty),
            ir::Root::Static(i) => (self.g.statics[i].name.name.clone(), Ty::Error),
        };
        for pr in &p.path {
            let i = match pr {
                ir::Proj::Field(i) => *i,
                ir::Proj::Index(..) => {
                    s = format!("{}[_]", s);
                    t = Ty::Error;
                    continue;
                }
                ir::Proj::Deref => {
                    if let Some((inner, _)) = self.ptr_parts(t) {
                        s = format!("(*{})", s);
                        t = inner;
                    } else {
                        t = self.pointee_of(t).unwrap_or(Ty::Error);
                    }
                    continue;
                }
            };
            match self.resolve(t) {
                Ty::Struct(sid) => {
                    let f = &self.g.structs[sid as usize].fields[i as usize];
                    s = format!("{}.{}", s, f.name);
                    t = f.ty;
                }
                Ty::Tuple(id) => {
                    s = format!("{}.{}", s, i);
                    t = self.g.tuples[id as usize][i as usize];
                }
                _ => s = format!("{}.{}", s, i),
            }
        }
        // `*p` rather than `(*p)` when nothing follows the dereference.
        if s.starts_with("(*")
            && s.ends_with(')')
            && s[1..].find(['(', ')']).is_some_and(|k| k + 2 == s.len())
        {
            s = s[1..s.len() - 1].to_string();
        }
        s
    }

    /// The argument of a print built-in: a `str`, or an interpolated string
    /// whose values are numbers, `bool` or `str` ([lex.literal.interp]).
    fn format_parts(&mut self, arg: &ast::Expr) -> Option<Vec<FmtPart>> {
        if let A::Str(pieces) = &arg.kind {
            return self.interp_parts(pieces);
        }
        let v = self.expr(arg);
        let (v, ok) = self.coerce_expr(v, Ty::Str, arg.span, "expected");
        if !ok {
            return None;
        }
        Some(vec![FmtPart::Value(v)])
    }

    /// `o.take_out()` moves the value out of an option, leaving `None`
    /// (core/stdlib.md).
    fn option_take_out(&mut self, base: &ast::Expr, args: &[ast::Arg], span: Span) -> ir::Expr {
        let loc = self.loc(span);
        if !args.is_empty() {
            self.skip_args(Some(args));
            self.err("E0402", span, "`take_out` takes 0 arguments");
            return error_expr(loc);
        }
        let Some((p, t)) = self.mutable_place_code(base, "take the value out of", "E0503") else {
            return error_expr(loc);
        };
        let Ty::Enum(eid) = self.resolve(t) else { return error_expr(loc) };
        let none = ir::Expr { kind: ir::ExprKind::Variant(eid, 0, Vec::new()), ty: t, loc };
        let arg_loc = self.loc(base.span);
        ir::Expr {
            kind: ir::ExprKind::Intrinsic(
                ir::Intrinsic::MemReplace,
                vec![CallArg::Mut(p, arg_loc), CallArg::Take(none)],
            ),
            ty: t,
            loc,
        }
    }

    // ---------------------------------------------------------------- enums

    /// The prelude variants `Some`, `None`, `Ok` and `Err` named without a
    /// type, unless a local or an item of the module shadows them.
    fn prelude_variant(&self, name: &str) -> Option<(ir::Generic, u32)> {
        if self.lookup(name).is_some() || self.g.items.contains_key(name) {
            return None;
        }
        match name {
            "None" => Some((ir::Generic::Option, 0)),
            "Some" => Some((ir::Generic::Option, 1)),
            "Ok" => Some((ir::Generic::Result, 0)),
            "Err" => Some((ir::Generic::Result, 1)),
            _ => None,
        }
    }

    /// The instance of `Option`/`Result` named by the expected type, or a
    /// new one with unknown type arguments.
    fn generic_instance(&mut self, g: ir::Generic, hint: Option<Ty>) -> u32 {
        if let Some(h) = hint {
            if let Ty::Enum(e) = self.resolve(h) {
                if matches!(&self.g.enums[e as usize].generic, Some((x, _)) if *x == g) {
                    return e;
                }
            }
        }
        let n = match g {
            ir::Generic::Option => 1,
            ir::Generic::Result | ir::Generic::User(_) => 2,
        };
        let args = (0..n).map(|_| self.fresh(Class::Any)).collect();
        let Ty::Enum(e) = self.g.instance(g, args) else { unreachable!() };
        e
    }

    /// The `Option`/`Result` instance `t` is, if it is one.
    fn generic_of(&self, t: Ty) -> Option<(u32, ir::Generic, Vec<Ty>)> {
        match self.resolve(t) {
            Ty::Enum(e) => match self.g.enums[e as usize].generic.clone() {
                Some((g @ (ir::Generic::Option | ir::Generic::Result), args)) => Some((e, g, args)),
                _ => None,
            },
            _ => None,
        }
    }

    fn variant_index(&self, eid: u32, name: &str) -> Option<u32> {
        self.g.enums[eid as usize].variants.iter().position(|v| v.name == name).map(|i| i as u32)
    }

    /// `Color.Red`, or `Some` for the prelude enums.
    fn variant_name(&self, eid: u32, v: u32) -> String {
        let e = &self.g.enums[eid as usize];
        let vn = &e.variants[v as usize].name;
        if e.generic.is_some() {
            vn.clone()
        } else {
            format!("{}.{}", e.name, vn)
        }
    }

    fn variant_fields(&self, eid: u32, v: u32) -> Vec<(Option<String>, Ty)> {
        self.g.enums[eid as usize].variants[v as usize]
            .fields
            .iter()
            .map(|f| (f.name.clone(), f.ty))
            .collect()
    }

    fn skip_args(&mut self, args: Option<&[ast::Arg]>) {
        for a in args.unwrap_or(&[]) {
            self.expr(&a.value);
        }
    }

    /// A value of variant `v` of enum `eid`; `args` is None when the variant
    /// is named without a call (`Color.Red`). Payload fields are given in
    /// order, or all by name ([items.enum]).
    #[allow(clippy::too_many_lines)] // size debt: split this function
    fn variant_value(&mut self, eid: u32, v: u32, args: Option<&[ast::Arg]>, span: Span) -> ir::Expr {
        let loc = self.loc(span);
        let vname = self.variant_name(eid, v);
        let fields = self.variant_fields(eid, v);
        let ty = Ty::Enum(eid);
        let Some(args) = args else {
            if fields.is_empty() {
                return ir::Expr { kind: ir::ExprKind::Variant(eid, v, Vec::new()), ty, loc };
            }
            self.push(
                Diagnostic::error(
                    "E0200",
                    span,
                    format!("using the constructor `{}` as a value is not yet supported by stage0", vname),
                )
                .with_help(format!("give its fields: `{}(...)`", vname)),
            );
            return error_expr(loc);
        };
        if fields.is_empty() {
            self.skip_args(Some(args));
            self.push(
                Diagnostic::error("E0402", span, format!("`{}` has no fields", vname))
                    .with_help(format!("write `{}` without parentheses", vname)),
            );
            return error_expr(loc);
        }
        if args.len() != fields.len() {
            self.skip_args(Some(args));
            let s = if fields.len() == 1 { "" } else { "s" };
            let w = if args.len() == 1 { "was" } else { "were" };
            let msg = format!("`{}` has {} field{} but {} {} given", vname, fields.len(), s, args.len(), w);
            self.err("E0402", span, msg);
            return error_expr(loc);
        }
        let labeled = args.iter().any(|a| a.label.is_some());
        let mut out: Vec<(u32, ir::Expr)> = Vec::new();
        let mut ok = true;
        for (k, a) in args.iter().enumerate() {
            let idx = match &a.label {
                None if labeled => {
                    self.err("E0430", a.value.span, "label every field of the variant, or none");
                    self.expr(&a.value);
                    ok = false;
                    continue;
                }
                None => k,
                Some(l) => match fields.iter().position(|(n, _)| n.as_deref() == Some(l.name.as_str())) {
                    Some(i) => i,
                    None => {
                        self.err("E0430", l.span, format!("`{}` has no field named `{}`", vname, l.name));
                        self.expr(&a.value);
                        ok = false;
                        continue;
                    }
                },
            };
            if out.iter().any(|(j, _)| *j == idx as u32) {
                let fname = fields[idx].0.clone().unwrap_or_else(|| idx.to_string());
                self.err("E0412", a.value.span, format!("the field `{}` is given more than once", fname));
                self.expr(&a.value);
                ok = false;
                continue;
            }
            if a.mode == ParamMode::Mut {
                self.err(
                    "E0504",
                    a.value.span,
                    "unexpected `mut` marker: constructors take their fields by value",
                );
                ok = false;
            }
            let fty = fields[idx].1;
            let val = self.expr_hint(&a.value, Some(fty));
            let (val, good) = self.coerce_expr(val, fty, a.value.span, "expected");
            ok &= good;
            out.push((idx as u32, val));
        }
        if !ok {
            return error_expr(loc);
        }
        ir::Expr { kind: ir::ExprKind::Variant(eid, v, out), ty, loc }
    }

    /// `.Variant` and `.Variant(args)`: the enum is the expected type.
    fn inferred_variant(
        &mut self,
        name: &ast::Ident,
        args: Option<&[ast::Arg]>,
        hint: Option<Ty>,
        span: Span,
    ) -> ir::Expr {
        let loc = self.loc(span);
        let eid = match hint.map(|h| self.resolve(h)) {
            Some(Ty::Enum(e)) => e,
            Some(Ty::Error) => {
                self.skip_args(args);
                return error_expr(loc);
            }
            other => {
                let msg = match other {
                    Some(t) if !matches!(t, Ty::Infer(_)) => {
                        format!(
                            "`.{}` needs an enum here, but the expected type is `{}`",
                            name.name,
                            self.show(t)
                        )
                    }
                    _ => format!("the enum of `.{}` cannot be inferred here", name.name),
                };
                self.push(
                    Diagnostic::error("E0404", span, msg)
                        .with_help(format!("name the enum: `Type.{}`", name.name)),
                );
                self.skip_args(args);
                return error_expr(loc);
            }
        };
        let Some(v) = self.variant_index(eid, &name.name) else {
            let t = self.show(Ty::Enum(eid));
            self.err("E0403", name.span, format!("`{}` has no variant `{}`", t, name.name));
            self.skip_args(args);
            return error_expr(loc);
        };
        self.variant_value(eid, v, args, span)
    }

    /// `Type.name` and `Type.name(args)` where `Type` is an enum: a variant,
    /// an associated function, or the built-in `from_tag`.
    fn enum_path(&mut self, eid: u32, name: &ast::Ident, args: Option<&[ast::Arg]>, span: Span) -> ir::Expr {
        let loc = self.loc(span);
        if let Some(v) = self.variant_index(eid, &name.name) {
            return self.variant_value(eid, v, args, span);
        }
        let tname = self.show(Ty::Enum(eid));
        let tpl = self.g.nominal_template(Ty::Enum(eid));
        let method = self.g.methods(tpl).and_then(|m| m.get(&name.name)).copied();
        let has_trait_fn = method.is_none() && self.trait_method(Ty::Enum(eid), &name.name, None).is_some();
        match (method, args) {
            (Some(_), Some(args)) => return self.assoc_call(Ty::Enum(eid), name, args, span),
            (None, Some(args)) if has_trait_fn => return self.assoc_call(Ty::Enum(eid), name, args, span),
            (Some(_), None) => {
                let msg = format!(
                    "using `{}.{}` as a value is not yet supported by stage0; call it",
                    tname, name.name
                );
                self.err("E0200", name.span, msg);
                return error_expr(loc);
            }
            (None, Some(args)) if name.name == "from_tag" => return self.tag_conversion(eid, args, span),
            _ => {}
        }
        self.skip_args(args);
        self.err(
            "E0403",
            name.span,
            format!("`{}` has no variant or associated function `{}`", tname, name.name),
        );
        error_expr(loc)
    }

    /// Whether enum `eid` is C-like with an explicit tag type: it converts
    /// to its tag with `as` and back with `from_tag` ([items.enum]).
    fn c_like(&self, eid: u32) -> bool {
        let e = &self.g.enums[eid as usize];
        e.explicit_tag && e.variants.iter().all(|v| v.fields.is_empty())
    }

    fn tag_conversion(&mut self, eid: u32, args: &[ast::Arg], span: Span) -> ir::Expr {
        let loc = self.loc(span);
        let tname = self.show(Ty::Enum(eid));
        if !self.c_like(eid) {
            self.skip_args(Some(args));
            self.push(
                Diagnostic::error(
                    "E0403",
                    span,
                    format!("`{}` has no associated function `from_tag`", tname),
                )
                .with_help(
                    "`from_tag` exists for enums with a tag type and no payloads: `enum E: u8 { ... }`",
                ),
            );
            return error_expr(loc);
        }
        if args.len() != 1 {
            self.skip_args(Some(args));
            self.err(
                "E0402",
                span,
                format!("`{}.from_tag` takes 1 argument but {} were given", tname, args.len()),
            );
            return error_expr(loc);
        }
        let tag_ty = Ty::Int(self.g.enums[eid as usize].tag_ty);
        let x = self.expr_hint(&args[0].value, Some(tag_ty));
        if !self.coerce(x.ty, tag_ty, args[0].value.span, "expected") {
            return error_expr(loc);
        }
        let ty = self.g.instance(ir::Generic::Option, vec![Ty::Enum(eid)]);
        ir::Expr { kind: ir::ExprKind::FromTag(eid, Box::new(x)), ty, loc }
    }

    // ------------------------------------------------------------- patterns

    /// Declares a local bound by a pattern.
    fn declare_pat(&mut self, name: &str, decl: Span, ty: Ty, kind: LocalKind) -> LocalId {
        let id = self.declare(name, decl, ty, kind);
        self.locals[id].pattern = true;
        id
    }

    /// Pops a scope of `is` bindings; their names are remembered so that a
    /// use out of scope is reported as E0310.
    fn pop_cond_scope(&mut self) {
        for id in self.scopes.pop().unwrap() {
            if self.locals[id].pattern {
                self.cond_names.push(self.locals[id].name.clone());
            }
        }
    }

    /// The binding `name` of a pattern. In the second and later
    /// alternatives of an or-pattern (`or` is the first alternative's
    /// bindings) it is the same local.
    fn bind_name(
        &mut self,
        name: &ast::Ident,
        t: Ty,
        kind: LocalKind,
        b: &mut Binds,
        or: Option<&Binds>,
    ) -> LocalId {
        if let Some(first) = or {
            if let Some(&(_, id, ft)) = first.iter().find(|(n, _, _)| *n == name.name) {
                if !self.unify(ft, t) {
                    let msg = format!(
                        "`{}` has type `{}` in the first alternative and `{}` in this one",
                        name.name,
                        self.show(ft),
                        self.show(t)
                    );
                    self.err("E0810", name.span, msg);
                }
                b.push((name.name.clone(), id, t));
                return id;
            }
            self.err(
                "E0810",
                name.span,
                format!("`{}` is not bound in the first alternative of the pattern", name.name),
            );
        } else if b.iter().any(|(n, _, _)| *n == name.name) {
            self.err(
                "E0301",
                name.span,
                format!("the name `{}` is bound more than once in this pattern", name.name),
            );
        }
        let id = self.declare_pat(&name.name, name.span, t, kind);
        b.push((name.name.clone(), id, t));
        id
    }

    fn pat_mismatch(&mut self, span: Span, what: &str, t: Ty) {
        let msg = format!(
            "mismatched types: this pattern matches {}, but the value has type `{}`",
            what,
            self.show(t)
        );
        self.err("E0401", span, msg);
    }

    /// Checks that an integer pattern value fits the matched type.
    fn pat_int_fits(&mut self, v: i128, t: Ty, span: Span) {
        if let Ty::Int(it) = self.resolve(t) {
            if v < it.min() || v > it.max() {
                let msg = format!("the literal `{}` does not fit in `{}`", v, it.name());
                self.err("E0105", span, msg);
            }
        }
    }

    /// A pattern for a compile-time value (a constant named in a pattern).
    fn value_pat(&mut self, t: Ty, v: Value, span: Span) -> ir::Pat {
        match v {
            Value::Int(i) => ir::Pat::Int(i),
            Value::Bool(b) => ir::Pat::Bool(b),
            Value::Str(s) => ir::Pat::Str(s),
            Value::Unit => ir::Pat::Wild,
            Value::Float(_) => {
                self.err(
                    "E0811",
                    span,
                    "float constants cannot be used as patterns; compare in a guard instead",
                );
                ir::Pat::Wild
            }
            Value::Agg(vals) => match self.resolve(t) {
                Ty::Struct(sid) => {
                    let tys: Vec<Ty> = self.g.structs[sid as usize].fields.iter().map(|f| f.ty).collect();
                    let fs = vals.into_iter().zip(tys).enumerate();
                    ir::Pat::Struct(
                        sid,
                        fs.map(|(i, (v, t))| (i as u32, self.value_pat(t, v, span))).collect(),
                    )
                }
                Ty::Tuple(id) => {
                    let tys = self.g.tuples[id as usize].clone();
                    ir::Pat::Tuple(
                        vals.into_iter().zip(tys).map(|(v, t)| self.value_pat(t, v, span)).collect(),
                    )
                }
                _ => ir::Pat::Wild,
            },
            Value::Variant(var, vals) => match self.resolve(t) {
                Ty::Enum(eid) => {
                    let tys: Vec<Ty> = self.variant_fields(eid, var).into_iter().map(|(_, t)| t).collect();
                    let fs = vals.into_iter().zip(tys).enumerate();
                    ir::Pat::Variant(
                        eid,
                        var,
                        fs.map(|(i, (v, t))| (i as u32, self.value_pat(t, v, span))).collect(),
                    )
                }
                _ => ir::Pat::Wild,
            },
        }
    }

    /// Field patterns of a variant or struct pattern against the declared
    /// fields (`(name, type)`). Fields not mentioned need `..` (E0813).
    #[allow(clippy::too_many_arguments)]
    #[allow(clippy::excessive_nesting)] // size debt: split this function
    fn field_pats(
        &mut self,
        what: &str,
        decl: &[(Option<String>, Ty)],
        fields: &[ast::FieldPat],
        rest: bool,
        span: Span,
        kind: LocalKind,
        b: &mut Binds,
        or: Option<&Binds>,
    ) -> Vec<(u32, ir::Pat)> {
        let mut out: Vec<(u32, ir::Pat)> = Vec::new();
        let mut positional = 0usize;
        for fp in fields {
            let idx = match &fp.name {
                Some(n) => match decl.iter().position(|(dn, _)| dn.as_deref() == Some(n.name.as_str())) {
                    Some(i) => i,
                    None => {
                        self.err("E0403", n.span, format!("`{}` has no field `{}`", what, n.name));
                        continue;
                    }
                },
                None => {
                    positional += 1;
                    if positional > decl.len() {
                        let s = if decl.len() == 1 { "" } else { "s" };
                        let msg =
                            format!("`{}` has {} field{}, but the pattern has more", what, decl.len(), s);
                        self.err("E0402", fp.pat.span(), msg);
                        continue;
                    }
                    positional - 1
                }
            };
            if out.iter().any(|(j, _)| *j == idx as u32) {
                let fname = decl[idx].0.clone().unwrap_or_else(|| idx.to_string());
                self.err("E0412", fp.pat.span(), format!("the field `{}` is matched more than once", fname));
                continue;
            }
            let p = self.pat(&fp.pat, decl[idx].1, kind, b, or);
            out.push((idx as u32, p));
        }
        if !rest {
            let missing: Vec<String> = (0..decl.len())
                .filter(|i| !out.iter().any(|(j, _)| *j as usize == *i))
                .map(|i| format!("`{}`", decl[i].0.clone().unwrap_or_else(|| i.to_string())))
                .collect();
            if !missing.is_empty() {
                let s = if missing.len() == 1 { "" } else { "s" };
                self.push(
                    Diagnostic::error(
                        "E0813",
                        span,
                        format!(
                            "the pattern of `{}` does not mention the field{} {}",
                            what,
                            s,
                            missing.join(", ")
                        ),
                    )
                    .with_help("match them too, or end the pattern with `..` to ignore the rest"),
                );
            }
        }
        out
    }

    /// Checks pattern `p` against a value of type `t`, declaring its
    /// bindings in the current scope ([pat.forms]). Plain bindings get
    /// `kind`; `var x` is always a `var` binding.
    fn pat(&mut self, p: &ast::Pat, t: Ty, kind: LocalKind, b: &mut Binds, or: Option<&Binds>) -> ir::Pat {
        let start = b.len();
        let errors = self.g.diags.error_count();
        let out = self.pat_inner(p, t, kind, b, or);
        // A pattern with an error may stop before declaring its names; they
        // are still declared, with the error type, so that uses of them in
        // the arm do not report unknown names.
        let compound = matches!(p, ast::Pat::Variant { .. } | ast::Pat::Struct { .. } | ast::Pat::Tuple(..));
        if compound && (self.g.diags.error_count() != errors || self.resolve(t) == Ty::Error) {
            let mut names = Vec::new();
            ast_pat_names(p, &mut names);
            for name in names {
                // A name that is a constant or unit variant binds nothing.
                let value = self.prelude_variant(&name.name).is_some()
                    || matches!(self.g.items.get(&name.name), Some(Item::Const(_) | Item::Struct(_)));
                if value || b[start..].iter().any(|(n, _, _)| *n == name.name) {
                    continue;
                }
                let id = match or.and_then(|f| f.iter().find(|(n, _, _)| *n == name.name)) {
                    Some(&(_, id, _)) => id,
                    None if or.is_some() => continue,
                    None => self.declare_pat(&name.name, name.span, Ty::Error, kind),
                };
                b.push((name.name.clone(), id, Ty::Error));
            }
        }
        out
    }

    #[allow(clippy::excessive_nesting, clippy::too_many_lines)] // size debt: split this function
    fn pat_inner(
        &mut self,
        p: &ast::Pat,
        t: Ty,
        kind: LocalKind,
        b: &mut Binds,
        or: Option<&Binds>,
    ) -> ir::Pat {
        match p {
            ast::Pat::Wild(_) => ir::Pat::Wild,
            ast::Pat::Unit(span) => {
                if !self.unify(t, Ty::Unit) {
                    self.pat_mismatch(*span, "`()`", t);
                }
                ir::Pat::Wild
            }
            ast::Pat::Bind { name, var, sub, span } => {
                if !var && sub.is_none() {
                    if let Some(p) = self.name_pat(name, t, *span) {
                        return p;
                    }
                }
                let sub = sub.as_ref().map(|s| Box::new(self.pat(s, t, kind, b, or)));
                let k = if *var { LocalKind::Var } else { kind };
                let id = self.bind_name(name, t, k, b, or);
                ir::Pat::Bind(id, sub)
            }
            ast::Pat::Lit(e) => {
                let v = self.expr(e);
                match v.kind {
                    ir::ExprKind::Float(_) | ir::ExprKind::FloatLit(_) => {
                        self.push(
                            Diagnostic::error("E0811", e.span, "float literals cannot be used as patterns")
                                .with_help("compare in a guard instead: `x if x == 1.5 => ...`"),
                        );
                        ir::Pat::Wild
                    }
                    _ if v.ty == Ty::Error => ir::Pat::Wild,
                    kind => {
                        if !self.unify(v.ty, t) {
                            let what = format!("`{}`", self.show(v.ty));
                            self.pat_mismatch(e.span, &what, t);
                            return ir::Pat::Wild;
                        }
                        match kind {
                            ir::ExprKind::Int(i) => {
                                self.pat_int_fits(i, t, e.span);
                                ir::Pat::Int(i)
                            }
                            ir::ExprKind::Bool(x) => ir::Pat::Bool(x),
                            ir::ExprKind::Str(s) => ir::Pat::Str(s),
                            ir::ExprKind::Char(c) => ir::Pat::Int(c as i128),
                            _ => ir::Pat::Wild,
                        }
                    }
                }
            }
            ast::Pat::Range { lo, hi, inclusive, span } => {
                let mut ends = Vec::new();
                for e in std::iter::once(lo).chain(hi.as_ref()) {
                    let v = self.expr(e);
                    let v = match v.kind {
                        ir::ExprKind::Char(c) => ir::Expr { kind: ir::ExprKind::Int(c as i128), ..v },
                        _ => v,
                    };
                    match v.kind {
                        ir::ExprKind::Int(i) => {
                            if !self.unify(v.ty, t) {
                                let what = format!("`{}`", self.show(v.ty));
                                self.pat_mismatch(e.span, &what, t);
                                return ir::Pat::Wild;
                            }
                            self.pat_int_fits(i, t, e.span);
                            ends.push(i);
                        }
                        ir::ExprKind::Float(_) | ir::ExprKind::FloatLit(_) => {
                            self.err("E0811", e.span, "float ranges cannot be used as patterns; use a guard");
                            return ir::Pat::Wild;
                        }
                        _ => {
                            self.err("E0401", e.span, "range patterns need integer bounds");
                            return ir::Pat::Wild;
                        }
                    }
                }
                let max = match self.resolve(t) {
                    Ty::Int(it) => it.max(),
                    Ty::Char => 0x10FFFF,
                    Ty::Error => return ir::Pat::Wild,
                    _ => {
                        self.unify(t, Ty::Int(IntTy::I64));
                        IntTy::I64.max()
                    }
                };
                let lo_v = ends[0];
                let hi_v = match (ends.get(1), inclusive) {
                    (Some(&h), true) => h,
                    (Some(&h), false) => h - 1,
                    (None, _) => max,
                };
                if lo_v > hi_v {
                    self.err("E0812", *span, "this range pattern is empty: no value is in it");
                    return ir::Pat::Wild;
                }
                ir::Pat::Range(lo_v, hi_v)
            }
            ast::Pat::Tuple(elems, span) => {
                let tys = match self.resolve(t) {
                    Ty::Tuple(id) => self.g.tuples[id as usize].clone(),
                    Ty::Error => vec![Ty::Error; elems.len()],
                    Ty::Infer(_) if self.class_of(t) == Some(Class::Any) => {
                        let tys: Vec<Ty> = elems.iter().map(|_| self.fresh(Class::Any)).collect();
                        let tt = self.g.intern_tuple(tys.clone());
                        self.unify(t, tt);
                        tys
                    }
                    _ => {
                        self.pat_mismatch(*span, "a tuple", t);
                        vec![Ty::Error; elems.len()]
                    }
                };
                if tys.len() != elems.len() {
                    let msg = format!(
                        "this pattern has {} elements, but the tuple `{}` has {}",
                        elems.len(),
                        self.show(t),
                        tys.len()
                    );
                    self.err("E0401", *span, msg);
                    return ir::Pat::Wild;
                }
                ir::Pat::Tuple(elems.iter().zip(tys).map(|(p, et)| self.pat(p, et, kind, b, or)).collect())
            }
            ast::Pat::Or(alts, _) => {
                let start = b.len();
                let mut out = vec![self.pat(&alts[0], t, kind, b, or)];
                let first: Binds = b[start..].to_vec();
                for alt in &alts[1..] {
                    let mut bs = Vec::new();
                    out.push(self.pat(alt, t, kind, &mut bs, Some(&first)));
                    for (n, _, _) in &first {
                        if !bs.iter().any(|(m, _, _)| m == n) {
                            let msg =
                                format!("`{}` is bound in the first alternative but not in this one", n);
                            self.push(
                                Diagnostic::error("E0810", alt.span(), msg)
                                    .with_help("every alternative of `|` must bind the same names"),
                            );
                        }
                    }
                }
                ir::Pat::Or(out)
            }
            ast::Pat::Struct { path, fields, rest, span } => {
                let sid = match path.as_slice() {
                    [id] if id.name == "Self" => match self.self_ty {
                        Some(Ty::Struct(s)) => Some(s),
                        _ => None,
                    },
                    [id] => match self.g.items.get(&id.name) {
                        Some(Item::Struct(s)) => Some(*s),
                        _ => None,
                    },
                    _ => None,
                };
                let sid = sid.map(|s| match self.fresh_nominal(Ty::Struct(s)) {
                    Ty::Struct(x) => x,
                    _ => unreachable!(),
                });
                let Some(sid) = sid else {
                    let names: Vec<&str> = path.iter().map(|i| i.name.as_str()).collect();
                    self.err("E0305", *span, format!("unknown struct `{}`", names.join(".")));
                    return ir::Pat::Wild;
                };
                let info = &self.g.structs[sid as usize];
                let tname = info.decl.name.name.clone();
                if !matches!(info.decl.kind, ast::StructKind::Named(_)) {
                    self.push(
                        Diagnostic::error("E0403", *span, format!("`{}` has no named fields", tname))
                            .with_help(format!("match a tuple struct as `{}(...)`", tname)),
                    );
                    return ir::Pat::Wild;
                }
                let decl: Vec<(Option<String>, Ty)> =
                    info.fields.iter().map(|f| (Some(f.name.clone()), f.ty)).collect();
                if !self.unify(t, Ty::Struct(sid)) {
                    self.pat_mismatch(*span, &format!("`{}`", tname), t);
                    return ir::Pat::Wild;
                }
                let fs = self.field_pats(&tname, &decl, fields, *rest, *span, kind, b, or);
                ir::Pat::Struct(sid, fs)
            }
            ast::Pat::Variant { path, dot, name, fields, rest, span } => {
                self.variant_pat(path, *dot, name, fields.as_deref(), *rest, *span, t, kind, b, or)
            }
        }
    }

    /// A bare name in a pattern that names a constant, a unit struct or a
    /// prelude variant matches that value; otherwise it is a binding.
    fn name_pat(&mut self, name: &ast::Ident, t: Ty, span: Span) -> Option<ir::Pat> {
        if self.prelude_variant(&name.name).is_some() {
            let mut b = Vec::new();
            return Some(self.variant_pat(
                &[],
                false,
                name,
                None,
                false,
                span,
                t,
                LocalKind::Const,
                &mut b,
                None,
            ));
        }
        match self.g.items.get(&name.name).copied() {
            Some(Item::Const(i)) => {
                let (ct, v) = self.g.eval_const(i)?;
                if !self.unify(ct, t) {
                    let what = format!("the constant `{}` of type `{}`", name.name, self.show(ct));
                    self.pat_mismatch(span, &what, t);
                    return Some(ir::Pat::Wild);
                }
                Some(self.value_pat(ct, v, span))
            }
            Some(Item::Struct(sid))
                if matches!(self.g.structs[sid as usize].decl.kind, ast::StructKind::Unit) =>
            {
                if !self.unify(t, Ty::Struct(sid)) {
                    self.pat_mismatch(span, &format!("`{}`", name.name), t);
                }
                Some(ir::Pat::Struct(sid, Vec::new()))
            }
            _ => None,
        }
    }

    #[allow(clippy::too_many_arguments)]
    #[allow(clippy::too_many_lines)] // size debt: split this function
    fn variant_pat(
        &mut self,
        path: &[ast::Ident],
        dot: bool,
        name: &ast::Ident,
        fields: Option<&[ast::FieldPat]>,
        rest: bool,
        span: Span,
        t: Ty,
        kind: LocalKind,
        b: &mut Binds,
        or: Option<&Binds>,
    ) -> ir::Pat {
        let eid = if dot {
            match self.resolve(t) {
                Ty::Enum(e) => e,
                Ty::Error => return ir::Pat::Wild,
                other => {
                    let msg = if matches!(other, Ty::Infer(_)) {
                        format!("the enum of `.{}` cannot be inferred here", name.name)
                    } else {
                        format!(
                            "`.{}` matches an enum, but the value has type `{}`",
                            name.name,
                            self.show(other)
                        )
                    };
                    self.push(
                        Diagnostic::error("E0404", span, msg)
                            .with_help(format!("name the enum: `Type.{}`", name.name)),
                    );
                    return ir::Pat::Wild;
                }
            }
        } else if path.is_empty() {
            // `Meters(m)`: a tuple struct; `Some(x)`: a prelude variant.
            if let Some(Item::Struct(sid)) = self.g.items.get(&name.name).copied() {
                return self.tuple_struct_pat(sid, fields, rest, span, t, kind, b, or);
            }
            match self.prelude_variant(&name.name) {
                Some(_) if self.resolve(t) == Ty::Error => return ir::Pat::Wild,
                Some((g, _)) => {
                    let e = self.generic_instance(g, Some(t));
                    if !self.unify(t, Ty::Enum(e)) {
                        let what = format!("`{}`", generic_name(g));
                        self.pat_mismatch(span, &what, t);
                        return ir::Pat::Wild;
                    }
                    e
                }
                None => {
                    self.err("E0305", name.span, format!("unknown variant or tuple struct `{}`", name.name));
                    return ir::Pat::Wild;
                }
            }
        } else {
            let found = match path {
                [id] if id.name == "Self" => match self.self_ty {
                    Some(Ty::Enum(e)) => Some(e),
                    _ => None,
                },
                [id] => match self.g.items.get(&id.name) {
                    Some(Item::Enum(e)) => Some(*e),
                    _ => None,
                },
                _ => None,
            };
            let found = found.map(|e| match self.fresh_nominal(Ty::Enum(e)) {
                Ty::Enum(x) => x,
                _ => unreachable!(),
            });
            let Some(e) = found else {
                let names: Vec<&str> = path.iter().map(|i| i.name.as_str()).collect();
                self.err("E0305", path[0].span, format!("unknown enum `{}`", names.join(".")));
                return ir::Pat::Wild;
            };
            e
        };
        let Some(v) = self.variant_index(eid, &name.name) else {
            let tname = self.show(Ty::Enum(eid));
            self.err("E0403", name.span, format!("`{}` has no variant `{}`", tname, name.name));
            return ir::Pat::Wild;
        };
        let vname = self.variant_name(eid, v);
        if !self.unify(t, Ty::Enum(eid)) {
            let what = format!("`{}`", self.show(Ty::Enum(eid)));
            self.pat_mismatch(span, &what, t);
            return ir::Pat::Wild;
        }
        let decl = self.variant_fields(eid, v);
        let fs = match fields {
            None if decl.is_empty() => Vec::new(),
            None => {
                self.push(
                    Diagnostic::error("E0813", span, format!("the variant `{}` has fields", vname))
                        .with_help(format!("match them, or write `{}(..)` to ignore them", vname)),
                );
                Vec::new()
            }
            Some(_) if decl.is_empty() => {
                self.push(
                    Diagnostic::error("E0402", span, format!("`{}` has no fields", vname))
                        .with_help(format!("write `{}` without parentheses", vname)),
                );
                Vec::new()
            }
            Some(fs) => self.field_pats(&vname, &decl, fs, rest, span, kind, b, or),
        };
        ir::Pat::Variant(eid, v, fs)
    }

    #[allow(clippy::too_many_arguments)]
    fn tuple_struct_pat(
        &mut self,
        sid: u32,
        fields: Option<&[ast::FieldPat]>,
        rest: bool,
        span: Span,
        t: Ty,
        kind: LocalKind,
        b: &mut Binds,
        or: Option<&Binds>,
    ) -> ir::Pat {
        let info = &self.g.structs[sid as usize];
        let tname = info.decl.name.name.clone();
        if !matches!(info.decl.kind, ast::StructKind::Tuple(_)) {
            self.push(
                Diagnostic::error("E0403", span, format!("`{}` is not a tuple struct", tname))
                    .with_help(format!("match its fields as `{} {{ ... }}`", tname)),
            );
            return ir::Pat::Wild;
        }
        let decl: Vec<(Option<String>, Ty)> = info.fields.iter().map(|f| (None, f.ty)).collect();
        if !self.unify(t, Ty::Struct(sid)) {
            self.pat_mismatch(span, &format!("`{}`", tname), t);
            return ir::Pat::Wild;
        }
        let fs = self.field_pats(&tname, &decl, fields.unwrap_or(&[]), rest, span, kind, b, or);
        ir::Pat::Struct(sid, fs)
    }

    /// Exhaustiveness ([pat.exhaustive]) and unreachable arms of a match on
    /// a value of type `t` (`what` is "match" or "binding").
    fn check_arms(&mut self, arms: &[(ir::Pat, bool)], spans: &[Span], t: Ty, at: Span, what: &str) {
        if self.resolve(t) == Ty::Error {
            return;
        }
        let (unreachable, missing) = {
            let ctx = PatTypes { c: self };
            let rows: Vec<(exhaust::DPat, bool)> =
                arms.iter().map(|(p, guard)| (exhaust::lower(p, t, &ctx), *guard)).collect();
            let r = exhaust::check(&rows, t, &ctx);
            let missing: Vec<String> = r.missing.iter().map(|w| self.witness(w, t)).collect();
            (r.unreachable, missing)
        };
        for i in unreachable {
            if i < spans.len() {
                self.push(
                    Diagnostic::warning("W0801", spans[i], "unreachable match arm")
                        .with_help("the arms before it match every value this one matches"),
                );
            }
        }
        if missing.is_empty() {
            return;
        }
        let list = match missing.len() {
            1 => format!("`{}` is", missing[0]),
            n => {
                let quoted: Vec<String> = missing.iter().map(|m| format!("`{}`", m)).collect();
                format!("{} and {} are", quoted[..n - 1].join(", "), quoted[n - 1])
            }
        };
        if what == "match" {
            self.push(
                Diagnostic::error("E0801", at, format!("non-exhaustive match: {} not covered", list))
                    .with_help("add arms for them, or a `_ => ...` arm for every other value"),
            );
        } else {
            self.push(
                Diagnostic::error(
                    "E0802",
                    at,
                    format!("refutable pattern in a binding: {} not covered", list),
                )
                .with_help("add `else { ... }` that leaves the block (`const ... else`), or use `match`"),
            );
        }
    }

    /// A value that no arm matches, as source text.
    fn witness(&self, w: &exhaust::DPat, t: Ty) -> String {
        use exhaust::{Ctor, DPat};
        let DPat::Ctor(c, args) = w else { return "_".into() };
        let t = self.resolve(t);
        let list = |me: &Self, tys: &[Ty]| -> Vec<String> {
            args.iter().zip(tys).map(|(a, &ft)| me.witness(a, ft)).collect()
        };
        match (c, t) {
            (Ctor::Variant(v), Ty::Enum(e)) => {
                let name = self.variant_name(e, *v);
                let tys: Vec<Ty> = self.variant_fields(e, *v).into_iter().map(|(_, t)| t).collect();
                if tys.is_empty() {
                    name
                } else {
                    format!("{}({})", name, list(self, &tys).join(", "))
                }
            }
            (Ctor::Bool(b), _) => b.to_string(),
            (Ctor::Range(a, b), _) => {
                let it = match t {
                    Ty::Int(it) => it,
                    _ => IntTy::I64,
                };
                // Witnesses are written as patterns: bounds are literals.
                let show = |v: i128| v.to_string();
                if *a == it.min() && *b == it.max() {
                    "_".into()
                } else if a == b {
                    show(*a)
                } else if *b == it.max() {
                    format!("{}..", show(*a))
                } else {
                    format!("{}..={}", show(*a), show(*b))
                }
            }
            (Ctor::Single, Ty::Tuple(id)) => {
                format!("({})", list(self, &self.g.tuples[id as usize]).join(", "))
            }
            (Ctor::Single, Ty::Struct(sid)) => {
                let info = &self.g.structs[sid as usize];
                let tys: Vec<Ty> = info.fields.iter().map(|f| f.ty).collect();
                let parts = list(self, &tys);
                match info.decl.kind {
                    ast::StructKind::Unit => info.decl.name.name.clone(),
                    ast::StructKind::Tuple(_) => format!("{}({})", info.decl.name.name, parts.join(", ")),
                    ast::StructKind::Named(_) => {
                        let named: Vec<String> = parts
                            .iter()
                            .zip(&info.fields)
                            .filter(|(p, _)| *p != "_")
                            .map(|(p, f)| format!("{}: {}", f.name, p))
                            .collect();
                        if named.is_empty() {
                            format!("{} {{ .. }}", info.decl.name.name)
                        } else {
                            format!("{} {{ {}, .. }}", info.decl.name.name, named.join(", "))
                        }
                    }
                }
            }
            (Ctor::Single, _) => "()".into(),
            (Ctor::Str(s), _) => format!("{:?}", s),
            _ => "_".into(),
        }
    }

    #[allow(clippy::excessive_nesting)] // size debt: split this function
    fn match_expr(
        &mut self,
        scrut: &ast::Expr,
        arms: &[ast::MatchArm],
        hint: Option<Ty>,
        span: Span,
    ) -> ir::Expr {
        let loc = self.loc(span);
        let s = self.expr(scrut);
        let (s, held) = self.match_through_ref(s, scrut.span);
        let st = s.ty;
        let mut out = Vec::new();
        let mut ty: Option<Ty> = None;
        let mut pat_errors = false;
        for arm in arms {
            self.scopes.push(Vec::new());
            let before = self.g.diags.error_count();
            let pat = self.pat(&arm.pat, st, LocalKind::Const, &mut Vec::new(), None);
            pat_errors |= self.g.diags.error_count() != before;
            let guard = arm.guard.as_ref().map(|g| self.cond(g));
            let body = self.expr_hint(&arm.body, ty.or(hint));
            self.scopes.pop();
            if self.resolve(body.ty) != Ty::Never {
                match ty {
                    None => ty = Some(body.ty),
                    Some(t) => {
                        if !self.unify(body.ty, t) {
                            let msg = format!(
                                "`match` arms have different types: `{}` and `{}`",
                                self.show(t),
                                self.show(body.ty)
                            );
                            self.err("E0401", arm.body.span, msg);
                        }
                    }
                }
            }
            out.push(ir::Arm { pat, guard, body });
        }
        let rows: Vec<(ir::Pat, bool)> = out.iter().map(|a| (a.pat.clone(), a.guard.is_some())).collect();
        let spans: Vec<Span> = arms.iter().map(|a| a.pat.span()).collect();
        if !pat_errors {
            self.check_arms(&rows, &spans, st, scrut.span, "match");
        }
        let ty = ty.unwrap_or(Ty::Never);
        let m = ir::Expr {
            kind: ir::ExprKind::Match { scrutinee: Box::new(s), arms: out, moves: false },
            ty,
            loc,
        };
        Self::after_held(held, m)
    }

    /// `{ const (recv) = held; e }`, or `e`.
    fn after_held(held: Option<ir::Stmt>, e: ir::Expr) -> ir::Expr {
        match held {
            Some(stmt) => {
                let (ty, loc) = (e.ty, e.loc);
                ir::Expr {
                    kind: ir::ExprKind::Block(ir::Block { stmts: vec![stmt], tail: Some(Box::new(e)), ty }),
                    ty,
                    loc,
                }
            }
            None => e,
        }
    }

    /// A borrowed scrutinee is matched as the value it borrows; the
    /// pattern's bindings borrow from it ([pat.forms]).
    fn match_through_ref(&mut self, v: ir::Expr, span: Span) -> (ir::Expr, Option<ir::Stmt>) {
        if !matches!(self.resolve(v.ty), Ty::Ref(_)) {
            return (v, None);
        }
        // A borrow that is not in a variable is held in a hidden one, so
        // the match reads through it instead of consuming a copy.
        let (mut v, held) = if matches!(v.kind, ir::ExprKind::Local(_)) {
            (v, None)
        } else {
            let tmp = self.declare("(recv)", span, v.ty, LocalKind::Const);
            self.scopes.last_mut().unwrap().pop();
            let local = ir::Expr { kind: ir::ExprKind::Local(tmp), ty: v.ty, loc: v.loc };
            (local, Some(ir::Stmt::Let(tmp, Some(v))))
        };
        while matches!(self.resolve(v.ty), Ty::Ref(_)) {
            v = self.deref_value(v);
        }
        (v, held)
    }

    /// `expr is pattern` ([expr.is]). In a condition (`if`, `while`, and the
    /// operands of `&&` there) the bindings stay in scope for the rest of
    /// the condition and the guarded block; elsewhere they bind nothing
    /// usable.
    fn is_expr(&mut self, e: &ast::Expr, p: &ast::Pat, in_cond: bool, span: Span) -> ir::Expr {
        let loc = self.loc(span);
        let v = self.expr(e);
        // In a condition the bindings outlive the `is`, so a borrowed
        // temporary cannot be held in a block around it.
        let (v, held) = if in_cond && !matches!(v.kind, ir::ExprKind::Local(_)) {
            (v, None)
        } else {
            self.match_through_ref(v, e.span)
        };
        if !in_cond {
            self.scopes.push(Vec::new());
        }
        let pat = self.pat(p, v.ty, LocalKind::Const, &mut Vec::new(), None);
        if !in_cond {
            self.pop_cond_scope();
        }
        Self::after_held(
            held,
            ir::Expr { kind: ir::ExprKind::Is(Box::new(v), pat, false), ty: Ty::Bool, loc },
        )
    }

    /// A binding statement with a pattern other than a single name:
    /// destructuring, or `const pattern = value else { ... }`
    /// ([stmt.bind]).
    fn pattern_binding(
        &mut self,
        pat: &ast::Pat,
        init: ir::Expr,
        kind: LocalKind,
        else_: Option<&ast::Block>,
        out: &mut Vec<ir::Stmt>,
    ) {
        let loc = init.loc;
        let ty = init.ty;
        // The `else` block is checked before the pattern declares its
        // names: they are not bound there.
        let else_b = else_.map(|b| {
            let blk = self.block(b);
            if self.resolve(blk.ty) != Ty::Never {
                let end = Span::new(b.span.end.saturating_sub(1), b.span.end);
                self.push(
                    Diagnostic::error(
                        "E0520",
                        end,
                        "the `else` block of `const ... else` must not finish normally",
                    )
                    .with_help("end it with `return`, `break`, `continue` or a panic"),
                );
            }
            blk
        });
        let errors = self.g.diags.error_count();
        let p = self.pat(pat, ty, kind, &mut Vec::new(), None);
        // A pattern with errors would give misleading witnesses.
        if else_b.is_none() && self.g.diags.error_count() == errors {
            self.check_arms(&[(p.clone(), false)], &[], ty, pat.span(), "binding");
        }
        let is = ir::Expr { kind: ir::ExprKind::Is(Box::new(init), p, true), ty: Ty::Bool, loc };
        match else_b {
            None => out.push(ir::Stmt::Expr(is)),
            Some(b) => {
                let not = ir::Expr { kind: ir::ExprKind::Unary(UnOp::Not, Box::new(is)), ty: Ty::Bool, loc };
                let e = ir::Expr { kind: ir::ExprKind::If(Box::new(not), b, None), ty: Ty::Unit, loc };
                out.push(ir::Stmt::Expr(e));
            }
        }
    }

    // ------------------------------------------------- Option, Result, panic

    /// Whether values of `t` can be shown with `Debug` in a panic message.
    fn debuggable(&self, t: Ty) -> bool {
        matches!(self.resolve(t), Ty::Int(_) | Ty::Float(_) | Ty::Bool | Ty::Str | Ty::Char | Ty::String)
            || matches!(self.class_of(t), Some(Class::Int | Class::Float | Class::Num))
    }

    fn panic_expr(&self, parts: Vec<FmtPart>, loc: Loc) -> ir::Expr {
        ir::Expr { kind: ir::ExprKind::Panic(parts), ty: Ty::Never, loc }
    }

    fn local_expr(&self, id: LocalId, loc: Loc) -> ir::Expr {
        ir::Expr { kind: ir::ExprKind::Local(id), ty: self.locals[id].ty, loc }
    }

    /// The pattern `Variant(x)` of a payload variant, binding the payload to
    /// a hidden local.
    fn payload_arm(&mut self, eid: u32, v: u32, ty: Ty, loc: Loc) -> (ir::Pat, LocalId) {
        let id = self.declare_pat("(payload)", loc.span, ty, LocalKind::Const);
        (ir::Pat::Variant(eid, v, vec![(0, ir::Pat::Bind(id, None))]), id)
    }

    /// `expr?` ([expr.try]).
    fn try_expr(&mut self, inner: &ast::Expr, span: Span) -> ir::Expr {
        let loc = self.loc(span);
        if self.const_ctx {
            self.err("E1004", span, "not a constant expression: `?`");
            return error_expr(loc);
        }
        if self.jump_out_of_defer(None, span, "?") {
            return error_expr(loc);
        }
        let v = self.expr(inner);
        if self.resolve(v.ty) == Ty::Error {
            return error_expr(loc);
        }
        let Some((eid, g, args)) = self.generic_of(v.ty) else {
            let msg =
                format!("`?` needs an `Option` or a `Result`, but the value has type `{}`", self.show(v.ty));
            self.err("E0401", span, msg);
            return error_expr(loc);
        };
        let ret = self.ret;
        let reid = match self.generic_of(ret) {
            Some((r, rg, rargs)) if rg == g => {
                if g == ir::Generic::Result && !self.unify(rargs[1], args[1]) {
                    let msg = format!(
                        "`?` would return the error type `{}`, but the function's error type is `{}`",
                        self.show(args[1]),
                        self.show(rargs[1])
                    );
                    self.push(Diagnostic::error("E0450", span, msg).with_help(
                        "convert the error with `match`; conversion through `From` arrives with traits (v0.07)",
                    ));
                    return error_expr(loc);
                }
                r
            }
            _ => {
                let (early, want) = match g {
                    ir::Generic::Option => ("`None`", "an `Option` (`T?`)"),
                    ir::Generic::Result | ir::Generic::User(_) => ("an `Err`", "a `Result`"),
                };
                let msg = format!(
                    "`?` returns {} early, but the function returns `{}`, not {}",
                    early,
                    self.show(ret),
                    want
                );
                self.push(
                    Diagnostic::error("E0450", span, msg)
                        .with_help("change the function's return type, or handle the value with `match`"),
                );
                return error_expr(loc);
            }
        };
        let val_ty = args[0];
        let (ok_v, bad_v) = match g {
            ir::Generic::Option => (1, 0),
            ir::Generic::Result | ir::Generic::User(_) => (0, 1),
        };
        let (ok_pat, ok_id) = self.payload_arm(eid, ok_v, val_ty, loc);
        let ok_arm = ir::Arm { pat: ok_pat, guard: None, body: self.local_expr(ok_id, loc) };
        let bad_arm = match g {
            ir::Generic::Option => {
                let none =
                    ir::Expr { kind: ir::ExprKind::Variant(reid, 0, Vec::new()), ty: Ty::Enum(reid), loc };
                let ret = ir::Expr { kind: ir::ExprKind::Return(Some(Box::new(none))), ty: Ty::Never, loc };
                ir::Arm { pat: ir::Pat::Variant(eid, bad_v, Vec::new()), guard: None, body: ret }
            }
            ir::Generic::Result | ir::Generic::User(_) => {
                let (pat, err_id) = self.payload_arm(eid, bad_v, args[1], loc);
                let e = self.local_expr(err_id, loc);
                let err =
                    ir::Expr { kind: ir::ExprKind::Variant(reid, 1, vec![(0, e)]), ty: Ty::Enum(reid), loc };
                let ret = ir::Expr { kind: ir::ExprKind::Return(Some(Box::new(err))), ty: Ty::Never, loc };
                ir::Arm { pat, guard: None, body: ret }
            }
        };
        let arms = vec![ok_arm, bad_arm];
        ir::Expr { kind: ir::ExprKind::Match { scrutinee: Box::new(v), arms, moves: true }, ty: val_ty, loc }
    }

    /// Methods of `Option` and `Result` ([types.option], [types.result]).
    #[allow(clippy::excessive_nesting, clippy::too_many_lines)] // size debt: split this function
    fn prelude_method(
        &mut self,
        recv: ir::Expr,
        name: &ast::Ident,
        args: &[ast::Arg],
        span: Span,
    ) -> ir::Expr {
        let loc = self.loc(span);
        let (eid, g, targs) = self.generic_of(recv.ty).unwrap();
        let tname = self.show(recv.ty);
        let arity = match name.name.as_str() {
            "unwrap" | "is_some" | "is_none" | "is_ok" | "is_err" => 0,
            "expect" | "unwrap_or" => 1,
            _ => usize::MAX,
        };
        let valid = match g {
            ir::Generic::Option => !matches!(name.name.as_str(), "is_ok" | "is_err"),
            ir::Generic::Result | ir::Generic::User(_) => {
                !matches!(name.name.as_str(), "is_some" | "is_none")
            }
        };
        if arity == usize::MAX || !valid {
            self.skip_args(Some(args));
            let help = match g {
                ir::Generic::Option => {
                    "stage0 supports `unwrap`, `expect`, `unwrap_or`, `is_some` and `is_none`"
                }
                ir::Generic::Result | ir::Generic::User(_) => {
                    "stage0 supports `unwrap`, `expect`, `unwrap_or`, `is_ok` and `is_err`"
                }
            };
            self.push(
                Diagnostic::error("E0403", name.span, format!("`{}` has no method `{}`", tname, name.name))
                    .with_help(help),
            );
            return error_expr(loc);
        }
        if args.len() != arity {
            self.skip_args(Some(args));
            let s = if arity == 1 { "" } else { "s" };
            let w = if args.len() == 1 { "was" } else { "were" };
            let msg = format!("`{}` takes {} argument{} but {} {} given", name.name, arity, s, args.len(), w);
            self.err("E0402", span, msg);
            return error_expr(loc);
        }
        let (some_v, none_v) = match g {
            ir::Generic::Option => (1, 0),
            ir::Generic::Result | ir::Generic::User(_) => (0, 1),
        };
        let none_pat =
            |n: usize| ir::Pat::Variant(eid, none_v, (0..n).map(|i| (i as u32, ir::Pat::Wild)).collect());
        let bad_fields = if g == ir::Generic::Result { 1 } else { 0 };
        match name.name.as_str() {
            "is_some" | "is_ok" | "is_none" | "is_err" => {
                let pat = if matches!(name.name.as_str(), "is_some" | "is_ok") {
                    ir::Pat::Variant(eid, some_v, vec![(0, ir::Pat::Wild)])
                } else {
                    none_pat(bad_fields)
                };
                return ir::Expr { kind: ir::ExprKind::Is(Box::new(recv), pat, false), ty: Ty::Bool, loc };
            }
            _ => {}
        }
        let val_ty = targs[0];
        let mut stmts = Vec::new();
        // The argument of `expect` and `unwrap_or` is evaluated before the
        // receiver is examined, like any argument of a call.
        let scrut = if name.name == "unwrap" {
            recv
        } else {
            let r = self.declare("(receiver)", loc.span, recv.ty, LocalKind::Const);
            stmts.push(ir::Stmt::Let(r, Some(recv)));
            self.local_expr(r, loc)
        };
        let (pat, id) = self.payload_arm(eid, some_v, val_ty, loc);
        let ok_arm = ir::Arm { pat, guard: None, body: self.local_expr(id, loc) };
        let mut msg: Vec<FmtPart> = Vec::new();
        let bad_arm = match name.name.as_str() {
            "unwrap_or" => {
                let d = self.expr_hint(&args[0].value, Some(val_ty));
                self.coerce(d.ty, val_ty, args[0].value.span, "expected");
                let dl = self.declare("(default)", loc.span, val_ty, LocalKind::Const);
                stmts.push(ir::Stmt::Let(dl, Some(d)));
                ir::Arm { pat: none_pat(bad_fields), guard: None, body: self.local_expr(dl, loc) }
            }
            _ => {
                if name.name == "expect" {
                    let Some(parts) = self.format_parts(&args[0].value) else { return error_expr(loc) };
                    for p in parts {
                        match p {
                            FmtPart::Value(v) => {
                                let (vty, vloc) = (v.ty, v.loc);
                                let l = self.declare("(message)", vloc.span, vty, LocalKind::Const);
                                stmts.push(ir::Stmt::Let(l, Some(v)));
                                msg.push(FmtPart::Value(self.local_expr(l, vloc)));
                            }
                            other => msg.push(other),
                        }
                    }
                } else {
                    let text = match g {
                        ir::Generic::Option => "called `unwrap` on `None`",
                        ir::Generic::Result | ir::Generic::User(_) => "called `unwrap` on `Err`",
                    };
                    msg.push(FmtPart::Text(text.into()));
                }
                if g == ir::Generic::Result && self.debuggable(targs[1]) {
                    let (pat, e) = self.payload_arm(eid, none_v, targs[1], loc);
                    msg.push(FmtPart::Text(": ".into()));
                    msg.push(FmtPart::Debug(self.local_expr(e, loc)));
                    ir::Arm { pat, guard: None, body: self.panic_expr(msg, loc) }
                } else {
                    ir::Arm { pat: none_pat(bad_fields), guard: None, body: self.panic_expr(msg, loc) }
                }
            }
        };
        let m = ir::Expr {
            kind: ir::ExprKind::Match {
                scrutinee: Box::new(scrut),
                arms: vec![ok_arm, bad_arm],
                moves: true,
            },
            ty: val_ty,
            loc,
        };
        if stmts.is_empty() {
            return m;
        }
        let block = ir::Block { stmts, tail: Some(Box::new(m)), ty: val_ty };
        ir::Expr { kind: ir::ExprKind::Block(block), ty: val_ty, loc }
    }

    /// `panic`, `assert`, `assert_eq`, `assert_ne`, `unreachable`, `todo`
    /// ([err.panic]).
    fn panic_builtin(&mut self, name: &str, args: &[ast::Arg], span: Span) -> ir::Expr {
        let loc = self.loc(span);
        let arity = match name {
            "panic" | "assert" => 1,
            "assert_eq" | "assert_ne" => 2,
            _ => 0,
        };
        if args.len() != arity {
            self.skip_args(Some(args));
            let s = if arity == 1 { "" } else { "s" };
            let w = if args.len() == 1 { "was" } else { "were" };
            let msg = format!("`{}` takes {} argument{} but {} {} given", name, arity, s, args.len(), w);
            self.err("E0402", span, msg);
            return error_expr(loc);
        }
        let src = |me: &Self, e: &ast::Expr| me.g.src.text[e.span.start..e.span.end].to_string();
        let unit_if = |cond: ir::Expr, then: ir::Expr| {
            let b = ir::Block { stmts: Vec::new(), tail: Some(Box::new(then)), ty: Ty::Never };
            ir::Expr { kind: ir::ExprKind::If(Box::new(cond), b, None), ty: Ty::Unit, loc }
        };
        match name {
            "panic" => match self.format_parts(&args[0].value) {
                Some(parts) => self.panic_expr(parts, loc),
                None => error_expr(loc),
            },
            "unreachable" => self.panic_expr(vec![FmtPart::Text("entered unreachable code".into())], loc),
            "todo" => self.panic_expr(vec![FmtPart::Text("not yet implemented".into())], loc),
            "assert" => {
                let c = self.condition(&args[0].value);
                let msg = format!("assertion failed: `{}`", src(self, &args[0].value));
                let not = ir::Expr { kind: ir::ExprKind::Unary(UnOp::Not, Box::new(c)), ty: Ty::Bool, loc };
                let p = self.panic_expr(vec![FmtPart::Text(msg)], loc);
                unit_if(not, p)
            }
            _ => {
                let eq = name == "assert_eq";
                let a = self.expr(&args[0].value);
                let b = self.expr_hint(&args[1].value, Some(a.ty));
                let op_span = args[0].value.span.to(args[1].value.span);
                if self.binary_types(BinOp::Eq, a.ty, b.ty, op_span) == Ty::Error {
                    return error_expr(loc);
                }
                let (at, bt) = (a.ty, b.ty);
                let l = self.declare("(left)", loc.span, at, LocalKind::Const);
                let r = self.declare("(right)", loc.span, bt, LocalKind::Const);
                let (sa, sb) = (src(self, &args[0].value), src(self, &args[1].value));
                let (op, msg) = if eq {
                    let msg = vec![
                        FmtPart::Text(format!("assertion failed: `{} == {}`: left is ", sa, sb)),
                        FmtPart::Debug(self.local_expr(l, loc)),
                        FmtPart::Text(", right is ".into()),
                        FmtPart::Debug(self.local_expr(r, loc)),
                    ];
                    (BinOp::Ne, msg)
                } else {
                    let msg = vec![
                        FmtPart::Text(format!("assertion failed: `{} != {}`: both are ", sa, sb)),
                        FmtPart::Debug(self.local_expr(l, loc)),
                    ];
                    (BinOp::Eq, msg)
                };
                let (le, re) = (self.local_expr(l, loc), self.local_expr(r, loc));
                let cond = ir::Expr {
                    kind: ir::ExprKind::Binary(op, Box::new(le), Box::new(re)),
                    ty: Ty::Bool,
                    loc,
                };
                let p = self.panic_expr(msg, loc);
                let stmts = vec![ir::Stmt::Let(l, Some(a)), ir::Stmt::Let(r, Some(b))];
                let tail = unit_if(cond, p);
                let block = ir::Block { stmts, tail: Some(Box::new(tail)), ty: Ty::Unit };
                ir::Expr { kind: ir::ExprKind::Block(block), ty: Ty::Unit, loc }
            }
        }
    }

    // ------------------------------------------------------------ finishing

    /// Resolves every inference variable in the function (unconstrained
    /// literals default to `i64` / `f64`), checks literal ranges and the
    /// remaining type-dependent rules, and records the locals.
    fn finish(&mut self, f: &mut ir::Function) {
        let mut body =
            std::mem::replace(&mut f.body, ir::Block { stmts: Vec::new(), tail: None, ty: Ty::Unit });
        self.zonk_block(&mut body);
        f.body = body;
        f.loops = self.n_loops;
        let mut locals = Vec::new();
        for i in 0..self.locals.len() {
            let ty = self.final_ty(self.locals[i].ty);
            let uninferred = std::mem::take(&mut self.uninferred);
            let reported = uninferred.iter().any(|&u| self.final_ty(u) == ty);
            self.uninferred = uninferred;
            if !self.g.concrete(ty) && ty != Ty::Error && !self.contains_error(ty) && !reported {
                let name = self.locals[i].name.clone();
                let decl = self.locals[i].decl;
                self.push(
                    Diagnostic::error("E0404", decl, format!("the type of `{}` cannot be inferred", name))
                        .with_help(format!("add a type: `var {}: i64`", name)),
                );
            }
            let l = &self.locals[i];
            locals.push(ir::Local {
                name: l.name.clone(),
                ty,
                kind: l.kind,
                decl: l.decl,
                pattern: l.pattern,
            });
        }
        f.locals = locals;
    }

    fn final_ty(&mut self, t: Ty) -> Ty {
        let r = self.resolve(t);
        if let Ty::Tuple(id) = r {
            let elems: Vec<Ty> =
                self.g.tuples[id as usize].clone().into_iter().map(|e| self.final_ty(e)).collect();
            return self.g.intern_tuple(elems);
        }
        if let Some((_, g, args)) = self.generic_of(r) {
            let args: Vec<Ty> = args.into_iter().map(|a| self.final_ty(a)).collect();
            return self.g.instance(g, args);
        }
        if matches!(r, Ty::Struct(_) | Ty::Enum(_)) {
            return self.final_nominal(r);
        }
        match r {
            Ty::Array(a) => {
                let (e, n) = self.g.arrays[a as usize];
                let e = self.final_ty(e);
                return self.g.intern_array(e, n);
            }
            Ty::Slice(s) => {
                let e = self.final_ty(self.g.slices[s as usize]);
                return self.g.intern_slice(e);
            }
            Ty::Boxed(b) => {
                let e = self.final_ty(self.g.boxes[b as usize]);
                return self.g.intern_box(e);
            }
            Ty::Ref(r) => {
                let (t, m) = self.g.refs[r as usize];
                let t = self.final_ty(t);
                return self.g.intern_ref(t, m);
            }
            Ty::Ptr(r) => {
                let (t, m) = self.g.refs[r as usize];
                let t = self.final_ty(t);
                return self.g.intern_ptr(t, m);
            }
            Ty::Fn(f) => {
                let ft = self.g.fn_types[f as usize].clone();
                let params = ft.params.iter().map(|&(m, t)| (m, self.final_ty(t))).collect();
                let ret = self.final_ty(ft.ret);
                return self.g.intern_fn(ir::FnTy { params, ret });
            }
            _ => {}
        }
        if let Ty::Infer(v) = r {
            let d = match self.vars[v as usize].class {
                Class::Int | Class::Num => Ty::Int(IntTy::I64),
                Class::Float => Ty::Float(FloatTy::F64),
                Class::Any => return r,
            };
            self.vars[v as usize].binding = Some(d);
            return d;
        }
        r
    }

    /// Whether a type contains an error type (already reported).
    fn contains_error(&self, t: Ty) -> bool {
        match self.resolve(t) {
            Ty::Error => true,
            Ty::Tuple(id) => self.g.tuples[id as usize].iter().any(|&e| self.contains_error(e)),
            Ty::Array(a) => self.contains_error(self.g.arrays[a as usize].0),
            Ty::Slice(s) => self.contains_error(self.g.slices[s as usize]),
            Ty::Boxed(b) => self.contains_error(self.g.boxes[b as usize]),
            Ty::Ref(r) | Ty::Ptr(r) => self.contains_error(self.g.refs[r as usize].0),
            Ty::Fn(f) => {
                let ft = &self.g.fn_types[f as usize];
                self.contains_error(ft.ret) || ft.params.iter().any(|&(_, t)| self.contains_error(t))
            }
            Ty::Enum(e) => self.g.enums[e as usize]
                .generic
                .as_ref()
                .is_some_and(|(_, a)| a.iter().any(|&x| self.contains_error(x))),
            _ => false,
        }
    }

    /// Resolves the types in a pattern; `t` is the type of the value it
    /// matches. Enum indices follow the final instances of `Option` and
    /// `Result`.
    fn zonk_pat(&mut self, p: &mut ir::Pat, t: Ty) {
        let t = self.final_ty(t);
        match p {
            ir::Pat::Variant(eid, v, fs) => {
                if let Ty::Enum(n) = t {
                    *eid = n;
                }
                let tys: Vec<Ty> =
                    self.g.enums[*eid as usize].variants[*v as usize].fields.iter().map(|f| f.ty).collect();
                for (i, sp) in fs {
                    self.zonk_pat(sp, tys[*i as usize]);
                }
            }
            ir::Pat::Struct(sid, fs) => {
                let tys: Vec<Ty> = self.g.structs[*sid as usize].fields.iter().map(|f| f.ty).collect();
                for (i, sp) in fs {
                    self.zonk_pat(sp, tys[*i as usize]);
                }
            }
            ir::Pat::Tuple(ps) => {
                if let Ty::Tuple(id) = t {
                    let tys = self.g.tuples[id as usize].clone();
                    for (sp, et) in ps.iter_mut().zip(tys) {
                        self.zonk_pat(sp, et);
                    }
                }
            }
            ir::Pat::Bind(_, Some(sub)) => self.zonk_pat(sub, t),
            ir::Pat::Or(ps) => {
                for sp in ps {
                    self.zonk_pat(sp, t);
                }
            }
            _ => {}
        }
    }

    fn zonk_arg(&mut self, a: &mut CallArg) {
        match a {
            CallArg::Borrow(v) | CallArg::Take(v) => self.zonk(v),
            CallArg::MutView(v, p, _) => {
                self.zonk(v);
                self.zonk_place(p);
            }
            CallArg::Mut(p, _) => self.zonk_place(p),
        }
    }

    /// Zonks the index expressions of a place.
    fn zonk_place(&mut self, p: &mut ir::Place) {
        for pr in &mut p.path {
            if let ir::Proj::Index(i, _) = pr {
                self.zonk(i);
            }
        }
    }

    fn zonk_block(&mut self, b: &mut ir::Block) {
        for s in &mut b.stmts {
            match s {
                ir::Stmt::Let(_, Some(e)) | ir::Stmt::Expr(e) => self.zonk(e),
                ir::Stmt::Assign(p, e) | ir::Stmt::CompoundAssign(p, _, e, _) => {
                    self.zonk_place(p);
                    self.zonk(e);
                }
                ir::Stmt::LetRef(_, p) => self.zonk_place(p),
                ir::Stmt::Defer(b) => self.zonk_block(b),
                ir::Stmt::Let(_, None) => {}
            }
        }
        if let Some(t) = &mut b.tail {
            self.zonk(t);
        }
        b.ty = self.final_ty(b.ty);
    }

    #[allow(clippy::cognitive_complexity, clippy::excessive_nesting, clippy::too_many_lines)] // size debt: split this function
    fn zonk(&mut self, e: &mut ir::Expr) {
        e.ty = self.final_ty(e.ty);
        match &mut e.kind {
            ir::ExprKind::Int(v) => {
                if let Ty::Int(t) = e.ty {
                    if *v < 0 && !t.signed() {
                        self.push(Diagnostic::error(
                            "E0405",
                            e.loc.span,
                            format!("the operator `-` is not defined for the unsigned type `{}`", t.name()),
                        ));
                    } else if *v < t.min() || *v > t.max() {
                        let msg = format!("the literal `{}` does not fit in `{}`", v, t.name());
                        self.push(Diagnostic::error("E0105", e.loc.span, msg).with_help(format!(
                            "the range of `{}` is {} to {}",
                            t.name(),
                            t.min(),
                            t.max()
                        )));
                    }
                }
            }
            ir::ExprKind::FloatLit(text) => {
                let t = match e.ty {
                    Ty::Float(t) => t,
                    _ => FloatTy::F64,
                };
                match parse_float(text, t) {
                    Some(v) => e.kind = ir::ExprKind::Float(v),
                    None => {
                        let span = e.loc.span;
                        self.err("E0105", span, format!("the literal does not fit in `{}`", t.name()));
                        e.kind = ir::ExprKind::Float(0.0);
                    }
                }
            }
            ir::ExprKind::Unary(op, x) => {
                self.zonk(x);
                if *op == UnOp::Neg {
                    if let Ty::Int(t) = e.ty {
                        if !t.signed() {
                            self.push(Diagnostic::error(
                                "E0405",
                                e.loc.span,
                                format!(
                                    "the operator `-` is not defined for the unsigned type `{}`",
                                    t.name()
                                ),
                            ));
                        }
                    }
                }
            }
            ir::ExprKind::Binary(_, l, r) => {
                self.zonk(l);
                self.zonk(r);
            }
            ir::ExprKind::Convert(_, x) | ir::ExprKind::Exit(x) => self.zonk(x),
            ir::ExprKind::If(c, t, el) => {
                self.zonk(c);
                self.zonk_block(t);
                if let Some(el) = el {
                    self.zonk_block(el);
                }
            }
            ir::ExprKind::Block(b) | ir::ExprKind::Loop(_, b) => self.zonk_block(b),
            ir::ExprKind::While(_, c, b) => {
                self.zonk(c);
                self.zonk_block(b);
            }
            ir::ExprKind::For { start, end, body, .. } => {
                self.zonk(start);
                self.zonk(end);
                self.zonk_block(body);
            }
            ir::ExprKind::Break(_, Some(v)) | ir::ExprKind::Return(Some(v)) => self.zonk(v),
            ir::ExprKind::GenericCall(f, tys, args) => {
                for a in args.iter_mut() {
                    self.zonk_arg(a);
                }
                for t in tys.iter_mut() {
                    *t = self.final_ty(*t);
                }
                let (f, tys) = (*f, tys.clone());
                let ok = self.check_call_bounds(f, &tys, e.loc.span);
                // In a template, a call that depends on its parameters stays
                // generic; otherwise it calls a specialized instance.
                if ok && !tys.iter().any(|&t| self.g.has_params(t) || self.contains_error(t)) {
                    let target = self.g.instantiate(f, tys, e.loc.span);
                    let ir::ExprKind::GenericCall(_, _, args) =
                        std::mem::replace(&mut e.kind, ir::ExprKind::Unit)
                    else {
                        unreachable!()
                    };
                    e.kind = ir::ExprKind::Call(target, args);
                }
            }
            ir::ExprKind::Closure { body, .. } => self.zonk(body),
            ir::ExprKind::FnRef(_) => {}
            ir::ExprKind::CallValue(c, args) => {
                self.zonk(c);
                for a in args {
                    self.zonk_arg(a);
                }
            }
            ir::ExprKind::Call(_, args) | ir::ExprKind::Intrinsic(_, args) => {
                for a in args {
                    self.zonk_arg(a);
                }
            }
            ir::ExprKind::Array(xs) => {
                for v in xs {
                    self.zonk(v);
                }
            }
            ir::ExprKind::Repeat(x, _) => self.zonk(x),
            ir::ExprKind::Slice { base, lo, hi, .. } => {
                self.zonk(base);
                for b in [lo, hi].into_iter().flatten() {
                    self.zonk(b);
                }
            }
            ir::ExprKind::Format(parts) => {
                for p in parts.iter_mut() {
                    p.for_each_expr_mut(&mut |v| self.zonk(v));
                }
                self.zonk_fmt_parts(parts, e.loc.span);
            }
            ir::ExprKind::ForEach { src, body, .. } => {
                match src {
                    ir::IterSrc::Elems(p, _) => self.zonk_place(p),
                    ir::IterSrc::Chars(x)
                    | ir::IterSrc::Bytes(x)
                    | ir::IterSrc::CharIndices(x)
                    | ir::IterSrc::Lines(x) => self.zonk(x),
                    ir::IterSrc::Split(a, b) => {
                        self.zonk(a);
                        self.zonk(b);
                    }
                }
                self.zonk_block(body);
            }
            ir::ExprKind::Field(b, _)
            | ir::ExprKind::Tag(b, _)
            | ir::ExprKind::FromTag(_, b)
            | ir::ExprKind::Temp(b)
            | ir::ExprKind::PtrCast(b)
            | ir::ExprKind::Deref(b) => self.zonk(b),
            ir::ExprKind::SizeOf(t, _) => *t = self.final_ty(*t),
            ir::ExprKind::Index(b, i) => {
                self.zonk(b);
                self.zonk(i);
            }
            ir::ExprKind::Move(p) | ir::ExprKind::Take(p) | ir::ExprKind::AddrOf(p, _) => self.zonk_place(p),
            ir::ExprKind::Variant(eid, _, fs) => {
                match e.ty {
                    Ty::Enum(n) => *eid = n,
                    Ty::Error => {}
                    _ => unreachable!("variant of a non-enum type"),
                }
                if !self.g.concrete(e.ty) && !self.contains_error(e.ty) {
                    self.uninferred.push(e.ty);
                    let msg = format!("the type of this `{}` cannot be inferred", self.show(e.ty));
                    self.push(
                        Diagnostic::error("E0404", e.loc.span, msg)
                            .with_help("add a type annotation: `const x: T? = None`"),
                    );
                }
                for (_, v) in fs {
                    self.zonk(v);
                }
            }
            ir::ExprKind::Match { scrutinee, arms, .. } => {
                self.zonk(scrutinee);
                let st = scrutinee.ty;
                for a in arms {
                    self.zonk_pat(&mut a.pat, st);
                    if let Some(g) = &mut a.guard {
                        self.zonk(g);
                    }
                    self.zonk(&mut a.body);
                }
            }
            ir::ExprKind::Is(x, p, _) => {
                self.zonk(x);
                let st = x.ty;
                self.zonk_pat(p, st);
            }
            ir::ExprKind::Panic(parts) => {
                for p in parts.iter_mut() {
                    p.for_each_expr_mut(&mut |v| self.zonk(v));
                }
                self.zonk_fmt_parts(parts, e.loc.span);
            }
            ir::ExprKind::Struct(_, fs) => {
                for (_, v) in fs {
                    self.zonk(v);
                }
            }
            ir::ExprKind::Tuple(xs) | ir::ExprKind::FloatCall(_, xs) | ir::ExprKind::StrCall(_, xs) => {
                for v in xs {
                    self.zonk(v);
                }
            }
            ir::ExprKind::Print(_, parts) => {
                for p in parts.iter_mut() {
                    p.for_each_expr_mut(&mut |v| self.zonk(v));
                }
                self.zonk_fmt_parts(parts, e.loc.span);
            }
            ir::ExprKind::Float(_)
            | ir::ExprKind::Char(_)
            | ir::ExprKind::Bool(_)
            | ir::ExprKind::Str(_)
            | ir::ExprKind::Unit
            | ir::ExprKind::Local(_)
            | ir::ExprKind::Static(_)
            | ir::ExprKind::Break(_, None)
            | ir::ExprKind::Return(None)
            | ir::ExprKind::Continue(_) => {}
        }
    }
}

/// Whether `e` reads, moves or assigns a place overlapping `place`.
fn mentions(e: &ir::Expr, place: &ir::Place) -> bool {
    ir::mentions(e, place)
}

/// E0611 for a borrow in a field of a non-scoped type.
fn not_scoped_field(span: Span, kind: &str, owner: &str, field: &str, ty: &str) -> Diagnostic {
    Diagnostic::error(
        "E0611",
        span,
        format!("the field `{}` of the {} `{}` has type `{}`, which borrows", field, kind, owner, ty),
    )
    .with_help(
        "declare it `scoped`, use an owned type such as `String`, or `ref(static) str` for string literals",
    )
}

fn generic_name(g: ir::Generic) -> &'static str {
    match g {
        ir::Generic::Option => "Option",
        ir::Generic::Result | ir::Generic::User(_) => "Result",
    }
}

/// Copies a place expression (a local or static with fields).
fn clone_place_expr(e: &ir::Expr) -> ir::Expr {
    let kind = match &e.kind {
        ir::ExprKind::Local(id) => ir::ExprKind::Local(*id),
        ir::ExprKind::Static(s) => ir::ExprKind::Static(*s),
        ir::ExprKind::Field(b, i) => ir::ExprKind::Field(Box::new(clone_place_expr(b)), *i),
        _ => unreachable!("not a place expression"),
    };
    ir::Expr { kind, ty: e.ty, loc: e.loc }
}

/// `a.b.c` as a list of names, if the expression is a plain path.
fn path_of(e: &ast::Expr) -> Option<Vec<String>> {
    match &e.kind {
        A::Name(id) => Some(vec![id.name.clone()]),
        A::Field { base, name } => {
            let mut p = path_of(base)?;
            p.push(name.name.clone());
            Some(p)
        }
        _ => None,
    }
}

fn edit_distance(a: &str, b: &str) -> usize {
    let a: Vec<char> = a.chars().collect();
    let b: Vec<char> = b.chars().collect();
    let mut prev: Vec<usize> = (0..=b.len()).collect();
    for i in 1..=a.len() {
        let mut cur = vec![i; b.len() + 1];
        for j in 1..=b.len() {
            let sub = prev[j - 1] + usize::from(a[i - 1] != b[j - 1]);
            cur[j] = sub.min(prev[j] + 1).min(cur[j - 1] + 1);
        }
        prev = cur;
    }
    prev[b.len()]
}
