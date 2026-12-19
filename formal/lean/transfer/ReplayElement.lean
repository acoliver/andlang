import Lean
import Lean.Replay
open Lean
open Lean.Elab.Command

-- Replay one generated graph in isolation, including the validator.
def main (args : List String) : IO Unit := do
  let graph :: expected :: extra := args | throw (IO.userError "expected graph module and verdict")
  initSearchPath (← findSysroot)
  let base ← importModules #[{ module := `Std }] {}
  let candidate ← importModules #[{ module := graph.toName }] {}
  let mut delta : Lean.HashMap Name ConstantInfo := {}
  for (name, ci) in candidate.constants.toList do
    if base.contains name || ci.isUnsafe || ci.isPartial then continue
    if let .axiomInfo _ := ci then throw (IO.userError s!"local axiom {name}")
    delta := delta.insert name ci
  let checked ← Lean.Environment.replay delta base
  let verdictOnly := extra == ["verdict-only"]
  if verdictOnly && candidate.contains `location then
    throw (IO.userError "cannot skip a declared location control")
  let roots := if expected == "false" && !verdictOnly then [`verdict, `location, `wrongPC] else [`verdict]
  let extra := if verdictOnly then [] else extra
  for root in roots ++ extra.map String.toName do
    let some (.thmInfo _) := checked.find? root | throw (IO.userError s!"missing {root}")
    let state := ((CollectAxioms.collect root).run checked).run ({} : CollectAxioms.State)
    for ax in state.2.axioms do
      unless [`propext, `Classical.choice, `Quot.sound].contains ax do
        throw (IO.userError s!"unexpected assumption {ax}")
