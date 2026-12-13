From Core0 Require Import ChildCleanup.
Definition audited :=
  (queued_child, drain_job, restore_parent, child_cleanup_certified,
   observe_hook, child_cleanup_outcomes, early_site,
   early_child_release_uncertified, release_boundary).
Print Assumptions audited.
