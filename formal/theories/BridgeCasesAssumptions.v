From Core0 Require Import LowerCore CoreBridge BridgeCases.
Definition audited :=
  (built, layout_ok, backward, simulate, preserve_failure, preserve_store, source_safety,
   unsupported_call, unsupported_view, empty_loop_back_edge, emitted, positive_run,
   negative_run, graph_result, no_bad_certificate, bad_is_translated, certified_target,
   safe_original).
Print Assumptions audited.
