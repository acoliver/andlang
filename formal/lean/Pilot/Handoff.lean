import Pilot.Validator

namespace Validator.Handoff
open Validator

private def both (a b : Bool) := match a with | true => b | false => false
private theorem both_true (a b : Bool) : both a b = true ↔ a = true ∧ b = true := by
  cases a <;> simp [both]
local infixl:35 " ∧ᵇ " => both

-- GraphHandoff.node11_ok extends, rather than replaces, node9_ok.
theorem node11_conservative (g : r_program) (d : r_definition)
    (rows : List r_row8) (give : r_ty → r_facts → Bool) (r : r_row8)
    (h : r_node9_ok g d rows give r = true) :
    r_node11_ok g d rows give r = true := by
  unfold r_node11_ok
  rw [h]

private theorem allMono {α : Type} {p q : α → Bool}
    (imp : ∀ a, p a = true → q a = true) (xs : List α)
    (h : r_forallb p xs = true) : r_forallb q xs = true := by
  induction xs with
  | nil => rfl
  | cons a xs ih =>
    change (p a ∧ᵇ r_forallb p xs) = true at h
    change (q a ∧ᵇ r_forallb q xs) = true
    simp only [both_true] at h ⊢
    exact ⟨imp a h.1, ih h.2⟩

theorem validate11_fn_conservative (g : r_program) (d : r_definition)
    (entry : Nat) (rows : List r_row8)
    (h : r_validate9_fn g d entry rows = true) :
    r_validate11_fn g d entry rows = true := by
  change (r_present8 rows entry (r_entry_facts d) [] r_no_names ∧ᵇ
          r_forallb (r_node9_ok g d rows (r_give3_fn d)) rows) = true at h
  change (r_present8 rows entry (r_entry_facts d) [] r_no_names ∧ᵇ
          r_forallb (r_node11_ok g d rows (r_give3_fn d)) rows) = true
  simp only [both_true] at h ⊢
  exact ⟨h.1, allMono (node11_conservative g d rows (r_give3_fn d)) rows h.2⟩

-- Direct port of the upstream universal table-conservativity obligation.
-- This does not prove operational certification for new hand-off nodes.
theorem validate11_conservative (g : r_program) (ifc : r_iface)
    (own : Nat → Option (Nat × Nat)) (ph : List (r_definition × Nat))
    (ev : List (List r_row8)) (pc : Nat) (F0 : r_facts)
    (rows : List r_row8) (t0 : r_ty) (G0 : r_facts)
    (h : r_validate10 g ifc own ph ev pc F0 rows t0 G0 = true) :
    r_validate11 g ifc own ph ev pc F0 rows t0 G0 = true := by
  let fs := match g with | .r_Program fs _ _ => fs
  let inst := r_inst g own ph
  let old := fun ((d, entry), rs) =>
    r_validate9_fn inst d entry rs ∧ᵇ r_rows_cb g ifc own ph (ifc entry) rs
  let new := fun ((d, entry), rs) =>
    r_validate11_fn inst d entry rs ∧ᵇ r_rows_cb g ifc own ph (ifc entry) rs
  change (r_eqb0 (r_length ev) (r_length fs) ∧ᵇ
    r_forallb old (r_combine fs ev) ∧ᵇ
    r_present8 rows pc F0 [] r_no_names ∧ᵇ
    r_forallb (r_node9_ok inst (r_main_d t0) rows (r_give3_main t0 G0)) rows ∧ᵇ
    r_rows_cb g ifc own ph none rows) = true at h
  change (r_eqb0 (r_length ev) (r_length fs) ∧ᵇ
    r_forallb new (r_combine fs ev) ∧ᵇ
    r_present8 rows pc F0 [] r_no_names ∧ᵇ
    r_forallb (r_node11_ok inst (r_main_d t0) rows (r_give3_main t0 G0)) rows ∧ᵇ
    r_rows_cb g ifc own ph none rows) = true
  simp only [both_true] at h ⊢
  rcases h with ⟨⟨⟨⟨len, fns⟩, entry⟩, nodes⟩, cb⟩
  refine ⟨⟨⟨⟨len, ?_⟩, entry⟩, ?_⟩, cb⟩
  · apply allMono (p := old) (q := new) _ _ fns
    intro x hx
    rcases x with ⟨⟨d, entry⟩, rs⟩
    change (r_validate9_fn inst d entry rs ∧ᵇ
      r_rows_cb g ifc own ph (ifc entry) rs) = true at hx
    change (r_validate11_fn inst d entry rs ∧ᵇ
      r_rows_cb g ifc own ph (ifc entry) rs) = true
    simp only [both_true] at hx ⊢
    exact ⟨validate11_fn_conservative inst d entry rs hx.1, hx.2⟩
  · exact allMono (node11_conservative inst (r_main_d t0) rows (r_give3_main t0 G0)) rows nodes

end Validator.Handoff
