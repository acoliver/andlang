import Pilot.BackfillCallGraphDecoder

set_option autoImplicit false

namespace Core0.Lifetime
open Pilot.Memory Pilot.Ownership CallGraph
open Effects (Effect Trace execute)
open Destruction (Cell Binding Event legal)

structure Layout where
  leaf : place → Nat
  hook : place → Option Nat

def child (p : place) (f : field) : place := (p.1, p.2 ++ [f])

def pair (h : Option Nat) : Cell → Cell → Cell
  | .absent, .absent => .absent
  | a, b => .pair h a b

def project (L : Layout) (p : place) : Tree Option → Cell
  | .int none | .unit none => .absent
  | .int (some _) | .unit (some _) => .leaf (L.leaf p)
  | .record a b => pair (L.hook p) (project L (child p .Fst) a) (project L (child p .Snd) b)

def old (L : Layout) (M : Store) (p : place) : Cell :=
  match get M p with
  | some x => project L p x
  | none => .absent

def bindings (L : Layout) (base : Nat) : Store → List Binding
  | [] => []
  | x :: xs =>
    let tail := bindings L (base + 1) xs
    match project L (base, []) x with
    | .absent => tail
    | cell => (base, cell) :: tail

-- Reject a descendant move at any hooked ancestor, even if it would empty the record.
def movable (L : Layout) (p : place) : path → Bool
  | [] => true
  | f :: fs => match L.hook p with
    | none => movable L (child p f) fs
    | some _ => false

inductive Request where
  | plain
  | moving (p : place)
  | replacing (p : place)
  | leaving (p : place)
  | popping (base : Nat)

def requestOf : Effect Control → Request
  | .readAtom i _ (.move p) _ => .moving (Core1.localPlace i p)
  | .write i c a _ _ => match Core2.authorize i c .Change a with
    | some (p, _) => .replacing p
    | none => .plain
  | .retire p _ => .leaving p
  | .pop b _ | .project b _ _ _ _ _ _ => .popping b
  | .finish _ => .popping 0
  | _ => .plain

def departing (L : Layout) (M : Store) (b : Nat) := bindings L b (M.drop b)

def permitted (L : Layout) (M : Store) : Request → Prop
  | .plain => True
  | .moving (x, fs) => movable L (x, []) fs = true
  | .replacing p | .leaving p => legal (old L M p) = true
  | .popping b => ∀ item ∈ departing L M b, legal item.2 = true

def expected (L : Layout) (M : Store) : Request → Trace
  | .plain | .moving _ => []
  | .replacing p => .evaluated :: (Destruction.order (old L M p) ++ [.install])
  | .leaving p => Destruction.order (old L M p) ++ [.retire p.1]
  | .popping b => Destruction.expected (departing L M b)

def plan (L : Layout) (M : Store) : Request → Option Trace
  | .plain => some []
  | .moving (x, fs) => if movable L (x, []) fs then some [] else none
  | .replacing p =>
    let x := old L M p
    if legal x then
      (Destruction.execute (Destruction.nodes x) [.visit x]).map
        (fun es => .evaluated :: (es ++ [.install]))
    else none
  | .leaving p =>
    let x := old L M p
    let tasks := Destruction.schedule [(p.1, x)]
    if legal x then Destruction.execute (Destruction.cost tasks) tasks else none
  | .popping b =>
    let bs := departing L M b
    let tasks := Destruction.schedule bs
    if bs.all (fun item => legal item.2) then Destruction.execute (Destruction.cost tasks) tasks
    else none

def failing (fails : Nat → Bool) : Event → Option Nat
  | .user n => if fails n then some n else none
  | _ => none

def drain (fails : Nat → Bool) (M : Store) (log : Trace) (es : Trace)
    (commit : Trace → Effects.Outcome Control) : Effects.Outcome Control :=
  match es with
  | [] => commit log
  | e :: rest =>
    let next := log ++ [e]
    match failing fails e with
    | some n => .aborted (.hookPanic n) M next
    | none => drain fails M next rest commit

-- Validate the operation before running hooks. A hook failure keeps the pre-commit store.
def advance (L : Layout) (fails : Nat → Bool) (g : Program) (k : Control) (M : Store) (log : Trace) :=
  let op := decode g k
  match plan L M (requestOf op) with
  | none => Effects.Outcome.wrong
  | some es => match execute fails op M log with
    | .wrong => .wrong
    | _ => drain fails M log es (execute fails op M)

def closed (L : Layout) (g : Program) (post : Value → Facts → Prop) (inv : Control → Facts → Prop) :=
  Effects.closed post inv (decode g) ∧
    ∀ k F, inv k F → ∀ M, Matches F M → permitted L M (requestOf (decode g k))

def observe (fuel : Nat) (L : Layout) (fails : Nat → Bool) (g : Program) (k : Control)
    (M : Store) (log : Trace) : Option (Effects.Outcome Control) :=
  match fuel with
  | 0 => none
  | n + 1 => match advance L fails g k M log with
    | .more N t j => observe n L fails g j N t
    | out => some out

def plain (ids : place → Nat) : Layout := ⟨ids, fun _ => none⟩

def pre (n : Nat) (L : Layout) (g : Program) (post : Value → Facts → Prop) (k : Control)
    (F : Facts) : Prop :=
  match n with
  | 0 => False
  | m + 1 => (∀ M, Matches F M → permitted L M (requestOf (decode g k))) ∧
      Effects.checks post (pre m L g post) (decode g k) F

def finite (L : Layout) (g : Program) (post : Value → Facts → Prop) (k : Control) (F : Facts) :=
  ∃ n, pre n L g post k F

end Core0.Lifetime
