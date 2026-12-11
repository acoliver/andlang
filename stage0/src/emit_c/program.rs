//! The whole program: type definitions, drop glue, the reachable functions and `main`.

use super::*;

/// The payload struct of variant `v` inside an enum's union.
fn variant_struct(p: &Program, var: &crate::ir::VariantDef, v: u32, out: &mut String) {
    out.push_str("        struct {\n");
    for (i, f) in var.fields.iter().enumerate() {
        if let Some(fc) = c_type(p, f.ty) {
            let _ = writeln!(out, "            {} f{};", fc, i);
        }
    }
    let _ = writeln!(out, "        }} v{};", v);
}

/// Type definitions: forward declarations of every aggregate, then each
/// definition after the types it contains by value (source order
/// otherwise, so the output is deterministic). Boxes and slices hold
/// pointers, which need only the forward declaration.
pub(super) fn emit_types(p: &Program, out: &mut String) {
    let mut all = Vec::new();
    all.extend((0..p.structs.len()).map(|s| Ty::Struct(s as u32)));
    all.extend((0..p.enums.len()).map(|e| Ty::Enum(e as u32)));
    all.extend((0..p.tuples.len()).map(|t| Ty::Tuple(t as u32)));
    all.extend((0..p.arrays.len()).map(|a| Ty::Array(a as u32)));
    all.extend((0..p.slices.len()).map(|s| Ty::Slice(s as u32)));
    all.extend((0..p.fn_types.len()).map(|f| Ty::Fn(f as u32)));
    all.retain(|&t| is_aggregate(p, t));
    for &t in all.iter().filter(|&&t| !is_c_fn(p, t)) {
        let ct = c_type(p, t).unwrap();
        let _ = writeln!(out, "typedef struct {} {};", ct, ct);
    }
    let mut done = Vec::new();
    for t in all {
        type_def(p, t, &mut done, out);
    }
    if !done.is_empty() {
        out.push('\n');
    }
}

fn is_c_fn(p: &Program, t: Ty) -> bool {
    matches!(t, Ty::Fn(f) if p.fn_types[f as usize].c_abi)
}

/// The definition of aggregate `t`, after those of the types it holds by
/// value; `done` lists the types already defined.
fn type_def(p: &Program, t: Ty, done: &mut Vec<Ty>, out: &mut String) {
    if done.contains(&t) || !is_aggregate(p, t) {
        return;
    }
    done.push(t);
    let ct = c_type(p, t).unwrap();
    match t {
        // A function value: code taking the environment first, and the
        // environment ([abi.closure]).
        // A C function pointer ([ffi.fnptr]), after the pointer types it
        // takes or returns.
        Ty::Fn(f) if p.fn_types[f as usize].c_abi => {
            let ft = &p.fn_types[f as usize];
            for t in ft.params.iter().map(|&(_, t)| t).chain([ft.ret]) {
                type_def(p, t, done, out);
            }
            let (ret, params) = fn_c_parts(p, ft, None);
            let params = if params.is_empty() { "void".to_string() } else { params.join(", ") };
            let _ = writeln!(out, "typedef {} (*{})({});", ret, ct, params);
        }
        Ty::Fn(f) => {
            let (ret, params) = fn_c_parts(p, &p.fn_types[f as usize], None);
            let mut ps = vec!["void *".to_string()];
            ps.extend(params);
            let _ = writeln!(out, "struct {} {{ {} (*code)({}); void *env; }};", ct, ret, ps.join(", "));
        }
        Ty::Enum(e) => enum_def(p, e, &ct, done, out),
        Ty::Array(a) => {
            let (et, n) = p.arrays[a as usize];
            type_def(p, et, done, out);
            // C has no zero-length arrays.
            let _ = writeln!(out, "struct {} {{ {} a[{}]; }};", ct, c_type(p, et).unwrap(), n.max(1));
        }
        Ty::Slice(s) => {
            let et = c_type(p, p.slices[s as usize]).unwrap();
            let _ = writeln!(out, "struct {} {{ {} *ptr; size_t len; }};", ct, et);
        }
        _ => fields_def(p, t, &ct, done, out),
    }
}

/// An enum as a tagged union: the tag, and a struct per variant with a
/// payload ([items.enum]).
fn enum_def(p: &Program, e: u32, ct: &str, done: &mut Vec<Ty>, out: &mut String) {
    let def = &p.enums[e as usize];
    for v in &def.variants {
        for f in &v.fields {
            type_def(p, f.ty, done, out);
        }
    }
    let _ = writeln!(out, "struct {} {{", ct);
    let _ = writeln!(out, "    {} tag;", tag_c_type(p, e));
    let payloads: Vec<u32> = (0..def.variants.len() as u32).filter(|&v| has_payload(p, e, v)).collect();
    if !payloads.is_empty() {
        out.push_str("    union {\n");
        for v in payloads {
            variant_struct(p, &def.variants[v as usize], v, out);
        }
        out.push_str("    } u;\n");
    }
    out.push_str("};\n");
}

/// A struct or tuple: its fields that have storage, or one placeholder
/// byte, since C has no empty structs.
fn fields_def(p: &Program, t: Ty, ct: &str, done: &mut Vec<Ty>, out: &mut String) {
    let n = match t {
        Ty::Struct(s) => p.structs[s as usize].fields.len(),
        Ty::Tuple(id) => p.tuples[id as usize].len(),
        other => unreachable!("`type_def` sends only structs and tuples here, not {:?}", other),
    };
    for i in 0..n {
        type_def(p, p.field_ty(t, i as u32), done, out);
    }
    let _ = writeln!(out, "struct {} {{", ct);
    let mut any = false;
    for i in 0..n {
        let ft = p.field_ty(t, i as u32);
        if let Some(fc) = c_type(p, ft) {
            let _ = writeln!(out, "    {} {};", fc, field_c_name(p, t, i as u32));
            any = true;
        }
    }
    if !any {
        out.push_str("    char unused;\n");
    }
    out.push_str("};\n");
}

/// The body of the drop function of `t` ([own.drop]): the `Drop`
/// implementation first, then the fields in declaration order (an enum's
/// active payload; array elements in index order).
pub(super) fn glue_body(p: &Program, t: Ty, glue: &mut Glue) -> String {
    let mut s = String::new();
    let field = |s: &mut String, lv: String, ft: Ty, glue: &mut Glue, indent: &str| {
        if p.needs_drop(ft) {
            let g = glue.name(p, ft);
            let _ = writeln!(s, "{}{}(&{});", indent, g, lv);
        }
    };
    match t {
        Ty::String => s.push_str("    and_free(p->ptr);\n"),
        Ty::Boxed(b) => {
            let inner = p.boxes[b as usize];
            field(&mut s, "**p".into(), inner, glue, "    ");
            s.push_str("    and_free(*p);\n");
        }
        Ty::Array(a) => {
            let (et, n) = p.arrays[a as usize];
            let _ = writeln!(s, "    for (size_t i = 0; i < {}; i++) {{", n);
            field(&mut s, "p->a[i]".into(), et, glue, "        ");
            s.push_str("    }\n");
        }
        Ty::Tuple(id) => {
            for (i, &ft) in p.tuples[id as usize].iter().enumerate() {
                field(&mut s, format!("p->f{}", i), ft, glue, "    ");
            }
        }
        Ty::Struct(sid) => {
            let def = &p.structs[sid as usize];
            if let Some(f) = def.drop_fn {
                let _ = writeln!(s, "    {}(p);", mangle(p, &p.fns[f]));
            }
            for i in 0..def.fields.len() as u32 {
                field(
                    &mut s,
                    format!("p->{}", field_c_name(p, t, i)),
                    def.fields[i as usize].ty,
                    glue,
                    "    ",
                );
            }
        }
        Ty::Enum(e) => {
            let def = &p.enums[e as usize];
            if let Some(f) = def.drop_fn {
                let _ = writeln!(s, "    {}(p);", mangle(p, &p.fns[f]));
            }
            for (v, var) in def.variants.iter().enumerate() {
                if !var.fields.iter().any(|f| p.needs_drop(f.ty)) {
                    continue;
                }
                let _ = writeln!(s, "    if (p->tag == {}) {{", c_int_literal(var.tag, def.tag_ty));
                for (i, f) in var.fields.iter().enumerate() {
                    field(&mut s, format!("p->u.v{}.f{}", v, i), f.ty, glue, "        ");
                }
                s.push_str("    }\n");
            }
        }
        other => unreachable!("drop glue for {:?}", other),
    }
    s
}

/// Writes the `Display` form of the error of `main` to stderr.
pub(super) fn main_error_write(err_ty: Ty, v: &str) -> String {
    match err_ty {
        Ty::Str => format!("and_write_str(AND_STDERR, {});", v),
        Ty::String => format!("and_write_str(AND_STDERR, and_string_as_str({}));", v),
        Ty::Char => format!("and_write_char(AND_STDERR, {});", v),
        Ty::Bool => format!("and_write_bool(AND_STDERR, {});", v),
        Ty::Int(t) if t.signed() => format!("and_write_i64(AND_STDERR, (int64_t){});", v),
        Ty::Int(_) => format!("and_write_u64(AND_STDERR, (uint64_t){});", v),
        Ty::Float(FloatTy::F64) => format!("and_write_f64(AND_STDERR, {});", v),
        Ty::Float(FloatTy::F32) => format!("and_write_f32(AND_STDERR, {});", v),
        _ => unreachable!("checked: the error type of `main` is displayable"),
    }
}

/// The functions to emit: those reachable from `main` and the `Drop`
/// implementations. Templates are never reachable: calls in emitted code
/// go to instances.
pub(super) fn live_fns(p: &Program) -> Vec<bool> {
    let mut live = vec![false; p.fns.len()];
    let mut work = vec![p.main];
    // Exported functions are called from C.
    work.extend(p.fns.iter().enumerate().filter(|(_, f)| f.export.is_some()).map(|(i, _)| i));
    work.extend(p.structs.iter().filter_map(|s| s.drop_fn));
    work.extend(p.enums.iter().filter_map(|e| e.drop_fn));
    while let Some(i) = work.pop() {
        if live[i] || p.fns[i].kind == crate::ir::FnKind::Template {
            continue;
        }
        live[i] = true;
        p.fns[i].body.for_each_expr(&mut |e| calls(e, &mut work));
    }
    fn calls(e: &Expr, out: &mut Vec<usize>) {
        match &e.kind {
            ExprKind::Call(t, _) | ExprKind::FnRef(t) => out.push(*t),
            ExprKind::Print(_, parts) | ExprKind::Panic(parts) | ExprKind::Format(parts) => {
                for p in parts {
                    if let FmtPart::User(_, f, _) = p {
                        out.push(*f);
                    }
                }
            }
            _ => {}
        }
        e.for_each_child(&mut |c| calls(c, out));
    }
    live
}

/// The declaration of a foreign function, under a name that cannot clash
/// with the C library's own declarations (which may differ in pointer
/// types); the assembler label binds it to the C symbol ([ffi.extern]).
pub(super) fn extern_decl(p: &Program, f: &Function) -> Option<String> {
    let sym = &f.name[1..];
    if matches!(sym, "malloc" | "calloc" | "realloc" | "free") {
        return None;
    }
    let ret = match f.ret {
        Ty::Never => "AND_NORETURN void".to_string(),
        t => c_type(p, t).unwrap_or_else(|| "void".into()),
    };
    let params: Vec<String> = f
        .params
        .iter()
        .filter_map(|&id| c_type(p, f.locals[id].ty).map(|ct| format!("{} l{}", ct, id)))
        .collect();
    let params = if params.is_empty() { "void".to_string() } else { params.join(", ") };
    Some(format!("extern {} {}({}) __asm__(AND_SYM(\"{}\"));", ret, mangle(p, f), params, sym))
}

/// The C translation unit for a checked program: the runtime, constants,
/// types, prototypes, drop glue, lifted closures, function bodies and the
/// C `main` ([ir] to C). When `dos` is set, the runtime is emitted for the
/// OpenWatcom DOS target: `AND_DOS` is defined so the runtime drops its
/// POSIX-only facilities (signals, process spawn, file descriptors, stack
/// probing) and compiles against the 16-bit C library instead.
///
/// When `kernel` is set, the output is freestanding 8086 real-mode C for a
/// bare-metal kernel (issue #96): the hosted runtime, string constants, drop
/// glue and C `main` are all omitted, and the small [`KERNEL_H`] prelude is
/// emitted in its place. The kernel supplies its own entry point.
pub fn emit(p: &Program, source_location: &SourceLocation<'_>, dos: bool, kernel: bool) -> String {
    let live = live_fns(p);
    let live_fns = || p.fns.iter().enumerate().filter(|(i, _)| live[*i]).map(|(_, f)| f);
    let mut head = String::new();
    if !kernel {
        let _ = writeln!(head, "static const char AND_FILE[] = {};", c_string(p.file_name.as_bytes()));
        let _ = writeln!(head, "static AND_UNUSED and_location and_caller;");
    }
    let strings = emit_strings(live_fns(), &mut head);
    head.push('\n');

    emit_types(p, &mut head);
    for (i, st) in p.statics.iter().enumerate() {
        if let (Some(ct), Some(init)) = (c_type(p, st.ty), c_init(p, st.ty, &st.value)) {
            // A `static mut` ([items.static]) is emitted without `const`: the
            // kernel writes its drive tables and current-drive index as the
            // system runs. A plain `static` stays a compile-time constant.
            let qual = if st.mut_ { "" } else { "const " };
            let _ = writeln!(head, "static {qual}{} {} = {};", ct, static_c_name(p, i), init);
        }
    }
    head.push('\n');

    let glue = RefCell::new(Glue::default());
    let lifted = RefCell::new(Lifted::default());
    let mut bodies = String::new();
    for f in live_fns() {
        if f.kind != crate::ir::FnKind::Extern {
            bodies.push_str(&fn_definition(p, f, &strings, &glue, &lifted, source_location));
        }
    }
    let mut lifted = lifted.into_inner();
    emit_thunks(p, &mut lifted);
    let mut glue = glue.into_inner();
    let glue_defs = emit_glue(p, &mut glue);

    let mut out = String::new();
    out.push_str("/* Generated by andlang stage0. Do not edit. */\n");
    if kernel {
        // A freestanding kernel targets the 8086 real-mode DOS ABI, so the
        // prelude's DOS-specific block (register frame, `int86`, port I/O,
        // vector and flag primitives) is enabled.
        out.push_str("#define AND_DOS 1\n");
        out.push_str(KERNEL_H);
        out.push('\n');
        out.push_str(&head);
        emit_prototypes(p, live_fns(), &glue, &mut out);
        out.push_str(&lifted.protos);
        out.push('\n');
        // A kernel has no garbage collector and no `Drop`: the drop glue the
        // hosted runtime would emit for `String`/collection types is omitted,
        // and a kernel that needs cleanup frees explicitly. Emitting it would
        // pull in allocator and slice helpers the freestanding prelude does
        // not provide.
        out.push_str(&lifted.defs);
        out.push_str(&bodies);
        // A kernel linked as a DOS program (COM/EXE) needs an entry point for
        // the linker. The freestanding emit omits the hosted `main` startup,
        // so provide a plain C `main` that calls the kernel's own entry (the
        // `main` function the kernel source defines). It is non-static, with C
        // linkage, so `wlink` can resolve it.
        let entry = mangle(p, &p.fns[p.main]);
        out.push_str(&format!(
            "
int main(void) {{
    {entry}();
    return 0;
}}
"
        ));
        return out;
    }
    if dos {
        out.push_str("#define AND_DOS 1\n");
    }
    out.push_str(RUNTIME_H);
    if glue.unicode {
        out.push_str(UNICODE_H);
    }
    out.push('\n');
    out.push_str(&head);
    emit_prototypes(p, live_fns(), &glue, &mut out);
    out.push_str(&lifted.protos);
    out.push('\n');
    out.push_str(&glue_defs);
    out.push_str(&lifted.defs);
    out.push_str(&bodies);
    emit_c_main(p, &mut out);
    out
}

/// String constants, deduplicated in order of first use; the map gives
/// each its `and_str_N` number.
fn emit_strings<'p>(
    fns: impl Iterator<Item = &'p crate::ir::Function>,
    head: &mut String,
) -> HashMap<String, usize> {
    let mut all = Vec::new();
    for f in fns {
        collect_block_strings(&f.body, &mut all);
    }
    let mut strings: HashMap<String, usize> = HashMap::new();
    for s in all {
        if !strings.contains_key(&s) {
            let i = strings.len();
            strings.insert(s.clone(), i);
            let _ = writeln!(
                head,
                "static const and_str and_str_{} = {{ (const uint8_t *){}, {} }};",
                i,
                c_string(s.as_bytes()),
                s.len()
            );
        }
    }
    strings
}

/// The C definition of function `f`.
fn fn_definition(
    p: &Program,
    f: &crate::ir::Function,
    strings: &HashMap<String, usize>,
    glue: &RefCell<Glue>,
    lifted: &RefCell<Lifted>,
    source_location: &SourceLocation<'_>,
) -> String {
    let mut fe = FnEmitter {
        source_location,
        prog: p,
        func: f,
        strings,
        glue,
        out: String::new(),
        indent: 1,
        tmp: 0,
        loop_result: vec![None; f.loops],
        loop_label: vec![0; f.loops],
        frames: Vec::new(),
        path_flags: HashMap::new(),
        captures: HashMap::new(),
        lifted,
        top: String::new(),
        ret_borrows: holds_ref(p, f.ret),
        alias_binds: false,
        aliases: HashMap::new(),
    };
    // An unused parameter (`self` of a method that ignores it) is not
    // a C warning.
    for &id in &f.params {
        if c_type(p, f.locals[id].ty).is_some() {
            fe.line(&format!("(void){};", fe.local_name(id)));
        }
    }
    // Pattern bindings are assigned where they match, so they are
    // declared up front, visible wherever their names are.
    for (id, l) in f.locals.iter().enumerate() {
        if l.pattern {
            if let Some(ct) = c_type(p, l.ty) {
                fe.line(&format!("{} {};", ct, fe.local_name(id)));
            }
        }
    }
    // Drop flags.
    let mut moved = Vec::new();
    f.body.for_each_expr(&mut |e| collect_moved_paths(p, f, e, &mut moved));
    for (id, l) in f.locals.iter().enumerate() {
        if fe.owned(id) {
            let init = matches!(l.kind, LocalKind::Param(_));
            fe.line(&format!("bool {} = {};", fe.flag(id), init));
        }
    }
    for (k, (id, path)) in moved.into_iter().enumerate() {
        if !fe.owned(id) {
            continue;
        }
        let name = format!("d{}_{}", id, k);
        let init = matches!(f.locals[id].kind, LocalKind::Param(_));
        fe.line(&format!("bool {} = {};", name, init));
        fe.path_flags.entry(id).or_default().push((path, name));
    }
    // The `take` parameters are owned by the function.
    let depth = fe.push_scope();
    for &id in &f.params {
        fe.scope_add(id);
    }
    let v = fe.block(&f.body);
    if !matches!(v, Val::Never) {
        fe.close(depth);
    }
    if let Val::C(c) = v {
        if f.interrupt {
            // An `@interrupt` handler's return value is the AX register the
            // interrupted program sees on `iret`. OpenWatcom's handler
            // epilogue restores every register from the saved frame after the
            // body runs, so a C `return` (or a write to the by-value frame
            // parameter) is overwritten before `iret`. The value is therefore
            // written straight into the frame's saved-AX slot: wcc's prologue
            // pushes a fixed register set before `mov bp, sp`, and the slot
            // ends up at a fixed `bp` offset (+22) regardless of the handler
            // body, so the inline write survives the epilogue. The value is
            // staged through a local first, because wcc's inline assembler
            // takes a bare symbol rather than a C cast expression.
            let tmp = fe.declare_temp(Ty::Int(IntTy::U16), &c);
            fe.line(&format!("_asm mov ax, {};", tmp));
            fe.line("_asm mov word ptr [bp+22], ax;");
        } else {
            fe.line(&format!("return {};", c));
        }
    }
    let mut out = String::new();
    let _ = writeln!(out, "{} {{", signature(p, f));
    out.push_str(&fe.top);
    out.push_str(&fe.out);
    out.push_str("}\n\n");
    out
}

/// Thunks: functions used as values, with the closure convention.
fn emit_thunks(p: &Program, lifted: &mut Lifted) {
    for &i in &lifted.thunks.clone() {
        let f = &p.fns[i];
        let ft = crate::ir::FnTy {
            params: f
                .params
                .iter()
                .map(|&id| {
                    let mode = match f.locals[id].kind {
                        LocalKind::Param(m) => m,
                        _ => ParamMode::Borrow,
                    };
                    (mode, f.locals[id].ty)
                })
                .collect(),
            ret: f.ret,
            c_abi: false,
        };
        let names: Vec<String> = (0..ft.params.len()).map(|k| format!("a{}", k)).collect();
        let (ret, ps) = fn_c_parts(p, &ft, Some(&names));
        let args: Vec<String> = ft
            .params
            .iter()
            .enumerate()
            .filter(|(_, (_, t))| c_type(p, *t).is_some())
            .map(|(k, _)| format!("a{}", k))
            .collect();
        let mut sig_params = vec!["void *env".to_string()];
        sig_params.extend(ps);
        let sig = format!("static AND_UNUSED {} {}_thunk{}({})", ret, prefix(p), i, sig_params.join(", "));
        let call = format!("{}({})", mangle(p, f), args.join(", "));
        let body = if ret == "void" { format!("{};", call) } else { format!("return {};", call) };
        let _ = writeln!(lifted.protos, "{};", sig);
        let _ = writeln!(lifted.defs, "{} {{\n    (void)env;\n    {}\n}}\n", sig, body);
    }
}

/// Drop functions: the closure of the types used by the functions.
fn emit_glue(p: &Program, glue: &mut Glue) -> String {
    let mut glue_defs = String::new();
    let mut i = 0;
    while i < glue.types.len() {
        let t = glue.types[i];
        let body = glue_body(p, t, glue);
        let ct = c_type(p, t).unwrap();
        let _ = writeln!(glue_defs, "static AND_UNUSED void {}_drop{}({} *p) {{", prefix(p), i, ct);
        glue_defs.push_str(&body);
        glue_defs.push_str("}\n\n");
        i += 1;
    }
    glue_defs
}

/// Prototypes of the drop functions and of every live function, and the
/// declarations of foreign functions.
fn emit_prototypes<'p>(
    p: &Program,
    fns: impl Iterator<Item = &'p crate::ir::Function>,
    glue: &Glue,
    out: &mut String,
) {
    for (i, &t) in glue.types.iter().enumerate() {
        let _ =
            writeln!(out, "static AND_UNUSED void {}_drop{}({} *p);", prefix(p), i, c_type(p, t).unwrap());
    }
    for f in fns {
        if f.kind == crate::ir::FnKind::Extern {
            if let Some(d) = extern_decl(p, f) {
                let _ = writeln!(out, "{}", d);
            }
            continue;
        }
        match &f.export {
            Some(sym) => {
                let _ = writeln!(out, "{} __asm__(AND_SYM(\"{}\"));", signature(p, f), sym);
            }
            None => {
                let _ = writeln!(out, "{};", signature(p, f));
            }
        }
    }
}

/// The C `main`: runs the program's `main`; one returning `Err(e)` prints
/// `error: {e}` and exits with 1 ([err.exit]).
fn emit_c_main(p: &Program, out: &mut String) {
    let _ = writeln!(out, "int main(int argc, char **argv) {{");
    out.push_str("    and_runtime_init();\n");
    out.push_str("    and_rt_args_init(argc, argv);\n");
    let main_fn = &p.fns[p.main];
    match main_fn.ret {
        Ty::Enum(e) => {
            // `main` returning `Err(e)` prints `error: {e}` and exits with
            // 1 ([err.exit]).
            let def = &p.enums[e as usize];
            let err_ty = def.variants[1].fields[0].ty;
            let _ =
                writeln!(out, "    const {} r = {}();", c_type(p, main_fn.ret).unwrap(), mangle(p, main_fn));
            let _ = writeln!(out, "    if (r.tag == {}) {{", c_int_literal(def.variants[1].tag, def.tag_ty));
            out.push_str("        and_begin_stderr();\n");
            out.push_str("        and_write_bytes(AND_STDERR, \"error: \", 7);\n");
            let _ = writeln!(out, "        {}", main_error_write(err_ty, "r.u.v1.f0"));
            out.push_str("        and_write_newline(AND_STDERR);\n");
            out.push_str("        and_exit(1);\n    }\n");
        }
        _ => {
            let _ = writeln!(out, "    {}();", mangle(p, main_fn));
        }
    }
    out.push_str("    return and_exit_ok();\n}\n");
}
