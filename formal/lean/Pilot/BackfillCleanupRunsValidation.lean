import Pilot.BackfillCleanupRunsEncode

set_option autoImplicit false
set_option maxRecDepth 16000
set_option maxHeartbeats 10000000

namespace Core0
open Machine

namespace CleanupRuns.Encode

-- Compare entire programs, including every PC beyond the printed vectors.
private theorem same {fs gs : List (r_definition0 × Nat)} {c d : Nat → Option r_node0}
    {r s : Nat → Option (r_access × Nat)} (h : fs = gs)
    (code : ∀ pc, c pc = d pc) (receive : ∀ pc, r pc = s pc) :
    r_program2.r_Program2 fs c r = .r_Program2 gs d s := by
  rw [h, funext code, funext receive]

theorem readGraph : program OgPairDeferOrder.g = r_g2 := by
  refine same ?_ ?_ ?_
  · rfl
  all_goals
    intro pc
    match pc with
    | 0 | 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 | 9 | 10 | 11 | _+12 => rfl

theorem writeGraph : program OgPairDeferOrderBad.g = r_g3 := by
  refine same ?_ ?_ ?_
  · rfl
  all_goals
    intro pc
    match pc with
    | 0 | 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 | 9 | 10 | 11 | _+12 => rfl

theorem printedGraph : program OgClosureLoopBad.g = r_g5 := by
  refine same ?_ ?_ ?_
  · rfl
  all_goals
    intro pc
    match pc with
    | 0 | 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 | 9 | 10 | 11 | 12 | 13 | 14 | 15 | 16 | 17
    | 18 | 19 | 20 | 21 | 22 | _+23 => rfl

theorem patchedGraph (z : Int) : program (Loop.withResult z) = r_with_result (integer z) := by
  refine same ?_ ?_ ?_
  · with_unfolding_all rfl
  all_goals
    intro pc
    match pc with
    | 0 | 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 | 9 | 10 | 11 | 12 | 13 | 14 | 15 | 16 | 17
    | 18 | 19 | 20 | 21 | 22 | _+23 => with_unfolding_all rfl

end CleanupRuns.Encode

namespace OgClosureLoopBad

-- GraphIndex rows in printed order, with left-associated products as in Rocq.
def ifc : r_iface := fun _ => none
def own : Nat → Option (Nat × Nat) := fun _ => none
def ph : List (r_definition0 × Nat) := []
def start : r_facts := []
def result : r_ty := .r_Unit ()
def after : r_facts := []

private def row (pc : Nat) (facts : r_facts) (jobs : List r_lj := [])
    (names : r_snm := (([], []), [])) : r_row8 := (((pc, facts), jobs), names)

def evidence : List (List r_row8) :=
  let empty : r_facts := [.r_Int false, .r_Unit false]
  let full : r_facts := [.r_Int true, .r_Unit false]
  let block : r_lj := (.r_LOpen .r_Block, [])
  let outer : List r_lj := [(.r_LOpen .r_Block, [.r_RetireLocal 0])]
  let iter : List r_lj := (.r_LOpen (.r_Iter 5 5), []) :: outer
  let named : r_snm := (([(2, .r_SLoan (.r_Loc (0, [])))], [(2, [])]), [])
  [[row 1 empty, row 2 empty [block], row 3 empty outer, row 4 full outer,
    row 5 full outer named, row 6 full iter named, row 7 full iter named,
    row 14 full iter named, row 8 full (block :: iter) named, row 15 full outer named,
    row 9 full (block :: block :: iter) named, row 16 full outer,
    row 10 full (block :: block :: iter) named, row 17 full outer,
    row 11 full (block :: iter) named],
   [row 18 []], [row 19 [.r_Int false]], [row 20 [.r_Int true, .r_Int true]],
   [row 21 [.r_Int false]]]

def mainRows : List r_row8 := [row 0 []]

theorem validatorInputs : ifc = r_ifc0 ∧ own = r_own0 ∧ ph = r_ph ∧ evidence = r_evidence7 ∧
    start = r_start5 ∧ mainRows = r_main_rows8 ∧ result = r_result1 ∧ after = r_after0 :=
  ⟨rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl⟩

end OgClosureLoopBad

namespace CleanupRuns.Loop
open OgClosureLoopBad

-- Reduce validate10 itself, without importing the earlier rejection theorem.
theorem rejected (z : Int) : r_validate10 (Encode.program (withResult z))
    ifc own ph evidence 0 OgClosureLoopBad.start mainRows result after = false := by
  with_unfolding_all rfl

end CleanupRuns.Loop
end Core0
