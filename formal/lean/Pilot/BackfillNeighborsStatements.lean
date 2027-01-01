import Pilot.BackfillNeighbors

set_option autoImplicit false

namespace Core0.Neighbors.Contracts
open Pilot.Memory Pilot.Ownership CallGraph CallCases LastCases

theorem pair_post_eq (v : Value) (F : Facts) : pair_post v F = (v = .int 7 ∧ F = pairFacts) := rfl

theorem pattern_end_type : certified (chain [.watch 0 x [.Fst], .touch 0, .last 0,
    replacePair]) pair_post 0 pairFacts := pattern_end

theorem index_end_type : certified (graph [.eval (.atom (.lit (.int 0))) (.indexInto 0 x 1),
    .perform (.touch 0) 2, .perform (.last 0) 3, .perform changeOther 4, ret])
    pair_post 0 pairFacts := index_end

theorem copied_eq : copied = graph [.openRegion .block 1, .defer [replacePair] 2,
    .eval (.atom (.copyInt (.Owner (fieldPlace .Fst)))) .give] := rfl

theorem copy_end_type : certified copied (fun _ F => F = pairFacts) 0 pairFacts := copy_end

theorem copy_preserved_type : run copied never [occupied (.record (.int 17) (.int 4))] =
    some (.done (.int 17) pairStore []) := copy_preserved

theorem owned_break_eq : owned_break = (⟨[], ([.openRegion (.iter 0 3) 1,
    .perform watch 2, .defer [.last 0, clear] 3, .readNamed 0 .leave,
    .eval (.atom (.copyInt (.Owner x))) .give] : List Node).get?,
    fun _ => some (.Owner x, 4)⟩ : Program) := rfl

theorem break_end_type : certified owned_break (fun _ F => F = full) 0 full := break_end

theorem break_preserved_type : run owned_break never initial =
    some (.done (.int 4) initial []) := break_preserved

theorem stored_end_type : certified (chain [watch, .alias 7 0, .last 0, .touch 7, .last 7, clear])
    restored 0 full := stored_end

theorem killed_join_eq : killed_join = graph
    [.perform watch 1, .eval (.atom (.copyInt (.Owner x))) (.test 2 3),
     .perform (.alias 1 0) 4, .perform (.last 0) 4, .perform (.last 0) 5,
     .perform (.last 1) 6, .perform clear 7, ret] := rfl

theorem join_end_type : certified killed_join restored 0 full := join_end

theorem saved_copy_eq : saved_copy = graph [.openRegion .block 1, .perform watch 2,
    .defer [.last 0, clear] 3, .readNamed 0 (.store (.Owner (1, [])) 4),
    .fallTo 5, .eval (.atom (.copyInt (.Owner (1, [])))) .give] := rfl

theorem two_full_eq : two_full = [.int true, .int true] := rfl

theorem saved_end_type : certified saved_copy (fun _ F => F = two_full) 0 two_full := saved_end

theorem fall_preserved_type : run saved_copy never (initial ++ initial) =
    some (.done (.int 4) ([occupied (.int 0)] ++ initial) []) := fall_preserved

theorem legal_neighbors_eq : legal_neighbors =
    PProd.mk (PProd.mk (PProd.mk (PProd.mk (PProd.mk (PProd.mk (PProd.mk (PProd.mk
      ClosureCases.through_closure LastCases.overwrittenSlot) join_end) stored_end)
      saved_end) break_end) pattern_end) copy_end) index_end := rfl

theorem audited_eq : NeighborsAssumptions.audited =
    PProd.mk (PProd.mk (PProd.mk (PProd.mk ClosureCases.gap_obligations legal_neighbors)
      copy_preserved) break_preserved) fall_preserved := rfl

end Core0.Neighbors.Contracts
