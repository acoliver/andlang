From Stdlib Require Import List Bool ZArith.
From Core0 Require Import Syntax Memory Typing Effects CallGraph CallCases LastCases.
From Core0 Require Core1 Core1Typing Core2 Origins Live.
Import ListNotations Core1 Core2 Effects CallGraph CallCases LastCases.

(* Both "if is Some" and a two-arm match with a default normalize to
   this fragment. A token represents observable content of an owned
   payload. Its representation does not grant permission to copy it. *)
Inductive payload := Number | OwnedToken.
Inductive order := ReadFirst | ReplaceFirst.
Record arm := Arm { kind : payload; sequence : order; replacement : option Z }.
Definition legal a :=
  match kind a,sequence a with OwnedToken,ReplaceFirst => False | _,_ => True end.
Inductive answer :=
| Miss
| Conflict
| Observed (original : Z) (remaining : option Z).
(* Independent source semantics. Replacement ends the old generation
   even when the new bits are identical. A snapshot survives that event. *)
Inductive binding := Snapshot (z : Z) | Reference.
Definition acquire k z :=
  match k with Number => Snapshot z | OwnedToken => Reference end.
Definition observe_binding b (original : option Z) :=
  match b with Snapshot z => Some z | Reference => original end.
Definition source a (input : option Z) :=
  match input with
  | None => Miss
  | Some original =>
      let b := acquire (kind a) original in
      let live := match sequence a with ReadFirst => input | ReplaceFirst => None end in
      match observe_binding b live with
      | None => Conflict
      | Some z => Observed z (replacement a)
      end
  end.

(* Slot zero holds (present,payload). The inactive field is padding.
   Slot one holds a copy when required. Slot two records the read.
   An unmatched arm must never inspect the inactive field. *)
Definition encode (v : option Z) : value :=
  match v with
  | None => Record (int_val 0) (int_val 0)
  | Some z => Record (int_val 1) (int_val z)
  end.
Definition memory tag scratch output : store :=
  [occupied (encode tag);occupied (int_val scratch);occupied (int_val output)].
Definition entry_facts : facts := [mark true pair;Int true;Int true].
Definition tmp : place := (1,[]).
Definition result_slot : place := (2,[]).
Definition copy p dst := CallGraph.Eval (Atom (CopyInt (Owner p))) dst.
Definition bind k q :=
  match k with
  | Number => copy (field Snd) (Store (Owner tmp) q)
  | OwnedToken => Perform (Watch 0 x [Snd]) q
  end.
Definition read_binding k q :=
  let dst := Store (Owner result_slot) q in
  match k with Number => copy tmp dst | OwnedToken => ReadNamed 0 dst end.
Definition replace v q := CallGraph.Eval (Atom (Lit (encode v))) (Store (Owner x) q).
Definition lower a :=
  let k := kind a in
  let first := match sequence a with ReadFirst => 2 | ReplaceFirst => 4 end in
  let after_read := match sequence a with ReadFirst => 4 | ReplaceFirst => 5 end in
  let after_write := match sequence a with ReadFirst => 5 | ReplaceFirst => 2 end in
  graph [copy (field Fst) (Test 1 6);
         bind k first;
         read_binding k (match k with Number => after_read | OwnedToken => 3 end);
         Perform (Last 0) after_read;
         replace (replacement a) after_write;
         copy result_slot Give;
         Eval (Atom (Lit (int_val (-1)))) Give].

Definition expected k scratch output r : outcome control :=
  match r with
  | Miss => Done (int_val (-1)) (memory None scratch output) []
  | Conflict => Wrong
  | Observed z v =>
      Done (int_val z) (memory v (match k with Number => z | OwnedToken => scratch end) z) []
  end.
Theorem agrees : forall a input scratch output,
  run (lower a) never (memory input scratch output) =
  Some (expected (kind a) scratch output (source a input)).
Proof. intros [[] [] [v|]] [z|] scratch output; reflexivity. Qed.

(* This implication applies beyond the examples, including aliases,
   nested fields and writes through a grant. *)
Theorem live_root : forall f extra name root a p via,
  Origins.lookup name (Live.active (names_of f)) = Some (Origins.Loan root) ->
  authorize (layout_of f) (protect (effective f) extra) Change a = Some (p,via) ->
  overlaps p root = false.
Proof.
  intros f extra name root a p via H A.
  pose proof (write_projects _ _ _ _ _ A) as W.
  pose proof (Origins.lookup_member _ _ _ H) as M.
  unfold Origins.transfer in W.
  destruct (forallb _ _) eqn:E; [|discriminate].
  rewrite forallb_forall in E. specialize (E _ M).
  simpl in E. now apply negb_true_iff.
Qed.

Definition post (v : value) F := shape v = int_ty /\ F = entry_facts.
Ltac atom_read :=
  exists [],entry_facts,int_ty,entry_facts; split; [reflexivity|]; split; [reflexivity|];
  split; [split; [reflexivity|eapply Core1Typing.OwnCopy_read; reflexivity]|];
  let z := fresh in let H := fresh in intros [z| |] H _; try discriminate.
Ltac literal_of t :=
  exists [],entry_facts,t,entry_facts; split; [reflexivity|]; split; [reflexivity|];
  split; [split; [reflexivity|constructor]|]; intros ? _ ->.
Ltac store_at prior :=
  exists [],entry_facts,entry_facts; split; [reflexivity|]; split; [reflexivity|];
  split; [split; [eexists; eexists; reflexivity|
    eapply Core1Typing.OwnInit_assign_owner with (old:=prior); reflexivity]|].
Ltac succeed :=
  repeat first [progress steps | solve [split; reflexivity] |
    atom_read | literal_of pair | literal_of int_ty |
    store_at (@Int bit true) | store_at (mark true pair) |
    (split; [exists (mark true pair); repeat split; reflexivity|]) | ready_int].
Theorem legal_checks : forall a, legal a -> certified (lower a) post 0 entry_facts.
Proof.
  intros [k o v] L. apply finite_entry with (n:=40).
  steps. atom_read. match goal with z : carrier Z |- _ => destruct z end.
  - steps. literal_of int_ty. steps. split; reflexivity.
  - destruct k,o,v; try contradiction; succeed.
  - destruct k,o,v; try contradiction; succeed.
Qed.
Lemma initial_matches : forall input scratch output,
  matches entry_facts (memory input scratch output).
Proof. intros [z|] scratch output; repeat constructor; intros _; eauto. Qed.
Theorem conflict_excludes_every_post : forall a, ~ legal a ->
  forall Q, ~ certified (lower a) Q 0 entry_facts.
Proof.
  intros [k o v] L Q C. destruct k,o; try (exfalso; apply L; exact Logic.I).
  eapply (graph_safety _ _ _ _ C never 80 _ Wrong (initial_matches (Some 5%Z) 0 0)).
  exact (agrees (Arm OwnedToken ReplaceFirst v) (Some 5%Z) 0 0).
Qed.
Theorem exact_acceptance : forall a,
  (exists Q, certified (lower a) Q 0 entry_facts) <-> legal a.
Proof.
  intro a. split.
  - intros [Q C]. destruct a as [[] [] v]; try exact Logic.I.
    exfalso. exact (conflict_excludes_every_post (Arm OwnedToken ReplaceFirst v) (fun h => h) Q C).
  - intro H. exists post. now apply legal_checks.
Qed.

(* A forged copy classification can produce a perfectly certifiable
   graph. This is why the source type must determine the lowering. *)
Theorem wrong_kind_is_observable : forall z v,
  certified (lower (Arm Number ReplaceFirst v)) post 0 entry_facts /\
  source (Arm OwnedToken ReplaceFirst v) (Some z) = Conflict /\
  run (lower (Arm Number ReplaceFirst v)) never (memory (Some z) 0 0) =
    Some (Done (int_val z) (memory v z z) []).
Proof.
  intros. split; [apply legal_checks; exact Logic.I|].
  split; [reflexivity|apply (agrees (Arm Number ReplaceFirst v) (Some z) 0 0)].
Qed.
Example identical_replacement_invalidates :
  run (lower (Arm OwnedToken ReplaceFirst (Some 5%Z))) never (memory (Some 5%Z) 0 0) =
  Some Wrong.
Proof. reflexivity. Qed.
(* Even an uninitialized inactive field is never read on a miss.
   This execution check goes beyond the padded entry representation. *)
Example inactive_unread :
  let M : store := [Record (Int (Some 0%Z)) (Int None);Int None;Int None] in
  run (lower (Arm OwnedToken ReadFirst None)) never M =
  Some (Done (int_val (-1)) M []).
Proof. reflexivity. Qed.

(* Replacing only the tag is enough to distinguish the proper root
   from an incorrectly narrowed payload loan. *)
Definition tag_write anchor fs := graph
  [Perform (Watch 0 anchor fs) 1;
   Perform (Assign (Owner (field Fst)) (Lit (int_val 0))) 2;ReadNamed 0 Give].
Example tag_protected : run (tag_write x [Snd]) never pair_store = Some Wrong.
Proof. reflexivity. Qed.
Example narrow_anchor_misses_tag :
  run (tag_write (field Snd) []) never pair_store =
    Some (Done (int_val 4) [occupied (Record (int_val 0) (int_val 4))] []).
Proof. reflexivity. Qed.

Theorem live_move : forall f extra name root p,
  Origins.lookup name (Live.active (names_of f)) = Some (Origins.Loan root) ->
  atom_allowed (layout_of f) (protect (effective f) extra) (Move p) = true ->
  overlaps (local (layout_of f) p) root = false.
Proof.
  intros f extra name root p H A.
  pose proof (move_projects _ _ _ A) as W.
  pose proof (Origins.lookup_member _ _ _ H) as M.
  unfold Origins.transfer in W.
  destruct (forallb _ _) eqn:E; [|discriminate].
  rewrite forallb_forall in E. specialize (E _ M).
  simpl in E. now apply negb_true_iff.
Qed.

(* The mut reservation itself conflicts even if the callee does nothing. *)
Definition mut_call (release : bool) := Program
  [(descriptor [(ByMut,pair)] (Owned int_ty),5)]
  (nth_error [Perform (Watch 0 x [Snd]) 1;
    if release then Perform (Touch 0) 2 else Eval (Call 0 [lend]) (Ignore 4);
    Perform (Last 0) 3;Eval (Call 0 [lend]) Give;ReadNamed 0 Give;ret])
  (fun _ => None).
Example mut_conflict : forall Q, ~ certified (mut_call false) Q 0 pair_facts.
Proof.
  intros Q C. assert (M : matches pair_facts pair_store) by (repeat constructor; intros _; eauto).
  apply (graph_safety _ _ _ _ C never 80 pair_store Wrong M). reflexivity.
Qed.
Example mut_after_last : run (mut_call true) never pair_store =
  Some (Done (int_val 7) pair_store []).
Proof. reflexivity. Qed.
