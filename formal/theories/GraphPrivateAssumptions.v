From Core0 Require Import GraphPrivate.
Definition audited :=
  (dec_job, unwind_pop8, end_child8, call_reserve8, ob_unwind8, ob_jobs8, view_back8,
   ob_compute8, ob_deliverI, ob_select, ob_gather8, ob_gatherV8, ob_at8, frame8_stable).
Print Assumptions audited.
