import Pilot.BackfillGraphScopeAuth

set_option autoImplicit false
namespace Core0.GraphScope
open Pilot.Ownership GraphForward
open Core1 (Layout Grant Formals loanMode)
open Core2 (Scope Definition Argument calleeLayout calleeScope inputsOk reserve)

theorem wflFps (d : Definition) (ls : List Level) (w : wfl d ls) : ∀ y ∈ kfps ls, valid d y = true := by
  induction ls with
  | nil => simp [kfps]
  | cons l ls ih =>
    cases l with
    | lOpen | lHidden => exact ih w
    | lChild => exact (GraphNested.validApp _ _ _).mpr ⟨w.2.1,ih w.2.2.2⟩

theorem kidlistFps (I : Layout) (C : Scope) (ls : List Level) (g : Grant) (y : mode × place)
    (hg : g ∈ kidlist I C ls) (hy : y ∈ g.footprint) : ∃ z ∈ kfps ls, y = (z.1,rplace I C z.2) := by
  induction ls with
  | nil => simp [kidlist] at hg
  | cons l ls ih =>
    cases l with
    | lOpen | lHidden => exact ih hg
    | lChild =>
      rw [kidlist,List.mem_append,List.mem_singleton] at hg
      rcases hg with old | rfl
      · obtain ⟨z,hz,eq⟩ := ih old
        exact ⟨z,List.mem_append.mpr (.inr hz),eq⟩
      · obtain ⟨z,hz,rfl⟩ := List.mem_map.mp hy
        exact ⟨z,List.mem_append.mpr (.inl hz),rfl⟩

section
variable (P : Facts) (c : Scope) (d : Definition) (gs : List (Option Grant))
local notation "IL" => calleeLayout P.length d
local notation "CS" => calleeScope c gs

theorem reserveReal3 (inputs : inputsOk P c d gs) (dis : disjointGrants gs) (ls : List Level) (first : Bool)
    (seen : List (mode × Source)) (ps : Formals) (args : List Argument) (L : List (mode × Source))
    (sym : List (Option Plan)) (w : wfl d ls) (vs : ∀ x ∈ seen, valid d x = true)
    (plan : symReserve3 d ls first seen ps args = some (L,sym)) :
    reserve IL (rscope IL CS ls) first (realL IL CS seen) ps args = some (realL IL CS L,realG3 IL CS sym) ∧
    (∀ x ∈ L, valid d x = true) ∧ ∀ x, some x ∈ sym → entryOk d ls x := by
  induction ps generalizing first seen args L sym with
  | nil =>
    cases args <;> simp [symReserve3] at plan
    obtain ⟨rfl,rfl⟩ := plan
    exact ⟨rfl,by simp⟩
  | cons pt ps ih =>
    obtain ⟨pm,t⟩ := pt
    cases args with
    | nil => contradiction
    | cons a args =>
      cases lm : loanMode pm <;> cases a <;> simp only [symReserve3,lm] at plan <;> try contradiction
      case some.lend m a =>
        split at plan <;> try contradiction
        rename_i s ch auth
        split at plan <;> try contradiction
        rename_i ok
        split at plan <;> try contradiction
        rename_i L' sym' rest
        obtain ⟨rfl,rfl⟩ := Prod.mk.inj (Option.some.inj plan)
        obtain ⟨real,v,same⟩ := sauthSound P c d gs inputs dis ls m a s ch w auth
        obtain ⟨r,vl,ent⟩ := ih false ((m,s)::seen) args L' sym'
          (by rw [List.forall_mem_cons]; exact ⟨v,vs⟩) rest
        refine ⟨?_,by rw [List.forall_mem_cons]; exact ⟨validPending _ _ _ _ v,vl⟩,?_⟩
        · have cl : clear_of (borrow_intent m) (rplace IL CS s) (realL IL CS seen) = true := by
            apply clearEach
            intro y mem
            obtain ⟨x,hx,rfl⟩ := List.mem_map.mp mem
            exact compatReal P c d gs inputs dis (m,s) x v (vs x hx) (List.all_eq_true.mp ok x hx)
          simp only [reserve,lm,real,cl,if_true]
          change reserve IL (rscope IL CS ls) false ((m,rplace IL CS s) :: realL IL CS seen) ps args = _ at r
          rw [r]
          rfl
        · intro x hx
          rcases List.mem_cons.mp hx with head | tail
          · cases Option.some.inj head
            refine ⟨v,same,?_⟩
            unfold sauth at auth
            split at auth <;> try contradiction
            split at auth <;> try contradiction
            rename_i ok'
            obtain ⟨rfl,rfl⟩ := Prod.mk.inj (Option.some.inj auth)
            exact (Bool.and_eq_true _ _).mp ok' |>.2
          · exact ent x tail
      all_goals
        split at plan <;> try contradiction
        rename_i L' sym' rest
        obtain ⟨rfl,rfl⟩ := Prod.mk.inj (Option.some.inj plan)
        obtain ⟨r,vl,ent⟩ := ih false seen args L' sym' vs rest
        refine ⟨?_,vl,fun x hx => ent x (by simpa using hx)⟩
        simp only [reserve,lm,r]
        rfl
end

theorem projNth (gs : List (Option Plan)) (n : Nat) (x : mode × Source)
    (h : (proj gs)[n]? = some (some x)) : ∃ ch, gs[n]? = some (some (x,ch)) := by
  rw [proj,List.getElem?_map] at h
  cases e : gs[n]? with
  | none => rw [e] at h; contradiction
  | some y =>
    rw [e] at h
    rcases y with _ | ⟨z,ch⟩
    · simp at h
    · exact ⟨ch,by rw [show z = x from Option.some.inj (Option.some.inj h)]⟩

theorem projIn (gs : List (Option Plan)) (x : mode × Source) (ch : Chain) (mem : some (x,ch) ∈ gs) :
    some x ∈ proj gs := List.mem_map.mpr ⟨_,mem,rfl⟩

end Core0.GraphScope
