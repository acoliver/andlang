//! Pattern tests and bindings, and formatting of interpolated strings ([std.fmt.spec]).

use super::*;
use crate::ir::Loc;

/// What a value whose parts `binds` took is destroyed without. A part that
/// only some alternatives bind is destroyed if another one matched.
pub(super) fn except_rules(binds: &[PartBind]) -> Vec<Rule> {
    let mut rules: Vec<Rule> = Vec::new();
    for b in binds {
        let cond = b.alt.map(|k| format!("w{} != {}", b.id, k));
        match rules.iter_mut().find(|(p, _)| *p == b.path) {
            Some((_, have)) => {
                *have = have.take().zip(cond).map(|(a, c)| format!("{} && {}", a, c));
            }
            None => rules.push((b.path.clone(), cond)),
        }
    }
    rules
}

impl<'a> FnEmitter<'a> {
    // ---------------------------------------------------------- patterns

    /// A statement for a match that no arm matched: a compiler bug, since
    /// matches are checked to be exhaustive.
    pub(super) fn internal_panic(&self, loc: &Loc) -> String {
        format!("and_panic(\"internal compiler error: no match arm matched\", {});", self.loc_c(loc))
    }

    /// Emits code that tests `val` (a C expression without side effects, of
    /// type `ty`) against `pat`, jumping to `fail` if it does not match and
    /// assigning the pattern's bindings otherwise. Returns whether a jump
    /// to `fail` was emitted.
    pub(super) fn pat_code(&mut self, pat: &Pat, val: &str, ty: Ty, fail: &str) -> bool {
        match pat {
            Pat::Wild => false,
            Pat::Bind(id, sub) => {
                let f = match sub {
                    Some(sub) => self.pat_code(sub, val, ty, fail),
                    None => false,
                };
                self.bind_local(*id, val, ty);
                self.record_origin(*id);
                f
            }
            Pat::Int(i) => {
                let lit = c_pat_literal(*i, ty);
                self.pat_test(format!("{} == {}", val, lit), fail)
            }
            Pat::Range(lo, hi) => self.range_pat_code(*lo, *hi, val, ty, fail),
            Pat::Bool(b) => self.pat_test(if *b { val.to_string() } else { format!("!{}", val) }, fail),
            Pat::Str(st) => {
                let c = self.str_const(st);
                self.pat_test(format!("and_str_eq({}, {})", val, c), fail)
            }
            Pat::Tuple(ps) => {
                let mut f = false;
                for (i, sp) in ps.iter().enumerate() {
                    let et = self.prog.field_ty(ty, i as u32);
                    f |= self.pat_code(sp, &format!("{}.f{}", val, i), et, fail);
                }
                f
            }
            Pat::Struct(sid, fs) => {
                let mut f = false;
                for (i, sp) in fs {
                    let ft = self.prog.structs[*sid as usize].fields[*i as usize].ty;
                    let name = field_c_name(self.prog, Ty::Struct(*sid), *i);
                    f |= self.pat_code(sp, &format!("{}.{}", val, name), ft, fail);
                }
                f
            }
            Pat::Variant(e, v, fs) => self.variant_pat_code(*e, *v, fs, val, fail),
            Pat::Deref(sp) => {
                let inner = match ty {
                    Ty::Ref(r) => self.prog.refs[r as usize].0,
                    other => unreachable!("deref pattern on {:?}", other),
                };
                let outer = std::mem::replace(&mut self.alias_binds, true);
                let f = self.pat_code(sp, &format!("(*{})", val), inner, fail);
                self.alias_binds = outer;
                f
            }
            Pat::Or(alts) => self.or_pat_code(alts, val, ty, fail),
        }
    }

    /// Assigns the binding `id` the matched part `val` of type `ty`. A
    /// binding that borrows ([pat.bind]) holds a pointer to the part; a
    /// copy-type binding, or one that owns its part, holds the value.
    fn bind_local(&mut self, id: LocalId, val: &str, ty: Ty) {
        let Some(ct) = c_type(self.prog, ty) else { return };
        let borrows =
            self.alias_binds && self.func.locals[id].kind == LocalKind::Const && !self.prog.is_copy(ty);
        if !borrows {
            let name = self.local_name(id);
            self.line(&format!("{} = {};", name, val));
            return;
        }
        let ptr = format!("a{}", id);
        if self.aliases.insert(id, ptr.clone()).is_none() {
            let _ = writeln!(self.top, "    {} *{} = NULL;", ct, ptr);
        }
        self.line(&format!("{} = &{};", ptr, val));
    }

    /// `if (!(cond)) goto fail;`; returns true (a jump was emitted).
    fn pat_test(&mut self, cond: String, fail: &str) -> bool {
        self.line(&format!("if (!({})) goto {};", cond, fail));
        true
    }

    /// `lo..=hi`: a bound at the type's limit needs no test.
    fn range_pat_code(&mut self, lo: i128, hi: i128, val: &str, ty: Ty, fail: &str) -> bool {
        let (min, max) = match ty {
            Ty::Char => (0, 0x10FFFF),
            t => (int_ty(t).min(), int_ty(t).max()),
        };
        let mut conds = Vec::new();
        if lo > min {
            conds.push(format!("{} >= {}", val, c_pat_literal(lo, ty)));
        }
        if hi < max {
            conds.push(format!("{} <= {}", val, c_pat_literal(hi, ty)));
        }
        if conds.is_empty() {
            return false;
        }
        self.pat_test(conds.join(" && "), fail)
    }

    /// The tag test (unless the enum has one variant), then the fields.
    fn variant_pat_code(&mut self, e: u32, v: u32, fs: &[(u32, Pat)], val: &str, fail: &str) -> bool {
        let def = &self.prog.enums[e as usize];
        let f = if def.variants.len() > 1 {
            self.pat_test(variant_test(self.prog, e, v, val), fail)
        } else {
            false
        };
        let mut f = f;
        for (i, sp) in fs {
            let ft = variant_field_ty(self.prog, e, v, *i);
            f |= self.pat_code(sp, &format!("{}.u.v{}.f{}", val, v, i), ft, fail);
        }
        f
    }

    /// `a | b`: each alternative in a block that jumps to the next one on
    /// failure and past the rest on success.
    fn or_pat_code(&mut self, alts: &[Pat], val: &str, ty: Ty, fail: &str) -> bool {
        let ok = self.label();
        let mut f = false;
        let mut jumped = false;
        for (k, alt) in alts.iter().enumerate() {
            let last = k + 1 == alts.len();
            let next = if last { fail.to_string() } else { self.label() };
            self.line("{");
            self.indent += 1;
            let alt_fails = self.pat_code(alt, val, ty, &next);
            if !last {
                self.line(&format!("goto {};", ok));
                jumped = true;
            }
            self.indent -= 1;
            self.line("}");
            if last {
                f = alt_fails;
            } else if alt_fails {
                self.line(&format!("{}: ;", next));
            } else {
                // This alternative always matches; the rest are
                // unreachable.
                break;
            }
        }
        if jumped {
            self.line(&format!("{}: ;", ok));
        }
        f
    }

    /// The owned, needs-drop bindings of a pattern and their paths.
    pub(super) fn owned_binds(&mut self, pat: &Pat) -> Vec<PartBind> {
        let mut all = Vec::new();
        pat_binds(pat, &mut Vec::new(), &mut all);
        all.retain(|(id, _)| self.owned(*id));
        let mut binds = Vec::new();
        for (k, (id, path)) in all.iter().enumerate() {
            let several = all.iter().any(|(i, p)| i == id && p != path);
            let alt = several.then(|| all[..k].iter().filter(|(i, _)| i == id).count());
            if alt == Some(0) && self.origins.insert(*id, 0).is_none() {
                let _ = writeln!(self.top, "    int w{} = 0;", id);
            }
            binds.push(PartBind { id: *id, path: path.clone(), alt });
        }
        binds
    }

    /// Records which alternative bound `id`, if its part depends on that.
    /// Alternatives are emitted in the order `pat_binds` lists them.
    fn record_origin(&mut self, id: LocalId) {
        if self.alias_binds {
            return;
        }
        if let Some(n) = self.origins.get_mut(&id) {
            let k = *n;
            *n += 1;
            self.line(&format!("w{} = {};", id, k));
        }
    }

    /// After a pattern matched an owned value: the bindings own their parts.
    pub(super) fn bound(&mut self, binds: &[PartBind]) {
        for b in binds {
            self.init_place(&Place::local(b.id));
            self.scope_add(b.id);
        }
    }

    /// The matched value of a `match` or `is`: a place is matched in place;
    /// any other value is held in a variable. Also returns whether the
    /// bindings own the parts they bind.
    pub(super) fn scrutinee(&mut self, x: &Expr, moves: bool) -> Option<(String, Ty, Option<Place>)> {
        if let Some(p) = place_of(x) {
            let (lv, t) = self.lvalue(&p)?;
            return Some((lv, t, Some(p)));
        }
        match self.expr(x) {
            Val::C(c) => {
                let _ = moves;
                if self.needs_drop(x.ty) {
                    let t = self.temp();
                    self.line(&format!("{} {} = {};", c_type(self.prog, x.ty).unwrap(), t, c));
                    Some((t, x.ty, None))
                } else {
                    Some((c, x.ty, None))
                }
            }
            Val::Unit => Some((String::new(), x.ty, None)),
            Val::Never => None,
        }
    }

    /// After a pattern matched a place and moved parts out of it.
    pub(super) fn moved_parts(&mut self, place: &Place, binds: &[PartBind]) {
        for b in binds {
            let mut part = place.clone();
            part.path.extend(b.path.iter().map(|&i| Proj::Field(i)));
            let Some(k) = b.alt else {
                self.moved(&part);
                continue;
            };
            self.line(&format!("if (w{} == {}) {{", b.id, k));
            self.indent += 1;
            self.moved(&part);
            self.indent -= 1;
            self.line("}");
        }
    }

    /// `match`: each arm in a block that jumps to the next arm's label
    /// when its pattern or guard fails, and to the end after its body
    /// ([expr.match]).
    pub(super) fn match_code(&mut self, e: &Expr, scrut: &Expr, arms: &[Arm], moves: bool) -> Val {
        let Some((val, st, place)) = self.scrutinee(scrut, moves) else { return Val::Never };
        let owned = place.is_none() || moves;
        let binds: Vec<Vec<PartBind>> =
            arms.iter().map(|a| if owned { self.owned_binds(&a.pat) } else { Vec::new() }).collect();
        let sel = if place.is_none() && self.needs_drop(st) {
            Some(self.drop_selector(&val, st, &binds))
        } else {
            None
        };
        let result = self.result_var(e.ty);
        let end = self.label();
        let mut reaches_end = false;
        for (k, arm) in arms.iter().enumerate() {
            let fail = self.label();
            self.line("{");
            self.indent += 1;
            let depth = self.push_scope();
            let outer = std::mem::replace(&mut self.alias_binds, !owned);
            let mut may_fail = self.pat_code(&arm.pat, &val, st, &fail);
            self.alias_binds = outer;
            let guard = self.guard_code(arm.guard.as_ref(), depth, &fail);
            may_fail |= guard == Some(true);
            if guard.is_some() {
                if let Some(s) = &sel {
                    let s = s.clone();
                    self.line(&format!("{} = {};", s, k));
                }
                self.bound(&binds[k]);
                if let Some(p) = place.clone().filter(|_| moves) {
                    self.moved_parts(&p, &binds[k]);
                }
                reaches_end |= self.arm_body_code(&arm.body, result.as_deref(), depth, &end);
            }
            self.frames.truncate(depth);
            self.indent -= 1;
            self.line("}");
            if !may_fail {
                // Later arms are unreachable.
                break;
            }
            if k + 1 == arms.len() {
                self.line(&format!("{}: {}", fail, self.internal_panic(&e.loc)));
            } else {
                self.line(&format!("{}: ;", fail));
            }
        }
        if !reaches_end {
            return Val::Never;
        }
        self.line(&format!("{}: ;", end));
        result.map(Val::C).unwrap_or(Val::Unit)
    }

    /// For a temporary scrutinee that needs dropping: a variable recording
    /// which arm matched, so that the drop skips what that arm moved out.
    fn drop_selector(&mut self, val: &str, st: Ty, binds: &[Vec<PartBind>]) -> String {
        let s = self.temp();
        self.line(&format!("int {} = -1;", s));
        let rules = binds.iter().map(|b| except_rules(b)).collect();
        self.register_temp(TempDrop {
            val: val.to_string(),
            ty: st,
            except: Except::Dynamic(s.clone(), rules),
        });
        s
    }

    /// An arm's guard, jumping to `fail` when it is false, after dropping
    /// what its `is` tests bound in the arm's scope at `depth`. Some(whether
    /// the guard can fail), or None if evaluating it diverges.
    fn guard_code(&mut self, guard: Option<&Expr>, depth: usize, fail: &str) -> Option<bool> {
        let Some(g) = guard else { return Some(false) };
        let td = self.push_temps();
        match self.expr(g) {
            Val::C(c) => {
                self.close(td);
                let steps = self.steps(depth);
                if steps.is_empty() {
                    self.line(&format!("if (!{}) goto {};", c, fail));
                    return Some(true);
                }
                self.line(&format!("if (!{}) {{", c));
                self.indent += 1;
                self.run_steps(steps);
                self.line(&format!("goto {};", fail));
                self.indent -= 1;
                self.line("}");
                Some(true)
            }
            _ => None,
        }
    }

    /// An arm's body: stores its value in `result`, closes the arm's
    /// scope from `depth` and jumps to `end`. Whether it reaches `end`.
    fn arm_body_code(&mut self, body: &Expr, result: Option<&str>, depth: usize, end: &str) -> bool {
        let td = self.push_temps();
        let reaches = match self.expr(body) {
            Val::C(c) => {
                if let Some(r) = result {
                    self.line(&format!("{} = {};", r, c));
                }
                self.close(depth);
                self.line(&format!("goto {};", end));
                true
            }
            Val::Unit => {
                self.close(depth);
                self.line(&format!("goto {};", end));
                true
            }
            Val::Never => false,
        };
        let _ = td;
        reaches
    }

    // -------------------------------------------------------- formatting

    /// Evaluates the values of a formatted message, in order: (type, C
    /// value, mode). The whole message is computed before anything is
    /// written ([lex.literal.interp]), so a panic while computing a value
    /// writes nothing. None if a value diverges.
    pub(super) fn eval_parts(&mut self, parts: &[FmtPart]) -> Option<Vec<(Ty, String, Mode)>> {
        let mut values = Vec::new();
        for p in parts {
            let (x, mode) = match p {
                FmtPart::Text(s) => {
                    values.push((Ty::Str, self.str_const(s), Mode::Display));
                    continue;
                }
                FmtPart::Value(x) => (x, Mode::Display),
                FmtPart::Debug(x) => (x, Mode::Debug),
                FmtPart::Spec(x, s) => (x, Mode::Spec(*s)),
                FmtPart::User(x, f, _) => (x, Mode::User(*f)),
            };
            let v = match self.expr(x) {
                Val::C(c) => c,
                Val::Unit => String::new(),
                Val::Never => return None,
            };
            values.push((x.ty, v, mode));
        }
        Some(values)
    }

    pub(super) fn write_values(&mut self, out: &str, values: Vec<(Ty, String, Mode)>) {
        for (ty, v, mode) in values {
            if let Mode::User(f) = mode {
                // `fmt(self, mut f: Formatter)`: the formatter by pointer.
                let o = self.temp();
                let name = mangle(self.prog, &self.prog.fns[f]);
                let arg = if c_type(self.prog, ty).is_some() { format!("{}, ", v) } else { String::new() };
                self.line(&format!("{{ and_out {} = {}; (void){}({}&{}); }}", o, out, name, arg, o));
                continue;
            }
            let call = match (ty, mode) {
                (_, Mode::Spec(s)) => {
                    let f = c_fmt(&s);
                    match ty {
                        Ty::Int(t) if t.signed() && !matches!(s.kind, 'x' | 'X' | 'o' | 'b') => {
                            format!("and_fmt_i64({}, &{}, (int64_t){});", out, f, v)
                        }
                        Ty::Int(t) => {
                            format!("and_fmt_u64({}, &{}, (uint64_t)({}){});", out, f, c_uint_type(t), v)
                        }
                        Ty::Float(ft) => {
                            format!("and_fmt_float({}, &{}, (double){}, {});", out, f, v, ft == FloatTy::F32)
                        }
                        Ty::Str => format!("and_fmt_str({}, &{}, {});", out, f, v),
                        Ty::String => format!("and_fmt_str({}, &{}, and_string_as_str({}));", out, f, v),
                        Ty::Bool => format!("and_fmt_bool({}, &{}, {});", out, f, v),
                        Ty::Char => format!("and_fmt_char({}, &{}, {});", out, f, v),
                        t => unreachable!("formatting a value of type {:?}", t),
                    }
                }
                (Ty::Str, Mode::Display) => format!("and_write_str({}, {});", out, v),
                (Ty::Str, _) => format!("and_write_debug_str({}, {});", out, v),
                (Ty::String, Mode::Display) => format!("and_write_str({}, and_string_as_str({}));", out, v),
                (Ty::String, _) => format!("and_write_debug_str({}, and_string_as_str({}));", out, v),
                (Ty::Char, Mode::Display) => format!("and_write_char({}, {});", out, v),
                (Ty::Char, _) => format!("and_write_debug_char({}, {});", out, v),
                (Ty::Bool, _) => format!("and_write_bool({}, {});", out, v),
                (Ty::Int(t), _) if t.signed() => format!("and_write_i64({}, (int64_t){});", out, v),
                (Ty::Int(_), _) => format!("and_write_u64({}, (uint64_t){});", out, v),
                (Ty::Float(FloatTy::F64), Mode::Display) => format!("and_write_f64({}, {});", out, v),
                (Ty::Float(FloatTy::F32), Mode::Display) => format!("and_write_f32({}, {});", out, v),
                (Ty::Float(FloatTy::F64), _) => format!("and_write_debug_f64({}, {});", out, v),
                (Ty::Float(FloatTy::F32), _) => format!("and_write_debug_f32({}, {});", out, v),
                (t, _) => unreachable!("formatting a value of type {:?}", t),
            };
            self.line(&call);
        }
    }

    /// A message with user `fmt` parts is formatted into a string first:
    /// user code may panic, and the message is written whole or not at all
    /// ([lex.literal.interp]). The string is the message's only part.
    pub(super) fn buffer_user_parts(&mut self, values: Vec<(Ty, String, Mode)>) -> Vec<(Ty, String, Mode)> {
        if !values.iter().any(|(_, _, m)| matches!(m, Mode::User(_))) {
            return values;
        }
        let t = self.temp();
        self.line(&format!("and_string {} = and_string_new();", t));
        self.write_values(&format!("((and_out){{0, &{}}})", t), values);
        self.register_temp(TempDrop { val: t.clone(), ty: Ty::String, except: Except::None });
        vec![(Ty::String, t, Mode::Display)]
    }

    pub(super) fn loc_args(&self, e: &Expr) -> String {
        self.loc_c(&e.loc)
    }

    /// Pass the source frame with the caller so each check can report both
    /// without overwriting the location of an enclosing library operation.
    pub(super) fn loc_c(&self, loc: &Loc) -> String {
        if self.func.is_std() {
            if let Some((file, line, col)) = (self.source_location)(loc.span) {
                return format!(
                    "(and_panic_site){{ and_caller, {{ {}, {}, {} }} }}",
                    c_string(file.as_bytes()),
                    line,
                    col
                );
            }
            return "(and_panic_site){ and_caller, {0} }".into();
        }
        let file = self.file_c(loc.span);
        format!("(and_panic_site){{ {{ {file}, {}, {} }}, {{0}} }}", loc.line, loc.col)
    }

    pub(super) fn file_c(&self, span: crate::source::Span) -> String {
        if span.source != crate::source::SourceId(0) {
            if let Some((file, _, _)) = (self.source_location)(span) {
                return c_string(file.as_bytes());
            }
        }
        "AND_FILE".into()
    }

    pub(super) fn str_const(&self, s: &str) -> String {
        format!("and_str_{}", self.strings[s])
    }

    /// `Some(v)` / `None` of an `Option` type.
    pub(super) fn opt(&self, t: Ty, v: Option<&str>) -> String {
        let Ty::Enum(e) = t else { unreachable!("option of a non-enum type") };
        let def = &self.prog.enums[e as usize];
        let ct = c_type(self.prog, t).unwrap();
        if null_option(self.prog, e) {
            return format!("({}){}", ct, null_init(v));
        }
        match v {
            None => format!("({}){{ .tag = {} }}", ct, c_int_literal(def.variants[0].tag, def.tag_ty)),
            Some(v) => format!(
                "({}){{ .tag = {}, .u.v1 = {{ .f0 = {} }} }}",
                ct,
                c_int_literal(def.variants[1].tag, def.tag_ty),
                v
            ),
        }
    }
}
