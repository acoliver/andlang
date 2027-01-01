import Lean
import Lean.Replay

open Lean Lean.Elab.Command

-- The bounds come from the reconstructed listing, never from the evidence.
def admitType (lo hi : Nat) : Expr :=
  mkApp2 (mkConst `Amounts.Admit) (mkNatLit lo) (mkNatLit hi)

def main (args : List String) : IO UInt32 := do
  let [low, high, identity, submitted] := args
    | throw (IO.userError "expected two decoded bounds and two identities")
  let some lo := low.toNat? | throw (IO.userError "bad lower bound")
  let some hi := high.toNat? | throw (IO.userError "bad upper bound")
  initSearchPath (← findSysroot)
  let base ← importModules #[{ module := `Std }] {}
  let candidate ← importModules #[{ module := `AmountsProofs }] {}
  let mut delta : Lean.HashMap Name ConstantInfo := {}
  for (n, ci) in candidate.constants.toList do
    if base.contains n || ci.isUnsafe || ci.isPartial then continue
    delta := delta.insert n ci
  let checked ← Lean.Environment.replay delta base
  let roots := [(`Batch.preserve, mkApp (mkConst `Batch.Step) (mkConst `Bool.true)),
                (`Batch.law, mkConst `Batch.Settle),
                (`Amounts.scanned, mkConst `Amounts.Exact),
                (`Amounts.result, mkApp2 (mkConst `Amounts.Result) (mkNatLit 1) (mkNatLit 100)),
                (`Amounts.looseCap, mkApp (mkConst `Not) (admitType 1 200)),
                (`Amounts.admitted, admitType 1 100)]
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
  let some (.thmInfo proof) := checked.find? `Amounts.admitted
    | throw (IO.userError "missing admission proof")
  let matchesGoal := proof.type == admitType lo hi
  IO.println "open: front"
  IO.println "trusted: checked Core, listing shape, checked arithmetic and control flow, shared borrow excludes writes to xs"
  if !matchesGoal then
    IO.println s!"admit: expected Admit {lo} {hi}, supplied Admit 1 100"
  if identity != submitted then
    IO.println "uncovered: stale source or Core"
    return 1
  if !matchesGoal then
    IO.println "tool-error: substituted admission proof under current identity"
    return 3
  IO.println "conditional: payment bounds from requires.1; result equation for every admitted batch"
  return 0
