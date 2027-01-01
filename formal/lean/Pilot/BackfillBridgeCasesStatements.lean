import Pilot.BackfillBridgeCases

set_option autoImplicit false
namespace Core0.BridgeCases.Contracts
open Pilot.Memory CallGraph LowerCore CoreBridge
open CallCases (x via full)
open LastCases (graph)

theorem test_eq : test = .atom (.copyInt (.Owner x)) := rfl
theorem set_eq (a z) : set a z = .assign a (.atom (.lit (.int z))) := rfl
theorem loop_eq : loop = .loop test (.borrow .Exclusive (.Owner x) (set via 0)) := rfl
theorem good_eq : good = .seq loop (.branch test .skip (set (.Owner x) 7)) := rfl
theorem bad_eq : bad = .loop test (.borrow .Shared (.Owner x) (set (.Owner x) 0)) := rfl
theorem final_store_eq : final_store = [occupied (.int 7)] := rfl
theorem unsupported_call_type : lower (.branch (.atom (.lit (.int 1))) .skip (.eval (.call 0 []))) = none := unsupported_call
theorem unsupported_view_type : lower (.refCall 0 [] .skip) = none := unsupported_view
theorem empty_loop_back_edge_type : lower (.loop test .skip) =
    some (graph [halt,.eval test (.test 1 0)],1) := empty_loop_back_edge
theorem target_eq : target = graph [halt,.eval test (.test 0 2),
    .eval (.atom (.lit (.int 7))) (.store (.Owner x) 0),.eval test (.test 6 1),.fallTo 3,
    .eval (.atom (.lit (.int 0))) (.store via 4),.borrow .Exclusive (.Owner x) 5] := rfl
theorem emitted_type : lower good = some (target,3) := emitted
theorem positive_run_type : ∃ cfg, Core2.Reaches (initial good CallCases.initial) cfg ∧
    Core2.advance cfg = .done final_store := positive_run
theorem negative_run_type : ∃ cfg, Core2.Reaches (initial bad CallCases.initial) cfg ∧
    Core2.advance cfg = .wrong := negative_run
theorem graph_result_type : eventually target (.done (.unit ()) final_store [])
    (CallGraph.start 3) CallCases.initial := graph_result
theorem no_bad_certificate_type : ∀ g pc Q, lower bad = some (g,pc) →
    ¬ certified g Q pc full := no_bad_certificate
theorem bad_is_translated_type : ∃ g pc, lower bad = some (g,pc) := bad_is_translated
theorem post_eq (v F) : post v F = (v = .unit () ∧ F = full) := rfl
theorem segment_eq (n k F) : segment n k F = match n with
    | 0 => False
    | m+1 => (k = CallGraph.start 3 ∧ F = full) ∨ Effects.checks post (segment m) (decode target k) F := by
  cases n <;> rfl
theorem header_type : Effects.checks post (segment 26) (decode target (CallGraph.start 3)) full := header
theorem certified_target_type : certified target post 3 full := certified_target
theorem safe_original_type : ∀ M cfg, Matches full M → Core2.Reaches (initial good M) cfg →
    Core2.advance cfg ≠ .wrong := safe_original

end Core0.BridgeCases.Contracts
