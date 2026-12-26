import Pilot.BackfillCoreBridge
import Pilot.BackfillLowerCore
import Pilot.BackfillCore2
import Pilot.BackfillEffects

set_option autoImplicit false
set_option maxHeartbeats 1000000

namespace Core0.ReflectCore
open Pilot.Memory Pilot.Ownership CallGraph LowerCore Effects
open Core2 (Statement Scope Kont Consumer)

/-- Sequence decomposition and resuming `Next` consume syntax rank. -/
def weight : Statement → Nat
  | .seq a b => 2 + weight a + weight b
  | _ => 1

def pending : Kont → Nat
  | .next b k => 1 + weight b + pending k
  | _ => 0

def rank : Core2.Config → Nat
  | .running _ _ _ _ (.run s k) _ => weight s + pending k
  | _ => 0

def terminal (r : Core2.Outcome) (out : Effects.Outcome Control) : Prop :=
  match r with
  | .more _ => False
  | .wrong => Effects.Outcome.wrong = out
  | .done M => Effects.Outcome.done (.unit ()) M [] = out

def finishes (c : Core2.Config) (out : Effects.Outcome Control) : Prop :=
  ∃ d, Core2.Reaches c d ∧ terminal (Core2.advance d) out

theorem prepend (c : Core2.Config) (out : Effects.Outcome Control)
    (h : (match Core2.advance c with
      | .more d => finishes d out
      | r => terminal r out)) : finishes c out := by
  cases e : Core2.advance c with
  | more d =>
    simp only [e] at h
    obtain ⟨t, reach, term⟩ := h
    exact ⟨t, Core2.Reaches.step e reach, term⟩
  | wrong => exact ⟨c, Core2.Reaches.refl c, by simpa [e] using h⟩
  | done M => exact ⟨c, Core2.Reaches.refl c, by simpa [e] using h⟩

def seen (g : Program) (out : Effects.Outcome Control) (n : Nat) (k : Control) (M : Store) : Prop :=
  Effects.observe (fun _ => false) (decode g) n k M [] = some out

theorem peel (g : Program) (out : Effects.Outcome Control) (n : Nat) (k : Control) (M : Store)
    (h : seen g out (Nat.succ n) k M) :
    match Effects.execute (fun _ => false) (decode g k) M [] with
    | .more N log j => Effects.observe (fun _ => false) (decode g) n j N log = some out
    | r => r = out := by
  unfold seen at h
  simp only [Effects.observe] at h
  cases e : Effects.execute (fun _ => false) (decode g k) M [] <;> simp [e] at h ⊢ <;> exact h

open CoreBridge

-- Only sequence and Next can leave the observation budget unchanged.
theorem reflect_run (g : Program) (out : Effects.Outcome Control) (n c k M)
    (a : Aligned g c k M) (t : seen g out n k M) : finishes c out := by
  induction n using Nat.strongInductionOn generalizing c k M with
  | ind n progress =>
    cases n with
    | zero => cases t
    | succ n =>
      generalize er : rank c = r
      induction r using Nat.strongInductionOn generalizing c k M with
      | ind r silent =>
        apply prepend
        cases a with
        | atStmt M C rs s k p q placed resume =>
          cases placed with
          | sequence a b p m q l right =>
            refine silent _ ?_ _ _ _ (.atStmt M C rs a (.next b k) p m l
              (.thenRun _ _ _ _ _ right resume)) t rfl
            simp only [rank, src, weight, pending] at er ⊢
            omega
          | empty =>
            cases resume with
            | thenRun b k rs p q body rest =>
              refine silent _ ?_ _ _ _ (.atStmt M C rs b k p q body rest) t rfl
              simp only [rank, src, weight, pending] at er ⊢
              omega
            | endAt p code =>
              have h := peel g out n _ _ t
              dsimp only [state, decode] at h
              rw [code] at h
              cases n with
              | zero => cases h
              | succ n =>
                cases n with
                | zero => cases h
                | succ n =>
                  cases n with
                  | zero => cases h
                  | succ n => exact Option.some.inj h
            | leaveScope outer k rs p q code rest =>
              have h := peel g out n _ _ t
              dsimp only [state, decode] at h
              rw [code] at h
              cases n with
              | zero => cases h
              | succ n =>
                exact progress n (by omega) _ _ _ (.atStmt M outer rs .skip k q q (.empty _) rest) h
          | discarded e p q code =>
            have h := peel g out n _ _ t
            dsimp only [state, decode] at h
            rw [code] at h
            exact progress n (by omega) _ _ _ (.atExpr M C rs e _ _ (.drop _ _ _ resume)) h
          | stored a e p q code =>
            have h := peel g out n _ _ t
            dsimp only [state, decode] at h
            rw [code] at h
            exact progress n (by omega) _ _ _ (.atExpr M C rs e _ _ (.put _ _ _ a resume)) h
          | branch e a b p y no q code l right =>
            have h := peel g out n _ _ t
            dsimp only [state, decode] at h
            rw [code] at h
            exact progress n (by omega) _ _ _ (.atExpr M C rs e _ _
              (.decide _ _ _ _ _ _ _ l right resume)) h
          | loop e b p y q code body =>
            have h := peel g out n _ _ t
            dsimp only [state, decode] at h
            rw [code] at h
            exact progress n (by omega) _ _ _ (.atExpr M C rs e _ _
              (.againAt _ _ _ _ _ _ _ code body resume)) h
          | «scoped» m a b p y z q code body leave =>
            have h := peel g out n _ _ t
            dsimp only [state, decode] at h
            rw [code] at h
            cases C
            simp only [src, Core2.advance, dispatchNode, nodeStep, effective, guarded, guarding,
              Core2.protect, writerLocks, Live.empty, Live.locks, List.map_nil, List.nil_append] at h ⊢
            rename_i gr locks
            cases eq : Core2.authorize Core1.mainLayout ⟨gr,locks⟩ (borrow_intent m) a <;> rw [eq] at h
            · exact h
            · rename_i pair
              obtain ⟨root,via⟩ := pair
              simp only [execute] at h
              dsimp only
              cases read : load M root <;> rw [read] at h
              · exact h
              · exact progress n (by omega) _ _ _ (.atStmt _ _ _ _ _ _ _ body
                  (.leaveScope _ _ _ _ _ leave resume)) h
        | atExpr M C rs e u d use =>
          have h := peel g out n _ _ t
          cases C
          simp only [src, Core2.advance, state, decode, computeStep, effective, guarded, guarding,
            Core2.protect, writerLocks, Live.empty, Live.locks, List.map_nil, List.nil_append, execute] at h ⊢
          rename_i gr locks
          cases eq : Core2.atomEval Core1.mainLayout ⟨gr,locks⟩ M e <;> rw [eq] at h
          · exact h
          · rename_i pair
            cases pair
            exact progress n (by omega) _ _ _ (.atValue _ _ _ _ _ _ use) h
        | atValue M C rs v u d use =>
          have h := peel g out n _ _ t
          cases use with
          | drop k q rest =>
            exact progress n (by omega) _ _ _ (.atStmt M C rs .skip k q q (.empty _) rest) h
          | put k q a rest =>
            cases C
            simp only [src, Core2.advance, state, decode, deliverStep, effective, guarded, guarding,
              Core2.protect, writerLocks, Live.empty, Live.locks, List.map_nil, List.nil_append, execute] at h ⊢
            rename_i gr locks
            cases eq : Core2.assignValue Core1.mainLayout ⟨gr,locks⟩ M a v <;> rw [eq] at h
            · exact h
            · exact progress n (by omega) _ _ _ (.atStmt _ _ _ .skip _ _ _ (.empty _) rest) h
          | decide k a b y no q l right rest =>
            cases v <;> try exact h
            simp only [src, Core2.advance, state, decode, deliverStep, execute] at h ⊢
            split <;> rename_i eq
            · rw [if_pos eq] at h
              exact progress n (by omega) _ _ _ (.atStmt M C rs b k no q right rest) h
            · rw [if_neg eq] at h
              exact progress n (by omega) _ _ _ (.atStmt M C rs a k y q l rest) h
          | againAt k e b p y q code body rest =>
            cases v <;> try exact h
            simp only [src, Core2.advance, state, decode, deliverStep, execute] at h ⊢
            split at h <;> rename_i eq
            · rw [if_pos eq]
              exact progress n (by omega) _ _ _ (.atStmt M C rs .skip k q q (.empty _) rest) h
            · rw [if_neg eq]
              exact progress n (by omega) _ _ _ (.atStmt M C rs b _ y p body
                (.thenRun _ _ _ _ _ (.loop _ _ _ _ _ code body) rest)) h

theorem exact_outcomes (s g pc M out) (l : lower s = some (g,pc)) :
    eventually g out (CallGraph.start pc) M ↔ finishes (initial s M) out := by
  constructor
  · rintro ⟨n,t⟩
    obtain ⟨stop,body⟩ := layout_ok _ _ _ l
    exact reflect_run g out n _ _ _
      (.atStmt M Core2.emptyScope [] s .stop pc 0 body (.endAt _ stop)) t
  · rintro ⟨d,r,h⟩
    apply simulate _ _ _ _ _ _ l r
    cases e : Core2.advance d <;> rw [e] at h
    all_goals first | exact h | exact False.elim h

theorem no_terminal (s g pc M) (l : lower s = some (g,pc)) :
    (∀ n, observe (fun _ => false) (decode g) n (CallGraph.start pc) M [] = none) ↔
    (∀ out, ¬ finishes (initial s M) out) := by
  constructor
  · intro h out f
    obtain ⟨n,t⟩ := (exact_outcomes _ _ _ _ _ l).mpr f
    rw [h] at t
    contradiction
  · intro h n
    cases t : observe (fun _ => false) (decode g) n (CallGraph.start pc) M [] with
    | none => rfl
    | some out => exact False.elim (h out ((exact_outcomes _ _ _ _ _ l).mp ⟨n,t⟩))

def spin := Statement.loop (.atom (.lit (.int 1))) (.seq .skip .skip)
def spinning := LastCases.graph [halt, .eval (.atom (.lit (.int 1))) (.test 1 0)]

theorem spin_lower : lower spin = some (spinning,1) := rfl

theorem spin_forever (M out) : ¬ finishes (initial spin M) out := by
  suffices h : ∀ n, observe (fun _ => false) (decode spinning) n (CallGraph.start 1) M [] = none from
    (no_terminal _ _ _ _ spin_lower).mp h out
  intro n
  induction n using Nat.strongInductionOn with
  | ind n ih =>
    cases n with
    | zero => rfl
    | succ n =>
      cases n with
      | zero => rfl
      | succ n =>
        cases n with
        | zero => rfl
        | succ n => exact ih n (by omega)

end Core0.ReflectCore

namespace Core0.ReflectCoreAssumptions
open ReflectCore

-- Rocq associates the five proofs to the left. PProd accepts propositions.
def audited :=
  PProd.mk (PProd.mk (PProd.mk (PProd.mk reflect_run exact_outcomes) no_terminal)
    spin_lower) spin_forever

end Core0.ReflectCoreAssumptions
