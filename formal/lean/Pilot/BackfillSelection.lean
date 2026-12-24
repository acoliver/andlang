import Pilot.BackfillLastCasesGraphs
import Pilot.BackfillCallCasesProofs

set_option autoImplicit false

namespace Core0.Selection
open Pilot.Memory Pilot.Ownership CallGraph CallCases LastCases

theorem elementInt (t : Ty) (fs : path) (h : fs ∈ elements t) : getFields fs t = some intTy := by
  induction t generalizing fs with
  | int _ =>
    simp only [elements, List.mem_singleton] at h
    subst fs
    rfl
  | unit _ => cases h
  | record l r left right =>
    simp only [elements, List.mem_append, List.mem_map] at h
    rcases h with ⟨p, hp, rfl⟩ | ⟨p, hp, rfl⟩
    · exact left p hp
    · exact right p hp

theorem selectionFor (bind : Nat → place → path → Job) (n : Nat) (p : place) (i q : Nat)
    (t : Ty) (go : Phase → Control) :
    match selectWith bind n p i q t go with
    | .panic r => Panics.defined r ∧ r = .badIndex i (elements t).length
    | .next k => i < (elements t).length ∧
        ∃ fs, (elements t)[i]? = some fs ∧ getFields fs t = some intTy ∧
          k = go (.jobs [bind n p fs] [] (.atPc q))
    | _ => False := by
  by_cases h : i < (elements t).length
  · simp only [selectWith, if_pos h, List.getElem?_eq_getElem h]
    exact ⟨h, _, rfl, elementInt t _ (List.getElem_mem _ _ h), rfl⟩
  · simp only [selectWith, if_neg h]
    exact ⟨Nat.le_of_not_lt h, True.intro⟩

theorem selectionExact (n : Nat) (p : place) (i q : Nat) (t : Ty) (go : Phase → Control) :
    match select n p i q t go with
    | .panic r => Panics.defined r ∧ r = .badIndex i (elements t).length
    | .next k => i < (elements t).length ∧
        ∃ fs, (elements t)[i]? = some fs ∧ getFields fs t = some intTy ∧
          k = go (.jobs [.watch n p fs] [] (.atPc q))
    | _ => False := selectionFor .watch n p i q t go

def first := graph
  [.openRegion .block 1, .eval (.atom (.lit (.int 0))) (.indexInto 0 x 2),
   .defer [clear] 3, .perform (.touch 0) 4, .perform (.last 0) 5, ret]

theorem firstChecks : certified first restored 0 full := by
  apply finiteEntry _ _ _ _ 40
  refine ⟨[], full, intTy, full, rfl, rfl, ⟨rfl, .literal⟩, ?_⟩
  intro index _ hi
  change index = .int 0 at hi
  subst index
  refine ⟨.int true, rfl, ⟨.int true, rfl, rfl⟩, ⟨.int true, rfl, rfl⟩, ?_⟩
  refine ⟨[], full, intTy, full, rfl, rfl, ⟨rfl, .copy (p := x) (via := []) rfl rfl⟩, ?_⟩
  intro _ _ _
  refine ⟨[], full, intTy, full, rfl, rfl, ⟨rfl, .literal⟩, ?_⟩
  intro v _ hv
  change v = .int 7 at hv
  refine ⟨[], full, intTy, full, rfl, rfl, ⟨rfl, .literal⟩, ?_⟩
  intro w _ hw
  change w = .int 0 at hw
  subst w
  exact ⟨[], full, full, rfl, rfl, ⟨⟨x, [], rfl⟩,
    .owner (p := x) (via := []) (old := .int true) rfl rfl rfl rfl⟩, hv, rfl⟩

def conflict := graph
  [.eval (.atom (.lit (.int 0))) (.indexInto 0 x 1), .perform changeOther 2,
   .perform (.touch 0) 3, ret]

theorem indexedBad (post : Value → Facts → Prop) : ¬ certified conflict post 0 pairFacts := by
  intro cert
  have matched : Matches pairFacts pairStore :=
    All₂.cons (.record (.int (fun _ => ⟨3, rfl⟩)) (.int (fun _ => ⟨4, rfl⟩))) .nil
  exact graphSafety conflict post 0 pairFacts cert never 80 pairStore .wrong matched rfl

def dynamic := graph
  [.openRegion .block 1, .defer [.hook 9] 2,
   .eval (.atom (.move (1, []))) (.indexInto 0 x 3), .readNamed 0 .give]

def input (z : Int) := pairStore ++ [occupied (.int z)]
def moved : Store := pairStore ++ [.int none]

theorem selectsSecond : run dynamic never (input 1) = some (.done (.int 4) moved [.user 9]) := rfl

theorem atLength : run dynamic never (input 2) = some (.aborted (.badIndex 2 2) moved []) := rfl

-- Lowering must convert a signed index before the graph sees it.
theorem malformedSigned : run dynamic never (input (-1)) = some .wrong := rfl

theorem convertedMax : run dynamic never (input 18446744073709551615) =
    some (.aborted (.badIndex 18446744073709551615 2) moved []) := rfl

end Core0.Selection
