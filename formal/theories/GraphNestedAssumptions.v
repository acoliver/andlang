From Core0 Require Import GraphNested.
Definition audited :=
  (reserve_protect, inputs_protect, scopeL_layers, nested_reserve, nested_inputs, nested_atom,
   frame4_stable, validated4_fn, validated4_certified, Controls.accepted,
   Controls.certified_graph, Controls.runs, Controls.pending_boundary, Controls.needs_nesting).
Print Assumptions audited.
