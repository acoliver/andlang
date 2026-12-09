From Core0 Require Import PatternLowering.
Definition audited :=
  (agrees, live_root, live_move, legal_checks, conflict_excludes_every_post,
   exact_acceptance, wrong_kind_is_observable, identical_replacement_invalidates,
   inactive_unread, tag_protected, narrow_anchor_misses_tag, mut_conflict, mut_after_last).
Print Assumptions audited.
