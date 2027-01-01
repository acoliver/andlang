import Pilot.BackfillGraphViewMain

set_option autoImplicit false
namespace Core0.GraphView.Statements
open Pilot.Memory Pilot.Ownership CallGraph GraphScope GraphRegion GraphView
open Modular GraphCheck GraphForward
open GraphNested (Layers Kont settled)
open Core1 (Grant NoDup originIndices validOrigin loanMode selector originLocks)
open Core2 (Definition Scope inputsOk returnScope)

example : ∀ (t u : Ty) fs, getFields fs t = some u → fs ∈ pathsOf t := pathsOfComplete
example : ∀ (n : Nat) (ns : List Nat), ns.any (n == ·) = true ↔ n ∈ ns := existsbNat
example : ∀ ps m t o n fs, selectorB ps m t o n fs = true ↔ selector ps m t o n fs := selectorBSpec
example : ∀ ns, noDupB ns = true → NoDup ns := noDupBSpec
example : ∀ ps r, validOriginB ps r = true → validOrigin ps r := validOriginBSpec
example : ∀ I C gs m ns, originLocks (realG3 I C gs) m ns = (viewFootprint gs m ns).map (realL I C) :=
  originLocksReal
example : ∀ (gs : List (Option Grant)) m (ns : List Nat),
    (∀ i ∈ ns, ∃ g, gs[i]? = some (some g)) → ∃ L, originLocks gs m ns = some L := originLocksSome
example : ∀ P c d0 gs0, inputsOk P c d0 gs0 →
    ∀ rows ls (d : Definition) (gsym : List (Option Plan)) G q m t o n fs c',
    d.returns = .view m t o → viewCont rows ls d gsym G q = true →
    (∀ x, some x ∈ gsym → entryOk d0 ls x) → selector d.parameters m t o n fs →
    returnScope (rscope (I5 d0 P) (C5 c gs0) ls) (realG3 (I5 d0 P) (C5 c gs0) gsym)
      d.parameters m o n fs = some c' →
    ∃ sn chn fp, c' = rscope (I5 d0 P) (C5 c gs0) (.lChild m (sext sn fs) chn fp :: ls) ∧
      ((q,G),.lChild m (sext sn fs) chn fp :: ls) ∈ rows := viewBack
example : ∀ P c (d : Definition) (gs : List (Option Grant)) i, inputsOk P c d gs →
    borrowedWith d.parameters .Shared i = true ∨ (∃ m, borrowedWith d.parameters m i = true) →
    ∃ g, gs[i]? = some (some g) ∧ ∃ pm t src, d.parameters[i]? = some (pm,t) ∧
      loanMode pm = some src ∧ g.grantMode = src := calleeGrants
example : ∀ P c (d : Definition) gs n fs m t o, inputsOk P c d gs → d.returns = .view m t o →
    viewOk d n fs = true → selector d.parameters m t o n fs ∧ validOrigin d.parameters d.returns ∧
    (∃ L, originLocks gs m (originIndices d.parameters o) = some L) ∧
    ∀ c', ∃ D, returnScope c' gs d.parameters m o n fs = some D := calleeView
example : ∀ g d0 rows P c gs0 give ls Ss k (K : Kont) t G,
    Ctx6 g d0 rows P c gs0 give ls Ss k K → K t G = true → settled k := ctx6Settled

section
variable (g : Program) (d0 : Definition) (rows : List Row5) (P : Facts) (c : Scope)
  (gs0 : List (Option Grant)) (stack : List Saved) (give : Kont)
local notation "FR" => frame5 d0 P c gs0
local notation "CU" => cur (I5 d0 P) (C5 c gs0)
local notation "RL" => realL (I5 d0 P) (C5 c gs0)
local notation "RG" => realG3 (I5 d0 P) (C5 c gs0)
example : ∀ ls Ss k fn args (d : Definition) entry L gs,
    g.functions[fn]? = some (d,entry) → Core2.reserve (I5 d0 P) (CU ls Ss) true [] d.parameters args =
      some (RL L, RG gs) → decode g ⟨FR ls Ss,stack,.compute (.call fn args) k⟩ =
      .reserve (CU ls Ss) d (RG gs) ⟨rescope (FR ls Ss) (Core2.protect (CU ls Ss) (RL L)),stack,
        .gather d entry d.parameters args [] (RG gs) (CU ls Ss) k⟩ := callReserve g d0 P c gs0 stack
example : ∀ (post : Spec) (exit : Pred), inputsOk P c d0 gs0 → disjointGrants gs0 →
    rows.all (node6Ok g d0 rows give) = true →
    (∀ v G X, give (shape v) G = true → Effects.checks post
      (route g disj exit X (returnStep (FR [] []) stack (.ret v)) (P ++ G))
      (returnStep (FR [] []) stack (.ret v)) (P ++ G)) →
    (∀ n fs (G : Facts) X, viewOk d0 n fs = true → Effects.checks post
      (route g disj exit X (returnStep (FR [] []) stack (.viewResult n fs)) (P ++ G))
      (returnStep (FR [] []) stack (.viewResult n fs)) (P ++ G)) →
    (∀ ls n fs, viewOk d0 n fs = true → ∃ L, nodeStep (FR ls []) stack (.returnView n fs) =
      .next ⟨FR ls [],stack,.unwind (.viewResult n fs) L⟩) →
    stable g disj post exit (Inv6 g d0 rows P c gs0 stack give) := frame6Stable g d0 rows P c gs0 stack give
end
example : ∀ g d entry rows, validate6Fn g d entry rows = true → functionOk g disj d entry := validated6Fn
example : ∀ g evidence pc F0 rows t0 G0, validate6 g evidence pc F0 rows t0 G0 = true →
    certified g (specOf t0 G0) pc F0 := validated6Certified

open Core0.GraphView.Controls
example : check graph mainRows = true := accepted
example : certified graph (specOf intTy init) 0 [.record (.int false) (.int false)] := certifiedGraph
example : CallCases.run graph CallCases.never [emptyCells pairTy] =
    some (.done (.int 7) [.record (.int (some 3)) (.int (some 7))] []) := runs
example : check (graphWith (.Via 0 []) [.Snd]) mainRows = true ∧
    check (graphWith (.Owner (0,[.Snd])) [.Snd]) mainRows = false := viewBoundary
example : check graph (mainRows.filter fun r => !(listEqb levelEqb r.2 [view .Fst])) = false ∧
    check (graphWith (.Via 0 []) []) mainRows = false := everySelection
example : validate5 graph evidence 0 [.record (.int false) (.int false)] mainRows intTy init = false := needsViews

example : viewCall graph (mainD intTy) mainRows [] init 0 [.lend (.Owner x)] 2 = true := by rfl
example : viewCall graph (mainD intTy) mainRows [] init 0 [] 2 = false := rfl
example : viewCall graph (mainD intTy) mainRows [] init 1 [.lend (.Owner x)] 2 = false := rfl
example : viewOk pick 0 [.Fst] = true := rfl
example : viewOk pick 0 [] = false := rfl
example : validOriginB [(.byBorrow,intTy)] (.view .Exclusive intTy (.named [0])) = false := rfl
example : validOriginB [(.byMut,intTy)] (.scopedTree intTy (.named [0])) = true := rfl
example : validOriginB [(.byMut,intTy)] (.view .Shared intTy (.named [0,0])) = false := rfl
example : validate6 graph [] 0 [.record (.int false) (.int false)] mainRows intTy init = false := rfl

example (t : Ty) : [] ∈ pathsOf t := by cases t <;> simp [pathsOf]
example : pathsOf (.record (.int ()) (.unit ())) = [[],[.Fst],[.Snd]] := rfl
example : selectorB [] .Shared (.int ()) (.named []) 0 [] = false := rfl
example : validOriginB [] (.owned (.int ())) = true := rfl
example : validOriginB [(.byTake,.int ())] (.view .Shared (.int ()) (.named [0])) = false := rfl
example : noDupB [0,1,2] = true := rfl
example : noDupB [0,1,0] = false := rfl
example : viewFootprint [] .Shared [0] = none := rfl
example : viewFootprint [some ((.Shared,.loc (0,[])),⟨[],.loc (0,[])⟩)] .Shared [0] =
  some [(.Shared,.loc (0,[]))] := rfl

-- The selection narrows the target, not the footprint. Both original grants
-- remain locked, even when only one of them has the selected field.
example : viewFootprint [some ((.Exclusive,.loc x),⟨[],.loc x⟩),
    some ((.Shared,.loc (1,[])),⟨[],.loc (1,[])⟩)] .Shared [1,0] =
    some [(.Shared,.loc (1,[])),(.Shared,.loc x)] := rfl
example : viewFootprint [some ((.Exclusive,.loc x),⟨[],.loc x⟩),none] .Shared [0,1] = none := rfl
example : viewCont mainRows [] pick [none] init 2 = false := rfl
example : viewCont mainRows [] pick [some ((.Exclusive,.loc x),⟨[],.loc x⟩)] init 2 = true := rfl
example : finV (mainD intTy) mainRows [] pick [some ((.Exclusive,.loc x),⟨[],.loc x⟩)] 2
    [.record (.int true) (.int false)] = false := rfl
example : node6Ok {graph with code := fun _ => some (.eval (.atom (.lit (.int 1))) (.bindView 2))}
    (mainD intTy) mainRows (give3Main intTy init) ((1,init),[]) = false := rfl
example : viewCall GraphRegion.Controls.graph (mainD intTy) mainRows [] init 0
    [.lend (.Owner x),.takeLiteral (.int 4)] 2 = false := rfl
example : viewCall {graph with functions := [(CallCases.descriptor [(.byMut,pairTy)]
    (.scopedTree intTy (.default false)),5)]} (mainD intTy) mainRows [] init 0 [.lend (.Owner x)] 2 = false := rfl
example : validate6 graph [[]] 0 [.record (.int false) (.int false)] mainRows intTy init = false := rfl
example : validate6 graph evidence 0 [.record (.int false) (.int false)] mainRows intTy [] = false := by rfl
example : validate6 GraphRegion.Controls.graph GraphRegion.Controls.evidence 0 [.int false,.int false]
    GraphRegion.Controls.mainRows intTy [.int true,.int true] = true := by rfl
end Core0.GraphView.Statements
