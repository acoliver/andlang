From Core0 Require Import Exit.
Definition audited := (@exit_safety, @exits_exact, @no_iteration, @route_exact).
Print Assumptions audited.
