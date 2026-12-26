import Pilot.BackfillGraphJobs

set_option autoImplicit false

namespace Core0.GraphLoop
open Pilot.Memory Pilot.Ownership CallGraph GraphJobs GraphScope GraphRegion
open Core2 (Definition Scope)

namespace Steps

abbrev FR (d : Definition) (P : Facts) (c : Scope) (gs : List (Option Core1.Grant))
    (levels : List GraphJobs.LJ) : Activation := GraphJobs.frame7 d P c gs levels []

variable (g : Program) (d : Definition) (P : Facts) (c : Scope)
  (gs : List (Option Core1.Grant)) (stack : List Saved)

abbrev frame (levels : List GraphJobs.LJ) : Activation := FR d P c gs levels

theorem wflTail (l : Level) (rest : List Level)
    (h : GraphScope.wfl d (l :: rest)) : GraphScope.wfl d rest := by
  cases l <;> simp_all [GraphScope.wfl]

theorem unwindNone (why : Exit) (locks : loans)
    (lockCondition : (GraphJobs.isView (GraphJobs.symWhy why) = false → locks = [])) :
    CallGraph.decode g ⟨frame d P c gs [], stack, .unwind why locks⟩ =
      CallGraph.returnStep (frame d P c gs []) stack why := by
  cases why with
  | fall q => simp [CallGraph.decode, CallGraph.unwindStep, frame, FR, GraphJobs.frame7, GraphJobs.attach]
  | again => simp [CallGraph.decode, CallGraph.unwindStep, frame, FR, GraphJobs.frame7, GraphJobs.attach]
  | brk v => simp [CallGraph.decode, CallGraph.unwindStep, frame, FR, GraphJobs.frame7, GraphJobs.attach]
  | ret v =>
      have lk := lockCondition (by simp [GraphJobs.isView, GraphJobs.symWhy])
      subst locks
      simp [CallGraph.decode, CallGraph.unwindStep, frame, FR, GraphJobs.frame7, GraphJobs.attach]
  | viewResult n fs => simp [CallGraph.decode, CallGraph.unwindStep, frame, FR, GraphJobs.frame7, GraphJobs.attach, GraphJobs.isView, GraphJobs.symWhy]

theorem unwindJob (l : Level) (job : Job) (rest : List Job)
    (levels : List GraphJobs.LJ) (why : Exit) (locks : loans) :
    CallGraph.decode g ⟨frame d P c gs ((l, job :: rest) :: levels), stack, .unwind why locks⟩ =
      .next ⟨frame d P c gs ((l, rest) :: levels), stack,
        .jobs [job] locks (.unwind why locks)⟩ := by
  cases l <;> rfl

theorem unwindPop (l : Level) (levels : List GraphJobs.LJ) (why : Exit) (locks : loans) :
    CallGraph.decode g ⟨frame d P c gs ((l, []) :: levels), stack, .unwind why locks⟩ =
      match why, GraphJobs.bnd l with
      | .fall q, _ => .next ⟨frame d P c gs levels, stack, .atPc q⟩
      | .again, .iter h _ => .next ⟨frame d P c gs levels, stack, .atPc h⟩
      | .brk v, .iter _ dest =>
          match g.receive dest with
          | some (a, q) => .next ⟨frame d P c gs levels, stack, .breaking a v q⟩
          | none => .bad
      | _, _ => .next ⟨frame d P c gs levels, stack, .unwind why locks⟩ := by
  cases l <;> cases why <;> rfl

theorem jobsNil (levels : List GraphJobs.LJ) (locks : loans) (after : Phase) :
    CallGraph.decode g ⟨frame d P c gs levels, stack, .jobs [] locks after⟩ =
      .next ⟨frame d P c gs levels, stack, after⟩ := by rfl

theorem jobsHook (levels : List GraphJobs.LJ) (n : Nat) (rest : List Job)
    (locks : loans) (after : Phase) :
    CallGraph.decode g ⟨frame d P c gs levels, stack, .jobs (.hook n :: rest) locks after⟩ =
      .emit (.user n) ⟨frame d P c gs levels, stack, .jobs rest locks after⟩ := by rfl

theorem jobsAssert (levels : List GraphJobs.LJ) (b : Bool) (rest : List Job)
    (locks : loans) (after : Phase) :
    CallGraph.decode g ⟨frame d P c gs levels, stack, .jobs (.assert b :: rest) locks after⟩ =
      if b then .next ⟨frame d P c gs levels, stack, .jobs rest locks after⟩ else .panic .assertion := by rfl

theorem jobsRaise (levels : List GraphJobs.LJ) (rest : List Job) (locks : loans) (after : Phase) :
    CallGraph.decode g ⟨frame d P c gs levels, stack, .jobs (.raise :: rest) locks after⟩ =
      .panic .explicit := by rfl

theorem jobsInspect (levels : List GraphJobs.LJ) (e : Expr) (rest : List Job) (after : Phase) :
    CallGraph.decode g ⟨frame d P c gs levels, stack, .jobs (.inspect e :: rest) [] after⟩ =
      .readAtom (frame d P c gs levels).layoutOf
        (CallGraph.effective (frame d P c gs levels)) e
        (fun _ => ⟨frame d P c gs levels, stack, .jobs rest [] after⟩) := by
  simp only [CallGraph.decode, FR, GraphJobs.eff7, GraphJobs.protect_nil]

theorem jobsAssign (levels : List GraphJobs.LJ) (a : access) (e : Expr) (rest : List Job)
    (after : Phase) :
    CallGraph.decode g ⟨frame d P c gs levels, stack, .jobs (.assign a e :: rest) [] after⟩ =
      .readAtom (frame d P c gs levels).layoutOf
        (CallGraph.effective (frame d P c gs levels)) e
        (fun v => ⟨frame d P c gs levels, stack, .install a v [] (.jobs rest [] after)⟩) := by
  simp only [CallGraph.decode, FR, GraphJobs.eff7, GraphJobs.protect_nil]

theorem jobsRetire (levels : List GraphJobs.LJ) (slot : Nat) (rest : List Job) (after : Phase) :
    CallGraph.decode g ⟨frame d P c gs levels, stack, .jobs (.retireLocal slot :: rest) [] after⟩ =
      match Core2.authorize (frame d P c gs levels).layoutOf
          (CallGraph.effective (frame d P c gs levels)) .Change (.Owner (slot, [])) with
      | some (p, _) => .retire p ⟨frame d P c gs levels, stack, .jobs rest [] after⟩
      | none => .bad := by
  rfl

theorem installStep (levels : List GraphJobs.LJ) (a : access) (v : Value) (after : Phase) :
    CallGraph.decode g ⟨frame d P c gs levels, stack, .install a v [] after⟩ =
      .write (frame d P c gs levels).layoutOf
        (CallGraph.effective (frame d P c gs levels)) a v
        ⟨frame d P c gs levels, stack, after⟩ := by
  simp only [CallGraph.decode, FR, GraphJobs.eff7, GraphJobs.protect_nil]

theorem breakingStep (levels : List GraphJobs.LJ) (a : access) (v : Value) (q : Nat) :
    CallGraph.decode g ⟨frame d P c gs levels, stack, .breaking a v q⟩ =
      .write (frame d P c gs levels).layoutOf
        (CallGraph.effective (frame d P c gs levels)) a v
        ⟨frame d P c gs levels, stack, .atPc q⟩ := by
  simp only [CallGraph.decode, GraphJobs.eff7]

theorem declareStep (l : Level) (jobs : List Job) (levels : List GraphJobs.LJ)
    (slot q : Nat) :
    CallGraph.nodeStep (frame d P c gs ((l, jobs) :: levels)) stack (.declare slot q) =
      .next ⟨frame d P c gs ((l, CallGraph.declare slot jobs) :: levels), stack, .atPc q⟩ := by
  cases l <;> rfl

theorem deferStep (l : Level) (jobs : List Job) (levels : List GraphJobs.LJ)
    (body : List Job) (q : Nat) (ordinary : body.all CallGraph.ordinary = true) :
    CallGraph.nodeStep (frame d P c gs ((l, jobs) :: levels)) stack (.defer body q) =
      .next ⟨frame d P c gs ((l, body ++ jobs) :: levels), stack, .atPc q⟩ := by
  simp [CallGraph.nodeStep, ordinary, frame, FR, GraphJobs.frame7]
  cases l <;> rfl

theorem endChild7 (m : mode) (s : GraphForward.Source) (ch : Chain)
    (fp : List (mode × GraphForward.Source)) (levels : List GraphJobs.LJ) :
    CallGraph.endChild (FR d P c gs ((.lChild m s ch fp, []) :: levels)) =
      some (FR d P c gs ((.lHidden, []) :: levels)) := by
  simp [CallGraph.endChild, FR, GraphJobs.frame7, cur, rregions, GraphScope.rscope,
    Core2.extend, Core1.extend, GraphJobs.attach, CallGraph.rescope]

end Steps
end Core0.GraphLoop
