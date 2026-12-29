From Core0 Require Import CaptureTyped.
Definition audited :=
  (Controls.owned_typed, Controls.shared_plan, Controls.shared_typed,
   Controls.shared_cannot_clear, Siblings.outer_plan, Siblings.nested_sibling,
   Siblings.nested_overlap_rejected).
Print Assumptions audited.
