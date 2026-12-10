From Core0 Require Import MissingBody.
Definition audited :=
  (caller_still_proved, missing_entry_unprovable, incomplete_library,
   reaches_missing_entry, missing_body_has_no_certificate).
Print Assumptions audited.
