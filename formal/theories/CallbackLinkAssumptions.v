From Core0 Require Import Callbacks CallbackLink.
Definition audited :=
  (receiver_closed, forwarded, no_private_operand, callback_edge,
   captured_checks, writes_capture, different_target, hidden_capture,
   hidden_argument, missing_successor, invented_continuation,
   no_ambient_callback, cannot_upgrade_capture, cannot_capture_live_owner,
   callback_abort, comparator, receiver, linked_comparator, comparison_result).
Print Assumptions audited.
