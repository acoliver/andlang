import Pilot.BackfillOgNoTable

set_option autoImplicit false

namespace Core0.OgNoTableAssumptions
open OgNoTable

def audited := PProd.mk (PProd.mk (PProd.mk bad_frame moved) branch_moved) loop_moved

end Core0.OgNoTableAssumptions

namespace Core0.OgNoTable.Contracts
open Pilot.Memory Pilot.Ownership CallGraph GraphApply GraphCapture GraphCallback GraphIndex

theorem rejected_eq (g : Program) : rejected g =
    (∀ (ifc : Iface) (own : Nat → Option (Nat × Nat)) (ph : List (Core2.Definition × Nat))
      (evidence : List (List Row8)) (pc : Nat) (start : Facts) (main_rows : List Row8)
      (result : Ty) (after : Facts),
      validate10 g ifc own ph evidence pc start main_rows result after = false) := rfl

theorem bad_frame_type : ∀ (g : Program) (fn : Nat),
    (∀ (own : Nat → Option (Nat × Nat)) (ph : List (Core2.Definition × Nat)) (rows : List Row8),
      match g.functions[fn]? with
      | some (d, entry) => validate9_fn (inst g own ph) d entry rows = false
      | none => False) → rejected g := OgNoTable.bad_frame

theorem first_needed_type : ∀ (a b : Bool), (if a then b else false) = true → a = true :=
  OgNoTable.first_needed

theorem moved_type : rejected OgMoved.g := OgNoTable.moved

theorem branch_moved_type : rejected OgBranchMoved.g := OgNoTable.branch_moved

theorem loop_moved_type : rejected OgLoopMoved.g := OgNoTable.loop_moved

theorem audited_eq : OgNoTableAssumptions.audited =
    PProd.mk (PProd.mk (PProd.mk OgNoTable.bad_frame OgNoTable.moved)
      OgNoTable.branch_moved) OgNoTable.loop_moved := rfl

end Core0.OgNoTable.Contracts
