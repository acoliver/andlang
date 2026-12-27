//! Cleanup transfers for values carried by jumps.

mod cfg;
mod members;

pub(super) use cfg::result_input;

use super::*;

pub(super) struct MatchJumpArm<'b> {
    arm: &'b crate::ir::Arm,
    transfer: MatchArmTransfer<'b>,
}

enum MatchArmTransfer<'b> {
    Body { result: JumpResult<'b>, guard_plan: GuardPlan<'b> },
    GuardExit(JumpArm<'b>),
}

enum GuardPlan<'b> {
    Plain,
    Block(ForwardedResult<'b>),
    Conditional(Box<MixedArm<'b>>),
    Structured(Box<JumpResult<'b>>),
}

type IndexedInputs<'b> = Vec<(&'b Expr, Option<JumpResult<'b>>)>;

pub(super) struct AssignmentExit<'b> {
    place: &'b Place,
    span: Span,
    value: AssignmentValue<'b>,
    indices: IndexedInputs<'b>,
    reaches_store: bool,
}

enum AssignmentValue<'b> {
    Result(JumpResult<'b>),
    Match(&'b Expr, Vec<ResultPart<'b>>, Vec<AssignmentMatchArm<'b>>),
    Branch(Box<AssignmentStoreBranch<'b>>),
    Forwarded {
        scopes: Vec<&'b [Stmt]>,
        prefixes: Vec<SequencePrefix<'b>>,
        input: Option<&'b Expr>,
        result: Box<AssignmentExit<'b>>,
    },
    Retained(Vec<ResultPart<'b>>, CapturePrefix<'b>),
}

enum CapturePrefix<'b> {
    None,
    Mixed(Box<MixedPlan<'b>>, Vec<&'b [Stmt]>),
    Forwarded { scopes: Vec<&'b [Stmt]>, prefixes: Vec<SequencePrefix<'b>>, tail: Option<&'b Expr> },
}

struct AssignmentMatchArm<'b> {
    arm: &'b crate::ir::Arm,
    guard_plan: Option<GuardPlan<'b>>,
    transfer: AssignmentMatchTransfer<'b>,
}

enum AssignmentMatchTransfer<'b> {
    Exit(Box<JumpArm<'b>>),
    Store(AssignmentExit<'b>),
}

struct AssignmentStoreBranch<'b> {
    cond: &'b Expr,
    leading: Vec<ResultPart<'b>>,
    prefixes: Vec<SequencePrefix<'b>>,
    then_arm: AssignmentMatchTransfer<'b>,
    else_arm: AssignmentMatchTransfer<'b>,
}

fn retained_arm_capture(result: JumpResult<'_>) -> Option<(Vec<ResultPart<'_>>, CapturePrefix<'_>)> {
    match result {
        JumpResult::Parts(parts) => Some((parts, CapturePrefix::None)),
        JumpResult::Forwarded(plan) => {
            let ForwardedResult { mut scopes, prefixes, result, tail } = plan;
            let JumpResult::Parts(parts) = *result else { return None };
            // Only the arm-local scopes unwind before the target.
            let scopes = scopes.split_off(scopes.len() - prefixes.len());
            Some((parts, CapturePrefix::Forwarded { scopes, prefixes, tail }))
        }
        _ => None,
    }
}

fn supports_store_branches(arms: [&CleanupArm<'_>; 2]) -> bool {
    arms.into_iter().all(|arm| match arm {
        CleanupArm::Jump(_)
        | CleanupArm::ArmResult { .. }
        | CleanupArm::ConditionalResult { .. }
        | CleanupArm::BorrowedSequence(_)
        | CleanupArm::MixedResult(..) => true,
        CleanupArm::ForwardedResult(plan) => {
            matches!(
                *plan.result,
                JumpResult::Parts(_) | JumpResult::Match { .. } | JumpResult::Conditional { .. }
            )
        }
        _ => false,
    })
}

fn retained_store_arm<'b>(
    arm: CleanupArm<'b>,
    mut scopes: Vec<&'b [Stmt]>,
) -> Option<(Vec<ResultPart<'b>>, CapturePrefix<'b>)> {
    let (parts, prefixes, tail) = match arm {
        CleanupArm::ArmResult { block, result } => {
            scopes.push(&block.stmts);
            let prefix = SequencePrefix { stmts: &block.stmts, exits: Vec::new() };
            (result, vec![prefix], block.tail.as_deref())
        }
        CleanupArm::ForwardedResult(plan) => {
            let ForwardedResult { scopes: active, prefixes, result, tail } = plan;
            let JumpResult::Parts(parts) = *result else { return None };
            // The caller supplies enclosing RHS cleanup; add only this arm's scopes.
            scopes.extend_from_slice(&active[active.len() - prefixes.len()..]);
            (parts, prefixes, tail)
        }
        CleanupArm::MixedResult(plan, parts) => return Some((parts, CapturePrefix::Mixed(plan, scopes))),
        _ => return None,
    };
    Some((parts, CapturePrefix::Forwarded { scopes, prefixes, tail }))
}

pub(super) fn is_aggregate_constructor(expr: &Expr) -> bool {
    matches!(
        expr.kind,
        ExprKind::Tuple(_)
            | ExprKind::Array(_)
            | ExprKind::Struct(..)
            | ExprKind::Variant(..)
            | ExprKind::Repeat(..)
    )
}

pub(super) fn is_forwarded_scoped_tail(expr: &Expr) -> bool {
    matches!(expr.kind, ExprKind::Block(_) | ExprKind::Match { .. }) || is_aggregate_constructor(expr)
}

pub(super) fn is_exiting_aggregate(expr: &Expr) -> bool {
    is_aggregate_constructor(expr) && !normal(expr)
}

pub(super) fn is_exiting_call(expr: &Expr) -> bool {
    matches!(expr.kind, ExprKind::Call(..) | ExprKind::GenericCall(..) | ExprKind::CallValue(..))
        && !normal(expr)
}

pub(super) fn parts_have_exits(parts: &[ResultPart<'_>]) -> bool {
    parts.iter().any(|part| {
        matches!(
            part,
            ResultPart::Discard(_) | ResultPart::ExitingPrefix(..) | ResultPart::ConditionalExit { .. }
        )
    })
}

pub(in crate::borrow::live) fn input_completes(input: &Expr) -> bool {
    input.ty != Ty::Never && cleanup_jump(input).is_none()
}

pub(super) struct ReferenceExit<'b> {
    id: LocalId,
    place: &'b Place,
    indices: IndexedInputs<'b>,
}

fn exiting_input_witness<'b>(plan: &JumpResult<'b>) -> Option<&'b Expr> {
    match plan {
        // These direct jumps own no statement prefixes.
        JumpResult::Exit(jump) => cfg::jump_input(jump),
        _ => result_input(plan, None),
    }
}

impl Analyzer<'_> {
    pub(super) fn collect_result_parts<'b>(
        &self,
        value: &'b Expr,
        parts: &mut Vec<ResultPart<'b>>,
        active: Option<&[&'b [Stmt]]>,
    ) -> Option<()> {
        if let Some(scopes) = active.filter(|_| self.scoped(value.ty) && !normal(value)) {
            match &value.kind {
                ExprKind::If(cond, then, Some(otherwise)) => {
                    return self.collect_scoped_member_if(cond, then, otherwise, parts, scopes);
                }
                ExprKind::Match { scrutinee, arms, .. } => {
                    return self.collect_scoped_member_match(scrutinee, arms, parts, scopes);
                }
                _ => {}
            }
        }
        if let Some(scopes) = active.filter(|_| {
            matches!(value.kind, ExprKind::If(..) | ExprKind::Match { .. })
                && !self.scoped(value.ty)
                && !normal(value)
        }) {
            // An unscoped member contributes no loan to the aggregate, but
            // its exit still needs to unwind the enclosing scopes.
            parts.push(ResultPart::Discard(Box::new(self.exiting_input_result(value, scopes)?)));
            return Some(());
        }
        if active.is_some()
            && !normal(value)
            && !matches!(value.kind, ExprKind::Block(_))
            && !is_aggregate_constructor(value)
        {
            return None;
        }
        if (!self.scoped(value.ty) && (active.is_none() || normal(value)))
            || matches!(value.kind, ExprKind::Str(_) | ExprKind::FnRef(_))
            || self.is_inline_static_projection(value)
        {
            parts.push(ResultPart::Plain(value));
        } else if let Some((owner, place)) = self.referenced_view_backing(value) {
            parts.push(ResultPart::ReferencedView { owner, place, value });
        } else if let Some(id) = self.retained_result_local(value).filter(|_| !matches!(value.ty, Ty::Fn(_)))
        {
            parts.push(ResultPart::Stable(id, value));
        } else if let Some((owner, place, value, source)) = self.direct_value_borrow(value) {
            parts.push(ResultPart::Captured { owner, place, value, source });
        } else if self.projected_copy(value).is_some()
            || matches!(value.kind, ExprKind::Local(id) if self.mutable_descriptor(id))
            || matches!(value.kind, ExprKind::Call(..) | ExprKind::GenericCall(..) | ExprKind::CallValue(..))
        {
            // Evaluate once, then keep every possible result place across cleanup or target indices.
            let mut places = Vec::new();
            self.collect_initializer_places(value, &mut places);
            parts.push(ResultPart::Plain(value));
            for place in places {
                if let Some(owner) = self.owned_storage_root(&place) {
                    parts.push(ResultPart::Held(owner, place, value.loc.span));
                }
            }
        } else {
            // Constructors evaluate their members in written order.
            match &value.kind {
                ExprKind::Block(block) => self.collect_member_block(block, parts, active)?,
                ExprKind::Tuple(values) | ExprKind::Array(values) => {
                    values.iter().try_for_each(|v| self.collect_result_parts(v, parts, active))?;
                }
                ExprKind::Struct(_, fields) | ExprKind::Variant(_, _, fields) => {
                    fields.iter().try_for_each(|(_, v)| self.collect_result_parts(v, parts, active))?;
                }
                ExprKind::Repeat(operand, 0) => {
                    if let Some(scopes) = active.filter(|_| !normal(operand)) {
                        // Keep the operand live through its own cleanup, not through the store.
                        let plan = self.exiting_input_result(operand, scopes)?;
                        parts.push(ResultPart::Discard(Box::new(plan)));
                    } else {
                        parts.push(ResultPart::Plain(operand));
                    }
                }
                ExprKind::Repeat(operand, _) => self.collect_result_parts(operand, parts, active)?,
                _ => return None,
            }
        }
        Some(())
    }

    fn collect_member_block<'b>(
        &self,
        block: &'b Block,
        parts: &mut Vec<ResultPart<'b>>,
        active: Option<&[&'b [Stmt]]>,
    ) -> Option<()> {
        let tail = block.tail.as_deref()?;
        let prefix = block.stmts.as_slice();
        if !falls_through(prefix, None) {
            let exits = self.statement_exits(prefix, active?)?;
            parts.push(ResultPart::ExitingPrefix(SequencePrefix { stmts: prefix, exits }, tail));
        } else if !prefix.is_empty() {
            parts.push(ResultPart::Prefix(prefix, tail));
        }
        let scopes = active.map(|active| active.iter().copied().chain([prefix]).collect::<Vec<_>>());
        self.collect_result_parts(tail, parts, scopes.as_deref())?;
        if defers(prefix).next().is_some() {
            parts.push(ResultPart::Cleanup(prefix));
        }
        Some(())
    }

    pub(super) fn is_inline_static_projection(&self, mut value: &Expr) -> bool {
        loop {
            value = match &value.kind {
                ExprKind::Field(base, field) if self.static_ref(base.ty, *field) => return true,
                ExprKind::Field(base, _) => base,
                ExprKind::Index(base, _) if matches!(base.ty, Ty::Array(_) | Ty::Slice(_)) => base,
                ExprKind::Slice { base, .. } if matches!(base.ty, Ty::Array(_) | Ty::Slice(_) | Ty::Str) => {
                    base
                }
                ExprKind::Static(_) | ExprKind::Str(_) => return true,
                // Do not follow references or pointers into other storage.
                _ => return false,
            };
        }
    }

    pub(super) fn retained_result_local(&self, value: &Expr) -> Option<LocalId> {
        if let Some(id) = self.retained_view_local(value) {
            return Some(id);
        }
        let place = place_of(value)?;
        let Root::Local(id) = place.root else { return None };
        if place.path.is_empty() {
            return None;
        }
        let local = &self.f.locals[id];
        if self.alias[id] || local.kind != LocalKind::Const || !self.p.is_copy(local.ty) {
            return None;
        }
        // Aggregate origins are not field-sensitive. Each step must follow
        // the only member that can carry non-static borrows. An index must
        // also have no evaluation effects before it selects that member.
        let mut ty = local.ty;
        for projection in &place.path {
            match (projection, ty) {
                (Proj::Field(field), _) if self.is_sole_borrowing_field(ty, *field as usize) => {}
                (Proj::Index(index, _), Ty::Array(array))
                    if matches!(index.kind, ExprKind::Int(0)) && self.p.arrays[array as usize].1 == 1 => {}
                _ => return None,
            }
            ty = self.p.proj_ty(ty, projection);
        }
        Some(id)
    }

    fn is_sole_borrowing_field(&self, ty: Ty, field: usize) -> bool {
        match ty {
            Ty::Struct(record) => {
                let fields = &self.p.structs[record as usize].fields;
                let mut borrowed = fields
                    .iter()
                    .enumerate()
                    .filter_map(|(i, f)| (!f.static_ref && self.scoped(f.ty)).then_some(i));
                borrowed.next() == Some(field) && borrowed.next().is_none()
            }
            Ty::Tuple(tuple) => {
                let fields = &self.p.tuples[tuple as usize];
                let mut borrowed =
                    fields.iter().enumerate().filter_map(|(i, &ty)| self.scoped(ty).then_some(i));
                borrowed.next() == Some(field) && borrowed.next().is_none()
            }
            _ => false,
        }
    }

    pub(super) fn scan_jump_result(
        &mut self,
        result: JumpResult<'_>,
        scopes: &[&[Stmt]],
        live: &mut LiveSet,
    ) {
        match result {
            JumpResult::Parts(parts) if !parts_have_exits(&parts) => {
                self.scan_result_and_cleanup(parts, scopes.iter().copied(), None, live);
            }
            result => self.scan_result_cfg(result, scopes, &[], live),
        }
    }

    pub(super) fn jump_result<'b>(
        &self,
        operand: Option<&'b Expr>,
        scopes: &[&'b [Stmt]],
    ) -> Option<JumpResult<'b>> {
        match operand {
            Some(Expr { kind: ExprKind::Block(block), ty, .. }) if self.scoped(*ty) => {
                if let Some(plan) = self.borrowed_sequence(block, scopes) {
                    return Some(JumpResult::BorrowedSequence(Box::new(plan)));
                }
                self.forwarded_result(block, scopes).map(JumpResult::Forwarded)
            }
            Some(value @ Expr { kind: ExprKind::Block(block), .. }) if !normal(value) => {
                self.forwarded_result(block, scopes).map(JumpResult::Forwarded)
            }
            Some(value @ Expr { kind: ExprKind::If(..), .. }) if self.scoped(value.ty) || !normal(value) => {
                self.conditional_jump_result(value, scopes)
            }
            Some(value @ Expr { kind: ExprKind::Match { scrutinee, arms, .. }, .. })
                if self.scoped(value.ty) || !normal(value) =>
            {
                self.match_jump_result(scrutinee, arms, scopes)
            }
            Some(value) if is_aggregate_constructor(value) => self
                .aggregate_exit_parts(value, scopes)
                .map(JumpResult::Parts)
                .or_else(|| self.split_aggregate_result(value, scopes)),
            Some(value) if is_exiting_call(value) => {
                // The invocation consumes its argument loans before the scalar result unwinds.
                let call = self.split_call_arguments(value, scopes)?;
                Some(JumpResult::Parts(vec![ResultPart::Discard(Box::new(call))]))
            }
            _ if operand.is_none_or(normal) => self.cleanup_result(operand).map(JumpResult::Parts),
            _ => None,
        }
    }

    pub(super) fn statement_exits<'b>(
        &self,
        stmts: &'b [Stmt],
        inherited: &[&'b [Stmt]],
    ) -> Option<Vec<StatementExit<'b>>> {
        let mut exits = Vec::new();
        // Validate each prefix before using it as an enclosing cleanup scope.
        for (index, stmt) in stmts.iter().enumerate() {
            // A loop handles its jumps in the loop scan, with
            // destination facts and the registered statement prefix in scope.
            if matches!(stmt, Stmt::Expr(expr) | Stmt::Let(_, Some(expr)) if matches!(
                expr.kind,
                ExprKind::Loop(..) | ExprKind::While(..) | ExprKind::For { .. } | ExprKind::ForEach { .. }
            )) {
                continue;
            }
            if !falls_through(std::slice::from_ref(stmt), None) {
                let prefix = &stmts[..index];
                exits.push(match stmt {
                    Stmt::Expr(test) => self.nonterminal_statement_exit(prefix, test, inherited)?,
                    Stmt::Let(id, Some(init)) => {
                        self.initializer_statement_exit(prefix, *id, init, inherited)?
                    }
                    Stmt::LetRef(id, place) => {
                        self.reference_statement_exit(prefix, *id, place, inherited)?
                    }
                    Stmt::Assign(..) | Stmt::CompoundAssign(..) => {
                        self.assignment_statement_exit(prefix, stmt, inherited)?
                    }
                    _ => return None,
                });
            }
        }
        Some(exits)
    }

    fn assignment_statement_exit<'b>(
        &self,
        prefix: &'b [Stmt],
        stmt: &'b Stmt,
        inherited: &[&'b [Stmt]],
    ) -> Option<StatementExit<'b>> {
        let (place, value, span) = match stmt {
            Stmt::Assign(place, value) => (place, value, value.loc.span),
            Stmt::CompoundAssign(place, _, value, loc) => (place, value, loc.span),
            _ => return None,
        };
        // Inline fields have no target expressions between RHS cleanup and the store.
        let immediate_store = place.path.iter().all(|proj| matches!(proj, Proj::Field(_)));
        if self.scoped(value.ty) && !self.supports_retained_store(stmt, place, value.ty) {
            return None;
        }
        let scopes: Vec<_> = inherited.iter().copied().chain([prefix]).collect();
        let split_rhs = !immediate_store
            && self.scoped(value.ty)
            && matches!(value.kind, ExprKind::Block(_) | ExprKind::If(..) | ExprKind::Match { .. });
        let parts = (normal(value) && !split_rhs).then(|| self.cleanup_result(Some(value))).flatten();
        let (plan, input) = if let Some(parts) = parts {
            let plan = if self.scoped(value.ty) {
                AssignmentValue::Retained(parts, CapturePrefix::None)
            } else {
                AssignmentValue::Result(JumpResult::Parts(parts))
            };
            (plan, Some(value))
        } else if self.scoped(value.ty) && (!immediate_store || is_aggregate_constructor(value)) {
            if let ExprKind::Match { scrutinee, arms, .. } = &value.kind {
                let arms = self.retained_match_assignment(scrutinee, arms, place, span, &scopes)?;
                (AssignmentValue::Match(scrutinee, Vec::new(), arms), Some(scrutinee.as_ref()))
            } else {
                let result = self.forwardable_result(value, &scopes)?;
                let input = exiting_input_witness(&result);
                let AssignmentMatchTransfer::Store(plan) =
                    self.retained_assignment_transfer(result, place, span, &scopes)?
                else {
                    return None;
                };
                return Some(StatementExit {
                    index: prefix.len(),
                    input,
                    kind: StatementExitKind::Assign(Box::new(plan)),
                });
            }
        } else if is_aggregate_constructor(value) {
            (AssignmentValue::Retained(self.aggregate_exit_parts(value, &scopes)?, CapturePrefix::None), None)
        } else {
            let plan = self.exiting_input_result(value, &scopes)?;
            let input = exiting_input_witness(&plan);
            (AssignmentValue::Result(plan), input)
        };
        let indices = if input_completes(value) && !matches!(plan, AssignmentValue::Match(..)) {
            self.plan_index_inputs(place, &scopes)?
        } else {
            Vec::new()
        };
        let reaches_store = input_completes(value) && indices.iter().all(|(index, _)| input_completes(index));
        Some(StatementExit {
            index: prefix.len(),
            input,
            kind: StatementExitKind::Assign(Box::new(AssignmentExit {
                place,
                span,
                value: plan,
                indices,
                reaches_store,
            })),
        })
    }

    fn supports_retained_store(&self, stmt: &Stmt, place: &Place, ty: Ty) -> bool {
        let view_rhs = matches!(
            ty,
            Ty::Str | Ty::Slice(_) | Ty::Ref(_) | Ty::Tuple(_) | Ty::Struct(_) | Ty::Array(_) | Ty::Enum(_)
        ) && self.p.is_copy(ty)
            && matches!(stmt, Stmt::Assign(..));
        let local_view_store = view_rhs
            && matches!(place.root, Root::Local(id) if self.f.locals[id].kind == LocalKind::Var && !self.alias[id]);
        local_view_store
            || view_rhs
                && self.inline_alias_root(place).is_some_and(|id| {
                    self.f.locals[id].kind == LocalKind::Ref(true) && self.alias_storage[id].is_some()
                })
    }

    fn forwardable_result<'b>(&self, value: &'b Expr, scopes: &[&'b [Stmt]]) -> Option<JumpResult<'b>> {
        self.jump_result(Some(value), scopes).or_else(|| {
            // An exit can skip a later registration even when no defer
            // is active while the RHS is evaluated.
            let ExprKind::Block(block) = &value.kind else { return None };
            self.forwarded_result_plan(block, scopes, false).map(JumpResult::Forwarded)
        })
    }

    fn retained_match_assignment<'b>(
        &self,
        scrutinee: &'b Expr,
        arms: &'b [crate::ir::Arm],
        place: &'b Place,
        span: Span,
        scopes: &[&'b [Stmt]],
    ) -> Option<Vec<AssignmentMatchArm<'b>>> {
        let JumpResult::Match { arms, .. } = self.match_jump_result(scrutinee, arms, scopes)? else {
            return None;
        };
        self.retained_match_arms(scrutinee, arms, place, span, scopes)
    }

    fn retained_match_arms<'b>(
        &self,
        scrutinee: &'b Expr,
        arms: Vec<MatchJumpArm<'b>>,
        place: &'b Place,
        span: Span,
        scopes: &[&'b [Stmt]],
    ) -> Option<Vec<AssignmentMatchArm<'b>>> {
        // A retained match must be able to revisit later patterns without
        // tracking a borrow of its scrutinee across arm evaluation.
        if !self.supports_match_guard(scrutinee) {
            return None;
        }
        arms.into_iter()
            .map(|MatchJumpArm { arm, transfer }| {
                let (result, guard_plan) = match transfer {
                    MatchArmTransfer::GuardExit(jump) => {
                        return Some(AssignmentMatchArm {
                            arm,
                            guard_plan: None,
                            transfer: AssignmentMatchTransfer::Exit(Box::new(jump)),
                        });
                    }
                    MatchArmTransfer::Body { result, guard_plan } => (result, guard_plan),
                };
                let transfer = self.retained_assignment_transfer(result, place, span, scopes)?;
                Some(AssignmentMatchArm { arm, guard_plan: Some(guard_plan), transfer })
            })
            .collect()
    }

    fn retained_assignment_transfer<'b>(
        &self,
        result: JumpResult<'b>,
        place: &'b Place,
        span: Span,
        scopes: &[&'b [Stmt]],
    ) -> Option<AssignmentMatchTransfer<'b>> {
        let store = |parts, prefix| {
            let indices = self.plan_index_inputs(place, scopes)?;
            let reaches_store = indices.iter().all(|(index, _)| input_completes(index));
            Some(AssignmentExit {
                place,
                span,
                value: AssignmentValue::Retained(parts, prefix),
                indices,
                reaches_store,
            })
        };
        let (cond, leading, prefixes, local, arms) = match result {
            JumpResult::Exit(jump) => return Some(AssignmentMatchTransfer::Exit(jump)),
            JumpResult::Match { scrutinee, leading, arms } => {
                let arms = self.retained_match_arms(scrutinee, arms, place, span, scopes)?;
                return Some(AssignmentMatchTransfer::Store(AssignmentExit {
                    place,
                    span,
                    value: AssignmentValue::Match(scrutinee, leading, arms),
                    indices: Vec::new(),
                    reaches_store: false,
                }));
            }
            JumpResult::Forwarded(plan)
                if matches!(*plan.result, JumpResult::Match { .. } | JumpResult::Conditional { .. }) =>
            {
                return self.retained_forwarded_assignment(plan, place, span, scopes, Vec::new());
            }
            JumpResult::Conditional { cond, leading, arms, .. }
                if supports_store_branches([&arms[0], &arms[1]]) =>
            {
                (cond, leading, Vec::new(), Vec::new(), *arms)
            }
            JumpResult::BorrowedSequence(plan)
                if supports_store_branches([&plan.terminal.then_arm, &plan.terminal.else_arm]) =>
            {
                let BorrowedSequence { scopes: active, mut wrappers, prefix, terminal, exits, .. } = *plan;
                let mut local = active[active.len() - wrappers.len()..].to_vec();
                local.push(prefix);
                wrappers.push(SequencePrefix { stmts: prefix, exits });
                (terminal.cond, Vec::new(), wrappers, local, [terminal.then_arm, terminal.else_arm])
            }
            result => {
                let (parts, prefix) = retained_arm_capture(result)?;
                return Some(AssignmentMatchTransfer::Store(store(parts, prefix)?));
            }
        };
        let arm_transfer = |arm| self.retained_store_branch(arm, place, span, scopes, &local, &store);
        let [then_arm, else_arm] = arms;
        let branch = Box::new(AssignmentStoreBranch {
            cond,
            leading,
            prefixes,
            then_arm: arm_transfer(then_arm)?,
            else_arm: arm_transfer(else_arm)?,
        });
        Some(AssignmentMatchTransfer::Store(AssignmentExit {
            place,
            span,
            value: AssignmentValue::Branch(branch),
            indices: Vec::new(),
            reaches_store: false,
        }))
    }

    fn retained_store_branch<'b>(
        &self,
        arm: CleanupArm<'b>,
        place: &'b Place,
        span: Span,
        scopes: &[&'b [Stmt]],
        local: &[&'b [Stmt]],
        store: &impl Fn(Vec<ResultPart<'b>>, CapturePrefix<'b>) -> Option<AssignmentExit<'b>>,
    ) -> Option<AssignmentMatchTransfer<'b>> {
        let plan = match arm {
            CleanupArm::Jump(jump) => return Some(AssignmentMatchTransfer::Exit(Box::new(jump))),
            CleanupArm::ConditionalResult { prefix, result } => ForwardedResult {
                scopes: vec![prefix],
                prefixes: vec![SequencePrefix { stmts: prefix, exits: Vec::new() }],
                result: Box::new(result),
                tail: None,
            },
            CleanupArm::BorrowedSequence(plan) => ForwardedResult {
                scopes: Vec::new(),
                prefixes: Vec::new(),
                result: Box::new(JumpResult::BorrowedSequence(plan)),
                tail: None,
            },
            CleanupArm::ForwardedResult(plan)
                if matches!(*plan.result, JumpResult::Match { .. } | JumpResult::Conditional { .. }) =>
            {
                plan
            }
            arm => {
                let (parts, prefix) = retained_store_arm(arm, local.to_vec())?;
                return store(parts, prefix).map(AssignmentMatchTransfer::Store);
            }
        };
        self.retained_forwarded_assignment(plan, place, span, scopes, local.to_vec())
    }

    fn retained_forwarded_assignment<'b>(
        &self,
        plan: ForwardedResult<'b>,
        place: &'b Place,
        span: Span,
        scopes: &[&'b [Stmt]],
        mut local: Vec<&'b [Stmt]>,
    ) -> Option<AssignmentMatchTransfer<'b>> {
        let input = result_input(&plan.result, plan.tail);
        let ForwardedResult { scopes: active, prefixes, result, .. } = plan;
        let AssignmentMatchTransfer::Store(result) =
            self.retained_assignment_transfer(*result, place, span, scopes)?
        else {
            return None;
        };
        local.extend_from_slice(&active[active.len() - prefixes.len()..]);
        Some(AssignmentMatchTransfer::Store(AssignmentExit {
            place,
            span,
            value: AssignmentValue::Forwarded { scopes: local, prefixes, input, result: Box::new(result) },
            indices: Vec::new(),
            reaches_store: false,
        }))
    }

    fn aggregate_exit_parts<'b>(
        &self,
        value: &'b Expr,
        scopes: &[&'b [Stmt]],
    ) -> Option<Vec<ResultPart<'b>>> {
        let mut parts = Vec::new();
        self.collect_result_parts(value, &mut parts, Some(scopes))?;
        Some(parts)
    }

    pub(super) fn initializer_statement_exit<'b>(
        &self,
        prefix: &'b [Stmt],
        id: LocalId,
        init: &'b Expr,
        inherited: &[&'b [Stmt]],
    ) -> Option<StatementExit<'b>> {
        let scopes: Vec<_> = inherited.iter().copied().chain([prefix]).collect();
        let plan = self.exiting_input_result(init, &scopes)?;
        Some(StatementExit {
            index: prefix.len(),
            input: exiting_input_witness(&plan),
            kind: StatementExitKind::Initialize(id, Box::new(plan)),
        })
    }

    fn exiting_input_result<'b>(&self, input: &'b Expr, scopes: &[&'b [Stmt]]) -> Option<JumpResult<'b>> {
        if cleanup_jump(input).is_some() {
            return Some(JumpResult::Exit(Box::new(self.terminal_jump(input, scopes, scopes.len())?)));
        }
        self.structured_statement_result(input, scopes)
    }

    pub(super) fn reference_statement_exit<'b>(
        &self,
        prefix: &'b [Stmt],
        id: LocalId,
        place: &'b Place,
        inherited: &[&'b [Stmt]],
    ) -> Option<StatementExit<'b>> {
        let scopes: Vec<_> = inherited.iter().copied().chain([prefix]).collect();
        let indices = self.plan_index_inputs(place, &scopes)?;
        let input = first_reference_index(place).and_then(|_| {
            let (index, result) = indices.first()?;
            result.as_ref().map_or(Some(*index), exiting_input_witness)
        });
        Some(StatementExit {
            index: prefix.len(),
            input,
            kind: StatementExitKind::Reference(Box::new(ReferenceExit { id, place, indices })),
        })
    }

    fn plan_index_inputs<'b>(&self, place: &'b Place, scopes: &[&'b [Stmt]]) -> Option<IndexedInputs<'b>> {
        let mut indices = Vec::new();
        for index in place_indices(place) {
            let result = if normal(index) { None } else { Some(self.exiting_input_result(index, scopes)?) };
            indices.push((index, result));
            // An unreachable index must not prevent analysis of an earlier jump.
            if !input_completes(index) {
                break;
            }
        }
        Some(indices)
    }

    pub(super) fn structured_statement_result<'b>(
        &self,
        test: &'b Expr,
        scopes: &[&'b [Stmt]],
    ) -> Option<JumpResult<'b>> {
        let mut plan = match &test.kind {
            // Exits can bypass defers registered after this statement, even
            // when the block itself has no active cleanup.
            ExprKind::Block(block) => {
                JumpResult::Forwarded(self.forwarded_result_plan(block, scopes, false)?)
            }
            _ => self.jump_result(Some(test), scopes)?,
        };
        Self::localize_statement_arm_result(&mut plan, scopes.len()).then_some(plan)
    }

    fn localize_statement_match_fallthrough(plan: &mut JumpResult<'_>, inherited: usize) -> bool {
        let JumpResult::Match { arms, .. } = plan else { return false };
        arms.iter_mut().all(|arm| match &mut arm.transfer {
            MatchArmTransfer::GuardExit(_) => true,
            MatchArmTransfer::Body { result, .. } => Self::localize_statement_arm_result(result, inherited),
        })
    }

    fn localize_statement_arm_result(result: &mut JumpResult<'_>, inherited: usize) -> bool {
        match result {
            JumpResult::Parts(_) | JumpResult::Exit(_) => true,
            // A directly nested match adds no cleanup scope of its own.
            JumpResult::Match { .. } => Self::localize_statement_match_fallthrough(result, inherited),
            JumpResult::Conditional { arms, .. } => {
                Self::localize_conditional_arms(arms.iter_mut(), inherited + 1)
            }
            JumpResult::BorrowedSequence(plan) => Self::localize_borrowed_sequence(plan, inherited),
            JumpResult::Forwarded(plan) => Self::localize_forwarded_fallthrough(plan, inherited),
        }
    }

    fn localize_borrowed_sequence(plan: &mut BorrowedSequence<'_>, inherited: usize) -> bool {
        let arm_scopes = plan.scopes.len() + 1;
        let arms = [&mut plan.terminal.then_arm, &mut plan.terminal.else_arm];
        if !Self::localize_conditional_arms(arms.into_iter(), arm_scopes) {
            return false;
        }
        // Exit plans still retain the enclosing scopes active at their jump.
        plan.scopes = plan.scopes.split_off(inherited);
        true
    }

    fn localize_conditional_arms<'a, 'b: 'a>(
        mut arms: impl Iterator<Item = &'a mut CleanupArm<'b>>,
        inherited: usize,
    ) -> bool {
        arms.all(|arm| match arm {
            CleanupArm::Jump(_)
            | CleanupArm::Fallthrough { .. }
            | CleanupArm::ArmResult { .. }
            | CleanupArm::Mixed(..)
            | CleanupArm::MixedResult(..) => true,
            CleanupArm::ForwardedResult(plan) => Self::localize_forwarded_fallthrough(plan, inherited),
            CleanupArm::BorrowedSequence(plan) => Self::localize_borrowed_sequence(plan, inherited),
            CleanupArm::ConditionalResult { result, .. } => {
                Self::localize_statement_arm_result(result, inherited + 1)
            }
        })
    }

    fn localize_forwarded_fallthrough(plan: &mut ForwardedResult<'_>, inherited: usize) -> bool {
        // Nested plans were built with the full scope list. Trim only
        // fallthrough cleanup; jumps must retain their active scopes.
        if !Self::localize_statement_arm_result(&mut plan.result, plan.scopes.len()) {
            return false;
        }
        plan.scopes = plan.scopes.split_off(inherited);
        true
    }

    fn match_jump_result<'b>(
        &self,
        scrutinee: &'b Expr,
        arms: &'b [crate::ir::Arm],
        scopes: &[&'b [Stmt]],
    ) -> Option<JumpResult<'b>> {
        if !normal(scrutinee) {
            return None;
        }
        let guard_supported = self.supports_match_guard(scrutinee);
        let arms = arms
            .iter()
            .map(|arm| {
                let mut guard_plan = GuardPlan::Plain;
                if let Some(guard) = &arm.guard {
                    if !guard_supported {
                        return None;
                    }
                    if let Some(jump) = self.match_terminal_jump(guard, scopes) {
                        return Some(MatchJumpArm { arm, transfer: MatchArmTransfer::GuardExit(jump) });
                    }
                    guard_plan = self.plan_match_guard(guard, scopes)?;
                }
                let result = self.match_arm_result(&arm.body, scopes)?;
                Some(MatchJumpArm { arm, transfer: MatchArmTransfer::Body { result, guard_plan } })
            })
            .collect::<Option<_>>()?;
        Some(JumpResult::Match { scrutinee, leading: Vec::new(), arms })
    }

    fn supports_match_guard(&self, scrutinee: &Expr) -> bool {
        if scalar(scrutinee.ty) {
            return true;
        }
        if !self.p.is_copy(scrutinee.ty) || self.scoped(scrutinee.ty) {
            return false;
        }
        // Later patterns can reuse a temporary or immutable owned storage
        // without tracking a loan into storage that a guard could change.
        let Some(place) = place_of(scrutinee) else { return true };
        let root_ty = match place.root {
            // Stage0 only lowers immutable statics.
            Root::Static(id) => self.p.statics[id].ty,
            Root::Local(id) => {
                let local = &self.f.locals[id];
                if !matches!(local.kind, LocalKind::Const | LocalKind::Param(ParamMode::Take))
                    || local.pattern
                    || self.alias[id]
                {
                    return false;
                }
                local.ty
            }
        };
        self.p.is_copy(root_ty) && !self.scoped(root_ty) && self.inline_match_path(root_ty, &place.path)
    }

    fn inline_match_path(&self, mut ty: Ty, path: &[Proj]) -> bool {
        for proj in path {
            match proj {
                Proj::Field(_) => {}
                Proj::Index(..) if matches!(ty, Ty::Array(_)) => {}
                _ => return false,
            }
            ty = self.p.proj_ty(ty, proj);
        }
        true
    }

    fn plan_match_guard<'b>(&self, guard: &'b Expr, scopes: &[&'b [Stmt]]) -> Option<GuardPlan<'b>> {
        if normal(guard) {
            return Some(GuardPlan::Plain);
        }
        if let ExprKind::If(cond, then, otherwise) = &guard.kind {
            if !normal(cond) {
                return None;
            }
            let (Some(then_arm), Some(else_arm)) =
                (self.mixed_branch(Some(then), scopes), self.mixed_branch(otherwise.as_ref(), scopes))
            else {
                let plan = self.structured_statement_result(guard, scopes)?;
                return Some(GuardPlan::Structured(Box::new(plan)));
            };
            return Some(GuardPlan::Conditional(Box::new(MixedArm {
                prefixes: Vec::new(),
                suffix: &[],
                tail: None,
                cond,
                then_arm,
                else_arm,
            })));
        }
        if matches!(guard.kind, ExprKind::Match { .. }) {
            let plan = self.structured_statement_result(guard, scopes)?;
            return Some(GuardPlan::Structured(Box::new(plan)));
        }
        let ExprKind::Block(block) = &guard.kind else { return None };
        // Even without active defers, a jump from the guard can skip later
        // registrations in the enclosing block.
        let mut plan = self.forwarded_result_plan(block, scopes, false)?;
        // Guard completion unwinds only its own scopes. The exit plans
        // retain the enclosing defers for jumps out of the guard.
        Self::localize_forwarded_fallthrough(&mut plan, scopes.len()).then_some(GuardPlan::Block(plan))
    }

    fn match_terminal_jump<'b>(&self, expr: &'b Expr, scopes: &[&'b [Stmt]]) -> Option<JumpArm<'b>> {
        if let ExprKind::Block(block) = &expr.kind {
            self.jump_arm(block, scopes)
        } else {
            self.terminal_jump(expr, scopes, scopes.len())
        }
    }

    fn match_arm_result<'b>(&self, body: &'b Expr, scopes: &[&'b [Stmt]]) -> Option<JumpResult<'b>> {
        if let Some(jump) = self.match_terminal_jump(body, scopes) {
            return Some(JumpResult::Exit(Box::new(jump)));
        }
        if let ExprKind::Block(block) = &body.kind {
            if !self.scoped(body.ty) && !normal(body) {
                return self.forwarded_result_plan(block, scopes, false).map(JumpResult::Forwarded);
            }
        }
        self.forwardable_result(body, scopes)
    }

    fn conditional_jump_result<'b>(&self, value: &'b Expr, scopes: &[&'b [Stmt]]) -> Option<JumpResult<'b>> {
        let ExprKind::If(cond, then, otherwise) = &value.kind else { return None };
        if !normal(cond) {
            return None;
        }
        let exit = ConditionalExit { prefix: &[], test: value, suffix: &[], tail: None, returns_arm: true };
        let then_arm = self.cleanup_arm(&exit, Some(then), scopes)?;
        let else_arm = self.cleanup_arm(&exit, otherwise.as_ref(), scopes)?;
        Some(JumpResult::Conditional {
            exit,
            cond,
            leading: Vec::new(),
            arms: Box::new([then_arm, else_arm]),
        })
    }
}
