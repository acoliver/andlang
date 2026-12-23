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
      `Pilot.boundMutation, `Pilot.resultMutation, `Pilot.clauseMutation,
      `D028.Debit.tagOnly, `D028.Debit.successOnly, `D028.Finite.Boundary.compatiblePartition,
      `D028.Finite.Boundary.incompatibleOverlap, `D028.Finite.Boundary.overlappingAgreement,
      `D028.Finite.Boundary.unreachableOverlapAdequate,
      `D028.Finite.Boundary.unreachableOverlapDead, `D028.Finite.Boundary.missingError,
      `D028.Finite.Boundary.narrowedDomain, `D028.Finite.Boundary.emptyDomain,
      `D028.Finite.Boundary.vacuousSuccess, `D028.Finite.Boundary.tautology,
      `D028.Finite.Boundary.deterministicButWrong, `D028.Finite.Boundary.noneAllowed,
      `D028.Finite.Boundary.intendedChoice, `D028.Debit.omittedFeeWeak68,
      `D028.Debit.omittedFeeWeak70, `D028.Debit.omittedFeeRequirement68,
      `D028.Debit.omittedFeeNotRequirement70, `D028.Debit.nsfMustPreserve, `D028.Debit.feeOnlyBound,
      `D028.Debit.feeOnlyNotRequirement, `D028.Debit.observerGap, `D028.Lease.noAcquisition,
      `D028.Lease.cleanupFailure, `D028.Lease.callerOwesState, `D028.Lease.callerOwesNotSettled,
      `D028.Lease.callerSettles, `D028.Lease.wrongIdentity, `D028.Lease.doubleClose,
      `D028.Lease.staleAfterReuse, `D028.Lease.legalReuse, `D028.Lease.closeNeedsTheEpoch,
      `D028.Caller.gap9, `D028.Caller.oneIsNotPrime, `D028.Interleaving.lostUpdate,
      `D028.Interleaving.serialAb, `D028.Interleaving.serialBa,
      `D028.DebitControls.forgettingAmountSearch, `D028.DebitControls.forgettingAmountSuccessAmount,
      `D028.DebitControls.forgettingAmountSuccessTagOnly,
      `D028.DebitControls.forgettingAmountExactTagOnly, `D028.DebitControls.positiveExactSearch,
      `D028.DebitControls.positiveExactAccept, `D028.DebitControls.deterministicWrongSearch,
      `D028.DebitControls.deterministicWrongAccept, `D028.Choice.intentionalChoiceSearch,
      `D028.Choice.intentionalChoiceAcceptFalse, `D028.Choice.intentionalChoiceAcceptTrue,
      `D028.Choice.noVacuousEmptyDomain, `D028.Choice.noVacuousRequiredNone,
      `D028.Choice.noVacuousAdmittedNone, `D028.Choice.noVacuousNoClauses,
      `D028.Choice.noVacuousEmptyOutputs, `D028.Choice.noVacuousOverlappingWrong,
      `D028.Choice.noVacuousPartition,
      `Core1.handedView, `Core1.validOriginScoped, `Core1.refCallPremise,
      `Core1.StmtType.refCallSource, `Core1.relatedApp, `Core1.matchesPop, `Core1.matchesLength,
      `Core1.weakerRefl, `Core1.forgetsPrefix, `Core1.nthShift, `Core1.getLocalBase,
      `Core1.replaceLocalShift, `Core1.putLocalBase, `Core1.putGetSameFields,
      `Core1.replaceLocalSame, `Core1.putGetSame, `Core1.readyMark, `Core1.loadShape,
      `Core1.authorizedOwner, `Core1.atomSound, `Core1.write1Sound, `Core1.argumentSound,
      `Core1.prepareSound, `Core1.emptyLocalsMatch, `Core1.programStart, `Core1.runWellTyped,
      `Core1.configWellTyped, `Core1.enterSound, `Core1.resumeSound, `Core1.runSound,
      `Core1.computeSound, `Core1.deliverSound, `Core1.getFieldsApp, `Core1.shapedReadyField,
      `Core1.readySubplace, `Core1.returnLiveSound, `Core1.finishSound, `Core1.advanceSound,
      `Core1.progress, `Core1.preservation, `Core1.core1_safety, `Core1.exclusionsContains,
      `Core1.permittedChangeDisjoint, `Core1.authorizedChangeDisjoint, `Core1.movingOwnerDisjoint,
      `Core1.freshPermitted, `Core1.Examples.lookupInputs, `Core1.Examples.localViewRejected,
      `Core1.Examples.lookupSelector, `Core1.Examples.lookupTyped, `Core1.Examples.lookupArguments,
      `Core1.Examples.lookupKeyWriteTyped, `Core1.Examples.atomMoveDeterministic,
      `Core1.Examples.argumentDeterministic, `Core1.Examples.argumentsDeterministic,
      `Core1.Examples.lookupTableWriteRejected, `Core1.Examples.sameMutAndBorrowRejected,
      `Core1.Examples.useAfterTakeRejected, `Core1.Examples.lookupExecutes,
      `Core1.Examples.takeAndReturnExecutes, `Core1.Examples.recursionTyped,
      `Core1.Examples.takeIdentityTyped, `Core1.Examples.takeIdentityProgramTyped,
      `Core2.StmtType.refCallSource, `Core2.authorizeParts, `Core2.guardedAtomSound,
      `Core2.guardedWriteSound, `Core2.liveSelectorSound, `Core2.liveInputsSound,
      `Core2.assembleOne, `Core2.programStart, `Core2.runWellTyped, `Core2.configWellTyped,
      `Core2.beginCallSound, `Core2.activateSound, `Core2.argumentsSound, `Core2.resumeSound,
      `Core2.runSound, `Core2.computeSound, `Core2.deliverSound, `Core2.finishSound,
      `Core2.advanceSound, `Core2.progress, `Core2.preservation, `Core2.core2_safety,
      `Core2.pendingChangeDisjoint, `Core2.authorizedPendingDisjoint, `Core2.movingPendingDisjoint,
      `Core2.reserveFootprints, `Core2.reserveReceiver, `Core2.overlapSubplace,
      `Core2.clearSubplace, `Core2.authorizedViaField, `Core2.readyAtAppend, `Core2.freshPending,
      `Core2.Examples.copyOwned, `Core2.Examples.intReadyGet, `Core2.Examples.pushTyped,
      `Core2.Examples.lenTyped, `Core2.Examples.writerTyped, `Core2.Examples.defsTyped,
      `Core2.Examples.pushInputs, `Core2.Examples.lenInputs, `Core2.Examples.pushOwnedTyped,
      `Core2.Examples.pushLenTypable, `Core2.Examples.setCopyTypable,
      `Core2.Examples.pushLenExecutes, `Core2.Examples.setCopyExecutes,
      `Core2.Examples.laterSharedLendRejected, `Core2.Examples.laterExclusiveLendRejected,
      `Core2.Examples.receiverFieldMoveRejected, `Core2.Examples.nonreceiverMutRejectsCopyout,
      `Core2.Examples.nestedReceiverWriterRejected] do
    unless goals.contains root do throw (IO.userError s!"missing {root}")
  IO.println s!"Kernel replay over Std: {delta.size} declarations, {goals.size} theorem constants (including generated lemmas)"
  IO.println s!"Transitive assumptions: {state.axioms}"
