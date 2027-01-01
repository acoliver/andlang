//! Backward liveness at loop edges and during iterator preparation.

use super::*;

impl Analyzer<'_> {
    fn iteration_borrow(&self, kind: LoopHead<'_>) -> Option<(LocalId, Origins)> {
        let LoopHead::Finite { var, source: Some(src), .. } = kind else { return None };
        let origins = match src {
            IterSrc::Elems(p, ..) => {
                if let Some(slice) = self.slice_backing_source(p) {
                    return Some((var, self.origins[slice].clone()));
                }
                let root = self.storage_root(p, true)?;
                if self.alias[root] {
                    // Do not infer storage through a reference stored in
                    // the alias: its value may point somewhere else.
                    self.storage_root(p, false)?;
                    if let Some(reference) = self.alias_borrow_source[root] {
                        return Some((var, self.origins[reference].clone()));
                    }
                    let owner = self.alias_storage[root]?;
                    self.origins[root]
                        .iter()
                        .copied()
                        .filter(
                            |origin| matches!(origin, Origin::Local(id) | Origin::Param(id) if *id == owner),
                        )
                        .collect()
                } else {
                    self.origins[var].clone()
                }
            }
            IterSrc::Split(text, separator) => {
                let mut origins = self.value(text);
                origins.extend(self.value(separator));
                origins
            }
            IterSrc::Chars(text)
            | IterSrc::Bytes(text)
            | IterSrc::CharIndices(text)
            | IterSrc::Lines(text) => self.value(text),
        };
        Some((var, origins))
    }

    pub(in crate::borrow) fn slice_backing_source(&self, place: &Place) -> Option<LocalId> {
        let (id, ty) = self.slice_place_backing(place)?;
        (place.path.is_empty() || matches!(ty, Ty::Array(_))).then_some(id)
    }

    pub(in crate::borrow) fn slice_place_backing(&self, place: &Place) -> Option<(LocalId, Ty)> {
        let Root::Local(id) = place.root else { return None };
        if let (Ty::Ref(r), [Proj::Deref, Proj::Index(..), rest @ ..]) =
            (self.f.locals[id].ty, place.path.as_slice())
        {
            if self.alias[id] || self.f.locals[id].kind != LocalKind::Const {
                return None;
            }
            let Ty::Slice(slice) = self.p.refs[r as usize].0 else { return None };
            return self.inline_slice_element(slice, rest).map(|ty| (id, ty));
        }
        let Ty::Slice(slice) = self.f.locals[id].ty else { return None };
        // An alias to a stable slice descriptor uses the descriptor's backing
        // borrow when using the slice or an array selected from it.
        let aliased = self.alias[id];
        let id = self.stable_view_local(id, Ty::Slice(slice))?;
        if place.path.is_empty() {
            // Direct slice locals are handled by the existing origin path.
            return aliased.then_some((id, Ty::Slice(slice)));
        }
        let (Proj::Index(..), rest) = place.path.split_first()? else { return None };
        self.inline_slice_element(slice, rest).map(|ty| (id, ty))
    }

    fn inline_slice_element(&self, slice: u32, rest: &[Proj]) -> Option<Ty> {
        // Only the initial slice index follows a pointer; subsequent
        // projections must stay in the selected element's storage.
        let mut ty = self.p.slices[slice as usize];
        for projection in rest {
            match projection {
                Proj::Field(_) => {}
                Proj::Index(..) if matches!(ty, Ty::Array(_)) => {}
                _ => return None,
            }
            ty = self.p.proj_ty(ty, projection);
        }
        Some(ty)
    }

    pub(super) fn scan_range_inputs(&mut self, start: &Expr, end: &Expr, live: &mut LiveSet) {
        self.with_loop_input_cleanup(|this| {
            // Range bounds run once, in source order, before the loop.
            this.scan_live_result(end, live);
            this.scan_live_result(start, live);
        });
    }

    pub(super) fn scan_foreach_input(&mut self, id: LoopId, src: &IterSrc, span: Span, live: &mut LiveSet) {
        // The iterator is not live until its source is evaluated.
        live.remove(&LiveUse::Iterator(id));
        if !self.reported {
            self.with_loop_input_cleanup(|this| this.scan_iteration_source(id, src, span, live));
        }
    }

    fn with_loop_input_cleanup(&mut self, scan: impl FnOnce(&mut Self)) {
        // Range bounds and iterator sources run before the loop becomes a
        // jump target, but transfers still cross the registered outer defers.
        let saved = std::mem::replace(&mut self.loop_input_defer_base, self.enclosing_defers.len());
        scan(self);
        self.loop_input_defer_base = saved;
    }

    fn scan_iteration_source(&mut self, id: LoopId, src: &IterSrc, span: Span, live: &mut LiveSet) {
        // Preparation is evaluated once, before the first iteration.
        match src {
            IterSrc::Elems(p, ..) => {
                live.extend(self.element_source_reads(p).map(LiveUse::Local));
                self.scan_live_indices(p, live);
            }
            IterSrc::Split(text, sep) => {
                // The text has already been evaluated when the separator
                // runs, but the separator's own borrow does not exist yet.
                let prepared = LiveUse::SplitText {
                    id,
                    later_use: (self.report && blocks::witness_falls_through(sep)).then_some(span),
                    capture: self.iterator_capture(text),
                };
                self.prepared_split.push((id, self.value(text)));
                live.insert(prepared);
                self.scan_string_source(sep, live);
                live.remove(&prepared);
                self.prepared_split.pop();
                if !self.reported {
                    self.scan_string_source(text, live);
                }
            }
            IterSrc::Chars(text)
            | IterSrc::Bytes(text)
            | IterSrc::CharIndices(text)
            | IterSrc::Lines(text) => {
                self.scan_string_source(text, live);
            }
        }
    }

    pub(super) fn element_source_reads(&self, place: &Place) -> impl Iterator<Item = LocalId> {
        let root = match place.root {
            Root::Local(id) => {
                let local = &self.f.locals[id];
                ((self.tracks_alias(id) && self.storage_root(place, false).is_some())
                    || (local.kind == LocalKind::Const && self.scoped(local.ty))
                    || self.var_borrower(id))
                .then_some(id)
            }
            Root::Static(_) => None,
        };
        self.slice_backing_source(place).into_iter().chain(root)
    }

    fn iterator_capture(&self, text: &Expr) -> Option<(LocalId, Span)> {
        let (owner, _, value, source) = self.direct_value_borrow(text)?;
        Some((owner, source.unwrap_or(value).loc.span))
    }

    fn split_capture(&self, input: &Expr, other: &Expr) -> Option<(LocalId, Span)> {
        let (owner, span) = self.iterator_capture(input)?;
        let origins = self.value(other);
        // A split can hold two borrows of the same owner. Don't pick one
        // creation site when the other input also borrows that owner.
        (!origins.contains(&Origin::Local(owner)) && !origins.contains(&Origin::Param(owner)))
            .then_some((owner, span))
    }

    fn scan_string_source(&mut self, text: &Expr, live: &mut LiveSet) {
        live.extend(self.stable_view_base(text).map(LiveUse::Local));
        self.scan_live_result(text, live);
    }

    pub(super) fn loop_target(&self, id: LoopId, continuing: bool) -> LiveSet {
        self.live_loops
            .iter()
            .rev()
            .find(|target| target.id == id)
            .map(|target| if continuing { &target.head } else { &target.exit })
            .cloned()
            .unwrap_or_default()
    }

    pub(super) fn scan_live_loop(
        &mut self,
        id: LoopId,
        kind: LoopHead<'_>,
        body: &Block,
        span: Span,
        live: &mut LiveSet,
    ) {
        let report = self.report;
        self.report = false;
        let source = self.iteration_borrow(kind);
        let captures = match kind {
            LoopHead::Finite {
                source:
                    Some(
                        IterSrc::Chars(text)
                        | IterSrc::Bytes(text)
                        | IterSrc::CharIndices(text)
                        | IterSrc::Lines(text),
                    ),
                ..
            } => [self.iterator_capture(text), None],
            LoopHead::Finite { source: Some(IterSrc::Split(text, separator)), .. } => {
                [self.split_capture(text, separator), self.split_capture(separator, text)]
            }
            _ => [None; 2],
        };
        let places = match kind {
            LoopHead::Finite { source: Some(_), .. } => self.iterator_places[&id].clone(),
            _ => Vec::new(),
        };
        self.live_loops.push(LoopTargets {
            id,
            span,
            head: BTreeSet::new(),
            exit: live.clone(),
            defer_base: self.enclosing_defers.len(),
            source,
            captures,
            places,
        });
        // At the fixed point, every continue sees the same set as a
        // fallthrough back edge. Breaks use the loop's exit instead.
        let mut head = BTreeSet::new();
        loop {
            let next = self.scan_loop_iteration(kind, body, &head, live);
            if next == head {
                break;
            }
            head = next;
        }
        self.report = report;
        if report {
            self.scan_loop_iteration(kind, body, &head, live);
        }
        self.live_loops.pop();
        *live = head;
    }

    fn scan_loop_iteration(
        &mut self,
        kind: LoopHead<'_>,
        body: &Block,
        head: &LiveSet,
        exit: &LiveSet,
    ) -> LiveSet {
        self.live_loops.last_mut().unwrap().head.clone_from(head);
        let mut before = head.clone();
        self.scan_live_block(body, &mut before);
        match kind {
            LoopHead::Infinite => {}
            LoopHead::While(cond) => {
                before.extend(exit.iter().copied());
                if !self.reported {
                    self.scan_live_result(cond, &mut before);
                }
            }
            LoopHead::Finite { var, index, .. } => {
                // Each iteration binds new locals; the source can also
                // be exhausted before entering the body.
                before.remove(&LiveUse::Local(var));
                if let Some(index) = index {
                    before.remove(&LiveUse::Local(index));
                }
                before.extend(exit.iter().copied());
                // A future step may read storage that the element does
                // not borrow, such as a split separator.
                let target = self.live_loops.last().unwrap();
                if target.source.is_some() {
                    before.insert(LiveUse::Iterator(target.id));
                }
            }
        }
        before
    }
}
