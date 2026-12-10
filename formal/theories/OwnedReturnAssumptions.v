From Core0 Require Import OwnedReturn.
Definition audited := (pop_exact, typed_delivery, typed_tail_pop,
                       source_accepts, graph_refuses, graph_accepts).
Print Assumptions audited.
