import Pilot.BackfillEffects

set_option autoImplicit false

namespace Core0.Effects
open Pilot.Memory Pilot.Ownership

theorem clearSound {F : Facts} {M : Store} {p : place} {G : Facts}
    (hm : Matches F M) (clear : clearFacts F p = some G) :
    ∃ N, clearSlot M p = some N ∧ Matches G N := by
  unfold clearFacts at clear
  split at clear
  · next x atP =>
      obtain ⟨u, hu, rel⟩ := relatedGet hm atP
      unfold clearSlot
      rw [hu]
      exact relatedPut hm (by rw [← relatedShape rel]; exact blank (shape x)) clear
  · contradiction

theorem prefixMatch (b : Nat) {F : Facts} {M : Store} (hm : Matches F M) :
    Matches (F.take b) (M.take b) := by
  induction hm generalizing b with
  | nil => simp only [List.take_nil]; exact .nil
  | cons head _ ih =>
    cases b with
    | zero => exact .nil
    | succ n => exact .cons head (ih n)

universe u

variable {K : Sort u}

theorem effectSound (fails : Nat → Bool) {post : Value → Facts → Prop} {inv : K → Facts → Prop}
    {op : Effect K} {F : Facts} {M : Store} (log : Trace)
    (ok : checks post inv op F) (hm : Matches F M) : safe post inv (execute fails op M log) := by
  cases op <;> simp only [checks] at ok <;> simp only [execute]
  case next => exact ⟨F, hm, ok⟩
  case readAtom i c e k =>
    obtain ⟨P, A, t, B, rfl, base, atom, cont⟩ := ok
    obtain ⟨v, N, ran, sv, after⟩ := Core2.guardedAtomSound base hm atom
    rw [ran]
    refine ⟨P ++ B, after, cont v sv ?_⟩
    cases e with
    | lit x =>
      change some (x, _) = some (v, N) at ran
      exact (congrArg Prod.fst (Option.some.inj ran)).symm
    | _ => trivial
  case write =>
    obtain ⟨P, A, B, rfl, base, written, cont⟩ := ok
    obtain ⟨N, ran, after⟩ := Core2.guardedWriteSound base hm written
    rw [ran]
    exact ⟨P ++ B, after, cont⟩
  case retire =>
    obtain ⟨G, cleared, cont⟩ := ok
    obtain ⟨N, ran, after⟩ := clearSound hm cleared
    rw [ran]
    exact ⟨G, after, cont⟩
  case shapeOf =>
    obtain ⟨t, atP, cont⟩ := ok
    obtain ⟨u, hu, rel⟩ := relatedGet hm atP
    rw [hu]
    rw [relatedShape rel] at cont
    exact ⟨F, hm, cont⟩
  case ready =>
    obtain ⟨v, loaded⟩ := readyLoad hm ok.1
    rw [loaded]
    exact ⟨F, hm, ok.2⟩
  case reserve =>
    rw [if_pos (Core2.liveInputsSound hm ok.1)]
    exact ⟨F, hm, ok.2⟩
  case push c d gs slots k =>
    obtain ⟨inputs, _, params, cont⟩ := ok
    rw [if_pos (Core2.liveInputsSound hm inputs), ← Core1.matchesLength hm]
    exact ⟨F ++ Core2.entryFacts d,
      Core1.relatedApp hm (Core1.relatedApp params (Core1.emptyLocalsMatch d.locals)), cont⟩
  case pop b k => exact ⟨F.take b, prefixMatch b hm, ok.2⟩
  case project b c d gs n fs k =>
    obtain ⟨_, inputs, rest⟩ := ok
    have caller := prefixMatch b hm
    cases h : Core1.handed d.parameters d.returns n with
    | none => rw [h] at rest; contradiction
    | some result =>
      obtain ⟨m,t,o⟩ := result
      rw [h] at rest
      obtain ⟨⟨_, pm, input, source, atN, modeEq, _, route⟩, D, scopeEq, cont⟩ := rest
      simp only [Core2.liveSelectorSound caller inputs atN modeEq route, if_true, scopeEq]
      exact ⟨F.take b, caller, cont⟩
  case emit e k =>
    cases e with
    | user n =>
      simp only
      split
      · exact True.intro
      · exact ⟨F, hm, ok⟩
    | _ => exact ⟨F, hm, ok⟩
  case panic => exact ok
  case finish => exact ⟨F, hm, ok⟩

theorem progressPreservation (fails : Nat → Bool) {post : Value → Facts → Prop}
    {inv : K → Facts → Prop} {decode : K → Effect K} (graph : closed post inv decode)
    {k : K} {M : Store} (log : Trace) (start : typed inv k M) :
    safe post inv (execute fails (decode k) M log) := by
  obtain ⟨F, hm, valid⟩ := start
  exact effectSound fails log (graph k F valid) hm

theorem allPrefixes {fails : Nat → Bool} {post : Value → Facts → Prop}
    {inv : K → Facts → Prop} {decode : K → Effect K} (graph : closed post inv decode)
    {fuel : Nat} {k : K} {M : Store} {log : Trace} {out : Outcome K}
    (start : typed inv k M) (run : observe fails decode fuel k M log = some out) :
    safe post inv out := by
  induction fuel generalizing k M log with
  | zero => contradiction
  | succ n ih =>
    have step := progressPreservation fails graph log start
    rw [observe] at run
    cases h : execute fails (decode k) M log <;> rw [h] at step run
    case more => exact ih step run
    all_goals cases run; exact step

theorem widen {post : Value → Facts → Prop} {I J : K → Facts → Prop}
    (sub : ∀ k F, I k F → J k F) {op : Effect K} {F : Facts}
    (ok : checks post I op F) : checks post J op F := by
  cases op <;> simp only [checks] at ok ⊢
  case panic | finish => exact ok
  case next | emit => exact sub _ _ ok
  case readAtom =>
    obtain ⟨P, A, t, B, splitF, base, atom, cont⟩ := ok
    exact ⟨P, A, t, B, splitF, base, atom, fun v sv lit => sub _ _ (cont v sv lit)⟩
  case write =>
    obtain ⟨P, A, B, splitF, base, written, cont⟩ := ok
    exact ⟨P, A, B, splitF, base, written, sub _ _ cont⟩
  case retire | shapeOf =>
    obtain ⟨x, h, cont⟩ := ok
    exact ⟨x, h, sub _ _ cont⟩
  case ready | reserve | pop => exact ⟨ok.1, sub _ _ ok.2⟩
  case push =>
    obtain ⟨inputs, origin, params, cont⟩ := ok
    exact ⟨inputs, origin, params, sub _ _ cont⟩
  case project b c d gs n fs k =>
    refine ⟨ok.1, ok.2.1, ?_⟩
    have rest := ok.2.2
    split
    · next h => rw [h] at rest; exact rest
    · next m t o h =>
        rw [h] at rest
        obtain ⟨sel, D, scopeEq, cont⟩ := rest
        exact ⟨sel, D, scopeEq, sub _ _ cont⟩

theorem finiteClosed (post : Value → Facts → Prop) (decode : K → Effect K) :
    closed post (finite post decode) decode := by
  rintro k F ⟨n, h⟩
  cases n with
  | zero => contradiction
  | succ n => exact widen (I := pre post decode n) (fun _ _ h => ⟨n, h⟩) h

theorem reachableSafe {post : Value → Facts → Prop} {decode : K → Effect K}
    {fails : Nat → Bool} {inv : K → Facts → Prop} (graph : closed post inv decode)
    {k : K} {M : Store} {l : Trace} {j : K} {N : Store} {t : Trace}
    (path : Reaches decode fails k M l j N t) (start : typed inv k M) :
    typed inv j N ∧ safe post inv (execute fails (decode j) N t) := by
  induction path with
  | here k M l => exact ⟨start, progressPreservation fails graph l start⟩
  | step k M l j N t r P u edge _ ih =>
    have step := progressPreservation fails graph l start
    rw [edge] at step
    exact ih step

/- No typing or closure hypothesis: a fault cannot masquerade as an abort. -/
theorem abortSource {fails : Nat → Bool} {op : Effect K} {M : Store} {l : Trace}
    {why : Panics.Reason} {N : Store} {t : Trace}
    (run : execute fails op M l = .aborted why N t) :
    N = M ∧ ((op = .panic why ∧ t = l) ∨
      ∃ id k, op = .emit (.user id) k ∧ fails id = true ∧
        why = .hookPanic id ∧ t = l ++ [.user id]) := by
  cases op <;> simp only [execute] at run
  case panic => cases run; exact ⟨rfl, .inl ⟨rfl, rfl⟩⟩
  case emit e k =>
    cases e with
    | user n =>
      simp only at run
      split at run
      · next failed =>
          cases run
          exact ⟨rfl, .inr ⟨n, k, rfl, failed, rfl, rfl⟩⟩
      · contradiction
    | _ => contradiction
  all_goals repeat' split at run
  all_goals contradiction

end Core0.Effects
