//! Borrow origins ([own.ref.where], [own.ref.return]) on checked IR.
//!
//! Values of scoped types (`str`, slices, `scoped` structs and enums, and
//! aggregates containing them) borrow from somewhere. This pass computes,
//! for every expression of a scoped type, the set of **origins** it may
//! borrow from: the static data, a parameter, a local (or a part of one),
//! or a temporary. The analysis is flow-insensitive: a local's origins are
//! the union of everything assigned to it, iterated to a fixpoint.
//!
//! Checks:
//! - a returned borrow must derive from the parameters allowed by the
//!   derivation rule (E0613);
//! - a borrow stored in a binding may not come from a temporary (destroyed
//!   at the end of its statement) or from a local declared in a block that
//!   ends before the binding's (E0614);
//! - a borrow stored through a `mut` parameter may not come from the
//!   function's parameters or locals (E0610);
//! - a `ref(static) str` field holds only static strings (E0611).

use crate::diag::{Diagnostic, Diagnostics};
use crate::ir::{
    place_of, Block, CallArg, Expr, ExprKind, Function, IterSrc, LocalId, LocalKind, ParamMode, Place,
    Program, Proj, Root, Stmt, Ty,
};
use crate::source::Span;
use std::cell::Cell;
use std::collections::{BTreeMap, BTreeSet};

mod live;
mod pattern;

#[derive(Clone, Copy, Debug, PartialEq, Eq, PartialOrd, Ord)]
enum Origin {
    Static,
    Param(LocalId),
    Local(LocalId),
    Temp,
}

type Origins = BTreeSet<Origin>;

pub fn check(p: &Program) -> Diagnostics {
    let mut diags = Diagnostics::default();
    // Instances repeat their templates' checks.
    for f in p.fns.iter().filter(|f| f.kind != crate::ir::FnKind::Instance) {
        let mut a = Analyzer {
            p,
            f,
            origins: vec![Origins::new(); f.locals.len()],
            field_only: BTreeMap::new(),
            returned_fields: BTreeMap::new(),
            iter_text: BTreeMap::new(),
            alias: vec![false; f.locals.len()],
            alias_storage: vec![None; f.locals.len()],
            alias_places: vec![None; f.locals.len()],
            alias_parents: vec![None; f.locals.len()],
            alias_box_owner: vec![None; f.locals.len()],
            alias_borrow_source: vec![None; f.locals.len()],
            depth: vec![0; f.locals.len()],
            report: false,
            diags: &mut diags,
            changed: false,
            reported: false,
            closures: Vec::new(),
            live_loops: Vec::new(),
            reaching: Vec::new(),
            member_counts: vec![0; f.locals.len()],
            operand_places: Vec::new(),
            exclusive_captures: BTreeSet::new(),
            enclosing_defers: Vec::new(),
            loop_input_defer_base: 0,
            prepared_split: Vec::new(),
            capture_slots: 0,
            owned_capture_places: BTreeMap::new(),
            aggregate_limit: Cell::new(None),
            pending_view_uses: Vec::new(),
            binding_captures: vec![None; f.locals.len()],
            binding_places: vec![Vec::new(); f.locals.len()],
            direct_ref_places: vec![None; f.locals.len()],
        };
        for &id in &f.params {
            a.origins[id].insert(Origin::Param(id));
        }
        // Origins only grow and the sets are finite. A chain of assignments
        // in reverse dependency order can require one pass per link.
        loop {
            a.changed = false;
            a.block(&f.body, 1);
            if !a.changed {
                break;
            }
        }
        a.report = true;
        a.block(&f.body, 1);
        if let Some(t) = &f.body.tail {
            a.check_return(t, t.loc.span);
        }
        a.check_live_borrows(&f.body);
    }
    diags
}

struct Analyzer<'a> {
    p: &'a Program,
    f: &'a Function,
    origins: Vec<Origins>,
    returned_fields: BTreeMap<LocalId, (LocalId, u32)>,
    field_only: BTreeMap<(LocalId, Origin), u32>,
    iter_text: BTreeMap<LocalId, LocalId>,
    /// Locals that stand for a borrowed place (`ref` bindings, loop
    /// variables over elements, borrowing pattern bindings): borrowing them
    /// borrows what they name.
    alias: Vec<bool>,
    /// Definite storage roots of explicit aliases formed without indirection.
    alias_storage: Vec<Option<LocalId>>,
    /// Owned places behind explicit aliases, for projected overlap checks.
    alias_places: Vec<Option<Place>>,
    /// Source aliases of explicit reborrows with resolved owned places.
    alias_parents: Vec<Option<LocalId>>,
    /// Owning box roots for aliases whose addresses are not inline storage.
    alias_box_owner: Vec<Option<LocalId>>,
    /// Stable reference or slice backing an explicit alias reached through indirection.
    alias_borrow_source: Vec<Option<LocalId>>,
    /// Block nesting depth of each local's declaration.
    depth: Vec<u32>,
    report: bool,
    diags: &'a mut Diagnostics,
    changed: bool,
    reported: bool,
    /// The closures being analyzed, innermost last: the first local
    /// declared in each and its result type.
    closures: Vec<(usize, Ty)>,
    live_loops: Vec<live::LoopTargets>,
    reaching: Vec<live::ReachingRef>,
    /// Only ordinary let slots have independently replaceable members.
    member_counts: Vec<u32>,
    // Identity only, never dereferenced. Entries live only during the statement scan.
    operand_places: Vec<(*const Expr, Vec<Place>)>,
    exclusive_captures: BTreeSet<(LocalId, LocalId)>,
    enclosing_defers: Vec<std::rc::Rc<Block>>,
    loop_input_defer_base: usize,
    prepared_split: Vec<(crate::ir::LoopId, Origins)>,
    capture_slots: usize,
    owned_capture_places: BTreeMap<usize, Place>,
    aggregate_limit: Cell<Option<Span>>,
    pending_view_uses: Vec<(LocalId, Span)>,
    binding_captures: Vec<Option<(LocalId, Span)>>,
    binding_places: Vec<Vec<Place>>,
    /// Definite targets, not the possibly incomplete set of backing places.
    direct_ref_places: Vec<Option<Place>>,
}

impl Analyzer<'_> {
    fn scoped(&self, t: Ty) -> bool {
        is_scoped(self.p, t)
    }

    fn add(&mut self, id: LocalId, o: &Origins) {
        self.add_at(id, o, None);
    }

    fn error(&mut self, code: &'static str, span: Span, msg: String, help: &str) {
        self.report_error(Diagnostic::error(code, span, msg).with_help(help));
    }

    fn report_error(&mut self, diagnostic: Diagnostic) {
        // One report per function: later ones are usually consequences.
        if self.report && !self.reported {
            self.reported = true;
            self.diags.push(diagnostic);
        }
    }

    /// What borrowing the place `p` borrows from.
    fn place_origins(&self, p: &Place) -> Origins {
        let mut o = Origins::new();
        match p.root {
            Root::Static(_) => {
                o.insert(Origin::Static);
            }
            Root::Local(id) => {
                let l = &self.f.locals[id];
                if self.alias[id] {
                    o.extend(self.origins[id].iter().copied());
                } else {
                    match l.kind {
                        LocalKind::Param(ParamMode::Borrow | ParamMode::Mut) => {
                            o.insert(Origin::Param(id));
                        }
                        _ => {
                            o.insert(Origin::Local(id));
                        }
                    }
                }
                // Through a box or a borrowed view, the place is reached
                // through the root's value.
                if self.scoped(l.ty) {
                    o.extend(self.origins[id].iter().copied());
                }
            }
        }
        o
    }

    /// What borrowing the value of `e` borrows from.
    fn borrow_of(&self, e: &Expr, result: Ty) -> Origins {
        // A scoped aggregate can lend its own storage as well as the
        // descriptors it contains. place_origins includes both.
        if self.scoped(e.ty)
            && !(matches!(e.ty, Ty::Struct(_) | Ty::Tuple(_) | Ty::Enum(_) | Ty::Array(_))
                && can_lend(self.p, e.ty, result))
        {
            return self.value(e);
        }
        if !can_lend(self.p, e.ty, result) {
            return Origins::new();
        }
        if let Some(p) = place_of(e) {
            return self.place_origins(&p);
        }
        match &e.kind {
            ExprKind::Temp(x) => self.borrow_of(x, result),
            _ => [Origin::Temp].into_iter().collect(),
        }
    }

    /// The origins of a value of a scoped type.
    fn value(&self, e: &Expr) -> Origins {
        let mut o = Origins::new();
        if !self.scoped(e.ty) {
            return o;
        }
        if let Some(p) = place_of(e) {
            return self.read_place(&p);
        }
        match &e.kind {
            ExprKind::Str(_) | ExprKind::FnRef(_) => {
                o.insert(Origin::Static);
            }
            // A closure borrows what it captures.
            ExprKind::Closure { captures, .. } => {
                if captures.is_empty() {
                    o.insert(Origin::Static);
                }
                for &(capture, _) in captures {
                    o.insert(Origin::Local(capture));
                    o.extend(&self.origins[capture]);
                }
            }
            ExprKind::CallValue(c, _) => {
                o.extend(self.value(c));
                for a in self.result_args(e) {
                    o.extend(self.arg(a, e.ty));
                }
            }
            ExprKind::Move(p) | ExprKind::Take(p) => return self.read_place(p),
            ExprKind::AddrOf(p, _) => return self.place_origins(p),
            ExprKind::Temp(x) | ExprKind::Deref(x) | ExprKind::Index(x, _) => return self.value(x),
            ExprKind::Field(x, i) => {
                if self.static_ref(x.ty, *i) {
                    o.insert(Origin::Static);
                } else {
                    return self.value(x);
                }
            }
            ExprKind::Slice { base, .. } => return self.borrow_of(base, e.ty),
            ExprKind::Intrinsic(_, _) | ExprKind::Call(..) | ExprKind::GenericCall(..) => {
                for a in self.result_args(e) {
                    o.extend(self.arg(a, e.ty));
                }
            }
            ExprKind::Struct(_, fs) | ExprKind::Variant(_, _, fs) => {
                for (_, x) in fs {
                    o.extend(self.value(x));
                }
            }
            ExprKind::Tuple(xs) | ExprKind::Array(xs) => {
                for x in xs {
                    o.extend(self.value(x));
                }
            }
            // The input is evaluated, but an empty array cannot carry its borrow.
            ExprKind::Repeat(x, n) if *n != 0 => return self.value(x),
            ExprKind::If(_, t, el) => {
                o.extend(self.block_value(t));
                if let Some(el) = el {
                    o.extend(self.block_value(el));
                }
            }
            ExprKind::Block(b) => return self.block_value(b),
            ExprKind::Match { arms, .. } => {
                for a in arms {
                    o.extend(self.value(&a.body));
                }
            }
            ExprKind::Loop(id, b) => b.for_each_break_value(*id, &mut |v| o.extend(self.value(v))),
            _ => {}
        }
        o
    }

    // Origins and exact places must agree on which arguments the result
    // can borrow, even when several arguments project from the same owner.
    fn result_args<'b>(&self, e: &'b Expr) -> &'b [CallArg] {
        match &e.kind {
            ExprKind::Call(target, args) | ExprKind::GenericCall(target, _, args) => {
                let callee = &self.p.fns[*target];
                let has_self = callee.params.first().is_some_and(|&id| callee.locals[id].name == "self");
                if has_self || callee.borrows_first {
                    &args[..1]
                } else {
                    args
                }
            }
            ExprKind::Intrinsic(_, args) | ExprKind::CallValue(_, args) => args,
            _ => &[],
        }
    }

    fn arg(&self, a: &CallArg, result: Ty) -> Origins {
        match a {
            CallArg::Borrow(v) => self.borrow_of(v, result),
            CallArg::Take(v) => self.value(v),
            CallArg::Mut(p, _) => self.place_origins(p),
            CallArg::MutView(_, p, _) => self.place_origins(p),
        }
    }

    /// The origins of the value read from a place of a scoped type.
    fn read_place(&self, p: &Place) -> Origins {
        let mut o = Origins::new();
        match p.root {
            Root::Static(_) => {
                o.insert(Origin::Static);
            }
            Root::Local(id) => {
                // A `ref(static) str` field of a non-scoped value.
                let mut t = self.f.locals[id].ty;
                for pr in &p.path {
                    if matches!(pr, Proj::Field(i) if self.static_ref(t, *i)) {
                        o.insert(Origin::Static);
                        return o;
                    }
                    t = self.p.proj_ty(t, pr);
                }
                if self.scoped(self.f.locals[id].ty) {
                    o.extend(self.read_origins(id, p));
                } else {
                    // A scoped part of a non-scoped value: only through a
                    // reference or element of a borrowed container.
                    o.extend(self.place_origins(p));
                }
            }
        }
        o
    }

    fn static_ref(&self, t: Ty, i: u32) -> bool {
        match t {
            Ty::Struct(s) => self.p.structs[s as usize].fields.get(i as usize).is_some_and(|f| f.static_ref),
            _ => false,
        }
    }

    fn block_value(&self, b: &Block) -> Origins {
        b.tail.as_ref().map(|t| self.value(t)).unwrap_or_default()
    }

    // ------------------------------------------------------------- walk

    fn block(&mut self, b: &Block, depth: u32) {
        for (i, s) in b.stmts.iter().enumerate() {
            self.stmt(s, depth, &b.stmts[..i]);
        }
        if let Some(t) = &b.tail {
            self.expr(t, depth);
        }
    }

    fn stmt(&mut self, s: &Stmt, depth: u32, before: &[Stmt]) {
        match s {
            Stmt::Let(id, init) => {
                self.depth[*id] = depth;
                self.record_members(*id);
                if let Some(e) = init {
                    self.expr(e, depth);
                    if self.scoped(e.ty) {
                        self.record_returned_field(*id, e);
                        self.record_binding_capture(*id, e);
                        let o = self.value(e);
                        self.stored(&o, *id, e.loc.span);
                        self.add(*id, &o);
                    }
                }
            }
            Stmt::LetRef(id, p) => {
                self.depth[*id] = depth;
                self.alias[*id] = true;
                let place = self.owned_alias_place(p);
                self.alias_parents[*id] = place.as_ref().and_then(|_| self.inline_alias_root(p));
                self.alias_places[*id] = place;
                self.alias_storage[*id] = self.storage_root(p, false).and_then(|root| {
                    if self.alias[root] {
                        self.alias_storage[root]
                    } else {
                        Some(root)
                    }
                });
                self.alias_box_owner[*id] = self
                    .box_address_owner(p)
                    .or_else(|| self.inline_alias_root(p).and_then(|root| self.alias_box_owner[root]));
                self.alias_borrow_source[*id] = self
                    .alias_initializer_source(p)
                    .filter(|_| !p.path.is_empty())
                    .or_else(|| self.inline_alias_root(p).and_then(|root| self.alias_borrow_source[root]));
                let o = self.place_origins(p);
                self.add(*id, &o);
                p.for_each_index(&mut |i| self.expr(i, depth));
            }
            Stmt::Assign(p, e) | Stmt::CompoundAssign(p, _, e, _) => {
                self.expr(e, depth);
                p.for_each_index(&mut |i| self.expr(i, depth));
                self.store_descriptor(p, e, e.loc.span);
            }
            Stmt::Expr(Expr { kind: ExprKind::Is(x, pat, moves), .. }) => {
                self.expr(x, depth);
                self.bind_pat(x, pat, *moves, depth, before);
            }
            Stmt::Expr(e) => self.expr(e, depth),
            Stmt::Defer(b) => self.block(b, depth + 1),
        }
    }

    /// A borrow with origins `o` is stored in local `target`.
    fn stored(&mut self, o: &Origins, target: LocalId, span: Span) {
        if o.contains(&Origin::Temp) {
            self.error(
                "E0614",
                span,
                "this borrows a temporary value, which is destroyed at the end of the statement".into(),
                "store the value in a binding first, and borrow from that binding",
            );
            return;
        }
        for x in o {
            if let Origin::Local(src) = x {
                if self.depth[*src] > self.depth[target] {
                    let (s, t) = (self.f.locals[*src].name.clone(), self.f.locals[target].name.clone());
                    self.error(
                        "E0614",
                        span,
                        format!("`{}` borrows from `{}`, which is destroyed before `{}`", t, s, t),
                        "declare the borrowed value in the same block as the binding, or earlier",
                    );
                    return;
                }
            }
        }
    }

    fn check_static_field(&mut self, p: &Place, o: &Origins, span: Span) {
        let Root::Local(id) = p.root else { return };
        let mut t = self.f.locals[id].ty;
        for pr in &p.path {
            if let Proj::Field(i) = pr {
                if self.static_ref(t, *i) && o.iter().any(|x| *x != Origin::Static) {
                    self.static_field_error(span);
                    return;
                }
            }
            t = self.p.proj_ty(t, pr);
        }
    }

    /// A `ref(static) str` field built from `x` holds only static text.
    fn static_field(&mut self, static_ref: bool, x: &Expr) {
        if static_ref && self.value(x).iter().any(|o| *o != Origin::Static) {
            self.static_field_error(x.loc.span);
        }
    }

    fn static_field_error(&mut self, span: Span) {
        self.error(
            "E0611",
            span,
            "a `ref(static) str` field can only hold a string literal or a static".into(),
            "declare the type `scoped` to hold borrowed strings, or store an owned `String`",
        );
    }

    fn check_return(&mut self, v: &Expr, span: Span) {
        if !self.scoped(self.f.ret) {
            return;
        }
        let o = self.value(v);
        let has_self = self.f.params.first().is_some_and(|&id| self.f.locals[id].name == "self");
        // `-> mut ref T` derives from `mut` parameters only (E0612).
        if contains_mut_ref(self.p, self.f.ret) && self.mut_ref_from_shared(&o, span) {
            return;
        }
        for x in &o {
            if let Some((msg, help)) = self.bad_return_origin(x, has_self) {
                self.error("E0613", span, msg, &help);
                return;
            }
        }
    }

    /// E0612 if a returned `mut ref` derives from a parameter that is not
    /// `mut`. Returns whether it was reported.
    fn mut_ref_from_shared(&mut self, o: &Origins, span: Span) -> bool {
        for x in o {
            let Origin::Param(p) = x else { continue };
            let pl = &self.f.locals[*p];
            if pl.kind == LocalKind::Param(ParamMode::Mut) {
                continue;
            }
            let msg = format!(
                "this returns a `mut ref` derived from `{}`, which is not borrowed as `mut`",
                pl.name
            );
            let help = if pl.name == "self" {
                "declare the method with `mut self`".to_string()
            } else {
                format!("declare the parameter `mut {}`", pl.name)
            };
            self.error("E0612", span, msg, &help);
            return true;
        }
        false
    }

    /// Why a returned borrow may not have origin `x` (message, help), if
    /// it may not ([own.ref.return]).
    fn bad_return_origin(&self, x: &Origin, has_self: bool) -> Option<(String, String)> {
        match x {
            Origin::Static => None,
            Origin::Param(p) => {
                let pl = &self.f.locals[*p];
                let allowed = if self.f.borrows_first && self.f.params.first() != Some(p) {
                    false
                } else if has_self {
                    pl.name == "self"
                } else {
                    matches!(pl.kind, LocalKind::Param(ParamMode::Borrow | ParamMode::Mut))
                        || self.scoped(pl.ty)
                };
                (!allowed).then(|| {
                    (
                        format!("this returns a borrow of the parameter `{}`", pl.name),
                        if self.f.borrows_first {
                            "this library helper returns borrows from its first parameter only".into()
                        } else {
                            "a method's returned borrow derives from `self` only ([own.ref.return])".into()
                        },
                    )
                })
            }
            Origin::Local(l) => {
                let pl = &self.f.locals[*l];
                if !matches!(pl.kind, LocalKind::Param(ParamMode::Take)) || has_self {
                    return Some((
                        format!("this returns a borrow of the local `{}`", pl.name),
                        "the local is destroyed when the function returns; return an owned value such as a `String`".into(),
                    ));
                }
                // A `take` parameter of a scoped type passes its borrow
                // along.
                (!self.scoped(pl.ty)).then(|| {
                    (
                        format!("this returns a borrow of `{}`, which the function owns", pl.name),
                        "the parameter is destroyed when the function returns; return an owned value".into(),
                    )
                })
            }
            Origin::Temp => Some((
                "this returns a borrow of a temporary value".into(),
                "the temporary is destroyed when the function returns; return an owned value".into(),
            )),
        }
    }

    /// A closure's result may borrow from its parameters, from what it
    /// captures, or from static data, but not from its own locals.
    fn check_closure_return(&mut self, v: &Expr, start: usize, ret: Ty) {
        if !self.scoped(ret) {
            return;
        }
        for x in self.value(v) {
            let msg = match x {
                Origin::Local(l) if l >= start && !matches!(self.f.locals[l].kind, LocalKind::Param(_)) => {
                    format!("this closure returns a borrow of its local `{}`", self.f.locals[l].name)
                }
                Origin::Temp => "this closure returns a borrow of a temporary value".to_string(),
                _ => continue,
            };
            let span = match &v.kind {
                ExprKind::Block(b) => b.tail.as_ref().map(|t| t.loc.span).unwrap_or(v.loc.span),
                _ => v.loc.span,
            };
            self.error(
                "E0613",
                span,
                msg,
                "the value is destroyed when the closure returns; return an owned value",
            );
            return;
        }
    }

    // Origins describe whole locals, not field paths. Use them here only
    // for a whole owner and a view or alias already bound before the call.
    fn check_bound_view_args(&mut self, args: &[CallArg]) {
        if !self.report || self.reported {
            return;
        }
        for a in args {
            let (CallArg::Mut(p, loc) | CallArg::MutView(_, p, loc)) = a else { continue };
            let Some(owner) = self.whole_owner(p) else { continue };
            if let Some(view) = args.iter().find_map(|arg| self.bound_view_of(arg, owner)) {
                let owner = &self.f.locals[owner].name;
                let view = &self.f.locals[view].name;
                self.error(
                    "E0601",
                    loc.span,
                    format!("`{owner}` is passed as `mut` while `{view}` borrows it in the same call"),
                    "use a view of separate storage for the other argument",
                );
                return;
            }
        }
    }

    /// A `ref(static) str` field passed `mut` may be given any other
    /// argument's text (`std.mem.replace`), so every other argument must be
    /// static (E0611).
    fn check_static_mut_args(&mut self, args: &[CallArg]) {
        for (k, a) in args.iter().enumerate() {
            let (CallArg::Mut(p, loc) | CallArg::MutView(_, p, loc)) = a else { continue };
            let mut o = Origins::new();
            for (j, b) in args.iter().enumerate() {
                if j != k {
                    o.extend(self.arg(b, Ty::Str));
                }
            }
            self.widen_mut_target(p);
            self.check_static_field(p, &o, loc.span);
        }
    }

    fn whole_owner(&self, p: &Place) -> Option<LocalId> {
        let Root::Local(owner) = p.root else { return None };
        (p.path.is_empty() && !self.alias[owner] && !self.scoped(self.f.locals[owner].ty)).then_some(owner)
    }

    fn borrows_owner(&self, view: LocalId, owner: LocalId) -> bool {
        let origins = &self.origins[view];
        origins.contains(&Origin::Local(owner)) || origins.contains(&Origin::Param(owner))
    }

    fn bound_view_of(&self, arg: &CallArg, owner: LocalId) -> Option<LocalId> {
        let view = match arg {
            CallArg::Mut(p, _) => self.bound_place_source(p)?,
            CallArg::MutView(_, p, _) => {
                self.inline_alias_root(p).or_else(|| self.stable_ref_projection(p))?
            }
            _ => self.retained_view_binding(arg)?,
        };
        self.borrows_owner(view, owner).then_some(view)
    }

    fn bound_place_source(&self, place: &Place) -> Option<LocalId> {
        self.inline_alias_root(place)
            .or_else(|| self.stable_ref_projection(place))
            .or_else(|| self.slice_place_backing(place).map(|(id, _)| id))
    }

    fn inline_alias_root(&self, p: &Place) -> Option<LocalId> {
        self.storage_root(p, false).filter(|&id| self.alias[id])
    }

    fn owned_storage_root(&self, place: &Place) -> Option<LocalId> {
        let root = self.storage_root(place, true)?;
        // A scoped aggregate owns its fields, but its descriptor origins
        // need a place overlap check even when the whole record changes.
        if !self.alias[root]
            && matches!(self.f.locals[root].ty, Ty::Struct(_) | Ty::Tuple(_) | Ty::Enum(_) | Ty::Array(_))
        {
            return Some(root);
        }
        self.whole_owner(&Place::local(root))
    }

    fn owned_alias_place(&self, place: &Place) -> Option<Place> {
        if self.owned_storage_root(place).is_some() {
            return Some(place.clone());
        }
        let id = self.inline_alias_root(place)?;
        let mut source = self.alias_places[id].clone()?;
        source.path.extend(place.path.iter().cloned());
        Some(source)
    }

    fn box_address_owner(&self, place: &Place) -> Option<LocalId> {
        if !place.path.iter().any(|proj| matches!(proj, Proj::Deref)) {
            return None;
        }
        // Storage-root tracking permits Box dereferences after inline projections.
        // The whole-owner check excludes the separate root-reference case.
        self.owned_storage_root(place)
    }

    // Lists own their elements, just as boxes own the storage behind
    // their dereference. Other pointers and views may reach unrelated storage.
    fn storage_root(&self, p: &Place, follow_owner: bool) -> Option<LocalId> {
        let Root::Local(id) = p.root else { return None };
        let mut ty = self.f.locals[id].ty;
        for (depth, projection) in p.path.iter().enumerate() {
            match projection {
                Proj::Field(_) => {}
                Proj::Index(..) if matches!(ty, Ty::Array(_)) => {}
                Proj::Index(..) if matches!(ty, Ty::Struct(s) if self.p.structs[s as usize].seq) => {}
                Proj::Deref if follow_owner && matches!(ty, Ty::Boxed(_)) => {}
                // The root reference has tracked origins; a reference
                // reached through a field may have different origins.
                Proj::Deref if follow_owner && depth == 0 && matches!(ty, Ty::Ref(_)) => {}
                _ => return None,
            }
            ty = self.p.proj_ty(ty, projection);
        }
        Some(id)
    }

    fn retained_view_binding(&self, arg: &CallArg) -> Option<LocalId> {
        let (CallArg::Borrow(value) | CallArg::Take(value)) = arg else { return None };
        if matches!(value.kind, ExprKind::Slice { .. }) {
            return self.subview_local(value);
        }
        if let Some(source) = self.stable_view_base(value).or_else(|| self.stable_as_str_source(value)) {
            return Some(source);
        }
        // A borrowed array is passed by address even when it is Copy.
        if matches!(arg, CallArg::Borrow(_)) && matches!(value.ty, Ty::Array(_)) {
            let place = place_of(value)?;
            return self
                .inline_alias_root(&place)
                .or_else(|| self.stable_ref_projection(&place))
                .or_else(|| self.slice_backing_source(&place));
        }
        // Move checking has already rewritten consumed non-Copy locals.
        let (view, reborrow) = match &value.kind {
            ExprKind::Local(view) => (*view, false),
            ExprKind::Move(p) | ExprKind::Take(p) if p.path.is_empty() => match p.root {
                Root::Local(view) => (view, false),
                Root::Static(_) => return None,
            },
            ExprKind::AddrOf(p, _) => (self.bound_place_source(p)?, true),
            ExprKind::Field(..) | ExprKind::Index(..) => (self.inline_alias_root(&place_of(value)?)?, false),
            _ => return None,
        };
        let retains_borrow = match self.f.locals[view].kind {
            LocalKind::Const => self.scoped(value.ty),
            // Do not count ordinary copied reads as retained borrows.
            LocalKind::Ref(_) => matches!(arg, CallArg::Borrow(_)) && !self.p.is_copy(value.ty),
            _ => false,
        };
        (reborrow || retains_borrow).then_some(view)
    }

    /// The borrows an expression creates and the rules on them; `depth`
    /// is the block nesting, for borrows that may not outlive a block.
    fn expr(&mut self, e: &Expr, depth: u32) {
        match &e.kind {
            ExprKind::Return(Some(v)) => return self.return_borrows(v, depth),
            ExprKind::Call(_, args)
            | ExprKind::CallValue(_, args)
            | ExprKind::GenericCall(_, _, args)
            | ExprKind::Intrinsic(_, args) => {
                self.check_bound_view_args(args);
                self.check_static_mut_args(args);
                self.call_stores(e, args);
            }
            ExprKind::Closure { params, body, locals, .. } => {
                return self.closure_borrows(e.ty, params, body, locals.0, depth);
            }
            ExprKind::Struct(sid, fs) => {
                for (i, x) in fs {
                    self.static_field(self.p.structs[*sid as usize].fields[*i as usize].static_ref, x);
                }
            }
            ExprKind::Variant(eid, v, fs) => {
                let def = &self.p.enums[*eid as usize].variants[*v as usize];
                for (i, x) in fs {
                    self.static_field(def.fields[*i as usize].static_ref, x);
                }
            }
            // Names bound inside the matched value get their origins first:
            // origins only grow, so one read too early would stay wrong.
            ExprKind::Is(x, pat, moves) => {
                self.expr(x, depth);
                return self.bind_pat(x, pat, *moves, depth, &[]);
            }
            ExprKind::Match { scrutinee, arms, moves } => {
                self.expr(scrutinee, depth);
                for a in arms {
                    self.bind_pat(scrutinee, &a.pat, *moves, depth + 1, &[]);
                    if let Some(g) = &a.guard {
                        self.expr(g, depth);
                    }
                    self.expr(&a.body, depth);
                }
                return;
            }
            ExprKind::ForEach { var, index, src, body, .. } => {
                return self.for_each_borrows(*var, *index, src, body, depth);
            }
            ExprKind::If(c, t, el) => {
                self.expr(c, depth);
                self.block(t, depth + 1);
                if let Some(el) = el {
                    self.block(el, depth + 1);
                }
                return;
            }
            ExprKind::Block(b) | ExprKind::Loop(_, b) => {
                self.block(b, depth + 1);
                return;
            }
            ExprKind::While(_, c, b) => {
                self.expr(c, depth);
                self.block(b, depth + 1);
                return;
            }
            ExprKind::For { var, start, end, body, .. } => {
                self.depth[*var] = depth + 1;
                self.expr(start, depth);
                self.expr(end, depth);
                self.block(body, depth + 1);
                return;
            }
            _ => {}
        }
        e.for_each_child(&mut |c| self.expr(c, depth));
    }

    /// `return v`: the result may borrow only from the parameters (or,
    /// in a closure, from outside it), [own.ref.return].
    fn return_borrows(&mut self, v: &Expr, depth: u32) {
        self.expr(v, depth);
        if self.report {
            match self.closures.last() {
                Some(&(start, ret)) => self.check_closure_return(v, start, ret),
                None => self.check_return(v, v.loc.span),
            }
        }
    }

    /// A closure of type `ty`: its parameters borrow from the caller, and
    /// its result is checked like a function's ([expr.closure]). Locals
    /// from `first_local` on are the closure's own.
    fn closure_borrows(&mut self, ty: Ty, params: &[LocalId], body: &Expr, first_local: usize, depth: u32) {
        let Ty::Fn(f) = ty else { unreachable!("closure of a non-function type") };
        let ret = self.p.fn_types[f as usize].ret;
        for &p in params {
            self.depth[p] = depth + 1;
            self.add(p, &[Origin::Param(p)].into_iter().collect());
        }
        self.closures.push((first_local, ret));
        self.expr(body, depth + 1);
        if self.report {
            self.check_closure_return(body, first_local, ret);
            // A closure has its own exits and no caller continuation.
            self.check_live_closure(body);
        }
        self.closures.pop();
    }

    /// `for x in src`: the variable borrows the elements of an array,
    /// slice or list, or the pieces of a string ([own.ref]).
    fn for_each_borrows(
        &mut self,
        var: LocalId,
        index: Option<LocalId>,
        src: &IterSrc,
        body: &Block,
        depth: u32,
    ) {
        self.depth[var] = depth + 1;
        if let Some(i) = index {
            self.depth[i] = depth + 1;
        }
        src.for_each_expr(&mut |x| self.expr(x, depth));
        let o = match src {
            IterSrc::Elems(p, exclusive, _) => {
                self.bind_element(var, p, *exclusive);
                let mut o = self.place_origins(p);
                o.extend(self.read_place(p));
                o
            }
            IterSrc::Lines(x) | IterSrc::Split(x, _) => self.value(x),
            _ => Origins::new(),
        };
        self.add(var, &o);
        self.block(body, depth + 1);
    }

    /// A borrow with origins `o` assigned into local `id` (or a part of it).
    fn assign_local(&mut self, id: LocalId, target: &Place, o: &Origins, span: Span) {
        if self.f.locals[id].kind == LocalKind::Param(ParamMode::Mut) {
            if o.iter().any(|x| !matches!(x, Origin::Static)) {
                let name = self.f.locals[id].name.clone();
                self.error(
                    "E0610",
                    span,
                    format!("this borrow is stored in `{}`, which outlives the call", name),
                    "a `mut` parameter belongs to the caller; it can only hold borrows of static data",
                );
            }
            return;
        }
        self.stored(o, id, span);
        // Through a `mut ref` the named place holds it, not the binding.
        if !self.alias[id] {
            self.add_at(id, o, self.store_field(id, target));
        }
    }
}

/// Even a number or plain record can lend its own address to a returned
/// shared reference. An unrelated index argument cannot lend a record.
fn can_lend(p: &Program, t: Ty, result: Ty) -> bool {
    let mut held = Vec::new();
    has_storage(p, t, true, &mut held) || returns_ref_to(p, result, &held)
}

fn returns_ref_to(p: &Program, result: Ty, held: &[Ty]) -> bool {
    match result {
        Ty::Ref(id) => {
            let (target, exclusive) = p.refs[id as usize];
            !exclusive && (held.contains(&target) || held.iter().any(|t| matches!(t, Ty::Param(_))))
        }
        Ty::Tuple(i) => p.tuples[i as usize].iter().any(|&t| returns_ref_to(p, t, held)),
        Ty::Array(i) => returns_ref_to(p, p.arrays[i as usize].0, held),
        Ty::Struct(i) => p.structs[i as usize].fields.iter().any(|f| returns_ref_to(p, f.ty, held)),
        Ty::Enum(i) => p.enums[i as usize]
            .variants
            .iter()
            .any(|v| v.fields.iter().any(|f| returns_ref_to(p, f.ty, held))),
        _ => false,
    }
}

fn has_storage(p: &Program, t: Ty, indirect: bool, seen: &mut Vec<Ty>) -> bool {
    if seen.contains(&t) {
        return false;
    }
    seen.push(t);
    match t {
        // Storage behind a raw pointer (a `List`'s buffer) can be lent
        // as well as storage inside the value.
        Ty::String | Ty::Array(_) | Ty::Boxed(_) => true,
        Ty::Ptr(_) => indirect,
        Ty::Struct(s) => p.structs[s as usize].fields.iter().any(|f| has_storage(p, f.ty, indirect, seen)),
        Ty::Tuple(id) => p.tuples[id as usize].iter().any(|&e| has_storage(p, e, indirect, seen)),
        Ty::Enum(e) => p.enums[e as usize]
            .variants
            .iter()
            .any(|v| v.fields.iter().any(|f| has_storage(p, f.ty, indirect, seen))),
        _ => false,
    }
}

/// Whether `t` is or contains an exclusive borrow.
fn contains_mut_ref(p: &Program, t: Ty) -> bool {
    match t {
        Ty::Ref(r) => p.refs[r as usize].1 || contains_mut_ref(p, p.refs[r as usize].0),
        Ty::Tuple(id) => p.tuples[id as usize].iter().any(|&e| contains_mut_ref(p, e)),
        Ty::Enum(e) => p.enums[e as usize].generic.as_ref().is_some_and(|_| {
            p.enums[e as usize].variants.iter().any(|v| v.fields.iter().any(|f| contains_mut_ref(p, f.ty)))
        }),
        _ => false,
    }
}

/// Whether values of `t` borrow ([own.scoped.types]).
pub fn is_scoped(p: &Program, t: Ty) -> bool {
    match t {
        Ty::Str | Ty::Slice(_) | Ty::Fn(_) | Ty::Ref(_) => true,
        Ty::Struct(s) => p.structs[s as usize].scoped,
        Ty::Enum(e) => {
            let def = &p.enums[e as usize];
            def.scoped
                || def.generic.is_some()
                    && def.variants.iter().any(|v| v.fields.iter().any(|f| is_scoped(p, f.ty)))
        }
        Ty::Tuple(id) => p.tuples[id as usize].iter().any(|&e| is_scoped(p, e)),
        Ty::Array(a) => is_scoped(p, p.arrays[a as usize].0),
        _ => false,
    }
}
