//! When the temporaries a name may view are destroyed ([own.drop]).
//!
//! A statement destroys its temporaries when it ends, and so do the
//! condition of an `if` or `while`, a match guard and the right operand of
//! `&&` or `||`. A name bound by `is` in one of them stays in scope after
//! that, but may no longer be read if it views such a temporary (E0614).
//! A match arm's value and a block's final expression destroy theirs too,
//! so the value may not view one when it leaves (escape.rs).
//!
//! The temporaries of a `for` loop's iterated expression live until the loop
//! ends, so a name declared in the loop may view them.

use super::*;

/// A scope that is never open: real ones are numbered from 1.
const ENDED: u32 = 0;

/// The scopes that destroy temporaries, numbered in the order a pass
/// enters them.
pub(super) struct Temporaries {
    /// How many scopes this pass has entered.
    pub(super) entered: u32,
    /// The scopes the pass is in, innermost last.
    within: Vec<u32>,
    /// Those of `within` that a `for` loop's iterated expression has, with
    /// the block nesting of the loop.
    loops: Vec<(u32, u32)>,
    /// The matched value a pattern bound each name from.
    pub(super) matched_at: Vec<Option<Span>>,
}

impl Temporaries {
    pub(super) fn new(locals: usize) -> Self {
        Temporaries { entered: 0, within: Vec::new(), loops: Vec::new(), matched_at: vec![None; locals] }
    }
}

impl Analyzer<'_> {
    /// The scope that destroys a temporary made here.
    pub(super) fn temp_scope(&self) -> u32 {
        self.temps.within.last().copied().unwrap_or(ENDED)
    }

    /// Runs `walk` on code that destroys its own temporaries. Every pass
    /// visits the scopes in the same order, so each keeps its number.
    pub(super) fn with_temps(&mut self, walk: impl FnOnce(&mut Self)) {
        self.temps.entered += 1;
        self.temps.within.push(self.temps.entered);
        walk(self);
        self.temps.within.pop();
    }

    pub(super) fn block(&mut self, b: &Block, depth: u32) {
        if self.f.holds_loop_source(b) {
            self.with_loop_temps(depth - 1, |a| a.block_borrows(b, depth));
        } else {
            self.block_borrows(b, depth);
        }
    }

    /// Runs `walk` on a `for` loop at block nesting `depth`, which destroys
    /// the temporaries of its iterated expression when it ends.
    pub(super) fn with_loop_temps(&mut self, depth: u32, walk: impl FnOnce(&mut Self)) {
        self.with_temps(|a| {
            a.temps.loops.push((a.temp_scope(), depth));
            walk(a);
            a.temps.loops.pop();
        });
    }

    /// Reports a borrow with origins `o`, stored in `target`, of a temporary
    /// that is destroyed before `target`.
    pub(super) fn outlives_temp(&mut self, o: &Origins, target: LocalId, span: Span) -> bool {
        for x in o {
            let Origin::Temp(scope) = x else { continue };
            let in_loop = self.temps.loops.iter().find(|(s, _)| s == scope);
            let (end, before) = match in_loop {
                Some((_, depth)) if self.depth[target] > *depth => continue,
                Some(_) => ("when the loop ends", "before the loop"),
                None => ("at the end of the statement", "first"),
            };
            self.error(
                "E0614",
                span,
                format!("this borrows a temporary value, which is destroyed {end}"),
                &format!("store the value in a binding {before}, and borrow from that binding"),
            );
            return true;
        }
        false
    }

    /// The origins of `e` after the scope that evaluated it has ended, and
    /// destroyed the temporaries `e` made.
    pub(super) fn value_after_scope(&mut self, e: &Expr) -> Origins {
        self.temps.within.push(ENDED);
        let origins = self.value(e);
        self.temps.within.pop();
        origins
    }

    /// Whether `origin` is a temporary that has been destroyed.
    pub(super) fn temp_ended(&self, origin: &Origin) -> bool {
        matches!(origin, Origin::Temp(scope) if !self.temps.within.contains(scope))
    }

    pub(super) fn condition(&mut self, cond: &Expr, depth: u32) {
        self.with_temps(|a| a.expr(cond, depth));
    }

    /// The names `e` itself reads, apart from its operands.
    pub(super) fn check_temp_reads(&mut self, e: &Expr) {
        match &e.kind {
            ExprKind::Local(id) => self.check_temp_read(*id),
            ExprKind::Move(p) | ExprKind::Take(p) | ExprKind::AddrOf(p, _) => self.check_temp_place(p),
            ExprKind::ForEach { src: IterSrc::Elems(p, ..), .. } => self.check_temp_place(p),
            ExprKind::Call(_, args)
            | ExprKind::CallValue(_, args)
            | ExprKind::GenericCall(_, _, args)
            | ExprKind::Intrinsic(_, args) => {
                for a in args {
                    if let CallArg::Mut(p, _) | CallArg::MutView(_, p, _) = a {
                        self.check_temp_place(p);
                    }
                }
            }
            _ => {}
        }
    }

    pub(super) fn check_temp_place(&mut self, p: &Place) {
        if let Root::Local(id) = p.root {
            self.check_temp_read(id);
        }
    }

    fn check_temp_read(&mut self, id: LocalId) {
        let Some(span) = self.temps.matched_at[id] else { return };
        if self.report && self.origins[id].iter().any(|o| self.temp_ended(o)) {
            let name = &self.f.locals[id].name;
            self.error(
                "E0614",
                span,
                format!("this borrows a temporary value, which is destroyed before `{name}` is used"),
                "store the value in a binding first, and borrow from that binding",
            );
        }
    }
}
