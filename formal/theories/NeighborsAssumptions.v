From Core0 Require Import Neighbors.
Definition audited := (ClosureCases.gap_obligations, legal_neighbors, copy_preserved, break_preserved, fall_preserved).
Print Assumptions audited.
