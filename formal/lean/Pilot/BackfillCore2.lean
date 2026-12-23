import Pilot.BackfillCore1

/- `formal/theories/Core2.v`: owned arguments that run whole expressions,
   and pending protections. Name changes are listed in `BackfillCore2.md`. -/

set_option autoImplicit false

namespace Core2
open Pilot.Ownership Pilot.Memory
open Core0 (Expr load write)
open Core1 (Passing Formals Result Grant Layout loanMode validOrigin mainLayout
  localPlace lendGrant returnLive)

/- An owned argument can run a whole expression, not just transfer a place. -/
mutual
  inductive Expression where
    | atom (e : Expr)
    | call (f : Nat) (args : List Argument)

  inductive Argument where
    | lend (a : access)
    | takeMove (p : place)
    | takeLiteral (v : Value)
    | takeExpr (e : Expression)
end

inductive Statement where
  | skip
  | eval (e : Expression)
  | assign (dst : access) (e : Expression)
  | seq (a b : Statement)
  | branch (e : Expression) (yes no : Statement)
  | loop (e : Expression) (body : Statement)
  | borrow (m : mode) (src : access) (body : Statement)
  | refCall (f : Nat) (args : List Argument) (body : Statement)

inductive Tail where
  | returnOwned (e : Expression)
  | returnView (a : access)
  | returnIf (test : Expression) (yes no : Tail)

structure Definition where
  parameters : Formals
  returns : Result
  locals : List Ty
  body : Statement
  final : Tail

abbrev Table := List Definition

structure Program where
  functions : Table
  main : Statement

/- Pending protections are not grants. There is no name or delegation
   chain that can bypass them, even in a suspended caller's descendants. -/
structure Scope where
  granted : Core1.Scope
  pending : loans

def emptyScope : Scope := ⟨Core1.emptyScope, []⟩
def protect (C : Scope) (L : loans) : Scope := ⟨C.granted, L ++ C.pending⟩
def extend (C : Scope) (g : Grant) : Scope := ⟨Core1.extend C.granted g, C.pending⟩
def calleeScope (C : Scope) (gs : List (Option Grant)) : Scope :=
  ⟨Core1.calleeScope C.granted gs, C.pending⟩
def calleeLayout (base : Nat) (d : Definition) : Layout :=
  ⟨base, d.parameters.map Prod.fst⟩
def returnScope (C : Scope) (gs : List (Option Grant)) (ps : Formals) (m : mode)
    (o : Core1.Origins) (n : Nat) (fs : path) : Option Scope :=
  (Core1.returnScope C.granted gs ps m o n fs).map fun D => ⟨D, C.pending⟩

def authorize (I : Layout) (C : Scope) (i : intent) (a : access)
    : Option (place × List Nat) :=
  match Core1.authorize I C.granted i a with
  | some (p,via) => if clear_of i p C.pending then some (p,via) else none
  | none => none

def copyAllowed (I : Layout) (C : Scope) (a : access) : Bool :=
  match authorize I C .Read a with
  | some _ => true
  | none => false

def atomAllowed (I : Layout) (C : Scope) : Expr → Bool
  | .copyInt a => copyAllowed I C a
  | .move p => clear_of .Change (localPlace I p) C.pending
  | _ => true

def atomEval (I : Layout) (C : Scope) (M : Store) (e : Expr) : Option (Value × Store) :=
  if atomAllowed I C e then Core1.atomEval I C.granted M e else none

def assignValue (I : Layout) (C : Scope) (M : Store) (a : access) (v : Value) : Option Store :=
  match authorize I C .Change a with
  | some (p,_) => write M [] (.Owner p) v
  | none => none

/- Resolve the lends without granting them. `seen` uses the modes at
   activation; the separate result mask uses the modes during evaluation.
   In particular, a later shared lend still conflicts with the receiver. -/
def pendingMode (first : Bool) (m : mode) : mode := if first then .Shared else m

def reserve (I : Layout) (C : Scope) :
    Bool → loans → Formals → List Argument → Option (loans × List (Option Grant))
  | _, _, [], [] => some ([],[])
  | first, seen, (pm,_) :: ps, a :: args =>
    match loanMode pm, a with
    | some m, .lend a' =>
      match authorize I C (borrow_intent m) a' with
      | some (p,via) =>
        if clear_of (borrow_intent m) p seen then
          match reserve I C false ((m,p) :: seen) ps args with
          | some (L,gs) => some ((pendingMode first m,p) :: L, some (lendGrant m p via) :: gs)
          | none => none
        else none
      | none => none
    | none, .takeMove _ | none, .takeLiteral _ | none, .takeExpr _ =>
      match reserve I C false seen ps args with
      | some (L,gs) => some (L, none :: gs)
      | none => none
    | _, _ => none
  | _, _, _, _ => none

def liveInputs (M : Store) (gs : List (Option Grant)) : Formals → Nat → Bool
  | [], _ => true
  | (pm,t) :: ps, n =>
    (match loanMode pm with
      | none => true
      | some _ => returnLive M gs n [] t)
    && liveInputs M gs ps (n+1)

def ownedArgument : Argument → Option Expression
  | .takeExpr e => some e
  | .takeMove p => some (.atom (.move p))
  | .takeLiteral v => some (.atom (.lit v))
  | .lend _ => none

inductive Kont where
  | stop
  | next (s : Statement) (k : Kont)
  | endScope (outer : Scope) (k : Kont)
  | endBody (r : Tail)

mutual
  inductive Consumer where
    | discard (k : Kont)
    | toPlace (a : access) (k : Kont)
    | choose (yes no : Statement) (k : Kont)
    | repeatLoop (test : Expression) (s : Statement) (k : Kont)
    | toCaller
    | chooseReturn (yes no : Tail)
    | toArgument (d : Definition) (ps : Formals) (args : List Argument)
        (slots : Store) (gs : List (Option Grant)) (outer : Scope) (dst : Request)

  inductive Request where
    | wantValue (u : Consumer)
    | wantView (s : Statement) (k : Kont)
end

inductive Control where
  | run (s : Statement) (k : Kont)
  | compute (e : Expression) (u : Consumer)
  | deliver (v : Value) (u : Consumer)
  | finish (r : Tail)
  | arguments (d : Definition) (ps : Formals) (args : List Argument)
      (slots : Store) (gs : List (Option Grant)) (outer : Scope) (dst : Request)

inductive Destination where
  | value (u : Consumer)
  | view (d : Definition) (gs : List (Option Grant)) (s : Statement) (k : Kont)

structure Frame where
  callerLayout : Layout
  callerScope : Scope
  dest : Destination

inductive Config where
  | running (T : Table) (M : Store) (I : Layout) (C : Scope)
      (c : Control) (stack : List Frame)

inductive Outcome where
  | more (c : Config)
  | done (M : Store)
  | wrong

def start (p : Program) (M : Store) : Config :=
  .running p.functions M mainLayout emptyScope (.run p.main .stop) []

def beginCall (T : Table) (M : Store) (I : Layout) (C : Scope) (f : Nat) (args : List Argument)
    (dst : Request) (stack : List Frame) : Outcome :=
  match T[f]? with
  | some d =>
    match reserve I C true [] d.parameters args with
    | some (L,gs) =>
      if liveInputs M gs d.parameters 0 then
        .more (.running T M I (protect C L) (.arguments d d.parameters args [] gs C dst) stack)
      else .wrong
    | none => .wrong
  | none => .wrong

def callDestination (d : Definition) (gs : List (Option Grant)) (dst : Request) :
    Option Destination :=
  match dst, d.returns with
  | .wantValue u, .owned _ => some (.value u)
  | .wantView s k, .view _ _ _ => some (.view d gs s k)
  | _, _ => none

def activate (T : Table) (M : Store) (I : Layout) (outer : Scope) (d : Definition)
    (slots : Store) (gs : List (Option Grant)) (dst : Request) (stack : List Frame) : Outcome :=
  if liveInputs M gs d.parameters 0 then
    match callDestination d gs dst with
    | some dst' =>
      .more (.running T (M ++ slots ++ d.locals.map emptyCells)
        (calleeLayout M.length d) (calleeScope outer gs)
        (.run d.body (.endBody d.final)) (⟨I, outer, dst'⟩ :: stack))
    | none => .wrong
  else .wrong

def advance : Config → Outcome
  | .running T M J C c stack =>
    let go (N : Store) (D : Scope) (code : Control) : Outcome :=
      .more (.running T N J D code stack)
    match c with
    | .run s k =>
      match s with
      | .skip =>
        match k with
        | .stop =>
          match stack with
          | [] => .done M
          | _ => .wrong
        | .next s k' => go M C (.run s k')
        | .endScope outer k' => go M outer (.run .skip k')
        | .endBody r => go M C (.finish r)
      | .eval e => go M C (.compute e (.discard k))
      | .assign a e => go M C (.compute e (.toPlace a k))
      | .seq a b => go M C (.run a (.next b k))
      | .branch e y n => go M C (.compute e (.choose y n k))
      | .loop e b => go M C (.compute e (.repeatLoop e b k))
      | .borrow m a s =>
        match authorize J C (borrow_intent m) a with
        | some (p,via) =>
          match load M p with
          | some _ => go M (extend C (lendGrant m p via)) (.run s (.endScope C k))
          | none => .wrong
        | none => .wrong
      | .refCall f args s => beginCall T M J C f args (.wantView s k) stack
    | .compute e u =>
      match e with
      | .atom e =>
        match atomEval J C M e with
        | some (v,N) => go N C (.deliver v u)
        | none => .wrong
      | .call f args => beginCall T M J C f args (.wantValue u) stack
    | .arguments d ps args slots gs outer dst =>
      match ps, args with
      | [], [] => activate T M J outer d slots gs dst stack
      | (.byTake,_) :: ps', a :: args' =>
        match ownedArgument a with
        | some e => go M C (.compute e (.toArgument d ps' args' slots gs outer dst))
        | none => .wrong
      | (_,t) :: ps', .lend _ :: args' =>
        go M C (.arguments d ps' args' (slots ++ [emptyCells t]) gs outer dst)
      | _, _ => .wrong
    | .deliver v u =>
      match u with
      | .toArgument d ps args slots gs outer dst =>
        go M C (.arguments d ps args (slots ++ [occupied v]) gs outer dst)
      | .discard k => go M C (.run .skip k)
      | .toPlace a k =>
        match assignValue J C M a v with
        | some N => go N C (.run .skip k)
        | none => .wrong
      | .choose y n k =>
        match v with
        | .int z => go M C (.run (if @BEq.beq Int _ z 0 then n else y) k)
        | _ => .wrong
      | .repeatLoop e b k =>
        match v with
        | .int z =>
          if @BEq.beq Int _ z 0 then go M C (.run .skip k)
          else go M C (.run b (.next (.loop e b) k))
        | _ => .wrong
      | .chooseReturn y n =>
        match v with
        | .int z => go M C (.finish (if @BEq.beq Int _ z 0 then n else y))
        | _ => .wrong
      | .toCaller =>
        match stack with
        | ⟨parent, D, .value u⟩ :: rest =>
          .more (.running T (M.take J.bottom) parent D (.deliver v u) rest)
        | _ => .wrong
    | .finish r =>
      match r with
      | .returnOwned e => go M C (.compute e .toCaller)
      | .returnIf e y n => go M C (.compute e (.chooseReturn y n))
      | .returnView a =>
        match a with
        | .Owner _ => .wrong
        | .Via n fs =>
          match stack with
          | ⟨parent, D, .view d gs s k⟩ :: rest =>
            match d.returns with
            | .owned _ => .wrong
            | .scopedTree _ _ => .wrong
            | .view m t o =>
              let N := M.take J.bottom
              if returnLive N gs n fs t then
                match returnScope D gs d.parameters m o n fs with
                | some D' => .more (.running T N parent D' (.run s (.endScope D k)) rest)
                | none => .wrong
              else .wrong
          | _ => .wrong

def step (c c' : Config) : Prop := advance c = .more c'

inductive Reaches : Config → Config → Prop
  | refl (c : Config) : Reaches c c
  | step {c c' c'' : Config} : step c c' → Reaches c' c'' → Reaches c c''

end Core2
