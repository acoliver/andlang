//! Frames for breaks, early returns and defers, and drop glue for locals and temporaries.

use super::*;

impl<'a> FnEmitter<'a> {
    // ------------------------------------------------------------ frames

    pub(super) fn push_scope(&mut self) -> usize {
        let d = self.frames.len();
        self.frames.push(Frame::Scope { locals: Vec::new(), defers: Vec::new() });
        d
    }

    pub(super) fn push_temps(&mut self) -> usize {
        let d = self.frames.len();
        self.frames.push(Frame::Temps(Vec::new()));
        d
    }

    /// Adds an owned local to the innermost scope.
    pub(super) fn scope_add(&mut self, id: LocalId) {
        if !self.owned(id) {
            return;
        }
        for f in self.frames.iter_mut().rev() {
            if let Frame::Scope { locals, .. } = f {
                locals.push(id);
                return;
            }
        }
        unreachable!("no scope frame");
    }

    pub(super) fn register_temp(&mut self, t: TempDrop) {
        if !self.needs_drop(t.ty) {
            return;
        }
        for f in self.frames.iter_mut().rev() {
            if let Frame::Temps(ts) = f {
                ts.push(t);
                return;
            }
        }
        unreachable!("no temporaries frame");
    }

    /// Where the operands held from now on start, for `release`.
    pub(super) fn operands(&self) -> usize {
        self.frames
            .iter()
            .rev()
            .find_map(|f| if let Frame::Temps(ts) = f { Some(ts.len()) } else { None })
            .unwrap_or(0)
    }

    /// Holds an evaluated operand of type `ty` that a call, aggregate or
    /// assignment is to own, so that a jump out of a later operand
    /// destroys it ([own.drop]).
    pub(super) fn hold(&mut self, val: &str, ty: Ty) {
        self.register_temp(TempDrop { val: val.to_string(), ty, except: Except::Operand });
    }

    /// The operands held since `start` have their owner. Temporaries made
    /// among them stay until the statement ends.
    pub(super) fn release(&mut self, start: usize) {
        for f in self.frames.iter_mut().rev() {
            if let Frame::Temps(ts) = f {
                let rest = ts.split_off(start);
                ts.extend(rest.into_iter().filter(|t| !matches!(t.except, Except::Operand)));
                return;
            }
        }
    }

    /// The cleanup of the frames from `from` up, innermost first.
    pub(super) fn steps(&self, from: usize) -> Vec<Step> {
        let mut out = Vec::new();
        for f in self.frames[from..].iter().rev() {
            match f {
                Frame::Scope { locals, defers } => {
                    out.extend(defers.iter().rev().map(|d| Step::Defer(d.clone())));
                    out.extend(locals.iter().rev().map(|&l| Step::Local(l)));
                }
                Frame::Temps(ts) => out.extend(ts.iter().rev().cloned().map(Step::Temp)),
                Frame::Loop(_) => {}
            }
        }
        out
    }

    pub(super) fn run_steps(&mut self, steps: Vec<Step>) {
        for s in steps {
            match s {
                Step::Defer(b) => {
                    self.line("{");
                    self.indent += 1;
                    self.block(&b);
                    self.indent -= 1;
                    self.line("}");
                }
                Step::Local(id) => self.drop_local(id),
                Step::Temp(t) => self.drop_temp(&t),
            }
        }
    }

    /// Leaves the frames from `depth` up normally.
    pub(super) fn close(&mut self, depth: usize) {
        let steps = self.steps(depth);
        // A `defer` body may register its own frames; it sees the frames
        // being closed (they are still live while it runs).
        self.run_steps(steps);
        self.frames.truncate(depth);
    }

    /// The cleanup for a jump out of the frames above loop `id` (all
    /// frames for `return`).
    pub(super) fn unwind(&mut self, target: Option<usize>) {
        let from = match target {
            None => 0,
            Some(id) => {
                self.frames.iter().rposition(|f| matches!(f, Frame::Loop(l) if *l == id)).expect("loop frame")
                    + 1
            }
        };
        let steps = self.steps(from);
        self.run_steps(steps);
    }

    // ------------------------------------------------------------- drops

    pub(super) fn drop_value(&mut self, lv: &str, ty: Ty) {
        if !self.needs_drop(ty) {
            return;
        }
        let g = self.glue.borrow_mut().name(self.prog, ty);
        self.line(&format!("{}(&{});", g, lv));
    }

    /// Destroys the value at `lv` (the part at `path` of a value), except
    /// the parts listed in `rules` with no flag, and the parts listed with
    /// a flag only if the flag is set.
    pub(super) fn drop_at(&mut self, lv: &str, ty: Ty, path: &mut Path, rules: &[(Path, Option<String>)]) {
        if !self.needs_drop(ty) {
            return;
        }
        if let Some((_, f)) = rules.iter().find(|(p, _)| p == path) {
            match f {
                None => return,
                Some(flag) => {
                    let flag = flag.clone();
                    self.line(&format!("if ({}) {{", flag));
                    self.indent += 1;
                    let rest: Vec<(Path, Option<String>)> =
                        rules.iter().filter(|(p, _)| p != path).cloned().collect();
                    self.drop_parts(lv, ty, path, &rest);
                    self.indent -= 1;
                    self.line("}");
                    return;
                }
            }
        }
        self.drop_parts(lv, ty, path, rules);
    }

    pub(super) fn drop_parts(&mut self, lv: &str, ty: Ty, path: &mut Path, rules: &[(Path, Option<String>)]) {
        let deeper = rules.iter().any(|(p, _)| p.len() > path.len() && p[..path.len()] == path[..]);
        if !deeper {
            self.drop_value(lv, ty);
            return;
        }
        match ty {
            Ty::Struct(_) | Ty::Tuple(_) => {
                let n = match ty {
                    Ty::Struct(s) => self.prog.structs[s as usize].fields.len(),
                    Ty::Tuple(t) => self.prog.tuples[t as usize].len(),
                    _ => unreachable!(),
                };
                for i in 0..n as u32 {
                    let ft = self.prog.field_ty(ty, i);
                    let flv = format!("{}.{}", lv, field_c_name(self.prog, ty, i));
                    path.push(i);
                    self.drop_at(&flv, ft, path, rules);
                    path.pop();
                }
            }
            Ty::Enum(e) => {
                // Moved payload fields belong to one variant (the one the
                // pattern matched).
                let mut variants: Vec<u32> = rules
                    .iter()
                    .filter(|(p, _)| p.len() > path.len() && p[..path.len()] == path[..])
                    .map(|(p, _)| decode_variant_field(p[path.len()]).0)
                    .collect();
                variants.sort();
                variants.dedup();
                let def = &self.prog.enums[e as usize];
                let tag_ty = def.tag_ty;
                for (k, &v) in variants.iter().enumerate() {
                    let tag = c_int_literal(def.variants[v as usize].tag, tag_ty);
                    let kw = if k == 0 { "if" } else { "} else if" };
                    self.line(&format!("{} ({}.tag == {}) {{", kw, lv, tag));
                    self.indent += 1;
                    let nf = self.prog.enums[e as usize].variants[v as usize].fields.len() as u32;
                    for f in 0..nf {
                        let ft = variant_field_ty(self.prog, e, v, f);
                        let flv = format!("{}.u.v{}.f{}", lv, v, f);
                        path.push(crate::ir::variant_field(v, f));
                        self.drop_at(&flv, ft, path, rules);
                        path.pop();
                    }
                    self.indent -= 1;
                }
                self.line("} else {");
                self.indent += 1;
                self.drop_value(lv, ty);
                self.indent -= 1;
                self.line("}");
            }
            _ => self.drop_value(lv, ty),
        }
    }

    pub(super) fn drop_local(&mut self, id: LocalId) {
        let ty = self.func.locals[id].ty;
        let flag = self.flag(id);
        let rules: Vec<(Path, Option<String>)> = self
            .path_flags
            .get(&id)
            .map(|v| v.iter().map(|(p, f)| (p.clone(), Some(f.clone()))).collect())
            .unwrap_or_default();
        let lv = self.root(id);
        self.line(&format!("if ({}) {{", flag));
        self.indent += 1;
        self.line(&format!("{} = false;", flag));
        self.drop_at(&lv, ty, &mut Vec::new(), &rules);
        self.indent -= 1;
        self.line("}");
    }

    pub(super) fn drop_temp(&mut self, t: &TempDrop) {
        match &t.except {
            Except::None | Except::Operand => self.drop_value(&t.val, t.ty),
            Except::Static(rules) => self.drop_at(&t.val, t.ty, &mut Vec::new(), rules),
            Except::Dynamic(sel, arms) => {
                let mut first = true;
                for (k, rules) in arms.iter().enumerate() {
                    if rules.is_empty() {
                        continue;
                    }
                    let kw = if first { "if" } else { "} else if" };
                    first = false;
                    self.line(&format!("{} ({} == {}) {{", kw, sel, k));
                    self.indent += 1;
                    self.drop_at(&t.val, t.ty, &mut Vec::new(), rules);
                    self.indent -= 1;
                }
                if first {
                    self.drop_value(&t.val, t.ty);
                } else {
                    self.line("} else {");
                    self.indent += 1;
                    self.drop_value(&t.val, t.ty);
                    self.indent -= 1;
                    self.line("}");
                }
            }
        }
    }

    /// A local (or part of one) was initialized.
    pub(super) fn init_place(&mut self, p: &Place) {
        let Root::Local(id) = p.root else { return };
        if !self.owned(id) || !p.is_fields_only() {
            return;
        }
        let path = p.field_prefix();
        if path.is_empty() {
            let f = self.flag(id);
            self.line(&format!("{} = true;", f));
        }
        let flags: Vec<String> = self
            .path_flags
            .get(&id)
            .map(|v| {
                v.iter()
                    .filter(|(q, _)| q.len() >= path.len() && q[..path.len()] == path[..])
                    .map(|(_, f)| f.clone())
                    .collect()
            })
            .unwrap_or_default();
        for f in flags {
            self.line(&format!("{} = true;", f));
        }
    }

    /// A local (or part of one) was moved out of.
    pub(super) fn moved(&mut self, p: &Place) {
        let Root::Local(id) = p.root else { return };
        if !self.owned(id) {
            return;
        }
        let path = p.field_prefix();
        if path.is_empty() {
            let f = self.flag(id);
            self.line(&format!("{} = false;", f));
            return;
        }
        let flag =
            self.path_flags.get(&id).and_then(|v| v.iter().find(|(q, _)| *q == path)).map(|(_, f)| f.clone());
        if let Some(f) = flag {
            self.line(&format!("{} = false;", f));
        }
    }
}
