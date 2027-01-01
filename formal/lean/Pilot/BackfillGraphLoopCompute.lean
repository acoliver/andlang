import Pilot.BackfillGraphLoopReserve

set_option autoImplicit false

namespace Core0.GraphLoop
open Pilot.Memory Pilot.Ownership CallGraph GraphCheck GraphForward GraphScope GraphRegion GraphView GraphJobs GraphNested
open Core1 (Grant)
open Core2 (Argument Definition Expression Scope inputsOk)
open Core0.Modular (Domain Spec Pred)

section Compute7
variable (g : Program) (d0 : Definition) (rows : List GraphJobs.Row7) (P : Facts) (c : Scope)
  (gs0 : List (Option Grant)) (stack : List Saved) (give : Kont)
  (post : Spec) (exit : Pred)

local notation "I" => I5 d0 P
local notation "C" => C5 c gs0
local notation "FR" => GraphJobs.frame7 d0 P c gs0

theorem ob_compute (inputs : inputsOk P c d0 gs0) (disjoint : disjointGrants gs0)
    (ls : List GraphJobs.LJ) (Ss : Layers) (e : Expression) (k : Sink) (K : Kont) (G : Facts) :
    wfl d0 (ls.map Prod.fst) → Frame7.ctx7 g d0 rows P c gs0 give ls Ss k K → VS d0 Ss →
    eval5 g d0 (ls.map Prod.fst) Ss G e K = true →
    Modular.obligation g disj post exit (Frame7.inv7 g d0 rows P c gs0 stack give)
      (decode g ⟨FR ls Ss, stack, .compute e k⟩) (P ++ G) := by
  intro W Ctx Vs Ev
  cases e with
  | atom a =>
    rw [eval5Atom, atomK5] at Ev
    split at Ev <;> try contradiction
    rename_i t G' Found
    simp only [CallGraph.decode, CallGraph.computeStep, GraphJobs.eff7]
    refine ⟨P, G, t, G', rfl, rfl,
      nestedAtom5 P c d0 gs0 inputs disjoint (ls.map Prod.fst) Ss G a t G' W Vs Found, ?_⟩
    intro v Sv _
    exact Frame7.inv7.deliver ls Ss v k K G' W Ctx Vs (by rw [Sv]; exact Ev)
  | call fn args =>
    rw [eval5Call] at Ev
    split at Ev <;> try contradiction
    rename_i d entry Fn
    split at Ev <;> try contradiction
    rename_i tr Ret
    split at Ev <;> try contradiction
    rename_i L gsym Plan
    rw [Bool.and_eq_true] at Ev
    obtain ⟨ready,argsOk⟩ := Ev
    obtain ⟨R, Lv, Ent⟩ := nestedReserve5 P c d0 gs0 inputs disjoint
      (ls.map Prod.fst) Ss d args L gsym G W Vs Plan ready
    have Dg := reserveDisjoint _ _ _ _ _ _ _ _ R
    rw [call_reserve7 g d0 P c gs0 stack ls Ss k fn args d entry L gsym Fn R]
    exact ⟨nestedInputs5 P c d0 gs0 inputs disjoint (ls.map Prod.fst) Ss d gsym G W Vs Ent ready Dg,
      Frame7.inv7.gather ls Ss k K d entry tr L gsym [] d.parameters args [] G
        W Ctx Vs (List.mem_iff_getElem?.mpr ⟨fn, Fn⟩) Ret rfl .nil Lv Dg Ent argsOk⟩

theorem ob_computeV (inputs : inputsOk P c d0 gs0) (disjoint : disjointGrants gs0)
    (ls : List GraphJobs.LJ) (fn : Nat) (args : List Argument) (q : Nat) (G : Facts) :
    wfl d0 (ls.map Prod.fst) → GraphJobs.viewCall7 g d0 rows ls G fn args q = true →
    Modular.obligation g disj post exit (Frame7.inv7 g d0 rows P c gs0 stack give)
      (decode g ⟨FR ls [], stack, .compute (.call fn args) (.bindView q)⟩) (P ++ G) := by
  intro W V
  unfold GraphJobs.viewCall7 at V
  split at V <;> try contradiction
  rename_i d entry Fn
  split at V <;> try contradiction
  rename_i m tv o Ret
  rw [Bool.and_eq_true] at V
  obtain ⟨validOrigin, V⟩ := V
  split at V <;> try contradiction
  rename_i L gsym Plan
  rw [Bool.and_eq_true] at V
  obtain ⟨ready,argsOk⟩ := V
  have Vs : VS d0 [] := by simp [VS]
  obtain ⟨R, Lv, Ent⟩ := nestedReserve5 P c d0 gs0 inputs disjoint
    (ls.map Prod.fst) [] d args L gsym G W Vs Plan ready
  have Dg := reserveDisjoint _ _ _ _ _ _ _ _ R
  rw [call_reserve7 g d0 P c gs0 stack ls [] (.bindView q) fn args d entry L gsym Fn R]
  exact ⟨nestedInputs5 P c d0 gs0 inputs disjoint (ls.map Prod.fst) [] d gsym G W Vs Ent ready Dg,
    Frame7.inv7.gatherView ls d entry m tv o L gsym [] d.parameters args [] q G
      W (List.mem_iff_getElem?.mpr ⟨fn, Fn⟩) Ret validOrigin rfl .nil Lv Dg Ent argsOk⟩

end Compute7
end Core0.GraphLoop
