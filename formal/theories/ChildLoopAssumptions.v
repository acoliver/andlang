From Core0 Require Import ChildLoop.
Definition audited :=
  (loop_inputs, child_loop_body, loop_slots, child_loop_certified,
   zero_exit, zero_parent_exit, loop_certificate_iff, enter_header,
   one_back_edge, prefix_append, repeat_header, header_reachable).
Print Assumptions audited.
