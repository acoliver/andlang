From Core0 Require Import GraphLoop.
Definition audited :=
  (unwind_pop, end_child7, ob_unwind, ob_jobs, ob_at, frame7_stable, validated7_fn, validated7_certified,
   (Controls.loop_accepted, Controls.loop_certified, Controls.loop_runs, Controls.loop_needs_jobs,
    Controls.retire_boundary, Controls.retire_runs, Controls.job_boundary, Controls.perform_runs)).
Print Assumptions audited.
