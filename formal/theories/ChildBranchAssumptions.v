From Core0 Require Import ChildBranch.
Definition audited :=
  (branch_certified, outcomes, integer_matches, releases_required,
   certificate_iff_both, join_write).
Print Assumptions audited.
