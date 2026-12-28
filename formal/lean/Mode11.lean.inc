
-- The exported rejections alone cannot distinguish the two modes. Add a Hand
-- row that passes only in mode 11, then leave one or two PCs without code.
namespace ModeWitness
private def intTy : r_ty := .r_Int ()
private def copyArg : r_expression := .r_Atom (.r_CopyInt (.r_Via 0 []))
private def callee : r_definition :=
  .r_Def [(.r_ByBorrow, intTy)] (.r_Scoped intTy (.r_Default false)) [] .r_Skip1 (.r_ReturnOwned copyArg)
private def graph : r_program := .r_Program [(callee, 0)]
  (fun pc => if pc == 0 then some (.r_Eval copyArg .r_Hand) else none) (fun _ => none)
private def own : Nat → Option (Nat × Nat) := fun _ => none
private def row (pc : Nat) : r_row8 := (((pc, r_entry_facts callee), []), r_no_names)
private def one := [row 0, row 1]
private def two := one ++ [row 2]

example : r_node9_ok (r_inst graph own []) callee one (r_give3_fn callee) (row 0) = false := rfl
example : r_node11_ok (r_inst graph own []) callee one (r_give3_fn callee) (row 0) = true := rfl
example : Legacy.onlyAt graph own [] [one] 0 1 = false := rfl
example : onlyAt graph own [] [one] 0 1 = true := rfl
example : Legacy.onlyAt2 graph own [] [two] 0 1 2 = false := rfl
example : onlyAt2 graph own [] [two] 0 1 2 = true := rfl
example : onlyAt graph own [] [one] 0 0 = false := rfl
example : onlyAt2 graph own [] [two] 0 1 3 = false := rfl
example : onlyAt graph own [] [two] 0 1 = false := rfl
example : onlyAt2 graph own [] [one] 0 1 2 = false := rfl
end ModeWitness

-- Keep the generated predicate, frame and PCs. Change just one operand.
example : onlyAt Good.r_g0 r_own r_ph r_evidence 2 19 = false := by rfl
example : onlyAt r_g r_own r_ph Good.r_evidence0 2 19 = false := by rfl
example : onlyAt r_g r_own r_ph r_evidence 2 20 = false := wrongPC
example : onlyAt r_g r_own r_ph r_evidence 2 19 = true := location

open Pair in
example : Pair.onlyAt2 r_g1 r_own1 r_ph1 Good.r_evidence0 3 24 37 = false := by rfl
open Pair in
example : Pair.onlyAt2 r_g1 r_own1 r_ph1 r_evidence1 3 24 38 = false := Pair.wrongPC2
open Pair in
example : Pair.onlyAt2 r_g1 r_own1 r_ph1 r_evidence1 3 24 37 = true := Pair.location
