import Pilot.Validator

namespace Validator.Row
set_option maxHeartbeats 2000000

private theorem natEq (x y : Nat) : r_eqb0 x y = true ↔ x = y := by
  induction x generalizing y <;> cases y <;> simp_all [r_eqb0]

private theorem positiveEq (x y : r_positive) : r_eqb1 x y = true ↔ x = y := by
  induction x generalizing y <;> cases y <;> simp_all [r_eqb1]

private theorem intEq (x y : r_z) : r_eqb2 x y = true ↔ x = y := by
  cases x <;> cases y <;> simp [r_eqb2,positiveEq]

private theorem boolEq (x y : Bool) : r_eqb x y = true ↔ x = y := by
  cases x <;> cases y <;> decide

private theorem fieldEq (x y : r_field) : r_field_eqb x y = true ↔ x = y := by
  cases x <;> cases y <;> simp [r_field_eqb]

private theorem modeEq (x y : r_mode) : r_mode_eqb x y = true ↔ x = y := by
  cases x <;> cases y <;> simp [r_mode_eqb]

private theorem listEq {A : Type} {e : A → A → Bool} (he : ∀ x y, e x y = true ↔ x = y)
    (xs ys : List A) : r_list_eqb e xs ys = true ↔ xs = ys := by
  induction xs generalizing ys <;> cases ys <;> simp_all [r_list_eqb]
  split <;> simp_all [Bool.eq_false_iff]

private theorem pathEq (x y : r_path) : r_path_eqb x y = true ↔ x = y := listEq fieldEq x y

private theorem factEq (x y : r_tree r_bit) : r_fact_eqb x y = true ↔ x = y := by
  induction x generalizing y <;> cases y <;> simp_all [r_fact_eqb,boolEq]
  split <;> simp_all [Bool.eq_false_iff]

private theorem factsEq (x y : r_facts) : r_facts_eqb x y = true ↔ x = y := by
  induction x generalizing y <;> cases y <;> simp_all [r_facts_eqb]
  split <;> simp_all [Bool.eq_false_iff,factEq]

private theorem valueEq (x y : r_value) : r_value_eqb x y = true ↔ x = y := by
  induction x generalizing y <;> cases y <;> simp_all [r_value_eqb,intEq]
  all_goals first | exact Subsingleton.elim _ _ | split <;> simp_all [Bool.eq_false_iff]

private theorem boundEq (x y : r_boundary) : r_boundary_eqb x y = true ↔ x = y := by
  cases x <;> cases y <;> simp [r_boundary_eqb]
  all_goals split <;> simp_all [Bool.eq_false_iff,natEq]

private theorem placeEq (x y : r_place) : x = y ↔ x.1 = y.1 ∧ x.2 = y.2 := by
  cases x; cases y; simp

private theorem srcEq (x y : r_src) : r_src_eqb x y = true ↔ x = y := by
  cases x <;> cases y <;> simp [r_src_eqb]
  all_goals repeat' (split <;> simp_all [Bool.eq_false_iff,natEq,pathEq,placeEq])

private theorem msEq (x y : r_mode × r_src) : r_ms_eqb x y = true ↔ x = y := by
  cases x; cases y
  simp only [r_ms_eqb,r_fst,r_snd]
  split <;> simp_all [Bool.eq_false_iff,modeEq,srcEq]

private theorem chainEq (x y : r_chain) : r_chain_eqb x y = true ↔ x = y := by
  cases x; cases y
  simp only [r_chain_eqb]
  split <;> simp_all [Bool.eq_false_iff,listEq natEq,srcEq]

private theorem levelEq (x y : r_level) : r_level_eqb x y = true ↔ x = y := by
  cases x <;> cases y <;> simp [r_level_eqb,boundEq]
  repeat' first | split | split at *
  all_goals simp_all [Bool.eq_false_iff,modeEq,srcEq,chainEq,listEq msEq]

private theorem accessEq (x y : r_access) : r_access_eqb x y = true ↔ x = y := by
  cases x <;> cases y <;> simp [r_access_eqb, r_fst, r_snd]
  all_goals repeat' first | split | split at *
  all_goals simp_all [Bool.eq_false_iff,natEq,pathEq,placeEq,r_fst,r_snd]

private theorem exprEq (x y : r_expr) (h : r_expr_eqb x y = true) : x = y := by
  cases x <;> cases y <;> try contradiction
  all_goals simp [r_expr_eqb,accessEq,valueEq] at h
  all_goals repeat' first | split at h | split at *
  all_goals simp_all [Bool.eq_false_iff,natEq,pathEq,placeEq,r_fst,r_snd]

private theorem jobEq (x y : r_job) (h : r_job_eqb x y = true) : x = y := by
  cases x <;> cases y <;> try contradiction
  all_goals simp [r_job_eqb,natEq,boolEq] at h
  all_goals repeat' first | split at h | split at *
  all_goals try have := exprEq _ _ h
  all_goals simp_all [Bool.eq_false_iff,natEq,pathEq,placeEq,r_fst,r_snd,valueEq,accessEq]

-- Some job constructors are deliberately unsupported. Soundness of
-- successful comparisons suffices. Reflexivity would be too strong.
private theorem listSound {A : Type} {e : A → A → Bool}
    (he : ∀ x y, e x y = true → x = y) (xs ys : List A)
    (h : r_list_eqb e xs ys = true) : xs = ys := by
  induction xs generalizing ys with
  | nil => cases ys <;> first | rfl | contradiction
  | cons a xs ih =>
    cases ys with
    | nil => contradiction
    | cons b ys =>
      simp only [r_list_eqb] at h
      split at h <;> try contradiction
      rename_i hab
      rw [he a b hab, ih ys h]

private theorem ljEq (x y : r_lj) (h : r_lj_eqb x y = true) : x = y := by
  cases x; cases y
  simp only [r_lj_eqb,r_fst,r_snd] at h
  split at h <;> try contradiction
  have := listSound jobEq _ _ h
  simp_all [levelEq]

private theorem originEq (x y : r_origin) : r_origin_eqb x y = true ↔ x = y := by
  cases x <;> cases y <;> simp [r_origin_eqb]
  all_goals repeat' first | split | split at *
  all_goals simp_all [Bool.eq_false_iff,natEq,pathEq,placeEq]

private theorem pairEq {A B : Type} {e : A → A → Bool} {f : B → B → Bool}
    (he : ∀ x y, e x y = true ↔ x = y) (hf : ∀ x y, f x y = true ↔ x = y)
    (x y : A × B) : r_pair_eqb e f x y = true ↔ x = y := by
  cases x; cases y
  simp only [r_pair_eqb,r_fst,r_snd]
  split <;> simp_all [Bool.eq_false_iff]

private theorem writerEq (x y : r_writer) : r_writer_eqb x y = true ↔ x = y := by
  cases x; cases y
  simp only [r_writer_eqb]
  repeat' first | split | split at *
  all_goals simp_all [Bool.eq_false_iff,natEq,pathEq,placeEq,r_fst,r_snd]

private theorem namesEq (x y : r_snm) : r_snm_eqb x y = true ↔ x = y := by
  obtain ⟨⟨a,b⟩,c⟩ := x
  obtain ⟨⟨d,e⟩,f⟩ := y
  simp only [r_snm_eqb,r_sact,r_ssx,r_sws,r_fst,r_snd]
  repeat' first | split | split at *
  all_goals simp_all [Bool.eq_false_iff,listEq (pairEq natEq originEq),
    listEq (pairEq natEq pathEq),listEq writerEq]
private theorem existsRow {α : Type} {p : α → Bool} {xs : List α}
    (h : r_existsb p xs = true) : ∃ x ∈ xs, p x = true := by
  induction xs with
  | nil => contradiction
  | cons x xs ih =>
    cases e : p x with
    | true => exact ⟨x, by simp, e⟩
    | false =>
      simp only [r_existsb,e] at h
      obtain ⟨y,hy,ok⟩ := ih h
      exact ⟨y, by simp [hy], ok⟩

theorem present8In (rows : List r_row8) (pc : Nat) (fs : r_facts) (ls : List r_lj) (ns : r_snm)
    (h : r_present8 rows pc fs ls ns = true) :
    (((pc,fs),ls),ns) ∈ rows := by
  unfold r_present8 at h
  obtain ⟨⟨⟨⟨n,f⟩,l⟩,nm⟩,m,e⟩ := existsRow h
  simp only [r_fst,r_snd] at e
  split at e <;> try contradiction
  rename_i a
  split at a <;> try contradiction
  rename_i b
  split at b <;> try contradiction
  rename_i c
  rw [(natEq _ _).mp c, (factsEq _ _).mp b, listSound ljEq l ls a, (namesEq _ _).mp e] at m
  exact m

end Validator.Row
