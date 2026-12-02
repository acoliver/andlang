//! Branching aggregate members and their capture continuations.

use super::*;

#[derive(Clone, Copy)]
enum Member<'b> {
    Expr(&'b Expr),
    AddressArg(&'b CallArg),
    Callee(LocalId, &'b Expr),
    Invoke(&'b Expr),
    BoxAddress(LocalId, Span),
    RefAddress(LocalId),
    Enter(&'b [Stmt], &'b Expr),
    Leave(&'b [Stmt]),
}

fn append_members<'b>(value: &'b Expr, members: &mut Vec<Member<'b>>) {
    // Inline constructors introduce no cleanup boundary. Their captures
    // must survive through the outer constructor's remaining members.
    match &value.kind {
        ExprKind::Tuple(values) | ExprKind::Array(values) => {
            for value in values {
                append_members(value, members);
            }
        }
        ExprKind::Struct(_, fields) | ExprKind::Variant(_, _, fields) => {
            for (_, value) in fields {
                append_members(value, members);
            }
        }
        // A nonempty repeat evaluates its operand once and retains its value.
        ExprKind::Repeat(operand, 1..) => append_members(operand, members),
        ExprKind::Block(Block { stmts, tail: Some(tail), .. }) => {
            append_block_members(stmts, tail, members);
        }
        _ => members.push(Member::Expr(value)),
    }
}

fn append_block_members<'b>(stmts: &'b [Stmt], tail: &'b Expr, members: &mut Vec<Member<'b>>) {
    if !stmts.is_empty() {
        members.push(Member::Enter(stmts, tail));
    }
    append_members(tail, members);
    if !stmts.is_empty() {
        members.push(Member::Leave(stmts));
    }
}

impl Analyzer<'_> {
    pub(super) fn collect_scoped_member_if<'b>(
        &self,
        cond: &'b Expr,
        then: &'b Block,
        otherwise: &'b Block,
        parts: &mut Vec<ResultPart<'b>>,
        scopes: &[&'b [Stmt]],
    ) -> Option<()> {
        if !normal(cond) {
            return None;
        }
        // Only one arm feeds the aggregate continuation. Its captures must
        // not become live on the other arm's jump edge.
        let (jump, survivor, exits_on_true) = if let Some(jump) = self.jump_arm(then, scopes) {
            (jump, otherwise, true)
        } else {
            (self.jump_arm(otherwise, scopes)?, then, false)
        };
        parts.push(ResultPart::ConditionalExit { cond, jump: Box::new(jump), exits_on_true });
        self.collect_member_block(survivor, parts, Some(scopes))
    }

    pub(super) fn collect_scoped_member_match<'b>(
        &self,
        scrutinee: &'b Expr,
        arms: &'b [crate::ir::Arm],
        parts: &mut Vec<ResultPart<'b>>,
        scopes: &[&'b [Stmt]],
    ) -> Option<()> {
        if !self.supports_match_guard(scrutinee) {
            return None;
        }
        let mut plan = self.match_jump_result(scrutinee, arms, scopes)?;
        let JumpResult::Match { arms, .. } = &mut plan else { return None };
        let mut survivor = None;
        for MatchJumpArm { arm, transfer } in arms {
            let MatchArmTransfer::Body { result, .. } = transfer else { continue };
            if !matches!(result, JumpResult::Exit(_)) {
                if survivor.replace(&arm.body).is_some() {
                    return None;
                }
                // The selected arm enters the capture sequence below, which
                // retains its result until the aggregate is consumed.
                *result = JumpResult::Parts(Vec::new());
            }
        }
        parts.push(ResultPart::Discard(Box::new(plan)));
        self.collect_result_parts(survivor?, parts, Some(scopes))
    }

    pub(super) fn split_aggregate_result<'b>(
        &self,
        value: &'b Expr,
        scopes: &[&'b [Stmt]],
    ) -> Option<JumpResult<'b>> {
        let mut members = Vec::new();
        append_members(value, &mut members);
        self.split_members(value.loc.span, &members, scopes)
    }

    pub(super) fn split_call_arguments<'b>(
        &self,
        call: &'b Expr,
        scopes: &[&'b [Stmt]],
    ) -> Option<JumpResult<'b>> {
        let mut members = Vec::new();
        let (ret, args) = match &call.kind {
            ExprKind::Call(id, args) | ExprKind::GenericCall(id, _, args) => (self.p.fns[*id].ret, args),
            ExprKind::CallValue(callee, args) => {
                let Ty::Fn(signature) = callee.ty else { return None };
                members.push(self.call_callee(callee)?);
                (self.p.fn_types[signature as usize].ret, args)
            }
            _ => return None,
        };
        if !scalar_call_result(ret) {
            return None;
        }
        let mut invokes_mutably = false;
        for arg in args {
            match arg {
                CallArg::Borrow(value) | CallArg::Take(value) if self.is_inline_call_value(value) => {
                    append_members(value, &mut members);
                }
                CallArg::Borrow(value)
                    if matches!(value.ty, Ty::Array(_))
                        && normal(value)
                        && self.direct_argument_borrow(arg).is_some() =>
                {
                    members.push(Member::AddressArg(arg));
                }
                CallArg::Mut(place, _)
                    if self.storage_root(place, false).is_some_and(|id| !self.alias[id]) =>
                {
                    // Evaluate indices in argument order, but check the
                    // exclusive use only at invocation.
                    for index in place_indices(place) {
                        append_members(index, &mut members);
                    }
                    invokes_mutably = true;
                }
                CallArg::Mut(place, loc) => {
                    let address = self.projected_mut_address(place, loc.span)?;
                    // The backend saves the address only after computing fixed-array bounds.
                    for index in place_indices(place) {
                        append_members(index, &mut members);
                    }
                    members.push(address);
                    invokes_mutably = true;
                }
                _ => return None,
            }
        }
        if invokes_mutably {
            members.push(Member::Invoke(call));
        }
        self.split_members(call.loc.span, &members, scopes)
    }

    fn projected_mut_address<'b>(&self, place: &Place, span: Span) -> Option<Member<'b>> {
        if let Some(alias) = self
            .definite_alias(place)
            .or_else(|| self.inline_alias_root(place).filter(|&id| self.alias_box_owner[id].is_some()))
        {
            return Some(Member::RefAddress(alias));
        }
        if let Some(owner) = self.box_address_owner(place) {
            return Some(Member::BoxAddress(owner, span));
        }
        let [Proj::Deref, rest @ ..] = place.path.as_slice() else { return None };
        if rest.iter().any(|proj| matches!(proj, Proj::Deref)) {
            return None;
        }
        self.stable_ref_projection(place).map(Member::RefAddress)
    }

    fn call_callee<'b>(&self, callee: &'b Expr) -> Option<Member<'b>> {
        match callee.kind {
            // An immutable function value may retain loans from its environment.
            ExprKind::Local(id)
                if !self.alias[id]
                    && matches!(
                        self.f.locals[id].kind,
                        LocalKind::Const | LocalKind::Param(ParamMode::Borrow | ParamMode::Take)
                    ) =>
            {
                Some(Member::Callee(id, callee))
            }
            ExprKind::FnRef(_) => Some(Member::Expr(callee)),
            _ => None,
        }
    }

    fn is_inline_call_value(&self, value: &Expr) -> bool {
        scalar(value.ty)
            || (self.scoped(value.ty)
                && self.p.is_copy(value.ty)
                && (matches!(value.kind, ExprKind::Tuple(_) | ExprKind::Struct(..) | ExprKind::Variant(..))
                    || (matches!(value.ty, Ty::Str | Ty::Slice(_))
                        && matches!(
                            value.kind,
                            ExprKind::If(..) | ExprKind::Match { .. } | ExprKind::Block(_)
                        ))))
    }

    fn split_members<'b>(
        &self,
        span: Span,
        members: &[Member<'b>],
        scopes: &[&'b [Stmt]],
    ) -> Option<JumpResult<'b>> {
        // Bound the CFG expansion when several members branch independently.
        let mut continuations = Some(64);
        let result = self.split_member(members.iter(), Vec::new(), scopes, &mut continuations);
        // A failed plan may fall back to a less precise scan. Exhaustion
        // cannot be allowed to turn that fallback into successful checking.
        if continuations.is_none() && self.aggregate_limit.get().is_none() {
            self.aggregate_limit.set(Some(span));
        }
        result
    }

    fn split_member<'b>(
        &self,
        mut rest: std::slice::Iter<'_, Member<'b>>,
        mut leading: Vec<ResultPart<'b>>,
        scopes: &[&'b [Stmt]],
        continuations: &mut Option<usize>,
    ) -> Option<JumpResult<'b>> {
        let mut scopes = scopes.to_vec();
        let first = loop {
            let member = rest.next()?;
            if let Some(exit) = self.terminal_member(member, &scopes) {
                leading.push(exit);
                return Some(JumpResult::Parts(leading));
            }
            if let Member::Expr(expr) = *member {
                if self.scoped(expr.ty) && matches!(expr.kind, ExprKind::If(..) | ExprKind::Match { .. }) {
                    break expr;
                }
            }
            self.collect_member(member, &mut leading, &mut scopes)?;
        };
        if let ExprKind::Match { scrutinee, arms, .. } = &first.kind {
            let mut plan = self.split_member_match(scrutinee, arms, rest, &scopes, continuations)?;
            let JumpResult::Match { leading: inputs, .. } = &mut plan else { return None };
            *inputs = leading;
            return Some(plan);
        }
        let ExprKind::If(cond, then, Some(otherwise)) = &first.kind else { return None };
        if !normal(cond) {
            return None;
        }
        // Specialize the aggregate suffix for each arm so only the selected
        // borrow is live; leading members are shared by both arms.
        let mut plan_arm = |block: &'b Block| {
            if let Some(jump) = self.jump_arm(block, &scopes) {
                return Some(CleanupArm::Jump(jump));
            }
            let mut members = Vec::new();
            append_block_members(&block.stmts, block.tail.as_deref()?, &mut members);
            members.extend_from_slice(rest.as_slice());
            let result = self.plan_member_suffix(members.iter(), Vec::new(), &scopes, continuations)?;
            Some(CleanupArm::ConditionalResult { prefix: &[], result })
        };
        let exit = ConditionalExit { prefix: &[], test: first, suffix: &[], tail: None, returns_arm: true };
        Some(JumpResult::Conditional {
            exit,
            cond,
            leading,
            arms: Box::new([plan_arm(then)?, plan_arm(otherwise)?]),
        })
    }

    fn split_member_match<'b>(
        &self,
        scrutinee: &'b Expr,
        arms: &'b [crate::ir::Arm],
        rest: std::slice::Iter<'_, Member<'b>>,
        scopes: &[&'b [Stmt]],
        continuations: &mut Option<usize>,
    ) -> Option<JumpResult<'b>> {
        if !self.supports_match_guard(scrutinee) {
            return None;
        }
        let mut plan = self.match_jump_result(scrutinee, arms, scopes)?;
        let JumpResult::Match { arms, .. } = &mut plan else { return None };
        for MatchJumpArm { arm, transfer } in arms {
            // A terminal guard bypasses both the arm body and the aggregate suffix.
            if matches!(transfer, MatchArmTransfer::GuardExit(_)) {
                continue;
            }
            let MatchArmTransfer::Body { result, .. } = transfer else {
                return None;
            };
            if !matches!(result, JumpResult::Exit(_)) {
                let mut members = Vec::new();
                append_members(&arm.body, &mut members);
                members.extend_from_slice(rest.as_slice());
                *result = self.plan_member_suffix(members.iter(), Vec::new(), scopes, continuations)?;
            }
        }
        Some(plan)
    }

    fn plan_member_suffix<'b>(
        &self,
        mut rest: std::slice::Iter<'_, Member<'b>>,
        mut parts: Vec<ResultPart<'b>>,
        scopes: &[&'b [Stmt]],
        continuations: &mut Option<usize>,
    ) -> Option<JumpResult<'b>> {
        *continuations = continuations.and_then(|remaining| remaining.checked_sub(1));
        (*continuations)?;
        let mut scopes = scopes.to_vec();
        loop {
            let remaining = rest.clone();
            let Some(member) = rest.next() else { return Some(JumpResult::Parts(parts)) };
            if let Some(exit) = self.terminal_member(member, &scopes) {
                parts.push(exit);
                return Some(JumpResult::Parts(parts));
            }
            let len = parts.len();
            if self.collect_member(member, &mut parts, &mut scopes).is_none() {
                parts.truncate(len);
                // This member needs its own continuations. Captures already
                // made by the selected outer arm lead the new split.
                return self.split_member(remaining, parts, &scopes, continuations);
            }
        }
    }

    fn terminal_member<'b>(&self, member: &Member<'b>, scopes: &[&'b [Stmt]]) -> Option<ResultPart<'b>> {
        let Member::Expr(expr) = *member else { return None };
        if let ExprKind::Match { scrutinee, arms, .. } = &expr.kind {
            if normal(expr) {
                return None;
            }
            let plan = self.match_jump_result(scrutinee, arms, scopes)?;
            let JumpResult::Match { arms, .. } = &plan else { return None };
            return arms
                .iter()
                .all(|arm| match &arm.transfer {
                    MatchArmTransfer::GuardExit(_) => true,
                    MatchArmTransfer::Body { result, .. } => matches!(result, JumpResult::Exit(_)),
                })
                .then(|| ResultPart::Discard(Box::new(plan)));
        }
        let jump = match &expr.kind {
            ExprKind::Block(block) => self.jump_arm(block, scopes),
            _ if cleanup_jump(expr).is_some() || (matches!(expr.kind, ExprKind::If(..)) && !normal(expr)) => {
                self.terminal_jump(expr, scopes, scopes.len())
            }
            _ => None,
        }?;
        // The jump uses its destination's loans, not the unfinished aggregate.
        Some(ResultPart::Discard(Box::new(JumpResult::Exit(Box::new(jump)))))
    }

    fn collect_member<'b>(
        &self,
        member: &Member<'b>,
        parts: &mut Vec<ResultPart<'b>>,
        scopes: &mut Vec<&'b [Stmt]>,
    ) -> Option<()> {
        match *member {
            Member::Expr(expr) => self.collect_result_parts(expr, parts, Some(scopes))?,
            Member::AddressArg(arg) => {
                let (owner, place, value, source) = self.direct_argument_borrow(arg)?;
                parts.push(ResultPart::Captured { owner, place, value, source });
            }
            Member::Callee(id, expr) => parts.push(ResultPart::Stable(id, expr)),
            Member::BoxAddress(owner, span) => parts.push(ResultPart::BoxAddress(owner, span)),
            Member::RefAddress(id) => parts.push(ResultPart::RefAddress(id)),
            Member::Invoke(call) => parts.push(ResultPart::Invoke(call)),
            Member::Enter(stmts, tail) => {
                if falls_through(stmts, None) {
                    parts.push(ResultPart::Prefix(stmts, tail));
                } else {
                    let exits = self.statement_exits(stmts, scopes)?;
                    parts.push(ResultPart::ExitingPrefix(SequencePrefix { stmts, exits }, tail));
                }
                scopes.push(stmts);
            }
            Member::Leave(stmts) => {
                scopes.pop();
                if defers(stmts).next().is_some() {
                    parts.push(ResultPart::Cleanup(stmts));
                }
            }
        }
        Some(())
    }
}
