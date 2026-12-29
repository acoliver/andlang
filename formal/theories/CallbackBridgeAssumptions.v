From Core0 Require Import CallbackBridge.
Definition audited :=
  (listed_invocation, decode_invocation, reserve_invocation, typed_invocation,
   passed_invocation, Controls.accepted, Controls.reserved, Controls.site_reached,
   Controls.site_matches, Controls.gather_reached, Controls.blocked, Controls.no_edge,
   Controls.literal_typed_iff).
Print Assumptions audited.
