From Core0 Require Import GraphApply.
Definition audited := (@inv9_shape, @step_rel, @lifted_stable, @frame9_fn, @validated10_fn,
  @validated10_certified, Controls.callback_accepted, Controls.callback_certified,
  Controls.callback_runs, Controls.callback_boundaries, Controls.callback_needs_slice4c).
Print Assumptions audited.
