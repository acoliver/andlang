From Stdlib Require Import List Bool ZArith.
From Core0 Require Import Syntax Memory Typing Effects CallGraph CallCases.
From Core0 Require Core1 Core1Typing Core2 Destruction Live Origins Exit Core2Soundness.
Import ListNotations Core1 Core2 Effects CallGraph CallCases.

Definition watch := Watch 0 x [].
Definition clear := Assign (Owner x) (Lit (int_val 0)).
Definition ret := CallGraph.Eval (Atom (Lit (int_val 7))) Give.
Definition graph nodes := Program [] (nth_error nodes) (fun _ => None).
Definition last_use := graph
  [Open Exit.Block 1; Perform watch 2; Defer [clear] 3;
   Perform (Touch 0) 4; Perform (Last 0) 5; ret].
Definition lies := graph
  [Open Exit.Block 1; Perform watch 2; Defer [clear;Touch 0] 3;
   Perform (Last 0) 4; ret].
Definition no_end := graph
  [Open Exit.Block 1; Perform watch 2; Defer [clear] 3; Perform (Touch 0) 4;ret].
Definition restored v F := v = int_val 7 /\ F = full.

(* Helpers solve the concrete single-slot examples only. The
   preservation theorem is parametric in shapes, paths and stacks. *)
Ltac ready_int :=
  split; [exists (Int true); split; reflexivity|].
Ltac read_int :=
  exists [],full,int_ty,full; split; [reflexivity|]; split; [reflexivity|];
  split; [split; [reflexivity|eapply Core1Typing.OwnCopy_read with (p:=x) (via:=[]); reflexivity]|];
  let v := fresh in intros v _ _.
Ltac literal t :=
  exists [],full,t,full; split; [reflexivity|]; split; [reflexivity|];
  split; [split; [reflexivity|constructor]|]; intros ? _ ->.
Ltac write_int :=
  exists [],full,full; split; [reflexivity|]; split; [reflexivity|];
  split; [split; [eexists; eexists; reflexivity|
    eapply Core1Typing.OwnInit_assign_owner with (p:=x) (via:=[]) (old:=Int true); reflexivity]|].
Example last_use_checks : certified last_use restored 0 full.
Proof.
  apply finite_entry with (n:=32). steps. ready_int. steps. ready_int. steps. read_int. steps.
  literal int_ty. steps. literal int_ty. steps. write_int. steps. split; reflexivity.
Qed.
Example cleanup_changes_slot :
  run last_use never initial = Some (Done (int_val 7) [occupied (int_val 0)] []).
Proof. reflexivity. Qed.
Example forged_last : forall post, ~ certified lies post 0 full.
Proof. intro. apply no_certificate. reflexivity. Qed.
Example still_live : forall post, ~ certified no_end post 0 full.
Proof. intro. apply no_certificate. reflexivity. Qed.

(* Each lowered view slot, including a saved result or indexed container
   element, has its own identity. Aliasing copies origin and projection.
   These are graph shapes, not a claim that a frontend emits these graphs. *)
Definition chain xs :=
  let fix build p js :=
    match js with [] => [ret] | a::rest => Perform a (S p)::build (S p) rest end
  in graph (build 0 xs).
Definition reassigned := [watch;Alias 1 0;Last 0].
Definition saved (is_break : bool) :=
  Program [] (nth_error
    [Open (Exit.Iter 0 5) 1;Perform watch 2;Perform (Alias 1 0) 3;
     Defer [Last 0;clear] 4;
     if is_break then Eval (Atom (Lit (int_val 2))) Leave else FallTo 5;
     Perform (Touch 1) 6;ret]) (fun _ => Some (Owner x,5)).
Definition join := graph
  [Perform watch 1; Eval (Atom (CopyInt (Owner x))) (Test 2 3);
   Perform (Alias 1 0) 4; Perform (Last 0) 4; Perform (Last 0) 5;
   Perform clear 6; ret].
Definition cross_call := Program [(view,4)]
  (fun p => match p with
   | 0 => Some (Perform watch 1)
   | 1 => Some (Eval (Call 0 [lend]) (BindView 2))
   | 2 => Some ret
   | 4 => Some (ReturnView 0 [])
   | _ => None end) (fun _ => None).
Example reassignment_bad : forall post,
  ~ certified (chain (reassigned ++ [clear;Touch 1])) post 0 full.
Proof. intro. apply no_certificate. reflexivity. Qed.
Example overwritten_slot : certified
  (chain (reassigned ++ [Touch 1;Last 1;clear])) restored 0 full.
Proof.
  apply finite_entry with (n:=40). steps. ready_int. steps. ready_int. steps. read_int. steps.
  literal int_ty. steps. write_int. steps. literal int_ty. steps. split; reflexivity.
Qed.
Example one_arm_bad : forall post, ~ certified join post 0 full.
Proof. intro. apply no_certificate. reflexivity. Qed.
Example saved_fall_bad : forall post, ~ certified (saved false) post 0 full.
Proof. intro. apply no_certificate. reflexivity. Qed.
Example saved_break_bad : forall post, ~ certified (saved true) post 0 full.
Proof. intro. apply no_certificate. reflexivity. Qed.
Example cannot_delegate_writer : forall post, ~ certified cross_call post 0 full.
Proof. intro. apply no_certificate. reflexivity. Qed.

Definition pair := Record int_ty int_ty.
Definition pair_value := Record (int_val 3) (int_val 4).
Definition pair_facts : facts := [mark true pair].
Definition pair_store : store := [occupied pair_value].
Definition field f : place := (0,[f]).
Definition replace_pair := Assign (Owner x) (Lit pair_value).
Definition change_other := Assign (Owner (field Snd)) (Lit (int_val 9)).
Lemma pair_bad : forall jobs post,
  run (chain jobs) never pair_store = Some Wrong ->
  ~ certified (chain jobs) post 0 pair_facts.
Proof.
  intros jobs post E C.
  assert (M : matches pair_facts pair_store) by (repeat constructor; intros _; eauto).
  exact (graph_safety _ _ _ _ C never 80 pair_store Wrong M E).
Qed.
(* Both successful pattern forms protect the discriminated root. A
   non-copy payload cannot use the scalar-copy lowering. *)
Example discriminant : forall post,
  ~ certified (chain [Watch 0 x [Fst];replace_pair;Touch 0]) post 0 pair_facts.
Proof. intro. apply pair_bad. reflexivity. Qed.
Example indexed_sibling : forall post,
  ~ certified (chain [Watch 0 x [Fst];change_other;Touch 0]) post 0 pair_facts.
Proof. intro. apply pair_bad. reflexivity. Qed.
Example field_sibling :
  run (chain [Watch 0 (field Fst) [];change_other;Touch 0]) never pair_store =
    Some (Done (int_val 7) [occupied (Record (int_val 3) (int_val 9))] []).
Proof. reflexivity. Qed.


(* The very permission check used for stores, including deferred stores
   and delegated writes, implies the generation machine's write rule. *)
Lemma pending_write : forall f extra p,
  clear_of Change p (pending (protect (effective f) extra)) = true ->
  Origins.transfer (Live.active (names_of f)) (Origins.Write p) =
    Some (Live.active (names_of f)).
Proof.
  intros f extra p H. apply Live.mask_exact.
  unfold effective, guarded, guarding, protect in H. simpl in H.
  unfold clear_of in *. rewrite !forallb_app in H.
  apply andb_true_iff in H as [_ H]. now apply andb_true_iff in H as [H _].
Qed.
Theorem write_projects : forall f extra a p via,
  authorize (layout_of f) (protect (effective f) extra) Change a = Some (p,via) ->
  Origins.transfer (Live.active (names_of f)) (Origins.Write p) =
    Some (Live.active (names_of f)).
Proof.
  intros. apply (pending_write f extra).
  exact (proj2 (Core2Soundness.authorize_parts _ _ _ _ _ _ H)).
Qed.
Theorem move_projects : forall f extra p,
  atom_allowed (layout_of f) (protect (effective f) extra) (Move p) = true ->
  Origins.transfer (Live.active (names_of f)) (Origins.Write (local (layout_of f) p)) =
    Some (Live.active (names_of f)).
Proof. intros. now apply (pending_write f extra). Qed.
Theorem read_projects : forall f n e, named f n = Some e ->
  Origins.transfer (Live.active (names_of f)) (Origins.Use n) = Some (Live.active (names_of f)).
Proof.
  intros f n e H. unfold named, Live.selected in H. simpl.
  destruct (Origins.lookup n (Live.active (names_of f))); [reflexivity|discriminate].
Qed.

(* Saving an alias before jumping does not mean a lexical pop can
   resurrect the old binding. The safe neighbor drops both before
   the deferred write and uses an owned result. *)
Definition owned_exit := graph
  [Open Exit.Block 1;Perform watch 2;Defer [clear] 3;
   Perform (Touch 0) 4;Perform (Last 0) 5;FallTo 6;ret].
Example owned_exit_checks : certified owned_exit restored 0 full.
Proof.
  apply finite_entry with (n:=40). steps. ready_int. steps. ready_int. steps. read_int. steps.
  literal int_ty. steps. write_int. steps. literal int_ty. steps. split; reflexivity.
Qed.
