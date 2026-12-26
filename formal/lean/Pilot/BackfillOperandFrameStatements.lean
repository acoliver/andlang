import Pilot.BackfillOperandFrame

set_option autoImplicit false
namespace Core0.OperandFrameAssumptions
def audited := PProd.mk (PProd.mk (PProd.mk (PProd.mk (PProd.mk (PProd.mk (Core0.OperandFrame.other_fields) Core0.OperandFrame.replace_frame)
    Core0.OperandFrame.put_frame) Core0.OperandFrame.atom_frame)
    Core0.OperandFrame.operands_preserve) Core0.OperandFrame.activation_inputs)
    Core0.OperandFrame.typed_owned_call
end Core0.OperandFrameAssumptions

namespace Core0.OperandFrame.Contracts
open Pilot.Memory Pilot.Ownership
open Core1 (Layout Formals Grant)
open Core2 (Scope Table Argument Definition atomType protect baseOk inputsOk ArgumentsType CallPlan ExprType)

theorem other_fields_type : ∀ (fs qs : path) (old new updated : Fact), setFields fs old new = some updated → path_overlap fs qs = false →
    getFields qs updated = getFields qs old := Core0.OperandFrame.other_fields

theorem replace_frame_type : ∀ (n : Nat) (F : Facts) (a : Fact) (G : Facts), replaceLocal n F a = some G → F.length = G.length ∧
    ∀ j, G[j]? = if n == j then some a else F[j]? := Core0.OperandFrame.replace_frame

theorem put_frame_type : ∀ (F : Facts) (p : place) (a : Fact) (G : Facts), put F p a = some G →
    F.length = G.length ∧ ∀ q, overlaps p q = false → get G q = get F q := Core0.OperandFrame.put_frame

theorem preserves_eq (I : Layout) (C : Scope) (P F G : Facts) : preserves I C P F G =
    (F.length = G.length ∧ (baseOk I P → ∀ m q, (m,q) ∈ C.pending → get (P ++ G) q = get (P ++ F) q)) := rfl

theorem atom_frame_type : ∀ (I : Layout) (C : Scope) (P F : Facts) (e : Expr) (t : Ty) (G : Facts), atomType I C P F e t G → preserves I C P F G := Core0.OperandFrame.atom_frame

theorem operands_preserve_type : ∀ (T : Table) (I : Layout) (C : Scope) (P F : Facts) (ps : Formals)
    (args : List Argument) (G : Facts), ArgumentsType T I C P F ps args G → preserves I C P F G := Core0.OperandFrame.operands_preserve

theorem activation_inputs_type : ∀ (T : Table) (I : Layout) (C : Scope) (P F : Facts) (d : Definition)
    (args : List Argument) (L : loans) (gs : List (Option Grant)) (G : Facts), baseOk I P → CallPlan I C P F d args L gs →
    ArgumentsType T I (protect C L) P F d.parameters args G → inputsOk (P ++ G) C d gs := Core0.OperandFrame.activation_inputs

theorem typed_owned_call_type : ∀ (T : Table) (I : Layout) (C : Scope) (P F : Facts) (f : Nat)
    (args : List Argument) (d : Definition) (t : Ty) (G : Facts) (L : loans) (gs : List (Option Grant)), baseOk I P → T[f]? = some d → d.returns = .owned t → CallPlan I C P F d args L gs →
    ArgumentsType T I (protect C L) P F d.parameters args G → Core2.ExprType T I C P F (.call f args) t G := Core0.OperandFrame.typed_owned_call

theorem audited_eq : Core0.OperandFrameAssumptions.audited =
    PProd.mk (PProd.mk (PProd.mk (PProd.mk (PProd.mk (PProd.mk (Core0.OperandFrame.other_fields) Core0.OperandFrame.replace_frame)
    Core0.OperandFrame.put_frame) Core0.OperandFrame.atom_frame)
    Core0.OperandFrame.operands_preserve) Core0.OperandFrame.activation_inputs)
    Core0.OperandFrame.typed_owned_call := rfl

end Core0.OperandFrame.Contracts
