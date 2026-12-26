import Pilot.BackfillGraphLoopReserve
import Pilot.BackfillGraphLoopSteps
import Pilot.BackfillGraphJobs
import Pilot.BackfillGraphViewProofs

set_option autoImplicit false

namespace Core0.GraphLoop
open Pilot.Memory Pilot.Ownership CallGraph GraphCheck GraphForward GraphScope GraphRegion GraphView GraphJobs GraphNested
open Core1 (Grant)
open Core2 (Definition Scope inputsOk)
open CapturePrefix (shapeEqSpec)
open Core0.Modular (Domain Spec Pred route)

variable (g : Program) (d0 : Definition) (rows : List GraphJobs.Row7)
  (P : Facts) (c : Scope) (gs0 : List (Option Grant)) (stack : List Saved)
  (give : Kont) (post : Spec) (exit : Pred)

local notation "I" => I5 d0 P
local notation "C" => C5 c gs0
local notation "FR" => GraphJobs.frame7 d0 P c gs0

theorem obDeliver (inputs : inputsOk P c d0 gs0) (disjoint : disjointGrants gs0)
    (ls : List GraphJobs.LJ) (Ss : Layers) (v : Value) (k : Sink) (K : Kont) (G : Facts)
    (w : wfl d0 (ls.map Prod.fst))
    (ctx : Frame7.ctx7 g d0 rows P c gs0 give ls Ss k K) (vs : VS d0 Ss)
    (kv : K (shape v) G = true) :
    Modular.obligation g disj post exit (Frame7.inv7 g d0 rows P c gs0 stack give)
      (decode g ⟨FR ls Ss, stack, .deliver v k⟩) (P ++ G) := by
  unfold Modular.obligation
  cases ctx with
  | top =>
    cases k <;> simp only [GraphJobs.sink7] at kv <;> try contradiction
    case ignore q =>
      simp only [CallGraph.decode, CallGraph.deliverStep, GraphJobs.eff7, route, Effects.checks]
      exact .atPc q G ls (present7In _ _ _ _ kv)
    case store a q =>
      split at kv <;> try contradiction
      rename_i H wr
      simp only [CallGraph.decode, CallGraph.deliverStep, GraphJobs.eff7, route, Effects.checks]
      exact ⟨P, G, H, rfl, rfl,
        symWrite3Sound P c d0 gs0 inputs disjoint (ls.map Prod.fst) G a (shape v) H w wr,
        Frame7.inv7.atPc q H ls (present7In _ _ _ _ kv)⟩
    case test y n =>
      simp only [Bool.and_eq_true, shapeEqSpec] at kv
      obtain ⟨⟨shape, yes⟩, no⟩ := kv
      cases v with
      | int z =>
        simp only [CallGraph.decode, CallGraph.deliverStep, GraphJobs.eff7, route, Effects.checks]
        split
        · exact .atPc n G ls (present7In _ _ _ _ no)
        · exact .atPc y G ls (present7In _ _ _ _ yes)
      | unit | record => cases shape
    case give =>
      simp only [CallGraph.decode, CallGraph.deliverStep, GraphJobs.eff7, route, Effects.checks]
      exact Frame7.inv7.unwind ls (.ret v) [] G w (by intro; rfl) kv
    case leave =>
      simp only [CallGraph.decode, CallGraph.deliverStep, GraphJobs.eff7, route, Effects.checks]
      exact Frame7.inv7.unwind ls (.brk v) [] G w (by intro; rfl) kv
  | argument Ss0 k0 K0 d entry tr L gsym done t ps args slots inner inF ret doneEq slotsEq lv dis ent =>
    simp only [CallGraph.decode, CallGraph.deliverStep, GraphJobs.eff7, route, Effects.checks]
    simp only [Bool.and_eq_true, shapeEqSpec] at kv
    obtain ⟨shape, argsOk⟩ := kv
    have vs0 : VS d0 Ss0 := (validApp d0 L Ss0.join).mp vs |>.2
    apply Frame7.inv7.gather ls Ss0 k0 K0 d entry tr L gsym (done ++ [(.byTake, t)]) ps args
      (slots ++ [occupied v]) G w inner vs0 inF ret
    · simpa [List.append_assoc] using doneEq
    · rw [List.map_append, ← shape]
      exact Core1.relatedApp slotsEq (.cons (Core0.filled v) .nil)
    · exact lv
    · exact dis
    · exact ent
    · exact argsOk
  | argumentView d entry m tv o L gsym done t ps args slots q inF ret vo doneEq slotsEq lv dis ent =>
    simp only [CallGraph.decode, CallGraph.deliverStep, GraphJobs.eff7, route, Effects.checks]
    simp only [Bool.and_eq_true, shapeEqSpec] at kv
    obtain ⟨shape, argsOk⟩ := kv
    apply Frame7.inv7.gatherView ls d entry m tv o L gsym (done ++ [(.byTake, t)]) ps args
      (slots ++ [occupied v]) q G w inF ret vo
    · simpa using doneEq
    · rw [List.map_append, ← shape]
      exact Core1.relatedApp slotsEq (.cons (Core0.filled v) .nil)
    · exact lv
    · exact dis
    · exact ent
    · exact argsOk

end Core0.GraphLoop
