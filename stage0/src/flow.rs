//! Definite initialization ([own.init]) and move checking ([own.move]) on
//! checked IR, which this pass also annotates for code generation.
//!
//! A forward dataflow analysis over the structured IR. The state maps each
//! local to `Init`, `Uninit` (not assigned on some path) or `Moved` with the
//! list of moved paths (`[]` for the whole value, `[1]` for field 1, ...);
//! `None` means "unreachable". Loops are iterated to a fixpoint with
//! diagnostics suppressed, then analyzed once more with diagnostics on.
//!
//! Each place expression is either *consumed* (used by value: a binding's
//! initializer, an assigned value, a returned or `break` value, a field of a
//! struct or tuple being built, a `take` argument, the value of a block) or
//! only *read* (operands, borrowed arguments, printed values, discarded
//! expression statements). Consuming a non-copy place moves it: the pass
//! rewrites the read into `ExprKind::Move`, so code generation knows which
//! reads transfer ownership. A borrowed temporary whose type has a
//! destructor is wrapped in `ExprKind::Temp`: it is destroyed at the end of
//! its statement ([own.drop]).
//!
//! Moves are tracked along field paths. A place that goes through an index
//! or a `Box` cannot be moved out of (E0530); reading or assigning it uses
//! the part of the place before the index.
//!
//! Patterns ([pat.bind]): matching a temporary gives its parts to the
//! bindings. Matching a place with `match` or `is` only borrows it, so a
//! binding of a non-copy part borrows that part (it cannot be moved out of,
//! E0530, or bound with `var`, E0531). A binding statement
//! (`const (a, b) = pair`) moves the parts it binds out of the place; the
//! built-in unwrapping forms consume the whole value.

use crate::diag::{Diagnostic, Diagnostics};
use crate::ir::{
    decode_variant_field, place_of, variant_field, BinOp, Block, CallArg, Expr, ExprKind, Function, IterSrc,
    LocalId, LocalKind, LoopId, ParamMode, Pat, Place, Program, Proj, Root, Stmt, Ty,
};
use crate::source::{SourceFile, Span};

type Path = Vec<u32>;

#[derive(Clone, Debug, PartialEq)]
enum St {
    Init,
    Uninit,
    /// Moved paths, sorted, none a prefix of another, each with the span of
    /// (one of) the moves.
    Moved(Vec<(Path, Span)>),
}

fn is_prefix(a: &[u32], b: &[u32]) -> bool {
    a.len() <= b.len() && a == &b[..a.len()]
}

fn normalize(mut m: Vec<(Path, Span)>) -> Vec<(Path, Span)> {
    m.sort_by(|a, b| a.0.cmp(&b.0).then(a.1.start.cmp(&b.1.start)));
    m.dedup_by(|b, a| a.0 == b.0);
    let paths: Vec<Path> = m.iter().map(|(p, _)| p.clone()).collect();
    m.retain(|(p, _)| !paths.iter().any(|q| q.len() < p.len() && is_prefix(q, p)));
    m
}

fn join_st(a: &St, b: &St) -> St {
    match (a, b) {
        (St::Init, St::Init) => St::Init,
        (St::Uninit, _) | (_, St::Uninit) => St::Uninit,
        (St::Moved(m), St::Init) | (St::Init, St::Moved(m)) => St::Moved(m.clone()),
        (St::Moved(x), St::Moved(y)) => St::Moved(normalize(x.iter().chain(y).cloned().collect())),
    }
}

type State = Option<Vec<St>>;

fn join(a: &State, b: &State) -> State {
    match (a, b) {
        (None, x) | (x, None) => x.clone(),
        (Some(a), Some(b)) => Some(a.iter().zip(b).map(|(x, y)| join_st(x, y)).collect()),
    }
}

pub fn check(p: &mut Program, src: &SourceFile) -> Diagnostics {
    let mut diags = Diagnostics::default();
    // An instance repeats its template's checks: its diagnostics would be
    // duplicates. It is still analyzed, for the moves it makes.
    let mut discarded = Diagnostics::default();
    for i in 0..p.fns.len() {
        let empty = Block { stmts: Vec::new(), tail: None, ty: Ty::Unit };
        let mut body = std::mem::replace(&mut p.fns[i].body, empty);
        {
            let f = &p.fns[i];
            let out = if f.kind == crate::ir::FnKind::Instance { &mut discarded } else { &mut diags };
            let mut a = Analyzer {
                p,
                f,
                src,
                diags: out,
                quiet: 0,
                reported: vec![false; f.locals.len()],
                reported_static: vec![false; p.statics.len()],
                loops: vec![LoopAcc::default(); f.loops],
                borrowed: vec![None; f.locals.len()],
                defers: Vec::new(),
                loop_defers: vec![0; f.loops],
                captured: Vec::new(),
                frozen: vec![None; f.locals.len()],
            };
            let mut st = vec![St::Uninit; f.locals.len()];
            for &p in &f.params {
                st[p] = St::Init;
            }
            let mut s = Some(st);
            a.block(&mut body, &mut s, true);
        }
        p.fns[i].body = body;
    }
    diags
}

#[derive(Clone, Default)]
struct LoopAcc {
    breaks: State,
    continues: State,
}

struct Analyzer<'a> {
    p: &'a Program,
    f: &'a Function,
    src: &'a SourceFile,
    diags: &'a mut Diagnostics,
    /// Nonzero while iterating a loop to its fixpoint.
    quiet: u32,
    reported: Vec<bool>,
    reported_static: Vec<bool>,
    loops: Vec<LoopAcc>,
    /// For pattern bindings that borrow a part of a place: the names of
    /// that part and of the matched place (for messages).
    borrowed: Vec<Option<(String, String)>>,
    /// The `defer` blocks registered in the enclosing scopes (copies, for
    /// checking them at every exit: they run there, [stmt.defer]).
    defers: Vec<Block>,
    /// For each loop: the number of registered defers when it was entered
    /// (`break` and `continue` run the defers registered inside it).
    loop_defers: Vec<usize>,
    /// The captures of the closures being analyzed, innermost last.
    captured: Vec<Vec<LocalId>>,
    /// Locals captured by a closure bound to a local: the closure's name and
    /// where it was bound. They cannot be moved while it may be called.
    frozen: Vec<Option<(String, Span)>>,
}

/// The bindings of a pattern with their paths relative to the matched
/// value.
pub fn pat_binds(p: &Pat, path: &mut Vec<u32>, out: &mut Vec<(LocalId, Path)>) {
    match p {
        Pat::Bind(id, sub) => {
            out.push((*id, path.clone()));
            if let Some(sub) = sub {
                pat_binds(sub, path, out);
            }
        }
        Pat::Tuple(ps) => {
            for (i, sp) in ps.iter().enumerate() {
                path.push(i as u32);
                pat_binds(sp, path, out);
                path.pop();
            }
        }
        Pat::Struct(_, fs) => {
            for (i, sp) in fs {
                path.push(*i);
                pat_binds(sp, path, out);
                path.pop();
            }
        }
        Pat::Variant(_, v, fs) => {
            for (i, sp) in fs {
                path.push(variant_field(*v, *i));
                pat_binds(sp, path, out);
                path.pop();
            }
        }
        Pat::Or(ps) => {
            for sp in ps {
                pat_binds(sp, path, out);
            }
        }
        Pat::Wild | Pat::Int(_) | Pat::Range(..) | Pat::Bool(_) | Pat::Str(_) => {}
    }
}

impl Analyzer<'_> {
    /// `x`, `x.name`, `self.pos.0`, `xs[_].v` for diagnostics.
    fn show_place(&self, place: &Place) -> String {
        let (mut s, mut t) = match place.root {
            Root::Local(id) => (self.f.locals[id].name.clone(), self.f.locals[id].ty),
            Root::Static(i) => (self.p.statics[i].name.clone(), self.p.statics[i].ty),
        };
        for pr in &place.path {
            match pr {
                Proj::Field(i) => s = self.show_field(&s, t, *i),
                Proj::Index(..) => s = format!("{}[_]", s),
                Proj::Deref if matches!(t, Ty::Ref(_)) => {}
                Proj::Deref if matches!(t, Ty::Ptr(_)) => s = format!("(*{})", s),
                Proj::Deref => s = format!("{}.get()", s),
            }
            t = self.p.proj_ty(t, pr);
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

    fn show_field(&self, base: &str, t: Ty, i: u32) -> String {
        match t {
            Ty::Struct(sid) => format!("{}.{}", base, self.p.structs[sid as usize].fields[i as usize].name),
            Ty::Enum(e) => {
                let (v, f) = decode_variant_field(i);
                let var = &self.p.enums[e as usize].variants[v as usize];
                format!("{}.{}", base, var.fields[f as usize].name)
            }
            _ => format!("{}.{}", base, i),
        }
    }

    /// `x.a.b` for a root and a field path.
    fn show(&self, root: Root, path: &[u32]) -> String {
        self.show_place(&Place { root, path: path.iter().map(|&i| Proj::Field(i)).collect() })
    }

    fn line_of(&self, span: Span) -> u32 {
        self.src.line_col(span.start).0
    }

    /// Reports `d` once per root (later errors on the same variable are
    /// usually consequences of the first).
    fn report(&mut self, root: Root, d: Diagnostic) {
        if self.quiet > 0 {
            return;
        }
        let seen = match root {
            Root::Local(id) => &mut self.reported[id],
            Root::Static(i) => &mut self.reported_static[i],
        };
        if !*seen {
            *seen = true;
            self.diags.push(d);
        }
    }

    /// Analyzes the index expressions of a place, in order.
    fn proj_indices(&mut self, place: &mut Place, s: &mut State) {
        for pr in &mut place.path {
            if let Proj::Index(idx, _) = pr {
                self.expr(idx, s, false);
            }
        }
    }

    /// Analyzes the index expressions inside a place expression.
    fn expr_indices(&mut self, e: &mut Expr, s: &mut State) {
        match &mut e.kind {
            ExprKind::Field(b, _) | ExprKind::Deref(b) => self.expr_indices(b, s),
            ExprKind::Index(b, idx) => {
                self.expr_indices(b, s);
                self.expr(idx, s, false);
            }
            _ => {}
        }
    }

    /// A use of `place`: consumed (moved if not copy) or only read.
    /// `explicit` is `take place`, which moves even copy values. Returns
    /// whether the use moved the value.
    #[allow(clippy::excessive_nesting, clippy::too_many_lines)] // size debt: split this function
    fn use_place(&mut self, place: &Place, span: Span, consume: bool, explicit: bool, s: &mut State) -> bool {
        let Some(st) = s else { return false };
        let ty = self.p.place_ty(self.f, place);
        let moves = explicit || (consume && !self.p.is_copy(ty));
        let id = match place.root {
            Root::Local(id) => id,
            Root::Static(i) => {
                if moves {
                    let name = self.show_place(place);
                    let d = Diagnostic::error(
                        "E0530",
                        span,
                        format!("cannot move out of `{}`, which is a static", name),
                    )
                    .with_help("statics are shared by the whole program; copy the copy fields you need");
                    self.report(Root::Static(i), d);
                }
                return false;
            }
        };
        let path = place.field_prefix();
        match &st[id] {
            St::Init => {}
            St::Uninit => {
                let local = &self.f.locals[id];
                let msg = format!("`{}` is used before it is definitely assigned", local.name);
                let help = format!(
                    "`{}` is declared on line {} without a value",
                    local.name,
                    self.line_of(local.decl)
                );
                self.report(place.root, Diagnostic::error("E0510", span, msg).with_help(help));
                return false;
            }
            St::Moved(m) => {
                if let Some((p, at)) = m.iter().find(|(p, _)| is_prefix(p, &path)) {
                    let (what, at) = (self.show(place.root, p), *at);
                    let msg = format!("use of moved value `{}`", self.show_place(place));
                    let help = format!(
                        "`{}` was moved on line {}; assign it a new value first, or copy the value before moving it",
                        what,
                        self.line_of(at)
                    );
                    self.report(place.root, Diagnostic::error("E0505", span, msg).with_help(help));
                    return false;
                }
                if let Some((p, at)) = m.iter().find(|(p, _)| is_prefix(&path, p)) {
                    let (part, at) = (self.show(place.root, p), *at);
                    let msg = format!("use of partially moved value `{}`", self.show_place(place));
                    let help = format!("`{}` was moved on line {}", part, self.line_of(at));
                    self.report(place.root, Diagnostic::error("E0506", span, msg).with_help(help));
                    return false;
                }
            }
        }
        if !moves {
            return false;
        }
        if self.captured.iter().any(|c| c.contains(&id)) {
            let name = self.show_place(place);
            let d = Diagnostic::error(
                "E0530",
                span,
                format!("cannot move `{}` out of the closure's environment", name),
            )
            .with_help("a closure borrows what it captures ([expr.closure]); give the closure a `take` parameter instead");
            self.report(place.root, d);
            return false;
        }
        if let Some((f, at)) = self.frozen[id].clone() {
            let name = self.show_place(place);
            let d = Diagnostic::error(
                "E0603",
                span,
                format!("cannot move `{}` while the closure `{}` borrows it", name, f),
            )
            .with_help(format!("the closure is bound on line {} and may still be called", self.line_of(at)));
            self.report(place.root, d);
            return false;
        }
        if !place.is_fields_only() {
            let name = self.show_place(place);
            let through_box = place.path.iter().any(|p| matches!(p, Proj::Deref));
            let (through_ref, through_ptr) = {
                let (mut t, mut r, mut q) =
                    (self.p.place_ty(self.f, &Place { root: place.root, path: Vec::new() }), false, false);
                for pr in &place.path {
                    match (pr, t) {
                        (Proj::Deref, Ty::Ref(_)) => r = true,
                        (Proj::Deref, Ty::Ptr(_)) => q = true,
                        _ => {}
                    }
                    t = self.p.proj_ty(t, pr);
                }
                (r, q)
            };
            let (msg, help) = if through_ptr {
                (
                    format!("cannot move out of `{}`, which is reached through a raw pointer", name),
                    "move it out with `std.ptr.read(p)`, which leaves the memory to be overwritten"
                        .to_string(),
                )
            } else if through_ref {
                (
                    format!("cannot move out of `{}`, which is reached through a borrow", name),
                    "copy or `.clone()` the value, or borrow it where it is needed".to_string(),
                )
            } else if through_box {
                (
                    format!("cannot move out of `{}`, the contents of a `Box`", name),
                    "move the whole box, or use `Box.into_inner(take b)`".to_string(),
                )
            } else {
                (
                    format!("cannot move out of `{}`, an element reached through an index", name),
                    "borrow it with `ref x = ...`, or swap or replace the element".to_string(),
                )
            };
            self.report(place.root, Diagnostic::error("E0530", span, msg).with_help(help));
            return false;
        }
        let kind = self.f.locals[id].kind;
        if let LocalKind::Ref(_) = kind {
            let name = self.show_place(place);
            let local = self.f.locals[id].name.clone();
            let d = Diagnostic::error(
                "E0530",
                span,
                format!("cannot move out of `{}`: `{}` is a `ref` binding", name, local),
            )
            .with_help("a `ref` binding borrows its place; move out of the place itself, or copy the value");
            self.report(place.root, d);
            return false;
        }
        if let Some((part, whole)) = self.borrowed[id].clone() {
            let name = self.show_place(place);
            let d = Diagnostic::error(
                "E0530",
                span,
                format!("cannot move out of `{}`, which borrows `{}`", name, part),
            )
            .with_help(format!("match on `take {}` to move the value into the pattern's bindings", whole));
            self.report(place.root, d);
            return false;
        }
        if !explicit {
            if let LocalKind::Param(mode @ (ParamMode::Borrow | ParamMode::Mut)) = kind {
                let name = self.show_place(place);
                let local = &self.f.locals[id].name;
                let (msg, help) = if local == "self" {
                    (
                        format!("cannot move out of `{}`: `self` is borrowed", name),
                        "declare the method with `take self` to consume the value".to_string(),
                    )
                } else {
                    let how = if mode == ParamMode::Mut { "mutably borrowed" } else { "borrowed" };
                    (
                        format!("cannot move out of `{}`, which is {} from the caller", name, how),
                        format!("declare the parameter `take {}` to receive ownership", local),
                    )
                };
                self.report(place.root, Diagnostic::error("E0530", span, msg).with_help(help));
                return false;
            }
        }
        // Moving a part out of a value whose type has a destructor would
        // leave `drop` a partial value ([own.move]).
        let mut t = self.f.locals[id].ty;
        for &i in &path {
            if self.p.has_drop_impl(t) {
                let d = Diagnostic::error(
                    "E0532",
                    span,
                    format!(
                        "cannot move `{}` out of `{}`, whose type implements `Drop`",
                        self.show_place(place),
                        self.f.locals[id].name
                    ),
                )
                .with_help("move the whole value, or replace the field instead of moving it");
                self.report(place.root, d);
                return false;
            }
            t = self.p.field_ty(t, i);
        }
        let moved = match &st[id] {
            St::Moved(m) => m.clone(),
            _ => Vec::new(),
        };
        let mut moved: Vec<(Path, Span)> = moved.into_iter().filter(|(p, _)| !is_prefix(&path, p)).collect();
        moved.push((path, span));
        st[id] = St::Moved(normalize(moved));
        true
    }

    /// An assignment to `place` (after its value has been evaluated).
    fn assign(&mut self, place: &Place, span: Span, s: &mut State) {
        let Some(st) = s else { return };
        let Root::Local(id) = place.root else { return };
        // Assigning an element or a boxed value needs the container.
        if !place.is_fields_only() {
            let mut prefix = place.clone();
            let n = place.field_prefix().len();
            prefix.path.truncate(n);
            self.use_place(&prefix, span, false, false, s);
            return;
        }
        let path = place.field_prefix();
        if path.is_empty() {
            st[id] = St::Init;
            return;
        }
        match &st[id] {
            St::Init => {}
            St::Uninit => {
                let name = self.f.locals[id].name.clone();
                let d = Diagnostic::error(
                    "E0510",
                    span,
                    format!("cannot assign to a field of `{}` before `{}` is initialized", name, name),
                )
                .with_help(format!("assign the whole value first: `{} = ...`", name));
                self.report(place.root, d);
            }
            St::Moved(m) => {
                if let Some((p, at)) = m.iter().find(|(p, _)| p.len() < path.len() && is_prefix(p, &path)) {
                    let (what, at) = (self.show(place.root, p), *at);
                    let d = Diagnostic::error(
                        "E0505",
                        span,
                        format!("cannot assign to `{}`: `{}` was moved", self.show_place(place), what),
                    )
                    .with_help(format!(
                        "`{}` was moved on line {}; assign the whole value first",
                        what,
                        self.line_of(at)
                    ));
                    self.report(place.root, d);
                    return;
                }
                let rest: Vec<(Path, Span)> =
                    m.iter().filter(|(p, _)| !is_prefix(&path, p)).cloned().collect();
                st[id] = if rest.is_empty() { St::Init } else { St::Moved(rest) };
            }
        }
    }

    fn block(&mut self, b: &mut Block, s: &mut State, consume_tail: bool) {
        let base = self.defers.len();
        // The state when the latest `defer` was registered, for analyzing
        // the real body if the end of the block is unreachable.
        let mut registered: Vec<(usize, State)> = Vec::new();
        for (i, stmt) in b.stmts.iter_mut().enumerate() {
            if let Stmt::Defer(d) = stmt {
                self.defers.push(d.clone());
                registered.push((i, s.clone()));
                continue;
            }
            self.stmt(stmt, s);
        }
        if let Some(t) = &mut b.tail {
            self.expr(t, s, consume_tail);
        }
        // The deferred blocks run at the end, in reverse order. Their
        // bodies are rewritten once (moves are flagged at run time).
        self.defers.truncate(base);
        for (i, at) in registered.into_iter().rev() {
            let Stmt::Defer(d) = &mut b.stmts[i] else { unreachable!() };
            if s.is_some() {
                self.block(d, s, false);
            } else {
                let mut st = at;
                self.block(d, &mut st, false);
            }
        }
    }

    /// Checks the deferred blocks registered since `from` against the state
    /// at an early exit (`return`, `break`, `continue`).
    fn run_defers(&mut self, from: usize, s: &State) {
        if s.is_none() {
            return;
        }
        let mut st = s.clone();
        for i in (from..self.defers.len()).rev() {
            let mut d = self.defers[i].clone();
            self.block(&mut d, &mut st, false);
        }
    }

    fn stmt(&mut self, stmt: &mut Stmt, s: &mut State) {
        match stmt {
            Stmt::Let(id, init) => match init {
                Some(e) => {
                    self.expr(e, s, true);
                    if let ExprKind::Closure { captures, .. } = &e.kind {
                        let name = self.f.locals[*id].name.clone();
                        for &(c, _) in captures {
                            self.frozen[c] = Some((name.clone(), self.f.locals[*id].decl));
                        }
                    }
                    if let Some(st) = s {
                        st[*id] = St::Init;
                    }
                }
                // A declaration in a loop starts uninitialized on every
                // iteration.
                None => {
                    if let Some(st) = s {
                        st[*id] = St::Uninit;
                    }
                }
            },
            Stmt::Assign(place, e) => {
                self.expr(e, s, true);
                self.proj_indices(place, s);
                self.assign(place, e.loc.span, s);
            }
            Stmt::CompoundAssign(place, _, e, loc) => {
                self.expr(e, s, false);
                self.proj_indices(place, s);
                self.use_place(place, loc.span, false, false, s);
                self.assign(place, loc.span, s);
            }
            Stmt::Expr(e) => self.expr(e, s, false),
            Stmt::LetRef(id, place) => {
                self.proj_indices(place, s);
                let span = self.f.locals[*id].decl;
                let place = place.clone();
                self.use_place(&place, span, false, false, s);
                if let Some(st) = s {
                    st[*id] = St::Init;
                }
            }
            Stmt::Defer(_) => unreachable!("handled by block"),
        }
    }

    fn expr(&mut self, e: &mut Expr, s: &mut State, consume: bool) {
        if place_of(e).is_some() {
            self.expr_indices(e, s);
            let place = place_of(e).unwrap();
            if self.use_place(&place, e.loc.span, consume, false, s) {
                e.kind = ExprKind::Move(place);
            }
            return;
        }
        self.expr_kind(e, s, consume);
        // A borrowed temporary with a destructor is destroyed at the end of
        // its statement.
        let wrap = !consume
            && e.ty != Ty::Never
            && !matches!(e.kind, ExprKind::Temp(_) | ExprKind::Move(_) | ExprKind::Take(_))
            && self.p.needs_drop(e.ty);
        if wrap {
            let ty = e.ty;
            let loc = e.loc;
            let inner = std::mem::replace(e, Expr { kind: ExprKind::Unit, ty, loc });
            e.kind = ExprKind::Temp(Box::new(inner));
        }
    }

    #[allow(clippy::cognitive_complexity, clippy::excessive_nesting, clippy::too_many_lines)] // size debt: split this function
    fn expr_kind(&mut self, e: &mut Expr, s: &mut State, consume: bool) {
        let span = e.loc.span;
        let ety = e.ty;
        match &mut e.kind {
            ExprKind::Int(_)
            | ExprKind::Float(_)
            | ExprKind::FloatLit(_)
            | ExprKind::Bool(_)
            | ExprKind::Str(_)
            | ExprKind::Char(_)
            | ExprKind::FnRef(_)
            | ExprKind::Unit => {}
            // The body runs zero or more times, wherever the closure is
            // called: it sees the captures as they are now, and its own
            // effects on them are not tracked past it.
            ExprKind::Closure { params, body, captures, .. } => {
                for &(c, _) in captures.iter() {
                    self.use_place(&Place::local(c), span, false, false, s);
                }
                let mut bs = s.clone();
                if let Some(st) = &mut bs {
                    for &p in params.iter() {
                        st[p] = St::Init;
                    }
                }
                let saved = std::mem::take(&mut self.defers);
                self.captured.push(captures.iter().map(|c| c.0).collect());
                self.expr(body, &mut bs, true);
                self.captured.pop();
                self.defers = saved;
            }
            ExprKind::CallValue(c, args) => {
                self.expr(c, s, false);
                self.args(args, s);
            }
            ExprKind::Array(xs) => {
                for x in xs {
                    self.expr(x, s, true);
                }
            }
            ExprKind::Repeat(x, _) => self.expr(x, s, true),
            // A view borrows its base; a temporary base lives to the end of
            // the statement.
            ExprKind::Slice { base, lo, hi, .. } => {
                self.expr(base, s, false);
                for b in [lo, hi].into_iter().flatten() {
                    self.expr(b, s, false);
                }
            }
            ExprKind::Format(parts) => {
                for p in parts {
                    p.for_each_expr_mut(&mut |v| self.expr(v, s, false));
                }
            }
            ExprKind::Intrinsic(_, args) => self.args(args, s),
            ExprKind::ForEach { id, index, var, src, body } => {
                match src {
                    IterSrc::Elems(place, _) => {
                        self.proj_indices(place, s);
                        let place = place.clone();
                        self.use_place(&place, span, false, false, s);
                    }
                    IterSrc::Chars(x) | IterSrc::Bytes(x) | IterSrc::CharIndices(x) | IterSrc::Lines(x) => {
                        self.expr(x, s, false)
                    }
                    IterSrc::Split(a, b) => {
                        self.expr(a, s, false);
                        self.expr(b, s, false);
                    }
                }
                let (var, index) = (*var, *index);
                let exit = self.iterate(*id, s, |a, head| {
                    let mut st = head.clone();
                    if let Some(v) = &mut st {
                        v[var] = St::Init;
                        if let Some(i) = index {
                            v[i] = St::Init;
                        }
                    }
                    a.block(body, &mut st, false);
                    (st, head.clone())
                });
                *s = exit;
            }
            ExprKind::Local(_) | ExprKind::Static(_) => unreachable!("handled as places"),
            ExprKind::Take(place) => {
                self.proj_indices(place, s);
                let place = place.clone();
                self.use_place(&place, span, true, true, s);
            }
            ExprKind::Move(place) => {
                let place = place.clone();
                self.use_place(&place, span, true, false, s);
            }
            // A borrow reads the place (it must be initialized).
            ExprKind::AddrOf(place, _) => {
                self.proj_indices(place, s);
                let place = place.clone();
                self.use_place(&place, span, false, false, s);
            }
            ExprKind::Temp(x) => self.expr_kind(x, s, false),
            ExprKind::PtrCast(x) => self.expr(x, s, false),
            ExprKind::SizeOf(..) => {}
            // The base of a field of a temporary is itself a temporary.
            // A field of an element or of what a temporary points to: only
            // the field is used.
            ExprKind::Field(base, _) if matches!(base.kind, ExprKind::Index(..) | ExprKind::Deref(_)) => {
                self.expr_kind(base, s, false);
                self.temp_part_move(consume, ety, span, "a part of a temporary");
            }
            ExprKind::Field(base, _) => self.expr(base, s, true),
            // An element or the inside of a temporary (`make()[i]`): the
            // temporary is consumed, the index read.
            ExprKind::Index(base, idx) => {
                self.expr(base, s, true);
                self.expr(idx, s, false);
                self.temp_part_move(consume, ety, span, "an element of a temporary array");
            }
            ExprKind::Deref(base) => {
                let what = if matches!(base.ty, Ty::Ref(_)) {
                    "a value reached through a borrow"
                } else if matches!(base.ty, Ty::Ptr(_)) {
                    "a value reached through a raw pointer (use `std.ptr.read`)"
                } else {
                    "the contents of a temporary `Box`"
                };
                self.expr(base, s, true);
                self.temp_part_move(consume, ety, span, what);
            }
            ExprKind::Struct(_, fields) => {
                for (_, f) in fields {
                    self.expr(f, s, true);
                }
            }
            ExprKind::Tuple(elems) => {
                for x in elems {
                    self.expr(x, s, true);
                }
            }
            ExprKind::FloatCall(_, xs) | ExprKind::StrCall(_, xs) => {
                for x in xs {
                    self.expr(x, s, false);
                }
            }
            ExprKind::Unary(_, x) | ExprKind::Convert(_, x) => self.expr(x, s, false),
            ExprKind::Binary(BinOp::And | BinOp::Or, l, r) => {
                self.expr(l, s, false);
                let mut rs = s.clone();
                self.expr(r, &mut rs, false);
                *s = join(s, &rs);
            }
            ExprKind::Binary(_, l, r) => {
                self.expr(l, s, false);
                self.expr(r, s, false);
            }
            ExprKind::If(c, t, el) => {
                let (mut ts, mut es) = self.cond_states(c, s);
                self.block(t, &mut ts, true);
                if let Some(el) = el {
                    self.block(el, &mut es, true);
                }
                *s = join(&ts, &es);
            }
            ExprKind::Block(b) => self.block(b, s, true),
            ExprKind::Call(_, args) | ExprKind::GenericCall(_, _, args) => self.args(args, s),
            ExprKind::Print(_, parts) | ExprKind::Panic(parts) => {
                for p in parts {
                    p.for_each_expr_mut(&mut |v| self.expr(v, s, false));
                }
            }
            ExprKind::Variant(_, _, fields) => {
                for (_, f) in fields {
                    self.expr(f, s, true);
                }
            }
            ExprKind::Tag(x, _) | ExprKind::FromTag(_, x) => self.expr(x, s, false),
            ExprKind::Is(x, pat, moves) => {
                let src = self.scrutinee(x, *moves, s);
                self.bind(pat, src.as_ref(), *moves, s);
            }
            ExprKind::Match { scrutinee, arms, moves } => {
                // A moving match (`?`, `unwrap`, `expect`, `unwrap_or`)
                // consumes the whole value, like a method taking `self`.
                let src = if *moves {
                    self.expr(scrutinee, s, true);
                    None
                } else {
                    self.scrutinee(scrutinee, false, s)
                };
                let mut out: State = None;
                for arm in arms {
                    let mut st = s.clone();
                    self.bind(&arm.pat, src.as_ref(), *moves, &mut st);
                    if let Some(g) = &mut arm.guard {
                        self.expr(g, &mut st, false);
                    }
                    // An arm's value is the match's value.
                    let _ = consume;
                    self.expr(&mut arm.body, &mut st, true);
                    out = join(&out, &st);
                }
                *s = out;
            }
            ExprKind::Exit(x) => self.expr(x, s, false),
            ExprKind::Return(v) => {
                if let Some(v) = v {
                    self.expr(v, s, true);
                }
                self.run_defers(0, s);
                *s = None;
            }
            ExprKind::Break(id, v) => {
                let id = *id;
                if let Some(v) = v {
                    self.expr(v, s, true);
                }
                self.run_defers(self.loop_defers[id], s);
                self.loops[id].breaks = join(&self.loops[id].breaks, s);
                *s = None;
            }
            ExprKind::Continue(id) => {
                let id = *id;
                self.run_defers(self.loop_defers[id], s);
                self.loops[id].continues = join(&self.loops[id].continues, s);
                *s = None;
            }
            ExprKind::Loop(id, body) => {
                let exit = self.iterate(*id, s, |a, head| {
                    let mut st = head.clone();
                    a.block(body, &mut st, false);
                    (st, None)
                });
                *s = exit;
            }
            ExprKind::While(id, cond, body) => {
                let exit = self.iterate(*id, s, |a, head| {
                    let (mut st, after_cond) = a.cond_states(cond, head);
                    a.block(body, &mut st, false);
                    (st, after_cond)
                });
                *s = exit;
            }
            ExprKind::For { id, var, start, end, body, .. } => {
                self.expr(start, s, false);
                self.expr(end, s, false);
                let var = *var;
                let exit = self.iterate(*id, s, |a, head| {
                    let mut st = head.clone();
                    if let Some(v) = &mut st {
                        v[var] = St::Init;
                    }
                    a.block(body, &mut st, false);
                    // Zero iterations are possible: the head state exits too.
                    (st, head.clone())
                });
                *s = exit;
            }
        }
        // Code after an expression of type `Never` is unreachable.
        if e.ty == Ty::Never {
            *s = None;
        }
    }

    /// E0530 for moving a non-copy part out of an indexed or boxed
    /// temporary (the rest of it could not be destroyed separately).
    fn temp_part_move(&mut self, consume: bool, ty: Ty, span: Span, what: &str) {
        if consume && !self.p.is_copy(ty) && ty != Ty::Never && self.quiet == 0 {
            self.diags.push(
                Diagnostic::error("E0530", span, format!("cannot move out of {}", what))
                    .with_help("store the temporary in a binding first, or copy the part you need"),
            );
        }
    }

    fn args(&mut self, args: &mut [CallArg], s: &mut State) {
        for a in args {
            match a {
                CallArg::Borrow(v) => self.expr(v, s, false),
                CallArg::Take(v) => self.expr(v, s, true),
                CallArg::Mut(place, loc) => {
                    self.proj_indices(place, s);
                    let (place, span) = (place.clone(), loc.span);
                    self.use_place(&place, span, false, false, s);
                }
                CallArg::MutView(view, _, _) => self.expr(view, s, false),
            }
        }
    }

    /// Evaluates the value matched by a pattern. Returns its place if it is
    /// one (its parts are then bound in place); a temporary is consumed.
    /// A condition's states when it is true and when it is false: the
    /// bindings of an `is` hold on the true path through `&&`, and after
    /// the left side of `||` is false ([expr.is]).
    fn cond_states(&mut self, c: &mut Expr, s: &State) -> (State, State) {
        match &mut c.kind {
            ExprKind::Binary(BinOp::And, l, r) => {
                let (lt, lf) = self.cond_states(l, s);
                let (rt, rf) = self.cond_states(r, &lt);
                (rt, join(&lf, &rf))
            }
            ExprKind::Binary(BinOp::Or, l, r) => {
                let (lt, lf) = self.cond_states(l, s);
                let (rt, rf) = self.cond_states(r, &lf);
                (join(&lt, &rt), rf)
            }
            _ => {
                let mut st = s.clone();
                self.expr(c, &mut st, false);
                (st.clone(), st)
            }
        }
    }

    fn scrutinee(&mut self, x: &mut Expr, moves: bool, s: &mut State) -> Option<Place> {
        if place_of(x).is_some() {
            self.expr_indices(x, s);
            let p = place_of(x).unwrap();
            // Moving binds check the parts they move; reading checks that
            // the value is there.
            if !moves {
                self.use_place(&p, x.loc.span, false, false, s);
            }
            return Some(p);
        }
        self.expr(x, s, true);
        None
    }

    /// Initializes the bindings of `pat`, which matches `src` (a place) or
    /// a temporary.
    #[allow(clippy::excessive_nesting)] // size debt: split this function
    fn bind(&mut self, pat: &Pat, src: Option<&Place>, moves: bool, s: &mut State) {
        let mut binds = Vec::new();
        pat_binds(pat, &mut Vec::new(), &mut binds);
        for (id, path) in binds {
            let ty = self.f.locals[id].ty;
            if let Some(place) = src {
                let mut part = place.clone();
                part.path.extend(path.iter().map(|&i| Proj::Field(i)));
                let span = self.f.locals[id].decl;
                if moves {
                    self.use_place(&part, span, true, false, s);
                } else {
                    self.use_place(&part, span, false, false, s);
                    if !self.p.is_copy(ty) {
                        let of = self.show_place(&part);
                        let whole = self.show_place(place);
                        if self.f.locals[id].kind == LocalKind::Var {
                            let name = self.f.locals[id].name.clone();
                            let d = Diagnostic::error(
                                "E0531",
                                span,
                                format!(
                                    "cannot bind `{}` with `var`: it would move `{}` out of a borrowed place",
                                    name, of
                                ),
                            )
                            .with_help(format!(
                                "match on `take {}` to move the value, or bind without `var` to borrow it",
                                whole
                            ));
                            self.report(Root::Local(id), d);
                        }
                        self.borrowed[id] = Some((of, whole));
                    }
                }
            }
            if let Some(st) = s {
                st[id] = St::Init;
            }
        }
    }

    /// Runs a loop to its fixpoint. `step` analyzes one iteration from the
    /// loop head and returns (state at the end of the body, state on the
    /// normal exit path, if any). Returns the state after the loop.
    fn iterate(
        &mut self,
        id: LoopId,
        entry: &State,
        mut step: impl FnMut(&mut Self, &State) -> (State, State),
    ) -> State {
        let saved = std::mem::take(&mut self.loops[id]);
        self.loop_defers[id] = self.defers.len();
        let mut head = entry.clone();
        self.quiet += 1;
        // States only move down a finite lattice, so this terminates; the
        // bound is a guard against a bug, not a semantic limit.
        for _ in 0..64 {
            self.loops[id] = LoopAcc::default();
            let (end, _) = step(self, &head);
            let back = join(&end, &self.loops[id].continues);
            let next = join(entry, &back);
            if next == head {
                break;
            }
            head = next;
        }
        self.quiet -= 1;
        self.loops[id] = LoopAcc::default();
        let (_, normal_exit) = step(self, &head);
        let exit = join(&normal_exit, &self.loops[id].breaks);
        self.loops[id] = saved;
        exit
    }
}
