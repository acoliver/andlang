From Core0 Require Import CaptureSuffix.
Definition audited :=
  (lend_cons, lend_prefix, forward_arguments, forwarded_call_iff,
   Controls.checked, Controls.literal_plan, Controls.mixed_call, Controls.wrong_literal).
Print Assumptions audited.
