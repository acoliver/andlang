From Core0 Require Import GraphWatch.
Definition audited := (Controls.named_is_the_parameter_part, Controls.accepted, Controls.certified_good,
  Controls.runs, Controls.late_rejected, Controls.late_runs, Controls.stale_rejected, Controls.stale_runs).
Print Assumptions audited.
