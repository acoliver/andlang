From Stdlib Require Import List Arith.
From Core0 Require Import Syntax Memory Typing Effects CallGraph CallCases Modular Modules.
From Core0 Require Core1 Core2.
Import ListNotations Core1 Core2 Effects CallGraph.

(* Keep the call sites, descriptor and entry address. Remove only the
   instruction at the callee entry. *)
Definition missing_body := Program (functions recursive)
  (fun pc => if Nat.eqb pc 2 then None else code recursive pc)
  (receive recursive).

Example caller_still_proved : proves missing_body simple output root (start 0) [].
Proof.
  straight 30. parts. enter. lit (@nil (tree bit)) (@nil (tree bit)). parts. push. resume.
  parts. enter. lit (@nil (tree bit)) (@nil (tree bit)). parts. push. resume.
  parts. split; reflexivity.
Unshelve. all: reflexivity.
Qed.

Example missing_entry_unprovable : ~ function_ok missing_body simple unary 2.
Proof.
  intro H.
  pose (saved_caller := Saved (here (start 0)) unary [None] (Ignore 1)).
  destruct (H [] empty_scope [None] saved_caller []
    (conj eq_refl (conj eq_refl eq_refl))
    (inputs [] []) eq_refl eq_refl Logic.I) as [L [AtEntry Stable]].
  exact (Stable _ _ AtEntry).
Qed.

Example incomplete_library : ~ library missing_body simple.
Proof.
  intro H. apply missing_entry_unprovable. apply H. now left.
Qed.

Example reaches_missing_entry : run missing_body never [] = Some Wrong.
Proof. reflexivity. Qed.

Example missing_body_has_no_certificate :
  forall post, ~ certified missing_body post 0 [].
Proof.
  intros post Certificate.
  eapply (graph_safety _ _ _ _ Certificate never 80 [] Wrong).
  - constructor.
  - exact reaches_missing_entry.
Qed.
