import Pilot.BackfillGraphLoopMain

set_option autoImplicit false
namespace Core0.GraphLoop.MainStatements
open Pilot.Memory Pilot.Ownership CallGraph Modular GraphCheck GraphForward GraphJobs

-- Check the entire saved caller, including the return relation and arbitrary tail.
theorem functionContract (g : Program) (d : Core2.Definition) (pc : Nat) (rows : List Row7) :
    validate7Fn g d pc rows = true →
    ∀ P c gs (s : Saved) (tail : List Saved), disjointGrants gs → Core2.inputsOk P c d gs →
      s.signature = d → s.grants = gs → compatible P s →
      ∃ L : Pred, L (Modular.entry d pc P c gs s tail) (P ++ Core2.entryFacts d) ∧
        stable g disj impossible (ResultAt P s tail) L :=
  validated7Fn g d pc rows

theorem programContract (g : Program) (evidence : List (List Row7)) (pc : Nat) (F : Facts)
    (rows : List Row7) (t : Ty) (G : Facts) :
    validate7 g evidence pc F rows t G = true →
    ∃ inv : Control → Facts → Prop, inv (CallGraph.start pc) F ∧ Effects.closed (specOf t G) inv (decode g) :=
  validated7Certified g evidence pc F rows t G

open Core0.GraphLoop.Controls

theorem loopContract : ∃ inv : Control → Facts → Prop,
    inv (CallGraph.start 0) F0 ∧ Effects.closed (specOf intTy B) inv (decode loop) :=
  loop_certified

end Core0.GraphLoop.MainStatements
