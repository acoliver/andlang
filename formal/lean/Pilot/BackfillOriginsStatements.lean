import Pilot.BackfillWitness

/- Check the historical statement shapes independently of the proofs. -/
open Origins Pilot.Ownership

example : ∀ n o e, Permutation (Origins.insert n o e) ((n,o)::e) := inserted
example : ∀ n o e k, n ∉ e.map Prod.fst →
    lookup k (Origins.insert n o e) = lookup k ((n,o)::e) := Historical.lookupInsert
example : ∀ n e, n ∉ (forget n e).map Prod.fst := absent
example : ∀ e xs g, check e xs = some g ↔ Derives e xs g := exactCheck
example : ∀ e k n o, lookup k (forget n e) = some o → k ≠ n ∧ lookup k e = some o :=
  lookupForget
example : ∀ e c v n o, agrees e c v →
    agrees (Origins.bind n o e) c (set v n (o,stamp c o)) := Historical.bindAgrees
example : ∀ e k o, lookup k e = some o → (k,o) ∈ e := @Origins.member
example : ∀ e a f c v, transfer e a = some f → agrees e c v →
    ∃ d w, runEdge c v a = some (d,w) ∧ agrees f d w := Historical.edgeSound
example : ∀ e xs g, Derives e xs g → ∀ c v, agrees e c v →
    ∃ d w, run c v xs = some (d,w) ∧ agrees g d w := @originSafety
example : ∀ (c : Clock) p q,
    (overlaps p q = true → bump c p q = Nat.succ (c q)) ∧
    (overlaps p q = false → bump c p q = c q) ∧
    (bump c p q = Nat.succ (c q) → overlaps p q = true) := invalidationExact

example : ∀ xs, check [] xs = none → ∀ g, ¬ Derives [] xs g := Examples.rejects
example : ∀ xs g, check [] xs = some g → ∃ f, Derives [] xs f := Examples.accepts
example : ∀ n g, ¬ Derives []
    ([.bind 0 (.loan (0,[])), .write (0,[])] ++ List.replicate n .pass ++ [.use 0]) g :=
  Examples.interveningBad

-- A nonempty field prefix survives, but neither guard admits further descent.
example (p : place) (f : field) (rest : List Projection) :
    anchor p (.field f :: .element :: rest) = (p.1,p.2 ++ [f]) := rfl
example (p : place) (f : field) (rest : List Projection) :
    anchor p (.field f :: .variant :: rest) = (p.1,p.2 ++ [f]) := rfl
example (n : Nat) (p : place) (path : List Projection) (t : Payload) :
    matched false n p path t = .pass := rfl
example (n : Nat) (p : place) (path : List Projection) :
    matched true n p path (.product .ownedText .number) = .bind n (.loan (anchor p path)) := rfl
example (c : Clock) (v : Values) : runEdge c v .unknown = none := rfl

example : ∀ g entry post i, Certificate g entry post i →
    ∀ p xs r, Walk g p xs r → ∀ e, i p e → ∃ f, Derives e xs f ∧ i r f := @walkPrefix
example : ∀ g entry post i, Certificate g entry post i →
    ∀ xs r, Walk g entry xs r → ∀ c v,
      ∃ f d w es, g r = some es ∧ i r f ∧ (es = [] → post f) ∧
        run c v xs = some (d,w) ∧ agrees f d w := @witnessSafety

example : Certificate Tests.loop 0 (fun e => e = []) Tests.live := Tests.acceptsLoop
example : ∀ i post, ¬ Certificate Tests.join 0 post i := Tests.rejectsJoin
example : ∀ i post, ¬ Certificate (fun _ => none) 0 post i := Tests.rejectsMissingExit
example : Certificate Tests.joinOk 0 (fun e => e = []) Tests.either := Tests.acceptsJoin
