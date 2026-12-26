import Pilot.BackfillModular
import Pilot.BackfillCallGraphDecoder

set_option autoImplicit false

namespace Core0.GraphClosure.Contracts
open Pilot.Memory Pilot.Ownership CallGraph Captures Effects Modular

/-- The larger closure invariant can discharge every obligation proved by its predecessor. -/
theorem obligation_mono (g : Program) (D : Domain) (post : Spec) (exit : Pred)
    (A B : Pred) (op : Effect Control) (F : Facts)
    (sub : Modular.sub A B) (h : Modular.obligation g D post exit A op F) :
    Modular.obligation g D post exit B op F :=
  Modular.grow g D post exit A B op F sub h

theorem obligation_weaken_recover (g : Program) (D : Domain) (post : Spec) (exit : Pred)
    (A B : Pred) (op : Effect Control) (F : Facts)
    (aToB : Modular.sub A B) (bToA : Modular.sub B A) :
    Modular.obligation g D post exit A op F ↔ Modular.obligation g D post exit B op F := by
  constructor
  · exact obligation_mono g D post exit A B op F aToB
  · exact obligation_mono g D post exit B A op F bToA

/-- Closure dispatch preserves validation, generated-job, and return phases, and rejects
    malformed bodies or unsupported use lists with the machine's original bad outcome. -/
theorem closure_parts (f : Activation) (stack : List Saved) (caps : loans)
    (b : Option Body) (uses : List Use) (q : Nat) :
    closureStep f stack caps b uses q =
      let (ok, tests, body) := match b with
        | some a => (boundb caps.length a, accesses a, invoke a)
        | none => (true, [], [])
      match ok, usesOf body uses with
      | true, some jobs => .next ⟨f, stack, .capture caps.reverse
          (.validate tests (.jobs jobs [] (.restore f.current q)))⟩
      | _, _ => .bad := by
  cases b <;> rfl

end Core0.GraphClosure.Contracts
