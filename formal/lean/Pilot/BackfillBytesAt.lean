import Pilot.BackfillSameBytes
import Pilot.Entry

namespace Pilot.Historical
open Outcome Value Window
set_option maxRecDepth 8192
set_option maxHeartbeats 3000000

def usizeMax : Nat := 18446744073709551615
def bytesAtWf (s : List Nat) (i : Nat) (p : List Nat) := bytes64 s ∧ usize64 i ∧ bytes64 p
def bytesAtRequires (i : Nat) (p : List Nat) := i ≤ usizeMax - p.length
def window (s : List Nat) (i : Nat) (p : List Nat) := (s.drop i).take p.length

def bytesAtCorrect (f g h : Code) : Prop :=
  ∀ c s i p, bytesAtWf s i p → bytesAtRequires i p →
    (∀ n, agrees (bytes_at_run n c f g h s i p) (bitAt s i p)) ∧
    (∀ n, cost p ≤ n → bytes_at_run n c f g h s i p = returned (bitAt s i p)) ∧
    (∀ n b, bytes_at_run n c f g h s i p = returned b →
      (b = true ↔ i+p.length ≤ s.length ∧ window s i p = p))

def bytesAtPredicateExact (g h : Code) : Prop :=
  ∀ c s i p r, bytesAtWf s i p → bytesAtRequires i p →
    (∀ n, agrees (bytes_at_predicate_run n c g h s i p r) (r == bitAt s i p)) ∧
    (∀ n, budget p ≤ n → bytes_at_predicate_run n c g h s i p r = returned (r == bitAt s i p))

def bytesAtEnsuresOnReturn (f g h : Code) : Prop :=
  ∀ c s i p n r, bytesAtWf s i p → bytesAtRequires i p →
    bytes_at_run n c f g h s i p = returned r →
    bytes_at_predicate_run (budget p) c g h s i p r = returned true

def bytesAtDetermined (g h : Code) : Prop :=
  ∀ s i p r t c d m n, bytesAtWf s i p → bytesAtRequires i p →
    bytes_at_predicate_run m c g h s i p r = returned true →
    bytes_at_predicate_run n d g h s i p t = returned true → r = t

def bytesAtRequiresRejects (f g h : Code) : Prop :=
  ∀ s i p n, bytesAtWf s i p → ¬bytesAtRequires i p →
    bytes_at_run n true f g h s i p = if n < 3 then timeout else failedRequires

abbrev bytesAt := bytes_at
abbrev bytesClause := bytes_at_ensures_0
def bytesBodyGoal := bytesAtCorrect bytesAt bytesClause sameBytes
def bytesPredicateGoal := bytesAtPredicateExact bytesClause sameBytes
def bytesEnsuresGoal := bytesAtEnsuresOnReturn bytesAt bytesClause sameBytes
def bytesAdequacyGoal := bytesAtDetermined bytesClause sameBytes
def bytesRejectGoal := bytesAtRequiresRejects bytesAt bytesClause sameBytes

theorem maxFacts : decide (usizeMax < limit) = true ∧ usizeMax+1 = limit := by decide

theorem maxFit (n : Nat) : usize64 n ↔ n ≤ usizeMax := by
  unfold usize64 usizeMax limit; omega

private theorem fits {i : Nat} {p : List Nat} (hp : bytes64 p) (req : bytesAtRequires i p) :
    i+p.length < limit := by
  have le := (maxFit _).mp hp.1
  unfold bytesAtRequires at req
  exact (maxFit _).mpr (by omega)

theorem entryArithmetic (i : Nat) (p : List Nat) (hp : bytes64 p) (req : bytesAtRequires i p) :
    checkedSub usizeMax p.length = some (usizeMax - p.length) ∧
    checkedAdd i p.length = some (i+p.length) :=
  ⟨subFits _ _ ((maxFit _).mp hp.1) ((maxFit _).mpr (Nat.le_refl _)), addFits _ _ (fits hp req)⟩

abbrev atBlock (n : Nat) (c : Bool) := go c n
abbrev predBlock (n : Nat) (c : Bool) := runBlock c n [(sameBytes,true)] false bytesClause

theorem linkedStep (n : Nat) (c : Bool) (pc : Nat) (s v : Bank) :
    atBlock (n+1) c pc s v = stepBlock c (runLinked n c sameBytes bytesClause) cut
      (atBlock n c) bytesAt pc s v := by unfold atBlock go; rw [runBlock]; rfl

theorem linkedTimeout (c : Bool) (pc : Nat) (s v : Bank) : atBlock 0 c pc s v = timeout := rfl

theorem predicateStep (n : Nat) (c : Bool) (pc : Nat) (s v : Bank) :
    predBlock (n+1) c pc s v = stepBlock c (runRecursive n c sameBytes) cut
      (predBlock n c) bytesClause pc s v := by unfold predBlock; rw [runBlock]; rfl

theorem predicateTimeout (c : Bool) (pc : Nat) (s v : Bank) : predBlock 0 c pc s v = timeout := rfl

def completes (r : Outcome) (n b : Nat) (x : Bool) := (r = timeout ∧ n < b) ∨ r = returned x

theorem completesWeaken (r : Outcome) (n b m d : Nat) (x : Bool) (h : completes r n b x)
    (le : n < b → m < d) : completes r m d x := h.imp (And.imp_right le) id

private theorem completed {n b d : Nat} {r : Outcome} {x : Bool} (h : settles n b r x)
    (le : b ≤ d) : completes r n d x := by
  rcases h.1 with short | done
  · exact .inl ⟨short, Nat.lt_of_not_ge fun ge => by rw [h.2 (Nat.le_trans le ge)] at short; contradiction⟩
  · exact .inr done

-- Resolve cutpoints by data flow. Option.get requires a proof of a unique match.
def candidates {α : Type} (pick : Nat → Block → Option α) : Nat → List Block → List α
  | _, [] => []
  | pc, b::bs => (pick pc b).toList ++ candidates pick (pc+1) bs

def uniqueBinding {α : Type} (pick : Nat → Block → Option α) (bs : List Block) :=
  match candidates pick 0 bs with
  | [x] => some x
  | _ => none

def loopBinding (slot pc : Nat) : Block → Option (Nat × Nat × Nat × Nat)
  | ⟨[.ConstUsize z 0, .Load p src, .Len n arg, .Store counter start, .Store boundSlot bound,
      .Load x i, .Load y stop, .Lt test lhs rhs], .Branch cond dest _⟩ =>
    if src == slot && arg == p && start == z && bound == n && counter == i && boundSlot == stop &&
       counter != boundSlot && lhs == x && rhs == y && cond == test then
      some (pc, dest, counter, boundSlot) else none
  | _ => none

def returnBinding (pc : Nat) : Block → Option (Nat × Nat)
  | ⟨[.Load x result, .Store _ v, .ContractsOn flag], .Branch test _ _⟩ =>
    if v == x && test == flag then some (pc, result) else none
  | _ => none

def argumentsAt : Nat × Nat × Nat :=
  (match bytesAt.params with | [s,i,p] => some (s,i,p) | _ => none).get (by decide)
def receiverSlot := argumentsAt.1
def indexSlot := argumentsAt.2.1
def patternSlot := argumentsAt.2.2
def loopSites := (uniqueBinding (loopBinding patternSlot) bytesAt.blocks).get (by decide)
def returnSite := (uniqueBinding returnBinding bytesAt.blocks).get (by decide)
def initPc := loopSites.1
def bodyPc := loopSites.2.1
def offsetSlot := loopSites.2.2.1
def limitSlot := loopSites.2.2.2
def returnPc := returnSite.1
def resultSlot := returnSite.2

theorem bindingControls :
    let pre : Block := ⟨[], .Goto 1⟩
    let head := fun arg => (⟨[.ConstUsize 33 0, .Load 21 4, .Len 18 arg, .Store 2 33, .Store 9 18,
      .Load 3 2, .Load 5 9, .Lt 7 3 5], .Branch 7 6 8⟩ : Block)
    let ret : Block := ⟨[.Load 31 13, .Store 4 31, .ContractsOn 8], .Branch 8 3 5⟩
    uniqueBinding (loopBinding 4) [pre, head 21] = some (1,6,2,9) ∧
    uniqueBinding (loopBinding 4) [head 22] = none ∧
    uniqueBinding (loopBinding 4) [head 21, head 21] = none ∧
    uniqueBinding returnBinding [pre, pre, ret] = some (2,13) ∧
    uniqueBinding returnBinding [pre] = none ∧ uniqueBinding returnBinding [ret,ret] = none := by decide

variable (s : List Nat) (i : Nat) (p : List Nat)

theorem windowBitTrue : bitAt s i p = true ↔ i+p.length ≤ s.length ∧ window s i p = p := by
  simp [bitAt, suffixBit, window]

theorem windowBitSuffix (win : i+p.length ≤ s.length) : bitAt s i p = suffixBit s i p 0 := by
  simp [bitAt, win]

def receiverFrame (u : Bank) (t : List Nat) (j : Nat) (q : List Nat) :=
  u receiverSlot = some (lexer t) ∧ u indexSlot = some (num j) ∧ u patternSlot = some (text q)

def loopInvariant (u : Bank) (t : List Nat) (j : Nat) (q : List Nat) (k : Nat) :=
  receiverFrame u t j q ∧ u offsetSlot = some (num k) ∧ u limitSlot = some (num q.length) ∧
  k < q.length ∧ j+q.length ≤ t.length ∧ (∀ l, l < k → t[j+l]? = q[l]?) ∧
  suffixBit t j q k = bitAt t j q

private theorem frameOf {u : Bank} (h : receiverFrame u s i p) : Frame s i p u :=
  ⟨h.1, h.2.1, h.2.2⟩

theorem bytesAtPredicateSteps (c r : Bool) (n : Nat) (wf : bytesAtWf s i p) (req : bytesAtRequires i p) :
    completes (pred n c s i p r) n (budget p) (r == bitAt s i p) :=
  completed (predicate wf.1.1 (fits wf.2.2 req) c r n) (Nat.le_refl _)

theorem bytesAtReturn (c : Bool) (u v : Bank) (n : Nat) (wf : bytesAtWf s i p) (req : bytesAtRequires i p)
    (fr : receiverFrame u s i p) (out : u resultSlot = some (bit (bitAt s i p))) :
    completes (atBlock n c returnPc u v) n (10 + 15*(p.length+1)) (bitAt s i p) :=
  completed (finish wf.1.1 (fits wf.2.2 req) c n v (frameOf s i p fr) out) (by unfold budget; omega)

theorem bytesAtLoop (c : Bool) (wf : bytesAtWf s i p) (req : bytesAtRequires i p)
    (k : Nat) (u v : Bank) (n : Nat) (inv : loopInvariant u s i p k) :
    completes (atBlock n c bodyPc u v) n (4*(p.length-k)+11+15*(p.length+1)) (bitAt s i p) := by
  obtain ⟨fr, cur, bound, lt, win, _, same⟩ := inv
  have h := loop wf.1.1 (fits wf.2.2 req) win c n v (frameOf s i p fr) k (Nat.le_of_lt lt) cur bound same
  rw [loopPC, if_pos lt] at h
  exact completed h (by unfold budget; omega)

theorem bytesAtInit (c : Bool) (u v : Bank) (n : Nat) (wf : bytesAtWf s i p) (req : bytesAtRequires i p)
    (fr : receiverFrame u s i p) (win : i+p.length ≤ s.length) :
    completes (atBlock n c initPc u v) n (4*p.length+12+15*(p.length+1)) (bitAt s i p) := by
  change completes (go c n 11 u v) _ _ _
  have frame := frameOf s i p fr
  have pat := frame.pat
  have z : 0 < limit := by decide
  cases n with
  | zero => exact Or.inl ⟨rfl, by omega⟩
  | succ n =>
    simp [go, runBlock, exec, put, bytes_at, pat, z]
    apply completed (b := 4*p.length+12+15*(p.length+1)) _ (Nat.le_refl _)
    apply settles.relax (loop wf.1.1 (fits wf.2.2 req) win c n _ _ 0 (Nat.zero_le _) _ _ (by simp [bitAt, win])) (by unfold budget; omega)
    all_goals first | exact ⟨frame.src, frame.ix, frame.pat⟩ | rfl | unfold budget; omega

theorem bytesAtBodySteps (c : Bool) (n : Nat) (wf : bytesAtWf s i p) (req : bytesAtRequires i p) :
    completes (body n c s i p) n (cost p) (bitAt s i p) :=
  completed (enters wf.1.1 (fits wf.2.2 req) c n) (Nat.le_refl _)

theorem bytesAtBody : bytesBodyGoal := fun c _ _ _ wf h => correct wf.1.1 (fits wf.2.2 h) c

theorem bytesAtPredicate : bytesPredicateGoal := by
  intro c t j q r wf h
  have proof := predicate wf.1.1 (fits wf.2.2 h) c r
  exact ⟨fun n => (proof n).1, fun n => (proof n).2⟩

theorem bytesAtEnsures : bytesEnsuresGoal := fun _ _ _ _ _ _ wf h => ensures wf.1.1 (fits wf.2.2 h)

theorem bytesAtAdequate : bytesAdequacyGoal :=
  fun _ _ _ _ _ _ _ _ _ wf h => determined wf.1.1 (fits wf.2.2 h)

theorem bytesAtRejectsRequires : bytesRejectGoal := fun t _ _ n wf bad => rejects t wf.2.2.1 bad n

end Pilot.Historical
