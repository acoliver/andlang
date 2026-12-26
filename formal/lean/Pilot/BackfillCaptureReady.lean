import Pilot.BackfillCaptureGrants
import Pilot.BackfillCallbackMutable

set_option autoImplicit false
namespace Core0.CaptureReady
open Pilot.Memory Pilot.Ownership CallGraph CaptureGrants
open Core1 (Layout Grant Passing loanMode readyAt mainLayout lendGrant)
open Core2 (Scope Argument Definition reserve calleeScope inputsOk emptyScope calleeLayout)

theorem forwarded_ready (I : Layout) (C : Scope) (J : Layout) (D : Scope) (receiver lifted : Definition)
    (caps : List access) (args extra : List Argument) (L : loans) (gs : List (Option Grant))
    (K : loans) (hs : List (Option Grant)) (P : Facts) (i : Nat) (pm : Passing) (t : Ty) :
    capturePrefix caps.length receiver.parameters lifted.parameters = true →
    reserve I C true [] receiver.parameters (caps.map Argument.lend ++ args) = some (L,gs) →
    inputsOk P C receiver gs → D.granted = (calleeScope C gs).granted →
    reserve J D true [] lifted.parameters (forward caps.length ++ extra) = some (K,hs) →
    i < caps.length → lifted.parameters[i]? = some (pm,t) →
    ∃ h, hs[i]? = some (some h) ∧ loanMode pm = some h.grantMode ∧
      ∀ F, readyAt (P ++ F) h.target t := by
  rintro pref plan ⟨_,_,inputs⟩ space callback bound formal
  obtain ⟨a,q,u,m,p,via,_,hr,hq,hm,_,grant,_,pass⟩ :=
    forwarded_grant I C J D _ _ caps args extra L gs K hs i pref plan space callback bound
  rw [formal] at hq
  cases hq
  obtain ⟨g,_,slot,_,_,ready⟩ := inputs i _ _ m hr hm
  rw [grant] at slot
  cases slot
  exact ⟨_,pass,hm,fun F => Core2.readyAtAppend F ready⟩

theorem recheck_inputs (I : Layout) (C : Scope) (J : Layout) (D : Scope) (receiver lifted : Definition)
    (caps : List access) (args extra : List Argument) (L : loans) (gs : List (Option Grant))
    (K : loans) (hs : List (Option Grant)) (P F G : Facts) :
    capturePrefix caps.length receiver.parameters lifted.parameters = true →
    reserve I C true [] receiver.parameters (caps.map Argument.lend ++ args) = some (L,gs) →
    inputsOk P C receiver gs → D.granted = (calleeScope C gs).granted →
    reserve J D true [] lifted.parameters (forward caps.length ++ extra) = some (K,hs) →
    inputsOk (P ++ F) D lifted hs → F.length = G.length →
    (inputsOk (P ++ G) D lifted hs ↔
      ∀ i pm t m h, caps.length ≤ i → lifted.parameters[i]? = some (pm,t) →
        loanMode pm = some m → hs[i]? = some (some h) → readyAt (P ++ G) h.target t) := by
  rintro pref plan inputs space callback ⟨scope,pending,before⟩ len
  constructor
  · rintro ⟨_,_,after⟩ i pm t m h _ formal hm slot
    obtain ⟨g,_,hg,_,_,ready⟩ := after i pm t m formal hm
    rw [slot] at hg
    cases hg
    exact ready
  · intro suffix
    unfold inputsOk
    rw [show (P ++ G).length = (P ++ F).length by simp [len]]
    refine ⟨scope,pending,?_⟩
    intro i pm t m formal hm
    obtain ⟨h,via,slot,mode,auth,_⟩ := before i pm t m formal hm
    refine ⟨h,via,slot,mode,auth,?_⟩
    cases Nat.lt_or_ge i caps.length with
    | inl bound =>
      obtain ⟨g,hg,_,ready⟩ := forwarded_ready I C J D receiver lifted caps args extra L gs K hs P i pm t
        pref plan inputs space callback bound formal
      rw [slot] at hg
      cases hg
      exact ready G
    | inr later => exact suffix i pm t m h later formal hm slot

namespace Controls
open CallCases CallbackCopy CallbackMutable

theorem move_owned : inputsOk (full ++ moved) callback_mut_receiver_scope receiver callback_mut_forwarded := by
  apply (recheck_inputs mainLayout emptyScope (calleeLayout 1 receiver) callback_mut_receiver_scope
    receiver receiver [.Owner x] [snapshot] [.takeMove slot] [(.Shared,x)] callback_mut_grants
    [(.Shared,x)] callback_mut_forwarded full CallbackCopy.filled moved rfl rfl callback_mut_receiver_inputs
    rfl rfl (target_inputs true) rfl).mpr
  intro i pm t m h later formal hm _
  match i with
  | 0 => cases later
  | 1 => cases formal; cases hm
  | _+2 => cases formal

def borrowed := descriptor [(.byMut,intTy),(.byBorrow,intTy)] (.owned intTy)
def local_grant := lendGrant .Shared (2,[]) []
def both := [some (lendGrant .Exclusive x [0]), some local_grant]

theorem before_borrow : inputsOk (full ++ CallbackCopy.filled) callback_mut_receiver_scope borrowed both := by
  refine ⟨?_, (by intro g h; cases h), ?_⟩
  · intro g hg guard h
    change g ∈ [lendGrant .Exclusive x [], lendGrant .Exclusive x [0], local_grant] at hg
    simp only [List.mem_cons, List.not_mem_nil, or_false] at hg
    rcases hg with rfl | rfl | rfl <;> simp only [local_grant, lendGrant, List.mem_singleton] at h <;>
      subst guard <;> decide
  · intro n pm t m hp hm
    match n with
    | 0 => cases hp; cases hm; exact ⟨_, [1,0], rfl, rfl, rfl, .int true, rfl, rfl, rfl⟩
    | 1 => cases hp; cases hm; exact ⟨_, [2], rfl, rfl, rfl, .int true, rfl, rfl, rfl⟩
    | _+2 => cases hp

theorem borrowed_slot_iff (live : Bool) :
    inputsOk (full ++ [.int false, .int live]) callback_mut_receiver_scope borrowed both ↔ live = true := by
  constructor
  · intro after
    have ready := (recheck_inputs mainLayout emptyScope (calleeLayout 1 receiver) callback_mut_receiver_scope
      receiver borrowed [.Owner x] [snapshot] [.lend (.Owner slot)] [(.Shared,x)] callback_mut_grants
      [(.Shared,x),(.Shared,(2,[]))] both full CallbackCopy.filled [.int false,.int live]
      rfl rfl callback_mut_receiver_inputs rfl rfl before_borrow rfl).mp after
      1 .byBorrow intTy .Shared local_grant (Nat.le_refl 1) rfl rfl rfl
    obtain ⟨a,h,ok,_⟩ := ready
    change some (.int live) = some a at h
    cases h
    exact ok
  · rintro rfl; exact before_borrow

end Controls
end Core0.CaptureReady
