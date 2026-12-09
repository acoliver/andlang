From Core0 Require Import DropCases.
Definition audited := (Effects.clear_sound, Lifetime.plan_exact, Lifetime.drain_exact, Lifetime.ordered_step, Lifetime.all_prefixes, Lifetime.plain_lift, Lifetime.finite_closed, block_safe, replacement_order, failed_hook_no_install, skip_moved, pop_after_defer).
Print Assumptions audited.
