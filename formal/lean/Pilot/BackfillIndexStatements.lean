import Pilot.BackfillIndexSoundness

/- Statement checks against the six general IndexSoundness.v lemmas. -/

namespace Core2.IndexStatements
open Pilot.Ownership Pilot.Memory

example {I : Core1.Layout} {C : Core2.Scope} {L : List Core2.Index.Address}
    {i : intent} {a : access} {p q : place} {via : List Nat} {m : mode} {j : Nat}
    (inL : ((m,q),j) ∈ L) (which : i = .Change ∨ m = .Exclusive)
    (auth : Core2.authorize I (Core2.Index.protectMask C L) i a = some (p,via)) :
    overlaps p q = false := Core2.IndexSoundness.maskedAccess inL which auth

example {I : Core1.Layout} {C : Core2.Scope} {L : List Core2.Index.Address}
    {P F G : List Fact} {p : place} {t : Ty} {m : mode} {q : place} {j : Nat}
    (inL : ((m,q),j) ∈ L)
    (typed : Core2.atomType I (Core2.Index.protectMask C L) P F (.move p) t G) :
    overlaps (Core1.localPlace I p) q = false :=
  Core2.IndexSoundness.maskedMove inL typed

example (L : List Core2.Index.Address) (n : Nat) :
    (Core2.Index.mask L)[n]? =
      (L[n]?).map fun ((m, p), _) => (m, p) :=
  Core2.IndexSoundness.maskNth L n

example (xs : List Int) (i : Nat) (z : Int) :
    (Core2.Index.setAt xs i z).length = xs.length :=
  Core2.IndexSoundness.setAtLength xs i z

example (xs : List Int) (i : Nat) (z : Int)
    (bound : i < xs.length) : (Core2.Index.setAt xs i z)[i]? = some z :=
  Core2.IndexSoundness.setAtHere xs i z bound

example (xs : List Int) (i j : Nat) (z : Int) (neq : i ≠ j) :
    (Core2.Index.setAt xs i z)[j]? = xs[j]? :=
  Core2.IndexSoundness.otherOffset xs i j z neq

open Pilot.Ownership Pilot.Memory Core2.Index Core2.IndexSoundness

def storeEffectContract : Prop :=
  ∀ (args : Core2.Index.Inputs) (M : Core2.Index.Heap)
    (L : List Core2.Index.Address) (k : List Core2.Index.Op) (log : List Int)
    (n : Nat) (p : place) (i : Nat) (z : Int) (d : Core2.Index.Config),
    L[n]? = some ((.Exclusive, p), i) →
    Core2.Index.advance args
      (Core2.Index.runConfig M L (.store n z :: k) log) = .more d →
    (d.mem p)[i]? = some z ∧
      (∀ j, i ≠ j → (d.mem p)[j]? = (M p)[j]?) ∧
      (∀ q, p ≠ q → d.mem q = M q)

example : storeEffectContract := @storeFrame

example :
    storeEffectContract ∧
    (∀ (D : Context) (args : Inputs) (M : Heap) (todo : List Op),
      check D [] todo = true →
      finished (run (Nat.succ todo.length) args (runConfig M [] todo []))) ∧
    (∀ (D : Context) (args : Inputs) (M : Heap) (todo : List Op)
      (c : Core2.Index.Config),
      check D [] todo = true →
      Core2.Index.Reaches args (runConfig M [] todo []) c →
      valid D c ∧ safeStep D args c) ∧
    (∀ (D : Context) (args : Inputs) (c d : Core2.Index.Config) (p : place) (j : Nat),
      valid D c → ((.Shared, p), j) ∈ c.views →
      Core2.Index.advance args c = .more d → d.mem p = c.mem p) ∧
    (∀ (I : Core1.Layout) (C : Core2.Scope) (L : List Address)
      (i : intent) (a : access) (p : place) (via : List Nat)
      (m : mode) (q : place) (j : Nat),
      ((m, q), j) ∈ L → (i = .Change ∨ m = .Exclusive) →
      Core2.authorize I (protectMask C L) i a = some (p, via) →
      overlaps p q = false) ∧
    (∀ (I : Core1.Layout) (C : Core2.Scope) (L : List Address)
      (P F G : List Fact) (p : place) (t : Ty) (m : mode) (q : place) (j : Nat),
      ((m, q), j) ∈ L →
      Core2.atomType I (protectMask C L) P F (.move p) t G →
      overlaps (Core1.localPlace I p) q = false) := indexGuarantees


end Core2.IndexStatements
