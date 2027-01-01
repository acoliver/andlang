import Pilot.BackfillByteIs
import Pilot.Boundary

namespace Pilot.Historical
open Outcome Value

def fitsUsize (n : Nat) := decide (n < limit)
def checkedAdd (x y : Nat) := if fitsUsize (x+y) then some (x+y) else none
def checkedSub (x y : Nat) := if decide (y ≤ x) && fitsUsize (x-y) then some (x-y) else none

theorem usize64Down (n m : Nat) (h : n ≤ m) (hm : usize64 m) : usize64 n := Nat.lt_of_le_of_lt h hm

theorem addFits (x y : Nat) (h : usize64 (x+y)) : checkedAdd x y = some (x+y) := by
  simp [checkedAdd, fitsUsize, show x+y < limit from h]

theorem subFits (x y : Nat) (h : y ≤ x) (hx : usize64 x) : checkedSub x y = some (x-y) := by
  have lt : x-y < limit := usize64Down _ _ (Nat.sub_le _ _) hx
  simp [checkedSub, fitsUsize, h, lt]

-- One block with explicit continuations, checked against runBlock below.
def stepBlock (checks : Bool) (call self : Call) (go : Jump) (f : Code) : Jump :=
  fun pc s v => match f.blocks[pc]? with
    | none => invalid
    | some blk =>
      let finish := fun s' (v' : Bank) => match blk.exit with
        | .Goto dest => go dest s' v'
        | .Branch test yes no =>
          match v' test with
          | some (.bit b) => go (if b then yes else no) s' v'
          | _ => invalid
        | .Ret a => match v' a with
          | some (.bit b) => returned b
          | _ => invalid
        | .ContractFail => failedEnsures
        | .RequiresFail => failedRequires
      exec checks call self f finish s v blk.ops

def cut : Call
  | [.text xs, .num i, .text ys, .num k] => selfEdge xs i ys k
  | _ => invalid

def runLinked (n : Nat) (c : Bool) (g f : Code) := init (runBlock c n [(g,true)] false f) f
def runRecursive (n : Nat) (c : Bool) (f : Code) := init (runBlock c n [] true f) f

theorem cutStep (n : Nat) (c : Bool) (f : Code) (pc : Nat) (s v : Bank) :
    runBlock c (n+1) [] false f pc s v =
      stepBlock c (fun _ => invalid) cut (runBlock c n [] false f) f pc s v := by
  rw [runBlock]; rfl

theorem cutTimeout (c : Bool) (f : Code) (pc : Nat) (s v : Bank) :
    runBlock c 0 [] false f pc s v = timeout := rfl

theorem recursiveStep (n : Nat) (c : Bool) (f : Code) (pc : Nat) (s v : Bank) :
    runBlock c (n+1) [] true f pc s v =
      stepBlock c (fun _ => invalid) (runRecursive n c f) (runBlock c n [] true f) f pc s v := by
  rw [runBlock]; rfl

theorem recursiveTimeout (c : Bool) (f : Code) (pc : Nat) (s v : Bank) :
    runBlock c 0 [] true f pc s v = timeout := rfl

def bytes64 (s : List Nat) := usize64 s.length ∧ ∀ x ∈ s, x < 256
def entryWf (s : List Nat) (i : Nat) (p : List Nat) (k : Nat) :=
  bytes64 s ∧ usize64 i ∧ bytes64 p ∧ usize64 k

def requires (s : List Nat) (i : Nat) (p : List Nat) (k : Nat) :=
  k ≤ p.length ∧ i ≤ s.length ∧ p.length ≤ s.length - i

def boundaryRun (n : Nat) (c : Bool) (f : Code) (s : List Nat) (i : Nat) (p : List Nat) (k : Nat) :=
  init (runBlock c n [] false f) f [text s, num i, text p, num k]

def boundaryCorrect (f : Code) : Prop :=
  ∀ c s i p k, entryWf s i p k → requires s i p k →
    (∀ n, boundaryRun n c f s i p k = timeout ∨ Boundary.Case s i p k (boundaryRun n c f s i p k)) ∧
    (∀ n, f.blocks.length ≤ n → Boundary.Case s i p k (boundaryRun n c f s i p k)) ∧
    (∀ n t j q m, boundaryRun n c f s i p k = selfEdge t j q m →
      t = s ∧ j = i ∧ q = p ∧ m = k+1 ∧ entryWf t j q m ∧ requires t j q m ∧
        q.length - m < p.length - k)

def fullRun (n : Nat) (c : Bool) (f : Code) (s : List Nat) (i : Nat) (p : List Nat) (k : Nat) :=
  runRecursive n c f [text s, num i, text p, num k]

def sourceSuffix (s : List Nat) (i : Nat) (p : List Nat) (k : Nat) :=
  (s.drop (i+k)).take (p.length-k)

def fullCorrect (f : Code) : Prop :=
  ∀ c s i p k, entryWf s i p k → requires s i p k →
    (∀ n, agrees (fullRun n c f s i p k) (suffixBit s i p k)) ∧
    (∀ n, f.blocks.length * (p.length-k+1) ≤ n → fullRun n c f s i p k = returned (suffixBit s i p k)) ∧
    (∀ n b, fullRun n c f s i p k = returned b → (b = true ↔ sourceSuffix s i p k = p.drop k))

abbrev sameBytes := same_bytes
def boundaryGoal := boundaryCorrect sameBytes
def fullGoal := fullCorrect sameBytes
def rejectGoal : Prop :=
  ∀ s i p k, entryWf s i p k → ¬ requires s i p k →
    (∀ n, fullRun n true sameBytes s i p k = timeout ∨ fullRun n true sameBytes s i p k = failedRequires) ∧
    (∀ n, sameBytes.blocks.length ≤ n → fullRun n true sameBytes s i p k = failedRequires)

variable (s : List Nat) (i : Nat) (p : List Nat) (k : Nat)

theorem suffixBitTrue : suffixBit s i p k = true ↔ sourceSuffix s i p k = p.drop k := by
  simp [sourceSuffix, suffixBit]

theorem suffixBitBase : suffixBit s i p p.length = true := by simp [suffixBit]

theorem skipnRead (xs : List Nat) (n x : Nat) (h : xs[n]? = some x) :
    xs.drop n = x :: xs.drop (n+1) := by
  have hn : n < xs.length := by
    apply Nat.lt_of_not_ge
    intro bad
    rw [List.getElem?_eq_none bad] at h
    contradiction
  rw [List.getElem?_eq_getElem hn] at h
  rw [List.drop_eq_getElem_cons hn, Option.some.inj h]

theorem suffixCons (x y : Nat) (hk : k < p.length) (hs : s[i+k]? = some x) (hp : p[k]? = some y) :
    sourceSuffix s i p k = p.drop k ↔ x = y ∧ sourceSuffix s i p (k+1) = p.drop (k+1) := by
  unfold sourceSuffix
  rw [skipnRead _ _ _ hs, skipnRead _ _ _ hp,
    show p.length-k = p.length-(k+1)+1 by omega, List.take_succ_cons, List.cons.injEq, Nat.add_assoc]

theorem suffixBitStep (x y : Nat) (hk : k < p.length) (hs : s[i+k]? = some x) (hp : p[k]? = some y) :
    suffixBit s i p k = ((x == y) && suffixBit s i p (k+1)) := by
  apply Bool.eq_iff_iff.mpr
  simp [suffixBitTrue, suffixCons s i p k x y hk hs hp]

private theorem room (h : requires s i p k) : i+p.length ≤ s.length := by
  unfold requires at h; omega

theorem sameBytesSteps (c : Bool) (wf : entryWf s i p k) (h : requires s i p k) (n : Nat) :
    (boundaryRun n c sameBytes s i p k = timeout ∧ n < 15) ∨
    Boundary.Case s i p k (boundaryRun n c sameBytes s i p k) :=
  Boundary.step wf.1.1 (room s i p k h) h.1 n c

theorem sameBytesBoundary : boundaryGoal := by
  intro c t j q m wf h
  obtain ⟨all, enough, edge⟩ := Boundary.correct wf.1.1 (room t j q m h) h.1 c
  refine ⟨all, enough, ?_⟩
  intro n u l r a call
  obtain ⟨rfl, rfl, rfl, rfl, fit, le, _, dec⟩ := edge n u l r a call
  exact ⟨rfl, rfl, rfl, rfl, ⟨wf.1, wf.2.1, wf.2.2.1, fit⟩, ⟨le, h.2⟩, dec⟩

theorem sameBytesFullSteps (c : Bool) (wf : entryWf s i p k) (h : requires s i p k) (n : Nat) :
    (fullRun n c sameBytes s i p k = timeout ∧ n < 15 * (p.length-k+1)) ∨
    fullRun n c sameBytes s i p k = returned (suffixBit s i p k) := by
  obtain ⟨all, enough, _⟩ := sameFull c wf.1.1 (room s i p k h) h.1
  rcases all n with short | done
  · left
    refine ⟨short, Nat.lt_of_not_ge fun ge => ?_⟩
    rw [enough n ge] at short
    contradiction
  · exact .inr done

theorem sameBytesFull : fullGoal :=
  fun c t j q m wf h => sameFull c wf.1.1 (room t j q m h) h.1

theorem sameBytesRejectSteps (wf : entryWf s i p k) (bad : ¬ requires s i p k) (n : Nat) :
    (fullRun n true sameBytes s i p k = timeout ∧ n < 7) ∨
    fullRun n true sameBytes s i p k = failedRequires := by
  apply sameRejectSteps wf.1.1
  unfold requires at bad; omega

theorem sameBytesRejectsRequires : rejectGoal := by
  intro t j q m wf bad
  have steps := sameBytesRejectSteps t j q m wf bad
  refine ⟨fun n => (steps n).imp And.left id, ?_⟩
  intro n enough
  change 15 ≤ n at enough
  exact (steps n).resolve_left (by omega)

end Pilot.Historical
