import Lean
import Lean.Replay
open Lean Lean.Elab.Command

def main : IO Unit := do
  initSearchPath (← findSysroot)
  let base ← importModules #[{ module := `Std }] {}
  let candidate ← importModules #[{ module := `ExchangeThreadDelta }] {}
  let mut delta : Lean.HashMap Name ConstantInfo := {}
  for (n, ci) in candidate.constants.toList do
    if base.contains n || ci.isUnsafe || ci.isPartial then continue
    if let .axiomInfo _ := ci then throw (IO.userError s!"local axiom {n}")
    delta := delta.insert n ci
  let checked ← Lean.Environment.replay delta base
  let roots := [`ExchangeThreadDelta.replace_uses_assignment,
    `ExchangeThreadDelta.ordinary_uses_assignment,
    `ExchangeThreadDelta.unrelated_origin_preserved,
    `ExchangeThreadDelta.ordinary_origin_preserved,
    `ExchangeThreadDelta.own_exchange_return,
    `ExchangeThreadDelta.source_parameter_retained,
    `ExchangeThreadDelta.from_parameter_conserves,
    `ExchangeThreadDelta.ordinary_add_marks_lent,
    `ExchangeThreadDelta.exchange_does_not_mark_lent,
    `ExchangeThreadDelta.exchange_preserves_origin,
    `ExchangeThreadDelta.distinct_library_caller_slots,
    `ExchangeThreadDelta.program_caller_slot,
    `ExchangeThreadDelta.library_no_io_flag,
    `ExchangeThreadDelta.library_no_alloc_count,
    `ExchangeThreadDelta.program_alloc_count]
  let mut state : CollectAxioms.State := {}
  for n in roots do
    let some (.thmInfo _) := checked.find? n | throw (IO.userError s!"missing theorem {n}")
    state := ((CollectAxioms.collect n).run checked).run state |>.2
  for ax in state.axioms do
    unless [`propext, `Classical.choice, `Quot.sound].contains ax do
      throw (IO.userError s!"unexpected assumption {ax}")
  IO.println s!"ExchangeThreadDelta kernel replay: {delta.size} declarations, {roots.length} roots"
  IO.println s!"Transitive assumptions: {state.axioms}"
