From Core0 Require Import GraphView.
Definition audited :=
  (selectorb_spec, valid_originb_spec, paths_of_complete, origin_locks_real, view_back, callee_view,
   frame6_stable, validated6_fn, validated6_certified,
   (Controls.accepted, Controls.certified_graph, Controls.runs, Controls.view_boundary,
    Controls.every_selection, Controls.needs_views)).
Print Assumptions audited.
