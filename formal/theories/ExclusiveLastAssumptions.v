From Core0 Require Import ExclusiveLast Selection.
Definition audited := (selection_for, extract_exact, owner_excluded, private_exclusion,
  indexed_checks, writes_selected, indexed_conflict, two_disjoint, duplicate_key,
  competing, premature, delayed, still_exclusive, reused, reuse_checks).
Print Assumptions audited.
