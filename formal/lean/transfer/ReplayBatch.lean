import Lean
import Lean.Replay
open Lean
open Lean.Elab.Command

-- Replay the complete imported batch over Std, and require each requested
-- graph verdict/negative-control theorem and its admitted assumptions.
def main (args : List String) : IO Unit := do
  let module :: roots := args | throw (IO.userError "expected module and proof roots")
  if roots.isEmpty then throw (IO.userError "empty proof root list")
  initSearchPath (← findSysroot)
  let base ← importModules #[{ module := `Std }] {}
  let candidate ← importModules #[{ module := module.toName }] {}
  let mut delta : Lean.HashMap Name ConstantInfo := {}
  for (name, ci) in candidate.constants.toList do
    if base.contains name || ci.isUnsafe || ci.isPartial then continue
    if let .axiomInfo _ := ci then throw (IO.userError s!"local axiom {name}")
    delta := delta.insert name ci
  let checked ← Lean.Environment.replay delta base
  let mut state : CollectAxioms.State := {}
  for root in roots do
    let some (.thmInfo _) := checked.find? root.toName | throw (IO.userError s!"missing {root}")
    state := ((CollectAxioms.collect root.toName).run checked).run state |>.2
  for ax in state.axioms do
    unless [`propext,`Classical.choice,`Quot.sound].contains ax do
      throw (IO.userError s!"unexpected assumption {ax}")
  IO.println s!"Kernel replayed {roots.length} proof roots"
