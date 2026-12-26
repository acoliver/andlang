import Pilot.BackfillCapturePrefix

set_option autoImplicit false
namespace Core0.CaptureGrants
open Pilot.Memory Pilot.Ownership CallGraph CapturePrefix
open Core1 (Layout Grant Formals Passing loanMode install lookupGrant lendGrant mainLayout)
open Core2 (Scope Argument reserve authorize calleeScope emptyScope extend protect)

theorem reserved_lend (I : Layout) (C : Scope) (first : Bool) (seen : loans) (ps : Formals)
    (args : List Argument) (L : loans) (gs : List (Option Grant)) (i : Nat) (pm : Passing)
    (t : Ty) (m : mode) (a : access) :
    reserve I C first seen ps args = some (L,gs) → ps[i]? = some (pm,t) →
    args[i]? = some (.lend a) → loanMode pm = some m →
    ∃ p via, authorize I C (borrow_intent m) a = some (p,via) ∧
      gs[i]? = some (some (lendGrant m p via)) := by
  induction i generalizing first seen ps args L gs with
  | zero =>
    intro plan hp ha hm
    cases ps <;> simp at hp
    subst_vars
    cases args <;> simp at ha
    subst_vars
    simp only [reserve, hm] at plan
    split at plan <;> try contradiction
    split at plan <;> try contradiction
    split at plan <;> try contradiction
    rename_i p via auth clear _ locks rest _
    cases plan
    exact ⟨p, via, auth, by simp⟩
  | succ i ih =>
    intro plan hp ha hm
    cases ps with
    | nil => cases hp
    | cons h ps =>
      obtain ⟨q,u⟩ := h
      cases args with
      | nil => cases ha
      | cons arg args =>
        rw [reserve] at plan
        cases e : loanMode q <;> cases arg <;> simp only [e] at plan <;> try contradiction
        all_goals
          simp only [List.getElem?_cons_succ] at hp ha ⊢
          repeat split at plan
        all_goals try contradiction
        all_goals
          rename_i recPlan
          cases plan
          simpa using ih _ _ ps args _ _ recPlan hp ha hm

theorem install_prefix (base : Nat) (gs : List (Option Grant)) (i : Nat) (g : Grant) :
    (∀ j, j < i → ∃ h, gs[j]? = some (some h)) → gs[i]? = some (some g) →
    let (live,ns) := install base gs
    live[i]? = some g ∧ ns[i]? = some (some (base+i)) := by
  induction i generalizing base gs with
  | zero =>
    intro _ here
    cases gs <;> simp at here
    subst_vars
    simp [install]
  | succ i ih =>
    intro earlier here
    obtain ⟨g₀, h⟩ := earlier 0 (Nat.zero_lt_succ i)
    cases gs with
    | nil => cases h
    | cons head gs =>
      simp at h
      subst head
      simp only [List.getElem?_cons_succ] at here
      have tail := ih (base+1) gs (fun j hj => by simpa using earlier (j+1) (Nat.succ_lt_succ hj)) here
      simpa [install, Nat.add_assoc, Nat.add_comm 1] using tail

theorem lookup_prefix (C : Scope) (gs : List (Option Grant)) (i : Nat) (g : Grant) :
    (∀ j, j < i → ∃ h, gs[j]? = some (some h)) → gs[i]? = some (some g) →
    lookupGrant (calleeScope C gs).granted i = some (C.granted.active.length+i,g) := by
  intro earlier here
  obtain ⟨live, ns⟩ := install_prefix C.granted.active.length gs i g earlier here
  simp only [lookupGrant, calleeScope, Core1.calleeScope, ns]
  rw [List.getElem?_append_right (Nat.le_add_right _ _), Nat.add_sub_cancel_left, live]
  rfl

theorem receiver_slot (I : Layout) (C : Scope) (ps qs : Formals) (caps : List access)
    (args : List Argument) (L : loans) (gs : List (Option Grant)) (i : Nat) :
    capturePrefix caps.length ps qs = true →
    reserve I C true [] ps (caps.map Argument.lend ++ args) = some (L,gs) → i < caps.length →
    ∃ a pm t m p via, caps[i]? = some a ∧ ps[i]? = some (pm,t) ∧ qs[i]? = some (pm,t) ∧
      loanMode pm = some m ∧ authorize I C (borrow_intent m) a = some (p,via) ∧
      gs[i]? = some (some (lendGrant m p via)) := by
  intro pref plan bound
  obtain ⟨pm,t,m,hp,hq,hm⟩ := (capturePrefixSpec _ _ _).mp pref i bound
  have arg : (caps.map Argument.lend ++ args)[i]? = some (.lend caps[i]) := by
    rw [List.getElem?_append (by simpa using bound), List.getElem?_map, List.getElem?_eq_getElem bound]
    rfl
  obtain ⟨p,via,auth,hg⟩ := reserved_lend _ _ _ _ _ _ _ _ _ _ _ _ _ plan hp arg hm
  exact ⟨_,pm,t,m,p,via,List.getElem?_eq_getElem bound,hp,hq,hm,auth,hg⟩

theorem reborrow_path (J : Layout) (D : Scope) (i : Nat) (m : mode) (p : place) (via : List Nat)
    (k : Nat) (g : Grant) : lookupGrant D.granted i = some (k,g) →
    authorize J D (borrow_intent m) (.Via i []) = some (p,via) →
    p = g.target ∧ via = k :: g.ancestors := by
  intro hl ha
  simp only [authorize, Core1.authorize, hl, Core1.subplace, List.append_nil] at ha
  split at ha <;> try contradiction
  split at ha <;> try contradiction
  simp_all
  rename_i he _
  exact he.2.1.symm

theorem forwarded_grant (I : Layout) (C : Scope) (J : Layout) (D : Scope) (ps qs : Formals)
    (caps : List access) (args extra : List Argument) (L : loans) (gs : List (Option Grant))
    (K : loans) (hs : List (Option Grant)) (i : Nat) :
    capturePrefix caps.length ps qs = true →
    reserve I C true [] ps (caps.map Argument.lend ++ args) = some (L,gs) →
    D.granted = (calleeScope C gs).granted →
    reserve J D true [] qs (forward caps.length ++ extra) = some (K,hs) → i < caps.length →
    let k := C.granted.active.length+i
    ∃ a pm t m p via, caps[i]? = some a ∧ ps[i]? = some (pm,t) ∧ qs[i]? = some (pm,t) ∧
      loanMode pm = some m ∧ authorize I C (borrow_intent m) a = some (p,via) ∧
      gs[i]? = some (some (lendGrant m p via)) ∧
      lookupGrant D.granted i = some (k,lendGrant m p via) ∧
      hs[i]? = some (some (lendGrant m p (k :: via))) := by
  intro pref receiver space callback bound k
  obtain ⟨a,pm,t,m,p,via,atCap,hp,hq,hm,auth,hg⟩ := receiver_slot _ _ _ _ _ _ _ _ _ pref receiver bound
  have hl : lookupGrant D.granted i = some (k,lendGrant m p via) := by
    rw [space]
    refine lookup_prefix C gs i _ ?_ hg
    intro j earlier
    obtain ⟨_,_,_,_,_,_,_,_,_,_,_,h⟩ := receiver_slot _ _ _ _ _ _ _ _ j pref receiver (Nat.lt_trans earlier bound)
    exact ⟨_,h⟩
  have arg := ((forwardedSlots _ _ _ extra).mp pref i bound).1
  obtain ⟨q,path,hq',h⟩ := reserved_lend _ _ _ _ _ _ _ _ _ _ _ _ _ callback hq arg hm
  obtain ⟨eq1,eq2⟩ := reborrow_path _ _ _ _ _ _ _ _ hl hq'
  rw [eq1,eq2] at h
  exact ⟨a,pm,t,m,p,via,atCap,hp,hq,hm,auth,hg,hl,h⟩

namespace Controls

def x : place := (0,[])
def y : place := (1,[])
def outer := extend emptyScope (lendGrant .Exclusive y [])
def caps : List access := [.Owner x, .Via 0 []]
def ps : Formals := [(.byBorrow,intTy), (.byMut,intTy)]
def qs := ps ++ [(.byTake,intTy)]
def gs := [some (lendGrant .Shared x []), some (lendGrant .Exclusive y [0])]
def inner := calleeScope outer gs
def args := forward 2 ++ [.takeLiteral (.int 9)]
def locks : loans := [(.Shared,x), (.Exclusive,y)]

theorem offset_and_ancestry : capturePrefix caps.length ps qs = true ∧
    reserve mainLayout outer true [] ps (caps.map Argument.lend) = some (locks,gs) ∧
    reserve ⟨2,ps.map Prod.fst⟩ inner true [] qs args =
      some (locks,[some (lendGrant .Shared x [1]), some (lendGrant .Exclusive y [2,0]), none]) :=
  ⟨rfl,rfl,rfl⟩

theorem pending_blocks_forwarding :
    let blocked := protect inner [(.Shared,y)]
    blocked.granted = inner.granted ∧
    authorize ⟨2,ps.map Prod.fst⟩ blocked .Read (.Via 0 []) = some (x,[1]) ∧
    authorize ⟨2,ps.map Prod.fst⟩ blocked .Change (.Via 1 []) = none ∧
    reserve ⟨2,ps.map Prod.fst⟩ blocked true [] qs args = none := ⟨rfl,rfl,rfl,rfl⟩

theorem first_exclusive :
    let signature : Formals := [(.byMut,intTy)]
    let grants := [some (lendGrant .Exclusive x [])]
    capturePrefix 1 signature signature = true ∧
    reserve mainLayout emptyScope true [] signature [.lend (.Owner x)] = some ([(.Shared,x)],grants) ∧
    reserve ⟨1,[.byMut]⟩ (calleeScope emptyScope grants) true [] signature (forward 1) =
      some ([(.Shared,x)],[some (lendGrant .Exclusive x [0])]) := ⟨rfl,rfl,rfl⟩

end Controls
end Core0.CaptureGrants
