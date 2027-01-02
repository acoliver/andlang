import Lean
import Lean.Replay
open Lean Lean.Elab.Command

def main : IO Unit := do
  initSearchPath (← findSysroot)
  let base ← importModules #[{ module := `Std }] {}
  let candidate ← importModules #[{ module := `HeldLoanDelta }] {}
  let mut delta : Lean.HashMap Name ConstantInfo := {}
  for (n, ci) in candidate.constants.toList do
    if base.contains n || ci.isUnsafe || ci.isPartial then continue
    if let .axiomInfo _ := ci then throw (IO.userError s!"local axiom {n}")
    delta := delta.insert n ci
  let checked ← Lean.Environment.replay delta base
  let roots := [`HeldLoanDelta.storage_lends,
    `HeldLoanDelta.generic_lends,
    `HeldLoanDelta.referent_lends,
    `HeldLoanDelta.unrelated_plain_does_not_lend,
    `HeldLoanDelta.reference_overlap,
    `HeldLoanDelta.exact_overlap,
    `HeldLoanDelta.disjoint_overlap,
    `HeldLoanDelta.inexact_unrelated_copy,
    `HeldLoanDelta.unreachable_break,
    `HeldLoanDelta.copy_move_skipped,
    `HeldLoanDelta.new_break,
    `HeldLoanDelta.join_reached_left,
    `HeldLoanDelta.join_reached_right,
    `HeldLoanDelta.join_unreachable,
    `HeldLoanDelta.no_return_no_report,
    `HeldLoanDelta.expired_id_no_report,
    `HeldLoanDelta.reached_broken_reports,
    `HeldLoanDelta.taken_scoped_stored,
    `HeldLoanDelta.borrowed_not_stored,
    `HeldLoanDelta.closure_local_not_carried,
    `HeldLoanDelta.captured_read_carried,
    `HeldLoanDelta.sibling_index_conflict,
    `HeldLoanDelta.receiver_index_exception,
    `HeldLoanDelta.direct_overlap_not_exempt,
    `HeldLoanDelta.mixed_noncopy_moves,
    `HeldLoanDelta.mixed_noncopy_borrows,
    `HeldLoanDelta.copy_mode_allowed]
  let mut state : CollectAxioms.State := {}
  for n in roots do
    let some (.thmInfo _) := checked.find? n | throw (IO.userError s!"missing theorem {n}")
    state := ((CollectAxioms.collect n).run checked).run state |>.2
  for ax in state.axioms do
    unless [`propext, `Classical.choice, `Quot.sound].contains ax do
      throw (IO.userError s!"unexpected assumption {ax}")
  IO.println s!"HeldLoanDelta kernel replay: {delta.size} declarations, {roots.length} roots"
  IO.println s!"Transitive assumptions: {state.axioms}"
