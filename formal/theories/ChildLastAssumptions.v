From Core0 Require Import ChildLast.
Definition audited :=
  (release_fresh, dead_name, parent_exact, agrees, accepted, rejected,
   live_retirement, released_retirement, retirement_checks,
   projected_write_blocked, projected_write_restored, projected_pair,
   stale_child, pending_cleanup, certificate_iff).
Print Assumptions audited.
