//! Narrow a live view to the stores reaching this use.

use super::*;
use crate::ir::Arm;
use std::ops::Range;

/// An exactly known descriptor slot: a whole binding, or a range of the
/// leaves of its inline scoped fields.
pub(super) struct Slot {
    pub(super) id: LocalId,
    pub(super) part: Option<Range<u32>>,
}

pub(in crate::borrow) struct ReachingRef {
    demand: LiveUse,
    pub(in crate::borrow) origins: Origins,
    pub(super) places: Vec<Place>,
}

impl LiveUse {
    fn binding(&self) -> Option<LocalId> {
        match *self {
            Self::Local(id) | Self::Field(id, _) => Some(id),
            _ => None,
        }
    }

    pub(super) fn kill(live: &mut LiveSet, id: LocalId) {
        live.retain(|u| u.binding() != Some(id));
    }
}

impl Analyzer<'_> {
    // Only a definite field store restricts an origin to a single member.
    // A second destination widens it permanently, even if the root set didn't grow.
    pub(in crate::borrow) fn add_at(&mut self, id: LocalId, origins: &Origins, field: Option<u32>) {
        for &o in origins {
            let key = (id, o);
            if self.origins[id].insert(o) {
                self.changed = true;
                if let Some(i) = field {
                    self.field_only.insert(key, i);
                }
            } else if self.field_only.get(&key).is_some_and(|&i| Some(i) != field) {
                self.field_only.remove(&key);
                self.changed = true;
            }
        }
    }

    pub(in crate::borrow) fn store_field(&self, id: LocalId, p: &Place) -> Option<u32> {
        match (p.root, self.f.locals[id].ty, p.path.first()) {
            (Root::Local(root), Ty::Tuple(_) | Ty::Struct(_), Some(Proj::Field(i))) if root == id => Some(*i),
            _ => None,
        }
    }

    pub(in crate::borrow) fn read_origins(&self, id: LocalId, p: &Place) -> Origins {
        let selected = self.store_field(id, p);
        self.origins[id]
            .iter()
            .copied()
            .filter(|&o| selected.is_none_or(|i| self.field_only.get(&(id, o)).is_none_or(|&f| f == i)))
            .collect()
    }

    // An opaque mutable call could redistribute the fields of its argument.
    pub(in crate::borrow) fn widen_mut_target(&mut self, p: &Place) {
        let Root::Local(root) = p.root else { return };
        let id = self.alias_storage[root].unwrap_or(root);
        if self.store_field(id, p).is_some() {
            return;
        }
        let n = self.field_only.len();
        self.field_only.retain(|&(i, _), _| i != id);
        self.changed |= self.field_only.len() != n;
    }

    pub(in crate::borrow) fn record_members(&mut self, id: LocalId) {
        let ty = self.f.locals[id].ty;
        if self.report && self.view_slot(id) && self.splits(ty) {
            self.member_counts[id] = self.leaves(ty);
        }
    }

    // Only inline scoped aggregates have parts with separate loans.
    fn splits(&self, t: Ty) -> bool {
        matches!(t, Ty::Struct(_) | Ty::Tuple(_)) && self.scoped(t)
    }

    fn leaves(&self, t: Ty) -> u32 {
        let n = match t {
            _ if !self.splits(t) => return 1,
            Ty::Struct(s) => self.p.structs[s as usize].fields.len(),
            Ty::Tuple(t) => self.p.tuples[t as usize].len(),
            _ => unreachable!(),
        };
        self.leaves_before(t, n as u32)
    }

    fn leaves_before(&self, t: Ty, field: u32) -> u32 {
        (0..field).map(|i| self.leaves(self.p.proj_ty(t, &Proj::Field(i)))).sum()
    }

    fn member_range<'p>(&self, mut t: Ty, path: impl IntoIterator<Item = &'p Proj>) -> Option<Range<u32>> {
        let mut start = 0;
        for part in path {
            let Proj::Field(i) = part else { return None };
            if !self.splits(t) {
                return None;
            }
            start += self.leaves_before(t, *i);
            t = self.p.proj_ty(t, part);
        }
        Some(start..start + self.leaves(t))
    }

    // The uses that read one leaf of a slot, or all of it.
    pub(super) fn slot_uses(&self, slot: &Slot, leaf: Option<u32>) -> LiveSet {
        let id = slot.id;
        match (&slot.part, leaf) {
            (None, Some(i)) if i < self.member_counts[id] => LiveSet::from([LiveUse::Field(id, i)]),
            (None, _) => LiveSet::from([LiveUse::Local(id)]),
            (Some(part), Some(i)) => LiveSet::from([LiveUse::Field(id, part.start + i)]),
            (Some(part), None) => part.clone().map(|i| LiveUse::Field(id, i)).collect(),
        }
    }

    // A store satisfies the demands on its slot, returned relative to it.
    // A whole demand includes every sibling; split it only for a part.
    pub(super) fn take_slot(&self, live: &mut LiveSet, slot: &Slot) -> Vec<Option<u32>> {
        let id = slot.id;
        let Some(part) = &slot.part else {
            let taken = demands(live, id);
            LiveUse::kill(live, id);
            return taken
                .iter()
                .map(|u| if let LiveUse::Field(_, i) = u { Some(*i) } else { None })
                .collect();
        };
        if live.remove(&LiveUse::Local(id)) {
            live.extend((0..self.member_counts[id]).map(|i| LiveUse::Field(id, i)));
        }
        let taken = part.clone().filter(|&i| live.remove(&LiveUse::Field(id, i)));
        taken.map(|i| Some(i - part.start)).collect()
    }

    pub(super) fn projected_copy(&self, e: &Expr) -> Option<Slot> {
        if !matches!(e.kind, ExprKind::Field(..)) || !self.scoped(e.ty) {
            return None;
        }
        let p = place_of(e)?;
        let Root::Local(id) = p.root else { return None };
        self.member_slot(id, &p.path)
    }

    fn member_slot<'p>(&self, id: LocalId, path: impl IntoIterator<Item = &'p Proj>) -> Option<Slot> {
        if self.member_counts[id] == 0 {
            return None;
        }
        let part = self.member_range(self.f.locals[id].ty, path)?;
        Some(Slot { id, part: Some(part) })
    }

    fn copy_demand(&self, e: &Expr, leaf: Option<u32>) -> Option<LiveSet> {
        let slot = match self.projected_copy(e).or_else(|| self.alias_read(e).map(|(_, slot)| slot)) {
            Some(slot) => slot,
            None => Slot { id: self.copied_ref(e)?, part: None },
        };
        Some(self.slot_uses(&slot, leaf))
    }

    pub(super) fn shared_slot(&self, id: LocalId) -> bool {
        let local = &self.f.locals[id];
        matches!(local.kind, LocalKind::Const | LocalKind::Var)
            && matches!(local.ty, Ty::Ref(r) if !self.p.refs[r as usize].1)
    }

    fn view_slot(&self, id: LocalId) -> bool {
        let local = &self.f.locals[id];
        self.mutable_descriptor(id)
            || (local.kind == LocalKind::Const && self.scoped(local.ty) && !matches!(local.ty, Ty::Fn(_)))
    }

    pub(super) fn mutable_descriptor(&self, id: LocalId) -> bool {
        let local = &self.f.locals[id];
        local.kind == LocalKind::Var && self.scoped(local.ty)
    }

    pub(super) fn use_borrows_owner(&self, demand: LiveUse, id: LocalId, owner: LocalId) -> bool {
        if let Some(root) = self.alias_storage[id].or(self.alias_box_owner[id]) {
            // Explicit reborrows have a separate descriptor demand. A pattern
            // binding carries both the selected slot and its payload loans.
            return root == owner
                || (self.f.locals[id].kind == LocalKind::Const && self.borrows_owner(id, owner));
        }
        if let Some(r) = self.reaching_ref(demand) {
            return r.origins.contains(&Origin::Local(owner)) || r.origins.contains(&Origin::Param(owner));
        }
        if let LiveUse::Field(_, leaf) = demand {
            let ty = self.f.locals[id].ty;
            if [Origin::Local(owner), Origin::Param(owner)]
                .iter()
                .filter_map(|&o| self.field_only.get(&(id, o)))
                .filter_map(|&i| self.member_range(ty, [&Proj::Field(i)]))
                .any(|only| !only.contains(&leaf))
            {
                return false;
            }
        }
        self.borrows_owner(self.alias_borrow_source[id].unwrap_or(id), owner)
    }

    pub(super) fn reaching_ref(&self, demand: LiveUse) -> Option<&ReachingRef> {
        self.reaching.iter().rev().find(|entry| entry.demand == demand)
    }

    pub(super) fn scan_reaching_stmt(&mut self, before: &[Stmt], stmt: &Stmt, live: &mut LiveSet) {
        let base = self.reaching.len();
        // A read inside this statement can add a different projection from
        // the one needed afterwards. Never answer it with a sibling's loans.
        let mut queries = live.clone();
        if let Stmt::Expr(e) | Stmt::Let(_, Some(e)) | Stmt::Assign(_, e) | Stmt::CompoundAssign(_, _, e, _) =
            stmt
        {
            self.collect_view_reads(e, &mut queries);
        }
        for demand in queries {
            let Some(id) = demand.binding() else { continue };
            if self.view_slot(id) && self.preserves_ref(stmt, id) {
                self.reaching.extend(self.trace_stores(before, LiveSet::from([demand])));
            }
        }
        let depth = self.operand_places.len();
        if let Stmt::Expr(e) | Stmt::Let(_, Some(e)) | Stmt::Assign(_, e) | Stmt::CompoundAssign(_, _, e, _) =
            stmt
        {
            self.snapshot_inputs(before, e);
        }
        self.scan_live_stmt(stmt, live);
        self.operand_places.truncate(depth);
        self.reaching.truncate(base);
    }

    // A pending operand is a value, not another use of its slot. Resolve
    // reads in evaluation order up to the first possible change of state.
    pub(super) fn snapshot_inputs(&mut self, before: &[Stmt], e: &Expr) {
        if before.is_empty() || !linear_kind(e) {
            return;
        }
        if self.scoped(e.ty) {
            if let Some(view) = self.copy_demand(e, None).and_then(|needed| self.trace_stores(before, needed))
            {
                self.operand_places.push((std::ptr::from_ref(e), view.places));
            }
        }
        let mut stable = true;
        e.for_each_child(&mut |child| {
            if stable {
                self.snapshot_inputs(before, child);
                stable = self.copy_inputs_stable(child);
            }
        });
    }

    // The loans behind these demands, if every path has a known definition.
    fn trace_stores(&self, before: &[Stmt], mut needed: LiveSet) -> Option<ReachingRef> {
        let demand = *needed.first()?;
        let mut view = ReachingRef { demand, origins: Origins::new(), places: Vec::new() };
        (self.reaching_stores(before, &mut needed, &mut view) && needed.is_empty()).then_some(view)
    }

    // Work backwards from the use. A store satisfies a demand on this
    // path only. A copy transfers that demand to its source at the copy.
    fn reaching_stores(&self, before: &[Stmt], needed: &mut LiveSet, view: &mut ReachingRef) -> bool {
        for stmt in before.iter().rev() {
            if needed.is_empty() {
                break;
            }
            if let Stmt::Expr(e) = stmt {
                if self.transfer_slots(e, needed) {
                    continue;
                }
            }
            if let Stmt::Expr(Expr { kind: ExprKind::Match { scrutinee, arms, .. }, .. }) = stmt {
                if !self.reaching_match(scrutinee, arms, needed, view) {
                    return false;
                }
                continue;
            }
            if let Stmt::Expr(Expr { kind: ExprKind::If(test, yes, no), .. }) = stmt {
                // Each arm satisfies its own demands. What remains on
                // either path is still needed before the branch.
                let mut other = needed.clone();
                if !self.reaching_arm(yes, needed, view)
                    || no.as_ref().is_some_and(|b| !self.reaching_arm(b, &mut other, view))
                {
                    return false;
                }
                needed.extend(other);
                if !needed.iter().filter_map(LiveUse::binding).all(|id| self.expr_preserves_ref(test, id)) {
                    return false;
                }
                continue;
            }
            let store = match stmt {
                Stmt::Let(id, Some(e)) => Some((Slot { id: *id, part: None }, e)),
                Stmt::Assign(p, e) => self.descriptor_slot(p).map(|slot| (slot, e)),
                _ => None,
            };
            let Some((slot, value)) = store else {
                if !needed.iter().filter_map(LiveUse::binding).all(|id| self.preserves_ref(stmt, id)) {
                    return false;
                }
                continue;
            };
            let taken = self.take_slot(needed, &slot);
            if !needed.iter().filter_map(LiveUse::binding).all(|id| self.expr_preserves_ref(value, id)) {
                return false;
            }
            for leaf in taken {
                self.reaching_value(value, leaf, needed, view);
            }
        }
        true
    }

    // Only a complete standalone effect can discharge a demand. Independent
    // copies have their own demands until we reach their creation point.
    fn transfer_slots(&self, e: &Expr, needed: &mut LiveSet) -> bool {
        match &e.kind {
            ExprKind::Call(t, args) | ExprKind::GenericCall(t, _, args) if self.p.fns[*t].clears_list => {
                let [CallArg::Mut(p, _)] = args.as_slice() else { return false };
                let Some(slot) = self.descriptor_slot(p) else { return false };
                self.take_slot(needed, &slot);
            }
            ExprKind::Intrinsic(crate::ir::Intrinsic::MemSwap, args) => {
                let [CallArg::Mut(p, _), CallArg::Mut(q, _)] = args.as_slice() else { return false };
                let (Some(a), Some(b)) = (self.descriptor_slot(p), self.descriptor_slot(q)) else {
                    return false;
                };
                // Take both demands before restoring either source.
                let left = self.take_slot(needed, &a);
                let right = self.take_slot(needed, &b);
                needed.extend(left.into_iter().flat_map(|leaf| self.slot_uses(&b, leaf)));
                needed.extend(right.into_iter().flat_map(|leaf| self.slot_uses(&a, leaf)));
            }
            _ => return false,
        }
        true
    }

    // A mutable alias writes its referent. Only a unique, inline place
    // proves a whole-slot or member replacement.
    pub(super) fn descriptor_slot(&self, p: &Place) -> Option<Slot> {
        let Root::Local(root) = p.root else { return None };
        let (id, prefix) = if !self.alias[root] {
            (root, &[][..])
        } else if let Some(base) = &self.alias_places[root] {
            let Root::Local(id) = base.root else { return None };
            (id, base.path.as_slice())
        } else {
            let id = self.alias_storage[root]?;
            if !matches!(self.f.locals[id].ty, Ty::Str | Ty::Slice(_)) {
                return None;
            }
            (id, &[][..])
        };
        if prefix.is_empty() && p.path.is_empty() {
            return self.view_slot(id).then_some(Slot { id, part: None });
        }
        self.member_slot(id, prefix.iter().chain(&p.path))
    }

    pub(super) fn alias_read(&self, e: &Expr) -> Option<(LocalId, Slot)> {
        if !self.scoped(e.ty) {
            return None;
        }
        let p = place_of(e)?;
        let Root::Local(id) = p.root else { return None };
        if !matches!(self.f.locals[id].kind, LocalKind::Ref(_)) {
            return None;
        }
        Some((id, self.descriptor_slot(&p)?))
    }

    // A destructured text descriptor copies the buffer selected at this
    // point. A prefix is available only for a standalone binding, and a
    // preceding operand must not have changed what the component reads.
    pub(in crate::borrow) fn component_origins(&self, before: &[Stmt], x: &Expr, part: &Expr) -> Origins {
        if !before.is_empty() && part.ty == Ty::Str && self.copy_inputs_stable(x) {
            if let Some(view) =
                self.copy_demand(part, None).and_then(|needed| self.trace_stores(before, needed))
            {
                return view.origins;
            }
        }
        self.value(part)
    }

    // Transfer at the read point, including copies inside stable constructors.
    fn reaching_value(&self, e: &Expr, leaf: Option<u32>, needed: &mut LiveSet, view: &mut ReachingRef) {
        if !self.scoped(e.ty) {
            return;
        }
        // A value without separate parts is its own only leaf.
        let leaf = leaf.filter(|_| self.splits(e.ty));
        if let Some(source) = self.copy_demand(e, leaf) {
            needed.extend(source);
            return;
        }
        match &e.kind {
            ExprKind::Struct(_, fields) | ExprKind::Variant(_, _, fields) if self.copy_inputs_stable(e) => {
                for (i, part) in fields {
                    self.reaching_member(e.ty, *i, part, leaf, needed, view);
                }
            }
            ExprKind::Tuple(parts) | ExprKind::Array(parts) if self.copy_inputs_stable(e) => {
                for (i, part) in parts.iter().enumerate() {
                    self.reaching_member(e.ty, i as u32, part, leaf, needed, view);
                }
            }
            ExprKind::If(test, yes, Some(no))
                if yes.stmts.is_empty() && no.stmts.is_empty() && self.copy_inputs_stable(test) =>
            {
                for tail in [yes.tail.as_deref(), no.tail.as_deref()].into_iter().flatten() {
                    self.reaching_value(tail, leaf, needed, view);
                }
            }
            _ => {
                view.origins.extend(self.value(e));
                self.collect_initializer_places(e, &mut view.places);
            }
        }
    }

    fn reaching_member(
        &self,
        whole: Ty,
        field: u32,
        part: &Expr,
        leaf: Option<u32>,
        needed: &mut LiveSet,
        view: &mut ReachingRef,
    ) {
        let Some(i) = leaf else { return self.reaching_value(part, None, needed, view) };
        let range = self.member_range(whole, [&Proj::Field(field)]);
        if let Some(range) = range.filter(|r| r.contains(&i)) {
            self.reaching_value(part, Some(i - range.start), needed, view);
        }
    }

    // An earlier operand can replace a later operand's source. Only trace
    // copies to the start of an expression when all its inputs are stable.
    fn copy_inputs_stable(&self, e: &Expr) -> bool {
        if !linear_kind(e)
            || matches!(e.kind, ExprKind::CallValue(..))
            || call_args(e)
                .is_some_and(|args| args.iter().any(|a| matches!(a, CallArg::Mut(..) | CallArg::MutView(..))))
        {
            return false;
        }
        let mut ok = true;
        e.for_each_child(&mut |c| ok = ok && self.copy_inputs_stable(c));
        ok
    }

    fn reaching_arm(&self, b: &Block, needed: &mut LiveSet, view: &mut ReachingRef) -> bool {
        // A deferred write executes after the tail, not at registration.
        !b.stmts.iter().any(|s| matches!(s, Stmt::Defer(_)))
            && b.tail.as_ref().is_none_or(|e| {
                needed.iter().filter_map(LiveUse::binding).all(|id| self.expr_preserves_ref(e, id))
            })
            && self.reaching_stores(&b.stmts, needed, view)
    }

    fn reaching_match(
        &self,
        scrutinee: &Expr,
        arms: &[Arm],
        needed: &mut LiveSet,
        view: &mut ReachingRef,
    ) -> bool {
        let mut joined = BTreeSet::new();
        for arm in arms {
            if arm.guard.is_some() {
                return false;
            }
            let ExprKind::Block(block) = &arm.body.kind else { return false };
            let mut arm_needed = needed.clone();
            if !self.reaching_arm(block, &mut arm_needed, view) {
                return false;
            }
            joined.extend(arm_needed);
        }
        if !joined.iter().filter_map(LiveUse::binding).all(|id| self.expr_preserves_ref(scrutinee, id)) {
            return false;
        }
        *needed = joined;
        true
    }

    fn copied_ref(&self, e: &Expr) -> Option<LocalId> {
        let id = match (&e.kind, self.result_args(e)) {
            (ExprKind::Local(id), _) if self.view_slot(*id) => return Some(*id),
            (ExprKind::Move(p) | ExprKind::Take(p), _) if p.path.is_empty() => {
                let Root::Local(id) = p.root else { return None };
                return self.view_slot(id).then_some(id);
            }
            (
                ExprKind::Call(..) | ExprKind::GenericCall(..) | ExprKind::Intrinsic(..),
                [CallArg::Borrow(v)],
            ) => {
                let ExprKind::Deref(inner) = &v.kind else { return None };
                let ExprKind::Local(id) = inner.kind else { return None };
                id
            }
            _ => return None,
        };
        self.shared_slot(id).then_some(id)
    }

    fn targets_ref(&self, p: &Place, id: LocalId) -> bool {
        matches!(p.root, Root::Local(i) if i == id || self.alias_storage[i] == Some(id) || matches!(p.path.first(), Some(Proj::Deref)))
    }

    // Keep the full union for loops and indirect writes. A field
    // assignment alone has no effect on another local's reference slot.
    fn preserves_ref(&self, stmt: &Stmt, id: LocalId) -> bool {
        match stmt {
            Stmt::Let(_, Some(e)) | Stmt::Expr(e) => self.expr_preserves_ref(e, id),
            Stmt::Let(_, None) | Stmt::Defer(_) => true,
            Stmt::LetRef(_, p) => p.path.iter().all(|pr| matches!(pr, Proj::Field(_))),
            Stmt::Assign(p, e) | Stmt::CompoundAssign(p, _, e, _) => {
                p.path.iter().all(|part| matches!(part, Proj::Field(_)))
                    && !self.targets_ref(p, id)
                    && self.expr_preserves_ref(e, id)
            }
        }
    }

    fn expr_preserves_ref(&self, e: &Expr, id: LocalId) -> bool {
        if !linear_kind(e) || matches!(e.kind, ExprKind::CallValue(..)) {
            return false;
        }
        if let Some(args) = call_args(e) {
            for arg in args {
                if matches!(arg, CallArg::Mut(p, _) | CallArg::MutView(_, p, _) if self.targets_ref(p, id)) {
                    return false;
                }
            }
        }
        let mut keeps = true;
        e.for_each_child(&mut |child| keeps = keeps && self.expr_preserves_ref(child, id));
        keeps
    }
}

fn demands(live: &LiveSet, id: LocalId) -> LiveSet {
    let whole = LiveUse::Local(id);
    if live.contains(&whole) {
        return LiveSet::from([whole]);
    }
    live.iter().filter(|u| u.binding() == Some(id)).copied().collect()
}
