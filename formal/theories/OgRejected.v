(* Where each generated negative oracle is rejected. OgMoved.v,
   OgBranchMoved.v, OgLoopMoved.v, OgEnumView.v, OgClosureLoopBad.v, OgClosureField.v and the OgPair*Bad.v files (the
   negative ownership pairs of formal/cases/ownership) assert that
   validate10 rejects the candidate's tables. Here, in the rejected frame,
   every row passes the validator's node check (its successors present)
   except at the program point of the offending operation, where some row
   fails it. So the rejection is located at that node, not at a table
   left incomplete elsewhere. *)
From Stdlib Require Import List Arith Bool.
From Core0 Require Import CallGraph GraphIndex GraphForward GraphClosure GraphCallback.
From Core0 Require OgMoved OgBranchMoved OgLoopMoved
  OgPairReassignBad OgPairAliasBad OgPairFieldsBad OgPairBranchGapBad
  OgPairJoinBad OgPairBackEdgeBad OgPairArgumentBad OgPairArgumentTakeBad
  OgEnumView OgPairCopyPayloadBad OgPairMatchArmBad OgPairPatternBad OgPairDeferOrderBad
  OgClosureLoopBad OgClosureField OgPairClosureGapBad OgPairCaptureBad OgPairCaptureViewBad OgPairArgumentClosureBad OgPairIndexBad OgPairSavedBad OgPairBreakValueBad
  OgViewListAlias OgViewListSort OgPairStoredBad OgPairReturnedBad OgMethodView OgBoxField OgStrName OgBranchValueBad OgReturnLive OgForEachMut OgLogicBad OgTempScrutineeBad OgTempScrutineeCapture OgComputedIndexBad OgCopyPartsBad OgCopyUnits OgCopySelf OgIsChainBad
  OgBuiltTakeBad OgBuiltTakeMethodBad OgBuiltTakeMoved
  OgFormatValueBad OgFormatCallBad OgBindingStoreBad OgBindingLendBad
  OgBindingLoopBad OgCopyTakeBad OgCopyUnitBad OgBindingValueBad OgDestructureBad
  OgQuestionBad OgMatchViewBad OgQuestionTwiceBad OgFrozenPushBad OgHoldParamsBad
  OgHeldViaBad OgContinueBad OgOrPatternBad OgTextCompareBad
  OgFormatTempBad OgFormatHoldBad OgLiteralTempBad OgNeverBad
  OgRefWatchBad OgRefWideBad OgApartViewBad OgBuiltinTempBad
  OgAssignBuiltBad OgBranchPartBad OgBranchLiveBad OgOrCopyBad OgGuardBad
  OgGuardLiveBad OgGuardIndexBad OgGuardMoveBad OgTempIsBad OgNestedPatBad
  OgForMutParamBad OgForMutFieldBad OgFieldIndexBad OgGuardSelfBad
  OgWhileLogicBad OgTakeLiteralBad OgMatchTextBad OgTextBuiltinBad
  OgAltBindBad OgViewReadBad OgViewReturnBad OgInstanceBad OgHoistBad
  OgElementReadBad OgStoreHeldBad OgElementWriteBad OgDeferWriteBad
  OgElementLendBad OgElementMatchBad OgElementStoreBad OgCopyLendBad
  OgCopyArrayBad OgCopyViewBad OgElementArgBad OgElementBindBad
  OgElementBuiltinBad OgUnusedBindingBad OgUnusedDerivedBad OgBoxContentsBad
  OgHoistBranchBad OgHoistLogicBad OgBuiltLendBad OgSettledTestBad
  OgReceiverReadBad OgForeignBad OgOwnIndexBad
  OgTextIterBad OgStaticTextBad OgSliceBoundsBad OgCallViewBad
  OgCallViewHoldBad OgRefLaterBad OgRefEarlyBad
  OgIfBranchBad OgIfKeepBad
  OgReceiverLaterBad OgHeadLendBad OgRefParamBad
  OgOwnedFirstBad OgOwnedSecondBad OgPrintHoldBad OgForTempBad
  OgViewBranchBad.
Import ListNotations.

Definition at_pc pc (r : row8) := Nat.eqb (fst (fst (fst r))) pc.
Definition only_at g own ph (evidence : list (list row8)) fn pc :=
  match nth_error (CallGraph.functions g) fn, nth_error evidence fn with
  | Some (d,_), Some rows =>
      let ok := node9_ok (inst g own ph) d rows (give3_fn d) in
      forallb (fun r => at_pc pc r || ok r) rows && existsb (fun r => at_pc pc r && negb (ok r)) rows
  | _, _ => false
  end.

(* Rejected at exactly the two PCs `pc1` and `pc2`. *)
Definition only_at2 g own ph (evidence : list (list row8)) fn pc1 pc2 :=
  match nth_error (CallGraph.functions g) fn, nth_error evidence fn with
  | Some (d,_), Some rows =>
      let ok := node9_ok (inst g own ph) d rows (give3_fn d) in
      forallb (fun r => at_pc pc1 r || at_pc pc2 r || ok r) rows &&
      existsb (fun r => at_pc pc1 r && negb (ok r)) rows &&
      existsb (fun r => at_pc pc2 r && negb (ok r)) rows
  | _, _ => false
  end.

(* `eat(take p)` a second time, at PC 9 of main. *)
Example moved : only_at OgMoved.g OgMoved.own OgMoved.ph OgMoved.evidence 1 9 = true.
Proof. vm_compute. reflexivity. Qed.
(* `eat(take p)` after the branch that may have moved p, at PC 12. *)
Example branch_moved :
  only_at OgBranchMoved.g OgBranchMoved.own OgBranchMoved.ph OgBranchMoved.evidence 1 12 = true.
Proof. vm_compute. reflexivity. Qed.
(* `eat(take p)` in the loop body, at PC 11, once p is moved. *)
Example loop_moved :
  only_at OgLoopMoved.g OgLoopMoved.own OgLoopMoved.ph OgLoopMoved.evidence 1 11 = true.
Proof. vm_compute. reflexivity. Qed.

(* Each pair's marked conflict: the `s.clear()` (or `p.a.clear()`) call
   while a view of the cleared place may still be read. *)
Example pair_reassign :
  only_at OgPairReassignBad.g OgPairReassignBad.own OgPairReassignBad.ph OgPairReassignBad.evidence 0 8 = true.
Proof. vm_compute. reflexivity. Qed.
Example pair_alias :
  only_at OgPairAliasBad.g OgPairAliasBad.own OgPairAliasBad.ph OgPairAliasBad.evidence 0 10 = true.
Proof. vm_compute. reflexivity. Qed.
Example pair_fields :
  only_at OgPairFieldsBad.g OgPairFieldsBad.own OgPairFieldsBad.ph OgPairFieldsBad.evidence 0 8 = true.
Proof. vm_compute. reflexivity. Qed.
Example pair_branch_gap :
  only_at OgPairBranchGapBad.g OgPairBranchGapBad.own OgPairBranchGapBad.ph OgPairBranchGapBad.evidence 0 7 = true.
Proof. vm_compute. reflexivity. Qed.
Example pair_join :
  only_at OgPairJoinBad.g OgPairJoinBad.own OgPairJoinBad.ph OgPairJoinBad.evidence 0 15 = true.
Proof. vm_compute. reflexivity. Qed.
Example pair_back_edge :
  only_at OgPairBackEdgeBad.g OgPairBackEdgeBad.own OgPairBackEdgeBad.ph OgPairBackEdgeBad.evidence 0 15 = true.
Proof. vm_compute. reflexivity. Qed.
(* The argument computed while the earlier argument `a` is held: `rename(mut a)`
   and `eat(take a)`. *)
Example pair_argument :
  only_at OgPairArgumentBad.g OgPairArgumentBad.own OgPairArgumentBad.ph OgPairArgumentBad.evidence 2 16 = true.
Proof. vm_compute. reflexivity. Qed.
Example pair_argument_take :
  only_at OgPairArgumentTakeBad.g OgPairArgumentTakeBad.own OgPairArgumentTakeBad.ph OgPairArgumentTakeBad.evidence 2 17 = true.
Proof. vm_compute. reflexivity. Qed.
(* Assigning the matched place while a payload binding views it. *)
Example enum_view :
  only_at OgEnumView.g OgEnumView.own OgEnumView.ph OgEnumView.evidence 0 8 = true.
Proof. vm_compute. reflexivity. Qed.
Example pair_copy_payload :
  only_at OgPairCopyPayloadBad.g OgPairCopyPayloadBad.own OgPairCopyPayloadBad.ph OgPairCopyPayloadBad.evidence 0 8 = true.
Proof. vm_compute. reflexivity. Qed.
Example pair_match_arm :
  only_at OgPairMatchArmBad.g OgPairMatchArmBad.own OgPairMatchArmBad.ph OgPairMatchArmBad.evidence 0 10 = true.
Proof. vm_compute. reflexivity. Qed.
Example pair_pattern :
  only_at OgPairPatternBad.g OgPairPatternBad.own OgPairPatternBad.ph OgPairPatternBad.evidence 0 10 = true.
Proof. vm_compute. reflexivity. Qed.
(* A deferred write that runs before a deferred read of a view of the
   same String: the conflict shows where the region ends and the defers
   run, at the function's return. *)
Example pair_defer_order :
  only_at OgPairDeferOrderBad.g OgPairDeferOrderBad.own OgPairDeferOrderBad.ph OgPairDeferOrderBad.evidence 0 9 = true.
Proof. vm_compute. reflexivity. Qed.
(* Changing a place a live closure reads, on the loop's next iteration. *)
Example closure_loop :
  only_at OgClosureLoopBad.g OgClosureLoopBad.own OgClosureLoopBad.ph OgClosureLoopBad.evidence 0 11 = true.
Proof. vm_compute. reflexivity. Qed.
Example pair_closure_gap :
  only_at OgPairClosureGapBad.g OgPairClosureGapBad.own OgPairClosureGapBad.ph OgPairClosureGapBad.evidence 0 7 = true.
Proof. vm_compute. reflexivity. Qed.
Example pair_capture :
  only_at OgPairCaptureBad.g OgPairCaptureBad.own OgPairCaptureBad.ph OgPairCaptureBad.evidence 0 5 = true.
Proof. vm_compute. reflexivity. Qed.
Example pair_capture_view :
  only_at OgPairCaptureViewBad.g OgPairCaptureViewBad.own OgPairCaptureViewBad.ph OgPairCaptureViewBad.evidence 0 7 = true.
Proof. vm_compute. reflexivity. Qed.
Example pair_argument_closure :
  only_at OgPairArgumentClosureBad.g OgPairArgumentClosureBad.own OgPairArgumentClosureBad.ph OgPairArgumentClosureBad.evidence 0 5 = true.
Proof. vm_compute. reflexivity. Qed.
(* Lending a field of a place a closure holds mutably, to its call. *)
Example closure_field :
  only_at OgClosureField.g OgClosureField.own OgClosureField.ph OgClosureField.evidence 0 6 = true.
Proof. vm_compute. reflexivity. Qed.
Example pair_index :
  only_at OgPairIndexBad.g OgPairIndexBad.own OgPairIndexBad.ph OgPairIndexBad.evidence 0 10 = true.
Proof. vm_compute. reflexivity. Qed.
Example pair_saved :
  only_at OgPairSavedBad.g OgPairSavedBad.own OgPairSavedBad.ph OgPairSavedBad.evidence 0 10 = true.
Proof. vm_compute. reflexivity. Qed.
Example pair_break_value :
  only_at OgPairBreakValueBad.g OgPairBreakValueBad.own OgPairBreakValueBad.ph OgPairBreakValueBad.evidence 0 11 = true.
Proof. vm_compute. reflexivity. Qed.
Example view_list_alias :
  only_at OgViewListAlias.g OgViewListAlias.own OgViewListAlias.ph OgViewListAlias.evidence 0 9 = true.
Proof. vm_compute. reflexivity. Qed.
Example pair_stored :
  only_at OgPairStoredBad.g OgPairStoredBad.own OgPairStoredBad.ph OgPairStoredBad.evidence 0 8 = true.
Proof. vm_compute. reflexivity. Qed.
Example view_list_sort :
  only_at OgViewListSort.g OgViewListSort.own OgViewListSort.ph OgViewListSort.evidence 0 11 = true.
Proof. vm_compute. reflexivity. Qed.
Example pair_returned :
  only_at OgPairReturnedBad.g OgPairReturnedBad.own OgPairReturnedBad.ph OgPairReturnedBad.evidence 0 3 = true.
Proof. vm_compute. reflexivity. Qed.
Example method_view :
  only_at OgMethodView.g OgMethodView.own OgMethodView.ph OgMethodView.evidence 1 12 = true.
Proof. vm_compute. reflexivity. Qed.
Example box_field :
  only_at OgBoxField.g OgBoxField.own OgBoxField.ph OgBoxField.evidence 1 10 = true.
Proof. vm_compute. reflexivity. Qed.
Example str_name :
  only_at OgStrName.g OgStrName.own OgStrName.ph OgStrName.evidence 1 11 = true.
Proof. vm_compute. reflexivity. Qed.
Example branch_value :
  only_at OgBranchValueBad.g OgBranchValueBad.own OgBranchValueBad.ph OgBranchValueBad.evidence 1 14 = true.
Proof. vm_compute. reflexivity. Qed.
Example return_live :
  only_at OgReturnLive.g OgReturnLive.own OgReturnLive.ph OgReturnLive.evidence 2 16 = true.
Proof. vm_compute. reflexivity. Qed.
(* `wipe(mut ds)` inside loops over `ds`. *)
Example for_each_mut :
  only_at OgForEachMut.g OgForEachMut.own OgForEachMut.ph OgForEachMut.evidence 1 27 = true.
Proof. vm_compute. reflexivity. Qed.
(* `wipe(mut s)` in an `&&` while the `if` block still prints `w`. *)
Example logic :
  only_at OgLogicBad.g OgLogicBad.own OgLogicBad.ph OgLogicBad.evidence 2 19 = true.
Proof. vm_compute. reflexivity. Qed.
(* The scrutinee `wipe(mut s)` while an arm still uses `w`. *)
Example temp_scrutinee :
  only_at OgTempScrutineeBad.g OgTempScrutineeBad.own OgTempScrutineeBad.ph OgTempScrutineeBad.evidence 2 17 = true.
Proof. vm_compute. reflexivity. Qed.
(* `s.clear()` in the arm while the closure `f`, called again after, shares `s`. *)
Example temp_scrutinee_capture :
  only_at OgTempScrutineeCapture.g OgTempScrutineeCapture.own OgTempScrutineeCapture.ph OgTempScrutineeCapture.evidence 0 14 = true.
Proof. vm_compute. reflexivity. Qed.
(* `names.clear()` while `w` views an element at a computed index. *)
Example computed_index :
  only_at OgComputedIndexBad.g OgComputedIndexBad.own OgComputedIndexBad.ph OgComputedIndexBad.evidence 0 10 = true.
Proof. vm_compute. reflexivity. Qed.
(* Copying `r` while the closure `bump` holds it exclusively. *)
Example copy_parts :
  only_at OgCopyPartsBad.g OgCopyPartsBad.own OgCopyPartsBad.ph OgCopyPartsBad.evidence 0 6 = true.
Proof. vm_compute. reflexivity. Qed.
(* Copying `r`, which has no integer part, while `reset` holds it exclusively. *)
Example copy_units :
  only_at OgCopyUnits.g OgCopyUnits.own OgCopyUnits.ph OgCopyUnits.evidence 0 6 = true.
Proof. vm_compute. reflexivity. Qed.
(* `r = r` before `r` is assigned. *)
Example copy_self :
  only_at OgCopySelf.g OgCopySelf.own OgCopySelf.ph OgCopySelf.evidence 0 3 = true.
Proof. vm_compute. reflexivity. Qed.
(* `wipe(mut it)` in a conjunct after `s` binds a part of `it`, printed in the block. *)
Example is_chain :
  only_at OgIsChainBad.g OgIsChainBad.own OgIsChainBad.ph OgIsChainBad.evidence 1 11 = true.
Proof. vm_compute. reflexivity. Qed.
(* Building a `take` argument calls `wipe(mut s)` while `w` views `s`. *)
Example built_take :
  only_at OgBuiltTakeBad.g OgBuiltTakeBad.own OgBuiltTakeBad.ph OgBuiltTakeBad.evidence 2 16 = true.
Proof. vm_compute. reflexivity. Qed.
(* The value after the `mut` receiver calls `wipe(mut name)` while `w` views `name`. *)
Example built_take_method :
  only_at OgBuiltTakeMethodBad.g OgBuiltTakeMethodBad.own OgBuiltTakeMethodBad.ph OgBuiltTakeMethodBad.evidence 1 16 = true.
Proof. vm_compute. reflexivity. Qed.
(* The built value moves `name` while `w` views it. *)
Example built_take_moved :
  only_at OgBuiltTakeMoved.g OgBuiltTakeMoved.own OgBuiltTakeMoved.ph OgBuiltTakeMoved.evidence 0 11 = true.
Proof. vm_compute. reflexivity. Qed.
(* `name` is replaced while `w`, which a later format string reads, views it. *)
Example format_value :
  only_at OgFormatValueBad.g OgFormatValueBad.own OgFormatValueBad.ph OgFormatValueBad.evidence 0 7 = true.
Proof. vm_compute. reflexivity. Qed.
(* A format string calls `bump(mut name)` while `w` views `name`. *)
Example format_call :
  only_at OgFormatCallBad.g OgFormatCallBad.own OgFormatCallBad.ph OgFormatCallBad.evidence 1 12 = true.
Proof. vm_compute. reflexivity. Qed.
(* `it.kind` is replaced while `s`, bound to its payload, is still used. *)
Example binding_store :
  only_at OgBindingStoreBad.g OgBindingStoreBad.own OgBindingStoreBad.ph OgBindingStoreBad.evidence 1 12 = true.
Proof. vm_compute. reflexivity. Qed.
(* `x` is lent `mut` while `s`, bound to its payload, is still used. *)
Example binding_lend :
  only_at OgBindingLendBad.g OgBindingLendBad.own OgBindingLendBad.ph OgBindingLendBad.evidence 2 17 = true.
Proof. vm_compute. reflexivity. Qed.
(* `x` is replaced while `r`, a `ref` of the binding of its payload, is still to be iterated. *)
Example binding_loop :
  only_at OgBindingLoopBad.g OgBindingLoopBad.own OgBindingLoopBad.ph OgBindingLoopBad.evidence 0 12 = true.
Proof. vm_compute. reflexivity. Qed.
(* `s` is copied into a `take` argument while the closure `grow` holds it `mut`. *)
Example copy_take :
  only_at OgCopyTakeBad.g OgCopyTakeBad.own OgCopyTakeBad.ph OgCopyTakeBad.evidence 1 12 = true.
Proof. vm_compute. reflexivity. Qed.
(* `m`, of an empty copy struct, is copied while the closure `change` holds it `mut`. *)
Example copy_unit :
  only_at OgCopyUnitBad.g OgCopyUnitBad.own OgCopyUnitBad.ph OgCopyUnitBad.evidence 1 10 = true.
Proof. vm_compute. reflexivity. Qed.
(* `it` is lent `mut` in a later conjunct while `s`, bound by the first, is still to be read. *)
Example binding_value :
  only_at OgBindingValueBad.g OgBindingValueBad.own OgBindingValueBad.ph OgBindingValueBad.evidence 1 12 = true.
Proof. vm_compute. reflexivity. Qed.
(* `pair` is moved into a destructuring statement while `v` still views its first part. *)
Example destructure :
  only_at OgDestructureBad.g OgDestructureBad.own OgDestructureBad.ph OgDestructureBad.evidence 0 9 = true.
Proof. vm_compute. reflexivity. Qed.
(* `r?` moves `r` while the closure `reset` holds it `mut`. *)
Example question :
  only_at OgQuestionBad.g OgQuestionBad.own OgQuestionBad.ph OgQuestionBad.evidence 0 7 = true.
Proof. vm_compute. reflexivity. Qed.
(* A view of a payload moved out of a temporary is kept after the arm that owns it ends. *)
Example match_view :
  only_at OgMatchViewBad.g OgMatchViewBad.own OgMatchViewBad.ph OgMatchViewBad.evidence 0 14 = true.
Proof. vm_compute. reflexivity. Qed.
(* A second `r?` moves `r`, which the first consumed. *)
Example question_twice :
  only_at OgQuestionTwiceBad.g OgQuestionTwiceBad.own OgQuestionTwiceBad.ph OgQuestionTwiceBad.evidence 1 50 = true.
Proof. vm_compute. reflexivity. Qed.
(* Elements of `out` are pushed to `out` while the loop's name watches it. *)
Example frozen_push :
  only_at OgFrozenPushBad.g OgFrozenPushBad.own OgFrozenPushBad.ph OgFrozenPushBad.evidence 0 15 = true.
Proof. vm_compute. reflexivity. Qed.
(* `c` is lent `mut` to `bump` while its shared lend to `pair` is held. *)
Example hold_params :
  only_at OgHoldParamsBad.g OgHoldParamsBad.own OgHoldParamsBad.ph OgHoldParamsBad.evidence 2 13 = true.
Proof. vm_compute. reflexivity. Qed.
(* `rename(mut a)` under the held lend of `a`, renumbered past the child loan. *)
Example held_via :
  only_at OgHeldViaBad.g OgHeldViaBad.own OgHeldViaBad.ph OgHeldViaBad.evidence 2 13 = true.
Proof. vm_compute. reflexivity. Qed.
(* A view kept across a `continue` meets the next iteration's write. *)
Example continue_view :
  only_at OgContinueBad.g OgContinueBad.own OgContinueBad.ph OgContinueBad.evidence 0 15 = true.
Proof. vm_compute. reflexivity. Qed.
(* An arm of alternatives lends `s` `mut` while `inner` views its payload. *)
Example or_pattern :
  only_at OgOrPatternBad.g OgOrPatternBad.own OgOrPatternBad.ph OgOrPatternBad.evidence 1 23 = true.
Proof. vm_compute. reflexivity. Qed.
(* `s` is lent `mut` while the name `n`, compared later, views it. *)
Example text_compare :
  only_at OgTextCompareBad.g OgTextCompareBad.own OgTextCompareBad.ph OgTextCompareBad.evidence 0 7 = true.
Proof. vm_compute. reflexivity. Qed.
(* A format part lends `s` `mut` while the name `n` views it. *)
Example format_temp :
  only_at OgFormatTempBad.g OgFormatTempBad.own OgFormatTempBad.ph OgFormatTempBad.evidence 2 19 = true.
Proof. vm_compute. reflexivity. Qed.
(* A format part lends `s` `mut` while an earlier argument's lend is held. *)
Example format_hold :
  only_at OgFormatHoldBad.g OgFormatHoldBad.own OgFormatHoldBad.ph OgFormatHoldBad.evidence 2 18 = true.
Proof. vm_compute. reflexivity. Qed.
(* `out` is lent `mut`, with a literal temporary, while `first` views it. *)
Example literal_temp :
  only_at OgLiteralTempBad.g OgLiteralTempBad.own OgLiteralTempBad.ph OgLiteralTempBad.evidence 1 14 = true.
Proof. vm_compute. reflexivity. Qed.
(* The path past a never-returning call lends `s` `mut` while `n` views it. *)
Example never_call :
  only_at OgNeverBad.g OgNeverBad.own OgNeverBad.ph OgNeverBad.evidence 1 17 = true.
Proof. vm_compute. reflexivity. Qed.
(* `s.head` is written while `it`, a `ref` local viewing it, is still read. *)
Example ref_watch :
  only_at OgRefWatchBad.g OgRefWatchBad.own OgRefWatchBad.ph OgRefWatchBad.evidence 1 14 = true.
Proof. vm_compute. reflexivity. Qed.
(* `it` borrows the whole argument `bag`; `bag.n` is written while it is read later. *)
Example ref_wide :
  only_at OgRefWideBad.g OgRefWideBad.own OgRefWideBad.ph OgRefWideBad.evidence 1 11 = true.
Proof. vm_compute. reflexivity. Qed.
(* `q` is written while the binding `c`, read by a later argument, views it. *)
Example apart_view :
  only_at OgApartViewBad.g OgApartViewBad.own OgApartViewBad.ph OgApartViewBad.evidence 2 23 = true.
Proof. vm_compute. reflexivity. Qed.
(* `drain(mut v)`, computed for a built-in's argument, runs while `v[k]` is held. *)
Example builtin_temp :
  only_at OgBuiltinTempBad.g OgBuiltinTempBad.own OgBuiltinTempBad.ph OgBuiltinTempBad.evidence 1 25 = true.
Proof. vm_compute. reflexivity. Qed.
(* A built value is moved into `e` while the binding `c` views its old value. *)
Example assign_built :
  only_at OgAssignBuiltBad.g OgAssignBuiltBad.own OgAssignBuiltBad.ph OgAssignBuiltBad.evidence 0 17 = true.
Proof. vm_compute. reflexivity. Qed.
(* In a `match` computing a field, `q` is replaced while `c` views it. *)
Example branch_part :
  only_at OgBranchPartBad.g OgBranchPartBad.own OgBranchPartBad.ph OgBranchPartBad.evidence 1 21 = true.
Proof. vm_compute. reflexivity. Qed.
(* A block part replaces `q` while a later part still reads the binding `c`. *)
Example branch_live :
  only_at OgBranchLiveBad.g OgBranchLiveBad.own OgBranchLiveBad.ph OgBranchLiveBad.evidence 1 24 = true.
Proof. vm_compute. reflexivity. Qed.
(* A `match` with alternatives reads `a` while the closure `set` holds it. *)
Example or_copy :
  only_at OgOrCopyBad.g OgOrCopyBad.own OgOrCopyBad.ph OgOrCopyBad.evidence 0 6 = true.
Proof. vm_compute. reflexivity. Qed.
(* A guard lends `t` `mut` while the arm's binding `w` views it. *)
Example guard :
  only_at OgGuardBad.g OgGuardBad.own OgGuardBad.ph OgGuardBad.evidence 1 22 = true.
Proof. vm_compute. reflexivity. Qed.
(* A scrutinee block replaces `q` while a later guard reads the binding `c`. *)
Example guard_live :
  only_at OgGuardLiveBad.g OgGuardLiveBad.own OgGuardLiveBad.ph OgGuardLiveBad.evidence 1 26 = true.
Proof. vm_compute. reflexivity. Qed.
(* A guard replaces the list its match still tests an element of. *)
Example guard_index :
  only_at OgGuardIndexBad.g OgGuardIndexBad.own OgGuardIndexBad.ph OgGuardIndexBad.evidence 1 13 = true.
Proof. vm_compute. reflexivity. Qed.
(* A guard moves the value its match still tests. *)
Example guard_move :
  only_at OgGuardMoveBad.g OgGuardMoveBad.own OgGuardMoveBad.ph OgGuardMoveBad.evidence 1 13 = true.
Proof. vm_compute. reflexivity. Qed.
(* A tested call lends `xs` `mut` while `v` views its element. *)
Example temp_is :
  only_at OgTempIsBad.g OgTempIsBad.own OgTempIsBad.ph OgTempIsBad.evidence 1 13 = true.
Proof. vm_compute. reflexivity. Qed.
(* `n` is replaced while a nested binding views its `String`. *)
Example nested_pat :
  only_at OgNestedPatBad.g OgNestedPatBad.own OgNestedPatBad.ph OgNestedPatBad.evidence 0 19 = true.
Proof. vm_compute. reflexivity. Qed.
(* The body pushes to the `mut` parameter whose elements the loop visits. *)
Example for_mut_param :
  only_at OgForMutParamBad.g OgForMutParamBad.own OgForMutParamBad.ph OgForMutParamBad.evidence 0 17 = true.
Proof. vm_compute. reflexivity. Qed.
(* The body replaces the `mut` parameter containing the iterated list. *)
Example for_mut_field :
  only_at OgForMutFieldBad.g OgForMutFieldBad.own OgForMutFieldBad.ph OgForMutFieldBad.evidence 0 15 = true.
Proof. vm_compute. reflexivity. Qed.
(* `xs` is cleared while a view of an element found by a field index is live. *)
Example field_index :
  only_at OgFieldIndexBad.g OgFieldIndexBad.own OgFieldIndexBad.ph OgFieldIndexBad.evidence 0 12 = true.
Proof. vm_compute. reflexivity. Qed.
(* A failed guard moved `key` to a `take self` receiver; the next arm reads it. *)
Example guard_self :
  only_at OgGuardSelfBad.g OgGuardSelfBad.own OgGuardSelfBad.ph OgGuardSelfBad.evidence 0 16 = true.
Proof. vm_compute. reflexivity. Qed.
(* The body pushes to `xs` while the `while` condition's view `v` of it is live. *)
Example while_logic :
  only_at OgWhileLogicBad.g OgWhileLogicBad.own OgWhileLogicBad.ph OgWhileLogicBad.evidence 0 22 = true.
Proof. vm_compute. reflexivity. Qed.
(* A computed `take` argument reads `s` after it was moved. *)
Example take_literal :
  only_at OgTakeLiteralBad.g OgTakeLiteralBad.own OgTakeLiteralBad.ph OgTakeLiteralBad.evidence 2 13 = true.
Proof. vm_compute. reflexivity. Qed.
(* The list `w` views is cleared before the match reads `w`. *)
Example match_text :
  only_at OgMatchTextBad.g OgMatchTextBad.own OgMatchTextBad.ph OgMatchTextBad.evidence 0 8 = true.
Proof. vm_compute. reflexivity. Qed.
(* `own` is cleared while `w`, which a built-in reads later, views it. *)
Example text_builtin :
  only_at OgTextBuiltinBad.g OgTextBuiltinBad.own OgTextBuiltinBad.ph OgTextBuiltinBad.evidence 0 7 = true.
Proof. vm_compute. reflexivity. Qed.
(* The arm replaces `a` while `p` views it: once in each alternative's
   lowering of the arm. *)
Example alt_bind :
  only_at2 OgAltBindBad.g OgAltBindBad.own OgAltBindBad.ph OgAltBindBad.evidence 0 15 26 = true.
Proof. vm_compute. reflexivity. Qed.
(* A field is read through `nodes.get(a)` after `nodes` was moved. *)
Example view_read :
  only_at OgViewReadBad.g OgViewReadBad.own OgViewReadBad.ph OgViewReadBad.evidence 1 16 = true.
Proof. vm_compute. reflexivity. Qed.
(* The returned field read moves `xs` and then reads its element `x`. *)
Example view_return :
  only_at OgViewReturnBad.g OgViewReturnBad.own OgViewReturnBad.ph OgViewReturnBad.evidence 2 18 = true.
Proof. vm_compute. reflexivity. Qed.
(* An instance of a generic function moves `p` a second time. *)
Example instance :
  only_at OgInstanceBad.g OgInstanceBad.own OgInstanceBad.ph OgInstanceBad.evidence 1 13 = true.
Proof. vm_compute. reflexivity. Qed.
(* The value lent third grows `src` while the first argument lends it. *)
Example hoist :
  only_at OgHoistBad.g OgHoistBad.own OgHoistBad.ph OgHoistBad.evidence 2 21 = true.
Proof. vm_compute. reflexivity. Qed.
(* An element of `v` is copied after `v` has moved. *)
Example element_copy :
  only_at OgElementReadBad.g OgElementReadBad.own OgElementReadBad.ph OgElementReadBad.evidence 0 8 = true.
Proof. vm_compute. reflexivity. Qed.
(* An element of `fs` is tested after `fs` has moved. *)
Example element_test :
  only_at OgElementReadBad.g OgElementReadBad.own OgElementReadBad.ph OgElementReadBad.evidence 1 23 = true.
Proof. vm_compute. reflexivity. Qed.
(* The result is stored back to `s` while `v` views it. *)
Example store_held :
  only_at OgStoreHeldBad.g OgStoreHeldBad.own OgStoreHeldBad.ph OgStoreHeldBad.evidence 2 31 = true.
Proof. vm_compute. reflexivity. Qed.
(* `v[0].a` is written after a failed guard moved `v`. *)
Example element_write :
  only_at OgElementWriteBad.g OgElementWriteBad.own OgElementWriteBad.ph OgElementWriteBad.evidence 1 20 = true.
Proof. vm_compute. reflexivity. Qed.
(* A deferred `v[0].b = 4` runs, at the unwind, after a failed guard
   moved `v`. *)
Example defer_write :
  only_at OgDeferWriteBad.g OgDeferWriteBad.own OgDeferWriteBad.ph OgDeferWriteBad.evidence 1 22 = true.
Proof. vm_compute. reflexivity. Qed.
(* The list `ks` is held for the lend of its element after it has moved. *)
Example element_lend :
  only_at OgElementLendBad.g OgElementLendBad.own OgElementLendBad.ph OgElementLendBad.evidence 1 18 = true.
Proof. vm_compute. reflexivity. Qed.
(* An element of `ss` is copied for a pattern after `ss` has moved. *)
Example element_match :
  only_at OgElementMatchBad.g OgElementMatchBad.own OgElementMatchBad.ph OgElementMatchBad.evidence 0 8 = true.
Proof. vm_compute. reflexivity. Qed.
(* An element of `xs` is replaced while `n` views its text. *)
Example element_store :
  only_at OgElementStoreBad.g OgElementStoreBad.own OgElementStoreBad.ph OgElementStoreBad.evidence 0 18 = true.
Proof. vm_compute. reflexivity. Qed.
(* A copy of `other.file` is read, for a call with a `mut` receiver,
   after `other` has moved. *)
Example copy_lend :
  only_at OgCopyLendBad.g OgCopyLendBad.own OgCopyLendBad.ph OgCopyLendBad.evidence 1 10 = true.
Proof. vm_compute. reflexivity. Qed.
(* A later argument changes an array an earlier one lends in place. *)
Example copy_array :
  only_at OgCopyArrayBad.g OgCopyArrayBad.own OgCopyArrayBad.ph OgCopyArrayBad.evidence 2 15 = true.
Proof. vm_compute. reflexivity. Qed.
(* A later argument moves the list whose element an earlier one lends in
   place to a call whose result borrows from it. *)
Example copy_view :
  only_at OgCopyViewBad.g OgCopyViewBad.own OgCopyViewBad.ph OgCopyViewBad.evidence 1 9 = true.
Proof. vm_compute. reflexivity. Qed.
(* An element is lent `mut` while `v` views its text. *)
Example element_arg :
  only_at OgElementArgBad.g OgElementArgBad.own OgElementArgBad.ph OgElementArgBad.evidence 1 17 = true.
Proof. vm_compute. reflexivity. Qed.
(* An `is` on an element of `ss` after `ss` has moved. *)
Example element_bind :
  only_at OgElementBindBad.g OgElementBindBad.own OgElementBindBad.ph OgElementBindBad.evidence 0 8 = true.
Proof. vm_compute. reflexivity. Qed.
(* An element of `xs` is replaced while `for` iterates over `xs`. *)
Example element_builtin :
  only_at OgElementBuiltinBad.g OgElementBuiltinBad.own OgElementBuiltinBad.ph OgElementBuiltinBad.evidence 0 18 = true.
Proof. vm_compute. reflexivity. Qed.
(* The scrutinee is assigned while `p`, read after, still views it. *)
Example unused_binding :
  only_at OgUnusedBindingBad.g OgUnusedBindingBad.own OgUnusedBindingBad.ph OgUnusedBindingBad.evidence 1 19 = true.
Proof. vm_compute. reflexivity. Qed.
(* `p` has ended, but `q`, bound from a part of it, still views `a`. *)
Example unused_derived :
  only_at OgUnusedDerivedBad.g OgUnusedDerivedBad.own OgUnusedDerivedBad.ph OgUnusedDerivedBad.evidence 0 25 = true.
Proof. vm_compute. reflexivity. Qed.
(* A `for` over boxes clears the list while lending a box's contents. *)
Example box_contents :
  only_at OgBoxContentsBad.g OgBoxContentsBad.own OgBoxContentsBad.ph OgBoxContentsBad.evidence 1 23 = true.
Proof. vm_compute. reflexivity. Qed.
(* A `match` computed first in a call clears `s` while `v` views it. *)
Example hoist_branch :
  only_at OgHoistBranchBad.g OgHoistBranchBad.own OgHoistBranchBad.ph OgHoistBranchBad.evidence 1 18 = true.
Proof. vm_compute. reflexivity. Qed.
(* `s` is cleared while `x`, pointed at it by the `&&`'s `match`, is live. *)
Example hoist_logic :
  only_at OgHoistLogicBad.g OgHoistLogicBad.own OgHoistLogicBad.ph OgHoistLogicBad.evidence 0 27 = true.
Proof. vm_compute. reflexivity. Qed.
(* A struct built for `look` calls `grow(mut xs)` while `xs` is lent. *)
Example built_lend :
  only_at OgBuiltLendBad.g OgBuiltLendBad.own OgBuiltLendBad.ph OgBuiltLendBad.evidence 2 20 = true.
Proof. vm_compute. reflexivity. Qed.
(* An `if` condition computes `bump(mut xs)` while `xs` is lent to `big`. *)
Example settled_test :
  only_at OgSettledTestBad.g OgSettledTestBad.own OgSettledTestBad.ph OgSettledTestBad.evidence 2 18 = true.
Proof. vm_compute. reflexivity. Qed.
(* `p.add(p.size())` lends `p` exclusively while `v` views `p.name`. *)
Example receiver_read :
  only_at OgReceiverReadBad.g OgReceiverReadBad.own OgReceiverReadBad.ph OgReceiverReadBad.evidence 0 10 = true.
Proof. vm_compute. reflexivity. Qed.
(* `std.ptr.addr_of_mut(mut s)` lends `s` exclusively while `v` views it. *)
Example foreign_pointer :
  only_at OgForeignBad.g OgForeignBad.own OgForeignBad.ph OgForeignBad.evidence 0 20 = true.
Proof. vm_compute. reflexivity. Qed.
(* `xs[xs.len() - 1]` is assigned while `n` views `xs[0]`. *)
Example own_index :
  only_at OgOwnIndexBad.g OgOwnIndexBad.own OgOwnIndexBad.ph OgOwnIndexBad.evidence 0 11 = true.
Proof. vm_compute. reflexivity. Qed.
(* The loop pushes to `t` while iterating over `t.as_str().chars()`. *)
Example text_iter :
  only_at OgTextIterBad.g OgTextIterBad.own OgTextIterBad.ph OgTextIterBad.evidence 0 16 = true.
Proof. vm_compute. reflexivity. Qed.
(* A part of a value with static text lends `t` `mut` while `v` views it. *)
Example static_text :
  only_at OgStaticTextBad.g OgStaticTextBad.own OgStaticTextBad.ph OgStaticTextBad.evidence 1 16 = true.
Proof. vm_compute. reflexivity. Qed.
(* A slice bound reads `xs` while a closure holds it `mut`. *)
Example slice_bounds :
  only_at OgSliceBoundsBad.g OgSliceBoundsBad.own OgSliceBoundsBad.ph OgSliceBoundsBad.evidence 1 29 = true.
Proof. vm_compute. reflexivity. Qed.
(* A call's view of `pool` is lent while a closure holds `pool` `mut`. *)
Example call_view :
  only_at OgCallViewBad.g OgCallViewBad.own OgCallViewBad.ph OgCallViewBad.evidence 2 24 = true.
Proof. vm_compute. reflexivity. Qed.
(* A call's view of `p` and `q` holds `q` while a closure holds it `mut`. *)
Example call_view_hold :
  only_at OgCallViewHoldBad.g OgCallViewHoldBad.own OgCallViewHoldBad.ph OgCallViewHoldBad.evidence 3 28 = true.
Proof. vm_compute. reflexivity. Qed.
(* `s.head` is written while `it` views it, after a later local's early declaration. *)
Example ref_later :
  only_at OgRefLaterBad.g OgRefLaterBad.own OgRefLaterBad.ph OgRefLaterBad.evidence 1 16 = true.
Proof. vm_compute. reflexivity. Qed.
(* `owned`, numbered like a local declared early in another function, is
   still retired while `escaped` views it. *)
Example ref_early :
  only_at OgRefEarlyBad.g OgRefEarlyBad.own OgRefEarlyBad.ph OgRefEarlyBad.evidence 2 45 = true.
Proof. vm_compute. reflexivity. Qed.
(* An `if` condition computed by `?` lends `xs` while a closure holds it `mut`. *)
Example if_branch :
  only_at OgIfBranchBad.g OgIfBranchBad.own OgIfBranchBad.ph OgIfBranchBad.evidence 1 34 = true.
Proof. vm_compute. reflexivity. Qed.
(* `v`, used by a branching condition and its block, still views `s` when `s` is lent `mut`. *)
Example if_keep :
  only_at OgIfKeepBad.g OgIfKeepBad.own OgIfKeepBad.ph OgIfKeepBad.evidence 1 38 = true.
Proof. vm_compute. reflexivity. Qed.
(* `w`, an earlier shared argument held while a later one is computed, is lent `mut`. *)
Example receiver_later :
  only_at OgReceiverLaterBad.g OgReceiverLaterBad.own OgReceiverLaterBad.ph OgReceiverLaterBad.evidence 4 38 = true.
Proof. vm_compute. reflexivity. Qed.
(* `p`, held for `count`, is lent `mut` while computing a value lent inside an expression. *)
Example head_lend :
  only_at OgHeadLendBad.g OgHeadLendBad.own OgHeadLendBad.ph OgHeadLendBad.evidence 4 24 = true.
Proof. vm_compute. reflexivity. Qed.
(* `prog`, lent to a `ref` parameter, is lent `mut` while that loan is held. *)
Example ref_param :
  only_at OgRefParamBad.g OgRefParamBad.own OgRefParamBad.ph OgRefParamBad.evidence 2 18 = true.
Proof. vm_compute. reflexivity. Qed.
(* `pats`, lent before a call's owned result, is lent `mut` while that call is computed. *)
Example owned_first :
  only_at OgOwnedFirstBad.g OgOwnedFirstBad.own OgOwnedFirstBad.ph OgOwnedFirstBad.evidence 2 30 = true.
Proof. vm_compute. reflexivity. Qed.
(* `pats`, lent between two calls computed first, is lent `mut` by the second. *)
Example owned_second :
  only_at OgOwnedSecondBad.g OgOwnedSecondBad.own OgOwnedSecondBad.ph OgOwnedSecondBad.evidence 3 37 = true.
Proof. vm_compute. reflexivity. Qed.
(* `name`, printed before a computed part, is held while that part lends it `mut`. *)
Example print_hold :
  only_at OgPrintHoldBad.g OgPrintHoldBad.own OgPrintHoldBad.ph OgPrintHoldBad.evidence 1 11 = true.
Proof. vm_compute. reflexivity. Qed.
(* The list a loop iterates is computed by lending `all` `mut` while `first` views it. *)
Example for_temp :
  only_at OgForTempBad.g OgForTempBad.own OgForTempBad.ph OgForTempBad.evidence 1 31 = true.
Proof. vm_compute. reflexivity. Qed.
(* A defer clears the field each `match` arm returns a view of: the
   view of `it.name` and the static text that stands for a view of it. *)
Example view_branch :
  only_at2 OgViewBranchBad.g OgViewBranchBad.own OgViewBranchBad.ph OgViewBranchBad.evidence 0 5 7 = true.
Proof. vm_compute. reflexivity. Qed.
