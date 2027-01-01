import Pilot.BackfillCallbackCopy

set_option autoImplicit false
namespace Core0.CallbackMutable
open Pilot.Memory Pilot.Ownership CallGraph CallCases Modular Modules
open CallbackCopy (slot snapshot moved)
open Core1 (Grant lendGrant)
open Core2 (inputsOk emptyScope)

def callback_mut_grants : List (Option Grant) := gs ++ [none]
def callback_mut_receiver_scope := Core2.calleeScope emptyScope callback_mut_grants
def callback_mut_forwarded : List (Option Grant) := [some (lendGrant .Exclusive x [0]), none]

def callback_mut_accepts (g : Program) : Domain := fun d pc P c grants cb =>
  if pc == 1 then P = full ∧ c = emptyScope ∧ grants = callback_mut_grants ∧
    ∃ fn q, cb = some (fn, 1) ∧ q ≠ 1 ∧ g.functions[fn]? = some (receiver, q)
  else d = receiver ∧ P = full ++ moved ∧ c = callback_mut_receiver_scope ∧
    grants = callback_mut_forwarded ∧ cb = none

theorem callback_mut_receiver_inputs : inputsOk full emptyScope receiver callback_mut_grants := receiverInputs

theorem target_inputs (live : Bool) : inputsOk (full ++ [.int false, .int live])
    callback_mut_receiver_scope receiver callback_mut_forwarded := CallbackCopy.forwardedInputs live

theorem argument_slots (z : Int) : Matches (receiver.parameters.map Core1.paramFact)
    [emptyCells intTy, occupied (.int z)] := CallbackCopy.slotsMatch z

set_option maxHeartbeats 3000000 in
theorem callback_mut_receiver (g : Program)
    (node : g.code 1 = some (.applyCallback [.takeMove slot] .give)) :
    functionOk g (callback_mut_accepts g) receiver 1 := by
  intro P c G s tail dom _ hd hg _
  rcases s with ⟨f, d, grants, dst⟩
  change d = receiver at hd
  change grants = G at hg
  subst d grants
  change P = full ∧ c = emptyScope ∧ G = callback_mut_grants ∧ ∃ fn q,
    incoming [_] = some (fn, 1) ∧ q ≠ 1 ∧ g.functions[fn]? = some (receiver, q) at dom
  obtain ⟨rfl, rfl, rfl, fn, q, edge, other, lookup⟩ := dom
  cases dst <;> try (cases edge; done)
  case carry target n after _ =>
    change some (target, n) = some (fn, 1) at edge
    cases edge
    let saved : Saved := ⟨f, receiver, callback_mut_grants, .carry fn 1 after⟩
    let frame := (entry receiver 1 full emptyScope callback_mut_grants saved tail).here
    apply segments _ _ _ _ root
    · intro _ _ h; cases h
    refine ⟨12, ?_⟩
    rw [segment]; unfold obligation
    simp only [decode, entry, node, dispatchNode, incoming, Effects.checks, route]
    rw [segment]; unfold obligation
    simp only [decode, computeStep, lookup]
    refine ⟨target_inputs true, full, CallbackCopy.filled, intTy, moved, rfl, rfl,
      ⟨rfl, .move (old := .int true) rfl rfl rfl rfl⟩, ?_⟩
    intro v hv _
    obtain ⟨z, rfl⟩ := intForm v hv
    refine ⟨target_inputs false, True.intro, argument_slots z, q,
      ⟨frame, receiver, callback_mut_forwarded, .give⟩, saved :: tail,
      List.getElem?_mem lookup, ?_, target_inputs false, rfl, rfl, rfl, rfl, True.intro, ?_⟩
    · unfold callback_mut_accepts
      rw [if_neg (fun h => other (eq_of_beq h))]
      exact ⟨rfl, rfl, rfl, rfl, rfl⟩
    intro k F result
    cases result with
    | byView _ _ _ _ _ _ _ sig | byScoped _ _ _ _ _ _ _ _ _ sig => cases sig
    | byValue t w sig hw =>
      cases sig
      obtain ⟨y, rfl⟩ := intForm w hw
      exact ⟨Nat.le_trans (Nat.le_succ 1) (Nat.le_succ 2), .byValue intTy _ rfl rfl⟩

def send (fn : Nat) : Node := .passCallback [1] 0 fn [.Owner x] [snapshot] .give
def choices (r : Int) : Program := ⟨[(receiver, 1), (receiver, 2), (receiver, 4)],
  ([send 1, .applyCallback [.takeMove slot] .give,
    .perform (.assign via (.lit (.int r))) 3, .eval (.atom (.copyInt (.Owner slot))) .give,
    .perform (.assign via (.lit (.int r))) 5, .eval (.atom (.copyInt via)) .give, send 2] : List Node).get?,
  fun _ => none⟩

theorem snapshot_target (r : Int) : functionOk (choices r) (callback_mut_accepts (choices r)) receiver 2 := by
  rintro P c G ⟨f, d, grants, dst⟩ tail ⟨_, rfl, rfl, rfl, _⟩ _ hd hg _
  change d = receiver at hd
  change grants = callback_mut_forwarded at hg
  subst d grants
  apply segments _ _ _ _ root
  · intro _ _ h; cases h
  refine ⟨14, full ++ moved, CallbackCopy.filled, intTy, CallbackCopy.filled, rfl, rfl, ⟨rfl, .literal⟩, ?_⟩
  intro v _ hv
  change v = .int r at hv
  subst v
  refine ⟨full ++ moved, CallbackCopy.filled, CallbackCopy.filled, rfl, rfl, ⟨⟨x, [1, 0], rfl⟩,
    .via (p := x) (via := [1, 0]) rfl ⟨.int true, rfl, rfl, rfl⟩⟩, ?_⟩
  refine ⟨full ++ moved, CallbackCopy.filled, intTy, CallbackCopy.filled, rfl, rfl,
    ⟨rfl, .copy (p := (4, [])) (via := []) rfl rfl⟩, ?_⟩
  intro w hw _
  obtain ⟨z, rfl⟩ := intForm w hw
  exact ⟨Nat.le_trans (Nat.le_succ 3) (Nat.le_succ 4), .byValue intTy _ rfl rfl⟩

theorem capture_target (r : Int) : functionOk (choices r) (callback_mut_accepts (choices r)) receiver 4 := by
  rintro P c G ⟨f, d, grants, dst⟩ tail ⟨_, rfl, rfl, rfl, _⟩ _ hd hg _
  change d = receiver at hd
  change grants = callback_mut_forwarded at hg
  subst d grants
  apply segments _ _ _ _ root
  · intro _ _ h; cases h
  refine ⟨14, full ++ moved, CallbackCopy.filled, intTy, CallbackCopy.filled, rfl, rfl, ⟨rfl, .literal⟩, ?_⟩
  intro v _ hv
  change v = .int r at hv
  subst v
  refine ⟨full ++ moved, CallbackCopy.filled, CallbackCopy.filled, rfl, rfl, ⟨⟨x, [1, 0], rfl⟩,
    .via (p := x) (via := [1, 0]) rfl ⟨.int true, rfl, rfl, rfl⟩⟩, ?_⟩
  refine ⟨full ++ moved, CallbackCopy.filled, intTy, CallbackCopy.filled, rfl, rfl,
    ⟨rfl, .copy (p := x) (via := [1, 0]) rfl rfl⟩, ?_⟩
  intro w hw _
  obtain ⟨z, rfl⟩ := intForm w hw
  exact ⟨Nat.le_trans (Nat.le_succ 3) (Nat.le_succ 4), .byValue intTy _ rfl rfl⟩

theorem target_library (r : Int) : library (choices r) (callback_mut_accepts (choices r)) := by
  intro d pc h
  change (d, pc) ∈ [(receiver, 1), (receiver, 2), (receiver, 4)] at h
  simp only [List.mem_cons, List.not_mem_nil, or_false, Prod.mk.injEq] at h
  rcases h with ⟨rfl, rfl⟩ | ⟨rfl, rfl⟩ | ⟨rfl, rfl⟩
  · exact callback_mut_receiver _ rfl
  · exact snapshot_target r
  · exact capture_target r

set_option maxHeartbeats 3000000 in
theorem both_sites (r : Int) : certified (choices r) intResult 0 full ∧ certified (choices r) intResult 6 full := by
  constructor
  all_goals
    apply link _ _ _ _ _ (target_library r)
    apply segments _ _ _ _ root
    · intro _ _ h; cases h
    refine ⟨24, callback_mut_receiver_inputs, [], full, intTy, full, rfl, rfl,
      ⟨rfl, .copy (p := x) (via := []) rfl rfl⟩, ?_⟩
    intro v hv _
    obtain ⟨z, rfl⟩ := intForm v hv
    refine ⟨callback_mut_receiver_inputs, True.intro, argument_slots z, 1,
      ⟨(CallGraph.start 0).here, receiver, callback_mut_grants, .carry _ 1 .give⟩, [],
      .head _, ?_, callback_mut_receiver_inputs, rfl, rfl, rfl, rfl, True.intro, ?_⟩
    · first | exact ⟨rfl, rfl, rfl, 1, 2, rfl, by decide, rfl⟩
            | exact ⟨rfl, rfl, rfl, 2, 4, rfl, by decide, rfl⟩
    intro k F result
    cases result with
    | byView _ _ _ _ _ _ _ sig | byScoped _ _ _ _ _ _ _ _ _ sig => cases sig
    | byValue t w sig hw => cases sig; exact ⟨hw, rfl⟩

theorem results (old r : Int) (fails : Nat → Bool) :
    let from_site := fun pc => Effects.observe fails (decode (choices r)) 80 (CallGraph.start pc) [occupied (.int old)] []
    from_site 0 = some (.done (.int old) [occupied (.int r)] []) ∧
    from_site 6 = some (.done (.int r) [occupied (.int r)] []) := ⟨rfl, rfl⟩

def shared_receiver := descriptor [(.byBorrow, intTy), (.byTake, intTy)] (.owned intTy)
def mismatch (r : Int) : Program :=
  ⟨[(shared_receiver, 1), (receiver, 2), (receiver, 4)], (choices r).code, fun _ => none⟩

theorem upgrade_rejected (r : Int) (post : Spec) (F : Facts) : ¬ certified (mismatch r) post 0 F := by
  rintro ⟨_, h, step⟩
  exact step _ _ h

def private_slot (r : Int) : Program := ⟨(choices r).functions,
  fun pc => if pc == 1 then some (.applyCallback [.takeMove x] .give) else (choices r).code pc,
  fun _ => none⟩

theorem private_slot_rejected (r : Int) (post : Spec) (F : Facts) : ¬ certified (private_slot r) post 0 F := by
  rintro ⟨_, h, step⟩
  exact step _ _ h

end Core0.CallbackMutable
