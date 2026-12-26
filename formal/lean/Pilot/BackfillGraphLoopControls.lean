import Pilot.BackfillGraphJobs
import Pilot.BackfillCallCases

set_option autoImplicit false

namespace Core0.GraphLoop
open Pilot.Memory Pilot.Ownership CallGraph GraphCheck GraphForward GraphScope GraphRegion GraphView GraphJobs
open Core2 (Definition)

/-- The function and whole-program checks are the executable GraphJobs validator. -/
def validate7Fn (g : Program) (d : Definition) (entry : Nat) (rows : List Row7) : Bool :=
  present7 rows entry (Core2.entryFacts d) [] &&
    rows.all (node7Ok g d rows (fun t G => GraphForward.give3Fn d t G))

def validate7 (g : Program) (evidence : List (List Row7)) (pc : Nat) (F0 : Facts)
    (mainRows : List Row7) (t0 : Ty) (G0 : Facts) : Bool :=
  evidence.length == g.functions.length &&
    (List.zip g.functions evidence).all (fun (entry, rows) =>
      validate7Fn g entry.1 entry.2 rows) &&
    present7 mainRows pc F0 [] &&
    mainRows.all (node7Ok g (GraphCheck.mainD t0) mainRows (GraphForward.give3Main t0 G0))

end Core0.GraphLoop

namespace Core0.GraphLoop.Controls
open Pilot.Memory Pilot.Ownership CallGraph Core0.GraphJobs Core0.GraphLoop
open Core0.CallCases (never run)
open Core0.GraphCheck (mainD)
open Core0.GraphForward (give3Main)

def x : place := (0, [])
def y : place := (1, [])
def intVal (n : Int) : Value := .int n

def loopBody : List CallGraph.Node := [
  .eval (.atom (.lit (intVal 1))) (.store (.Owner x) 1),
  .openRegion (.iter 1 8) 2,
  .defer [.hook 42] 3,
  .eval (.atom (.copyInt (.Owner x))) (.test 4 6),
  .eval (.atom (.lit (intVal 0))) (.store (.Owner x) 5),
  .continueLoop,
  .eval (.atom (.lit (intVal 9))) .leave,
  .eval (.atom (.copyInt (.Owner y))) .give]

def loop : Program := ⟨[], fun n => loopBody[n]?, fun n => if n == 8 then some (.Owner y, 7) else none⟩
def it : GraphScope.Level := .lOpen (.iter 1 8)
def F0 : Facts := [.int false, .int false]
def A : Facts := [.int true, .int false]
def B : Facts := [.int true, .int true]
def loopRows (js : List Job) : List Row7 :=
  [((0, F0), []), ((1, A), []), ((2, A), [(it, [])]), ((3, A), [(it, js)]),
   ((4, A), [(it, js)]), ((5, A), [(it, js)]), ((6, A), [(it, js)]), ((7, B), [])]

theorem loop_accepted : validate7 loop [] 0 F0 (loopRows [.hook 42]) intTy B = true := by rfl

-- Two iterations; the deferred hook runs on continue and break.
theorem loop_runs : run loop never [.int none, .int none] =
  some (.done (intVal 9) [.int (some 0), .int (some 9)] [.user 42, .user 42]) := by rfl

theorem loop_needs_jobs :
    validate7 loop [] 0 F0 (loopRows []) intTy B = false /\
    GraphView.validate6 loop [] 0 F0
      ((loopRows [.hook 42]).map (fun r => (r.1, r.2.map Prod.fst))) intTy B = false := by
  exact ⟨by rfl, by rfl⟩

def declBody (rd : access) : List CallGraph.Node := [
  .eval (.atom (.lit (intVal 2))) (.store (.Owner y) 1),
  .openRegion .block 2,
  .declare 0 3,
  .eval (.atom (.lit (intVal 4))) (.store (.Owner x) 4),
  .fallTo 5,
  .eval (.atom (.copyInt rd)) .give]

def decl (rd : access) : Program := ⟨[], fun n => (declBody rd)[n]?, fun _ => none⟩
def C0 : Facts := [.int false, .int true]
def blk : GraphScope.Level := .lOpen .block
def declRows : List Row7 :=
  [((0, F0), []), ((1, C0), []), ((2, C0), [(blk, [])]),
   ((3, C0), [(blk, [.retireLocal 0])]), ((4, B), [(blk, [.retireLocal 0])]), ((5, C0), [])]

theorem retire_boundary :
    validate7 (decl (.Owner y)) [] 0 F0 declRows intTy C0 = true /\
    validate7 (decl (.Owner x)) [] 0 F0 declRows intTy C0 = false := by
  exact ⟨by rfl, by rfl⟩

theorem retire_runs : run (decl (.Owner y)) never [.int none, .int none] =
  some (.done (intVal 2) [.int none, .int (some 2)] []) := by rfl

def kid : GraphScope.Level := .lChild .Exclusive (.loc x) ⟨[], .loc x⟩ [(.Exclusive, .loc x)]
def performBody (dst : access) : List CallGraph.Node := [
  .eval (.atom (.lit (intVal 1))) (.store (.Owner x) 1),
  .borrow .Exclusive (.Owner x) 2,
  .perform (.assign dst (.lit (intVal 5))) 3,
  .fallTo 4,
  .eval (.atom (.copyInt (.Owner x))) .give]
def perform (dst : access) : Program := ⟨[], fun n => (performBody dst)[n]?, fun _ => none⟩
def performRows : List Row7 :=
  [((0, F0), []), ((1, A), []), ((2, A), [(kid, [])]),
   ((3, A), [(kid, [])]), ((4, A), [])]

theorem job_boundary :
    validate7 (perform (.Via 0 [])) [] 0 F0 performRows intTy A = true /\
    validate7 (perform (.Owner x)) [] 0 F0 performRows intTy A = false := by
  exact ⟨by rfl, by rfl⟩

theorem perform_runs : run (perform (.Via 0 [])) never [.int none, .int none] =
  some (.done (intVal 5) [.int (some 5), .int none] []) := by rfl

end Core0.GraphLoop.Controls
