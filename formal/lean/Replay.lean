import Lean
import Lean.Replay
open Lean
open Lean.Elab.Command

-- Lean 4.10.0 emits unsafe axioms for some compiler functions. IR identifies
-- a body, but erases its Lean type. Pin the complete records too. Neither
-- pretty printing nor Expr's BEq preserves all binder information.
namespace LocalAxioms

private def nameParts : Name → Array Json
  | .anonymous => #[]
  | .str p s => (nameParts p).push s
  | .num p i => (nameParts p).push i

private def encodeName (n : Name) : Json := .arr (nameParts n)

private def encodeLevel : Level → Option Json
  | .zero => some "zero"
  | .succ u => do return .arr #["succ", ← encodeLevel u]
  | .max u v => do return .arr #["max", ← encodeLevel u, ← encodeLevel v]
  | .imax u v => do return .arr #["imax", ← encodeLevel u, ← encodeLevel v]
  | .param n => some (.arr #["param", encodeName n])
  | .mvar _ => none

-- Only encode forms present in the reviewed types. Reject new forms rather
-- than stripping metadata, binder annotations or other fields.
private def encodeType : Expr → Option Json
  | .const n us => do return .arr #["const", encodeName n, toJson (← us.mapM encodeLevel)]
  | .bvar i => some (.arr #["bvar", i])
  | .sort u => do return .arr #["sort", ← encodeLevel u]
  | .app f x => do return .arr #["app", ← encodeType f, ← encodeType x]
  | .forallE n t b .default => do return .arr #["forall", encodeName n, ← encodeType t, ← encodeType b]
  | .lam n t b .default => do return .arr #["lam", encodeName n, ← encodeType t, ← encodeType b]
  | .letE n t v b nd => do return .arr #["let", encodeName n, ← encodeType t, ← encodeType v, ← encodeType b, nd]
  | .lit (.natVal i) => some (.arr #["nat", i])
  | .proj n i e => do return .arr #["proj", encodeName n, i, ← encodeType e]
  | _ => none

-- One sorted JSON line per axiom: declaring module, name, safety flag,
-- universe parameters and structural type. Compare both ways, including count.
def inventory (env base : Environment) : IO (Array String) := do
  let mut records := #[]
  for (n, ci) in env.constants.toList do
    if base.contains n then continue
    let .axiomInfo ax := ci | continue
    let err := IO.userError s!"local axiom inventory differs: unverified axiom {n}"
    unless ax.isUnsafe do throw err
    let some idx := env.getModuleIdxFor? n | throw err
    let some owner := env.header.moduleNames[idx.toNat]? | throw err
    let some (.fdecl ..) := IR.findEnvDecl env n | throw err
    let some ty := encodeType ax.type | throw err
    let row := Json.arr #[encodeName owner, encodeName n, ax.isUnsafe,
      toJson (ax.levelParams.map encodeName), ty]
    records := records.push row.compress
  return records.qsort (· < ·)

def check (env base : Environment) : IO Unit := do
  let actual ← inventory env base
  let manifest ← IO.FS.readFile "ReplayAxioms.jsonl"
  let expected := (manifest.splitOn "\n").toArray
  -- Keep the final empty line so truncation or trailing data also fails.
  let rows := actual.push ""
  for i in [:max rows.size expected.size] do
    unless rows[i]? == expected[i]? do
      throw (IO.userError s!"local axiom inventory differs at record {i+1} of ReplayAxioms.jsonl")

end LocalAxioms

-- No pilot module is imported into this checker at elaboration time.
def main : IO Unit := do
  initSearchPath (← findSysroot)
  let base ← importModules #[{ module := `Std }] {}
  let candidate ← importModules #[{ module := `Pilot }] {}
  let mut delta : Lean.HashMap Name ConstantInfo := {}
  let mut goals := #[]
  let mut assumptions : CollectAxioms.State := {}
  for (n,ci) in candidate.constants.toList do
    if base.contains n then continue
    assumptions := ((CollectAxioms.collect n).run candidate).run assumptions |>.2
    if assumptions.axioms.contains `sorryAx then
      throw (IO.userError s!"unexpected assumption sorryAx (reachable from {n})")
    if ci.isUnsafe || ci.isPartial then continue
    delta := delta.insert n ci
    if let .thmInfo _ := ci then goals := goals.push n
  let eqs := goals.filter fun n => n.toString.startsWith "Machine.test_"
  if eqs.size != 365 then throw (IO.userError s!"changed equation count {eqs.size}")
  LocalAxioms.check candidate base
  let checked ← Lean.Environment.replay delta base
  let mut state : CollectAxioms.State := {}
  for n in delta.toList.map Prod.fst do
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
      `Core0.Exit.splitExact, `Core0.Exit.partition, `Core0.Exit.drainedOnce,
      `Core0.Exit.liveAppend, `Core0.Exit.retains, `Core0.Exit.routing, `Core0.Exit.annotated,
      `Core0.Exit.Examples.returned, `Core0.Exit.Examples.broken, `Core0.Exit.Examples.continued,
      `Core0.Exit.Examples.normal, `Core0.Exit.Examples.stray, `Core0.Exit.fallIteration,
      `Core0.Deferred.lifo, `Core0.Deferred.actionSound, `Core0.Deferred.executeSound,
      `Core0.Deferred.Examples.reverseOnBreak, `Core0.Deferred.Examples.currentStore,
      `Core0.Deferred.Examples.protectsReturn, `Core0.Deferred.Examples.noDerivation,
      `Core0.Deferred.Examples.checkedWrite, `Core0.Deferred.Examples.readBeforeMove,
      `Core0.Deferred.Examples.moveBeforeRead, `Core0.Deferred.Examples.ownLoan,
      `Core0.Deferred.Examples.outerLoan, `Core0.Deferred.Examples.noLoan,
      `Core0.Destruction.tickExact, `Core0.Destruction.runExact, `Core0.Destruction.buildOrder,
      `Core0.Destruction.scopeOrder, `Core0.Destruction.assignOrder,
      `Core0.Destruction.afterDefers, `Core0.Destruction.fullTrace,
      `Core0.Destruction.Examples.reverseBindingsForwardFields,
      `Core0.Destruction.Examples.movedByRhs, `Core0.Destruction.Examples.overwrite,
      `Core0.Destruction.Examples.incompleteReceiver, `Core0.Destruction.Examples.failedRhs,
      `Core0.Destruction.Examples.deferredMove, `Core0.Destruction.Examples.noDeferredMove,
      `Core0.Exit.exitSafety, `Core0.Exit.exitsExact, `Core0.Exit.noIteration,
      `Core0.Exit.routeExact, `Core0.Deferred.deferSafety, `Core0.Destruction.destructionOrder,
      `Core0.Destruction.legalTrace,
      `Core0.Captures.wrapTyped, `Core0.Captures.lowerTyped, `Core0.Captures.noEscape,
      `Core0.Captures.captureSafety, `Core0.Captures.footprint,
      `Core0.Captures.Examples.writer, `Core0.Captures.Examples.repeatedCall,
      `Core0.Captures.Examples.sharedCannotWrite, `Core0.Captures.Examples.callerCannotWrite,
      `Core0.Captures.Examples.cannotCaptureAmbientByNumber,
      `Core0.Captures.Examples.cannotSave, `Core0.Captures.Examples.releasedAfterLastCall,
      `Core0.Captures.Examples.unusedIllTyped, `Core0.Captures.Examples.namesAmbient,
      `Core0.Captures.Examples.ambientWouldType,
      `Origins.originSafety, `Origins.invalidationExact, `Origins.exactCheck,
      `Origins.witnessSafety, `Origins.validateExact, `Origins.validatedSafety,
      `Origins.inserted, `Origins.Historical.lookupInsert, `Origins.absent, `Origins.lookupForget,
      `Origins.Historical.bindAgrees, `Origins.member, `Origins.Historical.edgeSound,
      `Origins.Examples.rejects, `Origins.Examples.accepts, `Origins.Examples.patternBad,
      `Origins.Examples.patternStale, `Origins.Examples.beforeWrite, `Origins.Examples.copied,
      `Origins.Examples.structBad, `Origins.Examples.siblingOk, `Origins.Examples.fakeLast,
      `Origins.Examples.interveningBad, `Origins.Examples.interveningGood,
      `Origins.Examples.reassignBad, `Origins.Examples.reassignOk, `Origins.Examples.staleCopy,
      `Origins.Examples.deferredBad, `Origins.Examples.deferredOk, `Origins.Examples.unknownClosed,
      `Origins.Patterns.issue35NoDerivation, `Origins.Patterns.issue35AfterUse,
      `Origins.Patterns.copyPair, `Origins.Patterns.noBindingOnMiss,
      `Origins.Patterns.projectedFields, `Origins.Patterns.indexProtectsCollection,
      `Origins.Patterns.indexAfterUse, `Origins.Patterns.parentWriteStalesFieldView,
      `Origins.Patterns.fieldWriteStalesWholeView, `Origins.Patterns.siblingWriteKeepsView,
      `Origins.Patterns.indexBlocksOtherField, `Origins.Patterns.variantBlocksOtherField,
      `Origins.Patterns.passKeepsTheLoan, `Origins.walkPrefix, `Origins.Tests.acceptsLoop,
      `Origins.Tests.rejectsJoin, `Origins.Tests.rejectsMissingExit, `Origins.Tests.acceptsJoin,
      `Validator.Row.present8In,
      `Validator.Join.bothRequired, `Validator.Join.distinctJobs, `Validator.Join.identicalJobs,
      `D028.Finite.implication, `D028.Finite.cleanAt, `D028.Finite.Boundary.unreachableOverlap,
      `D028.Debit.omittedFee, `D028.Debit.feeOnly, `D028.Lease.callerOwes,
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
      `Pilot.Ownership.path_overlap_prefix,
      `Core0.readyLoadTree, `Core0.readyLoad, `Core0.readyAnchor, `Core0.blank, `Core0.filled,
      `Core0.weakenTree, `Core0.weaken, `Core0.evalSound, `Core0.writeSound, `Core0.guardSound,
      `Core0.resumeSound, `Core0.Examples.rejectWrite, `Core0.Examples.ownerReady,
      `Core0.Examples.readView, `Core0.Examples.clearType, `Core0.Examples.forgetSelf,
      `Core0.Examples.snapshotType,
      `Core0.core0_safety, `Core0.progress, `Core0.preservation, `Core0.advanceSound,
      `Core0.Examples.rejectReassign, `Core0.Examples.rejectLexical, `Core0.Examples.rejectBranch,
      `Core0.Examples.snapshotStarts, `Core0.Examples.scopedType, `Core0.Examples.repair,
      `Core0.Examples.partialMove, `Core0.Examples.expired, `Core0.Examples.deadAnchor,
      `Core0.Examples.conflict, `Core0.Examples.exclusive, `Core0.Examples.shared,
      `Core0.Examples.whileGuard,
      `Pilot.Memory.relatedShape, `Pilot.Memory.shapeEqRefl, `Pilot.Memory.relatedNth,
      `Pilot.Memory.relatedGetFields, `Pilot.Memory.relatedGet, `Pilot.Memory.relatedSetFields,
      `Pilot.Memory.relatedReplaceLocal, `Pilot.Memory.relatedPut,
      `Pilot.Historical.byteIsPredicate, `Pilot.Historical.byteIsBody,
      `Pilot.Historical.byteIsAdequate, `Pilot.Historical.byteIsEnsures,
      `Pilot.Historical.byteIsEvidence, `Pilot.Historical.usize64Down, `Pilot.Historical.addFits,
      `Pilot.Historical.subFits, `Pilot.Historical.cutStep, `Pilot.Historical.cutTimeout,
      `Pilot.Historical.sameBytesSteps, `Pilot.Historical.sameBytesBoundary,
      `Pilot.Historical.suffixBitTrue, `Pilot.Historical.suffixBitBase,
      `Pilot.Historical.skipnRead, `Pilot.Historical.suffixCons, `Pilot.Historical.suffixBitStep,
      `Pilot.Historical.recursiveStep, `Pilot.Historical.recursiveTimeout,
      `Pilot.Historical.sameBytesFullSteps, `Pilot.Historical.sameBytesFull,
      `Pilot.Historical.sameBytesRejectSteps, `Pilot.Historical.sameBytesRejectsRequires,
      `Pilot.Historical.windowBitTrue, `Pilot.Historical.windowBitSuffix,
      `Pilot.Historical.maxFacts, `Pilot.Historical.maxFit, `Pilot.Historical.entryArithmetic,
      `Pilot.Historical.linkedStep, `Pilot.Historical.linkedTimeout,
      `Pilot.Historical.predicateStep, `Pilot.Historical.predicateTimeout,
      `Pilot.Historical.completesWeaken, `Pilot.Historical.bindingControls,
      `Pilot.Historical.bytesAtPredicateSteps, `Pilot.Historical.bytesAtReturn,
      `Pilot.Historical.bytesAtLoop, `Pilot.Historical.bytesAtInit,
      `Pilot.Historical.bytesAtBodySteps, `Pilot.Historical.bytesAtBody,
      `Pilot.Historical.bytesAtPredicate, `Pilot.Historical.bytesAtEnsures,
      `Pilot.Historical.bytesAtAdequate, `Pilot.Historical.bytesAtRejectsRequires,
      `Pilot.Historical.byte_is_false_0_body, `Pilot.Historical.byte_is_false_0_actual,
      `Pilot.Historical.byte_is_false_0_alternative, `Pilot.Historical.byte_is_false_1_body,
      `Pilot.Historical.byte_is_false_1_actual, `Pilot.Historical.byte_is_false_1_alternative,
      `Pilot.Historical.byte_is_false_2_body, `Pilot.Historical.byte_is_false_2_actual,
      `Pilot.Historical.byte_is_false_2_alternative, `Pilot.Historical.byte_is_false_3_body,
      `Pilot.Historical.byte_is_false_3_actual, `Pilot.Historical.byte_is_false_3_alternative,
      `Pilot.Historical.byte_is_false_4_body, `Pilot.Historical.byte_is_false_4_actual,
      `Pilot.Historical.byte_is_false_4_alternative, `Pilot.Historical.byte_is_false_entries,
      `Pilot.Historical.byte_is_true_0_body, `Pilot.Historical.byte_is_true_0_actual,
      `Pilot.Historical.byte_is_true_0_alternative, `Pilot.Historical.byte_is_true_1_body,
      `Pilot.Historical.byte_is_true_1_actual, `Pilot.Historical.byte_is_true_1_alternative,
      `Pilot.Historical.byte_is_true_2_body, `Pilot.Historical.byte_is_true_2_actual,
      `Pilot.Historical.byte_is_true_2_alternative, `Pilot.Historical.byte_is_true_3_body,
      `Pilot.Historical.byte_is_true_3_actual, `Pilot.Historical.byte_is_true_3_alternative,
      `Pilot.Historical.byte_is_true_4_body, `Pilot.Historical.byte_is_true_4_actual,
      `Pilot.Historical.byte_is_true_4_alternative, `Pilot.Historical.byte_is_true_entries,
      `Pilot.Historical.bytes_at_false_0_body, `Pilot.Historical.bytes_at_false_0_actual,
      `Pilot.Historical.bytes_at_false_0_alternative, `Pilot.Historical.bytes_at_false_1_body,
      `Pilot.Historical.bytes_at_false_1_actual, `Pilot.Historical.bytes_at_false_1_alternative,
      `Pilot.Historical.bytes_at_false_entries, `Pilot.Historical.bytes_at_true_0_body,
      `Pilot.Historical.bytes_at_true_0_actual, `Pilot.Historical.bytes_at_true_0_alternative,
      `Pilot.Historical.bytes_at_true_1_body, `Pilot.Historical.bytes_at_true_1_actual,
      `Pilot.Historical.bytes_at_true_1_alternative, `Pilot.Historical.bytes_at_true_entries,
      `Pilot.Historical.bytes_at_prefix_false_0_body,
      `Pilot.Historical.bytes_at_prefix_false_0_actual,
      `Pilot.Historical.bytes_at_prefix_false_0_alternative,
      `Pilot.Historical.bytes_at_prefix_false_1_body,
      `Pilot.Historical.bytes_at_prefix_false_1_actual,
      `Pilot.Historical.bytes_at_prefix_false_1_alternative,
      `Pilot.Historical.bytes_at_prefix_false_2_body,
      `Pilot.Historical.bytes_at_prefix_false_2_actual,
      `Pilot.Historical.bytes_at_prefix_false_2_alternative,
      `Pilot.Historical.bytes_at_prefix_false_entries,
      `Pilot.Historical.bytes_at_prefix_true_0_body,
      `Pilot.Historical.bytes_at_prefix_true_0_actual,
      `Pilot.Historical.bytes_at_prefix_true_0_alternative,
      `Pilot.Historical.bytes_at_prefix_true_1_body,
      `Pilot.Historical.bytes_at_prefix_true_1_actual,
      `Pilot.Historical.bytes_at_prefix_true_1_alternative,
      `Pilot.Historical.bytes_at_prefix_true_2_body,
      `Pilot.Historical.bytes_at_prefix_true_2_actual,
      `Pilot.Historical.bytes_at_prefix_true_2_alternative,
      `Pilot.Historical.bytes_at_prefix_true_entries, `Pilot.Historical.blockRoundTrip,
      `Pilot.Historical.outcomeRoundTrip, `Pilot.Historical.byteRuns,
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
      `Core2.Examples.nestedReceiverWriterRejected,
      `Core2.ArgumentLoan.argumentProtected, `Core2.ArgumentLoan.sharedThenRead,
      `Core2.ArgumentLoan.writerInputs, `Core2.ArgumentLoan.copyThenWrite,
      `Core2.ArgumentLoan.sharedThenWriteRejected, `Core2.ArgumentLoan.disjointMove,
      `Core2.ArgumentLoan.sharedThenMoveRejected, `Core2.ArgumentLoan.copyResult,
      `Core2.ArgumentArity.plannedLend, `Core2.ArgumentArity.ownedOperandTyped,
      `Core2.ArgumentArity.operandReservation, `Core2.ArgumentArity.nestedMutDisjoint,
      `Core2.ArgumentArity.sharedWriterAnyArity, `Core2.ArgumentArity.threeSlotWriter,
      `Core2.ArgumentArity.threeSlotReader, `Core2.ArgumentArity.middleConflict,
      `Core2.ArgumentArity.middleDisjoint, `Core2.NestedTake.readTyped,
      `Core2.NestedTake.readSlot, `Core2.NestedTake.functionsTyped, `Core2.NestedTake.outerInputs,
      `Core2.NestedTake.innerInputs, `Core2.NestedTake.differentRootTyped,
      `Core2.NestedTake.sameRootRejected, `Core2.NestedTake.differentRootResult,
      `Core2.ArgumentThird.nestedChangeDisjoint, `Core2.ArgumentThird.thirdOuterTyped,
      `Core2.ArgumentThird.thirdFunctionsTyped, `Core2.ArgumentThird.thirdOuterInputs,
      `Core2.ArgumentThird.secondWriterInputs, `Core2.ArgumentThird.secondWriterTyped,
      `Core2.ArgumentThird.storeThirdTyped, `Core2.ArgumentThird.thirdDisjointTyped,
      `Core2.ArgumentThird.thirdDisjointResult, `Core2.ArgumentThird.thirdPlan,
      `Core2.ArgumentThird.thirdSameRootRejected, `Core2.ArgumentThird.sequencedTyped,
      `Core2.ArgumentThird.sequencedResult,
      `Core2.IndexSoundness.maskedAccess, `Core2.IndexSoundness.maskedMove,
      `Core2.IndexSoundness.maskNth, `Core2.IndexSoundness.setAtLength,
      `Core2.IndexSoundness.setAtHere, `Core2.IndexSoundness.otherOffset,
      `Core2.IndexSoundness.allowedClear, `Core2.IndexSoundness.overlapSelf,
      `Core2.IndexSoundness.apart, `Core2.IndexSoundness.putSame,
      `Core2.IndexSoundness.putOther, `Core2.IndexSoundness.replaceLive, `Core2.IndexSoundness.storeLive,
      `Core2.IndexSoundness.selected, `Core2.IndexSoundness.preserve,
      `Core2.IndexSoundness.indexSafety, `Core2.IndexSoundness.exclusiveApart,
      `Core2.IndexSoundness.sharedStable, `Core2.IndexSoundness.storeHere,
      `Core2.IndexSoundness.shorter, `Core2.IndexSoundness.finishes,
      `Core2.IndexSoundness.checkedRun, `Core2.IndexSoundness.storeFrame,
      `Core2.IndexSoundness.indexGuarantees,
      `Live.clearShared, `Live.maskExact, `Live.projection, `Live.erasedLast,
      `Generate.nextExact, `Generate.fresh, `Generate.saturated, `Generate.forward,
      `Generate.least, `Generate.generated, `Generate.rejection, `Generate.forgotten,
      `Generate.distinctForget, `Generate.boundedForget, `Generate.boundedBind,
      `Generate.lookupMember, `Generate.boundedTransfer, `Generate.inWords,
      `Generate.within, `Generate.stays, `Generate.enough, `Generate.terminates,
      `Generate.complete,
      `Generate.Tests.discoversJoinAndLoop, `Generate.Tests.budgetIsUnknown,
      `Generate.Tests.closedSelfLoop, `Generate.Tests.unreachableUnknown,
      `Generate.Tests.reachableUnknown, `Generate.Tests.missingNode,
      `Generate.Tests.failedExit, `Generate.Tests.oneBadArm, `Generate.Tests.noInvariant,
      `Canonical.lookupOfMember, `Canonical.lookupPerm,
      `Canonical.forgetPerm, `Canonical.bindPerm, `Canonical.allPerm, `Canonical.transferPerm,
      `Canonical.insertOrdered, `Canonical.forgetOrdered, `Canonical.transferOrdered,
      `Canonical.canonical, `Canonical.sharedRows, `Canonical.generatedOrdered,
      `Canonical.duplicateNamesAreObservable,
      `OriginOrder.forgetBelow, `OriginOrder.insertBelow, `OriginOrder.bindBelow,
      `OriginOrder.lookupBelow, `OriginOrder.writeBelow, `OriginOrder.Cases.scalarIntoLoan,
      `OriginOrder.Cases.reverseFails, `OriginOrder.Cases.protectsRoot,
      `OriginOrder.reflexive, `OriginOrder.transitive, `OriginOrder.monotone,
      `OriginOrder.compressed, `OriginOrder.Cases.noCommonState,
      `OriginOrder.Cases.droppingIsUnsafe, `OriginOrder.Cases.inventingIsUnsafe,
      `Core0.IndexExamples.bothShared, `Core0.IndexExamples.exactOffsets,
      `Core0.IndexExamples.atLength, `Core0.IndexExamples.emptyCollection,
      `Core0.IndexExamples.sharedThenWriter, `Core0.IndexExamples.writerThenReader,
      `Core0.IndexExamples.twoWriters, `Core0.IndexExamples.sharedIsReadOnly,
      `Core0.IndexExamples.rejectStale, `Core0.IndexExamples.staleIsWrong,
      `Core0.IndexExamples.afterEnd, `Core0.IndexExamples.expiredName,
      `Core0.IndexExamples.siblingAllowed, `Core0.IndexExamples.onlySelectedElementChanges,
      `Core0.IndexExamples.ambientParentBlocksIndex,
      `Core0.IndexExamples.pendingReaderBlocksIndexWrite,
      `Core0.IndexExamples.indexedBlocksParent, `Core0.IndexExamples.indexedAllowsSibling,
      `Core0.IndexExamples.olderNameCannotBypassMask,
      `Core0.IndexExamples.receiverCannotActivateOverIndex,
      `Core0.IndexExamples.undeclaredBind, `Core0.IndexExamples.undeclaredReplace,
      `Core0.Panics.oneSafe, `Core0.Panics.pathSafe, `Core0.Panics.appendRun,
      `Core0.Panics.abortStops, `Core0.Panics.indexDefined, `Core0.Panics.abortSafety,
      `Core0.Panics.Examples.badCleanupIsStuck, `Core0.Panics.Examples.noUnwind,
      `Core0.Panics.Examples.exactBoundary, `Core0.Panics.Examples.abortInDrop,
      `Core0.Panics.Examples.normalCleanup, `Core0.Panics.staleProjectsToStuck,
      `Core0.Panics.boundsProjectsToAbort, `Core0.Panics.outOfFuelIsStuck,
      `Core0.Panics.panicExact,
      `Core0.Effects.clearSound, `Core0.Effects.prefixMatch, `Core0.Effects.effectSound,
      `Core0.Effects.progressPreservation, `Core0.Effects.allPrefixes, `Core0.Effects.widen,
      `Core0.Effects.finiteClosed, `Core0.Effects.reachableSafe, `Core0.Effects.abortSource,
      `Core0.LastCases.lastUseChecks, `Core0.LastCases.cleanupChangesSlot,
      `Core0.LastCases.forgedLast, `Core0.LastCases.stillLive,
      `Core0.LastCases.reassignmentBad, `Core0.LastCases.overwrittenSlot,
      `Core0.LastCases.oneArmBad, `Core0.LastCases.savedFallBad,
      `Core0.LastCases.savedBreakBad, `Core0.LastCases.cannotDelegateWriter,
      `Core0.LastCases.pairBad, `Core0.LastCases.discriminant,
      `Core0.LastCases.indexedSibling, `Core0.LastCases.fieldSibling,
      `Core0.LastCases.pendingWrite, `Core0.LastCases.writeProjects,
      `Core0.LastCases.moveProjects, `Core0.LastCases.readProjects,
      `Core0.LastCases.ownedExitChecks,
      `Core0.Selection.elementInt, `Core0.Selection.selectionFor, `Core0.Selection.selectionExact,
      `Core0.Selection.firstChecks, `Core0.Selection.indexedBad, `Core0.Selection.selectsSecond,
      `Core0.Selection.atLength, `Core0.Selection.malformedSigned, `Core0.Selection.convertedMax,
      `Core0.Usize.boundsIff,
      `Core0.Lifetime.planExact, `Core0.Lifetime.drainExact, `Core0.Lifetime.orderedStep,
      `Core0.Lifetime.progressPreservation, `Core0.Lifetime.allPrefixes,
      `Core0.Lifetime.plainTree, `Core0.Lifetime.plainSlots,
      `Core0.Lifetime.plainLift, `Core0.Lifetime.finiteClosed,
      `Core0.DropCases.blockOrder, `Core0.DropCases.blockChecks, `Core0.DropCases.blockSafe,
      `Core0.DropCases.afterRhs, `Core0.DropCases.replacementOrder,
      `Core0.DropCases.failedHookNoInstall, `Core0.DropCases.skipMoved,
      `Core0.DropCases.hookedPartialForbidden, `Core0.DropCases.popAfterDefer,
      `Core0.DropCases.calleeAbortSkipsBoth,
      `Core0.CallGraph.graphSafety, `Core0.CallGraph.boundbExact, `Core0.CallGraph.usesOfExact,
      `Core0.CallCases.noInputs, `Core0.CallCases.finiteEntry,
      `Core0.CallCases.nestedChecks, `Core0.CallCases.calleeFirst,
      `Core0.CallCases.noUnwinding, `Core0.CallCases.viewInputs,
      `Core0.CallCases.returnedViewChecks, `Core0.CallCases.viewAfterCleanup,
      `Core0.CallCases.savedOriginProtected, `Core0.CallCases.matchesInitial,
      `Core0.CallCases.noCertificate, `Core0.CallCases.cannotWriteReturnedOrigin,
      `Core0.CallCases.nestedRead, `Core0.CallCases.nestedWriter,
      `Core0.CallCases.receiverInputs, `Core0.CallCases.readerInputs,
      `Core0.CallCases.nestedReadChecks, `Core0.CallCases.loopTrace,
      `Core0.Modular.changePost, `Core0.Modular.linkClosed, `Core0.Modular.link,
      `Core0.Modular.grow, `Core0.Modular.segments,
      `Core0.Modules.inputs, `Core0.Modules.entryShape, `Core0.Modules.prefixFacts,
      `Core0.Modules.intForm, `Core0.Modules.slotOk, `Core0.Modules.oneBody,
      `Core0.Modules.twoSitesAndRecursion, `Core0.Modules.recursiveReturns,
      `Core0.Modules.pick, `Core0.Modules.viewBody, `Core0.Modules.onlyPath, `Core0.Modules.linkView,
      `Core0.Loops.inductionAtCut, `Core0.Loops.body, `Core0.Loops.loopCertificate,
      `Core0.Loops.receivesAtLoopExit, `Core0.Loops.terminatingTrace,
      `Core0.CleanupRuns.wrongExcludesCertificate,
      `Core0.CleanupRuns.readFirst, `Core0.CleanupRuns.writeFirst,
      `Core0.CleanupRuns.writeFirstUncertified,
      `Core0.CleanupRuns.Loop.printed, `Core0.CleanupRuns.Loop.entered,
      `Core0.CleanupRuns.Loop.enteredUncertified, `Core0.CleanupRuns.Loop.rejected,
      `Core0.CleanupRuns.Encode.readInteger, `Core0.CleanupRuns.Encode.readGraph,
      `Core0.CleanupRuns.Encode.writeGraph, `Core0.CleanupRuns.Encode.printedGraph,
      `Core0.CleanupRuns.Encode.patchedGraph, `Core0.OgClosureLoopBad.validatorInputs] do
    unless goals.contains root do throw (IO.userError s!"missing {root}")
  IO.println s!"Kernel replay over Std: {delta.size} declarations, {goals.size} theorem constants (including generated lemmas)"
  IO.println s!"Transitive assumptions: {state.axioms}"
