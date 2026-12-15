import Pilot.Row
namespace Validator.Join
open Validator
set_option maxRecDepth 8000
set_option maxHeartbeats 3000000
theorem distinctJobs :
    r_check 1 2 [r_pending 1,r_pending 2] = true ∧
    r_check 1 2 [r_pending 2,r_pending 1] = true ∧
    r_check 1 2 [r_pending 1] = false ∧ r_check 1 2 [r_pending 2] = false ∧
    r_check 1 2 [r_pending 1, r_pending 1] = false ∧
    r_check 1 2 [r_inside 4 [.r_Hook 1,.r_Hook 2]] = false := by repeat' first | constructor | rfl
theorem identicalJobs : r_check 1 1 [r_pending 1] = true := by rfl

-- Eliminate the Boolean guards of validate10 without assuming the table
-- came from the compiler. These lemmas work for arbitrary row order.
private theorem allRows {α : Type} {p : α → Bool} {xs : List α}
    (h : r_forallb p xs = true) (x : α) (m : x ∈ xs) : p x = true := by
  induction xs with
  | nil => contradiction
  | cons y ys ih =>
    cases e : p y <;> simp only [r_forallb,e] at h
    rcases List.mem_cons.mp m with he|ht
    · exact he.symm ▸ e
    · exact ih h ht

private def block (js : List r_job) : r_lj := (.r_LOpen .r_Block,js)
private theorem inside (rows : List r_row8) (pc : Nat) (js : List r_job)
    (h : r_present8 rows pc r_f [block js] r_no_names = true) : r_inside pc js ∈ rows :=
  Row.present8In rows pc r_f [block js] r_no_names h

theorem bothRequired (a b : Nat) (ifc : r_iface) (own : Nat → Option (Nat × Nat))
    (ph : List (r_definition × Nat)) (evidence : List (List r_row8)) (rows : List r_row8)
    (h : r_validate10 (r_graph a b) ifc own ph evidence 0 r_f rows r_int_ty r_f = true) :
    r_pending a ∈ rows ∧ r_pending b ∈ rows := by
  unfold r_validate10 at h
  split at h <;> try contradiction
  rename_i nodes
  split at nodes <;> try contradiction
  rename_i entry
  split at entry <;> try contradiction
  have start := Row.present8In rows 0 r_f [] r_no_names entry
  have first := allRows nodes _ start
  have nx : r_present8 rows 1 r_f [block []] r_no_names = true := by
    change (match r_present8 rows 1 r_f [block []] r_no_names with
      | true => true | false => false) = true at first
    split at first <;> first | assumption | contradiction
  have test := allRows nodes _ (inside rows 1 [] nx)
  have fork : r_present8 rows 2 r_f [block []] r_no_names = true ∧
              r_present8 rows 3 r_f [block []] r_no_names = true := by
    change (match (match r_present8 rows 2 r_f [block []] r_no_names with
      | true => r_present8 rows 3 r_f [block []] r_no_names
      | false => false) with | true => true | false => false) = true at test
    split at test <;> try contradiction
    rename_i both
    split at both <;> try contradiction
    exact ⟨by assumption,both⟩
  have left := allRows nodes _ (inside rows 2 [] fork.1)
  have right := allRows nodes _ (inside rows 3 [] fork.2)
  constructor
  · apply inside rows 4 [.r_Hook a]
    change (match r_present8 rows 4 r_f [block [.r_Hook a]] r_no_names with
      | true => true | false => false) = true at left
    split at left <;> first | assumption | contradiction
  · apply inside rows 4 [.r_Hook b]
    change (match r_present8 rows 4 r_f [block [.r_Hook b]] r_no_names with
      | true => true | false => false) = true at right
    split at right <;> first | assumption | contradiction
end Validator.Join
