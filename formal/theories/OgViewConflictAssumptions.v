From Core0 Require Import OgViewConflict.
Definition audited := (first_frame, reassign_write, alias_write, field_write,
  payload_write, arm_write, pattern_write).
Print Assumptions audited.
