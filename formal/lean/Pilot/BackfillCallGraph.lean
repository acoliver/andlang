import Pilot.BackfillEffects
import Pilot.BackfillLive
import Pilot.Captures
import Pilot.Exit

/- CallGraph.v: a global PC space, with Core2 descriptors supplying the
   signatures and local layouts but never the executable bodies. -/
set_option autoImplicit false

namespace Core0.CallGraph
open Pilot.Memory Pilot.Ownership
open Core1 (Layout Grant Formals mainLayout localPlace subplace)
open Core2 (Definition Argument Expression Scope protect emptyScope)
open Effects (Effect)

inductive Job where
  | watchMut (name : Nat) (anchor : place) (fields : path)
  | setMut (name : Nat) (v : Value)
  | lastMut (name : Nat)
  | watch (name : Nat) (anchor : place) (fields : path)
  | watchAt (name : Nat) (anchor : access) (fields : path)
  | touchAt (name : Nat)
  | alias (dst src : Nat)
  | last (name : Nat)
  | touch (name : Nat)
  | inspect (e : Expr)
  | assign (a : access) (e : Expr)
  | retireLocal (slot : Nat)
  | raise
  | assert (b : Bool)
  | hook (id : Nat)

inductive Exit where
  | fall (next : Nat)
  | again
  | brk (v : Value)
  | ret (v : Value)
  | viewResult (n : Nat) (fs : path)

inductive Sink where
  | carry (fn count : Nat) (after : Sink)
  | indexMut (name : Nat) (root : place) (next : Nat)
  | indexInto (name : Nat) (root : place) (next : Nat)
  | ignore (next : Nat)
  | store (a : access) (next : Nat)
  | test (yes no : Nat)
  | give
  | leave
  | bindView (next : Nat)
  | bindScoped (k : Sink)
  | argument (d : Definition) (entry : Nat) (ps : Formals) (args : List Argument)
      (slots : Store) (gs : List (Option Grant)) (outer : Scope) (dst : Sink)
  | hand

inductive Node where
  | passCallback (body : List Nat) (receiver fn : Nat) (captures : List access)
      (args : List Argument) (dst : Sink)
  | applyCallback (args : List Argument) (dst : Sink)
  | withClosure (caps : loans) (body : Option Captures.Body) (uses : List Captures.Use) (next : Nat)
  | readMut (name : Nat) (dst : Sink)
  | readNamed (name : Nat) (dst : Sink)
  | eval (e : Expression) (dst : Sink)
  | openRegion (b : Core0.Exit.Boundary) (next : Nat)
  | borrow (m : mode) (a : access) (next : Nat)
  | endChild (next : Nat)
  | declare (slot next : Nat)
  | defer (body : List Job) (next : Nat)
  | perform (a : Job) (next : Nat)
  | fallTo (next : Nat)
  | continueLoop
  | returnView (n : Nat) (fs : path)

structure Program where
  functions : List (Definition × Nat)
  code : Nat → Option Node
  receive : Nat → Option (access × Nat)

structure Region where
  boundary : Core0.Exit.Boundary
  outside : Scope
  jobs : List Job

structure Activation where
  layoutOf : Layout
  current : Scope
  regions : List Region
  namesOf : Live.Names

def openRegion (f : Activation) (b : Core0.Exit.Boundary) (c : Scope) : Activation :=
  ⟨f.layoutOf, c, ⟨b, f.current, []⟩ :: f.regions, f.namesOf⟩

def rescope (f : Activation) (c : Scope) : Activation := {f with current := c}
def rename (f : Activation) (ns : Live.Names) : Activation := {f with namesOf := ns}

def writerLocks (i : Layout) (ws : List Live.Writer) : loans :=
  ws.map fun w => (.Exclusive, localPlace i w.root)

def guarding (f : Activation) (c : Scope) (ws : List Live.Writer) : Scope :=
  protect (protect c (writerLocks f.layoutOf ws)) (Live.locks f.namesOf.active)

def guarded (f : Activation) (c : Scope) : Scope := guarding f c f.namesOf.writers

def privateAccess (f : Activation) (n : Nat) : Option (Scope × access) :=
  match Live.extract n f.namesOf.writers with
  | none => none
  | some (w, others) => some (guarding f f.current others, .Owner (subplace w.root w.fields))

def effective (f : Activation) : Scope := guarded f f.current

def named (f : Activation) (n : Nat) : Option Expr :=
  match Live.selected f.namesOf n with
  | some (x, fs) =>
    let b := f.layoutOf.bottom
    if b ≤ x then some (.copyInt (.Owner (x-b, fs))) else none
  | none => none

structure Saved where
  caller : Activation
  signature : Definition
  grants : List (Option Grant)
  destination : Sink

inductive Phase where
  | atPc (pc : Nat)
  | compute (e : Expression) (dst : Sink)
  | deliver (v : Value) (dst : Sink)
  | gather (d : Definition) (entry : Nat) (ps : Formals) (args : List Argument)
      (slots : Store) (gs : List (Option Grant)) (outer : Scope) (dst : Sink)
  | unwind (why : Exit) (locks : loans)
  | capture (todo : loans) (after : Phase)
  | validate (todo : List (access × Bool)) (after : Phase)
  | restore (outer : Scope) (next : Nat)
  | selectingMut (name : Nat) (root : place) (z q : Nat) (t : Ty)
  | selecting (name : Nat) (root : place) (z q : Nat) (t : Ty)
  | checkPath (p : place) (after : Phase)
  | breaking (a : access) (v : Value) (next : Nat)
  | jobs (todo : List Job) (locks : loans) (after : Phase)
  | install (a : access) (v : Value) (locks : loans) (after : Phase)

structure Control where
  here : Activation
  callers : List Saved
  doing : Phase

def start (pc : Nat) : Control := ⟨⟨mainLayout, emptyScope, [], Live.empty⟩, [], .atPc pc⟩

-- Internal continuations carry authority. Scoped results bind only whole locals.
def publicSink : Sink → Bool
  | .carry .. | .argument .. => false
  | .bindScoped (.store (.Owner (_, [])) _) => true
  | .bindScoped _ => false
  | _ => true

def declare (slot : Nat) : List Job → List Job
  | [] => [.retireLocal slot]
  | .retireLocal n :: rest => .retireLocal slot :: .retireLocal n :: rest
  | a :: rest => a :: declare slot rest

def ordinary : Job → Bool
  | .retireLocal _ => false
  | _ => true

def boundb (count : Nat) : Captures.Body → Bool
  | .inspect n _ | .changeTo n _ _ => decide (n < count)
  | .both a b => boundb count a && boundb count b

def accesses : Captures.Body → List (access × Bool)
  | .inspect n fs => [(.Via n fs, false)]
  | .changeTo n fs _ => [(.Via n fs, true)]
  | .both a b => accesses a ++ accesses b

def invoke : Captures.Body → List Job
  | .inspect n fs => [.inspect (.copyInt (.Via n fs))]
  | .changeTo n fs z => [.assign (.Via n fs) (.lit (.int z))]
  | .both a b => invoke a ++ invoke b

def usesOf (body : List Job) : List Captures.Use → Option (List Job)
  | [] => some []
  | u :: rest =>
    match usesOf body rest with
    | none => none
    | some tail =>
      match u with
      | .saveClosure => none
      | .call => some (body ++ tail)
      | .readOwner p => some (.inspect (.copyInt (.Owner p)) :: tail)
      | .writeOwner p z => some (.assign (.Owner p) (.lit (.int z)) :: tail)

def closureStep (f : Activation) (stack : List Saved) (caps : loans) (b : Option Captures.Body)
    (us : List Captures.Use) (q : Nat) : Effect Control :=
  let (ok, tests, body) := match b with
    | some a => (boundb caps.length a, accesses a, invoke a)
    | none => (true, [], [])
  match ok, usesOf body us with
  | true, some js => .next ⟨f, stack, .capture caps.reverse
      (.validate tests (.jobs js [] (.restore f.current q)))⟩
  | _, _ => .bad

-- Leave a vacant name so Via 0 cannot change meaning when the child ends.
def hideChild (outer : Scope) : Scope :=
  ⟨⟨outer.granted.active, none :: outer.granted.names⟩, outer.pending⟩

def endChild (f : Activation) : Option Activation :=
  match f.regions, f.current.granted.names with
  | ⟨.block, outer, []⟩ :: _, some n :: _ =>
    if n == outer.granted.active.length && f.current.granted.active.length == n+1 then
      some (rescope f (hideChild outer))
    else none
  | _, _ => none

def endBlock (f : Activation) : Option (Activation × List Job) :=
  match f.regions, f.current.granted.names with
  | ⟨.block, outer, js⟩ :: rs, some n :: _ =>
    if n == outer.granted.active.length && f.current.granted.active.length == n+1 &&
        js.all (fun j => !ordinary j) then
      some (⟨f.layoutOf, hideChild outer, ⟨.block, outer, []⟩ :: rs, f.namesOf⟩, js)
    else none
  | _, _ => none

def bindBlock (f : Activation) (c : Scope) (slot : Nat) : Activation :=
  ⟨f.layoutOf, c, ⟨.block, f.current, [.retireLocal slot]⟩ :: f.regions, f.namesOf⟩

def sealLast (q : place) (gs : List Grant) : List Grant :=
  match gs.reverse with
  | [] => []
  | g :: r => r.reverse ++ [{g with footprint := (.Shared, q) :: g.footprint}]

def sealScope (q : place) (c : Scope) : Scope :=
  ⟨⟨sealLast q c.granted.active, c.granted.names⟩, c.pending⟩

end Core0.CallGraph
