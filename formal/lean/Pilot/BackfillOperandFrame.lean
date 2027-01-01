import Pilot.BackfillCore2Soundness

set_option autoImplicit false
namespace Core0.OperandFrame
open Pilot.Memory Pilot.Ownership
open Core1 (Layout Formals Grant)
open Core2 (Scope Table Argument Definition atomType protect baseOk inputsOk ArgumentsType CallPlan ExprType)

theorem other_fields (fs qs : path) (old new updated : Fact) :
    setFields fs old new = some updated → path_overlap fs qs = false →
    getFields qs updated = getFields qs old := by
  induction fs generalizing old updated qs with
  | nil => simp [path_overlap]
  | cons f fs ih =>
    intro put apart
    cases f <;> cases old <;> simp [setFields] at put
    all_goals
      obtain ⟨_, rest, rfl⟩ := put
      cases qs with
      | nil => cases apart
      | cons q qs => cases q <;> simp [getFields, path_overlap] at apart ⊢ <;> exact ih _ _ _ rest apart

theorem replace_frame (n : Nat) (F : Facts) (a : Fact) (G : Facts) :
    replaceLocal n F a = some G → F.length = G.length ∧
    ∀ j, G[j]? = if n == j then some a else F[j]? := by
  induction n generalizing F G with
  | zero =>
    cases F <;> simp [replaceLocal]
    rintro rfl; constructor; · rfl
    intro j
    cases j <;> simp
  | succ n ih =>
    cases F <;> simp [replaceLocal]
    rintro R tail rfl
    obtain ⟨len, lookup⟩ := ih _ _ tail
    refine ⟨by simp [len], ?_⟩
    intro j
    cases j <;> simp [lookup]

theorem put_frame (F : Facts) (p : place) (a : Fact) (G : Facts) : put F p a = some G →
    F.length = G.length ∧ ∀ q, overlaps p q = false → get G q = get F q := by
  obtain ⟨n,fs⟩ := p
  intro h
  simp only [put, bind, Option.bind] at h
  cases e : F[n]? with
  | none => rw [e] at h; cases h
  | some old =>
    rw [e] at h
    cases u : setFields fs old a with
    | none => simp [u] at h
    | some v =>
      simp only [u] at h
      obtain ⟨len, lookup⟩ := replace_frame n F v G h
      refine ⟨by simp [len], ?_⟩
      rintro ⟨j,qs⟩ apart
      simp only [Pilot.Memory.get,lookup]
      split
      · rename_i eq
        have : n = j := eq_of_beq eq
        subst j
        rw [e]
        exact other_fields fs qs _ _ _ u (by simpa [overlaps] using apart)
      · rfl

def preserves (I : Layout) (C : Scope) (P F G : Facts) :=
  F.length = G.length ∧ (baseOk I P → ∀ m q, (m,q) ∈ C.pending → get (P ++ G) q = get (P ++ F) q)

theorem atom_frame (I : Layout) (C : Scope) (P F : Facts) (e : Expr) (t : Ty) (G : Facts) :
    atomType I C P F e t G → preserves I C P F G := by
  rintro ⟨allowed, atom⟩
  cases atom with
  | literal | copy => exact ⟨rfl, fun _ _ _ _ => rfl⟩
  | move _ _ _ h =>
    refine ⟨(put_frame _ _ _ _ h).1, ?_⟩
    intro base m q guard
    exact (put_frame _ _ _ _ (Core1.putLocalBase base h)).2 q
      (Core2.pendingChangeDisjoint (.inl rfl) allowed guard)

theorem operands_preserve (T : Table) (I : Layout) (C : Scope) (P F : Facts) (ps : Formals)
    (args : List Argument) (G : Facts) : ArgumentsType T I C P F ps args G → preserves I C P F G := by
  intro typed
  refine ArgumentsType.rec (motive_1 := fun D Q A _ _ B _ => preserves I D Q A B)
    (motive_2 := fun D Q A _ _ B _ => preserves I D Q A B) ?_ ?_ ?_ ?_ ?_ typed
  · intros; apply atom_frame; assumption
  · intro D Q A f inner d t B L gs _ _ _ _ _ ih
    exact ⟨ih.1, fun base m p guard => ih.2 base m p (List.mem_append.mpr (.inr guard))⟩
  · intros; exact ⟨rfl, fun _ _ _ _ => rfl⟩
  · intros; assumption
  · intro D Q A t a e rest tail B H _ _ _ first later
    exact ⟨first.1.trans later.1, fun base m p guard =>
      (later.2 base m p guard).trans (first.2 base m p guard)⟩

theorem activation_inputs (T : Table) (I : Layout) (C : Scope) (P F : Facts) (d : Definition)
    (args : List Argument) (L : loans) (gs : List (Option Grant)) (G : Facts) :
    baseOk I P → CallPlan I C P F d args L gs →
    ArgumentsType T I (protect C L) P F d.parameters args G → inputsOk (P ++ G) C d gs := by
  intro base plan typed
  obtain ⟨len,keep⟩ := operands_preserve _ _ _ _ _ _ _ _ typed
  cases plan with
  | reserved reserve inputs =>
    unfold inputsOk
    rw [show (P ++ G).length = (P ++ F).length by simp [len]]
    refine ⟨inputs.1, inputs.2.1, ?_⟩
    intro i pm t m formal mode
    obtain ⟨g,via,slot,gm,auth,ready⟩ := inputs.2.2 i pm t m formal mode
    refine ⟨g,via,slot,gm,auth,?_⟩
    have mask := (Core2.reserveFootprints reserve g (List.getElem?_mem slot)).2
    have guard : ∃ k, (k,g.target) ∈ (protect C L).pending := by
      rcases mask with h | h <;> exact ⟨_, List.mem_append.mpr (.inl h)⟩
    obtain ⟨k,h⟩ := guard
    unfold Core1.readyAt
    rw [keep base k _ h]
    exact ready

theorem typed_owned_call (T : Table) (I : Layout) (C : Scope) (P F : Facts) (f : Nat)
    (args : List Argument) (d : Definition) (t : Ty) (G : Facts) (L : loans) (gs : List (Option Grant)) :
    baseOk I P → T[f]? = some d → d.returns = .owned t → CallPlan I C P F d args L gs →
    ArgumentsType T I (protect C L) P F d.parameters args G → Core2.ExprType T I C P F (.call f args) t G := by
  intro base lookup result plan typed
  exact .callOwned lookup result plan typed (activation_inputs _ _ _ _ _ _ _ _ _ _ base plan typed)

end Core0.OperandFrame
