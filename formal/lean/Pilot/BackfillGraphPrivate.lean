import Pilot.BackfillGraphIndex

set_option autoImplicit false
namespace Core0.GraphPrivate
open Pilot.Memory Pilot.Ownership CallGraph GraphCheck GraphForward GraphNested GraphScope GraphRegion GraphView GraphJobs GraphNames GraphIndex
open Core1 (Grant subplace localPlace paramFact)
open Core2 (Definition Scope Argument protect authorize inputsOk)

variable (g : Program) (d0 : Definition) (rows : List Row8)
variable (P : Facts) (c : Scope) (gs0 : List (Option Grant)) (stack : List Saved)
variable (give : Kont)

def frame8 (ls : List LJ) (Ss : Layers) (ns : Live.Names) : Activation :=
  ⟨I5 d0 P, cur (I5 d0 P) (C5 c gs0) (ls.map Prod.fst) Ss,
    GraphJobs.attach (rregions (I5 d0 P) (C5 c gs0) (ls.map Prod.fst)) (ls.map Prod.snd), ns⟩

theorem wfl_tail8 (l : Level) (r : List Level) (h : wfl d0 (l :: r)) : wfl d0 r := by
  cases l <;> simp_all [wfl]

theorem subplace_local (I : Core1.Layout) (p : place) (fs : path) :
    subplace (localPlace I p) fs = localPlace I (p.1, p.2 ++ fs) := rfl

section Decode
variable (f : Activation) (st : List Saved)

theorem dec_jobs_nil (locks : loans) (after : Phase) :
    decode g ⟨f,st,.jobs [] locks after⟩ = .next ⟨f,st,after⟩ := rfl

theorem dec_job (a : Job) (rest : List Job) (locks : loans) (after : Phase) :
    decode g ⟨f,st,.jobs (a :: rest) locks after⟩ =
    let i := f.layoutOf
    let c := effective f
    let go := Control.mk f st
    let tail := Phase.jobs rest locks after
    match a with
    | .watchMut n p fs =>
      let ns := f.namesOf
      match Live.extract n ns.writers, authorize i (protect c locks) .Change (.Owner p) with
      | none, some (anchor, _) =>
        let fresh := Live.replace ns (⟨n, p, fs⟩ :: ns.writers)
        .ready anchor ⟨rename f fresh, st, .checkPath (subplace anchor fs) tail⟩
      | _, _ => .bad
    | .setMut n v =>
      match privateAccess f n with
      | some (priv, a') => .write i (protect priv locks) a' v (go tail)
      | none => .bad
    | .lastMut n =>
      match Live.extract n f.namesOf.writers with
      | some (_, rest') => .next ⟨rename f (Live.replace f.namesOf rest'), st, tail⟩
      | none => .bad
    | .watch n p fs =>
      match authorize i (protect c locks) .Read (.Owner p) with
      | some (anchor, _) => .ready anchor ⟨rename f (Live.bind f.namesOf n anchor fs), st,
          .checkPath (subplace anchor fs) tail⟩
      | none => .bad
    | .watchAt n a' fs =>
      match authorize i (protect c locks) .Read a' with
      | some (anchor, _) => .ready anchor ⟨rename f (Live.bind f.namesOf n anchor fs), st,
          .checkPath (subplace anchor fs) tail⟩
      | none => .bad
    | .touchAt n =>
      match Live.selected f.namesOf n with
      | some p => .ready p (go tail)
      | none => .bad
    | .alias dst src =>
      match Live.change f.namesOf (.assignView dst src) with
      | some ns => .next ⟨rename f ns, st, tail⟩
      | none => .bad
    | .last n =>
      match Live.change f.namesOf (.last n) with
      | some ns => .next ⟨rename f ns, st, tail⟩
      | none => .bad
    | .touch n =>
      match named f n with
      | some e => .readAtom i (protect c locks) e (fun _ => go tail)
      | none => .bad
    | .inspect e => .readAtom i (protect c locks) e (fun _ => go tail)
    | .assign dst e => .readAtom i (protect c locks) e (fun v => go (.install dst v locks tail))
    | .retireLocal slot =>
      match authorize i (protect c locks) .Change (.Owner (slot, [])) with
      | some (p, _) => .retire p (go tail)
      | none => .bad
    | .raise => .panic .explicit
    | .assert b => if b then .next (go tail) else .panic .assertion
    | .hook n => .emit (.user n) (go tail) := by
  cases a <;> rfl
end Decode

namespace Steps
abbrev FR (ls : List LJ) (Ss : Layers) (ns : Live.Names) : Activation :=
  frame8 d0 P c gs0 ls Ss ns
end Steps

local notation "FR" => Steps.FR d0 P c gs0
local notation "IL" => I5 d0 P
local notation "CS" => C5 c gs0

theorem unwind_none8 (ns : Live.Names) (why : Exit) (locks : loans)
    (lockCondition : (GraphJobs.isView (GraphJobs.symWhy why) = false → locks = [])) :
    CallGraph.decode g ⟨FR [] [] ns, stack, .unwind why locks⟩ =
      CallGraph.returnStep (FR [] [] ns) stack why := by
  cases why with
  | fall q => simp [CallGraph.decode, CallGraph.unwindStep, Steps.FR, frame8, GraphJobs.attach]
  | again => simp [CallGraph.decode, CallGraph.unwindStep, Steps.FR, frame8, GraphJobs.attach]
  | brk v => simp [CallGraph.decode, CallGraph.unwindStep, Steps.FR, frame8, GraphJobs.attach]
  | ret v =>
      have lk := lockCondition (by simp [GraphJobs.isView, GraphJobs.symWhy])
      subst locks
      simp [CallGraph.decode, CallGraph.unwindStep, Steps.FR, frame8, GraphJobs.attach]
  | viewResult n fs => simp [CallGraph.decode, CallGraph.unwindStep, Steps.FR, frame8, GraphJobs.attach, GraphJobs.isView, GraphJobs.symWhy]

theorem unwind_job8 (ns : Live.Names) (l : Level) (job : Job) (rest : List Job)
    (levels : List GraphJobs.LJ) (why : Exit) (locks : loans) :
    CallGraph.decode g ⟨FR ((l, job :: rest) :: levels) [] ns, stack, .unwind why locks⟩ =
      .next ⟨FR ((l, rest) :: levels) [] ns, stack,
        .jobs [job] locks (.unwind why locks)⟩ := by
  cases l <;> rfl

theorem unwind_pop8 (ns : Live.Names) (l : Level) (levels : List GraphJobs.LJ) (why : Exit) (locks : loans) :
    CallGraph.decode g ⟨FR ((l, []) :: levels) [] ns, stack, .unwind why locks⟩ =
      match why, GraphJobs.bnd l with
      | .fall q, _ => .next ⟨FR levels [] ns, stack, .atPc q⟩
      | .again, .iter h _ => .next ⟨FR levels [] ns, stack, .atPc h⟩
      | .brk v, .iter _ dest =>
          match g.receive dest with
          | some (a, q) => .next ⟨FR levels [] ns, stack, .breaking a v q⟩
          | none => .bad
      | _, _ => .next ⟨FR levels [] ns, stack, .unwind why locks⟩ := by
  cases l <;> cases why <;> rfl

theorem declare8 (ns : Live.Names) (l : Level) (jobs : List Job) (levels : List GraphJobs.LJ)
    (slot q : Nat) :
    CallGraph.nodeStep (FR ((l, jobs) :: levels) [] ns) stack (.declare slot q) =
      .next ⟨FR ((l, CallGraph.declare slot jobs) :: levels) [] ns, stack, .atPc q⟩ := by
  cases l <;> rfl

theorem defer8 (ns : Live.Names) (l : Level) (jobs : List Job) (levels : List GraphJobs.LJ)
    (body : List Job) (q : Nat) (ordinary : body.all CallGraph.ordinary = true) :
    CallGraph.nodeStep (FR ((l, jobs) :: levels) [] ns) stack (.defer body q) =
      .next ⟨FR ((l, body ++ jobs) :: levels) [] ns, stack, .atPc q⟩ := by
  simp [CallGraph.nodeStep, ordinary, Steps.FR, frame8]
  cases l <;> rfl

theorem end_child8 (ns : Live.Names) (m : mode) (s : GraphForward.Source) (ch : Chain)
    (fp : List (mode × GraphForward.Source)) (levels : List GraphJobs.LJ) :
    CallGraph.endChild (FR ((.lChild m s ch fp, []) :: levels) [] ns) =
      some (FR ((.lHidden, []) :: levels) [] ns) := by
  simp [CallGraph.endChild, Steps.FR, frame8, cur, rregions, GraphScope.rscope,
    Core2.extend, Core1.extend, GraphJobs.attach, CallGraph.rescope]

theorem call_reserve8 (ls : List LJ) (Ss : Layers) (ns : Live.Names) (k : Sink)
    (fn : Nat) (args : List Argument) (d : Definition) (entry : Nat)
    (L : List (mode × Source)) (gsym : List (Option Plan))
    (atFn : g.functions[fn]? = some (d,entry))
    (r : Core2.reserve IL (effective (FR ls Ss ns)) true [] d.parameters args =
      some (realL IL CS L,realG3 IL CS gsym)) :
    decode g ⟨FR ls Ss ns,stack,.compute (.call fn args) k⟩ =
      .reserve (effective (FR ls Ss ns)) d (realG3 IL CS gsym)
        ⟨FR ls (L :: Ss) ns,stack,.gather d entry d.parameters args []
          (realG3 IL CS gsym) (cur IL CS (ls.map Prod.fst) Ss) k⟩ := by
  change Core2.reserve (FR ls Ss ns).layoutOf (effective (FR ls Ss ns)) true [] d.parameters args =
    some (realL IL CS L,realG3 IL CS gsym) at r
  simp only [decode,computeStep,atFn,r]
  rfl

end Core0.GraphPrivate
