import Pilot.BackfillLastCasesGraphs

set_option autoImplicit false
namespace Core0.ReviewIndex
open Pilot.Memory Pilot.Ownership CallGraph CallCases LastCases

def zero : Core2.Expression := .atom (.lit (.int 0))

theorem an_index_beside_a_shared_view : run (graph [.perform (.watch 1 x [.Snd]) 1,
    .eval zero (.indexInto 0 x 2), .perform (.touch 0) 3, .perform (.touch 1) 4, ret])
    never pairStore = some (.done (.int 7) pairStore []) := rfl

theorem the_indexed_element_is_protected : run (graph [.eval zero (.indexInto 0 x 1),
    .perform (.assign (.Owner (fieldPlace .Fst)) (.lit (.int 9))) 2, .perform (.touch 0) 3, ret])
    never pairStore = some .wrong := rfl

theorem the_collection_is_free_after_the_last_use : run (graph [.eval zero (.indexInto 0 x 1),
    .perform (.touch 0) 2, .perform (.last 0) 3, .perform changeOther 4, ret]) never pairStore =
    some (.done (.int 7) [occupied (.record (.int 3) (.int 9))] []) := rfl

theorem an_index_must_be_an_integer : run (graph
    [.eval (.atom (.lit (.unit ()))) (.indexInto 0 x 1), ret]) never pairStore = some .wrong := rfl

def index_at (z : Int) (q : Nat) : Node := .eval (.atom (.lit (.int z))) (.indexInto 0 x q)
def borrowed (z : Int) := graph [.borrow .Exclusive (.Owner x) 1, index_at z 2, ret]
def direct (z : Int) := graph [index_at z 1, ret]

theorem exclusive_in_range : run (borrowed 0) never pairStore = some .wrong := rfl
theorem exclusive_before_bounds : run (borrowed 2) never pairStore = some .wrong := rfl
theorem authorized_pair_bounds : run (direct 2) never pairStore =
    some (.aborted (.badIndex 2 2) pairStore []) := rfl

theorem missing_in_range : run (direct 0) never [] = some .wrong := rfl
theorem missing_before_bounds : run (direct 1) never [] = some .wrong := rfl
theorem present_integer_bounds : run (direct 1) never [occupied (.int 7)] =
    some (.aborted (.badIndex 1 1) [occupied (.int 7)] []) := rfl

end Core0.ReviewIndex
