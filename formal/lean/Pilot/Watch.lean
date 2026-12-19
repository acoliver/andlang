import Pilot.Validator

namespace Validator.Watch

-- Symbolic name environments now represent loans of both locals and
-- parameter sources. These lemmas use the extracted functions, not a
-- second implementation of the name table.
private theorem eqbNat (a b : Nat) : r_eqb0 a b = (a == b) := by
  induction a generalizing b <;> cases b <;> simp_all [r_eqb0]

@[simp] private theorem beqFalse (a b : Nat) (h : a ≠ b) : (a == b) = false :=
  (beq_eq_false_iff_ne a b).mpr h

private theorem negbBool (b : Bool) : r_negb b = !b := by cases b <;> rfl

private theorem filterList {α : Type} (p : α → Bool) (xs : List α) :
    r_filter p xs = xs.filter p := by
  induction xs with
  | nil => rfl
  | cons x xs ih =>
    cases h : p x <;> simp [r_filter, List.filter, h, ih]

private theorem forgetFilter (E : r_senv) (n : Nat) :
    r_sforget n E = E.filter (fun b => b.1 != n) := by
  simp only [r_sforget, filterList, r_fst, eqbNat, negbBool]
  congr 1
  funext b
  by_cases h : n = b.1
  · simp [bne,h]
  · simp [bne,h,Ne.symm h]

theorem slookup_forget_other (E : r_senv) (n k : Nat) (h : k ≠ n) :
    r_slookup k (r_sforget n E) = r_slookup k E := by
  rw [forgetFilter]
  induction E with
  | nil => rfl
  | cons b E ih =>
    obtain ⟨j, v⟩ := b
    by_cases hn : j = n
    · subst j
      simp [List.filter, r_slookup, eqbNat, h, ih]
    · have hbn : (j != n) = true := by simp [bne,hn]
      by_cases hk : k = j <;> simp [List.filter, hbn, hk, r_slookup,eqbNat,ih]

private theorem lookup_forget_same (E : r_senv) (n : Nat) :
    r_slookup n (r_sforget n E) = none := by
  rw [forgetFilter]
  induction E with
  | nil => rfl
  | cons b E ih =>
    obtain ⟨j, v⟩ := b
    by_cases hj : j = n
    · subst j
      simp [List.filter, ih]
    · have hnj : n ≠ j := Ne.symm hj
      have hbn : (j != n) = true := by simp [bne,hj]
      simp [List.filter, hbn, hnj, r_slookup, eqbNat, ih]

theorem slookup_forget (E : r_senv) (k n : Nat) (o : r_sorigin)
    (h : r_slookup k (r_sforget n E) = some o) :
    k ≠ n ∧ r_slookup k E = some o := by
  by_cases he : k = n
  · subst k
    rw [lookup_forget_same] at h
    contradiction
  · exact ⟨he, (slookup_forget_other E n k he) ▸ h⟩

theorem sforget_absent (n : Nat) (E : r_senv) :
    n ∉ (r_sforget n E).map Prod.fst := by
  rw [forgetFilter]
  intro h
  rcases List.mem_map.mp h with ⟨b, hb, he⟩
  have hf := (List.mem_filter.mp hb).2
  simp [he] at hf

theorem slookup_insert (n : Nat) (o : r_sorigin) (E : r_senv) (k : Nat)
    (fresh : n ∉ E.map Prod.fst) :
    r_slookup k (r_sinsert n o E) = r_slookup k ((n,o) :: E) := by
  induction E with
  | nil => rfl
  | cons b E ih =>
    obtain ⟨j,v⟩ := b
    have hnj : n ≠ j := by
      intro he
      apply fresh
      simp [he]
    have hE : n ∉ E.map Prod.fst := by
      intro hm
      apply fresh
      simp [hm]
    by_cases hlt : r_ltb n j = true
    · simp [r_sinsert, hlt]
    · have hf : r_ltb n j = false := Bool.eq_false_iff.mpr hlt
      simp only [r_sinsert, hf]
      have hh := ih hE
      simp only [r_slookup, eqbNat] at hh ⊢
      rw [hh]
      by_cases hk : k = n
      · subst k
        simp [hnj]
      · by_cases hj : k = j
        · subst k; simp [Ne.symm hnj]
        · simp [hk,hj]

theorem slookup_bind (E : r_senv) (n : Nat) (o : r_sorigin) (k : Nat) :
    r_slookup k (r_senv_bind n o E) =
      if r_eqb0 k n then some o else r_slookup k E := by
  rw [r_senv_bind, slookup_insert n o _ k (sforget_absent n E)]
  by_cases h : k = n
  · subst k
    simp [r_slookup, eqbNat]
  · simp [r_slookup, eqbNat, h, slookup_forget_other E n k h]

theorem slookup_in (k : Nat) (E : r_senv) (o : r_sorigin)
    (h : r_slookup k E = some o) : (k,o) ∈ E := by
  induction E with
  | nil => contradiction
  | cons b E ih =>
    obtain ⟨j,v⟩ := b
    by_cases he : k = j
    · subst k
      simp [r_slookup,eqbNat] at h
      simp [h]
    · simp [r_slookup,eqbNat,he] at h
      exact List.mem_cons_of_mem _ (ih h)

theorem in_sinsert (b : Nat × r_sorigin) (n : Nat) (o : r_sorigin) (E : r_senv)
    (h : b ∈ r_sinsert n o E) : b = (n,o) ∨ b ∈ E := by
  induction E with
  | nil => simpa [r_sinsert] using h
  | cons x E ih =>
    obtain ⟨j,v⟩ := x
    cases hj : r_ltb n j <;> simp [r_sinsert,hj] at h
    · rcases h with h | h
      · right; simp [h]
      · rcases ih h with h | h
        · exact Or.inl h
        · exact Or.inr (List.mem_cons_of_mem _ h)
    · rcases h with h | h
      · exact Or.inl h
      · exact Or.inr (List.mem_cons.mpr h)

theorem in_sforget (b : Nat × r_sorigin) (n : Nat) (E : r_senv)
    (h : b ∈ r_sforget n E) : b ∈ E := by
  rw [forgetFilter] at h
  exact (List.mem_filter.mp h).1

theorem in_senv_bind (b : Nat × r_sorigin) (n : Nat) (o : r_sorigin) (E : r_senv)
    (h : b ∈ r_senv_bind n o E) : b = (n,o) ∨ b ∈ E := by
  rcases in_sinsert b n o _ h with h | h
  · exact Or.inl h
  · exact Or.inr (in_sforget b n E h)

private theorem appList {α : Type} (a b : List α) : r_app a b = a ++ b := by
  induction a <;> simp_all [r_app]

private theorem memFlat {α β : Type} (p : α → List β) (xs : List α) (y : β) :
    y ∈ r_flat_map p xs ↔ ∃ x ∈ xs, y ∈ p x := by
  induction xs with
  | nil => simp [r_flat_map]
  | cons x xs ih =>
    simp only [r_flat_map, appList, List.mem_append, ih, List.mem_cons]
    constructor
    · rintro (hx | ⟨z,hz,hy⟩)
      · exact ⟨x,Or.inl rfl,hx⟩
      · exact ⟨z,Or.inr hz,hy⟩
    · rintro ⟨z,hz,hy⟩
      rcases hz with rfl | hz
      · exact Or.inl hy
      · exact Or.inr ⟨z,hz,hy⟩

private theorem mapList {α β : Type} (f : α → β) (xs : List α) :
    r_map f xs = xs.map f := by
  induction xs <;> simp_all [r_map]

theorem nlocks_sub (d : r_definition) (E E' : r_senv) (ws ws' : List r_writer)
    (sub : ∀ b ∈ E', b ∈ E ∨ ∀ s, b.2 = .r_SLoan s → r_valid d (.r_Shared,s) = true)
    (valid : ∀ y ∈ r_nlocks E ws, r_valid d y = true) :
    ∀ y ∈ r_nlocks E' ws', r_valid d y = true := by
  intro y hy
  simp only [r_nlocks, appList, List.mem_append, memFlat, mapList] at hy
  rcases hy with ⟨b,hb,hy⟩ | hy
  · rcases sub b hb with old | new
    · apply valid
      simp only [r_nlocks, appList, List.mem_append, memFlat]
      exact Or.inl ⟨b,old,hy⟩
    · obtain ⟨n,o⟩ := b
      cases o with
      | r_SScalar => simp [r_snd] at hy
      | r_SLoan s =>
        simp [r_snd] at hy
        subst y
        exact new s rfl
  · rcases List.mem_map.mp hy with ⟨w,_hw,he⟩
    rw [← he]
    rfl

theorem nlocks_loan (d : r_definition) (E : r_senv) (ws : List r_writer)
    (k : Nat) (s : r_src)
    (valid : ∀ y ∈ r_nlocks E ws, r_valid d y = true)
    (h : (k,.r_SLoan s) ∈ E) : r_valid d (.r_Shared,s) = true := by
  apply valid
  simp only [r_nlocks, appList, List.mem_append, memFlat]
  exact Or.inl ⟨(k,.r_SLoan s),h,by simp [r_snd]⟩

theorem valid_sext (d : r_definition) (m : r_mode) (s : r_src) (fs : r_path) :
    r_valid d (m,r_sext s fs) = r_valid d (m,s) := by cases s <;> rfl

-- The new binding case preserves the valid-lock invariant of symbolic
-- names. This is the executable-table component of nrel_bind, not
-- the complete relation to the operational machine.
theorem sbind_locks_valid (d : r_definition) (nm : r_snm) (n : Nat)
    (s : r_src) (fs : r_path)
    (vs : r_valid d (.r_Shared,s) = true)
    (old : ∀ y ∈ r_nl nm, r_valid d y = true) :
    ∀ y ∈ r_nl (r_sbind nm n s fs), r_valid d y = true := by
  change ∀ y ∈ r_nlocks (r_senv_bind n (.r_SLoan s) (r_sact nm)) (r_sws nm), r_valid d y = true
  apply nlocks_sub d (r_sact nm) _ (r_sws nm) _ _ old
  intro b hb
  rcases in_senv_bind b n (.r_SLoan s) _ hb with rfl | h
  · right
    intro s' he
    cases he
    exact vs
  · exact Or.inl h

-- WatchAt keeps the full symbolic source, even for a parameter; the
-- path suffix is stored separately. TouchAt after Last cannot continue.
theorem sbind_source (nm : r_snm) (n : Nat) (s : r_src) (fs : r_path) :
    r_slookup n (r_sact (r_sbind nm n s fs)) = some (.r_SLoan s) := by
  change r_slookup n (r_senv_bind n (.r_SLoan s) (r_sact nm)) = _
  rw [slookup_bind]
  simp [eqbNat]

theorem touch_after_last (d : r_definition) (ls : List r_level) (free : Bool)
    (n : Nat) (rest : List r_job) (nm : r_snm) (G : r_facts)
    (K : r_snm → r_facts → Bool) :
    r_jobs8 d ls free (.r_Last0 n :: .r_TouchAt n :: rest) nm G K = false := by
  cases free <;> simp [r_jobs8, r_schange, r_sact, r_fst, lookup_forget_same]

theorem touch_missing (d : r_definition) (ls : List r_level) (free : Bool)
    (n : Nat) (rest : List r_job) (nm : r_snm) (G : r_facts)
    (K : r_snm → r_facts → Bool)
    (missing : r_slookup n (r_sact nm) = none) :
    r_jobs8 d ls free (.r_TouchAt n :: rest) nm G K = false := by
  cases free <;> simp [r_jobs8, missing]

theorem touch_scalar (d : r_definition) (ls : List r_level) (free : Bool)
    (n : Nat) (rest : List r_job) (nm : r_snm) (G : r_facts)
    (K : r_snm → r_facts → Bool)
    (scalar : r_slookup n (r_sact nm) = some .r_SScalar) :
    r_jobs8 d ls free (.r_TouchAt n :: rest) nm G K = false := by
  cases free <;> simp [r_jobs8, scalar]

end Validator.Watch
