From Stdlib Require Import List ZArith Lia.
From Core0 Require Import Syntax Memory Typing Effects CallGraph CallCases LastCases Modular Modules Loops.
From Core0 Require Exit ChildBranch.
From Core0 Require Import ChildLast.
From Core0 Require Core1 Core1Typing Core2 Core2Typing.
Import ListNotations Core1 Core2 Effects CallGraph CallCases LastCases Modular Modules Loops.

(* Only the signature is used by the call graph. The executable body
   starts at PC 1; the certificate closes the back edge at that PC. *)
Definition loop_receiver := descriptor [(ByMut,int_ty)] (Owned int_ty).
Definition loop_grants := [Some (lend_grant Exclusive x [])].
Definition loop_domain : domain := fun fn pc P c gs _ =>
  fn = loop_receiver /\ pc = 1 /\ P = full /\ c = empty_scope /\ gs = loop_grants.

Definition child_loop (release : bool) (child_write parent_write : Z) :=
  Program [(loop_receiver,1)]
    (fun pc => match pc with
     | 0 => Some (Eval (Call 0 [lend]) Give)
     | 1 => Some (Eval (Atom (CopyInt via)) (Test 3 2))
     | 2 => Some (Eval (Atom (CopyInt via)) Give)
     | 3 => Some (Open (Exit.Iter 1 2) 4)
     | 4 => Some (Borrow Exclusive via 5)
     | 5 => Some (Perform (Assign via (Lit (int_val child_write))) 6)
     | 6 => Some (if release then EndChild 7 else Perform (Assert true) 7)
     | 7 => Some (Perform (Assign (Via 1 []) (Lit (int_val parent_write))) 8)
     | 8 => Some Continue
     | _ => None end)
    (fun _ => None).

Lemma loop_inputs : Core2Typing.inputs_ok full empty_scope loop_receiver loop_grants.
Proof.
  change (Core2Typing.inputs_ok full empty_scope view gs).
  exact view_inputs.
Qed.

Definition loop_header (s : CallGraph.saved) (tail : list CallGraph.saved) :=
  State (Frame (callee_layout 1 loop_receiver)
    (callee_scope empty_scope loop_grants) [] Live.empty)
    (s::tail) (At 1).
Definition loop_cut (s : CallGraph.saved) (tail : list CallGraph.saved) : pred :=
  fun k F => k = loop_header s tail /\
    F = full ++ Core2Typing.entry_facts loop_receiver.

Local Ltac read_receiver :=
  exists full,[Int false],int_ty,[Int false];
  split; [reflexivity|]; split; [reflexivity|];
  split; [split; [reflexivity|eapply Core1Typing.OwnCopy_read
    with (p:=x) (via:=[0]); reflexivity]|].

Lemma child_loop_body child_write parent_write :
  function_ok (child_loop true child_write parent_write)
    loop_domain loop_receiver 1.
Proof.
  intros P c gs [f sig saved_grants dst] tail Dom Inputs Sig Grants Compatible.
  cbn [loop_domain] in Dom.
  destruct Dom as [_ [_ [-> [-> ->]]]].
  simpl in Sig, Grants.
  subst sig saved_grants.
  set (caller_saved := Saved f loop_receiver loop_grants dst).
  eapply induction_at_cut with (cut:=loop_cut caller_saved tail).
  - intros j G [-> ->].
    exists 64. reduce_op. walk. read_receiver.
    intros v T _. destruct (int_form v T) as [z ->]. destruct z.
    { walk. read_receiver.
      intros result R _. destruct (int_form result R) as [z ->].
      walk. split; [rewrite length_app; unfold full; simpl; lia|].
      unfold full; simpl. eapply ByValue; reflexivity. }
    all: walk; ready_int; walk; number child_write; walk; write_via [1;0];
      walk; number parent_write; walk; write_via [0]; walk.
  - exists 0. split; reflexivity.
Qed.

Lemma loop_slots : matches (map Core1Typing.param_fact (parameters loop_receiver))
  [empty_cells int_ty].
Proof.
  simpl. constructor; [constructor; intros H; discriminate|constructor].
Qed.

Theorem child_loop_certified child_write parent_write :
  certified (child_loop true child_write parent_write) int_result 0 full.
Proof.
  apply link with (D:=loop_domain).
  - intros fn pc [member|[]]. inversion member; subst.
    exact (child_loop_body child_write parent_write).
  - straight 40. parts.
    split; [exact loop_inputs|]. parts.
    split; [exact loop_inputs|]. split; [exact Logic.I|].
    split; [apply loop_slots|].
    exists 1,(Saved (here (start 0)) loop_receiver loop_grants Give),[].
    split; [now left|]. split; [repeat split; reflexivity|].
    split; [exact loop_inputs|]. split; [reflexivity|].
    split; [reflexivity|]. split; [reflexivity|].
    split; [reflexivity|]. split; [exact Logic.I|].
    intros k F R.
    destruct R as [t v Returns Shape | m t o n fs q c Returns Dest Selector Scope
              | t o n ns u v k c Returns];
      try discriminate.
    inversion Returns; subst. parts. split; auto.
Qed.

(* Zero skips the child. A nonzero input enters the body and makes
   omitting EndChild observable, even if both writes store the same value. *)
Theorem zero_exit release a b fails :
  run (child_loop release a b) fails [occupied (int_val 0)] =
    Some (Done (int_val 0) [occupied (int_val 0)] []).
Proof. reflexivity. Qed.

Theorem zero_parent_exit a z fails :
  run (child_loop true a 0) fails [occupied (int_val z)] =
    Some (Done (int_val 0) [occupied (int_val 0)] []).
Proof. destruct z; reflexivity. Qed.

Theorem loop_certificate_iff release a b :
  (exists post, certified (child_loop release a b) post 0 full) <-> release = true.
Proof.
  split.
  - intros [post C]. destruct release; [reflexivity|].
    exfalso. eapply no_certificate; [|exact C]. reflexivity.
  - intros ->. exists int_result. apply child_loop_certified.
Qed.

Definition at_header := loop_header (Saved (here (start 0)) loop_receiver loop_grants Give) [].
Definition slots z := [occupied (int_val z); empty_cells int_ty].

Lemma enter_header a b z fails :
  ChildBranch.prefix 4 (child_loop true a b) fails (start 0) [occupied (int_val z)] [] =
    Some (at_header, slots z, []).
Proof. reflexivity. Qed.

Lemma one_back_edge a b z fails : z <> 0%Z ->
  ChildBranch.prefix 17 (child_loop true a b) fails at_header (slots z) [] =
    Some (at_header, slots b, []).
Proof. destruct z; [contradiction|reflexivity|reflexivity]. Qed.

(* Concatenate two live prefixes without assuming that the graph exits. *)
Lemma prefix_append n m g fails k M l j N t :
  ChildBranch.prefix n g fails k M l = Some (j,N,t) ->
  ChildBranch.prefix (n + m) g fails k M l = ChildBranch.prefix m g fails j N t.
Proof.
  revert k M l. induction n as [|n IH]; intros k M l H.
  - inversion H; subst. reflexivity.
  - cbn [Nat.add ChildBranch.prefix] in H |- *.
    destruct (execute fails (decode g k) M l); try discriminate. now apply IH.
Qed.

(* A nonzero parent write recreates exactly the original header frame,
   not just its PC. No child grants, vacant names or regions accumulate. *)
Theorem repeat_header n a b z fails : z <> 0%Z -> b <> 0%Z ->
  ChildBranch.prefix (4 + 17 * S n) (child_loop true a b) fails
    (start 0) [occupied (int_val z)] [] = Some (at_header, slots b, []).
Proof.
  intros Z B. induction n as [|n IH].
  - rewrite (prefix_append _ _ _ _ _ _ _ _ _ _ (enter_header a b z fails)).
    now apply one_back_edge.
  - replace (4 + 17 * S (S n)) with (4 + 17 * S n + 17) by lia.
    rewrite (prefix_append _ _ _ _ _ _ _ _ _ _ IH). now apply one_back_edge.
Qed.

(* The back edge is taken in the actual transition system, not just
   available as an assumption of the loop certificate. *)
Theorem header_reachable a b z fails : z <> 0%Z ->
  reaches (decode (child_loop true a b)) fails (start 0) [occupied (int_val z)] []
    at_header (slots b) [].
Proof.
  intro Z. eapply ChildBranch.prefix_reached with (fuel:=4 + 17).
  rewrite (prefix_append _ _ _ _ _ _ _ _ _ _ (enter_header a b z fails)).
  now apply one_back_edge.
Qed.
