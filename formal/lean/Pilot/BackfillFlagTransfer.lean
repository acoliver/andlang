import Pilot.BackfillFlagLink
import Pilot.BackfillFlagCases

set_option autoImplicit false
namespace Core0.FlagTransfer
open Pilot.Memory Pilot.Ownership CallGraph CallCases LastCases FlagCases
open DropCases (hooked)
open Core2 (emptyScope inputsOk)
open Modular (Domain Pred root)

def d := descriptor [(.byTake, pair)] (.owned intTy)
def g : Program := ⟨[(d, 1)], ([.eval (.call 0 [.takeMove x]) .give,
  .eval (.atom (.lit (.int 7))) .give] : List Node).get?, fun _ => none⟩
def cleared : Facts := [mark false pair]
def domain0 : Domain := fun _ _ P c grants _ => P = cleared ∧ c = emptyScope ∧ grants = [none]
def post0 (v : Value) (F : Facts) := shape v = intTy ∧ F = cleared

def flags (k : Control) (M : Store) : Prop :=
  match k.callers with
  | [] => match k.doing with
    | .deliver _ (.argument ..) | .gather _ _ [] _ _ _ _ _ => M = vacant
    | _ => whole k M
  | [_] => ∃ a b, M = vacant ++ FlagCases.live a b
  | _ => False

theorem inputs (P : Facts) : inputsOk P emptyScope d [none] := by
  refine ⟨?_, ?_, ?_⟩
  · intro _ h; cases h
  · intro _ h; cases h
  · intro n pm t m hp hm
    match n with
    | 0 => cases hp; cases hm
    | 1 | _+2 => cases hp

theorem returned (f : Activation) (v : Value) (dst : Sink) :
    flags ⟨f, [], .deliver v dst⟩ vacant := by
  cases dst <;> first | rfl | exact whole.ClearFlag _

local macro "tickTransfer" : tactic => `(tactic|
  (refine And.intro ?_ ?_
   · intro M flag
     first
       | (change False at flag; cases flag)
       | (change M = vacant at flag; subst M)
       | (change ∃ a b, M = vacant ++ FlagCases.live a b at flag; obtain ⟨a, b, rfl⟩ := flag)
       | cases flag
     all_goals constructor
     all_goals first
       | exact True.intro
       | rfl
       | (intro item mem; cases mem with
          | head => rfl
          | tail _ bad => cases bad)
       | (intro fails log N t j e; cases e <;> first
          | rfl
          | exact whole.SetFlag _ _ _
          | exact whole.ClearFlag _
          | exact ⟨_, _, rfl⟩
          | exact returned _ _ _)))

set_option maxHeartbeats 4000000 in
theorem callee : FlagLink.function_ok hooked flags g domain0 d 1 := by
  rintro P c G ⟨f, sig, grants, dst⟩ tail ⟨rfl, rfl, rfl⟩ _ hd hg _
  change sig = d at hd
  change grants = [none] at hg
  subst sig grants
  apply FlagLink.straight
  refine ⟨10, ?_⟩
  cases tail
  all_goals
    repeat tickTransfer
    refine ⟨cleared, pairFacts, intTy, pairFacts, rfl, rfl, ⟨rfl, .literal⟩, ?_⟩
    intro v _ hv
    change v = .int 7 at hv
    subst v
    tickTransfer
    refine ⟨?_, Nat.le_succ 1, .byValue intTy _ rfl rfl⟩
    intro M h
  all_goals first | (change False at h; cases h) | skip
  obtain ⟨a, b, rfl⟩ := h
  constructor
  · intro item mem
    change item ∈ [(1, Destruction.Cell.pair (some 8) (.leaf 10) (.leaf 11))] at mem
    cases List.mem_singleton.mp mem
    rfl
  · intro fails log N t j e
    cases e
    exact returned f (.int 7) dst

set_option maxHeartbeats 5000000 in
theorem caller_proof : FlagLink.proves hooked flags g domain0 post0 root (CallGraph.start 0) pairFacts := by
  apply FlagLink.straight
  refine ⟨18, ?_⟩
  repeat tickTransfer
  refine ⟨inputs _, ?_⟩
  repeat tickTransfer
  refine ⟨[], pairFacts, pair, cleared, rfl, rfl,
    ⟨rfl, .move (old := mark true pair) rfl rfl ⟨rfl, rfl⟩ rfl⟩, ?_⟩
  intro v hv _
  cases v with
  | int | unit => cases hv
  | record a b =>
    cases a <;> cases b <;> try cases hv
    repeat tickTransfer
    refine ⟨inputs _, True.intro, All₂.cons (.record (.int (fun _ => ⟨_, rfl⟩))
      (.int (fun _ => ⟨_, rfl⟩))) .nil, 1, ⟨(CallGraph.start 0).here, d, [none], .give⟩,
      [], .head _, ⟨rfl, rfl, rfl⟩, inputs _, rfl, rfl, rfl, rfl, True.intro, ?_⟩
    intro k F result
    cases result with
    | byView _ _ _ _ _ _ _ sig | byScoped _ _ _ _ _ _ _ _ _ sig => cases sig
    | byValue t w sig hw =>
      cases sig
      repeat tickTransfer
      refine ⟨?_, hw, rfl⟩
      intro M h
      cases h <;> constructor
      all_goals first
        | (intro item mem; change item ∈ [] at mem; cases mem)
        | (intro item mem; cases mem with
           | head => rfl
           | tail _ bad => cases bad)
        | (intro fails log N t j e; cases e)

theorem linked_flags : ∃ inv : Pred, inv (CallGraph.start 0) pairFacts ∧ Flags.closed hooked g post0 inv flags := by
  refine FlagLink.link _ _ _ _ _ _ _ ?_ caller_proof
  intro fn pc h
  change (fn, pc) ∈ [(d, 1)] at h
  simp only [List.mem_singleton, Prod.mk.injEq] at h
  obtain ⟨rfl, rfl⟩ := h
  exact callee

theorem safe_prefix (a b : Int) (fails : Nat → Bool) (fuel : Nat) (out : Effects.Outcome Control)
    (e : Lifetime.observe fuel hooked fails g (CallGraph.start 0) (FlagCases.live a b) [] = some out) : out ≠ .wrong := by
  intro bad
  subst out
  obtain ⟨inv, entry, closed⟩ := linked_flags
  have matched : Matches pairFacts (FlagCases.live a b) :=
    .cons (.record (.int (fun _ => ⟨a, rfl⟩)) (.int (fun _ => ⟨b, rfl⟩))) .nil
  exact Flags.prefixes _ _ _ _ _ closed _ _ _ _ _ _
    ⟨⟨pairFacts, matched, entry⟩, whole.SetFlag _ a b⟩ e

theorem once : DropCases.run hooked never g pairStore = some (.done (.int 7) vacant
    [.user 8, .destroy 10, .destroy 11, .retire 1]) := rfl
theorem abort : DropCases.run hooked (fun n => 8 == n) g pairStore =
    some (.aborted (.hookPanic 8) (vacant ++ pairStore) [.user 8]) := rfl

def pop : Control := ⟨⟨Core2.calleeLayout 1 d, Core2.calleeScope emptyScope [none], [], Live.empty⟩,
  [⟨(CallGraph.start 0).here, d, [none], .give⟩], .unwind (.ret (.int 7)) []⟩
def half : Store := vacant ++ [.record (.int (some 3)) (.int none)]

theorem cannot_weaken (R : Flags.refinement) (h : R pop half) : ¬ Flags.valid hooked g R pop := by
  intro valid
  have bad := (valid half h).1 _ (.head _)
  cases bad

end Core0.FlagTransfer
