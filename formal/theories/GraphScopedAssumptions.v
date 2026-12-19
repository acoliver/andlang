From Core0 Require Import GraphScoped.
Definition audited :=
  (scoped_cont_in, append_payload, scoped_back_single, scoped_back_frame, scoped_access, scoped_move,
   Controls.accepts, Controls.cannot_mix_rows, Controls.needs_initialized_result,
   Controls.restricted, Controls.handoff, Controls.malformed, Controls.exclusion,
   Controls.checked_frame, Controls.delegated).
Print Assumptions audited.
