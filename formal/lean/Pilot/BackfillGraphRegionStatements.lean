import Pilot.BackfillGraphRegionMain

set_option autoImplicit false
namespace Core0.GraphRegion.Statements
open Pilot.Memory Pilot.Ownership CallGraph Modular GraphCheck GraphForward GraphScope
open GraphNested (Layers Kont settled validate4)
open Core1 (Grant)
open Core2 (Definition Scope inputsOk)

universe u
example : ∀ {A : Type u} (e : A → A → Bool), (∀ a b, e a b = true → a = b) →
    ∀ x y, listEqb e x y = true → x = y := @listEqbSpec
example : ∀ a b, fieldEqb a b = true → a = b := fieldEqbSpec
example : ∀ x y, pathEqb x y = true → x = y := pathEqbSpec
example : ∀ a b, srcEqb a b = true → a = b := srcEqbSpec
example : ∀ a b, GraphCall.modeEqB a b = true → a = b := modeEqBSpec
example : ∀ x y, msEqb x y = true → x = y := msEqbSpec
example : ∀ a b, chainEqb a b = true → a = b := chainEqbSpec
example : ∀ a b, boundaryEqb a b = true → a = b := boundaryEqbSpec
example : ∀ a b, levelEqb a b = true → a = b := levelEqbSpec
example : ∀ rows q G ls, present5 rows q G ls = true → ((q,G),ls) ∈ rows := present5In
example : ∀ d0 ls, wflb d0 ls = true → wfl d0 ls := wflbSpec
example : ∀ d0 P c gs0 ls Ss, effective (frame5 d0 P c gs0 ls Ss) =
    cur (I5 d0 P) (C5 c gs0) ls Ss := eff5
private theorem listEqbRefl {A : Type u} (e : A → A → Bool) (he : ∀ a, e a a = true)
    (xs : List A) : listEqb e xs xs = true := by
  induction xs with
  | nil => rfl
  | cons a xs ih => simp [listEqb, he a, ih]

private theorem fieldEqbRefl (a : field) : fieldEqb a a = true := by cases a <;> rfl
private theorem pathEqbRefl (x : path) : pathEqb x x = true :=
  listEqbRefl fieldEqb fieldEqbRefl x
private theorem srcEqbRefl (a : Source) : srcEqb a a = true := by
  cases a <;> simp [srcEqb, pathEqbRefl]
private theorem msEqbRefl (x : mode × Source) : msEqb x x = true := by
  cases x with
  | mk m s => cases m <;> simp [msEqb, GraphCall.modeEqB, srcEqbRefl]
private theorem chainEqbRefl (a : Chain) : chainEqb a a = true := by
  cases a with
  | mk kids root => simp [chainEqb, listEqbRefl Nat.beq (fun n => by simp), srcEqbRefl]
private theorem boundaryEqbRefl (a : Core0.Exit.Boundary) : boundaryEqb a a = true := by
  cases a <;> simp [boundaryEqb]
private theorem levelEqbRefl (a : Level) : levelEqb a a = true := by
  cases a with
  | lOpen b => exact boundaryEqbRefl b
  | lChild m s ch fp =>
    cases m <;> simp [levelEqb, GraphCall.modeEqB, srcEqbRefl, chainEqbRefl,
      listEqbRefl msEqb msEqbRefl]
  | lHidden => rfl

example : ∀ {A : Type u} (e : A → A → Bool), (∀ a, e a a = true) →
    ∀ xs, listEqb e xs xs = true := @listEqbRefl
example : ∀ a, fieldEqb a a = true := fieldEqbRefl
example : ∀ x, pathEqb x x = true := pathEqbRefl
example : ∀ a, srcEqb a a = true := srcEqbRefl
example : ∀ x, msEqb x x = true := msEqbRefl
example : ∀ a, chainEqb a a = true := chainEqbRefl
example : ∀ a, boundaryEqb a a = true := boundaryEqbRefl
example : ∀ a, levelEqb a a = true := levelEqbRefl
example : ∀ xs, listEqb levelEqb xs xs = true :=
  listEqbRefl levelEqb (by intro a; exact levelEqbRefl a)
example : present5 [((3,[.int true]),[])] 3 [.int true] [] = true := rfl
example : present5 [((3,[.int true]),[.lChild .Shared (.loc (0,[.Fst]))
    ⟨[],.loc (0,[.Fst])⟩ [(.Shared,.loc (0,[.Fst]))]])]
    3 [.int true] [.lChild .Shared (.loc (0,[.Fst])) ⟨[],.loc (0,[.Fst])⟩
      [(.Shared,.loc (0,[.Fst]))]] = true := rfl


example : ∀ d0 P c gs0 ls Ss Y, guarded (frame5 d0 P c gs0 ls Ss) Y = Y := guarded5
example : ∀ d0 P c gs0 m s ch fp r, endChild (frame5 d0 P c gs0 (.lChild m s ch fp :: r) []) =
    some (frame5 d0 P c gs0 (.lHidden :: r) []) := endChild5
example : ∀ g d0 rows P c gs0 give (ls : List Level) (Ss : Layers) (k : Sink) (K : Kont) t G,
    Ctx5 g d0 rows P c gs0 give ls Ss k K → K t G = true → settled k := ctx5Settled
example : ∀ (g : Program) (d0 : Definition) (rows : List Row5) (P : Facts) (c : Scope)
    (gs0 : List (Option Grant)) (stack : List Saved) (give : Kont) (post : Spec) (exit : Pred),
    inputsOk P c d0 gs0 → disjointGrants gs0 → rows.all (node5Ok g d0 rows give) = true →
    (∀ v G X, give (shape v) G = true → Effects.checks post
      (route g disj exit X (returnStep (frame5 d0 P c gs0 [] []) stack (.ret v)) (P ++ G))
      (returnStep (frame5 d0 P c gs0 [] []) stack (.ret v)) (P ++ G)) →
    stable g disj post exit (Inv5 g d0 rows P c gs0 stack give) := frame5Stable
example : ∀ g d entry rows, validate5Fn g d entry rows = true → functionOk g disj d entry := validated5Fn
example : ∀ g evidence pc F0 mainRows t0 G0, validate5 g evidence pc F0 mainRows t0 G0 = true →
    CallGraph.certified g (specOf t0 G0) pc F0 := validated5Certified

open Core0.GraphRegion.Controls
example : check graph mainRows = true := accepted
example : certified graph (specOf intTy [.int true,.int true]) 0 [.int false,.int false] := certifiedGraph
example : CallCases.run graph CallCases.never [emptyCells intTy,emptyCells intTy] =
    some (.done (.int 4) [occupied (.int 4),occupied (.int 4)] []) := runs
example : check (graphWith (.Via 0 [])) mainRows = true ∧
    check (graphWith (.Owner x)) mainRows = false := borrowBoundary
example : check graph (mainRows.map fun r => if r.1.1 == 3 then
      ((3,[.int true,.int false]),[.lOpen .block]) else r) = false ∧
    check graph (mainRows.map fun r => if r.1.1 == 5 then
      ((5,[.int true,.int true]),[child,.lOpen .block]) else r) = false := levelsChecked
example : validate4 graph (evidence.map (List.map fun r => (r.1.1,r.1.2))) 0 [.int false,.int false]
    (mainRows.map fun r => (r.1.1,r.1.2)) intTy [.int true,.int true] = false := needsRegions

-- Exercise failures independently of the implications from successful validation.
local notation "D" => mainD intTy
example : levelEqb (.lOpen (.iter 2 3)) (.lOpen (.iter 2 4)) = false := rfl
example : present5 mainRows 3 [.int true,.int false] [.lOpen .block,child] = false := rfl
example : wflb D [.lChild .Exclusive (.loc x) ⟨[],.param 0 []⟩ []] = false := rfl
example : wflb D [.lChild .Exclusive (.loc x) ⟨[],.loc x⟩ [(.Shared,.param 0 [])]] = false := rfl
example : atomIn5 D [] [] [.int true] (.copyInt (.Owner x)) = some (intTy,[.int true]) := rfl
example : atomIn5 D [] [[]] [.int true] (.copyInt (.Owner x)) = none := rfl
example (K) : atomK5 D [child] [] [.int true] (.move x) K = false := rfl
example (ev d ls Ss G fin) : args5 ev d ls Ss [(.byTake,intTy)] [.lend (.Owner x)] G fin = false := rfl
example (ev d ls Ss G fin e) : args5 ev d ls Ss [(.byMut,intTy)] [.takeExpr e] G fin = false := rfl
example (ev d ls Ss G fin) : args5 ev d ls Ss [(.byBorrow,intTy)] [] G fin = false := rfl
example (ev d ls Ss G fin) : args5 ev d ls Ss [] [.takeMove x] G fin = false := rfl
example : args5 (fun _ _ _ => true) D [] [[]] [(.byTake,intTy)] [.takeLiteral (.unit ())] []
    (fun _ => true) = false := rfl
example : args5 (fun _ _ _ => true) D [] [[]] [(.byTake,intTy)] [.takeLiteral (.int 4)] []
    (fun _ => false) = false := rfl
example (K) : eval5 graph D [] [] [] (.call 1 []) K = false := by rw [eval5Call]; rfl
example (K) : eval5 graph D [] [] [] (.call 0 []) K = false := by rw [eval5Call]; rfl
example (K) : eval5 { graph with functions := [(CallCases.descriptor [] (.view .Shared intTy (.named [])),0)] }
    D [] [] [] (.call 0 []) K = false := by rw [eval5Call]; rfl
example (K) : eval5 { graph with functions := [(CallCases.descriptor [] (.scopedTree intTy (.named [])),0)] }
    D [] [] [] (.call 0 []) K = false := by rw [eval5Call]; rfl
-- The outer call reserves the live child. Only the disjoint inner lend succeeds.
example : eval5 graph D [child] [] [.int true,.int true]
    (.call 0 [.lend (.Via 0 []),.takeExpr (.call 0 [.lend (.Owner y),.takeLiteral (.int 4)])])
    (give3Main intTy [.int true,.int true]) = true := by rfl
example : eval5 graph D [child] [] [.int true,.int true]
    (.call 0 [.lend (.Via 0 []),.takeExpr (.call 0 [.lend (.Via 0 []),.takeLiteral (.int 4)])])
    (give3Main intTy [.int true,.int true]) = false := by rfl
example : finK5 D [child] [] inc [some ((.Exclusive,.loc x),⟨[0],.loc x⟩),none] intTy
    (fun _ _ => true) [.int false] = false := rfl
example (give) : sink5 give D mainRows [child] (.store (.Owner x) 1) intTy [.int true] = false := rfl
example (give) : sink5 give D mainRows [] (.test 0 99) intTy [.int false,.int false] = false := rfl
example (give) : sink5 give D mainRows [] .leave intTy [] = false := rfl
example (give) : node5Ok graph D mainRows give ((4,[]),[.lOpen .block]) = false := rfl
example (give) : node5Ok graph D mainRows give ((5,[]),[]) = false := rfl
example (give) : node5Ok graph D mainRows give ((20,[]),[]) = false := rfl
example (give) : node5Ok { graph with code := fun _ => some (.openRegion (.iter 0 1) 2) }
    D mainRows give ((1,[.int true,.int false]),[]) = false := rfl
example (give) : node5Ok { graph with code := fun _ => some (.eval (.atom (.lit (.int 4))) (.carry 0 0 .give)) }
    D mainRows give ((0,[]),[]) = false := rfl
example : validate5 graph [] 0 [.int false,.int false] mainRows intTy [.int true,.int true] = false := rfl
example : validate5 graph (evidence ++ [[]]) 0 [.int false,.int false] mainRows intTy [.int true,.int true] = false := rfl
example : validate5 graph [[]] 0 [.int false,.int false] mainRows intTy [.int true,.int true] = false := rfl
example : validate5 graph evidence 0 [.int false,.int false] mainRows intTy [.int true,.int false] = false := by rfl
end Core0.GraphRegion.Statements
