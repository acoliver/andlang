From Core0 Require Import ViewReturn.
Definition audited :=
  (unwind_empty, project_pair, view_agreement, typed_resume,
   Cases.survives, Cases.callee_only, Cases.missing_other_origin, Cases.extra_cleanup).
Print Assumptions audited.
