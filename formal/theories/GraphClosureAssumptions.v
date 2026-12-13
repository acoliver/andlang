From Core0 Require Import GraphClosure.
Definition audited :=
  (obligation_mono, closure_parts, ob_rest, ob_jobsc, ob_inst, ob_val, ob_cap, ob_clo,
   frame9_stable).
Print Assumptions audited.
