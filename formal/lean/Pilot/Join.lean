import Pilot.Validator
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
end Validator.Join
