import Pilot.BackfillOgViewConflict

set_option autoImplicit false

namespace Core0.OgViewConflictAssumptions
open OgViewConflict

def audited := PProd.mk (PProd.mk (PProd.mk (PProd.mk (PProd.mk (PProd.mk
  first_frame reassign_write) alias_write) field_write) payload_write) arm_write) pattern_write

end Core0.OgViewConflictAssumptions

namespace Core0.OgViewConflict.Contracts
open Pilot.Memory Pilot.Ownership CallGraph GraphApply GraphCapture GraphCallback GraphIndex

theorem impossible_eq (g : Program) : impossible g =
    (∀ (ifc : Iface) (own : Nat → Option (Nat × Nat)) (ph : List (Core2.Definition × Nat))
      (tables : List (List Row8)) (pc : Nat) (facts : Facts) (top : List Row8)
      (result : Ty) (post : Facts),
      validate10 g ifc own ph tables pc facts top result post = false) := rfl

theorem first_frame_type : ∀ (g : Program) (d : Core2.Definition) (entry : Nat)
    (tail : List (Core2.Definition × Nat)), g.functions = (d, entry) :: tail →
    (∀ (own : Nat → Option (Nat × Nat)) (ph : List (Core2.Definition × Nat)) (rows : List Row8),
      validate9_fn (inst g own ph) d entry rows = false) → impossible g := OgViewConflict.first_frame

theorem required_left_type : ∀ (a b : Bool), (if a then b else false) = true → a = true :=
  OgViewConflict.required_left

theorem reassign_write_type : impossible OgPairReassignBad.g := OgViewConflict.reassign_write

theorem alias_write_type : impossible OgPairAliasBad.g := OgViewConflict.alias_write

theorem field_write_type : impossible OgPairFieldsBad.g := OgViewConflict.field_write

theorem payload_write_type : impossible OgPairCopyPayloadBad.g := OgViewConflict.payload_write

theorem arm_write_type : impossible OgPairMatchArmBad.g := OgViewConflict.arm_write

theorem pattern_write_type : impossible OgPairPatternBad.g := OgViewConflict.pattern_write

theorem audited_eq : OgViewConflictAssumptions.audited =
    PProd.mk (PProd.mk (PProd.mk (PProd.mk (PProd.mk (PProd.mk OgViewConflict.first_frame
      OgViewConflict.reassign_write) OgViewConflict.alias_write) OgViewConflict.field_write)
      OgViewConflict.payload_write) OgViewConflict.arm_write) OgViewConflict.pattern_write := rfl

end Core0.OgViewConflict.Contracts
