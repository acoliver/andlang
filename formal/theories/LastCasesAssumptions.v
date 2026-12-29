From Core0 Require Import LastCases.
Definition audited := (Live.erased_last, Live.mask_exact, write_projects, move_projects, read_projects, last_use_checks, forged_last, reassignment_bad, saved_fall_bad, saved_break_bad, one_arm_bad, cannot_delegate_writer, discriminant, indexed_sibling, owned_exit_checks).
Print Assumptions audited.
