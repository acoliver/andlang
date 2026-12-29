From Core0 Require Import GraphForward.
Definition audited :=
  (reserve_disjoint, compat_real, reserve_real, sym_inputs2_sound, arg_atom2_sound,
   frame3_stable, validated3_fn, validated3_certified, Controls.accepted,
   Controls.certified_graph, Controls.runs, Controls.alias_boundary,
   Controls.upgrade_boundary, Controls.caller_alias).
Print Assumptions audited.
