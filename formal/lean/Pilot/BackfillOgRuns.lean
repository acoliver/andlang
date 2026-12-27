import Pilot.BackfillOgSample1
import Pilot.BackfillCallCases
import Pilot.BackfillCore0

set_option autoImplicit false
set_option maxHeartbeats 12000000
set_option maxRecDepth 8192

namespace Core0.OgRuns

theorem sample1_runs :
    Effects.observe CallCases.never (CallGraph.decode OgSample1.g) 400 (CallGraph.start 0) [] [] =
    some (.done unitVal [] []) := by rfl

end Core0.OgRuns
