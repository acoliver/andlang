From Core0 Require Import GraphCheck.
Definition audited :=
  (atom_infer_sound, write_infer_sound, local_access, param_access, sym_atom_sound,
   sym_write_sound, local_stable, validated_function, main_stable, validated_certified,
   Controls.accepted, Controls.certified_graph, Controls.runs, Controls.read_before_write,
   Controls.shared_write, Controls.missing_table, Controls.wrong_final_facts,
   Controls.wrong_result_shape).
Print Assumptions audited.
