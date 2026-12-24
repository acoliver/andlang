import Pilot.BackfillNestedLoans

set_option autoImplicit false
namespace Core0.NestedLoans.Statements
open Pilot.Memory Pilot.Ownership CallGraph GraphForward GraphCheck GraphNested ThreeSlots
open Core2 (Argument)

example : ∀ d0 Ss G a K, atomK d0 Ss G a K = true → ∃ t H, K t H = true := atomContinuation
example : ∀ g d0 Ss G e K, evalOk g d0 Ss G e K = true → ∃ t H, K t H = true := reachesContinuation
example : ∀ g d0 Ss ps args G fin e, argsWith (evalOk g d0 Ss) d0 Ss ps args G fin = true →
    Argument.takeExpr e ∈ args → ∃ H K, evalOk g d0 Ss H e K = true := checkedOperand
example : ∀ g d0 fn actuals e, ContainsCall fn actuals e → ∀ Ss G K, evalOk g d0 Ss G e K = true →
    ∃ more H J, evalOk g d0 (more ++ Ss) H (.call fn actuals) J = true := checkedDescendant
example : ∀ g d0 Ss G e K (fn : Nat) actuals d pc L gs x y, evalOk g d0 Ss G e K = true →
    ContainsCall fn actuals e → g.functions[fn]? = some (d,pc) →
    symReserve2 d0 true [] d.parameters (actuals.map plain) = some (L,gs) →
    some x ∈ gs → y ∈ Ss.join → compatSource x y = true := descendantCompatible
example : ∀ e evidence rows t G, ContainsCall 1 [.lend (.Owner x)] e →
    validate4 (graph e) evidence 0 ThreeSlots.live rows t G = false := noTable
example : ∀ n evidence rows t G, validate4 (graph (wrapped n x)) evidence 0 ThreeSlots.live rows t G = false := sameRoot
example : ∀ n e (Ss : List (List (mode × Source))) (K : Ty → Facts → Bool),
    Ss.join = [(.Shared,.loc x)] → K intTy ThreeSlots.live = true →
    evalOk (graph e) (mainD intTy) Ss ThreeSlots.live (wrapped n y) K = true := disjointOperand
example : ∀ n, validate4 (good n) tables 0 ThreeSlots.live [(0,ThreeSlots.live)] intTy ThreeSlots.live = true := accepted
example : ∀ n, CallGraph.certified (good n) (specOf intTy ThreeSlots.live) 0 ThreeSlots.live := ThreeSlots.safe
example : ∀ a b, CallCases.run (good 1) CallCases.never [occupied (.int a),occupied (.int b)] =
    some (.done (.int a) [occupied (.int a),occupied (.int 8)] []) := result
end Core0.NestedLoans.Statements
