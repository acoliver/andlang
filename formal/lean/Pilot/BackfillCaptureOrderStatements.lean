import Pilot.BackfillCaptureOrder

set_option autoImplicit false
namespace Core0.CaptureOrderAssumptions
def audited := PProd.mk (PProd.mk (Core0.CaptureOrder.ordered) Core0.CaptureOrder.permuted)
    Core0.CaptureOrder.both_certified
end Core0.CaptureOrderAssumptions

namespace Core0.CaptureOrder.Contracts
open Pilot.Memory Pilot.Ownership CallGraph CallCases
open Core1 (lendGrant)
open Core2 (inputsOk emptyScope calleeScope)

theorem captures_eq : captures =
    ([(.byMut,intTy), (.byMut,intTy)]) := rfl

theorem receiver_eq : receiver =
    (descriptor captures (.owned intTy)) := rfl

theorem callback_eq : callback =
    (descriptor (captures ++ [(.byTake,intTy)]) (.owned intTy)) := rfl

theorem left_owner_eq : left_owner =
    (.Owner x) := rfl

theorem right_owner_eq : right_owner =
    (.Owner (1,[])) := rfl

theorem capture_pair_eq (swapped : Bool) : capture_pair swapped =
    (if swapped then [right_owner,left_owner] else [left_owner,right_owner]) := rfl

theorem argument_eq : argument =
    (.takeLiteral (.int 99)) := rfl

theorem graph_eq (swapped : Bool) : graph swapped =
    (⟨[(receiver,1), (callback,3)], ([.passCallback [1,2] 0 1 (capture_pair swapped) [] .give,
        .applyCallback [argument] (.ignore 2), .applyCallback [argument] .give,
        .perform (.assign (.Via 0 []) (.copyInt (.Owner (2,[])))) 4,
        .eval (.atom (.copyInt (.Via 1 []))) .give] : List Node).get?, fun _ => none⟩) := rfl

theorem cells_eq (a b : Int) : cells a b =
    ([occupied (.int a), occupied (.int b)]) := rfl

theorem ordered_type : ∀ (a b : Int) (fails : Nat → Bool), run (graph false) fails (cells a b) = some (.done (.int b) (cells 99 b) []) := Core0.CaptureOrder.ordered

theorem permuted_type : ∀ (a b : Int) (fails : Nat → Bool), run (graph true) fails (cells a b) = some (.done (.int a) (cells a 99) []) := Core0.CaptureOrder.permuted

theorem vacant_eq : vacant =
    ([.int false, .int false]) := rfl

theorem args_facts_eq : args_facts =
    (vacant ++ full) := rfl

theorem prefix_facts_eq : prefix_facts =
    (DropCases.two ++ vacant) := rfl

theorem result0_eq (v : Value) (F : Facts) : result0 v F =
    (shape v = intTy ∧ F = DropCases.two) := rfl

theorem both_certified_type : ∀ (swapped : Bool), certified (graph swapped) result0 0 DropCases.two := Core0.CaptureOrder.both_certified

theorem audited_eq : Core0.CaptureOrderAssumptions.audited =
    PProd.mk (PProd.mk (Core0.CaptureOrder.ordered) Core0.CaptureOrder.permuted)
    Core0.CaptureOrder.both_certified := rfl

end Core0.CaptureOrder.Contracts
