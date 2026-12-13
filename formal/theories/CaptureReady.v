From Stdlib Require Import List Lia.
From Core0 Require Import Syntax Memory Core2 Core2Typing Core2Soundness CallGraph CaptureGrants.
From Core0 Require Core1 Core1Typing.
Import ListNotations Core1 Core2 Core2Typing CallGraph.

(* The receiver has already checked readiness in the caller prefix P.
   A move in its own frame cannot change that prefix. *)
Theorem forwarded_ready I C J D receiver lifted caps args extra L gs K hs P i pm t :
  capture_prefix (length caps) (parameters receiver) (parameters lifted) = true ->
  reserve I C true [] (parameters receiver) (map Lend caps ++ args) = Some (L,gs) ->
  inputs_ok P C receiver gs ->
  granted D = granted (callee_scope C gs) ->
  reserve J D true [] (parameters lifted) (forward (length caps) ++ extra) = Some (K,hs) ->
  i < length caps -> nth_error (parameters lifted) i = Some (pm,t) ->
  exists h, nth_error hs i = Some (Some h) /\ loan_mode pm = Some (grant_mode h) /\
    forall F, Core1Typing.ready_at (P ++ F) (target h) t.
Proof.
  intros Prefix Plan [_ [_ Inputs]] Namespace Callback Bound Formal.
  destruct (forwarded_grant I C J D _ _ caps args extra L gs K hs i
    Prefix Plan Namespace Callback Bound) as
    [a [q [u [m [p [via [_ [R [Q [Mode [_ [Grant [_ Forward]]]]]]]]]]]]].
  rewrite Formal in Q. injection Q as <- <-.
  destruct (Inputs i _ _ m R Mode) as [g [path [At [_ [_ Ready]]]]].
  rewrite Grant in At. injection At as <-.
  eexists. split; [exact Forward|]. split; [exact Mode|].
  intro F. now apply ready_at_append.
Qed.

(* Only explicit borrowed arguments can still require a readiness check
   in the changed frame. Equal frame lengths keep the layout and bounds. *)
Theorem recheck_inputs I C J D receiver lifted caps args extra L gs K hs P F G :
  capture_prefix (length caps) (parameters receiver) (parameters lifted) = true ->
  reserve I C true [] (parameters receiver) (map Lend caps ++ args) = Some (L,gs) ->
  inputs_ok P C receiver gs ->
  granted D = granted (callee_scope C gs) ->
  reserve J D true [] (parameters lifted) (forward (length caps) ++ extra) = Some (K,hs) ->
  inputs_ok (P ++ F) D lifted hs -> length F = length G ->
  (inputs_ok (P ++ G) D lifted hs <->
   forall i pm t m h, length caps <= i -> nth_error (parameters lifted) i = Some (pm,t) ->
     loan_mode pm = Some m -> nth_error hs i = Some (Some h) ->
     Core1Typing.ready_at (P ++ G) (target h) t).
Proof.
  intros Prefix Plan Inputs Namespace Callback [Scope [Pending Before]] Len. split.
  - intros [_ [_ After]] i pm t m h _ Formal Mode Slot.
    destruct (After i pm t m Formal Mode) as [g [_ [At [_ [_ Ready]]]]].
    rewrite Slot in At. injection At as ->. exact Ready.
  - intro Suffix. unfold inputs_ok.
    replace (length (P ++ G)) with (length (P ++ F)) by now rewrite !length_app, Len.
    split; [exact Scope|]. split; [exact Pending|]. intros i pm t m Formal Mode.
    destruct (Before i pm t m Formal Mode) as [h [via [At [M [Auth _]]]]].
    exists h,via. split; [exact At|]. split; [exact M|]. split; [exact Auth|].
    assert (Cases : i < length caps \/ length caps <= i) by lia.
    destruct Cases as [Bound|Later].
    + destruct (forwarded_ready I C J D receiver lifted caps args extra L gs K hs P i pm t
        Prefix Plan Inputs Namespace Callback Bound Formal) as [g [Slot [_ Ready]]].
      rewrite At in Slot. injection Slot as ->. apply Ready.
    + exact (Suffix i pm t m h Later Formal Mode At).
Qed.

From Core0 Require CallCases CallbackCopy CallbackMutable.
Module Controls.
Import CallCases CallbackCopy CallbackMutable.

(* Use the initial check, not the post-move instance of target_inputs. *)
Example move_owned :
  inputs_ok (full ++ moved) callback_mut_receiver_scope receiver callback_mut_forwarded.
Proof.
  apply (proj2 (recheck_inputs main_layout empty_scope (callee_layout 1 receiver)
    callback_mut_receiver_scope receiver receiver [Owner x] [snapshot] [TakeMove slot]
    [(Shared,x)] callback_mut_grants [(Shared,x)] callback_mut_forwarded full filled moved
    eq_refl eq_refl callback_mut_receiver_inputs eq_refl eq_refl (target_inputs true) eq_refl)).
  intros [|[|[|i]]] pm t m h Later Formal Mode At; try discriminate.
  inversion Later.
Qed.

(* Instead of moving slot 1, lend it as a shared argument. Its absolute
   index is 2, outside the caller prefix that protects the capture. *)
Definition borrowed := descriptor [(ByMut,int_ty);(ByBorrow,int_ty)] (Owned int_ty).
Definition local_grant := lend_grant Shared (2,[]) [].
Definition both := [Some (lend_grant Exclusive x [0]); Some local_grant].
Lemma before_borrow : inputs_ok (full ++ filled) callback_mut_receiver_scope borrowed both.
Proof.
  split; [repeat constructor; simpl; lia|]. split; [constructor|].
  intros [|[|[|i]]] pm t m H J; try discriminate; inversion H; subst; inversion J; subst.
  - exists (lend_grant Exclusive x [0]),[1;0].
    split; [reflexivity|]. split; [reflexivity|]. split; [reflexivity|].
    exists (Int true). repeat split.
  - exists local_grant,[2].
    split; [reflexivity|]. split; [reflexivity|]. split; [reflexivity|].
    exists (Int true). repeat split.
Qed.

(* Compare two candidate fact vectors. No execution moving a borrowed
   slot is assumed or needed. *)
Example borrowed_slot_iff (live : bool) :
  inputs_ok (full ++ [Int false; Int live]) callback_mut_receiver_scope borrowed both
  <-> live = true.
Proof.
  split; [|intros ->; exact before_borrow].
  intro After.
  pose proof (proj1 (recheck_inputs main_layout empty_scope (callee_layout 1 receiver)
    callback_mut_receiver_scope receiver borrowed [Owner x] [snapshot] [Lend (Owner slot)]
    [(Shared,x)] callback_mut_grants [(Shared,x);(Shared,(2,[]))] both
    full filled [Int false; Int live]
    eq_refl eq_refl callback_mut_receiver_inputs eq_refl eq_refl before_borrow eq_refl)
    After 1 ByBorrow int_ty Shared local_grant (le_n 1) eq_refl eq_refl eq_refl) as Ready.
  destruct Ready as [a [At [Live _]]]. inversion At; subst. exact Live.
Qed.
End Controls.
