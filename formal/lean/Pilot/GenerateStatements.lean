import Pilot.Generate

namespace GenerateStatements
open Origins Generate

private def step (g : Code) (r d : Nat × Env) :=
  ∃ es a, graphOf g r.1 = some es ∧ (a,d.1) ∈ es ∧ transfer r.2 a = some d.2
private def cert (g : Code) (p : Nat) (post : Env → Bool) (i : Invariant) :=
  Certificate (graphOf g) p (fun e => post e = true) i
private def contains (i : Invariant) (t : Table) := ∀ p e, (p,e) ∈ t → i p e

example : ∀ g r d, d ∈ successors g r ↔ step g r d := nextExact
example : ∀ g t d, frontier g t = some d → d ∉ t ∧ ∃ r, r ∈ t ∧ step g r d := fresh
example : ∀ g t, frontier g t = none → ∀ r d, r ∈ t → step g r d → d ∈ t := saturated
example : ∀ g p post i, cert g p post i →
    ∀ q e k f, i q e → step g (q,e) (k,f) → i k f := forward
example : ∀ n g t u, explore n g t = some u →
    (∀ r, r ∈ t → r ∈ u) ∧ frontier g u = none ∧
    ∀ p post i, cert g p post i → contains i t → contains i u := least
example : ∀ n g p post t, generate n g p post = .accepted t →
    validate g p post t = true ∧ ∀ i, cert g p post i → contains i t := generated
example : ∀ n g p post, generate n g p post = .rejected → ∀ i, ¬ cert g p post i := rejection

private def finiteEnv (g : Code) (e : Env) :=
  NoDup (e.map Prod.fst) ∧ ∀ k o, (k,o) ∈ e → k ∈ g.join.map dst ∧ o ∈ g.join.map literal
private def finiteRow (g : Code) (p : Nat) (r : Nat × Env) :=
  r.1 ∈ p :: g.join.map Prod.snd ∧ finiteEnv g r.2
private def rows (g : Code) (p : Nat) : Table :=
  (p :: g.join.map Prod.snd).bind fun q =>
    (listWords ((g.join.map dst).bind fun k => (g.join.map literal).map (Prod.mk k))
      (g.join.map dst).length).map (Prod.mk q)

example : ∀ n e k o, (k,o) ∈ forget n e ↔ (k,o) ∈ e ∧ n ≠ k := forgotten
example : ∀ n (e : Env), NoDup (e.map Prod.fst) → NoDup ((forget n e).map Prod.fst) :=
  distinctForget
example : ∀ g n e, finiteEnv g e → finiteEnv g (forget n e) := boundedForget
example : ∀ g n o e, finiteEnv g e → n ∈ g.join.map dst → o ∈ g.join.map literal →
    finiteEnv g (Origins.bind n o e) := boundedBind
example : ∀ k e o, lookup k e = some o → (k,o) ∈ e := lookupMember
example : ∀ (g : Code) a q e f, (a,q) ∈ g.join → finiteEnv g e →
    transfer e a = some f → finiteEnv g f := boundedTransfer

example (A : Sort u) : List (PLift A) → Nat → List (List (PLift A)) := @words A

example : ∀ (A : Sort u) (alphabet : List (PLift A)) n (xs : List (PLift A)),
    xs.length ≤ n → (∀ x : A, PLift.up x ∈ xs → PLift.up x ∈ alphabet) →
    xs ∈ @words A alphabet n := inWords

-- One proof can occur at several positions. Neither length nor multiplicity collapses.
example (t : True) : [PLift.up t, PLift.up t] ∈ @words True [PLift.up t] 2 :=
  inWords True [PLift.up t] 2 [PLift.up t, PLift.up t] (Nat.le_refl 2)
    (fun _ _ => List.Mem.head _)
example (t : True) : @words True [PLift.up t, PLift.up t] 1 =
    [[], [PLift.up t], [PLift.up t]] := rfl
example : @words False [] 2 = [[]] := rfl

example : ∀ (A : Type u) (alphabet : List A) n (xs : List A), xs.length ≤ n →
    (∀ x, x ∈ xs → x ∈ alphabet) → xs ∈ listWords alphabet n := inListWords

-- Check both equations of the original ordinary-list enumeration.
example {A : Type u} (alphabet : List A) : listWords alphabet 0 = [[]] := rfl
example {A : Type u} (alphabet : List A) (n : Nat) :
    listWords alphabet (n+1) =
      [] :: alphabet.bind fun x => (listWords alphabet n).map (List.cons x) := by
  unfold listWords
  rw [words, List.map_cons, List.map_bind, List.bind_map]
  simp only [List.map_map, Function.comp_def, List.map_cons, PLift.down_up, List.map_nil]
example : [Nat] ∈ listWords [Nat, Bool] 1 := List.Mem.tail _ (List.Mem.head _)
example : listWords [1, 2] 2 = [[], [1], [1, 1], [1, 2], [2], [2, 1], [2, 2]] := rfl

example : ∀ g p r, finiteRow g p r → r ∈ rows g p := within
example : ∀ g p r d, finiteRow g p r → step g r d → finiteRow g p d := stays
example : ∀ fuel g p (t : Table), NoDup t → (∀ r, r ∈ t → finiteRow g p r) →
    (rows g p).length ≤ fuel + t.length → ∃ u, explore fuel g t = some u := enough
example : ∀ g p post, generate (rows g p).length g p post ≠ .exhausted := terminates
example : ∀ g p post, (∃ i, cert g p post i) ↔
    ∃ t, generate (rows g p).length g p post = .accepted t := Generate.complete

private def emptyPost : Env → Bool
  | [] => true
  | _ => false
private def loopGraph : Code :=
  [[(.bind 0 .scalar,1),(.bind 0 (.loan (0,[])),1)],
   [(.use 0,1),(.last 0,2)],[(.write (0,[]),3)],[]]

example : (match generate 4 loopGraph 0 emptyPost with
    | .accepted t => validate loopGraph 0 emptyPost t = true ∧ t.length = 5
    | _ => False) := Tests.discoversJoinAndLoop
example : generate 3 loopGraph 0 emptyPost = .exhausted := Tests.budgetIsUnknown
example : generate 0 [[(.pass,0)]] 0 emptyPost = .accepted [(0,[])] := Tests.closedSelfLoop
example : generate 0 [[],[(.unknown,1)]] 0 emptyPost = .accepted [(0,[])] :=
  Tests.unreachableUnknown
example : generate 0 [[(.unknown,0)]] 0 emptyPost = .rejected := Tests.reachableUnknown
example : generate 1 [[(.pass,1)]] 0 emptyPost = .rejected := Tests.missingNode
example : generate 1 [[(.bind 0 (.loan (0,[])),1)],[]] 0 emptyPost = .rejected := Tests.failedExit
private def faulty : Code :=
  [[(.bind 0 .scalar,1),(.bind 0 (.loan (0,[])),1)],[(.write (0,[]),2)],[]]
example : generate 4 faulty 0 (fun _ => true) = .rejected := Tests.oneBadArm
example : ∀ i, ¬ cert faulty 0 (fun _ => true) i := Tests.noInvariant

example : (∀ n g p post t, generate n g p post = .accepted t →
      validate g p post t = true ∧ ∀ i, cert g p post i → contains i t) ∧
    (∀ n g p post, generate n g p post = .rejected → ∀ i, ¬ cert g p post i) ∧
    (∀ g p post, generate (rows g p).length g p post ≠ .exhausted) ∧
    (∀ g p post, (∃ i, cert g p post i) ↔
      ∃ t, generate (rows g p).length g p post = .accepted t) := auditClaims

example (x : Nat) (xs : List Nat) : NoDup (x::xs) ↔ x ∉ xs ∧ NoDup xs := Iff.rfl
example : NoDup ([] : Table) := True.intro

end GenerateStatements
