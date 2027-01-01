import Pilot.BackfillLoops

set_option autoImplicit false

namespace Core0.Loops.Statements
open Pilot.Memory Pilot.Ownership CallGraph CallCases Modular

example (g : Program) (D : Domain) (Q : Spec) (E cut : Pred) (k : Control) (F : Facts) :
    leg g D Q E cut 0 k F = cut k F := rfl
example (g : Program) (D : Domain) (Q : Spec) (E cut : Pred) (n : Nat) (k : Control) (F : Facts) :
    leg g D Q E cut (n+1) k F = (cut k F ∨
      Effects.checks Q (route g D E (leg g D Q E cut n) (decode g k) F) (decode g k) F) := rfl
example : ∀ (g : Program) (D : Domain) (post : Spec) (E cut : Pred) (k : Control) (F : Facts),
    (∀ j G, cut j G → ∃ n, obligation g D post E (leg g D post E cut n) (decode g j) G) →
    (∃ n, leg g D post E cut n k F) → proves g D post E k F := inductionAtCut

example : d = Core2.Definition.mk [] (.owned intTy) [intTy] .skip (.returnOwned (.atom unit)) := rfl
example : emptyCall = fun _ _ P c gs _ => P = [] ∧ c = Core2.emptyScope ∧ gs = [] := rfl
example (s : Saved) (tail : List Saved) (k : Control) (F : Facts) :
    invariant s tail k F = (k = ⟨⟨Core2.calleeLayout 0 d, Core2.emptyScope,
      [⟨.block, Core2.emptyScope, [.hook 2]⟩], Live.empty⟩, s :: tail, .atPc 6⟩ ∧ F = full) := rfl
example : ∀ P c gs (s : Saved) tail, emptyCall d 3 P c gs (incoming [s]) →
    Core2.inputsOk P c d gs → s.signature = d → s.grants = gs → compatible P s →
    proves loops emptyCall impossible (ResultAt P s tail) (entry d 3 P c gs s tail)
      (P ++ Core2.entryFacts d) := body
example : certified loops (fun v F => shape v = intTy ∧ F = []) 0 [] := loopCertificate

example : Program := program
example : program.receive 10 = some (.Owner x, 10) := receivesAtLoopExit
example : run program never [] =
    some (.done (.int 7) [] [.user 3, .user 3, .user 2, .user 1]) := terminatingTrace

end Core0.Loops.Statements
