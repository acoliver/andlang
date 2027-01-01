import Pilot.BackfillGraphCallMain

set_option autoImplicit false

namespace Core0.GraphCall.Statements
open Pilot.Memory Pilot.Ownership CallGraph Modular GraphCheck
open Core1 (Layout Grant localPlace install exclusions loanMode subplace)
open Core2 (calleeLayout calleeScope inputsOk protect reserve)

example : ∀ I p q, overlaps (localPlace I p) (localPlace I q) = overlaps p q := overlapsLocal
example : ∀ I i q S, clear_of i (localPlace I q) (shiftL I S) = clear_of i q S := clearShift
example : ∀ i p (A B : loans), clear_of i p (A ++ B) = (clear_of i p A && clear_of i p B) := clearApp
example : ∀ base gs, (install base gs).1 = somes gs := installLive
example : ∀ base (gs : List (Option Grant)) (n : Nat) g, gs[n]? = some (some g) →
    (install base gs).2[n]? = some (some (base + (somes (gs.take n)).length)) ∧
    (somes gs)[(somes (gs.take n)).length]? = some g := installName
universe u v in
example : ∀ {A : Type u} {B : Type v} (f : A → B) l, somes (l.map (Option.map f)) = (somes l).map f := @somesMap
example : ∀ (A B : List Grant) skip n, exclusions (A ++ B) skip n =
    exclusions A skip n ++ exclusions B skip (n + A.length) := exclusionsApp
example : ∀ (live : List Grant) (s n : Nat) i p,
    (∀ (j : Nat) h, n + j ≠ s → live[j]? = some h → clear_of i p h.footprint = true) →
    clear_of i p (exclusions live [s] n) = true := exclusionsSkip
example : ∀ P c d0 gs0 first seen ps args L gs, inputsOk P c d0 gs0 →
    symReserve (calleeLayout 0 d0) first seen ps args = some (L,gs) →
    reserve (calleeLayout P.length d0) (calleeScope c gs0) first (shiftL (calleeLayout P.length d0) seen) ps args =
      some (shiftL (calleeLayout P.length d0) L, shiftG (calleeLayout P.length d0) gs) := reserveShift
universe u in
example : ∀ {A : Type u} (l : List (Option A)) (n : Nat) x, l[n]? = some (some x) →
    (somes l)[(somes (l.take n)).length]? = some x := @somesNth
example : ∀ S (j j' : Nat) x y, pairwise S = true → j ≠ j' → S[j]? = some x → S[j']? = some y →
    compat x y = true := pairwiseSpec
example : ∀ G ps gs (n : Nat) pm t m, aligned G ps gs = true → ps[n]? = some (pm,t) →
    loanMode pm = some m → ∃ q, gs[n]? = some (some (m,q)) ∧ readyB G q t = true := alignedSpec
example : ∀ p, subplace p [] = p := subplaceNil
example : ∀ m, may_use (borrow_intent m) m = true := mayUseOwn
example : ∀ P c d0 gs0 d G gs, inputsOk P c d0 gs0 → symInputs d G gs = true →
    inputsOk (P ++ G) (calleeScope c gs0) d (shiftG (calleeLayout P.length d0) gs) := symInputsSound
example : ∀ P c d gs S G e t H, inputsOk P c d gs → argAtom d S G e = some (t,H) →
    Core2.atomType (calleeLayout P.length d) (protect (calleeScope c gs) (shiftL (calleeLayout P.length d) S))
      P G e t H := argAtomSound
example : ∀ give d rows k t G, sinkG give d rows k t G = true → publicSink k = true := sinkGPublic
example : ∀ g d0 rows P c gs0 stack give post exit, inputsOk P c d0 gs0 →
    rows.all (node2Ok g d0 rows give) = true →
    (∀ v G X, give (shape v) G = true → Effects.checks post
      (route g Modular.any exit X (returnStep (fr d0 P c gs0) stack (.ret v)) (P ++ G))
      (returnStep (fr d0 P c gs0) stack (.ret v)) (P ++ G)) →
    stable g Modular.any post exit (Inv g d0 rows P c gs0 stack give) := frameStable
example : ∀ g d pc rows, validateFn2 g d pc rows = true → functionOk g Modular.any d pc := validatedFn2
example : ∀ g evidence pc F rows t G, validate2 g evidence pc F rows t G = true →
    certified g (specOf t G) pc F := validated2Certified

open Core0.GraphCall.Controls
example : check graph = true := accepted
example : certified graph (specOf intTy [.int true,.int true]) 0 [.int false,.int false] := certifiedGraph
example : CallCases.run graph CallCases.never [emptyCells intTy,emptyCells intTy] =
    some (.done (.int 7) [occupied (.int 3),occupied (.int 7)] []) := runs
example : check (graphWith fns (.eval (.call 0 [.lend (.Owner x),.takeMove x]) (.store (.Owner y) 2))) = false := moveWhileLent
example : check (graphWith fns (.eval (.call 0 [.lend (.Owner y),.takeLiteral (.int 3)]) (.store (.Owner y) 2))) = false := lendUninitialized
example : check (graphWith fns (.eval (.call 1 [.lend (.Owner x),.lend (.Owner x)]) (.store (.Owner y) 2))) = false := aliasedExclusive
example : checkY (graphWith fns (.eval (.call 1 [.lend (.Owner x),.lend (.Owner y)]) (.store (.Owner y) 2))) = true ∧
    checkY (graphWith fns (.eval (.call 1 [.lend (.Owner x),.lend (.Owner x)]) (.store (.Owner y) 2))) = false := aliasBoundary
example : checkY (graphWith fns (.eval (.call 0 [.lend (.Owner x),.takeMove y]) (.store (.Owner y) 2))) = true ∧
    checkY (graphWith fns (.eval (.call 0 [.lend (.Owner x),.takeMove x]) (.store (.Owner y) 2))) = false := moveBoundary
example : check (graphWith [(CallCases.descriptor [(.byBorrow,intTy),(.byTake,intTy)] (.owned intTy),3),
    (pair,5)] call0) = false := sharedCalleeWrite
end Core0.GraphCall.Statements
