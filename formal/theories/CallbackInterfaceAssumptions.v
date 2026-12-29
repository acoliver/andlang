From Core0 Require Import CallbackInterface.
Definition audited :=
  (callback_inputs, callback_nested_inputs, callback_receiver,
   read_target, literal_target, target_library, both_sites, results, upgrade_rejected).
Print Assumptions audited.
