From Core0 Require Import ArgumentThird.
Definition audited :=
  (@Core2Examples.writer_typed, @NestedTake.read_typed, @NestedTake.read_slot,
   owned_operand_typed, nested_change_disjoint, third_outer_typed,
   third_functions_typed, third_outer_inputs, second_writer_inputs,
   second_writer_typed, store_third_typed, third_disjoint_typed,
   third_disjoint_result, third_plan, third_same_root_rejected,
   sequenced_typed, sequenced_result).
Print Assumptions audited.
