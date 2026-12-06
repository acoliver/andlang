From Stdlib Require Import List ZArith.
From Core0 Require Import Syntax Memory Semantics Typing Soundness.
Import ListNotations.

Definition s : place := (0, []).
Definition w : place := (1, []).
Definition head_field : place := (0, [Fst]).
Definition tail_field : place := (0, [Snd]).
Definition buffer (x y : Z) : value := Record (int_val x) (int_val y).
Definition clear_s := Assign (Owner s) (Lit (buffer 0 0)).
Definition view_read := CopyInt (Via 0 [Fst]).
Definition entry (w_ready : bool) : facts := [Record (Int true) (Int true); Int w_ready].
Definition entry_store : store := [occupied (buffer 7 8); Int None].

(* #16: `var w; w = s.as_str(); s.clear(); println(w)`.
   A value-position view is explicitly rejected; it cannot enter an owner slot. *)
Definition issue16_reassign :=
  Seq (Assign (Owner w) (ViewAsValue s)) (Seq clear_s (Eval (CopyInt (Owner w)))).

Example issue16_reassign_not_typable : forall F G,
    ~ stmt_type [] F issue16_reassign G.
Proof.
  intros F G T. unfold issue16_reassign in T. inversion T; subst.
  match goal with H : stmt_type _ _ (Assign _ (ViewAsValue _)) _ |- _ =>
    inversion H; subst
  end.
  match goal with H : expr_type _ _ (ViewAsValue _) _ _ |- _ => inversion H end.
Qed.

Lemma conflicting_owner_assignment : forall L F p e G,
    clear_of Change p L = false -> ~ stmt_type L F (Assign (Owner p) e) G.
Proof.
  intros L F p e G Blocked T. inversion T; subst.
  match goal with H : resolve L Change (Owner p) = _ |- _ =>
    cbn [resolve] in H; rewrite Blocked in H; discriminate H
  end.
Qed.

(* Even keeping the would-be stored view as a lexical loan instead of trying
   to store it, mutation before the last read is still rejected. *)
Definition issue16_lexical := Borrow Shared s (Seq clear_s (Eval view_read)).

Example issue16_lexical_not_typable : forall F G,
    ~ stmt_type [] F issue16_lexical G.
Proof.
  intros F G T. unfold issue16_lexical in T. inversion T; subst.
  match goal with H : stmt_type _ _ (Seq _ _) _ |- _ => inversion H; subst end.
  unfold clear_s in *. eapply (conflicting_owner_assignment [(Shared, s)] _ s); [reflexivity|eassumption].
Qed.

(* #15: a view stays live across control flow. Replacing the whole buffer
   inside a branch stands for reallocation; using the view stands for printing.
   Neither arm may forget the surrounding loan. *)
Definition issue15_branch :=
  Borrow Shared s (Seq (If (Lit (int_val 1)) clear_s Skip) (Eval view_read)).

Example issue15_branch_not_typable : forall F G,
    ~ stmt_type [] F issue15_branch G.
Proof.
  intros F G T. unfold issue15_branch in T. inversion T; subst.
  match goal with H : stmt_type _ _ (Seq _ _) _ |- _ => inversion H; subst end.
  match goal with H : stmt_type _ _ (If _ _ _) _ |- _ => inversion H; subst end.
  unfold clear_s in *. eapply (conflicting_owner_assignment [(Shared, s)] _ s); [reflexivity|eassumption].
Qed.

Lemma owner_ready : forall b, place_ready (entry b) s.
Proof. intros; eexists; split; [reflexivity|split; reflexivity]. Qed.

Lemma read_view_type : forall b,
    expr_type [(Shared, s)] (entry b) view_read int_ty (entry b).
Proof.
  intro b. eapply TyCopyInt with (p := head_field) (base := Some s).
  - reflexivity.
  - apply owner_ready.
  - reflexivity.
Qed.

Lemma clear_type : forall b, stmt_type [] (entry b) clear_s (entry b).
Proof.
  intro b. eapply TyAssign with (p := s) (base := None).
  - apply TyLiteral.
  - reflexivity.
  - exact I.
  - reflexivity.
  - reflexivity.
  - reflexivity.
Qed.

Lemma forgets_refl : forall F, forgets F F.
Proof.
  intro F. unfold forgets, mem_rel. induction F as [|t F IH]; constructor; auto.
  induction t; constructor; auto.
Qed.

(* #16 counterpart: store an owned snapshot, not the borrowed view. *)
Definition issue16_snapshot :=
  Seq (Borrow Shared s (Assign (Owner w) view_read))
      (Seq clear_s (Eval (CopyInt (Owner w)))).

Example issue16_snapshot_typable : stmt_type [] (entry false) issue16_snapshot (entry true).
Proof.
  unfold issue16_snapshot. eapply TySeq with (G := entry true).
  - eapply TyBorrow; [reflexivity|apply owner_ready|].
    eapply TyAssign with (p := w) (base := None).
    + apply read_view_type.
    + reflexivity.
    + exact I.
    + reflexivity.
    + reflexivity.
    + reflexivity.
  - eapply TySeq; [apply clear_type|].
    eapply TyEval, TyCopyInt with (p := w) (base := None); [reflexivity|exact I|reflexivity].
Qed.

(* #15 counterpart: branch and use the view, then mutate outside its scope. *)
Definition issue15_scoped :=
  Seq (Borrow Shared s (If (Lit (int_val 1)) (Eval view_read) Skip)) clear_s.

Example issue15_scoped_typable : stmt_type [] (entry false) issue15_scoped (entry false).
Proof.
  unfold issue15_scoped. eapply TySeq with (G := entry false).
  - eapply TyBorrow; [reflexivity|apply owner_ready|].
    eapply TyIf with (Y := entry false) (N := entry false).
    + apply TyLiteral.
    + eapply TyEval, read_view_type.
    + apply TySkip.
    + apply forgets_refl.
    + apply forgets_refl.
  - apply clear_type.
Qed.

Example issue16_snapshot_starts_well_typed : well_typed (start entry_store issue16_snapshot).
Proof.
  exists (entry false), (entry true). repeat split.
  - constructor.
    + exact (filled_matches (buffer 7 8)).
    + constructor; [constructor; discriminate|constructor].
  - exact issue16_snapshot_typable.
  - apply TyStop.
Qed.

Definition hole : facts := [Record (Int false) (Int true); Int false].

(* Partial move leaves the sibling usable. Reassigning the hole restores
   the ability to move the whole record. *)
Example partial_move_repair_typable :
    stmt_type [] (entry false)
      (Seq (Eval (Move head_field))
        (Seq (Eval (CopyInt (Owner tail_field)))
          (Seq (Assign (Owner head_field) (Lit (int_val 9))) (Eval (Move s)))))
      [Record (Int false) (Int false); Int false].
Proof.
  eapply TySeq with (G := hole).
  - eapply TyEval, TyMove with (t := Int true); reflexivity.
  - eapply TySeq with (G := hole).
    + eapply TyEval, TyCopyInt with (p := tail_field) (base := None);
        [reflexivity|exact I|reflexivity].
    + eapply TySeq with (G := entry false).
      * eapply TyAssign with (p := head_field) (base := None);
          [apply TyLiteral|reflexivity|exact I|reflexivity|reflexivity|reflexivity].
      * eapply TyEval, TyMove with (t := Record (Int true) (Int true));
          [reflexivity|reflexivity|split; reflexivity|reflexivity].
Qed.

Example partial_move_read_is_wrong :
    advance (start [Record (Int None) (Int (Some 8%Z)); Int None]
                     (Eval (CopyInt (Owner head_field)))) = Wrong.
Proof. reflexivity. Qed.

Example expired_loan_is_wrong :
    advance (start entry_store (Eval view_read)) = Wrong.
Proof. reflexivity. Qed.

Example uninitialized_anchor_is_wrong :
    advance (Run [Record (Int None) (Int (Some 8%Z)); Int None]
              [(Shared, s)] (Eval (CopyInt (Via 0 [Snd]))) [EndLoan]) = Wrong.
Proof. reflexivity. Qed.

Example conflicting_write_is_wrong :
    advance (Run entry_store [(Shared, s)] clear_s [EndLoan]) = Wrong.
Proof. reflexivity. Qed.

(* Two sibling exclusive loans coexist; index 1 selects the outer loan. *)
Example write_through_disjoint_exclusive_loans :
    stmt_type [] (entry false)
      (Borrow Exclusive head_field
        (Borrow Exclusive tail_field
          (Assign (Via 1 []) (CopyInt (Via 0 []))))) (entry false).
Proof.
  eapply TyBorrow; [reflexivity|eexists; split; reflexivity|].
  eapply TyBorrow; [reflexivity|eexists; split; reflexivity|].
  eapply TyAssign with (p := head_field) (base := Some head_field).
  - eapply TyCopyInt with (p := tail_field) (base := Some tail_field);
      [reflexivity|eexists; split; reflexivity|reflexivity].
  - reflexivity.
  - eexists; split; reflexivity.
  - reflexivity.
  - reflexivity.
  - reflexivity.
Qed.

Example overlapping_shared_loans_coexist :
    stmt_type [] (entry false)
      (Borrow Shared s (Borrow Shared head_field (Eval (CopyInt (Via 1 [Fst])))))
      (entry false).
Proof.
  eapply TyBorrow; [reflexivity|apply owner_ready|].
  eapply TyBorrow; [reflexivity|eexists; split; reflexivity|].
  eapply TyEval, TyCopyInt with (p := head_field) (base := Some s);
    [reflexivity|apply owner_ready|reflexivity].
Qed.

(* The header keeps its initialization fact on a back edge; the guard is
   read again, so this loop executes at most once. *)
Example while_rechecks_guard :
    stmt_type [] (entry true)
      (While (CopyInt (Owner w)) (Assign (Owner w) (Lit (int_val 0)))) (entry true).
Proof.
  eapply TyWhile with (B := entry true).
  - eapply TyCopyInt with (p := w) (base := None); [reflexivity|exact I|reflexivity].
  - eapply TyAssign with (p := w) (base := None);
      [apply TyLiteral|reflexivity|exact I|reflexivity|reflexivity|reflexivity].
  - apply forgets_refl.
Qed.
