import Pilot.BackfillOgRows

set_option autoImplicit false
namespace Core0.OgRows
open CallGraph GraphCallback GraphApply GraphHandoff GraphIndex

abbrev Frame := (Core2.Definition × Nat) × List Row8

def valid (g : Program) (ifc : Iface) (own : Nat → Option (Nat × Nat)) (ph : List (Core2.Definition × Nat))
    (x : Frame) : Bool :=
  validate11_fn (inst g own ph) x.1.1 x.1.2 x.2 && rowsCb g ifc own ph (ifc x.1.2) x.2

theorem nextFrame {fs : List Frame} {p : Frame → Bool} {i : Nat}
    (first : ((fs.drop i).take 1).all p = true) (rest : (fs.drop (i+1)).all p = true) :
    (fs.drop i).all p = true := by
  apply cut 1 first
  rw [List.drop_drop, Nat.add_comm 1 i]
  exact rest

end Core0.OgRows
