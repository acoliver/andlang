//! Definite initialization ([own.init]) and move checking ([own.move]) on
//! checked IR.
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
//! expression statements). Consuming a non-copy place moves it.
//!
//! Patterns ([pat.bind]): matching a temporary gives its parts to the
//! bindings. Matching a place with `match` or `is` only borrows it, so a
//! binding of a non-copy part borrows that part (it cannot be moved out of,
//! E0530, or bound with `var`, E0531). A binding statement
//! (`const (a, b) = pair`) moves the parts it binds out of the place; the
//! built-in unwrapping forms consume the whole value.

use crate::diag::{Diagnostic, Diagnostics};
use crate::ir::{
    decode_variant_field, place_of, variant_field, BinOp, Block, CallArg, Expr, ExprKind, FmtPart, Function,
    LocalId, LocalKind, LoopId, ParamMode, Pat, Place, Program, Root, Stmt, Ty,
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

pub fn check(p: &Program, src: &SourceFile) -> Diagnostics {
    let mut diags = Diagnostics::default();
    for f in &p.fns {
        let mut a = Analyzer {
            p,
            f,
            src,
            diags: &mut diags,
            quiet: 0,
            reported: vec![false; f.locals.len()],
            reported_static: vec![false; p.statics.len()],
            loops: vec![LoopAcc::default(); f.loops],
            borrowed: vec![None; f.locals.len()],
        };
        let mut st = vec![St::Uninit; f.locals.len()];
        for &p in &f.params {
            st[p] = St::Init;
        }
        let mut s = Some(st);
        a.block(&f.body, &mut s, true);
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
}

/// The bindings of a pattern with their paths relative to the matched
/// value.
fn pat_binds(p: &Pat, path: &mut Vec<u32>, out: &mut Vec<(LocalId, Path)>) {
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
    /// `x`, `x.name`, `self.pos.0` for diagnostics.
    fn show(&self, root: Root, path: &[u32]) -> String {
        let (mut s, mut t) = match root {
            Root::Local(id) => (self.f.locals[id].name.clone(), self.f.locals[id].ty),
            Root::Static(i) => (self.p.statics[i].name.clone(), self.p.statics[i].ty),
        };
        for &i in path {
            match t {
                Ty::Struct(sid) => {
                    s = format!("{}.{}", s, self.p.structs[sid as usize].fields[i as usize].name)
                }
                Ty::Enum(e) => {
                    let (v, f) = decode_variant_field(i);
                    let var = &self.p.enums[e as usize].variants[v as usize];
                    s = format!("{}.{}", s, var.fields[f as usize].name);
                }
                _ => s = format!("{}.{}", s, i),
            }
            t = self.p.field_ty(t, i);
        }
        s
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

    /// A use of `place`: consumed (moved if not copy) or only read.
    /// `explicit` is `take place`, which moves even copy values.
    fn use_place(&mut self, place: &Place, span: Span, consume: bool, explicit: bool, s: &mut State) {
        let Some(st) = s else { return };
        let ty = self.p.place_ty(self.f, place);
        let moves = explicit || (consume && !self.p.is_copy(ty));
        let id = match place.root {
            Root::Local(id) => id,
            Root::Static(i) => {
                if moves {
                    let name = self.show(place.root, &place.path);
                    let d = Diagnostic::error(
                        "E0530",
                        span,
                        format!("cannot move out of `{}`, which is a static", name),
                    )
                    .with_help("statics are shared by the whole program; copy the copy fields you need");
                    self.report(Root::Static(i), d);
                }
                return;
            }
        };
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
                return;
            }
            St::Moved(m) => {
                let path = &place.path;
                if let Some((p, at)) = m.iter().find(|(p, _)| is_prefix(p, path)) {
                    let (what, at) = (self.show(place.root, p), *at);
                    let msg = format!("use of moved value `{}`", self.show(place.root, path));
                    let help = format!(
                        "`{}` was moved on line {}; assign it a new value first, or copy the value before moving it",
                        what,
                        self.line_of(at)
                    );
                    self.report(place.root, Diagnostic::error("E0505", span, msg).with_help(help));
                    return;
                }
                if let Some((p, at)) = m.iter().find(|(p, _)| is_prefix(path, p)) {
                    let (part, at) = (self.show(place.root, p), *at);
                    let msg = format!("use of partially moved value `{}`", self.show(place.root, path));
                    let help = format!("`{}` was moved on line {}", part, self.line_of(at));
                    self.report(place.root, Diagnostic::error("E0506", span, msg).with_help(help));
                    return;
                }
            }
        }
        if !moves {
            return;
        }
        let kind = self.f.locals[id].kind;
        if let Some((part, whole)) = self.borrowed[id].clone() {
            let name = self.show(place.root, &place.path);
            let d = Diagnostic::error(
                "E0530",
                span,
                format!("cannot move out of `{}`, which borrows `{}`", name, part),
            )
            .with_help(format!("match on `take {}` to move the value into the pattern's bindings", whole));
            self.report(place.root, d);
            return;
        }
        if !explicit {
            if let LocalKind::Param(mode @ (ParamMode::Borrow | ParamMode::Mut)) = kind {
                let name = self.show(place.root, &place.path);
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
                return;
            }
        }
        let moved = match &st[id] {
            St::Moved(m) => m.clone(),
            _ => Vec::new(),
        };
        let mut moved: Vec<(Path, Span)> =
            moved.into_iter().filter(|(p, _)| !is_prefix(&place.path, p)).collect();
        moved.push((place.path.clone(), span));
        st[id] = St::Moved(normalize(moved));
    }

    /// An assignment to `place` (after its value has been evaluated).
    fn assign(&mut self, place: &Place, span: Span, s: &mut State) {
        let Some(st) = s else { return };
        let Root::Local(id) = place.root else { return };
        if place.path.is_empty() {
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
                if let Some((p, at)) =
                    m.iter().find(|(p, _)| p.len() < place.path.len() && is_prefix(p, &place.path))
                {
                    let (what, at) = (self.show(place.root, p), *at);
                    let d = Diagnostic::error(
                        "E0505",
                        span,
                        format!(
                            "cannot assign to `{}`: `{}` was moved",
                            self.show(place.root, &place.path),
                            what
                        ),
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
                    m.iter().filter(|(p, _)| !is_prefix(&place.path, p)).cloned().collect();
                st[id] = if rest.is_empty() { St::Init } else { St::Moved(rest) };
            }
        }
    }

    fn block(&mut self, b: &Block, s: &mut State, consume_tail: bool) {
        for stmt in &b.stmts {
            self.stmt(stmt, s);
        }
        if let Some(t) = &b.tail {
            self.expr(t, s, consume_tail);
        }
    }

    fn stmt(&mut self, stmt: &Stmt, s: &mut State) {
        match stmt {
            Stmt::Let(id, init) => match init {
                Some(e) => {
                    self.expr(e, s, true);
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
                self.assign(place, e.loc.span, s);
            }
            Stmt::CompoundAssign(place, _, e, loc) => {
                self.expr(e, s, false);
                self.use_place(place, loc.span, false, false, s);
                self.assign(place, loc.span, s);
            }
            Stmt::Expr(e) => self.expr(e, s, false),
        }
    }

    fn expr(&mut self, e: &Expr, s: &mut State, consume: bool) {
        if let Some(place) = place_of(e) {
            self.use_place(&place, e.loc.span, consume, false, s);
            return;
        }
        match &e.kind {
            ExprKind::Int(_)
            | ExprKind::Float(_)
            | ExprKind::FloatLit(_)
            | ExprKind::Bool(_)
            | ExprKind::Str(_)
            | ExprKind::Unit => {}
            ExprKind::Local(_) | ExprKind::Static(_) => unreachable!("handled as places"),
            ExprKind::Take(place) => self.use_place(place, e.loc.span, true, true, s),
            // The base of a field of a temporary is itself a temporary.
            ExprKind::Field(base, _) => self.expr(base, s, true),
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
                self.expr(c, s, false);
                let mut ts = s.clone();
                self.block(t, &mut ts, true);
                if let Some(el) = el {
                    self.block(el, s, true);
                }
                *s = join(&ts, s);
            }
            ExprKind::Block(b) => self.block(b, s, true),
            ExprKind::Call(_, args) => {
                for a in args {
                    match a {
                        CallArg::Borrow(v) => self.expr(v, s, false),
                        CallArg::Take(v) => self.expr(v, s, true),
                        CallArg::Mut(place, loc) => self.use_place(place, loc.span, false, false, s),
                    }
                }
            }
            ExprKind::Print(_, parts) | ExprKind::Panic(parts) => {
                for p in parts {
                    if let FmtPart::Value(v) | FmtPart::Debug(v) = p {
                        self.expr(v, s, false);
                    }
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
                    if let Some(g) = &arm.guard {
                        self.expr(g, &mut st, false);
                    }
                    self.expr(&arm.body, &mut st, consume);
                    out = join(&out, &st);
                }
                *s = out;
            }
            ExprKind::Exit(x) => self.expr(x, s, false),
            ExprKind::Return(v) => {
                if let Some(v) = v {
                    self.expr(v, s, true);
                }
                *s = None;
            }
            ExprKind::Break(id, v) => {
                if let Some(v) = v {
                    self.expr(v, s, true);
                }
                self.loops[*id].breaks = join(&self.loops[*id].breaks, s);
                *s = None;
            }
            ExprKind::Continue(id) => {
                self.loops[*id].continues = join(&self.loops[*id].continues, s);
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
                    let mut st = head.clone();
                    a.expr(cond, &mut st, false);
                    let after_cond = st.clone();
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

    /// Evaluates the value matched by a pattern. Returns its place if it is
    /// one (its parts are then bound in place); a temporary is consumed.
    fn scrutinee(&mut self, x: &Expr, moves: bool, s: &mut State) -> Option<Place> {
        match place_of(x) {
            Some(p) => {
                // Moving binds check the parts they move; reading checks
                // that the value is there.
                if !moves {
                    self.use_place(&p, x.loc.span, false, false, s);
                }
                Some(p)
            }
            None => {
                self.expr(x, s, true);
                None
            }
        }
    }

    /// Initializes the bindings of `pat`, which matches `src` (a place) or
    /// a temporary.
    fn bind(&mut self, pat: &Pat, src: Option<&Place>, moves: bool, s: &mut State) {
        let mut binds = Vec::new();
        pat_binds(pat, &mut Vec::new(), &mut binds);
        for (id, path) in binds {
            let ty = self.f.locals[id].ty;
            if let Some(place) = src {
                let mut part = place.clone();
                part.path.extend_from_slice(&path);
                let span = self.f.locals[id].decl;
                if moves {
                    self.use_place(&part, span, true, false, s);
                } else {
                    self.use_place(&part, span, false, false, s);
                    if !self.p.is_copy(ty) {
                        let of = self.show(part.root, &part.path);
                        let whole = self.show(place.root, &place.path);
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
