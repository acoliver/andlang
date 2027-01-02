import Lean
import Lean.Replay
open Lean Lean.Elab.Command

def main : IO Unit := do
  initSearchPath (← findSysroot)
  let base ← importModules #[{ module := `Std }] {}
  let candidate ← importModules #[{ module := `FieldReservationDelta }] {}
  let mut delta : Lean.HashMap Name ConstantInfo := {}
  for (n, ci) in candidate.constants.toList do
    if base.contains n || ci.isUnsafe || ci.isPartial then continue
    if let .axiomInfo _ := ci then throw (IO.userError s!"local axiom {n}")
    delta := delta.insert n ci
  let checked ← Lean.Environment.replay delta base
  let roots := [`FieldReservationDelta.prefix_self,
    `FieldReservationDelta.whole_comparable,
    `FieldReservationDelta.comparable_symmetry,
    `FieldReservationDelta.sibling_disjoint,
    `FieldReservationDelta.ancestor_comparable,
    `FieldReservationDelta.replacement_whole,
    `FieldReservationDelta.replacement_keeps_ancestor,
    `FieldReservationDelta.replacement_kills_descendant,
    `FieldReservationDelta.replacement_keeps_sibling,
    `FieldReservationDelta.nonfield_keeps,
    `FieldReservationDelta.leading_stops,
    `FieldReservationDelta.held_at_fields,
    `FieldReservationDelta.held_at_other,
    `FieldReservationDelta.held_within_residual,
    `FieldReservationDelta.held_within_disjoint,
    `FieldReservationDelta.held_within_whole,
    `FieldReservationDelta.held_within_other,
    `FieldReservationDelta.read_allowed,
    `FieldReservationDelta.not_reached,
    `FieldReservationDelta.disjoint_allowed,
    `FieldReservationDelta.write_breaks,
    `FieldReservationDelta.move_breaks,
    `FieldReservationDelta.lend_breaks,
    `FieldReservationDelta.abandoned_no_report,
    `FieldReservationDelta.activation_reports]
  let mut state : CollectAxioms.State := {}
  for n in roots do
    let some (.thmInfo _) := checked.find? n | throw (IO.userError s!"missing theorem {n}")
    state := ((CollectAxioms.collect n).run checked).run state |>.2
  for ax in state.axioms do
    unless [`propext, `Classical.choice, `Quot.sound].contains ax do
      throw (IO.userError s!"unexpected assumption {ax}")
  IO.println s!"FieldReservationDelta kernel replay: {delta.size} declarations, {roots.length} roots"
  IO.println s!"Transitive assumptions: {state.axioms}"
