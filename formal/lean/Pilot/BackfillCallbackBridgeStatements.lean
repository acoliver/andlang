import Pilot.BackfillCallbackBridge

set_option autoImplicit false
namespace Core0.CallbackBridgeAssumptions
def audited := PProd.mk (PProd.mk (PProd.mk (PProd.mk (PProd.mk (PProd.mk (PProd.mk (PProd.mk (PProd.mk (PProd.mk (PProd.mk (PProd.mk (Core0.CallbackBridge.listed_invocation) Core0.CallbackBridge.decode_invocation)
    Core0.CallbackBridge.reserve_invocation) Core0.CallbackBridge.typed_invocation)
    Core0.CallbackBridge.passed_invocation) Core0.CallbackBridge.Controls.accepted)
    Core0.CallbackBridge.Controls.reserved) Core0.CallbackBridge.Controls.site_reached)
    Core0.CallbackBridge.Controls.site_matches) Core0.CallbackBridge.Controls.gather_reached)
    Core0.CallbackBridge.Controls.blocked) Core0.CallbackBridge.Controls.no_edge)
    Core0.CallbackBridge.Controls.literal_typed_iff
end Core0.CallbackBridgeAssumptions

namespace Core0.CallbackBridge.Contracts
open Pilot.Memory Pilot.Ownership CallGraph CapturePrefix CaptureSuffix
open Core1 (Grant Formals mainLayout)
open Core2 (Argument Definition CallPlan ArgumentsType protect baseOk)
open Effects (execute Reaches Trace)
open CaptureGrants.Controls CaptureSuffix.Controls

theorem listed_invocation_type : ∀ (g : Program) (n : Nat) (body : List Nat) (entry pc : Nat)
    (args : List Argument) (k : Sink), receiverOk g n body entry = true → pc ∈ body →
    g.code pc = some (.applyCallback args k) →
    (∀ a ∈ args, callbackArg n a = true) ∧ callbackSink body k = true := Core0.CallbackBridge.listed_invocation

theorem invocation_eq (f : Activation) (stack : List Saved) (fn n : Nat) (args : List Argument) (k : Sink) : invocation f stack fn n args k =
    (⟨f, stack, .compute (.call fn (forward n ++ args)) k⟩) := rfl

theorem decode_invocation_type : ∀ (g : Program) (f : Activation) (s : Saved) (tail : List Saved) (fn n : Nat)
    (dst : Sink) (pc : Nat) (args : List Argument) (k : Sink), s.destination = .carry fn n dst →
    g.code pc = some (.applyCallback args k) →
    decode g ⟨f,s :: tail,.atPc pc⟩ = .next (invocation f (s :: tail) fn n args k) := Core0.CallbackBridge.decode_invocation

theorem gathering_eq (f : Activation) (stack : List Saved) (d : Definition) (target : Nat) (actual : List Argument)
    (k : Sink) (L : loans) (gs : List (Option Grant)) : gathering f stack d target actual k L gs =
    (⟨rescope f (protect f.current L), stack, .gather d target d.parameters actual [] gs f.current k⟩) := rfl

theorem reserve_invocation_type : ∀ (g : Program) (f : Activation) (stack : List Saved) (fn n : Nat)
    (args : List Argument) (k : Sink) (d : Definition) (target : Nat) (P F : Facts)
    (L : loans) (gs : List (Option Grant)), g.functions[fn]? = some (d,target) →
    CallPlan f.layoutOf (effective f) P F d (forward n ++ args) L gs →
    let next := gathering f stack d target (forward n ++ args) k L gs
    decode g (invocation f stack fn n args k) = .reserve (effective f) d gs next ∧
    ∀ fails M log, Matches (P ++ F) M →
      execute fails (decode g (invocation f stack fn n args k)) M log = .more M log next := Core0.CallbackBridge.reserve_invocation

theorem typed_invocation_type : ∀ (g : Program) (f : Activation) (stack : List Saved) (fn n : Nat)
    (args : List Argument) (k : Sink) (d : Definition) (target : Nat) (ps : Formals)
    (P F : Facts) (t : Ty) (G : Facts), baseOk f.layoutOf P → g.functions[fn]? = some (d,target) →
    capturePrefix n ps d.parameters = true →
    let T := g.functions.map Prod.fst
    let actual := forward n ++ args
    let call := invocation f stack fn n args k
    (Core2.ExprType T f.layoutOf (effective f) P F (.call fn actual) t G ↔
      d.returns = .owned t ∧ ∃ L gs, CallPlan f.layoutOf (effective f) P F d actual L gs ∧
        ArgumentsType T f.layoutOf (protect (effective f) L) P F (d.parameters.drop n) args G ∧
        let next := gathering f stack d target actual k L gs
        decode g call = .reserve (effective f) d gs next ∧
        ∀ fails M log, Matches (P ++ F) M → execute fails (decode g call) M log = .more M log next) := Core0.CallbackBridge.typed_invocation

theorem passed_invocation_type : ∀ (g : Program) (outer : Activation) (stack : List Saved) (body : List Nat)
    (recv fn : Nat) (caps : List access) (initial : List Argument) (dst : Sink) (d : Definition) (entry : Nat)
    (lifted : Definition) (target : Nat) (f : Activation) (s : Saved) (tail : List Saved) (pc : Nat)
    (args : List Argument) (k : Sink) (P F : Facts) (t : Ty) (G : Facts), g.functions[recv]? = some (d,entry) → g.functions[fn]? = some (lifted,target) →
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
        ∀ fails M log, Matches (P ++ F) M → execute fails (decode g call) M log = .more M log next) := Core0.CallbackBridge.passed_invocation

open Core0.CallbackBridge.Controls

theorem Controls_recv_eq : Controls.recv =
    (CallCases.descriptor ps (.owned intTy)) := rfl

theorem Controls_pass_eq : Controls.pass =
    (.passCallback [1] 1 0 caps [] .give) := rfl

theorem Controls_graph_eq (v : Value) : Controls.graph v =
    (⟨[(lifted,2),(recv,1)],
      ([pass, .applyCallback [.takeLiteral v] .give, .eval (.atom (.copyInt (.Via 0 []))) .give] : List Node).get?,
      fun _ => none⟩) := rfl

theorem Controls_sender_eq : Controls.sender =
    (⟨mainLayout,outer,[],Live.empty⟩) := rfl

theorem Controls_saved0_eq : Controls.saved0 =
    (⟨sender,recv,gs,.carry 0 2 .give⟩) := rfl

theorem Controls_active_frame_eq : Controls.active_frame =
    (⟨frame,inner,[],Live.empty⟩) := rfl

theorem Controls_site_eq : Controls.site =
    (⟨active_frame,[saved0],.atPc 1⟩) := rfl

theorem Controls_call_at_eq (v : Value) : Controls.call_at v =
    (invocation active_frame [saved0] 0 2 [.takeLiteral v] .give) := rfl

theorem Controls_next_at_eq (v : Value) : Controls.next_at v =
    (gathering active_frame [saved0] lifted 2 (forward 2 ++ [.takeLiteral v]) .give locks grants0) := rfl

theorem Controls_accepted_type : ∀ (v : Value), dispatchNode (graph v) sender [] pass =
    .next ⟨sender,[],.compute (.call 1 (caps.map Argument.lend ++ [])) (.carry 0 2 .give)⟩ := Core0.CallbackBridge.Controls.accepted

theorem Controls_reserved_type : ∀ (v : Value) (fails : Nat → Bool) (M : Store) (log : Trace), Matches (caller ++ holes) M →
    execute fails (decode (graph v) site) M log = .more M log (call_at v) ∧
    execute fails (decode (graph v) (call_at v)) M log = .more M log (next_at v) := Core0.CallbackBridge.Controls.reserved

theorem Controls_cells_eq (a b : Int) : Controls.cells a b =
    ([occupied (.int a), occupied (.int b)]) := rfl

theorem Controls_at_site_eq (a b : Int) : Controls.at_site a b =
    (cells a b ++ [emptyCells intTy, emptyCells intTy]) := rfl

theorem Controls_site_reached_type : ∀ (v : Value) (a b : Int) (fails : Nat → Bool) (log : Trace), Effects.Reaches (decode (graph v)) fails ⟨sender,[],.atPc 0⟩ (cells a b) log site (at_site a b) log := Core0.CallbackBridge.Controls.site_reached

theorem Controls_site_matches_type : ∀ (a b : Int), Matches (caller ++ holes) (at_site a b) := Core0.CallbackBridge.Controls.site_matches

theorem Controls_gather_reached_type : ∀ (v : Value) (a b : Int) (fails : Nat → Bool) (log : Trace), Effects.Reaches (decode (graph v)) fails ⟨sender,[],.atPc 0⟩ (cells a b) log (next_at v) (at_site a b) log := Core0.CallbackBridge.Controls.gather_reached

theorem Controls_blocked_type : ∀ (v : Value), let f := rescope active_frame (protect inner [(.Shared,y)])
    let call := invocation f [saved0] 0 2 [.takeLiteral v] .give
    decode (graph v) ⟨f,[saved0],.atPc 1⟩ = .next call ∧ decode (graph v) call = .bad := Core0.CallbackBridge.Controls.blocked

theorem Controls_no_edge_type : ∀ (v : Value), decode (graph v) ⟨active_frame,[],.atPc 1⟩ = .bad := Core0.CallbackBridge.Controls.no_edge

theorem Controls_literal_typed_iff_type : ∀ (v : Value) (G : Facts), Core2.ExprType ((graph v).functions.map Prod.fst) frame inner caller holes
      (.call 0 (forward 2 ++ [.takeLiteral v])) intTy G ↔ shape v = intTy ∧ G = holes := Core0.CallbackBridge.Controls.literal_typed_iff

theorem audited_eq : Core0.CallbackBridgeAssumptions.audited =
    PProd.mk (PProd.mk (PProd.mk (PProd.mk (PProd.mk (PProd.mk (PProd.mk (PProd.mk (PProd.mk (PProd.mk (PProd.mk (PProd.mk (Core0.CallbackBridge.listed_invocation) Core0.CallbackBridge.decode_invocation)
    Core0.CallbackBridge.reserve_invocation) Core0.CallbackBridge.typed_invocation)
    Core0.CallbackBridge.passed_invocation) Core0.CallbackBridge.Controls.accepted)
    Core0.CallbackBridge.Controls.reserved) Core0.CallbackBridge.Controls.site_reached)
    Core0.CallbackBridge.Controls.site_matches) Core0.CallbackBridge.Controls.gather_reached)
    Core0.CallbackBridge.Controls.blocked) Core0.CallbackBridge.Controls.no_edge)
    Core0.CallbackBridge.Controls.literal_typed_iff := rfl

end Core0.CallbackBridge.Contracts
