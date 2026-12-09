From Core0 Require Import Adequacy.
Definition audited :=
  (@Finite.exact, @Finite.forbidden_exact, @Finite.clean_exact,
   Debit.implementation, Debit.refinement, Debit.good_body_weak_summary,
   Debit.unique, Debit.direct, Debit.alternate, Lease.conditional,
   Caller.filtered, Interleaving.cyclic_order).
Print Assumptions audited.
