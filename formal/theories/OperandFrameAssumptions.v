From Core0 Require Import OperandFrame.
Definition audited :=
  (other_fields, replace_frame, put_frame, atom_frame, operands_preserve,
   activation_inputs, typed_owned_call).
Print Assumptions audited.
