//! Definite assignment ([own.init]) and use-after-move ([own.move]) checking
//! on checked IR.
//!
//! A forward dataflow analysis over the structured IR. The state maps each
//! local to `Init`, `Uninit` (never assigned on some path) or `Moved` (moved
//! out by `take` on some path); `None` means "unreachable". Loops are
//! iterated to a fixpoint with diagnostics suppressed, then analyzed once
//! more with diagnostics on.

use crate::diag::{Diagnostic, Diagnostics};
use crate::ir::{
    BinOp, Block, CallArg, Expr, ExprKind, FmtPart, Function, LocalId, LoopId, Program, Stmt, Ty,
};
use crate::source::{SourceFile, Span};

#[derive(Clone, Copy, Debug, PartialEq)]
enum St {
    Init,
    Uninit,
    Moved(Span),
}

fn join_st(a: St, b: St) -> St {
    match (a, b) {
        (St::Init, St::Init) => St::Init,
        (St::Moved(s), _) | (_, St::Moved(s)) => St::Moved(s),
        _ => St::Uninit,
    }
}

type State = Option<Vec<St>>;

fn join(a: &State, b: &State) -> State {
    match (a, b) {
        (None, x) | (x, None) => x.clone(),
        (Some(a), Some(b)) => Some(a.iter().zip(b).map(|(x, y)| join_st(*x, *y)).collect()),
    }
}

pub fn check(p: &Program, src: &SourceFile) -> Diagnostics {
    let mut diags = Diagnostics::default();
    for f in &p.fns {
        let mut a = Analyzer {
            f,
            src,
            diags: &mut diags,
            quiet: 0,
            reported: vec![false; f.locals.len()],
            loops: vec![LoopAcc::default(); f.loops],
        };
        let mut st = vec![St::Uninit; f.locals.len()];
        for &p in &f.params {
            st[p] = St::Init;
        }
        let mut s = Some(st);
        a.block(&f.body, &mut s);
    }
    diags
}

#[derive(Clone, Default)]
struct LoopAcc {
    breaks: State,
    continues: State,
}

struct Analyzer<'a> {
    f: &'a Function,
    src: &'a SourceFile,
    diags: &'a mut Diagnostics,
    /// Nonzero while iterating a loop to its fixpoint.
    quiet: u32,
    reported: Vec<bool>,
    loops: Vec<LoopAcc>,
}

impl Analyzer<'_> {
    fn read(&mut self, id: LocalId, span: Span, s: &State) {
        let Some(st) = s else { return };
        let problem = st[id];
        if problem == St::Init || self.quiet > 0 || self.reported[id] {
            return;
        }
        self.reported[id] = true;
        let local = &self.f.locals[id];
        let d = match problem {
            St::Moved(at) => {
                let (line, _) = self.src.line_col(at.start);
                Diagnostic::error("E0505", span, format!("use of moved value `{}`", local.name)).with_help(
                    format!(
                        "`{}` was moved out by `take` on line {}; assign it a new value first",
                        local.name, line
                    ),
                )
            }
            _ => {
                let (line, _) = self.src.line_col(local.decl.start);
                Diagnostic::error(
                    "E0510",
                    span,
                    format!("`{}` is used before it is definitely assigned", local.name),
                )
                .with_help(format!("`{}` is declared on line {} without a value", local.name, line))
            }
        };
        self.diags.push(d);
    }

    fn set(s: &mut State, id: LocalId, v: St) {
        if let Some(st) = s {
            st[id] = v;
        }
    }

    fn block(&mut self, b: &Block, s: &mut State) {
        for stmt in &b.stmts {
            self.stmt(stmt, s);
        }
        if let Some(t) = &b.tail {
            self.expr(t, s);
        }
    }

    fn stmt(&mut self, stmt: &Stmt, s: &mut State) {
        match stmt {
            Stmt::Let(id, init) => {
                match init {
                    Some(e) => {
                        self.expr(e, s);
                        Self::set(s, *id, St::Init);
                    }
                    // A shadowing declaration in a loop starts uninitialized
                    // on every iteration.
                    None => Self::set(s, *id, St::Uninit),
                }
            }
            Stmt::Assign(id, e) => {
                self.expr(e, s);
                Self::set(s, *id, St::Init);
            }
            Stmt::CompoundAssign(id, _, e, loc) => {
                self.expr(e, s);
                self.read(*id, loc.span, s);
                Self::set(s, *id, St::Init);
            }
            Stmt::Expr(e) => self.expr(e, s),
        }
    }

    fn expr(&mut self, e: &Expr, s: &mut State) {
        match &e.kind {
            ExprKind::Int(_)
            | ExprKind::Float(_)
            | ExprKind::FloatLit(_)
            | ExprKind::Bool(_)
            | ExprKind::Str(_)
            | ExprKind::Unit => {}
            ExprKind::Local(id) => self.read(*id, e.loc.span, s),
            ExprKind::Take(id) => {
                self.read(*id, e.loc.span, s);
                Self::set(s, *id, St::Moved(e.loc.span));
            }
            ExprKind::Unary(_, x) | ExprKind::Convert(_, x) => self.expr(x, s),
            ExprKind::Binary(op @ (BinOp::And | BinOp::Or), l, r) => {
                let _ = op;
                self.expr(l, s);
                let mut rs = s.clone();
                self.expr(r, &mut rs);
                *s = join(s, &rs);
            }
            ExprKind::Binary(_, l, r) => {
                self.expr(l, s);
                self.expr(r, s);
            }
            ExprKind::If(c, t, el) => {
                self.expr(c, s);
                let mut ts = s.clone();
                self.block(t, &mut ts);
                if let Some(el) = el {
                    self.block(el, s);
                }
                *s = join(&ts, s);
            }
            ExprKind::Block(b) => self.block(b, s),
            ExprKind::Call(_, args) => {
                for a in args {
                    match a {
                        CallArg::Value(v) => self.expr(v, s),
                        CallArg::Mut(id, loc) => self.read(*id, loc.span, s),
                    }
                }
            }
            ExprKind::Print(_, parts) => {
                for p in parts {
                    if let FmtPart::Value(v) = p {
                        self.expr(v, s);
                    }
                }
            }
            ExprKind::Exit(x) => self.expr(x, s),
            ExprKind::Return(v) => {
                if let Some(v) = v {
                    self.expr(v, s);
                }
                *s = None;
            }
            ExprKind::Break(id, v) => {
                if let Some(v) = v {
                    self.expr(v, s);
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
                    a.block(body, &mut st);
                    (st, None)
                });
                *s = exit;
            }
            ExprKind::While(id, cond, body) => {
                let exit = self.iterate(*id, s, |a, head| {
                    let mut st = head.clone();
                    a.expr(cond, &mut st);
                    let after_cond = st.clone();
                    a.block(body, &mut st);
                    (st, after_cond)
                });
                *s = exit;
            }
            ExprKind::For { id, var, start, end, body, .. } => {
                self.expr(start, s);
                self.expr(end, s);
                let var = *var;
                let exit = self.iterate(*id, s, |a, head| {
                    let mut st = head.clone();
                    Self::set(&mut st, var, St::Init);
                    a.block(body, &mut st);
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
