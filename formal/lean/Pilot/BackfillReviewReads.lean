import Pilot.BackfillLastCasesGraphs

set_option autoImplicit false
namespace Core0.ReviewReads
open Pilot.Memory Pilot.Ownership CallGraph CallCases LastCases

theorem a_named_read_keeps_the_view : run (graph [.perform watch 1, .readNamed 0 (.ignore 2),
    .perform (.touch 0) 3, ret]) never initial = some (.done (.int 7) initial []) := rfl

theorem and_keeps_its_protection : run (graph [.perform watch 1, .readNamed 0 (.ignore 2),
    .perform clear 3, ret]) never initial = some .wrong := rfl

end Core0.ReviewReads
