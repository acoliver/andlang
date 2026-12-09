From Core0 Require Import OriginOrder.
Definition audited := (reflexive, transitive, monotone, compressed, Cases.no_common_state).
Print Assumptions audited.
