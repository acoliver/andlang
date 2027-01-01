import Pilot.BackfillModulesProofs

set_option autoImplicit false

namespace Core0.Modules.Statements
open Pilot.Memory Pilot.Ownership CallGraph CallCases Modular

example : unary = descriptor [(.byTake, intTy)] (.owned intTy) := rfl
example (z : Int) (dst : Sink) : invoke z dst = Node.eval (.call 0 [.takeLiteral (.int z)]) dst := rfl
example : recursive = Program.mk [(unary, 2)] (fun pc =>
    [invoke 0 (.ignore 1), invoke 1 .give, .eval (.atom (.copyInt (.Owner x))) (.test 3 4),
      invoke 0 .give, .eval (.atom (.lit (.int 7))) .give][pc]?) (fun _ => none) := rfl
example : simple = fun _ _ _ c G _ => c.granted.active = [] ∧ c.pending = [] ∧ G = [none] := rfl
example : ∀ (P : Facts) (ns : List (Option Nat)),
    Core2.inputsOk P ⟨⟨[], ns⟩, []⟩ unary [none] := inputs
example : Core2.entryFacts unary = full := entryShape
example : ∀ P : Facts, P.length ≤ (P ++ full).length ∧ (P ++ full).take P.length = P := prefixFacts
example : ∀ v : Value, shape v = intTy → ∃ z : Int, v = .int z := intForm
example : ∀ z : Int, Matches (unary.parameters.map Core1.paramFact) [occupied (.int z)] := slotOk
example : ∀ P c G (s : Saved) tail, simple unary 2 P c G (incoming [s]) →
    Core2.inputsOk P c unary G → s.signature = unary → s.grants = G → compatible P s →
    proves recursive simple impossible (ResultAt P s tail) (entry unary 2 P c G s tail)
      (P ++ Core2.entryFacts unary) := oneBody
example (v : Value) (F : Facts) : output v F = (shape v = intTy ∧ F = []) := rfl
example : certified recursive output 0 [] := twoSitesAndRecursion
example : run recursive never [] = some (.done (.int 7) [] []) := recursiveReturns

example : viewDomain = fun _ _ P _ G _ => P = full ∧ G = gs := rfl
example : Core1.selector view.parameters .Shared intTy (.named [0]) 0 [] := pick
example : ∀ P c G (s : Saved) tail, viewDomain view 3 P c G (incoming [s]) →
    Core2.inputsOk P c view G → s.signature = view → s.grants = G → compatible P s →
    proves (returning [.hook 4]) viewDomain impossible (ResultAt P s tail)
      (entry view 3 P c G s tail) (P ++ Core2.entryFacts view) := viewBody
example : ∀ n fs, Core1.selector view.parameters .Shared intTy (.named [0]) n fs →
    n = 0 ∧ fs = [] := onlyPath
example : certified (returning [.hook 4]) intResult 0 full := linkView

-- The other three members of ModulesAssumptions.audited come from Modular.
example : ∀ g D post pc F, library g D → proves g D post root (CallGraph.start pc) F →
    certified g post pc F := link
example : ∀ g D post, library g D → Effects.closed post (Linked g D post) (decode g) := linkClosed
example : ∀ g D post E (cut : Pred) k F,
    (∀ j G, cut j G → ∃ n, segment g D post E cut (n+1) j G) →
    (∃ n, segment g D post E cut n k F) → proves g D post E k F := segments

end Core0.Modules.Statements
