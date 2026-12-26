import Pilot.BackfillLastCasesGraphs

set_option autoImplicit false
namespace Core0.ReviewClosures
open Pilot.Memory Pilot.Ownership CallGraph CallCases LastCases

def look : Option Captures.Body := some (.inspect 0 [])
def two_captures : List (mode × place) := [(.Exclusive, fieldPlace .Fst), (.Shared, fieldPlace .Snd)]

theorem captures_are_numbered_in_order : run (graph
    [.withClosure two_captures (some (.changeTo 0 [] 9)) [.call] 1, ret]) never pairStore =
    some (.done (.int 7) [occupied (.record (.int 9) (.int 4))] []) := rfl

theorem a_shared_capture_cannot_be_written : run (graph
    [.withClosure two_captures (some (.changeTo 1 [] 9)) [.call] 1, ret]) never pairStore = some .wrong := rfl

theorem no_exclusive_capture_under_a_live_view : run (graph [.perform watch 1,
    .withClosure [(.Exclusive, x)] none [] 2, .perform (.touch 0) 3, ret]) never initial = some .wrong := rfl

theorem an_exclusive_capture_after_the_view_has_ended : run (graph [.perform watch 1,
    .perform (.touch 0) 2, .perform (.last 0) 3, .withClosure [(.Exclusive, x)] none [] 4, ret])
    never initial = some (.done (.int 7) initial []) := rfl

theorem capture_bad : run (graph [.withClosure [(.Shared, x)] look [.writeOwner x 5, .call] 1, ret])
    never initial = some .wrong := rfl

theorem capture_good : run (graph [.withClosure [(.Shared, x)] look [.call] 1, .perform clear 2, ret])
    never initial = some (.done (.int 7) [occupied (.int 0)] []) := rfl

theorem an_owner_read_beside_a_shared_capture : run (graph
    [.withClosure [(.Shared, x)] look [.readOwner x, .call] 1, ret]) never initial =
    some (.done (.int 7) initial []) := rfl

end Core0.ReviewClosures
