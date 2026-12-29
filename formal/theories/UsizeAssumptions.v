From Core0 Require Import Usize.
Definition audited := (bounds_iff, Selection.selection_exact, Selection.malformed_signed, Selection.converted_max).
Print Assumptions audited.
