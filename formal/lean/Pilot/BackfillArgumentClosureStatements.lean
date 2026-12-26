import Pilot.BackfillArgumentClosure

set_option autoImplicit false
namespace Core0.ArgumentClosureAssumptions
def audited := PProd.mk (PProd.mk (PProd.mk (PProd.mk (PProd.mk (Core0.ArgumentClosure.capture_compatibility) Core0.ArgumentClosure.alias_at_reservation)
    Core0.ArgumentClosure.dispatch) Core0.ArgumentClosure.alias_rejected)
    Core0.ArgumentClosure.separate_result) Core0.ArgumentClosure.separate_certified
end Core0.ArgumentClosureAssumptions

namespace Core0.ArgumentClosure.Contracts
open Pilot.Memory Pilot.Ownership CallGraph CallCases CaptureOrder
open Core1 (lendGrant mainLayout)
open Core2 (authorize reserve emptyScope calleeScope inputsOk)

theorem capture_compatibility_type : ∀ (I : Core1.Layout) (C : Core2.Scope) (cap arg : access) (p q : place)
    (u v : List Nat) (t s : Ty), authorize I C .Change cap = some (p,u) → authorize I C .Read arg = some (q,v) →
    ((∃ plan, reserve I C true [] [(.byMut,t), (.byBorrow,s)] [.lend cap, .lend arg] = some plan) ↔
      overlaps q p = false) := Core0.ArgumentClosure.capture_compatibility

theorem signature2_eq : signature2 =
    (descriptor [(.byMut,intTy), (.byBorrow,intTy)] (.owned intTy)) := rfl

theorem invoke_eq (arg : access) : invoke arg =
    (⟨[(signature2,1), (signature2,2)], ([.passCallback [1] 0 1 [left_owner] [.lend arg] .give,
        .applyCallback [.lend (.Via 1 [])] .give, .perform (.assign (.Via 0 []) (.lit (.int 6))) 3,
        .eval (.atom (.copyInt (.Via 1 []))) .give] : List Node).get?, fun _ => none⟩) := rfl

theorem alias_at_reservation_type : reserve mainLayout emptyScope true [] signature2.parameters
    [.lend left_owner, .lend left_owner] = none := Core0.ArgumentClosure.alias_at_reservation

theorem call_state_eq (arg : access) : call_state arg =
    (⟨(CallGraph.start 0).here, [],
      .compute (.call 0 [.lend left_owner, .lend arg]) (.carry 1 1 .give)⟩) := rfl

theorem dispatch_type : ∀ (arg : access), decode (invoke arg) (CallGraph.start 0) = .next (call_state arg) := Core0.ArgumentClosure.dispatch

theorem alias_rejected_type : ∀ (post : Value → Facts → Prop) (F : Facts), ¬ certified (invoke left_owner) post 0 F := Core0.ArgumentClosure.alias_rejected

theorem separate_result_type : ∀ (a b : Int) (fails : Nat → Bool), run (invoke right_owner) fails (cells a b) = some (.done (.int b) (cells 6 b) []) := Core0.ArgumentClosure.separate_result

theorem separate_certified_type : certified (invoke right_owner) result0 0 DropCases.two := Core0.ArgumentClosure.separate_certified

theorem audited_eq : Core0.ArgumentClosureAssumptions.audited =
    PProd.mk (PProd.mk (PProd.mk (PProd.mk (PProd.mk (Core0.ArgumentClosure.capture_compatibility) Core0.ArgumentClosure.alias_at_reservation)
    Core0.ArgumentClosure.dispatch) Core0.ArgumentClosure.alias_rejected)
    Core0.ArgumentClosure.separate_result) Core0.ArgumentClosure.separate_certified := rfl

end Core0.ArgumentClosure.Contracts
