import VarBorrowerDelta
open VarBorrowerDelta

example (prior current : Bool) : snapshot prior false current = prior :=
  unreachable_snapshot prior current
example (reached current : Bool) : snapshot true reached current = true :=
  snapshot_retains_prior reached current
example (prior : Bool) : snapshot prior true true = true := snapshot_records_reached prior
example (old incoming : Bool) : replaceLoan old incoming = incoming :=
  replacement_uses_new old incoming
example (liveAfter : Bool) : liveBeforeStore true true liveAfter = false :=
  replacement_kills_old_live liveAfter
example (varBorrower liveAfter : Bool) :
    liveBeforeStore false varBorrower liveAfter = liveAfter :=
  projection_preserves_live varBorrower liveAfter
example (whole liveAfter : Bool) : liveBeforeStore whole false liveAfter = liveAfter :=
  ordinary_store_preserves_live whole liveAfter
example (frees : Bool) : partialConflict true true frees true = true :=
  live_exact_overlap frees
example : partialConflict true true true false = true := live_inexact_free_overlap
example : partialConflict true true false false = false := live_inexact_nonfree_overlap
example (overlaps frees exact : Bool) : partialConflict false overlaps frees exact = false :=
  dead_loan_no_conflict overlaps frees exact
example (live frees exact : Bool) : partialConflict live false frees exact = false :=
  disjoint_no_conflict live frees exact
