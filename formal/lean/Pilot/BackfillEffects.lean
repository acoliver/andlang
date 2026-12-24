import Pilot.BackfillCore2Soundness
import Pilot.BackfillPanics

/- Effects.v: the decoder supplies the operations and their continuations.
   Suspended callers occupy a prefix of the same flat store. -/
set_option autoImplicit false

namespace Core0.Effects
open Pilot.Memory Pilot.Ownership

universe u
open Core1 (Layout Grant handed returnLive selector validOrigin paramFact)
open Core2 (Scope Definition atomEval assignValue liveInputs returnScope atomType writeType
  inputsOk entryFacts)

inductive Effect (K : Sort u) where
  | bad
  | next (k : K)
  | readAtom (i : Layout) (c : Scope) (e : Expr) (k : Value → K)
  | write (i : Layout) (c : Scope) (a : access) (v : Value) (k : K)
  | retire (p : place) (k : K)
  | shapeOf (p : place) (k : Ty → K)
  | ready (p : place) (k : K)
  | reserve (c : Scope) (d : Definition) (gs : List (Option Grant)) (k : K)
  | push (c : Scope) (d : Definition) (gs : List (Option Grant)) (slots : Store) (k : Nat → K)
  | pop (base : Nat) (k : K)
  | project (base : Nat) (c : Scope) (d : Definition) (gs : List (Option Grant))
      (n : Nat) (fs : path) (k : Scope → K)
  | emit (e : Destruction.Event) (k : K)
  | panic (why : Panics.Reason)
  | finish (v : Value)

abbrev Trace := List Destruction.Event

inductive Outcome (K : Sort u) : Type (u + 1) where
  | wrong
  | more (M : Store) (log : Trace) (k : K)
  | aborted (why : Panics.Reason) (M : Store) (log : Trace)
  | done (v : Value) (M : Store) (log : Trace)

def clearSlot (M : Store) (p : place) : Option Store :=
  match get M p with
  | some x => put M p (emptyCells (shape x))
  | none => none

def clearFacts (F : Facts) (p : place) : Option Facts :=
  match get F p with
  | some x => put F p (mark false (shape x))
  | none => none

variable {K : Sort u}

def execute (fails : Nat → Bool) (op : Effect K) (M : Store) (log : Trace) : Outcome K :=
  match op with
  | .bad => .wrong
  | .next k => .more M log k
  | .readAtom i c e k =>
    match atomEval i c M e with
    | some (v,N) => .more N log (k v)
    | none => .wrong
  | .write i c a v k =>
    match assignValue i c M a v with
    | some N => .more N log k
    | none => .wrong
  | .retire p k =>
    match clearSlot M p with
    | some N => .more N log k
    | none => .wrong
  | .shapeOf p k =>
    match get M p with
    | some v => .more M log (k (shape v))
    | none => .wrong
  | .ready p k =>
    match load M p with
    | some _ => .more M log k
    | none => .wrong
  | .reserve _ d gs k =>
    if liveInputs M gs d.parameters 0 then .more M log k else .wrong
  | .push _ d gs slots k =>
    if liveInputs M gs d.parameters 0 then
      .more (M ++ (slots ++ d.locals.map emptyCells)) log (k M.length)
    else .wrong
  | .pop b k => .more (M.take b) log k
  | .project b c d gs n fs k =>
    let N := M.take b
    match handed d.parameters d.returns n with
    | none => .wrong
    | some (m,t,o) =>
      if returnLive N gs n fs t then
        match returnScope c gs d.parameters m o n fs with
        | some D => .more N log (k D)
        | none => .wrong
      else .wrong
  | .emit e k =>
    let l := log ++ [e]
    match e with
    | .user n => if fails n then .aborted (.hookPanic n) M l else .more M l k
    | _ => .more M l k
  | .panic r => .aborted r M log
  | .finish v => .done v M log

def checks (post : Value → Facts → Prop) (inv : K → Facts → Prop) (op : Effect K) (F : Facts) : Prop :=
  match op with
  | .bad => False
  | .next k => inv k F
  | .readAtom i c e k =>
    ∃ P A t B, F = P ++ A ∧ i.bottom = P.length ∧ atomType i c P A e t B ∧
      ∀ v, shape v = t → (match e with | .lit x => v = x | _ => True) → inv (k v) (P ++ B)
  | .write i c a v k =>
    ∃ P A B, F = P ++ A ∧ i.bottom = P.length ∧ writeType i c P A a (shape v) B ∧
      inv k (P ++ B)
  | .retire p k => ∃ G, clearFacts F p = some G ∧ inv k G
  | .shapeOf p k => ∃ t, get F p = some t ∧ inv (k (shape t)) F
  | .ready p k => available F p ∧ inv k F
  | .reserve c d gs k => inputsOk F c d gs ∧ inv k F
  | .push c d gs slots k =>
    inputsOk F c d gs ∧ validOrigin d.parameters d.returns ∧
      Matches (d.parameters.map paramFact) slots ∧ inv (k F.length) (F ++ entryFacts d)
  | .pop b k => b ≤ F.length ∧ inv k (F.take b)
  | .project b c d gs n fs k =>
    b ≤ F.length ∧ inputsOk (F.take b) c d gs ∧
    match handed d.parameters d.returns n with
    | none => False
    | some (m,t,o) =>
      selector d.parameters m t o n fs ∧
      ∃ D, returnScope c gs d.parameters m o n fs = some D ∧ inv (k D) (F.take b)
  | .emit _ k => inv k F
  | .panic r => Panics.defined r
  | .finish v => post v F

def typed (inv : K → Facts → Prop) (k : K) (M : Store) : Prop := ∃ F, Matches F M ∧ inv k F

def safe (post : Value → Facts → Prop) (inv : K → Facts → Prop) : Outcome K → Prop
  | .wrong => False
  | .more M _ k => typed inv k M
  | .aborted r _ _ => Panics.defined r
  | .done v M _ => ∃ F, Matches F M ∧ post v F

def closed (post : Value → Facts → Prop) (inv : K → Facts → Prop) (decode : K → Effect K) : Prop :=
  ∀ k F, inv k F → checks post inv (decode k) F

def observe (fails : Nat → Bool) (decode : K → Effect K) : Nat → K → Store → Trace → Option (Outcome K)
  | 0, _, _, _ => none
  | n+1, k, M, log =>
    match execute fails (decode k) M log with
    | .more N l j => observe fails decode n j N l
    | terminal => some terminal

/- Only this sufficient invariant uses a bound. -/
def pre (post : Value → Facts → Prop) (decode : K → Effect K) : Nat → K → Facts → Prop
  | 0, _, _ => False
  | n+1, k, F => checks post (pre post decode n) (decode k) F

def finite (post : Value → Facts → Prop) (decode : K → Effect K) (k : K) (F : Facts) : Prop :=
  ∃ n, pre post decode n k F

inductive Reaches (decode : K → Effect K) (fails : Nat → Bool) :
    K → Store → Trace → K → Store → Trace → Prop where
  | here (k M l) : Reaches decode fails k M l k M l
  | step (k M l j N t r P u) : execute fails (decode k) M l = .more N t j →
      Reaches decode fails j N t r P u → Reaches decode fails k M l r P u

end Core0.Effects
