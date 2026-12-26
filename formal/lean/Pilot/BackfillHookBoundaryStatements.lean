import Pilot.BackfillHookBoundary

set_option autoImplicit false

namespace Core0.HookBoundary.Contracts
open Pilot.Memory Pilot.Ownership CallGraph CallCases LastCases Modular
open FlagCases (vacant)
open DropCases (hooked ordinaryLayout)

theorem d_eq : d = descriptor [(.byTake, pair)] (.owned intTy) := rfl

theorem select_body_eq (b : Bool) : select_body b = (⟨[(d, 1), (d, 3)],
    ([.eval (.call (if b then 1 else 0) [.takeMove x]) .give,
      .eval (.atom (.move x)) (.ignore 2), ret,
      .eval (.atom (.move (fieldPlace .Snd))) (.ignore 4), ret] : List Node).get?,
    fun _ => none⟩ : Program) := rfl

theorem gone_eq : gone = [mark false pair] := rfl
theorem split_slot_eq : split_slot = [.record (.int true) (.int false)] := rfl
theorem admitted_entry_eq : admitted_entry = fun _ _ P c gs _ =>
    P = gone ∧ c = Core2.emptyScope ∧ gs = [none] := rfl
theorem result0_eq : result0 = fun v F => shape v = intTy ∧ F = gone := rfl

theorem both_type : ∀ b : Bool, library (select_body b) admitted_entry := both
theorem inputs0_type : ∀ P : Facts, Core2.inputsOk P Core2.emptyScope d [none] := inputs0
theorem ordinary_type : ∀ b : Bool, certified (select_body b) result0 0 pairFacts := ordinary

theorem same_result_type : ∀ (b : Bool) (a z : Int),
    CallCases.run (select_body b) never (FlagCases.live a z) =
      some (.done (.int 7) vacant []) := same_result

theorem whole_allowed_type : ∀ a z : Int,
    DropCases.run hooked never (select_body false) (FlagCases.live a z) =
      some (.done (.int 7) vacant []) := whole_allowed

theorem field_blocked_type : ∀ a z : Int,
    DropCases.run hooked never (select_body true) (FlagCases.live a z) = some .wrong := field_blocked

theorem plain_field_type : ∀ a z : Int, ∃ trace,
    DropCases.run ordinaryLayout never (select_body true) (FlagCases.live a z) =
      some (.done (.int 7) vacant trace) := plain_field

theorem no_hook_certificate_type : ∀ (a z : Int) (post : Value → Facts → Prop)
    (inv : Control → Facts → Prop) (R : Flags.refinement),
    Flags.closed hooked (select_body true) post inv R →
    ¬ Flags.admitted_state inv R (CallGraph.start 0) (FlagCases.live a z) := no_hook_certificate

theorem follow_eq (fuel : Nat) (r : Effects.Outcome Control) : follow fuel r =
    match fuel, r with
    | n+1, .more M log k => follow n (Effects.execute never (decode (select_body true) k) M log)
    | _, _ => r := by cases fuel <;> cases r <;> rfl

theorem at_pop_eq : at_pop = (⟨⟨Core2.calleeLayout 1 d, Core2.calleeScope Core2.emptyScope [none],
    [], Live.empty⟩, [⟨(CallGraph.start 0).here, d, [none], .give⟩],
    .unwind (.ret (.int 7)) []⟩ : Control) := rfl

theorem half_eq (a : Int) : half a = vacant ++ [.record (.int (some a)) (.int none)] := rfl

theorem ordinary_pop_type : ∀ a z : Int,
    follow 12 (.more (FlagCases.live a z) [] (CallGraph.start 0)) =
      .more (half a) [] at_pop := ordinary_pop

theorem half_forbidden_type : ∀ a : Int, ¬ Lifetime.permitted hooked (half a)
    (Lifetime.requestOf (decode (select_body true) at_pop)) := half_forbidden

theorem audited_eq : HookBoundaryAssumptions.audited =
    PProd.mk (PProd.mk (PProd.mk (PProd.mk (PProd.mk (PProd.mk (PProd.mk (PProd.mk both
      ordinary) same_result) whole_allowed) field_blocked) plain_field) no_hook_certificate)
      ordinary_pop) half_forbidden := rfl

end Core0.HookBoundary.Contracts
