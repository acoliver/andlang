From Core0 Require Import ArgumentLoan.
Definition audited :=
  (argument_protected, Core2Examples.defs_typed, shared_then_read, copy_then_write,
   shared_then_write_rejected, disjoint_move, shared_then_move_rejected, copy_result).
Print Assumptions audited.
