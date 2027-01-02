import Std

namespace VarBorrowerDelta

/-- Membership for one resolved loan at one change span. This forgets
    identity, place projections, other loans and the full flow graph. -/
def snapshot (prior reached current : Bool) : Bool :=
  prior || (reached && current)

def replaceLoan (_old incoming : Bool) : Bool := incoming

/-- Whole replacement kills the backward live use of the old binding.
    A store through a projection does not kill that use. -/
def liveBeforeStore (whole varBorrower liveAfter : Bool) : Bool :=
  liveAfter && !(whole && varBorrower)

/-- The projected-place guard assumes an already resolved overlapping place.
    A destination's own authorized loan is excluded by the caller. -/
def partialConflict (live overlaps frees exact : Bool) : Bool :=
  live && overlaps && (frees || exact)

theorem unreachable_snapshot (prior current : Bool) :
    snapshot prior false current = prior := by
  cases prior <;> cases current <;> rfl

theorem snapshot_retains_prior (reached current : Bool) :
    snapshot true reached current = true := by
  cases reached <;> cases current <;> rfl

theorem snapshot_records_reached (prior : Bool) :
    snapshot prior true true = true := by
  cases prior <;> rfl

theorem replacement_uses_new (old incoming : Bool) :
    replaceLoan old incoming = incoming := rfl

theorem replacement_kills_old_live (liveAfter : Bool) :
    liveBeforeStore true true liveAfter = false := by
  cases liveAfter <;> rfl

theorem projection_preserves_live (varBorrower liveAfter : Bool) :
    liveBeforeStore false varBorrower liveAfter = liveAfter := by
  cases varBorrower <;> cases liveAfter <;> rfl

theorem ordinary_store_preserves_live (whole liveAfter : Bool) :
    liveBeforeStore whole false liveAfter = liveAfter := by
  cases whole <;> cases liveAfter <;> rfl

theorem live_exact_overlap (frees : Bool) :
    partialConflict true true frees true = true := by
  cases frees <;> rfl

theorem live_inexact_free_overlap :
    partialConflict true true true false = true := rfl

theorem live_inexact_nonfree_overlap :
    partialConflict true true false false = false := rfl

theorem dead_loan_no_conflict (overlaps frees exact : Bool) :
    partialConflict false overlaps frees exact = false := by
  cases overlaps <;> cases frees <;> cases exact <;> rfl

theorem disjoint_no_conflict (live frees exact : Bool) :
    partialConflict live false frees exact = false := by
  cases live <;> cases frees <;> cases exact <;> rfl

end VarBorrowerDelta
