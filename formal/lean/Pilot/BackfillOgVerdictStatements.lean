import Pilot.BackfillOgRuns
import Pilot.BackfillOgRejected
import Pilot.BackfillOgEvidenceStatements
import Pilot.BackfillOgDataStatements

set_option autoImplicit false
namespace Core0.OgRuns.Contracts

theorem sample1_runs_type :
    Effects.observe CallCases.never (CallGraph.decode OgSample1.g) 400 (CallGraph.start 0) [] [] =
    some (Effects.Outcome.done unitVal [] []) := OgRuns.sample1_runs

end Core0.OgRuns.Contracts

namespace Core0.OgRejected.Contracts
open CallGraph GraphIndex GraphForward GraphClosure GraphCallback

theorem at_pc_eq (pc : Nat) (r : Row8) : at_pc pc r = (r.1.1.1 == pc) := rfl

theorem only_at_eq (g : Program) (owner : Nat → Option (Nat × Nat)) (extra : List (Core2.Definition × Nat))
    (tables : List (List Row8)) (fn pc : Nat) : only_at g owner extra tables fn pc =
    match g.functions[fn]?, tables[fn]? with
    | some (d, _), some rs =>
      let passes := node9_ok (inst g owner extra) d rs (give3Fn d)
      rs.all (fun r => (r.1.1.1 == pc) || passes r) &&
      rs.any (fun r => (r.1.1.1 == pc) && !passes r)
    | _, _ => false := by
  unfold only_at
  cases g.functions[fn]? <;> cases tables[fn]? <;> rfl

theorem only_at2_eq (g : Program) (owner : Nat → Option (Nat × Nat)) (extra : List (Core2.Definition × Nat))
    (tables : List (List Row8)) (fn a b : Nat) : only_at2 g owner extra tables fn a b =
    match g.functions[fn]?, tables[fn]? with
    | some (d, _), some rs =>
      let passes := node9_ok (inst g owner extra) d rs (give3Fn d)
      rs.all (fun r => (r.1.1.1 == a) || (r.1.1.1 == b) || passes r) &&
      rs.any (fun r => (r.1.1.1 == a) && !passes r) &&
      rs.any (fun r => (r.1.1.1 == b) && !passes r)
    | _, _ => false := by
  unfold only_at2
  cases g.functions[fn]? <;> cases tables[fn]? <;> rfl

end Core0.OgRejected.Contracts

namespace Core0.OgSpec
open Pilot.Memory Pilot.Ownership CallGraph

def descriptor (parameters : Core1.Formals) (returns : Core1.Result) (locals : List Ty) : Core2.Definition :=
  ⟨parameters, returns, locals, .skip, .returnOwned (.atom (.lit unitVal))⟩

def expected (entries : List (Core2.Definition × Nat)) (nodes : List Node)
    (receivers : List (Option (access × Nat))) : Program :=
  ⟨entries, fun i => nodes[i]?, fun i => receivers[i]?.join⟩

end Core0.OgSpec
