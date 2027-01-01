import Pilot.BackfillGraphApply
import Pilot.BackfillLastCasesGraphs

set_option autoImplicit false
set_option maxRecDepth 8192
set_option maxHeartbeats 3000000
namespace Core0.GraphJoin
open Pilot.Memory Pilot.Ownership CallGraph GraphApply GraphCallback GraphIndex GraphNames GraphClosure GraphCheck GraphForward GraphJobs
open CallCases (run never)

def graph (a b : Nat) : Program :=
  LastCases.graph [.openRegion .block 1,
    .eval (.atom (.copyInt (.Owner (0,[])))) (.test 2 3),
    .defer [.hook a] 4, .defer [.hook b] 4, .fallTo 5,
    .eval (.atom (.lit (.int 9))) .give]
def F : Facts := [.int true]
def outside (pc : Nat) : Row8 := (((pc,F),[]),no_names)
def inside (pc : Nat) (js : List Job) : Row8 := (((pc,F),[(.lOpen .block,js)]),no_names)
def pending (n : Nat) := inside 4 [.hook n]

theorem bothRequired (a b : Nat) (ifc : Iface) (own : Nat → Option (Nat × Nat))
    (ph : List (Core2.Definition × Nat)) (evidence : List (List Row8)) (rows : List Row8) :
    validate10 (graph a b) ifc own ph evidence 0 F rows intTy F = true →
    pending a ∈ rows ∧ pending b ∈ rows := by
  simp only [validate10,Bool.and_eq_true]
  rintro ⟨⟨⟨_,first⟩,nodes⟩,_⟩
  have atRow := List.all_eq_true.mp nodes
  have start := atRow (outside 0) (present8In _ _ _ _ _ first)
  change (present8 rows 1 F [(.lOpen .block,[])] no_names || false) = true at start
  rw [Bool.or_false] at start
  have test := atRow (inside 1 []) (present8In _ _ _ _ _ start)
  change (present8 rows 2 F [(.lOpen .block,[])] no_names &&
    present8 rows 3 F [(.lOpen .block,[])] no_names || false) = true at test
  rw [Bool.or_false,Bool.and_eq_true] at test
  have left := atRow (inside 2 []) (present8In _ _ _ _ _ test.1)
  have right := atRow (inside 3 []) (present8In _ _ _ _ _ test.2)
  change (present8 rows 4 F [(.lOpen .block,[.hook a])] no_names || false) = true at left
  change (present8 rows 4 F [(.lOpen .block,[.hook b])] no_names || false) = true at right
  rw [Bool.or_false] at left right
  exact ⟨present8In _ _ _ _ _ left,present8In _ _ _ _ _ right⟩

def table (joins : List Row8) :=
  [outside 0,inside 1 [],inside 2 [],inside 3 []] ++ joins ++ [outside 5]
def check (a b : Nat) (joins : List Row8) := validate10 (graph a b) (fun _ => none) (fun _ => none)
  [] [] 0 F (table joins) intTy F

theorem distinctJobs :
    check 1 2 [pending 1,pending 2] = true ∧ check 1 2 [pending 2,pending 1] = true ∧
    check 1 2 [pending 1] = false ∧ check 1 2 [pending 2] = false ∧
    check 1 2 [pending 1,pending 1] = false ∧ check 1 2 [inside 4 [.hook 1,.hook 2]] = false :=
  by refine ⟨?_,?_,?_,?_,?_,?_⟩ <;> rfl

theorem identicalJobs : check 1 1 [pending 1] = true := by rfl

theorem branchTraces :
    run (graph 1 2) never [.int (some 1)] = some (.done (.int 9) [.int (some 1)] [.user 1]) ∧
    run (graph 1 2) never [.int (some 0)] = some (.done (.int 9) [.int (some 0)] [.user 2]) := ⟨rfl,rfl⟩

theorem jobsRecovery :
    check 1 2 [inside 4 [],pending 2] = false ∧
    check 1 2 [inside 4 [.hook 2,.hook 1]] = false ∧
    check 1 2 [pending 2,pending 2] = false ∧
    check 1 2 [pending 2,pending 2,pending 1] = true := by refine ⟨?_,?_,?_,?_⟩ <;> rfl

end Core0.GraphJoin
