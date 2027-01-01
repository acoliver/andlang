import RefTemporaryDelta
open RefTemporaryDelta
example (s : Storage) :
    explicitAllowed ⟨s, true⟩ = false ∧ refFlowRejected ⟨s, true⟩ = true :=
  marker_precedes_storage s
example (m : Bool) :
    explicitAllowed (bindTemporary m) = false ∧ refFlowRejected (bindTemporary m) = true :=
  both_temporary_bindings_reject m
example (m : Bool) :
    explicitAllowed (bindOwned m) = true ∧ refFlowRejected (bindOwned m) = false :=
  owned_binding_retains_gate m
example (s : Storage) (p : List Nat) :
    pathRefRejected ⟨s, true⟩ p = true := marked_path_rejects s p
example (s : Storage) :
    explicitAllowed ⟨s, false⟩ = true ↔ s = .constSlot ∨ s = .varSlot ∨ s = .takeParam :=
  unmarked_explicit_gate s
example (s : Storage) :
    refFlowRejected ⟨s, false⟩ = true ↔ s = .refSlot := unmarked_flow_gate s
example (m : Bool) :
    (bindTemporary m).storage = (bindOwned m).storage := storage_equal m
