import Pilot.BackfillGraphPrivateObligations

set_option autoImplicit false
namespace Core0.GraphPrivate
open Pilot.Memory Pilot.Ownership CallGraph GraphCheck GraphForward GraphNested GraphScope GraphRegion GraphView GraphJobs GraphNames GraphIndex
open Core1 (Grant localPlace subplace)
open Core2 (Definition Scope protect authorize inputsOk)
open Modular (Spec Pred obligation)

variable (g : Program) (d0 : Definition) (rows : List Row8)
variable (P : Facts) (c : Scope) (gs0 : List (Option Grant)) (stack : List Saved)
variable (give : Kont) (post : Spec) (exit : Pred)
local notation "OB" => Stable8.OB g d0 rows P c gs0 stack give post exit
local notation "FR" => Stable8.FR d0 P c gs0
local notation "IL" => Stable8.I d0 P
local notation "CS" => Stable8.C c gs0

theorem ob_jobs8 (inputs : inputsOk P c d0 gs0) (dis : disjointGrants gs0)
    (ls : List LJ) (js : List Job) (locks : loans) (after : Phase) (free : Bool)
    (K : snm → Facts → Bool) (G : Facts) (nm : snm) (ns : Live.Names)
    (w : wfl d0 (ls.map Prod.fst)) (r : nrel d0 IL CS nm ns)
    (aft : aft8 g d0 rows give ls locks after free K)
    (ok : jobs8 d0 (ls.map Prod.fst) free js nm G K = true) :
    OB ⟨FR ls [] ns,stack,.jobs js locks after⟩ (P ++ G) := by
  unfold Stable8.OB
  cases js with
  | nil => exact ob_after g d0 rows P c gs0 stack give ls locks after free K G nm ns w r aft ok
  | cons a rest =>
    have vn := VN d0 P c gs0 nm ns r
    have eff := eff8t d0 P c gs0 ls nm ns r
    have layout : (FR ls [] ns).layoutOf = IL := rfl
    have names : (FR ls [] ns).namesOf = ns := rfl
    rw [dec_job]
    cases a <;> simp only [jobs8] at ok
    case raise => exact True.intro
    case assert b =>
      cases b
      · exact True.intro
      · exact inv8.jobs ls rest locks after free K G nm ns w r aft ok
    case hook => exact inv8.jobs ls rest locks after free K G nm ns w r aft ok
    case alias | last =>
      split at ok <;> try contradiction
      rename_i nm' ch
      obtain ⟨ns',hc,hr⟩ := nrel_change d0 IL CS nm ns _ nm' r ch
      simp only [names,hc]
      exact inv8.jobs ls rest locks after free K G nm' ns' w hr aft ok
    case lastMut n =>
      split at ok <;> try contradiction
      rename_i writer others ex
      simp only [names,r.2.1,ex]
      exact inv8.jobs ls rest locks after free K G (swriters nm others) _ w
        (nrel_writers d0 IL CS nm ns others r) aft ok
    -- The remaining jobs require a non-view continuation and hence no unwind locks.
    all_goals
      cases free <;> try contradiction
      have lk := aft8_free g d0 rows give ls locks after false K aft rfl
      subst locks
      simp only [Bool.false_eq_true,if_false] at ok
    case watchMut.false n p fs =>
      split at ok <;> try contradiction
      rename_i pair ex au
      obtain ⟨s,ch⟩ := pair
      simp only [Bool.and_eq_true] at ok
      obtain ⟨⟨⟨nc,rd⟩,path⟩,tail⟩ := ok
      obtain ⟨via,auth⟩ := owner_sound P c d0 gs0 inputs dis _ _ .Exclusive p s ch w vn au nc
      simp only [borrow_intent] at auth
      simp only [names,r.2.1,ex,layout,protect_nil,eff,auth,subplace_local]
      exact ⟨place_readyb_sound P c d0 gs0 inputs G p rd,
        inv8.check ls _ rest after K G (swriters nm (⟨n,p,fs⟩ :: sws nm)) _ w
          (nrel_writers d0 IL CS nm ns _ r) aft (place_readyb_sound P c d0 gs0 inputs G _ path) tail⟩
    case setMut.false n v =>
      split at ok <;> try contradiction
      rename_i writer others ex
      split at ok <;> try contradiction
      rename_i H wr
      simp only [private8 d0 P c gs0 ls [] nm ns n r,ex,protect_nil]
      exact ⟨P,G,H,rfl,rfl,top_write_sound P c d0 gs0 inputs dis _ _ G _ _ H w
        (nrel_others d0 IL CS nm ns others r) wr,inv8.jobs ls rest [] after false K H nm ns w r aft ok⟩
    case watch.false n p fs =>
      split at ok <;> try contradiction
      rename_i pair au
      obtain ⟨s,ch⟩ := pair
      simp only [Bool.and_eq_true] at ok
      obtain ⟨⟨⟨nc,rd⟩,path⟩,tail⟩ := ok
      obtain ⟨via,auth⟩ := owner_sound P c d0 gs0 inputs dis _ _ .Shared p s ch w vn au nc
      simp only [borrow_intent] at auth
      simp only [layout,protect_nil,eff,auth,subplace_local]
      exact ⟨place_readyb_sound P c d0 gs0 inputs G p rd,
        inv8.check ls _ rest after K G (sbind nm n (.loc p) fs) _ w
          (nrel_bind d0 IL CS nm ns n (.loc p) fs rfl r) aft (place_readyb_sound P c d0 gs0 inputs G _ path) tail⟩
    case watchAt.false n a fs =>
      split at ok <;> try contradiction
      rename_i s ch au
      simp only [Bool.and_eq_true] at ok
      obtain ⟨⟨⟨nc,rd⟩,path⟩,tail⟩ := ok
      obtain ⟨real,vs,_⟩ := sauthSound P c d0 gs0 inputs dis _ .Shared a s ch w au
      have clear := nclear_sound P c d0 gs0 inputs dis .Shared s _ vs vn nc
      have auth : authorize IL (protect (rscope IL CS (ls.map Prod.fst)) (realL IL CS (nl nm))) .Read a =
          some (rplace IL CS s,rviaChain CS ch) := authorizeProtect _ _ _ _ _ _ _ real clear
      simp only [layout,protect_nil,eff,auth,← rplaceSext IL CS s fs (foundValid P c d0 gs0 inputs _ s vs)]
      exact ⟨srcReadySound P c d0 gs0 inputs G .Shared s vs rd,
        inv8.check ls _ rest after K G (sbind nm n s fs) _ w (nrel_bind d0 IL CS nm ns n s fs vs r) aft
          (srcReadySound P c d0 gs0 inputs G .Shared _ (by rw [valid_sext]; exact vs) path) tail⟩
    case touchAt.false n =>
      split at ok <;> try contradiction
      rename_i s lookup
      rw [Bool.and_eq_true] at ok
      have vs := nrel_source d0 IL CS nm ns n s r lookup
      simp only [names,selected_rel d0 IL CS nm ns n s r lookup,
        ← rplaceSext IL CS s _ (foundValid P c d0 gs0 inputs _ s vs)]
      exact ⟨srcReadySound P c d0 gs0 inputs G .Shared _ (by rw [valid_sext]; exact vs) ok.1,
        inv8.jobs ls rest [] after false K G nm ns w r aft ok.2⟩
    case touch.false n =>
      split at ok <;> try contradiction
      rename_i e sn
      split at ok <;> try contradiction
      rename_i t H read
      simp only [named8 d0 P c gs0 ls [] nm ns n e r sn,protect_nil,eff]
      exact ⟨P,G,t,H,rfl,rfl,top_atom_sound P c d0 gs0 inputs dis _ _ G e t H w vn read,
        fun _ _ _ => inv8.jobs ls rest [] after false K H nm ns w r aft ok⟩
    case inspect.false e =>
      split at ok <;> try contradiction
      rename_i t H read
      simp only [protect_nil,eff]
      exact ⟨P,G,t,H,rfl,rfl,top_atom_sound P c d0 gs0 inputs dis _ _ G e t H w vn read,
        fun _ _ _ => inv8.jobs ls rest [] after false K H nm ns w r aft ok⟩
    case assign.false a e =>
      split at ok <;> try contradiction
      rename_i t H read
      simp only [protect_nil,eff]
      refine ⟨P,G,t,H,rfl,rfl,top_atom_sound P c d0 gs0 inputs dis _ _ G e t H w vn read,?_⟩
      intro v sh _
      exact inv8.install ls a v rest after K H nm ns w r aft (by rw [sh]; exact ok)
    case retireLocal.false slot =>
      split at ok <;> try contradiction
      rename_i pair H au cl
      obtain ⟨s,ch⟩ := pair
      rw [Bool.and_eq_true] at ok
      obtain ⟨via,auth⟩ := owner_sound P c d0 gs0 inputs dis _ _ .Exclusive (slot,[]) s ch w vn au ok.1
      obtain ⟨_,_,clr⟩ := retireSound P c d0 gs0 inputs dis _ G slot s ch H w au cl
      simp only [borrow_intent] at auth
      simp only [layout,protect_nil,eff,auth]
      exact ⟨P ++ H,clr,inv8.jobs ls rest [] after false K H nm ns w r aft ok.2⟩

end Core0.GraphPrivate
