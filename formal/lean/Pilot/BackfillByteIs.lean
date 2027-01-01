import Pilot.Lexer

namespace Pilot.Historical
open Outcome

def usize64 (n : Nat) : Prop := n < limit

def wellFormed (s : List Nat) (i b : Nat) : Prop :=
  usize64 s.length ∧ usize64 i ∧ b < 256 ∧ ∀ x ∈ s, x < 256

def bodyCorrect (body helper : Code) : Prop :=
  ∀ c s i b, wellFormed s i b →
    (∀ n, body_run n c body helper s i b = timeout ∨
      body_run n c body helper s i b = returned (matchesByte s i b)) ∧
    (∀ n, body.blocks.length + helper.blocks.length ≤ n →
      body_run n c body helper s i b = returned (matchesByte s i b))

def predicateExact (helper : Code) : Prop :=
  ∀ c s i b r, wellFormed s i b →
    (∀ n, predicate_run n c helper s i b r = timeout ∨
      predicate_run n c helper s i b r = returned (r == matchesByte s i b)) ∧
    (∀ n, helper.blocks.length ≤ n →
      predicate_run n c helper s i b r = returned (r == matchesByte s i b))

def predicateDetermined (helper : Code) : Prop :=
  ∀ s i b r t c d m n, wellFormed s i b →
    predicate_run m c helper s i b r = returned true →
    predicate_run n d helper s i b t = returned true → r = t

def ensuresOnReturn (body helper : Code) : Prop :=
  ∀ c s i b n r, wellFormed s i b → body_run n c body helper s i b = returned r →
    predicate_run helper.blocks.length c helper s i b r = returned true

-- Bind the historical goals to the actual Port.lean exports.
abbrev byteIs := byte_is
abbrev byteClause := byte_is_ensures_0
def byteBodyGoal := bodyCorrect byteIs byteClause
def bytePredicateGoal := predicateExact byteClause
def byteAdequacyGoal := predicateDetermined byteClause
def byteEnsuresGoal := ensuresOnReturn byteIs byteClause

theorem byteIsPredicate : bytePredicateGoal := by
  intro c s i b r _
  refine ⟨clauseAll s i b r c, ?_⟩
  intro n enough
  change 3 ≤ n at enough
  obtain ⟨k, rfl⟩ := Nat.exists_eq_add_of_le enough
  rw [Nat.add_comm 3]
  exact exactClause s i b r c k

theorem byteIsBody : byteBodyGoal := by
  intro c s i b _
  refine ⟨bodyAll s i b c, ?_⟩
  intro n enough
  have bound : 9 ≤ byteIs.blocks.length + byteClause.blocks.length := by decide
  obtain ⟨k, rfl⟩ := Nat.exists_eq_add_of_le (Nat.le_trans bound enough)
  rw [Nat.add_comm 9]
  exact bodyExact s i b c k

theorem byteIsAdequate : byteAdequacyGoal :=
  fun s i b r t c d m n _ => determination s i b r t c d m n

theorem byteIsEnsures : byteEnsuresGoal :=
  fun c s i b n r _ => Pilot.ensuresOnReturn s i b c r n

theorem byteIsEvidence : byteBodyGoal ∧ bytePredicateGoal ∧ byteAdequacyGoal ∧ byteEnsuresGoal :=
  ⟨byteIsBody, byteIsPredicate, byteIsAdequate, byteIsEnsures⟩

end Pilot.Historical
