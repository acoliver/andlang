import Pilot.BackfillLastCasesGraphs

set_option autoImplicit false
namespace Core0.ReviewCalls
open Pilot.Memory Pilot.Ownership CallGraph CallCases LastCases

def lit (z : Int) : Core2.Expression := .atom (.lit (.int z))
def only (c : Nat → Option Node) : Program := ⟨[], c, fun _ => none⟩

theorem borrow_then_read : run (only (fun
    | 0 => some (.borrow .Shared (.Owner x) 1)
    | 1 => some (.eval (.atom (.copyInt via)) .give)
    | _ => none)) never initial = some (.done (.int 4) initial []) := rfl

theorem borrow_blocks_owner_write : run (only (fun
    | 0 => some (.borrow .Shared (.Owner x) 1)
    | 1 => some (.eval (lit 9) (.store (.Owner x) 2))
    | 2 => some (.eval (lit 1) .give)
    | _ => none)) never initial = some .wrong := rfl

theorem borrow_of_an_empty_place : run (only (fun
    | 0 => some (.borrow .Shared (.Owner x) 1)
    | 1 => some (.eval (lit 7) .give)
    | _ => none)) never [emptyCells intTy] = some .wrong := rfl

theorem later_defers_run_first : run (only (fun
    | 0 => some (.openRegion .block 1)
    | 1 => some (.defer [.hook 1] 2)
    | 2 => some (.defer [.hook 2] 3)
    | 3 => some (.eval (lit 7) .give)
    | _ => none)) never initial = some (.done (.int 7) initial ([2, 1].map Destruction.Event.user)) := rfl

theorem raise_aborts : run (only (fun
    | 0 => some (.perform .raise 1)
    | 1 => some (.eval (lit 7) .give)
    | _ => none)) never initial = some (.aborted .explicit initial []) := rfl

theorem failed_assertion_aborts : run (only (fun
    | 0 => some (.perform (.assert false) 1)
    | 1 => some (.eval (lit 7) .give)
    | _ => none)) never initial = some (.aborted .assertion initial []) := rfl

theorem wrong_result_shape : run ⟨[(plain, 2)], (fun
    | 0 => some (.eval (.call 0 []) .give)
    | 2 => some (.eval (.atom unit) .give)
    | _ => none), fun _ => none⟩ never initial = some .wrong := rfl

theorem argument_sink_in_a_node : run ⟨[(plain, 2)], (fun
    | 0 => some (.eval (lit 7) (.argument plain 2 [] [] [] [] Core2.emptyScope .give))
    | 2 => some (.eval (lit 7) .give)
    | _ => none), fun _ => none⟩ never initial = some .wrong := rfl

theorem defer_outside_any_region : run (only (fun
    | 0 => some (.defer [.hook 1] 1)
    | 1 => some (.eval (lit 7) .give)
    | _ => none)) never initial = some .wrong := rfl

theorem no_code_at_entry : run (only (fun
    | 1 => some (.eval (lit 7) .give)
    | _ => none)) never initial = some .wrong := rfl

-- Stop before activation can hide a missing reservation check.
theorem reserve_checks_live : Effects.observe never (decode (returning [])) 3
    (CallGraph.start 0) [.int none] [] = some .wrong := rfl

theorem reserve_live_neighbor : Effects.observe never (decode (returning [])) 3
    (CallGraph.start 0) initial [] = none := rfl

def projection (fs : path) : Program := ⟨[(view, 2)],
  ([.eval (.call 0 [lend]) (.bindView 1), ret, .returnView 0 fs] : List Node).get?, fun _ => none⟩

theorem project_checks_live : run (projection [.Fst]) never initial = some .wrong := rfl

theorem project_live_neighbor : run (projection []) never initial =
    some (.done (.int 7) initial []) := rfl

theorem scope_alone_accepts_path : ∃ c, Core2.returnScope Core2.emptyScope gs view.parameters
    .Shared (.named [0]) 0 [.Fst] = some c := by
  exact ⟨_, rfl⟩

end Core0.ReviewCalls
