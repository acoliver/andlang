From Core0 Require Import GraphJobs.
Definition audited :=
  (frame7_cons, eff7, value_eqb_spec, job_eqb_spec, present7_in, jobs_ok_cons, sauth_owner,
   retire_sound, view_back7).
Print Assumptions audited.
