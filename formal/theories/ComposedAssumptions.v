From Core0 Require Import Composed.
Definition audited := (progress_preservation, composed_safety, abort_exact, observed_safe, Examples.every_input, Examples.cannot_certify, Examples.cannot_hide_return, Examples.stale_has_no_typing).
Print Assumptions audited.
