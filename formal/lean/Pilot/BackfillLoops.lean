import Pilot.BackfillCallCasesProofs
import Pilot.BackfillModules

set_option autoImplicit false

namespace Core0.Loops
open Pilot.Memory Pilot.Ownership CallGraph CallCases Modular Modules
open Core2 (emptyScope calleeLayout)

-- The two branches can reach the cut at different depths.
def leg (g : Program) (D : Domain) (post : Spec) (E cut : Pred) : Nat → Pred
  | 0 => cut
  | n+1 => fun k F => cut k F ∨ obligation g D post E (leg g D post E cut n) (decode g k) F

theorem inductionAtCut (g : Program) (D : Domain) (post : Spec) (E cut : Pred) (k : Control) (F : Facts)
    (loop : ∀ j G, cut j G → ∃ n, obligation g D post E (leg g D post E cut n) (decode g j) G)
    (entry : ∃ n, leg g D post E cut n k F) : proves g D post E k F := by
  refine ⟨fun j G => ∃ n, leg g D post E cut n j G, entry, ?_⟩
  rintro j G ⟨n, h⟩
  have step : ∃ m, obligation g D post E (leg g D post E cut m) (decode g j) G := by
    cases n with
    | zero => exact loop j G h
    | succ m => exact Or.elim h (loop j G) (fun t => ⟨m, t⟩)
  obtain ⟨m, hm⟩ := step
  exact grow g D post E (leg g D post E cut m) _ _ _ (fun _ _ t => ⟨m, t⟩) hm

def d : Core2.Definition := ⟨[], .owned intTy, [intTy], .skip, .returnOwned (.atom unit)⟩

def emptyCall : Domain := fun _ _ P c gs _ => P = [] ∧ c = emptyScope ∧ gs = []

def header (s : Saved) (tail : List Saved) : Control :=
  ⟨⟨calleeLayout 0 d, emptyScope, [⟨.block, emptyScope, [.hook 2]⟩], Live.empty⟩,
    s :: tail, .atPc 6⟩

def invariant (s : Saved) (tail : List Saved) : Pred := fun k F => k = header s tail ∧ F = full

theorem body : functionOk loops emptyCall d 3 := by
  rintro P c gs ⟨f, sig, grants, dst⟩ tail ⟨rfl, rfl, rfl⟩ _ hs hg _
  change sig = d at hs
  change grants = [] at hg
  subst sig grants
  let s : Saved := ⟨f, d, [], dst⟩
  apply inductionAtCut loops emptyCall impossible (ResultAt [] s tail) (invariant s tail)
  · rintro j G ⟨rfl, rfl⟩
    refine ⟨48, ?_⟩
    repeat refine Or.inr ?_
    refine ⟨[], full, intTy, full, rfl, rfl, ⟨rfl, .copy (p := x) (via := []) rfl rfl⟩, ?_⟩
    intro v hv _
    obtain ⟨z, rfl⟩ := intForm v hv
    refine Or.inr ?_
    let iter : Region := ⟨.iter 6 10, emptyScope, [.hook 3, .assign (.Owner x) (.lit (.int 1))]⟩
    let frame := { (header s tail).here with regions := iter :: (header s tail).here.regions }
    change leg loops emptyCall impossible (ResultAt [] s tail) (invariant s tail) 44
      ⟨frame, s :: tail, .atPc (if z == 0 then 11 else 9)⟩ full
    split
    · -- Continue drains the iteration before returning to the header.
      repeat refine Or.inr ?_
      refine ⟨[], full, intTy, full, rfl, rfl, ⟨rfl, .literal⟩, ?_⟩
      intro w _ hw
      change w = .int 1 at hw
      subst w
      refine Or.inr ⟨[], full, full, rfl, rfl, ⟨⟨x, [], rfl⟩,
        .owner (p := x) (via := []) (old := .int true) rfl rfl rfl rfl⟩, ?_⟩
      exact Or.inr (Or.inr (Or.inl ⟨rfl, rfl⟩))
    · -- Break saves 7, runs the same assignment, then installs the saved value.
      repeat refine Or.inr ?_
      refine ⟨[], full, intTy, full, rfl, rfl, ⟨rfl, .literal⟩, ?_⟩
      intro b _ hb
      change b = .int 7 at hb
      subst b
      repeat refine Or.inr ?_
      refine ⟨[], full, intTy, full, rfl, rfl, ⟨rfl, .literal⟩, ?_⟩
      intro w _ hw
      change w = .int 1 at hw
      subst w
      refine Or.inr ⟨[], full, full, rfl, rfl, ⟨⟨x, [], rfl⟩,
        .owner (p := x) (via := []) (old := .int true) rfl rfl rfl rfl⟩, ?_⟩
      repeat refine Or.inr ?_
      refine ⟨[], full, full, rfl, rfl, ⟨⟨x, [], rfl⟩,
        .owner (p := x) (via := []) (old := .int true) rfl rfl rfl rfl⟩, ?_⟩
      change leg loops emptyCall impossible (ResultAt [] s tail) (invariant s tail) 32
        ⟨(header s tail).here, s :: tail, .atPc 10⟩ full
      repeat refine Or.inr ?_
      refine ⟨[], full, intTy, full, rfl, rfl, ⟨rfl, .copy (p := x) (via := []) rfl rfl⟩, ?_⟩
      intro r hr _
      obtain ⟨i, rfl⟩ := intForm r hr
      repeat refine Or.inr ?_
      exact ⟨Nat.zero_le _, ResultAt.byValue intTy (.int i) rfl rfl⟩
  · -- Entry initializes the vacant local before the first test.
    refine ⟨16, ?_⟩
    repeat refine Or.inr ?_
    refine ⟨[], [.int false], intTy, [.int false], rfl, rfl, ⟨rfl, .literal⟩, ?_⟩
    intro v _ hv
    change v = .int 0 at hv
    subst v
    exact Or.inr ⟨[], [.int false], full, rfl, rfl, ⟨⟨x, [], rfl⟩,
      .owner (p := x) (via := []) (old := .int false) rfl rfl rfl rfl⟩, Or.inl ⟨rfl, rfl⟩⟩

theorem loopCertificate : certified loops output 0 [] := by
  apply link loops emptyCall
  · intro fn pc mem
    change (fn, pc) ∈ [(d, 3)] at mem
    simp only [List.mem_singleton, Prod.mk.injEq] at mem
    obtain ⟨rfl, rfl⟩ := mem
    exact body
  · apply segments loops emptyCall output root root
    · intro _ _ h
      exact False.elim h
    refine ⟨24, noInputs, noInputs, True.intro, All₂.nil, ?_⟩
    let caller : Activation := ⟨Core1.mainLayout, emptyScope, [⟨.block, emptyScope, [.hook 1]⟩], Live.empty⟩
    refine ⟨3, ⟨caller, d, [], .give⟩, [], List.Mem.head _, ⟨rfl, rfl, rfl⟩, noInputs,
      rfl, rfl, rfl, rfl, True.intro, ?_⟩
    intro k F ret
    cases ret with
    | byValue t v sig hv =>
      change Core1.Result.owned intTy = .owned t at sig
      cases sig
      exact ⟨hv, rfl⟩
    | byView _ _ _ _ _ _ _ sig | byScoped _ _ _ _ _ _ _ _ _ sig => cases sig

-- Independent observations of the executable fixture.
def program : Program := loops

theorem receivesAtLoopExit : program.receive 10 = some (.Owner x, 10) := rfl

theorem terminatingTrace : run program never [] =
    some (.done (.int 7) [] ([3, 3, 2, 1].map Destruction.Event.user)) := by
  exact loopTrace

end Core0.Loops
