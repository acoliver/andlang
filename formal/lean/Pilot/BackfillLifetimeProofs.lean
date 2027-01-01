import Pilot.BackfillLifetime
import Pilot.BackfillEffectsProofs

set_option autoImplicit false

namespace Core0.Lifetime
open Pilot.Memory Pilot.Ownership CallGraph
open Effects (Trace typed execute)
open Destruction (legal)

theorem planExact (L : Layout) (M : Store) (r : Request) (ok : permitted L M r) :
    plan L M r = some (expected L M r) := by
  cases r with
  | plain => rfl
  | moving p => cases p; simp only [permitted] at ok; simp [plan, expected, ok]
  | replacing p =>
    let x := old L M p
    have run := Destruction.runExact (Destruction.nodes x) [.visit x] rfl
    change legal x = true at ok
    simp [plan, expected, x, ok, run, Destruction.meaning, List.bind] at *
  | leaving p =>
    simp only [permitted] at ok
    simp [plan, expected, ok, Destruction.scopeOrder, Destruction.expected,
      Destruction.bindingOrder, List.bind]
  | popping b =>
    have all : (departing L M b).all (fun item => legal item.2) = true := List.all_eq_true.mpr ok
    simp [plan, expected, all, Destruction.scopeOrder]

theorem drainExact (fails : Nat → Bool) (M : Store) (log es : Trace)
    (commit : Trace → Effects.Outcome Control) :
    drain fails M log es commit = commit (log ++ es) ∨
    ∃ pre id rest, es = pre ++ .user id :: rest ∧
      (∀ e ∈ pre, failing fails e = none) ∧ fails id = true ∧
      drain fails M log es commit = .aborted (.hookPanic id) M (log ++ pre ++ [.user id]) := by
  induction es generalizing log with
  | nil => left; simp [drain]
  | cons e es ih =>
    simp only [drain]
    cases h : failing fails e with
    | some id =>
      cases e <;> simp only [failing] at h <;> try contradiction
      split at h
      · rename_i bad
        cases h
        exact .inr ⟨[], _, es, rfl, by simp, bad, by simp⟩
      · contradiction
    | none =>
      rcases ih (log ++ [e]) with ok | ⟨pre, id, rest, splitEs, clean, bad, abort⟩
      · left; simpa only [List.append_assoc, List.singleton_append] using ok
      · refine .inr ⟨e :: pre, id, rest, by rw [splitEs]; rfl, ?_, bad, ?_⟩
        · intro a mem
          rcases List.mem_cons.mp mem with rfl | m
          · exact h
          · exact clean a m
        · simpa only [List.append_assoc, List.singleton_append] using abort

variable (L : Layout) (fails : Nat → Bool) (g : Program) (post : Value → Facts → Prop)
    (inv : Control → Facts → Prop)

theorem orderedStep (C : closed L g post inv) (k : Control) (M : Store) (log : Trace)
    (T : typed inv k M) :
    let es := expected L M (requestOf (decode g k))
    advance L fails g k M log = execute fails (decode g k) M (log ++ es) ∨
    ∃ pre id rest, es = pre ++ .user id :: rest ∧
      (∀ e ∈ pre, failing fails e = none) ∧ fails id = true ∧
      advance L fails g k M log = .aborted (.hookPanic id) M (log ++ pre ++ [.user id]) := by
  have sound := Effects.progressPreservation fails C.1 log T
  obtain ⟨F, matched, valid⟩ := T
  simp only [advance, planExact L M _ (C.2 k F valid M matched)]
  cases h : execute fails (decode g k) M log with
  | wrong => rw [h] at sound; exact False.elim sound
  | more | done | aborted => exact drainExact fails M log _ (execute fails (decode g k) M)

theorem progressPreservation (C : closed L g post inv) (k : Control) (M : Store) (log : Trace)
    (T : typed inv k M) : Effects.safe post inv (advance L fails g k M log) := by
  rcases orderedStep L fails g post inv C k M log T with ok | ⟨_, _, _, _, _, _, abort⟩
  · rw [ok]
    exact Effects.progressPreservation fails C.1 _ T
  · rw [abort]; exact True.intro

theorem allPrefixes (C : closed L g post inv) (fuel : Nat) (k : Control) (M : Store) (log : Trace)
    (out : Effects.Outcome Control) (T : typed inv k M)
    (run : observe fuel L fails g k M log = some out) : Effects.safe post inv out := by
  induction fuel generalizing k M log with
  | zero => cases run
  | succ n ih =>
    have step := progressPreservation L fails g post inv C k M log T
    rw [observe] at run
    cases h : advance L fails g k M log <;> rw [h] at step run
    case more => exact ih _ _ _ step run
    all_goals cases run; exact step

theorem plainTree (ids : place → Nat) (x : Tree Option) (p : place) :
    legal (project (plain ids) p x) = true := by
  induction x generalizing p with
  | int z => cases z <;> rfl
  | unit u => cases u <;> rfl
  | record a b ha hb =>
    have join (l r : Destruction.Cell) (hl : legal l = true) (hr : legal r = true) :
        legal (pair none l r) = true := by
      have both : (legal l && legal r) = true := by rw [hl, hr]; rfl
      cases l <;> cases r <;> first | rfl | exact both
    exact join _ _ (ha (child p .Fst)) (hb (child p .Snd))

theorem plainSlots (ids : place → Nat) (xs : Store) (b : Nat) :
    ∀ item ∈ bindings (plain ids) b xs, legal item.2 = true := by
  induction xs generalizing b with
  | nil => simp [bindings]
  | cons x xs ih =>
    have head := plainTree ids x (b, [])
    rw [bindings]
    cases h : project (plain ids) (b, []) x <;> rw [h] at head
    case absent => exact ih (b + 1)
    all_goals
      intro item mem
      rcases List.mem_cons.mp mem with rfl | tail
      · exact head
      · exact ih _ _ tail

theorem plainLift (ids : place → Nat) (program : Program) (Q : Value → Facts → Prop)
    (I : Control → Facts → Prop) (graph : Effects.closed Q I (decode program)) :
    closed (plain ids) program Q I := by
  refine ⟨graph, ?_⟩
  intro k _ _ M _
  have oldOk (p : place) : legal (old (plain ids) M p) = true := by
    unfold old
    cases get M p with
    | none => rfl
    | some x => exact plainTree ids x p
  cases requestOf (decode program k) with
  | plain => exact True.intro
  | moving p =>
    obtain ⟨x, fs⟩ := p
    simp only [permitted]
    generalize (x, ([] : path)) = q
    induction fs generalizing q with
    | nil => rfl
    | cons f _ ih => exact ih (child q f)
  | replacing p | leaving p => exact oldOk p
  | popping b => exact plainSlots ids (M.drop b) b

theorem finiteClosed : closed L g post (finite L g post) := by
  constructor
  · rintro k F ⟨n, valid⟩
    cases n with
    | zero => exact False.elim valid
    | succ n =>
      rw [pre] at valid
      exact Effects.widen (fun _ _ h => ⟨n, h⟩) valid.2
  · rintro k F ⟨n, valid⟩
    cases n with
    | zero => exact False.elim valid
    | succ n => rw [pre] at valid; exact valid.1

end Core0.Lifetime
