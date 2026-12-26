import Pilot.BackfillGraphApply
import Pilot.BackfillCleanupRuns

set_option autoImplicit false
set_option maxRecDepth 8192
set_option maxHeartbeats 3000000
namespace Core0.GraphApply.Controls
open Pilot.Memory Pilot.Ownership CallGraph GraphCallback GraphCapture GraphCheck GraphNames GraphIndex
open CallCases (run never)

def x : place := (0,[])
def F0 : Facts := [.int true]
def store0 : Store := [occupied (.int 4)]
def descriptor (ps : Core1.Formals) := CallCases.descriptor ps (.owned intTy)
def recv := descriptor [(.byMut,intTy)]
def tgt := descriptor [(.byMut,intTy),(.byTake,intTy)]
def graph (n0 : Node) : Program :=
  CleanupRuns.emitted [(recv,1),(tgt,2)] [n0,
    .applyCallback [.takeLiteral (.int 7)] .give,
    .eval (.atom (.copyInt (.Owner (1,[])))) (.store (.Via 0 []) 3),
    .eval (.atom (.lit (.int 9))) .give]
def pass (fn : Nat) := Node.passCallback [1] 0 fn [.Owner x] [] .give
def ifc : Iface := fun pc => if pc == 1 then some (1,tgt.parameters,intTy) else none
def own (pc : Nat) := if pc == 1 then some (1,1) else none
def evidence : List (List Row8) :=
  [[(((1,Core2.entryFacts recv),[]),no_names)],
   [(((2,Core2.entryFacts tgt),[]),no_names),(((3,Core2.entryFacts tgt),[]),no_names)]]
def mainRows : List Row8 := [(((0,F0),[]),no_names)]
def v10 (g : Program) := validate10 g ifc own [] evidence 0 F0 mainRows intTy F0

theorem callbackAccepted : v10 (graph (pass 1)) = true := by rfl
theorem callbackCertified : certified (graph (pass 1)) (specOf intTy F0) 0 F0 :=
  validated10Certified _ ifc own [] evidence 0 F0 mainRows intTy F0 callbackAccepted
theorem callbackRuns : run (graph (pass 1)) never store0 =
    some (.done (.int 9) [occupied (.int 7)] []) := by rfl

theorem callbackBoundaries :
    v10 (graph (pass 0)) = false ∧ run (graph (pass 0)) never store0 = some .wrong ∧
    v10 (graph (.eval (.call 0 [.lend (.Owner x)]) .give)) = false ∧
    run (graph (.eval (.call 0 [.lend (.Owner x)]) .give)) never store0 = some .wrong :=
  by refine ⟨?_,?_,?_,?_⟩ <;> rfl

theorem callbackNeedsSlice4c : validate9 (graph (pass 1)) evidence 0 F0 mainRows intTy F0 = false := by rfl

-- The instantiated node check alone admits the bad callback target.
theorem rowRecovery :
    validate9 (inst (graph (pass 0)) own []) evidence 0 F0 mainRows intTy F0 = true ∧
    rowsCb (graph (pass 0)) ifc own [] none mainRows = false ∧
    rowsCb (graph (pass 1)) ifc own [] none mainRows = true ∧
    validate10 (graph (pass 1)) ifc own [] (evidence.drop 1) 0 F0 mainRows intTy F0 = false ∧
    validate10 (graph (pass 1)) ifc own [] (evidence ++ [[]]) 0 F0 mainRows intTy F0 = false ∧
    v10 (graph (pass 1)) = true := by refine ⟨?_,?_,?_,?_,?_,?_⟩ <;> rfl

theorem callerRecovery (f : Activation) (tail : List Saved) (k : Sink) :
    let g := graph (pass 1)
    let args := [Core2.Argument.takeLiteral (.int 7)]
    let st := (⟨f,recv,[],.carry 1 1 k⟩ : Saved) :: tail
    dispatchNode g f (⟨f,recv,[],.give⟩ :: st) (.applyCallback args k) = .bad ∧
    dispatchNode g f st (.applyCallback args k) = .next ⟨f,st,
      .compute (.call 1 [.lend (.Via 0 []),.takeLiteral (.int 7)]) k⟩ := ⟨rfl,rfl⟩

end Core0.GraphApply.Controls
