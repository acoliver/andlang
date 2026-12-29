From Core0 Require Import ReflectCore.
Definition audited := (reflect_run, exact_outcomes, no_terminal, spin_lower, spin_forever).
Print Assumptions audited.
