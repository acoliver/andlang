import Pilot.BackfillCaptureSuffix
import Pilot.BackfillCallbacks

set_option autoImplicit false
namespace Core0.CallbackBridge
open Pilot.Memory Pilot.Ownership CallGraph CapturePrefix CaptureSuffix
open Core1 (Grant Formals mainLayout)
open Core2 (Argument Definition CallPlan ArgumentsType protect baseOk)
open Effects (execute Reaches Trace)

theorem listed_invocation (g : Program) (n : Nat) (body : List Nat) (entry pc : Nat)
    (args : List Argument) (k : Sink) : receiverOk g n body entry = true → pc ∈ body →
    g.code pc = some (.applyCallback args k) →
    (∀ a ∈ args, callbackArg n a = true) ∧ callbackSink body k = true := by
  intro check listed op
  simp only [receiverOk, Bool.and_eq_true, List.all_eq_true] at check
  have all := check.2 pc listed
  simpa only [receiverNode, op, Bool.and_eq_true, List.all_eq_true] using all

def invocation (f : Activation) (stack : List Saved) (fn n : Nat) (args : List Argument) (k : Sink) : Control :=
  ⟨f, stack, .compute (.call fn (forward n ++ args)) k⟩

theorem decode_invocation (g : Program) (f : Activation) (s : Saved) (tail : List Saved) (fn n : Nat)
    (dst : Sink) (pc : Nat) (args : List Argument) (k : Sink) : s.destination = .carry fn n dst →
    g.code pc = some (.applyCallback args k) →
    decode g ⟨f,s :: tail,.atPc pc⟩ = .next (invocation f (s :: tail) fn n args k) := by
  intro edge op
  simp only [decode,op]
  exact Callbacks.callback_edge _ _ _ _ _ _ _ _ _ edge

def gathering (f : Activation) (stack : List Saved) (d : Definition) (target : Nat) (actual : List Argument)
    (k : Sink) (L : loans) (gs : List (Option Grant)) : Control :=
  ⟨rescope f (protect f.current L), stack, .gather d target d.parameters actual [] gs f.current k⟩

theorem reserve_invocation (g : Program) (f : Activation) (stack : List Saved) (fn n : Nat)
    (args : List Argument) (k : Sink) (d : Definition) (target : Nat) (P F : Facts)
    (L : loans) (gs : List (Option Grant)) : g.functions[fn]? = some (d,target) →
    CallPlan f.layoutOf (effective f) P F d (forward n ++ args) L gs →
    let next := gathering f stack d target (forward n ++ args) k L gs
    decode g (invocation f stack fn n args k) = .reserve (effective f) d gs next ∧
    ∀ fails M log, Matches (P ++ F) M →
      execute fails (decode g (invocation f stack fn n args k)) M log = .more M log next := by
  intro lookup plan next
  cases plan with
  | reserved res inputs =>
    have op : decode g (invocation f stack fn n args k) = .reserve (effective f) d gs next := by
      simp only [invocation, decode, computeStep, lookup, res]; rfl
    refine ⟨op, ?_⟩
    intro fails M log hm
    rw [op]
    simp [execute, Core2.liveInputsSound hm inputs]

theorem typed_invocation (g : Program) (f : Activation) (stack : List Saved) (fn n : Nat)
    (args : List Argument) (k : Sink) (d : Definition) (target : Nat) (ps : Formals)
    (P F : Facts) (t : Ty) (G : Facts) : baseOk f.layoutOf P → g.functions[fn]? = some (d,target) →
    capturePrefix n ps d.parameters = true →
    let T := g.functions.map Prod.fst
    let actual := forward n ++ args
    let call := invocation f stack fn n args k
    (Core2.ExprType T f.layoutOf (effective f) P F (.call fn actual) t G ↔
      d.returns = .owned t ∧ ∃ L gs, CallPlan f.layoutOf (effective f) P F d actual L gs ∧
        ArgumentsType T f.layoutOf (protect (effective f) L) P F (d.parameters.drop n) args G ∧
        let next := gathering f stack d target actual k L gs
        decode g call = .reserve (effective f) d gs next ∧
        ∀ fails M log, Matches (P ++ F) M → execute fails (decode g call) M log = .more M log next) := by
  intro base targetAt pref T actual call
  have lookup : T[fn]? = some d := by simp [T, List.getElem?_map, targetAt]
  have criterion := forwarded_call_iff T f.layoutOf (effective f) P F fn d t _ _ args G base lookup pref
  constructor
  · intro h
    obtain ⟨result,L,gs,plan,typed⟩ := criterion.mp h
    exact ⟨result,L,gs,plan,typed,reserve_invocation g f stack fn n args k d target P F L gs targetAt plan⟩
  · rintro ⟨result,L,gs,plan,typed,_⟩
    exact criterion.mpr ⟨result,L,gs,plan,typed⟩

theorem passed_invocation (g : Program) (outer : Activation) (stack : List Saved) (body : List Nat)
    (recv fn : Nat) (caps : List access) (initial : List Argument) (dst : Sink) (d : Definition) (entry : Nat)
    (lifted : Definition) (target : Nat) (f : Activation) (s : Saved) (tail : List Saved) (pc : Nat)
    (args : List Argument) (k : Sink) (P F : Facts) (t : Ty) (G : Facts) :
    g.functions[recv]? = some (d,entry) → g.functions[fn]? = some (lifted,target) →
    dispatchNode g outer stack (.passCallback body recv fn caps initial dst) =
      .next ⟨outer,stack,.compute (.call recv (caps.map Argument.lend ++ initial)) (.carry fn caps.length dst)⟩ →
    pc ∈ body → g.code pc = some (.applyCallback args k) → s.destination = .carry fn caps.length dst →
    baseOk f.layoutOf P →
    let actual := forward caps.length ++ args
    let call := invocation f (s :: tail) fn caps.length args k
    let T := g.functions.map Prod.fst
    (∀ a ∈ args, callbackArg caps.length a = true) ∧ callbackSink body k = true ∧
    decode g ⟨f,s :: tail,.atPc pc⟩ = .next call ∧
    (Core2.ExprType T f.layoutOf (effective f) P F (.call fn actual) t G ↔
      lifted.returns = .owned t ∧ ∃ L gs, CallPlan f.layoutOf (effective f) P F lifted actual L gs ∧
        ArgumentsType T f.layoutOf (protect (effective f) L) P F (lifted.parameters.drop caps.length) args G ∧
        let next := gathering f (s :: tail) lifted target actual k L gs
        decode g call = .reserve (effective f) lifted gs next ∧
        ∀ fails M log, Matches (P ++ F) M → execute fails (decode g call) M log = .more M log next) := by
  intro recvAt targetAt passed listed op edge base actual call T
  obtain ⟨_,_,_,slots,checked⟩ := (passageIff _ _ _ _ _ _ _ _ _ _ _ _ _ recvAt targetAt).mp passed
  obtain ⟨visible,sink⟩ := listed_invocation _ _ _ _ _ _ _ checked listed op
  exact ⟨visible,sink,decode_invocation g f s tail fn caps.length dst pc args k edge op,
    typed_invocation g f (s :: tail) fn caps.length args k lifted target d.parameters P F t G base targetAt
      ((capturePrefixSpec _ _ _).mpr slots)⟩

namespace Controls
open CaptureGrants.Controls CaptureSuffix.Controls

def recv := CallCases.descriptor ps (.owned intTy)
def pass : Node := .passCallback [1] 1 0 caps [] .give
def graph (v : Value) : Program := ⟨[(lifted,2),(recv,1)],
  ([pass, .applyCallback [.takeLiteral v] .give, .eval (.atom (.copyInt (.Via 0 []))) .give] : List Node).get?,
  fun _ => none⟩
def sender : Activation := ⟨mainLayout,outer,[],Live.empty⟩
def saved0 : Saved := ⟨sender,recv,gs,.carry 0 2 .give⟩
def active_frame : Activation := ⟨frame,inner,[],Live.empty⟩
def site : Control := ⟨active_frame,[saved0],.atPc 1⟩
def call_at (v : Value) := invocation active_frame [saved0] 0 2 [.takeLiteral v] .give
def next_at (v : Value) := gathering active_frame [saved0] lifted 2 (forward 2 ++ [.takeLiteral v]) .give locks grants0

theorem accepted (v : Value) : dispatchNode (graph v) sender [] pass =
    .next ⟨sender,[],.compute (.call 1 (caps.map Argument.lend ++ [])) (.carry 0 2 .give)⟩ := rfl

theorem reserved (v : Value) (fails : Nat → Bool) (M : Store) (log : Trace) : Matches (caller ++ holes) M →
    execute fails (decode (graph v) site) M log = .more M log (call_at v) ∧
    execute fails (decode (graph v) (call_at v)) M log = .more M log (next_at v) := by
  intro hm
  exact ⟨rfl, (reserve_invocation (graph v) active_frame [saved0] 0 2 [.takeLiteral v] .give lifted 2 caller holes
    locks grants0 rfl (literal_plan v)).2 fails M log hm⟩

def cells (a b : Int) := [occupied (.int a), occupied (.int b)]
def at_site (a b : Int) := cells a b ++ [emptyCells intTy, emptyCells intTy]

theorem site_reached (v : Value) (a b : Int) (fails : Nat → Bool) (log : Trace) :
    Effects.Reaches (decode (graph v)) fails ⟨sender,[],.atPc 0⟩ (cells a b) log site (at_site a b) log := by
  iterate 5 refine .step _ _ _ _ _ _ _ _ _ rfl ?_
  exact .here _ _ _

theorem site_matches (a b : Int) : Matches (caller ++ holes) (at_site a b) :=
  All₂.cons (.int (fun _ => ⟨a,rfl⟩)) (.cons (.int (fun _ => ⟨b,rfl⟩))
    (.cons (.int (by intro h; cases h)) (.cons (.int (by intro h; cases h)) .nil)))

theorem gather_reached (v : Value) (a b : Int) (fails : Nat → Bool) (log : Trace) :
    Effects.Reaches (decode (graph v)) fails ⟨sender,[],.atPc 0⟩ (cells a b) log (next_at v) (at_site a b) log := by
  iterate 5 refine .step _ _ _ _ _ _ _ _ _ rfl ?_
  obtain ⟨applyStep,reserveStep⟩ := reserved v fails _ log (site_matches a b)
  exact .step _ _ _ _ _ _ _ _ _ applyStep (.step _ _ _ _ _ _ _ _ _ reserveStep (.here _ _ _))

theorem blocked (v : Value) :
    let f := rescope active_frame (protect inner [(.Shared,y)])
    let call := invocation f [saved0] 0 2 [.takeLiteral v] .give
    decode (graph v) ⟨f,[saved0],.atPc 1⟩ = .next call ∧ decode (graph v) call = .bad := ⟨rfl,rfl⟩

theorem no_edge (v : Value) : decode (graph v) ⟨active_frame,[],.atPc 1⟩ = .bad := rfl

theorem literal_typed_iff (v : Value) (G : Facts) :
    Core2.ExprType ((graph v).functions.map Prod.fst) frame inner caller holes
      (.call 0 (forward 2 ++ [.takeLiteral v])) intTy G ↔ shape v = intTy ∧ G = holes := by
  obtain ⟨_,_,_,criterion⟩ := passed_invocation (graph v) sender [] [1] 1 0 caps [] .give recv 1 lifted 2
    active_frame saved0 [] 1 [.takeLiteral v] .give caller holes intTy G
    rfl rfl (accepted v) (List.Mem.head _) rfl rfl rfl
  constructor
  · intro h
    obtain ⟨_,L,grants,_,suffix,_⟩ := criterion.mp h
    change ArgumentsType _ _ _ _ _ [(.byTake,intTy)] _ _ at suffix
    cases suffix with
    | takeExpr e typed tail =>
      change some (Core2.Expression.atom (.lit v)) = _ at e
      cases e
      cases typed with
      | atom a =>
        cases tail
        cases v <;> cases a.2
        exact ⟨rfl,rfl⟩
  · rintro ⟨sh,rfl⟩
    apply criterion.mpr
    refine ⟨rfl,locks,grants0,literal_plan v,?_,reserve_invocation (graph v) active_frame [saved0]
      0 2 [.takeLiteral v] .give lifted 2 caller holes locks grants0 rfl (literal_plan v)⟩
    refine .takeExpr (e := .atom (.lit v)) rfl (.atom ⟨rfl,?_⟩) .nil
    change Core1.AtomType _ _ _ _ _ intTy _
    rw [← sh]
    exact .literal

end Controls
end Core0.CallbackBridge
