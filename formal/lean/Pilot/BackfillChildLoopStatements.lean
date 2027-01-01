import Pilot.BackfillChildLoop

set_option autoImplicit false
namespace Core0.ChildLoopAssumptions
def audited := PProd.mk (PProd.mk (PProd.mk (PProd.mk (PProd.mk (PProd.mk (PProd.mk (PProd.mk (PProd.mk (PProd.mk (PProd.mk (Core0.ChildLoop.loop_inputs) Core0.ChildLoop.child_loop_body)
    Core0.ChildLoop.loop_slots) Core0.ChildLoop.child_loop_certified)
    Core0.ChildLoop.zero_exit) Core0.ChildLoop.zero_parent_exit)
    Core0.ChildLoop.loop_certificate_iff) Core0.ChildLoop.enter_header)
    Core0.ChildLoop.one_back_edge) Core0.ChildLoop.prefix_append)
    Core0.ChildLoop.repeat_header) Core0.ChildLoop.header_reachable
end Core0.ChildLoopAssumptions

namespace Core0.ChildLoop.Contracts
open Pilot.Memory Pilot.Ownership CallGraph CallCases Modular Modules ChildBranch
open Core2 (emptyScope calleeLayout calleeScope)

theorem loop_receiver_eq : loop_receiver =
    (descriptor [(.byMut, intTy)] (.owned intTy)) := rfl

theorem loop_grants_eq : loop_grants =
    ([some (Core1.lendGrant .Exclusive x [])]) := rfl

theorem loop_domain_eq : loop_domain =
    (fun fn pc P c grants _ =>
      fn = loop_receiver ∧ pc = 1 ∧ P = full ∧ c = emptyScope ∧ grants = loop_grants) := rfl

theorem child_loop_eq (release : Bool) (child_write parent_write : Int) : child_loop release child_write parent_write =
    (⟨[(loop_receiver, 1)], (fun
        | 0 => some (.eval (.call 0 [lend]) .give)
        | 1 => some (.eval (.atom (.copyInt via)) (.test 3 2))
        | 2 => some (.eval (.atom (.copyInt via)) .give)
        | 3 => some (.openRegion (.iter 1 2) 4)
        | 4 => some (.borrow .Exclusive via 5)
        | 5 => some (.perform (.assign via (.lit (.int child_write))) 6)
        | 6 => some (if release then .endChild 7 else .perform (.assert true) 7)
        | 7 => some (.perform (.assign (.Via 1 []) (.lit (.int parent_write))) 8)
        | 8 => some .continueLoop
        | _ => none), fun _ => none⟩) := rfl

theorem loop_inputs_type : Core2.inputsOk full emptyScope loop_receiver loop_grants := Core0.ChildLoop.loop_inputs

theorem loop_header_eq (s : Saved) (tail : List Saved) : loop_header s tail =
    (⟨⟨calleeLayout 1 loop_receiver, calleeScope emptyScope loop_grants, [], Live.empty⟩,
        s :: tail, .atPc 1⟩) := rfl

theorem loop_cut_eq (s : Saved) (tail : List Saved) : loop_cut s tail =
    (fun k F =>
      k = loop_header s tail ∧ F = full ++ Core2.entryFacts loop_receiver) := rfl

theorem child_loop_body_type : ∀ (child_write parent_write : Int), functionOk (child_loop true child_write parent_write) loop_domain loop_receiver 1 := Core0.ChildLoop.child_loop_body

theorem loop_slots_type : Matches (loop_receiver.parameters.map Core1.paramFact) [emptyCells intTy] := Core0.ChildLoop.loop_slots

theorem child_loop_certified_type : ∀ (child_write parent_write : Int), certified (child_loop true child_write parent_write) intResult 0 full := Core0.ChildLoop.child_loop_certified

theorem zero_exit_type : ∀ (release : Bool) (a b : Int) (fails : Nat → Bool), run (child_loop release a b) fails [occupied (.int 0)] =
      some (.done (.int 0) [occupied (.int 0)] []) := Core0.ChildLoop.zero_exit

theorem zero_parent_exit_type : ∀ (a z : Int) (fails : Nat → Bool), run (child_loop true a 0) fails [occupied (.int z)] =
      some (.done (.int 0) [occupied (.int 0)] []) := Core0.ChildLoop.zero_parent_exit

theorem loop_certificate_iff_type : ∀ (release : Bool) (a b : Int), (∃ post, certified (child_loop release a b) post 0 full) ↔ release = true := Core0.ChildLoop.loop_certificate_iff

theorem at_header_eq : at_header =
    (loop_header ⟨(CallGraph.start 0).here, loop_receiver, loop_grants, .give⟩ []) := rfl

theorem slots_eq (z : Int) : slots z =
    ([occupied (.int z), emptyCells intTy]) := rfl

theorem enter_header_type : ∀ (a b z : Int) (fails : Nat → Bool), livePrefix 4 (child_loop true a b) fails (CallGraph.start 0) [occupied (.int z)] [] =
      some (at_header, slots z, []) := Core0.ChildLoop.enter_header

theorem one_back_edge_type : ∀ (a b z : Int) (fails : Nat → Bool), z ≠ 0 →
    livePrefix 17 (child_loop true a b) fails at_header (slots z) [] = some (at_header, slots b, []) := Core0.ChildLoop.one_back_edge

theorem prefix_append_type : ∀ (n m : Nat) (g : Program) (fails : Nat → Bool) (k : Control) (M : Store)
    (l : Effects.Trace) (j : Control) (N : Store) (t : Effects.Trace), livePrefix n g fails k M l = some (j,N,t) →
    livePrefix (n+m) g fails k M l = livePrefix m g fails j N t := Core0.ChildLoop.prefix_append

theorem repeat_header_type : ∀ (n : Nat) (a b z : Int) (fails : Nat → Bool), z ≠ 0 → b ≠ 0 →
    livePrefix (4 + 17 * (n+1)) (child_loop true a b) fails (CallGraph.start 0)
      [occupied (.int z)] [] = some (at_header, slots b, []) := Core0.ChildLoop.repeat_header

theorem header_reachable_type : ∀ (a b z : Int) (fails : Nat → Bool), z ≠ 0 →
    Effects.Reaches (decode (child_loop true a b)) fails (CallGraph.start 0) [occupied (.int z)] []
      at_header (slots b) [] := Core0.ChildLoop.header_reachable

theorem audited_eq : Core0.ChildLoopAssumptions.audited =
    PProd.mk (PProd.mk (PProd.mk (PProd.mk (PProd.mk (PProd.mk (PProd.mk (PProd.mk (PProd.mk (PProd.mk (PProd.mk (Core0.ChildLoop.loop_inputs) Core0.ChildLoop.child_loop_body)
    Core0.ChildLoop.loop_slots) Core0.ChildLoop.child_loop_certified)
    Core0.ChildLoop.zero_exit) Core0.ChildLoop.zero_parent_exit)
    Core0.ChildLoop.loop_certificate_iff) Core0.ChildLoop.enter_header)
    Core0.ChildLoop.one_back_edge) Core0.ChildLoop.prefix_append)
    Core0.ChildLoop.repeat_header) Core0.ChildLoop.header_reachable := rfl

end Core0.ChildLoop.Contracts
