From Core0 Require Import HookBoundary.
Definition audited :=
  (both, ordinary, same_result, whole_allowed, field_blocked, plain_field,
   no_hook_certificate, ordinary_pop, half_forbidden).
Print Assumptions audited.
