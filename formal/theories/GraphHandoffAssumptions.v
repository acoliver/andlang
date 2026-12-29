From Core0 Require Import GraphHandoff.
Print Assumptions validated11_certified.
Print Assumptions validate11_conservative.
Definition audited := (@callee_scoped, @frame11_stable, @frame11_fn, @validated11_fn, @inv11_shape,
  @lifted_stable11, @validated11_fn_cb, Controls.accepted, Controls.certified_good, Controls.runs,
  Controls.after_end, Controls.escape, Controls.frozen_inside, Controls.two_origins,
  Controls.rejected, Controls.frozen).
Print Assumptions audited.
