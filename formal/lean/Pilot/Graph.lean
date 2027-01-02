import Pilot.Move

namespace Pilot.Ownership.Graph
open field mode

/- A small vertical slice of the Gate 1 argument. There is one owned
   record, fixed ambient loans, conditional successors and explicit exits.
   An edge may return to an earlier PC. No trust in the table producer. -/
inductive Node where
  | move (p : path) (next : Nat)
  | branch (yes no : Nat)
  | stop

abbrev Program := Nat → Option Node
abbrev Row := Nat × Fact
abbrev Table := List Row

def checkRow (code : Program) (ls : loans) (rows : Table) (r : Row) : Bool :=
  match code r.1 with
  | none => false
  | some .stop => true
  | some (.branch x y) => rows.contains (x,r.2) && rows.contains (y,r.2)
  | some (.move p next) =>
    match Fact.takeAt ls 0 r.2 p with
    | none => false
    | some u => rows.contains (next,u)

def validate (code : Program) (ls : loans) (start : Row) (rows : Table) :=
  rows.contains start && rows.all (checkRow code ls rows)

-- A separate relational semantics. Its move rule uses no Boolean transfer.
inductive Step (code : Program) (ls : loans) : Row → Row → Prop
  | yes {pc t x y} : code pc = some (.branch x y) → Step code ls (pc,t) (x,t)
  | no {pc t x y} : code pc = some (.branch x y) → Step code ls (pc,t) (y,t)
  | move {pc t p next old u} : code pc = some (.move p next) →
      clear_of .Change (0,p) ls = true → t.get p = some old →
      old.allPresent → t.put p (old.mark false) = some u → Step code ls (pc,t) (next,u)

inductive Reach (code : Program) (ls : loans) (start : Row) : Row → Prop
  | entry : Reach code ls start start
  | step {r s} : Reach code ls start r → Step code ls r s → Reach code ls start s

variable {code : Program} {ls : loans} {rows : Table} {start r s : Row}

theorem closed (ok : checkRow code ls rows r = true) (edge : Step code ls r s) :
    s ∈ rows := by
  cases edge with
  | yes h => exact (show _ ∧ _ from by simpa [checkRow,h] using ok).1
  | no h => exact (show _ ∧ _ from by simpa [checkRow,h] using ok).2
  | move h hc hg hr hp =>
    simpa [checkRow,h,Fact.takeAt,hc,hg,(Fact.readySpec _).mpr hr,hp] using ok

theorem progress (ok : checkRow code ls rows r = true) :
    code r.1 = some .stop ∨ ∃ s, Step code ls r s := by
  obtain ⟨pc,t⟩ := r
  cases h : code pc with
  | none => simp [checkRow,h] at ok
  | some op =>
    cases op with
    | stop => exact .inl rfl
    | branch x y => exact .inr ⟨_, .yes h⟩
    | move p next =>
      cases hc : clear_of .Change (0,p) ls <;> simp [checkRow,h,Fact.takeAt,hc] at ok
      cases hg : t.get p with
      | none => simp [hg] at ok
      | some old =>
        cases hr : old.ready <;> simp [hg,hr] at ok
        cases hp : t.put p (old.mark false) with
        | none => simp [hp] at ok
        | some u => exact .inr ⟨_, .move h hc hg ((Fact.readySpec _).mp hr) hp⟩

theorem certified (ok : validate code ls start rows = true)
    (pathTo : Reach code ls start r) :
    r ∈ rows ∧ (code r.1 = some .stop ∨ ∃ s, Step code ls r s) := by
  simp [validate, List.all_eq_true] at ok
  have covered : r ∈ rows := by
    induction pathTo with
    | entry => exact ok.1
    | step _ edge ih => exact closed (ok.2 _ ih) edge
  exact ⟨covered, progress (ok.2 r covered)⟩

def diamond : Program
  | 0 => some (.branch 1 2)
  | 1 => some (.move [Fst] 3)
  | 2 => some (.move [Snd] 3)
  | 3 => some .stop
  | _ => none

def both : Fact := .pair (.int true) (.unit true)
def first : Fact := .pair (.int false) (.unit true)
def second : Fact := .pair (.int true) (.unit false)
def rowsAtJoin : Table := [(0,both),(1,both),(2,both),(3,first),(3,second)]

theorem diamondControls :
    validate diamond [] (0,both) rowsAtJoin = true ∧
    validate diamond [] (0,both) (rowsAtJoin.take 4) = false ∧
    validate diamond [(Shared,(0,[]))] (0,both) rowsAtJoin = false ∧
    validate (fun _ => some (.branch 0 0)) [] (0,both) [(0,both)] = true := by decide

-- A malicious producer cannot repair the second move by changing evidence.
def twice : Program
  | 0 => some (.move [Fst] 1)
  | 1 => some (.move [Fst] 2)
  | _ => some .stop

theorem noTable (rs : Table) : validate twice [] (0,both) rs = false := by
  apply Bool.eq_false_iff.mpr
  intro accepted
  have h : Step twice [] (0,both) (1,first) :=
    .move (p := [Fst]) (old := .int true) rfl rfl rfl rfl rfl
  have bad := (certified accepted (.step .entry h)).1
  simp [validate, List.all_eq_true] at accepted
  have next := accepted.2 (1,first) bad
  change false = true at next
  contradiction
end Pilot.Ownership.Graph
