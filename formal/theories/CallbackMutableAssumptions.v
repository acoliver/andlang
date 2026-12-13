From Core0 Require Import CallbackMutable.
Definition audited :=
  (callback_mut_receiver_inputs, target_inputs, argument_slots, callback_mut_receiver,
   snapshot_target, capture_target, target_library, both_sites, results,
   upgrade_rejected, private_slot_rejected).
Print Assumptions audited.
