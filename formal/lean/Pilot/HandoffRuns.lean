import Pilot.Equations

namespace HandoffRuns
open Machine
set_option maxRecDepth 16000
set_option maxHeartbeats 10000000

-- Universal executions of the upstream graph-machine controls. The graph
-- data and the left/right operands are extracted, not solver outcomes.
theorem runs (a : r_z) : r_handoff_run_lhs a = r_handoff_run_rhs a := by
  with_unfolding_all rfl

theorem two_origins (a : r_z) : r_handoff_eval r_handoff_both_good a = r_handoff_two_rhs a := by
  with_unfolding_all rfl

theorem late (a : r_z) : r_handoff_eval r_handoff_late a = some .r_Wrong4 := by
  with_unfolding_all rfl

theorem leave (a : r_z) : r_handoff_eval r_handoff_leave a = some .r_Wrong4 := by
  with_unfolding_all rfl

theorem via (a : r_z) : r_handoff_eval r_handoff_via a = some .r_Wrong4 := by
  with_unfolding_all rfl

theorem esc (a : r_z) : r_handoff_eval r_handoff_esc a = some .r_Wrong4 := by
  with_unfolding_all rfl

theorem onto (a : r_z) : r_handoff_eval r_handoff_onto a = some .r_Wrong4 := by
  with_unfolding_all rfl

theorem lend_origin (a : r_z) : r_handoff_eval r_handoff_lend_origin a = some .r_Wrong4 := by
  with_unfolding_all rfl

theorem move_origin (a : r_z) : r_handoff_eval r_handoff_move_origin a = some .r_Wrong4 := by
  with_unfolding_all rfl

theorem write_bound (a : r_z) : r_handoff_eval r_handoff_write_bound a = some .r_Wrong4 := by
  with_unfolding_all rfl

theorem move_bound (a : r_z) : r_handoff_eval r_handoff_move_bound a = some .r_Wrong4 := by
  with_unfolding_all rfl

theorem both_bad (a : r_z) : r_handoff_eval r_handoff_both_bad a = some .r_Wrong4 := by
  with_unfolding_all rfl

theorem plain_give (a : r_z) : r_handoff_eval r_handoff_plain_give a = some .r_Wrong4 := by
  with_unfolding_all rfl

theorem frozen_hand (a : r_z) : r_handoff_eval r_handoff_frozen_hand a = some .r_Wrong4 := by
  with_unfolding_all rfl

theorem frozen_give (a : r_z) : r_handoff_eval r_handoff_frozen_give a = some .r_Wrong4 := by
  with_unfolding_all rfl

end HandoffRuns
