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
use crate::source::{SourceMap, Span};

mod walk;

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

pub fn check(p: &mut Program, src: &SourceMap) -> Diagnostics {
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
                guard: None,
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
    src: &'a SourceMap,
    diags: &'a mut Diagnostics,
    /// Nonzero while iterating a loop to its fixpoint.
    quiet: u32,
    reported: Vec<bool>,
    reported_static: Vec<bool>,
    loops: Vec<LoopAcc>,
    /// For pattern bindings that borrow a part of a place: the names of
    /// that part and of the matched place (for messages).
    /// For a binding that borrows part of a matched place: that part, and
    /// how to move the whole place instead.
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
    /// The innermost `match` guard being analyzed. It moves only what it
    /// declares ([own.move]).
    guard: Option<Span>,
}

/// The bindings of a pattern with their paths relative to the matched
/// value. Bindings beneath a `Deref` are reached through a borrow: their
/// path ends at the borrow, and they never own what they bind.
pub fn pat_binds(p: &Pat, path: &mut Vec<u32>, out: &mut Vec<(LocalId, Path)>) {
    let mut all = Vec::new();
    pat_binds_ref(p, path, false, &mut all);
    out.extend(all.into_iter().filter(|b| !b.2).map(|(id, path, _)| (id, path)));
}

/// All bindings of a pattern: (binding, path, reached through a borrow).
pub fn pat_binds_ref(p: &Pat, path: &mut Vec<u32>, through: bool, out: &mut Vec<(LocalId, Path, bool)>) {
    // Past a borrow the path stays at the borrow.
    let sub = |sp: &Pat, step: u32, path: &mut Vec<u32>, out: &mut Vec<(LocalId, Path, bool)>| {
        if through {
            pat_binds_ref(sp, path, through, out);
        } else {
            path.push(step);
            pat_binds_ref(sp, path, through, out);
            path.pop();
        }
    };
    match p {
        Pat::Bind(id, s) => {
            out.push((*id, path.clone(), through));
            if let Some(s) = s {
                pat_binds_ref(s, path, through, out);
            }
        }
        Pat::Tuple(ps) => ps.iter().enumerate().for_each(|(i, sp)| sub(sp, i as u32, path, out)),
        Pat::Struct(_, fs) => fs.iter().for_each(|(i, sp)| sub(sp, *i, path, out)),
        Pat::Variant(_, v, fs) => fs.iter().for_each(|(i, sp)| sub(sp, variant_field(*v, *i), path, out)),
        Pat::Or(ps) => ps.iter().for_each(|sp| pat_binds_ref(sp, path, through, out)),
        Pat::Deref(sp) => pat_binds_ref(sp, path, true, out),
        Pat::Wild | Pat::Int(_) | Pat::Range(..) | Pat::Bool(_) | Pat::Str(_) => {}
    }
}

impl Analyzer<'_> {
    /// `x`, `x.name`, `self.pos.0`, `xs[_].v` for diagnostics.
    pub(super) fn show_place(&self, place: &Place) -> String {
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

    pub(super) fn show_field(&self, base: &str, t: Ty, i: u32) -> String {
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
    pub(super) fn show(&self, root: Root, path: &[u32]) -> String {
        self.show_place(&Place { root, path: path.iter().map(|&i| Proj::Field(i)).collect() })
    }

    pub(super) fn line_of(&self, span: Span) -> u32 {
        self.src.get(span.source).line_col(span.start).0
    }

    /// Only the move witness selected by flow analysis may explain a later use.
    fn receiver_move(&self, id: LocalId, path: &[u32], at: Span) -> Option<&str> {
        self.f
            .receiver_moves
            .iter()
            .find(|m| m.local == id && m.path == path && m.span == at)
            .map(|m| m.method.as_str())
    }

    fn moved_error(
        &self,
        id: LocalId,
        path: &[u32],
        at: Span,
        what: &str,
        d: Diagnostic,
        assign: bool,
    ) -> Diagnostic {
        let line = self.line_of(at);
        if let Some(method) = self.receiver_move(id, path, at) {
            let why = format!("`{what}` was moved by `{method}` (which takes `self`) on line {line}");
            let help = if assign { format!("{why}; assign the whole value first") } else { why };
            return d.with_help(help).with_related(at, format!("receiver consumed by `{method}` here"));
        }
        if assign {
            return d.with_help(format!("`{what}` was moved on line {line}; assign the whole value first"));
        }
        d.with_help(format!("`{what}` was moved on line {line}; move `{what}.clone()` there instead, or assign `{what}` a new value first"))
            .with_related(at, "moved here")
    }

    /// Reports `d` once per root (later errors on the same variable are
    /// usually consequences of the first).
    pub(super) fn report(&mut self, root: Root, d: Diagnostic) {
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
    pub(super) fn proj_indices(&mut self, place: &mut Place, s: &mut State) {
        for pr in &mut place.path {
            if let Proj::Index(idx, _) = pr {
                self.expr(idx, s, false);
            }
        }
    }

    /// Analyzes the index expressions inside a place expression.
    pub(super) fn expr_indices(&mut self, e: &mut Expr, s: &mut State) {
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
    /// A use of `place`: consumed (moved if not copy) or only read.
    /// `explicit` is `take place`, which moves even copy values. Returns
    /// whether the use moved the value.
    pub(super) fn use_place(
        &mut self,
        place: &Place,
        span: Span,
        consume: bool,
        explicit: bool,
        s: &mut State,
    ) -> bool {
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
        if !self.readable(place, id, &path, &st[id], span) || !moves {
            return false;
        }
        if let Some(d) = self.move_error(place, id, &path, span, explicit) {
            self.report(place.root, d);
            return false;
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

    /// Whether `place` (`path` into local `id`, in state `state`) can be
    /// read: E0510 if unassigned, E0505/E0506 if it or a part was moved.
    fn readable(&mut self, place: &Place, id: LocalId, path: &[u32], state: &St, span: Span) -> bool {
        match state {
            St::Init => {}
            St::Uninit => {
                let local = &self.f.locals[id];
                let msg = format!("`{}` is used before it is definitely assigned", local.name);
                let help = format!(
                    "`{}` is declared on line {} without a value",
                    local.name,
                    self.line_of(local.decl)
                );
                let decl = local.decl;
                let d =
                    Diagnostic::error("E0510", span, msg).with_help(help).with_related(decl, "declared here");
                self.report(place.root, d);
                return false;
            }
            St::Moved(m) => {
                if let Some((p, at)) = m.iter().find(|(p, _)| is_prefix(p, path)) {
                    let (what, at) = (self.show(place.root, p), *at);
                    let msg = format!("use of moved value `{}`", self.show_place(place));
                    let d = self.moved_error(id, p, at, &what, Diagnostic::error("E0505", span, msg), false);
                    self.report(place.root, d);
                    return false;
                }
                if let Some((p, at)) = m.iter().find(|(p, _)| is_prefix(path, p)) {
                    let (part, at) = (self.show(place.root, p), *at);
                    let msg = format!("use of partially moved value `{}`", self.show_place(place));
                    let help = format!("`{}` was moved on line {}", part, self.line_of(at));
                    let d =
                        Diagnostic::error("E0506", span, msg).with_help(help).with_related(at, "moved here");
                    self.report(place.root, d);
                    return false;
                }
            }
        }
        true
    }

    /// Why `place` cannot be moved from, if it cannot ([own.move]).
    fn move_error(
        &self,
        place: &Place,
        id: LocalId,
        path: &[u32],
        span: Span,
        explicit: bool,
    ) -> Option<Diagnostic> {
        if self.captured.iter().any(|c| c.contains(&id)) {
            let name = self.show_place(place);
            let d = Diagnostic::error(
                "E0530",
                span,
                format!("cannot move `{}` out of the closure's environment", name),
            )
            .with_help("a closure borrows what it captures ([expr.closure]); give the closure a `take` parameter instead");
            return Some(d);
        }
        if let Some((f, at)) = self.frozen[id].clone() {
            let name = self.show_place(place);
            let d = Diagnostic::error(
                "E0603",
                span,
                format!("cannot move `{}` while the closure `{}` borrows it", name, f),
            )
            .with_help(format!("the closure is bound on line {} and may still be called", self.line_of(at)));
            return Some(d);
        }
        if !place.is_fields_only() {
            return Some(self.move_through_projection(place, span));
        }
        let kind = self.f.locals[id].kind;
        let temporary = self.f.locals[id].ref_temporary;
        if temporary || matches!(kind, LocalKind::Ref(_)) {
            let name = self.show_place(place);
            let local = self.f.locals[id].name.clone();
            let d = Diagnostic::error(
                "E0530",
                span,
                format!("cannot move out of `{}`: `{}` is a `ref` binding", name, local),
            )
            .with_help(if temporary {
                "bind the value with `const` or `var` to own it, or copy the value"
            } else {
                "a `ref` binding borrows its place; move out of the place itself, or copy the value"
            });
            return Some(d);
        }
        if let Some((part, take)) = self.borrowed[id].clone() {
            let name = self.show_place(place);
            let d = Diagnostic::error(
                "E0530",
                span,
                format!("cannot move out of `{}`, which borrows `{}`", name, part),
            )
            .with_help(format!("{take} to move the value into the pattern's bindings"));
            return Some(d);
        }
        if let (false, LocalKind::Param(mode @ (ParamMode::Borrow | ParamMode::Mut))) = (explicit, kind) {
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
            return Some(Diagnostic::error("E0530", span, msg).with_help(help));
        }
        self.guard_move_error(place, id, span).or_else(|| self.partial_move_error(place, id, path, span))
    }

    /// A `match` guard moves only what it declares ([own.move]).
    fn guard_move_error(&self, place: &Place, id: LocalId, span: Span) -> Option<Diagnostic> {
        let decl = self.f.locals[id].decl;
        if !self.guard.is_some_and(|g| decl.start < g.start || decl.end > g.end) {
            return None;
        }
        let msg = format!("cannot move `{}` in a `match` guard", self.show_place(place));
        let d = Diagnostic::error("E0530", span, msg)
            .with_help("a guard moves only what it declares: borrow the value for the test, `.clone()` it, or move it in the arm's body");
        Some(d)
    }

    /// Moving a part out of a value whose type has a destructor would
    /// leave `drop` a partial value ([own.move]).
    fn partial_move_error(&self, place: &Place, id: LocalId, path: &[u32], span: Span) -> Option<Diagnostic> {
        let mut t = self.f.locals[id].ty;
        for &i in path {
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
                return Some(d);
            }
            t = self.p.field_ty(t, i);
        }
        None
    }

    /// E0530 for moving out through a pointer, a borrow, a box or an index.
    fn move_through_projection(&self, place: &Place, span: Span) -> Diagnostic {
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
                "move it out with `std.ptr.read(p)`, which leaves the memory to be overwritten".to_string(),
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
        Diagnostic::error("E0530", span, msg).with_help(help)
    }

    /// An assignment to `place` (after its value has been evaluated).
    pub(super) fn assign(&mut self, place: &Place, span: Span, s: &mut State) {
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
                    );
                    let d = self.moved_error(id, p, at, &what, d, true);
                    self.report(place.root, d);
                    return;
                }
                let rest: Vec<(Path, Span)> =
                    m.iter().filter(|(p, _)| !is_prefix(&path, p)).cloned().collect();
                st[id] = if rest.is_empty() { St::Init } else { St::Moved(rest) };
            }
        }
    }
}
