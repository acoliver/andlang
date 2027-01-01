import Pilot.BackfillGraphJobs

set_option autoImplicit false
namespace Core0.GraphLoop.Supplementary
open Pilot.Memory Pilot.Ownership CallGraph GraphCheck GraphForward GraphScope GraphRegion GraphView GraphJobs GraphNested
open Core2 (Definition Scope inputsOk)

abbrev LoopLevel := GraphJobs.LJ
abbrev LoopRow := GraphJobs.Row7

/-- The loop proof uses the full graph-job machine, including ordered jobs per level. -/
abbrev loopFrame := GraphJobs.frame7
abbrev loopPresent := GraphJobs.present7
abbrev loopJobsOk := GraphJobs.jobsOk
abbrev loopUnwind := GraphJobs.unw
abbrev loopNodeOk := GraphJobs.node7Ok

/-- Removing a frame level preserves well-formedness of the remaining levels. -/
theorem wflTail (d : Definition) (l : Level) (rest : List Level)
    (h : wflb d (l :: rest) = true) : wflb d rest = true := by
  cases rest <;> cases l <;> simp_all [wflb]

/-- A job sequence is interpreted in order, with its continuation passed only
    after every job has succeeded. This is the inherited GraphJobs contract. -/
theorem jobsOkCons (d : Definition) (levels : List Level) (free : Bool)
    (job : Job) (rest : List Job) (facts : Facts) (k : Facts → Bool) :
    loopJobsOk d levels free (job :: rest) facts k =
      loopJobsOk d levels free [job] facts (fun next => loopJobsOk d levels free rest next k) :=
  GraphJobs.jobsOkCons d levels free job rest facts k

/-- A loop row is accepted only when both its complete level/job trace is
    present and the inherited node checker accepts that exact row. -/
def loopRowAccepted (g : Program) (d : Definition) (rows : List LoopRow)

    (give : Kont) (row : LoopRow) : Bool :=
  loopPresent rows row.1.1 row.1.2 row.2 && loopNodeOk g d rows give row

/-- Exact row membership follows from the executable row lookup. -/
theorem loopRowAccepted_present (g : Program) (d : Definition) (rows : List LoopRow)
    (give : Kont) (pc : Nat) (facts : Facts) (levels : List LoopLevel)
    (h : loopRowAccepted g d rows give ((pc, facts), levels) = true) :
    ((pc, facts), levels) ∈ rows := by
  unfold loopRowAccepted at h
  simp only [Bool.and_eq_true] at h
  have hp := h.1
  exact GraphJobs.present7In rows pc facts levels hp

end Core0.GraphLoop.Supplementary

namespace Core0.GraphLoop.Supplementary.Controls
open Pilot.Memory Pilot.Ownership CallGraph Core0.GraphJobs
open GraphNested (Kont)
open Core0.GraphCheck (mainD)
open Core0.GraphForward (give3Main)

def x : place := (0, [])
def y : place := (1, [])
def intVal (n : Int) : Value := .int n

theorem orderedJobTrace :
    loopJobsOk (mainD intTy) [] false
      [.assign (.Owner x) (.lit (intVal 5)), .inspect (.copyInt (.Owner x)), .retireLocal 0]
      [.int false] (fun _ => true) = true := by
  rfl

theorem retireThenReadRejected :
    loopJobsOk (mainD intTy) [] false
      [.retireLocal 0, .inspect (.copyInt (.Owner x))] [.int true] (fun _ => true) = false := by
  rfl

def childLevel : LoopLevel :=
  (.lChild .Exclusive (.loc x) ⟨[], .loc x⟩ [(.Exclusive, .loc x)], [])

theorem ownerWriteWhileExclusivelyBorrowedRejected :
    loopJobsOk (mainD intTy) [childLevel.1] false
      [.assign (.Owner x) (.lit (intVal 5))] [.int true] (fun _ => true) = false := by
  rfl

theorem panicJobDoesNotInvokeContinuation :
    loopJobsOk (mainD intTy) [] false [.raise] [.int true] (fun _ => false) = true := by
  rfl

end Core0.GraphLoop.Supplementary.Controls
