import Pilot.BackfillFlags
import Pilot.BackfillDropCases

set_option autoImplicit false

namespace Core0.FlagCases
open Pilot.Memory Pilot.Ownership CallGraph CallCases LastCases
open DropCases (hooked)

def live (a b : Int) : Store := [.record (.int (some a)) (.int (some b))]
def vacant : Store := [.record (.int none) (.int none)]

inductive whole : Control → Store → Prop where
  | SetFlag (k a b) : whole k (live a b)
  | ClearFlag (k) : whole k vacant

def take := Node.eval (.atom (.move x)) .give
def always := graph [take]
def conditional := graph [.eval (.atom (.copyInt (.Owner (fieldPlace .Fst)))) (.test 1 2),
  take, .eval (.atom (.lit pairValue)) .give]
def post (v : Value) (_ : Facts) := shape v = pair

-- Check permission and the store of every ordinary successor at each step.
local macro "tickFlag" : tactic => `(tactic|
  (refine And.intro ?_ ?_
   · intro M flag
     cases flag <;> constructor
     all_goals first
       | exact True.intro
       | rfl
       | (intro item mem; change item ∈ [] at mem; cases mem)
       | (intro item mem; cases mem with
          | head => rfl
          | tail _ bad => cases bad)
       | (intro fails log N t j e; cases e <;> first | exact whole.SetFlag _ _ _ | exact whole.ClearFlag _)))

set_option maxHeartbeats 2000000 in
theorem whole_move : Flags.finite hooked always post whole (CallGraph.start 0) pairFacts := by
  refine ⟨12, ?_⟩
  repeat tickFlag
  refine ⟨[], pairFacts, pair, [mark false pair], rfl, rfl,
    ⟨rfl, .move (old := mark true pair) rfl rfl ⟨rfl, rfl⟩ rfl⟩, ?_⟩
  intro v hv readOk; clear readOk
  repeat tickFlag
  exact hv

set_option maxHeartbeats 4000000 in
theorem conditional_move : Flags.finite hooked conditional post whole (CallGraph.start 0) pairFacts := by
  refine ⟨18, ?_⟩
  repeat tickFlag
  refine ⟨[], pairFacts, intTy, pairFacts, rfl, rfl,
    ⟨rfl, .copy (p := fieldPlace .Fst) (via := []) rfl rfl⟩, ?_⟩
  intro v hv readOk; clear readOk
  cases v with
  | unit | record => cases hv
  | int z =>
    cases z
    rename_i n
    cases n
    all_goals repeat tickFlag
    · refine ⟨[], pairFacts, pair, pairFacts, rfl, rfl, ⟨rfl, .literal⟩, ?_⟩
      intro w _ hw
      change w = pairValue at hw
      subst w
      repeat tickFlag
      rfl
    all_goals
      refine ⟨[], pairFacts, pair, [mark false pair], rfl, rfl,
        ⟨rfl, .move (old := mark true pair) rfl rfl ⟨rfl, rfl⟩ rfl⟩, ?_⟩
      intro w hw _
      repeat tickFlag
      exact hw

theorem hooked_closed (g : Program) (h : g = always ∨ g = conditional) :
    ∃ inv, Flags.closed hooked g post inv whole ∧ inv (CallGraph.start 0) pairFacts := by
  refine ⟨_, Flags.finite_closed hooked g post whole, ?_⟩
  rcases h with rfl | rfl
  · exact whole_move
  · exact conditional_move

theorem checked_runs (g : Program) (h : g = always ∨ g = conditional) (a b : Int)
    (fails : Nat → Bool) (fuel : Nat) (out : Effects.Outcome Control)
    (e : Lifetime.observe fuel hooked fails g (CallGraph.start 0) (live a b) [] = some out) :
    out ≠ .wrong := by
  intro bad
  subst out
  obtain ⟨inv, closed, entry⟩ := hooked_closed g h
  have matched : Matches pairFacts (live a b) :=
    .cons (.record (.int (fun _ => ⟨a, rfl⟩)) (.int (fun _ => ⟨b, rfl⟩))) .nil
  exact Flags.prefixes _ _ _ _ _ closed _ _ _ _ _ _
    ⟨⟨pairFacts, matched, entry⟩, whole.SetFlag _ a b⟩ e

theorem moved_skips_hook : DropCases.run hooked never conditional pairStore =
    some (.done pairValue vacant []) := rfl

theorem retained_runs_hook : DropCases.run hooked never conditional (live 0 4) =
    some (.done pairValue (live 0 4) [.user 8, .destroy 10, .destroy 11, .retire 0]) := rfl

theorem retained_can_abort : DropCases.run hooked (fun n => 8 == n) conditional (live 0 4) =
    some (.aborted (.hookPanic 8) (live 0 4) [.user 8]) := rfl

theorem half_rejected (k : Control) : ¬ whole k [.record (.int (some 3)) (.int none)] := by
  intro h
  cases h

end Core0.FlagCases

namespace Core0.FlagCasesAssumptions
open FlagCases

def audited := PProd.mk (PProd.mk (PProd.mk (PProd.mk (PProd.mk (PProd.mk (PProd.mk
  Flags.step Flags.prefixes) hooked_closed) checked_runs) moved_skips_hook) retained_runs_hook)
  retained_can_abort) half_rejected

end Core0.FlagCasesAssumptions
