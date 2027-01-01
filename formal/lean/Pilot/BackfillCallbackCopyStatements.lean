import Pilot.BackfillCallbackInterface
import Pilot.BackfillCallbackMutable

set_option autoImplicit false
namespace Core0
open Pilot.Memory Pilot.Ownership CallCases CallGraph Modular
open Core2 (emptyScope inputsOk entryFacts)
open Core1 (lendGrant)

namespace CallbackCopy.Contracts

theorem snapshot_eq : snapshot = Core2.Argument.takeExpr (.atom (.copyInt (.Owner x))) := rfl
theorem slot_eq : slot = (1, []) := rfl
theorem invoke_eq : ∀ arg r, invoke arg r = Program.mk [(receiver, 1), (receiver, 2)]
    ([.passCallback [1] 0 1 [.Owner x] [arg] .give, .applyCallback [.takeMove (1, [])] .give,
      .perform (.assign (.Via 0 []) (.lit (.int r))) 3,
      .eval (.atom (.copyInt (.Owner (1, [])))) .give] : List Node).get? (fun _ => none) := fun _ _ => rfl
theorem filled_eq : CallbackCopy.filled = [.int false, .int true] := rfl
theorem moved_eq : moved = [.int false, .int false] := rfl

theorem snapshot_result_type : ∀ (old replacement : Int) (fails : Nat → Bool),
    run (invoke snapshot replacement) fails [occupied (.int old)] =
    some (.done (.int old) [occupied (.int replacement)] []) := snapshot_result
theorem snapshot_certified_type : ∀ replacement,
    certified (invoke snapshot replacement) intResult 0 full := snapshot_certified
theorem move_rejected_type : ∀ replacement (post : Value → Facts → Prop) F,
    ¬ certified (invoke (.takeMove x) replacement) post 0 F := move_rejected

end CallbackCopy.Contracts

namespace CallbackCopyAssumptions
open CallbackCopy

def audited := PProd.mk (PProd.mk snapshot_certified snapshot_result) move_rejected

end CallbackCopyAssumptions

namespace CallbackCopy.Contracts

theorem audited_eq : CallbackCopyAssumptions.audited =
    PProd.mk (PProd.mk snapshot_certified snapshot_result) move_rejected := rfl

end CallbackCopy.Contracts

namespace CallbackInterface.Contracts
open Callbacks (shared hole mutableSig)

theorem callback_grants_eq : callback_grants = [some (lendGrant .Shared x [])] := rfl
theorem callback_inputs_type : inputsOk full emptyScope shared callback_grants := callback_inputs
theorem callback_nested_scope_eq : callback_nested_scope =
    Core2.Scope.mk ⟨[lendGrant .Shared x []], [some 0]⟩ [] := rfl
theorem callback_nested_grants_eq : callback_nested_grants = [some (lendGrant .Shared x [0])] := rfl
theorem callback_nested_inputs_type : inputsOk (full ++ entryFacts shared) callback_nested_scope
    shared callback_nested_grants := callback_nested_inputs
theorem accepts_eq (g : Program) : accepts g = fun _ pc P c grants cb =>
    if pc == 1 then P = full ∧ c = emptyScope ∧ grants = callback_grants ∧
      ∃ fn q, cb = some (fn, 1) ∧ q ≠ 1 ∧ g.functions[fn]? = some (shared, q)
    else P = full ++ hole ∧ c = callback_nested_scope ∧ grants = callback_nested_grants ∧ cb = none := rfl
theorem callback_receiver_type : ∀ g : Program, g.code 1 = some (.applyCallback [] .give) →
    functionOk g (accepts g) shared 1 := callback_receiver
theorem pass_eq (fn : Nat) : pass fn = Node.passCallback [1] 0 fn [.Owner x] [] .give := rfl
theorem choices_eq : choices = Program.mk [(shared, 1), (shared, 2), (shared, 3)]
    ([pass 1, .applyCallback [] .give, .eval (.atom (.copyInt (.Via 0 []))) .give,
      .eval (.atom (.lit (.int 9))) .give, pass 2] : List Node).get? (fun _ => none) := rfl
theorem read_target_type : functionOk choices (accepts choices) shared 2 := read_target
theorem literal_target_type : functionOk choices (accepts choices) shared 3 := literal_target
theorem target_library_type : library choices (accepts choices) := target_library
theorem both_sites_type : certified choices intResult 0 full ∧ certified choices intResult 4 full := both_sites
theorem from_site_eq (pc : Nat) (z : Int) : from_site pc z =
    Effects.observe never (decode choices) 80 (CallGraph.start pc) [occupied (.int z)] [] := rfl
theorem results_type : ∀ z, from_site 0 z = some (.done (.int z) [occupied (.int z)] []) ∧
    from_site 4 z = some (.done (.int 9) [occupied (.int z)] []) := results
theorem upgrade_eq : upgrade = Program.mk [(shared, 1), (mutableSig, 2), (shared, 3)] choices.code
    (fun _ => none) := rfl
theorem upgrade_rejected_type : ∀ (post : Spec) F, ¬ certified upgrade post 0 F := upgrade_rejected

end CallbackInterface.Contracts

namespace CallbackInterfaceAssumptions
open CallbackInterface

def audited := PProd.mk (PProd.mk (PProd.mk (PProd.mk (PProd.mk (PProd.mk (PProd.mk
  (PProd.mk callback_inputs callback_nested_inputs) callback_receiver) read_target) literal_target)
  target_library) both_sites) results) upgrade_rejected

end CallbackInterfaceAssumptions

namespace CallbackInterface.Contracts

theorem audited_eq : CallbackInterfaceAssumptions.audited = PProd.mk (PProd.mk (PProd.mk (PProd.mk
    (PProd.mk (PProd.mk (PProd.mk (PProd.mk callback_inputs callback_nested_inputs) callback_receiver)
    read_target) literal_target) target_library) both_sites) results) upgrade_rejected := rfl

end CallbackInterface.Contracts

namespace CallbackMutable.Contracts

theorem callback_mut_grants_eq : callback_mut_grants = gs ++ [none] := rfl
theorem callback_mut_receiver_scope_eq : callback_mut_receiver_scope =
    Core2.calleeScope emptyScope callback_mut_grants := rfl
theorem callback_mut_forwarded_eq : callback_mut_forwarded = [some (lendGrant .Exclusive x [0]), none] := rfl
theorem callback_mut_accepts_eq (g : Program) : callback_mut_accepts g = fun sig pc P c grants cb =>
    if pc == 1 then P = full ∧ c = emptyScope ∧ grants = callback_mut_grants ∧
      ∃ fn q, cb = some (fn, 1) ∧ q ≠ 1 ∧ g.functions[fn]? = some (receiver, q)
    else sig = receiver ∧ P = full ++ CallbackCopy.moved ∧ c = callback_mut_receiver_scope ∧
      grants = callback_mut_forwarded ∧ cb = none := rfl
theorem callback_mut_receiver_inputs_type : inputsOk full emptyScope receiver callback_mut_grants :=
  callback_mut_receiver_inputs
theorem target_inputs_type : ∀ live : Bool, inputsOk (full ++ [.int false, .int live])
    callback_mut_receiver_scope receiver callback_mut_forwarded := target_inputs
theorem argument_slots_type : ∀ z : Int, Matches (receiver.parameters.map Core1.paramFact)
    [emptyCells intTy, occupied (.int z)] := argument_slots
theorem callback_mut_receiver_type : ∀ g : Program,
    g.code 1 = some (.applyCallback [.takeMove CallbackCopy.slot] .give) →
    functionOk g (callback_mut_accepts g) receiver 1 := callback_mut_receiver
theorem send_eq (fn : Nat) : send fn = Node.passCallback [1] 0 fn [.Owner x]
    [.takeExpr (.atom (.copyInt (.Owner x)))] .give := rfl
theorem choices_eq (r : Int) : choices r = Program.mk [(receiver, 1), (receiver, 2), (receiver, 4)]
    ([send 1, .applyCallback [.takeMove (1, [])] .give,
      .perform (.assign (.Via 0 []) (.lit (.int r))) 3,
      .eval (.atom (.copyInt (.Owner (1, [])))) .give,
      .perform (.assign (.Via 0 []) (.lit (.int r))) 5,
      .eval (.atom (.copyInt (.Via 0 []))) .give, send 2] : List Node).get? (fun _ => none) := rfl
theorem snapshot_target_type : ∀ r, functionOk (choices r) (callback_mut_accepts (choices r)) receiver 2 :=
  snapshot_target
theorem capture_target_type : ∀ r, functionOk (choices r) (callback_mut_accepts (choices r)) receiver 4 :=
  capture_target
theorem target_library_type : ∀ r, library (choices r) (callback_mut_accepts (choices r)) := target_library
theorem both_sites_type : ∀ r, certified (choices r) intResult 0 full ∧
    certified (choices r) intResult 6 full := both_sites
theorem results_type : ∀ (old r : Int) (fails : Nat → Bool),
    let from_site := fun pc => Effects.observe fails (decode (choices r)) 80 (CallGraph.start pc) [occupied (.int old)] []
    from_site 0 = some (.done (.int old) [occupied (.int r)] []) ∧
    from_site 6 = some (.done (.int r) [occupied (.int r)] []) := results
theorem shared_receiver_eq : shared_receiver = descriptor [(.byBorrow, intTy), (.byTake, intTy)] (.owned intTy) := rfl
theorem mismatch_eq (r : Int) : mismatch r = Program.mk [(shared_receiver, 1), (receiver, 2), (receiver, 4)]
    (choices r).code (fun _ => none) := rfl
theorem upgrade_rejected_type : ∀ r (post : Spec) F, ¬ certified (mismatch r) post 0 F := upgrade_rejected
theorem private_slot_eq (r : Int) : private_slot r = Program.mk (choices r).functions
    (fun pc => if pc == 1 then some (.applyCallback [.takeMove (0, [])] .give) else (choices r).code pc)
    (fun _ => none) := rfl
theorem private_slot_rejected_type : ∀ r (post : Spec) F, ¬ certified (private_slot r) post 0 F := private_slot_rejected

end CallbackMutable.Contracts

namespace CallbackMutableAssumptions
open CallbackMutable

def audited := PProd.mk (PProd.mk (PProd.mk (PProd.mk (PProd.mk (PProd.mk (PProd.mk (PProd.mk
  (PProd.mk (PProd.mk callback_mut_receiver_inputs target_inputs) argument_slots) callback_mut_receiver)
  snapshot_target) capture_target) target_library) both_sites) results) upgrade_rejected) private_slot_rejected

end CallbackMutableAssumptions

namespace CallbackMutable.Contracts

theorem audited_eq : CallbackMutableAssumptions.audited = PProd.mk (PProd.mk (PProd.mk (PProd.mk
    (PProd.mk (PProd.mk (PProd.mk (PProd.mk (PProd.mk (PProd.mk callback_mut_receiver_inputs target_inputs)
    argument_slots) callback_mut_receiver) snapshot_target) capture_target) target_library) both_sites)
    results) upgrade_rejected) private_slot_rejected := rfl

end CallbackMutable.Contracts
end Core0
