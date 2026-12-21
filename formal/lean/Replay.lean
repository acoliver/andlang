import Lean
import Lean.Replay
open Lean
open Lean.Elab.Command

-- No pilot module is imported into this checker at elaboration time.
def main : IO Unit := do
  initSearchPath (← findSysroot)
  let base ← importModules #[{ module := `Std }] {}
  let candidate ← importModules #[{ module := `Pilot }] {}
  let mut delta : Lean.HashMap Name ConstantInfo := {}
  let mut goals := #[]
  for (n,ci) in candidate.constants.toList do
    if base.contains n then continue
    if ci.isUnsafe || ci.isPartial then continue
    if let .axiomInfo _ := ci then throw (IO.userError s!"local axiom {n}")
    delta := delta.insert n ci
    if let .thmInfo _ := ci then goals := goals.push n
  let eqs := goals.filter fun n => n.toString.startsWith "Machine.test_"
  if eqs.size != 365 then throw (IO.userError s!"changed equation count {eqs.size}")
  let checked ← Lean.Environment.replay delta base
  let mut state : CollectAxioms.State := {}
  for n in goals do
    unless checked.contains n do throw (IO.userError s!"skipped {n}")
    state := ((CollectAxioms.collect n).run checked).run state |>.2
  for ax in state.axioms do
    unless [`propext, `Classical.choice, `Quot.sound].contains ax do
      throw (IO.userError s!"unexpected assumption {ax}")
  for root in [`Validator.Watch.slookup_forget_other, `Validator.Watch.slookup_forget, `Validator.Watch.sforget_absent,
      `Validator.Watch.slookup_insert, `Validator.Watch.slookup_bind, `Validator.Watch.slookup_in,
      `Validator.Watch.in_sinsert, `Validator.Watch.in_sforget, `Validator.Watch.in_senv_bind,
      `Validator.Watch.nlocks_sub, `Validator.Watch.nlocks_loan, `Validator.Watch.valid_sext,
      `Validator.Watch.sbind_locks_valid, `Validator.Watch.sbind_source,
      `Validator.Watch.touch_after_last, `Validator.Watch.touch_missing, `Validator.Watch.touch_scalar,
      `Machine.test_GraphWatch_Controls_named_is_the_parameter_part_0, `Machine.test_GraphWatch_Controls_accepted_0,
      `Machine.test_GraphWatch_Controls_runs_0, `Machine.test_GraphWatch_Controls_late_rejected_0,
      `Machine.test_GraphWatch_Controls_late_runs_0, `Machine.test_GraphWatch_Controls_stale_rejected_0,
      `Machine.test_GraphWatch_Controls_stale_runs_0,
      `HandoffRuns.runs, `HandoffRuns.two_origins,
      `HandoffRuns.late, `HandoffRuns.leave, `HandoffRuns.via, `HandoffRuns.esc, `HandoffRuns.onto, `HandoffRuns.lend_origin, `HandoffRuns.move_origin, `HandoffRuns.write_bound, `HandoffRuns.move_bound, `HandoffRuns.both_bad, `HandoffRuns.plain_give, `HandoffRuns.frozen_hand, `HandoffRuns.frozen_give,
      `Validator.Handoff.validate11_conservative, `Validator.Handoff.validate11_fn_conservative,
      `Pilot.Ownership.Graph.certified, `Pilot.Ownership.Graph.noTable,
      `Machine.test_Core1Examples_lookup_executes_0, `Machine.test_Core2Examples_push_len_executes_0,
      `Machine.test_GraphJoin_branch_traces_0, `Machine.test_GraphJoin_branch_traces_1,
      `Machine.test_CleanupRuns_read_first_0, `Machine.test_CleanupRuns_write_first_0,
      `Machine.test_CleanupRuns_Loop_printed_0, `CleanupRuns.printed, `CleanupRuns.entered, `CleanupRuns.rejected,
      `Machine.test_GraphApply_Controls_callback_accepted_0, `Machine.test_GraphApply_Controls_callback_runs_0,
      `Core0.Exit.exitSafety, `Core0.Exit.exitsExact, `Core0.Exit.noIteration,
      `Core0.Exit.routeExact, `Core0.Deferred.deferSafety, `Core0.Destruction.destructionOrder,
      `Core0.Destruction.legalTrace, `Core0.Captures.captureSafety, `Core0.Captures.footprint,
      `Origins.originSafety, `Origins.invalidationExact, `Origins.exactCheck,
      `Origins.witnessSafety, `Origins.validateExact, `Origins.validatedSafety,
      `Validator.Row.present8In,
      `Validator.Join.bothRequired, `Validator.Join.distinctJobs, `Validator.Join.identicalJobs,
      `D028.Finite.exactCheck, `D028.Finite.forbiddenExact, `D028.Finite.cleanExact,
      `D028.Finite.Boundary.controls, `D028.Debit.implementation, `D028.Debit.refinement,
      `D028.Debit.goodBodyWeakSummary, `D028.Debit.unique, `D028.Debit.direct,
      `D028.Debit.alternate, `D028.Debit.controls, `D028.Lease.conditional, `D028.Lease.controls,
      `D028.Lease.sameResult, `D028.Lease.lyingDriver, `D028.Caller.filtered, `D028.Caller.gap,
      `D028.Interleaving.cyclicOrder, `D028.Interleaving.controls, `D028.Bounded.outputPairsIff,
      `D028.Bounded.candidatesIff, `D028.Bounded.candidateOkIff, `D028.Bounded.searchSound,
      `D028.Bounded.noWitnessUniversal, `D028.Bounded.noWitnessNone, `D028.Bounded.strictAcceptance,
      `D028.DebitControls.weakSpec, `D028.DebitControls.moneySpec, `D028.DebitControls.feePair,
      `D028.DebitControls.rejectWeak, `D028.DebitControls.forgetAmount,
      `D028.DebitControls.positive, `D028.DebitControls.deterministicWrong,
      `D028.Choice.intentional, `D028.Choice.noVacuity,
      `Core0.core0_safety, `Core0.progress, `Core0.preservation, `Core0.advanceSound,
      `Core0.Examples.rejectReassign, `Core0.Examples.rejectLexical, `Core0.Examples.rejectBranch,
      `Core0.Examples.snapshotStarts, `Core0.Examples.scopedType, `Core0.Examples.repair,
      `Core0.Examples.partialMove, `Core0.Examples.expired, `Core0.Examples.deadAnchor,
      `Core0.Examples.conflict, `Core0.Examples.exclusive, `Core0.Examples.shared,
      `Core0.Examples.whileGuard,
      `Pilot.Memory.relatedShape, `Pilot.Memory.shapeEqRefl, `Pilot.Memory.relatedNth,
      `Pilot.Memory.relatedGetFields, `Pilot.Memory.relatedGet, `Pilot.Memory.relatedSetFields,
      `Pilot.Memory.relatedReplaceLocal, `Pilot.Memory.relatedPut,
      `Pilot.exactClause, `Pilot.clauseAll, `Pilot.bodyExact, `Pilot.Boundary.correct,
      `Pilot.Window.correct, `Pilot.Window.rejects, `Pilot.Window.predicate,
      `Pilot.Window.determined, `Pilot.Window.ensures,
      `Pilot.Ownership.Fact.moveSafety, `Pilot.Ownership.overlaps_prefix,
      `Pilot.sameFull, `Pilot.sameRejects, `Pilot.skipMutation,
      `Pilot.bodyAll, `Pilot.determination, `Pilot.ensuresOnReturn, `Pilot.guardedAdd,
      `Pilot.withdrawal, `Pilot.inadequate, `Pilot.distinctJobs,
      `Pilot.signedLiteral64_range, `Pilot.signedLiteral64_zero_iff,
      `Pilot.signedLiteral64_bits, `Pilot.signedLiteral64_edges,
      `Pilot.boundMutation, `Pilot.resultMutation, `Pilot.clauseMutation] do
    unless goals.contains root do throw (IO.userError s!"missing {root}")
  IO.println s!"Kernel replay over Std: {delta.size} declarations, {goals.size} theorem constants (including generated lemmas)"
  IO.println s!"Transitive assumptions: {state.axioms}"
