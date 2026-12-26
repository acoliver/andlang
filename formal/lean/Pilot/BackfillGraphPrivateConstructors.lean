import Pilot.BackfillGraphPrivateFrame

set_option autoImplicit false
namespace Core0.GraphPrivate.Contracts
open Pilot.Memory Pilot.Ownership CallGraph GraphCheck GraphForward GraphNested GraphScope GraphRegion GraphView GraphJobs GraphNames GraphIndex
open Core1 (Grant subplace localPlace paramFact selector Origins)
open Core2 (Definition Scope Argument protect authorize inputsOk returnScope)
open Modular (Spec Pred obligation route)

variable (g : Program) (d0 : Definition) (rows : List Row8)
variable (P : Facts) (c : Scope) (gs0 : List (Option Grant)) (stack : List Saved)
variable (give : Kont) (post : Spec) (exit : Pred)
local notation "IL" => I5 d0 P
local notation "CS" => C5 c gs0
local notation "FR" => frame8 d0 P c gs0

local notation "Ctx" => ctx8 g d0 rows P c gs0 give
local notation "Aft" => aft8 g d0 rows give
local notation "Rel" => nrel d0 IL CS
local notation "Inv" => inv8 g d0 rows P c gs0 stack give

-- The constructor checks retain the unreduced source continuations and both write branches.
theorem ctx8_top (ls : List LJ) (nm : snm) : ∀ (k),
    Ctx ls nm [] k (sink8 g d0 rows give ls nm k) :=
  @ctx8.top g d0 rows P c gs0 give ls nm

theorem ctx8_argument (ls : List LJ) (nm : snm) : ∀ (Ss k K d entry tr L gsym done t ps args slots),
    Ctx ls nm Ss k K → (d,entry) ∈ g.functions → d.returns = .owned tr →
      done ++ (.byTake,t) :: ps = d.parameters → Matches (done.map paramFact) slots →
      (∀ y ∈ L, valid d0 y = true) → disjointGrants (realG3 IL CS gsym) →
      (∀ x, some x ∈ gsym → entryOk d0 (ls.map Prod.fst) x) →
      Ctx ls nm (L :: Ss) (.argument d entry ps args slots (realG3 IL CS gsym)
        (cur IL CS (ls.map Prod.fst) Ss) k)
        (fun u G => shapeEq u t && args5 (eval5 g d0 (ls.map Prod.fst) (L :: (Ss ++ [nl nm]))) d0
          (ls.map Prod.fst) (L :: (Ss ++ [nl nm])) ps args G
          (finK5 d0 (ls.map Prod.fst) (Ss ++ [nl nm]) d gsym tr K)) :=
  @ctx8.argument g d0 rows P c gs0 give ls nm

theorem ctx8_argumentView (ls : List LJ) (nm : snm) : ∀ (d entry m tv o L gsym done t ps args slots q),
    (d,entry) ∈ g.functions → d.returns = .view m tv o → validOriginB d.parameters d.returns = true →
      done ++ (.byTake,t) :: ps = d.parameters → Matches (done.map paramFact) slots →
      (∀ y ∈ L, valid d0 y = true) → disjointGrants (realG3 IL CS gsym) →
      (∀ x, some x ∈ gsym → entryOk d0 (ls.map Prod.fst) x) →
      Ctx ls nm [L] (.argument d entry ps args slots (realG3 IL CS gsym)
        (cur IL CS (ls.map Prod.fst) []) (.bindView q))
        (fun u G => shapeEq u t && args5 (eval5 g d0 (ls.map Prod.fst) [L,nl nm]) d0
          (ls.map Prod.fst) [L,nl nm] ps args G (finV8 d0 rows ls nm d gsym q)) :=
  @ctx8.argumentView g d0 rows P c gs0 give ls nm

theorem aft8_unwind (ls : List LJ) : ∀ (why : Exit) (locks : loans) (_h : isView (symWhy why) = false → locks = []),
    Aft ls locks (.unwind why locks) (isView (symWhy why))
        (fun nm G => unw8 g d0 rows give ls nm G (symWhy why)) :=
  @aft8.unwind g d0 rows give ls

theorem aft8_atPc (ls : List LJ) : ∀ (q : Nat),
    Aft ls [] (.atPc q) false (fun nm G => present8 rows q G ls nm) :=
  @aft8.atPc g d0 rows give ls

theorem inv8_atPc : ∀ (pc G ls nm ns),
    (((pc,G),ls),nm) ∈ rows → Rel nm ns →
      Inv ⟨FR ls [] ns,stack,.atPc pc⟩ (P ++ G) :=
  @inv8.atPc g d0 rows P c gs0 stack give

theorem inv8_compute : ∀ (ls Ss e k K G nm ns),
    wfl d0 (ls.map Prod.fst) → Rel nm ns →
      Ctx ls nm Ss k K → VS d0 Ss → eval8 g d0 (ls.map Prod.fst) (nl nm) Ss G e K = true →
      Inv ⟨FR ls Ss ns,stack,.compute e k⟩ (P ++ G) :=
  @inv8.compute g d0 rows P c gs0 stack give

theorem inv8_computeI : ∀ (ls z k G nm ns),
    wfl d0 (ls.map Prod.fst) → Rel nm ns → idx8 d0 rows ls nm G k z = true →
      Inv ⟨FR ls [] ns,stack,.compute (.atom (.lit (.int z))) k⟩ (P ++ G) :=
  @inv8.computeI g d0 rows P c gs0 stack give

theorem inv8_computeView : ∀ (ls fn args q G nm ns),
    wfl d0 (ls.map Prod.fst) → Rel nm ns →
      viewCall8 g d0 rows ls nm G fn args q = true →
      Inv ⟨FR ls [] ns,stack,.compute (.call fn args) (.bindView q)⟩ (P ++ G) :=
  @inv8.computeView g d0 rows P c gs0 stack give

theorem inv8_deliver : ∀ (ls Ss v k K G nm ns),
    wfl d0 (ls.map Prod.fst) → Rel nm ns →
      Ctx ls nm Ss k K → VS d0 Ss → K (shape v) G = true →
      Inv ⟨FR ls Ss ns,stack,.deliver v k⟩ (P ++ G) :=
  @inv8.deliver g d0 rows P c gs0 stack give

theorem inv8_deliverI : ∀ (ls z k G nm ns),
    wfl d0 (ls.map Prod.fst) → Rel nm ns → idx8 d0 rows ls nm G k z = true →
      Inv ⟨FR ls [] ns,stack,.deliver (.int z) k⟩ (P ++ G) :=
  @inv8.deliverI g d0 rows P c gs0 stack give

theorem inv8_select : ∀ (ls) (mutb : Bool) (n p z q t G nm ns),
    wfl d0 (ls.map Prod.fst) → Rel nm ns →
      selCheck d0 rows ls nm G mutb n p q z t = true →
      Inv ⟨FR ls [] ns,stack,if mutb then .selectingMut n p z q t else .selecting n p z q t⟩ (P ++ G) :=
  @inv8.select g d0 rows P c gs0 stack give

theorem inv8_unwind : ∀ (ls why locks G nm ns),
    wfl d0 (ls.map Prod.fst) → Rel nm ns →
      (isView (symWhy why) = false → locks = []) → unw8 g d0 rows give ls nm G (symWhy why) = true →
      Inv ⟨FR ls [] ns,stack,.unwind why locks⟩ (P ++ G) :=
  @inv8.unwind g d0 rows P c gs0 stack give

theorem inv8_jobs : ∀ (ls js locks after free K G nm ns),
    wfl d0 (ls.map Prod.fst) → Rel nm ns →
      Aft ls locks after free K → jobs8 d0 (ls.map Prod.fst) free js nm G K = true →
      Inv ⟨FR ls [] ns,stack,.jobs js locks after⟩ (P ++ G) :=
  @inv8.jobs g d0 rows P c gs0 stack give

theorem inv8_check : ∀ (ls pl rest after K G nm ns),
    wfl d0 (ls.map Prod.fst) → Rel nm ns →
      Aft ls [] after false K → available (P ++ G) pl → jobs8 d0 (ls.map Prod.fst) false rest nm G K = true →
      Inv ⟨FR ls [] ns,stack,.checkPath pl (.jobs rest [] after)⟩ (P ++ G) :=
  @inv8.check g d0 rows P c gs0 stack give

theorem inv8_install : ∀ (ls a v rest after K G nm ns),
    wfl d0 (ls.map Prod.fst) → Rel nm ns →
      Aft ls [] after false K → (match top_write d0 (ls.map Prod.fst) (nl nm) G a (shape v) with
        | some H => jobs8 d0 (ls.map Prod.fst) false rest nm H K | none => false) = true →
      Inv ⟨FR ls [] ns,stack,.install a v [] (.jobs rest [] after)⟩ (P ++ G) :=
  @inv8.install g d0 rows P c gs0 stack give

theorem inv8_breaking : ∀ (ls a v q G nm ns),
    wfl d0 (ls.map Prod.fst) → Rel nm ns →
      (match top_write d0 (ls.map Prod.fst) (nl nm) G a (shape v) with
        | some H => present8 rows q H ls nm | none => false) = true →
      Inv ⟨FR ls [] ns,stack,.breaking a v q⟩ (P ++ G) :=
  @inv8.breaking g d0 rows P c gs0 stack give

theorem inv8_gather : ∀ (ls Ss k K d entry tr L gsym done ps args slots G nm ns),
    wfl d0 (ls.map Prod.fst) → Rel nm ns → Ctx ls nm Ss k K → VS d0 Ss →
      (d,entry) ∈ g.functions → d.returns = .owned tr → done ++ ps = d.parameters →
      Matches (done.map paramFact) slots → (∀ y ∈ L, valid d0 y = true) →
      disjointGrants (realG3 IL CS gsym) → (∀ x, some x ∈ gsym → entryOk d0 (ls.map Prod.fst) x) →
      args5 (eval5 g d0 (ls.map Prod.fst) (L :: (Ss ++ [nl nm]))) d0 (ls.map Prod.fst)
        (L :: (Ss ++ [nl nm])) ps args G (finK5 d0 (ls.map Prod.fst) (Ss ++ [nl nm]) d gsym tr K) = true →
      Inv ⟨FR ls (L :: Ss) ns,stack,.gather d entry ps args slots (realG3 IL CS gsym)
        (cur IL CS (ls.map Prod.fst) Ss) k⟩ (P ++ G) :=
  @inv8.gather g d0 rows P c gs0 stack give

theorem inv8_gatherView : ∀ (ls d entry m tv o L gsym done ps args slots q G nm ns),
    wfl d0 (ls.map Prod.fst) → Rel nm ns → (d,entry) ∈ g.functions → d.returns = .view m tv o →
      validOriginB d.parameters d.returns = true → done ++ ps = d.parameters →
      Matches (done.map paramFact) slots → (∀ y ∈ L, valid d0 y = true) →
      disjointGrants (realG3 IL CS gsym) → (∀ x, some x ∈ gsym → entryOk d0 (ls.map Prod.fst) x) →
      args5 (eval5 g d0 (ls.map Prod.fst) [L,nl nm]) d0 (ls.map Prod.fst) [L,nl nm] ps args G
        (finV8 d0 rows ls nm d gsym q) = true →
      Inv ⟨FR ls [L] ns,stack,.gather d entry ps args slots (realG3 IL CS gsym)
        (cur IL CS (ls.map Prod.fst) []) (.bindView q)⟩ (P ++ G) :=
  @inv8.gatherView g d0 rows P c gs0 stack give

theorem steps_frame (ls Ss ns) : Steps.FR d0 P c gs0 ls Ss ns = frame8 d0 P c gs0 ls Ss ns := rfl

theorem Frame8_frame (ls Ss ns) : Frame8.FR d0 P c gs0 ls Ss ns = frame8 d0 P c gs0 ls Ss ns := rfl
theorem Frame8_layout : Frame8.I d0 P = I5 d0 P := rfl
theorem Frame8_scope : Frame8.C c gs0 = C5 c gs0 := rfl
theorem Frame8_current (ls : List LJ) (Ss : Layers) :
    Frame8.CU d0 P c gs0 ls Ss = cur IL CS (ls.map Prod.fst) Ss := rfl

theorem Stable8_frame (ls Ss ns) : Stable8.FR d0 P c gs0 ls Ss ns = frame8 d0 P c gs0 ls Ss ns := rfl
theorem Stable8_layout : Stable8.I d0 P = I5 d0 P := rfl
theorem Stable8_scope : Stable8.C c gs0 = C5 c gs0 := rfl
theorem Stable8_current (ls : List LJ) (Ss : Layers) :
    Stable8.CU d0 P c gs0 ls Ss = cur IL CS (ls.map Prod.fst) Ss := rfl

theorem invariant (k : Control) (F : Facts) :
    Stable8.J g d0 rows P c gs0 stack give k F ↔ Inv k F := Iff.rfl

theorem obligation_type (k : Control) (F : Facts) :
    Stable8.OB g d0 rows P c gs0 stack give post exit k F ↔
      obligation g disj post exit Inv (decode g k) F := Iff.rfl

theorem atPc_type : ∀ pc G ls nm ns, (((pc,G),ls),nm) ∈ rows → Rel nm ns →
    Inv ⟨FR ls [] ns,stack,.atPc pc⟩ (P ++ G) :=
  Stable8.SAt' g d0 rows P c gs0 stack give

end Core0.GraphPrivate.Contracts
