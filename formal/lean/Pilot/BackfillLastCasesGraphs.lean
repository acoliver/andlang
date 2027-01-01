import Pilot.BackfillCallCases

set_option autoImplicit false

namespace Core0.LastCases
open Pilot.Memory Pilot.Ownership CallGraph CallCases

def watch : Job := .watch 0 x []
def clear : Job := .assign (.Owner x) (.lit (.int 0))
def ret : Node := .eval (.atom (.lit (.int 7))) .give

def graph (nodes : List Node) : Program := ⟨[], nodes.get?, fun _ => none⟩

def lastUse := graph
  [.openRegion .block 1, .perform watch 2, .defer [clear] 3,
   .perform (.touch 0) 4, .perform (.last 0) 5, ret]

def lies := graph
  [.openRegion .block 1, .perform watch 2, .defer [clear, .touch 0] 3,
   .perform (.last 0) 4, ret]

def noEnd := graph
  [.openRegion .block 1, .perform watch 2, .defer [clear] 3, .perform (.touch 0) 4, ret]

def restored (v : Value) (F : Facts) : Prop := v = .int 7 ∧ F = full

def chain (xs : List Job) : Program :=
  let rec build (pc : Nat) : List Job → List Node
    | [] => [ret]
    | a :: rest => .perform a (pc + 1) :: build (pc + 1) rest
  graph (build 0 xs)

def reassigned := [watch, .alias 1 0, .last 0]

-- Both paths preserve the alias across cleanup. Leave also saves a result.
def saved (isBreak : Bool) : Program :=
  ⟨[], ([.openRegion (.iter 0 5) 1, .perform watch 2, .perform (.alias 1 0) 3,
         .defer [.last 0, clear] 4,
         if isBreak then .eval (.atom (.lit (.int 2))) .leave else .fallTo 5,
         .perform (.touch 1) 6, ret] : List Node).get?, fun _ => some (.Owner x, 5)⟩

def join := graph
  [.perform watch 1, .eval (.atom (.copyInt (.Owner x))) (.test 2 3),
   .perform (.alias 1 0) 4, .perform (.last 0) 4, .perform (.last 0) 5,
   .perform clear 6, ret]

def crossCall : Program :=
  ⟨[(view, 4)], (fun
    | 0 => some (.perform watch 1)
    | 1 => some (.eval (.call 0 [lend]) (.bindView 2))
    | 2 => some ret
    | 4 => some (.returnView 0 [])
    | _ => none), fun _ => none⟩

def pair : Ty := .record intTy intTy
def pairValue : Value := .record (.int 3) (.int 4)
def pairFacts : Facts := [mark true pair]
def pairStore : Store := [occupied pairValue]
def fieldPlace (f : field) : place := (0, [f])
def replacePair : Job := .assign (.Owner x) (.lit pairValue)
def changeOther : Job := .assign (.Owner (fieldPlace .Snd)) (.lit (.int 9))

def ownedExit := graph
  [.openRegion .block 1, .perform watch 2, .defer [clear] 3,
   .perform (.touch 0) 4, .perform (.last 0) 5, .fallTo 6, ret]

end Core0.LastCases
