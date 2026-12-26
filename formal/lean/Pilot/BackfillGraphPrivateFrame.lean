import Pilot.BackfillGraphPrivate

set_option autoImplicit false
namespace Core0.GraphPrivate
open Pilot.Memory Pilot.Ownership CallGraph GraphCheck GraphForward GraphNested GraphScope GraphRegion GraphView GraphJobs GraphNames GraphIndex
open Core1 (Grant subplace localPlace paramFact)
open Core2 (Definition Scope Argument protect authorize inputsOk)

variable (g : Program) (d0 : Definition) (rows : List Row8)
variable (P : Facts) (c : Scope) (gs0 : List (Option Grant)) (stack : List Saved)
variable (give : Kont)
namespace Frame8
abbrev FR (ls : List LJ) (Ss : Layers) (ns : Live.Names) : Activation :=
  frame8 d0 P c gs0 ls Ss ns
abbrev I : Core1.Layout := I5 d0 P
abbrev C : Scope := C5 c gs0
abbrev CU (ls : List LJ) (Ss : Layers) : Scope :=
  cur (I5 d0 P) (C5 c gs0) (ls.map Prod.fst) Ss
end Frame8

section
local notation "FR" => Frame8.FR d0 P c gs0
local notation "IL" => Frame8.I d0 P
local notation "CS" => Frame8.C c gs0

def idx8 (ls : List LJ) (nm : snm) (G : Facts) (k : Sink) (z : Int) :=
  match k with
  | .indexInto n p q => idxCheck d0 rows ls nm G false n p q z
  | .indexMut n p q => idxCheck d0 rows ls nm G true n p q z
  | _ => false

-- Keep the continuations transparent and separate from the inductive signatures.
abbrev argumentKont8 (ls : List LJ) (layers : Layers) (t : Ty)
    (ps : Core1.Formals) (args : List Argument) (fin : Facts → Bool) : Kont :=
  fun u G => shapeEq u t && args5 (eval5 g d0 (ls.map Prod.fst) layers) d0
    (ls.map Prod.fst) layers ps args G fin

abbrev unwindKont8 (ls : List LJ) (why : Exit) (nm : snm) (G : Facts) : Bool :=
  unw8 g d0 rows give ls nm G (symWhy why)

abbrev atKont8 (ls : List LJ) (q : Nat) (nm : snm) (G : Facts) : Bool :=
  present8 rows q G ls nm

abbrev installWrite8 (ls : List LJ) (nm : snm) (G : Facts) (a : access) (t : Ty)
    (rest : List Job) (K : snm → Facts → Bool) : Bool :=
  match top_write d0 (ls.map Prod.fst) (nl nm) G a t with
  | some H => jobs8 d0 (ls.map Prod.fst) false rest nm H K
  | none => false

abbrev breakWrite8 (ls : List LJ) (nm : snm) (G : Facts) (a : access) (t : Ty) (q : Nat) : Bool :=
  match top_write d0 (ls.map Prod.fst) (nl nm) G a t with
  | some H => present8 rows q H ls nm
  | none => false

inductive ctx8 (ls : List LJ) (nm : snm) : Layers → Sink → Kont → Prop where
  | top (k) : ctx8 ls nm [] k (sink8 g d0 rows give ls nm k)
  | argument (Ss k K d entry tr L gsym done t ps args slots) :
      ctx8 ls nm Ss k K → (d,entry) ∈ g.functions → d.returns = .owned tr →
      done ++ (.byTake,t) :: ps = d.parameters → Matches (done.map paramFact) slots →
      (∀ y ∈ L, valid d0 y = true) → disjointGrants (realG3 IL CS gsym) →
      (∀ x, some x ∈ gsym → entryOk d0 (ls.map Prod.fst) x) →
      ctx8 ls nm (L :: Ss) (.argument d entry ps args slots (realG3 IL CS gsym)
        (Frame8.CU d0 P c gs0 ls Ss) k)
        (argumentKont8 g d0 ls (L :: (Ss ++ [nl nm])) t ps args
          (finK5 d0 (ls.map Prod.fst) (Ss ++ [nl nm]) d gsym tr K))
  | argumentView (d entry m tv o L gsym done t ps args slots q) :
      (d,entry) ∈ g.functions → d.returns = .view m tv o → validOriginB d.parameters d.returns = true →
      done ++ (.byTake,t) :: ps = d.parameters → Matches (done.map paramFact) slots →
      (∀ y ∈ L, valid d0 y = true) → disjointGrants (realG3 IL CS gsym) →
      (∀ x, some x ∈ gsym → entryOk d0 (ls.map Prod.fst) x) →
      ctx8 ls nm [L] (.argument d entry ps args slots (realG3 IL CS gsym)
        (Frame8.CU d0 P c gs0 ls []) (.bindView q))
        (argumentKont8 g d0 ls [L,nl nm] t ps args (finV8 d0 rows ls nm d gsym q))

inductive aft8 (ls : List LJ) : loans → Phase → Bool → (snm → Facts → Bool) → Prop where
  | unwind (why : Exit) (locks : loans) (h : isView (symWhy why) = false → locks = []) :
      aft8 ls locks (.unwind why locks) (isView (symWhy why))
        (unwindKont8 g d0 rows give ls why)
  | atPc (q : Nat) : aft8 ls [] (.atPc q) false (atKont8 rows ls q)

local notation "Ctx" => ctx8 g d0 rows P c gs0 give
local notation "Aft" => aft8 g d0 rows give
local notation "Rel" => nrel d0 IL CS

inductive inv8 : Control → Facts → Prop where
  | atPc (pc G ls nm ns) : (((pc,G),ls),nm) ∈ rows → Rel nm ns →
      inv8 ⟨FR ls [] ns,stack,.atPc pc⟩ (P ++ G)
  | compute (ls Ss e k K G nm ns) : wfl d0 (ls.map Prod.fst) → Rel nm ns →
      Ctx ls nm Ss k K → VS d0 Ss → eval8 g d0 (ls.map Prod.fst) (nl nm) Ss G e K = true →
      inv8 ⟨FR ls Ss ns,stack,.compute e k⟩ (P ++ G)
  | computeI (ls z k G nm ns) : wfl d0 (ls.map Prod.fst) → Rel nm ns → idx8 d0 rows ls nm G k z = true →
      inv8 ⟨FR ls [] ns,stack,.compute (.atom (.lit (.int z))) k⟩ (P ++ G)
  | computeView (ls fn args q G nm ns) : wfl d0 (ls.map Prod.fst) → Rel nm ns →
      viewCall8 g d0 rows ls nm G fn args q = true →
      inv8 ⟨FR ls [] ns,stack,.compute (.call fn args) (.bindView q)⟩ (P ++ G)
  | deliver (ls Ss v k K G nm ns) : wfl d0 (ls.map Prod.fst) → Rel nm ns →
      Ctx ls nm Ss k K → VS d0 Ss → K (shape v) G = true →
      inv8 ⟨FR ls Ss ns,stack,.deliver v k⟩ (P ++ G)
  | deliverI (ls z k G nm ns) : wfl d0 (ls.map Prod.fst) → Rel nm ns → idx8 d0 rows ls nm G k z = true →
      inv8 ⟨FR ls [] ns,stack,.deliver (.int z) k⟩ (P ++ G)
  | select (ls) (mutb : Bool) (n p z q t G nm ns) : wfl d0 (ls.map Prod.fst) → Rel nm ns →
      selCheck d0 rows ls nm G mutb n p q z t = true →
      inv8 ⟨FR ls [] ns,stack,if mutb then .selectingMut n p z q t else .selecting n p z q t⟩ (P ++ G)
  | unwind (ls why locks G nm ns) : wfl d0 (ls.map Prod.fst) → Rel nm ns →
      (isView (symWhy why) = false → locks = []) → unw8 g d0 rows give ls nm G (symWhy why) = true →
      inv8 ⟨FR ls [] ns,stack,.unwind why locks⟩ (P ++ G)
  | jobs (ls js locks after free K G nm ns) : wfl d0 (ls.map Prod.fst) → Rel nm ns →
      Aft ls locks after free K → jobs8 d0 (ls.map Prod.fst) free js nm G K = true →
      inv8 ⟨FR ls [] ns,stack,.jobs js locks after⟩ (P ++ G)
  | check (ls pl rest after K G nm ns) : wfl d0 (ls.map Prod.fst) → Rel nm ns →
      Aft ls [] after false K → available (P ++ G) pl → jobs8 d0 (ls.map Prod.fst) false rest nm G K = true →
      inv8 ⟨FR ls [] ns,stack,.checkPath pl (.jobs rest [] after)⟩ (P ++ G)
  | install (ls a v rest after K G nm ns) : wfl d0 (ls.map Prod.fst) → Rel nm ns →
      Aft ls [] after false K → installWrite8 d0 ls nm G a (shape v) rest K = true →
      inv8 ⟨FR ls [] ns,stack,.install a v [] (.jobs rest [] after)⟩ (P ++ G)
  | breaking (ls a v q G nm ns) : wfl d0 (ls.map Prod.fst) → Rel nm ns →
      breakWrite8 d0 rows ls nm G a (shape v) q = true →
      inv8 ⟨FR ls [] ns,stack,.breaking a v q⟩ (P ++ G)
  | gather (ls Ss k K d entry tr L gsym done ps args slots G nm ns) :
      wfl d0 (ls.map Prod.fst) → Rel nm ns → Ctx ls nm Ss k K → VS d0 Ss →
      (d,entry) ∈ g.functions → d.returns = .owned tr → done ++ ps = d.parameters →
      Matches (done.map paramFact) slots → (∀ y ∈ L, valid d0 y = true) →
      disjointGrants (realG3 IL CS gsym) → (∀ x, some x ∈ gsym → entryOk d0 (ls.map Prod.fst) x) →
      args5 (eval5 g d0 (ls.map Prod.fst) (L :: (Ss ++ [nl nm]))) d0 (ls.map Prod.fst)
        (L :: (Ss ++ [nl nm])) ps args G (finK5 d0 (ls.map Prod.fst) (Ss ++ [nl nm]) d gsym tr K) = true →
      inv8 ⟨FR ls (L :: Ss) ns,stack,.gather d entry ps args slots (realG3 IL CS gsym)
        (Frame8.CU d0 P c gs0 ls Ss) k⟩ (P ++ G)
  | gatherView (ls d entry m tv o L gsym done ps args slots q G nm ns) :
      wfl d0 (ls.map Prod.fst) → Rel nm ns → (d,entry) ∈ g.functions → d.returns = .view m tv o →
      validOriginB d.parameters d.returns = true → done ++ ps = d.parameters →
      Matches (done.map paramFact) slots → (∀ y ∈ L, valid d0 y = true) →
      disjointGrants (realG3 IL CS gsym) → (∀ x, some x ∈ gsym → entryOk d0 (ls.map Prod.fst) x) →
      args5 (eval5 g d0 (ls.map Prod.fst) [L,nl nm]) d0 (ls.map Prod.fst) [L,nl nm] ps args G
        (finV8 d0 rows ls nm d gsym q) = true →
      inv8 ⟨FR ls [L] ns,stack,.gather d entry ps args slots (realG3 IL CS gsym)
        (Frame8.CU d0 P c gs0 ls []) (.bindView q)⟩ (P ++ G)

theorem aft8_free (ls locks after free K) (h : Aft ls locks after free K) (e : free = false) : locks = [] := by
  cases h with
  | unwind _ _ cond => exact cond e
  | atPc => rfl

def settled8 (k : Sink) : Prop :=
  match k with
  | .ignore _ | .store _ _ | .test _ _ | .give | .leave | .argument .. => True
  | _ => False

theorem ctx8_settled (ls nm Ss k K t G) (h : Ctx ls nm Ss k K) (ok : K t G = true) : settled8 k := by
  cases h with
  | top => cases k <;> simp only [sink8] at ok <;> first | contradiction | trivial
  | argument => exact True.intro
  | argumentView => exact True.intro

theorem VS_names (Ss : Layers) (N : List (mode × Source)) (h : VS d0 Ss)
    (v : ∀ y ∈ N, valid d0 y = true) : VS d0 (Ss ++ [N]) := by
  intro y mem
  obtain ⟨L,ls,hy⟩ := List.mem_join.mp mem
  rcases List.mem_append.mp ls with a | b
  · exact h y (List.mem_join.mpr ⟨L,a,hy⟩)
  · exact v y (List.mem_singleton.mp b ▸ hy)

end

namespace Stable8
abbrev FR (ls : List LJ) (Ss : Layers) (ns : Live.Names) : Activation :=
  frame8 d0 P c gs0 ls Ss ns
abbrev I : Core1.Layout := I5 d0 P
abbrev C : Scope := C5 c gs0
abbrev CU (ls : List LJ) (Ss : Layers) : Scope :=
  cur (I5 d0 P) (C5 c gs0) (ls.map Prod.fst) Ss
abbrev J : Modular.Pred := inv8 g d0 rows P c gs0 stack give
abbrev OB (post : Modular.Spec) (exit : Modular.Pred) (k : Control) (F : Facts) : Prop :=
  Modular.obligation g disj post exit (J g d0 rows P c gs0 stack give) (decode g k) F
abbrev SAt' : ∀ (pc : Nat) (G : Facts) (ls : List LJ) (nm : snm) (ns : Live.Names),
    (((pc,G),ls),nm) ∈ rows → nrel d0 (I d0 P) (C c gs0) nm ns →
    J g d0 rows P c gs0 stack give ⟨FR d0 P c gs0 ls [] ns,stack,.atPc pc⟩ (P ++ G) :=
  @inv8.atPc g d0 rows P c gs0 stack give
end Stable8

local notation "FR" => Stable8.FR d0 P c gs0
local notation "IL" => Stable8.I d0 P
local notation "CS" => Stable8.C c gs0
local notation "Rel" => nrel d0 IL CS

theorem eff8 (ls Ss nm ns) (r : Rel nm ns) :
    effective (FR ls Ss ns) = protect (Stable8.CU d0 P c gs0 ls Ss) (realL IL CS (nl nm)) :=
  effective_rel d0 IL CS _ _ nm ns r

theorem eff8t (ls nm ns) (r : Rel nm ns) :
    effective (FR ls [] ns) = protect (rscope IL CS (ls.map Prod.fst)) (realL IL CS (nl nm)) :=
  eff8 d0 P c gs0 ls [] nm ns r

theorem named8 (ls Ss nm ns n e) (r : Rel nm ns) (h : snamed nm n = some e) :
    named (FR ls Ss ns) n = some e := named_rel d0 IL CS _ _ nm ns n e r h

theorem guarded8 (ls Ss nm ns Y) (r : Rel nm ns) :
    guarded (FR ls Ss ns) Y = protect Y (realL IL CS (nl nm)) := guarded_rel d0 IL CS _ Y _ nm ns r

theorem private8 (ls Ss nm ns n) (r : Rel nm ns) :
    privateAccess (FR ls Ss ns) n = match Live.extract n (sws nm) with
    | some (w,others) => some (protect (Stable8.CU d0 P c gs0 ls Ss)
        (realL IL CS (nlocks (sact nm) others)),.Owner (subplace w.root w.fields))
    | none => none := by
  unfold privateAccess Stable8.FR frame8
  simp only [r.2.1]
  cases Live.extract n (sws nm) with
  | none => rfl
  | some pair =>
    obtain ⟨w,others⟩ := pair
    simp only [guarding_rel d0 IL CS _ _ _ nm ns others r]

theorem VN (nm ns) (r : Rel nm ns) : ∀ y ∈ nl nm, valid d0 y = true := nrel_valid d0 IL CS nm ns r

theorem ready5_nil (ls Ss d gsym G) (h : ready5 d0 ls Ss d gsym G = true) : ready5 d0 ls [] d gsym G = true := by
  simp only [ready5,Bool.and_eq_true] at h ⊢
  exact ⟨⟨⟨h.1.1.1,by simp [pendOk]⟩,rfl⟩,h.2⟩

theorem atom8 (inputs : inputsOk P c d0 gs0) (dis : disjointGrants gs0)
    (ls : List LJ) (Ss : Layers) (G a t H nm ns) (w : wfl d0 (ls.map Prod.fst)) (r : Rel nm ns)
    (vs : VS d0 Ss) (h : (match (generalizing := false) Ss with
      | [] => top_atom d0 (ls.map Prod.fst) (nl nm) G a
      | _ :: _ => atomIn5 d0 (ls.map Prod.fst) (Ss ++ [nl nm]) G a) = some (t,H)) :
    Core2.atomType IL (effective (FR ls Ss ns)) P G a t H := by
  have v := VN d0 P c gs0 nm ns r
  cases Ss with
  | nil =>
    rw [eff8t d0 P c gs0 ls nm ns r]
    exact top_atom_sound P c d0 gs0 inputs dis _ _ G a t H w v h
  | cons L Ss =>
    rw [eff8 d0 P c gs0 ls _ nm ns r]
    exact atom_same _ _ _ _ _ _ _ _ (same_sym _ _ (eff_same IL CS _ (L :: Ss) (nl nm)))
      (nestedAtom5 P c d0 gs0 inputs dis _ _ G a t H w (VS_names d0 _ _ vs v) h)

theorem pushed_inputs (inputs : inputsOk P c d0 gs0) (dis : disjointGrants gs0)
    (ls : List LJ) (Ss d gsym G nm ns) (w : wfl d0 (ls.map Prod.fst)) (r : Rel nm ns) (vs : VS d0 Ss)
    (ent : ∀ x, some x ∈ gsym → entryOk d0 (ls.map Prod.fst) x)
    (ok : ready5 d0 (ls.map Prod.fst) (Ss ++ [nl nm]) d gsym G = true)
    (dg : disjointGrants (realG3 IL CS gsym)) :
    inputsOk (P ++ G) (protect (Stable8.CU d0 P c gs0 ls Ss) (realL IL CS (nl nm))) d (realG3 IL CS gsym) :=
  inputs_same _ _ _ _ _ (same_sym _ _ (eff_same IL CS _ Ss (nl nm)))
    (nestedInputs5 P c d0 gs0 inputs dis _ _ d gsym G w
      (VS_names d0 _ _ vs (VN d0 P c gs0 nm ns r)) ent ok dg)

end Core0.GraphPrivate
