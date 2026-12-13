From Core0 Require Import NestedLoans.
Definition audited :=
  (reaches_continuation, checked_operand, checked_descendant, descendant_compatible,
   ThreeSlots.no_table, ThreeSlots.same_root, ThreeSlots.disjoint_operand,
   ThreeSlots.accepted, ThreeSlots.safe, ThreeSlots.result).
Print Assumptions audited.
