From Core0 Require Import ArgumentClosure.
Definition audited := (capture_compatibility, alias_at_reservation, dispatch, alias_rejected,
                       separate_result, separate_certified).
Print Assumptions audited.
