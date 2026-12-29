From Core0 Require Import CaptureGrants.
Definition audited :=
  (reserved_lend, install_prefix, lookup_prefix, receiver_slot, reborrow_path,
   forwarded_grant, Controls.offset_and_ancestry, Controls.pending_blocks_forwarding,
   Controls.first_exclusive).
Print Assumptions audited.
