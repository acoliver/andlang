import Lean
import Lean.Replay

open Lean Lean.Elab.Command

-- The reconstructed selector is independent of the proof and its source pins.
def stepType (charged : Bool) : Expr :=
  mkApp (mkConst `Batch.Step) (mkConst (if charged then `Bool.true else `Bool.false))

def main (args : List String) : IO UInt32 := do
  let [update, identity, submitted] := args | throw (IO.userError "expected a decoded update and two identities")
  unless update == "charged" || update == "waived" do throw (IO.userError "unknown update")
  initSearchPath (← findSysroot)
  let base ← importModules #[{ module := `Std }] {}
  let candidate ← importModules #[{ module := `Proofs }] {}
  let mut delta : Lean.HashMap Name ConstantInfo := {}
  for (n, ci) in candidate.constants.toList do
    if base.contains n || ci.isUnsafe || ci.isPartial then continue
    delta := delta.insert n ci
  let checked ← Lean.Environment.replay delta base
  let roots := [(`Batch.extendSum, mkConst `Batch.Extend), (`Batch.initHeader, mkConst `Batch.Init),
                (`Batch.leave, mkConst `Batch.Exit), (`Batch.law, mkConst `Batch.Settle),
                (`Batch.visits, mkConst `Batch.Visits),
                (`Batch.missingFee, mkApp (mkConst `Not) (stepType false)),
                (`Batch.preserve, stepType true)]
  let mut state : CollectAxioms.State := {}
  for (name, expected) in roots do
    let some (.thmInfo thm) := checked.find? name | throw (IO.userError s!"missing {name}")
    unless thm.type == expected do throw (IO.userError s!"incorrect proof type: {name}")
    state := ((CollectAxioms.collect name).run checked).run state |>.2
    IO.println s!"replayed {name}"
  for ax in state.axioms do
    unless [`propext, `Classical.choice, `Quot.sound].contains ax do
      throw (IO.userError s!"unexpected assumption: {ax}")
    IO.println s!"kernel dependency: {ax}"
  let some (.thmInfo proof) := checked.find? `Batch.preserve | throw (IO.userError "missing step")
  let matchesGoal := proof.type == stepType (update == "charged")
  IO.println "open: front; payment bounds; immutable slice reads agree with entry snapshot"
  IO.println "trusted: checked Core, decoder and model of checked arithmetic and control flow"
  if !matchesGoal then
    IO.println "preserve: expected Step false, supplied Step true; missingFee proves ¬ Step false"
  if identity != submitted then
    IO.println "uncovered: stale source or Core"
    return 1
  if !matchesGoal then
    IO.println "tool-error: substituted prefix proof under current identity"
    return 3
  IO.println "conditional: preserve/loop.0.back.0.invariant.2"
  return 0
