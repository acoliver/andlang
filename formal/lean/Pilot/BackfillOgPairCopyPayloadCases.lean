import Pilot.BackfillOgRows

set_option autoImplicit false
set_option maxHeartbeats 12000000
set_option maxRecDepth 8192

namespace Core0.OgPairCopyPayload
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphCallback GraphHandoff
open OgRows

def code_0 : List Node := [
    (.eval (.call 0 []) .give),
    (.openRegion .block 2),
    (.declare 0 3),
    (.eval (.atom (.lit (.record (.int (1)) (.record (.unit ()) (.int (5)))))) (.store (.Owner (0, [])) 4)),
    (.eval (.call 1 [(.lend (.Owner (0, [])))]) (.test 5 11)),
    (.openRegion .block 6),
    (.declare 1 7),
    (.eval (.atom (.copyInt (.Owner (0, [.Snd, .Snd])))) (.store (.Owner (1, [])) 8)),
    (.eval (.atom (.lit (.record (.int (0)) (.record (.unit ()) (.int (0)))))) (.store (.Owner (0, [])) 9)),
    (.perform (.inspect (.copyInt (.Owner (1, [])))) 10),
    (.fallTo 11),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0)))) .give)]

def table_0_0 : List Row8 := [
    (((1, [(.record (.int false) (.record (.unit false) (.int false))), (.int false)]), []), (([], []), [])),
    (((2, [(.record (.int false) (.record (.unit false) (.int false))), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((3, [(.record (.int false) (.record (.unit false) (.int false))), (.int false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((4, [(.record (.int true) (.record (.unit true) (.int true))), (.int false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((5, [(.record (.int true) (.record (.unit true) (.int true))), (.int false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((11, [(.record (.int true) (.record (.unit true) (.int true))), (.int false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((6, [(.record (.int true) (.record (.unit true) (.int true))), (.int false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((7, [(.record (.int true) (.record (.unit true) (.int true))), (.int false)]), [((.lOpen .block), [(.retireLocal 1)]), ((.lOpen .block), [(.retireLocal 0)])]), (([], []), []))]

def table_0_8 : List Row8 := [
    (((8, [(.record (.int true) (.record (.unit true) (.int true))), (.int true)]), [((.lOpen .block), [(.retireLocal 1)]), ((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((9, [(.record (.int true) (.record (.unit true) (.int true))), (.int true)]), [((.lOpen .block), [(.retireLocal 1)]), ((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((10, [(.record (.int true) (.record (.unit true) (.int true))), (.int true)]), [((.lOpen .block), [(.retireLocal 1)]), ((.lOpen .block), [(.retireLocal 0)])]), (([], []), []))]

def table_1_0 : List Row8 := [
    (((12, [(.record (.int false) (.record (.unit false) (.int false)))]), []), (([], []), []))]

def g : Program :=
  OgData.program [((.mk [] (.owned (.unit ())) [(.record (.int ()) (.record (.unit ()) (.int ()))), (.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 1), ((.mk [(.byBorrow, (.record (.int ()) (.record (.unit ()) (.int ()))))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 12)]
  (code_0)
  [none, none, none, none, none, none, none, none, none, none, none, none, none]

def ifc : Iface := fun _ => none
def own (_ : Nat) : Option (Nat × Nat) := none
def ph : List (Core2.Definition × Nat) := []
def evidence : List (List Row8) := [
  (table_0_0 ++ table_0_8),
  (table_1_0)]
def main_rows : List Row8 := [(((0, []), []), (([], []), []))]
def start : Facts := []
def result : Ty := .unit ()
def after : Facts := []

theorem frame_0_0 : segment (rows evidence 0) (check g own ph evidence 0) 0 5 = true := by rfl
theorem frame_0_5 : segment (rows evidence 0) (check g own ph evidence 0) 5 5 = true := by rfl
theorem frame_0_10 : segment (rows evidence 0) (check g own ph evidence 0) 10 1 = true := by rfl
theorem frame_0 : (rows evidence 0).all (check g own ph evidence 0) = true :=
  OgRows.advance frame_0_0 (
    OgRows.advance frame_0_5 (
    OgRows.advance frame_0_10 (by rfl)))

theorem verdict : validate11 g ifc own ph evidence 0 start main_rows result after = true := by
  unfold validate11
  refine both (both (both (both (by rfl) ?_) (by rfl)) (by rfl)) (by rfl)
  refine cut 1 ?_ ?_
  · exact both (both (frame (by rfl) frame_0) (by rfl)) (by rfl)
  refine cut 1 ?_ ?_
  · rfl
  rfl
end Core0.OgPairCopyPayload

namespace Core0.OgPairDeferOrder.Emitted
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphCallback GraphHandoff
open OgRows

def code_0 : List Node := [
    (.eval (.call 0 []) .give),
    (.openRegion .block 2),
    (.declare 2 3),
    (.eval (.atom (.lit (.int (0)))) (.store (.Owner (2, [])) 4)),
    (.declare 0 5),
    (.eval (.call 1 []) (.store (.Owner (0, [])) 6)),
    (.perform (.watch 1 (0, []) []) 7),
    (.defer [(.inspect (.copyInt (.Owner (0, [])))), (.assign (.Owner (0, [])) (.lit (.int (0))))] 8),
    (.defer [(.touch 1), (.last 1)] 9),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0)))) .give)]

def table_0_0 : List Row8 := [
    (((1, [(.int false), (.unit false), (.int false)]), []), (([], []), [])),
    (((2, [(.int false), (.unit false), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((3, [(.int false), (.unit false), (.int false)]), [((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((4, [(.int false), (.unit false), (.int true)]), [((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((5, [(.int false), (.unit false), (.int true)]), [((.lOpen .block), [(.retireLocal 0), (.retireLocal 2)])]), (([], []), [])),
    (((6, [(.int true), (.unit false), (.int true)]), [((.lOpen .block), [(.retireLocal 0), (.retireLocal 2)])]), (([], []), [])),
    (((7, [(.int true), (.unit false), (.int true)]), [((.lOpen .block), [(.retireLocal 0), (.retireLocal 2)])]), (([(1, (.loan (.loc (0, []))))], [(1, [])]), [])),
    (((8, [(.int true), (.unit false), (.int true)]), [((.lOpen .block), [(.inspect (.copyInt (.Owner (0, [])))), (.assign (.Owner (0, [])) (.lit (.int (0)))), (.retireLocal 0), (.retireLocal 2)])]), (([(1, (.loan (.loc (0, []))))], [(1, [])]), []))]

def table_0_8 : List Row8 := [
    (((9, [(.int true), (.unit false), (.int true)]), [((.lOpen .block), [(.touch 1), (.last 1), (.inspect (.copyInt (.Owner (0, [])))), (.assign (.Owner (0, [])) (.lit (.int (0)))), (.retireLocal 0), (.retireLocal 2)])]), (([(1, (.loan (.loc (0, []))))], [(1, [])]), []))]

def table_1_0 : List Row8 := [
    (((10, []), []), (([], []), []))]

def g : Program :=
  OgData.program [((.mk [] (.owned (.unit ())) [(.int ()), (.unit ()), (.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 1), ((.mk [] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 10)]
  (code_0)
  [none, none, none, none, none, none, none, none, none, none, none]

def ifc : Iface := fun _ => none
def own (_ : Nat) : Option (Nat × Nat) := none
def ph : List (Core2.Definition × Nat) := []
def evidence : List (List Row8) := [
  (table_0_0 ++ table_0_8),
  (table_1_0)]
def main_rows : List Row8 := [(((0, []), []), (([], []), []))]
def start : Facts := []
def result : Ty := .unit ()
def after : Facts := []

theorem frame_0_0 : segment (rows evidence 0) (check g own ph evidence 0) 0 5 = true := by rfl
theorem frame_0_5 : segment (rows evidence 0) (check g own ph evidence 0) 5 4 = true := by rfl
theorem frame_0 : (rows evidence 0).all (check g own ph evidence 0) = true :=
  OgRows.advance frame_0_0 (
    OgRows.advance frame_0_5 (by rfl))

theorem verdict : validate11 g ifc own ph evidence 0 start main_rows result after = true := by
  unfold validate11
  refine both (both (both (both (by rfl) ?_) (by rfl)) (by rfl)) (by rfl)
  refine cut 1 ?_ ?_
  · exact both (both (frame (by rfl) frame_0) (by rfl)) (by rfl)
  refine cut 1 ?_ ?_
  · rfl
  rfl
end Core0.OgPairDeferOrder.Emitted

namespace Core0.OgPairDeferOrderBad.Emitted
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphCallback GraphHandoff
open OgRows

def code_0 : List Node := [
    (.eval (.call 0 []) .give),
    (.openRegion .block 2),
    (.declare 2 3),
    (.eval (.atom (.lit (.int (0)))) (.store (.Owner (2, [])) 4)),
    (.declare 0 5),
    (.eval (.call 1 []) (.store (.Owner (0, [])) 6)),
    (.perform (.watch 1 (0, []) []) 7),
    (.defer [(.touch 1), (.last 1)] 8),
    (.defer [(.inspect (.copyInt (.Owner (0, [])))), (.assign (.Owner (0, [])) (.lit (.int (0))))] 9),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0)))) .give)]

def table_0_0 : List Row8 := [
    (((1, [(.int false), (.unit false), (.int false)]), []), (([], []), [])),
    (((2, [(.int false), (.unit false), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((3, [(.int false), (.unit false), (.int false)]), [((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((4, [(.int false), (.unit false), (.int true)]), [((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((5, [(.int false), (.unit false), (.int true)]), [((.lOpen .block), [(.retireLocal 0), (.retireLocal 2)])]), (([], []), [])),
    (((6, [(.int true), (.unit false), (.int true)]), [((.lOpen .block), [(.retireLocal 0), (.retireLocal 2)])]), (([], []), [])),
    (((7, [(.int true), (.unit false), (.int true)]), [((.lOpen .block), [(.retireLocal 0), (.retireLocal 2)])]), (([(1, (.loan (.loc (0, []))))], [(1, [])]), [])),
    (((8, [(.int true), (.unit false), (.int true)]), [((.lOpen .block), [(.touch 1), (.last 1), (.retireLocal 0), (.retireLocal 2)])]), (([(1, (.loan (.loc (0, []))))], [(1, [])]), []))]

def table_0_8 : List Row8 := [
    (((9, [(.int true), (.unit false), (.int true)]), [((.lOpen .block), [(.inspect (.copyInt (.Owner (0, [])))), (.assign (.Owner (0, [])) (.lit (.int (0)))), (.touch 1), (.last 1), (.retireLocal 0), (.retireLocal 2)])]), (([(1, (.loan (.loc (0, []))))], [(1, [])]), []))]

def table_1_0 : List Row8 := [
    (((10, []), []), (([], []), []))]

def g : Program :=
  OgData.program [((.mk [] (.owned (.unit ())) [(.int ()), (.unit ()), (.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 1), ((.mk [] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 10)]
  (code_0)
  [none, none, none, none, none, none, none, none, none, none, none]

def ifc : Iface := fun _ => none
def own (_ : Nat) : Option (Nat × Nat) := none
def ph : List (Core2.Definition × Nat) := []
def evidence : List (List Row8) := [
  (table_0_0 ++ table_0_8),
  (table_1_0)]
def main_rows : List Row8 := [(((0, []), []), (([], []), []))]
def start : Facts := []
def result : Ty := .unit ()
def after : Facts := []

theorem verdict : validate11 g ifc own ph evidence 0 start main_rows result after = false := by
  unfold validate11
  exact left (left (left (right (miss 0 (by rfl)))))
end Core0.OgPairDeferOrderBad.Emitted

namespace Core0.OgPairFields
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphCallback GraphHandoff
open OgRows

def code_0 : List Node := [
    (.eval (.call 0 []) .give),
    (.openRegion .block 2),
    (.declare 2 3),
    (.eval (.atom (.lit (.int (0)))) (.store (.Owner (2, [])) 4)),
    (.declare 0 5),
    (.eval (.call 1 []) (.store (.Owner (0, [.Fst])) 6)),
    (.eval (.call 1 []) (.store (.Owner (0, [.Snd])) 7)),
    (.perform (.watch 1 (0, [.Fst]) []) 8),
    (.eval (.call 2 [(.lend (.Owner (0, [.Snd])))]) (.ignore 9)),
    (.perform (.touch 1) 10),
    (.perform (.last 1) 11),
    (.perform (.last 1) 12),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give)]

def table_0_0 : List Row8 := [
    (((1, [(.record (.int false) (.int false)), (.unit false), (.int false)]), []), (([], []), [])),
    (((2, [(.record (.int false) (.int false)), (.unit false), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((3, [(.record (.int false) (.int false)), (.unit false), (.int false)]), [((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((4, [(.record (.int false) (.int false)), (.unit false), (.int true)]), [((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((5, [(.record (.int false) (.int false)), (.unit false), (.int true)]), [((.lOpen .block), [(.retireLocal 0), (.retireLocal 2)])]), (([], []), [])),
    (((6, [(.record (.int true) (.int false)), (.unit false), (.int true)]), [((.lOpen .block), [(.retireLocal 0), (.retireLocal 2)])]), (([], []), [])),
    (((7, [(.record (.int true) (.int true)), (.unit false), (.int true)]), [((.lOpen .block), [(.retireLocal 0), (.retireLocal 2)])]), (([], []), [])),
    (((8, [(.record (.int true) (.int true)), (.unit false), (.int true)]), [((.lOpen .block), [(.retireLocal 0), (.retireLocal 2)])]), (([(1, (.loan (.loc (0, [.Fst]))))], [(1, [])]), []))]

def table_0_8 : List Row8 := [
    (((9, [(.record (.int true) (.int true)), (.unit false), (.int true)]), [((.lOpen .block), [(.retireLocal 0), (.retireLocal 2)])]), (([(1, (.loan (.loc (0, [.Fst]))))], [(1, [])]), [])),
    (((10, [(.record (.int true) (.int true)), (.unit false), (.int true)]), [((.lOpen .block), [(.retireLocal 0), (.retireLocal 2)])]), (([(1, (.loan (.loc (0, [.Fst]))))], [(1, [])]), [])),
    (((11, [(.record (.int true) (.int true)), (.unit false), (.int true)]), [((.lOpen .block), [(.retireLocal 0), (.retireLocal 2)])]), (([], []), [])),
    (((12, [(.record (.int true) (.int true)), (.unit false), (.int true)]), [((.lOpen .block), [(.retireLocal 0), (.retireLocal 2)])]), (([], []), []))]

def table_1_0 : List Row8 := [
    (((13, []), []), (([], []), []))]

def table_2_0 : List Row8 := [
    (((14, [(.int false)]), []), (([], []), []))]

def g : Program :=
  OgData.program [((.mk [] (.owned (.unit ())) [(.record (.int ()) (.int ())), (.unit ()), (.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 1), ((.mk [] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 13), ((.mk [(.byMut, (.int ()))] (.owned (.unit ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 14)]
  (code_0)
  [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none]

def ifc : Iface := fun _ => none
def own (_ : Nat) : Option (Nat × Nat) := none
def ph : List (Core2.Definition × Nat) := []
def evidence : List (List Row8) := [
  (table_0_0 ++ table_0_8),
  (table_1_0),
  (table_2_0)]
def main_rows : List Row8 := [(((0, []), []), (([], []), []))]
def start : Facts := []
def result : Ty := .unit ()
def after : Facts := []

theorem frame_0_0 : segment (rows evidence 0) (check g own ph evidence 0) 0 5 = true := by rfl
theorem frame_0_5 : segment (rows evidence 0) (check g own ph evidence 0) 5 5 = true := by rfl
theorem frame_0_10 : segment (rows evidence 0) (check g own ph evidence 0) 10 2 = true := by rfl
theorem frame_0 : (rows evidence 0).all (check g own ph evidence 0) = true :=
  OgRows.advance frame_0_0 (
    OgRows.advance frame_0_5 (
    OgRows.advance frame_0_10 (by rfl)))

theorem verdict : validate11 g ifc own ph evidence 0 start main_rows result after = true := by
  unfold validate11
  refine both (both (both (both (by rfl) ?_) (by rfl)) (by rfl)) (by rfl)
  refine cut 1 ?_ ?_
  · exact both (both (frame (by rfl) frame_0) (by rfl)) (by rfl)
  refine cut 1 ?_ ?_
  · rfl
  refine cut 1 ?_ ?_
  · rfl
  rfl
end Core0.OgPairFields

namespace Core0.OgPairIndex
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphCallback GraphHandoff
open OgRows

def code_0 : List Node := [
    (.eval (.call 0 []) .give),
    (.openRegion .block 2),
    (.declare 0 3),
    (.eval (.call 1 []) (.store (.Owner (0, [])) 4)),
    (.eval (.call 2 [(.lend (.Owner (0, []))), (.takeExpr (.call 1 []))]) (.ignore 5)),
    (.eval (.call 2 [(.lend (.Owner (0, []))), (.takeExpr (.call 1 []))]) (.ignore 6)),
    (.perform (.watch 2 (0, []) []) 7),
    (.perform (.touch 2) 8),
    (.perform (.last 2) 9),
    (.declare 2 10),
    (.eval (.call 1 []) (.store (.Owner (2, [])) 11)),
    (.perform (.inspect (.copyInt (.Owner (0, [])))) 12),
    (.eval (.atom (.move (2, []))) (.store (.Owner (0, [])) 13)),
    (.perform (.last 2) 14),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give)]

def table_0_0 : List Row8 := [
    (((1, [(.int false), (.unit false), (.int false)]), []), (([], []), [])),
    (((2, [(.int false), (.unit false), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((3, [(.int false), (.unit false), (.int false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((4, [(.int true), (.unit false), (.int false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((5, [(.int true), (.unit false), (.int false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((6, [(.int true), (.unit false), (.int false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((7, [(.int true), (.unit false), (.int false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([(2, (.loan (.loc (0, []))))], [(2, [])]), [])),
    (((8, [(.int true), (.unit false), (.int false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([(2, (.loan (.loc (0, []))))], [(2, [])]), []))]

def table_0_8 : List Row8 := [
    (((9, [(.int true), (.unit false), (.int false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((10, [(.int true), (.unit false), (.int false)]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 0)])]), (([], []), [])),
    (((11, [(.int true), (.unit false), (.int true)]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 0)])]), (([], []), [])),
    (((12, [(.int true), (.unit false), (.int true)]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 0)])]), (([], []), [])),
    (((13, [(.int true), (.unit false), (.int false)]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 0)])]), (([], []), [])),
    (((14, [(.int true), (.unit false), (.int false)]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 0)])]), (([], []), []))]

def table_1_0 : List Row8 := [
    (((15, []), []), (([], []), []))]

def table_2_0 : List Row8 := [
    (((16, [(.int false), (.int true)]), []), (([], []), []))]

def g : Program :=
  OgData.program [((.mk [] (.owned (.unit ())) [(.int ()), (.unit ()), (.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 1), ((.mk [] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 15), ((.mk [(.byMut, (.int ())), (.byTake, (.int ()))] (.owned (.unit ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 16)]
  (code_0)
  [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none]

def ifc : Iface := fun _ => none
def own (_ : Nat) : Option (Nat × Nat) := none
def ph : List (Core2.Definition × Nat) := []
def evidence : List (List Row8) := [
  (table_0_0 ++ table_0_8),
  (table_1_0),
  (table_2_0)]
def main_rows : List Row8 := [(((0, []), []), (([], []), []))]
def start : Facts := []
def result : Ty := .unit ()
def after : Facts := []

theorem frame_0_0 : segment (rows evidence 0) (check g own ph evidence 0) 0 5 = true := by rfl
theorem frame_0_5 : segment (rows evidence 0) (check g own ph evidence 0) 5 5 = true := by rfl
theorem frame_0_10 : segment (rows evidence 0) (check g own ph evidence 0) 10 4 = true := by rfl
theorem frame_0 : (rows evidence 0).all (check g own ph evidence 0) = true :=
  OgRows.advance frame_0_0 (
    OgRows.advance frame_0_5 (
    OgRows.advance frame_0_10 (by rfl)))

theorem verdict : validate11 g ifc own ph evidence 0 start main_rows result after = true := by
  unfold validate11
  refine both (both (both (both (by rfl) ?_) (by rfl)) (by rfl)) (by rfl)
  refine cut 1 ?_ ?_
  · exact both (both (frame (by rfl) frame_0) (by rfl)) (by rfl)
  refine cut 1 ?_ ?_
  · rfl
  refine cut 1 ?_ ?_
  · rfl
  rfl
end Core0.OgPairIndex

namespace Core0.OgPairIndexBad
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphCallback GraphHandoff
open OgRows

def code_0 : List Node := [
    (.eval (.call 0 []) .give),
    (.openRegion .block 2),
    (.declare 0 3),
    (.eval (.call 1 []) (.store (.Owner (0, [])) 4)),
    (.eval (.call 2 [(.lend (.Owner (0, []))), (.takeExpr (.call 1 []))]) (.ignore 5)),
    (.eval (.call 2 [(.lend (.Owner (0, []))), (.takeExpr (.call 1 []))]) (.ignore 6)),
    (.perform (.watch 2 (0, []) []) 7),
    (.declare 2 8),
    (.eval (.call 1 []) (.store (.Owner (2, [])) 9)),
    (.perform (.inspect (.copyInt (.Owner (0, [])))) 10),
    (.eval (.atom (.move (2, []))) (.store (.Owner (0, [])) 11)),
    (.perform (.touch 2) 12),
    (.perform (.last 2) 13),
    (.perform (.last 2) 14),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give)]

def table_0_0 : List Row8 := [
    (((1, [(.int false), (.unit false), (.int false)]), []), (([], []), [])),
    (((2, [(.int false), (.unit false), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((3, [(.int false), (.unit false), (.int false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((4, [(.int true), (.unit false), (.int false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((5, [(.int true), (.unit false), (.int false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((6, [(.int true), (.unit false), (.int false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((7, [(.int true), (.unit false), (.int false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([(2, (.loan (.loc (0, []))))], [(2, [])]), [])),
    (((8, [(.int true), (.unit false), (.int false)]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 0)])]), (([(2, (.loan (.loc (0, []))))], [(2, [])]), []))]

def table_0_8 : List Row8 := [
    (((9, [(.int true), (.unit false), (.int true)]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 0)])]), (([(2, (.loan (.loc (0, []))))], [(2, [])]), [])),
    (((10, [(.int true), (.unit false), (.int true)]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 0)])]), (([(2, (.loan (.loc (0, []))))], [(2, [])]), []))]

def table_1_0 : List Row8 := [
    (((15, []), []), (([], []), []))]

def table_2_0 : List Row8 := [
    (((16, [(.int false), (.int true)]), []), (([], []), []))]

def g : Program :=
  OgData.program [((.mk [] (.owned (.unit ())) [(.int ()), (.unit ()), (.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 1), ((.mk [] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 15), ((.mk [(.byMut, (.int ())), (.byTake, (.int ()))] (.owned (.unit ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 16)]
  (code_0)
  [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none]

def ifc : Iface := fun _ => none
def own (_ : Nat) : Option (Nat × Nat) := none
def ph : List (Core2.Definition × Nat) := []
def evidence : List (List Row8) := [
  (table_0_0 ++ table_0_8),
  (table_1_0),
  (table_2_0)]
def main_rows : List Row8 := [(((0, []), []), (([], []), []))]
def start : Facts := []
def result : Ty := .unit ()
def after : Facts := []

theorem verdict : validate11 g ifc own ph evidence 0 start main_rows result after = false := by
  unfold validate11
  exact left (left (left (right (miss 0 (by rfl)))))
end Core0.OgPairIndexBad

namespace Core0.OgPairJoin
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphCallback GraphHandoff
open OgRows

def code_0 : List Node := [
    (.eval (.call 1 []) .give),
    (.openRegion .block 2),
    (.declare 3 3),
    (.eval (.atom (.lit (.int (0)))) (.store (.Owner (3, [])) 4)),
    (.declare 1 5),
    (.eval (.call 2 []) (.store (.Owner (1, [])) 6)),
    (.perform (.watch 2 (3, []) []) 7),
    (.perform (.inspect (.copyInt (.Via 0 []))) 8),
    (.eval (.call 3 [(.lend (.Via 0 [])), (.takeLiteral (.int (0)))]) (.test 9 12)),
    (.openRegion .block 10),
    (.perform (.watch 2 (1, []) []) 11),
    (.fallTo 15),
    (.openRegion .block 13),
    (.perform (.watch 2 (3, []) []) 14),
    (.fallTo 15),
    (.perform (.watch 2 (3, []) []) 16),
    (.eval (.call 4 [(.lend (.Owner (1, [])))]) (.ignore 17)),
    (.perform (.touch 2) 18),
    (.perform (.last 2) 19),
    (.perform (.last 2) 20),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.openRegion .block 22)]

def code_22 : List Node := [
    (.declare 0 23),
    (.eval (.atom (.lit (.int (0)))) (.store (.Owner (0, [])) 24)),
    (.eval (.call 0 [(.lend (.Owner (0, [])))]) (.ignore 25)),
    (.declare 1 26),
    (.eval (.atom (.lit (.int (1)))) (.store (.Owner (1, [])) 27)),
    (.eval (.call 0 [(.lend (.Owner (1, [])))]) (.ignore 28)),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give)]

def table_0_0 : List Row8 := [
    (((1, [(.int false), (.int false), (.unit false), (.int false)]), []), (([], []), [])),
    (((2, [(.int false), (.int false), (.unit false), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((3, [(.int false), (.int false), (.unit false), (.int false)]), [((.lOpen .block), [(.retireLocal 3)])]), (([], []), [])),
    (((4, [(.int false), (.int false), (.unit false), (.int true)]), [((.lOpen .block), [(.retireLocal 3)])]), (([], []), [])),
    (((5, [(.int false), (.int false), (.unit false), (.int true)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 3)])]), (([], []), [])),
    (((6, [(.int false), (.int true), (.unit false), (.int true)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 3)])]), (([], []), [])),
    (((7, [(.int false), (.int true), (.unit false), (.int true)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 3)])]), (([(2, (.loan (.loc (3, []))))], [(2, [])]), [])),
    (((8, [(.int false), (.int true), (.unit false), (.int true)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 3)])]), (([(2, (.loan (.loc (3, []))))], [(2, [])]), []))]

def table_0_8 : List Row8 := [
    (((9, [(.int false), (.int true), (.unit false), (.int true)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 3)])]), (([(2, (.loan (.loc (3, []))))], [(2, [])]), [])),
    (((12, [(.int false), (.int true), (.unit false), (.int true)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 3)])]), (([(2, (.loan (.loc (3, []))))], [(2, [])]), [])),
    (((10, [(.int false), (.int true), (.unit false), (.int true)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 3)])]), (([(2, (.loan (.loc (3, []))))], [(2, [])]), [])),
    (((13, [(.int false), (.int true), (.unit false), (.int true)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 3)])]), (([(2, (.loan (.loc (3, []))))], [(2, [])]), [])),
    (((11, [(.int false), (.int true), (.unit false), (.int true)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 3)])]), (([(2, (.loan (.loc (1, []))))], [(2, [])]), [])),
    (((14, [(.int false), (.int true), (.unit false), (.int true)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 3)])]), (([(2, (.loan (.loc (3, []))))], [(2, [])]), [])),
    (((15, [(.int false), (.int true), (.unit false), (.int true)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 3)])]), (([(2, (.loan (.loc (1, []))))], [(2, [])]), [])),
    (((15, [(.int false), (.int true), (.unit false), (.int true)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 3)])]), (([(2, (.loan (.loc (3, []))))], [(2, [])]), []))]

def table_0_16 : List Row8 := [
    (((16, [(.int false), (.int true), (.unit false), (.int true)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 3)])]), (([(2, (.loan (.loc (3, []))))], [(2, [])]), [])),
    (((17, [(.int false), (.int true), (.unit false), (.int true)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 3)])]), (([(2, (.loan (.loc (3, []))))], [(2, [])]), [])),
    (((18, [(.int false), (.int true), (.unit false), (.int true)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 3)])]), (([(2, (.loan (.loc (3, []))))], [(2, [])]), [])),
    (((19, [(.int false), (.int true), (.unit false), (.int true)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 3)])]), (([], []), [])),
    (((20, [(.int false), (.int true), (.unit false), (.int true)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 3)])]), (([], []), []))]

def table_1_0 : List Row8 := [
    (((21, [(.int false), (.int false)]), []), (([], []), [])),
    (((22, [(.int false), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((23, [(.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((24, [(.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((25, [(.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((26, [(.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((27, [(.int true), (.int true)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((28, [(.int true), (.int true)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), []))]

def table_2_0 : List Row8 := [
    (((29, []), []), (([], []), []))]

def table_3_0 : List Row8 := [
    (((30, [(.int false), (.int true)]), []), (([], []), []))]

def table_4_0 : List Row8 := [
    (((31, [(.int false)]), []), (([], []), []))]

def g : Program :=
  OgData.program [((.mk [(.byBorrow, (.int ()))] (.owned (.unit ())) [(.int ()), (.unit ()), (.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 1), ((.mk [] (.owned (.unit ())) [(.int ()), (.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 21), ((.mk [] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 29), ((.mk [(.byBorrow, (.int ())), (.byTake, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 30), ((.mk [(.byMut, (.int ()))] (.owned (.unit ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 31)]
  (code_0 ++ code_22)
  [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none]

def ifc : Iface := fun _ => none
def own (_ : Nat) : Option (Nat × Nat) := none
def ph : List (Core2.Definition × Nat) := []
def evidence : List (List Row8) := [
  (table_0_0 ++ table_0_8 ++ table_0_16),
  (table_1_0),
  (table_2_0),
  (table_3_0),
  (table_4_0)]
def main_rows : List Row8 := [(((0, []), []), (([], []), []))]
def start : Facts := []
def result : Ty := .unit ()
def after : Facts := []

theorem frame_0_0 : segment (rows evidence 0) (check g own ph evidence 0) 0 5 = true := by rfl
theorem frame_0_5 : segment (rows evidence 0) (check g own ph evidence 0) 5 5 = true := by rfl
theorem frame_0_10 : segment (rows evidence 0) (check g own ph evidence 0) 10 5 = true := by rfl
theorem frame_0_15 : segment (rows evidence 0) (check g own ph evidence 0) 15 5 = true := by rfl
theorem frame_0_20 : segment (rows evidence 0) (check g own ph evidence 0) 20 1 = true := by rfl
theorem frame_0 : (rows evidence 0).all (check g own ph evidence 0) = true :=
  OgRows.advance frame_0_0 (
    OgRows.advance frame_0_5 (
    OgRows.advance frame_0_10 (
    OgRows.advance frame_0_15 (
    OgRows.advance frame_0_20 (by rfl)))))

theorem frame_1_0 : segment (rows evidence 1) (check g own ph evidence 1) 0 5 = true := by rfl
theorem frame_1_5 : segment (rows evidence 1) (check g own ph evidence 1) 5 3 = true := by rfl
theorem frame_1 : (rows evidence 1).all (check g own ph evidence 1) = true :=
  OgRows.advance frame_1_0 (
    OgRows.advance frame_1_5 (by rfl))

theorem verdict : validate11 g ifc own ph evidence 0 start main_rows result after = true := by
  unfold validate11
  refine both (both (both (both (by rfl) ?_) (by rfl)) (by rfl)) (by rfl)
  refine cut 1 ?_ ?_
  · exact both (both (frame (by rfl) frame_0) (by rfl)) (by rfl)
  refine cut 1 ?_ ?_
  · exact both (both (frame (by rfl) frame_1) (by rfl)) (by rfl)
  refine cut 1 ?_ ?_
  · rfl
  refine cut 1 ?_ ?_
  · rfl
  refine cut 1 ?_ ?_
  · rfl
  rfl
end Core0.OgPairJoin

namespace Core0.OgPairJoinBad
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphCallback GraphHandoff
open OgRows

def code_0 : List Node := [
    (.eval (.call 1 []) .give),
    (.openRegion .block 2),
    (.declare 3 3),
    (.eval (.atom (.lit (.int (0)))) (.store (.Owner (3, [])) 4)),
    (.declare 1 5),
    (.eval (.call 2 []) (.store (.Owner (1, [])) 6)),
    (.perform (.watch 2 (3, []) []) 7),
    (.perform (.inspect (.copyInt (.Via 0 []))) 8),
    (.eval (.call 3 [(.lend (.Via 0 [])), (.takeLiteral (.int (0)))]) (.test 9 12)),
    (.openRegion .block 10),
    (.perform (.watch 2 (1, []) []) 11),
    (.fallTo 15),
    (.openRegion .block 13),
    (.perform (.watch 2 (3, []) []) 14),
    (.fallTo 15),
    (.eval (.call 4 [(.lend (.Owner (1, [])))]) (.ignore 16)),
    (.perform (.touch 2) 17),
    (.perform (.last 2) 18),
    (.perform (.last 2) 19),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.openRegion .block 21),
    (.declare 0 22)]

def code_22 : List Node := [
    (.eval (.atom (.lit (.int (0)))) (.store (.Owner (0, [])) 23)),
    (.eval (.call 0 [(.lend (.Owner (0, [])))]) (.ignore 24)),
    (.declare 1 25),
    (.eval (.atom (.lit (.int (1)))) (.store (.Owner (1, [])) 26)),
    (.eval (.call 0 [(.lend (.Owner (1, [])))]) (.ignore 27)),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give)]

def table_0_0 : List Row8 := [
    (((1, [(.int false), (.int false), (.unit false), (.int false)]), []), (([], []), [])),
    (((2, [(.int false), (.int false), (.unit false), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((3, [(.int false), (.int false), (.unit false), (.int false)]), [((.lOpen .block), [(.retireLocal 3)])]), (([], []), [])),
    (((4, [(.int false), (.int false), (.unit false), (.int true)]), [((.lOpen .block), [(.retireLocal 3)])]), (([], []), [])),
    (((5, [(.int false), (.int false), (.unit false), (.int true)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 3)])]), (([], []), [])),
    (((6, [(.int false), (.int true), (.unit false), (.int true)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 3)])]), (([], []), [])),
    (((7, [(.int false), (.int true), (.unit false), (.int true)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 3)])]), (([(2, (.loan (.loc (3, []))))], [(2, [])]), [])),
    (((8, [(.int false), (.int true), (.unit false), (.int true)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 3)])]), (([(2, (.loan (.loc (3, []))))], [(2, [])]), []))]

def table_0_8 : List Row8 := [
    (((9, [(.int false), (.int true), (.unit false), (.int true)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 3)])]), (([(2, (.loan (.loc (3, []))))], [(2, [])]), [])),
    (((12, [(.int false), (.int true), (.unit false), (.int true)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 3)])]), (([(2, (.loan (.loc (3, []))))], [(2, [])]), [])),
    (((10, [(.int false), (.int true), (.unit false), (.int true)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 3)])]), (([(2, (.loan (.loc (3, []))))], [(2, [])]), [])),
    (((13, [(.int false), (.int true), (.unit false), (.int true)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 3)])]), (([(2, (.loan (.loc (3, []))))], [(2, [])]), [])),
    (((11, [(.int false), (.int true), (.unit false), (.int true)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 3)])]), (([(2, (.loan (.loc (1, []))))], [(2, [])]), [])),
    (((14, [(.int false), (.int true), (.unit false), (.int true)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 3)])]), (([(2, (.loan (.loc (3, []))))], [(2, [])]), [])),
    (((15, [(.int false), (.int true), (.unit false), (.int true)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 3)])]), (([(2, (.loan (.loc (1, []))))], [(2, [])]), [])),
    (((15, [(.int false), (.int true), (.unit false), (.int true)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 3)])]), (([(2, (.loan (.loc (3, []))))], [(2, [])]), []))]

def table_0_16 : List Row8 := [
    (((16, [(.int false), (.int true), (.unit false), (.int true)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 3)])]), (([(2, (.loan (.loc (3, []))))], [(2, [])]), [])),
    (((17, [(.int false), (.int true), (.unit false), (.int true)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 3)])]), (([(2, (.loan (.loc (3, []))))], [(2, [])]), [])),
    (((18, [(.int false), (.int true), (.unit false), (.int true)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 3)])]), (([], []), [])),
    (((19, [(.int false), (.int true), (.unit false), (.int true)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 3)])]), (([], []), []))]

def table_1_0 : List Row8 := [
    (((20, [(.int false), (.int false)]), []), (([], []), [])),
    (((21, [(.int false), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((22, [(.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((23, [(.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((24, [(.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((25, [(.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((26, [(.int true), (.int true)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((27, [(.int true), (.int true)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), []))]

def table_2_0 : List Row8 := [
    (((28, []), []), (([], []), []))]

def table_3_0 : List Row8 := [
    (((29, [(.int false), (.int true)]), []), (([], []), []))]

def table_4_0 : List Row8 := [
    (((30, [(.int false)]), []), (([], []), []))]

def g : Program :=
  OgData.program [((.mk [(.byBorrow, (.int ()))] (.owned (.unit ())) [(.int ()), (.unit ()), (.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 1), ((.mk [] (.owned (.unit ())) [(.int ()), (.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 20), ((.mk [] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 28), ((.mk [(.byBorrow, (.int ())), (.byTake, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 29), ((.mk [(.byMut, (.int ()))] (.owned (.unit ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 30)]
  (code_0 ++ code_22)
  [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none]

def ifc : Iface := fun _ => none
def own (_ : Nat) : Option (Nat × Nat) := none
def ph : List (Core2.Definition × Nat) := []
def evidence : List (List Row8) := [
  (table_0_0 ++ table_0_8 ++ table_0_16),
  (table_1_0),
  (table_2_0),
  (table_3_0),
  (table_4_0)]
def main_rows : List Row8 := [(((0, []), []), (([], []), []))]
def start : Facts := []
def result : Ty := .unit ()
def after : Facts := []

theorem verdict : validate11 g ifc own ph evidence 0 start main_rows result after = false := by
  unfold validate11
  exact left (left (left (right (miss 0 (by rfl)))))
end Core0.OgPairJoinBad

namespace Core0.OgPairMatchArm
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphCallback GraphHandoff
open OgRows

def code_0 : List Node := [
    (.eval (.call 0 []) .give),
    (.openRegion .block 2),
    (.declare 0 3),
    (.eval (.atom (.lit (.record (.int (1)) (.record (.unit ()) (.record (.int (0)) (.int (0))))))) (.store (.Owner (0, [])) 4)),
    (.eval (.atom (.lit (.int (5)))) (.store (.Owner (0, [.Snd, .Snd, .Fst])) 5)),
    (.eval (.call 1 []) (.store (.Owner (0, [.Snd, .Snd, .Snd])) 6)),
    (.eval (.call 2 [(.lend (.Owner (0, [])))]) (.test 7 18)),
    (.openRegion .block 8),
    (.perform (.watch 2 (0, [.Snd, .Snd]) [.Fst]) 9),
    (.perform (.watch 3 (0, [.Snd, .Snd]) [.Snd]) 10),
    (.perform (.touch 2) 11),
    (.perform (.touch 3) 12),
    (.perform (.last 2) 13),
    (.perform (.last 3) 14),
    (.eval (.atom (.lit (.record (.int (0)) (.record (.unit ()) (.record (.int (0)) (.int (0))))))) (.store (.Owner (0, [])) 15)),
    (.perform (.last 2) 16),
    (.perform (.last 3) 17),
    (.fallTo 20),
    (.openRegion .block 19),
    (.fallTo 20),
    (.perform (.last 2) 21),
    (.perform (.last 3) 22)]

def code_22 : List Node := [
    (.perform (.last 2) 23),
    (.perform (.last 3) 24),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give)]

def table_0_0 : List Row8 := [
    (((1, [(.record (.int false) (.record (.unit false) (.record (.int false) (.int false)))), (.unit false)]), []), (([], []), [])),
    (((2, [(.record (.int false) (.record (.unit false) (.record (.int false) (.int false)))), (.unit false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((3, [(.record (.int false) (.record (.unit false) (.record (.int false) (.int false)))), (.unit false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((4, [(.record (.int true) (.record (.unit true) (.record (.int true) (.int true)))), (.unit false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((5, [(.record (.int true) (.record (.unit true) (.record (.int true) (.int true)))), (.unit false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((6, [(.record (.int true) (.record (.unit true) (.record (.int true) (.int true)))), (.unit false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((7, [(.record (.int true) (.record (.unit true) (.record (.int true) (.int true)))), (.unit false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((18, [(.record (.int true) (.record (.unit true) (.record (.int true) (.int true)))), (.unit false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), []))]

def table_0_8 : List Row8 := [
    (((8, [(.record (.int true) (.record (.unit true) (.record (.int true) (.int true)))), (.unit false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((19, [(.record (.int true) (.record (.unit true) (.record (.int true) (.int true)))), (.unit false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((9, [(.record (.int true) (.record (.unit true) (.record (.int true) (.int true)))), (.unit false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 0)])]), (([(2, (.loan (.loc (0, [.Snd, .Snd]))))], [(2, [.Fst])]), [])),
    (((20, [(.record (.int true) (.record (.unit true) (.record (.int true) (.int true)))), (.unit false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((10, [(.record (.int true) (.record (.unit true) (.record (.int true) (.int true)))), (.unit false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 0)])]), (([(2, (.loan (.loc (0, [.Snd, .Snd])))), (3, (.loan (.loc (0, [.Snd, .Snd]))))], [(3, [.Snd]), (2, [.Fst])]), [])),
    (((21, [(.record (.int true) (.record (.unit true) (.record (.int true) (.int true)))), (.unit false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((11, [(.record (.int true) (.record (.unit true) (.record (.int true) (.int true)))), (.unit false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 0)])]), (([(2, (.loan (.loc (0, [.Snd, .Snd])))), (3, (.loan (.loc (0, [.Snd, .Snd]))))], [(3, [.Snd]), (2, [.Fst])]), [])),
    (((22, [(.record (.int true) (.record (.unit true) (.record (.int true) (.int true)))), (.unit false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), []))]

def table_0_16 : List Row8 := [
    (((12, [(.record (.int true) (.record (.unit true) (.record (.int true) (.int true)))), (.unit false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 0)])]), (([(2, (.loan (.loc (0, [.Snd, .Snd])))), (3, (.loan (.loc (0, [.Snd, .Snd]))))], [(3, [.Snd]), (2, [.Fst])]), [])),
    (((23, [(.record (.int true) (.record (.unit true) (.record (.int true) (.int true)))), (.unit false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((13, [(.record (.int true) (.record (.unit true) (.record (.int true) (.int true)))), (.unit false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 0)])]), (([(3, (.loan (.loc (0, [.Snd, .Snd]))))], [(3, [.Snd])]), [])),
    (((24, [(.record (.int true) (.record (.unit true) (.record (.int true) (.int true)))), (.unit false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((14, [(.record (.int true) (.record (.unit true) (.record (.int true) (.int true)))), (.unit false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((15, [(.record (.int true) (.record (.unit true) (.record (.int true) (.int true)))), (.unit false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((16, [(.record (.int true) (.record (.unit true) (.record (.int true) (.int true)))), (.unit false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((17, [(.record (.int true) (.record (.unit true) (.record (.int true) (.int true)))), (.unit false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 0)])]), (([], []), []))]

def table_1_0 : List Row8 := [
    (((25, []), []), (([], []), []))]

def table_2_0 : List Row8 := [
    (((26, [(.record (.int false) (.record (.unit false) (.record (.int false) (.int false))))]), []), (([], []), []))]

def g : Program :=
  OgData.program [((.mk [] (.owned (.unit ())) [(.record (.int ()) (.record (.unit ()) (.record (.int ()) (.int ())))), (.unit ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 1), ((.mk [] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 25), ((.mk [(.byBorrow, (.record (.int ()) (.record (.unit ()) (.record (.int ()) (.int ())))))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 26)]
  (code_0 ++ code_22)
  [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none]

def ifc : Iface := fun _ => none
def own (_ : Nat) : Option (Nat × Nat) := none
def ph : List (Core2.Definition × Nat) := []
def evidence : List (List Row8) := [
  (table_0_0 ++ table_0_8 ++ table_0_16),
  (table_1_0),
  (table_2_0)]
def main_rows : List Row8 := [(((0, []), []), (([], []), []))]
def start : Facts := []
def result : Ty := .unit ()
def after : Facts := []

theorem frame_0_0 : segment (rows evidence 0) (check g own ph evidence 0) 0 5 = true := by rfl
theorem frame_0_5 : segment (rows evidence 0) (check g own ph evidence 0) 5 5 = true := by rfl
theorem frame_0_10 : segment (rows evidence 0) (check g own ph evidence 0) 10 5 = true := by rfl
theorem frame_0_15 : segment (rows evidence 0) (check g own ph evidence 0) 15 5 = true := by rfl
theorem frame_0_20 : segment (rows evidence 0) (check g own ph evidence 0) 20 4 = true := by rfl
theorem frame_0 : (rows evidence 0).all (check g own ph evidence 0) = true :=
  OgRows.advance frame_0_0 (
    OgRows.advance frame_0_5 (
    OgRows.advance frame_0_10 (
    OgRows.advance frame_0_15 (
    OgRows.advance frame_0_20 (by rfl)))))

theorem verdict : validate11 g ifc own ph evidence 0 start main_rows result after = true := by
  unfold validate11
  refine both (both (both (both (by rfl) ?_) (by rfl)) (by rfl)) (by rfl)
  refine cut 1 ?_ ?_
  · exact both (both (frame (by rfl) frame_0) (by rfl)) (by rfl)
  refine cut 1 ?_ ?_
  · rfl
  refine cut 1 ?_ ?_
  · rfl
  rfl
end Core0.OgPairMatchArm

namespace Core0.OgPairPattern
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphCallback GraphHandoff
open OgRows

def code_0 : List Node := [
    (.eval (.call 0 []) .give),
    (.openRegion .block 2),
    (.declare 0 3),
    (.eval (.atom (.lit (.record (.int (1)) (.record (.unit ()) (.record (.int (0)) (.int (0))))))) (.store (.Owner (0, [])) 4)),
    (.eval (.atom (.lit (.int (5)))) (.store (.Owner (0, [.Snd, .Snd, .Fst])) 5)),
    (.eval (.call 1 []) (.store (.Owner (0, [.Snd, .Snd, .Snd])) 6)),
    (.eval (.call 2 [(.lend (.Owner (0, [])))]) (.test 7 18)),
    (.openRegion .block 8),
    (.perform (.watch 2 (0, [.Snd, .Snd]) [.Fst]) 9),
    (.perform (.watch 3 (0, [.Snd, .Snd]) [.Snd]) 10),
    (.perform (.touch 2) 11),
    (.perform (.touch 3) 12),
    (.perform (.last 2) 13),
    (.perform (.last 3) 14),
    (.eval (.atom (.lit (.record (.int (0)) (.record (.unit ()) (.record (.int (0)) (.int (0))))))) (.store (.Owner (0, [])) 15)),
    (.perform (.last 2) 16),
    (.perform (.last 3) 17),
    (.fallTo 18),
    (.perform (.last 2) 19),
    (.perform (.last 3) 20),
    (.perform (.last 2) 21),
    (.perform (.last 3) 22)]

def code_22 : List Node := [
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give)]

def table_0_0 : List Row8 := [
    (((1, [(.record (.int false) (.record (.unit false) (.record (.int false) (.int false)))), (.unit false)]), []), (([], []), [])),
    (((2, [(.record (.int false) (.record (.unit false) (.record (.int false) (.int false)))), (.unit false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((3, [(.record (.int false) (.record (.unit false) (.record (.int false) (.int false)))), (.unit false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((4, [(.record (.int true) (.record (.unit true) (.record (.int true) (.int true)))), (.unit false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((5, [(.record (.int true) (.record (.unit true) (.record (.int true) (.int true)))), (.unit false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((6, [(.record (.int true) (.record (.unit true) (.record (.int true) (.int true)))), (.unit false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((7, [(.record (.int true) (.record (.unit true) (.record (.int true) (.int true)))), (.unit false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((18, [(.record (.int true) (.record (.unit true) (.record (.int true) (.int true)))), (.unit false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), []))]

def table_0_8 : List Row8 := [
    (((8, [(.record (.int true) (.record (.unit true) (.record (.int true) (.int true)))), (.unit false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((19, [(.record (.int true) (.record (.unit true) (.record (.int true) (.int true)))), (.unit false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((9, [(.record (.int true) (.record (.unit true) (.record (.int true) (.int true)))), (.unit false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 0)])]), (([(2, (.loan (.loc (0, [.Snd, .Snd]))))], [(2, [.Fst])]), [])),
    (((20, [(.record (.int true) (.record (.unit true) (.record (.int true) (.int true)))), (.unit false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((10, [(.record (.int true) (.record (.unit true) (.record (.int true) (.int true)))), (.unit false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 0)])]), (([(2, (.loan (.loc (0, [.Snd, .Snd])))), (3, (.loan (.loc (0, [.Snd, .Snd]))))], [(3, [.Snd]), (2, [.Fst])]), [])),
    (((21, [(.record (.int true) (.record (.unit true) (.record (.int true) (.int true)))), (.unit false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((11, [(.record (.int true) (.record (.unit true) (.record (.int true) (.int true)))), (.unit false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 0)])]), (([(2, (.loan (.loc (0, [.Snd, .Snd])))), (3, (.loan (.loc (0, [.Snd, .Snd]))))], [(3, [.Snd]), (2, [.Fst])]), [])),
    (((22, [(.record (.int true) (.record (.unit true) (.record (.int true) (.int true)))), (.unit false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), []))]

def table_0_16 : List Row8 := [
    (((12, [(.record (.int true) (.record (.unit true) (.record (.int true) (.int true)))), (.unit false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 0)])]), (([(2, (.loan (.loc (0, [.Snd, .Snd])))), (3, (.loan (.loc (0, [.Snd, .Snd]))))], [(3, [.Snd]), (2, [.Fst])]), [])),
    (((13, [(.record (.int true) (.record (.unit true) (.record (.int true) (.int true)))), (.unit false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 0)])]), (([(3, (.loan (.loc (0, [.Snd, .Snd]))))], [(3, [.Snd])]), [])),
    (((14, [(.record (.int true) (.record (.unit true) (.record (.int true) (.int true)))), (.unit false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((15, [(.record (.int true) (.record (.unit true) (.record (.int true) (.int true)))), (.unit false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((16, [(.record (.int true) (.record (.unit true) (.record (.int true) (.int true)))), (.unit false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((17, [(.record (.int true) (.record (.unit true) (.record (.int true) (.int true)))), (.unit false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 0)])]), (([], []), []))]

def table_1_0 : List Row8 := [
    (((23, []), []), (([], []), []))]

def table_2_0 : List Row8 := [
    (((24, [(.record (.int false) (.record (.unit false) (.record (.int false) (.int false))))]), []), (([], []), []))]

def g : Program :=
  OgData.program [((.mk [] (.owned (.unit ())) [(.record (.int ()) (.record (.unit ()) (.record (.int ()) (.int ())))), (.unit ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 1), ((.mk [] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 23), ((.mk [(.byBorrow, (.record (.int ()) (.record (.unit ()) (.record (.int ()) (.int ())))))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 24)]
  (code_0 ++ code_22)
  [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none]

def ifc : Iface := fun _ => none
def own (_ : Nat) : Option (Nat × Nat) := none
def ph : List (Core2.Definition × Nat) := []
def evidence : List (List Row8) := [
  (table_0_0 ++ table_0_8 ++ table_0_16),
  (table_1_0),
  (table_2_0)]
def main_rows : List Row8 := [(((0, []), []), (([], []), []))]
def start : Facts := []
def result : Ty := .unit ()
def after : Facts := []

theorem frame_0_0 : segment (rows evidence 0) (check g own ph evidence 0) 0 5 = true := by rfl
theorem frame_0_5 : segment (rows evidence 0) (check g own ph evidence 0) 5 5 = true := by rfl
theorem frame_0_10 : segment (rows evidence 0) (check g own ph evidence 0) 10 5 = true := by rfl
theorem frame_0_15 : segment (rows evidence 0) (check g own ph evidence 0) 15 5 = true := by rfl
theorem frame_0_20 : segment (rows evidence 0) (check g own ph evidence 0) 20 2 = true := by rfl
theorem frame_0 : (rows evidence 0).all (check g own ph evidence 0) = true :=
  OgRows.advance frame_0_0 (
    OgRows.advance frame_0_5 (
    OgRows.advance frame_0_10 (
    OgRows.advance frame_0_15 (
    OgRows.advance frame_0_20 (by rfl)))))

theorem verdict : validate11 g ifc own ph evidence 0 start main_rows result after = true := by
  unfold validate11
  refine both (both (both (both (by rfl) ?_) (by rfl)) (by rfl)) (by rfl)
  refine cut 1 ?_ ?_
  · exact both (both (frame (by rfl) frame_0) (by rfl)) (by rfl)
  refine cut 1 ?_ ?_
  · rfl
  refine cut 1 ?_ ?_
  · rfl
  rfl
end Core0.OgPairPattern
