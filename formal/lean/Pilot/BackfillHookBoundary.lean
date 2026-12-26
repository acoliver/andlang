import Pilot.BackfillFlagCases
import Pilot.BackfillModulesProofs

set_option autoImplicit false

namespace Core0.HookBoundary
open Pilot.Memory Pilot.Ownership CallGraph CallCases LastCases Modular
open FlagCases (live vacant)
open DropCases (hooked ordinaryLayout)

def d := descriptor [(.byTake, pair)] (.owned intTy)
def select_body (part : Bool) : Program :=
  ⟨[(d, 1), (d, 3)], ([.eval (.call (if part then 1 else 0) [.takeMove x]) .give,
    .eval (.atom (.move x)) (.ignore 2), ret,
    .eval (.atom (.move (fieldPlace .Snd))) (.ignore 4), ret] : List Node).get?, fun _ => none⟩
def gone : Facts := [mark false pair]
def split_slot : Facts := [.record (.int true) (.int false)]
def admitted_entry : Domain := fun _ _ P c gs _ => P = gone ∧ c = Core2.emptyScope ∧ gs = [none]
def result0 (v : Value) (F : Facts) := shape v = intTy ∧ F = gone

theorem both (b : Bool) : library (select_body b) admitted_entry := by
  intro fn pc mem
  change (fn, pc) ∈ [(d, 1), (d, 3)] at mem
  simp only [List.mem_cons, List.not_mem_nil, or_false, Prod.mk.injEq] at mem
  rcases mem with ⟨rfl, rfl⟩ | ⟨rfl, rfl⟩
  all_goals
    rintro P c gs ⟨f, sig, grants, dst⟩ tail ⟨rfl, rfl, rfl⟩ _ hs hg _
    change sig = d at hs
    change grants = [none] at hg
    subst sig grants
    apply segments _ _ _ _ root
    · intro _ _ h; exact False.elim h
    refine ⟨16, ?_⟩
  · refine ⟨gone, pairFacts, pair, gone, rfl, rfl,
      ⟨rfl, .move (old := mark true pair) rfl rfl ⟨rfl, rfl⟩ rfl⟩, ?_⟩
    intro _ _ _
    refine ⟨gone, gone, intTy, gone, rfl, rfl, ⟨rfl, .literal⟩, ?_⟩
    intro v _ hv
    change v = .int 7 at hv
    subst v
    exact ⟨by change 1 ≤ 2; decide, .byValue intTy (.int 7) rfl rfl⟩
  · refine ⟨gone, pairFacts, intTy, split_slot, rfl, rfl,
      ⟨rfl, .move (old := .int true) rfl rfl rfl rfl⟩, ?_⟩
    intro _ _ _
    refine ⟨gone, split_slot, intTy, split_slot, rfl, rfl, ⟨rfl, .literal⟩, ?_⟩
    intro v _ hv
    change v = .int 7 at hv
    subst v
    exact ⟨by change 1 ≤ 2; decide, .byValue intTy (.int 7) rfl rfl⟩

theorem inputs0 (P : Facts) : Core2.inputsOk P Core2.emptyScope d [none] := by
  refine ⟨?_, ?_, ?_⟩
  · intro g h; cases h
  · intro guard h; cases h
  · intro n pm t m hp hm
    match n with
    | 0 => cases hp; cases hm
    | 1 | _+2 => cases hp

set_option maxHeartbeats 1500000 in
theorem ordinary (b : Bool) : certified (select_body b) result0 0 pairFacts := by
  apply link _ admitted_entry _ _ _ (both b)
  apply segments _ _ _ _ root
  · intro _ _ h; exact False.elim h
  cases b
  all_goals
    refine ⟨18, inputs0 _, [], pairFacts, pair, gone, rfl, rfl,
      ⟨rfl, .move (old := mark true pair) rfl rfl ⟨rfl, rfl⟩ rfl⟩, ?_⟩
    intro v hv readOk; clear readOk
    cases v <;> try cases hv
    rename_i a z
    cases a <;> cases z <;> try cases hv
  all_goals
    rename_i a z
    have matched : Matches (d.parameters.map Core1.paramFact) [occupied (.record (.int a) (.int z))] :=
      .cons (.record (.int (fun _ => ⟨a, rfl⟩)) (.int (fun _ => ⟨z, rfl⟩))) .nil
    refine ⟨inputs0 _, True.intro, matched, _, ⟨(CallGraph.start 0).here, d, [none], .give⟩, [],
      ?_, ⟨rfl, rfl, rfl⟩, inputs0 _, rfl, rfl, rfl, rfl, True.intro, ?_⟩
    · first | exact List.Mem.head _ | exact List.Mem.tail _ (List.Mem.head _)
    intro j F r
    cases r with
    | byValue t v sig h =>
      change Core1.Result.owned intTy = .owned t at sig
      cases sig
      exact ⟨h, rfl⟩
    | byView _ _ _ _ _ _ _ sig | byScoped _ _ _ _ _ _ _ _ _ sig => cases sig

theorem same_result (b : Bool) (a z : Int) : CallCases.run (select_body b) never (FlagCases.live a z) =
    some (.done (.int 7) vacant []) := by cases b <;> rfl

theorem whole_allowed (a z : Int) : DropCases.run hooked never (select_body false) (FlagCases.live a z) =
    some (.done (.int 7) vacant []) := rfl

theorem field_blocked (a z : Int) : DropCases.run hooked never (select_body true) (FlagCases.live a z) =
    some .wrong := rfl

theorem plain_field (a z : Int) : ∃ trace, DropCases.run ordinaryLayout never (select_body true)
    (FlagCases.live a z) = some (.done (.int 7) vacant trace) := by exact ⟨_, rfl⟩

theorem no_hook_certificate (a z : Int) (post : Value → Facts → Prop)
    (inv : Control → Facts → Prop) (R : Flags.refinement) (C : Flags.closed hooked (select_body true) post inv R) :
    ¬ Flags.admitted_state inv R (CallGraph.start 0) (FlagCases.live a z) :=
  fun h => Flags.prefixes _ _ _ _ _ C never 100 _ _ [] .wrong h (field_blocked a z)

def follow : Nat → Effects.Outcome Control → Effects.Outcome Control
  | n+1, .more M log k => follow n (Effects.execute never (decode (select_body true) k) M log)
  | _, r => r

def at_pop : Control :=
  ⟨⟨Core2.calleeLayout 1 d, Core2.calleeScope Core2.emptyScope [none], [], Live.empty⟩,
    [⟨(CallGraph.start 0).here, d, [none], .give⟩], .unwind (.ret (.int 7)) []⟩
def half (a : Int) : Store := vacant ++ [.record (.int (some a)) (.int none)]

theorem ordinary_pop (a z : Int) : follow 12 (.more (FlagCases.live a z) [] (CallGraph.start 0)) =
    .more (half a) [] at_pop := rfl

theorem half_forbidden (a : Int) : ¬ Lifetime.permitted hooked (half a)
    (Lifetime.requestOf (decode (select_body true) at_pop)) := by
  intro h
  have bad := h _ (List.Mem.head _)
  cases bad

end Core0.HookBoundary

namespace Core0.HookBoundaryAssumptions
open HookBoundary

def audited := PProd.mk (PProd.mk (PProd.mk (PProd.mk (PProd.mk (PProd.mk (PProd.mk
  (PProd.mk both ordinary) same_result) whole_allowed) field_blocked) plain_field)
  no_hook_certificate) ordinary_pop) half_forbidden

end Core0.HookBoundaryAssumptions
