From Core0 Require Import CallEntry.
Definition audited :=
  (reserve_pair, resume_pair, activate_pair, gather_pair, failure_iff,
   Cases.exact_index, Cases.intact, Cases.stale, Cases.wrong_channel).
Print Assumptions audited.
