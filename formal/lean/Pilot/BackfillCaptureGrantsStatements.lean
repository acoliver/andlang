import Pilot.BackfillCaptureGrants

set_option autoImplicit false
namespace Core0.CaptureGrantsAssumptions
def audited := PProd.mk (PProd.mk (PProd.mk (PProd.mk (PProd.mk (PProd.mk (PProd.mk (PProd.mk (Core0.CaptureGrants.reserved_lend) Core0.CaptureGrants.install_prefix)
    Core0.CaptureGrants.lookup_prefix) Core0.CaptureGrants.receiver_slot)
    Core0.CaptureGrants.reborrow_path) Core0.CaptureGrants.forwarded_grant)
    Core0.CaptureGrants.Controls.offset_and_ancestry) Core0.CaptureGrants.Controls.pending_blocks_forwarding)
    Core0.CaptureGrants.Controls.first_exclusive
end Core0.CaptureGrantsAssumptions

namespace Core0.CaptureGrants.Contracts
open Pilot.Memory Pilot.Ownership CallGraph CapturePrefix
open Core1 (Layout Grant Formals Passing loanMode install lookupGrant lendGrant mainLayout)
open Core2 (Scope Argument reserve authorize calleeScope emptyScope extend protect)

theorem reserved_lend_type : ∀ (I : Layout) (C : Scope) (first : Bool) (seen : loans) (ps : Formals)
    (args : List Argument) (L : loans) (gs : List (Option Grant)) (i : Nat) (pm : Passing)
    (t : Ty) (m : mode) (a : access), reserve I C first seen ps args = some (L,gs) → ps[i]? = some (pm,t) →
    args[i]? = some (.lend a) → loanMode pm = some m →
    ∃ p via, authorize I C (borrow_intent m) a = some (p,via) ∧
      gs[i]? = some (some (lendGrant m p via)) := Core0.CaptureGrants.reserved_lend

theorem install_prefix_type : ∀ (base : Nat) (gs : List (Option Grant)) (i : Nat) (g : Grant), (∀ j, j < i → ∃ h, gs[j]? = some (some h)) → gs[i]? = some (some g) →
    let (live,ns) := install base gs
    live[i]? = some g ∧ ns[i]? = some (some (base+i)) := Core0.CaptureGrants.install_prefix

theorem lookup_prefix_type : ∀ (C : Scope) (gs : List (Option Grant)) (i : Nat) (g : Grant), (∀ j, j < i → ∃ h, gs[j]? = some (some h)) → gs[i]? = some (some g) →
    lookupGrant (calleeScope C gs).granted i = some (C.granted.active.length+i,g) := Core0.CaptureGrants.lookup_prefix

theorem receiver_slot_type : ∀ (I : Layout) (C : Scope) (ps qs : Formals) (caps : List access)
    (args : List Argument) (L : loans) (gs : List (Option Grant)) (i : Nat), capturePrefix caps.length ps qs = true →
    reserve I C true [] ps (caps.map Argument.lend ++ args) = some (L,gs) → i < caps.length →
    ∃ a pm t m p via, caps[i]? = some a ∧ ps[i]? = some (pm,t) ∧ qs[i]? = some (pm,t) ∧
      loanMode pm = some m ∧ authorize I C (borrow_intent m) a = some (p,via) ∧
      gs[i]? = some (some (lendGrant m p via)) := Core0.CaptureGrants.receiver_slot

theorem reborrow_path_type : ∀ (J : Layout) (D : Scope) (i : Nat) (m : mode) (p : place) (via : List Nat)
    (k : Nat) (g : Grant), lookupGrant D.granted i = some (k,g) →
    authorize J D (borrow_intent m) (.Via i []) = some (p,via) →
    p = g.target ∧ via = k :: g.ancestors := Core0.CaptureGrants.reborrow_path

theorem forwarded_grant_type : ∀ (I : Layout) (C : Scope) (J : Layout) (D : Scope) (ps qs : Formals)
    (caps : List access) (args extra : List Argument) (L : loans) (gs : List (Option Grant))
    (K : loans) (hs : List (Option Grant)) (i : Nat), capturePrefix caps.length ps qs = true →
    reserve I C true [] ps (caps.map Argument.lend ++ args) = some (L,gs) →
    D.granted = (calleeScope C gs).granted →
    reserve J D true [] qs (forward caps.length ++ extra) = some (K,hs) → i < caps.length →
    let k := C.granted.active.length+i
    ∃ a pm t m p via, caps[i]? = some a ∧ ps[i]? = some (pm,t) ∧ qs[i]? = some (pm,t) ∧
      loanMode pm = some m ∧ authorize I C (borrow_intent m) a = some (p,via) ∧
      gs[i]? = some (some (lendGrant m p via)) ∧
      lookupGrant D.granted i = some (k,lendGrant m p via) ∧
      hs[i]? = some (some (lendGrant m p (k :: via))) := Core0.CaptureGrants.forwarded_grant

open Core0.CaptureGrants.Controls

theorem Controls_x_eq : Controls.x =
    ((0,[])) := rfl

theorem Controls_y_eq : Controls.y =
    ((1,[])) := rfl

theorem Controls_outer_eq : Controls.outer =
    (extend emptyScope (lendGrant .Exclusive y [])) := rfl

theorem Controls_caps_eq : Controls.caps =
    ([.Owner x, .Via 0 []]) := rfl

theorem Controls_ps_eq : Controls.ps =
    ([(.byBorrow,intTy), (.byMut,intTy)]) := rfl

theorem Controls_qs_eq : Controls.qs =
    (ps ++ [(.byTake,intTy)]) := rfl

theorem Controls_gs_eq : Controls.gs =
    ([some (lendGrant .Shared x []), some (lendGrant .Exclusive y [0])]) := rfl

theorem Controls_inner_eq : Controls.inner =
    (calleeScope outer gs) := rfl

theorem Controls_args_eq : Controls.args =
    (forward 2 ++ [.takeLiteral (.int 9)]) := rfl

theorem Controls_locks_eq : Controls.locks =
    ([(.Shared,x), (.Exclusive,y)]) := rfl

theorem Controls_offset_and_ancestry_type : capturePrefix caps.length ps qs = true ∧
    reserve mainLayout outer true [] ps (caps.map Argument.lend) = some (locks,gs) ∧
    reserve ⟨2,ps.map Prod.fst⟩ inner true [] qs args =
      some (locks,[some (lendGrant .Shared x [1]), some (lendGrant .Exclusive y [2,0]), none]) := Core0.CaptureGrants.Controls.offset_and_ancestry

theorem Controls_pending_blocks_forwarding_type : let blocked := protect inner [(.Shared,y)]
    blocked.granted = inner.granted ∧
    authorize ⟨2,ps.map Prod.fst⟩ blocked .Read (.Via 0 []) = some (x,[1]) ∧
    authorize ⟨2,ps.map Prod.fst⟩ blocked .Change (.Via 1 []) = none ∧
    reserve ⟨2,ps.map Prod.fst⟩ blocked true [] qs args = none := Core0.CaptureGrants.Controls.pending_blocks_forwarding

theorem Controls_first_exclusive_type : let signature : Formals := [(.byMut,intTy)]
    let grants := [some (lendGrant .Exclusive x [])]
    capturePrefix 1 signature signature = true ∧
    reserve mainLayout emptyScope true [] signature [.lend (.Owner x)] = some ([(.Shared,x)],grants) ∧
    reserve ⟨1,[.byMut]⟩ (calleeScope emptyScope grants) true [] signature (forward 1) =
      some ([(.Shared,x)],[some (lendGrant .Exclusive x [0])]) := Core0.CaptureGrants.Controls.first_exclusive

theorem audited_eq : Core0.CaptureGrantsAssumptions.audited =
    PProd.mk (PProd.mk (PProd.mk (PProd.mk (PProd.mk (PProd.mk (PProd.mk (PProd.mk (Core0.CaptureGrants.reserved_lend) Core0.CaptureGrants.install_prefix)
    Core0.CaptureGrants.lookup_prefix) Core0.CaptureGrants.receiver_slot)
    Core0.CaptureGrants.reborrow_path) Core0.CaptureGrants.forwarded_grant)
    Core0.CaptureGrants.Controls.offset_and_ancestry) Core0.CaptureGrants.Controls.pending_blocks_forwarding)
    Core0.CaptureGrants.Controls.first_exclusive := rfl

end Core0.CaptureGrants.Contracts
