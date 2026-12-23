import Pilot.Adequacy

namespace D028
universe u v
namespace Bounded
open Finite
variable {X : Type u} {Y : Type v} (xs : List X) (ys : List Y) (req adm : X → Bool)
  (law : X → Y → Bool) (rs : List (Clause X Y)) (obs : X → Y → Nat)

abbrev Candidate (X : Type u) (Y : Type v) := X × Y × Y
def outputPairs := ys.bind fun y => ys.map fun z => (y,z)
def candidates := xs.bind fun x => (outputPairs ys).map fun yz => (x,yz)
def candidateOk (w : Candidate X Y) :=
  let (x,y,z) := w
  req x && adm x && active rs x && allows rs x y && allows rs x z && !(obs x y == obs x z)
def search := (candidates xs ys).find? (candidateOk req adm rs obs)
def realWitness (w : Candidate X Y) :=
  let (x,y,z) := w
  x ∈ xs ∧ req x = true ∧ adm x = true ∧ active rs x = true ∧
  y ∈ ys ∧ z ∈ ys ∧ allows rs x y = true ∧ allows rs x z = true ∧ obs x y ≠ obs x z
def universal := ∀ x y z, x ∈ xs → req x = true → adm x = true → active rs x = true →
  y ∈ ys → z ∈ ys → allows rs x y = true → allows rs x z = true → obs x y = obs x z
def noWitness := (search xs ys req adm rs obs).isNone
def accept (requested : Bool) :=
  adequate xs ys req adm law rs && (!requested || noWitness xs ys req adm rs obs)

theorem outputPairsIff (y z : Y) : (y,z) ∈ outputPairs ys ↔ y ∈ ys ∧ z ∈ ys := by
  simp [outputPairs,List.mem_bind,List.mem_map]
theorem candidatesIff (x : X) (y z : Y) :
    (x,y,z) ∈ candidates xs ys ↔ x ∈ xs ∧ y ∈ ys ∧ z ∈ ys := by
  simp [candidates,List.mem_bind,List.mem_map,outputPairsIff]
theorem candidateOkIff (x : X) (y z : Y) :
    candidateOk req adm rs obs (x,y,z) = true ↔
    req x = true ∧ adm x = true ∧ active rs x = true ∧
    allows rs x y = true ∧ allows rs x z = true ∧ obs x y ≠ obs x z := by
  simp [candidateOk,and_assoc]
theorem searchSound (w : Candidate X Y) (h : search xs ys req adm rs obs = some w) :
    realWitness xs ys req adm rs obs w := by
  obtain ⟨x,y,z⟩ := w
  unfold search at h
  obtain ⟨hx,hy,hz⟩ := (candidatesIff xs ys x y z).mp (List.mem_of_find?_eq_some h)
  obtain ⟨hr,ha,hc,rest⟩ := (candidateOkIff req adm rs obs x y z).mp (List.find?_some h)
  exact ⟨hx,hr,ha,hc,hy,hz,rest⟩
theorem noWitnessUniversal :
    search xs ys req adm rs obs = none ↔ universal xs ys req adm rs obs := by
  constructor
  · intro h x y z hx hr ha hc hy hz ay az
    unfold search at h
    have m := (candidatesIff xs ys x y z).mpr ⟨hx,hy,hz⟩
    have no := List.find?_eq_none.mp h _ m
    exact Classical.byContradiction fun ne =>
      no ((candidateOkIff req adm rs obs x y z).mpr ⟨hr,ha,hc,ay,az,ne⟩)
  · intro h
    cases e : search xs ys req adm rs obs with
    | none => rfl
    | some w =>
      obtain ⟨x,y,z⟩ := w
      obtain ⟨hx,hr,ha,hc,hy,hz,ay,az,ne⟩ := searchSound xs ys req adm rs obs _ e
      exact (ne (h x y z hx hr ha hc hy hz ay az)).elim
theorem noWitnessNone :
    noWitness xs ys req adm rs obs = true ↔ search xs ys req adm rs obs = none := by
  simp [noWitness]
theorem strictAcceptance (requested : Bool) :
    accept xs ys req adm law rs obs requested = true ↔
    meaning xs ys req adm law rs ∧ (requested = true → universal xs ys req adm rs obs) := by
  rw [accept, Bool.and_eq_true, exactCheck, implication, noWitnessNone, noWitnessUniversal]
end Bounded

namespace DebitControls
open Debit Debit.Outcome
abbrev Input := Nat × Nat × Nat
def tx : Input := (100,30,2)
def inputUniverse := [tx]
def outputs := [paid 68, paid 70]
def allInputs (_ : Input) := true
def required : Input → Bool := allInputs
def admitted : Input → Bool := allInputs
def weakB (x : Input) : Outcome → Bool
  | paid n => decide (n < x.1)
  | nsf n => n == x.1
def exactMoney (x : Input) (r : Outcome) :=
  let (b,w,f) := x
  match r with
  | paid n => n == b - (w + f) && decide (w + f ≤ b)
  | nsf n => n == b && decide (b < w + f)
theorem weakSpec (b w f : Nat) (r : Outcome) : weakB (b,w,f) r = true ↔ weak b r := by
  cases r <;> simp [weakB,weak]
theorem moneySpec (b w f : Nat) (r : Outcome) :
    exactMoney (b,w,f) r = true ↔ requirement b w f r := by
  cases r <;> simp [exactMoney,requirement,and_comm]
def amount (_ : Input) : Outcome → Nat
  | paid n | nsf n => n
def tagOnly (_ : Input) (r : Outcome) := if tag r then 1 else 0
def success (_ : Input) (r : Outcome) := tag r
def wrong (_ : Input) : Outcome → Bool
  | paid n => n == 70
  | nsf _ => false
def rules (post : Input → Outcome → Bool) : List (Finite.Clause Input Outcome) := [⟨admitted,post⟩]
def search (post : Input → Outcome → Bool) :=
  Bounded.search inputUniverse outputs required admitted (rules post)
def accept (post law : Input → Outcome → Bool) :=
  Bounded.accept inputUniverse outputs required admitted law (rules post)

theorem feePair : search weakB amount = some (tx,paid 68,paid 70) := rfl
theorem rejectWeak : accept weakB exactMoney amount false = false := rfl
theorem forgetAmount : search weakB tagOnly = none ∧ accept weakB success amount true = false ∧
    accept weakB success tagOnly true = true ∧ accept weakB exactMoney tagOnly true = false := by decide
theorem positive : search exactMoney amount = none ∧ accept exactMoney exactMoney amount true = true :=
  ⟨rfl,rfl⟩
theorem deterministicWrong : search wrong amount = none ∧ accept wrong exactMoney amount true = false :=
  ⟨rfl,rfl⟩
end DebitControls

namespace Choice
open Finite.Boundary
def obs (_ y : Bool) := if y then 1 else 0
def accept := Bounded.accept both both allB allB (fun _ _ => true) [loose] obs
theorem intentional : Bounded.search both both allB allB [loose] obs = some (false,false,true) ∧
    accept false = true ∧ accept true = false := by decide

def strict (xs ys : List Bool) (adm : Bool → Bool) (rs : List (Finite.Clause Bool Bool)) :=
  Bounded.accept xs ys allB adm (· == ·) rs obs true
theorem noVacuity :
    strict [] both allB [right] = false ∧
    Bounded.accept both both noneB allB (· == ·) [right] obs true = false ∧
    strict both both noneB [right] = false ∧ strict both both allB [] = false ∧
    strict both [] allB [right] = false ∧ strict both both allB [yes,no,wrong] = false ∧
    strict both both allB [yes,no] = true := by decide
end Choice
end D028
