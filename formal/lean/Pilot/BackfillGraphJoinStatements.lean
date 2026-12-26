import Pilot.BackfillGraphJoin

set_option autoImplicit false
namespace Core0.GraphJoin.Contracts
open Pilot.Memory Pilot.Ownership GraphApply GraphCallback GraphIndex GraphNames CallGraph

theorem both_type : ∀ (a b : Nat) (i : Iface) (o : Nat → Option (Nat × Nat))
    (ph : List (Core2.Definition × Nat)) (es : List (List Row8)) (rs : List Row8),
    validate10 (graph a b) i o ph es 0 F rs intTy F = true →
    (((4,F),[(.lOpen .block,[.hook a])]),no_names) ∈ rs ∧
    (((4,F),[(.lOpen .block,[.hook b])]),no_names) ∈ rs := bothRequired

theorem distinct_type :
    check 1 2 [pending 1,pending 2] = true ∧ check 1 2 [pending 2,pending 1] = true ∧
    check 1 2 [pending 1] = false ∧ check 1 2 [pending 2] = false ∧
    check 1 2 [pending 1,pending 1] = false ∧ check 1 2 [inside 4 [.hook 1,.hook 2]] = false := distinctJobs

theorem identical_type : check 1 1 [inside 4 [.hook 1]] = true := identicalJobs

theorem branches_type :
    Effects.observe CallCases.never (decode (graph 1 2)) 80 (CallGraph.start 0) [.int (some 1)] [] =
      some (.done (.int 9) [.int (some 1)] [.user 1]) ∧
    Effects.observe CallCases.never (decode (graph 1 2)) 80 (CallGraph.start 0) [.int (some 0)] [] =
      some (.done (.int 9) [.int (some 0)] [.user 2]) := branchTraces

set_option maxRecDepth 8192 in
theorem traceRecovery :
    CallCases.run (graph 1 2) (· == 1) [.int (some 1)] =
      some (.aborted (.hookPanic 1) [.int (some 1)] [.user 1]) ∧
    CallCases.run (graph 1 2) (· == 2) [.int (some 0)] =
      some (.aborted (.hookPanic 2) [.int (some 0)] [.user 2]) ∧
    CallCases.run (graph 1 2) (· == 2) [.int (some 1)] =
      some (.done (.int 9) [.int (some 1)] [.user 1]) ∧
    CallCases.run (graph 1 2) (· == 1) [.int (some 0)] =
      some (.done (.int 9) [.int (some 0)] [.user 2]) := ⟨rfl,rfl,rfl,rfl⟩

end Core0.GraphJoin.Contracts
