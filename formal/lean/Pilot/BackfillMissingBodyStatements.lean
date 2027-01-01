import Pilot.BackfillMissingBody

set_option autoImplicit false

namespace Core0.MissingBody.Contracts
open Pilot.Memory Pilot.Ownership CallGraph CallCases Modular Modules

theorem missing_body_eq : missing_body = (⟨recursive.functions,
    fun pc => if pc == 2 then none else recursive.code pc, recursive.receive⟩ : Program) := rfl

theorem caller_still_proved_type :
    proves missing_body simple output root (CallGraph.start 0) [] := caller_still_proved

theorem missing_entry_unprovable_type : ¬ functionOk missing_body simple unary 2 :=
  missing_entry_unprovable

theorem incomplete_library_type : ¬ library missing_body simple := incomplete_library

theorem reaches_missing_entry_type : run missing_body never [] = some .wrong := reaches_missing_entry

theorem missing_body_has_no_certificate_type : ∀ post : Value → Facts → Prop,
    ¬ certified missing_body post 0 [] := missing_body_has_no_certificate

theorem audited_eq : MissingBodyAssumptions.audited = PProd.mk (PProd.mk (PProd.mk
    (PProd.mk caller_still_proved missing_entry_unprovable) incomplete_library)
    reaches_missing_entry) missing_body_has_no_certificate := rfl

end Core0.MissingBody.Contracts
