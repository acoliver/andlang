From Stdlib Require Import List Bool ZArith.
From Core0 Require Import Syntax Memory Typing Effects CallGraph CallCases LastCases.
From Core0 Require Core1 Core1Typing Core2 Core2Typing Exit Live.
Import ListNotations Core1 Core2 Effects CallGraph CallCases LastCases.

(* The transition does not unwind, run cleanup, discard sibling masks,
   or shift a parent name into the dead child's position. *)
Theorem release_fresh f child :
  end_child (open_region f Exit.Block (extend (current f) child)) =
  Some (rescope (open_region f Exit.Block (extend (current f) child))
                (hide_child (current f))).
Proof.
  unfold end_child, open_region. cbn [regions current extend Core1.extend granted names active].
  rewrite length_app, Nat.eqb_refl. simpl. rewrite Nat.add_1_r, Nat.eqb_refl. reflexivity.
Qed.
Theorem dead_name f i fs :
  authorize (layout_of f) (effective (rescope f (hide_child (current f)))) i (Via 0 fs) = None.
Proof. reflexivity. Qed.
Theorem parent_exact f i n fs :
  authorize (layout_of f) (effective (rescope f (hide_child (current f)))) i (Via (S n) fs) =
  authorize (layout_of f) (effective f) i (Via n fs).
Proof. reflexivity. Qed.

(* A tiny straight-line source fragment, with no release instruction.
   Borrow a child of the mutable integer receiver, write through the
   child, write through the receiver, then read the selected name.
   The receiver write conflicts exactly when the final read needs the child. *)
Inductive name := Child | Parent.
Definition parent := Via 1 [].
Definition assign a z := Assign1 a (Atom (Lit (int_val z))).
Definition read a := Atom (CopyInt a).
(* Core2 expresses the lifetime lexically. Inside Borrow1 the child
   is Via 0 and the receiver is Via 1. Outside it the receiver is Via 0. *)
Definition receiver0 a b last :=
  let child := assign via a in
  let body0 :=
    match last with
    | Parent => Seq1 (Borrow1 Exclusive via child)
                     (Seq1 (assign via b) (Eval1 (read via)))
    | Child => Borrow1 Exclusive via
                 (Seq1 child (Seq1 (assign parent b) (Eval1 (read via))))
    end in
  Def [(ByMut,int_ty)] (Owned int_ty) [] body0 (ReturnOwned (read via)).
Definition source a b last :=
  Core2.Program [receiver0 a b last] (Eval1 (Call 0 [lend])).
Fixpoint drive fuel c :=
  match fuel with
  | 0 => None
  | S n => match advance c with
           | Core2.More j => drive n j
           | out => Some out
           end
  end.

Definition put_int dst z := Assign dst (Lit (int_val z)).
Definition lower a b last :=
  Program [(receiver0 a b last,1)] (nth_error
    [Eval (Call 0 [lend]) Give;
     Borrow Exclusive via 2;
     Perform (put_int via a) 3;
     match last with Parent => EndChild 4 | Child => Perform (put_int parent b) 5 end;
     Perform (put_int parent b) 5;
     Eval (read (match last with Child => via | Parent => parent end)) (Ignore 6);
     Eval (read parent) Give])
    (fun _ => None).

Theorem agrees initial_value a b last fails :
  let M := [occupied (int_val initial_value)] in
  let N := [occupied (int_val b)] in
  drive 80 (Core2.start (source a b last) M) =
    Some (match last with Parent => Core2.Done N | Child => Core2.Wrong end) /\
  run (lower a b last) fails M =
    Some (match last with Parent => Done (int_val b) N [] | Child => Wrong end).
Proof. destruct last; split; reflexivity. Qed.

Ltac number z :=
  exists full,[Int false],int_ty,[Int false];
  split; [reflexivity|]; split; [reflexivity|];
  split; [split; [reflexivity|exact (Core1Typing.OwnRefWhere_literal _ _ _ _ (int_val z))]|];
  intros ? _ ->.
Ltac write_via path :=
  exists full,[Int false],[Int false];
  split; [reflexivity|]; split; [reflexivity|];
  split; [split; [eexists; eexists; reflexivity|
    eapply Core1Typing.OwnRef_assign_mut with (p:=x) (via:=path);
    [reflexivity|exists (Int true); repeat split]]|].
Theorem accepted a b : certified (lower a b Parent) int_result 0 full.
Proof.
  apply finite_entry with (n:=48). steps.
  split; [exact view_inputs|]. steps.
  split; [exact view_inputs|]. split; [exact Logic.I|].
  split; [repeat constructor; discriminate|]. steps. ready_int. steps.
  number a. steps. write_via [1;0]. steps.
  number b. steps. write_via [0]. steps.
  exists full,[Int false],int_ty,[Int false].
  split; [reflexivity|]. split; [reflexivity|]. split.
  - split; [reflexivity|]. eapply Core1Typing.OwnCopy_read with (p:=x) (via:=[0]); reflexivity.
  - intros discarded _ _. steps.
    exists full,[Int false],int_ty,[Int false].
    split; [reflexivity|]. split; [reflexivity|]. split.
    + split; [reflexivity|]. eapply Core1Typing.OwnCopy_read with (p:=x) (via:=[0]); reflexivity.
    + intros [z|u|l r] T _; try discriminate. steps. split; [simpl;auto|]. steps. split; auto.
Qed.
Theorem rejected a b post : ~ certified (lower a b Child) post 0 full.
Proof. apply no_certificate. reflexivity. Qed.

(* Declared locals retire during unwind. A live writer must still mask
   the slot then, even when no subsequent instruction reads the slot. *)
Definition retirement (release : bool) :=
  graph [Open Exit.Block 1; Declare 0 2; Perform (WatchMut 0 x []) 3;
         if release then Perform (LastMut 0) 4 else ret; ret].
Example live_retirement post : ~ certified (retirement false) post 0 full.
Proof. apply no_certificate. reflexivity. Qed.
Example released_retirement : run (retirement true) never initial =
  Some (Done (int_val 7) [Int None] []).
Proof. reflexivity. Qed.
Example retirement_checks : certified (retirement true) (fun _ F => F = [Int false]) 0 full.
Proof.
  apply finite_entry with (n:=30). steps. ready_int. steps. ready_int. steps.
  literal int_ty. steps. eexists. split; [reflexivity|]. steps. reflexivity.
Qed.

(* Pin the conflict at the parent write. A later read could otherwise
   mask a missing check. Use a projected child of a borrowed record. *)
Definition outer := extend empty_scope (lend_grant Exclusive x []).
Definition base := Frame main_layout outer [] Live.empty.
Definition inner := open_region base Exit.Block
  (extend outer (lend_grant Exclusive (field Snd) [0])).
Definition after := rescope inner (hide_child outer).
Example projected_write_blocked :
  authorize main_layout (effective inner) Change (Via 1 [Snd]) = None.
Proof. reflexivity. Qed.
Example projected_write_restored :
  end_child inner = Some after /\ regions after = regions inner /\
  authorize main_layout (effective after) Change (Via 1 [Snd]) =
    Some (field Snd,[0]) /\ end_child after = None.
Proof. repeat split. Qed.

Definition projected (release : bool) :=
  graph [Borrow Exclusive (Owner x) 1; Borrow Exclusive (Via 0 [Snd]) 2;
         Perform (put_int via 9) 3;
         if release then EndChild 4 else Perform (put_int (Via 1 [Snd]) 8) 5;
         Perform (put_int (Via 1 [Snd]) 8) 5; ret].
Example projected_pair :
  run (projected true) never pair_store =
    Some (Done (int_val 7) [occupied (Record (int_val 3) (int_val 8))] []) /\
  run (projected false) never pair_store = Some Wrong.
Proof. split; reflexivity. Qed.

Example stale_child post : ~ certified
  (graph [Borrow Exclusive (Owner x) 1; Borrow Exclusive via 2;
          EndChild 3; Eval (read via) Give]) post 0 full.
Proof. apply no_certificate. reflexivity. Qed.
Example pending_cleanup post : ~ certified
  (graph [Borrow Exclusive (Owner x) 1; Borrow Exclusive via 2;
          Defer [Hook 7] 3; EndChild 4; ret]) post 0 full.
Proof. apply no_certificate. reflexivity. Qed.

(* For this family a successful source execution is equivalent to the
   existence of a graph certificate. The negative direction rules out
   every postcondition, even one that says nothing about the result. *)
Theorem certificate_iff z a b last :
  (exists M, drive 80 (Core2.start (source a b last) [occupied (int_val z)]) =
               Some (Core2.Done M)) <->
  (exists post, certified (lower a b last) post 0 full).
Proof.
  destruct last.
  - split.
    + intros [M H]. rewrite (proj1 (agrees z a b Child never)) in H. discriminate.
    + intros [post H]. exfalso. exact (rejected a b post H).
  - split.
    + intros _. exists int_result. apply accepted.
    + intros _. eexists. exact (proj1 (agrees z a b Parent never)).
Qed.
