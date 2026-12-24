import Pilot.BackfillGraphNestedMain

set_option autoImplicit false
namespace Core0.GraphNested.Statements
universe u
open Pilot.Memory Pilot.Ownership CallGraph Modular GraphCheck GraphForward
open GraphCall (somes)
open Core1 (Grant loanMode)
open Core2 (Scope Definition inputsOk calleeLayout calleeScope authorize reserve protect)

example : ∀ I C X i a p via, authorize I C i a = some (p,via) → clear_of i p X = true →
    authorize I (protect C X) i a = some (p,via) := authorizeProtect
example : ∀ I C X first seen ps args L gs, reserve I C first seen ps args = some (L,gs) →
    (∀ g, some g ∈ gs → clear_of (borrow_intent g.grantMode) g.target X = true) →
    reserve I (protect C X) first seen ps args = some (L,gs) := reserveProtect
example : ∀ F C d gs (X : loans), inputsOk F C d gs → (∀ guard ∈ X, guard.2.1 < F.length) →
    (∀ (n : Nat) pm t m g, d.parameters[n]? = some (pm,t) → loanMode pm = some m →
      gs[n]? = some (some g) → clear_of (borrow_intent m) g.target X = true) →
    inputsOk F (protect C X) d gs := inputsProtect
example : ∀ I C first seen ps (args : List Core2.Argument),
    reserve I C first seen ps (args.map plain) = reserve I C first seen ps args := reservePlain
example : ∀ A B : Scope, A.granted = B.granted → A.pending = B.pending → A = B := scopeExt
example : ∀ I C Ss, scopeL C (layers I C Ss) = protect C (realL I C Ss.join) := scopeLLayers
example : ∀ {A : Type u} (l : List (Option A)) x, some x ∈ l → x ∈ somes l := @inSomes
example : ∀ I C gs g, some g ∈ realG I C gs → ∃ x, some x ∈ gs ∧ g = rgrant I C x := realGEntry

section
variable (P : Facts) (c : Scope) (d0 : Definition) (gs0 : List (Option Grant))
local notation "IL" => calleeLayout P.length d0
local notation "CS" => calleeScope c gs0
example : inputsOk P c d0 gs0 → disjointGrants gs0 → ∀ (Ss : Layers) (gsym : Symbols) x,
    (∀ y ∈ Ss.join, valid d0 y = true) → valid d0 x = true → x ∈ somes gsym → pendOk Ss gsym = true →
    clear_of (borrow_intent x.1) (rplace IL CS x.2) (realL IL CS Ss.join) = true := pendClear P c d0 gs0
example : inputsOk P c d0 gs0 → ∀ G (Ss : Layers), (∀ y ∈ Ss.join, valid d0 y = true) → bounded G Ss = true →
    ∀ guard ∈ realL IL CS Ss.join, guard.2.1 < (P ++ G).length := boundedReal P c d0 gs0
example : inputsOk P c d0 gs0 → disjointGrants gs0 → ∀ (Ss : Layers) (d : Definition)
    (args : List Core2.Argument) L gsym G, (∀ y ∈ Ss.join, valid d0 y = true) →
    symReserve2 d0 true [] d.parameters (args.map plain) = some (L,gsym) → GraphNested.ready d0 Ss d gsym G = true →
    reserve IL (scopeL CS (layers IL CS Ss)) true [] d.parameters args = some (realL IL CS L,realG IL CS gsym) ∧
    ∀ y ∈ L, valid d0 y = true := nestedReserve P c d0 gs0
example : inputsOk P c d0 gs0 → disjointGrants gs0 → ∀ (Ss : Layers) d gsym G,
    (∀ y ∈ Ss.join, valid d0 y = true) → GraphNested.ready d0 Ss d gsym G = true →
    disjointGrants (realG IL CS gsym) → inputsOk (P ++ G) (scopeL CS (layers IL CS Ss)) d (realG IL CS gsym) :=
  nestedInputs P c d0 gs0
example : inputsOk P c d0 gs0 → ∀ (Ss : Layers) G a t H, (∀ y ∈ Ss.join, valid d0 y = true) →
    atomIn d0 Ss G a = some (t,H) → Core2.atomType IL (scopeL CS (layers IL CS Ss)) P G a t H :=
  nestedAtom P c d0 gs0
end

example : ∀ d0 (A B : List (mode × Source)), (∀ y ∈ A ++ B, valid d0 y = true) ↔
    (∀ y ∈ A, valid d0 y = true) ∧ (∀ y ∈ B, valid d0 y = true) := validApp
example : ∀ g d0 rows P c gs0 give Ss k K t G, Ctx g d0 rows P c gs0 give Ss k K →
    K t G = true → settled k := ctxSettled
example : ∀ g d0 rows P c gs0 stack give post exit, inputsOk P c d0 gs0 → disjointGrants gs0 →
    rows.all (node4Ok g d0 rows give) = true →
    (∀ v G X, give (shape v) G = true → Effects.checks post
      (route g disj exit X (returnStep (frameL d0 P c gs0 []) stack (.ret v)) (P ++ G))
      (returnStep (frameL d0 P c gs0 []) stack (.ret v)) (P ++ G)) →
    stable g disj post exit (Inv4 g d0 rows P c gs0 stack give) := frame4Stable
example : ∀ g d entry rows, validate4Fn g d entry rows = true → functionOk g disj d entry := validated4Fn
example : ∀ g evidence pc F0 rows t G, validate4 g evidence pc F0 rows t G = true →
    certified g (specOf t G) pc F0 := validated4Certified

open GraphNested.Controls
example : check graph = true := accepted
example : certified graph (specOf intTy [.int true,.int true,.int true])
    0 [.int false,.int false,.int false] := certifiedGraph
example : CallCases.run graph CallCases.never [emptyCells intTy,emptyCells intTy,emptyCells intTy] =
    some (.done (.int 6) [occupied (.int 6),occupied (.int 6),occupied (.int 6)] []) := runs
example : check (graphWith y) = true ∧ check (graphWith x) = false := pendingBoundary
example : validate3 graph evidence 0 [.int false,.int false,.int false] mainRows intTy
    [.int true,.int true,.int true] = false := needsNesting

-- An empty loan layer is still inside an operand. An owned argument cannot lend.
example : atomIn (mainD intTy) [[]] [.int true] (.copyInt (.Owner x)) = none := rfl
example : atomIn (mainD intTy) [] [.int true] (.copyInt (.Owner x)) = some (intTy,[.int true]) := rfl
example : atomIn (mainD intTy) [[(.Shared,.loc x)]] [.int true] (.move x) = none := rfl
example : bounded [] [[(.Shared,.loc x)]] = false := rfl
example (ev d Ss G fin) : argsWith ev d Ss [(.byTake,intTy)] [.lend (.Owner x)] G fin = false := rfl
example (ev d Ss G fin e) : argsWith ev d Ss [(.byMut,intTy)] [.takeExpr e] G fin = false := rfl
example (ev d Ss G fin) : argsWith ev d Ss [] [.takeMove x] G fin = false := rfl
example (ev d Ss G fin) : argsWith ev d Ss [(.byBorrow,intTy)] [] G fin = false := rfl
example (K) : evalOk graph put [] [] (.call 2 []) K = false := by rw [evalCall]; rfl
example (K) : evalOk graph put [] [] (.call 0 []) K = false := by rw [evalCall]; rfl
example : check ⟨graph.functions,fun _ => none,graph.receive⟩ = false := by rfl
example : validate4 graph (evidence ++ [[]]) 0 [.int false,.int false,.int false] mainRows intTy
    [.int true,.int true,.int true] = false := by rfl
example {A : Sort u} (l : List (Option (PLift A))) (x : A) (mem : some (PLift.up x) ∈ l) :
    PLift.up x ∈ somes l := inSomes l _ mem
example (K) : evalOk { graph with functions := [(CallCases.descriptor [] (.view .Shared intTy (.named [])),0)] }
    put [] [] (.call 0 []) K = false := by rw [evalCall]; rfl
example (K) : evalOk { graph with functions := [(CallCases.descriptor [] (.scopedTree intTy (.named [])),0)] }
    put [] [] (.call 0 []) K = false := by rw [evalCall]; rfl
example : node4Ok { graph with code := fun _ => some (.eval (.atom (.lit (.int 0))) (.carry 0 0 .give)) }
    put [] (fun _ _ => true) (0,[]) = false := rfl
example : validate4 graph evidence 0 [.int false,.int false,.int false] mainRows intTy
    [.int true,.int true,.int false] = false := by rfl
example : argsWith (fun _ _ _ => true) put [[]] [(.byTake,intTy)] [.takeLiteral (.unit ())] []
    (fun _ => true) = false := rfl
example : argsWith (fun _ _ _ => true) put [[]] [(.byTake,intTy)] [.takeLiteral (.int 9)] []
    (fun _ => false) = false := rfl

end Core0.GraphNested.Statements
