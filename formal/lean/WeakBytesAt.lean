import Pilot.BackfillBytesAt

namespace Pilot.WeakBytesAt
open Historical Outcome
set_option maxRecDepth 8192
set_option maxHeartbeats 3000000

-- Port.lean output for the weak clause. The parent and callee match Pilot.Generated.
def bytes_at_ensures_0 : Code :=
  Code.mk [0, 1, 2, 3] 6 17 0 [
      Block.mk [
      (.Load 0 0),
      (.ConstBool 1 false),
      (.Eq 2 0 1),
      (.Store 4 2)
    ] (.Branch 2 2 1),
      Block.mk [
      (.Load 3 1),
      (.Load 4 2),
      (.Len 5 4),
      (.AddUsize 6 3 5),
      (.Load 7 3),
      (.Len 8 7),
      (.Le 9 6 8),
      (.Store 5 9)
    ] (.Branch 9 3 4),
      Block.mk [
      (.Load 16 4)
    ] (.Ret 16),
      Block.mk [
      (.Load 10 3),
      (.Load 11 1),
      (.Load 12 2),
      (.ConstUsize 13 0),
      (.CallLinked 14 10 11 12 13),
      (.Store 5 14)
    ] (.Goto 4),
      Block.mk [
      (.Load 15 5),
      (.Store 4 15)
    ] (.Goto 2)
  ]

private theorem matching_entry : bytesAtWf [47] 0 [47] ∧ bytesAtRequires 0 [47] := by
  have byte : bytes64 [47] := by
    refine ⟨show 1 < limit by decide, ?_⟩
    intro x hx
    simp at hx
    subst x
    decide
  exact ⟨⟨byte, show 0 < limit by decide, byte⟩, Nat.zero_le _⟩

theorem weak_accepts_true :
    bytes_at_predicate_run 32 true WeakBytesAt.bytes_at_ensures_0 same_bytes [47] 0 [47] true =
      returned true := by rfl

theorem weak_accepts_false :
    bytes_at_predicate_run 32 true WeakBytesAt.bytes_at_ensures_0 same_bytes [47] 0 [47] false =
      returned true := by rfl

theorem weak_mutant_not_determined : ¬ bytesAtDetermined WeakBytesAt.bytes_at_ensures_0 same_bytes := by
  intro h
  have impossible := h [47] 0 [47] true false true true 32 32 matching_entry.1 matching_entry.2
    weak_accepts_true weak_accepts_false
  cases impossible

theorem weak_mutant_accepts_actual_return :
    bytes_at_run 100 true bytes_at WeakBytesAt.bytes_at_ensures_0 same_bytes [47] 0 [47] = returned true ∧
    bytes_at_predicate_run (Window.budget [47]) true WeakBytesAt.bytes_at_ensures_0 same_bytes
      [47] 0 [47] true = returned true :=
  ⟨rfl, weak_accepts_true⟩

theorem weak_mutant_not_exact : ¬ bytesAtPredicateExact WeakBytesAt.bytes_at_ensures_0 same_bytes := by
  intro h
  have rejected := (h true [47] 0 [47] false matching_entry.1 matching_entry.2).2
    (Window.budget [47]) (Nat.le_refl _)
  have impossible : returned true = returned false := weak_accepts_false.symm.trans rejected
  cases impossible

#print axioms weak_mutant_not_determined
#print axioms weak_mutant_accepts_actual_return
#print axioms weak_mutant_not_exact
end Pilot.WeakBytesAt
