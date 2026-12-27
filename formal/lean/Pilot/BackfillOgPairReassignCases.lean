import Pilot.BackfillOgRows

set_option autoImplicit false
set_option maxHeartbeats 12000000
set_option maxRecDepth 8192

namespace Core0.OgPairReassign
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphCallback GraphHandoff
open OgRows

def code_0 : List Node := [
    (.eval (.call 0 []) .give),
    (.openRegion .block 2),
    (.declare 2 3),
    (.eval (.atom (.lit (.int (0)))) (.store (.Owner (2, [])) 4)),
    (.declare 0 5),
    (.eval (.call 1 []) (.store (.Owner (0, [])) 6)),
    (.perform (.watch 1 (2, []) []) 7),
    (.perform (.watch 1 (0, []) []) 8),
    (.perform (.touch 1) 9),
    (.perform (.last 1) 10),
    (.eval (.call 2 [(.lend (.Owner (0, [])))]) (.ignore 11)),
    (.perform (.last 1) 12),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give)]

def table_0_0 : List Row8 := [
    (((1, [(.int false), (.unit false), (.int false)]), []), (([], []), [])),
    (((2, [(.int false), (.unit false), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((3, [(.int false), (.unit false), (.int false)]), [((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((4, [(.int false), (.unit false), (.int true)]), [((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((5, [(.int false), (.unit false), (.int true)]), [((.lOpen .block), [(.retireLocal 0), (.retireLocal 2)])]), (([], []), [])),
    (((6, [(.int true), (.unit false), (.int true)]), [((.lOpen .block), [(.retireLocal 0), (.retireLocal 2)])]), (([], []), [])),
    (((7, [(.int true), (.unit false), (.int true)]), [((.lOpen .block), [(.retireLocal 0), (.retireLocal 2)])]), (([(1, (.loan (.loc (2, []))))], [(1, [])]), [])),
    (((8, [(.int true), (.unit false), (.int true)]), [((.lOpen .block), [(.retireLocal 0), (.retireLocal 2)])]), (([(1, (.loan (.loc (0, []))))], [(1, [])]), []))]

def table_0_8 : List Row8 := [
    (((9, [(.int true), (.unit false), (.int true)]), [((.lOpen .block), [(.retireLocal 0), (.retireLocal 2)])]), (([(1, (.loan (.loc (0, []))))], [(1, [])]), [])),
    (((10, [(.int true), (.unit false), (.int true)]), [((.lOpen .block), [(.retireLocal 0), (.retireLocal 2)])]), (([], []), [])),
    (((11, [(.int true), (.unit false), (.int true)]), [((.lOpen .block), [(.retireLocal 0), (.retireLocal 2)])]), (([], []), [])),
    (((12, [(.int true), (.unit false), (.int true)]), [((.lOpen .block), [(.retireLocal 0), (.retireLocal 2)])]), (([], []), []))]

def table_1_0 : List Row8 := [
    (((13, []), []), (([], []), []))]

def table_2_0 : List Row8 := [
    (((14, [(.int false)]), []), (([], []), []))]

def g : Program :=
  OgData.program [((.mk [] (.owned (.unit ())) [(.int ()), (.unit ()), (.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 1), ((.mk [] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 13), ((.mk [(.byMut, (.int ()))] (.owned (.unit ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 14)]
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
end Core0.OgPairReassign

namespace Core0.OgPairReceiver
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphCallback GraphHandoff
open OgRows

def code_0 : List Node := [
    (.eval (.call 0 []) .give),
    (.openRegion .block 2),
    (.declare 0 3),
    (.eval (.call 1 []) (.store (.Owner (0, [])) 4)),
    (.declare 1 5),
    (.eval (.call 2 [(.lend (.Owner (0, [])))]) (.store (.Owner (1, [])) 6)),
    (.eval (.call 3 [(.lend (.Owner (0, []))), (.lend (.Owner (1, [])))]) (.ignore 7)),
    (.perform (.inspect (.copyInt (.Owner (0, [])))) 8),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give)]

def table_0_0 : List Row8 := [
    (((1, [(.int false), (.int false)]), []), (([], []), [])),
    (((2, [(.int false), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((3, [(.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((4, [(.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((5, [(.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((6, [(.int true), (.int true)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((7, [(.int true), (.int true)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((8, [(.int true), (.int true)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), []))]

def table_1_0 : List Row8 := [
    (((9, []), []), (([], []), []))]

def table_2_0 : List Row8 := [
    (((10, [(.int false)]), []), (([], []), []))]

def table_3_0 : List Row8 := [
    (((11, [(.int false), (.int false)]), []), (([], []), []))]

def g : Program :=
  OgData.program [((.mk [] (.owned (.unit ())) [(.int ()), (.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 1), ((.mk [] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 9), ((.mk [(.byBorrow, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 10), ((.mk [(.byMut, (.int ())), (.byBorrow, (.int ()))] (.owned (.unit ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 11)]
  (code_0)
  [none, none, none, none, none, none, none, none, none, none, none, none]

def ifc : Iface := fun _ => none
def own (_ : Nat) : Option (Nat × Nat) := none
def ph : List (Core2.Definition × Nat) := []
def evidence : List (List Row8) := [
  (table_0_0),
  (table_1_0),
  (table_2_0),
  (table_3_0)]
def main_rows : List Row8 := [(((0, []), []), (([], []), []))]
def start : Facts := []
def result : Ty := .unit ()
def after : Facts := []

theorem frame_0_0 : segment (rows evidence 0) (check g own ph evidence 0) 0 5 = true := by rfl
theorem frame_0_5 : segment (rows evidence 0) (check g own ph evidence 0) 5 3 = true := by rfl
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
  refine cut 1 ?_ ?_
  · rfl
  refine cut 1 ?_ ?_
  · rfl
  rfl
end Core0.OgPairReceiver

namespace Core0.OgPairReturned
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphCallback GraphHandoff
open OgRows

def code_0 : List Node := [
    (.eval (.call 1 []) .give),
    (.openRegion .block 2),
    (.defer [] 3),
    (.returnView 0 []),
    (.openRegion .block 5),
    (.declare 0 6),
    (.eval (.call 2 []) (.store (.Owner (0, [])) 7)),
    (.eval (.call 3 [(.lend (.Owner (0, []))), (.takeExpr (.call 2 []))]) (.ignore 8)),
    (.eval (.call 0 [(.lend (.Owner (0, [])))]) (.bindView 9)),
    (.perform (.inspect (.copyInt (.Via 0 []))) 10),
    (.endChild 11),
    (.fallTo 12),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give)]

def table_0_0 : List Row8 := [
    (((1, [(.int false)]), []), (([], []), [])),
    (((2, [(.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((3, [(.int false)]), [((.lOpen .block), [])]), (([], []), []))]

def table_1_0 : List Row8 := [
    (((4, [(.int false)]), []), (([], []), [])),
    (((5, [(.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((6, [(.int false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((7, [(.int true)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((8, [(.int true)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((9, [(.int true)]), [((.lChild .Shared (.loc (0, [])) (.mk [] (.loc (0, []))) [(.Shared, (.loc (0, [])))]), []), ((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((10, [(.int true)]), [((.lChild .Shared (.loc (0, [])) (.mk [] (.loc (0, []))) [(.Shared, (.loc (0, [])))]), []), ((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((11, [(.int true)]), [(.lHidden, []), ((.lOpen .block), [(.retireLocal 0)])]), (([], []), []))]

def table_1_8 : List Row8 := [
    (((12, [(.int true)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), []))]

def table_2_0 : List Row8 := [
    (((13, []), []), (([], []), []))]

def table_3_0 : List Row8 := [
    (((14, [(.int false), (.int true)]), []), (([], []), []))]

def g : Program :=
  OgData.program [((.mk [(.byMut, (.int ()))] (.view .Shared (.int ()) (.default false)) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 1), ((.mk [] (.owned (.unit ())) [(.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 4), ((.mk [] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 13), ((.mk [(.byMut, (.int ())), (.byTake, (.int ()))] (.owned (.unit ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 14)]
  (code_0)
  [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none]

def ifc : Iface := fun _ => none
def own (_ : Nat) : Option (Nat × Nat) := none
def ph : List (Core2.Definition × Nat) := []
def evidence : List (List Row8) := [
  (table_0_0),
  (table_1_0 ++ table_1_8),
  (table_2_0),
  (table_3_0)]
def main_rows : List Row8 := [(((0, []), []), (([], []), []))]
def start : Facts := []
def result : Ty := .unit ()
def after : Facts := []

theorem frame_1_0 : segment (rows evidence 1) (check g own ph evidence 1) 0 5 = true := by rfl
theorem frame_1_5 : segment (rows evidence 1) (check g own ph evidence 1) 5 4 = true := by rfl
theorem frame_1 : (rows evidence 1).all (check g own ph evidence 1) = true :=
  OgRows.advance frame_1_0 (
    OgRows.advance frame_1_5 (by rfl))

theorem verdict : validate11 g ifc own ph evidence 0 start main_rows result after = true := by
  unfold validate11
  refine both (both (both (both (by rfl) ?_) (by rfl)) (by rfl)) (by rfl)
  refine cut 1 ?_ ?_
  · rfl
  refine cut 1 ?_ ?_
  · exact both (both (frame (by rfl) frame_1) (by rfl)) (by rfl)
  refine cut 1 ?_ ?_
  · rfl
  refine cut 1 ?_ ?_
  · rfl
  rfl
end Core0.OgPairReturned

namespace Core0.OgPairReturnedBad
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphCallback GraphHandoff
open OgRows

def code_0 : List Node := [
    (.eval (.call 1 []) .give),
    (.openRegion .block 2),
    (.defer [(.inspect (.copyInt (.Via 0 []))), (.assign (.Via 0 []) (.lit (.int (0))))] 3),
    (.returnView 0 []),
    (.openRegion .block 5),
    (.declare 0 6),
    (.eval (.call 2 []) (.store (.Owner (0, [])) 7)),
    (.eval (.call 3 [(.lend (.Owner (0, []))), (.takeExpr (.call 2 []))]) (.ignore 8)),
    (.eval (.call 0 [(.lend (.Owner (0, [])))]) (.bindView 9)),
    (.perform (.inspect (.copyInt (.Via 0 []))) 10),
    (.endChild 11),
    (.fallTo 12),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give)]

def table_0_0 : List Row8 := [
    (((1, [(.int false)]), []), (([], []), [])),
    (((2, [(.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((3, [(.int false)]), [((.lOpen .block), [(.inspect (.copyInt (.Via 0 []))), (.assign (.Via 0 []) (.lit (.int (0))))])]), (([], []), []))]

def table_1_0 : List Row8 := [
    (((4, [(.int false)]), []), (([], []), [])),
    (((5, [(.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((6, [(.int false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((7, [(.int true)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((8, [(.int true)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((9, [(.int true)]), [((.lChild .Shared (.loc (0, [])) (.mk [] (.loc (0, []))) [(.Shared, (.loc (0, [])))]), []), ((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((10, [(.int true)]), [((.lChild .Shared (.loc (0, [])) (.mk [] (.loc (0, []))) [(.Shared, (.loc (0, [])))]), []), ((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((11, [(.int true)]), [(.lHidden, []), ((.lOpen .block), [(.retireLocal 0)])]), (([], []), []))]

def table_1_8 : List Row8 := [
    (((12, [(.int true)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), []))]

def table_2_0 : List Row8 := [
    (((13, []), []), (([], []), []))]

def table_3_0 : List Row8 := [
    (((14, [(.int false), (.int true)]), []), (([], []), []))]

def g : Program :=
  OgData.program [((.mk [(.byMut, (.int ()))] (.view .Shared (.int ()) (.default false)) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 1), ((.mk [] (.owned (.unit ())) [(.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 4), ((.mk [] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 13), ((.mk [(.byMut, (.int ())), (.byTake, (.int ()))] (.owned (.unit ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 14)]
  (code_0)
  [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none]

def ifc : Iface := fun _ => none
def own (_ : Nat) : Option (Nat × Nat) := none
def ph : List (Core2.Definition × Nat) := []
def evidence : List (List Row8) := [
  (table_0_0),
  (table_1_0 ++ table_1_8),
  (table_2_0),
  (table_3_0)]
def main_rows : List Row8 := [(((0, []), []), (([], []), []))]
def start : Facts := []
def result : Ty := .unit ()
def after : Facts := []

theorem verdict : validate11 g ifc own ph evidence 0 start main_rows result after = false := by
  unfold validate11
  exact left (left (left (right (miss 0 (by rfl)))))
end Core0.OgPairReturnedBad

namespace Core0.OgPairSaved
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphCallback GraphHandoff
open OgRows

def code_0 : List Node := [
    (.eval (.call 0 []) .give),
    (.openRegion .block 2),
    (.declare 0 3),
    (.eval (.call 1 []) (.store (.Owner (0, [])) 4)),
    (.eval (.call 2 [(.lend (.Owner (0, []))), (.takeExpr (.call 1 []))]) (.ignore 5)),
    (.declare 1 6),
    (.openRegion .block 7),
    (.defer [(.inspect (.copyInt (.Owner (0, [])))), (.assign (.Owner (0, [])) (.lit (.int (0))))] 8),
    (.eval (.call 3 [(.lend (.Owner (0, [])))]) (.store (.Owner (1, [])) 9)),
    (.fallTo 10),
    (.perform (.inspect (.copyInt (.Owner (1, [])))) 11),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0)))) .give)]

def table_0_0 : List Row8 := [
    (((1, [(.int false), (.int false)]), []), (([], []), [])),
    (((2, [(.int false), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((3, [(.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((4, [(.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((5, [(.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((6, [(.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((7, [(.int true), (.int false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((8, [(.int true), (.int false)]), [((.lOpen .block), [(.inspect (.copyInt (.Owner (0, [])))), (.assign (.Owner (0, [])) (.lit (.int (0))))]), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), []))]

def table_0_8 : List Row8 := [
    (((9, [(.int true), (.int true)]), [((.lOpen .block), [(.inspect (.copyInt (.Owner (0, [])))), (.assign (.Owner (0, [])) (.lit (.int (0))))]), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((10, [(.int true), (.int true)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((11, [(.int true), (.int true)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), []))]

def table_1_0 : List Row8 := [
    (((12, []), []), (([], []), []))]

def table_2_0 : List Row8 := [
    (((13, [(.int false), (.int true)]), []), (([], []), []))]

def table_3_0 : List Row8 := [
    (((14, [(.int false)]), []), (([], []), []))]

def g : Program :=
  OgData.program [((.mk [] (.owned (.unit ())) [(.int ()), (.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 1), ((.mk [] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 12), ((.mk [(.byMut, (.int ())), (.byTake, (.int ()))] (.owned (.unit ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 13), ((.mk [(.byBorrow, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 14)]
  (code_0)
  [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none]

def ifc : Iface := fun _ => none
def own (_ : Nat) : Option (Nat × Nat) := none
def ph : List (Core2.Definition × Nat) := []
def evidence : List (List Row8) := [
  (table_0_0 ++ table_0_8),
  (table_1_0),
  (table_2_0),
  (table_3_0)]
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
  refine cut 1 ?_ ?_
  · rfl
  refine cut 1 ?_ ?_
  · rfl
  rfl
end Core0.OgPairSaved

namespace Core0.OgPairSavedBad
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphCallback GraphHandoff
open OgRows

def code_0 : List Node := [
    (.eval (.call 0 []) .give),
    (.openRegion .block 2),
    (.declare 2 3),
    (.eval (.atom (.lit (.int (0)))) (.store (.Owner (2, [])) 4)),
    (.declare 0 5),
    (.eval (.call 1 []) (.store (.Owner (0, [])) 6)),
    (.eval (.call 2 [(.lend (.Owner (0, []))), (.takeExpr (.call 1 []))]) (.ignore 7)),
    (.openRegion .block 8),
    (.defer [(.inspect (.copyInt (.Owner (0, [])))), (.assign (.Owner (0, [])) (.lit (.int (0))))] 9),
    (.perform (.watch 1 (0, []) []) 10),
    (.fallTo 11),
    (.perform (.touch 1) 12),
    (.perform (.last 1) 13),
    (.perform (.last 1) 14),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give)]

def table_0_0 : List Row8 := [
    (((1, [(.int false), (.unit false), (.int false)]), []), (([], []), [])),
    (((2, [(.int false), (.unit false), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((3, [(.int false), (.unit false), (.int false)]), [((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((4, [(.int false), (.unit false), (.int true)]), [((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((5, [(.int false), (.unit false), (.int true)]), [((.lOpen .block), [(.retireLocal 0), (.retireLocal 2)])]), (([], []), [])),
    (((6, [(.int true), (.unit false), (.int true)]), [((.lOpen .block), [(.retireLocal 0), (.retireLocal 2)])]), (([], []), [])),
    (((7, [(.int true), (.unit false), (.int true)]), [((.lOpen .block), [(.retireLocal 0), (.retireLocal 2)])]), (([], []), [])),
    (((8, [(.int true), (.unit false), (.int true)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 0), (.retireLocal 2)])]), (([], []), []))]

def table_0_8 : List Row8 := [
    (((9, [(.int true), (.unit false), (.int true)]), [((.lOpen .block), [(.inspect (.copyInt (.Owner (0, [])))), (.assign (.Owner (0, [])) (.lit (.int (0))))]), ((.lOpen .block), [(.retireLocal 0), (.retireLocal 2)])]), (([], []), [])),
    (((10, [(.int true), (.unit false), (.int true)]), [((.lOpen .block), [(.inspect (.copyInt (.Owner (0, [])))), (.assign (.Owner (0, [])) (.lit (.int (0))))]), ((.lOpen .block), [(.retireLocal 0), (.retireLocal 2)])]), (([(1, (.loan (.loc (0, []))))], [(1, [])]), []))]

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
end Core0.OgPairSavedBad

namespace Core0.OgPairStored
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphCallback GraphHandoff
open OgRows

def code_0 : List Node := [
    (.eval (.call 0 []) .give),
    (.openRegion .block 2),
    (.declare 2 3),
    (.eval (.atom (.lit (.int (0)))) (.store (.Owner (2, [])) 4)),
    (.declare 0 5),
    (.eval (.call 1 []) (.store (.Owner (0, [])) 6)),
    (.perform (.watch 2 (2, []) []) 7),
    (.perform (.watch 3 (0, []) []) 8),
    (.perform (.touch 2) 9),
    (.perform (.touch 3) 10),
    (.perform (.last 2) 11),
    (.perform (.last 3) 12),
    (.eval (.call 2 [(.lend (.Owner (0, [])))]) (.ignore 13)),
    (.perform (.last 2) 14),
    (.perform (.last 3) 15),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give)]

def table_0_0 : List Row8 := [
    (((1, [(.int false), (.unit false), (.int false)]), []), (([], []), [])),
    (((2, [(.int false), (.unit false), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((3, [(.int false), (.unit false), (.int false)]), [((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((4, [(.int false), (.unit false), (.int true)]), [((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((5, [(.int false), (.unit false), (.int true)]), [((.lOpen .block), [(.retireLocal 0), (.retireLocal 2)])]), (([], []), [])),
    (((6, [(.int true), (.unit false), (.int true)]), [((.lOpen .block), [(.retireLocal 0), (.retireLocal 2)])]), (([], []), [])),
    (((7, [(.int true), (.unit false), (.int true)]), [((.lOpen .block), [(.retireLocal 0), (.retireLocal 2)])]), (([(2, (.loan (.loc (2, []))))], [(2, [])]), [])),
    (((8, [(.int true), (.unit false), (.int true)]), [((.lOpen .block), [(.retireLocal 0), (.retireLocal 2)])]), (([(2, (.loan (.loc (2, [])))), (3, (.loan (.loc (0, []))))], [(3, []), (2, [])]), []))]

def table_0_8 : List Row8 := [
    (((9, [(.int true), (.unit false), (.int true)]), [((.lOpen .block), [(.retireLocal 0), (.retireLocal 2)])]), (([(2, (.loan (.loc (2, [])))), (3, (.loan (.loc (0, []))))], [(3, []), (2, [])]), [])),
    (((10, [(.int true), (.unit false), (.int true)]), [((.lOpen .block), [(.retireLocal 0), (.retireLocal 2)])]), (([(2, (.loan (.loc (2, [])))), (3, (.loan (.loc (0, []))))], [(3, []), (2, [])]), [])),
    (((11, [(.int true), (.unit false), (.int true)]), [((.lOpen .block), [(.retireLocal 0), (.retireLocal 2)])]), (([(3, (.loan (.loc (0, []))))], [(3, [])]), [])),
    (((12, [(.int true), (.unit false), (.int true)]), [((.lOpen .block), [(.retireLocal 0), (.retireLocal 2)])]), (([], []), [])),
    (((13, [(.int true), (.unit false), (.int true)]), [((.lOpen .block), [(.retireLocal 0), (.retireLocal 2)])]), (([], []), [])),
    (((14, [(.int true), (.unit false), (.int true)]), [((.lOpen .block), [(.retireLocal 0), (.retireLocal 2)])]), (([], []), [])),
    (((15, [(.int true), (.unit false), (.int true)]), [((.lOpen .block), [(.retireLocal 0), (.retireLocal 2)])]), (([], []), []))]

def table_1_0 : List Row8 := [
    (((16, []), []), (([], []), []))]

def table_2_0 : List Row8 := [
    (((17, [(.int false)]), []), (([], []), []))]

def g : Program :=
  OgData.program [((.mk [] (.owned (.unit ())) [(.int ()), (.unit ()), (.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 1), ((.mk [] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 16), ((.mk [(.byMut, (.int ()))] (.owned (.unit ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 17)]
  (code_0)
  [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none]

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
theorem frame_0_10 : segment (rows evidence 0) (check g own ph evidence 0) 10 5 = true := by rfl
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
end Core0.OgPairStored

namespace Core0.OgPairStoredBad
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphCallback GraphHandoff
open OgRows

def code_0 : List Node := [
    (.eval (.call 0 []) .give),
    (.openRegion .block 2),
    (.declare 2 3),
    (.eval (.atom (.lit (.int (0)))) (.store (.Owner (2, [])) 4)),
    (.declare 0 5),
    (.eval (.call 1 []) (.store (.Owner (0, [])) 6)),
    (.perform (.watch 2 (2, []) []) 7),
    (.perform (.watch 3 (0, []) []) 8),
    (.eval (.call 2 [(.lend (.Owner (0, [])))]) (.ignore 9)),
    (.perform (.touch 2) 10),
    (.perform (.touch 3) 11),
    (.perform (.last 2) 12),
    (.perform (.last 3) 13),
    (.perform (.last 2) 14),
    (.perform (.last 3) 15),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give)]

def table_0_0 : List Row8 := [
    (((1, [(.int false), (.unit false), (.int false)]), []), (([], []), [])),
    (((2, [(.int false), (.unit false), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((3, [(.int false), (.unit false), (.int false)]), [((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((4, [(.int false), (.unit false), (.int true)]), [((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((5, [(.int false), (.unit false), (.int true)]), [((.lOpen .block), [(.retireLocal 0), (.retireLocal 2)])]), (([], []), [])),
    (((6, [(.int true), (.unit false), (.int true)]), [((.lOpen .block), [(.retireLocal 0), (.retireLocal 2)])]), (([], []), [])),
    (((7, [(.int true), (.unit false), (.int true)]), [((.lOpen .block), [(.retireLocal 0), (.retireLocal 2)])]), (([(2, (.loan (.loc (2, []))))], [(2, [])]), [])),
    (((8, [(.int true), (.unit false), (.int true)]), [((.lOpen .block), [(.retireLocal 0), (.retireLocal 2)])]), (([(2, (.loan (.loc (2, [])))), (3, (.loan (.loc (0, []))))], [(3, []), (2, [])]), []))]

def table_1_0 : List Row8 := [
    (((16, []), []), (([], []), []))]

def table_2_0 : List Row8 := [
    (((17, [(.int false)]), []), (([], []), []))]

def g : Program :=
  OgData.program [((.mk [] (.owned (.unit ())) [(.int ()), (.unit ()), (.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 1), ((.mk [] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 16), ((.mk [(.byMut, (.int ()))] (.owned (.unit ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 17)]
  (code_0)
  [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none]

def ifc : Iface := fun _ => none
def own (_ : Nat) : Option (Nat × Nat) := none
def ph : List (Core2.Definition × Nat) := []
def evidence : List (List Row8) := [
  (table_0_0),
  (table_1_0),
  (table_2_0)]
def main_rows : List Row8 := [(((0, []), []), (([], []), []))]
def start : Facts := []
def result : Ty := .unit ()
def after : Facts := []

theorem verdict : validate11 g ifc own ph evidence 0 start main_rows result after = false := by
  unfold validate11
  exact left (left (left (right (miss 0 (by rfl)))))
end Core0.OgPairStoredBad

namespace Core0.OgParamAlias
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphCallback GraphHandoff
open OgRows

def code_0 : List Node := [
    (.eval (.call 2 []) .give),
    (.openRegion .block 2),
    (.declare 1 3),
    (.eval (.call 4 [(.takeExpr (.call 3 [(.lend (.Via 0 []))]))]) (.store (.Owner (1, [])) 4)),
    (.eval (.atom (.move (1, []))) .give),
    (.openRegion .block 6),
    (.declare 11 7),
    (.eval (.atom (.lit (.int (0)))) (.store (.Owner (11, [])) 8)),
    (.declare 12 9),
    (.eval (.atom (.lit (.int (0)))) (.store (.Owner (12, [])) 10)),
    (.declare 3 11),
    (.eval (.call 0 [(.lend (.Owner (11, [])))]) (.store (.Owner (3, [])) 12)),
    (.eval (.call 7 [(.lend (.Via 0 [.Fst]))]) (.test 13 21)),
    (.openRegion .block 14),
    (.declare 5 15),
    (.eval (.atom (.copyInt (.Via 0 [.Fst, .Snd, .Snd, .Fst, .Snd]))) (.store (.Owner (5, [])) 16)),
    (.declare 7 17),
    (.eval (.call 0 [(.lend (.Via 0 [.Fst, .Snd, .Snd, .Fst, .Fst]))]) (.store (.Owner (7, [])) 18)),
    (.eval (.call 6 [(.lend (.Owner (3, []))), (.takeExpr (.call 5 [(.lend (.Owner (7, []))), (.lend (.Owner (5, [])))]))]) (.store (.Owner (3, [])) 19)),
    (.perform (.inspect (.copyInt (.Via 0 [.Fst, .Snd, .Snd, .Fst, .Fst]))) 20),
    (.fallTo 29),
    (.eval (.call 7 [(.lend (.Via 0 [.Fst]))]) (.test 22 27))]

def code_22 : List Node := [
    (.openRegion .block 23),
    (.declare 8 24),
    (.eval (.atom (.copyInt (.Via 0 [.Fst, .Snd, .Fst]))) (.store (.Owner (8, [])) 25)),
    (.eval (.call 5 [(.lend (.Owner (3, []))), (.lend (.Owner (8, [])))]) (.store (.Owner (3, [])) 26)),
    (.fallTo 29),
    (.openRegion .block 28),
    (.fallTo 29),
    (.declare 10 30),
    (.eval (.call 0 [(.lend (.Owner (12, [])))]) (.store (.Owner (10, [])) 31)),
    (.declare 13 32),
    (.eval (.call 5 [(.lend (.Owner (3, []))), (.lend (.Owner (10, [])))]) (.store (.Owner (13, [])) 33)),
    (.eval (.atom (.move (13, []))) .give),
    (.openRegion .block 35),
    (.declare 0 36),
    (.eval (.call 8 []) (.store (.Owner (0, [])) 37)),
    (.eval (.call 9 [(.lend (.Owner (0, []))), (.takeExpr (.call 8 []))]) (.ignore 38)),
    (.declare 1 39),
    (.eval (.atom (.lit (.record (.int (1)) (.record (.int (0)) (.record (.record (.int (0)) (.int (0))) (.unit ())))))) (.store (.Owner (1, [.Fst])) 40)),
    (.eval (.call 8 []) (.store (.Owner (1, [.Fst, .Snd, .Snd, .Fst, .Fst])) 41)),
    (.eval (.atom (.lit (.int (3)))) (.store (.Owner (1, [.Fst, .Snd, .Snd, .Fst, .Snd])) 42)),
    (.eval (.atom (.move (0, []))) (.store (.Owner (1, [.Snd, .Fst])) 43)),
    (.eval (.call 8 []) (.store (.Owner (1, [.Snd, .Snd])) 44))]

def code_44 : List Node := [
    (.declare 2 45),
    (.eval (.atom (.lit (.int (0)))) (.store (.Owner (2, [])) 46)),
    (.eval (.call 1 [(.lend (.Owner (1, []))), (.lend (.Owner (2, [])))]) (.ignore 47)),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give)]

def table_0_0 : List Row8 := [
    (((1, [(.int false), (.int false)]), []), (([], []), [])),
    (((2, [(.int false), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((3, [(.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((4, [(.int false), (.int true)]), [((.lOpen .block), [(.retireLocal 1)])]), (([], []), []))]

def table_1_0 : List Row8 := [
    (((5, [(.record (.record (.int false) (.record (.int false) (.record (.record (.int false) (.int false)) (.unit false)))) (.record (.int false) (.int false))), (.int false), (.unit false), (.int false), (.unit false), (.int false), (.unit false), (.int false), (.int false), (.unit false), (.int false), (.int false), (.int false), (.int false)]), []), (([], []), [])),
    (((6, [(.record (.record (.int false) (.record (.int false) (.record (.record (.int false) (.int false)) (.unit false)))) (.record (.int false) (.int false))), (.int false), (.unit false), (.int false), (.unit false), (.int false), (.unit false), (.int false), (.int false), (.unit false), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((7, [(.record (.record (.int false) (.record (.int false) (.record (.record (.int false) (.int false)) (.unit false)))) (.record (.int false) (.int false))), (.int false), (.unit false), (.int false), (.unit false), (.int false), (.unit false), (.int false), (.int false), (.unit false), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 11)])]), (([], []), [])),
    (((8, [(.record (.record (.int false) (.record (.int false) (.record (.record (.int false) (.int false)) (.unit false)))) (.record (.int false) (.int false))), (.int false), (.unit false), (.int false), (.unit false), (.int false), (.unit false), (.int false), (.int false), (.unit false), (.int false), (.int true), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 11)])]), (([], []), [])),
    (((9, [(.record (.record (.int false) (.record (.int false) (.record (.record (.int false) (.int false)) (.unit false)))) (.record (.int false) (.int false))), (.int false), (.unit false), (.int false), (.unit false), (.int false), (.unit false), (.int false), (.int false), (.unit false), (.int false), (.int true), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 12), (.retireLocal 11)])]), (([], []), [])),
    (((10, [(.record (.record (.int false) (.record (.int false) (.record (.record (.int false) (.int false)) (.unit false)))) (.record (.int false) (.int false))), (.int false), (.unit false), (.int false), (.unit false), (.int false), (.unit false), (.int false), (.int false), (.unit false), (.int false), (.int true), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 12), (.retireLocal 11)])]), (([], []), [])),
    (((11, [(.record (.record (.int false) (.record (.int false) (.record (.record (.int false) (.int false)) (.unit false)))) (.record (.int false) (.int false))), (.int false), (.unit false), (.int false), (.unit false), (.int false), (.unit false), (.int false), (.int false), (.unit false), (.int false), (.int true), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 12), (.retireLocal 11)])]), (([], []), [])),
    (((12, [(.record (.record (.int false) (.record (.int false) (.record (.record (.int false) (.int false)) (.unit false)))) (.record (.int false) (.int false))), (.int false), (.unit false), (.int true), (.unit false), (.int false), (.unit false), (.int false), (.int false), (.unit false), (.int false), (.int true), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 12), (.retireLocal 11)])]), (([], []), []))]

def table_1_8 : List Row8 := [
    (((13, [(.record (.record (.int false) (.record (.int false) (.record (.record (.int false) (.int false)) (.unit false)))) (.record (.int false) (.int false))), (.int false), (.unit false), (.int true), (.unit false), (.int false), (.unit false), (.int false), (.int false), (.unit false), (.int false), (.int true), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 12), (.retireLocal 11)])]), (([], []), [])),
    (((21, [(.record (.record (.int false) (.record (.int false) (.record (.record (.int false) (.int false)) (.unit false)))) (.record (.int false) (.int false))), (.int false), (.unit false), (.int true), (.unit false), (.int false), (.unit false), (.int false), (.int false), (.unit false), (.int false), (.int true), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 12), (.retireLocal 11)])]), (([], []), [])),
    (((14, [(.record (.record (.int false) (.record (.int false) (.record (.record (.int false) (.int false)) (.unit false)))) (.record (.int false) (.int false))), (.int false), (.unit false), (.int true), (.unit false), (.int false), (.unit false), (.int false), (.int false), (.unit false), (.int false), (.int true), (.int true), (.int false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 12), (.retireLocal 11)])]), (([], []), [])),
    (((22, [(.record (.record (.int false) (.record (.int false) (.record (.record (.int false) (.int false)) (.unit false)))) (.record (.int false) (.int false))), (.int false), (.unit false), (.int true), (.unit false), (.int false), (.unit false), (.int false), (.int false), (.unit false), (.int false), (.int true), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 12), (.retireLocal 11)])]), (([], []), [])),
    (((27, [(.record (.record (.int false) (.record (.int false) (.record (.record (.int false) (.int false)) (.unit false)))) (.record (.int false) (.int false))), (.int false), (.unit false), (.int true), (.unit false), (.int false), (.unit false), (.int false), (.int false), (.unit false), (.int false), (.int true), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 12), (.retireLocal 11)])]), (([], []), [])),
    (((15, [(.record (.record (.int false) (.record (.int false) (.record (.record (.int false) (.int false)) (.unit false)))) (.record (.int false) (.int false))), (.int false), (.unit false), (.int true), (.unit false), (.int false), (.unit false), (.int false), (.int false), (.unit false), (.int false), (.int true), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 5)]), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 12), (.retireLocal 11)])]), (([], []), [])),
    (((23, [(.record (.record (.int false) (.record (.int false) (.record (.record (.int false) (.int false)) (.unit false)))) (.record (.int false) (.int false))), (.int false), (.unit false), (.int true), (.unit false), (.int false), (.unit false), (.int false), (.int false), (.unit false), (.int false), (.int true), (.int true), (.int false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 12), (.retireLocal 11)])]), (([], []), [])),
    (((28, [(.record (.record (.int false) (.record (.int false) (.record (.record (.int false) (.int false)) (.unit false)))) (.record (.int false) (.int false))), (.int false), (.unit false), (.int true), (.unit false), (.int false), (.unit false), (.int false), (.int false), (.unit false), (.int false), (.int true), (.int true), (.int false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 12), (.retireLocal 11)])]), (([], []), []))]

def table_1_16 : List Row8 := [
    (((16, [(.record (.record (.int false) (.record (.int false) (.record (.record (.int false) (.int false)) (.unit false)))) (.record (.int false) (.int false))), (.int false), (.unit false), (.int true), (.unit false), (.int true), (.unit false), (.int false), (.int false), (.unit false), (.int false), (.int true), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 5)]), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 12), (.retireLocal 11)])]), (([], []), [])),
    (((24, [(.record (.record (.int false) (.record (.int false) (.record (.record (.int false) (.int false)) (.unit false)))) (.record (.int false) (.int false))), (.int false), (.unit false), (.int true), (.unit false), (.int false), (.unit false), (.int false), (.int false), (.unit false), (.int false), (.int true), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 8)]), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 12), (.retireLocal 11)])]), (([], []), [])),
    (((29, [(.record (.record (.int false) (.record (.int false) (.record (.record (.int false) (.int false)) (.unit false)))) (.record (.int false) (.int false))), (.int false), (.unit false), (.int true), (.unit false), (.int false), (.unit false), (.int false), (.int false), (.unit false), (.int false), (.int true), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 12), (.retireLocal 11)])]), (([], []), [])),
    (((17, [(.record (.record (.int false) (.record (.int false) (.record (.record (.int false) (.int false)) (.unit false)))) (.record (.int false) (.int false))), (.int false), (.unit false), (.int true), (.unit false), (.int true), (.unit false), (.int false), (.int false), (.unit false), (.int false), (.int true), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 7), (.retireLocal 5)]), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 12), (.retireLocal 11)])]), (([], []), [])),
    (((25, [(.record (.record (.int false) (.record (.int false) (.record (.record (.int false) (.int false)) (.unit false)))) (.record (.int false) (.int false))), (.int false), (.unit false), (.int true), (.unit false), (.int false), (.unit false), (.int false), (.int true), (.unit false), (.int false), (.int true), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 8)]), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 12), (.retireLocal 11)])]), (([], []), [])),
    (((30, [(.record (.record (.int false) (.record (.int false) (.record (.record (.int false) (.int false)) (.unit false)))) (.record (.int false) (.int false))), (.int false), (.unit false), (.int true), (.unit false), (.int false), (.unit false), (.int false), (.int false), (.unit false), (.int false), (.int true), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 10), (.retireLocal 3), (.retireLocal 12), (.retireLocal 11)])]), (([], []), [])),
    (((18, [(.record (.record (.int false) (.record (.int false) (.record (.record (.int false) (.int false)) (.unit false)))) (.record (.int false) (.int false))), (.int false), (.unit false), (.int true), (.unit false), (.int true), (.unit false), (.int true), (.int false), (.unit false), (.int false), (.int true), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 7), (.retireLocal 5)]), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 12), (.retireLocal 11)])]), (([], []), [])),
    (((26, [(.record (.record (.int false) (.record (.int false) (.record (.record (.int false) (.int false)) (.unit false)))) (.record (.int false) (.int false))), (.int false), (.unit false), (.int true), (.unit false), (.int false), (.unit false), (.int false), (.int true), (.unit false), (.int false), (.int true), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 8)]), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 12), (.retireLocal 11)])]), (([], []), []))]

def table_1_24 : List Row8 := [
    (((31, [(.record (.record (.int false) (.record (.int false) (.record (.record (.int false) (.int false)) (.unit false)))) (.record (.int false) (.int false))), (.int false), (.unit false), (.int true), (.unit false), (.int false), (.unit false), (.int false), (.int false), (.unit false), (.int true), (.int true), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 10), (.retireLocal 3), (.retireLocal 12), (.retireLocal 11)])]), (([], []), [])),
    (((19, [(.record (.record (.int false) (.record (.int false) (.record (.record (.int false) (.int false)) (.unit false)))) (.record (.int false) (.int false))), (.int false), (.unit false), (.int true), (.unit false), (.int true), (.unit false), (.int true), (.int false), (.unit false), (.int false), (.int true), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 7), (.retireLocal 5)]), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 12), (.retireLocal 11)])]), (([], []), [])),
    (((32, [(.record (.record (.int false) (.record (.int false) (.record (.record (.int false) (.int false)) (.unit false)))) (.record (.int false) (.int false))), (.int false), (.unit false), (.int true), (.unit false), (.int false), (.unit false), (.int false), (.int false), (.unit false), (.int true), (.int true), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 13), (.retireLocal 10), (.retireLocal 3), (.retireLocal 12), (.retireLocal 11)])]), (([], []), [])),
    (((20, [(.record (.record (.int false) (.record (.int false) (.record (.record (.int false) (.int false)) (.unit false)))) (.record (.int false) (.int false))), (.int false), (.unit false), (.int true), (.unit false), (.int true), (.unit false), (.int true), (.int false), (.unit false), (.int false), (.int true), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 7), (.retireLocal 5)]), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 12), (.retireLocal 11)])]), (([], []), [])),
    (((33, [(.record (.record (.int false) (.record (.int false) (.record (.record (.int false) (.int false)) (.unit false)))) (.record (.int false) (.int false))), (.int false), (.unit false), (.int true), (.unit false), (.int false), (.unit false), (.int false), (.int false), (.unit false), (.int true), (.int true), (.int true), (.int true)]), [((.lOpen .block), [(.retireLocal 13), (.retireLocal 10), (.retireLocal 3), (.retireLocal 12), (.retireLocal 11)])]), (([], []), []))]

def table_2_0 : List Row8 := [
    (((34, [(.int false), (.record (.record (.int false) (.record (.int false) (.record (.record (.int false) (.int false)) (.unit false)))) (.record (.int false) (.int false))), (.int false)]), []), (([], []), [])),
    (((35, [(.int false), (.record (.record (.int false) (.record (.int false) (.record (.record (.int false) (.int false)) (.unit false)))) (.record (.int false) (.int false))), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((36, [(.int false), (.record (.record (.int false) (.record (.int false) (.record (.record (.int false) (.int false)) (.unit false)))) (.record (.int false) (.int false))), (.int false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((37, [(.int true), (.record (.record (.int false) (.record (.int false) (.record (.record (.int false) (.int false)) (.unit false)))) (.record (.int false) (.int false))), (.int false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((38, [(.int true), (.record (.record (.int false) (.record (.int false) (.record (.record (.int false) (.int false)) (.unit false)))) (.record (.int false) (.int false))), (.int false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((39, [(.int true), (.record (.record (.int false) (.record (.int false) (.record (.record (.int false) (.int false)) (.unit false)))) (.record (.int false) (.int false))), (.int false)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((40, [(.int true), (.record (.record (.int true) (.record (.int true) (.record (.record (.int true) (.int true)) (.unit true)))) (.record (.int false) (.int false))), (.int false)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((41, [(.int true), (.record (.record (.int true) (.record (.int true) (.record (.record (.int true) (.int true)) (.unit true)))) (.record (.int false) (.int false))), (.int false)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), []))]

def table_2_8 : List Row8 := [
    (((42, [(.int true), (.record (.record (.int true) (.record (.int true) (.record (.record (.int true) (.int true)) (.unit true)))) (.record (.int false) (.int false))), (.int false)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((43, [(.int false), (.record (.record (.int true) (.record (.int true) (.record (.record (.int true) (.int true)) (.unit true)))) (.record (.int true) (.int false))), (.int false)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((44, [(.int false), (.record (.record (.int true) (.record (.int true) (.record (.record (.int true) (.int true)) (.unit true)))) (.record (.int true) (.int true))), (.int false)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((45, [(.int false), (.record (.record (.int true) (.record (.int true) (.record (.record (.int true) (.int true)) (.unit true)))) (.record (.int true) (.int true))), (.int false)]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((46, [(.int false), (.record (.record (.int true) (.record (.int true) (.record (.record (.int true) (.int true)) (.unit true)))) (.record (.int true) (.int true))), (.int true)]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((47, [(.int false), (.record (.record (.int true) (.record (.int true) (.record (.record (.int true) (.int true)) (.unit true)))) (.record (.int true) (.int true))), (.int true)]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), []))]

def table_3_0 : List Row8 := [
    (((48, [(.int false)]), []), (([], []), []))]

def table_4_0 : List Row8 := [
    (((49, [(.int true)]), []), (([], []), []))]

def table_5_0 : List Row8 := [
    (((50, [(.int false), (.int false)]), []), (([], []), []))]

def table_6_0 : List Row8 := [
    (((51, [(.int false), (.int true)]), []), (([], []), []))]

def table_7_0 : List Row8 := [
    (((52, [(.record (.int false) (.record (.int false) (.record (.record (.int false) (.int false)) (.unit false))))]), []), (([], []), []))]

def table_8_0 : List Row8 := [
    (((53, []), []), (([], []), []))]

def table_9_0 : List Row8 := [
    (((54, [(.int false), (.int true)]), []), (([], []), []))]

def g : Program :=
  OgData.program [((.mk [(.byBorrow, (.int ()))] (.owned (.int ())) [(.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 1), ((.mk [(.byBorrow, (.record (.record (.int ()) (.record (.int ()) (.record (.record (.int ()) (.int ())) (.unit ())))) (.record (.int ()) (.int ())))), (.byBorrow, (.int ()))] (.owned (.int ())) [(.unit ()), (.int ()), (.unit ()), (.int ()), (.unit ()), (.int ()), (.int ()), (.unit ()), (.int ()), (.int ()), (.int ()), (.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 5), ((.mk [] (.owned (.unit ())) [(.int ()), (.record (.record (.int ()) (.record (.int ()) (.record (.record (.int ()) (.int ())) (.unit ())))) (.record (.int ()) (.int ()))), (.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 34), ((.mk [(.byBorrow, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 48), ((.mk [(.byTake, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 49), ((.mk [(.byBorrow, (.int ())), (.byBorrow, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 50), ((.mk [(.byBorrow, (.int ())), (.byTake, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 51), ((.mk [(.byBorrow, (.record (.int ()) (.record (.int ()) (.record (.record (.int ()) (.int ())) (.unit ())))))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 52), ((.mk [] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 53), ((.mk [(.byMut, (.int ())), (.byTake, (.int ()))] (.owned (.unit ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 54)]
  (code_0 ++ code_22 ++ code_44)
  [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none]

def ifc : Iface := fun _ => none
def own (_ : Nat) : Option (Nat × Nat) := none
def ph : List (Core2.Definition × Nat) := []
def evidence : List (List Row8) := [
  (table_0_0),
  (table_1_0 ++ table_1_8 ++ table_1_16 ++ table_1_24),
  (table_2_0 ++ table_2_8),
  (table_3_0),
  (table_4_0),
  (table_5_0),
  (table_6_0),
  (table_7_0),
  (table_8_0),
  (table_9_0)]
def main_rows : List Row8 := [(((0, []), []), (([], []), []))]
def start : Facts := []
def result : Ty := .unit ()
def after : Facts := []

theorem frame_1_0 : segment (rows evidence 1) (check g own ph evidence 1) 0 5 = true := by rfl
theorem frame_1_5 : segment (rows evidence 1) (check g own ph evidence 1) 5 5 = true := by rfl
theorem frame_1_10 : segment (rows evidence 1) (check g own ph evidence 1) 10 5 = true := by rfl
theorem frame_1_15 : segment (rows evidence 1) (check g own ph evidence 1) 15 5 = true := by rfl
theorem frame_1_20 : segment (rows evidence 1) (check g own ph evidence 1) 20 5 = true := by rfl
theorem frame_1_25 : segment (rows evidence 1) (check g own ph evidence 1) 25 4 = true := by rfl
theorem frame_1 : (rows evidence 1).all (check g own ph evidence 1) = true :=
  OgRows.advance frame_1_0 (
    OgRows.advance frame_1_5 (
    OgRows.advance frame_1_10 (
    OgRows.advance frame_1_15 (
    OgRows.advance frame_1_20 (
    OgRows.advance frame_1_25 (by rfl))))))

theorem frame_2_0 : segment (rows evidence 2) (check g own ph evidence 2) 0 5 = true := by rfl
theorem frame_2_5 : segment (rows evidence 2) (check g own ph evidence 2) 5 5 = true := by rfl
theorem frame_2_10 : segment (rows evidence 2) (check g own ph evidence 2) 10 4 = true := by rfl
theorem frame_2 : (rows evidence 2).all (check g own ph evidence 2) = true :=
  OgRows.advance frame_2_0 (
    OgRows.advance frame_2_5 (
    OgRows.advance frame_2_10 (by rfl)))

theorem verdict : validate11 g ifc own ph evidence 0 start main_rows result after = true := by
  unfold validate11
  refine both (both (both (both (by rfl) ?_) (by rfl)) (by rfl)) (by rfl)
  refine cut 1 ?_ ?_
  · rfl
  refine cut 1 ?_ ?_
  · exact both (both (frame (by rfl) frame_1) (by rfl)) (by rfl)
  refine cut 1 ?_ ?_
  · exact both (both (frame (by rfl) frame_2) (by rfl)) (by rfl)
  refine cut 1 ?_ ?_
  · rfl
  refine cut 1 ?_ ?_
  · rfl
  refine cut 1 ?_ ?_
  · rfl
  refine cut 1 ?_ ?_
  · rfl
  refine cut 1 ?_ ?_
  · rfl
  refine cut 1 ?_ ?_
  · rfl
  refine cut 1 ?_ ?_
  · rfl
  rfl
end Core0.OgParamAlias

namespace Core0.OgPrintHold
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphCallback GraphHandoff
open OgRows

def code_0 : List Node := [
    (.eval (.call 4 []) .give),
    (.openRegion .block 2),
    (.declare 1 3),
    (.eval (.call 6 [(.takeExpr (.call 5 [(.lend (.Via 0 []))]))]) (.store (.Owner (1, [])) 4)),
    (.eval (.atom (.move (1, []))) .give),
    (.openRegion .block 6),
    (.eval (.call 7 [(.lend (.Via 0 [])), (.takeLiteral (.int (1)))]) (.store (.Via 0 []) 7)),
    (.eval (.atom (.copyInt (.Via 0 []))) .give),
    (.openRegion .block 9),
    (.declare 2 10),
    (.perform (.inspect (.copyInt (.Via 0 []))) 11),
    (.perform (.inspect (.copyInt (.Via 1 []))) 12),
    (.eval (.atom (.lit (.int (0)))) (.store (.Owner (2, [])) 13)),
    (.eval (.atom (.move (2, []))) .give),
    (.openRegion .block 15),
    (.perform (.inspect (.copyInt (.Via 0 []))) 16),
    (.borrow .Shared (.Via 0 []) 17),
    (.eval (.call 0 [(.lend (.Via 1 []))]) (.ignore 18)),
    (.perform (.inspect (.copyInt (.Via 2 []))) 19),
    (.borrow .Shared (.Via 2 []) 20),
    (.eval (.call 0 [(.lend (.Via 3 []))]) (.ignore 21)),
    (.endChild 22)]

def code_22 : List Node := [
    (.fallTo 23),
    (.endChild 24),
    (.fallTo 25),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.openRegion .block 27),
    (.declare 0 28),
    (.eval (.call 8 []) (.store (.Owner (0, [])) 29)),
    (.declare 1 30),
    (.eval (.atom (.lit (.int (1)))) (.store (.Owner (1, [])) 31)),
    (.perform (.inspect (.copyInt (.Owner (0, [])))) 32),
    (.borrow .Shared (.Owner (0, [])) 33),
    (.eval (.call 0 [(.lend (.Owner (0, [])))]) (.ignore 34)),
    (.eval (.call 1 [(.lend (.Owner (1, [])))]) (.ignore 35)),
    (.endChild 36),
    (.fallTo 37),
    (.declare 2 38),
    (.declare 5 39),
    (.declare 3 40),
    (.declare 4 41),
    (.perform (.inspect (.copyInt (.Owner (0, [])))) 42),
    (.borrow .Shared (.Owner (0, [])) 43),
    (.eval (.call 0 [(.lend (.Owner (0, [])))]) (.store (.Owner (3, [])) 44))]

def code_44 : List Node := [
    (.eval (.call 2 [(.lend (.Owner (0, []))), (.lend (.Owner (1, [])))]) (.store (.Owner (4, [])) 45)),
    (.eval (.atom (.lit (.int (0)))) (.store (.Owner (5, [])) 46)),
    (.endChild 47),
    (.fallTo 48),
    (.eval (.atom (.move (5, []))) (.store (.Owner (2, [])) 49)),
    (.perform (.inspect (.copyInt (.Owner (2, [])))) 50),
    (.declare 6 51),
    (.eval (.atom (.lit (.int (2)))) (.store (.Owner (6, [])) 52)),
    (.declare 7 53),
    (.eval (.call 2 [(.lend (.Owner (0, []))), (.lend (.Owner (6, [])))]) (.store (.Owner (7, [])) 54)),
    (.perform (.inspect (.copyInt (.Owner (0, [])))) 55),
    (.perform (.inspect (.copyInt (.Owner (1, [])))) 56),
    (.declare 8 57),
    (.borrow .Shared (.Owner (0, [])) 58),
    (.eval (.call 2 [(.lend (.Owner (0, []))), (.lend (.Owner (1, [])))]) (.store (.Owner (8, [])) 59)),
    (.eval (.call 3 [(.lend (.Owner (0, []))), (.lend (.Owner (8, [])))]) (.ignore 60)),
    (.endChild 61),
    (.fallTo 62),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give)]

def code_66 : List Node := [
    (.eval (.atom (.lit (.int (0)))) .give)]

def table_0_0 : List Row8 := [
    (((1, [(.int false), (.int false)]), []), (([], []), [])),
    (((2, [(.int false), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((3, [(.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((4, [(.int false), (.int true)]), [((.lOpen .block), [(.retireLocal 1)])]), (([], []), []))]

def table_1_0 : List Row8 := [
    (((5, [(.int false)]), []), (([], []), [])),
    (((6, [(.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((7, [(.int false)]), [((.lOpen .block), [])]), (([], []), []))]

def table_2_0 : List Row8 := [
    (((8, [(.int false), (.int false), (.int false)]), []), (([], []), [])),
    (((9, [(.int false), (.int false), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((10, [(.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((11, [(.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((12, [(.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((13, [(.int false), (.int false), (.int true)]), [((.lOpen .block), [(.retireLocal 2)])]), (([], []), []))]

def table_3_0 : List Row8 := [
    (((14, [(.int false), (.int false)]), []), (([], []), [])),
    (((15, [(.int false), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((16, [(.int false), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((17, [(.int false), (.int false)]), [((.lChild .Shared (.param 0 []) (.mk [] (.param 0 [])) [(.Shared, (.param 0 []))]), []), ((.lOpen .block), [])]), (([], []), [])),
    (((18, [(.int false), (.int false)]), [((.lChild .Shared (.param 0 []) (.mk [] (.param 0 [])) [(.Shared, (.param 0 []))]), []), ((.lOpen .block), [])]), (([], []), [])),
    (((19, [(.int false), (.int false)]), [((.lChild .Shared (.param 0 []) (.mk [] (.param 0 [])) [(.Shared, (.param 0 []))]), []), ((.lOpen .block), [])]), (([], []), [])),
    (((20, [(.int false), (.int false)]), [((.lChild .Shared (.param 1 []) (.mk [] (.param 1 [])) [(.Shared, (.param 1 []))]), []), ((.lChild .Shared (.param 0 []) (.mk [] (.param 0 [])) [(.Shared, (.param 0 []))]), []), ((.lOpen .block), [])]), (([], []), [])),
    (((21, [(.int false), (.int false)]), [((.lChild .Shared (.param 1 []) (.mk [] (.param 1 [])) [(.Shared, (.param 1 []))]), []), ((.lChild .Shared (.param 0 []) (.mk [] (.param 0 [])) [(.Shared, (.param 0 []))]), []), ((.lOpen .block), [])]), (([], []), []))]

def table_3_8 : List Row8 := [
    (((22, [(.int false), (.int false)]), [(.lHidden, []), ((.lChild .Shared (.param 0 []) (.mk [] (.param 0 [])) [(.Shared, (.param 0 []))]), []), ((.lOpen .block), [])]), (([], []), [])),
    (((23, [(.int false), (.int false)]), [((.lChild .Shared (.param 0 []) (.mk [] (.param 0 [])) [(.Shared, (.param 0 []))]), []), ((.lOpen .block), [])]), (([], []), [])),
    (((24, [(.int false), (.int false)]), [(.lHidden, []), ((.lOpen .block), [])]), (([], []), [])),
    (((25, [(.int false), (.int false)]), [((.lOpen .block), [])]), (([], []), []))]

def table_4_0 : List Row8 := [
    (((26, [(.int false), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false)]), []), (([], []), [])),
    (((27, [(.int false), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((28, [(.int false), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((29, [(.int true), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((30, [(.int true), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((31, [(.int true), (.int true), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((32, [(.int true), (.int true), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((33, [(.int true), (.int true), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false)]), [((.lChild .Shared (.loc (0, [])) (.mk [] (.loc (0, []))) [(.Shared, (.loc (0, [])))]), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), []))]

def table_4_8 : List Row8 := [
    (((34, [(.int true), (.int true), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false)]), [((.lChild .Shared (.loc (0, [])) (.mk [] (.loc (0, []))) [(.Shared, (.loc (0, [])))]), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((35, [(.int true), (.int true), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false)]), [((.lChild .Shared (.loc (0, [])) (.mk [] (.loc (0, []))) [(.Shared, (.loc (0, [])))]), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((36, [(.int true), (.int true), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false)]), [(.lHidden, []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((37, [(.int true), (.int true), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((38, [(.int true), (.int true), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((39, [(.int true), (.int true), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((40, [(.int true), (.int true), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((41, [(.int true), (.int true), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3), (.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), []))]

def table_4_16 : List Row8 := [
    (((42, [(.int true), (.int true), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3), (.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((43, [(.int true), (.int true), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false)]), [((.lChild .Shared (.loc (0, [])) (.mk [] (.loc (0, []))) [(.Shared, (.loc (0, [])))]), []), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 3), (.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((44, [(.int true), (.int true), (.int false), (.int true), (.int false), (.int false), (.int false), (.int false), (.int false)]), [((.lChild .Shared (.loc (0, [])) (.mk [] (.loc (0, []))) [(.Shared, (.loc (0, [])))]), []), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 3), (.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((45, [(.int true), (.int true), (.int false), (.int true), (.int true), (.int false), (.int false), (.int false), (.int false)]), [((.lChild .Shared (.loc (0, [])) (.mk [] (.loc (0, []))) [(.Shared, (.loc (0, [])))]), []), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 3), (.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((46, [(.int true), (.int true), (.int false), (.int true), (.int true), (.int true), (.int false), (.int false), (.int false)]), [((.lChild .Shared (.loc (0, [])) (.mk [] (.loc (0, []))) [(.Shared, (.loc (0, [])))]), []), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 3), (.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((47, [(.int true), (.int true), (.int false), (.int true), (.int true), (.int true), (.int false), (.int false), (.int false)]), [(.lHidden, []), ((.lOpen .block), [(.retireLocal 4), (.retireLocal 3), (.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((48, [(.int true), (.int true), (.int false), (.int true), (.int true), (.int true), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3), (.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((49, [(.int true), (.int true), (.int true), (.int true), (.int true), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3), (.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), []))]

def table_4_24 : List Row8 := [
    (((50, [(.int true), (.int true), (.int true), (.int true), (.int true), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3), (.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((51, [(.int true), (.int true), (.int true), (.int true), (.int true), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 6), (.retireLocal 4), (.retireLocal 3), (.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((52, [(.int true), (.int true), (.int true), (.int true), (.int true), (.int false), (.int true), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 6), (.retireLocal 4), (.retireLocal 3), (.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((53, [(.int true), (.int true), (.int true), (.int true), (.int true), (.int false), (.int true), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 7), (.retireLocal 6), (.retireLocal 4), (.retireLocal 3), (.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((54, [(.int true), (.int true), (.int true), (.int true), (.int true), (.int false), (.int true), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 7), (.retireLocal 6), (.retireLocal 4), (.retireLocal 3), (.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((55, [(.int true), (.int true), (.int true), (.int true), (.int true), (.int false), (.int true), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 7), (.retireLocal 6), (.retireLocal 4), (.retireLocal 3), (.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((56, [(.int true), (.int true), (.int true), (.int true), (.int true), (.int false), (.int true), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 7), (.retireLocal 6), (.retireLocal 4), (.retireLocal 3), (.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((57, [(.int true), (.int true), (.int true), (.int true), (.int true), (.int false), (.int true), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 8), (.retireLocal 7), (.retireLocal 6), (.retireLocal 4), (.retireLocal 3), (.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), []))]

def table_4_32 : List Row8 := [
    (((58, [(.int true), (.int true), (.int true), (.int true), (.int true), (.int false), (.int true), (.int true), (.int false)]), [((.lChild .Shared (.loc (0, [])) (.mk [] (.loc (0, []))) [(.Shared, (.loc (0, [])))]), []), ((.lOpen .block), [(.retireLocal 8), (.retireLocal 7), (.retireLocal 6), (.retireLocal 4), (.retireLocal 3), (.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((59, [(.int true), (.int true), (.int true), (.int true), (.int true), (.int false), (.int true), (.int true), (.int true)]), [((.lChild .Shared (.loc (0, [])) (.mk [] (.loc (0, []))) [(.Shared, (.loc (0, [])))]), []), ((.lOpen .block), [(.retireLocal 8), (.retireLocal 7), (.retireLocal 6), (.retireLocal 4), (.retireLocal 3), (.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((60, [(.int true), (.int true), (.int true), (.int true), (.int true), (.int false), (.int true), (.int true), (.int true)]), [((.lChild .Shared (.loc (0, [])) (.mk [] (.loc (0, []))) [(.Shared, (.loc (0, [])))]), []), ((.lOpen .block), [(.retireLocal 8), (.retireLocal 7), (.retireLocal 6), (.retireLocal 4), (.retireLocal 3), (.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((61, [(.int true), (.int true), (.int true), (.int true), (.int true), (.int false), (.int true), (.int true), (.int true)]), [(.lHidden, []), ((.lOpen .block), [(.retireLocal 8), (.retireLocal 7), (.retireLocal 6), (.retireLocal 4), (.retireLocal 3), (.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((62, [(.int true), (.int true), (.int true), (.int true), (.int true), (.int false), (.int true), (.int true), (.int true)]), [((.lOpen .block), [(.retireLocal 8), (.retireLocal 7), (.retireLocal 6), (.retireLocal 4), (.retireLocal 3), (.retireLocal 5), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), []))]

def table_5_0 : List Row8 := [
    (((63, [(.int false)]), []), (([], []), []))]

def table_6_0 : List Row8 := [
    (((64, [(.int true)]), []), (([], []), []))]

def table_7_0 : List Row8 := [
    (((65, [(.int false), (.int true)]), []), (([], []), []))]

def table_8_0 : List Row8 := [
    (((66, []), []), (([], []), []))]

def g : Program :=
  OgData.program [((.mk [(.byBorrow, (.int ()))] (.owned (.int ())) [(.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 1), ((.mk [(.byMut, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 5), ((.mk [(.byBorrow, (.int ())), (.byBorrow, (.int ()))] (.owned (.int ())) [(.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 8), ((.mk [(.byBorrow, (.int ())), (.byBorrow, (.int ()))] (.owned (.unit ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 14), ((.mk [] (.owned (.unit ())) [(.int ()), (.int ()), (.int ()), (.int ()), (.int ()), (.int ()), (.int ()), (.int ()), (.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 26), ((.mk [(.byBorrow, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 63), ((.mk [(.byTake, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 64), ((.mk [(.byBorrow, (.int ())), (.byTake, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 65), ((.mk [] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 66)]
  (code_0 ++ code_22 ++ code_44 ++ code_66)
  [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none]

def ifc : Iface := fun _ => none
def own (_ : Nat) : Option (Nat × Nat) := none
def ph : List (Core2.Definition × Nat) := []
def evidence : List (List Row8) := [
  (table_0_0),
  (table_1_0),
  (table_2_0),
  (table_3_0 ++ table_3_8),
  (table_4_0 ++ table_4_8 ++ table_4_16 ++ table_4_24 ++ table_4_32),
  (table_5_0),
  (table_6_0),
  (table_7_0),
  (table_8_0)]
def main_rows : List Row8 := [(((0, []), []), (([], []), []))]
def start : Facts := []
def result : Ty := .unit ()
def after : Facts := []

theorem frame_3_0 : segment (rows evidence 3) (check g own ph evidence 3) 0 5 = true := by rfl
theorem frame_3_5 : segment (rows evidence 3) (check g own ph evidence 3) 5 5 = true := by rfl
theorem frame_3_10 : segment (rows evidence 3) (check g own ph evidence 3) 10 2 = true := by rfl
theorem frame_3 : (rows evidence 3).all (check g own ph evidence 3) = true :=
  OgRows.advance frame_3_0 (
    OgRows.advance frame_3_5 (
    OgRows.advance frame_3_10 (by rfl)))

theorem frame_4_0 : segment (rows evidence 4) (check g own ph evidence 4) 0 5 = true := by rfl
theorem frame_4_5 : segment (rows evidence 4) (check g own ph evidence 4) 5 5 = true := by rfl
theorem frame_4_10 : segment (rows evidence 4) (check g own ph evidence 4) 10 5 = true := by rfl
theorem frame_4_15 : segment (rows evidence 4) (check g own ph evidence 4) 15 5 = true := by rfl
theorem frame_4_20 : segment (rows evidence 4) (check g own ph evidence 4) 20 5 = true := by rfl
theorem frame_4_25 : segment (rows evidence 4) (check g own ph evidence 4) 25 5 = true := by rfl
theorem frame_4_30 : segment (rows evidence 4) (check g own ph evidence 4) 30 5 = true := by rfl
theorem frame_4_35 : segment (rows evidence 4) (check g own ph evidence 4) 35 2 = true := by rfl
theorem frame_4 : (rows evidence 4).all (check g own ph evidence 4) = true :=
  OgRows.advance frame_4_0 (
    OgRows.advance frame_4_5 (
    OgRows.advance frame_4_10 (
    OgRows.advance frame_4_15 (
    OgRows.advance frame_4_20 (
    OgRows.advance frame_4_25 (
    OgRows.advance frame_4_30 (
    OgRows.advance frame_4_35 (by rfl))))))))

theorem verdict : validate11 g ifc own ph evidence 0 start main_rows result after = true := by
  unfold validate11
  refine both (both (both (both (by rfl) ?_) (by rfl)) (by rfl)) (by rfl)
  refine cut 1 ?_ ?_
  · rfl
  refine cut 1 ?_ ?_
  · rfl
  refine cut 1 ?_ ?_
  · rfl
  refine cut 1 ?_ ?_
  · exact both (both (frame (by rfl) frame_3) (by rfl)) (by rfl)
  refine cut 1 ?_ ?_
  · exact both (both (frame (by rfl) frame_4) (by rfl)) (by rfl)
  refine cut 1 ?_ ?_
  · rfl
  refine cut 1 ?_ ?_
  · rfl
  refine cut 1 ?_ ?_
  · rfl
  refine cut 1 ?_ ?_
  · rfl
  rfl
end Core0.OgPrintHold
