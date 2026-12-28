import Pilot.Adequacy
import Pilot.BackfillArgumentArity
import Pilot.BackfillArgumentLoan
import Pilot.BackfillArgumentThird
import Pilot.BackfillBridgeCases
import Pilot.BackfillCallCasesProofs
import Pilot.BackfillCallEntry
import Pilot.BackfillCallGraphProofs
import Pilot.BackfillCapturePrefix
import Pilot.BackfillCleanupRunsProofs
import Pilot.BackfillCleanupRunsValidation
import Pilot.BackfillComposedExamples
import Pilot.BackfillComposedProofs
import Pilot.BackfillCore2Examples
import Pilot.BackfillCoreBridge
import Pilot.BackfillDropCases
import Pilot.BackfillEffectsProofs
import Pilot.BackfillGraphApply
import Pilot.BackfillGraphApplyControls
import Pilot.BackfillGraphCallCore
import Pilot.BackfillGraphCallFrame
import Pilot.BackfillGraphCallInputs
import Pilot.BackfillGraphCallMain
import Pilot.BackfillGraphCallback
import Pilot.BackfillGraphCallbackInst
import Pilot.BackfillGraphCallbackLift
import Pilot.BackfillGraphCallbackSim
import Pilot.BackfillGraphCallbackSteps
import Pilot.BackfillGraphCapture
import Pilot.BackfillGraphCaptureControls
import Pilot.BackfillGraphCheckInference
import Pilot.BackfillGraphCheckMain
import Pilot.BackfillGraphCheckProofs
import Pilot.BackfillGraphClosure
import Pilot.BackfillGraphClosureStable
import Pilot.BackfillGraphClosureSteps
import Pilot.BackfillGraphForwardCheck
import Pilot.BackfillGraphForwardFrame
import Pilot.BackfillGraphForwardInputs
import Pilot.BackfillGraphForwardMain
import Pilot.BackfillGraphForwardReal
import Pilot.BackfillGraphForwardReserve
import Pilot.BackfillGraphHandoff
import Pilot.BackfillGraphHandoffControls
import Pilot.BackfillGraphHandoffFrame
import Pilot.BackfillGraphHandoffLink
import Pilot.BackfillGraphHandoffStable
import Pilot.BackfillGraphIndex
import Pilot.BackfillGraphJobs
import Pilot.BackfillGraphJoin
import Pilot.BackfillGraphLoopAt
import Pilot.BackfillGraphLoopControls
import Pilot.BackfillGraphLoopJobs
import Pilot.BackfillGraphLoopMain
import Pilot.BackfillGraphLoopStable
import Pilot.BackfillGraphLoopSteps
import Pilot.BackfillGraphNames
import Pilot.BackfillGraphNamesLocks
import Pilot.BackfillGraphNamesScope
import Pilot.BackfillGraphNamesTop
import Pilot.BackfillGraphNestedFrame
import Pilot.BackfillGraphNestedMain
import Pilot.BackfillGraphNestedProofs
import Pilot.BackfillGraphPrivate
import Pilot.BackfillGraphPrivateGather
import Pilot.BackfillGraphPrivateJobs
import Pilot.BackfillGraphPrivateObligations
import Pilot.BackfillGraphPrivateStable
import Pilot.BackfillGraphRegionFrame
import Pilot.BackfillGraphRegionMain
import Pilot.BackfillGraphScopeAtoms
import Pilot.BackfillGraphScopeAuth
import Pilot.BackfillGraphScopeInputs
import Pilot.BackfillGraphScopeLook
import Pilot.BackfillGraphScopeNested
import Pilot.BackfillGraphScopeReserve
import Pilot.BackfillGraphScoped
import Pilot.BackfillGraphScopedControls
import Pilot.BackfillGraphSelect
import Pilot.BackfillGraphSelectControls
import Pilot.BackfillGraphViewFrame
import Pilot.BackfillGraphViewMain
import Pilot.BackfillGraphViewProofs
import Pilot.BackfillGraphWatch
import Pilot.BackfillLastCasesProofs
import Pilot.BackfillLifetimeProofs
import Pilot.BackfillLive
import Pilot.BackfillLoops
import Pilot.BackfillLowerCore
import Pilot.BackfillModular
import Pilot.BackfillModulesProofs
import Pilot.BackfillNestedLoans
import Pilot.BackfillNestedTake
import Pilot.BackfillOwnedReturn
import Pilot.BackfillPanicsProofs
import Pilot.BackfillPatternLowering
import Pilot.BackfillReturnedOrigin
import Pilot.BackfillSelection
import Pilot.BackfillUsize
import Pilot.BackfillViewReturn
import Pilot.Canonical
import Pilot.Captures
import Pilot.Destruction
import Pilot.Determination
import Pilot.Exit
import Pilot.OriginOrder
import Pilot.Origins
import Pilot.Witness

set_option autoImplicit false

universe u v

namespace Core0.AdequacyAssumptions

def audited :=
  PProd.mk
    (PProd.mk
      (PProd.mk
        (PProd.mk
          (PProd.mk
            (PProd.mk
              (PProd.mk
                (PProd.mk
                  (PProd.mk
                    (PProd.mk
                      (PProd.mk
                        @D028.Finite.exactCheck.{u, v}
                        @D028.Finite.forbiddenExact.{u, v})
                      @D028.Finite.cleanExact.{u, v})
                    D028.Debit.implementation)
                  D028.Debit.refinement)
                D028.Debit.goodBodyWeakSummary)
              D028.Debit.unique)
            D028.Debit.direct)
          D028.Debit.alternate)
        D028.Lease.conditional)
      D028.Caller.filtered)
    D028.Interleaving.cyclicOrder

end Core0.AdequacyAssumptions

namespace Core0.DeterminationAssumptions

def proof_audit :=
  PProd.mk
    (PProd.mk
      (PProd.mk
        (PProd.mk
          (PProd.mk
            (PProd.mk @D028.Bounded.outputPairsIff.{v} @D028.Bounded.candidatesIff.{u, v})
            @D028.Bounded.candidateOkIff.{u, v})
          @D028.Bounded.searchSound.{u, v})
        @D028.Bounded.noWitnessUniversal.{u, v})
      @D028.Bounded.noWitnessNone.{u, v})
    @D028.Bounded.strictAcceptance.{u, v}

def controls :=
  PProd.mk
    (PProd.mk
      (PProd.mk
        (PProd.mk
          (PProd.mk
            (PProd.mk
              (PProd.mk
                (PProd.mk D028.DebitControls.weakSpec D028.DebitControls.moneySpec)
                D028.DebitControls.feePair)
              D028.DebitControls.rejectWeak)
            D028.DebitControls.forgetAmount)
          D028.DebitControls.positive)
        D028.DebitControls.deterministicWrong)
      D028.Choice.intentional)
    D028.Choice.noVacuity

end Core0.DeterminationAssumptions

namespace Core0.ArgumentLoanAssumptions

def audited :=
  PProd.mk
    (PProd.mk
      (PProd.mk
        (PProd.mk
          (PProd.mk
            (PProd.mk
              (PProd.mk Core2.ArgumentLoan.argumentProtected Core2.Examples.defsTyped)
              Core2.ArgumentLoan.sharedThenRead)
            Core2.ArgumentLoan.copyThenWrite)
          Core2.ArgumentLoan.sharedThenWriteRejected)
        Core2.ArgumentLoan.disjointMove)
      Core2.ArgumentLoan.sharedThenMoveRejected)
    Core2.ArgumentLoan.copyResult

end Core0.ArgumentLoanAssumptions

namespace Core0.ArgumentArityAssumptions

def audited :=
  PProd.mk
    (PProd.mk
      (PProd.mk
        (PProd.mk
          (PProd.mk
            (PProd.mk
              (PProd.mk
                (PProd.mk
                  Core2.ArgumentArity.plannedLend
                  Core2.ArgumentArity.ownedOperandTyped)
                Core2.ArgumentArity.operandReservation)
              Core2.ArgumentArity.nestedMutDisjoint)
            Core2.ArgumentArity.sharedWriterAnyArity)
          Core2.ArgumentArity.threeSlotWriter)
        Core2.ArgumentArity.threeSlotReader)
      Core2.ArgumentArity.middleConflict)
    Core2.ArgumentArity.middleDisjoint

end Core0.ArgumentArityAssumptions

namespace Core0.NestedTakeAssumptions

def audited :=
  PProd.mk
    (PProd.mk
      (PProd.mk Core2.NestedTake.functionsTyped Core2.NestedTake.differentRootTyped)
      Core2.NestedTake.sameRootRejected)
    Core2.NestedTake.differentRootResult

end Core0.NestedTakeAssumptions

namespace Core0.ArgumentThirdAssumptions

def audited :=
  PProd.mk
    (PProd.mk
      (PProd.mk
        (PProd.mk
          (PProd.mk
            (PProd.mk
              (PProd.mk
                (PProd.mk
                  (PProd.mk
                    (PProd.mk
                      (PProd.mk
                        (PProd.mk
                          (PProd.mk
                            (PProd.mk
                              (PProd.mk
                                @Core2.Examples.writerTyped
                                @Core2.NestedTake.readTyped)
                              @Core2.NestedTake.readSlot)
                            Core2.ArgumentThird.nestedChangeDisjoint)
                          Core2.ArgumentThird.thirdOuterTyped)
                        Core2.ArgumentThird.thirdFunctionsTyped)
                      Core2.ArgumentThird.thirdOuterInputs)
                    Core2.ArgumentThird.secondWriterInputs)
                  Core2.ArgumentThird.secondWriterTyped)
                Core2.ArgumentThird.storeThirdTyped)
              Core2.ArgumentThird.thirdDisjointTyped)
            Core2.ArgumentThird.thirdDisjointResult)
          Core2.ArgumentThird.thirdPlan)
        Core2.ArgumentThird.thirdSameRootRejected)
      Core2.ArgumentThird.sequencedTyped)
    Core2.ArgumentThird.sequencedResult

end Core0.ArgumentThirdAssumptions

namespace Core0.ExitAssumptions

def audited :=
  PProd.mk
    (PProd.mk
      (PProd.mk @Core0.Exit.exitSafety.{u} @Core0.Exit.exitsExact.{u})
      @Core0.Exit.noIteration.{u})
    @Core0.Exit.routeExact.{u}

end Core0.ExitAssumptions

namespace Core0.DestructionAssumptions

def audited :=
  PProd.mk Core0.Destruction.destructionOrder Core0.Destruction.legalTrace

end Core0.DestructionAssumptions

namespace Core0.CapturesAssumptions

def audited :=
  PProd.mk @Core0.Captures.captureSafety Core0.Captures.footprint

end Core0.CapturesAssumptions

namespace Core0.PanicsAssumptions

def audited :=
  PProd.mk Core0.Panics.abortSafety Core0.Panics.panicExact

end Core0.PanicsAssumptions

namespace Core0.ComposedAssumptions

def audited :=
  PProd.mk
    (PProd.mk
      (PProd.mk
        (PProd.mk
          (PProd.mk
            (PProd.mk
              (PProd.mk Core0.Composed.progress_preservation Core0.Composed.composed_safety)
              Core0.Composed.abort_exact)
            Core0.Composed.observed_safe)
          Core0.Composed.Examples.every_input)
        Core0.Composed.Examples.cannot_certify)
      Core0.Composed.Examples.cannot_hide_return)
    Core0.Composed.Examples.stale_has_no_typing

end Core0.ComposedAssumptions

namespace Core0.OriginsAssumptions

def audited :=
  PProd.mk @Origins.originSafety Origins.invalidationExact

end Core0.OriginsAssumptions

namespace Core0.OriginOrderAssumptions

def audited :=
  PProd.mk
    (PProd.mk
      (PProd.mk
        (PProd.mk OriginOrder.reflexive @OriginOrder.transitive)
        @OriginOrder.monotone)
      OriginOrder.compressed)
    OriginOrder.Cases.noCommonState

end Core0.OriginOrderAssumptions

namespace Core0.ValidatorAssumptions

def audited :=
  PProd.mk Origins.validateExact @Origins.validatedSafety

end Core0.ValidatorAssumptions

namespace Core0.CanonicalAssumptions

def audited :=
  PProd.mk
    (PProd.mk
      (PProd.mk Canonical.transferPerm Canonical.transferOrdered)
      Canonical.canonical)
    Canonical.generatedOrdered

end Core0.CanonicalAssumptions

namespace Core0.OwnedReturnAssumptions

def audited :=
  PProd.mk
    (PProd.mk
      (PProd.mk
        (PProd.mk
          (PProd.mk Core0.OwnedReturn.pop_exact Core0.OwnedReturn.typed_delivery)
          Core0.OwnedReturn.typed_tail_pop)
        Core0.OwnedReturn.source_accepts)
      Core0.OwnedReturn.graph_refuses)
    Core0.OwnedReturn.graph_accepts

end Core0.OwnedReturnAssumptions

namespace Core0.ViewReturnAssumptions

def audited :=
  PProd.mk
    (PProd.mk
      (PProd.mk
        (PProd.mk
          (PProd.mk
            (PProd.mk
              (PProd.mk Core0.ViewReturn.unwind_empty Core0.ViewReturn.project_pair)
              Core0.ViewReturn.view_agreement)
            Core0.ViewReturn.typed_resume)
          Core0.ViewReturn.Cases.survives)
        Core0.ViewReturn.Cases.callee_only)
      Core0.ViewReturn.Cases.missing_other_origin)
    Core0.ViewReturn.Cases.extra_cleanup

end Core0.ViewReturnAssumptions

namespace Core0.CallCasesAssumptions

def audited :=
  PProd.mk
    (PProd.mk
      (PProd.mk
        (PProd.mk
          (PProd.mk
            (PProd.mk
              (PProd.mk
                (PProd.mk @Core0.Effects.reachableSafe.{u} @Core0.Effects.allPrefixes.{u})
                @Core0.Effects.abortSource.{u})
              Core0.CallGraph.graphSafety)
            Core0.CallCases.nestedChecks)
          Core0.CallCases.returnedViewChecks)
        Core0.CallCases.nestedReadChecks)
      Core0.CallCases.cannotWriteReturnedOrigin)
    Core0.CallCases.nestedWriter

end Core0.CallCasesAssumptions

namespace Core0.CallEntryAssumptions

def audited :=
  PProd.mk
    (PProd.mk
      (PProd.mk
        (PProd.mk
          (PProd.mk
            (PProd.mk
              (PProd.mk
                (PProd.mk Core0.CallEntry.reserve_pair Core0.CallEntry.resume_pair)
                Core0.CallEntry.activate_pair)
              Core0.CallEntry.gather_pair)
            Core0.CallEntry.failure_iff)
          Core0.CallEntry.Cases.exact_index)
        Core0.CallEntry.Cases.intact)
      Core0.CallEntry.Cases.stale)
    Core0.CallEntry.Cases.wrong_channel

end Core0.CallEntryAssumptions

namespace Core0.LastCasesAssumptions

def audited :=
  PProd.mk
    (PProd.mk
      (PProd.mk
        (PProd.mk
          (PProd.mk
            (PProd.mk
              (PProd.mk
                (PProd.mk
                  (PProd.mk
                    (PProd.mk
                      (PProd.mk
                        (PProd.mk
                          (PProd.mk
                            (PProd.mk Live.erasedLast Live.maskExact)
                            Core0.LastCases.writeProjects)
                          Core0.LastCases.moveProjects)
                        Core0.LastCases.readProjects)
                      Core0.LastCases.lastUseChecks)
                    Core0.LastCases.forgedLast)
                  Core0.LastCases.reassignmentBad)
                Core0.LastCases.savedFallBad)
              Core0.LastCases.savedBreakBad)
            Core0.LastCases.oneArmBad)
          Core0.LastCases.cannotDelegateWriter)
        Core0.LastCases.discriminant)
      Core0.LastCases.indexedSibling)
    Core0.LastCases.ownedExitChecks

end Core0.LastCasesAssumptions

namespace Core0.PatternLoweringAssumptions

def audited :=
  PProd.mk
    (PProd.mk
      (PProd.mk
        (PProd.mk
          (PProd.mk
            (PProd.mk
              (PProd.mk
                (PProd.mk
                  (PProd.mk
                    (PProd.mk
                      (PProd.mk
                        (PProd.mk Core0.PatternLowering.agrees Core0.PatternLowering.live_root)
                        Core0.PatternLowering.live_move)
                      Core0.PatternLowering.legal_checks)
                    Core0.PatternLowering.conflict_excludes_every_post)
                  Core0.PatternLowering.exact_acceptance)
                Core0.PatternLowering.wrong_kind_is_observable)
              Core0.PatternLowering.identical_replacement_invalidates)
            Core0.PatternLowering.inactive_unread)
          Core0.PatternLowering.tag_protected)
        Core0.PatternLowering.narrow_anchor_misses_tag)
      Core0.PatternLowering.mut_conflict)
    Core0.PatternLowering.mut_after_last

end Core0.PatternLoweringAssumptions

namespace Core0.BridgeCasesAssumptions

def audited :=
  PProd.mk
    (PProd.mk
      (PProd.mk
        (PProd.mk
          (PProd.mk
            (PProd.mk
              (PProd.mk
                (PProd.mk
                  (PProd.mk
                    (PProd.mk
                      (PProd.mk
                        (PProd.mk
                          (PProd.mk
                            (PProd.mk
                              (PProd.mk
                                (PProd.mk
                                  (PProd.mk Core0.LowerCore.built Core0.LowerCore.layout_ok)
                                  Core0.CoreBridge.backward)
                                Core0.CoreBridge.simulate)
                              Core0.CoreBridge.preserve_failure)
                            Core0.CoreBridge.preserve_store)
                          Core0.CoreBridge.source_safety)
                        Core0.BridgeCases.unsupported_call)
                      Core0.BridgeCases.unsupported_view)
                    Core0.BridgeCases.empty_loop_back_edge)
                  Core0.BridgeCases.emitted)
                Core0.BridgeCases.positive_run)
              Core0.BridgeCases.negative_run)
            Core0.BridgeCases.graph_result)
          Core0.BridgeCases.no_bad_certificate)
        Core0.BridgeCases.bad_is_translated)
      Core0.BridgeCases.certified_target)
    Core0.BridgeCases.safe_original

end Core0.BridgeCasesAssumptions

namespace Core0.DropCasesAssumptions

def audited :=
  PProd.mk
    (PProd.mk
      (PProd.mk
        (PProd.mk
          (PProd.mk
            (PProd.mk
              (PProd.mk
                (PProd.mk
                  (PProd.mk
                    (PProd.mk
                      (PProd.mk @Core0.Effects.clearSound Core0.Lifetime.planExact)
                      Core0.Lifetime.drainExact)
                    Core0.Lifetime.orderedStep)
                  Core0.Lifetime.allPrefixes)
                Core0.Lifetime.plainLift)
              Core0.Lifetime.finiteClosed)
            Core0.DropCases.blockSafe)
          Core0.DropCases.replacementOrder)
        Core0.DropCases.failedHookNoInstall)
      Core0.DropCases.skipMoved)
    Core0.DropCases.popAfterDefer

end Core0.DropCasesAssumptions

namespace Core0.SelectionAssumptions

def audited :=
  PProd.mk
    (PProd.mk
      (PProd.mk
        (PProd.mk
          (PProd.mk
            (PProd.mk Core0.Selection.selectionExact Core0.Selection.firstChecks)
            Core0.Selection.indexedBad)
          Core0.Selection.selectsSecond)
        Core0.Selection.atLength)
      Core0.Selection.malformedSigned)
    Core0.Selection.convertedMax

end Core0.SelectionAssumptions

namespace Core0.ModulesAssumptions

def audited :=
  PProd.mk
    (PProd.mk
      (PProd.mk
        (PProd.mk
          (PProd.mk
            (PProd.mk
              (PProd.mk Core0.Modular.link Core0.Modular.linkClosed)
              Core0.Modular.segments)
            Core0.Modules.oneBody)
          Core0.Modules.twoSitesAndRecursion)
        Core0.Modules.recursiveReturns)
      Core0.Modules.viewBody)
    Core0.Modules.linkView

end Core0.ModulesAssumptions

namespace Core0.LoopsAssumptions

def audited :=
  PProd.mk
    (PProd.mk Core0.Loops.inductionAtCut Core0.Loops.body)
    Core0.Loops.loopCertificate

end Core0.LoopsAssumptions

namespace Core0.UsizeAssumptions

def audited :=
  PProd.mk
    (PProd.mk
      (PProd.mk Core0.Usize.boundsIff Core0.Selection.selectionExact)
      Core0.Selection.malformedSigned)
    Core0.Selection.convertedMax

end Core0.UsizeAssumptions

namespace Core0.CapturePrefixAssumptions

def audited :=
  PProd.mk
    (PProd.mk
      (PProd.mk
        (PProd.mk
          (PProd.mk
            (PProd.mk
              (PProd.mk
                (PProd.mk
                  Core0.CapturePrefix.shapeEqSpec
                  Core0.CapturePrefix.capturePrefixSpec)
                Core0.CapturePrefix.prefixLengths)
              Core0.CapturePrefix.prefixSuffixes)
            Core0.CapturePrefix.forwardedSlots)
          Core0.CapturePrefix.passageIff)
        Core0.CapturePrefix.mixedSuffixes)
      Core0.CapturePrefix.boundaryCases)
    Core0.CapturePrefix.laterMismatch

end Core0.CapturePrefixAssumptions

namespace Core0.GraphCheckAssumptions

def audited :=
  PProd.mk
    (PProd.mk
      (PProd.mk
        (PProd.mk
          (PProd.mk
            (PProd.mk
              (PProd.mk
                (PProd.mk
                  (PProd.mk
                    (PProd.mk
                      (PProd.mk
                        (PProd.mk
                          (PProd.mk
                            (PProd.mk
                              (PProd.mk
                                (PProd.mk
                                  (PProd.mk
                                    Core0.GraphCheck.atomInferSound
                                    Core0.GraphCheck.writeInferSound)
                                  Core0.GraphCheck.localAccess)
                                Core0.GraphCheck.paramAccess)
                              Core0.GraphCheck.symAtomSound)
                            Core0.GraphCheck.symWriteSound)
                          Core0.GraphCheck.localStable)
                        Core0.GraphCheck.validatedFunction)
                      Core0.GraphCheck.mainStable)
                    Core0.GraphCheck.validatedCertified)
                  Core0.GraphCheck.Controls.accepted)
                Core0.GraphCheck.Controls.certifiedGraph)
              Core0.GraphCheck.Controls.runs)
            Core0.GraphCheck.Controls.readBeforeWrite)
          Core0.GraphCheck.Controls.sharedWrite)
        Core0.GraphCheck.Controls.missingTable)
      Core0.GraphCheck.Controls.wrongFinalFacts)
    Core0.GraphCheck.Controls.wrongResultShape

end Core0.GraphCheckAssumptions

namespace Core0.GraphCallAssumptions

def audited :=
  PProd.mk
    (PProd.mk
      (PProd.mk
        (PProd.mk
          (PProd.mk
            (PProd.mk
              (PProd.mk
                (PProd.mk
                  (PProd.mk
                    (PProd.mk
                      (PProd.mk
                        (PProd.mk
                          (PProd.mk
                            (PProd.mk
                              Core0.GraphCall.reserveShift
                              Core0.GraphCall.symInputsSound)
                            Core0.GraphCall.argAtomSound)
                          Core0.GraphCall.frameStable)
                        Core0.GraphCall.validatedFn2)
                      Core0.GraphCall.validated2Certified)
                    Core0.GraphCall.Controls.accepted)
                  Core0.GraphCall.Controls.certifiedGraph)
                Core0.GraphCall.Controls.runs)
              Core0.GraphCall.Controls.moveWhileLent)
            Core0.GraphCall.Controls.lendUninitialized)
          Core0.GraphCall.Controls.aliasedExclusive)
        Core0.GraphCall.Controls.aliasBoundary)
      Core0.GraphCall.Controls.moveBoundary)
    Core0.GraphCall.Controls.sharedCalleeWrite

end Core0.GraphCallAssumptions

namespace Core0.GraphForwardAssumptions

def audited :=
  PProd.mk
    (PProd.mk
      (PProd.mk
        (PProd.mk
          (PProd.mk
            (PProd.mk
              (PProd.mk
                (PProd.mk
                  (PProd.mk
                    (PProd.mk
                      (PProd.mk
                        (PProd.mk
                          (PProd.mk
                            Core0.GraphForward.reserveDisjoint
                            Core0.GraphForward.compatReal)
                          Core0.GraphForward.reserveReal)
                        Core0.GraphForward.symInputs2Sound)
                      Core0.GraphForward.argAtom2Sound)
                    Core0.GraphForward.frame3Stable)
                  Core0.GraphForward.validated3Fn)
                Core0.GraphForward.validated3Certified)
              Core0.GraphForward.Controls.accepted)
            Core0.GraphForward.Controls.certifiedGraph)
          Core0.GraphForward.Controls.runs)
        Core0.GraphForward.Controls.aliasBoundary)
      Core0.GraphForward.Controls.upgradeBoundary)
    Core0.GraphForward.Controls.callerAlias

end Core0.GraphForwardAssumptions

namespace Core0.NestedLoansAssumptions

def audited :=
  PProd.mk
    (PProd.mk
      (PProd.mk
        (PProd.mk
          (PProd.mk
            (PProd.mk
              (PProd.mk
                (PProd.mk
                  (PProd.mk
                    Core0.NestedLoans.reachesContinuation
                    Core0.NestedLoans.checkedOperand)
                  Core0.NestedLoans.checkedDescendant)
                Core0.NestedLoans.descendantCompatible)
              Core0.NestedLoans.ThreeSlots.noTable)
            Core0.NestedLoans.ThreeSlots.sameRoot)
          Core0.NestedLoans.ThreeSlots.disjointOperand)
        Core0.NestedLoans.ThreeSlots.accepted)
      Core0.NestedLoans.ThreeSlots.safe)
    Core0.NestedLoans.ThreeSlots.result

end Core0.NestedLoansAssumptions

namespace Core0.GraphNestedAssumptions

def audited :=
  PProd.mk
    (PProd.mk
      (PProd.mk
        (PProd.mk
          (PProd.mk
            (PProd.mk
              (PProd.mk
                (PProd.mk
                  (PProd.mk
                    (PProd.mk
                      (PProd.mk
                        (PProd.mk
                          (PProd.mk
                            Core0.GraphNested.reserveProtect
                            Core0.GraphNested.inputsProtect)
                          Core0.GraphNested.scopeLLayers)
                        Core0.GraphNested.nestedReserve)
                      Core0.GraphNested.nestedInputs)
                    Core0.GraphNested.nestedAtom)
                  Core0.GraphNested.frame4Stable)
                Core0.GraphNested.validated4Fn)
              Core0.GraphNested.validated4Certified)
            Core0.GraphNested.Controls.accepted)
          Core0.GraphNested.Controls.certifiedGraph)
        Core0.GraphNested.Controls.runs)
      Core0.GraphNested.Controls.pendingBoundary)
    Core0.GraphNested.Controls.needsNesting

end Core0.GraphNestedAssumptions

namespace Core0.GraphScopeAssumptions

def audited :=
  PProd.mk
    (PProd.mk
      (PProd.mk
        (PProd.mk
          (PProd.mk
            (PProd.mk
              (PProd.mk
                (PProd.mk
                  (PProd.mk
                    (PProd.mk Core0.GraphScope.rscopeShape Core0.GraphScope.slookPar)
                    Core0.GraphScope.slookKid)
                  Core0.GraphScope.sauthSound)
                Core0.GraphScope.reserveReal3)
              Core0.GraphScope.symInputs3Sound)
            Core0.GraphScope.symAtom3Sound)
          Core0.GraphScope.symWrite3Sound)
        Core0.GraphScope.argAtom3Sound)
      Core0.GraphScope.nestedReserve5)
    Core0.GraphScope.nestedInputs5

end Core0.GraphScopeAssumptions

namespace Core0.GraphRegionAssumptions

def audited :=
  PProd.mk
    (PProd.mk
      (PProd.mk Core0.GraphRegion.frame5Stable Core0.GraphRegion.validated5Fn)
      Core0.GraphRegion.validated5Certified)
    (PProd.mk
      (PProd.mk
        (PProd.mk
          (PProd.mk
            (PProd.mk
              Core0.GraphRegion.Controls.accepted
              Core0.GraphRegion.Controls.certifiedGraph)
            Core0.GraphRegion.Controls.runs)
          Core0.GraphRegion.Controls.borrowBoundary)
        Core0.GraphRegion.Controls.levelsChecked)
      Core0.GraphRegion.Controls.needsRegions)

end Core0.GraphRegionAssumptions

namespace Core0.GraphViewAssumptions

def audited :=
  PProd.mk
    (PProd.mk
      (PProd.mk
        (PProd.mk
          (PProd.mk
            (PProd.mk
              (PProd.mk
                (PProd.mk
                  (PProd.mk Core0.GraphView.selectorBSpec Core0.GraphView.validOriginBSpec)
                  Core0.GraphView.pathsOfComplete)
                Core0.GraphView.originLocksReal)
              Core0.GraphView.viewBack)
            Core0.GraphView.calleeView)
          Core0.GraphView.frame6Stable)
        Core0.GraphView.validated6Fn)
      Core0.GraphView.validated6Certified)
    (PProd.mk
      (PProd.mk
        (PProd.mk
          (PProd.mk
            (PProd.mk
              Core0.GraphView.Controls.accepted
              Core0.GraphView.Controls.certifiedGraph)
            Core0.GraphView.Controls.runs)
          Core0.GraphView.Controls.viewBoundary)
        Core0.GraphView.Controls.everySelection)
      Core0.GraphView.Controls.needsViews)

end Core0.GraphViewAssumptions

namespace Core0.GraphJobsAssumptions

def audited :=
  PProd.mk
    (PProd.mk
      (PProd.mk
        (PProd.mk
          (PProd.mk
            (PProd.mk
              (PProd.mk
                (PProd.mk Core0.GraphJobs.frame7_cons Core0.GraphJobs.eff7)
                Core0.GraphJobs.valueEqbSpec)
              Core0.GraphJobs.jobEqbSpec)
            Core0.GraphJobs.present7In)
          Core0.GraphJobs.jobsOkCons)
        Core0.GraphJobs.sauthOwner)
      Core0.GraphJobs.retireSound)
    Core0.GraphJobs.viewBack7

end Core0.GraphJobsAssumptions

namespace Core0.ReturnedOriginAssumptions

def audited :=
  PProd.mk
    (PProd.mk
      (PProd.mk
        (PProd.mk Core0.ReturnedOrigin.no_table Core0.ReturnedOrigin.accepted)
        Core0.ReturnedOrigin.safe)
      Core0.ReturnedOrigin.result)
    Core0.ReturnedOrigin.after_release

end Core0.ReturnedOriginAssumptions

namespace Core0.GraphLoopAssumptions

def audited :=
  PProd.mk
    (PProd.mk
      (PProd.mk
        (PProd.mk
          (PProd.mk
            (PProd.mk
              (PProd.mk
                (PProd.mk Core0.GraphLoop.Steps.unwindPop Core0.GraphLoop.Steps.endChild7)
                Core0.GraphLoop.obUnwind)
              Core0.GraphLoop.obJobs)
            Core0.GraphLoop.ob_at)
          Core0.GraphLoop.frame7Stable)
        Core0.GraphLoop.validated7Fn)
      Core0.GraphLoop.validated7Certified)
    (PProd.mk
      (PProd.mk
        (PProd.mk
          (PProd.mk
            (PProd.mk
              (PProd.mk
                (PProd.mk
                  Core0.GraphLoop.Controls.loop_accepted
                  Core0.GraphLoop.Controls.loop_certified)
                Core0.GraphLoop.Controls.loop_runs)
              Core0.GraphLoop.Controls.loop_needs_jobs)
            Core0.GraphLoop.Controls.retire_boundary)
          Core0.GraphLoop.Controls.retire_runs)
        Core0.GraphLoop.Controls.job_boundary)
      Core0.GraphLoop.Controls.perform_runs)

end Core0.GraphLoopAssumptions

namespace Core0.GraphNamesAssumptions

def audited :=
  PProd.mk
    (PProd.mk
      (PProd.mk
        (PProd.mk
          (PProd.mk
            (PProd.mk
              (PProd.mk
                (PProd.mk
                  (PProd.mk
                    (PProd.mk
                      (PProd.mk
                        (PProd.mk
                          (PProd.mk
                            (PProd.mk
                              (PProd.mk
                                (PProd.mk
                                  (PProd.mk
                                    (PProd.mk
                                      (PProd.mk
                                        (PProd.mk
                                          (PProd.mk
                                            Core0.GraphNames.renv_bind
                                            Core0.GraphNames.nrel_empty)
                                          Core0.GraphNames.nrel_bind)
                                        Core0.GraphNames.nrel_change)
                                      Core0.GraphNames.nrel_writers)
                                    Core0.GraphNames.named_rel)
                                  Core0.GraphNames.guarding_rel)
                                Core0.GraphNames.effective_rel)
                              Core0.GraphNames.guarded_rel)
                            Core0.GraphNames.authorize_same)
                          Core0.GraphNames.reserve_same)
                        Core0.GraphNames.atom_same)
                      Core0.GraphNames.write_same)
                    Core0.GraphNames.inputs_same)
                  Core0.GraphNames.eff_same)
                Core0.GraphNames.nclear_sound)
              Core0.GraphNames.top_atom_sound)
            Core0.GraphNames.top_write_sound)
          Core0.GraphNames.owner_sound)
        Core0.GraphNames.place_readyb_sound)
      Core0.GraphNames.jobs8_cons)
    Core0.GraphNames.snm_eqb_spec

end Core0.GraphNamesAssumptions

namespace Core0.GraphIndexAssumptions

def audited :=
  Core0.GraphIndex.present8In

end Core0.GraphIndexAssumptions

namespace Core0.GraphPrivateAssumptions

def audited :=
  PProd.mk
    (PProd.mk
      (PProd.mk
        (PProd.mk
          (PProd.mk
            (PProd.mk
              (PProd.mk
                (PProd.mk
                  (PProd.mk
                    (PProd.mk
                      (PProd.mk
                        (PProd.mk
                          (PProd.mk Core0.GraphPrivate.dec_job Core0.GraphPrivate.unwind_pop8)
                          Core0.GraphPrivate.end_child8)
                        Core0.GraphPrivate.call_reserve8)
                      Core0.GraphPrivate.ob_unwind8)
                    Core0.GraphPrivate.ob_jobs8)
                  Core0.GraphPrivate.view_back8)
                Core0.GraphPrivate.ob_compute8)
              Core0.GraphPrivate.ob_deliverI)
            Core0.GraphPrivate.ob_select)
          Core0.GraphPrivate.ob_gather8)
        Core0.GraphPrivate.ob_gatherV8)
      Core0.GraphPrivate.ob_at8)
    Core0.GraphPrivate.frame8_stable

end Core0.GraphPrivateAssumptions

namespace Core0.GraphSelectAssumptions

def audited :=
  PProd.mk
    (PProd.mk
      (PProd.mk
        (PProd.mk
          (PProd.mk
            (PProd.mk
              (PProd.mk
                (PProd.mk
                  (PProd.mk
                    (PProd.mk
                      (PProd.mk
                        (PProd.mk
                          (PProd.mk
                            (PProd.mk
                              (PProd.mk
                                (PProd.mk
                                  Core0.GraphSelect.validated8_fn
                                  Core0.GraphSelect.validated8_certified)
                                Core0.GraphSelect.Controls.shared_accepted)
                              Core0.GraphSelect.Controls.shared_certified)
                            Core0.GraphSelect.Controls.shared_runs)
                          Core0.GraphSelect.Controls.shared_late_rejected)
                        Core0.GraphSelect.Controls.shared_late_runs)
                      Core0.GraphSelect.Controls.shared_late_uncertified)
                    Core0.GraphSelect.Controls.shared_needs_names)
                  Core0.GraphSelect.Controls.private_accepted)
                Core0.GraphSelect.Controls.private_certified)
              Core0.GraphSelect.Controls.private_runs)
            Core0.GraphSelect.Controls.private_direct_rejected)
          Core0.GraphSelect.Controls.private_direct_runs)
        Core0.GraphSelect.Controls.index_bounds)
      Core0.GraphSelect.Controls.shared_protects)
    Core0.GraphSelect.Controls.index_needs_slice4

end Core0.GraphSelectAssumptions

namespace Core0.GraphClosureAssumptions

def audited :=
  PProd.mk
    (PProd.mk
      (PProd.mk
        (PProd.mk
          (PProd.mk
            (PProd.mk
              (PProd.mk
                (PProd.mk
                  Core0.GraphClosure.Contracts.obligation_mono
                  Core0.GraphClosure.Contracts.closure_parts)
                Core0.GraphClosure.ob_rest)
              Core0.GraphClosure.ob_jobsc)
            Core0.GraphClosure.ob_inst)
          Core0.GraphClosure.ob_val)
        Core0.GraphClosure.ob_cap)
      Core0.GraphClosure.ob_clo)
    Core0.GraphClosure.frame9_stable

end Core0.GraphClosureAssumptions

namespace Core0.GraphCaptureAssumptions

def audited :=
  PProd.mk
    (PProd.mk
      (PProd.mk
        (PProd.mk
          (PProd.mk
            (PProd.mk
              (PProd.mk
                Core0.GraphCapture.validated9_fn
                Core0.GraphCapture.validated9_certified)
              Core0.GraphCapture.Controls.closure_accepted)
            Core0.GraphCapture.Controls.closure_certified)
          Core0.GraphCapture.Controls.closure_runs)
        Core0.GraphCapture.Controls.closure_boundaries)
      Core0.GraphCapture.Controls.closure_needs_slice4b)
    Core0.GraphCapture.Controls.capture_order

end Core0.GraphCaptureAssumptions

namespace Core0.GraphCallbackAssumptions

def audited :=
  PProd.mk
    (PProd.mk
      (PProd.mk
        (PProd.mk
          (PProd.mk
            (PProd.mk
              (PProd.mk
                (PProd.mk
                  (PProd.mk
                    (PProd.mk
                      (PProd.mk
                        (PProd.mk
                          (PProd.mk
                            @Core0.GraphCallback.formalsEqbSpec
                            @Core0.GraphCallback.ownedEqbSpec)
                          @Core0.GraphCallback.freeSame)
                        @Core0.GraphCallback.freeConts)
                      @Core0.GraphCallback.deliverRel)
                    @Core0.GraphCallback.plainTop)
                  @Core0.GraphCallback.computeRel)
                @Core0.GraphCallback.gatherRel)
              @Core0.GraphCallback.inputsSig)
            @Core0.GraphCallback.liftPush)
          @Core0.GraphCallback.lift)
        @Core0.GraphCallback.instFun)
      @Core0.GraphCallback.nodeConts)
    @Core0.GraphCallback.atRel

end Core0.GraphCallbackAssumptions

namespace Core0.GraphJoinAssumptions

def audited :=
  PProd.mk
    (PProd.mk
      (PProd.mk Core0.GraphJoin.bothRequired Core0.GraphJoin.distinctJobs)
      Core0.GraphJoin.identicalJobs)
    Core0.GraphJoin.branchTraces

end Core0.GraphJoinAssumptions

namespace Core0.GraphApplyAssumptions

def audited :=
  PProd.mk
    (PProd.mk
      (PProd.mk
        (PProd.mk
          (PProd.mk
            (PProd.mk
              (PProd.mk
                (PProd.mk
                  (PProd.mk
                    (PProd.mk @Core0.GraphApply.inv9Shape @Core0.GraphApply.stepRel)
                    @Core0.GraphApply.liftedStable)
                  @Core0.GraphApply.frame9Fn)
                @Core0.GraphApply.validated10Fn)
              @Core0.GraphApply.validated10Certified)
            Core0.GraphApply.Controls.callbackAccepted)
          Core0.GraphApply.Controls.callbackCertified)
        Core0.GraphApply.Controls.callbackRuns)
      Core0.GraphApply.Controls.callbackBoundaries)
    Core0.GraphApply.Controls.callbackNeedsSlice4c

end Core0.GraphApplyAssumptions

namespace Core0.GraphScopedAssumptions

def audited :=
  PProd.mk
    (PProd.mk
      (PProd.mk
        (PProd.mk
          (PProd.mk
            (PProd.mk
              (PProd.mk
                (PProd.mk
                  (PProd.mk
                    (PProd.mk
                      (PProd.mk
                        (PProd.mk
                          (PProd.mk
                            (PProd.mk
                              Core0.GraphScoped.scoped_cont_in
                              Core0.GraphScoped.append_payload)
                            Core0.GraphScoped.scoped_back_single)
                          Core0.GraphScoped.scoped_back_frame)
                        Core0.GraphScoped.scoped_access)
                      Core0.GraphScoped.scoped_move)
                    Core0.GraphScoped.Controls.accepts)
                  Core0.GraphScoped.Controls.cannot_mix_rows)
                Core0.GraphScoped.Controls.needs_initialized_result)
              Core0.GraphScoped.Controls.restricted)
            Core0.GraphScoped.Controls.handoff)
          Core0.GraphScoped.Controls.malformed)
        Core0.GraphScoped.Controls.exclusion)
      Core0.GraphScoped.Controls.checked_frame)
    Core0.GraphScoped.Controls.delegated

end Core0.GraphScopedAssumptions

namespace Core0.GraphHandoffAssumptions

def audited :=
  PProd.mk
    (PProd.mk
      (PProd.mk
        (PProd.mk
          (PProd.mk
            (PProd.mk
              (PProd.mk
                (PProd.mk
                  (PProd.mk
                    (PProd.mk
                      (PProd.mk
                        (PProd.mk
                          (PProd.mk
                            (PProd.mk
                              (PProd.mk
                                @Core0.GraphHandoff.callee_scoped
                                @Core0.GraphHandoff.frame11_stable)
                              @Core0.GraphHandoff.frame11_fn)
                            @Core0.GraphHandoff.validated11_fn)
                          @Core0.GraphHandoff.inv11_shape)
                        @Core0.GraphHandoff.lifted_stable11)
                      @Core0.GraphHandoff.validated11_fn_cb)
                    Core0.GraphHandoff.Controls.accepted)
                  Core0.GraphHandoff.Controls.certified_good)
                Core0.GraphHandoff.Controls.runs)
              Core0.GraphHandoff.Controls.after_end)
            Core0.GraphHandoff.Controls.escape)
          Core0.GraphHandoff.Controls.frozen_inside)
        Core0.GraphHandoff.Controls.two_origins)
      Core0.GraphHandoff.Controls.rejected)
    Core0.GraphHandoff.Controls.frozen

end Core0.GraphHandoffAssumptions

namespace Core0.GraphWatchAssumptions

def audited :=
  PProd.mk
    (PProd.mk
      (PProd.mk
        (PProd.mk
          (PProd.mk
            (PProd.mk
              (PProd.mk
                Core0.GraphWatch.Controls.named_is_the_parameter_part
                Core0.GraphWatch.Controls.accepted)
              Core0.GraphWatch.Controls.certified_good)
            Core0.GraphWatch.Controls.runs)
          Core0.GraphWatch.Controls.late_rejected)
        Core0.GraphWatch.Controls.late_runs)
      Core0.GraphWatch.Controls.stale_rejected)
    Core0.GraphWatch.Controls.stale_runs

end Core0.GraphWatchAssumptions

namespace Core0.CleanupRunsAssumptions

def audited :=
  PProd.mk
    (PProd.mk
      (PProd.mk
        (PProd.mk
          (PProd.mk
            (PProd.mk
              (PProd.mk Core0.CleanupRuns.wrongExcludesCertificate Core0.CleanupRuns.readFirst)
              Core0.CleanupRuns.writeFirst)
            Core0.CleanupRuns.writeFirstUncertified)
          Core0.CleanupRuns.Loop.printed)
        Core0.CleanupRuns.Loop.entered)
      Core0.CleanupRuns.Loop.enteredUncertified)
    Core0.CleanupRuns.Loop.rejected

end Core0.CleanupRunsAssumptions
