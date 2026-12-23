import Std

namespace D028
universe u v
namespace Finite
structure Clause (X : Type u) (Y : Type v) where
  guard : X → Bool
  permits : X → Y → Bool

variable {X : Type u} {Y : Type v} (xs : List X) (ys : List Y) (req adm : X → Bool)
  (law : X → Y → Bool) (rs : List (Clause X Y))

def active (x : X) := rs.any fun c => c.guard x
def allows (x : X) (y : Y) := rs.all fun c => !c.guard x || c.permits x y
def inhabited := xs.any req
def dead (c : Clause X Y) := !(xs.any fun x => req x && adm x && c.guard x)
def soundAt (x : X) :=
  adm x && active rs x && ys.any (allows rs x) &&
    ys.all fun y => !allows rs x y || law x y
def adequate := inhabited xs req && xs.all fun x => !req x || soundAt ys adm law rs x
def meaning :=
  (∃ x ∈ xs, req x = true) ∧ ∀ x ∈ xs, req x = true →
    adm x = true ∧ (∃ c ∈ rs, c.guard x = true) ∧
    (∃ y ∈ ys, allows rs x y = true) ∧
    ∀ y ∈ ys, allows rs x y = true → law x y = true

theorem implication (a b : Bool) : (!a || b) = true ↔ (a = true → b = true) := by
  cases a <;> cases b <;> decide

theorem exactCheck : adequate xs ys req adm law rs = true ↔ meaning xs ys req adm law rs := by
  simp only [adequate, meaning, inhabited, soundAt, active, Bool.and_eq_true, implication,
    List.any_eq_true, List.all_eq_true, and_assoc]

inductive Finding (X : Type u) (Y : Type v) where
  | excluded (x : X)
  | missingCase (x : X)
  | noOutcome (x : X)
  | forbidden (x : X) (y : Y)
  deriving DecidableEq
open Finding

def diagnose (x : X) : List (Finding X Y) :=
  if req x then
    if adm x then
      if active rs x then
        if ys.any (allows rs x) then
          (ys.filter fun y => allows rs x y && !law x y).map (forbidden x)
        else [noOutcome x]
      else [missingCase x]
    else [excluded x]
  else []

theorem forbiddenExact (x : X) (y : Y) :
    forbidden x y ∈ diagnose ys req adm law rs x ↔
    req x = true ∧ adm x = true ∧ active rs x = true ∧
    y ∈ ys ∧ allows rs x y = true ∧ law x y = false := by
  unfold diagnose
  split <;> simp_all
  split <;> simp_all
  split <;> simp_all
  split
  · simp [List.mem_map, List.mem_filter]
  · rename_i h
    simp
    intro hy ha
    exact (h ⟨y, hy, ha⟩).elim

theorem cleanAt (x : X) :
    diagnose ys req adm law rs x = [] ↔ (req x = true → soundAt ys adm law rs x = true) := by
  unfold diagnose soundAt
  cases req x <;> cases adm x <;> cases active rs x <;> cases ys.any (allows rs x) <;>
    simp [List.filter_eq_nil, List.all_eq_true, implication]
  apply forall_congr'; intro y; apply forall_congr'; intro _
  cases allows rs x y <;> cases law x y <;> decide

theorem cleanExact : adequate xs ys req adm law rs = true ↔
    inhabited xs req = true ∧ ∀ x ∈ xs, diagnose ys req adm law rs x = [] := by
  simp only [adequate, Bool.and_eq_true, List.all_eq_true, implication, cleanAt]

namespace Boundary
def both := [false, true]
def allB (_ : Bool) := true
def noneB (_ : Bool) := false
def right : Clause Bool Bool := ⟨allB, (· == ·)⟩
def yes : Clause Bool Bool := ⟨id, fun _ y => y⟩
def no : Clause Bool Bool := ⟨Bool.not, fun _ => Bool.not⟩
def wrong : Clause Bool Bool := ⟨id, fun _ => Bool.not⟩
def loose : Clause Bool Bool := ⟨allB, fun _ _ => true⟩
def report := diagnose both allB allB (· == ·)
def valid := adequate both both allB allB (· == ·)

theorem controls :
    valid [yes,no] = true ∧ report [yes,no,wrong] true = [noOutcome true] ∧
    valid [yes,no,right] = true ∧
    adequate both both Bool.not allB (· == ·) [right,wrong] = true ∧
    dead both Bool.not allB wrong = true ∧ report [yes] false = [missingCase false] ∧
    diagnose both allB id (· == ·) [right] false = [excluded false] ∧
    adequate both both noneB allB (· == ·) [right] = false ∧ dead both allB Bool.not yes = true ∧
    report [loose] true = [forbidden true false] ∧ report [wrong] true = [forbidden true false] ∧
    adequate both [] allB allB (· == ·) [right] = false ∧
    adequate both both allB allB (fun _ _ => true) [loose] = true := by decide
end Boundary
end Finite

namespace Debit
inductive Outcome where
  | paid (after : Nat)
  | nsf (after : Nat)
  deriving DecidableEq
open Outcome

def requirement (b w f : Nat) (r : Outcome) :=
  (w + f ≤ b ∧ r = paid (b - (w + f))) ∨ (b < w + f ∧ r = nsf b)
def body (b w f : Nat) :=
  if w ≤ b then if f ≤ b - w then paid (b - w - f) else nsf b else nsf b
def weak (b : Nat) : Outcome → Prop
  | paid n => n < b
  | nsf n => n = b
def contract (b w f : Nat) : Outcome → Prop
  | paid n => w ≤ b ∧ f ≤ b - w ∧ n = b - w - f
  | nsf n => (b < w ∨ b - w < f) ∧ n = b

theorem implementation (b w f : Nat) : contract b w f (body b w f) := by
  unfold body
  split <;> try split
  all_goals simp [contract] <;> omega

theorem refinement (b w f : Nat) (r : Outcome) : contract b w f r ↔ requirement b w f r := by
  cases r <;> simp [contract,requirement] <;> omega

theorem goodBodyWeakSummary (b w f : Nat) (h : 0 < w) : weak b (body b w f) := by
  unfold body
  split <;> try split
  all_goals simp [weak] <;> omega

theorem unique (b w f : Nat) (x y : Outcome) (hx : contract b w f x) (hy : contract b w f y) :
    x = y := by
  rw [refinement] at hx hy
  rcases hx with ⟨_,rfl⟩ | ⟨_,rfl⟩ <;> rcases hy with ⟨_,rfl⟩ | ⟨_,rfl⟩ <;> first | rfl | omega

def tag : Outcome → Bool
  | paid _ => true
  | nsf _ => false

theorem controls : weak 100 (paid 68) ∧ weak 100 (paid 70) ∧
    requirement 100 30 2 (paid 68) ∧ ¬requirement 100 30 2 (paid 70) ∧
    ¬requirement 31 30 2 (nsf 0) ∧ 100 - 2 < 100 ∧ ¬requirement 100 30 2 (paid 98) ∧
    tag (paid 70) = tag (body 100 30 2) := by
  simp only [weak, requirement]; decide

def Goal := ∀ b w f, requirement b w f (body b w f)
theorem direct : Goal := fun b w f => (refinement b w f _).mp (implementation b w f)
theorem alternate : Goal := by
  intro b w f
  unfold body
  split <;> try split
  all_goals simp [requirement]; omega

theorem tagOnly (b w f : Nat) : tag (body b w f) = tag (body b w f) := rfl
theorem successOnly (b w f : Nat) (_ : w + f ≤ b) : requirement b w f (body b w f) := direct b w f
end Debit

namespace Lease
inductive State where
  | idle | held (epoch : Nat) | exported (epoch : Nat)
  deriving DecidableEq
inductive Event where
  | acquire (epoch : Nat) | acquireError | read (epoch : Nat) | closeError (epoch : Nat)
  | close (epoch : Nat) | transfer (epoch : Nat) | receive (epoch : Nat)
open State Event

def step : State → Event → Option State
  | idle, acquire n => some (held n)
  | idle, acquireError => some idle
  | held n, Event.read k | held n, closeError k => if n = k then some (held n) else none
  | held n, close k => if n = k then some idle else none
  | held n, transfer k => if n = k then some (exported n) else none
  | exported n, receive k => if n = k then some (held n) else none
  | _, _ => none

def replay (s : State) : List Event → Option State
  | [] => some s
  | e :: rest => (step s e).bind fun t => replay t rest

def settled (xs : List Event) := replay idle xs = some idle
def leaks := [acquire 1,read 1,closeError 1]
def handoff := leaks ++ [transfer 1]
theorem controls :
    settled [acquireError] ∧ ¬settled leaks ∧ replay idle handoff = some (exported 1) ∧
    ¬settled handoff ∧ settled (handoff ++ [receive 1,close 1]) ∧
    replay idle (handoff ++ [receive 2,close 2]) = none ∧
    replay idle [acquire 1,close 1,close 1] = none ∧ replay idle [acquire 1,close 2] = none ∧
    replay idle [acquire 1,close 1,acquire 2,read 1,close 2] = none ∧
    settled [acquire 1,close 1,acquire 2,read 2,close 2] := by
  unfold settled
  decide

theorem sameResult :
    let a := (Debit.Outcome.paid 68,[acquire 1,read 1,close 1])
    let b := (Debit.Outcome.paid 68,[acquire 1,close 1,read 1])
    a.1 = b.1 ∧ settled a.2 ∧ ¬settled b.2 := by
  unfold settled
  decide

abbrev Driver := Nat → Bool × State
def releases (d : Driver) := ∀ n, (d n).1 = true → (d n).2 = idle
def afterSuccess (d : Driver) (n : Nat) :=
  if (d n).1 then replay (d n).2 [acquire (n+1),read (n+1),close (n+1)] else none

theorem conditional (d : Driver) (r : releases d) (n : Nat) (ok : (d n).1 = true) :
    afterSuccess d n = some idle := by
  simp [afterSuccess, ok, r n ok, replay, step, Option.bind]

theorem lyingDriver : ∃ d : Driver, (d 1).1 = true ∧ afterSuccess d 1 = none :=
  ⟨fun n => (true, held n), rfl, rfl⟩
end Lease

namespace Caller
def prime (n : Nat) := 2 ≤ n ∧ ∀ a b : Nat, n = a*b → a = 1 ∨ b = 1
def inRange (n : Nat) := 2 ≤ n ∧ n ≤ 10
theorem filtered (n : Nat) (h : inRange n) (p : ∀ a b, n = a*b → a = 1 ∨ b = 1) :
    prime n := ⟨h.1,p⟩
theorem gap : inRange 9 ∧ ¬prime 9 ∧ ¬prime 1 := by
  refine ⟨⟨by decide,by decide⟩,fun h => ?_, fun h => (by have := h.1; omega)⟩
  have := h.2 3 3 rfl
  omega
end Caller

namespace Interleaving
inductive Op where | readA | readB | writeA | writeB
open Op
def step (s : Nat × Nat × Nat) (op : Op) :=
  let (balance,a,b) := s
  match op with
  | readA => (balance,balance,b)
  | readB => (balance,a,balance)
  | writeA => (a-1,a,b)
  | writeB => (b-1,a,b)
def final (xs : List Op) := (xs.foldl step (10,0,0)).1
theorem controls : final [readA,readB,writeA,writeB] = 9 ∧
    final [readA,writeA,readB,writeB] = 8 ∧ final [readB,writeB,readA,writeA] = 8 := by decide
theorem cyclicOrder : ¬∃ a b : Nat, a < b ∧ b < a := by omega
end Interleaving
end D028
