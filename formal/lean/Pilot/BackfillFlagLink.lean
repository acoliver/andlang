import Pilot.BackfillFlags
import Pilot.BackfillModular

set_option autoImplicit false
namespace Core0.FlagLink
open Pilot.Memory Pilot.Ownership CallGraph
open Modular (Pred Domain Spec obligation compatible entry impossible ResultAt sub root)

variable (layout : Lifetime.Layout) (R : Flags.refinement)

def stable (g : Program) (D : Domain) (post : Spec) (exit L : Pred) :=
  ∀ k F, L k F → Flags.valid layout g R k ∧ obligation g D post exit L (decode g k) F

def proves (g : Program) (D : Domain) (post : Spec) (exit : Pred) (k : Control) (F : Facts) :=
  ∃ L : Pred, L k F ∧ stable layout R g D post exit L

def function_ok (g : Program) (D : Domain) (d : Core2.Definition) (pc : Nat) :=
  ∀ P c gs s tail, D d pc P c gs (incoming [s]) → Core2.inputsOk P c d gs →
    s.signature = d → s.grants = gs → compatible P s →
    proves layout R g D impossible (ResultAt P s tail) (entry d pc P c gs s tail) (P ++ Core2.entryFacts d)

def library (g : Program) (D : Domain) :=
  ∀ d pc, (d, pc) ∈ g.functions → function_ok layout R g D d pc

inductive linked (g : Program) (D : Domain) (post : Spec) : Control → Facts → Prop where
  | Attach (Q : Spec) (E L : Pred) (k F) : (∀ v G, Q v G → post v G) →
      stable layout R g D Q E L → (∀ j G, E j G → linked g D post j G) →
      L k F → linked g D post k F

theorem link_closed (g : Program) (D : Domain) (post : Spec) (lib : library layout R g D) :
    Flags.closed layout g post (linked layout R g D post) R := by
  constructor
  · rintro k F ⟨Q, E, L, k, F, inc, body, back, here⟩
    have inside : sub L (linked layout R g D post) := fun j G hj => .Attach Q E L j G inc body back hj
    refine Modular.changePost Q post _ _ _ inc (Effects.widen ?_ (body k F here).2)
    cases decode g k
    case push =>
      rintro j G ⟨pc, s, tail, mem, dom, inputs, sig, gr, rfl, rfl, compat, resume⟩
      obtain ⟨B, start, valid⟩ := lib _ _ mem _ _ _ s tail dom inputs sig gr compat
      exact .Attach impossible (ResultAt F s tail) B _ _ (fun _ _ h => False.elim h) valid
        (fun u A r => inside u A (resume u A r)) start
    all_goals first | exact inside | exact back
  · rintro k F ⟨_, _, _, k, F, _, body, _, here⟩
    exact (body k F here).1

theorem link (g : Program) (D : Domain) (post : Spec) (pc : Nat) (F : Facts)
    (lib : library layout R g D) (h : proves layout R g D post root (CallGraph.start pc) F) :
    ∃ inv : Pred, inv (CallGraph.start pc) F ∧ Flags.closed layout g post inv R := by
  obtain ⟨L, here, ok⟩ := h
  exact ⟨linked layout R g D post, .Attach post root L _ _ (fun _ _ h => h) ok
    (fun _ _ h => False.elim h) here, link_closed layout R g D post lib⟩

def path (g : Program) (D : Domain) (post : Spec) (E : Pred) : Nat → Pred
  | 0 => fun _ _ => False
  | n+1 => fun k F => Flags.valid layout g R k ∧
      obligation g D post E (path g D post E n) (decode g k) F

theorem straight (g : Program) (D : Domain) (post : Spec) (E : Pred) (k : Control) (F : Facts)
    (h : ∃ n, path layout R g D post E n k F) : proves layout R g D post E k F := by
  refine ⟨fun j G => ∃ n, path layout R g D post E n j G, h, ?_⟩
  rintro j G ⟨n, step⟩
  cases n with
  | zero => cases step
  | succ n => exact ⟨step.1, Modular.grow g D post E (path layout R g D post E n) _ _ _
      (fun _ _ t => ⟨n, t⟩) step.2⟩

end Core0.FlagLink
