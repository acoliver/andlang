import Pilot.BackfillGraphCapture
import Pilot.BackfillLastCasesGraphs

set_option autoImplicit false
namespace Core0.GraphCapture.Controls
open Pilot.Memory Pilot.Ownership CallGraph GraphCheck GraphNames GraphIndex
open CallCases (run never)

def x : place := (0,[])
def y : place := (1,[])
def F0 : Facts := [.int true,.int true]
def store0 : Store := [occupied (.int 4),occupied (.int 6)]
def graph (nodes : List Node) : Program := LastCases.graph nodes
def rows : List Row8 := [(((0,F0),[]),no_names),(((1,F0),[]),no_names)]

def closure (m : mode) (z : place) := graph [
  .withClosure [(m,x)] (some (.changeTo 0 [] 5)) [.call,.readOwner z] 1,
  .eval (.atom (.copyInt (.Owner x))) .give]

theorem closure_accepted : validate9 (closure .Exclusive y) [] 0 F0 rows intTy F0 = true := rfl

theorem closure_certified : certified (closure .Exclusive y) (specOf intTy F0) 0 F0 :=
  validated9_certified _ _ _ _ _ _ _ closure_accepted

theorem closure_runs : run (closure .Exclusive y) never store0 =
    some (.done (.int 5) [occupied (.int 5),occupied (.int 6)] []) := rfl

theorem closure_boundaries :
    validate9 (closure .Exclusive x) [] 0 F0 rows intTy F0 = false ∧
    run (closure .Exclusive x) never store0 = some .wrong ∧
    validate9 (closure .Shared y) [] 0 F0 rows intTy F0 = false ∧
    run (closure .Shared y) never store0 = some .wrong := ⟨rfl,rfl,rfl,rfl⟩

def pair_closure (n : Nat) := graph [
  .withClosure [(.Exclusive,x),(.Shared,y)] (some (.changeTo n [] 5)) [.call] 1,
  .eval (.atom (.copyInt (.Owner x))) .give]

theorem capture_order :
    validate9 (pair_closure 0) [] 0 F0 rows intTy F0 = true ∧
    run (pair_closure 0) never store0 = some (.done (.int 5) [occupied (.int 5),occupied (.int 6)] []) ∧
    validate9 (pair_closure 1) [] 0 F0 rows intTy F0 = false ∧
    run (pair_closure 1) never store0 = some .wrong := ⟨rfl,rfl,rfl,rfl⟩

theorem closure_needs_slice4b :
    GraphSelect.validate8 (closure .Exclusive y) [] 0 F0 rows intTy F0 = false := rfl

end Core0.GraphCapture.Controls
