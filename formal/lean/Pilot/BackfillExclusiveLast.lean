import Pilot.BackfillLastCasesStatements

set_option autoImplicit false
namespace Core0.ExclusiveLast
open Pilot.Memory Pilot.Ownership CallGraph CallCases LastCases
open Core2 (authorize protect)

theorem extract_exact (ws : List Live.Writer) (n : Nat) (w : Live.Writer) (rest : List Live.Writer)
    (h : Live.extract n ws = some (w, rest)) :
    w.key = n ∧ ∃ before after, ws = before ++ w :: after ∧ rest = before ++ after := by
  induction ws generalizing rest with
  | nil => cases h
  | cons a ws ih =>
    rw [Live.extract] at h
    split at h
    · rename_i same
      cases h
      exact ⟨(eq_of_beq same).symm, [], ws, rfl, rfl⟩
    · cases e : Live.extract n ws with
      | none => rw [e] at h; cases h
      | some pair =>
        obtain ⟨v, others⟩ := pair
        rw [e] at h
        cases h
        obtain ⟨k, b, c, hw, hr⟩ := ih others e
        exact ⟨k, a :: b, c, congrArg (List.cons a) hw, congrArg (List.cons a) hr⟩

theorem owner_excluded (f : Activation) (extra : loans) (i : intent) (a : access)
    (p : place) (via : List Nat) (w : Live.Writer) (hw : w ∈ f.namesOf.writers)
    (ha : authorize f.layoutOf (protect (effective f) extra) i a = some (p, via)) :
    overlaps p (Core1.localPlace f.layoutOf w.root) = false := by
  have h := (Core2.authorizeParts ha).2
  simp only [effective, guarded, guarding, protect, clear_of, List.all_eq_true] at h
  have locked : (.Exclusive, Core1.localPlace f.layoutOf w.root) ∈
      writerLocks f.layoutOf f.namesOf.writers := List.mem_map.mpr ⟨w, hw, rfl⟩
  specialize h _ (List.mem_append.mpr (.inr (List.mem_append.mpr (.inr
    (List.mem_append.mpr (.inl locked))))))
  cases i <;> simpa using h

def acquire : Job := .watchMut 0 x []
def set9 : Job := .setMut 0 (.int 9)
def indexed := graph
  [.eval (.atom (.lit (.int 1))) (.indexMut 0 x 1), .perform set9 2,
   .readMut 0 (.ignore 3), .perform (.lastMut 0) 4,
   .perform (.assign (.Owner (fieldPlace .Fst)) (.lit (.int 8))) 5, ret]

theorem writes_selected : run indexed never pairStore =
    some (.done (.int 7) [occupied (.record (.int 8) (.int 9))] []) := rfl

theorem indexed_conflict : run (graph [.eval (.atom (.lit (.int 1))) (.indexMut 0 x 1),
    .perform (.inspect (.copyInt (.Owner (fieldPlace .Fst)))) 2, ret]) never pairStore =
    some .wrong := rfl

theorem two_disjoint : run (chain [.watchMut 0 (fieldPlace .Fst) [],
    .watchMut 1 (fieldPlace .Snd) [], set9, .lastMut 0, .setMut 1 (.int 8), .lastMut 1])
    never pairStore = some (.done (.int 7) [occupied (.record (.int 9) (.int 8))] []) := rfl

theorem duplicate_key : run (chain [.watchMut 0 (fieldPlace .Fst) [],
    .watchMut 0 (fieldPlace .Snd) []]) never pairStore = some .wrong := rfl

theorem competing (post : Value → Facts → Prop) : ¬ certified (chain [acquire, watch]) post 0 full :=
  noCertificate _ post rfl

theorem premature (post : Value → Facts → Prop) :
    ¬ certified (chain [acquire, .lastMut 0, set9]) post 0 full := noCertificate _ post rfl

theorem delayed (post : Value → Facts → Prop) : ¬ certified (graph [.openRegion .block 1,
    .perform acquire 2, .defer [set9] 3, .perform (.lastMut 0) 4, ret]) post 0 full :=
  noCertificate _ post rfl

def reuse (release : Bool) : Program :=
  ⟨[(view, 6)], ([.perform acquire 1, .perform set9 2, .readMut 0 (.ignore 3),
    if release then .perform (.lastMut 0) 4 else .eval (.call 0 [lend]) (.bindView 5),
    .eval (.call 0 [lend]) (.bindView 5), .eval (.atom (.copyInt via)) .give,
    .returnView 0 []] : List Node).get?, fun _ => none⟩

theorem still_exclusive (post : Value → Facts → Prop) : ¬ certified (reuse false) post 0 full :=
  noCertificate _ post rfl

theorem reused : run (reuse true) never initial = some (.done (.int 9) [occupied (.int 9)] []) := rfl

theorem reuse_checks : certified (reuse true) intResult 0 full := by
  apply finiteEntry _ _ _ _ 40
  refine ⟨⟨.int true, rfl, rfl⟩, ⟨.int true, rfl, rfl⟩, ?_⟩
  refine ⟨[], full, full, rfl, rfl, ⟨⟨x, [], rfl⟩,
    .owner (p := x) (via := []) (old := .int true) rfl rfl rfl rfl⟩, ?_⟩
  refine ⟨[], full, intTy, full, rfl, rfl, ⟨rfl, .copy (p := x) (via := []) rfl rfl⟩, ?_⟩
  intro _ _ _
  refine ⟨viewInputs, viewInputs, ?_, All₂.cons (.int (by intro h; cases h)) .nil, ?_⟩
  · refine ⟨(by intro h; cases h), .cons (by simp) .nil, ?_⟩
    intro i hi
    change i ∈ [0] at hi
    simp only [List.mem_singleton] at hi
    subst i
    exact ⟨.byMut, intTy, .Exclusive, rfl, rfl, rfl⟩
  · refine ⟨Nat.le_succ 1, viewInputs, ?_, ?_⟩
    · exact ⟨List.Mem.head _, .byMut, intTy, .Exclusive, rfl, rfl, rfl, rfl⟩
    · refine ⟨_, rfl, ?_⟩
      refine ⟨[], full, intTy, full, rfl, rfl, ⟨rfl, .copy (p := x) (via := [0]) rfl rfl⟩, ?_⟩
      intro z hz _
      exact ⟨hz, rfl⟩

theorem private_exclusion (f : Activation) (n : Nat) (c : Core2.Scope) (a : access)
    (extra : loans) (i : intent) (p : place) (via : List Nat) (w : Live.Writer)
    (rest : List Live.Writer) (other : Live.Writer)
    (e : Live.extract n f.namesOf.writers = some (w, rest))
    (h : privateAccess f n = some (c, a)) (mem : other ∈ rest)
    (auth : authorize f.layoutOf (protect c extra) i a = some (p, via)) :
    overlaps p (Core1.localPlace f.layoutOf other.root) = false := by
  rw [privateAccess, e] at h
  cases h
  exact owner_excluded (rename f (Live.replace f.namesOf rest)) extra i _ p via other mem auth

theorem indexed_checks : certified indexed (fun v F => v = .int 7 ∧ F = pairFacts) 0 pairFacts := by
  apply finiteEntry _ _ _ _ 40
  refine ⟨[], pairFacts, intTy, pairFacts, rfl, rfl, ⟨rfl, .literal⟩, ?_⟩
  intro v _ hv
  change v = .int 1 at hv
  subst v
  refine ⟨_, rfl, ⟨mark true pair, rfl, rfl, rfl⟩, ⟨.int true, rfl, rfl⟩, ?_⟩
  refine ⟨[], pairFacts, pairFacts, rfl, rfl, ⟨⟨fieldPlace .Snd, [], rfl⟩,
    .owner (p := fieldPlace .Snd) (via := []) (old := .int true) rfl rfl rfl rfl⟩, ?_⟩
  refine ⟨[], pairFacts, intTy, pairFacts, rfl, rfl,
    ⟨rfl, .copy (p := fieldPlace .Snd) (via := []) rfl rfl⟩, ?_⟩
  intro _ _ _
  refine ⟨[], pairFacts, intTy, pairFacts, rfl, rfl, ⟨rfl, .literal⟩, ?_⟩
  intro w _ hw
  change w = .int 8 at hw
  subst w
  refine ⟨[], pairFacts, pairFacts, rfl, rfl, ⟨⟨fieldPlace .Fst, [], rfl⟩,
    .owner (p := fieldPlace .Fst) (via := []) (old := .int true) rfl rfl rfl rfl⟩, ?_⟩
  refine ⟨[], pairFacts, intTy, pairFacts, rfl, rfl, ⟨rfl, .literal⟩, ?_⟩
  intro z _ hz
  exact ⟨hz, rfl⟩

end Core0.ExclusiveLast
