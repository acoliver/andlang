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
    "theories/OgNoTableAssumptions.v": {"audited": {
        "bad_frame": "Core0.OgNoTable.bad_frame",
        "moved": "Core0.OgNoTable.moved",
        "branch_moved": "Core0.OgNoTable.branch_moved",
        "loop_moved": "Core0.OgNoTable.loop_moved",
    }},
    "theories/OgViewConflictAssumptions.v": {"audited": {
        "first_frame": "Core0.OgViewConflict.first_frame",
        "reassign_write": "Core0.OgViewConflict.reassign_write",
        "alias_write": "Core0.OgViewConflict.alias_write",
        "field_write": "Core0.OgViewConflict.field_write",
        "payload_write": "Core0.OgViewConflict.payload_write",
        "arm_write": "Core0.OgViewConflict.arm_write",
        "pattern_write": "Core0.OgViewConflict.pattern_write",
    }},
    "theories/ChildLastAssumptions.v": {"audited": {
        "release_fresh": "Core0.ChildLast.release_fresh",
        "dead_name": "Core0.ChildLast.dead_name",
        "parent_exact": "Core0.ChildLast.parent_exact",
        "agrees": "Core0.ChildLast.agrees",
        "accepted": "Core0.ChildLast.accepted",
        "rejected": "Core0.ChildLast.rejected",
        "live_retirement": "Core0.ChildLast.live_retirement",
        "released_retirement": "Core0.ChildLast.released_retirement",
        "retirement_checks": "Core0.ChildLast.retirement_checks",
        "projected_write_blocked": "Core0.ChildLast.projected_write_blocked",
        "projected_write_restored": "Core0.ChildLast.projected_write_restored",
        "projected_pair": "Core0.ChildLast.projected_pair",
        "stale_child": "Core0.ChildLast.stale_child",
        "pending_cleanup": "Core0.ChildLast.pending_cleanup",
        "certificate_iff": "Core0.ChildLast.certificate_iff",
    }},
    "theories/ChildBranchAssumptions.v": {"audited": {
        "branch_certified": "Core0.ChildBranch.branch_certified",
        "outcomes": "Core0.ChildBranch.outcomes",
        "integer_matches": "Core0.ChildBranch.integer_matches",
        "releases_required": "Core0.ChildBranch.releases_required",
        "certificate_iff_both": "Core0.ChildBranch.certificate_iff_both",
        "join_write": "Core0.ChildBranch.join_write",
    }},
    "theories/ChildLoopAssumptions.v": {"audited": {
        "loop_inputs": "Core0.ChildLoop.loop_inputs",
        "child_loop_body": "Core0.ChildLoop.child_loop_body",
        "loop_slots": "Core0.ChildLoop.loop_slots",
        "child_loop_certified": "Core0.ChildLoop.child_loop_certified",
        "zero_exit": "Core0.ChildLoop.zero_exit",
        "zero_parent_exit": "Core0.ChildLoop.zero_parent_exit",
        "loop_certificate_iff": "Core0.ChildLoop.loop_certificate_iff",
        "enter_header": "Core0.ChildLoop.enter_header",
        "one_back_edge": "Core0.ChildLoop.one_back_edge",
        "prefix_append": "Core0.ChildLoop.prefix_append",
        "repeat_header": "Core0.ChildLoop.repeat_header",
        "header_reachable": "Core0.ChildLoop.header_reachable",
    }},
    "theories/ChildCleanupAssumptions.v": {"audited": {
        "queued_child": "Core0.ChildCleanup.queued_child",
        "drain_job": "Core0.ChildCleanup.drain_job",
        "restore_parent": "Core0.ChildCleanup.restore_parent",
        "child_cleanup_certified": "Core0.ChildCleanup.child_cleanup_certified",
        "observe_hook": "Core0.ChildCleanup.observe_hook",
        "child_cleanup_outcomes": "Core0.ChildCleanup.child_cleanup_outcomes",
        "early_site": "Core0.ChildCleanup.early_site",
        "early_child_release_uncertified": "Core0.ChildCleanup.early_child_release_uncertified",
        "release_boundary": "Core0.ChildCleanup.release_boundary",
    }},
    "theories/CaptureOrderAssumptions.v": {"audited": {
        "ordered": "Core0.CaptureOrder.ordered",
        "permuted": "Core0.CaptureOrder.permuted",
        "both_certified": "Core0.CaptureOrder.both_certified",
    }},
    "theories/ArgumentClosureAssumptions.v": {"audited": {
        "capture_compatibility": "Core0.ArgumentClosure.capture_compatibility",
        "alias_at_reservation": "Core0.ArgumentClosure.alias_at_reservation",
        "dispatch": "Core0.ArgumentClosure.dispatch",
        "alias_rejected": "Core0.ArgumentClosure.alias_rejected",
        "separate_result": "Core0.ArgumentClosure.separate_result",
        "separate_certified": "Core0.ArgumentClosure.separate_certified",
    }},
    "theories/CaptureGrantsAssumptions.v": {"audited": {
        "reserved_lend": "Core0.CaptureGrants.reserved_lend",
        "install_prefix": "Core0.CaptureGrants.install_prefix",
        "lookup_prefix": "Core0.CaptureGrants.lookup_prefix",
        "receiver_slot": "Core0.CaptureGrants.receiver_slot",
        "reborrow_path": "Core0.CaptureGrants.reborrow_path",
        "forwarded_grant": "Core0.CaptureGrants.forwarded_grant",
        "Controls.offset_and_ancestry": "Core0.CaptureGrants.Controls.offset_and_ancestry",
        "Controls.pending_blocks_forwarding": "Core0.CaptureGrants.Controls.pending_blocks_forwarding",
        "Controls.first_exclusive": "Core0.CaptureGrants.Controls.first_exclusive",
    }},
    "theories/CaptureReadyAssumptions.v": {"audited": {
        "forwarded_ready": "Core0.CaptureReady.forwarded_ready",
        "recheck_inputs": "Core0.CaptureReady.recheck_inputs",
        "Controls.move_owned": "Core0.CaptureReady.Controls.move_owned",
        "Controls.before_borrow": "Core0.CaptureReady.Controls.before_borrow",
        "Controls.borrowed_slot_iff": "Core0.CaptureReady.Controls.borrowed_slot_iff",
    }},
    "theories/OperandFrameAssumptions.v": {"audited": {
        "other_fields": "Core0.OperandFrame.other_fields",
        "replace_frame": "Core0.OperandFrame.replace_frame",
        "put_frame": "Core0.OperandFrame.put_frame",
        "atom_frame": "Core0.OperandFrame.atom_frame",
        "operands_preserve": "Core0.OperandFrame.operands_preserve",
        "activation_inputs": "Core0.OperandFrame.activation_inputs",
        "typed_owned_call": "Core0.OperandFrame.typed_owned_call",
    }},
    "theories/CaptureTypedAssumptions.v": {"audited": {
        "Controls.owned_typed": "Core0.CaptureTyped.Controls.owned_typed",
        "Controls.shared_plan": "Core0.CaptureTyped.Controls.shared_plan",
        "Controls.shared_typed": "Core0.CaptureTyped.Controls.shared_typed",
        "Controls.shared_cannot_clear": "Core0.CaptureTyped.Controls.shared_cannot_clear",
        "Siblings.outer_plan": "Core0.CaptureTyped.Siblings.outer_plan",
        "Siblings.nested_sibling": "Core0.CaptureTyped.Siblings.nested_sibling",
        "Siblings.nested_overlap_rejected": "Core0.CaptureTyped.Siblings.nested_overlap_rejected",
    }},
    "theories/CaptureSuffixAssumptions.v": {"audited": {
        "lend_cons": "Core0.CaptureSuffix.lend_cons",
        "lend_prefix": "Core0.CaptureSuffix.lend_prefix",
        "forward_arguments": "Core0.CaptureSuffix.forward_arguments",
        "forwarded_call_iff": "Core0.CaptureSuffix.forwarded_call_iff",
        "Controls.checked": "Core0.CaptureSuffix.Controls.checked",
        "Controls.literal_plan": "Core0.CaptureSuffix.Controls.literal_plan",
        "Controls.mixed_call": "Core0.CaptureSuffix.Controls.mixed_call",
        "Controls.wrong_literal": "Core0.CaptureSuffix.Controls.wrong_literal",
    }},
    "theories/CallbackBridgeAssumptions.v": {"audited": {
        "listed_invocation": "Core0.CallbackBridge.listed_invocation",
        "decode_invocation": "Core0.CallbackBridge.decode_invocation",
        "reserve_invocation": "Core0.CallbackBridge.reserve_invocation",
        "typed_invocation": "Core0.CallbackBridge.typed_invocation",
        "passed_invocation": "Core0.CallbackBridge.passed_invocation",
        "Controls.accepted": "Core0.CallbackBridge.Controls.accepted",
        "Controls.reserved": "Core0.CallbackBridge.Controls.reserved",
        "Controls.site_reached": "Core0.CallbackBridge.Controls.site_reached",
        "Controls.site_matches": "Core0.CallbackBridge.Controls.site_matches",
        "Controls.gather_reached": "Core0.CallbackBridge.Controls.gather_reached",
        "Controls.blocked": "Core0.CallbackBridge.Controls.blocked",
        "Controls.no_edge": "Core0.CallbackBridge.Controls.no_edge",
        "Controls.literal_typed_iff": "Core0.CallbackBridge.Controls.literal_typed_iff",
    }},
    "theories/CallbackCopyAssumptions.v": {"audited": {
        "snapshot_certified": "Core0.CallbackCopy.snapshot_certified",
        "snapshot_result": "Core0.CallbackCopy.snapshot_result",
        "move_rejected": "Core0.CallbackCopy.move_rejected",
    }},
    "theories/CallbackInterfaceAssumptions.v": {"audited": {
        "callback_inputs": "Core0.CallbackInterface.callback_inputs",
        "callback_nested_inputs": "Core0.CallbackInterface.callback_nested_inputs",
        "callback_receiver": "Core0.CallbackInterface.callback_receiver",
        "read_target": "Core0.CallbackInterface.read_target",
        "literal_target": "Core0.CallbackInterface.literal_target",
        "target_library": "Core0.CallbackInterface.target_library",
        "both_sites": "Core0.CallbackInterface.both_sites",
        "results": "Core0.CallbackInterface.results",
        "upgrade_rejected": "Core0.CallbackInterface.upgrade_rejected",
    }},
    "theories/CallbackMutableAssumptions.v": {"audited": {
        "callback_mut_receiver_inputs": "Core0.CallbackMutable.callback_mut_receiver_inputs",
        "target_inputs": "Core0.CallbackMutable.target_inputs",
        "argument_slots": "Core0.CallbackMutable.argument_slots",
        "callback_mut_receiver": "Core0.CallbackMutable.callback_mut_receiver",
        "snapshot_target": "Core0.CallbackMutable.snapshot_target",
        "capture_target": "Core0.CallbackMutable.capture_target",
        "target_library": "Core0.CallbackMutable.target_library",
        "both_sites": "Core0.CallbackMutable.both_sites",
        "results": "Core0.CallbackMutable.results",
        "upgrade_rejected": "Core0.CallbackMutable.upgrade_rejected",
        "private_slot_rejected": "Core0.CallbackMutable.private_slot_rejected",
    }},
    "theories/FlagTransferAssumptions.v": {"audited": {
        "FlagLink.link_closed": "Core0.FlagLink.link_closed",
        "FlagLink.link": "Core0.FlagLink.link",
        "FlagLink.straight": "Core0.FlagLink.straight",
        "callee": "Core0.FlagTransfer.callee",
        "caller_proof": "Core0.FlagTransfer.caller_proof",
        "linked_flags": "Core0.FlagTransfer.linked_flags",
        "safe_prefix": "Core0.FlagTransfer.safe_prefix",
        "once": "Core0.FlagTransfer.once",
        "abort": "Core0.FlagTransfer.abort",
        "cannot_weaken": "Core0.FlagTransfer.cannot_weaken",
    }},
    "theories/ClosureCasesAssumptions.v": {
        "audited": {
            "private_names": "Core0.ClosureCases.private_names",
            "no_escape": "Core0.ClosureCases.no_escape",
            "restore_keeps_names": "Core0.ClosureCases.restore_keeps_names",
            "twice_checks": "Core0.ClosureCases.twice_checks",
            "unused_bad": "Core0.ClosureCases.unused_bad",
            "owner_conflict": "Core0.ClosureCases.owner_conflict",
            "ambient_fallthrough": "Core0.ClosureCases.ambient_fallthrough",
            "closure_lie": "Core0.ClosureCases.closure_lie",
            "through_closure": "Core0.ClosureCases.through_closure",
            "gap_obligations": None,
            "combined_checks": "Core0.ClosureCases.combined_checks",
            "combined_order": "Core0.ClosureCases.combined_order",
        },
    },
    "theories/NeighborsAssumptions.v": {
        "audited": {
            "ClosureCases.gap_obligations": None,
            "legal_neighbors": None,
            "copy_preserved": "Core0.Neighbors.copy_preserved",
            "break_preserved": "Core0.Neighbors.break_preserved",
            "fall_preserved": "Core0.Neighbors.fall_preserved",
        },
    },
    "theories/MissingBodyAssumptions.v": {"audited": {
        "caller_still_proved": "Core0.MissingBody.caller_still_proved",
        "missing_entry_unprovable": "Core0.MissingBody.missing_entry_unprovable",
        "incomplete_library": "Core0.MissingBody.incomplete_library",
        "reaches_missing_entry": "Core0.MissingBody.reaches_missing_entry",
        "missing_body_has_no_certificate": "Core0.MissingBody.missing_body_has_no_certificate",
    }},
    "theories/FlagCasesAssumptions.v": {"audited": {
        "Flags.step": "Core0.Flags.step",
        "Flags.prefixes": "Core0.Flags.prefixes",
        "hooked_closed": "Core0.FlagCases.hooked_closed",
        "checked_runs": "Core0.FlagCases.checked_runs",
        "moved_skips_hook": "Core0.FlagCases.moved_skips_hook",
        "retained_runs_hook": "Core0.FlagCases.retained_runs_hook",
        "retained_can_abort": "Core0.FlagCases.retained_can_abort",
        "half_rejected": "Core0.FlagCases.half_rejected",
    }},
    "theories/HookBoundaryAssumptions.v": {"audited": {
        "both": "Core0.HookBoundary.both",
        "ordinary": "Core0.HookBoundary.ordinary",
        "same_result": "Core0.HookBoundary.same_result",
        "whole_allowed": "Core0.HookBoundary.whole_allowed",
        "field_blocked": "Core0.HookBoundary.field_blocked",
        "plain_field": "Core0.HookBoundary.plain_field",
        "no_hook_certificate": "Core0.HookBoundary.no_hook_certificate",
        "ordinary_pop": "Core0.HookBoundary.ordinary_pop",
        "half_forbidden": "Core0.HookBoundary.half_forbidden",
    }},
    "theories/ExclusiveLastAssumptions.v": {"audited": {
        "selection_for": "Core0.Selection.selectionFor",
        "extract_exact": "Core0.ExclusiveLast.extract_exact",
        "owner_excluded": "Core0.ExclusiveLast.owner_excluded",
        "private_exclusion": "Core0.ExclusiveLast.private_exclusion",
        "indexed_checks": "Core0.ExclusiveLast.indexed_checks",
        "writes_selected": "Core0.ExclusiveLast.writes_selected",
        "indexed_conflict": "Core0.ExclusiveLast.indexed_conflict",
        "two_disjoint": "Core0.ExclusiveLast.two_disjoint",
        "duplicate_key": "Core0.ExclusiveLast.duplicate_key",
        "competing": "Core0.ExclusiveLast.competing",
        "premature": "Core0.ExclusiveLast.premature",
        "delayed": "Core0.ExclusiveLast.delayed",
        "still_exclusive": "Core0.ExclusiveLast.still_exclusive",
        "reused": "Core0.ExclusiveLast.reused",
        "reuse_checks": "Core0.ExclusiveLast.reuse_checks",
    }},
    "theories/CallbackLinkAssumptions.v": {"audited": {
        "receiver_closed": "Core0.Callbacks.receiver_closed",
        "forwarded": "Core0.Callbacks.forwarded",
        "no_private_operand": "Core0.Callbacks.no_private_operand",
        "callback_edge": "Core0.Callbacks.callback_edge",
        "captured_checks": "Core0.Callbacks.captured_checks",
        "writes_capture": "Core0.Callbacks.writes_capture",
        "different_target": "Core0.Callbacks.different_target",
        "hidden_capture": "Core0.Callbacks.hidden_capture",
        "hidden_argument": "Core0.Callbacks.hidden_argument",
        "missing_successor": "Core0.Callbacks.missing_successor",
        "invented_continuation": "Core0.Callbacks.invented_continuation",
        "no_ambient_callback": "Core0.Callbacks.no_ambient_callback",
        "cannot_upgrade_capture": "Core0.Callbacks.cannot_upgrade_capture",
        "cannot_capture_live_owner": "Core0.Callbacks.cannot_capture_live_owner",
        "callback_abort": "Core0.Callbacks.callback_abort",
        "comparator": "Core0.CallbackLink.comparator",
        "receiver": "Core0.CallbackLink.receiver",
        "linked_comparator": "Core0.CallbackLink.linked_comparator",
        "comparison_result": "Core0.CallbackLink.comparison_result",
    }},
    "theories/ReflectCoreAssumptions.v": {
        "audited": {
            "reflect_run": "Core0.ReflectCore.reflect_run",
            "exact_outcomes": "Core0.ReflectCore.exact_outcomes",
            "no_terminal": "Core0.ReflectCore.no_terminal",
            "spin_lower": "Core0.ReflectCore.spin_lower",
            "spin_forever": "Core0.ReflectCore.spin_forever",
        },
    },
    "theories/BridgeCasesAssumptions.v": {
        "audited": {
            "built": "Core0.LowerCore.built",
            "layout_ok": "Core0.LowerCore.layout_ok",
            "backward": "Core0.CoreBridge.backward",
            "simulate": "Core0.CoreBridge.simulate",
            "preserve_failure": "Core0.CoreBridge.preserve_failure",
            "preserve_store": "Core0.CoreBridge.preserve_store",
            "source_safety": "Core0.CoreBridge.source_safety",
            "unsupported_call": "Core0.BridgeCases.unsupported_call",
            "unsupported_view": "Core0.BridgeCases.unsupported_view",
            "empty_loop_back_edge": "Core0.BridgeCases.empty_loop_back_edge",
            "emitted": "Core0.BridgeCases.emitted",
            "positive_run": "Core0.BridgeCases.positive_run",
            "negative_run": "Core0.BridgeCases.negative_run",
            "graph_result": "Core0.BridgeCases.graph_result",
            "no_bad_certificate": "Core0.BridgeCases.no_bad_certificate",
            "bad_is_translated": "Core0.BridgeCases.bad_is_translated",
            "certified_target": "Core0.BridgeCases.certified_target",
            "safe_original": "Core0.BridgeCases.safe_original"
        }
    },
    "theories/GraphWatchAssumptions.v": {
        "audited": {
            "Controls.named_is_the_parameter_part": "Core0.GraphWatch.Controls.named_is_the_parameter_part",
            "Controls.accepted": "Core0.GraphWatch.Controls.accepted",
            "Controls.certified_good": "Core0.GraphWatch.Controls.certified_good",
            "Controls.runs": "Core0.GraphWatch.Controls.runs",
            "Controls.late_rejected": "Core0.GraphWatch.Controls.late_rejected",
            "Controls.late_runs": "Core0.GraphWatch.Controls.late_runs",
            "Controls.stale_rejected": "Core0.GraphWatch.Controls.stale_rejected",
            "Controls.stale_runs": "Core0.GraphWatch.Controls.stale_runs"
        }
    },
    "theories/PatternLoweringAssumptions.v": {
        "audited": {
            "agrees": "Core0.PatternLowering.agrees",
            "live_root": "Core0.PatternLowering.live_root",
            "live_move": "Core0.PatternLowering.live_move",
            "legal_checks": "Core0.PatternLowering.legal_checks",
            "conflict_excludes_every_post": "Core0.PatternLowering.conflict_excludes_every_post",
            "exact_acceptance": "Core0.PatternLowering.exact_acceptance",
            "wrong_kind_is_observable": "Core0.PatternLowering.wrong_kind_is_observable",
            "identical_replacement_invalidates": "Core0.PatternLowering.identical_replacement_invalidates",
            "inactive_unread": "Core0.PatternLowering.inactive_unread",
            "tag_protected": "Core0.PatternLowering.tag_protected",
            "narrow_anchor_misses_tag": "Core0.PatternLowering.narrow_anchor_misses_tag",
            "mut_conflict": "Core0.PatternLowering.mut_conflict",
            "mut_after_last": "Core0.PatternLowering.mut_after_last",
        },
    },
    "theories/CallEntryAssumptions.v": {
        "audited": {
            "reserve_pair": "Core0.CallEntry.reserve_pair",
            "resume_pair": "Core0.CallEntry.resume_pair",
            "activate_pair": "Core0.CallEntry.activate_pair",
            "gather_pair": "Core0.CallEntry.gather_pair",
            "failure_iff": "Core0.CallEntry.failure_iff",
            "Cases.exact_index": "Core0.CallEntry.Cases.exact_index",
            "Cases.intact": "Core0.CallEntry.Cases.intact",
            "Cases.stale": "Core0.CallEntry.Cases.stale",
            "Cases.wrong_channel": "Core0.CallEntry.Cases.wrong_channel",
        },
    },
    "theories/GraphCallbackAssumptions.v": {"audited": {
        "formals_eqb_spec": "Core0.GraphCallback.formalsEqbSpec",
        "owned_eqb_spec": "Core0.GraphCallback.ownedEqbSpec",
        "free_same": "Core0.GraphCallback.freeSame",
        "free_conts": "Core0.GraphCallback.freeConts",
        "deliver_rel": "Core0.GraphCallback.deliverRel",
        "plain_top": "Core0.GraphCallback.plainTop",
        "compute_rel": "Core0.GraphCallback.computeRel",
        "gather_rel": "Core0.GraphCallback.gatherRel",
        "inputs_sig": "Core0.GraphCallback.inputsSig",
        "lift_push": "Core0.GraphCallback.liftPush",
        "lift": "Core0.GraphCallback.lift",
        "inst_fun": "Core0.GraphCallback.instFun",
        "node_conts": "Core0.GraphCallback.nodeConts",
        "at_rel": "Core0.GraphCallback.atRel",
    }},
    "theories/ComposedAssumptions.v": {
        "audited": {
            "progress_preservation": "Core0.Composed.progress_preservation",
            "composed_safety": "Core0.Composed.composed_safety",
            "abort_exact": "Core0.Composed.abort_exact",
            "observed_safe": "Core0.Composed.observed_safe",
            "Examples.every_input": "Core0.Composed.Examples.every_input",
            "Examples.cannot_certify": "Core0.Composed.Examples.cannot_certify",
            "Examples.cannot_hide_return": "Core0.Composed.Examples.cannot_hide_return",
            "Examples.stale_has_no_typing": "Core0.Composed.Examples.stale_has_no_typing",
        },
    },
    "theories/OwnedReturnAssumptions.v": {
        "audited": {
            "pop_exact": "Core0.OwnedReturn.pop_exact",
            "typed_delivery": "Core0.OwnedReturn.typed_delivery",
            "typed_tail_pop": "Core0.OwnedReturn.typed_tail_pop",
            "source_accepts": "Core0.OwnedReturn.source_accepts",
            "graph_refuses": "Core0.OwnedReturn.graph_refuses",
            "graph_accepts": "Core0.OwnedReturn.graph_accepts",
        },
    },
    "theories/ViewReturnAssumptions.v": {
        "audited": {
            "unwind_empty": "Core0.ViewReturn.unwind_empty",
            "project_pair": "Core0.ViewReturn.project_pair",
            "view_agreement": "Core0.ViewReturn.view_agreement",
            "typed_resume": "Core0.ViewReturn.typed_resume",
            "Cases.survives": "Core0.ViewReturn.Cases.survives",
            "Cases.callee_only": "Core0.ViewReturn.Cases.callee_only",
            "Cases.missing_other_origin": "Core0.ViewReturn.Cases.missing_other_origin",
            "Cases.extra_cleanup": "Core0.ViewReturn.Cases.extra_cleanup",
        },
    },
    "theories/GraphScopedAssumptions.v": {
        "audited": {
            "scoped_cont_in": "Core0.GraphScoped.scoped_cont_in",
            "append_payload": "Core0.GraphScoped.append_payload",
            "scoped_back_single": "Core0.GraphScoped.scoped_back_single",
            "scoped_back_frame": "Core0.GraphScoped.scoped_back_frame",
            "scoped_access": "Core0.GraphScoped.scoped_access",
            "scoped_move": "Core0.GraphScoped.scoped_move",
            "Controls.accepts": "Core0.GraphScoped.Controls.accepts",
            "Controls.cannot_mix_rows": "Core0.GraphScoped.Controls.cannot_mix_rows",
            "Controls.needs_initialized_result": "Core0.GraphScoped.Controls.needs_initialized_result",
            "Controls.restricted": "Core0.GraphScoped.Controls.restricted",
            "Controls.handoff": "Core0.GraphScoped.Controls.handoff",
            "Controls.malformed": "Core0.GraphScoped.Controls.malformed",
            "Controls.exclusion": "Core0.GraphScoped.Controls.exclusion",
            "Controls.checked_frame": "Core0.GraphScoped.Controls.checked_frame",
            "Controls.delegated": "Core0.GraphScoped.Controls.delegated",
        },
    },
    "theories/GraphHandoffAssumptions.v": {
        "validated11_certified": {
            "validated11_certified": "Core0.GraphHandoff.validated11_certified",
        },
        "validate11_conservative": {
            "validate11_conservative": "Core0.GraphHandoff.validate11_conservative",
        },
        "audited": {
            "callee_scoped": "Core0.GraphHandoff.callee_scoped",
            "frame11_stable": "Core0.GraphHandoff.frame11_stable",
            "frame11_fn": "Core0.GraphHandoff.frame11_fn",
            "validated11_fn": "Core0.GraphHandoff.validated11_fn",
            "inv11_shape": "Core0.GraphHandoff.inv11_shape",
            "lifted_stable11": "Core0.GraphHandoff.lifted_stable11",
            "validated11_fn_cb": "Core0.GraphHandoff.validated11_fn_cb",
            "Controls.accepted": "Core0.GraphHandoff.Controls.accepted",
            "Controls.certified_good": "Core0.GraphHandoff.Controls.certified_good",
            "Controls.runs": "Core0.GraphHandoff.Controls.runs",
            "Controls.after_end": "Core0.GraphHandoff.Controls.after_end",
            "Controls.escape": "Core0.GraphHandoff.Controls.escape",
            "Controls.frozen_inside": "Core0.GraphHandoff.Controls.frozen_inside",
            "Controls.two_origins": "Core0.GraphHandoff.Controls.two_origins",
            "Controls.rejected": "Core0.GraphHandoff.Controls.rejected",
            "Controls.frozen": "Core0.GraphHandoff.Controls.frozen",
        },
    },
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
    "theories/GraphCaptureAssumptions.v": {"audited": {
        "validated9_fn": "Core0.GraphCapture.validated9_fn",
        "validated9_certified": "Core0.GraphCapture.validated9_certified",
        "Controls.closure_accepted": "Core0.GraphCapture.Controls.closure_accepted",
        "Controls.closure_certified": "Core0.GraphCapture.Controls.closure_certified",
        "Controls.closure_runs": "Core0.GraphCapture.Controls.closure_runs",
        "Controls.closure_boundaries": "Core0.GraphCapture.Controls.closure_boundaries",
        "Controls.closure_needs_slice4b": "Core0.GraphCapture.Controls.closure_needs_slice4b",
        "Controls.capture_order": "Core0.GraphCapture.Controls.capture_order",
    }},
    "theories/GraphSelectAssumptions.v": {"audited": {
        "validated8_fn": "Core0.GraphSelect.validated8_fn",
        "validated8_certified": "Core0.GraphSelect.validated8_certified",
        "Controls.shared_accepted": "Core0.GraphSelect.Controls.shared_accepted",
        "Controls.shared_certified": "Core0.GraphSelect.Controls.shared_certified",
        "Controls.shared_runs": "Core0.GraphSelect.Controls.shared_runs",
        "Controls.shared_late_rejected": "Core0.GraphSelect.Controls.shared_late_rejected",
        "Controls.shared_late_runs": "Core0.GraphSelect.Controls.shared_late_runs",
        "Controls.shared_late_uncertified": "Core0.GraphSelect.Controls.shared_late_uncertified",
        "Controls.shared_needs_names": "Core0.GraphSelect.Controls.shared_needs_names",
        "Controls.private_accepted": "Core0.GraphSelect.Controls.private_accepted",
        "Controls.private_certified": "Core0.GraphSelect.Controls.private_certified",
        "Controls.private_runs": "Core0.GraphSelect.Controls.private_runs",
        "Controls.private_direct_rejected": "Core0.GraphSelect.Controls.private_direct_rejected",
        "Controls.private_direct_runs": "Core0.GraphSelect.Controls.private_direct_runs",
        "Controls.index_bounds": "Core0.GraphSelect.Controls.index_bounds",
        "Controls.shared_protects": "Core0.GraphSelect.Controls.shared_protects",
        "Controls.index_needs_slice4": "Core0.GraphSelect.Controls.index_needs_slice4",
    }},
    "theories/GraphClosureAssumptions.v": {"audited": {
        "obligation_mono": "Core0.GraphClosure.Contracts.obligation_mono",
        "closure_parts": "Core0.GraphClosure.Contracts.closure_parts",
        "ob_rest": "Core0.GraphClosure.ob_rest",
        "ob_jobsc": "Core0.GraphClosure.ob_jobsc",
        "ob_inst": "Core0.GraphClosure.ob_inst",
        "ob_val": "Core0.GraphClosure.ob_val",
        "ob_cap": "Core0.GraphClosure.ob_cap",
        "ob_clo": "Core0.GraphClosure.ob_clo",
        "frame9_stable": "Core0.GraphClosure.frame9_stable",
    }},
    "theories/GraphPrivateAssumptions.v": {"audited": {
        "dec_job": "Core0.GraphPrivate.dec_job",
        "unwind_pop8": "Core0.GraphPrivate.unwind_pop8",
        "end_child8": "Core0.GraphPrivate.end_child8",
        "call_reserve8": "Core0.GraphPrivate.call_reserve8",
        "ob_unwind8": "Core0.GraphPrivate.ob_unwind8",
        "ob_jobs8": "Core0.GraphPrivate.ob_jobs8",
        "view_back8": "Core0.GraphPrivate.view_back8",
        "ob_compute8": "Core0.GraphPrivate.ob_compute8",
        "ob_deliverI": "Core0.GraphPrivate.ob_deliverI",
        "ob_select": "Core0.GraphPrivate.ob_select",
        "ob_gather8": "Core0.GraphPrivate.ob_gather8",
        "ob_gatherV8": "Core0.GraphPrivate.ob_gatherV8",
        "ob_at8": "Core0.GraphPrivate.ob_at8",
        "frame8_stable": "Core0.GraphPrivate.frame8_stable",
    }},
    "theories/GraphNamesAssumptions.v": {"audited": {
        "renv_bind": "Core0.GraphNames.renv_bind",
        "nrel_empty": "Core0.GraphNames.nrel_empty",
        "nrel_bind": "Core0.GraphNames.nrel_bind",
        "nrel_change": "Core0.GraphNames.nrel_change",
        "nrel_writers": "Core0.GraphNames.nrel_writers",
        "named_rel": "Core0.GraphNames.named_rel",
        "guarding_rel": "Core0.GraphNames.guarding_rel",
        "effective_rel": "Core0.GraphNames.effective_rel",
        "guarded_rel": "Core0.GraphNames.guarded_rel",
        "authorize_same": "Core0.GraphNames.authorize_same",
        "reserve_same": "Core0.GraphNames.reserve_same",
        "atom_same": "Core0.GraphNames.atom_same",
        "write_same": "Core0.GraphNames.write_same",
        "inputs_same": "Core0.GraphNames.inputs_same",
        "eff_same": "Core0.GraphNames.eff_same",
        "nclear_sound": "Core0.GraphNames.nclear_sound",
        "top_atom_sound": "Core0.GraphNames.top_atom_sound",
        "top_write_sound": "Core0.GraphNames.top_write_sound",
        "owner_sound": "Core0.GraphNames.owner_sound",
        "place_readyb_sound": "Core0.GraphNames.place_readyb_sound",
        "jobs8_cons": "Core0.GraphNames.jobs8_cons",
        "snm_eqb_spec": "Core0.GraphNames.snm_eqb_spec",
    }},
    "theories/GraphLoopAssumptions.v": {"audited": {
        "unwind_pop": "Core0.GraphLoop.Steps.unwindPop",
        "end_child7": "Core0.GraphLoop.Steps.endChild7",
        "ob_unwind": "Core0.GraphLoop.obUnwind",
        "ob_jobs": "Core0.GraphLoop.obJobs",
        "ob_at": "Core0.GraphLoop.ob_at",
        "frame7_stable": "Core0.GraphLoop.frame7Stable",
        "validated7_fn": "Core0.GraphLoop.validated7Fn",
        "validated7_certified": "Core0.GraphLoop.validated7Certified",
        "Controls.loop_accepted": "Core0.GraphLoop.Controls.loop_accepted",
        "Controls.loop_certified": "Core0.GraphLoop.Controls.loop_certified",
        "Controls.loop_runs": "Core0.GraphLoop.Controls.loop_runs",
        "Controls.loop_needs_jobs": "Core0.GraphLoop.Controls.loop_needs_jobs",
        "Controls.retire_boundary": "Core0.GraphLoop.Controls.retire_boundary",
        "Controls.retire_runs": "Core0.GraphLoop.Controls.retire_runs",
        "Controls.job_boundary": "Core0.GraphLoop.Controls.job_boundary",
        "Controls.perform_runs": "Core0.GraphLoop.Controls.perform_runs",
    }},
    "theories/ReturnedOriginAssumptions.v": {"audited": {
        "no_table": "Core0.ReturnedOrigin.no_table",
        "accepted": "Core0.ReturnedOrigin.accepted",
        "safe": "Core0.ReturnedOrigin.safe",
        "result": "Core0.ReturnedOrigin.result",
        "after_release": "Core0.ReturnedOrigin.after_release",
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
        "present8_in": "Core0.GraphIndex.present8In",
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
    "theories/GraphApplyAssumptions.v": {"audited": {
        "inv9_shape": "Core0.GraphApply.inv9Shape",
        "step_rel": "Core0.GraphApply.stepRel",
        "lifted_stable": "Core0.GraphApply.liftedStable",
        "frame9_fn": "Core0.GraphApply.frame9Fn",
        "validated10_fn": "Core0.GraphApply.validated10Fn",
        "validated10_certified": "Core0.GraphApply.validated10Certified",
        "Controls.callback_accepted": "Core0.GraphApply.Controls.callbackAccepted",
        "Controls.callback_certified": "Core0.GraphApply.Controls.callbackCertified",
        "Controls.callback_runs": "Core0.GraphApply.Controls.callbackRuns",
        "Controls.callback_boundaries": "Core0.GraphApply.Controls.callbackBoundaries",
        "Controls.callback_needs_slice4c": "Core0.GraphApply.Controls.callbackNeedsSlice4c",
    }},
    "theories/GraphJoinAssumptions.v": {"audited": {
        "both_required": "Core0.GraphJoin.bothRequired",
        "distinct_jobs": "Core0.GraphJoin.distinctJobs",
        "identical_jobs": "Core0.GraphJoin.identicalJobs",
        "branch_traces": "Core0.GraphJoin.branchTraces",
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
LEAVES = {
    "theories/ReviewCalls.borrow_then_read": "Core0.ReviewCalls.borrow_then_read",
    "theories/ReviewCalls.borrow_blocks_owner_write": "Core0.ReviewCalls.borrow_blocks_owner_write",
    "theories/ReviewCalls.borrow_of_an_empty_place": "Core0.ReviewCalls.borrow_of_an_empty_place",
    "theories/ReviewCalls.later_defers_run_first": "Core0.ReviewCalls.later_defers_run_first",
    "theories/ReviewCalls.raise_aborts": "Core0.ReviewCalls.raise_aborts",
    "theories/ReviewCalls.failed_assertion_aborts": "Core0.ReviewCalls.failed_assertion_aborts",
    "theories/ReviewCalls.wrong_result_shape": "Core0.ReviewCalls.wrong_result_shape",
    "theories/ReviewCalls.argument_sink_in_a_node": "Core0.ReviewCalls.argument_sink_in_a_node",
    "theories/ReviewCalls.defer_outside_any_region": "Core0.ReviewCalls.defer_outside_any_region",
    "theories/ReviewCalls.no_code_at_entry": "Core0.ReviewCalls.no_code_at_entry",
    "theories/ReviewCalls.reserve_checks_live": "Core0.ReviewCalls.reserve_checks_live",
    "theories/ReviewCalls.reserve_live_neighbor": "Core0.ReviewCalls.reserve_live_neighbor",
    "theories/ReviewCalls.project_checks_live": "Core0.ReviewCalls.project_checks_live",
    "theories/ReviewCalls.project_live_neighbor": "Core0.ReviewCalls.project_live_neighbor",
    "theories/ReviewCalls.scope_alone_accepts_path": "Core0.ReviewCalls.scope_alone_accepts_path",
    "theories/ReviewViews.defer_order_good_certified": "Core0.ReviewViews.defer_order_good_certified",
    "theories/ReviewViews.defer_order_bad": "Core0.ReviewViews.defer_order_bad",
    "theories/ReviewViews.a_view_reads_its_projection": "Core0.ReviewViews.a_view_reads_its_projection",
    "theories/ReviewViews.an_alias_copies_the_projection": "Core0.ReviewViews.an_alias_copies_the_projection",
    "theories/ReviewViews.a_store_respects_a_live_view": "Core0.ReviewViews.a_store_respects_a_live_view",
    "theories/ReviewViews.an_exclusive_borrow_under_a_live_view": "Core0.ReviewViews.an_exclusive_borrow_under_a_live_view",
    "theories/ReviewViews.an_alias_of_nothing": "Core0.ReviewViews.an_alias_of_nothing",
    "theories/ReviewViews.a_view_outlives_its_block": "Core0.ReviewViews.a_view_outlives_its_block",
    "theories/ReviewViews.and_still_protects": "Core0.ReviewViews.and_still_protects",
    "theories/ReviewViews.absent_projection": "Core0.ReviewViews.absent_projection",
    "theories/ReviewViews.last_is_idempotent": "Core0.ReviewViews.last_is_idempotent",
    "theories/ReviewViews.named_offset": "Core0.ReviewViews.named_offset",
    "theories/ReviewViews.private_names": "Core0.ReviewViews.private_names",
    "theories/ReviewDrops.defers_run_before_locals_are_destroyed": "Core0.ReviewDrops.defers_run_before_locals_are_destroyed",
    "theories/ReviewDrops.a_local_cannot_retire_under_a_live_view": "Core0.ReviewDrops.a_local_cannot_retire_under_a_live_view",
    "theories/ReviewDrops.it_retires_once_the_view_has_ended": "Core0.ReviewDrops.it_retires_once_the_view_has_ended",
    "theories/ReviewDrops.no_retirement_in_a_deferred_body": "Core0.ReviewDrops.no_retirement_in_a_deferred_body",
    "theories/ReviewDrops.no_retirement_as_a_statement": "Core0.ReviewDrops.no_retirement_as_a_statement",
    "theories/ReviewDrops.a_hooked_record_keeps_its_fields": "Core0.ReviewDrops.a_hooked_record_keeps_its_fields",
    "theories/ReviewDrops.a_failing_hook_stops_the_rest": "Core0.ReviewDrops.a_failing_hook_stops_the_rest",
    "theories/ReviewDrops.unknown_matches_a_half_empty_record": "Core0.ReviewDrops.unknown_matches_a_half_empty_record",
    "theories/ReviewDrops.and_its_destruction_is_not_permitted": "Core0.ReviewDrops.and_its_destruction_is_not_permitted",
    "theories/ReviewDrops.no_obligation_after_a_whole_move": "Core0.ReviewDrops.no_obligation_after_a_whole_move",
    "theories/ReviewDrops.yet_the_run_is_defined": "Core0.ReviewDrops.yet_the_run_is_defined",
    "theories/ReviewIndex.an_index_beside_a_shared_view": "Core0.ReviewIndex.an_index_beside_a_shared_view",
    "theories/ReviewIndex.the_indexed_element_is_protected": "Core0.ReviewIndex.the_indexed_element_is_protected",
    "theories/ReviewIndex.the_collection_is_free_after_the_last_use": "Core0.ReviewIndex.the_collection_is_free_after_the_last_use",
    "theories/ReviewIndex.an_index_must_be_an_integer": "Core0.ReviewIndex.an_index_must_be_an_integer",
    "theories/ReviewIndex.exclusive_in_range": "Core0.ReviewIndex.exclusive_in_range",
    "theories/ReviewIndex.exclusive_before_bounds": "Core0.ReviewIndex.exclusive_before_bounds",
    "theories/ReviewIndex.authorized_pair_bounds": "Core0.ReviewIndex.authorized_pair_bounds",
    "theories/ReviewIndex.missing_in_range": "Core0.ReviewIndex.missing_in_range",
    "theories/ReviewIndex.missing_before_bounds": "Core0.ReviewIndex.missing_before_bounds",
    "theories/ReviewIndex.present_integer_bounds": "Core0.ReviewIndex.present_integer_bounds",
    "theories/ReviewClosures.captures_are_numbered_in_order": "Core0.ReviewClosures.captures_are_numbered_in_order",
    "theories/ReviewClosures.a_shared_capture_cannot_be_written": "Core0.ReviewClosures.a_shared_capture_cannot_be_written",
    "theories/ReviewClosures.no_exclusive_capture_under_a_live_view": "Core0.ReviewClosures.no_exclusive_capture_under_a_live_view",
    "theories/ReviewClosures.an_exclusive_capture_after_the_view_has_ended": "Core0.ReviewClosures.an_exclusive_capture_after_the_view_has_ended",
    "theories/ReviewClosures.capture_bad": "Core0.ReviewClosures.capture_bad",
    "theories/ReviewClosures.capture_good": "Core0.ReviewClosures.capture_good",
    "theories/ReviewClosures.an_owner_read_beside_a_shared_capture": "Core0.ReviewClosures.an_owner_read_beside_a_shared_capture",
    "theories/ReviewReads.a_named_read_keeps_the_view": "Core0.ReviewReads.a_named_read_keeps_the_view",
    "theories/ReviewReads.and_keeps_its_protection": "Core0.ReviewReads.and_keeps_its_protection",
    "theories/ClosureCases.closure_gap": "Core0.ClosureCases.closure_gap",
    "theories/LastCases.reassignment_bad": "Core0.LastCases.reassignmentBad",
    "theories/LastCases.one_arm_bad": "Core0.LastCases.oneArmBad",
    "theories/ClosureCases.stored_bad": "Core0.ClosureCases.stored_bad",
    "theories/LastCases.saved_fall_bad": "Core0.LastCases.savedFallBad",
    "theories/LastCases.saved_break_bad": "Core0.LastCases.savedBreakBad",
    "theories/LastCases.discriminant": "Core0.LastCases.discriminant",
    "theories/Selection.indexed_bad": "Core0.Selection.indexedBad",
    "theories/ClosureCases.through_closure": "Core0.ClosureCases.through_closure",
    "theories/LastCases.overwritten_slot": "Core0.LastCases.overwrittenSlot",
    "theories/Neighbors.join_end": "Core0.Neighbors.join_end",
    "theories/Neighbors.stored_end": "Core0.Neighbors.stored_end",
    "theories/Neighbors.saved_end": "Core0.Neighbors.saved_end",
    "theories/Neighbors.break_end": "Core0.Neighbors.break_end",
    "theories/Neighbors.pattern_end": "Core0.Neighbors.pattern_end",
    "theories/Neighbors.copy_end": "Core0.Neighbors.copy_end",
    "theories/Neighbors.index_end": "Core0.Neighbors.index_end",
}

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
