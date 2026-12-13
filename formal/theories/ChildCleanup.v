From Stdlib Require Import List Bool ZArith.
From Core0 Require Import Syntax Memory Typing Effects CallGraph CallCases LastCases ChildLast.
From Core0 Require Core1 Core1Typing Core2 Destruction Panics Exit Live ChildBranch.
Import ListNotations Core1 Core2 Effects CallGraph CallCases LastCases ChildLast.

Definition child_receiver :=
  Def [(ByMut,int_ty)] (Owned int_ty) [] Skip1 (ReturnOwned (Atom (CopyInt via))).

(* EndChild cannot discard a nonempty queue. Fallthrough takes the next
   job under the current scope and restores the saved one only at the
   empty-queue unwind step. These equations do not assume a job succeeds. *)
Lemma queued_child i c outer rest ns job todo :
  end_child (Frame i c (Region Exit.Block outer (job::todo)::rest) ns) = None.
Proof. reflexivity. Qed.

Lemma drain_job g i c outer rest ns job todo stack q locks :
  unwind_step g (Frame i c (Region Exit.Block outer (job::todo)::rest) ns)
    stack (Fall q) locks =
  Next (State (Frame i c (Region Exit.Block outer todo::rest) ns) stack
    (Jobs [job] locks (Unwind (Fall q) locks))).
Proof. reflexivity. Qed.

Lemma restore_parent g i c outer rest ns stack q locks :
  unwind_step g (Frame i c (Region Exit.Block outer []::rest) ns) stack (Fall q) locks =
  Next (State (Frame i outer rest ns) stack (At q)).
Proof. reflexivity. Qed.

(* Via 0 refers to the child during cleanup, then the receiver after
   the entire child block has been popped, unlike an early EndChild. *)
Definition child_cleanup (a b : Z) (early : bool) :=
  Program [(child_receiver,1)]
    (fun p => match p with
     | 0 => Some (Eval (Call 0 [lend]) Give)
     | 1 => Some (Borrow Exclusive via 2)
     | 2 => Some (Defer [put_int via a; Hook 7; Hook 8] 3)
     | 3 => Some (if early then EndChild 4 else FallTo 4)
     | 4 => Some (Perform (put_int via b) 5)
     | 5 => Some (Eval (Atom (CopyInt via)) Give)
     | _ => None end)
    (fun _ => None).

Theorem child_cleanup_certified a b :
  certified (child_cleanup a b false) int_result 0 full.
Proof.
  apply finite_entry with (n:=100). steps.
  split; [exact view_inputs|]. steps.
  split; [exact view_inputs|]. split; [exact Logic.I|].
  split; [repeat constructor; discriminate|]. steps. ready_int. steps.
  number a. steps. write_via [1;0]. steps.
  number b. steps. write_via [0]. steps.
  exists full,[Int false],int_ty,[Int false].
  split; [reflexivity|]. split; [reflexivity|]. split.
  - split; [reflexivity|]. eapply Core1Typing.OwnCopy_read with (p:=x) (via:=[0]); reflexivity.
  - intros discarded Shape _. steps.
    destruct discarded as [z|u|l r]; simpl in Shape; try discriminate.
    steps. split; [simpl; auto|]. steps. split; auto.
Qed.

Definition inside z := [occupied (int_val z);empty_cells int_ty].
Definition both_hooks := [Destruction.User 7;Destruction.User 8].

Definition receiver_scope := callee_scope empty_scope gs.
Definition receiver_frame := Frame (callee_layout 1 child_receiver) receiver_scope [] Live.empty.
Definition child_frame todo := Frame (layout_of receiver_frame)
  (extend receiver_scope (lend_grant Exclusive x [0]))
  [Region Exit.Block receiver_scope todo] Live.empty.
Definition stack0 := [Saved (here (start 0)) child_receiver gs Give].
Definition hook_at n todo := State (child_frame todo) stack0
  (Jobs [Hook n] [] (Unwind (Fall 4) [])).
Definition after_hook todo := State (child_frame todo) stack0
  (Jobs [] [] (Unwind (Fall 4) [])).

(* Expose one hook without expanding the entire remaining execution. *)
Lemma observe_hook g fails fuel h todo M log :
  observe fails (decode g) (S fuel) (hook_at h todo) M log =
  let events := log ++ [Destruction.User h] in
  if fails h then Some (Aborted (Panics.HookPanic h) M events)
  else observe fails (decode g) fuel (after_hook todo) M events.
Proof.
  cbn [observe]. change (decode g (hook_at h todo)) with
    (Emit (Destruction.User h) (after_hook todo)).
  cbn [execute]. now destruct (fails h).
Qed.

Theorem child_cleanup_outcomes z a b (fails : nat -> bool) :
  run (child_cleanup a b false) fails [occupied (int_val z)] =
    Some (if fails 7 then Aborted (Panics.HookPanic 7) (inside a) [Destruction.User 7]
          else if fails 8 then Aborted (Panics.HookPanic 8) (inside a) both_hooks
          else Done (int_val b) [occupied (int_val b)] both_hooks).
Proof.
  change (run _ _ _) with (observe fails (decode (child_cleanup a b false))
    68 (hook_at 7 [Hook 8]) (inside a) []).
  rewrite observe_hook. destruct (fails 7); [reflexivity|].
  change (observe _ _ _ _ _ _) with (observe fails (decode (child_cleanup a b false))
    65 (hook_at 8 []) (inside a) [Destruction.User 7]).
  rewrite observe_hook. destruct (fails 8); reflexivity.
Qed.

(* Check the actual release site. A later access via a dead child name
   would also fail, but is not what rules out this certificate. *)
Theorem early_site z a b fails :
  let g := child_cleanup a b true in
  exists k, reaches (decode g) fails (start 0) [occupied (int_val z)] [] k (inside z) [] /\
    doing k = At 3 /\ decode g k = Bad.
Proof.
  intros g. eexists. split.
  - eapply ChildBranch.prefix_reached with (fuel:=6). reflexivity.
  - split; reflexivity.
Qed.

Theorem early_child_release_uncertified a b post :
  ~ certified (child_cleanup a b true) post 0 full.
Proof.
  intros [inv [Entry Closed]].
  destruct (early_site 4 a b never) as [k [Path [_ BadStep]]].
  assert (Start : typed inv (start 0) initial) by (exists full; auto using matches_initial).
  destruct (reachable_safe _ _ _ _ Closed _ _ _ _ _ _ Path Start) as [_ Safe].
  rewrite BadStep in Safe. exact Safe.
Qed.

(* Even when the queue is empty, the last job is still executing.
   Only the following unwind restores the receiver namespace. *)
Theorem release_boundary z a b (fails : nat -> bool) :
  let g := child_cleanup a b false in
  let M := [occupied (int_val z)] in
  let waiting := hook_at 8 [] in
  let resumed := State receiver_frame stack0 (At 4) in
  ChildBranch.prefix 15 g fails (start 0) M [] =
    (if fails 7 then None else Some (waiting,inside a,[Destruction.User 7])) /\
  authorize (layout_of (here waiting)) (effective (here waiting)) Change via =
    Some (x,[1;0]) /\
  authorize (layout_of (here waiting)) (effective (here waiting)) Change parent = None /\
  ChildBranch.prefix 18 g fails (start 0) M [] =
    (if fails 7 || fails 8 then None else Some (resumed,inside a,both_hooks)) /\
  authorize (layout_of (here resumed)) (effective (here resumed)) Change via =
    Some (x,[0]) /\
  authorize (layout_of (here resumed)) (effective (here resumed)) Change parent = None.
Proof.
  intros g M waiting resumed. vm_compute. destruct (fails 7), (fails 8); repeat split.
Qed.
