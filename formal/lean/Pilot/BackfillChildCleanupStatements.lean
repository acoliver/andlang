import Pilot.BackfillChildCleanup

set_option autoImplicit false
namespace Core0.ChildCleanupAssumptions
def audited := PProd.mk (PProd.mk (PProd.mk (PProd.mk (PProd.mk (PProd.mk (PProd.mk (PProd.mk (Core0.ChildCleanup.queued_child) Core0.ChildCleanup.drain_job)
    Core0.ChildCleanup.restore_parent) Core0.ChildCleanup.child_cleanup_certified)
    Core0.ChildCleanup.observe_hook) Core0.ChildCleanup.child_cleanup_outcomes)
    Core0.ChildCleanup.early_site) Core0.ChildCleanup.early_child_release_uncertified)
    Core0.ChildCleanup.release_boundary
end Core0.ChildCleanupAssumptions

namespace Core0.ChildCleanup.Contracts
open Pilot.Memory Pilot.Ownership CallGraph CallCases ChildLast ChildBranch
open Core2 (authorize)

theorem child_receiver_eq : child_receiver =
    (⟨[(.byMut, intTy)], .owned intTy, [], .skip, .returnOwned (.atom (.copyInt via))⟩) := rfl

theorem queued_child_type : ∀ (i : Core1.Layout) (c outer : Core2.Scope) (rest : List Region)
    (ns : Live.Names) (job : Job) (todo : List Job), endChild ⟨i, c, ⟨.block, outer, job :: todo⟩ :: rest, ns⟩ = none := Core0.ChildCleanup.queued_child

theorem drain_job_type : ∀ (g : Program) (i : Core1.Layout) (c outer : Core2.Scope) (rest : List Region)
    (ns : Live.Names) (job : Job) (todo : List Job) (stack : List Saved) (q : Nat) (locks : loans), unwindStep g ⟨i, c, ⟨.block, outer, job :: todo⟩ :: rest, ns⟩ stack (.fall q) locks =
      .next ⟨⟨i, c, ⟨.block, outer, todo⟩ :: rest, ns⟩, stack,
        .jobs [job] locks (.unwind (.fall q) locks)⟩ := Core0.ChildCleanup.drain_job

theorem restore_parent_type : ∀ (g : Program) (i : Core1.Layout) (c outer : Core2.Scope) (rest : List Region)
    (ns : Live.Names) (stack : List Saved) (q : Nat) (locks : loans), unwindStep g ⟨i, c, ⟨.block, outer, []⟩ :: rest, ns⟩ stack (.fall q) locks =
      .next ⟨⟨i, outer, rest, ns⟩, stack, .atPc q⟩ := Core0.ChildCleanup.restore_parent

theorem child_cleanup_eq (a b : Int) (early : Bool) : child_cleanup a b early =
    (⟨[(child_receiver, 1)], (fun
        | 0 => some (.eval (.call 0 [lend]) .give)
        | 1 => some (.borrow .Exclusive via 2)
        | 2 => some (.defer [put_int via a, .hook 7, .hook 8] 3)
        | 3 => some (if early then .endChild 4 else .fallTo 4)
        | 4 => some (.perform (put_int via b) 5)
        | 5 => some (.eval (.atom (.copyInt via)) .give)
        | _ => none), fun _ => none⟩) := rfl

theorem inside_eq (z : Int) : inside z =
    ([occupied (.int z), emptyCells intTy]) := rfl

theorem both_hooks_eq : both_hooks =
    ([Destruction.Event.user 7, .user 8]) := rfl

theorem receiver_scope_eq : receiver_scope =
    (Core2.calleeScope Core2.emptyScope gs) := rfl

theorem receiver_frame_eq : receiver_frame =
    (⟨Core2.calleeLayout 1 child_receiver, receiver_scope, [], Live.empty⟩) := rfl

theorem child_frame_eq (todo : List Job) : child_frame todo =
    (⟨receiver_frame.layoutOf, Core2.extend receiver_scope (Core1.lendGrant .Exclusive x [0]),
        [⟨.block, receiver_scope, todo⟩], Live.empty⟩) := rfl

theorem stack0_eq : stack0 =
    ([⟨(CallGraph.start 0).here, child_receiver, gs, .give⟩]) := rfl

theorem hook_at_eq (n : Nat) (todo : List Job) : hook_at n todo =
    (⟨child_frame todo, stack0, .jobs [.hook n] [] (.unwind (.fall 4) [])⟩) := rfl

theorem after_hook_eq (todo : List Job) : after_hook todo =
    (⟨child_frame todo, stack0, .jobs [] [] (.unwind (.fall 4) [])⟩) := rfl

theorem child_cleanup_certified_type : ∀ (a b : Int), certified (child_cleanup a b false) intResult 0 full := Core0.ChildCleanup.child_cleanup_certified

theorem observe_hook_type : ∀ (g : Program) (fails : Nat → Bool) (fuel h : Nat) (todo : List Job)
    (M : Store) (log : Effects.Trace), Effects.observe fails (decode g) (fuel+1) (hook_at h todo) M log =
    let events := log ++ [.user h]
    if fails h then some (.aborted (.hookPanic h) M events)
    else Effects.observe fails (decode g) fuel (after_hook todo) M events := Core0.ChildCleanup.observe_hook

theorem child_cleanup_outcomes_type : ∀ (z a b : Int) (fails : Nat → Bool), run (child_cleanup a b false) fails [occupied (.int z)] =
      some (if fails 7 then .aborted (.hookPanic 7) (inside a) [.user 7]
        else if fails 8 then .aborted (.hookPanic 8) (inside a) both_hooks
        else .done (.int b) [occupied (.int b)] both_hooks) := Core0.ChildCleanup.child_cleanup_outcomes

theorem early_site_type : ∀ (z a b : Int) (fails : Nat → Bool), let g := child_cleanup a b true
    ∃ k, Effects.Reaches (decode g) fails (CallGraph.start 0) [occupied (.int z)] [] k (inside z) [] ∧
      k.doing = .atPc 3 ∧ decode g k = .bad := Core0.ChildCleanup.early_site

theorem early_child_release_uncertified_type : ∀ (a b : Int) (post : Value → Facts → Prop), ¬ certified (child_cleanup a b true) post 0 full := Core0.ChildCleanup.early_child_release_uncertified

theorem release_boundary_type : ∀ (z a b : Int) (fails : Nat → Bool), let g := child_cleanup a b false
    let M := [occupied (.int z)]
    let waiting := hook_at 8 []
    let resumed : Control := ⟨receiver_frame, stack0, .atPc 4⟩
    livePrefix 15 g fails (CallGraph.start 0) M [] =
      (if fails 7 then none else some (waiting, inside a, [.user 7])) ∧
    authorize waiting.here.layoutOf (effective waiting.here) .Change via = some (x,[1,0]) ∧
    authorize waiting.here.layoutOf (effective waiting.here) .Change parent = none ∧
    livePrefix 18 g fails (CallGraph.start 0) M [] =
      (if fails 7 || fails 8 then none else some (resumed, inside a, both_hooks)) ∧
    authorize resumed.here.layoutOf (effective resumed.here) .Change via = some (x,[0]) ∧
    authorize resumed.here.layoutOf (effective resumed.here) .Change parent = none := Core0.ChildCleanup.release_boundary

theorem audited_eq : Core0.ChildCleanupAssumptions.audited =
    PProd.mk (PProd.mk (PProd.mk (PProd.mk (PProd.mk (PProd.mk (PProd.mk (PProd.mk (Core0.ChildCleanup.queued_child) Core0.ChildCleanup.drain_job)
    Core0.ChildCleanup.restore_parent) Core0.ChildCleanup.child_cleanup_certified)
    Core0.ChildCleanup.observe_hook) Core0.ChildCleanup.child_cleanup_outcomes)
    Core0.ChildCleanup.early_site) Core0.ChildCleanup.early_child_release_uncertified)
    Core0.ChildCleanup.release_boundary := rfl

end Core0.ChildCleanup.Contracts
