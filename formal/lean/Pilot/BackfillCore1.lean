import Pilot.Safety

/- `formal/theories/Core1.v`: signatures, grants and the small-step machine.
   Name changes are listed in `BackfillCore1.md`. -/

set_option autoImplicit false

namespace Core1
open Pilot.Ownership Pilot.Memory
open Core0 (Expr load eval write)

inductive Passing where
  | byBorrow | byMut | byTake

abbrev Formals := List (Passing × Ty)

def loanMode : Passing → Option mode
  | .byBorrow => some .Shared
  | .byMut => some .Exclusive
  | .byTake => none

/- An elaborated name is its position in the signature. The receiver, when
   present, is position zero. Ordinary first parameters are not receivers. -/
inductive Origins where
  | default (hasSelf : Bool)
  | named (names : List Nat)

def borrowedIndices : Formals → Nat → List Nat
  | [], _ => []
  | (.byTake, _) :: rest, i => borrowedIndices rest (i+1)
  | _ :: rest, i => i :: borrowedIndices rest (i+1)

def originIndices (ps : Formals) : Origins → List Nat
  | .default true => [0]
  | .default false => borrowedIndices ps 0
  | .named ns => ns

/- A scoped result is an owned tree that also holds shared loans on its
   declared origins until the caller's binding ends. -/
inductive Result where
  | owned (t : Ty)
  | view (m : mode) (t : Ty) (o : Origins)
  | scopedTree (t : Ty) (o : Origins)

def viewMode (m source : mode) : Prop := may_use (borrow_intent m) source = true

universe u in
/-- The standard library's `NoDup`; Lean 4.10 core has no `List.Nodup`. -/
inductive NoDup {α : Type u} : List α → Prop
  | nil : NoDup []
  | cons {x xs} : x ∉ xs → NoDup xs → NoDup (x :: xs)

def validOrigin (ps : Formals) : Result → Prop
  | .owned _ => True
  | .view m _ o =>
      let ns := originIndices ps o
      ns ≠ [] ∧ NoDup ns ∧
      ∀ i ∈ ns, ∃ p t source, ps[i]? = some (p,t) ∧
        loanMode p = some source ∧ viewMode m source
  | .scopedTree _ o =>
      let ns := originIndices ps o
      ns ≠ [] ∧ NoDup ns ∧
      ∀ i ∈ ns, ∃ p t source, ps[i]? = some (p,t) ∧
        loanMode p = some source ∧ viewMode .Shared source

def scopedOrigin : Result → Option Origins
  | .scopedTree _ o => some o
  | _ => none

/- The loan a return hands to its caller, selected through parameter n.
   A scoped return hands a shared view of the whole origin parameter. -/
def handed (ps : Formals) (r : Result) (n : Nat) : Option (mode × Ty × Origins) :=
  match r with
  | .owned _ => none
  | .view m t o => some (m,t,o)
  | .scopedTree _ o =>
      match ps[n]? with
      | some (_,u) => some (.Shared,u,o)
      | none => none

theorem handedView (ps : Formals) (m : mode) (t : Ty) (o : Origins) (n : Nat) :
    handed ps (.view m t o) n = some (m,t,o) := rfl

theorem validOriginScoped (ps : Formals) (t u : Ty) (o : Origins) :
    validOrigin ps (.scopedTree t o) ↔ validOrigin ps (.view .Shared u o) := Iff.rfl

inductive Argument where
  | lend (a : access)
  | takeMove (p : place)
  | takeLiteral (v : Value)

inductive Expression where
  | atom (e : Expr)
  | call (f : Nat) (args : List Argument)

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

/- The flat store consists of contiguous stack segments. Indices in grants
   are absolute (from the bottom), so pushing a segment cannot rebase them.
   Each grant records the earlier grants from which it was delegated. -/
structure Grant where
  grantMode : mode
  target : place
  ancestors : List Nat
  footprint : loans

structure Scope where
  active : List Grant
  names : List (Option Nat)

structure Layout where
  bottom : Nat
  modes : List Passing

def emptyScope : Scope := ⟨[], []⟩
def mainLayout : Layout := ⟨0, []⟩
def localPlace (I : Layout) (p : place) : place := (I.bottom + p.1, p.2)

def localUsable (I : Layout) (i : intent) (p : place) : Bool :=
  match I.modes[p.1]?, i with
  | none, _ | some .byTake, .Read => true
  | _, _ => false

def subplace (p : place) (fs : path) : place := (p.1, p.2 ++ fs)

def exclusions : List Grant → List Nat → Nat → loans
  | [], _, _ => []
  | g :: rest, skip, n =>
      (if skip.any (n == ·) then [] else g.footprint) ++ exclusions rest skip (n+1)

def permit (C : Scope) (i : intent) (p : place) (via : List Nat) : Bool :=
  clear_of i p (exclusions C.active via 0)

def lookupGrant (C : Scope) (n : Nat) : Option (Nat × Grant) :=
  match C.names[n]? with
  | some (some k) => (C.active[k]?).map (Prod.mk k)
  | _ => none

def authorize (I : Layout) (C : Scope) (i : intent) (a : access)
    : Option (place × List Nat) :=
  match a with
  | .Owner p =>
      if localUsable I i p && permit C i (localPlace I p) []
      then some (localPlace I p, []) else none
  | .Via n fs =>
      match lookupGrant C n with
      | some (k,g) =>
          let p := subplace g.target fs
          let via := k :: g.ancestors
          if may_use i g.grantMode && permit C i p via then some (p,via) else none
      | none => none

def ownerMoveOk (I : Layout) (C : Scope) (p : place) : Bool :=
  localUsable I .Read p && permit C .Change (localPlace I p) []

def lendGrant (m : mode) (p : place) (via : List Nat) : Grant := ⟨m, p, via, [(m,p)]⟩

def extend (C : Scope) (g : Grant) : Scope :=
  ⟨C.active ++ [g], some C.active.length :: C.names⟩

/- Calls extend the live grant table but replace the accessible names. -/
def install : Nat → List (Option Grant) → List Grant × List (Option Nat)
  | _, [] => ([], [])
  | base, none :: rest =>
      let (L,B) := install base rest
      (L, none :: B)
  | base, some g :: rest =>
      let (L,B) := install (base+1) rest
      (g :: L, some base :: B)

def calleeScope (C : Scope) (gs : List (Option Grant)) : Scope :=
  let (L,B) := install C.active.length gs
  ⟨C.active ++ L, B⟩

def calleeLayout (base : Nat) (d : Definition) : Layout :=
  ⟨base, d.parameters.map Prod.fst⟩

def originLocks (gs : List (Option Grant)) (m : mode) : List Nat → Option loans
  | [] => some []
  | n :: rest =>
      match gs[n]?, originLocks gs m rest with
      | some (some g), some L => some ((m,g.target) :: L)
      | _, _ => none

def returnScope (C : Scope) (gs : List (Option Grant)) (ps : Formals) (m : mode)
    (o : Origins) (n : Nat) (fs : path) : Option Scope :=
  let ns := originIndices ps o
  match gs[n]?, originLocks gs m ns with
  | some (some g), some L =>
      if ns.any (n == ·) && may_use (borrow_intent m) g.grantMode
      then some (extend C ⟨m, subplace g.target fs, g.ancestors, L⟩) else none
  | _, _ => none

def returnLive (M : Store) (gs : List (Option Grant)) (n : Nat) (fs : path) (t : Ty) : Bool :=
  match gs[n]? with
  | some (some g) =>
      match load M (subplace g.target fs) with
      | some v => shapeEq (shape v) t
      | none => false
  | _ => false

def atomEval (I : Layout) (C : Scope) (M : Store) (e : Expr) : Option (Value × Store) :=
  match e with
  | .lit v => some (v,M)
  | .copyInt a =>
      match authorize I C .Read a with
      | some (p,_) => eval M [] (.copyInt (.Owner p))
      | none => none
  | .move p => if ownerMoveOk I C p then eval M [] (.move (localPlace I p)) else none
  | .viewAsValue _ => none

def assignValue (I : Layout) (C : Scope) (M : Store) (a : access) (v : Value) : Option Store :=
  match authorize I C .Change a with
  | some (p,_) => write M [] (.Owner p) v
  | none => none

/- Seen places include moves as well as loans. They are checked in physical
   coordinates, independently of delegation, even for two syntactic aliases. -/
def nextArgument (I : Layout) (C : Scope) (M : Store) (seen : loans)
    (param : Passing × Ty) (a : Argument)
    : Option (Store × Tree Option × Option Grant × loans) :=
  let (p,t) := param
  match p, a with
  | .byTake, .takeLiteral v =>
      if shapeEq (shape v) t then some (M, occupied v, none, seen) else none
  | .byTake, .takeMove q =>
      if clear_of .Change (localPlace I q) seen then
        match atomEval I C M (.move q) with
        | some (v,N) =>
            if shapeEq (shape v) t
            then some (N, occupied v, none, (.Exclusive, localPlace I q) :: seen) else none
        | none => none
      else none
  | _, .lend a =>
      match loanMode p with
      | some m =>
          match authorize I C (borrow_intent m) a with
          | some (q,via) =>
              if clear_of (borrow_intent m) q seen then
                match load M q with
                | some v =>
                    if shapeEq (shape v) t
                    then some (M, emptyCells t, some (lendGrant m q via), (m,q) :: seen) else none
                | none => none
              else none
          | none => none
      | none => none
  | _, _ => none

def prepare (I : Layout) (C : Scope) :
    Store → loans → Formals → List Argument →
      Option (Store × Store × List (Option Grant))
  | M, _, [], [] => some (M,[],[])
  | M, seen, p :: ps, a :: as =>
      match nextArgument I C M seen p a with
      | some (N,c,g,seen') =>
          match prepare I C N seen' ps as with
          | some (K,cs,gs) => some (K, c :: cs, g :: gs)
          | none => none
      | none => none
  | _, _, _, _ => none

inductive Kont where
  | stop
  | next (s : Statement) (k : Kont)
  | endScope (outer : Scope) (k : Kont)
  | endBody (r : Tail)

inductive Consumer where
  | discard (k : Kont)
  | toPlace (a : access) (k : Kont)
  | choose (yes no : Statement) (k : Kont)
  | repeatLoop (test : Expression) (s : Statement) (k : Kont)
  | toCaller
  | chooseReturn (yes no : Tail)

inductive Control where
  | run (s : Statement) (k : Kont)
  | compute (e : Expression) (u : Consumer)
  | deliver (v : Value) (u : Consumer)
  | finish (r : Tail)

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

def enter (T : Table) (M : Store) (I : Layout) (C : Scope) (f : Nat) (args : List Argument)
    (dst : Definition → List (Option Grant) → Option Destination)
    (k : List Frame) : Outcome :=
  match T[f]? with
  | none => .wrong
  | some d =>
      match prepare I C M [] d.parameters args with
      | none => .wrong
      | some (N,slots,gs) =>
          match dst d gs with
          | none => .wrong
          | some dst' =>
              .more (.running T (N ++ slots ++ d.locals.map emptyCells)
                (calleeLayout N.length d) (calleeScope C gs)
                (.run d.body (.endBody d.final)) (⟨I, C, dst'⟩ :: k))

def doOwnedCall (u : Consumer) (d : Definition) (_ : List (Option Grant)) :
    Option Destination :=
  match d.returns with
  | .owned _ => some (.value u)
  | _ => none

def doViewCall (s : Statement) (k : Kont) (d : Definition) (gs : List (Option Grant)) :
    Option Destination :=
  match d.returns with
  | .view _ _ _ => some (.view d gs s k)
  | _ => none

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
      | .refCall f args s => enter T M J C f args (doViewCall s k) stack
    | .compute e u =>
      match e with
      | .atom e =>
        match atomEval J C M e with
        | some (v,N) => go N C (.deliver v u)
        | none => .wrong
      | .call f args => enter T M J C f args (doOwnedCall u) stack
    | .deliver v u =>
      match u with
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

end Core1
