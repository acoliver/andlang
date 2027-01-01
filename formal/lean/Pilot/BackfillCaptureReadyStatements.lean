import Pilot.BackfillCaptureReady

set_option autoImplicit false
namespace Core0.CaptureReadyAssumptions
def audited := PProd.mk (PProd.mk (PProd.mk (PProd.mk (Core0.CaptureReady.forwarded_ready) Core0.CaptureReady.recheck_inputs)
    Core0.CaptureReady.Controls.move_owned) Core0.CaptureReady.Controls.before_borrow)
    Core0.CaptureReady.Controls.borrowed_slot_iff
end Core0.CaptureReadyAssumptions

namespace Core0.CaptureReady.Contracts
open Pilot.Memory Pilot.Ownership CallGraph CaptureGrants
open Core1 (Layout Grant Passing loanMode readyAt mainLayout lendGrant)
open Core2 (Scope Argument Definition reserve calleeScope inputsOk emptyScope calleeLayout)
open CallCases CallbackCopy CallbackMutable

theorem forwarded_ready_type : ∀ (I : Layout) (C : Scope) (J : Layout) (D : Scope) (receiver lifted : Definition)
    (caps : List access) (args extra : List Argument) (L : loans) (gs : List (Option Grant))
    (K : loans) (hs : List (Option Grant)) (P : Facts) (i : Nat) (pm : Passing) (t : Ty), capturePrefix caps.length receiver.parameters lifted.parameters = true →
    reserve I C true [] receiver.parameters (caps.map Argument.lend ++ args) = some (L,gs) →
    inputsOk P C receiver gs → D.granted = (calleeScope C gs).granted →
    reserve J D true [] lifted.parameters (forward caps.length ++ extra) = some (K,hs) →
    i < caps.length → lifted.parameters[i]? = some (pm,t) →
    ∃ h, hs[i]? = some (some h) ∧ loanMode pm = some h.grantMode ∧
      ∀ F, readyAt (P ++ F) h.target t := Core0.CaptureReady.forwarded_ready

theorem recheck_inputs_type : ∀ (I : Layout) (C : Scope) (J : Layout) (D : Scope) (receiver lifted : Definition)
    (caps : List access) (args extra : List Argument) (L : loans) (gs : List (Option Grant))
    (K : loans) (hs : List (Option Grant)) (P F G : Facts), capturePrefix caps.length receiver.parameters lifted.parameters = true →
    reserve I C true [] receiver.parameters (caps.map Argument.lend ++ args) = some (L,gs) →
    inputsOk P C receiver gs → D.granted = (calleeScope C gs).granted →
    reserve J D true [] lifted.parameters (forward caps.length ++ extra) = some (K,hs) →
    inputsOk (P ++ F) D lifted hs → F.length = G.length →
    (inputsOk (P ++ G) D lifted hs ↔
      ∀ i pm t m h, caps.length ≤ i → lifted.parameters[i]? = some (pm,t) →
        loanMode pm = some m → hs[i]? = some (some h) → readyAt (P ++ G) h.target t) := Core0.CaptureReady.recheck_inputs

open Core0.CaptureReady.Controls

theorem Controls_move_owned_type : inputsOk (full ++ moved) callback_mut_receiver_scope receiver callback_mut_forwarded := Core0.CaptureReady.Controls.move_owned

theorem Controls_borrowed_eq : Controls.borrowed =
    (descriptor [(.byMut,intTy),(.byBorrow,intTy)] (.owned intTy)) := rfl

theorem Controls_local_grant_eq : Controls.local_grant =
    (lendGrant .Shared (2,[]) []) := rfl

theorem Controls_both_eq : Controls.both =
    ([some (lendGrant .Exclusive x [0]), some local_grant]) := rfl

theorem Controls_before_borrow_type : inputsOk (full ++ CallbackCopy.filled) callback_mut_receiver_scope borrowed both := Core0.CaptureReady.Controls.before_borrow

theorem Controls_borrowed_slot_iff_type : ∀ (live : Bool), inputsOk (full ++ [.int false, .int live]) callback_mut_receiver_scope borrowed both ↔ live = true := Core0.CaptureReady.Controls.borrowed_slot_iff

theorem audited_eq : Core0.CaptureReadyAssumptions.audited =
    PProd.mk (PProd.mk (PProd.mk (PProd.mk (Core0.CaptureReady.forwarded_ready) Core0.CaptureReady.recheck_inputs)
    Core0.CaptureReady.Controls.move_owned) Core0.CaptureReady.Controls.before_borrow)
    Core0.CaptureReady.Controls.borrowed_slot_iff := rfl

end Core0.CaptureReady.Contracts
