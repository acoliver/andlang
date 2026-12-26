import Pilot.BackfillCallbacks
import Pilot.BackfillCallbackLink

set_option autoImplicit false
namespace Core0.Callbacks.Contracts
open Pilot.Memory Pilot.Ownership CallGraph CallCases LastCases
open Core2 (Argument)

theorem listed_spec_type : ∀ body pc, listed body pc = true ↔ pc ∈ body := listed_spec

theorem successor_eq (dst : Sink) (q : Nat) : successor dst q = match dst with
    | .ignore p => q = p
    | .test y n => q = y ∨ q = n
    | _ => False := by cases dst <;> rfl

theorem receiver_closed_type : ∀ g count body entry, receiverOk g count body entry = true →
    entry ∈ body ∧ ∀ p ∈ body,
      (∃ v, g.code p = some (.eval (.atom (.lit v)) .give)) ∨
      ∃ args dst, g.code p = some (.applyCallback args dst) ∧
        (∀ a ∈ args, callbackArg count a = true) ∧
        (∀ q, successor dst q → q ∈ body) := receiver_closed

theorem forwarded_type : ∀ n i, i < n → (forward n).get? i = some (.lend (.Via i [])) := forwarded

theorem mut_eq : mutableSig = descriptor [(.byMut, intTy)] (.owned intTy) := rfl
theorem shared_eq : shared = descriptor [(.byBorrow, intTy)] (.owned intTy) := rfl
theorem send_eq (fn : Nat) : send fn = Node.passCallback [1, 2] 0 fn [.Owner x] [] .give := rfl
theorem twice_eq (fn : Nat) : twice fn = Program.mk [(mutableSig, 1), (mutableSig, 3), (mutableSig, 5)]
    ([send fn, .applyCallback [] (.ignore 2), .applyCallback [] .give,
      .perform (.assign via (.lit (.int 9))) 4, .eval (.atom (.copyInt via)) .give,
      .eval (.atom (.copyInt via)) .give] : List Node).get? (fun _ => none) := rfl

theorem writes_capture_type : run (twice 1) never initial =
    some (.done (.int 9) [occupied (.int 9)] []) := writes_capture
theorem different_target_type : run (twice 2) never initial =
    some (.done (.int 4) initial []) := different_target

theorem bad_eq (body : List Nat) (op : Node) : bad body op = Program.mk [(mutableSig, 1), (mutableSig, 3)]
    ([.passCallback body 0 1 [.Owner x] [] .give, op, .eval (.atom (.copyInt via)) .give,
      ret] : List Node).get? (fun _ => none) := rfl

theorem hidden_capture_type : ∀ post, ¬ certified (bad [1] (.eval (.atom (.copyInt via)) .give))
    post 0 full := hidden_capture
theorem hidden_argument_type : ∀ post, ¬ certified (bad [1] (.applyCallback [.lend via] .give))
    post 0 full := hidden_argument
theorem missing_successor_type : ∀ post, ¬ certified (bad [1] (.applyCallback [] (.ignore 2)))
    post 0 full := missing_successor
theorem invented_continuation_type : ∀ post, ¬ certified
    (graph [.eval (.atom (.lit (.int 0))) (.carry 0 0 .give)]) post 0 full := invented_continuation
theorem no_ambient_callback_type : ∀ post, ¬ certified (graph [.applyCallback [] .give])
    post 0 full := no_ambient_callback

theorem hole_eq : hole = [.int false] := rfl
theorem captured_checks_type : certified (twice 1) intResult 0 full := captured_checks

theorem mismatch_eq : mismatch = Program.mk [(shared, 1), (mutableSig, 2)]
    ([send 1, .applyCallback [] .give, ret] : List Node).get? (fun _ => none) := rfl
theorem cannot_upgrade_capture_type : ∀ post, ¬ certified mismatch post 0 full := cannot_upgrade_capture

theorem live_conflict_eq : live_conflict = Program.mk [(mutableSig, 1), (mutableSig, 2)]
    ([.perform watch 3, .applyCallback [] .give, ret, .passCallback [1] 0 1 [.Owner x] [] (.ignore 4),
      .perform (.touch 0) 5, ret] : List Node).get? (fun _ => none) := rfl
theorem cannot_capture_live_owner_type : ∀ post, ¬ certified live_conflict post 0 full :=
  cannot_capture_live_owner

theorem aborting_eq : aborting = Program.mk [(mutableSig, 1), (mutableSig, 2)]
    ([.openRegion .block 3, .applyCallback [] .give, .perform .raise 5, .defer [.hook 9] 4,
      .passCallback [1] 0 1 [.Owner x] [] .give, ret] : List Node).get? (fun _ => none) := rfl
theorem callback_abort_type : run aborting never initial =
    some (.aborted .explicit (initial ++ [.int none, .int none]) []) := callback_abort

theorem no_private_operand_type : ∀ count (args : List Argument), args.all (callbackArg count) = true →
    ∀ i fs, Argument.lend (.Via i fs) ∈ args → count ≤ i := no_private_operand

theorem callback_edge_type : ∀ g f (s : Saved) tail fn count dst args k,
    s.destination = .carry fn count dst → dispatchNode g f (s :: tail) (.applyCallback args k) =
      .next ⟨f, s :: tail, .compute (.call fn (forward count ++ args)) k⟩ := callback_edge

end Core0.Callbacks.Contracts

namespace Core0.CallbackLink.Contracts
open Pilot.Memory Pilot.Ownership CallGraph CallCases Modular Modules

theorem binary_eq : binary = descriptor [(.byTake, intTy), (.byTake, intTy)] (.owned intTy) := rfl
theorem args_eq (a b : Int) : args a b = [.takeLiteral (.int a), .takeLiteral (.int b)] := rfl
theorem test_eq (i y n : Nat) : test i y n = Node.eval (.atom (.copyInt (.Owner (i, [])))) (.test y n) := rfl
theorem answer_eq (z : Int) : answer z = Node.eval (.atom (.lit (.int z))) .give := rfl
theorem compare_graph_eq (a b : Int) : compare_graph a b = Program.mk [(plain, 1), (binary, 3)]
    ([.passCallback [1, 2] 0 1 [] [] .give, .applyCallback (args 1 1) (.ignore 2),
      .applyCallback (args a b) .give, test 0 4 5, test 1 6 7, test 1 8 6,
      answer 0, answer 1, answer (-1)] : List Node).get? (fun _ => none) := rfl

theorem admits_call_eq : admits_call = fun _ pc P c gs cb =>
    P = [] ∧ c = Core2.emptyScope ∧
    (if pc == 1 then gs = [] ∧ cb = some (1, 0) else gs = [none, none]) := rfl
theorem both_eq : both = [.int true, .int true] := rfl

theorem comparator_type : ∀ a b, functionOk (compare_graph a b) admits_call binary 3 := comparator
theorem binary_inputs_type : Core2.inputsOk [] Core2.emptyScope binary [none, none] := binary_inputs
theorem receiver_type : ∀ a b, functionOk (compare_graph a b) admits_call plain 1 := CallbackLink.receiver
theorem linked_comparator_type : ∀ a b, certified (compare_graph a b) output 0 [] := linked_comparator

theorem compare_less_type : run (compare_graph 0 1) never [] =
    some (.done (.int (-1 : Int)) [] []) := compare_less
theorem compare_equal_type : run (compare_graph 1 1) never [] = some (.done (.int 0) [] []) := compare_equal
theorem compare_greater_type : run (compare_graph 1 0) never [] = some (.done (.int 1) [] []) := compare_greater
theorem comparison_result_type : ∀ a b, run (compare_graph a b) never [] =
    some (.done (.int (if a == 0 then (if b == 0 then 0 else (-1 : Int))
                       else (if b == 0 then 1 else 0))) [] []) := comparison_result

end Core0.CallbackLink.Contracts

namespace Core0.CallbackLinkAssumptions
open Callbacks CallbackLink

def audited := PProd.mk (PProd.mk (PProd.mk (PProd.mk (PProd.mk (PProd.mk (PProd.mk (PProd.mk
  (PProd.mk (PProd.mk (PProd.mk (PProd.mk (PProd.mk (PProd.mk (PProd.mk (PProd.mk (PProd.mk
  (PProd.mk receiver_closed forwarded) no_private_operand) callback_edge) captured_checks)
  writes_capture) different_target) hidden_capture) hidden_argument) missing_successor)
  invented_continuation) no_ambient_callback) cannot_upgrade_capture) cannot_capture_live_owner)
  callback_abort) comparator) receiver) linked_comparator) comparison_result

end Core0.CallbackLinkAssumptions

namespace Core0.CallbackLink.Contracts
open Callbacks

theorem audited_eq : CallbackLinkAssumptions.audited = PProd.mk (PProd.mk (PProd.mk (PProd.mk
    (PProd.mk (PProd.mk (PProd.mk (PProd.mk (PProd.mk (PProd.mk (PProd.mk (PProd.mk (PProd.mk
    (PProd.mk (PProd.mk (PProd.mk (PProd.mk (PProd.mk receiver_closed forwarded) no_private_operand)
    callback_edge) captured_checks) writes_capture) different_target) hidden_capture) hidden_argument)
    missing_successor) invented_continuation) no_ambient_callback) cannot_upgrade_capture)
    cannot_capture_live_owner) callback_abort) comparator) receiver) linked_comparator) comparison_result := rfl

end Core0.CallbackLink.Contracts
