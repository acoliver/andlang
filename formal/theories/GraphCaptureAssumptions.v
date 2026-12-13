From Core0 Require Import GraphCapture.
Definition audited :=
  (validated9_fn, validated9_certified, Controls.closure_accepted, Controls.closure_certified,
   Controls.closure_runs, Controls.closure_boundaries, Controls.closure_needs_slice4b, Controls.capture_order).
Print Assumptions audited.
