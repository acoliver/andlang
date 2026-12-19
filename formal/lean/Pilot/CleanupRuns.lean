import Pilot.Equations

/- The executable part of CleanupRuns.v. Both the graph data and the
   parametric operands come from the upstream extraction. These claims
   concern the abstract graph machine, not source lowering or general
   CallGraph.certified. -/
namespace CleanupRuns
open Machine
set_option maxRecDepth 16000
set_option maxHeartbeats 10000000

theorem printed :
    (∃ entry : Nat, r_cleanup_entry = some entry ∧
        r_cleanup_code entry = some (r_cleanup_literal .r_Z0)) ∧
      r_run4 r_cleanup_printed_graph = some (.r_Done4 r_unit_val [] []) := by
  constructor
  · exact ⟨r_cleanup_entry.getD 0, rfl, rfl⟩
  · exact test_CleanupRuns_Loop_printed_0

theorem entered (z : r_z) (nonzero : z ≠ .r_Z0) :
    r_cleanup_entered z = some .r_Wrong4 := by
  cases z with
  | r_Z0 => exact False.elim (nonzero rfl)
  | r_Zpos p => rfl
  | r_Zneg p => rfl

theorem rejected (z : r_z) : r_cleanup_rejected z = false := by
  -- The extracted well-founded evaluator requires full definitional
  -- unfolding for a symbolic integer; no evaluation oracle is used.
  with_unfolding_all rfl

end CleanupRuns
