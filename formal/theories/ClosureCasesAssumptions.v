From Core0 Require Import ClosureCases.
Definition audited := (private_names, no_escape, restore_keeps_names, twice_checks, unused_bad, owner_conflict, ambient_fallthrough, closure_lie, through_closure, gap_obligations, combined_checks, combined_order).
Print Assumptions audited.
