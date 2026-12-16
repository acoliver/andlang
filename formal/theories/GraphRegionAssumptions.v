From Core0 Require Import GraphRegion.
Definition audited :=
  (frame5_stable, validated5_fn, validated5_certified,
   (Controls.accepted, Controls.certified_graph, Controls.runs, Controls.borrow_boundary,
    Controls.levels_checked, Controls.needs_regions)).
Print Assumptions audited.
