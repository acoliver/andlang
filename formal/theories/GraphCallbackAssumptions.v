From Core0 Require Import GraphCallback.
Definition audited := (@formals_eqb_spec, @owned_eqb_spec, @free_same, @free_conts, @deliver_rel,
  @plain_top, @compute_rel, @gather_rel, @inputs_sig, @lift_push, @lift, @inst_fun, @node_conts, @at_rel).
Print Assumptions audited.
