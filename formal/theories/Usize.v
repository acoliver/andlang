From Stdlib Require Import List ZArith.
From Core0 Require Import Syntax Effects CallGraph Selection.
From Core0 Require Panics.
Import Effects CallGraph.
Theorem bounds_iff : forall n p i q t go,
  select n p i q t go = Panic (Panics.BadIndex i (length (elements t))) <->
  (N.of_nat (length (elements t)) <= i)%N.
Proof.
  intros. unfold select, select_with. destruct (N.ltb_spec i (N.of_nat (length (elements t)))) as [l|ge].
  - split.
    + destruct (nth_error _ _); discriminate.
    + intros H. exfalso. now apply (N.lt_irrefl i), (N.lt_le_trans _ _ _ l H).
  - split; auto.
Qed.
