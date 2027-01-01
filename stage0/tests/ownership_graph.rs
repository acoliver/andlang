//! The gate 3 ownership graph (`andlang og`, docs/design/ownership-migration.md):
//! the graph checked in for Rocq is the one the compiler lowers today, and a
//! form the lowering does not handle is refused rather than approximated.

mod fixtures;

use std::path::{Path, PathBuf};
use std::process::{Command, Output};
use std::sync::OnceLock;

/// The self-hosted compiler, built once for this test binary.
fn compiler() -> &'static Path {
    static EXE: OnceLock<PathBuf> = OnceLock::new();
    EXE.get_or_init(|| fixtures::build_stage1("andlang-og-stage1"))
}

fn og(file: &Path) -> Output {
    Command::new(compiler())
        .args(["og", "--error-format=short"])
        .arg(file)
        .current_dir(fixtures::root())
        .output()
        .unwrap()
}

/// The final read can be many statements away, or delayed until unwind.
/// A write immediately after the last ordinary read is legal.
#[test]
fn long_block_last_read() {
    let gap = "    count = count + 1\n".repeat(128);
    for (name, early, end, verdict) in [
        ("released", "", "println(v)\n    s.clear()", "true"),
        ("later", "", "s.clear()\n    println(v)", "false"),
        ("deferred", "defer { println(v) }", "s.clear()", "false"),
    ] {
        let file = Path::new(env!("CARGO_TARGET_TMPDIR")).join(format!("og_long_{name}.and"));
        let source = format!(
            r#"fn main() {{
    var s = "a".to_string()
    const v = s.as_str()
    var count: i64 = 0
    {early}
    println(v)
{gap}    {end}
}}
"#
        );
        std::fs::write(&file, source).unwrap();
        let out = og(&file);
        assert!(out.status.success(), "{name}: {}", String::from_utf8_lossy(&out.stderr));
        let graph = String::from_utf8(out.stdout).unwrap();
        assert!(graph.contains(&format!("main_rows result after = {verdict}.")), "{name}");
        if verdict == "false" {
            assert!(String::from_utf8_lossy(&out.stderr).contains("rejected at PC"), "{name}");
        }
    }
}

/// The checked-in oracles: source, generated theory, expected verdict.
const ORACLES: &[(&str, &str, &str)] = &[
    ("oracle/og_sample1", "OgSample1", "true"),
    ("oracle/og_moved", "OgMoved", "false"),
    ("oracle/og_flow", "OgFlow", "true"),
    ("oracle/og_branch_moved", "OgBranchMoved", "false"),
    ("oracle/og_loop_moved", "OgLoopMoved", "false"),
    ("oracle/og_enum_copy", "OgEnumCopy", "true"),
    ("oracle/og_enum_view", "OgEnumView", "false"),
    ("oracle/og_closure_loop", "OgClosureLoop", "true"),
    ("oracle/og_closure_loop_bad", "OgClosureLoopBad", "false"),
    ("oracle/og_closure_field", "OgClosureField", "false"),
    ("oracle/og_loop_break", "OgLoopBreak", "true"),
    ("oracle/og_view_list_alias", "OgViewListAlias", "false"),
    ("oracle/og_view_list_sort", "OgViewListSort", "false"),
    ("oracle/og_view_field", "OgViewField", "true"),
    ("oracle/og_method_view", "OgMethodView", "false"),
    ("oracle/og_box_field", "OgBoxField", "false"),
    ("oracle/og_recursive_list", "OgRecursiveList", "true"),
    ("oracle/og_str_param", "OgStrParam", "true"),
    ("oracle/og_str_result", "OgStrResult", "true"),
    ("oracle/og_str_name", "OgStrName", "false"),
    ("oracle/og_frozen_view", "OgFrozenView", "true"),
    ("oracle/og_slice_param", "OgSliceParam", "true"),
    ("oracle/og_branch_value", "OgBranchValue", "true"),
    ("oracle/og_branch_value_bad", "OgBranchValueBad", "false"),
    ("oracle/og_return_names", "OgReturnNames", "true"),
    ("oracle/og_return_live", "OgReturnLive", "false"),
    ("oracle/og_return_after", "OgReturnAfter", "true"),
    ("oracle/og_for_each", "OgForEach", "true"),
    ("oracle/og_for_each_mut", "OgForEachMut", "false"),
    ("oracle/og_for_each_shared", "OgForEachShared", "true"),
    ("oracle/og_logic", "OgLogic", "true"),
    ("oracle/og_logic_bad", "OgLogicBad", "false"),
    ("oracle/og_logic_calls", "OgLogicCalls", "true"),
    ("oracle/og_temp_scrutinee", "OgTempScrutinee", "true"),
    ("oracle/og_temp_scrutinee_bad", "OgTempScrutineeBad", "false"),
    ("oracle/og_temp_scrutinee_capture", "OgTempScrutineeCapture", "false"),
    ("oracle/og_computed_index", "OgComputedIndex", "true"),
    ("oracle/og_computed_index_bad", "OgComputedIndexBad", "false"),
    ("oracle/og_copy_parts", "OgCopyParts", "true"),
    ("oracle/og_copy_parts_bad", "OgCopyPartsBad", "false"),
    ("oracle/og_copy_units", "OgCopyUnits", "false"),
    ("oracle/og_copy_self", "OgCopySelf", "false"),
    ("oracle/og_is_chain", "OgIsChain", "true"),
    ("oracle/og_is_chain_bad", "OgIsChainBad", "false"),
    ("oracle/og_built_take", "OgBuiltTake", "true"),
    ("oracle/og_built_take_method", "OgBuiltTakeMethod", "true"),
    ("oracle/og_built_take_bad", "OgBuiltTakeBad", "false"),
    ("oracle/og_built_take_method_bad", "OgBuiltTakeMethodBad", "false"),
    ("oracle/og_built_take_moved", "OgBuiltTakeMoved", "false"),
    ("oracle/og_format_value", "OgFormatValue", "true"),
    ("oracle/og_format_value_bad", "OgFormatValueBad", "false"),
    ("oracle/og_format_call_bad", "OgFormatCallBad", "false"),
    ("oracle/og_param_alias", "OgParamAlias", "true"),
    ("oracle/og_binding_lend", "OgBindingLend", "true"),
    ("oracle/og_binding_store_bad", "OgBindingStoreBad", "false"),
    ("oracle/og_binding_lend_bad", "OgBindingLendBad", "false"),
    ("oracle/og_binding_loop_bad", "OgBindingLoopBad", "false"),
    ("oracle/og_copy_take", "OgCopyTake", "true"),
    ("oracle/og_copy_take_bad", "OgCopyTakeBad", "false"),
    ("oracle/og_copy_unit_bad", "OgCopyUnitBad", "false"),
    ("oracle/og_binding_value", "OgBindingValue", "true"),
    ("oracle/og_binding_value_bad", "OgBindingValueBad", "false"),
    ("oracle/og_destructure", "OgDestructure", "true"),
    ("oracle/og_destructure_bad", "OgDestructureBad", "false"),
    ("oracle/og_match_move", "OgMatchMove", "true"),
    ("oracle/og_question", "OgQuestion", "true"),
    ("oracle/og_question_bad", "OgQuestionBad", "false"),
    ("oracle/og_match_view_bad", "OgMatchViewBad", "false"),
    ("oracle/og_question_twice_bad", "OgQuestionTwiceBad", "false"),
    ("oracle/og_frozen_push", "OgFrozenPush", "true"),
    ("oracle/og_frozen_push_bad", "OgFrozenPushBad", "false"),
    ("oracle/og_hold_params", "OgHoldParams", "true"),
    ("oracle/og_hold_params_bad", "OgHoldParamsBad", "false"),
    ("oracle/og_held_via_bad", "OgHeldViaBad", "false"),
    ("oracle/og_continue", "OgContinue", "true"),
    ("oracle/og_continue_bad", "OgContinueBad", "false"),
    ("oracle/og_or_pattern", "OgOrPattern", "true"),
    ("oracle/og_or_pattern_bad", "OgOrPatternBad", "false"),
    ("oracle/og_text_compare", "OgTextCompare", "true"),
    ("oracle/og_text_compare_bad", "OgTextCompareBad", "false"),
    ("oracle/og_format_temp", "OgFormatTemp", "true"),
    ("oracle/og_format_temp_bad", "OgFormatTempBad", "false"),
    ("oracle/og_format_hold_bad", "OgFormatHoldBad", "false"),
    ("oracle/og_literal_temp", "OgLiteralTemp", "true"),
    ("oracle/og_literal_temp_bad", "OgLiteralTempBad", "false"),
    ("oracle/og_never", "OgNever", "true"),
    ("oracle/og_never_bad", "OgNeverBad", "false"),
    ("oracle/og_ref_watch", "OgRefWatch", "true"),
    ("oracle/og_ref_watch_bad", "OgRefWatchBad", "false"),
    ("oracle/og_ref_wide_bad", "OgRefWideBad", "false"),
    ("oracle/og_apart_view", "OgApartView", "true"),
    ("oracle/og_apart_view_bad", "OgApartViewBad", "false"),
    ("oracle/og_frozen_slots", "OgFrozenSlots", "true"),
    ("oracle/og_builtin_temp", "OgBuiltinTemp", "true"),
    ("oracle/og_builtin_temp_bad", "OgBuiltinTempBad", "false"),
    ("oracle/og_assign_built", "OgAssignBuilt", "true"),
    ("oracle/og_assign_built_bad", "OgAssignBuiltBad", "false"),
    ("oracle/og_branch_part", "OgBranchPart", "true"),
    ("oracle/og_branch_part_bad", "OgBranchPartBad", "false"),
    ("oracle/og_branch_live_bad", "OgBranchLiveBad", "false"),
    ("oracle/og_or_copy", "OgOrCopy", "true"),
    ("oracle/og_or_copy_bad", "OgOrCopyBad", "false"),
    ("oracle/og_guard", "OgGuard", "true"),
    ("oracle/og_guard_bad", "OgGuardBad", "false"),
    ("oracle/og_guard_live_bad", "OgGuardLiveBad", "false"),
    ("oracle/og_guard_index_bad", "OgGuardIndexBad", "false"),
    ("oracle/og_guard_move_bad", "OgGuardMoveBad", "false"),
    ("oracle/og_temp_is", "OgTempIs", "true"),
    ("oracle/og_temp_is_bad", "OgTempIsBad", "false"),
    ("oracle/og_nested_pat", "OgNestedPat", "true"),
    ("oracle/og_nested_pat_bad", "OgNestedPatBad", "false"),
    ("oracle/og_for_mut_param", "OgForMutParam", "true"),
    ("oracle/og_for_mut_param_bad", "OgForMutParamBad", "false"),
    ("oracle/og_for_mut_field_bad", "OgForMutFieldBad", "false"),
    ("oracle/og_field_index", "OgFieldIndex", "true"),
    ("oracle/og_field_index_bad", "OgFieldIndexBad", "false"),
    ("oracle/og_guard_self_bad", "OgGuardSelfBad", "false"),
    ("oracle/og_while_logic", "OgWhileLogic", "true"),
    ("oracle/og_while_logic_bad", "OgWhileLogicBad", "false"),
    ("oracle/og_take_literal", "OgTakeLiteral", "true"),
    ("oracle/og_take_literal_bad", "OgTakeLiteralBad", "false"),
    ("oracle/og_match_text", "OgMatchText", "true"),
    ("oracle/og_match_text_bad", "OgMatchTextBad", "false"),
    ("oracle/og_text_builtin", "OgTextBuiltin", "true"),
    ("oracle/og_text_builtin_bad", "OgTextBuiltinBad", "false"),
    ("oracle/og_alt_bind", "OgAltBind", "true"),
    ("oracle/og_alt_bind_bad", "OgAltBindBad", "false"),
    ("oracle/og_view_read", "OgViewRead", "true"),
    ("oracle/og_view_read_bad", "OgViewReadBad", "false"),
    ("oracle/og_view_return_bad", "OgViewReturnBad", "false"),
    ("oracle/og_instance", "OgInstance", "true"),
    ("oracle/og_instance_bad", "OgInstanceBad", "false"),
    ("oracle/og_hoist", "OgHoist", "true"),
    ("oracle/og_hoist_bad", "OgHoistBad", "false"),
    ("oracle/og_element_read", "OgElementRead", "true"),
    ("oracle/og_element_read_bad", "OgElementReadBad", "false"),
    ("oracle/og_store_held", "OgStoreHeld", "true"),
    ("oracle/og_store_held_bad", "OgStoreHeldBad", "false"),
    ("oracle/og_element_write_bad", "OgElementWriteBad", "false"),
    ("oracle/og_defer_write_bad", "OgDeferWriteBad", "false"),
    ("oracle/og_element_lend", "OgElementLend", "true"),
    ("oracle/og_element_lend_bad", "OgElementLendBad", "false"),
    ("oracle/og_element_match", "OgElementMatch", "true"),
    ("oracle/og_element_match_bad", "OgElementMatchBad", "false"),
    ("oracle/og_element_store", "OgElementStore", "true"),
    ("oracle/og_element_store_bad", "OgElementStoreBad", "false"),
    ("oracle/og_copy_lend", "OgCopyLend", "true"),
    ("oracle/og_copy_lend_bad", "OgCopyLendBad", "false"),
    ("oracle/og_copy_array_bad", "OgCopyArrayBad", "false"),
    ("oracle/og_copy_view_bad", "OgCopyViewBad", "false"),
    ("oracle/og_element_arg", "OgElementArg", "true"),
    ("oracle/og_element_arg_bad", "OgElementArgBad", "false"),
    ("oracle/og_element_bind", "OgElementBind", "true"),
    ("oracle/og_element_bind_bad", "OgElementBindBad", "false"),
    ("oracle/og_element_builtin", "OgElementBuiltin", "true"),
    ("oracle/og_element_builtin_bad", "OgElementBuiltinBad", "false"),
    ("oracle/og_unused_binding", "OgUnusedBinding", "true"),
    ("oracle/og_unused_binding_bad", "OgUnusedBindingBad", "false"),
    ("oracle/og_unused_derived_bad", "OgUnusedDerivedBad", "false"),
    ("oracle/og_box_contents", "OgBoxContents", "true"),
    ("oracle/og_box_contents_bad", "OgBoxContentsBad", "false"),
    ("oracle/og_hoist_branch", "OgHoistBranch", "true"),
    ("oracle/og_hoist_branch_bad", "OgHoistBranchBad", "false"),
    ("oracle/og_hoist_logic_bad", "OgHoistLogicBad", "false"),
    ("oracle/og_built_lend", "OgBuiltLend", "true"),
    ("oracle/og_built_lend_bad", "OgBuiltLendBad", "false"),
    ("oracle/og_settled_test", "OgSettledTest", "true"),
    ("oracle/og_settled_test_bad", "OgSettledTestBad", "false"),
    ("oracle/og_receiver_read", "OgReceiverRead", "true"),
    ("oracle/og_receiver_read_bad", "OgReceiverReadBad", "false"),
    ("oracle/og_foreign", "OgForeign", "true"),
    ("oracle/og_foreign_bad", "OgForeignBad", "false"),
    ("oracle/og_own_index", "OgOwnIndex", "true"),
    ("oracle/og_own_index_bad", "OgOwnIndexBad", "false"),
    ("oracle/og_text_iter", "OgTextIter", "true"),
    ("oracle/og_text_iter_bad", "OgTextIterBad", "false"),
    ("oracle/og_static_text", "OgStaticText", "true"),
    ("oracle/og_static_text_bad", "OgStaticTextBad", "false"),
    ("oracle/og_slice_bounds", "OgSliceBounds", "true"),
    ("oracle/og_slice_bounds_bad", "OgSliceBoundsBad", "false"),
    ("oracle/og_call_view", "OgCallView", "true"),
    ("oracle/og_call_view_bad", "OgCallViewBad", "false"),
    ("oracle/og_call_view_two", "OgCallViewTwo", "true"),
    ("oracle/og_call_view_hold_bad", "OgCallViewHoldBad", "false"),
    ("oracle/og_ref_later", "OgRefLater", "true"),
    ("oracle/og_ref_later_bad", "OgRefLaterBad", "false"),
    ("oracle/og_ref_early_bad", "OgRefEarlyBad", "false"),
    ("oracle/og_if_branch", "OgIfBranch", "true"),
    ("oracle/og_if_branch_bad", "OgIfBranchBad", "false"),
    ("oracle/og_if_keep_bad", "OgIfKeepBad", "false"),
    ("oracle/og_receiver_later", "OgReceiverLater", "true"),
    ("oracle/og_receiver_later_bad", "OgReceiverLaterBad", "false"),
    ("oracle/og_head_lend", "OgHeadLend", "true"),
    ("oracle/og_head_lend_bad", "OgHeadLendBad", "false"),
    ("oracle/og_ref_param", "OgRefParam", "true"),
    ("oracle/og_ref_param_bad", "OgRefParamBad", "false"),
    ("oracle/og_owned_first", "OgOwnedFirst", "true"),
    ("oracle/og_owned_first_bad", "OgOwnedFirstBad", "false"),
    ("oracle/og_owned_second_bad", "OgOwnedSecondBad", "false"),
    ("oracle/og_print_hold", "OgPrintHold", "true"),
    ("oracle/og_print_hold_bad", "OgPrintHoldBad", "false"),
    ("oracle/og_for_temp", "OgForTemp", "true"),
    ("oracle/og_for_temp_bad", "OgForTempBad", "false"),
    ("oracle/og_view_branch", "OgViewBranch", "true"),
    ("oracle/og_view_branch_bad", "OgViewBranchBad", "false"),
    ("cases/ownership/reassign.good", "OgPairReassign", "true"),
    ("cases/ownership/reassign.bad", "OgPairReassignBad", "false"),
    ("cases/ownership/alias.good", "OgPairAlias", "true"),
    ("cases/ownership/alias.bad", "OgPairAliasBad", "false"),
    ("cases/ownership/fields.good", "OgPairFields", "true"),
    ("cases/ownership/fields.bad", "OgPairFieldsBad", "false"),
    ("cases/ownership/branch_gap.good", "OgPairBranchGap", "true"),
    ("cases/ownership/branch_gap.bad", "OgPairBranchGapBad", "false"),
    ("cases/ownership/join.good", "OgPairJoin", "true"),
    ("cases/ownership/join.bad", "OgPairJoinBad", "false"),
    ("cases/ownership/back_edge.good", "OgPairBackEdge", "true"),
    ("cases/ownership/back_edge.bad", "OgPairBackEdgeBad", "false"),
    ("cases/ownership/argument.good", "OgPairArgument", "true"),
    ("cases/ownership/argument.bad", "OgPairArgumentBad", "false"),
    ("cases/ownership/argument_take.good", "OgPairArgumentTake", "true"),
    ("cases/ownership/argument_take.bad", "OgPairArgumentTakeBad", "false"),
    // receiver.bad is refused by elaboration (E0601) before the graph.
    ("cases/ownership/receiver.good", "OgPairReceiver", "true"),
    ("cases/ownership/copy_payload.good", "OgPairCopyPayload", "true"),
    ("cases/ownership/copy_payload.bad", "OgPairCopyPayloadBad", "false"),
    ("cases/ownership/match_arm.good", "OgPairMatchArm", "true"),
    ("cases/ownership/match_arm.bad", "OgPairMatchArmBad", "false"),
    ("cases/ownership/pattern.good", "OgPairPattern", "true"),
    ("cases/ownership/pattern.bad", "OgPairPatternBad", "false"),
    ("cases/ownership/defer_order.good", "OgPairDeferOrder", "true"),
    ("cases/ownership/defer_order.bad", "OgPairDeferOrderBad", "false"),
    ("cases/ownership/closure_gap.good", "OgPairClosureGap", "true"),
    ("cases/ownership/closure_gap.bad", "OgPairClosureGapBad", "false"),
    ("cases/ownership/capture.good", "OgPairCapture", "true"),
    ("cases/ownership/capture.bad", "OgPairCaptureBad", "false"),
    ("cases/ownership/capture_view.good", "OgPairCaptureView", "true"),
    ("cases/ownership/capture_view.bad", "OgPairCaptureViewBad", "false"),
    ("cases/ownership/argument_closure.good", "OgPairArgumentClosure", "true"),
    ("cases/ownership/argument_closure.bad", "OgPairArgumentClosureBad", "false"),
    ("cases/ownership/index.good", "OgPairIndex", "true"),
    ("cases/ownership/index.bad", "OgPairIndexBad", "false"),
    ("cases/ownership/saved.good", "OgPairSaved", "true"),
    ("cases/ownership/saved.bad", "OgPairSavedBad", "false"),
    ("cases/ownership/break_value.good", "OgPairBreakValue", "true"),
    ("cases/ownership/break_value.bad", "OgPairBreakValueBad", "false"),
    ("cases/ownership/stored.good", "OgPairStored", "true"),
    ("cases/ownership/stored.bad", "OgPairStoredBad", "false"),
    ("cases/ownership/returned.good", "OgPairReturned", "true"),
    ("cases/ownership/returned.bad", "OgPairReturnedBad", "false"),
];

/// Each generated Rocq file is exactly what `andlang og` prints for its
/// source today, and states the verdict expected of it; formal.yml checks
/// in Rocq that `validate11` gives that verdict on the printed evidence.
#[test]
fn checked_in_oracles_are_fresh() {
    let root = fixtures::root();
    for (source, theory, verdict) in ORACLES {
        let out = og(&root.join(format!("formal/{source}.and")));
        assert!(out.status.success(), "{source}: {}", String::from_utf8_lossy(&out.stderr));
        let printed = String::from_utf8_lossy(&out.stdout);
        let file = std::fs::read_to_string(root.join(format!("formal/theories/{theory}.v"))).unwrap();
        assert_eq!(
            printed, file,
            "regenerate formal/theories/{theory}.v from `andlang og formal/{source}.and`"
        );
        assert!(printed.contains(&format!("main_rows result after = {verdict}.")), "{source}: verdict");
    }
}

/// Programs the lowering refuses, with the reason it names.
const REFUSALS: &[(&str, &str, &str)] = &[
        (
            // The block's value would be delivered before its defers run.
            "valued_defer",
            "fn main() {\n    var s = \"abc\".to_string()\n    var v = s.as_str()\n    v = {\n        defer { println(v) }\n        defer { s.clear() }\n        \"literal\"\n    }\n    println(v)\n}\n",
            "a `defer` in a block whose value is used",
        ),
        (
            // A closure value copied, not called.
            "closure_value",
            "fn main() {\n    const f = () => 1\n    const g = f\n    println(\"{f()} {g()}\")\n}\n",
            "a closure value from this kind of expression",
        ),
        (
            // The caller's store would run while f's writer is released.
            "closure_store",
            "fn main() {\n    var n = 0\n    const f = () => {\n        n += 1\n        n\n    }\n    n = f()\n    println(\"{f()}\")\n}\n",
            "a closure call whose value is stored to an existing place",
        ),
        (
            // The inner `while` would end at its own region, not the loop's.
            "break_through",
            "fn main() {\n    var n = 0\n    loop {\n        while n < 3 {\n            n += 1\n            break\n        }\n        break\n    }\n    println(\"{n}\")\n}\n",
            "a `break` out of a loop other than the innermost `loop`",
        ),
        (
            // A labelled break out of the loop through a `while`.
            "break_label",
            "fn main() {\n    var n = 0\n    outer: loop {\n        while n < 3 {\n            n += 1\n            break outer\n        }\n        break\n    }\n    println(\"{n}\")\n}\n",
            "a `break` out of a loop other than the innermost `loop`",
        ),
        (
            // A deferred call of a generic instance of the program, like any
            // deferred call of the program, is refused.
            "defer_generic",
            "fn bad[T](x: T) {\n    var s = \"abc\".to_string()\n    const v = s.as_str()\n    s.clear()\n    println(v)\n}\nfn main() {\n    const n: i64 = 1\n    defer { bad(n) }\n}\n",
            "a deferred call of a function of the program",
        ),
        (
            // A library instance at a program type could dispatch to it.
            // List.clone calls the derived P.clone, code of the program.
            "library_dispatch",
            "@derive(Clone)\nstruct P { a: i64 }\n\nfn main() {\n    var l = List[P].new()\n    const m = l.clone()\n}\n",
            "a call of a function outside the graph",
        ),
        (
            // Library code could dispatch to the program's implementation.
            "library_trait",
            "trait Measure {\n    fn size(self) -> usize {\n        1\n    }\n}\nimpl Measure for String {}\nfn main() {\n    const s = \"abc\".to_string()\n    println(\"{s.size()}\")\n}\n",
            "a program implementing a trait for a library type",
        ),
        (
            "library_drop",
            "impl[K, V] Drop for MapIter[K, V] {\n    fn drop(mut self) {\n        println(\"x\")\n    }\n}\nfn main() {\n    const m = Map[i64, i64].new()\n    const n = m.clone()\n}\n",
            "a program giving a library type a destructor",
        ),
        (
            // The index would be evaluated at the read and is not lowered.
            "view_list_index",
            "fn zap(mut s: String) -> usize {\n    s.clear()\n    0\n}\n\nfn main() {\n    var s = \"abc\".to_string()\n    var vs = List[str].new()\n    vs.push(\"old\")\n    vs[0] = s.as_str()\n    println(vs[zap(mut s)])\n}\n",
            "a list of views indexed by a computed value",
        ),
        (
            "view_list_store_index",
            "fn zap(mut s: String) -> usize {\n    s.clear()\n    0\n}\n\nfn main() {\n    var s = \"abc\".to_string()\n    const v = s.as_str()\n    var vs = List[str].new()\n    vs.push(\"old\")\n    vs[zap(mut s)] = \"new\"\n    println(v)\n}\n",
            "a list of views indexed by a computed value",
        ),
        (
            // One name per push site: a second iteration would rebind it.
            "view_list_loop",
            "fn main() {\n    var s = \"abc\".to_string()\n    var vs = List[str].new()\n    var t = s.as_str()\n    for i in 0..2 {\n        vs.push(t)\n        t = \"x\"\n        println(vs[0])\n    }\n}\n",
            "a view added to a list of views in a loop the list outlives",
        ),
        (
            // The name's view is of `x` on one path and of a literal on the other.
            "str_name_two_sources",
            "fn shout(s: str) -> usize {\n    s.len()\n}\n\nfn main() {\n    const c = true\n    var x = \"abc\".to_string()\n    const v = if c { x.as_str() } else { \"z\" }\n    println(\"{shout(v)}\")\n}\n",
            "a `str` name whose view may be of more than one place",
        ),
        (
            // E0614: `outer` would keep a view of `inner` past its block.
            "str_name_escapes_block",
            "fn shout(s: str) -> usize {\n    s.len()\n}\n\nfn main() {\n    var outer = \"\"\n    if true {\n        const inner = \"abc\".to_string()\n        const v = inner.as_str()\n        outer = v\n        println(\"{shout(v)} {outer}\")\n    }\n}\n",
            "a `str` name assigned a view of a local that may not outlive it",
        ),
        (
            // E0614: the list `vs` would keep a view of `inner` past its block.
            "str_list_escapes_block",
            "fn shout(s: str) -> usize {\n    s.len()\n}\n\nfn main() {\n    var vs = List[str].new()\n    vs.push(\"old\")\n    if true {\n        const inner = \"abc\".to_string()\n        const v = inner.as_str()\n        vs[0] = v\n        println(\"{shout(v)}\")\n        println(vs[0])\n    }\n}\n",
            "a `str` name assigned a view of a local that may not outlive it",
        ),
        (
            // The index calls `zap`, which the frozen element would not show.
            "frozen_element_effectful_index",
            "struct Item { a: i64, b: i64 }\n\nfn zap(mut s: String) -> usize {\n    s.clear()\n    0\n}\n\nfn total(xs: [Item]) -> i64 {\n    var s = \"abc\".to_string()\n    const v = s.as_str()\n    const n = xs[zap(mut s)].a\n    println(v)\n    n\n}\n\nfn main() {\n    var items = List[Item].new()\n    const item = Item { a: 1, b: 2 }\n    items.push(take item)\n    println(\"{total(items[..])}\")\n}\n",
            "a place indexed by a computed value",
        ),
        (
            // The same through a `ref` binding of the element.
            "frozen_ref_effectful_index",
            "struct Item { a: i64, b: i64 }\n\nfn zap(mut s: String) -> usize {\n    s.clear()\n    0\n}\n\nfn total(xs: [Item]) -> i64 {\n    var s = \"abc\".to_string()\n    const v = s.as_str()\n    ref it = xs[zap(mut s)]\n    const n = it.a\n    println(v)\n    n\n}\n\nfn main() {\n    var items = List[Item].new()\n    const item = Item { a: 1, b: 2 }\n    items.push(take item)\n    println(\"{total(items[..])}\")\n}\n",
            "a place indexed by a computed value",
        ),
        (
            // The index `i` is a `ref` binding of `n`, assigned while it borrows.
            "frozen_ref_index",
            "struct Item { a: i64, b: i64 }\n\nfn total(xs: [Item]) -> i64 {\n    var n: usize = 0\n    ref i = n\n    n = 1\n    ref it = xs[i]\n    it.a\n}\n\nfn main() {\n    var items = List[Item].new()\n    const item = Item { a: 1, b: 2 }\n    items.push(take item)\n    println(\"{total(items[..])}\")\n}\n",
            "a place indexed by a computed value",
        ),
        (
            // The return would end the loop's name before `ds.clear()` and
            // the read of `d` run at unwind.
            "for_each_defer",
            "struct Diag { code: i64, msg: String }\n\nfn find() -> i64 {\n    var ds = List[Diag].new()\n    const d1 = Diag { code: 1, msg: \"a\".to_string() }\n    ds.push(take d1)\n    for d in ds {\n        defer { println(\"{d.msg}\") }\n        defer { ds.clear() }\n        return d.code\n    }\n    0\n}\n\nfn main() {\n    println(\"{find()}\")\n}\n",
            "a `defer` in a `for` over a list or text of the function's own",
        ),
        (
            // #197: `n` is moved out of the temporary and destroyed at the end
            // of the `if` block, while `w` still views it.
            "temp_scrutinee_view_escapes",
            "enum Shape { Dot, Named(String) }\n\nfn make(k: i64) -> Shape {\n    if k > 2 {\n        return Shape.Named(\"big\".to_string())\n    }\n    Shape.Dot\n}\n\nfn main() {\n    var w = \"x\"\n    if make(3) is .Named(n) {\n        w = n.as_str()\n    }\n    println(w)\n}\n",
            "a `str` name assigned a view of a local that may not outlive it",
        ),
        (
            // The index calls `pick`, which the graph would not evaluate.
            "owned_effectful_index",
            "fn pick(mut xs: List[i64]) -> usize {\n    xs.clear()\n    0\n}\n\nfn main() {\n    var xs = List[i64].new()\n    xs.push(1)\n    var ys = List[i64].new()\n    ys.push(2)\n    const n = ys[pick(mut xs)]\n    println(\"{n}\")\n}\n",
            "a place indexed by a computed value",
        ),
        (
            // The index reads `n` after the first argument moves it.
            "sibling_moved_index",
            "fn update(take n: usize, mut value: i64) {\n    value = 42\n}\n\nfn main() {\n    var xs = List[i64].new()\n    xs.push(1)\n    var n: usize = 0\n    update(take n, mut xs[n])\n    println(\"{xs[0]}\")\n}\n",
            "an index reading a local another argument lends `mut` or moves",
        ),
        (
            // A conjunct that returns would leave the earlier tests unpatched.
            "chain_never_completes",
            "enum Item { Text(String), Gone }\n\nfn wipe(mut it: Item) -> bool {\n    it = Item.Gone\n    true\n}\n\nfn main() {\n    var it = Item.Text(\"abc\".to_string())\n    while true {\n        if it is .Text(s) && wipe(mut it) && ({\n            println(\"{s}\")\n            return\n        } || false) {}\n    }\n}\n",
            "never completes",
        ),
        (
            // The built value calls `wipe` after `s` is lent to `keep`.
            "built_after_lend",
            "enum Tok { Ident(String, i64), End }\n\nfn wipe(mut s: String) -> i64 {\n    s.clear()\n    0\n}\n\nfn keep(s: String, take t: Tok) -> i64 {\n    0\n}\n\nfn main() {\n    var s = \"abc\".to_string()\n    const n = keep(s, Tok.Ident(\"x\".to_string(), wipe(mut s)))\n    println(\"{n}\")\n}\n",
            "a built value that computes, passed after a lent or owned argument",
        ),
        (
            // The built value's index reads `i`, which the first argument moves.
            "built_reads_moved",
            "struct Item { value: i64 }\n\nfn consume(take n: usize, take item: Item) {}\n\nfn main() {\n    var xs = List[i64].new()\n    xs.push(42)\n    var i: usize = 0\n    consume(take i, Item { value: xs[i] })\n}\n",
            "a built argument among arguments that move or lend `mut` a local another reads",
        ),
        (
            // The built value moves `i`, which the second argument's index reads.
            "built_moves_index",
            "struct Item { n: usize }\n\nfn consume(take item: Item, v: i64) {}\n\nfn main() {\n    var xs = List[i64].new()\n    xs.push(42)\n    var i: usize = 0\n    consume(Item { n: take i }, xs[i])\n}\n",
            "a built argument among arguments that move or lend `mut` a local another reads",
        ),
        (
            // One built value moves `i`, the other's index reads it.
            "built_pair_moves_index",
            "struct Item { n: usize }\n\nfn consume(take a: Item, take b: Item) {}\n\nfn main() {\n    var xs = List[usize].new()\n    xs.push(42)\n    var i: usize = 0\n    consume(Item { n: take i }, Item { n: xs[i] })\n}\n",
            "a built argument among arguments that move or lend `mut` a local another reads",
        ),
        (
            // A format string passed in a nested call: its reads would run first.
            "format_nested",
            "fn width(s: String) -> i64 {\n    s.len() as! i64\n}\n\nfn same(take s: String) -> String {\n    s\n}\n\nfn main() {\n    const k = 3\n    const n = width(same(\"{k}\"))\n    println(\"{n}\")\n}\n",
            "a built value passed inside an expression or after a nested call",
        ),
        (
            // One part moves `i`, which another part's index reads.
            "format_part_moves_index",
            "fn main() {\n    var xs = List[usize].new()\n    xs.push(42)\n    var i: usize = 0\n    const msg = \"{take i} {xs[i]}\"\n    println(msg)\n}\n",
            "a format string with a part that moves a local another part reads",
        ),
        (
            // The same in a printed format string.
            "print_part_moves_index",
            "fn main() {\n    var xs = List[usize].new()\n    xs.push(42)\n    var i: usize = 0\n    println(\"{take i} {xs[i]}\")\n}\n",
            "a format string with a part that moves a local another part reads",
        ),
        (
            // A lent format string moves `i`, which the next argument's index reads.
            "moved_index_borrowed_format",
            "fn show(s: String, n: usize) {}\n\nfn main() {\n    var xs = List[usize].new()\n    xs.push(42)\n    var i: usize = 0\n    show(\"{take i}\", xs[i])\n}\n",
            "a place indexed by a computed value",
        ),
        (
            // One part moves `i` and reads it as an index.
            "moved_index_one_part",
            "fn main() {\n    var xs = List[usize].new()\n    xs.push(42)\n    var i: usize = 0\n    const msg = \"{(take i) + xs[i]}\"\n    println(msg)\n}\n",
            "a place indexed by a computed value",
        ),
        (
            // A pattern binding of a `mut` parameter, which the function may change.
            "mut_param_pattern",
            "enum Kind { Name(String), Gone }\n\nstruct Item { kind: Kind }\n\nfn wipe(mut it: Item) {\n    it.kind = Kind.Gone\n}\n\nfn show(mut it: Item) {\n    match it.kind {\n        .Name(s) => {\n            wipe(mut it)\n            println(s)\n        },\n        .Gone => {},\n    }\n}\n\nfn main() {\n    var it = Item { kind: Kind.Name(\"ab\".to_string()) }\n    show(mut it)\n}\n",
            "a pattern or `ref` binding that borrows from a `mut` parameter",
        ),
        (
            // A `ref` binding of a `mut` parameter.
            "mut_param_ref",
            "struct Item { label: String, n: i64 }\n\nfn width(s: String) -> i64 {\n    s.len() as! i64\n}\n\nfn grow(mut it: Item) -> i64 {\n    ref l = it.label\n    it.n += 1\n    width(l)\n}\n\nfn main() {\n    var it = Item { label: \"ab\".to_string(), n: 0 }\n    println(\"{grow(mut it)}\")\n}\n",
            "a pattern or `ref` binding that borrows from a `mut` parameter",
        ),
        (
            // A `ref` binding returned, a move out of what it borrows.
            "ref_binding_return",
            "fn bad() -> String {\n    const x = \"abc\".to_string()\n    ref r = x\n    r\n}\n\nfn main() {\n    const s = bad()\n    println(s)\n}\n",
            "a write, `mut` lend or move through a pattern or `ref` binding",
        ),
        (
            // A pattern binding passed to a `take` parameter.
            "binding_move",
            "fn keep(take s: String) -> i64 {\n    s.len() as! i64\n}\n\nfn main() {\n    var x: String? = Some(\"ab\".to_string())\n    if x is Some(s) {\n        println(\"{keep(take s)}\")\n    }\n}\n",
            "a write, `mut` lend or move through a pattern or `ref` binding",
        ),
        (
            // A discarded `is` test that does not move reads the whole value.
            "discarded_is_test",
            "fn main() {\n    var p = (1, 2)\n    var f = () => { p = (3, 4) }\n    const _ = p is (_, _)\n    f()\n}\n",
            "an `is` test of this kind of pattern",
        ),
        (
            // A binding with a subpattern in a moving arm: two owners of one part.
            "moving_at_binding",
            "fn main() {\n    const x: String? = Some(\"abc\".to_string())\n    match take x {\n        Some(a @ b) => println(a),\n        None => {},\n    }\n}\n",
            "this kind of pattern",
        ),
        (
            // The source destroys the formatted temporary at the end of the
            // statement, the graph at the end of the block.
            "format_temp_view",
            "fn first(text: str) -> str {\n    text\n}\n\nfn main() {\n    const n = 3\n    first(\"{n}\".as_str())\n    println(\"{n}\")\n}\n",
            "a formatted `str` lent to a call whose result borrows",
        ),
        (
            // A view of a formatted temporary pushed to a list outlives it
            // (stage0 and the self-hosted checker accept this).
            "format_temp_list",
            "fn main() {\n    const n = 3\n    var xs = List[str].new()\n    xs.push(\"{n}\".as_str())\n    println(\"{xs.len()}\")\n}\n",
            "a `str` view of a temporary",
        ),
        (
            // The source destroys a lent temporary at the end of the
            // statement, the graph at the end of the block.
            "literal_temp_view",
            "struct Pair { a: i64, b: i64 }\n\nfn first(p: Pair) -> ref i64 {\n    p.a\n}\n\nfn main() {\n    println(\"{first(Pair { a: 3, b: 4 })}\")\n}\n",
            "a temporary lent to a call whose result borrows",
        ),
        (
            // A `Never` value passed on to a function that returns it: no value
            // of type `Never` is lowered.
            "never_param",
            "fn halt() -> Never {\n    loop {}\n}\n\nfn relay(take x: Never) -> Never {\n    take x\n}\n\nfn main() {\n    relay(halt())\n}\n",
            "a value of type `Never`",
        ),
        (
            // A `defer` runs as its block ends, after a watched `ref` local's
            // loans.
            "watched_ref_defer",
            "struct Item { kind: i64, name: String }\n\nstruct Store { head: Item, count: i64 }\n\nfn item(s: Store, k: usize) -> ref Item {\n    s.head\n}\n\nfn bump(mut s: Store) -> i64 {\n    const z: usize = 0\n    var n = 0\n    {\n        const it = item(s, z)\n        defer { s.count = it.kind }\n        n = it.kind\n    }\n    n\n}\n\nfn main() {\n    var s = Store { head: Item { kind: 5, name: \"hd\".to_string() }, count: 0 }\n    println(\"{bump(mut s)}\")\n}\n",
            "a watched `ref` local in a block with a `defer`",
        ),
        (
            // A view of a watched `ref` local's part would outlive its block,
            // and so its loans.
            "watched_ref_escape",
            "struct Item { kind: i64, name: String }\n\nstruct Store { head: Item, count: i64 }\n\nfn item(s: Store, k: usize) -> ref Item {\n    s.head\n}\n\nfn names(mut s: Store) -> i64 {\n    const z: usize = 0\n    var out = List[str].new()\n    {\n        const it = item(s, z)\n        out.push(it.name.as_str())\n    }\n    s.head = Item { kind: 1, name: \"replaced\".to_string() }\n    out.len() as! i64\n}\n\nfn main() {\n    var s = Store { head: Item { kind: 5, name: \"hd\".to_string() }, count: 0 }\n    println(\"{names(mut s)}\")\n}\n",
            "a `str` name assigned a view of a local that may not outlive it",
        ),
        (
            // The printed view's `Via 0` is the grant its `BindView` adds; under
            // `it`'s loans renumbering would make it name the loan instead.
            "watched_ref_print",
            "struct Item { kind: i64 }\nstruct Store { head: Item }\n\nfn item(s: Store) -> ref Item {\n    s.head\n}\n\nfn number(a: Item) -> ref i64 {\n    a.kind\n}\n\nfn main() {\n    var s = Store { head: Item { kind: 5 } }\n    const other = Item { kind: 9 }\n    const it = item(s)\n    println(\"{number(other)}\")\n    println(\"{it.kind}\")\n}\n",
            "a printed view under a watched `ref` local's loans",
        ),
        (
            // `c` views a part of `o`, lent `mut` first: the formatted value
            // cannot be computed before `o` is lent.
            "apart_same_root",
            "enum Out { Text(String), Empty }\n\nstruct Sink { count: i64, out: Out }\n\nfn line(mut o: Sink, s: str) {\n    o.count += s.len() as! i64\n    o.out = Out.Empty\n}\n\nfn main() {\n    var t = \"v\".to_string()\n    t.push_str(\"1\")\n    var o = Sink { count: 0, out: Out.Text(t) }\n    match o.out {\n        .Text(c) => line(mut o, \"text {c};\".as_str()),\n        .Empty => {},\n    }\n    println(\"{o.count}\")\n}\n",
            "a computed value lent inside an expression or after a `mut` or owned argument",
        ),
        (
            // A value computed for a built-in inside another call's argument
            // would run before that call's earlier arguments.
            "builtin_temp_nested",
            "fn tag(n: i64) -> String {\n    var t = \"a\".to_string()\n    if n > 0 {\n        t.push_str(\"b\")\n    }\n    t\n}\n\nfn show(b: bool) -> i64 {\n    if b { 1 } else { 0 }\n}\n\nfn main() {\n    const s = \"ab\".to_string()\n    const n = show(s.starts_with(tag(1).as_str()))\n    println(\"{n}\")\n}\n",
            "a borrowed temporary inside an expression or after a `mut` or owned argument",
        ),
        (
            // A copy of a scoped struct would lose the place its view borrows.
            // Its descriptor already refuses it; og_match.copy_read refuses it
            // again where it is read.
            "scoped_copy",
            "copy scoped struct Span { text: str, at: i64 }\n\nfn first(s: Span) -> Span {\n    s\n}\n\nfn main() {\n    const t = \"abc\".to_string()\n    const s = Span { text: t.as_str(), at: 1 }\n    const u = first(s)\n    println(\"{u.text} {u.at}\")\n}\n",
            "a value of `Span`, which is scoped",
        ),
        (
            // The source tests a guard before it moves the bound parts.
            "guard_moves",
            "enum Tok { Word(String), End }\n\nfn size(take t: Tok, k: i64) -> i64 {\n    match take t {\n        .Word(w) if k > 0 => w.len() as! i64,\n        _ => 0,\n    }\n}\n\nfn main() {\n    const t = Tok.Word(\"ab\".to_string())\n    println(\"{size(take t, 1)}\")\n}\n",
            "a match guard on an arm that moves",
        ),
        (
            // A guard on a place of a `mut` parameter could change it, and no
            // name can watch a parameter's place.
            "guard_mut_param",
            "fn bump(mut n: i64) -> bool {\n    n += 1\n    false\n}\n\nfn classify(mut n: i64) -> i64 {\n    match n {\n        _ if bump(mut n) => 0,\n        1 => 1,\n        _ => 2,\n    }\n}\n\nfn main() {\n    var n = 1\n    println(\"{classify(mut n)}\")\n}\n",
            "a match guard on a place of a `mut` parameter",
        ),
        (
            // The index reads through a pattern binding, a view the graph
            // would need to touch.
            "pattern_field_index",
            "struct Ref { file: u32, item: usize }\n\nfn at(xs: [i64], o: Ref?) -> i64 {\n    if o is Some(r) {\n        return xs[r.item]\n    }\n    0\n}\n\nfn main() {\n    var xs = List[i64].new()\n    xs.push(4)\n    const o: Ref? = Some(Ref { file: 0, item: 0 })\n    println(\"{at(xs[..], o)}\")\n}\n",
            "a place indexed by a computed value",
        ),
        (
            // The index reads an owned local that a guard moves to a
            // `take self` receiver (E0530, [own.move]).
            "owned_field_index",
            "struct Key { at: usize, name: String }\n\nimpl Key {\n    fn done(take self) -> bool {\n        false\n    }\n}\n\nfn pick(xs: [i64], k: i64) -> i64 {\n    const key = Key { at: 0, name: \"a\".to_string() }\n    match k {\n        1 if key.done() => 1,\n        _ => xs[key.at],\n    }\n}\n\nfn main() {\n    var xs = List[i64].new()\n    xs.push(7)\n    println(\"{pick(xs[..], 1)}\")\n}\n",
            "a place indexed by a computed value",
        ),
        (
            // A `while` condition's binding `s` must stay through `wipe` and the
            // body; a value-delivered chain would end it first.
            "while_binding_chain",
            "enum Item { Text(String), Gone }\n\nfn wipe(mut it: Item) -> bool {\n    it = Item.Gone\n    true\n}\n\nfn observe(s: String) {\n    println(\"{s}\")\n}\n\nfn main() {\n    var it = Item.Text(\"abc\".to_string())\n    while it is .Text(s) && wipe(mut it) {\n        observe(s)\n    }\n}\n",
            "a `while` condition binding names",
        ),
        (
            // The `continue` in the condition names the outer loop; the graph's
            // jump would reach the inner one.
            "while_cond_continue",
            "fn ready(n: i64) -> bool {\n    n < 3\n}\n\nfn main() {\n    var n = 0\n    var done = 0\n    while n < 5 {\n        n += 1\n        while ready(n) && {\n            if n == 1 {\n                continue\n            }\n            true\n        } {\n            done += 1\n            break\n        }\n    }\n    println(\"{done}\")\n}\n",
            "a `continue` to a loop other than the innermost",
        ),
        (
            // The condition runs every iteration; the view added there to `vs`,
            // which outlives the loop, would be rebound.
            "while_cond_view_list",
            "fn more(n: i64) -> bool {\n    n < 2\n}\n\nfn main() {\n    var a = \"ab\".to_string()\n    var vs = List[str].new()\n    var n = 0\n    while more(n) && {\n        vs.push(a.as_str())\n        n += 1\n        true\n    } {\n        n += 1\n    }\n    println(\"{vs.len()}\")\n}\n",
            "a view added to a list of views in a loop the list outlives",
        ),
        (
            // A guard could change what the `str` scrutinee views between
            // the arms' tests.
            "text_match_guard",
            "fn pick(m: str, n: i64) -> i64 {\n    match m {\n        \"a\" if n > 0 => 1,\n        _ => 0,\n    }\n}\n\nfn main() {\n    const p = pick(\"a\", 1)\n    println(\"{p}\")\n}\n",
            "a match guard in a match on a `str`",
        ),
        (
            // A guard on alternatives lowered as arms of their own would run
            // once per alternative.
            "alt_bind_guard",
            "struct Place { root: i64, path: List[i64] }\n\nenum Arg { Mut(Place, bool), View(bool, Place), Take(i64) }\n\nfn pick(a: Arg, k: i64) -> i64 {\n    match a {\n        .Mut(p, _) | .View(_, p) if k > 0 => p.root,\n        _ => 0,\n    }\n}\n\nfn main() {\n    const a = Arg.Take(1)\n    println(\"{pick(a, 1)}\")\n}\n",
            "a match guard on alternatives binding parts",
        ),
        (
            // A built part would run `wipe(mut s)` before the call's lends,
            // although `s.as_str()`, which names no place `apart` can
            // compare, already lends `s` (stage0 and self reject it, #351).
            "hoist_unnamed_lend",
            "struct Item { n: i64, name: String }\n\nfn wipe(mut s: String) -> i64 {\n    s.clear()\n    0\n}\n\nfn record(text: str, mut out: List[Item], take it: Item) {\n    println(text)\n    out.push(take it)\n}\n\nfn main() {\n    var s = \"abc\".to_string()\n    var kept = List[Item].new()\n    record(s.as_str(), mut kept, Item { n: wipe(mut s), name: \"b\".to_string() })\n}\n",
            "a built value that computes, passed after a lent or owned argument",
        ),
        (
            // The graph does not read an index, so an index local declared
            // without a value would never be found unready (E0510).
            "uninit_index",
            "copy struct Key { a: i64, b: i64 }\n\nfn total(k: Key, extra: i64) -> i64 {\n    k.a + k.b + extra\n}\n\nfn main() {\n    var ks = List[Key].new()\n    ks.push(Key { a: 1, b: 2 })\n    var i: usize\n    const s = total(ks[i], 1)\n    println(\"{s}\")\n}\n",
            "a place indexed by a computed value",
        ),
        (
            // A guard would be checked against a copy of the element, not
            // the list it changes and later arms test again (as in
            // OgGuardIndexBad; stage0 and self accept it, #217).
            "guard_copied_element",
            "copy enum Item {\n    Value(i64),\n    Empty,\n}\n\nfn reset(mut xs: List[Item]) -> bool {\n    xs = List[Item].new()\n    false\n}\n\nfn classify(take xs0: List[Item]) -> i64 {\n    var xs = xs0\n    const z: usize = 0\n    match xs[z] {\n        _ if reset(mut xs) => 0,\n        .Value(v) => v,\n        _ => 2,\n    }\n}\n\nfn main() {\n    var xs = List[Item].new()\n    xs.push(Item.Value(3))\n    println(\"{classify(take xs)}\")\n}\n",
            "a match guard on a copied element",
        ),
        (
            // A binding with a subpattern on a list element read in place:
            // each local is given a read of the list's leaf, and the
            // subpattern's locals would be missed.
            "element_at_binding",
            "copy struct Id { index: u32, age: u32 }\n\nenum Stmt {\n    Let(Id, List[i64]),\n    Defer(Id),\n}\n\nfn main() {\n    var ss = List[Stmt].new()\n    ss.push(Stmt.Defer(Id { index: 3, age: 1 }))\n    const z: usize = 0\n    if ss[z] is .Defer(a @ b) {\n        println(\"{a.index} {b.age}\")\n    }\n}\n",
            "this kind of pattern",
        ),
        (
            // `get_mut()` borrows the box exclusively while `keep` views it; a
            // shared lend of its contents would hide that.
            "box_get_mut",
            "struct Item { tag: i64, text: String }\n\nfn weight(x: Item) -> i64 {\n    x.tag\n}\n\nfn main() {\n    var b = Box.new(Item { tag: 1, text: \"ab\".to_string() })\n    ref keep = b\n    const n = weight(b.get_mut())\n    const m = weight(keep.get())\n    println(\"{n} {m}\")\n}\n",
            "this kind of expression",
        ),
        (
            // The argument of a `mut self` receiver changes the receiver; only
            // reads of it are computed before the call (two-phase).
            "receiver_changed",
            "struct Pad {\n    items: List[i64],\n    total: i64,\n}\n\nimpl Pad {\n    fn add(mut self, n: i64) {\n        self.items.push(n)\n        self.total += n\n    }\n\n    fn grow(mut self) -> i64 {\n        self.items.push(1)\n        self.total\n    }\n}\n\nfn main() {\n    var p = Pad { items: List[i64].new(), total: 0 }\n    p.add(p.grow())\n    println(\"{p.total}\")\n}\n",
            "a computed value lent inside an expression or after a `mut` or owned argument",
        ),
        (
            // The argument of a `mut self` receiver consumes a part of the
            // receiver's local through a `take self` method; only reads of it
            // are computed before the call (two-phase).
            "receiver_part_taken",
            "struct Pad {\n    name: String,\n    total: i64,\n}\n\nimpl Pad {\n    fn add(mut self, n: i64) {\n        self.total += n\n    }\n\n    fn into_size(take self) -> i64 {\n        self.total\n    }\n}\n\nstruct Two {\n    left: Pad,\n    right: Pad,\n}\n\nfn main() {\n    var t = Two { left: Pad { name: \"a\".to_string(), total: 1 }, right: Pad { name: \"b\".to_string(), total: 2 } }\n    t.left.add(t.right.into_size())\n    println(\"{t.left.total}\")\n}\n",
            "a computed value lent inside an expression or after a `mut` or owned argument",
        ),
        (
            // A foreign function that is not one of the runtime's host
            // bindings might call an exported function of the program.
            "foreign_unknown",
            "extern \"C\" {\n    fn abs(x: i32) -> i32\n}\n\nfn main() {\n    const n = unsafe { abs(-3) }\n    println(\"{n}\")\n}\n",
            "a call of a function outside the graph",
        ),
        (
            // A `ref` binding of what a raw pointer reaches is not a frozen
            // place: the pointee is not the parameter's.
            "frozen_pointer_ref",
            "unsafe fn read_byte(p: *u8) -> u8 {\n    ref x = *p\n    x\n}\n\nfn main() {\n    var b: u8 = 7\n    const n = unsafe { read_byte(std.ptr.addr_of_mut(mut b)) }\n    println(\"{n}\")\n}\n",
            "a dereferenced place that is not a box",
        ),
        (
            // An index computed from a query of another list: the graph does
            // not see that read.
            "index_query_other",
            "fn other(xs: List[i64], ys: List[i64]) -> i64 {\n    ys[xs.len() - 1]\n}\n\nfn main() {\n    var xs = List[i64].new()\n    xs.push(1)\n    println(\"{other(xs, xs)}\")\n}\n",
            "a place indexed by a computed value",
        ),
        (
            // An index computed from a query of another field of the same
            // local: the place's use does not read that field.
            "index_query_field",
            "struct Two {\n    items: List[i64],\n    other: List[i64],\n}\n\nfn pick(t: Two) -> i64 {\n    t.items[t.other.len() - 1]\n}\n\nfn main() {\n    var t = Two { items: List[i64].new(), other: List[i64].new() }\n    t.items.push(1)\n    t.other.push(2)\n    println(\"{pick(t)}\")\n}\n",
            "a place indexed by a computed value",
        ),
        (
            // The source counts a generic enum instance with a static text
            // payload as a borrow (E0613 on returning `make(s)`).
            "generic_static_text",
            "enum Tagged[T] {\n    Named(ref(static) str, T),\n}\n\nfn make(s: String) -> Tagged[usize] {\n    .Named(\"size\", s.len())\n}\n\nfn escape() -> Tagged[usize] {\n    const s = \"abc\".to_string()\n    make(s)\n}\n\nfn main() {\n    const tag = escape()\n    if tag is .Named(_, n) {\n        println(\"{n}\")\n    }\n}\n",
            "which is scoped",
        ),
        (
            // The view's origins would be held only through the call, whose
            // result may keep it.
            "call_view_scoped",
            "struct Node {\n    tag: i64,\n}\n\nstruct Pool {\n    head: Node,\n}\n\nfn pick(p: Pool) -> ref Node {\n    p.head\n}\n\nfn first(n: Node) -> ref i64 {\n    n.tag\n}\n\nfn main() {\n    const p = Pool { head: Node { tag: 7 } }\n    println(\"{first(pick(p))}\")\n}\n",
            "a call's view lent to a call whose result borrows",
        ),
        (
            // A computed value lent inside a call that is not the first
            // thing the expression evaluates: computing it before the node
            // would run it before the earlier arguments the source
            // evaluates first.
            "computed_not_head",
            "struct Pool {\n    items: List[i64],\n    limit: i64,\n}\n\nfn lim(p: Pool) -> i64 {\n    p.limit\n}\n\nfn above(n: i64, cap: i64) -> bool {\n    n > cap\n}\n\nfn count(p: Pool, extra: i64) -> i64 {\n    p.items.len() as! i64 + extra\n}\n\nfn check(mut p: Pool) -> bool {\n    p.items.push(1)\n    if !above(3, count(p, lim(p))) {\n        return false\n    }\n    count(p, lim(p) + 1) == 4\n}\n\nfn main() {\n    var p = Pool { items: List[i64].new(), limit: 2 }\n    println(\"{check(mut p)}\")\n}\n",
            "a computed value lent inside an expression",
        ),
        (
            // Another part would be computed after the graph ends the view.
            "view_then_call",
            "fn first(mut v: List[String]) -> ref String {\n    v[0]\n}\nfn bump(mut v: List[String]) -> i64 {\n    v.clear()\n    1\n}\nfn main() {\n    var v = List[String].new()\n    v.push(\"abc\".to_string())\n    println(\"{first(mut v)} {bump(mut v)}\")\n}\n",
            "a formatted value computed after a `String` place",
        ),
        (
            "view_returned_call",
            "fn first(mut v: List[String]) -> ref String {\n    v[0]\n}\nfn twice(mut v: List[String]) -> ref String {\n    first(mut v)\n}\nfn main() {\n    var v = List[String].new()\n    v.push(\"abc\".to_string())\n    println(\"{twice(mut v)}\")\n}\n",
            "a view returned from this kind of expression",
        ),
        (
            "view_kept",
            "fn first(mut v: List[String]) -> ref String {\n    v[0]\n}\nfn main() {\n    var v = List[String].new()\n    v.push(\"abc\".to_string())\n    ref r = first(mut v)\n    println(\"{r}\")\n}\n",
            "a `ref` local whose borrow is not of shared parameters",
        ),
        (
            "defer_call",
            "fn g() {}\nfn main() {\n    defer { g() }\n}\n",
            "a deferred call of a function of the program",
        ),
        // The graph runs no destructors.
        (
            "drop",
            "struct D { n: i64 }\n\nimpl Drop for D {\n    fn drop(mut self) {}\n}\n\nfn main() {\n    const d = D { n: 1 }\n}\n",
            "which has a destructor",
        ),
        // A scoped struct is a borrow; the graph would let it escape as owned.
        (
            "scoped",
            "scoped struct Token { n: i64 }\n\nfn token(s: String) -> Token {\n    Token { n: 0 }\n}\n\nfn main() {}\n",
            "which is scoped",
        ),
        // The graph moves either way; the source requires the marker (E0507).
        (
            "unmarked",
            "struct Pair { a: i64, b: i64 }\n\nfn eat(take q: Pair) -> i64 { q.b }\n\nfn main() {\n    var p = Pair { a: 1, b: 2 }\n    const n = eat(p)\n}\n",
            "without `take`",
        ),
        // A scoped parameter's `str` field replaced by a view of a local
        // would escape to the caller.
        ("scoped_field_local", "scoped struct Lex {\n    src: str,\n    pos: usize,\n}\n\nfn swap_in(mut l: Lex) {\n    const local = \"short\".to_string()\n    l.src = local.as_str()\n}\n\nfn main() {\n    const text = \"hello\".to_string()\n    var l = Lex { src: text.as_str(), pos: 0 }\n    swap_in(mut l)\n    println(\"{l.src}\")\n}\n", "a write of a scoped parameter"),
        // Or by a view the graph cannot see.
        ("scoped_field_param", "scoped struct Lex {\n    src: str,\n    pos: usize,\n}\n\nfn restart(mut l: Lex, other: str) {\n    l.src = other\n    l.pos = 0\n}\n\nfn main() {\n    const text = \"hello\".to_string()\n    var l = Lex { src: text.as_str(), pos: 0 }\n    restart(mut l, \"x\")\n    println(\"{l.pos}\")\n}\n", "a write of a scoped parameter"),
        // Or lent `mut`.
        ("scoped_field_swap", "scoped struct Lex {\n    src: str,\n    pos: usize,\n}\n\nfn trade(mut l: Lex, mut other: str) {\n    std.mem.swap(mut l.src, mut other)\n}\n\nfn main() {}\n", "scoped parameter"),
        // A scoped field other than `str` gives the parameter no shape.
        ("scoped_list_field", "scoped struct Lex {\n    src: str,\n    seen: List[str],\n}\n\nfn first(l: Lex) -> usize {\n    l.seen.len()\n}\n\nfn main() {}\n", "`Lex`, which is scoped"),
        // Code after a return is checked by the source but never reached
        // by the graph: here a view of a parameter the function owns.
        ("dead_view_return", "fn bad(p: bool, take x: String) -> str {\n    return \"ok\"\n    return x.as_str()\n}\n\nfn main() {}\n", "code after a statement that leaves"),
        ("dead_code", "fn bad(take x: List[String]) -> i64 {\n    return 1\n    var v = x\n    v.clear()\n    2\n}\n\nfn main() {}\n", "code after a statement that leaves"),
        // A `let` no path reaches, after every path returned (formerly the
        // OgRefUnreachedBad oracle, whose local shared a number with another).
        ("unreached_let", "struct Item { kind: i64, name: String }\n\nstruct Store { head: Item, count: i64 }\n\nfn item(s: Store, k: usize) -> ref Item {\n    s.head\n}\n\nfn seed(mut s: Store) -> i64 {\n    const z: usize = 0\n    const a = item(s, z)\n    println(\"{a.kind}\")\n    if a.kind > 0 {\n        return a.kind\n    }\n    return 0\n    const n: i64 = 1\n    n\n}\n\nfn bad(flag: bool, p: i64, q: i64, r: i64) {\n    const escaped = if flag {\n        const owned = \"x\".to_string()\n        owned.as_str()\n    } else {\n        \"\"\n    }\n    println(\"{escaped}\")\n}\n\nfn main() {\n    var s = Store { head: Item { kind: 5, name: \"hd\".to_string() }, count: 0 }\n    println(\"{seed(mut s)}\")\n    bad(true, 1, 2, 3)\n}\n", "code after a statement that leaves"),
        // Arms after a wildcard arm never run; the source checks them.
        ("dead_arm", "fn bad(p: bool, take x: String) -> str {\n    match p {\n        _ => \"ok\",\n        true => x.as_str(),\n    }\n}\n\nfn main() {}\n", "an arm after a wildcard arm"),
        // An `if` whose branches all return, then more code.
        ("dead_after_if", "struct Item { name: String }\n\nimpl Item {\n    fn bad(self, p: bool, other: String) -> str {\n        if p {\n            return \"a\"\n        } else {\n            return \"b\"\n        }\n        other.as_str()\n    }\n}\n\nfn main() {}\n", "code after a statement that leaves"),
        // A condition that never completes skips its branches.
        ("dead_condition", "fn bad(p: bool, take x: String) -> str {\n    if panic(\"stop\") && p {\n        x.as_str()\n    } else {\n        \"ok\"\n    }\n}\n\nfn main() {}\n", "left operand never completes"),
        // A closure body is lowered where it is called.
        ("uncalled_closure", "fn bad(p: bool) -> str {\n    const unused = () => {\n        const s = String.new()\n        s.as_str()\n    }\n    \"ok\"\n}\n\nfn main() {}\n", "a closure that is never called"),
        // A `loop` without `break`, then more code.
        ("dead_after_loop", "fn spin(mut n: i64) -> i64 {\n    loop {\n        n += 1\n    }\n    n\n}\n\nfn main() {}\n", "code after a statement that leaves"),
        // A `break` whose value returns, then code checked by the source.
        ("dead_break", "struct Item { name: String }\n\nimpl Item {\n    fn bad(self, other: String) -> str {\n        const _: i64 = loop {\n            break { return \"ok\" }\n        }\n        other.as_str()\n    }\n}\n\nfn main() {}\n", "a `break` whose value never completes"),
        // A called closure that never completes, then code.
        ("dead_closure", "fn main() {\n    const stop = () -> bool => panic(\"stop\")\n    stop()\n    const escaped = {\n        const owned = \"x\".to_string()\n        owned.as_str()\n    }\n    println(\"{escaped}\")\n}\n", "a closure whose body never completes"),
        // A view result nothing can hold: callers would have no successor.
        ("view_unselectable", "fn stop(u: ()) -> str {\n    panic(\"stop\")\n}\n\nfn main() {\n    const u = ()\n    println(\"{stop(u)}\")\n    const escaped = {\n        const owned = \"x\".to_string()\n        owned.as_str()\n    }\n    println(\"{escaped}\")\n}\n", "a view result no part of a parameter"),
        // An empty `match` would fall into the next node.
        ("empty_match", "enum Void {}\n\nfn absurd(v: Void) {\n    match v {}\n}\n\nfn main() {}\n", "a `match` with no arms"),
        // A list of views has no slot to show it unset.
        ("view_list_unset", "fn main() {\n    var vs: List[str]\n    println(vs[0])\n}\n", "a list of views declared without a value"),
        // The graph's integers are mathematical; a u64 above i64 is not reinterpreted.
        ("wide", "fn big() -> u64 { 18446744073709551615u64 }\n\nfn main() {}\n", "above the largest `i64`"),
];

/// Each program is refused with status 3 and the reason named, never lowered.
#[test]
fn unported_forms_are_refused() {
    for &(name, text, reason) in REFUSALS {
        let file = Path::new(env!("CARGO_TARGET_TMPDIR")).join(format!("og_{name}.and"));
        std::fs::write(&file, text).unwrap();
        let out = og(&file);
        let err = String::from_utf8_lossy(&out.stderr);
        assert_eq!(out.status.code(), Some(3), "{name}: {err}");
        assert!(err.contains("not yet ported: ") && err.contains(reason), "{name}: {err}");
        assert!(out.stdout.is_empty(), "{name}");
    }
}

/// The graph takes a call's modes and result from the implementation, the
/// checker from the trait. Programs where they differ do not reach the
/// graph: each hid a conflict from it before E0716 (#219).
#[test]
fn mismatched_implementations_are_errors() {
    for (name, text) in [
        (
            "never_trait_mismatch",
            "trait Stop {\n    fn halt(self) -> Never\n}\n\nstruct Token { value: i64 }\n\nimpl Stop for Token {\n    fn halt(self) {}\n}\n\nfn main() {\n    const t = Token { value: 1 }\n    var s = \"ab\".to_string()\n    const n = s.as_str()\n    t.halt()\n    s.push_str(\"c\")\n    println(\"{n}\")\n}\n",
        ),
        (
            "never_wrapped_mismatch",
            "trait Stop {\n    fn halt(self) -> Never\n}\n\nstruct Token { value: i64 }\n\nimpl Stop for Token {\n    fn halt(self) {}\n}\n\nfn stop(t: Token) -> Never {\n    t.halt()\n}\n\nfn main() {\n    const t = Token { value: 1 }\n    var s = \"ab\".to_string()\n    const n = s.as_str()\n    stop(t)\n    s.push_str(\"c\")\n    println(\"{n}\")\n}\n",
        ),
        (
            "trait_receiver_mode",
            "struct Item { tag: i64, text: String }\n\ntrait Change {\n    fn bump(mut self)\n}\n\nimpl Change for Item {\n    fn bump(self) {}\n}\n\nfn main() {\n    var xs = List[Item].new()\n    xs.push(Item { tag: 1, text: \"ab\".to_string() })\n    const v = xs[0].text.as_str()\n    xs[0].bump()\n    println(v)\n}\n",
        ),
        (
            "call_view_receiver_mode",
            "struct Node {\n    tag: i64,\n}\n\nstruct Pool {\n    head: Node,\n}\n\ntrait Head {\n    fn head(self) -> ref Node\n}\n\nimpl Head for Pool {\n    fn head(mut self) -> ref Node {\n        self.head\n    }\n}\n\nfn tag_of(n: Node) -> i64 {\n    n.tag\n}\n\nfn main() {\n    var p = Pool { head: Node { tag: 7 } }\n    const t = tag_of(p.head())\n    println(\"{t}\")\n}\n",
        ),
    ] {
        let file = Path::new(env!("CARGO_TARGET_TMPDIR")).join(format!("og_{name}.and"));
        std::fs::write(&file, text).unwrap();
        let out = og(&file);
        let err = String::from_utf8_lossy(&out.stderr);
        assert_eq!(out.status.code(), Some(1), "{name}: {err}");
        assert!(err.contains("error[E0716]"), "{name}: {err}");
        assert!(out.stdout.is_empty(), "{name}");
    }
}

/// An index that reads a place another argument lends `mut` is a checker
/// error, so these programs do not reach the graph (#198).
#[test]
fn lent_index_variables_are_errors() {
    for (name, text) in [
        (
            "sibling_mut_index",
            "fn update(mut n: usize, mut value: i64) {\n    n = 0\n    value = 42\n}\n\nfn main() {\n    var xs = List[i64].new()\n    xs.push(1)\n    var n: usize = 0\n    update(mut n, mut xs[n])\n    println(\"{xs[0]}\")\n}\n",
        ),
        (
            "sibling_mut_index_intrinsic",
            "fn main() {\n    var xs = List[usize].new()\n    xs.push(1)\n    var n: usize = 0\n    std.mem.swap(mut n, mut xs[n])\n    println(\"{n}\")\n}\n",
        ),
        (
            "sibling_mut_field_index",
            "struct At { item: usize }\n\nfn update(mut n: usize, mut value: i64) {\n    n = 0\n    value = 42\n}\n\nfn set(mut at: At, mut xs: List[i64]) {\n    update(mut at.item, mut xs[at.item])\n}\n\nfn main() {\n    var xs = List[i64].new()\n    xs.push(1)\n    var at = At { item: 0 }\n    set(mut at, mut xs)\n    println(\"{xs[0]}\")\n}\n",
        ),
    ] {
        let file = Path::new(env!("CARGO_TARGET_TMPDIR")).join(format!("og_{name}.and"));
        std::fs::write(&file, text).unwrap();
        let out = og(&file);
        let err = String::from_utf8_lossy(&out.stderr);
        assert_eq!(out.status.code(), Some(1), "{name}: {err}");
        assert!(err.contains("error[E0601]"), "{name}: {err}");
        assert!(out.stdout.is_empty(), "{name}");
    }
}

/// `og-census` lowers each function it can on its own. Functions with a
/// scoped parameter whose scoped fields are `str` lower (og_scoped), and
/// one that changes a list of the parameter while iterating it is
/// rejected; `main`, which holds a scoped value, stays refused.
#[test]
fn census_scoped_parameters() {
    let file = Path::new(env!("CARGO_TARGET_TMPDIR")).join("og_census_scoped.and");
    std::fs::write(&file, "scoped struct Lex {\n    src: str,\n    pos: usize,\n    names: List[String],\n}\n\nfn more(l: Lex) -> bool {\n    l.pos < l.src.len()\n}\n\nfn advance(mut l: Lex) {\n    if more(l) {\n        l.pos += 1\n    }\n}\n\nfn word(l: Lex) -> str {\n    l.src[0..l.pos]\n}\n\nfn whole(mut l: Lex) -> str {\n    l.src\n}\n\nfn run(mut l: Lex) -> usize {\n    while more(l) {\n        advance(mut l)\n    }\n    const w = word(l).to_string()\n    l.names.push(take w)\n    l.pos\n}\n\nfn grow(mut l: Lex) -> usize {\n    for s in l.names {\n        l.names.push(s.clone())\n    }\n    l.pos\n}\n\nfn main() {\n    const text = \"hello\".to_string()\n    var l = Lex { src: text.as_str(), pos: 0, names: List[String].new() }\n    const n = grow(mut l)\n    println(\"{n}\")\n}\n").unwrap();
    let out = Command::new(compiler())
        .args(["og-census", "--error-format=short"])
        .arg(&file)
        .current_dir(fixtures::root())
        .output()
        .unwrap();
    let err = String::from_utf8_lossy(&out.stderr);
    for name in ["more", "advance", "whole", "grow"] {
        assert!(
            err.lines().any(|l| l.starts_with("CENSUS\tok\t") && l.ends_with(&format!("\t{name}"))),
            "{name}: {err}"
        );
    }
    assert!(
        err.lines().any(|l| l.starts_with("CENSUS\tno\t")
            && l.contains("`Lex`, which is scoped")
            && l.ends_with("\tmain")),
        "{err}"
    );
    // The one frame rejected is `grow`'s: its graph number maps to it.
    let fields = |l: &str| l.split('\t').map(str::to_string).collect::<Vec<_>>();
    let grow = err
        .lines()
        .filter(|l| l.starts_with("CENSUS\t"))
        .map(fields)
        .find(|f| f[1] == "ok" && f[4] == "grow")
        .unwrap()[2]
        .clone();
    let frame = err
        .lines()
        .filter(|l| l.starts_with("CENSUS\t"))
        .map(fields)
        .find(|f| f[1] == "idx" && f[3] == grow)
        .unwrap()[2]
        .clone();
    assert!(err.contains(&format!("CENSUS\treject\tfunction {frame}\t")), "{err}");
    assert_eq!(err.matches("CENSUS\treject").count(), 1, "{err}");
}
