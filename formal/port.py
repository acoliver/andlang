"""Inventory Rocq audit entry points and their explicit Lean replay requirements.

This migration tool reports correspondence claims, never equivalence or certification.
The kernel, not this inventory, checks the Lean theorems. Give no credit for Z3.
"""
import argparse
from pathlib import Path
import re
import subprocess

FORMAL = Path(__file__).resolve().parent
# Keys are actual Rocq identifiers. Repeated report aliases do not add obligations.
MAP = {
    "core0_safety": "Core0.core0_safety",
    "core1_safety": "Core1.core1_safety",
    "core2_safety": "Core2.core2_safety",
    "byte_is_evidence": "Pilot.Historical.byteIsEvidence",
    "byte_is_body": "Pilot.Historical.byteIsBody",
    "byte_is_predicate": "Pilot.Historical.byteIsPredicate",
    "byte_is_ensures": "Pilot.Historical.byteIsEnsures",
    "byte_is_adequate": "Pilot.Historical.byteIsAdequate",
    "same_bytes_full": "Pilot.Historical.sameBytesFull",
    "index_guarantees": "Core2.IndexSoundness.indexGuarantees",
    "same_bytes_rejects_requires": "Pilot.Historical.sameBytesRejectsRequires",
    "same_bytes_boundary": "Pilot.Historical.sameBytesBoundary",
    "bytes_at_body": "Pilot.Historical.bytesAtBody",
    "bytes_at_rejects_requires": "Pilot.Historical.bytesAtRejectsRequires",
    "bytes_at_predicate": "Pilot.Historical.bytesAtPredicate",
    "bytes_at_ensures": "Pilot.Historical.bytesAtEnsures",
    "bytes_at_adequate": "Pilot.Historical.bytesAtAdequate",
}
# A mapping is specific to a module. Never let a repeated local name like
# 'audited' accidentally count for every importer.
DIRECT = {
    "theories/Assumptions.v": {"core0_safety"},
    "theories/Core1Assumptions.v": {"core1_safety"},
    "theories/Core2Assumptions.v": {"core2_safety"},
    "pilot/ByteIsAssumptions.v": {"byte_is_evidence"},
    "pilot/SameBytesAssumptions.v": {"same_bytes_boundary"},
    "theories/IndexAssumptions.v": {"index_guarantees"},
    "pilot/SameBytesFullAssumptions.v": {"same_bytes_full"},
    "pilot/SameBytesRequiresAssumptions.v": {"same_bytes_rejects_requires"},
    "pilot/BytesAtAssumptions.v": {k for k in MAP if k.startswith("bytes_at_")},
}


# Each member of an audit command names its own Lean targets. A member mapped
# to None stays unmapped, and a changed member set fails.
GROUPS = {
    "theories/GraphHandoffAssumptions.v": {"validate11_conservative": {
        "validate11_conservative": "Validator.Handoff.validate11_conservative",
    }},
    "theories/ArgumentLoanAssumptions.v": {"audited": {
        "argument_protected": "Core2.ArgumentLoan.argumentProtected",
        "Core2Examples.defs_typed": "Core2.Examples.defsTyped",
        "shared_then_read": "Core2.ArgumentLoan.sharedThenRead",
        "copy_then_write": "Core2.ArgumentLoan.copyThenWrite",
        "shared_then_write_rejected": "Core2.ArgumentLoan.sharedThenWriteRejected",
        "disjoint_move": "Core2.ArgumentLoan.disjointMove",
        "shared_then_move_rejected": "Core2.ArgumentLoan.sharedThenMoveRejected",
        "copy_result": "Core2.ArgumentLoan.copyResult",
    }},
    "theories/ArgumentArityAssumptions.v": {"audited": {
        "planned_lend": "Core2.ArgumentArity.plannedLend",
        "owned_operand_typed": "Core2.ArgumentArity.ownedOperandTyped",
        "operand_reservation": "Core2.ArgumentArity.operandReservation",
        "nested_mut_disjoint": "Core2.ArgumentArity.nestedMutDisjoint",
        "shared_writer_any_arity": "Core2.ArgumentArity.sharedWriterAnyArity",
        "three_slot_writer": "Core2.ArgumentArity.threeSlotWriter",
        "three_slot_reader": "Core2.ArgumentArity.threeSlotReader",
        "middle_conflict": "Core2.ArgumentArity.middleConflict",
        "middle_disjoint": "Core2.ArgumentArity.middleDisjoint",
    }},
    "theories/NestedTakeAssumptions.v": {"audited": {
        "functions_typed": "Core2.NestedTake.functionsTyped",
        "different_root_typed": "Core2.NestedTake.differentRootTyped",
        "same_root_rejected": "Core2.NestedTake.sameRootRejected",
        "different_root_result": "Core2.NestedTake.differentRootResult",
    }},
    "theories/ArgumentThirdAssumptions.v": {"audited": {
        "Core2Examples.writer_typed": "Core2.Examples.writerTyped",
        "NestedTake.read_typed": "Core2.NestedTake.readTyped",
        "NestedTake.read_slot": "Core2.NestedTake.readSlot",
        "nested_change_disjoint": "Core2.ArgumentThird.nestedChangeDisjoint",
        "third_outer_typed": "Core2.ArgumentThird.thirdOuterTyped",
        "third_functions_typed": "Core2.ArgumentThird.thirdFunctionsTyped",
        "third_outer_inputs": "Core2.ArgumentThird.thirdOuterInputs",
        "second_writer_inputs": "Core2.ArgumentThird.secondWriterInputs",
        "second_writer_typed": "Core2.ArgumentThird.secondWriterTyped",
        "store_third_typed": "Core2.ArgumentThird.storeThirdTyped",
        "third_disjoint_typed": "Core2.ArgumentThird.thirdDisjointTyped",
        "third_disjoint_result": "Core2.ArgumentThird.thirdDisjointResult",
        "third_plan": "Core2.ArgumentThird.thirdPlan",
        "third_same_root_rejected": "Core2.ArgumentThird.thirdSameRootRejected",
        "sequenced_typed": "Core2.ArgumentThird.sequencedTyped",
        "sequenced_result": "Core2.ArgumentThird.sequencedResult",
    }},
    "theories/CanonicalAssumptions.v": {"audited": {
        "transfer_perm": "Canonical.transferPerm",
        "transfer_ordered": "Canonical.transferOrdered",
        "canonical": "Canonical.canonical",
        "generated_ordered": "Canonical.generatedOrdered",
    }},
    "theories/GenerateAssumptions.v": {"audited": {
        "generated": "Generate.generated",
        "rejection": "Generate.rejection",
        "terminates": "Generate.terminates",
        "complete": "Generate.complete",
    }},
    "theories/OriginOrderAssumptions.v": {"audited": {
        "reflexive": "OriginOrder.reflexive",
        "transitive": "OriginOrder.transitive",
        "monotone": "OriginOrder.monotone",
        "compressed": "OriginOrder.compressed",
        "Cases.no_common_state": "OriginOrder.Cases.noCommonState",
    }},
    "theories/OriginsAssumptions.v": {"audited": {
        "origin_safety": "Origins.originSafety",
        "invalidation_exact": "Origins.invalidationExact",
    }},
    "theories/CleanupRunsAssumptions.v": {"audited": {
        "wrong_excludes_certificate": "Core0.CleanupRuns.wrongExcludesCertificate",
        "read_first": "Core0.CleanupRuns.readFirst",
        "write_first": "Core0.CleanupRuns.writeFirst",
        "write_first_uncertified": "Core0.CleanupRuns.writeFirstUncertified",
        "Loop.printed": "Core0.CleanupRuns.Loop.printed",
        "Loop.entered": "Core0.CleanupRuns.Loop.entered",
        "Loop.entered_uncertified": "Core0.CleanupRuns.Loop.enteredUncertified",
        "Loop.rejected": "Core0.CleanupRuns.Loop.rejected",
    }},
    "theories/LastCasesAssumptions.v": {"audited": {
        "Live.erased_last": "Live.erasedLast",
        "Live.mask_exact": "Live.maskExact",
        "write_projects": "Core0.LastCases.writeProjects",
        "move_projects": "Core0.LastCases.moveProjects",
        "read_projects": "Core0.LastCases.readProjects",
        "last_use_checks": "Core0.LastCases.lastUseChecks",
        "forged_last": "Core0.LastCases.forgedLast",
        "reassignment_bad": "Core0.LastCases.reassignmentBad",
        "saved_fall_bad": "Core0.LastCases.savedFallBad",
        "saved_break_bad": "Core0.LastCases.savedBreakBad",
        "one_arm_bad": "Core0.LastCases.oneArmBad",
        "cannot_delegate_writer": "Core0.LastCases.cannotDelegateWriter",
        "discriminant": "Core0.LastCases.discriminant",
        "indexed_sibling": "Core0.LastCases.indexedSibling",
        "owned_exit_checks": "Core0.LastCases.ownedExitChecks",
    }},
    "theories/DropCasesAssumptions.v": {"audited": {
        "Effects.clear_sound": "Core0.Effects.clearSound",
        "Lifetime.plan_exact": "Core0.Lifetime.planExact",
        "Lifetime.drain_exact": "Core0.Lifetime.drainExact",
        "Lifetime.ordered_step": "Core0.Lifetime.orderedStep",
        "Lifetime.all_prefixes": "Core0.Lifetime.allPrefixes",
        "Lifetime.plain_lift": "Core0.Lifetime.plainLift",
        "Lifetime.finite_closed": "Core0.Lifetime.finiteClosed",
        "block_safe": "Core0.DropCases.blockSafe",
        "replacement_order": "Core0.DropCases.replacementOrder",
        "failed_hook_no_install": "Core0.DropCases.failedHookNoInstall",
        "skip_moved": "Core0.DropCases.skipMoved",
        "pop_after_defer": "Core0.DropCases.popAfterDefer",
    }},
    "theories/WitnessAssumptions.v": {"witness_safety": {
        "witness_safety": "Origins.witnessSafety",
    }},
    "theories/ValidatorAssumptions.v": {"audited": {
        "validate_exact": "Origins.validateExact",
        "validated_safety": "Origins.validatedSafety",
    }},
    "theories/ExitAssumptions.v": {"audited": {
        "exit_safety": "Core0.Exit.exitSafety",
        "exits_exact": "Core0.Exit.exitsExact",
        "no_iteration": "Core0.Exit.noIteration",
        "route_exact": "Core0.Exit.routeExact",
    }},
    "theories/DeferredAssumptions.v": {"defer_safety": {
        "defer_safety": "Core0.Deferred.deferSafety",
    }},
    "theories/DestructionAssumptions.v": {"audited": {
        "destruction_order": "Core0.Destruction.destructionOrder",
        "legal_trace": "Core0.Destruction.legalTrace",
    }},
    "theories/CapturesAssumptions.v": {"audited": {
        "capture_safety": "Core0.Captures.captureSafety",
        "footprint": "Core0.Captures.footprint",
    }},
    "theories/CapturePrefixAssumptions.v": {"audited": {
        "shape_eqb_spec": "Core0.CapturePrefix.shapeEqSpec",
        "capture_prefix_spec": "Core0.CapturePrefix.capturePrefixSpec",
        "prefix_lengths": "Core0.CapturePrefix.prefixLengths",
        "prefix_suffixes": "Core0.CapturePrefix.prefixSuffixes",
        "forwarded_slots": "Core0.CapturePrefix.forwardedSlots",
        "passage_iff": "Core0.CapturePrefix.passageIff",
        "mixed_suffixes": "Core0.CapturePrefix.mixedSuffixes",
        "boundary_cases": "Core0.CapturePrefix.boundaryCases",
        "later_mismatch": "Core0.CapturePrefix.laterMismatch",
    }},
    "theories/GraphCallAssumptions.v": {"audited": {
        "reserve_shift": "Core0.GraphCall.reserveShift",
        "sym_inputs_sound": "Core0.GraphCall.symInputsSound",
        "arg_atom_sound": "Core0.GraphCall.argAtomSound",
        "frame_stable": "Core0.GraphCall.frameStable",
        "validated_fn2": "Core0.GraphCall.validatedFn2",
        "validated2_certified": "Core0.GraphCall.validated2Certified",
        "Controls.accepted": "Core0.GraphCall.Controls.accepted",
        "Controls.certified_graph": "Core0.GraphCall.Controls.certifiedGraph",
        "Controls.runs": "Core0.GraphCall.Controls.runs",
        "Controls.move_while_lent": "Core0.GraphCall.Controls.moveWhileLent",
        "Controls.lend_uninitialized": "Core0.GraphCall.Controls.lendUninitialized",
        "Controls.aliased_exclusive": "Core0.GraphCall.Controls.aliasedExclusive",
        "Controls.alias_boundary": "Core0.GraphCall.Controls.aliasBoundary",
        "Controls.move_boundary": "Core0.GraphCall.Controls.moveBoundary",
        "Controls.shared_callee_write": "Core0.GraphCall.Controls.sharedCalleeWrite",
    }},
    "theories/GraphCheckAssumptions.v": {"audited": {
        "atom_infer_sound": "Core0.GraphCheck.atomInferSound",
        "write_infer_sound": "Core0.GraphCheck.writeInferSound",
        "local_access": "Core0.GraphCheck.localAccess",
        "param_access": "Core0.GraphCheck.paramAccess",
        "sym_atom_sound": "Core0.GraphCheck.symAtomSound",
        "sym_write_sound": "Core0.GraphCheck.symWriteSound",
        "local_stable": "Core0.GraphCheck.localStable",
        "validated_function": "Core0.GraphCheck.validatedFunction",
        "main_stable": "Core0.GraphCheck.mainStable",
        "validated_certified": "Core0.GraphCheck.validatedCertified",
        "Controls.accepted": "Core0.GraphCheck.Controls.accepted",
        "Controls.certified_graph": "Core0.GraphCheck.Controls.certifiedGraph",
        "Controls.runs": "Core0.GraphCheck.Controls.runs",
        "Controls.read_before_write": "Core0.GraphCheck.Controls.readBeforeWrite",
        "Controls.shared_write": "Core0.GraphCheck.Controls.sharedWrite",
        "Controls.missing_table": "Core0.GraphCheck.Controls.missingTable",
        "Controls.wrong_final_facts": "Core0.GraphCheck.Controls.wrongFinalFacts",
        "Controls.wrong_result_shape": "Core0.GraphCheck.Controls.wrongResultShape",
    }},
    "theories/LoopsAssumptions.v": {"audited": {
        "induction_at_cut": "Core0.Loops.inductionAtCut",
        "body": "Core0.Loops.body",
        "loop_certificate": "Core0.Loops.loopCertificate",
    }},
    "theories/ModulesAssumptions.v": {"audited": {
        "Modular.link": "Core0.Modular.link",
        "Modular.link_closed": "Core0.Modular.linkClosed",
        "Modular.segments": "Core0.Modular.segments",
        "one_body": "Core0.Modules.oneBody",
        "two_sites_and_recursion": "Core0.Modules.twoSitesAndRecursion",
        "recursive_returns": "Core0.Modules.recursiveReturns",
        "view_body": "Core0.Modules.viewBody",
        "link_view": "Core0.Modules.linkView",
    }},
    "theories/AdequacyAssumptions.v": {"audited": {
        "Finite.exact": "D028.Finite.exactCheck",
        "Finite.forbidden_exact": "D028.Finite.forbiddenExact",
        "Finite.clean_exact": "D028.Finite.cleanExact",
        "Debit.implementation": "D028.Debit.implementation",
        "Debit.refinement": "D028.Debit.refinement",
        "Debit.good_body_weak_summary": "D028.Debit.goodBodyWeakSummary",
        "Debit.unique": "D028.Debit.unique",
        "Debit.direct": "D028.Debit.direct",
        "Debit.alternate": "D028.Debit.alternate",
        "Lease.conditional": "D028.Lease.conditional",
        "Caller.filtered": "D028.Caller.filtered",
        "Interleaving.cyclic_order": "D028.Interleaving.cyclicOrder",
    }},
    "theories/GraphNestedAssumptions.v": {"audited": {
        "reserve_protect": "Core0.GraphNested.reserveProtect",
        "inputs_protect": "Core0.GraphNested.inputsProtect",
        "scopeL_layers": "Core0.GraphNested.scopeLLayers",
        "nested_reserve": "Core0.GraphNested.nestedReserve",
        "nested_inputs": "Core0.GraphNested.nestedInputs",
        "nested_atom": "Core0.GraphNested.nestedAtom",
        "frame4_stable": "Core0.GraphNested.frame4Stable",
        "validated4_fn": "Core0.GraphNested.validated4Fn",
        "validated4_certified": "Core0.GraphNested.validated4Certified",
        "Controls.accepted": "Core0.GraphNested.Controls.accepted",
        "Controls.certified_graph": "Core0.GraphNested.Controls.certifiedGraph",
        "Controls.runs": "Core0.GraphNested.Controls.runs",
        "Controls.pending_boundary": "Core0.GraphNested.Controls.pendingBoundary",
        "Controls.needs_nesting": "Core0.GraphNested.Controls.needsNesting",
    }},
    "theories/GraphScopeAssumptions.v": {"audited": {
        "rscope_shape": "Core0.GraphScope.rscopeShape",
        "slook_par": "Core0.GraphScope.slookPar",
        "slook_kid": "Core0.GraphScope.slookKid",
        "sauth_sound": "Core0.GraphScope.sauthSound",
        "reserve_real3": "Core0.GraphScope.reserveReal3",
        "sym_inputs3_sound": "Core0.GraphScope.symInputs3Sound",
        "sym_atom3_sound": "Core0.GraphScope.symAtom3Sound",
        "sym_write3_sound": "Core0.GraphScope.symWrite3Sound",
        "arg_atom3_sound": "Core0.GraphScope.argAtom3Sound",
        "nested_reserve5": "Core0.GraphScope.nestedReserve5",
        "nested_inputs5": "Core0.GraphScope.nestedInputs5",
    }},
    "theories/GraphRegionAssumptions.v": {"audited": {
        "frame5_stable": "Core0.GraphRegion.frame5Stable",
        "validated5_fn": "Core0.GraphRegion.validated5Fn",
        "validated5_certified": "Core0.GraphRegion.validated5Certified",
        "Controls.accepted": "Core0.GraphRegion.Controls.accepted",
        "Controls.certified_graph": "Core0.GraphRegion.Controls.certifiedGraph",
        "Controls.runs": "Core0.GraphRegion.Controls.runs",
        "Controls.borrow_boundary": "Core0.GraphRegion.Controls.borrowBoundary",
        "Controls.levels_checked": "Core0.GraphRegion.Controls.levelsChecked",
        "Controls.needs_regions": "Core0.GraphRegion.Controls.needsRegions",
    }},
    "theories/GraphViewAssumptions.v": {"audited": {
        "selectorb_spec": "Core0.GraphView.selectorBSpec",
        "valid_originb_spec": "Core0.GraphView.validOriginBSpec",
        "paths_of_complete": "Core0.GraphView.pathsOfComplete",
        "origin_locks_real": "Core0.GraphView.originLocksReal",
        "view_back": "Core0.GraphView.viewBack",
        "callee_view": "Core0.GraphView.calleeView",
        "frame6_stable": "Core0.GraphView.frame6Stable",
        "validated6_fn": "Core0.GraphView.validated6Fn",
        "validated6_certified": "Core0.GraphView.validated6Certified",
        "Controls.accepted": "Core0.GraphView.Controls.accepted",
        "Controls.certified_graph": "Core0.GraphView.Controls.certifiedGraph",
        "Controls.runs": "Core0.GraphView.Controls.runs",
        "Controls.view_boundary": "Core0.GraphView.Controls.viewBoundary",
        "Controls.every_selection": "Core0.GraphView.Controls.everySelection",
        "Controls.needs_views": "Core0.GraphView.Controls.needsViews",
    }},
    "theories/GraphJobsAssumptions.v": {"audited": {
        "frame7_cons": "Core0.GraphJobs.frame7_cons",
        "eff7": "Core0.GraphJobs.eff7",
        "value_eqb_spec": "Core0.GraphJobs.valueEqbSpec",
        "job_eqb_spec": "Core0.GraphJobs.jobEqbSpec",
        "present7_in": "Core0.GraphJobs.present7In",
        "jobs_ok_cons": "Core0.GraphJobs.jobsOkCons",
        "sauth_owner": "Core0.GraphJobs.sauthOwner",
        "retire_sound": "Core0.GraphJobs.retireSound",
        "view_back7": "Core0.GraphJobs.viewBack7",
    }},
    "theories/NestedLoansAssumptions.v": {"audited": {
        "reaches_continuation": "Core0.NestedLoans.reachesContinuation",
        "checked_operand": "Core0.NestedLoans.checkedOperand",
        "checked_descendant": "Core0.NestedLoans.checkedDescendant",
        "descendant_compatible": "Core0.NestedLoans.descendantCompatible",
        "ThreeSlots.no_table": "Core0.NestedLoans.ThreeSlots.noTable",
        "ThreeSlots.same_root": "Core0.NestedLoans.ThreeSlots.sameRoot",
        "ThreeSlots.disjoint_operand": "Core0.NestedLoans.ThreeSlots.disjointOperand",
        "ThreeSlots.accepted": "Core0.NestedLoans.ThreeSlots.accepted",
        "ThreeSlots.safe": "Core0.NestedLoans.ThreeSlots.safe",
        "ThreeSlots.result": "Core0.NestedLoans.ThreeSlots.result",
    }},
    "theories/GraphForwardAssumptions.v": {"audited": {
        "reserve_disjoint": "Core0.GraphForward.reserveDisjoint",
        "compat_real": "Core0.GraphForward.compatReal",
        "reserve_real": "Core0.GraphForward.reserveReal",
        "sym_inputs2_sound": "Core0.GraphForward.symInputs2Sound",
        "arg_atom2_sound": "Core0.GraphForward.argAtom2Sound",
        "frame3_stable": "Core0.GraphForward.frame3Stable",
        "validated3_fn": "Core0.GraphForward.validated3Fn",
        "validated3_certified": "Core0.GraphForward.validated3Certified",
        "Controls.accepted": "Core0.GraphForward.Controls.accepted",
        "Controls.certified_graph": "Core0.GraphForward.Controls.certifiedGraph",
        "Controls.runs": "Core0.GraphForward.Controls.runs",
        "Controls.alias_boundary": "Core0.GraphForward.Controls.aliasBoundary",
        "Controls.upgrade_boundary": "Core0.GraphForward.Controls.upgradeBoundary",
        "Controls.caller_alias": "Core0.GraphForward.Controls.callerAlias",
    }},
    "theories/GraphIndexAssumptions.v": {"audited": {
        "present8_in": "Validator.Row.present8In",
    }},
    "theories/PanicsAssumptions.v": {"audited": {
        "abort_safety": "Core0.Panics.abortSafety",
        "panic_exact": "Core0.Panics.panicExact",
    }},
    "theories/CallCasesAssumptions.v": {"audited": {
        "Effects.reachable_safe": "Core0.Effects.reachableSafe",
        "Effects.all_prefixes": "Core0.Effects.allPrefixes",
        "Effects.abort_source": "Core0.Effects.abortSource",
        "CallGraph.graph_safety": "Core0.CallGraph.graphSafety",
        "nested_checks": "Core0.CallCases.nestedChecks",
        "returned_view_checks": "Core0.CallCases.returnedViewChecks",
        "nested_read_checks": "Core0.CallCases.nestedReadChecks",
        "cannot_write_returned_origin": "Core0.CallCases.cannotWriteReturnedOrigin",
        "nested_writer": "Core0.CallCases.nestedWriter",
    }},
    "theories/SelectionAssumptions.v": {"audited": {
        "selection_exact": "Core0.Selection.selectionExact",
        "first_checks": "Core0.Selection.firstChecks",
        "indexed_bad": "Core0.Selection.indexedBad",
        "selects_second": "Core0.Selection.selectsSecond",
        "at_length": "Core0.Selection.atLength",
        "malformed_signed": "Core0.Selection.malformedSigned",
        "converted_max": "Core0.Selection.convertedMax",
    }},
    "theories/UsizeAssumptions.v": {"audited": {
        "bounds_iff": "Core0.Usize.boundsIff",
        "Selection.selection_exact": "Core0.Selection.selectionExact",
        "Selection.malformed_signed": "Core0.Selection.malformedSigned",
        "Selection.converted_max": "Core0.Selection.convertedMax",
    }},
    "theories/GraphJoinAssumptions.v": {"audited": {
        "both_required": "Validator.Join.bothRequired",
        "distinct_jobs": "Validator.Join.distinctJobs",
        "identical_jobs": "Validator.Join.identicalJobs",
        "branch_traces": (
            "Machine.test_GraphJoin_branch_traces_0 Machine.test_GraphJoin_branch_traces_1"
        ),
    }},
    "theories/DeterminationAssumptions.v": {
        "proof_audit": {
            "Bounded.output_pairs_iff": "D028.Bounded.outputPairsIff",
            "Bounded.candidates_iff": "D028.Bounded.candidatesIff",
            "Bounded.candidate_ok_iff": "D028.Bounded.candidateOkIff",
            "Bounded.search_sound": "D028.Bounded.searchSound",
            "Bounded.no_witness_iff_universal": "D028.Bounded.noWitnessUniversal",
            "Bounded.no_witness_iff_none": "D028.Bounded.noWitnessNone",
            "Bounded.strict_acceptance": "D028.Bounded.strictAcceptance",
        },
        "controls": {
            "DebitControls.weakb_spec": "D028.DebitControls.weakSpec",
            "DebitControls.exact_money_spec": "D028.DebitControls.moneySpec",
            "DebitControls.fee_pair_pinned": "D028.DebitControls.feePair",
            "DebitControls.fee_law_rejects_even_without_determination":
                "D028.DebitControls.rejectWeak",
            "DebitControls.forgetting_amount_hides_pair": "D028.DebitControls.forgetAmount",
            "DebitControls.positive_exact_contract": "D028.DebitControls.positive",
            "DebitControls.deterministic_but_wrong": "D028.DebitControls.deterministicWrong",
            "ChoiceControl.intentional_choice": "D028.Choice.intentional",
            "ChoiceControl.no_vacuous_acceptance": "D028.Choice.noVacuity",
        },
    },
}

# Lean targets for claims inside imported tuples, keyed by qualified Rocq
# declaration ("theories/File.name"). A written member name or a tuple is not a
# key, and a target given here cannot serve a second declaration.
LEAVES = {}

REPORT = "pilot/ReportAssumptions.v"
REPORT_IMPORT = ("From ContractPilot Require Import ByteIsCore ByteIsProof SameBytesCore "
                 "SameBytesProof SameBytesFullProof SameBytesRequiresProof BytesAtCore "
                 "BytesAtProof.")
# (goal after "u0_lexer_", theorem), in report_evidence_1.. order.
REPORT_EVIDENCE = (
    ("Lexer_byte_is_body", "byte_is_body"),
    ("Lexer_byte_is_ensures_0", "byte_is_predicate"),
    ("Lexer_byte_is_ensures_0_on_return", "byte_is_ensures"),
    ("Lexer_byte_is_ensures_0_determined", "byte_is_adequate"),
    ("same_bytes_full", "same_bytes_full"),
    ("same_bytes_requires_0_rejects", "same_bytes_rejects_requires"),
    ("same_bytes_boundary", "same_bytes_boundary"),
    ("Lexer_bytes_at_body", "bytes_at_body"),
    ("Lexer_bytes_at_requires_0_rejects", "bytes_at_rejects_requires"),
    ("Lexer_bytes_at_ensures_0", "bytes_at_predicate"),
    ("Lexer_bytes_at_ensures_0_on_return", "bytes_at_ensures"),
    ("Lexer_bytes_at_ensures_0_determined", "bytes_at_adequate"),
)

# Comments nest in both languages. Rocq also reads strings inside comments.
_ROCQ_CODE = re.compile(
    r'(?P<open>\(\*)|(?P<close>\*\))|(?P<string>"(?:""|[^"])*")|(?P<quote>")'
    r'|(?P<text>[^"(*]+|.)', re.S)
_ROCQ_COMMENT = re.compile(
    r'(?P<open>\(\*)|(?P<close>\*\))|(?P<string>"(?:""|[^"])*")|(?P<text>[^"(*]+|.)', re.S)
_LEAN_CODE = re.compile(
    r"""(?P<open>/-)|(?P<line>--[^\n]*)|(?P<quote>"(?!(?:\\.|[^"\\])*"))"""
    r"""|(?P<string>"(?:\\.|[^"\\])*"|(?<![\w'])'(?:\\[^'\n]+|[^\\'\n])')"""
    r"""|(?P<text>[^"'/\-]+|.)""", re.S)
_LEAN_COMMENT = re.compile(r"(?P<open>/-)|(?P<close>-/)|(?P<text>[^/\-]+|.)", re.S)
_LEXERS = {"rocq": (_ROCQ_CODE, _ROCQ_COMMENT), "lean": (_LEAN_CODE, _LEAN_COMMENT)}
# Every mention of the command, and the one form that is read.
_AUDIT = re.compile(r"(?<![\w'])Print\s+Assumptions(?![\w'])")
_AUDIT_COMMAND = re.compile(_AUDIT.pattern + r"\s+([\w.']+)\s*\.(?=\s|$)")


def scrub(text, language):
    """Return (code, skeleton) with the same offsets and lines as ``text``.

    Both blank comments. The skeleton also blanks string literals, so a
    structural scan cannot see a delimiter or keyword inside one.
    """
    code, skeleton, depth, pos = [], [], 0, 0
    while pos < len(text):
        match = _LEXERS[language][bool(depth)].match(text, pos)
        token, kind, pos = match.group(), match.lastgroup, match.end()
        if kind == "text" and not depth:
            code.append(token)
            skeleton.append(token)
            continue
        blank = re.sub(r"[^\n]", " ", token)
        if kind == "quote":
            raise ValueError("unterminated string")
        if kind == "open":
            depth += 1
        elif kind == "close":
            if not depth:
                raise ValueError("unmatched comment close")
            depth -= 1
        elif not depth and kind != "line":
            code.append(token)
            skeleton.append(blank if kind == "string" else token)
            continue
        code.append(blank)
        skeleton.append(blank)
    if depth:
        raise ValueError("unterminated comment")
    return "".join(code), "".join(skeleton)


def manifest(root):
    paths = []
    for line in (root / "_CoqProject").read_text().splitlines():
        if not line.strip() or line.startswith(("-Q ", "#")):
            continue
        if not re.fullmatch(r"(?:theories|pilot)/\w+\.v", line) or not (root / line).is_file():
            raise ValueError(f"unexpected manifest entry {line!r}")
        paths.append(line)
    if not paths or len(paths) != len(set(paths)):
        raise ValueError("empty or duplicated manifest")
    return paths


def replay_roots(root):
    """Return the uncommented names in the Replay.lean root list, in order."""
    skeleton = scrub((root / "lean/Replay.lean").read_text(), "lean")[1]
    body = re.search(r"for root in \[(.*?)\] do", skeleton, re.S)
    if not body or not re.fullmatch(r"(?:\s*`[\w.']+\s*,)*(?:\s*`[\w.']+)?\s*", body.group(1)):
        raise ValueError("Replay.lean root list not recognized")
    roots = re.findall(r"`([\w.']+)", body.group(1))
    if len(roots) != len(set(roots)):
        raise ValueError("duplicate replay root")
    return roots


def tuple_members(expression, name):
    """Names of a parenthesised tuple that is the whole ``expression``."""
    expression = expression.strip()
    depth, pos = 0, 0
    for pos, char in enumerate(expression):
        depth += {"(": 1, ")": -1}.get(char, 0)
        if not depth:
            break
    if depth:
        raise ValueError(f"unbalanced audit tuple {name}")
    if not expression.startswith("(") or pos != len(expression) - 1:
        raise ValueError(f"unsupported audit tuple {name}: {expression[:60]!r}")
    members = []
    for part in expression[1:-1].split(","):
        # Audits nest tuples, so only the parentheses around a name are ignored.
        member = re.fullmatch(r"[\s(]*@?([A-Za-z_][\w.']*)[\s)]*", part)
        if not member:
            raise ValueError(f"unsupported audit tuple {name}: {part.strip()!r}")
        members.append(member.group(1))
    return members


def _local_members(code, name):
    """Return the members of a tuple defined in the audit file, or None."""
    found = list(re.finditer(
        r"^Definition\s+" + re.escape(name) + r"(?![\w'])[^\n]*?:=\s*(?=\()", code, re.M))
    if not found:
        return None
    if len(found) > 1:
        raise ValueError(f"ambiguous audit tuple {name}")
    body = re.split(r"\.(?=\s|$)", code[found[0].end():], maxsplit=1)[0]
    members = tuple_members(body, name)
    if len(members) != len(set(members)):
        raise ValueError(f"duplicate audit member in {name}")
    return members


def _report_aliases(code):
    """Alias to theorem. The whole generated file must match, so nothing shadows a name."""
    expected, aliases = [REPORT_IMPORT], {}
    for number, (goal, theorem) in enumerate(REPORT_EVIDENCE, 1):
        alias = f"report_evidence_{number}"
        aliases[alias] = theorem
        expected += [f"Definition {alias} : u0_lexer_{goal} := {theorem}.",
                     f"Print Assumptions {alias}."]
    found = [" ".join(line.split()) for line in code.splitlines() if line.strip()]
    if found != expected:
        changed = next((line for line in expected if line not in found), "extra or reordered line")
        raise ValueError(f"report aliases changed, expected: {changed}")
    return aliases


def _file_records(path, code, roots):
    """One record per member of each audit command in one file."""
    # A preceding word such as Fail or Time would change what the command does.
    names = [found.group(1) for found in _AUDIT_COMMAND.finditer(code)
             if code[:found.start()].rstrip()[-1:] in ("", ".")]
    if not names or len(names) != len(_AUDIT.findall(code)):
        raise ValueError(f"unrecognized audit in {path}")
    if len(names) != len(set(names)):
        raise ValueError(f"duplicate audit command in {path}")
    aliases = {}
    if path == REPORT:
        aliases = _report_aliases(code)
    elif not (DIRECT.get(path, set()) | GROUPS.get(path, {}).keys()) <= set(names):
        raise ValueError(f"mapped root disappeared from {path}")
    records = []
    for name in names:
        if name in aliases:
            members = [aliases[name]]
            mapping = {aliases[name]: MAP.get(aliases[name])}
        else:
            members = _local_members(code, name) or [name]
            mapping = GROUPS.get(path, {}).get(name)
            if name in DIRECT.get(path, set()):
                mapping = {name: MAP[name]}
        if mapping is not None and set(members) != set(mapping):
            raise ValueError(
                f"audit members changed in {path}: {name}, "
                f"unexpected {sorted(set(members) - set(mapping))}, "
                f"missing {sorted(set(mapping) - set(members))}")
        for member in members:
            targets = ((mapping or {}).get(member) or "").split()
            if set(targets) - set(roots):
                raise ValueError(f"missing required replay roots {set(targets) - set(roots)}")
            records.append({
                "source_path": path, "audit_command": name, "member": member,
                "status": "mapped-audit" if targets else "unmapped",
                "lean_targets": targets,
            })
    return records


def audit_records(root, paths):
    """Audit records for every manifest file that is or contains an audit."""
    roots = replay_roots(root)
    records = []
    for path in paths:
        code = scrub((root / path).read_text(), "rocq")[1]
        if path.endswith("Assumptions.v") or _AUDIT.search(code):
            records += _file_records(path, code, roots)
    return records


def inventory(root, verbose=False):
    paths = manifest(root)
    if not (set(DIRECT) | set(GROUPS) | {REPORT}) <= set(paths):
        raise ValueError("mapped audit disappeared")
    records = audit_records(root, paths)
    if LEAVES:
        # Only leaf mappings cover an imported tuple, and they need declarations.
        import port_coverage  # it imports this module
        records = port_coverage.audit_members(root, paths)[0]
    audits = {r["source_path"] for r in records}
    used = {r["member"] for r in records
            if r["source_path"] == REPORT or r["member"] in DIRECT.get(r["source_path"], ())}
    if set(MAP) - used:
        raise ValueError(f"unused mapping names {sorted(set(MAP) - used)}")
    commands = {(r["source_path"], r["audit_command"]): True for r in records}
    for r in records:
        if r["status"] == "unmapped":
            commands[r["source_path"], r["audit_command"]] = False
        elif verbose:
            print(r["source_path"], r["audit_command"], r["member"], "->",
                  " ".join(r["lean_targets"]) or "every imported claim is mapped")
    pending = [command for command, mapped in commands.items() if not mapped]
    unmapped = sum(r["status"] == "unmapped" for r in records)
    print(f"{len(paths)} sources, {len(audits)} audit files")
    print(f"{len(commands) - len(pending)} mapped Print Assumptions commands including aliases, "
          f"{len(pending)} pending")
    print(f"{len(records) - unmapped} mapped audit members, {unmapped} unmapped")
    print("Mappings are name correspondences. Counts do not measure proof parity.")
    return pending


def since_delta(rev, through="HEAD", repo=None):
    """Unrestricted rename-aware diff of one upstream interval.

    Returns ``(status, path)`` rows, or ``(status, old, new)`` for renames
    and copies. An unknown revision raises instead of printing nothing.
    """
    repo = repo or FORMAL.parent

    def git(*args):
        return subprocess.run(["git", *args], cwd=repo, check=True,
                              capture_output=True, text=True).stdout

    ends = [git("rev-parse", "--verify", "--end-of-options", r + "^{commit}").strip()
            for r in (rev, through)]
    fields = iter(git("diff", "-M", "--name-status", "-z", *ends).split("\0")[:-1])
    return [(status, *(next(fields) for _ in range(2 if status[0] in "RC" else 1)))
            for status in fields]


def main(argv=None):
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--pending", action="store_true")
    parser.add_argument("--mapped", action="store_true")
    parser.add_argument("--require-all", action="store_true")
    parser.add_argument("--since", metavar="REV", help="report upstream changes relative to REV")
    parser.add_argument("--through", metavar="REV",
                        help="end the --since interval at this commit instead of HEAD")
    args = parser.parse_args(argv)
    if args.through and not args.since:
        parser.error("--through requires --since")
    todo = inventory(FORMAL, args.mapped)
    if args.pending:
        for path, name in todo:
            print(path, name)
    if args.since:
        for row in since_delta(args.since, args.through or "HEAD"):
            print(*row, sep="\t")
    if not args.require_all:
        return 0
    if todo:
        return 1
    # Member counts do not check targets or see inside an unmapped tuple.
    import port_coverage  # it imports this module
    claims = port_coverage.build_coverage(FORMAL)["audit_claims"]
    return 0 if all(c["lean_targets"] for c in claims) else 1


if __name__ == "__main__":
    raise SystemExit(main())
