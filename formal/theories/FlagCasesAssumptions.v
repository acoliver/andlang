From Core0 Require Import FlagCases.
Definition audited := (Flags.step, Flags.prefixes, hooked_closed, checked_runs, moved_skips_hook, retained_runs_hook, retained_can_abort, half_rejected).
Print Assumptions audited.
