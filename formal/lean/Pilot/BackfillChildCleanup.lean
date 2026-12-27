import Pilot.BackfillChildLoop

set_option autoImplicit false
set_option maxHeartbeats 12000000
namespace Core0.ChildCleanup
open Pilot.Memory Pilot.Ownership CallGraph CallCases ChildLast ChildBranch
open Core2 (authorize)

def child_receiver : Core2.Definition :=
  ⟨[(.byMut, intTy)], .owned intTy, [], .skip, .returnOwned (.atom (.copyInt via))⟩

theorem queued_child (i : Core1.Layout) (c outer : Core2.Scope) (rest : List Region)
    (ns : Live.Names) (job : Job) (todo : List Job) :
    endChild ⟨i, c, ⟨.block, outer, job :: todo⟩ :: rest, ns⟩ = none := rfl

theorem drain_job (g : Program) (i : Core1.Layout) (c outer : Core2.Scope) (rest : List Region)
    (ns : Live.Names) (job : Job) (todo : List Job) (stack : List Saved) (q : Nat) (locks : loans) :
    unwindStep g ⟨i, c, ⟨.block, outer, job :: todo⟩ :: rest, ns⟩ stack (.fall q) locks =
      .next ⟨⟨i, c, ⟨.block, outer, todo⟩ :: rest, ns⟩, stack,
        .jobs [job] locks (.unwind (.fall q) locks)⟩ := rfl

theorem restore_parent (g : Program) (i : Core1.Layout) (c outer : Core2.Scope) (rest : List Region)
    (ns : Live.Names) (stack : List Saved) (q : Nat) (locks : loans) :
    unwindStep g ⟨i, c, ⟨.block, outer, []⟩ :: rest, ns⟩ stack (.fall q) locks =
      .next ⟨⟨i, outer, rest, ns⟩, stack, .atPc q⟩ := rfl

def child_cleanup (a b : Int) (early : Bool) : Program :=
  ⟨[(child_receiver, 1)], (fun
    | 0 => some (.eval (.call 0 [lend]) .give)
    | 1 => some (.borrow .Exclusive via 2)
    | 2 => some (.defer [put_int via a, .hook 7, .hook 8] 3)
    | 3 => some (if early then .endChild 4 else .fallTo 4)
    | 4 => some (.perform (put_int via b) 5)
    | 5 => some (.eval (.atom (.copyInt via)) .give)
    | _ => none), fun _ => none⟩

def inside (z : Int) := [occupied (.int z), emptyCells intTy]
def both_hooks := [Destruction.Event.user 7, .user 8]
def receiver_scope := Core2.calleeScope Core2.emptyScope gs
def receiver_frame : Activation := ⟨Core2.calleeLayout 1 child_receiver, receiver_scope, [], Live.empty⟩
def child_frame (todo : List Job) : Activation :=
  ⟨receiver_frame.layoutOf, Core2.extend receiver_scope (Core1.lendGrant .Exclusive x [0]),
    [⟨.block, receiver_scope, todo⟩], Live.empty⟩
def stack0 : List Saved := [⟨(CallGraph.start 0).here, child_receiver, gs, .give⟩]
def hook_at (n : Nat) (todo : List Job) : Control :=
  ⟨child_frame todo, stack0, .jobs [.hook n] [] (.unwind (.fall 4) [])⟩
def after_hook (todo : List Job) : Control :=
  ⟨child_frame todo, stack0, .jobs [] [] (.unwind (.fall 4) [])⟩

theorem nextPre {g : Program} {n : Nat} {k j : Control} {F : Facts}
    (e : decode g k = .next j) (h : Effects.pre intResult (decode g) n j F) :
    Effects.pre intResult (decode g) (n+1) k F := by
  rw [Effects.pre, e]; exact h

theorem emitPre {g : Program} {n : Nat} {k j : Control} {F : Facts} (id : Nat)
    (e : decode g k = .emit (.user id) j) (h : Effects.pre intResult (decode g) n j F) :
    Effects.pre intResult (decode g) (n+1) k F := by
  rw [Effects.pre, e]; exact h

theorem parentReturn (a b : Int) : Effects.pre intResult (decode (child_cleanup a b false)) 82
    ⟨receiver_frame, stack0, .atPc 4⟩ (full ++ [.int false]) := by
  refine ⟨full, [.int false], intTy, [.int false], rfl, rfl, ⟨rfl, .literal⟩, ?_⟩
  intro w _ hw
  change w = .int b at hw
  subst w
  refine ⟨full, [.int false], [.int false], rfl, rfl, ⟨⟨x, [0], rfl⟩,
    .via (p := x) (via := [0]) rfl ⟨.int true, rfl, rfl, rfl⟩⟩, ?_⟩
  refine ⟨full, [.int false], intTy, [.int false], rfl, rfl,
    ⟨rfl, .copy (p := x) (via := [0]) rfl rfl⟩, ?_⟩
  intro z hz _
  obtain ⟨_, rfl⟩ := Modules.intForm z hz
  exact ⟨Nat.le_succ 1, rfl, rfl⟩

private theorem drainHooks (a b : Int) : Effects.pre intResult (decode (child_cleanup a b false)) 90
    (after_hook [.hook 7, .hook 8]) (full ++ [.int false]) := by
  refine nextPre (j := ⟨child_frame [.hook 7, .hook 8], stack0, .unwind (.fall 4) []⟩) rfl ?_
  refine nextPre (j := hook_at 7 [.hook 8]) rfl ?_
  refine emitPre (j := after_hook [.hook 8]) 7 rfl ?_
  refine nextPre (j := ⟨child_frame [.hook 8], stack0, .unwind (.fall 4) []⟩) rfl ?_
  refine nextPre (j := hook_at 8 []) rfl ?_
  refine emitPre (j := after_hook []) 8 rfl ?_
  refine nextPre (j := ⟨child_frame [], stack0, .unwind (.fall 4) []⟩) rfl ?_
  refine nextPre (j := ⟨receiver_frame, stack0, .atPc 4⟩) rfl ?_
  exact parentReturn a b

theorem child_cleanup_certified (a b : Int) : certified (child_cleanup a b false) intResult 0 full := by
  apply finiteEntry _ _ _ _ 100
  refine ⟨viewInputs, viewInputs, trivial, All₂.cons (.int (by intro h; cases h)) .nil,
    ⟨.int true, rfl, rfl⟩, ?_⟩
  change Effects.pre intResult (decode (child_cleanup a b false)) 95
    ⟨child_frame [], stack0, .atPc 2⟩ (full ++ [.int false])
  refine nextPre (j := ⟨child_frame [put_int via a, .hook 7, .hook 8], stack0, .atPc 3⟩) rfl ?_
  refine nextPre (j := ⟨child_frame [put_int via a, .hook 7, .hook 8], stack0, .unwind (.fall 4) []⟩) rfl ?_
  refine nextPre (j := ⟨child_frame [.hook 7, .hook 8], stack0,
    .jobs [put_int via a] [] (.unwind (.fall 4) [])⟩) rfl ?_
  refine ⟨full, [.int false], intTy, [.int false], rfl, rfl, ⟨rfl, .literal⟩, ?_⟩
  intro v _ hv
  change v = .int a at hv
  subst v
  refine ⟨full, [.int false], [.int false], rfl, rfl, ⟨⟨x, [1,0], rfl⟩,
    .via (p := x) (via := [1,0]) rfl ⟨.int true, rfl, rfl, rfl⟩⟩, ?_⟩
  exact drainHooks a b

private theorem toHook (z a b : Int) (fails : Nat → Bool) :
    livePrefix 12 (child_cleanup a b false) fails (CallGraph.start 0) [occupied (.int z)] [] =
      some (hook_at 7 [.hook 8], inside a, []) := by
  let queued : Control := ⟨child_frame [put_int via a, .hook 7, .hook 8], stack0, .atPc 3⟩
  have entry : livePrefix 6 (child_cleanup a b false) fails (CallGraph.start 0) [occupied (.int z)] [] =
      some (queued, inside z, []) := rfl
  rw [continuePrefix 6 entry]
  rfl

theorem observe_hook (g : Program) (fails : Nat → Bool) (fuel h : Nat) (todo : List Job)
    (M : Store) (log : Effects.Trace) :
    Effects.observe fails (decode g) (fuel+1) (hook_at h todo) M log =
    let events := log ++ [.user h]
    if fails h then some (.aborted (.hookPanic h) M events)
    else Effects.observe fails (decode g) fuel (after_hook todo) M events := by
  rw [Effects.observe, show decode g (hook_at h todo) = .emit (.user h) (after_hook todo) from rfl]
  simp only [Effects.execute]
  cases fails h <;> rfl

theorem child_cleanup_outcomes (z a b : Int) (fails : Nat → Bool) :
    run (child_cleanup a b false) fails [occupied (.int z)] =
      some (if fails 7 then .aborted (.hookPanic 7) (inside a) [.user 7]
        else if fails 8 then .aborted (.hookPanic 8) (inside a) both_hooks
        else .done (.int b) [occupied (.int b)] both_hooks) := by
  unfold run
  rw [observePrefix 68 (toHook z a b fails), observe_hook]
  cases fails 7
  · change Effects.observe fails (decode (child_cleanup a b false)) 65 (hook_at 8 []) (inside a) [.user 7] = _
    rw [observe_hook]
    cases fails 8 <;> rfl
  · rfl

theorem early_site (z a b : Int) (fails : Nat → Bool) :
    let g := child_cleanup a b true
    ∃ k, Effects.Reaches (decode g) fails (CallGraph.start 0) [occupied (.int z)] [] k (inside z) [] ∧
      k.doing = .atPc 3 ∧ decode g k = .bad :=
  ⟨_, prefix_reached 6 _ _ _ _ _ _ _ _ rfl, rfl, rfl⟩

theorem early_child_release_uncertified (a b : Int) (post : Value → Facts → Prop) :
    ¬ certified (child_cleanup a b true) post 0 full := by
  rintro ⟨inv, entry, closed⟩
  obtain ⟨k, path, _, bad⟩ := early_site 4 a b never
  have safe := (Effects.reachableSafe closed path ⟨full, matchesInitial, entry⟩).2
  rw [bad] at safe
  exact safe

theorem release_boundary (z a b : Int) (fails : Nat → Bool) :
    let g := child_cleanup a b false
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
    authorize resumed.here.layoutOf (effective resumed.here) .Change parent = none := by
  intro g M waiting resumed
  have step (n : Nat) : livePrefix (13+n) g fails (CallGraph.start 0) M [] =
      if fails 7 then none else livePrefix n g fails (after_hook [.hook 8]) (inside a) [.user 7] := by
    rw [show 13+n = 12+(1+n) by omega, continuePrefix (1+n) (toHook z a b fails)]
    rw [Nat.add_comm 1, livePrefix, show decode g (hook_at 7 [.hook 8]) = .emit (.user 7) (after_hook [.hook 8]) from rfl]
    simp only [Effects.execute]
    cases fails 7 <;> rfl
  refine ⟨?_, rfl, rfl, ?_, rfl, rfl⟩
  · rw [step 2]; cases fails 7 <;> rfl
  · rw [step 5]
    cases fails 7
    · change livePrefix 3 g fails waiting (inside a) [.user 7] = _
      rw [livePrefix, show decode g waiting = .emit (.user 8) (after_hook []) from rfl]
      simp only [Effects.execute]
      cases fails 8 <;> rfl
    · rfl

end Core0.ChildCleanup
