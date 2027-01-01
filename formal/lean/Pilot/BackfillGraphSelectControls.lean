import Pilot.BackfillGraphSelect
import Pilot.BackfillCallGraphProofs
import Pilot.BackfillLastCasesGraphs

set_option autoImplicit false
namespace Core0.GraphSelect.Controls
open Pilot.Memory Pilot.Ownership CallGraph GraphCheck GraphNames GraphIndex
open CallCases (run never)
open GraphLoop (validate7)

def x : place := (0,[])
def fld (f : field) : place := (0,[f])
def pair : Ty := .record intTy intTy
def F0 : Facts := [mark true pair]
def store0 : Store := [occupied (.record (.int 3) (.int 4))]
def lit (z : Int) : Core2.Expression := .atom (.lit (.int z))
def graph (nodes : List Node) : Program := LastCases.graph nodes
def named0 : snm := sbind no_names 0 (.loc x) [.Snd]

def shared (late : Bool) := graph [
  .eval (lit 1) (.indexInto 0 x 1),
  .perform (.touch 0) 2,
  if late then .perform (.assign (.Owner (fld .Fst)) (.lit (.int 9))) 3 else .perform (.last 0) 3,
  if late then .perform (.last 0) 4 else .perform (.assign (.Owner (fld .Fst)) (.lit (.int 9))) 4,
  .eval (.atom (.copyInt (.Owner (fld .Snd)))) .give]
def shared_rows : List Row8 := [(((0,F0),[]),no_names),(((1,F0),[]),named0),(((2,F0),[]),named0),
  (((3,F0),[]),no_names),(((4,F0),[]),no_names)]

theorem shared_accepted : validate8 (shared false) [] 0 F0 shared_rows intTy F0 = true := by rfl
theorem shared_certified : certified (shared false) (specOf intTy F0) 0 F0 :=
  validated8_certified _ _ _ _ _ _ _ shared_accepted
theorem shared_runs : run (shared false) never store0 =
    some (.done (.int 4) [occupied (.record (.int 9) (.int 4))] []) := by rfl

theorem shared_late_rejected : validate8 (shared true) [] 0 F0 shared_rows intTy F0 = false := by rfl
theorem shared_late_runs : run (shared true) never store0 = some .wrong := by rfl
theorem shared_late_uncertified (post : Value → Facts → Prop) : ¬ certified (shared true) post 0 F0 := by
  intro cert
  have matched : Matches F0 store0 :=
    All₂.cons (.record (.int (fun _ => ⟨3,rfl⟩)) (.int (fun _ => ⟨4,rfl⟩))) .nil
  exact graphSafety _ post 0 F0 cert never 80 store0 .wrong matched shared_late_runs

theorem shared_needs_names :
    validate7 (shared false) [] 0 F0 (shared_rows.map (fun r => ((r.1.1.1,r.1.1.2),r.1.2))) intTy F0 = false := by rfl

def shared_at (write : Bool) := graph [
  .eval (lit 1) (.indexInto 0 x 1),
  if write then .perform (.assign (.Owner (fld .Fst)) (.lit (.int 9))) 2 else .perform (.touch 0) 2,
  .perform (.last 0) 3,
  .eval (.atom (.copyInt (.Owner (fld .Snd)))) .give]
def shared_at_rows : List Row8 := [(((0,F0),[]),no_names),(((1,F0),[]),named0),(((2,F0),[]),named0),
  (((3,F0),[]),no_names)]

theorem shared_protects :
    validate8 (shared_at false) [] 0 F0 shared_at_rows intTy F0 = true ∧
    validate8 (shared_at true) [] 0 F0 shared_at_rows intTy F0 = false ∧
    run (shared_at true) never store0 = some .wrong := ⟨rfl,rfl,rfl⟩

def writer0 : snm := swriters no_names [⟨0,x,[.Fst]⟩]
def privateGraph (direct : Bool) := graph [
  .eval (lit 0) (.indexMut 0 x 1),
  .perform (.setMut 0 (.int 5)) 2,
  if direct then .eval (.atom (.copyInt (.Owner (fld .Snd)))) (.ignore 3) else .readMut 0 (.ignore 3),
  .perform (.lastMut 0) 4,
  .eval (.atom (.copyInt (.Owner (fld .Fst)))) .give]
def private_rows : List Row8 := [(((0,F0),[]),no_names),(((1,F0),[]),writer0),(((2,F0),[]),writer0),
  (((3,F0),[]),writer0),(((4,F0),[]),no_names)]

theorem private_accepted : validate8 (privateGraph false) [] 0 F0 private_rows intTy F0 = true := by rfl
theorem private_certified : certified (privateGraph false) (specOf intTy F0) 0 F0 :=
  validated8_certified _ _ _ _ _ _ _ private_accepted
theorem private_runs : run (privateGraph false) never store0 =
    some (.done (.int 5) [occupied (.record (.int 5) (.int 4))] []) := by rfl
theorem private_direct_rejected : validate8 (privateGraph true) [] 0 F0 private_rows intTy F0 = false := by rfl
theorem private_direct_runs : run (privateGraph true) never store0 = some .wrong := by rfl

def at_index (z : Int) := graph [.eval (lit z) (.indexInto 0 x 1), .eval (lit 7) .give]

theorem index_bounds :
    validate8 (at_index 2) [] 0 F0 [(((0,F0),[]),no_names)] intTy F0 = true ∧
    run (at_index 2) never store0 = some (.aborted (.badIndex 2 2) store0 []) ∧
    validate8 (at_index (-1)) [] 0 F0 [(((0,F0),[]),no_names)] intTy F0 = false ∧
    run (at_index (-1)) never store0 = some .wrong := ⟨rfl,rfl,rfl,rfl⟩

theorem index_needs_slice4 : validate7 (at_index 2) [] 0 F0 [((0,F0),[])] intTy F0 = false := by rfl

end Core0.GraphSelect.Controls
