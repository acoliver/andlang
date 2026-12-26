import Pilot.BackfillGraphLoopFrame
import Pilot.BackfillModular

set_option autoImplicit false

namespace Core0.GraphLoop
open Pilot.Memory Pilot.Ownership CallGraph GraphCheck GraphForward GraphScope GraphRegion GraphView GraphJobs GraphNested
open Core1 (Grant)
open Core2 (Definition Scope)
open Core0.Modular (Domain Spec Pred obligation)

variable (g : Program) (d0 : Definition) (rows : List GraphJobs.Row7)
variable (P : Facts) (c : Scope) (gs0 : List (Option Grant)) (stack : List Saved)
variable (give : Kont) (post : Spec) (exit : Pred)
variable (Inputs : Core2.inputsOk P c d0 gs0) (Disjoint : disjointGrants gs0)
variable (Nodes : rows.all (GraphJobs.node7Ok g d0 rows give) = true)

namespace Stable7
abbrev TAt' (pc : Nat) (G : Facts) (ls : List GraphJobs.LJ) :=
  @Frame7.inv7.atPc g d0 rows P c gs0 stack give pc G ls
end Stable7

/-- A validated graph-loop row discharges the modular obligation at its PC. -/
theorem ob_at (lockH : ∀ ls n fs, viewOk d0 n fs = true → ∃ L,
      CallGraph.nodeStep (GraphJobs.frame7 d0 P c gs0 ls []) stack (.returnView n fs) =
        .next ⟨GraphJobs.frame7 d0 P c gs0 ls [], stack, .unwind (.viewResult n fs) L⟩)
    (pc : Nat) (G : Facts) (ls : List GraphJobs.LJ)
    (In : ((pc, G), ls) ∈ rows) :
    obligation g GraphForward.disj post exit (Frame7.inv7 g d0 rows P c gs0 stack give)
      (CallGraph.decode g ⟨GraphJobs.frame7 d0 P c gs0 ls [], stack, .atPc pc⟩) (P ++ G) := by
  unfold obligation
  have node := List.all_eq_true.mp Nodes _ In
  rw [GraphJobs.node7Ok, Bool.and_eq_true] at node
  obtain ⟨wf, node⟩ := node
  have w := wflbSpec _ _ wf
  split at node <;> try contradiction
  · rename_i e dst code
    split at node
    · rename_i q
      cases e with
      | atom => contradiction
      | call fn args =>
        simp only [CallGraph.decode, code, CallGraph.dispatchNode, CallGraph.nodeStep,
          CallGraph.publicSink, if_true, Modular.route, Effects.checks]
        exact Frame7.inv7.computeView ls fn args q G w node
    rw [Bool.and_eq_true] at node
    simp only [CallGraph.decode, code, CallGraph.dispatchNode, CallGraph.nodeStep,
      node.1, if_true, Modular.route, Effects.checks]
    exact Frame7.inv7.compute ls [] e dst _ G w
      (.top dst) (by simp [GraphNested.VS]) node.2
  · rename_i b q code
    simp only [CallGraph.decode, code, CallGraph.dispatchNode, CallGraph.nodeStep,
      Modular.route, Effects.checks]
    exact Frame7.inv7.atPc q G ((.lOpen b, []) :: ls)
      (GraphJobs.present7In _ _ _ _ node)
  · rename_i m a q code
    split at node <;> try contradiction
    rename_i s ch auth
    rw [Bool.and_eq_true] at node
    obtain ⟨real, via, _⟩ := sauthSound P c d0 gs0 Inputs Disjoint
      (ls.map Prod.fst) m a s ch w auth
    change Core2.authorize (GraphJobs.frame7 d0 P c gs0 ls []).layoutOf
      (CallGraph.effective (GraphJobs.frame7 d0 P c gs0 ls [])) (borrow_intent m) a =
        some (rplace (I5 d0 P) (C5 c gs0) s,
          rviaChain (C5 c gs0) ch) at real
    simp only [CallGraph.decode, code, CallGraph.dispatchNode, CallGraph.nodeStep, real,
      Modular.route, Effects.checks]
    exact ⟨srcReadySound P c d0 gs0 Inputs G m s via node.1,
      Stable7.TAt' g d0 rows P c gs0 stack give q G
        ((.lChild m s ch [(m,s)], []) :: ls) (GraphJobs.present7In _ _ _ _ node.2)⟩
  · rename_i q code
    cases ls with
    | nil => contradiction
    | cons entry tail =>
      obtain ⟨l,js⟩ := entry
      cases l <;> cases js <;> try contradiction
      rename_i m src ch fp
      simp only [decode,code,dispatchNode,nodeStep]
      rw [Steps.endChild7 d0 P c gs0 m src ch fp tail]
      exact Frame7.inv7.atPc q G ((.lHidden,[]) :: tail) (present7In _ _ _ _ node)
  · rename_i slot q code
    cases ls with
    | nil => contradiction
    | cons pair tail =>
      obtain ⟨l,js⟩ := pair
      simp only [decode,code,dispatchNode]
      rw [Steps.declareStep d0 P c gs0 stack l js tail slot q]
      exact Frame7.inv7.atPc q G ((l,declare slot js) :: tail) (present7In _ _ _ _ node)
  · rename_i body q code
    rw [Bool.and_eq_true] at node
    obtain ⟨ord,node⟩ := node
    cases ls with
    | nil => contradiction
    | cons pair tail =>
      obtain ⟨l,js⟩ := pair
      simp only [decode,code,dispatchNode]
      rw [Steps.deferStep d0 P c gs0 stack l js tail body q ord]
      exact Frame7.inv7.atPc q G ((l,body ++ js) :: tail) (present7In _ _ _ _ node)
  · rename_i a q code
    rw [Bool.and_eq_true] at node
    obtain ⟨ordered, node⟩ := node
    simp only [CallGraph.decode, code, CallGraph.dispatchNode, CallGraph.nodeStep, ordered,
      Modular.route, Effects.checks]
    exact Frame7.inv7.jobs ls [a] [] (.atPc q) false (fun H => present7 rows q H ls) G w
      (.atPc q) node
  · rename_i q code
    simp only [CallGraph.decode, code, CallGraph.dispatchNode, CallGraph.nodeStep,
      Modular.route, Effects.checks]
    exact Frame7.inv7.unwind ls (.fall q) [] G w
      (fun _ => rfl) node
  · rename_i code
    simp only [CallGraph.decode, code, CallGraph.dispatchNode, CallGraph.nodeStep,
      Modular.route, Effects.checks]
    exact Frame7.inv7.unwind ls .again [] G w
      (fun _ => rfl) node
  · rename_i n fs code
    rw [Bool.and_eq_true] at node
    obtain ⟨ok, unw⟩ := node
    obtain ⟨L, step⟩ := lockH ls n fs ok
    simp only [CallGraph.decode, code, CallGraph.dispatchNode, step,
      Modular.route, Effects.checks]
    exact Frame7.inv7.unwind ls (.viewResult n fs) L G w
      (by intro h; simp [GraphJobs.isView, GraphJobs.symWhy] at h) unw

end Core0.GraphLoop
