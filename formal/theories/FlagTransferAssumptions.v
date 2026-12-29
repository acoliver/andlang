From Core0 Require Import FlagLink FlagTransfer.
Definition audited :=
  (FlagLink.link_closed, FlagLink.link, FlagLink.straight,
   callee, caller_proof, linked_flags, safe_prefix, once, abort, cannot_weaken).
Print Assumptions audited.
