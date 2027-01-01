import Pilot.BackfillCallCases
import Pilot.BackfillCallGraphProofs

set_option autoImplicit false

namespace Core0.CallCases
open Pilot.Memory Pilot.Ownership CallGraph
open Core1 (lendGrant)
open Core2 (emptyScope inputsOk protect)

theorem noInputs : inputsOk [] emptyScope plain [] := by
  refine ⟨?_, ?_, ?_⟩
  · intro g h
    cases h
  · intro guard h
    cases h
  · intro n pm t m h
    cases n <;> cases h

theorem finiteEntry (g : Program) (post : Value → Facts → Prop) (p : Nat) (F : Facts) (n : Nat)
    (h : Effects.pre post (decode g) n (CallGraph.start p) F) : certified g post p F :=
  ⟨Effects.finite post (decode g), ⟨n, h⟩, Effects.finiteClosed post (decode g)⟩

-- Reduction of pre skips administrative steps and exposes the obligations
-- at reserve, push, readAtom and pop. The literal fixes the saved result.
theorem nestedChecks : certified nested seven 0 [] := by
  apply finiteEntry _ _ _ _ 36
  refine ⟨noInputs, noInputs, True.intro, All₂.nil, ?_⟩
  refine ⟨[], [], intTy, [], rfl, rfl, ⟨rfl, .literal⟩, ?_⟩
  intro v _ hv
  change v = .int 7 at hv
  subst v
  exact ⟨Nat.le_refl 0, rfl, rfl⟩

theorem calleeFirst : run nested never [] =
    some (.done (.int 7) [] ([2, 3, 1].map Destruction.Event.user)) := rfl

theorem noUnwinding : run nested (fun n => 2 == n) [] =
    some (.aborted (.hookPanic 2) [] [.user 2]) := rfl

theorem viewInputs : inputsOk full emptyScope view gs := by
  refine ⟨?_, ?_, ?_⟩
  · intro g hg guard h
    change g ∈ [lendGrant .Exclusive x []] at hg
    simp only [List.mem_singleton] at hg
    subst g
    change guard ∈ [(.Exclusive, x)] at h
    simp only [List.mem_singleton] at h
    subst guard
    exact Nat.zero_lt_succ 0
  · intro guard h
    cases h
  · intro n pm t m hp hm
    match n with
    | 0 =>
      cases hp
      cases hm
      exact ⟨lendGrant .Exclusive x [], [0], rfl, rfl, rfl, .int true, rfl, rfl, rfl⟩
    | 1 | _+2 => cases hp

theorem returnedViewChecks : certified (returning [.hook 4]) intResult 0 full := by
  apply finiteEntry _ _ _ _ 32
  refine ⟨viewInputs, viewInputs, ?_, ?_, ?_⟩
  · refine ⟨(by intro h; cases h), .cons (by simp) .nil, ?_⟩
    intro i hi
    change i ∈ [0] at hi
    simp only [List.mem_singleton] at hi
    subst i
    exact ⟨.byMut, intTy, .Exclusive, rfl, rfl, rfl⟩
  · exact All₂.cons (.int (by intro h; cases h)) .nil
  -- After cleanup, project the shared view from the exclusive input.
  · refine ⟨Nat.le_succ 1, viewInputs, ?_, ?_⟩
    · exact ⟨List.Mem.head _, .byMut, intTy, .Exclusive, rfl, rfl, rfl, rfl⟩
    · refine ⟨_, rfl, ?_⟩
      refine ⟨[], full, intTy, full, rfl, rfl, ⟨rfl, .copy (p := x) (via := [0]) rfl rfl⟩, ?_⟩
      intro v hv _
      exact ⟨hv, rfl⟩

theorem viewAfterCleanup : run (returning [.hook 4]) never initial =
    some (.done (.int 4) initial [.user 4]) := rfl

theorem savedOriginProtected : run (returning [overwrite]) never initial = some .wrong := rfl

theorem matchesInitial : Matches full initial :=
  All₂.cons (.int (fun _ => ⟨4, rfl⟩)) .nil

theorem noCertificate (g : Program) (post : Value → Facts → Prop)
    (bad : run g never initial = some .wrong) : ¬ certified g post 0 full :=
  fun cert => graphSafety g post 0 full cert never 80 initial .wrong matchesInitial bad

theorem cannotWriteReturnedOrigin (post : Value → Facts → Prop) :
    ¬ certified (returning [overwrite]) post 0 full :=
  noCertificate _ post savedOriginProtected

theorem nestedRead : run (twoPhase .byBorrow) never initial =
    some (.done (.int 4) initial []) := rfl

theorem nestedWriter (post : Value → Facts → Prop) : ¬ certified (twoPhase .byMut) post 0 full :=
  noCertificate _ post rfl

theorem receiverInputs : inputsOk full emptyScope receiver (gs ++ [none]) := by
  refine ⟨viewInputs.1, viewInputs.2.1, ?_⟩
  intro n pm t m hp hm
  match n with
  | 0 =>
    cases hp
    cases hm
    exact ⟨lendGrant .Exclusive x [], [0], rfl, rfl, rfl, .int true, rfl, rfl, rfl⟩
  | 1 => cases hp; cases hm
  | 2 | _+3 => cases hp

theorem readerInputs : inputsOk full (protect emptyScope [(.Shared, x)])
    (argumentReader .byBorrow) [some (lendGrant .Shared x [])] := by
  refine ⟨?_, ?_, ?_⟩
  · intro g hg guard h
    change g ∈ [lendGrant .Shared x []] at hg
    simp only [List.mem_singleton] at hg
    subst g
    change guard ∈ [(.Shared, x)] at h
    simp only [List.mem_singleton] at h
    subst guard
    exact Nat.zero_lt_succ 0
  · intro guard h
    change guard ∈ [(.Shared, x)] at h
    simp only [List.mem_singleton] at h
    subst guard
    exact Nat.zero_lt_succ 0
  · intro n pm t m hp hm
    match n with
    | 0 =>
      cases hp
      cases hm
      exact ⟨lendGrant .Shared x [], [0], rfl, rfl, rfl, .int true, rfl, rfl, rfl⟩
    | 1 | _+2 => cases hp

theorem nestedReadChecks : certified (twoPhase .byBorrow) intResult 0 full := by
  apply finiteEntry _ _ _ _ 42
  refine ⟨receiverInputs, readerInputs, readerInputs, True.intro, ?_, ?_⟩
  · exact All₂.cons (.int (by intro h; cases h)) .nil
  refine ⟨full, [.int false], intTy, [.int false], rfl, rfl,
    ⟨rfl, .copy (p := x) (via := [0]) rfl rfl⟩, ?_⟩
  intro v hv _
  cases v with
  | unit | record => cases hv
  | int z =>
    -- Activate only after the reader returns. Its integer occupies slot 1.
    refine ⟨Nat.le_succ 1, receiverInputs, True.intro, ?_, ?_⟩
    · exact All₂.cons (.int (by intro h; cases h)) (.cons (.int (fun _ => ⟨z, rfl⟩)) .nil)
    refine ⟨full, [.int false, .int true], intTy, [.int false, .int true], rfl, rfl,
      ⟨rfl, .copy (p := (2, [])) (via := []) rfl rfl⟩, ?_⟩
    intro w hw _
    cases w with
    | unit | record => cases hw
    | int => exact ⟨Nat.le.step (Nat.le_succ 1), rfl, rfl⟩

theorem loopTrace : run loops never [] =
    some (.done (.int 7) [] ([3, 3, 2, 1].map Destruction.Event.user)) := rfl

end Core0.CallCases
