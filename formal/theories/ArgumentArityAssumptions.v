From Core0 Require Import ArgumentArity.
Definition audited := (planned_lend, owned_operand_typed, operand_reservation, nested_mut_disjoint,
  shared_writer_any_arity, three_slot_writer, three_slot_reader,
  middle_conflict, middle_disjoint).
Print Assumptions audited.
