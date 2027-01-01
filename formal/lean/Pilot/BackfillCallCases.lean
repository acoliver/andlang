import Pilot.BackfillCallGraphDecoder

/- CallCases.v: the descriptors carry signatures and layouts. Execution
   follows the program counters, including the callee's cleanup path. -/
set_option autoImplicit false

namespace Core0.CallCases
open Pilot.Memory Pilot.Ownership CallGraph

def unit : Expr := .lit (.unit ())

def descriptor (ps : Core1.Formals) (r : Core1.Result) : Core2.Definition :=
  ⟨ps, r, [], .skip, .returnOwned (.atom unit)⟩

def plain := descriptor [] (.owned intTy)

def nested : Program :=
  ⟨[(plain, 4)], (fun
    | 0 => some (.openRegion .block 1)
    | 1 => some (.defer [.hook 1] 2)
    | 2 => some (.eval (.call 0 []) .give)
    | 4 => some (.openRegion .block 5)
    | 5 => some (.defer [.hook 2, .hook 3] 6)
    | 6 => some (.eval (.atom (.lit (.int 7))) .give)
    | _ => none), fun _ => none⟩

def seven (v : Value) (F : Facts) : Prop := v = .int 7 ∧ F = []

def never (_ : Nat) := false

def run (g : Program) (fails : Nat → Bool) (M : Store) :=
  Effects.observe fails (decode g) 80 (CallGraph.start 0) M []

def x : place := (0, [])
def initial : Store := [occupied (.int 4)]
def full : Facts := [.int true]
def view := descriptor [(.byMut, intTy)] (.view .Shared intTy (.named [0]))
def via : access := .Via 0 []
def lend : Core2.Argument := .lend (.Owner x)

def returning (cleanup : List Job) : Program :=
  ⟨[(view, 3)], (fun
    | 0 => some (.eval (.call 0 [lend]) (.bindView 1))
    | 1 => some (.eval (.atom (.copyInt via)) .give)
    | 3 => some (.openRegion .block 4)
    | 4 => some (.defer cleanup 5)
    | 5 => some (.returnView 0 [])
    | _ => none), fun _ => none⟩

def gs := [some (Core1.lendGrant .Exclusive x [])]
def intResult (v : Value) (F : Facts) : Prop := shape v = intTy ∧ F = full
def overwrite : Job := .assign via (.lit (.int 9))

def receiver := descriptor [(.byMut, intTy), (.byTake, intTy)] (.owned intTy)
def argumentReader (m : Core1.Passing) := descriptor [(m, intTy)] (.owned intTy)

-- The receiver is reserved while the nested argument call runs.
def twoPhase (m : Core1.Passing) : Program :=
  ⟨[(receiver, 1), (argumentReader m, 2)], (fun
    | 0 => some (.eval (.call 0 [lend, .takeExpr (.call 1 [lend])]) .give)
    | 1 => some (.eval (.atom (.copyInt (.Owner (1, [])))) .give)
    | 2 => some (.eval (.atom (.copyInt via)) .give)
    | _ => none), fun _ => none⟩

-- Continue drains one iteration. Break saves the result before the second
-- iteration's cleanup assigns to x and delivers the saved value at PC 10.
def loops : Program :=
  ⟨[(⟨[], .owned intTy, [intTy], .skip, .returnOwned (.atom unit)⟩, 3)], (fun
    | 0 => some (.openRegion .block 1)
    | 1 => some (.defer [.hook 1] 2)
    | 2 => some (.eval (.call 0 []) .give)
    | 3 => some (.openRegion .block 4)
    | 4 => some (.defer [.hook 2] 5)
    | 5 => some (.eval (.atom (.lit (.int 0))) (.store (.Owner x) 6))
    | 6 => some (.openRegion (.iter 6 10) 7)
    | 7 => some (.defer [.hook 3, .assign (.Owner x) (.lit (.int 1))] 8)
    | 8 => some (.eval (.atom (.copyInt (.Owner x))) (.test 9 11))
    | 9 => some (.eval (.atom (.lit (.int 7))) .leave)
    | 10 => some (.eval (.atom (.copyInt (.Owner x))) .give)
    | 11 => some .continueLoop
    | _ => none), fun _ => some (.Owner x, 10)⟩

end Core0.CallCases
