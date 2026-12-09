From Core0 Require Import Selection.
Definition audited := (selection_exact, first_checks, indexed_bad, selects_second, at_length, malformed_signed, converted_max).
Print Assumptions audited.
