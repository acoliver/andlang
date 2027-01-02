//! Liveness inside closure bodies.

use super::*;

impl Analyzer<'_> {
    /// Creating a closure only reads its captures, so the scan of the code
    /// around it skips the body. Each body is scanned here on its own.
    pub(super) fn scan_closure_bodies(&mut self, body: &Block) {
        body.for_each_expr(&mut |e| self.scan_closures_in(e));
    }

    fn scan_closures_in(&mut self, e: &Expr) {
        if self.reported {
            return;
        }
        if let ExprKind::Closure { body, locals, .. } = &e.kind {
            self.scan_closure_body(body, *locals);
        }
        e.for_each_child(&mut |child| self.scan_closures_in(child));
    }

    /// A closure can be called again after it returns, so the captured
    /// borrows that are live at its start are also live at its end.
    fn scan_closure_body(&mut self, body: &Expr, (first, end): (usize, usize)) {
        let report = std::mem::replace(&mut self.report, false);
        loop {
            let mut live = self.closure_exit.clone();
            self.scan_live_result(body, &mut live);
            live.retain(|usage| matches!(usage, LiveUse::Local(view) if !(first..end).contains(&view.id)));
            if live == self.closure_exit {
                break;
            }
            self.closure_exit = live;
        }
        self.report = report;
        let mut live = self.closure_exit.clone();
        self.scan_live_result(body, &mut live);
        self.closure_exit.clear();
    }
}
