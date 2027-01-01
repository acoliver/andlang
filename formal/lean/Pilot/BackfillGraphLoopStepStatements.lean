import Pilot.BackfillGraphLoopSteps

set_option autoImplicit false

namespace Core0.GraphLoop.StepContracts
open Pilot.Memory Pilot.Ownership CallGraph GraphJobs GraphScope GraphRegion
open Core2 (Definition Scope)

variable (g : Program) (d : Definition) (P : Facts) (c : Scope)
  (gs : List (Option Core1.Grant)) (stack : List Saved)

abbrev FR (levels : List GraphJobs.LJ) : Activation :=
  GraphJobs.frame7 d P c gs levels []

theorem wflTail (l : Level) (rest : List Level)
    (h : GraphScope.wfl d (l :: rest)) : GraphScope.wfl d rest :=
  Core0.GraphLoop.Steps.wflTail d l rest h

theorem unwindNone (why : Exit) (locks : loans)
    (lockCondition : (GraphJobs.isView (GraphJobs.symWhy why) = false → locks = [])) :
    CallGraph.decode g ⟨FR d P c gs [], stack, .unwind why locks⟩ =
      CallGraph.returnStep (FR d P c gs []) stack why :=
  Core0.GraphLoop.Steps.unwindNone g d P c gs stack why locks lockCondition

theorem unwindJob (l : Level) (job : Job) (rest : List Job)
    (levels : List GraphJobs.LJ) (why : Exit) (locks : loans) :
    CallGraph.decode g ⟨FR d P c gs ((l, job :: rest) :: levels), stack, .unwind why locks⟩ =
      .next ⟨FR d P c gs ((l, rest) :: levels), stack,
        .jobs [job] locks (.unwind why locks)⟩ :=
  Core0.GraphLoop.Steps.unwindJob g d P c gs stack l job rest levels why locks

theorem unwindPop (l : Level) (levels : List GraphJobs.LJ) (why : Exit) (locks : loans) :
    CallGraph.decode g ⟨FR d P c gs ((l, []) :: levels), stack, .unwind why locks⟩ =
      match why, GraphJobs.bnd l with
      | .fall q, _ => .next ⟨FR d P c gs levels, stack, .atPc q⟩
      | .again, .iter h _ => .next ⟨FR d P c gs levels, stack, .atPc h⟩
      | .brk v, .iter _ dest =>
          match g.receive dest with
          | some (a, q) => .next ⟨FR d P c gs levels, stack, .breaking a v q⟩
          | none => .bad
      | _, _ => .next ⟨FR d P c gs levels, stack, .unwind why locks⟩ :=
  Core0.GraphLoop.Steps.unwindPop g d P c gs stack l levels why locks

theorem jobsNil (levels : List GraphJobs.LJ) (locks : loans) (after : Phase) :
    CallGraph.decode g ⟨FR d P c gs levels, stack, .jobs [] locks after⟩ =
      .next ⟨FR d P c gs levels, stack, after⟩ :=
  Core0.GraphLoop.Steps.jobsNil g d P c gs stack levels locks after

theorem jobsHook (levels : List GraphJobs.LJ) (n : Nat) (rest : List Job)
    (locks : loans) (after : Phase) :
    CallGraph.decode g ⟨FR d P c gs levels, stack, .jobs (.hook n :: rest) locks after⟩ =
      .emit (.user n) ⟨FR d P c gs levels, stack, .jobs rest locks after⟩ :=
  Core0.GraphLoop.Steps.jobsHook g d P c gs stack levels n rest locks after

theorem jobsAssert (levels : List GraphJobs.LJ) (b : Bool) (rest : List Job)
    (locks : loans) (after : Phase) :
    CallGraph.decode g ⟨FR d P c gs levels, stack, .jobs (.assert b :: rest) locks after⟩ =
      if b then .next ⟨FR d P c gs levels, stack, .jobs rest locks after⟩ else .panic .assertion :=
  Core0.GraphLoop.Steps.jobsAssert g d P c gs stack levels b rest locks after

theorem jobsRaise (levels : List GraphJobs.LJ) (rest : List Job) (locks : loans) (after : Phase) :
    CallGraph.decode g ⟨FR d P c gs levels, stack, .jobs (.raise :: rest) locks after⟩ =
      .panic .explicit :=
  Core0.GraphLoop.Steps.jobsRaise g d P c gs stack levels rest locks after

theorem jobsInspect (levels : List GraphJobs.LJ) (e : Expr) (rest : List Job) (after : Phase) :
    CallGraph.decode g ⟨FR d P c gs levels, stack, .jobs (.inspect e :: rest) [] after⟩ =
      .readAtom (FR d P c gs levels).layoutOf
        (CallGraph.effective (FR d P c gs levels)) e
        (fun _ => ⟨FR d P c gs levels, stack, .jobs rest [] after⟩) :=
  Core0.GraphLoop.Steps.jobsInspect g d P c gs stack levels e rest after

theorem jobsAssign (levels : List GraphJobs.LJ) (a : access) (e : Expr) (rest : List Job)
    (after : Phase) :
    CallGraph.decode g ⟨FR d P c gs levels, stack, .jobs (.assign a e :: rest) [] after⟩ =
      .readAtom (FR d P c gs levels).layoutOf
        (CallGraph.effective (FR d P c gs levels)) e
        (fun v => ⟨FR d P c gs levels, stack, .install a v [] (.jobs rest [] after)⟩) :=
  Core0.GraphLoop.Steps.jobsAssign g d P c gs stack levels a e rest after

theorem jobsRetire (levels : List GraphJobs.LJ) (slot : Nat) (rest : List Job) (after : Phase) :
    CallGraph.decode g ⟨FR d P c gs levels, stack, .jobs (.retireLocal slot :: rest) [] after⟩ =
      match Core2.authorize (FR d P c gs levels).layoutOf
          (CallGraph.effective (FR d P c gs levels)) .Change (.Owner (slot, [])) with
      | some (p, _) => .retire p ⟨FR d P c gs levels, stack, .jobs rest [] after⟩
      | none => .bad :=
  Core0.GraphLoop.Steps.jobsRetire g d P c gs stack levels slot rest after

theorem installStep (levels : List GraphJobs.LJ) (a : access) (v : Value) (after : Phase) :
    CallGraph.decode g ⟨FR d P c gs levels, stack, .install a v [] after⟩ =
      .write (FR d P c gs levels).layoutOf
        (CallGraph.effective (FR d P c gs levels)) a v
        ⟨FR d P c gs levels, stack, after⟩ :=
  Core0.GraphLoop.Steps.installStep g d P c gs stack levels a v after

theorem breakingStep (levels : List GraphJobs.LJ) (a : access) (v : Value) (q : Nat) :
    CallGraph.decode g ⟨FR d P c gs levels, stack, .breaking a v q⟩ =
      .write (FR d P c gs levels).layoutOf
        (CallGraph.effective (FR d P c gs levels)) a v
        ⟨FR d P c gs levels, stack, .atPc q⟩ :=
  Core0.GraphLoop.Steps.breakingStep g d P c gs stack levels a v q

theorem declareStep (l : Level) (jobs : List Job) (levels : List GraphJobs.LJ)
    (slot q : Nat) :
    CallGraph.nodeStep (FR d P c gs ((l, jobs) :: levels)) stack (.declare slot q) =
      .next ⟨FR d P c gs ((l, CallGraph.declare slot jobs) :: levels), stack, .atPc q⟩ :=
  Core0.GraphLoop.Steps.declareStep d P c gs stack l jobs levels slot q

theorem deferStep (l : Level) (jobs : List Job) (levels : List GraphJobs.LJ)
    (body : List Job) (q : Nat) (ordinary : body.all CallGraph.ordinary = true) :
    CallGraph.nodeStep (FR d P c gs ((l, jobs) :: levels)) stack (.defer body q) =
      .next ⟨FR d P c gs ((l, body ++ jobs) :: levels), stack, .atPc q⟩ :=
  Core0.GraphLoop.Steps.deferStep d P c gs stack l jobs levels body q ordinary

theorem endChild7 (m : mode) (s : GraphForward.Source) (ch : Chain)
    (fp : List (mode × GraphForward.Source)) (levels : List GraphJobs.LJ) :
    CallGraph.endChild (FR d P c gs ((.lChild m s ch fp, []) :: levels)) =
      some (FR d P c gs ((.lHidden, []) :: levels)) :=
  Core0.GraphLoop.Steps.endChild7 d P c gs m s ch fp levels

end Core0.GraphLoop.StepContracts
