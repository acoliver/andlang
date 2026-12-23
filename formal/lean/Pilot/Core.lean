import Pilot.Memory

-- Small-step Core0, using the executable loan resolution ported from Syntax.v.
namespace Core0
open Pilot.Ownership Pilot.Memory

inductive Expr where
  | lit (v : Value)
  | copyInt (a : access)
  | move (p : place)
  | viewAsValue (p : place)

inductive Stmt where
  | skip
  | eval (e : Expr)
  | assign (a : access) (e : Expr)
  | seq (first rest : Stmt)
  | branch (test : Expr) (yes no : Stmt)
  | loop (test : Expr) (body : Stmt)
  | borrow (m : mode) (p : place) (body : Stmt)

def loadTree : Tree Option → Option Value
  | .int x => x.map Tree.int
  | .unit x => x.map Tree.unit
  | .record l r => do return .record (← loadTree l) (← loadTree r)

def load (mem : Store) (p : place) := (get mem p).bind loadTree

def live (mem : Store) : Option place → Bool
  | none => true
  | some p => (load mem p).isSome

def eval (mem : Store) (ls : loans) : Expr → Option (Value × Store)
  | .lit x => some (x, mem)
  | .copyInt a => do
    let (p, base) ← resolve ls .Read a
    if live mem base then
      let .int z ← load mem p | none
      return (.int z, mem)
    else none
  | .move p => do
    if clear_of .Change p ls then
      let v ← load mem p
      return (v, ← put mem p (emptyCells (shape v)))
    else none
  | .viewAsValue _ => none

def write (mem : Store) (ls : loans) (a : access) (v : Value) : Option Store := do
  let (p, base) ← resolve ls .Change a
  if live mem base then
    let old ← get mem p
    if shapeEq (shape old) (shape v) then put mem p (occupied v) else none
  else none

inductive Frame where
  | next (s : Stmt)
  | endLoan
inductive Config where
  | run (mem : Store) (ls : loans) (s : Stmt) (k : List Frame)
inductive Outcome where
  | more (c : Config)
  | done (mem : Store)
  | wrong

def start (mem : Store) (s : Stmt) : Config := .run mem [] s []

def resume (mem : Store) : loans → List Frame → Outcome
  | [], [] => .done mem
  | ls, .next s :: k => .more (.run mem ls s k)
  | _ :: ls, .endLoan :: k => .more (.run mem ls .skip k)
  | _, _ => .wrong

def choose (mem : Store) (ls : loans) (test : Expr) (yes no : Store → Outcome) :=
  match eval mem ls test with
  | some (Tree.int z, m) => if @BEq.beq Int _ z 0 then no m else yes m
  | _ => .wrong

def advance : Config → Outcome
  | .run m ls s k =>
    match s with
    | .skip => resume m ls k
    | .eval e =>
      match eval m ls e with
      | some (_, n) => .more (.run n ls .skip k)
      | none => .wrong
    | .assign a e =>
      match eval m ls e with
      | some (v, n) =>
        match write n ls a v with
        | some t => .more (.run t ls .skip k)
        | none => .wrong
      | none => .wrong
    | .seq a b => .more (.run m ls a (.next b :: k))
    | .branch e y n => choose m ls e (fun t => .more (.run t ls y k))
        (fun t => .more (.run t ls n k))
    | .loop e b => choose m ls e (fun t => .more (.run t ls b (.next (.loop e b) :: k)))
        (fun t => .more (.run t ls .skip k))
    | .borrow mode p b =>
      if clear_of (borrow_intent mode) p ls then
        match load m p with
        | some _ => .more (.run m ((mode,p)::ls) b (.endLoan :: k))
        | none => .wrong
      else .wrong

def step (c d : Config) := advance c = .more d
inductive Reaches : Config → Config → Prop
  | refl {c} : Reaches c c
  | trans {a b c} : step a b → Reaches b c → Reaches a c

abbrev Facts := List Fact
def ready : Fact → Prop
  | .int b | .unit b => b = true
  | .record l r => ready l ∧ ready r

def available (f : Facts) (p : place) := ∃ t, get f p = some t ∧ ready t
def anchor (f : Facts) : Option place → Prop
  | none => True
  | some p => available f p

def weaker (_ : Type) (s w : Bool) := w = true → s = true
def forgets (f g : Facts) := MemRel (F := fun _ => Bool) (G := fun _ => Bool) weaker f g
def intTy : Ty := .int ()

inductive ExprType (ls : loans) : Facts → Expr → Ty → Facts → Prop
  | literal {f v} : ExprType ls f (.lit v) (shape v) f
  | copy {f a p base} : resolve ls .Read a = some (p,base) → anchor f base →
      get f p = some (.int true) → ExprType ls f (.copyInt a) intTy f
  | move {f p t g} : clear_of .Change p ls = true → get f p = some t → ready t →
      put f p (mark false (shape t)) = some g → ExprType ls f (.move p) (shape t) g

inductive StmtType : loans → Facts → Stmt → Facts → Prop
  | skip {ls f} : StmtType ls f .skip f
  | eval {ls f e t g} : ExprType ls f e t g → StmtType ls f (.eval e) g
  | assign {ls f a e t g p base old h} : ExprType ls f e t g →
      resolve ls .Change a = some (p,base) → anchor g base → get g p = some old →
      shape old = t → put g p (mark true t) = some h → StmtType ls f (.assign a e) h
  | seq {ls f a g b h} : StmtType ls f a g → StmtType ls g b h → StmtType ls f (.seq a b) h
  | branch {ls f e g a b x y h} : ExprType ls f e intTy g →
      StmtType ls g a x → StmtType ls g b y → forgets x h → forgets y h →
      StmtType ls f (.branch e a b) h
  | loop {ls f e g b x} : ExprType ls f e intTy g → StmtType ls g b x → forgets x f →
      StmtType ls f (.loop e b) g
  | borrow {ls f m p b g} : clear_of (borrow_intent m) p ls = true → available f p →
      StmtType ((m,p)::ls) f b g → StmtType ls f (.borrow m p b) g

inductive Cont : loans → Facts → List Frame → Prop
  | stop {f} : Cont [] f []
  | next {ls f s g k} : StmtType ls f s g → Cont ls g k → Cont ls f (.next s :: k)
  | endLoan {l ls f k} : Cont ls f k → Cont (l::ls) f (.endLoan :: k)
  | forget {ls f g k} : forgets f g → Cont ls g k → Cont ls f k

def present (A : Type u) (b : Bool) (v : Option A) := b = true → ∃ x, v = some x
abbrev Matches (f : Facts) (m : Store) := MemRel (F := fun _ => Bool) present f m
def wellTyped : Config → Prop
  | .run m ls s k => ∃ f g, Matches f m ∧ StmtType ls f s g ∧ Cont ls g k

def safe : Outcome → Prop
  | .wrong => False
  | .done _ => True
  | .more c => wellTyped c

end Core0
