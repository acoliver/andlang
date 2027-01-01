import Pilot.BackfillExitStatements
import Pilot.BackfillPanicsStatements
import Pilot.BackfillDeferredStatements
import Pilot.BackfillDestructionStatements

set_option autoImplicit false

namespace Core0.Composed
open Pilot.Memory Pilot.Ownership
open Core0.Exit (Boundary Target)
open Core0.Panics (Instruction Reason Result)

inductive Job where
  | ownerOp (action : Deferred.Action)
  | fail
  | assert (condition : Bool)
  | bounds (index size : Nat)
  | hook (id : Nat)

abbrev Frames := Exit.Stack Job

def instruction (ls : loans) : Job → Instruction
  | .ownerOp action => .cleanup ls action
  | .fail => .raise
  | .assert condition => .assert condition
  | .bounds index size => .checkIndex index size
  | .hook id => .dropEvent (.user id)

def pending (out keep : Frames) : List Instruction :=
  (Exit.drain [] keep out).map fun (ls, job) => instruction ls job

inductive Edge where
  | fallTo (pc : Nat)
  | again
  | give (value : Expr)
  | stopLoop (value : Expr)

def operand : Edge → Expr
  | .give e | .stopLoop e => e
  | _ => .lit (.unit ())

def signal (edge : Edge) (value : Value) : Exit.Jump :=
  match edge with
  | .fallTo pc => .fall pc
  | .again => .next
  | .give _ => .ret value
  | .stopLoop _ => .brk value

inductive Node where
  | discard (expr : Expr) (next : Nat)
  | storeAt (access : access) (expr : Expr) (next : Nat)
  | branch (expr : Expr) (yes no : Nat)
  | enter (boundary : Boundary) (next : Nat)
  | lend (mode : mode) (place : place) (next : Nat)
  | defer (body : List Job) (next : Nat)
  | perform (job : Job) (next : Nat)
  | jump (edge : Edge)

structure Program where
  code : Nat → Option Node
  receive : Nat → Option (access × Nat)

abbrev Trace := List Destruction.Event

inductive Control where
  | at (pc : Nat) (stack : Frames)
  | drain (work : List Instruction) (keep : Frames) (target : Target)

structure State where
  cells : Store
  events : Trace
  point : Control

inductive Outcome where
  | more (state : State)
  | done (value : Value) (store : Store) (trace : Trace)
  | abort (reason : Reason) (store : Store) (trace : Trace)
  | wrong

def resumeJob (fails : Nat → Bool) (op : Instruction) (mem : Store) (log : Trace)
    (continuation : Control) : Outcome :=
  match Panics.one fails mem log op with
  | .resume next trace => .more ⟨next, trace, continuation⟩
  | .aborted reason trace => .abort reason mem trace
  | .stuck => .wrong

def deliver (program : Program) (mem : Store) (log : Trace) (stack : Frames)
    (target : Target) : Outcome :=
  match target with
  | .go pc => .more ⟨mem, log, .at pc stack⟩
  | .leaveFn value =>
      match stack with
      | [] => .done value mem log
      | _ => .wrong
  | .leaveLoop pc value =>
      match program.receive pc with
      | some (destination, next) =>
          match Core0.write mem (Exit.liveLoans stack) destination value with
          | some result => .more ⟨result, log, .at next stack⟩
          | none => .wrong
      | none => .wrong

def push (body : List Job) (region : Exit.Region Job) : Exit.Region Job :=
  ⟨region.kind, region.held, body ++ region.actions⟩

def dispatch (fails : Nat → Bool) (node : Node)
    (mem : Store) (log : Trace) (stack : Frames) : Outcome := Id.run do
  let ls := Exit.liveLoans stack
  let go (nextMem : Store) (pc : Nat) (nextStack := stack) :=
    Outcome.more ⟨nextMem, log, .at pc nextStack⟩
  match node with
  | .discard expr next =>
      match Core0.eval mem ls expr with
      | some (_, nextMem) => return go nextMem next
      | none => return .wrong
  | .storeAt destination expr next =>
      match Core0.eval mem ls expr with
      | some (value, evaluated) =>
          match Core0.write evaluated ls destination value with
          | some updated => return go updated next
          | none => return .wrong
      | none => return .wrong
  | .branch expr yes no =>
      match Core0.eval mem ls expr with
      | some (Pilot.Memory.Tree.int value, evaluated) =>
          return go evaluated (if @BEq.beq Int _ value 0 then no else yes)
      | _ => return .wrong
  | .enter boundary next => return go mem next (⟨boundary, [], []⟩ :: stack)
  | .lend borrowMode place next =>
      if clear_of (borrow_intent borrowMode) place ls then
        match Core0.load mem place with
        | some _ => return go mem next (⟨.block, [(borrowMode, place)], []⟩ :: stack)
        | none => return .wrong
      else return .wrong
  | .defer body next =>
      match stack with
      | [] => return .wrong
      | region :: rest => return go mem next (push body region :: rest)
  | .perform job next => return resumeJob fails (instruction ls job) mem log (.at next stack)
  | .jump edge =>
      match Core0.eval mem ls (operand edge) with
      | some (value, evaluated) =>
          match Exit.splitExit (signal edge value) stack with
          | some (out, keep, target) =>
              return .more ⟨evaluated, log, .drain (pending out keep) keep target⟩
          | none => return .wrong
      | none => return .wrong

def advance (program : Program) (fails : Nat → Bool) (state : State) : Outcome :=
  match state.point with
  | .at pc stack =>
      match program.code pc with
      | some node => dispatch fails node state.cells state.events stack
      | none => .wrong
  | .drain [] keep target => deliver program state.cells state.events keep target
  | .drain (op :: rest) keep target =>
      resumeJob fails op state.cells state.events (.drain rest keep target)
inductive Reaches (program : Program) (fails : Nat → Bool) : State → State → Prop where
  | here (state) : Reaches program fails state state
  | step (source next finish) : advance program fails source = .more next →
      Reaches program fails next finish → Reaches program fails source finish

def observe : Nat → Program → (Nat → Bool) → State → Option Outcome
  | 0, _, _, _ => none
  | fuel + 1, program, fails, state =>
      match advance program fails state with
      | .more next => observe fuel program fails next
      | terminal => some terminal

theorem pending_actions (out keep : Frames) :
    (pending out keep).length = (out.bind Exit.Region.actions).length := by
  calc
    (pending out keep).length = (Exit.drain [] keep out).length := by simp [pending]
    _ = ((Exit.drain [] keep out).map Prod.snd).length := by simp
    _ = (out.bind Exit.Region.actions).length := congrArg List.length (Exit.drainedOnce [] out keep)


end Core0.Composed
