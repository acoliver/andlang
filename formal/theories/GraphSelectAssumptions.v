From Core0 Require Import GraphSelect.
Definition audited :=
  (validated8_fn, validated8_certified, Controls.shared_accepted, Controls.shared_certified,
   Controls.shared_runs, Controls.shared_late_rejected, Controls.shared_late_runs,
   Controls.shared_late_uncertified, Controls.shared_needs_names, Controls.private_accepted,
   Controls.private_certified, Controls.private_runs, Controls.private_direct_rejected,
   Controls.private_direct_runs, Controls.index_bounds, Controls.shared_protects,
   Controls.index_needs_slice4).
Print Assumptions audited.
