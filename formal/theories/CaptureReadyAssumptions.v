From Core0 Require Import CaptureReady.
Definition audited :=
  (forwarded_ready, recheck_inputs, Controls.move_owned,
   Controls.before_borrow, Controls.borrowed_slot_iff).
Print Assumptions audited.
