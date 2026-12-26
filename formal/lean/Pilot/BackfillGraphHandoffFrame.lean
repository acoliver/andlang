import Pilot.BackfillGraphHandoff

set_option autoImplicit false
namespace Core0.GraphHandoff
open Pilot.Memory Pilot.Ownership CallGraph GraphCheck GraphForward GraphNested GraphScope GraphRegion GraphView GraphJobs GraphNames GraphIndex GraphPrivate GraphClosure GraphCapture GraphCallback GraphApply
open Core1 (Grant Formals Origins originIndices originLocks handed selector localPlace paramFact)
open Core2 (Definition Scope Argument Expression inputsOk returnScope protect)
open Modular (Pred Spec obligation route stable)

variable (g : Program) (d0 : Definition) (rows : List Row8)
variable (P : Facts) (c : Scope) (gs0 : List (Option Grant)) (stack : List Saved)
variable (give : Kont) (post : Spec) (exit : Pred)

namespace Frame11
abbrev FR (ls : List LJ) (Ss : Layers) (ns : Live.Names) := frame8 d0 P c gs0 ls Ss ns
abbrev I := I5 d0 P
abbrev C := C5 c gs0
abbrev CU (ls : List LJ) (Ss : Layers) := cur (I5 d0 P) (C5 c gs0) (ls.map Prod.fst) Ss
end Frame11

section FrameCases
local notation "IL" => Frame11.I d0 P
local notation "CS" => Frame11.C c gs0
local notation "FR" => Frame11.FR d0 P c gs0
local notation "CU" => Frame11.CU d0 P c gs0
local notation "Rel" => nrel d0 IL CS

abbrev argKont11 (ls : List LJ) (nm : snm) (d : Definition) (gs : List (Option Plan)) (k : Sink)
    (L : List (mode × Source)) (t : Ty) (ps : Formals) (args : List Argument) : Kont :=
  (fun u H => shapeEq u t &&
        args5 (atom_ev d0 (ls.map Prod.fst) [L,nl nm]) d0 (ls.map Prod.fst) [L,nl nm] ps args H
          (finS11 g d0 rows give ls nm d gs k))

abbrev unwindKont11 (ls : List LJ) (v : Value) := fun n H => unwH d0 ls n H (shape v)

inductive inv11 : Pred where
  | e9 (k F) : inv9 g d0 rows P c gs0 stack give k F → inv11 k F
  | computeS (ls fn args k G nm ns) : wfl d0 (ls.map Prod.fst) → Rel nm ns →
      scoped_call11 g d0 rows give ls nm G fn args k = true →
      inv11 ⟨FR ls [] ns,stack,.compute (.call fn args) (.bindScoped k)⟩ (P ++ G)
  | gatherS (ls d entry tv o L gs done ps args slots k G nm ns) :
      wfl d0 (ls.map Prod.fst) → Rel nm ns → (d,entry) ∈ g.functions → d.returns = .scopedTree tv o →
      validOriginB d.parameters d.returns = true → done ++ ps = d.parameters → Matches (done.map paramFact) slots →
      (∀ y ∈ L, valid d0 y = true) → disjointGrants (realG3 IL CS gs) →
      (∀ x, some x ∈ gs → entryOk d0 (ls.map Prod.fst) x) →
      args5 (atom_ev d0 (ls.map Prod.fst) [L,nl nm]) d0 (ls.map Prod.fst) [L,nl nm] ps args G
        (finS11 g d0 rows give ls nm d gs k) = true →
      inv11 ⟨FR ls [L] ns,stack,.gather d entry ps args slots (realG3 IL CS gs) (CU ls []) (.bindScoped k)⟩ (P ++ G)
  | argS (ls d entry tv o L gs done t ps args slots k a G nm ns) :
      wfl d0 (ls.map Prod.fst) → Rel nm ns → (d,entry) ∈ g.functions → d.returns = .scopedTree tv o →
      validOriginB d.parameters d.returns = true → done ++ (.byTake,t) :: ps = d.parameters →
      Matches (done.map paramFact) slots → (∀ y ∈ L, valid d0 y = true) → disjointGrants (realG3 IL CS gs) →
      (∀ x, some x ∈ gs → entryOk d0 (ls.map Prod.fst) x) →
      atomK5 d0 (ls.map Prod.fst) [L,nl nm] G a (argKont11 g d0 rows give ls nm d gs k L t ps args) = true →
      inv11 ⟨FR ls [L] ns,stack,.compute (.atom a)
        (.argument d entry ps args slots (realG3 IL CS gs) (CU ls []) (.bindScoped k))⟩ (P ++ G)
  | argD (ls d entry tv o L gs done t ps args slots k v G nm ns) :
      wfl d0 (ls.map Prod.fst) → Rel nm ns → (d,entry) ∈ g.functions → d.returns = .scopedTree tv o →
      validOriginB d.parameters d.returns = true → done ++ (.byTake,t) :: ps = d.parameters →
      Matches (done.map paramFact) slots → (∀ y ∈ L, valid d0 y = true) → disjointGrants (realG3 IL CS gs) →
      (∀ x, some x ∈ gs → entryOk d0 (ls.map Prod.fst) x) → shape v = t →
      args5 (atom_ev d0 (ls.map Prod.fst) [L,nl nm]) d0 (ls.map Prod.fst) [L,nl nm] ps args G
        (finS11 g d0 rows give ls nm d gs k) = true →
      inv11 ⟨FR ls [L] ns,stack,.deliver v
        (.argument d entry ps args slots (realG3 IL CS gs) (CU ls []) (.bindScoped k))⟩ (P ++ G)
  | handC (ls a G nm ns) : wfl d0 (ls.map Prod.fst) → Rel nm ns → hand11 d0 ls nm G a = true →
      inv11 ⟨FR ls [] ns,stack,.compute (.atom a) .hand⟩ (P ++ G)
  | handD (ls v G nm ns) : wfl d0 (ls.map Prod.fst) → Rel nm ns → scopedb d0 = true →
      unwH d0 ls nm G (shape v) = true → inv11 ⟨FR ls [] ns,stack,.deliver v .hand⟩ (P ++ G)
  | unwH (ls v L G nm ns) : wfl d0 (ls.map Prod.fst) → Rel nm ns → L ≠ [] →
      unwH d0 ls nm G (shape v) = true → inv11 ⟨FR ls [] ns,stack,.unwind (.ret v) L⟩ (P ++ G)
  | jobsH (ls js v L G nm ns) : wfl d0 (ls.map Prod.fst) → Rel nm ns → L ≠ [] →
      jobs8 d0 (ls.map Prod.fst) true js nm G (unwindKont11 d0 ls v) = true →
      inv11 ⟨FR ls [] ns,stack,.jobs js L (.unwind (.ret v) L)⟩ (P ++ G)
  | bind (ls m s ch fp x v q G H nm ns) : wfl d0 (.lChild m s ch fp :: ls.map Prod.fst) → Rel nm ns →
      top_write d0 (.lChild m s ch fp :: ls.map Prod.fst) (nl nm) G (.Owner (x,[])) (shape v) = some H →
      present8 rows q H ((.lChild m s ch (pin x :: fp),[.retireLocal x]) :: ls) nm = true →
      inv11 ⟨FR ((.lChild m s ch fp,[.retireLocal x]) :: ls) [] ns,stack,.install (.Owner (x,[])) v []
        (.restore (sealScope (localPlace IL (x,[])) (rscope IL CS (.lChild m s ch fp :: ls.map Prod.fst))) q)⟩ (P ++ G)
  | pin (ls m s ch fp x q G nm ns) : Rel nm ns →
      present8 rows q G ((.lChild m s ch (pin x :: fp),[.retireLocal x]) :: ls) nm = true →
      inv11 ⟨FR ((.lChild m s ch fp,[.retireLocal x]) :: ls) [] ns,stack,
        .restore (sealScope (localPlace IL (x,[])) (rscope IL CS (.lChild m s ch fp :: ls.map Prod.fst))) q⟩ (P ++ G)

end FrameCases

namespace Stable11
abbrev J := inv11 g d0 rows P c gs0 stack give
abbrev J8 := inv8 g d0 rows P c gs0 stack give
abbrev J9 := inv9 g d0 rows P c gs0 stack give
abbrev FR (ls : List LJ) (Ss : Layers) (ns : Live.Names) := frame8 d0 P c gs0 ls Ss ns
abbrev I := I5 d0 P
abbrev C := C5 c gs0
abbrev CU (ls : List LJ) (Ss : Layers) := cur (I5 d0 P) (C5 c gs0) (ls.map Prod.fst) Ss
abbrev OB (k : Control) (F : Facts) := obligation g disj post exit (J g d0 rows P c gs0 stack give) (decode g k) F
end Stable11

local notation "IL" => Stable11.I d0 P
local notation "CS" => Stable11.C c gs0
local notation "FR" => Stable11.FR d0 P c gs0
local notation "CU" => Stable11.CU d0 P c gs0
local notation "Rel" => nrel d0 IL CS
local notation "J" => Stable11.J g d0 rows P c gs0 stack give

theorem up8 : ∀ k F, Stable11.J8 g d0 rows P c gs0 stack give k F → J k F := fun k F h => .e9 k F (.e8 k F h)
theorem up9 : ∀ k F, Stable11.J9 g d0 rows P c gs0 stack give k F → J k F := fun k F h => .e9 k F h

theorem VN11 (nm ns) : Rel nm ns → ∀ y ∈ nl nm, valid d0 y = true := nrel_valid _ _ _ _ _
theorem eff11 (ls Ss nm ns) : Rel nm ns → effective (FR ls Ss ns) = protect (CU ls Ss) (realL IL CS (nl nm)) :=
  effective_rel d0 IL CS _ _ nm ns

theorem VL11 (L : List (mode × Source)) (lv : ∀ y ∈ L, valid d0 y = true) : VS d0 [L] := by
  simpa [VS] using lv

theorem inv11_shape (k : Control) (F : Facts) : J k F → k.callers = stack ∧
    ∀ pc, k.doing = .atPc pc → ∃ G ls nm, (((pc,G),ls),nm) ∈ rows := by
  intro h
  cases h <;> try exact ⟨rfl,fun _ e => by contradiction⟩
  exact inv9Shape _ _ _ _ _ _ _ _ _ _ (by assumption)

end Core0.GraphHandoff
