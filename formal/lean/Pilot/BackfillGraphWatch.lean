import Pilot.BackfillGraphHandoffControls

set_option autoImplicit false
set_option maxRecDepth 8192
set_option maxHeartbeats 3000000
namespace Core0.GraphWatch.Controls
open Pilot.Memory Pilot.Ownership CallGraph GraphCheck GraphForward GraphScope GraphNames GraphIndex GraphHandoff
open CallCases (descriptor run never)

def pair : Ty := .record intTy intTy
def f := descriptor [(.byMut,pair)] (.owned intTy)
def x : access := .Owner (0,[])
def part (fs : path) : access := .Via 0 fs
def graphs (main callees : List Node) : Program :=
  GraphHandoff.Controls.graphs [(f,4)] main callees
def main := [Node.eval (.call 0 [.lend x]) .give]
def put (fs : path) (z : Int) (q : Nat) := Node.perform (.assign (part fs) (.lit (.int z))) q
def body (named_write touch : Bool) := [
  Node.perform (.watchAt 0 (part [.Snd]) []) 5,
  .perform (.touchAt 0) 6,
  put (if named_write then [.Snd] else [.Fst]) 9 7,
  .perform (.last 0) 8,
  if touch then .perform (.touchAt 0) 9 else put [.Snd] 7 9,
  .eval (.atom (.copyInt (part [.Fst]))) .give]
def good := graphs main (body false false)

def named : snm :=
  match sauth f [] .Shared (part [.Snd]) with
  | some (s,_) => sbind no_names 0 s []
  | none => no_names

theorem named_is_the_parameter_part : named = sbind no_names 0 (.param 0 [.Snd]) [] := by rfl

def G4 := Core2.entryFacts f
def callee_rows : List Row8 := [(((4,G4),[]),no_names), (((5,G4),[]),named),
  (((6,G4),[]),named), (((7,G4),[]),named), (((8,G4),[]),no_names), (((9,G4),[]),no_names)]
def F0 : Facts := [mark true pair]
def store0 : Store := [occupied (.record (.int 3) (.int 4))]
def main_rows : List Row8 := [(((0,F0),[]),no_names)]
def noInterface (_ : Nat) : Option (Nat × Core1.Formals × Ty) := none
def noOwner (_ : Nat) : Option (Nat × Nat) := none
def v11 (gr : Program) (ev : List (List Row8)) :=
  validate11 gr noInterface noOwner [] ev 0 F0 main_rows intTy F0

theorem accepted : v11 good [callee_rows] = true := by rfl
theorem certified_good : certified good (specOf intTy F0) 0 F0 :=
  validated11_certified good noInterface noOwner [] [callee_rows] 0 F0 main_rows intTy F0 accepted
theorem runs : run good never store0 =
    some (.done (.int 9) [occupied (.record (.int 9) (.int 7))] []) := by rfl

def late := graphs main (body true false)
theorem late_rejected : v11 late [callee_rows] = false := by rfl
theorem late_runs : run late never store0 = some .wrong := by rfl

def stale := graphs main (body false true)
theorem stale_rejected : v11 stale [callee_rows] = false := by rfl
theorem stale_runs : run stale never store0 = some .wrong := by rfl

end Core0.GraphWatch.Controls
