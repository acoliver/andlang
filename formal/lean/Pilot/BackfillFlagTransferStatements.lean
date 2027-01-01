import Pilot.BackfillFlagTransfer

set_option autoImplicit false
namespace Core0
open Pilot.Memory Pilot.Ownership CallCases CallGraph LastCases
open Modular (Pred Spec Domain root ResultAt entry compatible impossible obligation)
open Core2 (emptyScope inputsOk)
open DropCases (hooked)
open FlagCases (whole vacant)

namespace FlagLink.Contracts
variable (l : Lifetime.Layout) (r : Flags.refinement) (g : Program) (D : Domain) (Q : Spec)

theorem stable_eq (E L : Pred) : stable l r g D Q E L =
    (∀ k F, L k F → Flags.valid l g r k ∧ obligation g D Q E L (decode g k) F) := rfl
theorem proves_eq (E : Pred) (k : Control) (F : Facts) : proves l r g D Q E k F =
    (∃ L : Pred, L k F ∧ stable l r g D Q E L) := rfl
theorem function_ok_eq (d : Core2.Definition) (pc : Nat) : function_ok l r g D d pc =
    (∀ P c gs s tail, D d pc P c gs (incoming [s]) → inputsOk P c d gs →
      s.signature = d → s.grants = gs → compatible P s →
      proves l r g D impossible (ResultAt P s tail) (entry d pc P c gs s tail) (P ++ Core2.entryFacts d)) := rfl
theorem library_eq : library l r g D = (∀ d pc, (d, pc) ∈ g.functions → function_ok l r g D d pc) := rfl
theorem attach_type : ∀ (A : Spec) (E L : Pred) k F, (∀ v G, A v G → Q v G) →
    stable l r g D A E L → (∀ j G, E j G → linked l r g D Q j G) → L k F → linked l r g D Q k F :=
  linked.Attach
theorem link_closed_type : library l r g D → Flags.closed l g Q (linked l r g D Q) r := link_closed l r g D Q
theorem link_type : ∀ pc F, library l r g D → proves l r g D Q root (CallGraph.start pc) F →
    ∃ inv : Pred, inv (CallGraph.start pc) F ∧ Flags.closed l g Q inv r := link l r g D Q
theorem path_zero (E : Pred) (k : Control) (F : Facts) : FlagLink.path l r g D Q E 0 k F = False := rfl
theorem path_succ (E : Pred) (n : Nat) (k : Control) (F : Facts) : FlagLink.path l r g D Q E (n+1) k F =
    (Flags.valid l g r k ∧ obligation g D Q E (FlagLink.path l r g D Q E n) (decode g k) F) := rfl
theorem straight_type : ∀ E k F, (∃ n, FlagLink.path l r g D Q E n k F) → proves l r g D Q E k F :=
  straight l r g D Q

end FlagLink.Contracts

namespace FlagTransfer.Contracts

theorem d_eq : d = descriptor [(.byTake, pair)] (.owned intTy) := rfl
theorem g_eq : g = Program.mk [(d, 1)] ([.eval (.call 0 [.takeMove (0, [])]) .give,
    .eval (.atom (.lit (.int 7))) .give] : List Node).get? (fun _ => none) := rfl
theorem cleared_eq : cleared = [mark false pair] := rfl
theorem domain0_eq : domain0 = fun _ _ P c grants _ => P = cleared ∧ c = emptyScope ∧ grants = [none] := rfl
theorem post0_eq : post0 = fun v F => shape v = intTy ∧ F = cleared := rfl
theorem flags_eq (k : Control) (M : Store) : flags k M = match k.callers with
    | [] => match k.doing with
      | .deliver _ (.argument ..) | .gather _ _ [] _ _ _ _ _ => M = vacant
      | _ => whole k M
    | [_] => ∃ a b, M = vacant ++ FlagCases.live a b
    | _ => False := rfl
theorem inputs_type : ∀ P, inputsOk P emptyScope d [none] := inputs
theorem callee_type : FlagLink.function_ok hooked flags g domain0 d 1 := callee
theorem caller_proof_type : FlagLink.proves hooked flags g domain0 post0 root (CallGraph.start 0) pairFacts := caller_proof
theorem linked_flags_type : ∃ inv : Pred, inv (CallGraph.start 0) pairFacts ∧
    Flags.closed hooked g post0 inv flags := linked_flags
theorem safe_prefix_type : ∀ a b fails fuel out,
    Lifetime.observe fuel hooked fails g (CallGraph.start 0) (FlagCases.live a b) [] = some out →
    out ≠ .wrong := safe_prefix
theorem once_type : DropCases.run hooked never g pairStore =
    some (.done (.int 7) vacant [.user 8, .destroy 10, .destroy 11, .retire 1]) := once
theorem abort_type : DropCases.run hooked (fun n => 8 == n) g pairStore =
    some (.aborted (.hookPanic 8) (vacant ++ pairStore) [.user 8]) := abort
theorem pop_eq : pop = Control.mk ⟨Core2.calleeLayout 1 d, Core2.calleeScope emptyScope [none], [], Live.empty⟩
    [⟨(CallGraph.start 0).here, d, [none], .give⟩] (.unwind (.ret (.int 7)) []) := rfl
theorem half_eq : half = vacant ++ [.record (.int (some 3)) (.int none)] := rfl
theorem cannot_weaken_type : ∀ R : Flags.refinement, R pop half → ¬ Flags.valid hooked g R pop := cannot_weaken

end FlagTransfer.Contracts

namespace FlagTransferAssumptions
open FlagTransfer

def audited := PProd.mk (PProd.mk (PProd.mk (PProd.mk (PProd.mk (PProd.mk (PProd.mk (PProd.mk
  (PProd.mk FlagLink.link_closed FlagLink.link) FlagLink.straight) callee) caller_proof) linked_flags)
  safe_prefix) once) abort) cannot_weaken

end FlagTransferAssumptions

namespace FlagTransfer.Contracts

theorem audited_eq : FlagTransferAssumptions.audited = PProd.mk (PProd.mk (PProd.mk (PProd.mk
    (PProd.mk (PProd.mk (PProd.mk (PProd.mk (PProd.mk FlagLink.link_closed FlagLink.link)
    FlagLink.straight) callee) caller_proof) linked_flags) safe_prefix) once) abort) cannot_weaken := rfl

end FlagTransfer.Contracts
end Core0
