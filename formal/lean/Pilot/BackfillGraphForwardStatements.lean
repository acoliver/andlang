import Pilot.BackfillGraphForwardMain

set_option autoImplicit false

namespace Core0.GraphForward.Statements
universe u
open Pilot.Memory Pilot.Ownership CallGraph Modular GraphCheck
open GraphCall (compat somes readyB sinkG)
open Core1 (Grant lookupGrant localPlace loanMode subplace exclusions permit readyAt)
open Core2 (inputsOk calleeLayout calleeScope authorize reserve pendingMode protect)

example : ∀ xs ys, path_overlap xs ys = path_overlap ys xs := pathOverlapSym
example : ∀ p q, overlaps p q = overlaps q p := overlapsSym
example : ∀ x y, compat x y = compat y x := compatSym
example : ∀ I C first seen ps args L gs, reserve I C first seen ps args = some (L,gs) →
    ∀ (i j : Nat) a b, i < j → gs[i]? = some (some a) → gs[j]? = some (some b) →
    grantCompat b a = true := reserveCompat
example : ∀ I C first seen ps args L gs, reserve I C first seen ps args = some (L,gs) →
    disjointGrants gs := reserveDisjoint
example : ∀ C (gs : List (Option Grant)) (n : Nat) g, gs[n]? = some (some g) →
    lookupGrant (calleeScope C gs).granted n =
      some (C.granted.active.length + (somes (gs.take n)).length,g) := lookupInstalled
example : ∀ P c d gs (n : Nat) pm t m, inputsOk P c d gs → d.parameters[n]? = some (pm,t) →
    loanMode pm = some m → ∃ g, gs[n]? = some (some g) ∧ g.grantMode = m ∧
      lookupGrant (calleeScope c gs).granted n = some (c.granted.active.length + (somes (gs.take n)).length,g) ∧
      authorize (calleeLayout P.length d) (calleeScope c gs) (borrow_intent m) (.Via n []) =
        some (g.target, (c.granted.active.length + (somes (gs.take n)).length) :: g.ancestors) ∧
      readyAt P g.target t := paramGrant
example : ∀ m p m' q, compat (m,p) (m',q) =
    (match m, m' with | .Shared, .Shared => true | _, _ => !(overlaps p q)) := compatValue
example : ∀ p q fs fs', overlaps p q = false → overlaps (subplace p fs) (subplace q fs') = false := noOverlapSub
example : ∀ (xs a b : path), path_overlap (xs ++ a) (xs ++ b) = path_overlap a b := pathOverlapApp
example : ∀ t fs fs', overlaps (subplace t fs) (subplace t fs') = overlaps (0,fs) (0,fs') := overlapsSub
example : ∀ (p q : place), p.1 ≠ q.1 → overlaps p q = false := overlapsApart
example : ∀ d m n fs, valid d (m,.param n fs) = true → ∃ pn tn mn, d.parameters[n]? = some (pn,tn) ∧
    loanMode pn = some mn ∧ may_use (borrow_intent m) mn = true := validPar

section
variable (P : Facts) (c : Core2.Scope) (d : Core2.Definition) (gs : List (Option Grant))
local notation "IL" => calleeLayout P.length d
local notation "CS" => calleeScope c gs
example : inputsOk P c d gs → ∀ m n fs, valid d (m,.param n fs) = true →
    ∃ g, gs[n]? = some (some g) ∧ rplace IL CS (.param n fs) = subplace g.target fs ∧
      rvia CS (.param n fs) = (c.granted.active.length + (somes (gs.take n)).length) :: g.ancestors ∧
      g.target.1 < P.length ∧ may_use (borrow_intent m) g.grantMode = true ∧
      authorize IL CS (borrow_intent m) (.Via n fs) = some (subplace g.target fs, rvia CS (.param n fs)) :=
  parPlace P c d gs
example : ∀ q, P.length ≤ (rplace IL CS (.loc q)).1 := localPlaceBound P c d gs
example : inputsOk P c d gs → disjointGrants gs → ∀ x y, valid d x = true → valid d y = true →
    compatSource x y = true → compat (x.1,rplace IL CS x.2) (y.1,rplace IL CS y.2) = true := compatReal P c d gs
example : inputsOk P c d gs → ∀ m a, lendOk d m a = true → valid d (m,sourceOf a) = true →
    authorize IL CS (borrow_intent m) a = some (rplace IL CS (sourceOf a),rvia CS (sourceOf a)) := lendReal P c d gs
example : inputsOk P c d gs → disjointGrants gs → ∀ first seen ps args L sym,
    (∀ x ∈ seen, valid d x = true) → symReserve2 d first seen ps args = some (L,sym) →
    reserve IL CS first (realL IL CS seen) ps args = some (realL IL CS L,realG IL CS sym) ∧
    ∀ x ∈ L, valid d x = true := reserveReal P c d gs
example : inputsOk P c d gs → ∀ G m s, valid d (m,s) = true → (∃ t, readySrc d G s t = true) →
    (rplace IL CS s).1 < (P ++ G).length := rplaceBound P c d gs
example : inputsOk P c d gs → ∀ m s, valid d (m,s) = true →
    clear_of (borrow_intent m) (rplace IL CS s) (exclusions (CS).granted.active (rvia CS s) 0) = true ∧
    clear_of (borrow_intent m) (rplace IL CS s) (CS).pending = true := sourceClear P c d gs
example : inputsOk P c d gs → ∀ (callee : Core2.Definition) G sym, disjointGrants (realG IL CS sym) →
    aligned2 d G callee.parameters sym = true → inputsOk (P ++ G) CS callee (realG IL CS sym) := symInputs2Sound P c d gs
example : inputsOk P c d gs → ∀ q L, (∀ x ∈ L, valid d x = true) → clear_of .Change q (locs L) = true →
    clear_of .Change (localPlace IL q) (realL IL CS L) = true := clearRealLocal P c d gs
example : inputsOk P c d gs → ∀ S G e t H, (∀ x ∈ S, valid d x = true) → argAtom2 d S G e = some (t,H) →
    Core2.atomType IL (protect CS (realL IL CS S)) P G e t H := argAtom2Sound P c d gs
end

example : ∀ i p L, (∀ y ∈ L, clear_of i p [y] = true) → clear_of i p L = true := clearEach
example : ∀ d first m s, valid d (m,s) = true → valid d (pendingMode first m,s) = true := validPending
example : ∀ L skip x n i p, clear_of i p (exclusions L skip n) = true →
    clear_of i p (exclusions L (x :: skip) n) = true := exclusionsMore
example : ∀ (live : List Grant) (skip : List Nat) s (n : Nat) i p, s ∈ skip →
    (∀ (j : Nat) h, n+j ≠ s → live[j]? = some h → clear_of i p h.footprint = true) →
    clear_of i p (exclusions live skip n) = true := exclusionsSkipIn
example : ∀ {A : Type u} (l : List (Option A)) (j : Nat) a, (somes l)[j]? = some a →
    ∃ i : Nat, l[i]? = some (some a) ∧ (somes (l.take i)).length = j := @somesIndex
example : ∀ gs (j k : Nat) a b, disjointGrants gs → j ≠ k → (somes gs)[j]? = some a →
    (somes gs)[k]? = some b → grantCompat a b = true := disjointSomes
example : ∀ I C i n fs p via, Core1.authorize I C i (.Via n fs) = some (p,via) →
    ∃ k g, lookupGrant C n = some (k,g) ∧ via = k :: g.ancestors ∧ permit C i p via = true := authPermit
example : ∀ d G ps gs (n : Nat) pm t m, aligned2 d G ps gs = true → ps[n]? = some (pm,t) →
    loanMode pm = some m → ∃ s, gs[n]? = some (some (m,s)) ∧ valid d (m,s) = true ∧ readySrc d G s t = true := aligned2Spec
example : ∀ {A : Type u} (l : List (Option A)) x, x ∈ somes l → some x ∈ l := @somesIn
example : ∀ d G ps gs m s, aligned2 d G ps gs = true → some (m,s) ∈ gs →
    valid d (m,s) = true ∧ ∃ t, readySrc d G s t = true := aligned2In
example : ∀ G q t, readyB G q t = true → q.1 < G.length := readyBBound
example : ∀ g d rows P c gs stack give post exit, inputsOk P c d gs → disjointGrants gs →
    rows.all (node3Ok g d rows give) = true →
    (∀ v G X, give (shape v) G = true → Effects.checks post
      (route g disj exit X (returnStep (fr3 d P c gs) stack (.ret v)) (P ++ G))
      (returnStep (fr3 d P c gs) stack (.ret v)) (P ++ G)) →
    stable g disj post exit (Inv3 g d rows P c gs stack give) := frame3Stable
example : ∀ g d pc rows, validate3Fn g d pc rows = true → functionOk g disj d pc := validated3Fn
example : ∀ g evidence pc F rows t G, validate3 g evidence pc F rows t G = true →
    certified g (specOf t G) pc F := validated3Certified

open Core0.GraphForward.Controls
example : check graph = true := accepted
example : certified graph (specOf intTy [.int true,.int true,.int true]) 0 [.int false,.int false,.int false] := certifiedGraph
example : CallCases.run graph CallCases.never [emptyCells intTy,emptyCells intTy,emptyCells intTy] =
    some (.done (.int 7) [occupied (.int 7),occupied (.int 8),occupied (.int 1)] []) := runs
example : check (graphWith .byMut (forwardTo 1 (.Via 0 []) (.Via 0 []))) = false ∧
    check (graphWith .byMut (forwardTo 2 (.Via 0 []) (.Via 0 []))) = true := aliasBoundary
example : check (graphWith .byBorrow (forwardTo 1 (.Via 0 []) (.Via 1 []))) = false ∧
    check (graphWith .byBorrow (forwardTo 2 (.Via 0 []) (.Via 1 []))) = true := upgradeBoundary
example : check ⟨[(two .byMut,4),(two .byMut,5),(two .byBorrow,8)],
    ((body (forwardTo 1 (.Via 0 []) (.Via 1 []))).take 2 ++
      [Node.eval (.call 0 [.lend (.Owner x),.lend (.Owner x)]) (.store (.Owner z) 3)] ++
      (body (forwardTo 1 (.Via 0 []) (.Via 1 []))).drop 3).get?, fun _ => none⟩ = false := callerAlias

-- Pin the full domain, including the incoming callback information, and both
-- successful and failed lookups. Resolution alone does not confer authority.
example : disj = (fun _ _ _ _ grants _ => ∀ (i j : Nat) a b, i ≠ j →
    grants[i]? = some (some a) → grants[j]? = some (some b) →
    compat (a.grantMode,a.target) (b.grantMode,b.target) = true) := rfl
example (I : Core1.Layout) (C : Core2.Scope) (n : Nat) (fs : path)
    (miss : lookupGrant C.granted n = none) :
    rplace I C (.param n fs) = (0,[]) ∧ rvia C (.param n fs) = [] := by
  simp [rplace,resolvePlace,rvia,resolveVia,miss]
example (I : Core1.Layout) (C : Core2.Scope) (n k : Nat) (g : Grant) (fs : path)
    (found : lookupGrant C.granted n = some (k,g)) :
    rplace I C (.param n fs) = subplace g.target fs ∧ rvia C (.param n fs) = k :: g.ancestors := by
  simp [rplace,resolvePlace,rvia,resolveVia,found]

-- A lift lets the two list lemmas also range over proof payloads.
example {A : Sort u} (l : List (Option (PLift A))) (j : Nat) (x : A)
    (h : (somes l)[j]? = some (PLift.up x)) :
    ∃ i : Nat, l[i]? = some (some (PLift.up x)) ∧ (somes (l.take i)).length = j := somesIndex l j _ h
example {A : Sort u} (l : List (Option (PLift A))) (x : A) (h : PLift.up x ∈ somes l) :
    some (PLift.up x) ∈ l := somesIn l _ h

-- Core2 accepts expression arguments at reservation. The forwarding
-- validator only reserves takes written as moves or literals.
example (d : Core2.Definition) (e : Core2.Expression) :
    symReserve2 d true [] [(.byTake,intTy)] [.takeExpr e] = none := rfl
example (I : Core1.Layout) (C : Core2.Scope) (e : Core2.Expression) :
    reserve I C true [] [(.byTake,intTy)] [.takeExpr e] = some ([],[none]) := rfl
example (d : Core2.Definition) : symReserve2 d true [] [] [.takeLiteral (.int 0)] = none := rfl
example (d : Core2.Definition) : symReserve2 d true [] [(.byBorrow,intTy)] [] = none := rfl
example : valid (two .byMut) (.Shared,.param 2 []) = false := rfl
example : valid (two .byTake) (.Shared,.param 0 []) = false := rfl
example : readySrc (two .byMut) [] (.param 0 [.Fst]) intTy = false := rfl
example : aligned2 (two .byMut) [] [(.byMut,intTy)] [some (.Shared,.param 0 [])] = false := rfl
example : argAtom2 (mainD intTy) [(.Shared,.loc x)] [.int true] (.move x) = none := rfl
example : argAtom2 (mainD intTy) [] [.int true] (.copyInt (.Owner x)) = none := rfl
example : call3Ok graph (two .byMut) [] (give3Fn (two .byMut)) [] 3 [] .give = false := rfl
example : check (graphWith .byMut (.eval (.call 1 [.lend (.Via 0 []),.lend (.Via 1 [])])
    (.carry 0 0 .give))) = false := rfl
example : validate3 graph (evidence ++ [[]]) 0 [.int false,.int false,.int false] mainRows intTy
    [.int true,.int true,.int true] = false := rfl
example : validate3 graph evidence 0 [.int false,.int false,.int false] mainRows intTy
    [.int true,.int true,.int false] = false := rfl
end Core0.GraphForward.Statements
