From Core0 Require Import NestedTake.
Definition audited :=
  (functions_typed, different_root_typed, same_root_rejected, different_root_result).
Print Assumptions audited.
