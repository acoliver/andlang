From Core0 Require Import GraphCall.
Definition audited :=
  (reserve_shift, sym_inputs_sound, arg_atom_sound, frame_stable, validated_fn2,
   validated2_certified, Controls.accepted, Controls.certified_graph, Controls.runs,
   Controls.move_while_lent, Controls.lend_uninitialized, Controls.aliased_exclusive,
   Controls.alias_boundary, Controls.move_boundary, Controls.shared_callee_write).
Print Assumptions audited.
