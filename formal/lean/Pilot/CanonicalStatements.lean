import Pilot.Canonical

open Origins Generate Canonical

example (e f : Env) : same (some e) (some f) = Permutation e f := rfl
example : same none none = True := rfl
example (e : Env) : same (some e) none = False := rfl
example (e : Env) : same none (some e) = False := rfl
example : ordered [] = True := rfl
example (a : Nat × Origin) (e : Env) :
    ordered (a::e) = (ordered e ∧ ∀ b ∈ e, a.1 < b.1) := rfl

example : ∀ (e : Env) n o, Core1.NoDup (e.map Prod.fst) → (n,o) ∈ e →
    lookup n e = some o := lookupOfMember
example : ∀ e f : Env, unique e → Permutation e f → ∀ n, lookup n e = lookup n f := lookupPerm
example : ∀ n e f, Permutation e f → Permutation (forget n e) (forget n f) := forgetPerm
example : ∀ n o e f, Permutation e f → Permutation (Origins.bind n o e) (Origins.bind n o f) :=
  bindPerm
example : ∀ (test : Nat × Origin → Bool) (e f : Env), Permutation e f →
    e.all test = f.all test := allPerm
example : ∀ (e f : Env), Core1.NoDup (e.map Prod.fst) → Permutation e f →
    ∀ a : Op, same (transfer e a) (transfer f a) := transferPerm

example : ∀ n o e, ordered e → n ∉ e.map Prod.fst → ordered (Origins.insert n o e) := insertOrdered
example : ∀ n e, ordered e → ordered (forget n e) := forgetOrdered
example : ∀ (e : Env) (a : Op) (f : Env), ordered e → transfer e a = some f → ordered f :=
  transferOrdered
example : ∀ e f : Env, ordered e → ordered f → Permutation e f → e = f := canonical

example : ∀ (fuel : Nat) (g : Code) (entry : Nat) (post : Env → Bool) (t : Table),
    generate fuel g entry post = .accepted t → validate g entry post t = true ∧
    ∀ i : Invariant, Certificate (graphOf g) entry (fun e => post e = true) i →
      ∀ p e, (p,e) ∈ t → i p e := generated
example : ∀ (fuel : Nat) (g : Code) (entry : Nat) (post : Env → Bool) (t : Table),
    generate fuel g entry post = .accepted t → ∀ p e, (p,e) ∈ t → ordered e := generatedOrdered
example : [1,2,3,4].map count = [5,9,13,17].map some := sharedRows
example : transfer [(0,.scalar),(0,.loan (0,[]))] (.assignView 1 0) ≠
    transfer [(0,.loan (0,[])),(0,.scalar)] (.assignView 1 0) := duplicateNamesAreObservable

-- A closed frontier needs no fuel. Failed transfers are still checked by validate.
example : generate 0 [[]] 0 (fun _ => true) = .accepted [(0,[])] := rfl
example : generate 0 [[(.pass,1)],[]] 0 (fun _ => true) = .exhausted := rfl
example : generate 1 [[(.unknown,1)],[]] 0 (fun _ => true) = .rejected := rfl
example : generate 1 [[]] 0 (fun _ => false) = .rejected := rfl
