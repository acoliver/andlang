import Pilot.BackfillOgFrames

set_option autoImplicit false
set_option maxHeartbeats 12000000
set_option maxRecDepth 8192

namespace Core0.OgForeign
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphCallback GraphHandoff
open OgRows

def code_0 : List Node := [
    (.eval (.call 2 []) .give),
    (.openRegion .block 2),
    (.declare 0 3),
    (.openRegion .block 4),
    (.eval (.call 3 []) (.store (.Owner (0, [])) 5)),
    (.fallTo 6),
    (.eval (.atom (.move (0, []))) .give),
    (.openRegion .block 8),
    (.declare 1 9),
    (.eval (.call 3 []) (.store (.Owner (1, [])) 10)),
    (.declare 2 11),
    (.openRegion .block 12),
    (.declare 6 13),
    (.declare 3 14),
    (.declare 4 15),
    (.declare 5 16),
    (.eval (.call 5 [(.lend (.Via 0 []))]) (.store (.Owner (3, [])) 17)),
    (.borrow .Shared (.Owner (3, [])) 18),
    (.eval (.call 5 [(.lend (.Via 1 []))]) (.store (.Owner (4, [])) 19)),
    (.borrow .Shared (.Owner (4, [])) 20),
    (.eval (.call 6 [(.lend (.Owner (1, [])))]) (.store (.Owner (5, [])) 21)),
    (.eval (.call 4 [(.lend (.Owner (3, []))), (.lend (.Owner (4, []))), (.lend (.Owner (5, [])))]) (.store (.Owner (6, [])) 22))]

def code_22 : List Node := [
    (.endChild 23),
    (.fallTo 24),
    (.endChild 25),
    (.fallTo 26),
    (.eval (.atom (.move (6, []))) (.store (.Owner (2, [])) 27)),
    (.fallTo 28),
    (.eval (.call 7 [(.lend (.Owner (2, []))), (.takeLiteral (.int (0)))]) (.test 29 33)),
    (.openRegion .block 30),
    (.declare 7 31),
    (.eval (.atom (.lit (.record (.int (0)) (.record (.unit ()) (.int (0)))))) (.store (.Owner (7, [])) 32)),
    (.eval (.atom (.move (7, []))) .give),
    (.declare 8 34),
    (.eval (.atom (.lit (.record (.int (1)) (.record (.unit ()) (.int (0)))))) (.store (.Owner (8, [])) 35)),
    (.eval (.atom (.move (1, []))) (.store (.Owner (8, [.Snd, .Snd])) 36)),
    (.eval (.atom (.move (8, []))) .give),
    (.openRegion .block 38),
    (.declare 2 39),
    (.eval (.atom (.lit (.int (0)))) (.store (.Owner (2, [])) 40)),
    (.declare 0 41),
    (.openRegion .block 42),
    (.eval (.call 3 []) (.store (.Owner (0, [])) 43)),
    (.fallTo 44)]

def code_44 : List Node := [
    (.declare 1 45),
    (.eval (.call 1 [(.lend (.Owner (2, [])))]) (.store (.Owner (1, [])) 46)),
    (.eval (.call 8 [(.takeExpr (.call 0 [])), (.takeLiteral (.int (0)))]) (.ignore 47)),
    (.eval (.call 7 [(.lend (.Owner (0, []))), (.takeLiteral (.int (0)))]) (.ignore 48)),
    (.eval (.call 9 [(.lend (.Owner (1, [])))]) (.ignore 49)),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give)]

def table_0_0 : List Row8 := [
    (((1, [(.int false)]), []), (([], []), [])),
    (((2, [(.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((3, [(.int false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((4, [(.int false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((5, [(.int true)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((6, [(.int true)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), []))]

def table_1_0 : List Row8 := [
    (((7, [(.int false), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false), (.record (.int false) (.record (.unit false) (.int false))), (.record (.int false) (.record (.unit false) (.int false)))]), []), (([], []), [])),
    (((8, [(.int false), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false), (.record (.int false) (.record (.unit false) (.int false))), (.record (.int false) (.record (.unit false) (.int false)))]), [((.lOpen .block), [])]), (([], []), [])),
    (((9, [(.int false), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false), (.record (.int false) (.record (.unit false) (.int false))), (.record (.int false) (.record (.unit false) (.int false)))]), [((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((10, [(.int false), (.int true), (.int false), (.int false), (.int false), (.int false), (.int false), (.record (.int false) (.record (.unit false) (.int false))), (.record (.int false) (.record (.unit false) (.int false)))]), [((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((11, [(.int false), (.int true), (.int false), (.int false), (.int false), (.int false), (.int false), (.record (.int false) (.record (.unit false) (.int false))), (.record (.int false) (.record (.unit false) (.int false)))]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1)])]), (([], []), [])),
    (((12, [(.int false), (.int true), (.int false), (.int false), (.int false), (.int false), (.int false), (.record (.int false) (.record (.unit false) (.int false))), (.record (.int false) (.record (.unit false) (.int false)))]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 1)])]), (([], []), [])),
    (((13, [(.int false), (.int true), (.int false), (.int false), (.int false), (.int false), (.int false), (.record (.int false) (.record (.unit false) (.int false))), (.record (.int false) (.record (.unit false) (.int false)))]), [((.lOpen .block), [(.retireLocal 6)]), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 1)])]), (([], []), [])),
    (((14, [(.int false), (.int true), (.int false), (.int false), (.int false), (.int false), (.int false), (.record (.int false) (.record (.unit false) (.int false))), (.record (.int false) (.record (.unit false) (.int false)))]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 6)]), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 1)])]), (([], []), []))]

def table_1_8 : List Row8 := [
    (((15, [(.int false), (.int true), (.int false), (.int false), (.int false), (.int false), (.int false), (.record (.int false) (.record (.unit false) (.int false))), (.record (.int false) (.record (.unit false) (.int false)))]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3), (.retireLocal 6)]), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 1)])]), (([], []), [])),
    (((16, [(.int false), (.int true), (.int false), (.int false), (.int false), (.int false), (.int false), (.record (.int false) (.record (.unit false) (.int false))), (.record (.int false) (.record (.unit false) (.int false)))]), [((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 6)]), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 1)])]), (([], []), [])),
    (((17, [(.int false), (.int true), (.int false), (.int true), (.int false), (.int false), (.int false), (.record (.int false) (.record (.unit false) (.int false))), (.record (.int false) (.record (.unit false) (.int false)))]), [((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 6)]), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 1)])]), (([], []), [])),
    (((18, [(.int false), (.int true), (.int false), (.int true), (.int false), (.int false), (.int false), (.record (.int false) (.record (.unit false) (.int false))), (.record (.int false) (.record (.unit false) (.int false)))]), [((.lChild .Shared (.loc (3, [])) (.mk [] (.loc (3, []))) [(.Shared, (.loc (3, [])))]), []), ((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 6)]), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 1)])]), (([], []), [])),
    (((19, [(.int false), (.int true), (.int false), (.int true), (.int true), (.int false), (.int false), (.record (.int false) (.record (.unit false) (.int false))), (.record (.int false) (.record (.unit false) (.int false)))]), [((.lChild .Shared (.loc (3, [])) (.mk [] (.loc (3, []))) [(.Shared, (.loc (3, [])))]), []), ((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 6)]), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 1)])]), (([], []), [])),
    (((20, [(.int false), (.int true), (.int false), (.int true), (.int true), (.int false), (.int false), (.record (.int false) (.record (.unit false) (.int false))), (.record (.int false) (.record (.unit false) (.int false)))]), [((.lChild .Shared (.loc (4, [])) (.mk [] (.loc (4, []))) [(.Shared, (.loc (4, [])))]), []), ((.lChild .Shared (.loc (3, [])) (.mk [] (.loc (3, []))) [(.Shared, (.loc (3, [])))]), []), ((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 6)]), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 1)])]), (([], []), [])),
    (((21, [(.int false), (.int true), (.int false), (.int true), (.int true), (.int true), (.int false), (.record (.int false) (.record (.unit false) (.int false))), (.record (.int false) (.record (.unit false) (.int false)))]), [((.lChild .Shared (.loc (4, [])) (.mk [] (.loc (4, []))) [(.Shared, (.loc (4, [])))]), []), ((.lChild .Shared (.loc (3, [])) (.mk [] (.loc (3, []))) [(.Shared, (.loc (3, [])))]), []), ((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 6)]), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 1)])]), (([], []), [])),
    (((22, [(.int false), (.int true), (.int false), (.int true), (.int true), (.int true), (.int true), (.record (.int false) (.record (.unit false) (.int false))), (.record (.int false) (.record (.unit false) (.int false)))]), [((.lChild .Shared (.loc (4, [])) (.mk [] (.loc (4, []))) [(.Shared, (.loc (4, [])))]), []), ((.lChild .Shared (.loc (3, [])) (.mk [] (.loc (3, []))) [(.Shared, (.loc (3, [])))]), []), ((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 6)]), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 1)])]), (([], []), []))]

def table_1_16 : List Row8 := [
    (((23, [(.int false), (.int true), (.int false), (.int true), (.int true), (.int true), (.int true), (.record (.int false) (.record (.unit false) (.int false))), (.record (.int false) (.record (.unit false) (.int false)))]), [(.lHidden, []), ((.lChild .Shared (.loc (3, [])) (.mk [] (.loc (3, []))) [(.Shared, (.loc (3, [])))]), []), ((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 6)]), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 1)])]), (([], []), [])),
    (((24, [(.int false), (.int true), (.int false), (.int true), (.int true), (.int true), (.int true), (.record (.int false) (.record (.unit false) (.int false))), (.record (.int false) (.record (.unit false) (.int false)))]), [((.lChild .Shared (.loc (3, [])) (.mk [] (.loc (3, []))) [(.Shared, (.loc (3, [])))]), []), ((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 6)]), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 1)])]), (([], []), [])),
    (((25, [(.int false), (.int true), (.int false), (.int true), (.int true), (.int true), (.int true), (.record (.int false) (.record (.unit false) (.int false))), (.record (.int false) (.record (.unit false) (.int false)))]), [(.lHidden, []), ((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 6)]), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 1)])]), (([], []), [])),
    (((26, [(.int false), (.int true), (.int false), (.int true), (.int true), (.int true), (.int true), (.record (.int false) (.record (.unit false) (.int false))), (.record (.int false) (.record (.unit false) (.int false)))]), [((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 6)]), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 1)])]), (([], []), [])),
    (((27, [(.int false), (.int true), (.int true), (.int true), (.int true), (.int true), (.int false), (.record (.int false) (.record (.unit false) (.int false))), (.record (.int false) (.record (.unit false) (.int false)))]), [((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 6)]), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 1)])]), (([], []), [])),
    (((28, [(.int false), (.int true), (.int true), (.int false), (.int false), (.int false), (.int false), (.record (.int false) (.record (.unit false) (.int false))), (.record (.int false) (.record (.unit false) (.int false)))]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1)])]), (([], []), [])),
    (((29, [(.int false), (.int true), (.int true), (.int false), (.int false), (.int false), (.int false), (.record (.int false) (.record (.unit false) (.int false))), (.record (.int false) (.record (.unit false) (.int false)))]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1)])]), (([], []), [])),
    (((33, [(.int false), (.int true), (.int true), (.int false), (.int false), (.int false), (.int false), (.record (.int false) (.record (.unit false) (.int false))), (.record (.int false) (.record (.unit false) (.int false)))]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1)])]), (([], []), []))]

def table_1_24 : List Row8 := [
    (((30, [(.int false), (.int true), (.int true), (.int false), (.int false), (.int false), (.int false), (.record (.int false) (.record (.unit false) (.int false))), (.record (.int false) (.record (.unit false) (.int false)))]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 1)])]), (([], []), [])),
    (((34, [(.int false), (.int true), (.int true), (.int false), (.int false), (.int false), (.int false), (.record (.int false) (.record (.unit false) (.int false))), (.record (.int false) (.record (.unit false) (.int false)))]), [((.lOpen .block), [(.retireLocal 8), (.retireLocal 2), (.retireLocal 1)])]), (([], []), [])),
    (((31, [(.int false), (.int true), (.int true), (.int false), (.int false), (.int false), (.int false), (.record (.int false) (.record (.unit false) (.int false))), (.record (.int false) (.record (.unit false) (.int false)))]), [((.lOpen .block), [(.retireLocal 7)]), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 1)])]), (([], []), [])),
    (((35, [(.int false), (.int true), (.int true), (.int false), (.int false), (.int false), (.int false), (.record (.int false) (.record (.unit false) (.int false))), (.record (.int true) (.record (.unit true) (.int true)))]), [((.lOpen .block), [(.retireLocal 8), (.retireLocal 2), (.retireLocal 1)])]), (([], []), [])),
    (((32, [(.int false), (.int true), (.int true), (.int false), (.int false), (.int false), (.int false), (.record (.int true) (.record (.unit true) (.int true))), (.record (.int false) (.record (.unit false) (.int false)))]), [((.lOpen .block), [(.retireLocal 7)]), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 1)])]), (([], []), [])),
    (((36, [(.int false), (.int false), (.int true), (.int false), (.int false), (.int false), (.int false), (.record (.int false) (.record (.unit false) (.int false))), (.record (.int true) (.record (.unit true) (.int true)))]), [((.lOpen .block), [(.retireLocal 8), (.retireLocal 2), (.retireLocal 1)])]), (([], []), []))]

def table_2_0 : List Row8 := [
    (((37, [(.int false), (.record (.int false) (.record (.unit false) (.int false))), (.int false)]), []), (([], []), [])),
    (((38, [(.int false), (.record (.int false) (.record (.unit false) (.int false))), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((39, [(.int false), (.record (.int false) (.record (.unit false) (.int false))), (.int false)]), [((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((40, [(.int false), (.record (.int false) (.record (.unit false) (.int false))), (.int true)]), [((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((41, [(.int false), (.record (.int false) (.record (.unit false) (.int false))), (.int true)]), [((.lOpen .block), [(.retireLocal 0), (.retireLocal 2)])]), (([], []), [])),
    (((42, [(.int false), (.record (.int false) (.record (.unit false) (.int false))), (.int true)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 0), (.retireLocal 2)])]), (([], []), [])),
    (((43, [(.int true), (.record (.int false) (.record (.unit false) (.int false))), (.int true)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 0), (.retireLocal 2)])]), (([], []), [])),
    (((44, [(.int true), (.record (.int false) (.record (.unit false) (.int false))), (.int true)]), [((.lOpen .block), [(.retireLocal 0), (.retireLocal 2)])]), (([], []), []))]

def table_2_8 : List Row8 := [
    (((45, [(.int true), (.record (.int false) (.record (.unit false) (.int false))), (.int true)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0), (.retireLocal 2)])]), (([], []), [])),
    (((46, [(.int true), (.record (.int true) (.record (.unit true) (.int true))), (.int true)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0), (.retireLocal 2)])]), (([], []), [])),
    (((47, [(.int true), (.record (.int true) (.record (.unit true) (.int true))), (.int true)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0), (.retireLocal 2)])]), (([], []), [])),
    (((48, [(.int true), (.record (.int true) (.record (.unit true) (.int true))), (.int true)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0), (.retireLocal 2)])]), (([], []), [])),
    (((49, [(.int true), (.record (.int true) (.record (.unit true) (.int true))), (.int true)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0), (.retireLocal 2)])]), (([], []), []))]

def table_3_0 : List Row8 := [
    (((50, []), []), (([], []), []))]

def table_4_0 : List Row8 := [
    (((51, [(.int false), (.int false), (.int false)]), []), (([], []), []))]

def table_5_0 : List Row8 := [
    (((52, [(.int false)]), []), (([], []), []))]

def table_6_0 : List Row8 := [
    (((53, [(.int false)]), []), (([], []), []))]

def table_7_0 : List Row8 := [
    (((54, [(.int false), (.int true)]), []), (([], []), []))]

def table_8_0 : List Row8 := [
    (((55, [(.int true), (.int true)]), []), (([], []), []))]

def table_9_0 : List Row8 := [
    (((56, [(.record (.int false) (.record (.unit false) (.int false)))]), []), (([], []), []))]

def g : Program :=
  OgData.program [((.mk [] (.owned (.int ())) [(.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 1), ((.mk [(.byBorrow, (.int ()))] (.owned (.record (.int ()) (.record (.unit ()) (.int ())))) [(.int ()), (.int ()), (.int ()), (.int ()), (.int ()), (.int ()), (.record (.int ()) (.record (.unit ()) (.int ()))), (.record (.int ()) (.record (.unit ()) (.int ())))] .skip (.returnOwned (.atom (.lit (.unit ()))))), 7), ((.mk [] (.owned (.unit ())) [(.int ()), (.record (.int ()) (.record (.unit ()) (.int ()))), (.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 37), ((.mk [] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 50), ((.mk [(.byBorrow, (.int ())), (.byBorrow, (.int ())), (.byBorrow, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 51), ((.mk [(.byBorrow, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 52), ((.mk [(.byMut, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 53), ((.mk [(.byBorrow, (.int ())), (.byTake, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 54), ((.mk [(.byTake, (.int ())), (.byTake, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 55), ((.mk [(.byBorrow, (.record (.int ()) (.record (.unit ()) (.int ()))))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 56)]
  (code_0 ++ code_22 ++ code_44)
  [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none]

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
theorem frame_1_25 : segment (rows evidence 1) (check g own ph evidence 1) 25 5 = true := by rfl
theorem frame_1 : (rows evidence 1).all (check g own ph evidence 1) = true :=
  OgRows.advance frame_1_0 (
    OgRows.advance frame_1_5 (
    OgRows.advance frame_1_10 (
    OgRows.advance frame_1_15 (
    OgRows.advance frame_1_20 (
    OgRows.advance frame_1_25 (by rfl))))))

theorem frame_2_0 : segment (rows evidence 2) (check g own ph evidence 2) 0 5 = true := by rfl
theorem frame_2_5 : segment (rows evidence 2) (check g own ph evidence 2) 5 5 = true := by rfl
theorem frame_2_10 : segment (rows evidence 2) (check g own ph evidence 2) 10 3 = true := by rfl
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
end Core0.OgForeign

namespace Core0.OgForeignBad
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphCallback GraphHandoff
open OgRows

def code_0 : List Node := [
    (.eval (.call 0 []) .give),
    (.openRegion .block 2),
    (.declare 4 3),
    (.eval (.atom (.lit (.int (0)))) (.store (.Owner (4, [])) 4)),
    (.perform (.watch 0 (4, []) []) 5),
    (.declare 1 6),
    (.eval (.call 1 []) (.store (.Owner (1, [])) 7)),
    (.perform (.watch 2 (1, []) []) 8),
    (.declare 3 9),
    (.openRegion .block 10),
    (.declare 8 11),
    (.declare 5 12),
    (.declare 6 13),
    (.declare 7 14),
    (.perform (.touch 0) 15),
    (.eval (.call 3 [(.lend (.Owner (4, [])))]) (.store (.Owner (5, [])) 16)),
    (.borrow .Shared (.Owner (5, [])) 17),
    (.perform (.touch 0) 18),
    (.eval (.call 3 [(.lend (.Owner (4, [])))]) (.store (.Owner (6, [])) 19)),
    (.borrow .Shared (.Owner (6, [])) 20),
    (.eval (.call 4 [(.lend (.Owner (1, [])))]) (.store (.Owner (7, [])) 21)),
    (.eval (.call 2 [(.lend (.Owner (5, []))), (.lend (.Owner (6, []))), (.lend (.Owner (7, [])))]) (.store (.Owner (8, [])) 22))]

def code_22 : List Node := [
    (.endChild 23),
    (.fallTo 24),
    (.endChild 25),
    (.fallTo 26),
    (.eval (.atom (.move (8, []))) (.store (.Owner (3, [])) 27)),
    (.perform (.last 0) 28),
    (.fallTo 29),
    (.perform (.last 0) 30),
    (.perform (.inspect (.copyInt (.Owner (3, [])))) 31),
    (.perform (.touch 2) 32),
    (.perform (.last 2) 33),
    (.perform (.last 0) 34),
    (.perform (.last 2) 35),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give)]

def table_0_0 : List Row8 := [
    (((1, [(.unit false), (.int false), (.unit false), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false)]), []), (([], []), [])),
    (((2, [(.unit false), (.int false), (.unit false), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((3, [(.unit false), (.int false), (.unit false), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 4)])]), (([], []), [])),
    (((4, [(.unit false), (.int false), (.unit false), (.int false), (.int true), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 4)])]), (([], []), [])),
    (((5, [(.unit false), (.int false), (.unit false), (.int false), (.int true), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 4)])]), (([(0, (.loan (.loc (4, []))))], [(0, [])]), [])),
    (((6, [(.unit false), (.int false), (.unit false), (.int false), (.int true), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 4)])]), (([(0, (.loan (.loc (4, []))))], [(0, [])]), [])),
    (((7, [(.unit false), (.int true), (.unit false), (.int false), (.int true), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 4)])]), (([(0, (.loan (.loc (4, []))))], [(0, [])]), [])),
    (((8, [(.unit false), (.int true), (.unit false), (.int false), (.int true), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 4)])]), (([(0, (.loan (.loc (4, [])))), (2, (.loan (.loc (1, []))))], [(2, []), (0, [])]), []))]

def table_0_8 : List Row8 := [
    (((9, [(.unit false), (.int true), (.unit false), (.int false), (.int true), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 1), (.retireLocal 4)])]), (([(0, (.loan (.loc (4, [])))), (2, (.loan (.loc (1, []))))], [(2, []), (0, [])]), [])),
    (((10, [(.unit false), (.int true), (.unit false), (.int false), (.int true), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 1), (.retireLocal 4)])]), (([(0, (.loan (.loc (4, [])))), (2, (.loan (.loc (1, []))))], [(2, []), (0, [])]), [])),
    (((11, [(.unit false), (.int true), (.unit false), (.int false), (.int true), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 8)]), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 1), (.retireLocal 4)])]), (([(0, (.loan (.loc (4, [])))), (2, (.loan (.loc (1, []))))], [(2, []), (0, [])]), [])),
    (((12, [(.unit false), (.int true), (.unit false), (.int false), (.int true), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 5), (.retireLocal 8)]), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 1), (.retireLocal 4)])]), (([(0, (.loan (.loc (4, [])))), (2, (.loan (.loc (1, []))))], [(2, []), (0, [])]), [])),
    (((13, [(.unit false), (.int true), (.unit false), (.int false), (.int true), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 6), (.retireLocal 5), (.retireLocal 8)]), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 1), (.retireLocal 4)])]), (([(0, (.loan (.loc (4, [])))), (2, (.loan (.loc (1, []))))], [(2, []), (0, [])]), [])),
    (((14, [(.unit false), (.int true), (.unit false), (.int false), (.int true), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 7), (.retireLocal 6), (.retireLocal 5), (.retireLocal 8)]), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 1), (.retireLocal 4)])]), (([(0, (.loan (.loc (4, [])))), (2, (.loan (.loc (1, []))))], [(2, []), (0, [])]), [])),
    (((15, [(.unit false), (.int true), (.unit false), (.int false), (.int true), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 7), (.retireLocal 6), (.retireLocal 5), (.retireLocal 8)]), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 1), (.retireLocal 4)])]), (([(0, (.loan (.loc (4, [])))), (2, (.loan (.loc (1, []))))], [(2, []), (0, [])]), [])),
    (((16, [(.unit false), (.int true), (.unit false), (.int false), (.int true), (.int true), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 7), (.retireLocal 6), (.retireLocal 5), (.retireLocal 8)]), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 1), (.retireLocal 4)])]), (([(0, (.loan (.loc (4, [])))), (2, (.loan (.loc (1, []))))], [(2, []), (0, [])]), []))]

def table_0_16 : List Row8 := [
    (((17, [(.unit false), (.int true), (.unit false), (.int false), (.int true), (.int true), (.int false), (.int false), (.int false)]), [((.lChild .Shared (.loc (5, [])) (.mk [] (.loc (5, []))) [(.Shared, (.loc (5, [])))]), []), ((.lOpen .block), [(.retireLocal 7), (.retireLocal 6), (.retireLocal 5), (.retireLocal 8)]), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 1), (.retireLocal 4)])]), (([(0, (.loan (.loc (4, [])))), (2, (.loan (.loc (1, []))))], [(2, []), (0, [])]), [])),
    (((18, [(.unit false), (.int true), (.unit false), (.int false), (.int true), (.int true), (.int false), (.int false), (.int false)]), [((.lChild .Shared (.loc (5, [])) (.mk [] (.loc (5, []))) [(.Shared, (.loc (5, [])))]), []), ((.lOpen .block), [(.retireLocal 7), (.retireLocal 6), (.retireLocal 5), (.retireLocal 8)]), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 1), (.retireLocal 4)])]), (([(0, (.loan (.loc (4, [])))), (2, (.loan (.loc (1, []))))], [(2, []), (0, [])]), [])),
    (((19, [(.unit false), (.int true), (.unit false), (.int false), (.int true), (.int true), (.int true), (.int false), (.int false)]), [((.lChild .Shared (.loc (5, [])) (.mk [] (.loc (5, []))) [(.Shared, (.loc (5, [])))]), []), ((.lOpen .block), [(.retireLocal 7), (.retireLocal 6), (.retireLocal 5), (.retireLocal 8)]), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 1), (.retireLocal 4)])]), (([(0, (.loan (.loc (4, [])))), (2, (.loan (.loc (1, []))))], [(2, []), (0, [])]), [])),
    (((20, [(.unit false), (.int true), (.unit false), (.int false), (.int true), (.int true), (.int true), (.int false), (.int false)]), [((.lChild .Shared (.loc (6, [])) (.mk [] (.loc (6, []))) [(.Shared, (.loc (6, [])))]), []), ((.lChild .Shared (.loc (5, [])) (.mk [] (.loc (5, []))) [(.Shared, (.loc (5, [])))]), []), ((.lOpen .block), [(.retireLocal 7), (.retireLocal 6), (.retireLocal 5), (.retireLocal 8)]), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 1), (.retireLocal 4)])]), (([(0, (.loan (.loc (4, [])))), (2, (.loan (.loc (1, []))))], [(2, []), (0, [])]), []))]

def table_1_0 : List Row8 := [
    (((36, []), []), (([], []), []))]

def table_2_0 : List Row8 := [
    (((37, [(.int false), (.int false), (.int false)]), []), (([], []), []))]

def table_3_0 : List Row8 := [
    (((38, [(.int false)]), []), (([], []), []))]

def table_4_0 : List Row8 := [
    (((39, [(.int false)]), []), (([], []), []))]

def g : Program :=
  OgData.program [((.mk [] (.owned (.unit ())) [(.unit ()), (.int ()), (.unit ()), (.int ()), (.int ()), (.int ()), (.int ()), (.int ()), (.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 1), ((.mk [] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 36), ((.mk [(.byBorrow, (.int ())), (.byBorrow, (.int ())), (.byBorrow, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 37), ((.mk [(.byBorrow, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 38), ((.mk [(.byMut, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 39)]
  (code_0 ++ code_22)
  [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none]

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
end Core0.OgForeignBad

namespace Core0.OgFormatCallBad
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphCallback GraphHandoff
open OgRows

def code_0 : List Node := [
    (.eval (.call 1 []) .give),
    (.openRegion .block 2),
    (.eval (.call 2 [(.lend (.Via 0 []))]) (.ignore 3)),
    (.eval (.atom (.lit (.int (1)))) .give),
    (.openRegion .block 5),
    (.declare 3 6),
    (.eval (.atom (.lit (.int (0)))) (.store (.Owner (3, [])) 7)),
    (.declare 0 8),
    (.eval (.call 3 []) (.store (.Owner (0, [])) 9)),
    (.perform (.watch 1 (0, []) []) 10),
    (.declare 2 11),
    (.declare 4 12),
    (.eval (.call 0 [(.lend (.Owner (0, [])))]) (.store (.Owner (4, [])) 13)),
    (.perform (.touch 1) 14),
    (.eval (.atom (.lit (.int (0)))) (.store (.Owner (2, [])) 15)),
    (.perform (.last 1) 16),
    (.perform (.inspect (.copyInt (.Owner (2, [])))) 17),
    (.perform (.last 1) 18),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0)))) .give)]

def table_0_0 : List Row8 := [
    (((1, [(.int false)]), []), (([], []), [])),
    (((2, [(.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((3, [(.int false)]), [((.lOpen .block), [])]), (([], []), []))]

def table_1_0 : List Row8 := [
    (((4, [(.int false), (.unit false), (.int false), (.int false), (.int false)]), []), (([], []), [])),
    (((5, [(.int false), (.unit false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((6, [(.int false), (.unit false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 3)])]), (([], []), [])),
    (((7, [(.int false), (.unit false), (.int false), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 3)])]), (([], []), [])),
    (((8, [(.int false), (.unit false), (.int false), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 0), (.retireLocal 3)])]), (([], []), [])),
    (((9, [(.int true), (.unit false), (.int false), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 0), (.retireLocal 3)])]), (([], []), [])),
    (((10, [(.int true), (.unit false), (.int false), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 0), (.retireLocal 3)])]), (([(1, (.loan (.loc (0, []))))], [(1, [])]), [])),
    (((11, [(.int true), (.unit false), (.int false), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 0), (.retireLocal 3)])]), (([(1, (.loan (.loc (0, []))))], [(1, [])]), []))]

def table_1_8 : List Row8 := [
    (((12, [(.int true), (.unit false), (.int false), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 2), (.retireLocal 0), (.retireLocal 3)])]), (([(1, (.loan (.loc (0, []))))], [(1, [])]), []))]

def table_2_0 : List Row8 := [
    (((19, [(.int false)]), []), (([], []), []))]

def table_3_0 : List Row8 := [
    (((20, []), []), (([], []), []))]

def g : Program :=
  OgData.program [((.mk [(.byMut, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 1), ((.mk [] (.owned (.unit ())) [(.int ()), (.unit ()), (.int ()), (.int ()), (.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 4), ((.mk [(.byMut, (.int ()))] (.owned (.unit ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 19), ((.mk [] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 20)]
  (code_0)
  [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none]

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
  exact left (left (left (right (miss 1 (by rfl)))))
end Core0.OgFormatCallBad

namespace Core0.OgFormatHoldBad
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphCallback GraphHandoff
open OgRows

def code_0 : List Node := [
    (.eval (.call 2 []) .give),
    (.openRegion .block 2),
    (.eval (.call 3 [(.lend (.Via 0 []))]) (.ignore 3)),
    (.declare 1 4),
    (.eval (.call 4 []) (.store (.Owner (1, [])) 5)),
    (.eval (.atom (.move (1, []))) .give),
    (.openRegion .block 7),
    (.declare 2 8),
    (.eval (.call 7 [(.takeExpr (.call 6 [(.takeExpr (.call 5 [(.lend (.Via 0 []))])), (.takeExpr (.call 5 [(.lend (.Via 1 []))]))]))]) (.store (.Owner (2, [])) 9)),
    (.eval (.atom (.move (2, []))) .give),
    (.openRegion .block 11),
    (.declare 0 12),
    (.eval (.call 4 []) (.store (.Owner (0, [])) 13)),
    (.declare 1 14),
    (.declare 4 15),
    (.declare 2 16),
    (.declare 3 17),
    (.borrow .Shared (.Owner (0, [])) 18),
    (.eval (.call 0 [(.lend (.Owner (0, [])))]) (.store (.Owner (2, [])) 19)),
    (.eval (.atom (.lit (.int (0)))) (.store (.Owner (3, [])) 20)),
    (.eval (.call 1 [(.lend (.Owner (0, []))), (.lend (.Owner (3, [])))]) (.store (.Owner (4, [])) 21)),
    (.endChild 22)]

def code_22 : List Node := [
    (.fallTo 23),
    (.eval (.atom (.move (4, []))) (.store (.Owner (1, [])) 24)),
    (.perform (.inspect (.copyInt (.Owner (1, [])))) 25),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give)]

def table_0_0 : List Row8 := [
    (((1, [(.int false), (.int false)]), []), (([], []), [])),
    (((2, [(.int false), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((3, [(.int false), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((4, [(.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((5, [(.int false), (.int true)]), [((.lOpen .block), [(.retireLocal 1)])]), (([], []), []))]

def table_1_0 : List Row8 := [
    (((6, [(.int false), (.int false), (.int false)]), []), (([], []), [])),
    (((7, [(.int false), (.int false), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((8, [(.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((9, [(.int false), (.int false), (.int true)]), [((.lOpen .block), [(.retireLocal 2)])]), (([], []), []))]

def table_2_0 : List Row8 := [
    (((10, [(.int false), (.int false), (.int false), (.int false), (.int false)]), []), (([], []), [])),
    (((11, [(.int false), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((12, [(.int false), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((13, [(.int true), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((14, [(.int true), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((15, [(.int true), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((16, [(.int true), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 4), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((17, [(.int true), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 4), (.retireLocal 1), (.retireLocal 0)])]), (([], []), []))]

def table_2_8 : List Row8 := [
    (((18, [(.int true), (.int false), (.int false), (.int false), (.int false)]), [((.lChild .Shared (.loc (0, [])) (.mk [] (.loc (0, []))) [(.Shared, (.loc (0, [])))]), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 4), (.retireLocal 1), (.retireLocal 0)])]), (([], []), []))]

def table_3_0 : List Row8 := [
    (((26, [(.int false)]), []), (([], []), []))]

def table_4_0 : List Row8 := [
    (((27, []), []), (([], []), []))]

def table_5_0 : List Row8 := [
    (((28, [(.int false)]), []), (([], []), []))]

def table_6_0 : List Row8 := [
    (((29, [(.int true), (.int true)]), []), (([], []), []))]

def table_7_0 : List Row8 := [
    (((30, [(.int true)]), []), (([], []), []))]

def g : Program :=
  OgData.program [((.mk [(.byMut, (.int ()))] (.owned (.int ())) [(.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 1), ((.mk [(.byBorrow, (.int ())), (.byBorrow, (.int ()))] (.owned (.int ())) [(.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 6), ((.mk [] (.owned (.unit ())) [(.int ()), (.int ()), (.int ()), (.int ()), (.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 10), ((.mk [(.byMut, (.int ()))] (.owned (.unit ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 26), ((.mk [] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 27), ((.mk [(.byBorrow, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 28), ((.mk [(.byTake, (.int ())), (.byTake, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 29), ((.mk [(.byTake, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 30)]
  (code_0 ++ code_22)
  [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none]

def ifc : Iface := fun _ => none
def own (_ : Nat) : Option (Nat × Nat) := none
def ph : List (Core2.Definition × Nat) := []
def evidence : List (List Row8) := [
  (table_0_0),
  (table_1_0),
  (table_2_0 ++ table_2_8),
  (table_3_0),
  (table_4_0),
  (table_5_0),
  (table_6_0),
  (table_7_0)]
def main_rows : List Row8 := [(((0, []), []), (([], []), []))]
def start : Facts := []
def result : Ty := .unit ()
def after : Facts := []

theorem verdict : validate11 g ifc own ph evidence 0 start main_rows result after = false := by
  unfold validate11
  exact left (left (left (right (miss 2 (by rfl)))))
end Core0.OgFormatHoldBad

namespace Core0.OgFormatTemp
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphCallback GraphHandoff
open OgRows

def code_0 : List Node := [
    (.eval (.call 4 []) .give),
    (.openRegion .block 2),
    (.declare 1 3),
    (.perform (.inspect (.copyInt (.Via 0 [.Fst]))) 4),
    (.perform (.inspect (.copyInt (.Via 0 [.Snd]))) 5),
    (.eval (.atom (.lit (.int (0)))) (.store (.Owner (1, [])) 6)),
    (.eval (.atom (.move (1, []))) .give),
    (.openRegion .block 8),
    (.declare 1 9),
    (.eval (.call 6 [(.takeExpr (.call 5 [(.lend (.Via 0 []))]))]) (.store (.Owner (1, [])) 10)),
    (.eval (.atom (.move (1, []))) .give),
    (.openRegion .block 12),
    (.declare 2 13),
    (.eval (.call 1 [(.lend (.Via 1 []))]) (.store (.Owner (2, [])) 14)),
    (.declare 3 15),
    (.eval (.atom (.lit (.int (0)))) (.store (.Owner (3, [])) 16)),
    (.eval (.atom (.copyInt (.Owner (2, [])))) (.store (.Owner (3, [])) 17)),
    (.eval (.call 7 [(.lend (.Via 0 [])), (.takeMove (3, []))]) (.ignore 18)),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.openRegion .block 20),
    (.declare 1 21),
    (.eval (.call 8 []) (.store (.Owner (1, [])) 22))]

def code_22 : List Node := [
    (.declare 3 23),
    (.declare 4 24),
    (.eval (.call 0 [(.lend (.Via 0 []))]) (.store (.Owner (3, [])) 25)),
    (.eval (.atom (.lit (.int (0)))) (.store (.Owner (4, [])) 26)),
    (.eval (.call 2 [(.lend (.Owner (1, []))), (.lend (.Owner (4, [])))]) (.ignore 27)),
    (.declare 5 28),
    (.eval (.call 0 [(.lend (.Via 0 []))]) (.store (.Owner (5, [])) 29)),
    (.perform (.inspect (.copyInt (.Via 0 [.Snd]))) 30),
    (.declare 2 31),
    (.declare 6 32),
    (.declare 7 33),
    (.perform (.inspect (.copyInt (.Via 0 [.Snd]))) 34),
    (.eval (.call 0 [(.lend (.Via 0 []))]) (.store (.Owner (6, [])) 35)),
    (.eval (.atom (.lit (.int (0)))) (.store (.Owner (7, [])) 36)),
    (.eval (.call 1 [(.lend (.Owner (7, [])))]) (.store (.Owner (2, [])) 37)),
    (.declare 8 38),
    (.eval (.call 9 [(.lend (.Owner (2, []))), (.takeExpr (.call 6 [(.takeExpr (.call 5 [(.lend (.Owner (1, [])))]))]))]) (.store (.Owner (8, [])) 39)),
    (.eval (.atom (.move (8, []))) .give),
    (.openRegion .block 41),
    (.declare 0 42),
    (.eval (.call 8 []) (.store (.Owner (0, [.Fst])) 43)),
    (.eval (.atom (.lit (.int (2)))) (.store (.Owner (0, [.Snd])) 44))]

def code_44 : List Node := [
    (.eval (.call 3 [(.lend (.Owner (0, [])))]) (.ignore 45)),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give)]

def table_0_0 : List Row8 := [
    (((1, [(.record (.int false) (.int false)), (.int false)]), []), (([], []), [])),
    (((2, [(.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((3, [(.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((4, [(.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((5, [(.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((6, [(.record (.int false) (.int false)), (.int true)]), [((.lOpen .block), [(.retireLocal 1)])]), (([], []), []))]

def table_1_0 : List Row8 := [
    (((7, [(.int false), (.int false)]), []), (([], []), [])),
    (((8, [(.int false), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((9, [(.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((10, [(.int false), (.int true)]), [((.lOpen .block), [(.retireLocal 1)])]), (([], []), []))]

def table_2_0 : List Row8 := [
    (((11, [(.int false), (.int false), (.int false), (.int false)]), []), (([], []), [])),
    (((12, [(.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((13, [(.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((14, [(.int false), (.int false), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((15, [(.int false), (.int false), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2)])]), (([], []), [])),
    (((16, [(.int false), (.int false), (.int true), (.int true)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2)])]), (([], []), [])),
    (((17, [(.int false), (.int false), (.int true), (.int true)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2)])]), (([], []), [])),
    (((18, [(.int false), (.int false), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2)])]), (([], []), []))]

def table_3_0 : List Row8 := [
    (((19, [(.record (.int false) (.int false)), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false)]), []), (([], []), [])),
    (((20, [(.record (.int false) (.int false)), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((21, [(.record (.int false) (.int false)), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((22, [(.record (.int false) (.int false)), (.int true), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((23, [(.record (.int false) (.int false)), (.int true), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 1)])]), (([], []), [])),
    (((24, [(.record (.int false) (.int false)), (.int true), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3), (.retireLocal 1)])]), (([], []), [])),
    (((25, [(.record (.int false) (.int false)), (.int true), (.int false), (.int true), (.int false), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3), (.retireLocal 1)])]), (([], []), [])),
    (((26, [(.record (.int false) (.int false)), (.int true), (.int false), (.int true), (.int true), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3), (.retireLocal 1)])]), (([], []), []))]

def table_3_8 : List Row8 := [
    (((27, [(.record (.int false) (.int false)), (.int true), (.int false), (.int true), (.int true), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3), (.retireLocal 1)])]), (([], []), [])),
    (((28, [(.record (.int false) (.int false)), (.int true), (.int false), (.int true), (.int true), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 1)])]), (([], []), [])),
    (((29, [(.record (.int false) (.int false)), (.int true), (.int false), (.int true), (.int true), (.int true), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 1)])]), (([], []), [])),
    (((30, [(.record (.int false) (.int false)), (.int true), (.int false), (.int true), (.int true), (.int true), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 1)])]), (([], []), [])),
    (((31, [(.record (.int false) (.int false)), (.int true), (.int false), (.int true), (.int true), (.int true), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 1)])]), (([], []), [])),
    (((32, [(.record (.int false) (.int false)), (.int true), (.int false), (.int true), (.int true), (.int true), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 6), (.retireLocal 2), (.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 1)])]), (([], []), [])),
    (((33, [(.record (.int false) (.int false)), (.int true), (.int false), (.int true), (.int true), (.int true), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 7), (.retireLocal 6), (.retireLocal 2), (.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 1)])]), (([], []), [])),
    (((34, [(.record (.int false) (.int false)), (.int true), (.int false), (.int true), (.int true), (.int true), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 7), (.retireLocal 6), (.retireLocal 2), (.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 1)])]), (([], []), []))]

def table_3_16 : List Row8 := [
    (((35, [(.record (.int false) (.int false)), (.int true), (.int false), (.int true), (.int true), (.int true), (.int true), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 7), (.retireLocal 6), (.retireLocal 2), (.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 1)])]), (([], []), [])),
    (((36, [(.record (.int false) (.int false)), (.int true), (.int false), (.int true), (.int true), (.int true), (.int true), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 7), (.retireLocal 6), (.retireLocal 2), (.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 1)])]), (([], []), [])),
    (((37, [(.record (.int false) (.int false)), (.int true), (.int true), (.int true), (.int true), (.int true), (.int true), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 7), (.retireLocal 6), (.retireLocal 2), (.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 1)])]), (([], []), [])),
    (((38, [(.record (.int false) (.int false)), (.int true), (.int true), (.int true), (.int true), (.int true), (.int true), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 8), (.retireLocal 7), (.retireLocal 6), (.retireLocal 2), (.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 1)])]), (([], []), [])),
    (((39, [(.record (.int false) (.int false)), (.int true), (.int true), (.int true), (.int true), (.int true), (.int true), (.int true), (.int true)]), [((.lOpen .block), [(.retireLocal 8), (.retireLocal 7), (.retireLocal 6), (.retireLocal 2), (.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 1)])]), (([], []), []))]

def table_4_0 : List Row8 := [
    (((40, [(.record (.int false) (.int false))]), []), (([], []), [])),
    (((41, [(.record (.int false) (.int false))]), [((.lOpen .block), [])]), (([], []), [])),
    (((42, [(.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((43, [(.record (.int true) (.int false))]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((44, [(.record (.int true) (.int true))]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((45, [(.record (.int true) (.int true))]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), []))]

def table_5_0 : List Row8 := [
    (((46, [(.int false)]), []), (([], []), []))]

def table_6_0 : List Row8 := [
    (((47, [(.int true)]), []), (([], []), []))]

def table_7_0 : List Row8 := [
    (((48, [(.int false), (.int true)]), []), (([], []), []))]

def table_8_0 : List Row8 := [
    (((49, []), []), (([], []), []))]

def table_9_0 : List Row8 := [
    (((50, [(.int false), (.int true)]), []), (([], []), []))]

def g : Program :=
  OgData.program [((.mk [(.byBorrow, (.record (.int ()) (.int ())))] (.owned (.int ())) [(.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 1), ((.mk [(.byBorrow, (.int ()))] (.owned (.int ())) [(.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 7), ((.mk [(.byMut, (.int ())), (.byBorrow, (.int ()))] (.owned (.unit ())) [(.int ()), (.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 11), ((.mk [(.byBorrow, (.record (.int ()) (.int ())))] (.owned (.int ())) [(.int ()), (.int ()), (.int ()), (.int ()), (.int ()), (.int ()), (.int ()), (.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 19), ((.mk [] (.owned (.unit ())) [(.record (.int ()) (.int ()))] .skip (.returnOwned (.atom (.lit (.unit ()))))), 40), ((.mk [(.byBorrow, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 46), ((.mk [(.byTake, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 47), ((.mk [(.byMut, (.int ())), (.byTake, (.int ()))] (.owned (.unit ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 48), ((.mk [] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 49), ((.mk [(.byBorrow, (.int ())), (.byTake, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 50)]
  (code_0 ++ code_22 ++ code_44)
  [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none]

def ifc : Iface := fun _ => none
def own (_ : Nat) : Option (Nat × Nat) := none
def ph : List (Core2.Definition × Nat) := []
def evidence : List (List Row8) := [
  (table_0_0),
  (table_1_0),
  (table_2_0),
  (table_3_0 ++ table_3_8 ++ table_3_16),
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

theorem frame_2_0 : segment (rows evidence 2) (check g own ph evidence 2) 0 5 = true := by rfl
theorem frame_2_5 : segment (rows evidence 2) (check g own ph evidence 2) 5 3 = true := by rfl
theorem frame_2 : (rows evidence 2).all (check g own ph evidence 2) = true :=
  OgRows.advance frame_2_0 (
    OgRows.advance frame_2_5 (by rfl))

theorem frame_3_0 : segment (rows evidence 3) (check g own ph evidence 3) 0 5 = true := by rfl
theorem frame_3_5 : segment (rows evidence 3) (check g own ph evidence 3) 5 5 = true := by rfl
theorem frame_3_10 : segment (rows evidence 3) (check g own ph evidence 3) 10 5 = true := by rfl
theorem frame_3_15 : segment (rows evidence 3) (check g own ph evidence 3) 15 5 = true := by rfl
theorem frame_3_20 : segment (rows evidence 3) (check g own ph evidence 3) 20 1 = true := by rfl
theorem frame_3 : (rows evidence 3).all (check g own ph evidence 3) = true :=
  OgRows.advance frame_3_0 (
    OgRows.advance frame_3_5 (
    OgRows.advance frame_3_10 (
    OgRows.advance frame_3_15 (
    OgRows.advance frame_3_20 (by rfl)))))

theorem verdict : validate11 g ifc own ph evidence 0 start main_rows result after = true := by
  unfold validate11
  refine both (both (both (both (by rfl) ?_) (by rfl)) (by rfl)) (by rfl)
  refine cut 1 ?_ ?_
  · rfl
  refine cut 1 ?_ ?_
  · rfl
  refine cut 1 ?_ ?_
  · exact both (both (frame (by rfl) frame_2) (by rfl)) (by rfl)
  refine cut 1 ?_ ?_
  · exact both (both (frame (by rfl) frame_3) (by rfl)) (by rfl)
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
end Core0.OgFormatTemp

namespace Core0.OgFormatTempBad
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphCallback GraphHandoff
open OgRows

def code_0 : List Node := [
    (.eval (.call 2 []) .give),
    (.openRegion .block 2),
    (.eval (.call 3 [(.lend (.Via 0 []))]) (.ignore 3)),
    (.declare 1 4),
    (.eval (.call 4 []) (.store (.Owner (1, [])) 5)),
    (.eval (.atom (.move (1, []))) .give),
    (.openRegion .block 7),
    (.declare 1 8),
    (.eval (.call 6 [(.takeExpr (.call 5 [(.lend (.Via 0 []))]))]) (.store (.Owner (1, [])) 9)),
    (.eval (.atom (.move (1, []))) .give),
    (.openRegion .block 11),
    (.declare 3 12),
    (.eval (.atom (.lit (.int (0)))) (.store (.Owner (3, [])) 13)),
    (.declare 0 14),
    (.eval (.call 4 []) (.store (.Owner (0, [])) 15)),
    (.perform (.watch 1 (0, []) []) 16),
    (.declare 2 17),
    (.declare 4 18),
    (.declare 5 19),
    (.eval (.call 0 [(.lend (.Owner (0, [])))]) (.store (.Owner (4, [])) 20)),
    (.eval (.atom (.lit (.int (0)))) (.store (.Owner (5, [])) 21)),
    (.eval (.call 1 [(.lend (.Owner (5, [])))]) (.store (.Owner (2, [])) 22))]

def code_22 : List Node := [
    (.perform (.touch 1) 23),
    (.perform (.inspect (.copyInt (.Owner (2, [])))) 24),
    (.perform (.last 1) 25),
    (.perform (.last 1) 26),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give)]

def table_0_0 : List Row8 := [
    (((1, [(.int false), (.int false)]), []), (([], []), [])),
    (((2, [(.int false), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((3, [(.int false), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((4, [(.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((5, [(.int false), (.int true)]), [((.lOpen .block), [(.retireLocal 1)])]), (([], []), []))]

def table_1_0 : List Row8 := [
    (((6, [(.int false), (.int false)]), []), (([], []), [])),
    (((7, [(.int false), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((8, [(.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((9, [(.int false), (.int true)]), [((.lOpen .block), [(.retireLocal 1)])]), (([], []), []))]

def table_2_0 : List Row8 := [
    (((10, [(.int false), (.unit false), (.int false), (.int false), (.int false), (.int false)]), []), (([], []), [])),
    (((11, [(.int false), (.unit false), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((12, [(.int false), (.unit false), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 3)])]), (([], []), [])),
    (((13, [(.int false), (.unit false), (.int false), (.int true), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 3)])]), (([], []), [])),
    (((14, [(.int false), (.unit false), (.int false), (.int true), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 0), (.retireLocal 3)])]), (([], []), [])),
    (((15, [(.int true), (.unit false), (.int false), (.int true), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 0), (.retireLocal 3)])]), (([], []), [])),
    (((16, [(.int true), (.unit false), (.int false), (.int true), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 0), (.retireLocal 3)])]), (([(1, (.loan (.loc (0, []))))], [(1, [])]), [])),
    (((17, [(.int true), (.unit false), (.int false), (.int true), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 0), (.retireLocal 3)])]), (([(1, (.loan (.loc (0, []))))], [(1, [])]), []))]

def table_2_8 : List Row8 := [
    (((18, [(.int true), (.unit false), (.int false), (.int true), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 2), (.retireLocal 0), (.retireLocal 3)])]), (([(1, (.loan (.loc (0, []))))], [(1, [])]), [])),
    (((19, [(.int true), (.unit false), (.int false), (.int true), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 2), (.retireLocal 0), (.retireLocal 3)])]), (([(1, (.loan (.loc (0, []))))], [(1, [])]), []))]

def table_3_0 : List Row8 := [
    (((27, [(.int false)]), []), (([], []), []))]

def table_4_0 : List Row8 := [
    (((28, []), []), (([], []), []))]

def table_5_0 : List Row8 := [
    (((29, [(.int false)]), []), (([], []), []))]

def table_6_0 : List Row8 := [
    (((30, [(.int true)]), []), (([], []), []))]

def g : Program :=
  OgData.program [((.mk [(.byMut, (.int ()))] (.owned (.int ())) [(.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 1), ((.mk [(.byBorrow, (.int ()))] (.owned (.int ())) [(.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 6), ((.mk [] (.owned (.unit ())) [(.int ()), (.unit ()), (.int ()), (.int ()), (.int ()), (.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 10), ((.mk [(.byMut, (.int ()))] (.owned (.unit ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 27), ((.mk [] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 28), ((.mk [(.byBorrow, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 29), ((.mk [(.byTake, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 30)]
  (code_0 ++ code_22)
  [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none]

def ifc : Iface := fun _ => none
def own (_ : Nat) : Option (Nat × Nat) := none
def ph : List (Core2.Definition × Nat) := []
def evidence : List (List Row8) := [
  (table_0_0),
  (table_1_0),
  (table_2_0 ++ table_2_8),
  (table_3_0),
  (table_4_0),
  (table_5_0),
  (table_6_0)]
def main_rows : List Row8 := [(((0, []), []), (([], []), []))]
def start : Facts := []
def result : Ty := .unit ()
def after : Facts := []

theorem verdict : validate11 g ifc own ph evidence 0 start main_rows result after = false := by
  unfold validate11
  exact left (left (left (right (miss 2 (by rfl)))))
end Core0.OgFormatTempBad

namespace Core0.OgFormatValue
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphCallback GraphHandoff
open OgRows

def code_0 : List Node := [
    (.eval (.call 1 []) .give),
    (.openRegion .block 2),
    (.perform (.inspect (.copyInt (.Via 0 []))) 3),
    (.declare 1 4),
    (.eval (.call 3 [(.takeExpr (.call 2 [(.lend (.Via 0 []))]))]) (.store (.Owner (1, [])) 5)),
    (.eval (.atom (.move (1, []))) .give),
    (.openRegion .block 7),
    (.declare 0 8),
    (.eval (.call 4 []) (.store (.Owner (0, [])) 9)),
    (.declare 1 10),
    (.eval (.atom (.lit (.int (3)))) (.store (.Owner (1, [])) 11)),
    (.declare 2 12),
    (.perform (.inspect (.copyInt (.Owner (0, [])))) 13),
    (.perform (.inspect (.copyInt (.Owner (1, [])))) 14),
    (.eval (.atom (.lit (.int (0)))) (.store (.Owner (2, [])) 15)),
    (.declare 3 16),
    (.eval (.call 4 []) (.store (.Owner (3, [])) 17)),
    (.perform (.inspect (.copyInt (.Owner (2, [])))) 18),
    (.eval (.call 5 [(.lend (.Owner (3, []))), (.takeLiteral (.int (0)))]) (.ignore 19)),
    (.declare 4 20),
    (.declare 5 21),
    (.declare 6 22)]

def code_22 : List Node := [
    (.eval (.call 6 [(.lend (.Owner (1, []))), (.takeLiteral (.int (1)))]) (.store (.Owner (5, [])) 23)),
    (.perform (.inspect (.copyInt (.Owner (0, [])))) 24),
    (.eval (.atom (.lit (.int (0)))) (.store (.Owner (6, [])) 25)),
    (.eval (.call 0 [(.lend (.Owner (6, [])))]) (.store (.Owner (4, [])) 26)),
    (.eval (.call 4 []) (.store (.Owner (0, [])) 27)),
    (.perform (.inspect (.copyInt (.Owner (4, [])))) 28),
    (.eval (.call 2 [(.lend (.Owner (3, [])))]) (.ignore 29)),
    (.perform (.inspect (.copyInt (.Owner (2, [])))) 30),
    (.perform (.inspect (.copyInt (.Owner (0, [])))) 31),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0)))) .give)]

def table_0_0 : List Row8 := [
    (((1, [(.int false), (.int false)]), []), (([], []), [])),
    (((2, [(.int false), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((3, [(.int false), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((4, [(.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((5, [(.int false), (.int true)]), [((.lOpen .block), [(.retireLocal 1)])]), (([], []), []))]

def table_1_0 : List Row8 := [
    (((6, [(.int false), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false)]), []), (([], []), [])),
    (((7, [(.int false), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((8, [(.int false), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((9, [(.int true), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((10, [(.int true), (.int false), (.int false), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((11, [(.int true), (.int true), (.int false), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((12, [(.int true), (.int true), (.int false), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((13, [(.int true), (.int true), (.int false), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), []))]

def table_1_8 : List Row8 := [
    (((14, [(.int true), (.int true), (.int false), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((15, [(.int true), (.int true), (.int true), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((16, [(.int true), (.int true), (.int true), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((17, [(.int true), (.int true), (.int true), (.int true), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((18, [(.int true), (.int true), (.int true), (.int true), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((19, [(.int true), (.int true), (.int true), (.int true), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((20, [(.int true), (.int true), (.int true), (.int true), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((21, [(.int true), (.int true), (.int true), (.int true), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), []))]

def table_1_16 : List Row8 := [
    (((22, [(.int true), (.int true), (.int true), (.int true), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 6), (.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((23, [(.int true), (.int true), (.int true), (.int true), (.int false), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 6), (.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((24, [(.int true), (.int true), (.int true), (.int true), (.int false), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 6), (.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((25, [(.int true), (.int true), (.int true), (.int true), (.int false), (.int true), (.int true)]), [((.lOpen .block), [(.retireLocal 6), (.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((26, [(.int true), (.int true), (.int true), (.int true), (.int true), (.int true), (.int true)]), [((.lOpen .block), [(.retireLocal 6), (.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((27, [(.int true), (.int true), (.int true), (.int true), (.int true), (.int true), (.int true)]), [((.lOpen .block), [(.retireLocal 6), (.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((28, [(.int true), (.int true), (.int true), (.int true), (.int true), (.int true), (.int true)]), [((.lOpen .block), [(.retireLocal 6), (.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((29, [(.int true), (.int true), (.int true), (.int true), (.int true), (.int true), (.int true)]), [((.lOpen .block), [(.retireLocal 6), (.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), []))]

def table_1_24 : List Row8 := [
    (((30, [(.int true), (.int true), (.int true), (.int true), (.int true), (.int true), (.int true)]), [((.lOpen .block), [(.retireLocal 6), (.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((31, [(.int true), (.int true), (.int true), (.int true), (.int true), (.int true), (.int true)]), [((.lOpen .block), [(.retireLocal 6), (.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), []))]

def table_2_0 : List Row8 := [
    (((32, [(.int false)]), []), (([], []), []))]

def table_3_0 : List Row8 := [
    (((33, [(.int true)]), []), (([], []), []))]

def table_4_0 : List Row8 := [
    (((34, []), []), (([], []), []))]

def table_5_0 : List Row8 := [
    (((35, [(.int false), (.int true)]), []), (([], []), []))]

def table_6_0 : List Row8 := [
    (((36, [(.int false), (.int true)]), []), (([], []), []))]

def g : Program :=
  OgData.program [((.mk [(.byBorrow, (.int ()))] (.owned (.int ())) [(.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 1), ((.mk [] (.owned (.unit ())) [(.int ()), (.int ()), (.int ()), (.int ()), (.int ()), (.int ()), (.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 6), ((.mk [(.byBorrow, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 32), ((.mk [(.byTake, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 33), ((.mk [] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 34), ((.mk [(.byMut, (.int ())), (.byTake, (.int ()))] (.owned (.unit ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 35), ((.mk [(.byBorrow, (.int ())), (.byTake, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 36)]
  (code_0 ++ code_22)
  [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none]

def ifc : Iface := fun _ => none
def own (_ : Nat) : Option (Nat × Nat) := none
def ph : List (Core2.Definition × Nat) := []
def evidence : List (List Row8) := [
  (table_0_0),
  (table_1_0 ++ table_1_8 ++ table_1_16 ++ table_1_24),
  (table_2_0),
  (table_3_0),
  (table_4_0),
  (table_5_0),
  (table_6_0)]
def main_rows : List Row8 := [(((0, []), []), (([], []), []))]
def start : Facts := []
def result : Ty := .unit ()
def after : Facts := []

theorem frame_1_0 : segment (rows evidence 1) (check g own ph evidence 1) 0 5 = true := by rfl
theorem frame_1_5 : segment (rows evidence 1) (check g own ph evidence 1) 5 5 = true := by rfl
theorem frame_1_10 : segment (rows evidence 1) (check g own ph evidence 1) 10 5 = true := by rfl
theorem frame_1_15 : segment (rows evidence 1) (check g own ph evidence 1) 15 5 = true := by rfl
theorem frame_1_20 : segment (rows evidence 1) (check g own ph evidence 1) 20 5 = true := by rfl
theorem frame_1_25 : segment (rows evidence 1) (check g own ph evidence 1) 25 1 = true := by rfl
theorem frame_1 : (rows evidence 1).all (check g own ph evidence 1) = true :=
  OgRows.advance frame_1_0 (
    OgRows.advance frame_1_5 (
    OgRows.advance frame_1_10 (
    OgRows.advance frame_1_15 (
    OgRows.advance frame_1_20 (
    OgRows.advance frame_1_25 (by rfl))))))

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
  refine cut 1 ?_ ?_
  · rfl
  refine cut 1 ?_ ?_
  · rfl
  refine cut 1 ?_ ?_
  · rfl
  rfl
end Core0.OgFormatValue

namespace Core0.OgFormatValueBad
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphCallback GraphHandoff
open OgRows

def code_0 : List Node := [
    (.eval (.call 0 []) .give),
    (.openRegion .block 2),
    (.declare 3 3),
    (.eval (.atom (.lit (.int (0)))) (.store (.Owner (3, [])) 4)),
    (.declare 0 5),
    (.eval (.call 1 []) (.store (.Owner (0, [])) 6)),
    (.perform (.watch 1 (0, []) []) 7),
    (.eval (.call 1 []) (.store (.Owner (0, [])) 8)),
    (.declare 2 9),
    (.perform (.touch 1) 10),
    (.eval (.atom (.lit (.int (0)))) (.store (.Owner (2, [])) 11)),
    (.perform (.last 1) 12),
    (.perform (.inspect (.copyInt (.Owner (2, [])))) 13),
    (.perform (.last 1) 14),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0)))) .give)]

def table_0_0 : List Row8 := [
    (((1, [(.int false), (.unit false), (.int false), (.int false)]), []), (([], []), [])),
    (((2, [(.int false), (.unit false), (.int false), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((3, [(.int false), (.unit false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 3)])]), (([], []), [])),
    (((4, [(.int false), (.unit false), (.int false), (.int true)]), [((.lOpen .block), [(.retireLocal 3)])]), (([], []), [])),
    (((5, [(.int false), (.unit false), (.int false), (.int true)]), [((.lOpen .block), [(.retireLocal 0), (.retireLocal 3)])]), (([], []), [])),
    (((6, [(.int true), (.unit false), (.int false), (.int true)]), [((.lOpen .block), [(.retireLocal 0), (.retireLocal 3)])]), (([], []), [])),
    (((7, [(.int true), (.unit false), (.int false), (.int true)]), [((.lOpen .block), [(.retireLocal 0), (.retireLocal 3)])]), (([(1, (.loan (.loc (0, []))))], [(1, [])]), []))]

def table_1_0 : List Row8 := [
    (((15, []), []), (([], []), []))]

def g : Program :=
  OgData.program [((.mk [] (.owned (.unit ())) [(.int ()), (.unit ()), (.int ()), (.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 1), ((.mk [] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 15)]
  (code_0)
  [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none]

def ifc : Iface := fun _ => none
def own (_ : Nat) : Option (Nat × Nat) := none
def ph : List (Core2.Definition × Nat) := []
def evidence : List (List Row8) := [
  (table_0_0),
  (table_1_0)]
def main_rows : List Row8 := [(((0, []), []), (([], []), []))]
def start : Facts := []
def result : Ty := .unit ()
def after : Facts := []

theorem verdict : validate11 g ifc own ph evidence 0 start main_rows result after = false := by
  unfold validate11
  exact left (left (left (right (miss 0 (by rfl)))))
end Core0.OgFormatValueBad

namespace Core0.OgFrozenPush
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphCallback GraphHandoff
open OgRows

def code_0 : List Node := [
    (.eval (.call 4 []) .give),
    (.openRegion .block 2),
    (.declare 3 3),
    (.eval (.atom (.lit (.int (0)))) (.store (.Owner (3, [])) 4)),
    (.declare 1 5),
    (.eval (.call 5 []) (.store (.Owner (1, [])) 6)),
    (.openRegion (.iter 6 6) 7),
    (.eval (.call 6 [(.lend (.Via 0 []))]) (.test 8 15)),
    (.openRegion .block 9),
    (.declare 4 10),
    (.eval (.atom (.lit (.int (0)))) (.store (.Owner (4, [])) 11)),
    (.eval (.atom (.copyInt (.Owner (3, [])))) (.store (.Owner (4, [])) 12)),
    (.eval (.call 7 [(.lend (.Owner (1, []))), (.takeMove (4, []))]) (.ignore 13)),
    (.fallTo 14),
    (.continueLoop),
    (.fallTo 16),
    (.eval (.atom (.move (1, []))) .give),
    (.openRegion .block 18),
    (.declare 3 19),
    (.eval (.atom (.lit (.record (.int (0)) (.int (0))))) (.store (.Owner (3, [])) 20)),
    (.declare 1 21),
    (.eval (.call 5 []) (.store (.Owner (1, [])) 22))]

def code_22 : List Node := [
    (.openRegion (.iter 22 22) 23),
    (.eval (.call 6 [(.lend (.Via 0 []))]) (.test 24 31)),
    (.openRegion .block 25),
    (.declare 4 26),
    (.eval (.atom (.lit (.int (0)))) (.store (.Owner (4, [])) 27)),
    (.eval (.atom (.copyInt (.Owner (3, [.Snd])))) (.store (.Owner (4, [])) 28)),
    (.eval (.call 7 [(.lend (.Owner (1, []))), (.takeMove (4, []))]) (.ignore 29)),
    (.fallTo 30),
    (.continueLoop),
    (.fallTo 32),
    (.eval (.atom (.move (1, []))) .give),
    (.openRegion .block 34),
    (.declare 2 35),
    (.eval (.atom (.lit (.int (0)))) (.store (.Owner (2, [])) 36)),
    (.declare 1 37),
    (.eval (.call 5 []) (.store (.Owner (1, [])) 38)),
    (.declare 3 39),
    (.eval (.atom (.lit (.int (0)))) (.store (.Owner (3, [])) 40)),
    (.eval (.atom (.copyInt (.Owner (2, [])))) (.store (.Owner (3, [])) 41)),
    (.eval (.call 7 [(.lend (.Owner (1, []))), (.takeMove (3, []))]) (.ignore 42)),
    (.eval (.atom (.move (1, []))) .give),
    (.openRegion .block 44)]

def code_44 : List Node := [
    (.declare 2 45),
    (.eval (.call 0 [(.lend (.Via 0 []))]) (.store (.Owner (2, [])) 46)),
    (.declare 3 47),
    (.eval (.call 1 [(.lend (.Via 1 []))]) (.store (.Owner (3, [])) 48)),
    (.declare 4 49),
    (.eval (.call 2 [(.lend (.Via 0 []))]) (.store (.Owner (4, [])) 50)),
    (.declare 5 51),
    (.eval (.call 9 [(.takeExpr (.call 8 [(.takeExpr (.call 8 [(.takeExpr (.call 6 [(.lend (.Owner (2, [])))])), (.takeExpr (.call 6 [(.lend (.Owner (3, [])))]))])), (.takeExpr (.call 6 [(.lend (.Owner (4, [])))]))]))]) (.store (.Owner (5, [])) 52)),
    (.eval (.atom (.move (5, []))) .give),
    (.openRegion .block 54),
    (.declare 0 55),
    (.eval (.call 5 []) (.store (.Owner (0, [])) 56)),
    (.eval (.call 7 [(.lend (.Owner (0, []))), (.takeLiteral (.int (1)))]) (.ignore 57)),
    (.eval (.call 7 [(.lend (.Owner (0, []))), (.takeLiteral (.int (2)))]) (.ignore 58)),
    (.declare 1 59),
    (.eval (.call 5 []) (.store (.Owner (1, [])) 60)),
    (.declare 2 61),
    (.eval (.atom (.lit (.record (.int (1)) (.int (4))))) (.store (.Owner (2, [])) 62)),
    (.declare 4 63),
    (.eval (.atom (.lit (.record (.int (0)) (.int (0))))) (.store (.Owner (4, [])) 64)),
    (.eval (.atom (.copyInt (.Owner (2, [.Fst])))) (.store (.Owner (4, [.Fst])) 65)),
    (.eval (.atom (.copyInt (.Owner (2, [.Snd])))) (.store (.Owner (4, [.Snd])) 66))]

def code_66 : List Node := [
    (.eval (.call 10 [(.lend (.Owner (1, []))), (.takeMove (4, []))]) (.ignore 67)),
    (.declare 3 68),
    (.eval (.call 3 [(.lend (.Owner (0, []))), (.lend (.Owner (1, [])))]) (.store (.Owner (3, [])) 69)),
    (.perform (.inspect (.copyInt (.Owner (3, [])))) 70),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give)]

def table_0_0 : List Row8 := [
    (((1, [(.int false), (.int false), (.unit false), (.int false), (.int false)]), []), (([], []), [])),
    (((2, [(.int false), (.int false), (.unit false), (.int false), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((3, [(.int false), (.int false), (.unit false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 3)])]), (([], []), [])),
    (((4, [(.int false), (.int false), (.unit false), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 3)])]), (([], []), [])),
    (((5, [(.int false), (.int false), (.unit false), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 3)])]), (([], []), [])),
    (((6, [(.int false), (.int true), (.unit false), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 3)])]), (([], []), [])),
    (((7, [(.int false), (.int true), (.unit false), (.int true), (.int false)]), [((.lOpen (.iter 6 6)), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 3)])]), (([], []), [])),
    (((8, [(.int false), (.int true), (.unit false), (.int true), (.int false)]), [((.lOpen (.iter 6 6)), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 3)])]), (([], []), []))]

def table_0_8 : List Row8 := [
    (((15, [(.int false), (.int true), (.unit false), (.int true), (.int false)]), [((.lOpen (.iter 6 6)), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 3)])]), (([], []), [])),
    (((9, [(.int false), (.int true), (.unit false), (.int true), (.int false)]), [((.lOpen .block), []), ((.lOpen (.iter 6 6)), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 3)])]), (([], []), [])),
    (((16, [(.int false), (.int true), (.unit false), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 3)])]), (([], []), [])),
    (((10, [(.int false), (.int true), (.unit false), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 4)]), ((.lOpen (.iter 6 6)), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 3)])]), (([], []), [])),
    (((11, [(.int false), (.int true), (.unit false), (.int true), (.int true)]), [((.lOpen .block), [(.retireLocal 4)]), ((.lOpen (.iter 6 6)), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 3)])]), (([], []), [])),
    (((12, [(.int false), (.int true), (.unit false), (.int true), (.int true)]), [((.lOpen .block), [(.retireLocal 4)]), ((.lOpen (.iter 6 6)), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 3)])]), (([], []), [])),
    (((13, [(.int false), (.int true), (.unit false), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 4)]), ((.lOpen (.iter 6 6)), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 3)])]), (([], []), [])),
    (((14, [(.int false), (.int true), (.unit false), (.int true), (.int false)]), [((.lOpen (.iter 6 6)), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 3)])]), (([], []), []))]

def table_1_0 : List Row8 := [
    (((17, [(.int false), (.int false), (.unit false), (.record (.int false) (.int false)), (.int false)]), []), (([], []), [])),
    (((18, [(.int false), (.int false), (.unit false), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((19, [(.int false), (.int false), (.unit false), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 3)])]), (([], []), [])),
    (((20, [(.int false), (.int false), (.unit false), (.record (.int true) (.int true)), (.int false)]), [((.lOpen .block), [(.retireLocal 3)])]), (([], []), [])),
    (((21, [(.int false), (.int false), (.unit false), (.record (.int true) (.int true)), (.int false)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 3)])]), (([], []), [])),
    (((22, [(.int false), (.int true), (.unit false), (.record (.int true) (.int true)), (.int false)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 3)])]), (([], []), [])),
    (((23, [(.int false), (.int true), (.unit false), (.record (.int true) (.int true)), (.int false)]), [((.lOpen (.iter 22 22)), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 3)])]), (([], []), [])),
    (((24, [(.int false), (.int true), (.unit false), (.record (.int true) (.int true)), (.int false)]), [((.lOpen (.iter 22 22)), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 3)])]), (([], []), []))]

def table_1_8 : List Row8 := [
    (((31, [(.int false), (.int true), (.unit false), (.record (.int true) (.int true)), (.int false)]), [((.lOpen (.iter 22 22)), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 3)])]), (([], []), [])),
    (((25, [(.int false), (.int true), (.unit false), (.record (.int true) (.int true)), (.int false)]), [((.lOpen .block), []), ((.lOpen (.iter 22 22)), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 3)])]), (([], []), [])),
    (((32, [(.int false), (.int true), (.unit false), (.record (.int true) (.int true)), (.int false)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 3)])]), (([], []), [])),
    (((26, [(.int false), (.int true), (.unit false), (.record (.int true) (.int true)), (.int false)]), [((.lOpen .block), [(.retireLocal 4)]), ((.lOpen (.iter 22 22)), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 3)])]), (([], []), [])),
    (((27, [(.int false), (.int true), (.unit false), (.record (.int true) (.int true)), (.int true)]), [((.lOpen .block), [(.retireLocal 4)]), ((.lOpen (.iter 22 22)), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 3)])]), (([], []), [])),
    (((28, [(.int false), (.int true), (.unit false), (.record (.int true) (.int true)), (.int true)]), [((.lOpen .block), [(.retireLocal 4)]), ((.lOpen (.iter 22 22)), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 3)])]), (([], []), [])),
    (((29, [(.int false), (.int true), (.unit false), (.record (.int true) (.int true)), (.int false)]), [((.lOpen .block), [(.retireLocal 4)]), ((.lOpen (.iter 22 22)), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 3)])]), (([], []), [])),
    (((30, [(.int false), (.int true), (.unit false), (.record (.int true) (.int true)), (.int false)]), [((.lOpen (.iter 22 22)), []), ((.lOpen .block), [(.retireLocal 1), (.retireLocal 3)])]), (([], []), []))]

def table_2_0 : List Row8 := [
    (((33, [(.int false), (.int false), (.int false), (.int false)]), []), (([], []), [])),
    (((34, [(.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((35, [(.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((36, [(.int false), (.int false), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((37, [(.int false), (.int false), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 2)])]), (([], []), [])),
    (((38, [(.int false), (.int true), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 2)])]), (([], []), [])),
    (((39, [(.int false), (.int true), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 1), (.retireLocal 2)])]), (([], []), [])),
    (((40, [(.int false), (.int true), (.int true), (.int true)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 1), (.retireLocal 2)])]), (([], []), []))]

def table_2_8 : List Row8 := [
    (((41, [(.int false), (.int true), (.int true), (.int true)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 1), (.retireLocal 2)])]), (([], []), [])),
    (((42, [(.int false), (.int true), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 1), (.retireLocal 2)])]), (([], []), []))]

def table_3_0 : List Row8 := [
    (((43, [(.int false), (.int false), (.int false), (.int false), (.int false), (.int false)]), []), (([], []), [])),
    (((44, [(.int false), (.int false), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((45, [(.int false), (.int false), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((46, [(.int false), (.int false), (.int true), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((47, [(.int false), (.int false), (.int true), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2)])]), (([], []), [])),
    (((48, [(.int false), (.int false), (.int true), (.int true), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2)])]), (([], []), [])),
    (((49, [(.int false), (.int false), (.int true), (.int true), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3), (.retireLocal 2)])]), (([], []), [])),
    (((50, [(.int false), (.int false), (.int true), (.int true), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3), (.retireLocal 2)])]), (([], []), []))]

def table_3_8 : List Row8 := [
    (((51, [(.int false), (.int false), (.int true), (.int true), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 2)])]), (([], []), [])),
    (((52, [(.int false), (.int false), (.int true), (.int true), (.int true), (.int true)]), [((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 2)])]), (([], []), []))]

def table_4_0 : List Row8 := [
    (((53, [(.int false), (.int false), (.record (.int false) (.int false)), (.int false), (.record (.int false) (.int false))]), []), (([], []), [])),
    (((54, [(.int false), (.int false), (.record (.int false) (.int false)), (.int false), (.record (.int false) (.int false))]), [((.lOpen .block), [])]), (([], []), [])),
    (((55, [(.int false), (.int false), (.record (.int false) (.int false)), (.int false), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((56, [(.int true), (.int false), (.record (.int false) (.int false)), (.int false), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((57, [(.int true), (.int false), (.record (.int false) (.int false)), (.int false), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((58, [(.int true), (.int false), (.record (.int false) (.int false)), (.int false), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((59, [(.int true), (.int false), (.record (.int false) (.int false)), (.int false), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((60, [(.int true), (.int true), (.record (.int false) (.int false)), (.int false), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), []))]

def table_4_8 : List Row8 := [
    (((61, [(.int true), (.int true), (.record (.int false) (.int false)), (.int false), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((62, [(.int true), (.int true), (.record (.int true) (.int true)), (.int false), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((63, [(.int true), (.int true), (.record (.int true) (.int true)), (.int false), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((64, [(.int true), (.int true), (.record (.int true) (.int true)), (.int false), (.record (.int true) (.int true))]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((65, [(.int true), (.int true), (.record (.int true) (.int true)), (.int false), (.record (.int true) (.int true))]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((66, [(.int true), (.int true), (.record (.int true) (.int true)), (.int false), (.record (.int true) (.int true))]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((67, [(.int true), (.int true), (.record (.int true) (.int true)), (.int false), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((68, [(.int true), (.int true), (.record (.int true) (.int true)), (.int false), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 4), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), []))]

def table_4_16 : List Row8 := [
    (((69, [(.int true), (.int true), (.record (.int true) (.int true)), (.int true), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 4), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((70, [(.int true), (.int true), (.record (.int true) (.int true)), (.int true), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 4), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), []))]

def table_5_0 : List Row8 := [
    (((71, []), []), (([], []), []))]

def table_6_0 : List Row8 := [
    (((72, [(.int false)]), []), (([], []), []))]

def table_7_0 : List Row8 := [
    (((73, [(.int false), (.int true)]), []), (([], []), []))]

def table_8_0 : List Row8 := [
    (((74, [(.int true), (.int true)]), []), (([], []), []))]

def table_9_0 : List Row8 := [
    (((75, [(.int true)]), []), (([], []), []))]

def table_10_0 : List Row8 := [
    (((76, [(.int false), (.record (.int true) (.int true))]), []), (([], []), []))]

def g : Program :=
  OgData.program [((.mk [(.byBorrow, (.int ()))] (.owned (.int ())) [(.int ()), (.unit ()), (.int ()), (.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 1), ((.mk [(.byBorrow, (.int ()))] (.owned (.int ())) [(.int ()), (.unit ()), (.record (.int ()) (.int ())), (.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 17), ((.mk [(.byBorrow, (.int ()))] (.owned (.int ())) [(.int ()), (.int ()), (.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 33), ((.mk [(.byBorrow, (.int ())), (.byBorrow, (.int ()))] (.owned (.int ())) [(.int ()), (.int ()), (.int ()), (.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 43), ((.mk [] (.owned (.unit ())) [(.int ()), (.int ()), (.record (.int ()) (.int ())), (.int ()), (.record (.int ()) (.int ()))] .skip (.returnOwned (.atom (.lit (.unit ()))))), 53), ((.mk [] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 71), ((.mk [(.byBorrow, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 72), ((.mk [(.byMut, (.int ())), (.byTake, (.int ()))] (.owned (.unit ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 73), ((.mk [(.byTake, (.int ())), (.byTake, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 74), ((.mk [(.byTake, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 75), ((.mk [(.byMut, (.int ())), (.byTake, (.record (.int ()) (.int ())))] (.owned (.unit ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 76)]
  (code_0 ++ code_22 ++ code_44 ++ code_66)
  [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none]

def ifc : Iface := fun _ => none
def own (_ : Nat) : Option (Nat × Nat) := none
def ph : List (Core2.Definition × Nat) := []
def evidence : List (List Row8) := [
  (table_0_0 ++ table_0_8),
  (table_1_0 ++ table_1_8),
  (table_2_0 ++ table_2_8),
  (table_3_0 ++ table_3_8),
  (table_4_0 ++ table_4_8 ++ table_4_16),
  (table_5_0),
  (table_6_0),
  (table_7_0),
  (table_8_0),
  (table_9_0),
  (table_10_0)]
def main_rows : List Row8 := [(((0, []), []), (([], []), []))]
def start : Facts := []
def result : Ty := .unit ()
def after : Facts := []

theorem frame_0_0 : segment (rows evidence 0) (check g own ph evidence 0) 0 5 = true := by rfl
theorem frame_0_5 : segment (rows evidence 0) (check g own ph evidence 0) 5 5 = true := by rfl
theorem frame_0_10 : segment (rows evidence 0) (check g own ph evidence 0) 10 5 = true := by rfl
theorem frame_0_15 : segment (rows evidence 0) (check g own ph evidence 0) 15 1 = true := by rfl
theorem frame_0 : (rows evidence 0).all (check g own ph evidence 0) = true :=
  OgRows.advance frame_0_0 (
    OgRows.advance frame_0_5 (
    OgRows.advance frame_0_10 (
    OgRows.advance frame_0_15 (by rfl))))

theorem frame_1_0 : segment (rows evidence 1) (check g own ph evidence 1) 0 5 = true := by rfl
theorem frame_1_5 : segment (rows evidence 1) (check g own ph evidence 1) 5 5 = true := by rfl
theorem frame_1_10 : segment (rows evidence 1) (check g own ph evidence 1) 10 5 = true := by rfl
theorem frame_1_15 : segment (rows evidence 1) (check g own ph evidence 1) 15 1 = true := by rfl
theorem frame_1 : (rows evidence 1).all (check g own ph evidence 1) = true :=
  OgRows.advance frame_1_0 (
    OgRows.advance frame_1_5 (
    OgRows.advance frame_1_10 (
    OgRows.advance frame_1_15 (by rfl))))

theorem frame_2_0 : segment (rows evidence 2) (check g own ph evidence 2) 0 5 = true := by rfl
theorem frame_2_5 : segment (rows evidence 2) (check g own ph evidence 2) 5 5 = true := by rfl
theorem frame_2 : (rows evidence 2).all (check g own ph evidence 2) = true :=
  OgRows.advance frame_2_0 (
    OgRows.advance frame_2_5 (by rfl))

theorem frame_3_0 : segment (rows evidence 3) (check g own ph evidence 3) 0 5 = true := by rfl
theorem frame_3_5 : segment (rows evidence 3) (check g own ph evidence 3) 5 5 = true := by rfl
theorem frame_3 : (rows evidence 3).all (check g own ph evidence 3) = true :=
  OgRows.advance frame_3_0 (
    OgRows.advance frame_3_5 (by rfl))

theorem frame_4_0 : segment (rows evidence 4) (check g own ph evidence 4) 0 5 = true := by rfl
theorem frame_4_5 : segment (rows evidence 4) (check g own ph evidence 4) 5 5 = true := by rfl
theorem frame_4_10 : segment (rows evidence 4) (check g own ph evidence 4) 10 5 = true := by rfl
theorem frame_4_15 : segment (rows evidence 4) (check g own ph evidence 4) 15 3 = true := by rfl
theorem frame_4 : (rows evidence 4).all (check g own ph evidence 4) = true :=
  OgRows.advance frame_4_0 (
    OgRows.advance frame_4_5 (
    OgRows.advance frame_4_10 (
    OgRows.advance frame_4_15 (by rfl))))

theorem function_0 :
    (((List.zip g.functions evidence).drop 0).take 1).all (OgRows.valid g ifc own ph) = true := by
  exact both (both (frame (by rfl) frame_0) (by rfl)) (by rfl)

theorem function_1 :
    (((List.zip g.functions evidence).drop 1).take 1).all (OgRows.valid g ifc own ph) = true := by
  exact both (both (frame (by rfl) frame_1) (by rfl)) (by rfl)

theorem function_2 :
    (((List.zip g.functions evidence).drop 2).take 1).all (OgRows.valid g ifc own ph) = true := by
  exact both (both (frame (by rfl) frame_2) (by rfl)) (by rfl)

theorem function_3 :
    (((List.zip g.functions evidence).drop 3).take 1).all (OgRows.valid g ifc own ph) = true := by
  exact both (both (frame (by rfl) frame_3) (by rfl)) (by rfl)

theorem function_4 :
    (((List.zip g.functions evidence).drop 4).take 1).all (OgRows.valid g ifc own ph) = true := by
  exact both (both (frame (by rfl) frame_4) (by rfl)) (by rfl)

theorem function_5 :
    (((List.zip g.functions evidence).drop 5).take 1).all (OgRows.valid g ifc own ph) = true := by
  rfl

theorem function_6 :
    (((List.zip g.functions evidence).drop 6).take 1).all (OgRows.valid g ifc own ph) = true := by
  rfl

theorem function_7 :
    (((List.zip g.functions evidence).drop 7).take 1).all (OgRows.valid g ifc own ph) = true := by
  rfl

theorem function_8 :
    (((List.zip g.functions evidence).drop 8).take 1).all (OgRows.valid g ifc own ph) = true := by
  rfl

theorem function_9 :
    (((List.zip g.functions evidence).drop 9).take 1).all (OgRows.valid g ifc own ph) = true := by
  rfl

theorem function_10 :
    (((List.zip g.functions evidence).drop 10).take 1).all (OgRows.valid g ifc own ph) = true := by
  rfl

theorem verdict : validate11 g ifc own ph evidence 0 start main_rows result after = true := by
  unfold validate11
  refine both (both (both (both (by rfl) ?_) (by rfl)) (by rfl)) (by rfl)
  exact nextFrame function_0 (
    nextFrame function_1 (
    nextFrame function_2 (
    nextFrame function_3 (
    nextFrame function_4 (
    nextFrame function_5 (
    nextFrame function_6 (
    nextFrame function_7 (
    nextFrame function_8 (
    nextFrame function_9 (
    nextFrame function_10 (
    by rfl)))))))))))
end Core0.OgFrozenPush

namespace Core0.OgFrozenPushBad
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphCallback GraphHandoff
open OgRows

def code_0 : List Node := [
    (.eval (.call 0 []) .give),
    (.openRegion .block 2),
    (.declare 2 3),
    (.eval (.atom (.lit (.int (0)))) (.store (.Owner (2, [])) 4)),
    (.declare 0 5),
    (.eval (.call 1 []) (.store (.Owner (0, [])) 6)),
    (.eval (.call 2 [(.lend (.Owner (0, []))), (.takeLiteral (.int (1)))]) (.ignore 7)),
    (.perform (.watch 2 (0, []) []) 8),
    (.openRegion (.iter 8 8) 9),
    (.perform (.touch 2) 10),
    (.eval (.call 3 [(.lend (.Owner (0, [])))]) (.test 11 18)),
    (.openRegion .block 12),
    (.declare 3 13),
    (.eval (.atom (.lit (.int (0)))) (.store (.Owner (3, [])) 14)),
    (.eval (.atom (.copyInt (.Owner (2, [])))) (.store (.Owner (3, [])) 15)),
    (.eval (.call 2 [(.lend (.Owner (0, []))), (.takeMove (3, []))]) (.ignore 16)),
    (.fallTo 17),
    (.continueLoop),
    (.perform (.last 2) 19),
    (.fallTo 20),
    (.eval (.call 3 [(.lend (.Owner (0, [])))]) (.ignore 21)),
    (.eval (.atom (.lit (.unit ()))) .give)]

def code_22 : List Node := [
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0)))) .give)]

def table_0_0 : List Row8 := [
    (((1, [(.int false), (.unit false), (.int false), (.int false)]), []), (([], []), [])),
    (((2, [(.int false), (.unit false), (.int false), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((3, [(.int false), (.unit false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((4, [(.int false), (.unit false), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((5, [(.int false), (.unit false), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 0), (.retireLocal 2)])]), (([], []), [])),
    (((6, [(.int true), (.unit false), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 0), (.retireLocal 2)])]), (([], []), [])),
    (((7, [(.int true), (.unit false), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 0), (.retireLocal 2)])]), (([], []), [])),
    (((8, [(.int true), (.unit false), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 0), (.retireLocal 2)])]), (([(2, (.loan (.loc (0, []))))], [(2, [])]), []))]

def table_0_8 : List Row8 := [
    (((9, [(.int true), (.unit false), (.int true), (.int false)]), [((.lOpen (.iter 8 8)), []), ((.lOpen .block), [(.retireLocal 0), (.retireLocal 2)])]), (([(2, (.loan (.loc (0, []))))], [(2, [])]), [])),
    (((10, [(.int true), (.unit false), (.int true), (.int false)]), [((.lOpen (.iter 8 8)), []), ((.lOpen .block), [(.retireLocal 0), (.retireLocal 2)])]), (([(2, (.loan (.loc (0, []))))], [(2, [])]), [])),
    (((11, [(.int true), (.unit false), (.int true), (.int false)]), [((.lOpen (.iter 8 8)), []), ((.lOpen .block), [(.retireLocal 0), (.retireLocal 2)])]), (([(2, (.loan (.loc (0, []))))], [(2, [])]), [])),
    (((18, [(.int true), (.unit false), (.int true), (.int false)]), [((.lOpen (.iter 8 8)), []), ((.lOpen .block), [(.retireLocal 0), (.retireLocal 2)])]), (([(2, (.loan (.loc (0, []))))], [(2, [])]), [])),
    (((12, [(.int true), (.unit false), (.int true), (.int false)]), [((.lOpen .block), []), ((.lOpen (.iter 8 8)), []), ((.lOpen .block), [(.retireLocal 0), (.retireLocal 2)])]), (([(2, (.loan (.loc (0, []))))], [(2, [])]), [])),
    (((19, [(.int true), (.unit false), (.int true), (.int false)]), [((.lOpen (.iter 8 8)), []), ((.lOpen .block), [(.retireLocal 0), (.retireLocal 2)])]), (([], []), [])),
    (((13, [(.int true), (.unit false), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 3)]), ((.lOpen (.iter 8 8)), []), ((.lOpen .block), [(.retireLocal 0), (.retireLocal 2)])]), (([(2, (.loan (.loc (0, []))))], [(2, [])]), [])),
    (((20, [(.int true), (.unit false), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 0), (.retireLocal 2)])]), (([], []), []))]

def table_0_16 : List Row8 := [
    (((14, [(.int true), (.unit false), (.int true), (.int true)]), [((.lOpen .block), [(.retireLocal 3)]), ((.lOpen (.iter 8 8)), []), ((.lOpen .block), [(.retireLocal 0), (.retireLocal 2)])]), (([(2, (.loan (.loc (0, []))))], [(2, [])]), [])),
    (((21, [(.int true), (.unit false), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 0), (.retireLocal 2)])]), (([], []), [])),
    (((15, [(.int true), (.unit false), (.int true), (.int true)]), [((.lOpen .block), [(.retireLocal 3)]), ((.lOpen (.iter 8 8)), []), ((.lOpen .block), [(.retireLocal 0), (.retireLocal 2)])]), (([(2, (.loan (.loc (0, []))))], [(2, [])]), []))]

def table_1_0 : List Row8 := [
    (((22, []), []), (([], []), []))]

def table_2_0 : List Row8 := [
    (((23, [(.int false), (.int true)]), []), (([], []), []))]

def table_3_0 : List Row8 := [
    (((24, [(.int false)]), []), (([], []), []))]

def g : Program :=
  OgData.program [((.mk [] (.owned (.unit ())) [(.int ()), (.unit ()), (.int ()), (.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 1), ((.mk [] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 22), ((.mk [(.byMut, (.int ())), (.byTake, (.int ()))] (.owned (.unit ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 23), ((.mk [(.byBorrow, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 24)]
  (code_0 ++ code_22)
  [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none]

def ifc : Iface := fun _ => none
def own (_ : Nat) : Option (Nat × Nat) := none
def ph : List (Core2.Definition × Nat) := []
def evidence : List (List Row8) := [
  (table_0_0 ++ table_0_8 ++ table_0_16),
  (table_1_0),
  (table_2_0),
  (table_3_0)]
def main_rows : List Row8 := [(((0, []), []), (([], []), []))]
def start : Facts := []
def result : Ty := .unit ()
def after : Facts := []

theorem verdict : validate11 g ifc own ph evidence 0 start main_rows result after = false := by
  unfold validate11
  exact left (left (left (right (miss 0 (by rfl)))))
end Core0.OgFrozenPushBad
