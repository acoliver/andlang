import Std

namespace RefLoanFlowDelta

/-- Field-only reference model. The caller supplies a successful
    owned-storage-prefix check; this is not the compiler's IR. -/
structure Place where
  root : Nat
  fields : List Nat
  deriving DecidableEq, Repr

structure Loan where
  place : Place
  exact : Bool
  deriving DecidableEq, Repr

def project (l : Loan) (rest : List Nat) (owned whole : Bool) : Loan :=
  if l.exact && owned then ⟨⟨l.place.root, l.place.fields ++ rest⟩, whole⟩
  else ⟨l.place, false⟩

def covers (outer inner : Place) : Prop :=
  outer.root = inner.root ∧ ∃ suffix, inner.fields = outer.fields ++ suffix

def widen (l : Loan) : Loan := ⟨l.place, false⟩

/-- At a single normalized place, none means absent and some false means
    the place is known but the exact target is not. -/
def mergeFlag : Option Bool → Option Bool → Option Bool
  | none, b => b
  | a, none => a
  | some a, some b => some (a && b)

abbrev Loans := Place → Option Bool
abbrev Store := Nat → Loans

def joinStore (a b : Store) : Store :=
  fun id p => mergeFlag (a id p) (b id p)

def assign (old : Store) (id : Nat) (value : Loans) : Store :=
  fun k p => if k = id then value p else old k p

def extendStore (old : Store) (id : Nat) (value : Loans) : Store :=
  fun k p => if k = id then mergeFlag (old k p) (value p) else old k p

def joinPaths : Option Store → Option Store → Option Store
  | none, b => b
  | a, none => a
  | some a, some b => some (joinStore a b)

theorem exact_chain (root : Nat) (path a b : List Nat) :
    project (project ⟨⟨root, path⟩, true⟩ a true true) b true true =
    ⟨⟨root, path ++ (a ++ b)⟩, true⟩ := by
  simp [project, List.append_assoc]

theorem opaque_stays_outer (p : Place) (rest : List Nat) (owned whole : Bool) :
    project ⟨p, false⟩ rest owned whole = ⟨p, false⟩ := by
  simp [project]

theorem invalid_projection_keeps_outer (p : Place) (rest : List Nat) (whole : Bool) :
    project ⟨p, true⟩ rest false whole = ⟨p, false⟩ := by
  simp [project]

theorem partial_projection_is_inexact (p : Place) (rest : List Nat) :
    (project ⟨p, true⟩ rest true false).exact = false := rfl

theorem widen_covers_extension (p : Place) (e : Bool) (rest : List Nat) :
    covers (widen ⟨p, e⟩).place ⟨p.root, p.fields ++ rest⟩ ∧
    (widen ⟨p, e⟩).exact = false := by
  exact ⟨⟨rfl, ⟨rest, rfl⟩⟩, rfl⟩

theorem joined_presence (a b : Option Bool) :
    mergeFlag a b ≠ none ↔ a ≠ none ∨ b ≠ none := by
  cases a <;> cases b <;> simp [mergeFlag]

theorem joined_any_opaque_left (b : Option Bool) :
    mergeFlag (some false) b = some false := by
  cases b <;> simp [mergeFlag]

theorem joined_any_opaque_right (a : Option Bool) :
    mergeFlag a (some false) = some false := by
  cases a <;> simp [mergeFlag]

theorem assign_replaces (old : Store) (id : Nat) (value : Loans) (p : Place) :
    assign old id value id p = value p := by
  simp [assign]

theorem assign_other_unchanged (old : Store) (id other : Nat) (value : Loans)
    (p : Place) (h : other ≠ id) :
    assign old id value other p = old other p := by
  simp [assign, h]

theorem extend_keeps_old (old : Store) (id : Nat) (value : Loans) (p : Place)
    (h : old id p ≠ none) :
    extendStore old id value id p ≠ none := by
  simpa [extendStore, joined_presence] using (Or.inl h : old id p ≠ none ∨ value p ≠ none)

theorem join_keeps_either (a b : Store) (id : Nat) (p : Place) :
    joinStore a b id p ≠ none ↔ a id p ≠ none ∨ b id p ≠ none :=
  joined_presence (a id p) (b id p)

theorem unreachable_left (b : Option Store) : joinPaths none b = b := by
  cases b <;> rfl

theorem unreachable_right (a : Option Store) : joinPaths a none = a := by
  cases a <;> rfl

end RefLoanFlowDelta
