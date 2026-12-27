import Pilot.BackfillOgFrames

set_option autoImplicit false
set_option maxHeartbeats 12000000
set_option maxRecDepth 8192

namespace Core0.OgFrozenSlots
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphCallback GraphHandoff
open OgRows

def code_0 : List Node := [
    (.eval (.call 2 []) .give),
    (.openRegion .block 2),
    (.returnView 0 [.Fst]),
    (.openRegion .block 4),
    (.declare 5 5),
    (.eval (.atom (.lit (.record (.int (0)) (.int (0))))) (.store (.Owner (5, [])) 6)),
    (.declare 6 7),
    (.eval (.atom (.lit (.record (.int (0)) (.int (0))))) (.store (.Owner (6, [])) 8)),
    (.eval (.call 0 [(.lend (.Via 0 []))]) (.bindView 9)),
    (.endChild 10),
    (.fallTo 11),
    (.declare 2 12),
    (.eval (.atom (.copyInt (.Owner (5, [.Fst])))) (.store (.Owner (2, [])) 13)),
    (.declare 3 14),
    (.eval (.atom (.lit (.int (0)))) (.store (.Owner (3, [])) 15)),
    (.eval (.call 3 [(.lend (.Owner (2, []))), (.lend (.Owner (6, [.Fst])))]) (.store (.Owner (2, [])) 16)),
    (.declare 4 17),
    (.eval (.atom (.lit (.int (0)))) (.store (.Owner (4, [])) 18)),
    (.eval (.call 4 [(.lend (.Owner (4, []))), (.takeLiteral (.int (1)))]) (.store (.Owner (4, [])) 19)),
    (.declare 7 20),
    (.eval (.call 3 [(.lend (.Owner (2, []))), (.lend (.Owner (4, [])))]) (.store (.Owner (7, [])) 21)),
    (.eval (.atom (.move (7, []))) .give)]

def code_22 : List Node := [
    (.openRegion .block 23),
    (.declare 0 24),
    (.eval (.atom (.lit (.int (5)))) (.store (.Owner (0, [.Fst, .Fst])) 25)),
    (.eval (.call 5 []) (.store (.Owner (0, [.Fst, .Snd])) 26)),
    (.eval (.call 5 []) (.store (.Owner (0, [.Snd])) 27)),
    (.declare 1 28),
    (.eval (.atom (.lit (.record (.int (0)) (.int (0))))) (.store (.Owner (1, [])) 29)),
    (.eval (.atom (.lit (.int (2)))) (.store (.Owner (1, [.Fst])) 30)),
    (.eval (.call 5 []) (.store (.Owner (1, [.Snd])) 31)),
    (.eval (.call 6 [(.lend (.Owner (0, [.Snd]))), (.takeMove (1, []))]) (.ignore 32)),
    (.eval (.call 1 [(.lend (.Owner (0, [])))]) (.ignore 33)),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give)]

def table_0_0 : List Row8 := [
    (((1, [(.record (.record (.int false) (.int false)) (.int false))]), []), (([], []), [])),
    (((2, [(.record (.record (.int false) (.int false)) (.int false))]), [((.lOpen .block), [])]), (([], []), []))]

def table_1_0 : List Row8 := [
    (((3, [(.record (.record (.int false) (.int false)) (.int false)), (.unit false), (.int false), (.int false), (.int false), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.int false)]), []), (([], []), [])),
    (((4, [(.record (.record (.int false) (.int false)) (.int false)), (.unit false), (.int false), (.int false), (.int false), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((5, [(.record (.record (.int false) (.int false)) (.int false)), (.unit false), (.int false), (.int false), (.int false), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 5)])]), (([], []), [])),
    (((6, [(.record (.record (.int false) (.int false)) (.int false)), (.unit false), (.int false), (.int false), (.int false), (.record (.int true) (.int true)), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 5)])]), (([], []), [])),
    (((7, [(.record (.record (.int false) (.int false)) (.int false)), (.unit false), (.int false), (.int false), (.int false), (.record (.int true) (.int true)), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 6), (.retireLocal 5)])]), (([], []), [])),
    (((8, [(.record (.record (.int false) (.int false)) (.int false)), (.unit false), (.int false), (.int false), (.int false), (.record (.int true) (.int true)), (.record (.int true) (.int true)), (.int false)]), [((.lOpen .block), [(.retireLocal 6), (.retireLocal 5)])]), (([], []), [])),
    (((9, [(.record (.record (.int false) (.int false)) (.int false)), (.unit false), (.int false), (.int false), (.int false), (.record (.int true) (.int true)), (.record (.int true) (.int true)), (.int false)]), [((.lChild .Shared (.param 0 [.Fst]) (.mk [] (.param 0 [])) [(.Shared, (.param 0 []))]), []), ((.lOpen .block), [(.retireLocal 6), (.retireLocal 5)])]), (([], []), [])),
    (((10, [(.record (.record (.int false) (.int false)) (.int false)), (.unit false), (.int false), (.int false), (.int false), (.record (.int true) (.int true)), (.record (.int true) (.int true)), (.int false)]), [(.lHidden, []), ((.lOpen .block), [(.retireLocal 6), (.retireLocal 5)])]), (([], []), []))]

def table_1_8 : List Row8 := [
    (((11, [(.record (.record (.int false) (.int false)) (.int false)), (.unit false), (.int false), (.int false), (.int false), (.record (.int true) (.int true)), (.record (.int true) (.int true)), (.int false)]), [((.lOpen .block), [(.retireLocal 6), (.retireLocal 5)])]), (([], []), [])),
    (((12, [(.record (.record (.int false) (.int false)) (.int false)), (.unit false), (.int false), (.int false), (.int false), (.record (.int true) (.int true)), (.record (.int true) (.int true)), (.int false)]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 6), (.retireLocal 5)])]), (([], []), [])),
    (((13, [(.record (.record (.int false) (.int false)) (.int false)), (.unit false), (.int true), (.int false), (.int false), (.record (.int true) (.int true)), (.record (.int true) (.int true)), (.int false)]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 6), (.retireLocal 5)])]), (([], []), [])),
    (((14, [(.record (.record (.int false) (.int false)) (.int false)), (.unit false), (.int true), (.int false), (.int false), (.record (.int true) (.int true)), (.record (.int true) (.int true)), (.int false)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 6), (.retireLocal 5)])]), (([], []), [])),
    (((15, [(.record (.record (.int false) (.int false)) (.int false)), (.unit false), (.int true), (.int true), (.int false), (.record (.int true) (.int true)), (.record (.int true) (.int true)), (.int false)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 6), (.retireLocal 5)])]), (([], []), [])),
    (((16, [(.record (.record (.int false) (.int false)) (.int false)), (.unit false), (.int true), (.int true), (.int false), (.record (.int true) (.int true)), (.record (.int true) (.int true)), (.int false)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 6), (.retireLocal 5)])]), (([], []), [])),
    (((17, [(.record (.record (.int false) (.int false)) (.int false)), (.unit false), (.int true), (.int true), (.int false), (.record (.int true) (.int true)), (.record (.int true) (.int true)), (.int false)]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 6), (.retireLocal 5)])]), (([], []), [])),
    (((18, [(.record (.record (.int false) (.int false)) (.int false)), (.unit false), (.int true), (.int true), (.int true), (.record (.int true) (.int true)), (.record (.int true) (.int true)), (.int false)]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 6), (.retireLocal 5)])]), (([], []), []))]

def table_1_16 : List Row8 := [
    (((19, [(.record (.record (.int false) (.int false)) (.int false)), (.unit false), (.int true), (.int true), (.int true), (.record (.int true) (.int true)), (.record (.int true) (.int true)), (.int false)]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 6), (.retireLocal 5)])]), (([], []), [])),
    (((20, [(.record (.record (.int false) (.int false)) (.int false)), (.unit false), (.int true), (.int true), (.int true), (.record (.int true) (.int true)), (.record (.int true) (.int true)), (.int false)]), [((.lOpen .block), [(.retireLocal 7), (.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 6), (.retireLocal 5)])]), (([], []), [])),
    (((21, [(.record (.record (.int false) (.int false)) (.int false)), (.unit false), (.int true), (.int true), (.int true), (.record (.int true) (.int true)), (.record (.int true) (.int true)), (.int true)]), [((.lOpen .block), [(.retireLocal 7), (.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 6), (.retireLocal 5)])]), (([], []), []))]

def table_2_0 : List Row8 := [
    (((22, [(.record (.record (.int false) (.int false)) (.int false)), (.record (.int false) (.int false))]), []), (([], []), [])),
    (((23, [(.record (.record (.int false) (.int false)) (.int false)), (.record (.int false) (.int false))]), [((.lOpen .block), [])]), (([], []), [])),
    (((24, [(.record (.record (.int false) (.int false)) (.int false)), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((25, [(.record (.record (.int true) (.int false)) (.int false)), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((26, [(.record (.record (.int true) (.int true)) (.int false)), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((27, [(.record (.record (.int true) (.int true)) (.int true)), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((28, [(.record (.record (.int true) (.int true)) (.int true)), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((29, [(.record (.record (.int true) (.int true)) (.int true)), (.record (.int true) (.int true))]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), []))]

def table_2_8 : List Row8 := [
    (((30, [(.record (.record (.int true) (.int true)) (.int true)), (.record (.int true) (.int true))]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((31, [(.record (.record (.int true) (.int true)) (.int true)), (.record (.int true) (.int true))]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((32, [(.record (.record (.int true) (.int true)) (.int true)), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((33, [(.record (.record (.int true) (.int true)) (.int true)), (.record (.int false) (.int false))]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), []))]

def table_3_0 : List Row8 := [
    (((34, [(.int false), (.int false)]), []), (([], []), []))]

def table_4_0 : List Row8 := [
    (((35, [(.int false), (.int true)]), []), (([], []), []))]

def table_5_0 : List Row8 := [
    (((36, []), []), (([], []), []))]

def table_6_0 : List Row8 := [
    (((37, [(.int false), (.record (.int true) (.int true))]), []), (([], []), []))]

def g : Program :=
  OgData.program [((.mk [(.byBorrow, (.record (.record (.int ()) (.int ())) (.int ())))] (.view .Shared (.record (.int ()) (.int ())) (.default false)) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 1), ((.mk [(.byBorrow, (.record (.record (.int ()) (.int ())) (.int ())))] (.owned (.int ())) [(.unit ()), (.int ()), (.int ()), (.int ()), (.record (.int ()) (.int ())), (.record (.int ()) (.int ())), (.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 3), ((.mk [] (.owned (.unit ())) [(.record (.record (.int ()) (.int ())) (.int ())), (.record (.int ()) (.int ()))] .skip (.returnOwned (.atom (.lit (.unit ()))))), 22), ((.mk [(.byBorrow, (.int ())), (.byBorrow, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 34), ((.mk [(.byBorrow, (.int ())), (.byTake, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 35), ((.mk [] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 36), ((.mk [(.byMut, (.int ())), (.byTake, (.record (.int ()) (.int ())))] (.owned (.unit ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 37)]
  (code_0 ++ code_22)
  [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none]

def ifc : Iface := fun _ => none
def own (_ : Nat) : Option (Nat × Nat) := none
def ph : List (Core2.Definition × Nat) := []
def evidence : List (List Row8) := [
  (table_0_0),
  (table_1_0 ++ table_1_8 ++ table_1_16),
  (table_2_0 ++ table_2_8),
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
theorem frame_1_15 : segment (rows evidence 1) (check g own ph evidence 1) 15 4 = true := by rfl
theorem frame_1 : (rows evidence 1).all (check g own ph evidence 1) = true :=
  OgRows.advance frame_1_0 (
    OgRows.advance frame_1_5 (
    OgRows.advance frame_1_10 (
    OgRows.advance frame_1_15 (by rfl))))

theorem frame_2_0 : segment (rows evidence 2) (check g own ph evidence 2) 0 5 = true := by rfl
theorem frame_2_5 : segment (rows evidence 2) (check g own ph evidence 2) 5 5 = true := by rfl
theorem frame_2_10 : segment (rows evidence 2) (check g own ph evidence 2) 10 2 = true := by rfl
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
  rfl
end Core0.OgFrozenSlots

namespace Core0.OgFrozenView
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphCallback GraphHandoff
open OgRows

def code_0 : List Node := [
    (.eval (.call 3 []) .give),
    (.openRegion .block 2),
    (.returnView 0 [.Snd, .Fst]),
    (.openRegion .block 4),
    (.declare 1 5),
    (.eval (.call 4 [(.lend (.Via 0 [.Fst])), (.lend (.Via 0 [.Snd]))]) (.store (.Owner (1, [])) 6)),
    (.eval (.atom (.move (1, []))) .give),
    (.openRegion .block 8),
    (.declare 6 9),
    (.eval (.atom (.lit (.record (.int (0)) (.int (0))))) (.store (.Owner (6, [])) 10)),
    (.declare 7 11),
    (.eval (.atom (.lit (.record (.int (0)) (.int (0))))) (.store (.Owner (7, [])) 12)),
    (.eval (.call 0 [(.lend (.Via 0 []))]) (.bindView 13)),
    (.endChild 14),
    (.fallTo 15),
    (.declare 4 16),
    (.eval (.call 1 [(.lend (.Owner (6, [])))]) (.store (.Owner (4, [])) 17)),
    (.declare 5 18),
    (.declare 8 19),
    (.eval (.call 4 [(.lend (.Owner (4, []))), (.lend (.Owner (6, [.Fst])))]) (.store (.Owner (8, [])) 20)),
    (.eval (.call 4 [(.lend (.Owner (8, []))), (.lend (.Owner (7, [.Snd])))]) (.store (.Owner (5, [])) 21)),
    (.declare 9 22)]

def code_22 : List Node := [
    (.eval (.call 4 [(.lend (.Owner (5, []))), (.lend (.Via 1 []))]) (.store (.Owner (9, [])) 23)),
    (.eval (.atom (.move (9, []))) .give),
    (.openRegion .block 25),
    (.declare 0 26),
    (.eval (.call 5 []) (.store (.Owner (0, [.Fst])) 27)),
    (.eval (.atom (.lit (.int (5)))) (.store (.Owner (0, [.Snd, .Fst, .Fst])) 28)),
    (.eval (.atom (.lit (.int (6)))) (.store (.Owner (0, [.Snd, .Fst, .Snd])) 29)),
    (.eval (.atom (.lit (.int (0)))) (.store (.Owner (0, [.Snd, .Snd])) 30)),
    (.declare 1 31),
    (.eval (.atom (.lit (.record (.int (1)) (.int (2))))) (.store (.Owner (1, [])) 32)),
    (.eval (.call 6 [(.lend (.Owner (0, [.Fst]))), (.takeMove (1, []))]) (.ignore 33)),
    (.declare 2 34),
    (.eval (.atom (.lit (.record (.int (3)) (.int (4))))) (.store (.Owner (2, [])) 35)),
    (.eval (.call 6 [(.lend (.Owner (0, [.Fst]))), (.takeMove (2, []))]) (.ignore 36)),
    (.declare 3 37),
    (.eval (.atom (.lit (.int (1)))) (.store (.Owner (3, [])) 38)),
    (.eval (.call 2 [(.lend (.Owner (0, []))), (.lend (.Owner (3, [])))]) (.ignore 39)),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give)]

def table_0_0 : List Row8 := [
    (((1, [(.record (.int false) (.record (.record (.int false) (.int false)) (.int false)))]), []), (([], []), [])),
    (((2, [(.record (.int false) (.record (.record (.int false) (.int false)) (.int false)))]), [((.lOpen .block), [])]), (([], []), []))]

def table_1_0 : List Row8 := [
    (((3, [(.record (.int false) (.int false)), (.int false)]), []), (([], []), [])),
    (((4, [(.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((5, [(.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((6, [(.record (.int false) (.int false)), (.int true)]), [((.lOpen .block), [(.retireLocal 1)])]), (([], []), []))]

def table_2_0 : List Row8 := [
    (((7, [(.record (.int false) (.record (.record (.int false) (.int false)) (.int false))), (.int false), (.unit false), (.unit false), (.int false), (.int false), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.int false), (.int false)]), []), (([], []), [])),
    (((8, [(.record (.int false) (.record (.record (.int false) (.int false)) (.int false))), (.int false), (.unit false), (.unit false), (.int false), (.int false), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.int false), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((9, [(.record (.int false) (.record (.record (.int false) (.int false)) (.int false))), (.int false), (.unit false), (.unit false), (.int false), (.int false), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 6)])]), (([], []), [])),
    (((10, [(.record (.int false) (.record (.record (.int false) (.int false)) (.int false))), (.int false), (.unit false), (.unit false), (.int false), (.int false), (.record (.int true) (.int true)), (.record (.int false) (.int false)), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 6)])]), (([], []), [])),
    (((11, [(.record (.int false) (.record (.record (.int false) (.int false)) (.int false))), (.int false), (.unit false), (.unit false), (.int false), (.int false), (.record (.int true) (.int true)), (.record (.int false) (.int false)), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 7), (.retireLocal 6)])]), (([], []), [])),
    (((12, [(.record (.int false) (.record (.record (.int false) (.int false)) (.int false))), (.int false), (.unit false), (.unit false), (.int false), (.int false), (.record (.int true) (.int true)), (.record (.int true) (.int true)), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 7), (.retireLocal 6)])]), (([], []), [])),
    (((13, [(.record (.int false) (.record (.record (.int false) (.int false)) (.int false))), (.int false), (.unit false), (.unit false), (.int false), (.int false), (.record (.int true) (.int true)), (.record (.int true) (.int true)), (.int false), (.int false)]), [((.lChild .Shared (.param 0 [.Snd, .Fst]) (.mk [] (.param 0 [])) [(.Shared, (.param 0 []))]), []), ((.lOpen .block), [(.retireLocal 7), (.retireLocal 6)])]), (([], []), [])),
    (((14, [(.record (.int false) (.record (.record (.int false) (.int false)) (.int false))), (.int false), (.unit false), (.unit false), (.int false), (.int false), (.record (.int true) (.int true)), (.record (.int true) (.int true)), (.int false), (.int false)]), [(.lHidden, []), ((.lOpen .block), [(.retireLocal 7), (.retireLocal 6)])]), (([], []), []))]

def table_2_8 : List Row8 := [
    (((15, [(.record (.int false) (.record (.record (.int false) (.int false)) (.int false))), (.int false), (.unit false), (.unit false), (.int false), (.int false), (.record (.int true) (.int true)), (.record (.int true) (.int true)), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 7), (.retireLocal 6)])]), (([], []), [])),
    (((16, [(.record (.int false) (.record (.record (.int false) (.int false)) (.int false))), (.int false), (.unit false), (.unit false), (.int false), (.int false), (.record (.int true) (.int true)), (.record (.int true) (.int true)), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 7), (.retireLocal 6)])]), (([], []), [])),
    (((17, [(.record (.int false) (.record (.record (.int false) (.int false)) (.int false))), (.int false), (.unit false), (.unit false), (.int true), (.int false), (.record (.int true) (.int true)), (.record (.int true) (.int true)), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 7), (.retireLocal 6)])]), (([], []), [])),
    (((18, [(.record (.int false) (.record (.record (.int false) (.int false)) (.int false))), (.int false), (.unit false), (.unit false), (.int true), (.int false), (.record (.int true) (.int true)), (.record (.int true) (.int true)), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 7), (.retireLocal 6)])]), (([], []), [])),
    (((19, [(.record (.int false) (.record (.record (.int false) (.int false)) (.int false))), (.int false), (.unit false), (.unit false), (.int true), (.int false), (.record (.int true) (.int true)), (.record (.int true) (.int true)), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 8), (.retireLocal 5), (.retireLocal 4), (.retireLocal 7), (.retireLocal 6)])]), (([], []), [])),
    (((20, [(.record (.int false) (.record (.record (.int false) (.int false)) (.int false))), (.int false), (.unit false), (.unit false), (.int true), (.int false), (.record (.int true) (.int true)), (.record (.int true) (.int true)), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 8), (.retireLocal 5), (.retireLocal 4), (.retireLocal 7), (.retireLocal 6)])]), (([], []), [])),
    (((21, [(.record (.int false) (.record (.record (.int false) (.int false)) (.int false))), (.int false), (.unit false), (.unit false), (.int true), (.int true), (.record (.int true) (.int true)), (.record (.int true) (.int true)), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 8), (.retireLocal 5), (.retireLocal 4), (.retireLocal 7), (.retireLocal 6)])]), (([], []), [])),
    (((22, [(.record (.int false) (.record (.record (.int false) (.int false)) (.int false))), (.int false), (.unit false), (.unit false), (.int true), (.int true), (.record (.int true) (.int true)), (.record (.int true) (.int true)), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 9), (.retireLocal 8), (.retireLocal 5), (.retireLocal 4), (.retireLocal 7), (.retireLocal 6)])]), (([], []), []))]

def table_2_16 : List Row8 := [
    (((23, [(.record (.int false) (.record (.record (.int false) (.int false)) (.int false))), (.int false), (.unit false), (.unit false), (.int true), (.int true), (.record (.int true) (.int true)), (.record (.int true) (.int true)), (.int true), (.int true)]), [((.lOpen .block), [(.retireLocal 9), (.retireLocal 8), (.retireLocal 5), (.retireLocal 4), (.retireLocal 7), (.retireLocal 6)])]), (([], []), []))]

def table_3_0 : List Row8 := [
    (((24, [(.record (.int false) (.record (.record (.int false) (.int false)) (.int false))), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.int false)]), []), (([], []), [])),
    (((25, [(.record (.int false) (.record (.record (.int false) (.int false)) (.int false))), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((26, [(.record (.int false) (.record (.record (.int false) (.int false)) (.int false))), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((27, [(.record (.int true) (.record (.record (.int false) (.int false)) (.int false))), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((28, [(.record (.int true) (.record (.record (.int true) (.int false)) (.int false))), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((29, [(.record (.int true) (.record (.record (.int true) (.int true)) (.int false))), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((30, [(.record (.int true) (.record (.record (.int true) (.int true)) (.int true))), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((31, [(.record (.int true) (.record (.record (.int true) (.int true)) (.int true))), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), []))]

def table_3_8 : List Row8 := [
    (((32, [(.record (.int true) (.record (.record (.int true) (.int true)) (.int true))), (.record (.int true) (.int true)), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((33, [(.record (.int true) (.record (.record (.int true) (.int true)) (.int true))), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((34, [(.record (.int true) (.record (.record (.int true) (.int true)) (.int true))), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((35, [(.record (.int true) (.record (.record (.int true) (.int true)) (.int true))), (.record (.int false) (.int false)), (.record (.int true) (.int true)), (.int false)]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((36, [(.record (.int true) (.record (.record (.int true) (.int true)) (.int true))), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((37, [(.record (.int true) (.record (.record (.int true) (.int true)) (.int true))), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((38, [(.record (.int true) (.record (.record (.int true) (.int true)) (.int true))), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.int true)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((39, [(.record (.int true) (.record (.record (.int true) (.int true)) (.int true))), (.record (.int false) (.int false)), (.record (.int false) (.int false)), (.int true)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), []))]

def table_4_0 : List Row8 := [
    (((40, [(.int false), (.int false)]), []), (([], []), []))]

def table_5_0 : List Row8 := [
    (((41, []), []), (([], []), []))]

def table_6_0 : List Row8 := [
    (((42, [(.int false), (.record (.int true) (.int true))]), []), (([], []), []))]

def g : Program :=
  OgData.program [((.mk [(.byBorrow, (.record (.int ()) (.record (.record (.int ()) (.int ())) (.int ()))))] (.view .Shared (.record (.int ()) (.int ())) (.default false)) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 1), ((.mk [(.byBorrow, (.record (.int ()) (.int ())))] (.owned (.int ())) [(.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 3), ((.mk [(.byBorrow, (.record (.int ()) (.record (.record (.int ()) (.int ())) (.int ())))), (.byBorrow, (.int ()))] (.owned (.int ())) [(.unit ()), (.unit ()), (.int ()), (.int ()), (.record (.int ()) (.int ())), (.record (.int ()) (.int ())), (.int ()), (.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 7), ((.mk [] (.owned (.unit ())) [(.record (.int ()) (.record (.record (.int ()) (.int ())) (.int ()))), (.record (.int ()) (.int ())), (.record (.int ()) (.int ())), (.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 24), ((.mk [(.byBorrow, (.int ())), (.byBorrow, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 40), ((.mk [] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 41), ((.mk [(.byMut, (.int ())), (.byTake, (.record (.int ()) (.int ())))] (.owned (.unit ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 42)]
  (code_0 ++ code_22)
  [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none]

def ifc : Iface := fun _ => none
def own (_ : Nat) : Option (Nat × Nat) := none
def ph : List (Core2.Definition × Nat) := []
def evidence : List (List Row8) := [
  (table_0_0),
  (table_1_0),
  (table_2_0 ++ table_2_8 ++ table_2_16),
  (table_3_0 ++ table_3_8),
  (table_4_0),
  (table_5_0),
  (table_6_0)]
def main_rows : List Row8 := [(((0, []), []), (([], []), []))]
def start : Facts := []
def result : Ty := .unit ()
def after : Facts := []

theorem frame_2_0 : segment (rows evidence 2) (check g own ph evidence 2) 0 5 = true := by rfl
theorem frame_2_5 : segment (rows evidence 2) (check g own ph evidence 2) 5 5 = true := by rfl
theorem frame_2_10 : segment (rows evidence 2) (check g own ph evidence 2) 10 5 = true := by rfl
theorem frame_2_15 : segment (rows evidence 2) (check g own ph evidence 2) 15 2 = true := by rfl
theorem frame_2 : (rows evidence 2).all (check g own ph evidence 2) = true :=
  OgRows.advance frame_2_0 (
    OgRows.advance frame_2_5 (
    OgRows.advance frame_2_10 (
    OgRows.advance frame_2_15 (by rfl))))

theorem frame_3_0 : segment (rows evidence 3) (check g own ph evidence 3) 0 5 = true := by rfl
theorem frame_3_5 : segment (rows evidence 3) (check g own ph evidence 3) 5 5 = true := by rfl
theorem frame_3_10 : segment (rows evidence 3) (check g own ph evidence 3) 10 5 = true := by rfl
theorem frame_3_15 : segment (rows evidence 3) (check g own ph evidence 3) 15 1 = true := by rfl
theorem frame_3 : (rows evidence 3).all (check g own ph evidence 3) = true :=
  OgRows.advance frame_3_0 (
    OgRows.advance frame_3_5 (
    OgRows.advance frame_3_10 (
    OgRows.advance frame_3_15 (by rfl))))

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
  rfl
end Core0.OgFrozenView

namespace Core0.OgGuard
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphCallback GraphHandoff
open OgRows

def code_0 : List Node := [
    (.eval (.call 2 []) .give),
    (.openRegion .block 2),
    (.declare 6 3),
    (.eval (.call 4 [(.lend (.Via 0 []))]) (.test 4 13)),
    (.openRegion .block 5),
    (.declare 2 6),
    (.eval (.atom (.copyInt (.Via 0 [.Snd, .Fst]))) (.store (.Owner (2, [])) 7)),
    (.eval (.call 3 [(.lend (.Owner (2, []))), (.lend (.Via 1 []))]) (.test 8 12)),
    (.openRegion .block 9),
    (.eval (.call 3 [(.lend (.Owner (2, []))), (.lend (.Via 1 []))]) (.store (.Owner (6, [])) 10)),
    (.fallTo 11),
    (.fallTo 48),
    (.fallTo 13),
    (.eval (.call 4 [(.lend (.Via 0 []))]) (.test 14 19)),
    (.openRegion .block 15),
    (.declare 3 16),
    (.eval (.atom (.copyInt (.Via 0 [.Snd, .Fst]))) (.store (.Owner (3, [])) 17)),
    (.eval (.atom (.copyInt (.Owner (3, [])))) (.store (.Owner (6, [])) 18)),
    (.fallTo 48),
    (.eval (.call 4 [(.lend (.Via 0 []))]) (.test 20 27)),
    (.openRegion .block 21),
    (.eval (.call 6 [(.takeExpr (.call 5 [(.lend (.Via 0 [.Snd, .Snd, .Fst]))])), (.takeLiteral (.int (2)))]) (.test 22 26))]

def code_22 : List Node := [
    (.openRegion .block 23),
    (.eval (.atom (.lit (.int (10)))) (.store (.Owner (6, [])) 24)),
    (.fallTo 25),
    (.fallTo 48),
    (.fallTo 27),
    (.eval (.call 4 [(.lend (.Via 0 []))]) (.test 28 38)),
    (.openRegion .block 29),
    (.declare 5 30),
    (.eval (.atom (.copyInt (.Via 0 [.Snd, .Snd, .Snd, .Fst, .Fst]))) (.store (.Owner (5, [])) 31)),
    (.eval (.atom (.copyInt (.Via 0 [.Snd, .Fst]))) (.store (.Owner (5, [])) 32)),
    (.eval (.call 7 [(.lend (.Owner (5, []))), (.takeLiteral (.int (0)))]) (.test 33 37)),
    (.openRegion .block 34),
    (.eval (.atom (.lit (.int (0)))) (.store (.Owner (6, [])) 35)),
    (.fallTo 36),
    (.fallTo 48),
    (.fallTo 38),
    (.openRegion .block 39),
    (.eval (.call 7 [(.lend (.Via 1 [])), (.takeLiteral (.int (0)))]) (.test 40 44)),
    (.openRegion .block 41),
    (.eval (.atom (.lit (.int (-1 : Int)))) (.store (.Owner (6, [])) 42)),
    (.fallTo 43),
    (.fallTo 48)]

def code_44 : List Node := [
    (.fallTo 45),
    (.openRegion .block 46),
    (.eval (.atom (.lit (.int (1)))) (.store (.Owner (6, [])) 47)),
    (.fallTo 48),
    (.eval (.atom (.move (6, []))) .give),
    (.openRegion .block 50),
    (.declare 1 51),
    (.perform (.inspect (.copyInt (.Via 0 []))) 52),
    (.eval (.call 7 [(.lend (.Via 0 [])), (.takeLiteral (.int (0)))]) (.test 53 56)),
    (.openRegion .block 54),
    (.eval (.atom (.lit (.int (0)))) (.store (.Owner (1, [])) 55)),
    (.fallTo 66),
    (.openRegion .block 57),
    (.eval (.call 7 [(.lend (.Via 0 [])), (.takeLiteral (.int (0)))]) (.test 58 62)),
    (.openRegion .block 59),
    (.eval (.atom (.lit (.int (-1 : Int)))) (.store (.Owner (1, [])) 60)),
    (.fallTo 61),
    (.fallTo 66),
    (.fallTo 63),
    (.openRegion .block 64),
    (.eval (.atom (.lit (.int (1)))) (.store (.Owner (1, [])) 65)),
    (.fallTo 66)]

def code_66 : List Node := [
    (.eval (.atom (.move (1, []))) .give),
    (.openRegion .block 68),
    (.declare 0 69),
    (.eval (.atom (.lit (.record (.int (0)) (.record (.int (7)) (.record (.int (0)) (.record (.record (.int (0)) (.int (0))) (.unit ()))))))) (.store (.Owner (0, [])) 70)),
    (.declare 1 71),
    (.eval (.atom (.lit (.record (.int (1)) (.record (.int (0)) (.record (.int (0)) (.record (.record (.int (0)) (.int (0))) (.unit ()))))))) (.store (.Owner (1, [])) 72)),
    (.eval (.call 8 []) (.store (.Owner (1, [.Snd, .Snd, .Fst])) 73)),
    (.declare 2 74),
    (.eval (.atom (.lit (.record (.int (2)) (.record (.int (0)) (.record (.int (0)) (.record (.record (.int (0)) (.int (2))) (.unit ()))))))) (.store (.Owner (2, [])) 75)),
    (.declare 3 76),
    (.eval (.atom (.lit (.int (3)))) (.store (.Owner (3, [])) 77)),
    (.eval (.call 0 [(.lend (.Owner (0, []))), (.lend (.Owner (3, [])))]) (.ignore 78)),
    (.declare 4 79),
    (.eval (.atom (.lit (.int (3)))) (.store (.Owner (4, [])) 80)),
    (.eval (.call 0 [(.lend (.Owner (1, []))), (.lend (.Owner (4, [])))]) (.ignore 81)),
    (.declare 5 82),
    (.eval (.atom (.lit (.int (3)))) (.store (.Owner (5, [])) 83)),
    (.eval (.call 0 [(.lend (.Owner (2, []))), (.lend (.Owner (5, [])))]) (.ignore 84)),
    (.declare 6 85),
    (.eval (.atom (.lit (.int (-4 : Int)))) (.store (.Owner (6, [])) 86)),
    (.eval (.call 1 [(.lend (.Owner (6, [])))]) (.ignore 87)),
    (.eval (.atom (.lit (.unit ()))) .give)]

def code_88 : List Node := [
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give)]

def table_0_0 : List Row8 := [
    (((1, [(.record (.int false) (.record (.int false) (.record (.int false) (.record (.record (.int false) (.int false)) (.unit false))))), (.int false), (.int false), (.int false), (.unit false), (.int false), (.int false)]), []), (([], []), [])),
    (((2, [(.record (.int false) (.record (.int false) (.record (.int false) (.record (.record (.int false) (.int false)) (.unit false))))), (.int false), (.int false), (.int false), (.unit false), (.int false), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((3, [(.record (.int false) (.record (.int false) (.record (.int false) (.record (.record (.int false) (.int false)) (.unit false))))), (.int false), (.int false), (.int false), (.unit false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 6)])]), (([], []), [])),
    (((4, [(.record (.int false) (.record (.int false) (.record (.int false) (.record (.record (.int false) (.int false)) (.unit false))))), (.int false), (.int false), (.int false), (.unit false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 6)])]), (([], []), [])),
    (((13, [(.record (.int false) (.record (.int false) (.record (.int false) (.record (.record (.int false) (.int false)) (.unit false))))), (.int false), (.int false), (.int false), (.unit false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 6)])]), (([], []), [])),
    (((5, [(.record (.int false) (.record (.int false) (.record (.int false) (.record (.record (.int false) (.int false)) (.unit false))))), (.int false), (.int false), (.int false), (.unit false), (.int false), (.int false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 6)])]), (([], []), [])),
    (((14, [(.record (.int false) (.record (.int false) (.record (.int false) (.record (.record (.int false) (.int false)) (.unit false))))), (.int false), (.int false), (.int false), (.unit false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 6)])]), (([], []), [])),
    (((19, [(.record (.int false) (.record (.int false) (.record (.int false) (.record (.record (.int false) (.int false)) (.unit false))))), (.int false), (.int false), (.int false), (.unit false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 6)])]), (([], []), []))]

def table_0_8 : List Row8 := [
    (((6, [(.record (.int false) (.record (.int false) (.record (.int false) (.record (.record (.int false) (.int false)) (.unit false))))), (.int false), (.int false), (.int false), (.unit false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 2)]), ((.lOpen .block), [(.retireLocal 6)])]), (([], []), [])),
    (((15, [(.record (.int false) (.record (.int false) (.record (.int false) (.record (.record (.int false) (.int false)) (.unit false))))), (.int false), (.int false), (.int false), (.unit false), (.int false), (.int false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 6)])]), (([], []), [])),
    (((20, [(.record (.int false) (.record (.int false) (.record (.int false) (.record (.record (.int false) (.int false)) (.unit false))))), (.int false), (.int false), (.int false), (.unit false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 6)])]), (([], []), [])),
    (((27, [(.record (.int false) (.record (.int false) (.record (.int false) (.record (.record (.int false) (.int false)) (.unit false))))), (.int false), (.int false), (.int false), (.unit false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 6)])]), (([], []), [])),
    (((7, [(.record (.int false) (.record (.int false) (.record (.int false) (.record (.record (.int false) (.int false)) (.unit false))))), (.int false), (.int true), (.int false), (.unit false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 2)]), ((.lOpen .block), [(.retireLocal 6)])]), (([], []), [])),
    (((16, [(.record (.int false) (.record (.int false) (.record (.int false) (.record (.record (.int false) (.int false)) (.unit false))))), (.int false), (.int false), (.int false), (.unit false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 3)]), ((.lOpen .block), [(.retireLocal 6)])]), (([], []), [])),
    (((21, [(.record (.int false) (.record (.int false) (.record (.int false) (.record (.record (.int false) (.int false)) (.unit false))))), (.int false), (.int false), (.int false), (.unit false), (.int false), (.int false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 6)])]), (([], []), [])),
    (((28, [(.record (.int false) (.record (.int false) (.record (.int false) (.record (.record (.int false) (.int false)) (.unit false))))), (.int false), (.int false), (.int false), (.unit false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 6)])]), (([], []), []))]

def table_0_16 : List Row8 := [
    (((38, [(.record (.int false) (.record (.int false) (.record (.int false) (.record (.record (.int false) (.int false)) (.unit false))))), (.int false), (.int false), (.int false), (.unit false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 6)])]), (([], []), [])),
    (((8, [(.record (.int false) (.record (.int false) (.record (.int false) (.record (.record (.int false) (.int false)) (.unit false))))), (.int false), (.int true), (.int false), (.unit false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 2)]), ((.lOpen .block), [(.retireLocal 6)])]), (([], []), [])),
    (((12, [(.record (.int false) (.record (.int false) (.record (.int false) (.record (.record (.int false) (.int false)) (.unit false))))), (.int false), (.int true), (.int false), (.unit false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 2)]), ((.lOpen .block), [(.retireLocal 6)])]), (([], []), [])),
    (((17, [(.record (.int false) (.record (.int false) (.record (.int false) (.record (.record (.int false) (.int false)) (.unit false))))), (.int false), (.int false), (.int true), (.unit false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 3)]), ((.lOpen .block), [(.retireLocal 6)])]), (([], []), [])),
    (((22, [(.record (.int false) (.record (.int false) (.record (.int false) (.record (.record (.int false) (.int false)) (.unit false))))), (.int false), (.int false), (.int false), (.unit false), (.int false), (.int false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 6)])]), (([], []), [])),
    (((26, [(.record (.int false) (.record (.int false) (.record (.int false) (.record (.record (.int false) (.int false)) (.unit false))))), (.int false), (.int false), (.int false), (.unit false), (.int false), (.int false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 6)])]), (([], []), [])),
    (((29, [(.record (.int false) (.record (.int false) (.record (.int false) (.record (.record (.int false) (.int false)) (.unit false))))), (.int false), (.int false), (.int false), (.unit false), (.int false), (.int false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 6)])]), (([], []), [])),
    (((39, [(.record (.int false) (.record (.int false) (.record (.int false) (.record (.record (.int false) (.int false)) (.unit false))))), (.int false), (.int false), (.int false), (.unit false), (.int false), (.int false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 6)])]), (([], []), []))]

def table_0_24 : List Row8 := [
    (((9, [(.record (.int false) (.record (.int false) (.record (.int false) (.record (.record (.int false) (.int false)) (.unit false))))), (.int false), (.int true), (.int false), (.unit false), (.int false), (.int false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 2)]), ((.lOpen .block), [(.retireLocal 6)])]), (([], []), [])),
    (((18, [(.record (.int false) (.record (.int false) (.record (.int false) (.record (.record (.int false) (.int false)) (.unit false))))), (.int false), (.int false), (.int true), (.unit false), (.int false), (.int true)]), [((.lOpen .block), [(.retireLocal 3)]), ((.lOpen .block), [(.retireLocal 6)])]), (([], []), [])),
    (((23, [(.record (.int false) (.record (.int false) (.record (.int false) (.record (.record (.int false) (.int false)) (.unit false))))), (.int false), (.int false), (.int false), (.unit false), (.int false), (.int false)]), [((.lOpen .block), []), ((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 6)])]), (([], []), [])),
    (((30, [(.record (.int false) (.record (.int false) (.record (.int false) (.record (.record (.int false) (.int false)) (.unit false))))), (.int false), (.int false), (.int false), (.unit false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 5)]), ((.lOpen .block), [(.retireLocal 6)])]), (([], []), [])),
    (((40, [(.record (.int false) (.record (.int false) (.record (.int false) (.record (.record (.int false) (.int false)) (.unit false))))), (.int false), (.int false), (.int false), (.unit false), (.int false), (.int false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 6)])]), (([], []), [])),
    (((44, [(.record (.int false) (.record (.int false) (.record (.int false) (.record (.record (.int false) (.int false)) (.unit false))))), (.int false), (.int false), (.int false), (.unit false), (.int false), (.int false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 6)])]), (([], []), [])),
    (((10, [(.record (.int false) (.record (.int false) (.record (.int false) (.record (.record (.int false) (.int false)) (.unit false))))), (.int false), (.int true), (.int false), (.unit false), (.int false), (.int true)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 2)]), ((.lOpen .block), [(.retireLocal 6)])]), (([], []), [])),
    (((48, [(.record (.int false) (.record (.int false) (.record (.int false) (.record (.record (.int false) (.int false)) (.unit false))))), (.int false), (.int false), (.int false), (.unit false), (.int false), (.int true)]), [((.lOpen .block), [(.retireLocal 6)])]), (([], []), []))]

def table_0_32 : List Row8 := [
    (((24, [(.record (.int false) (.record (.int false) (.record (.int false) (.record (.record (.int false) (.int false)) (.unit false))))), (.int false), (.int false), (.int false), (.unit false), (.int false), (.int true)]), [((.lOpen .block), []), ((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 6)])]), (([], []), [])),
    (((31, [(.record (.int false) (.record (.int false) (.record (.int false) (.record (.record (.int false) (.int false)) (.unit false))))), (.int false), (.int false), (.int false), (.unit false), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 5)]), ((.lOpen .block), [(.retireLocal 6)])]), (([], []), [])),
    (((41, [(.record (.int false) (.record (.int false) (.record (.int false) (.record (.record (.int false) (.int false)) (.unit false))))), (.int false), (.int false), (.int false), (.unit false), (.int false), (.int false)]), [((.lOpen .block), []), ((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 6)])]), (([], []), [])),
    (((45, [(.record (.int false) (.record (.int false) (.record (.int false) (.record (.record (.int false) (.int false)) (.unit false))))), (.int false), (.int false), (.int false), (.unit false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 6)])]), (([], []), [])),
    (((11, [(.record (.int false) (.record (.int false) (.record (.int false) (.record (.record (.int false) (.int false)) (.unit false))))), (.int false), (.int true), (.int false), (.unit false), (.int false), (.int true)]), [((.lOpen .block), [(.retireLocal 2)]), ((.lOpen .block), [(.retireLocal 6)])]), (([], []), [])),
    (((25, [(.record (.int false) (.record (.int false) (.record (.int false) (.record (.record (.int false) (.int false)) (.unit false))))), (.int false), (.int false), (.int false), (.unit false), (.int false), (.int true)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 6)])]), (([], []), [])),
    (((32, [(.record (.int false) (.record (.int false) (.record (.int false) (.record (.record (.int false) (.int false)) (.unit false))))), (.int false), (.int false), (.int false), (.unit false), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 5)]), ((.lOpen .block), [(.retireLocal 6)])]), (([], []), [])),
    (((42, [(.record (.int false) (.record (.int false) (.record (.int false) (.record (.record (.int false) (.int false)) (.unit false))))), (.int false), (.int false), (.int false), (.unit false), (.int false), (.int true)]), [((.lOpen .block), []), ((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 6)])]), (([], []), []))]

def table_0_40 : List Row8 := [
    (((46, [(.record (.int false) (.record (.int false) (.record (.int false) (.record (.record (.int false) (.int false)) (.unit false))))), (.int false), (.int false), (.int false), (.unit false), (.int false), (.int false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 6)])]), (([], []), [])),
    (((33, [(.record (.int false) (.record (.int false) (.record (.int false) (.record (.record (.int false) (.int false)) (.unit false))))), (.int false), (.int false), (.int false), (.unit false), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 5)]), ((.lOpen .block), [(.retireLocal 6)])]), (([], []), [])),
    (((37, [(.record (.int false) (.record (.int false) (.record (.int false) (.record (.record (.int false) (.int false)) (.unit false))))), (.int false), (.int false), (.int false), (.unit false), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 5)]), ((.lOpen .block), [(.retireLocal 6)])]), (([], []), [])),
    (((43, [(.record (.int false) (.record (.int false) (.record (.int false) (.record (.record (.int false) (.int false)) (.unit false))))), (.int false), (.int false), (.int false), (.unit false), (.int false), (.int true)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 6)])]), (([], []), [])),
    (((47, [(.record (.int false) (.record (.int false) (.record (.int false) (.record (.record (.int false) (.int false)) (.unit false))))), (.int false), (.int false), (.int false), (.unit false), (.int false), (.int true)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 6)])]), (([], []), [])),
    (((34, [(.record (.int false) (.record (.int false) (.record (.int false) (.record (.record (.int false) (.int false)) (.unit false))))), (.int false), (.int false), (.int false), (.unit false), (.int true), (.int false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 5)]), ((.lOpen .block), [(.retireLocal 6)])]), (([], []), [])),
    (((35, [(.record (.int false) (.record (.int false) (.record (.int false) (.record (.record (.int false) (.int false)) (.unit false))))), (.int false), (.int false), (.int false), (.unit false), (.int true), (.int true)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 5)]), ((.lOpen .block), [(.retireLocal 6)])]), (([], []), [])),
    (((36, [(.record (.int false) (.record (.int false) (.record (.int false) (.record (.record (.int false) (.int false)) (.unit false))))), (.int false), (.int false), (.int false), (.unit false), (.int true), (.int true)]), [((.lOpen .block), [(.retireLocal 5)]), ((.lOpen .block), [(.retireLocal 6)])]), (([], []), []))]

def table_1_0 : List Row8 := [
    (((49, [(.int false), (.int false)]), []), (([], []), [])),
    (((50, [(.int false), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((51, [(.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((52, [(.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((53, [(.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((56, [(.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((54, [(.int false), (.int false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((57, [(.int false), (.int false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 1)])]), (([], []), []))]

def table_1_8 : List Row8 := [
    (((55, [(.int false), (.int true)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((58, [(.int false), (.int false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((62, [(.int false), (.int false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((66, [(.int false), (.int true)]), [((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((59, [(.int false), (.int false)]), [((.lOpen .block), []), ((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((63, [(.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((60, [(.int false), (.int true)]), [((.lOpen .block), []), ((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((64, [(.int false), (.int false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 1)])]), (([], []), []))]

def table_1_16 : List Row8 := [
    (((61, [(.int false), (.int true)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((65, [(.int false), (.int true)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 1)])]), (([], []), []))]

def table_2_0 : List Row8 := [
    (((67, [(.record (.int false) (.record (.int false) (.record (.int false) (.record (.record (.int false) (.int false)) (.unit false))))), (.record (.int false) (.record (.int false) (.record (.int false) (.record (.record (.int false) (.int false)) (.unit false))))), (.record (.int false) (.record (.int false) (.record (.int false) (.record (.record (.int false) (.int false)) (.unit false))))), (.int false), (.int false), (.int false), (.int false)]), []), (([], []), [])),
    (((68, [(.record (.int false) (.record (.int false) (.record (.int false) (.record (.record (.int false) (.int false)) (.unit false))))), (.record (.int false) (.record (.int false) (.record (.int false) (.record (.record (.int false) (.int false)) (.unit false))))), (.record (.int false) (.record (.int false) (.record (.int false) (.record (.record (.int false) (.int false)) (.unit false))))), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((69, [(.record (.int false) (.record (.int false) (.record (.int false) (.record (.record (.int false) (.int false)) (.unit false))))), (.record (.int false) (.record (.int false) (.record (.int false) (.record (.record (.int false) (.int false)) (.unit false))))), (.record (.int false) (.record (.int false) (.record (.int false) (.record (.record (.int false) (.int false)) (.unit false))))), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((70, [(.record (.int true) (.record (.int true) (.record (.int true) (.record (.record (.int true) (.int true)) (.unit true))))), (.record (.int false) (.record (.int false) (.record (.int false) (.record (.record (.int false) (.int false)) (.unit false))))), (.record (.int false) (.record (.int false) (.record (.int false) (.record (.record (.int false) (.int false)) (.unit false))))), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((71, [(.record (.int true) (.record (.int true) (.record (.int true) (.record (.record (.int true) (.int true)) (.unit true))))), (.record (.int false) (.record (.int false) (.record (.int false) (.record (.record (.int false) (.int false)) (.unit false))))), (.record (.int false) (.record (.int false) (.record (.int false) (.record (.record (.int false) (.int false)) (.unit false))))), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((72, [(.record (.int true) (.record (.int true) (.record (.int true) (.record (.record (.int true) (.int true)) (.unit true))))), (.record (.int true) (.record (.int true) (.record (.int true) (.record (.record (.int true) (.int true)) (.unit true))))), (.record (.int false) (.record (.int false) (.record (.int false) (.record (.record (.int false) (.int false)) (.unit false))))), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((73, [(.record (.int true) (.record (.int true) (.record (.int true) (.record (.record (.int true) (.int true)) (.unit true))))), (.record (.int true) (.record (.int true) (.record (.int true) (.record (.record (.int true) (.int true)) (.unit true))))), (.record (.int false) (.record (.int false) (.record (.int false) (.record (.record (.int false) (.int false)) (.unit false))))), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((74, [(.record (.int true) (.record (.int true) (.record (.int true) (.record (.record (.int true) (.int true)) (.unit true))))), (.record (.int true) (.record (.int true) (.record (.int true) (.record (.record (.int true) (.int true)) (.unit true))))), (.record (.int false) (.record (.int false) (.record (.int false) (.record (.record (.int false) (.int false)) (.unit false))))), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), []))]

def table_2_8 : List Row8 := [
    (((75, [(.record (.int true) (.record (.int true) (.record (.int true) (.record (.record (.int true) (.int true)) (.unit true))))), (.record (.int true) (.record (.int true) (.record (.int true) (.record (.record (.int true) (.int true)) (.unit true))))), (.record (.int true) (.record (.int true) (.record (.int true) (.record (.record (.int true) (.int true)) (.unit true))))), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((76, [(.record (.int true) (.record (.int true) (.record (.int true) (.record (.record (.int true) (.int true)) (.unit true))))), (.record (.int true) (.record (.int true) (.record (.int true) (.record (.record (.int true) (.int true)) (.unit true))))), (.record (.int true) (.record (.int true) (.record (.int true) (.record (.record (.int true) (.int true)) (.unit true))))), (.int false), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((77, [(.record (.int true) (.record (.int true) (.record (.int true) (.record (.record (.int true) (.int true)) (.unit true))))), (.record (.int true) (.record (.int true) (.record (.int true) (.record (.record (.int true) (.int true)) (.unit true))))), (.record (.int true) (.record (.int true) (.record (.int true) (.record (.record (.int true) (.int true)) (.unit true))))), (.int true), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((78, [(.record (.int true) (.record (.int true) (.record (.int true) (.record (.record (.int true) (.int true)) (.unit true))))), (.record (.int true) (.record (.int true) (.record (.int true) (.record (.record (.int true) (.int true)) (.unit true))))), (.record (.int true) (.record (.int true) (.record (.int true) (.record (.record (.int true) (.int true)) (.unit true))))), (.int true), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((79, [(.record (.int true) (.record (.int true) (.record (.int true) (.record (.record (.int true) (.int true)) (.unit true))))), (.record (.int true) (.record (.int true) (.record (.int true) (.record (.record (.int true) (.int true)) (.unit true))))), (.record (.int true) (.record (.int true) (.record (.int true) (.record (.record (.int true) (.int true)) (.unit true))))), (.int true), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((80, [(.record (.int true) (.record (.int true) (.record (.int true) (.record (.record (.int true) (.int true)) (.unit true))))), (.record (.int true) (.record (.int true) (.record (.int true) (.record (.record (.int true) (.int true)) (.unit true))))), (.record (.int true) (.record (.int true) (.record (.int true) (.record (.record (.int true) (.int true)) (.unit true))))), (.int true), (.int true), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((81, [(.record (.int true) (.record (.int true) (.record (.int true) (.record (.record (.int true) (.int true)) (.unit true))))), (.record (.int true) (.record (.int true) (.record (.int true) (.record (.record (.int true) (.int true)) (.unit true))))), (.record (.int true) (.record (.int true) (.record (.int true) (.record (.record (.int true) (.int true)) (.unit true))))), (.int true), (.int true), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((82, [(.record (.int true) (.record (.int true) (.record (.int true) (.record (.record (.int true) (.int true)) (.unit true))))), (.record (.int true) (.record (.int true) (.record (.int true) (.record (.record (.int true) (.int true)) (.unit true))))), (.record (.int true) (.record (.int true) (.record (.int true) (.record (.record (.int true) (.int true)) (.unit true))))), (.int true), (.int true), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), []))]

def table_2_16 : List Row8 := [
    (((83, [(.record (.int true) (.record (.int true) (.record (.int true) (.record (.record (.int true) (.int true)) (.unit true))))), (.record (.int true) (.record (.int true) (.record (.int true) (.record (.record (.int true) (.int true)) (.unit true))))), (.record (.int true) (.record (.int true) (.record (.int true) (.record (.record (.int true) (.int true)) (.unit true))))), (.int true), (.int true), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((84, [(.record (.int true) (.record (.int true) (.record (.int true) (.record (.record (.int true) (.int true)) (.unit true))))), (.record (.int true) (.record (.int true) (.record (.int true) (.record (.record (.int true) (.int true)) (.unit true))))), (.record (.int true) (.record (.int true) (.record (.int true) (.record (.record (.int true) (.int true)) (.unit true))))), (.int true), (.int true), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((85, [(.record (.int true) (.record (.int true) (.record (.int true) (.record (.record (.int true) (.int true)) (.unit true))))), (.record (.int true) (.record (.int true) (.record (.int true) (.record (.record (.int true) (.int true)) (.unit true))))), (.record (.int true) (.record (.int true) (.record (.int true) (.record (.record (.int true) (.int true)) (.unit true))))), (.int true), (.int true), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 6), (.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((86, [(.record (.int true) (.record (.int true) (.record (.int true) (.record (.record (.int true) (.int true)) (.unit true))))), (.record (.int true) (.record (.int true) (.record (.int true) (.record (.record (.int true) (.int true)) (.unit true))))), (.record (.int true) (.record (.int true) (.record (.int true) (.record (.record (.int true) (.int true)) (.unit true))))), (.int true), (.int true), (.int true), (.int true)]), [((.lOpen .block), [(.retireLocal 6), (.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((87, [(.record (.int true) (.record (.int true) (.record (.int true) (.record (.record (.int true) (.int true)) (.unit true))))), (.record (.int true) (.record (.int true) (.record (.int true) (.record (.record (.int true) (.int true)) (.unit true))))), (.record (.int true) (.record (.int true) (.record (.int true) (.record (.record (.int true) (.int true)) (.unit true))))), (.int true), (.int true), (.int true), (.int true)]), [((.lOpen .block), [(.retireLocal 6), (.retireLocal 5), (.retireLocal 4), (.retireLocal 3), (.retireLocal 2), (.retireLocal 1), (.retireLocal 0)])]), (([], []), []))]

def table_3_0 : List Row8 := [
    (((88, [(.int false), (.int false)]), []), (([], []), []))]

def table_4_0 : List Row8 := [
    (((89, [(.record (.int false) (.record (.int false) (.record (.int false) (.record (.record (.int false) (.int false)) (.unit false)))))]), []), (([], []), []))]

def table_5_0 : List Row8 := [
    (((90, [(.int false)]), []), (([], []), []))]

def table_6_0 : List Row8 := [
    (((91, [(.int true), (.int true)]), []), (([], []), []))]

def table_7_0 : List Row8 := [
    (((92, [(.int false), (.int true)]), []), (([], []), []))]

def table_8_0 : List Row8 := [
    (((93, []), []), (([], []), []))]

def g : Program :=
  OgData.program [((.mk [(.byBorrow, (.record (.int ()) (.record (.int ()) (.record (.int ()) (.record (.record (.int ()) (.int ())) (.unit ())))))), (.byBorrow, (.int ()))] (.owned (.int ())) [(.int ()), (.int ()), (.unit ()), (.int ()), (.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 1), ((.mk [(.byBorrow, (.int ()))] (.owned (.int ())) [(.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 49), ((.mk [] (.owned (.unit ())) [(.record (.int ()) (.record (.int ()) (.record (.int ()) (.record (.record (.int ()) (.int ())) (.unit ()))))), (.record (.int ()) (.record (.int ()) (.record (.int ()) (.record (.record (.int ()) (.int ())) (.unit ()))))), (.record (.int ()) (.record (.int ()) (.record (.int ()) (.record (.record (.int ()) (.int ())) (.unit ()))))), (.int ()), (.int ()), (.int ()), (.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 67), ((.mk [(.byBorrow, (.int ())), (.byBorrow, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 88), ((.mk [(.byBorrow, (.record (.int ()) (.record (.int ()) (.record (.int ()) (.record (.record (.int ()) (.int ())) (.unit ()))))))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 89), ((.mk [(.byBorrow, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 90), ((.mk [(.byTake, (.int ())), (.byTake, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 91), ((.mk [(.byBorrow, (.int ())), (.byTake, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 92), ((.mk [] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 93)]
  (code_0 ++ code_22 ++ code_44 ++ code_66 ++ code_88)
  [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none]

def ifc : Iface := fun _ => none
def own (_ : Nat) : Option (Nat × Nat) := none
def ph : List (Core2.Definition × Nat) := []
def evidence : List (List Row8) := [
  (table_0_0 ++ table_0_8 ++ table_0_16 ++ table_0_24 ++ table_0_32 ++ table_0_40),
  (table_1_0 ++ table_1_8 ++ table_1_16),
  (table_2_0 ++ table_2_8 ++ table_2_16),
  (table_3_0),
  (table_4_0),
  (table_5_0),
  (table_6_0),
  (table_7_0),
  (table_8_0)]
def main_rows : List Row8 := [(((0, []), []), (([], []), []))]
def start : Facts := []
def result : Ty := .unit ()
def after : Facts := []

theorem frame_0_0 : segment (rows evidence 0) (check g own ph evidence 0) 0 5 = true := by rfl
theorem frame_0_5 : segment (rows evidence 0) (check g own ph evidence 0) 5 5 = true := by rfl
theorem frame_0_10 : segment (rows evidence 0) (check g own ph evidence 0) 10 5 = true := by rfl
theorem frame_0_15 : segment (rows evidence 0) (check g own ph evidence 0) 15 5 = true := by rfl
theorem frame_0_20 : segment (rows evidence 0) (check g own ph evidence 0) 20 5 = true := by rfl
theorem frame_0_25 : segment (rows evidence 0) (check g own ph evidence 0) 25 5 = true := by rfl
theorem frame_0_30 : segment (rows evidence 0) (check g own ph evidence 0) 30 5 = true := by rfl
theorem frame_0_35 : segment (rows evidence 0) (check g own ph evidence 0) 35 5 = true := by rfl
theorem frame_0_40 : segment (rows evidence 0) (check g own ph evidence 0) 40 5 = true := by rfl
theorem frame_0_45 : segment (rows evidence 0) (check g own ph evidence 0) 45 3 = true := by rfl
theorem frame_0 : (rows evidence 0).all (check g own ph evidence 0) = true :=
  OgRows.advance frame_0_0 (
    OgRows.advance frame_0_5 (
    OgRows.advance frame_0_10 (
    OgRows.advance frame_0_15 (
    OgRows.advance frame_0_20 (
    OgRows.advance frame_0_25 (
    OgRows.advance frame_0_30 (
    OgRows.advance frame_0_35 (
    OgRows.advance frame_0_40 (
    OgRows.advance frame_0_45 (by rfl))))))))))

theorem frame_1_0 : segment (rows evidence 1) (check g own ph evidence 1) 0 5 = true := by rfl
theorem frame_1_5 : segment (rows evidence 1) (check g own ph evidence 1) 5 5 = true := by rfl
theorem frame_1_10 : segment (rows evidence 1) (check g own ph evidence 1) 10 5 = true := by rfl
theorem frame_1_15 : segment (rows evidence 1) (check g own ph evidence 1) 15 3 = true := by rfl
theorem frame_1 : (rows evidence 1).all (check g own ph evidence 1) = true :=
  OgRows.advance frame_1_0 (
    OgRows.advance frame_1_5 (
    OgRows.advance frame_1_10 (
    OgRows.advance frame_1_15 (by rfl))))

theorem frame_2_0 : segment (rows evidence 2) (check g own ph evidence 2) 0 5 = true := by rfl
theorem frame_2_5 : segment (rows evidence 2) (check g own ph evidence 2) 5 5 = true := by rfl
theorem frame_2_10 : segment (rows evidence 2) (check g own ph evidence 2) 10 5 = true := by rfl
theorem frame_2_15 : segment (rows evidence 2) (check g own ph evidence 2) 15 5 = true := by rfl
theorem frame_2_20 : segment (rows evidence 2) (check g own ph evidence 2) 20 1 = true := by rfl
theorem frame_2 : (rows evidence 2).all (check g own ph evidence 2) = true :=
  OgRows.advance frame_2_0 (
    OgRows.advance frame_2_5 (
    OgRows.advance frame_2_10 (
    OgRows.advance frame_2_15 (
    OgRows.advance frame_2_20 (by rfl)))))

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
  rfl

theorem function_4 :
    (((List.zip g.functions evidence).drop 4).take 1).all (OgRows.valid g ifc own ph) = true := by
  rfl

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
    by rfl)))))))))
end Core0.OgGuard

namespace Core0.OgGuardBad
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphCallback GraphHandoff
open OgRows

def code_0 : List Node := [
    (.eval (.call 2 []) .give),
    (.openRegion .block 2),
    (.eval (.atom (.lit (.record (.int (1)) (.record (.int (0)) (.unit ()))))) (.store (.Via 0 []) 3)),
    (.eval (.atom (.lit (.int (1)))) .give),
    (.openRegion .block 5),
    (.declare 1 6),
    (.eval (.atom (.lit (.record (.int (1)) (.record (.int (0)) (.unit ()))))) (.store (.Owner (1, [])) 7)),
    (.eval (.call 3 [(.lend (.Via 0 [])), (.takeLiteral (.int (0)))]) (.test 8 17)),
    (.openRegion .block 9),
    (.declare 2 10),
    (.eval (.call 4 []) (.store (.Owner (2, [])) 11)),
    (.eval (.call 5 [(.lend (.Owner (2, [])))]) (.ignore 12)),
    (.declare 4 13),
    (.eval (.atom (.lit (.record (.int (0)) (.record (.int (0)) (.unit ()))))) (.store (.Owner (4, [])) 14)),
    (.eval (.atom (.move (2, []))) (.store (.Owner (4, [.Snd, .Fst])) 15)),
    (.eval (.atom (.move (4, []))) (.store (.Owner (1, [])) 16)),
    (.fallTo 17),
    (.declare 5 18),
    (.eval (.call 8 [(.lend (.Owner (1, [])))]) (.test 19 33)),
    (.openRegion .block 20),
    (.perform (.watch 4 (1, [.Snd, .Fst]) []) 21),
    (.perform (.watch 5 (1, []) []) 22)]

def code_22 : List Node := [
    (.eval (.call 0 [(.lend (.Owner (1, [])))]) (.test 23 30)),
    (.perform (.last 5) 24),
    (.openRegion .block 25),
    (.eval (.call 7 [(.takeExpr (.call 6 [(.lend (.Owner (1, [.Snd, .Fst])))]))]) (.store (.Owner (5, [])) 26)),
    (.perform (.last 4) 27),
    (.fallTo 28),
    (.perform (.last 4) 29),
    (.fallTo 36),
    (.perform (.last 5) 31),
    (.perform (.last 4) 32),
    (.fallTo 33),
    (.openRegion .block 34),
    (.eval (.atom (.lit (.int (0)))) (.store (.Owner (5, [])) 35)),
    (.fallTo 36),
    (.perform (.last 4) 37),
    (.eval (.atom (.move (5, []))) .give),
    (.openRegion .block 39),
    (.declare 0 40),
    (.eval (.atom (.lit (.int (1)))) (.store (.Owner (0, [])) 41)),
    (.eval (.call 1 [(.lend (.Owner (0, [])))]) (.ignore 42)),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0)))) .give)]

def code_44 : List Node := [
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give)]

def table_0_0 : List Row8 := [
    (((1, [(.record (.int false) (.record (.int false) (.unit false)))]), []), (([], []), [])),
    (((2, [(.record (.int false) (.record (.int false) (.unit false)))]), [((.lOpen .block), [])]), (([], []), [])),
    (((3, [(.record (.int false) (.record (.int false) (.unit false)))]), [((.lOpen .block), [])]), (([], []), []))]

def table_1_0 : List Row8 := [
    (((4, [(.int false), (.record (.int false) (.record (.int false) (.unit false))), (.int false), (.unit false), (.record (.int false) (.record (.int false) (.unit false))), (.int false)]), []), (([], []), [])),
    (((5, [(.int false), (.record (.int false) (.record (.int false) (.unit false))), (.int false), (.unit false), (.record (.int false) (.record (.int false) (.unit false))), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((6, [(.int false), (.record (.int false) (.record (.int false) (.unit false))), (.int false), (.unit false), (.record (.int false) (.record (.int false) (.unit false))), (.int false)]), [((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((7, [(.int false), (.record (.int true) (.record (.int true) (.unit true))), (.int false), (.unit false), (.record (.int false) (.record (.int false) (.unit false))), (.int false)]), [((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((8, [(.int false), (.record (.int true) (.record (.int true) (.unit true))), (.int false), (.unit false), (.record (.int false) (.record (.int false) (.unit false))), (.int false)]), [((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((17, [(.int false), (.record (.int true) (.record (.int true) (.unit true))), (.int false), (.unit false), (.record (.int false) (.record (.int false) (.unit false))), (.int false)]), [((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((9, [(.int false), (.record (.int true) (.record (.int true) (.unit true))), (.int false), (.unit false), (.record (.int false) (.record (.int false) (.unit false))), (.int false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((18, [(.int false), (.record (.int true) (.record (.int true) (.unit true))), (.int false), (.unit false), (.record (.int false) (.record (.int false) (.unit false))), (.int false)]), [((.lOpen .block), [(.retireLocal 5), (.retireLocal 1)])]), (([], []), []))]

def table_1_8 : List Row8 := [
    (((10, [(.int false), (.record (.int true) (.record (.int true) (.unit true))), (.int false), (.unit false), (.record (.int false) (.record (.int false) (.unit false))), (.int false)]), [((.lOpen .block), [(.retireLocal 2)]), ((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((19, [(.int false), (.record (.int true) (.record (.int true) (.unit true))), (.int false), (.unit false), (.record (.int false) (.record (.int false) (.unit false))), (.int false)]), [((.lOpen .block), [(.retireLocal 5), (.retireLocal 1)])]), (([], []), [])),
    (((33, [(.int false), (.record (.int true) (.record (.int true) (.unit true))), (.int false), (.unit false), (.record (.int false) (.record (.int false) (.unit false))), (.int false)]), [((.lOpen .block), [(.retireLocal 5), (.retireLocal 1)])]), (([], []), [])),
    (((11, [(.int false), (.record (.int true) (.record (.int true) (.unit true))), (.int true), (.unit false), (.record (.int false) (.record (.int false) (.unit false))), (.int false)]), [((.lOpen .block), [(.retireLocal 2)]), ((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((20, [(.int false), (.record (.int true) (.record (.int true) (.unit true))), (.int false), (.unit false), (.record (.int false) (.record (.int false) (.unit false))), (.int false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 5), (.retireLocal 1)])]), (([], []), [])),
    (((34, [(.int false), (.record (.int true) (.record (.int true) (.unit true))), (.int false), (.unit false), (.record (.int false) (.record (.int false) (.unit false))), (.int false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 5), (.retireLocal 1)])]), (([], []), [])),
    (((12, [(.int false), (.record (.int true) (.record (.int true) (.unit true))), (.int true), (.unit false), (.record (.int false) (.record (.int false) (.unit false))), (.int false)]), [((.lOpen .block), [(.retireLocal 2)]), ((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((21, [(.int false), (.record (.int true) (.record (.int true) (.unit true))), (.int false), (.unit false), (.record (.int false) (.record (.int false) (.unit false))), (.int false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 5), (.retireLocal 1)])]), (([(4, (.loan (.loc (1, [.Snd, .Fst]))))], [(4, [])]), []))]

def table_1_16 : List Row8 := [
    (((35, [(.int false), (.record (.int true) (.record (.int true) (.unit true))), (.int false), (.unit false), (.record (.int false) (.record (.int false) (.unit false))), (.int true)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 5), (.retireLocal 1)])]), (([], []), [])),
    (((13, [(.int false), (.record (.int true) (.record (.int true) (.unit true))), (.int true), (.unit false), (.record (.int false) (.record (.int false) (.unit false))), (.int false)]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 2)]), ((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((22, [(.int false), (.record (.int true) (.record (.int true) (.unit true))), (.int false), (.unit false), (.record (.int false) (.record (.int false) (.unit false))), (.int false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 5), (.retireLocal 1)])]), (([(4, (.loan (.loc (1, [.Snd, .Fst])))), (5, (.loan (.loc (1, []))))], [(5, []), (4, [])]), [])),
    (((36, [(.int false), (.record (.int true) (.record (.int true) (.unit true))), (.int false), (.unit false), (.record (.int false) (.record (.int false) (.unit false))), (.int true)]), [((.lOpen .block), [(.retireLocal 5), (.retireLocal 1)])]), (([], []), [])),
    (((14, [(.int false), (.record (.int true) (.record (.int true) (.unit true))), (.int true), (.unit false), (.record (.int true) (.record (.int true) (.unit true))), (.int false)]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 2)]), ((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((37, [(.int false), (.record (.int true) (.record (.int true) (.unit true))), (.int false), (.unit false), (.record (.int false) (.record (.int false) (.unit false))), (.int true)]), [((.lOpen .block), [(.retireLocal 5), (.retireLocal 1)])]), (([], []), [])),
    (((15, [(.int false), (.record (.int true) (.record (.int true) (.unit true))), (.int false), (.unit false), (.record (.int true) (.record (.int true) (.unit true))), (.int false)]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 2)]), ((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((16, [(.int false), (.record (.int true) (.record (.int true) (.unit true))), (.int false), (.unit false), (.record (.int false) (.record (.int false) (.unit false))), (.int false)]), [((.lOpen .block), [(.retireLocal 4), (.retireLocal 2)]), ((.lOpen .block), [(.retireLocal 1)])]), (([], []), []))]

def table_2_0 : List Row8 := [
    (((38, [(.int false)]), []), (([], []), [])),
    (((39, [(.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((40, [(.int false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((41, [(.int true)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((42, [(.int true)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), []))]

def table_3_0 : List Row8 := [
    (((43, [(.int false), (.int true)]), []), (([], []), []))]

def table_4_0 : List Row8 := [
    (((44, []), []), (([], []), []))]

def table_5_0 : List Row8 := [
    (((45, [(.int false)]), []), (([], []), []))]

def table_6_0 : List Row8 := [
    (((46, [(.int false)]), []), (([], []), []))]

def table_7_0 : List Row8 := [
    (((47, [(.int true)]), []), (([], []), []))]

def table_8_0 : List Row8 := [
    (((48, [(.record (.int false) (.record (.int false) (.unit false)))]), []), (([], []), []))]

def g : Program :=
  OgData.program [((.mk [(.byMut, (.record (.int ()) (.record (.int ()) (.unit ()))))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 1), ((.mk [(.byBorrow, (.int ()))] (.owned (.int ())) [(.record (.int ()) (.record (.int ()) (.unit ()))), (.int ()), (.unit ()), (.record (.int ()) (.record (.int ()) (.unit ()))), (.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 4), ((.mk [] (.owned (.unit ())) [(.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 38), ((.mk [(.byBorrow, (.int ())), (.byTake, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 43), ((.mk [] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 44), ((.mk [(.byMut, (.int ()))] (.owned (.unit ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 45), ((.mk [(.byBorrow, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 46), ((.mk [(.byTake, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 47), ((.mk [(.byBorrow, (.record (.int ()) (.record (.int ()) (.unit ()))))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 48)]
  (code_0 ++ code_22 ++ code_44)
  [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none]

def ifc : Iface := fun _ => none
def own (_ : Nat) : Option (Nat × Nat) := none
def ph : List (Core2.Definition × Nat) := []
def evidence : List (List Row8) := [
  (table_0_0),
  (table_1_0 ++ table_1_8 ++ table_1_16),
  (table_2_0),
  (table_3_0),
  (table_4_0),
  (table_5_0),
  (table_6_0),
  (table_7_0),
  (table_8_0)]
def main_rows : List Row8 := [(((0, []), []), (([], []), []))]
def start : Facts := []
def result : Ty := .unit ()
def after : Facts := []

theorem verdict : validate11 g ifc own ph evidence 0 start main_rows result after = false := by
  unfold validate11
  exact left (left (left (right (miss 1 (by rfl)))))
end Core0.OgGuardBad

namespace Core0.OgGuardIndexBad
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphCallback GraphHandoff
open OgRows

def code_0 : List Node := [
    (.eval (.call 2 []) .give),
    (.openRegion .block 2),
    (.eval (.call 3 []) (.store (.Via 0 []) 3)),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.openRegion .block 5),
    (.declare 1 6),
    (.eval (.atom (.move (0, []))) (.store (.Owner (1, [])) 7)),
    (.declare 2 8),
    (.eval (.atom (.lit (.int (0)))) (.store (.Owner (2, [])) 9)),
    (.declare 3 10),
    (.perform (.inspect (.copyInt (.Owner (1, [])))) 11),
    (.openRegion .block 12),
    (.perform (.watch 3 (1, []) []) 13),
    (.eval (.call 0 [(.lend (.Owner (1, [])))]) (.test 14 19)),
    (.perform (.last 3) 15),
    (.openRegion .block 16),
    (.eval (.atom (.lit (.int (0)))) (.store (.Owner (3, [])) 17)),
    (.fallTo 18),
    (.fallTo 28),
    (.perform (.last 3) 20),
    (.fallTo 21),
    (.eval (.call 4 [(.lend (.Owner (1, []))), (.takeLiteral (.int (1)))]) (.test 22 25))]

def code_22 : List Node := [
    (.openRegion .block 23),
    (.eval (.atom (.lit (.int (1)))) (.store (.Owner (3, [])) 24)),
    (.fallTo 28),
    (.openRegion .block 26),
    (.eval (.atom (.lit (.int (2)))) (.store (.Owner (3, [])) 27)),
    (.fallTo 28),
    (.eval (.atom (.move (3, []))) .give),
    (.openRegion .block 30),
    (.declare 0 31),
    (.eval (.call 3 []) (.store (.Owner (0, [])) 32)),
    (.eval (.call 5 [(.lend (.Owner (0, []))), (.takeLiteral (.int (1)))]) (.ignore 33)),
    (.eval (.call 1 [(.takeMove (0, []))]) (.ignore 34)),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give)]

def table_0_0 : List Row8 := [
    (((1, [(.int false)]), []), (([], []), [])),
    (((2, [(.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((3, [(.int false)]), [((.lOpen .block), [])]), (([], []), []))]

def table_1_0 : List Row8 := [
    (((4, [(.int true), (.int false), (.int false), (.int false)]), []), (([], []), [])),
    (((5, [(.int true), (.int false), (.int false), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((6, [(.int true), (.int false), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((7, [(.int false), (.int true), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((8, [(.int false), (.int true), (.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1)])]), (([], []), [])),
    (((9, [(.int false), (.int true), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1)])]), (([], []), [])),
    (((10, [(.int false), (.int true), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 1)])]), (([], []), [])),
    (((11, [(.int false), (.int true), (.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 1)])]), (([], []), []))]

def table_1_8 : List Row8 := [
    (((12, [(.int false), (.int true), (.int true), (.int false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 1)])]), (([], []), [])),
    (((13, [(.int false), (.int true), (.int true), (.int false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 2), (.retireLocal 1)])]), (([(3, (.loan (.loc (1, []))))], [(3, [])]), []))]

def table_2_0 : List Row8 := [
    (((29, [(.int false)]), []), (([], []), [])),
    (((30, [(.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((31, [(.int false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((32, [(.int true)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((33, [(.int true)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((34, [(.int false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), []))]

def table_3_0 : List Row8 := [
    (((35, []), []), (([], []), []))]

def table_4_0 : List Row8 := [
    (((36, [(.int false), (.int true)]), []), (([], []), []))]

def table_5_0 : List Row8 := [
    (((37, [(.int false), (.int true)]), []), (([], []), []))]

def g : Program :=
  OgData.program [((.mk [(.byMut, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 1), ((.mk [(.byTake, (.int ()))] (.owned (.int ())) [(.int ()), (.int ()), (.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 4), ((.mk [] (.owned (.unit ())) [(.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 29), ((.mk [] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 35), ((.mk [(.byBorrow, (.int ())), (.byTake, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 36), ((.mk [(.byMut, (.int ())), (.byTake, (.int ()))] (.owned (.unit ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 37)]
  (code_0 ++ code_22)
  [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none]

def ifc : Iface := fun _ => none
def own (_ : Nat) : Option (Nat × Nat) := none
def ph : List (Core2.Definition × Nat) := []
def evidence : List (List Row8) := [
  (table_0_0),
  (table_1_0 ++ table_1_8),
  (table_2_0),
  (table_3_0),
  (table_4_0),
  (table_5_0)]
def main_rows : List Row8 := [(((0, []), []), (([], []), []))]
def start : Facts := []
def result : Ty := .unit ()
def after : Facts := []

theorem verdict : validate11 g ifc own ph evidence 0 start main_rows result after = false := by
  unfold validate11
  exact left (left (left (right (miss 1 (by rfl)))))
end Core0.OgGuardIndexBad

namespace Core0.OgGuardLiveBad
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphCallback GraphHandoff
open OgRows

def code_0 : List Node := [
    (.eval (.call 2 []) .give),
    (.openRegion .block 2),
    (.eval (.call 3 [(.lend (.Via 0 [])), (.takeLiteral (.int (0)))]) (.test 3 11)),
    (.openRegion .block 4),
    (.declare 1 5),
    (.eval (.call 4 []) (.store (.Owner (1, [])) 6)),
    (.eval (.call 5 [(.lend (.Owner (1, [])))]) (.ignore 7)),
    (.declare 2 8),
    (.eval (.atom (.lit (.record (.int (0)) (.record (.int (0)) (.unit ()))))) (.store (.Owner (2, [])) 9)),
    (.eval (.atom (.move (1, []))) (.store (.Owner (2, [.Snd, .Fst])) 10)),
    (.eval (.atom (.move (2, []))) .give),
    (.declare 3 12),
    (.eval (.atom (.lit (.record (.int (1)) (.record (.int (0)) (.unit ()))))) (.store (.Owner (3, [])) 13)),
    (.eval (.atom (.move (3, []))) .give),
    (.openRegion .block 15),
    (.declare 1 16),
    (.eval (.call 0 [(.lend (.Via 0 []))]) (.store (.Owner (1, [])) 17)),
    (.declare 5 18),
    (.eval (.call 8 [(.lend (.Owner (1, [])))]) (.test 19 47)),
    (.openRegion .block 20),
    (.perform (.watch 5 (1, [.Snd, .Fst]) []) 21),
    (.declare 4 22)]

def code_22 : List Node := [
    (.declare 6 23),
    (.openRegion .block 24),
    (.declare 3 25),
    (.eval (.call 7 [(.takeExpr (.call 6 [(.lend (.Owner (1, [.Snd, .Fst])))]))]) (.store (.Owner (3, [])) 26)),
    (.eval (.atom (.lit (.record (.int (1)) (.record (.int (0)) (.unit ()))))) (.store (.Owner (1, [])) 27)),
    (.eval (.atom (.lit (.record (.int (1)) (.record (.int (0)) (.unit ()))))) (.store (.Owner (6, [])) 28)),
    (.fallTo 29),
    (.eval (.call 8 [(.lend (.Owner (6, [])))]) (.test 30 40)),
    (.openRegion .block 31),
    (.perform (.watch 6 (6, []) []) 32),
    (.eval (.call 6 [(.lend (.Owner (1, [.Snd, .Fst])))]) (.test 33 38)),
    (.perform (.last 6) 34),
    (.openRegion .block 35),
    (.eval (.atom (.lit (.int (1)))) (.store (.Owner (4, [])) 36)),
    (.fallTo 37),
    (.fallTo 43),
    (.perform (.last 6) 39),
    (.fallTo 40),
    (.openRegion .block 41),
    (.eval (.atom (.lit (.int (0)))) (.store (.Owner (4, [])) 42)),
    (.fallTo 43),
    (.perform (.last 5) 44)]

def code_44 : List Node := [
    (.eval (.atom (.copyInt (.Owner (4, [])))) (.store (.Owner (5, [])) 45)),
    (.perform (.last 5) 46),
    (.fallTo 50),
    (.openRegion .block 48),
    (.eval (.atom (.lit (.int (0)))) (.store (.Owner (5, [])) 49)),
    (.fallTo 50),
    (.perform (.last 5) 51),
    (.eval (.atom (.move (5, []))) .give),
    (.openRegion .block 53),
    (.declare 0 54),
    (.eval (.atom (.lit (.int (1)))) (.store (.Owner (0, [])) 55)),
    (.eval (.call 1 [(.lend (.Owner (0, [])))]) (.ignore 56)),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give)]

def table_0_0 : List Row8 := [
    (((1, [(.int false), (.int false), (.record (.int false) (.record (.int false) (.unit false))), (.record (.int false) (.record (.int false) (.unit false)))]), []), (([], []), [])),
    (((2, [(.int false), (.int false), (.record (.int false) (.record (.int false) (.unit false))), (.record (.int false) (.record (.int false) (.unit false)))]), [((.lOpen .block), [])]), (([], []), [])),
    (((3, [(.int false), (.int false), (.record (.int false) (.record (.int false) (.unit false))), (.record (.int false) (.record (.int false) (.unit false)))]), [((.lOpen .block), [])]), (([], []), [])),
    (((11, [(.int false), (.int false), (.record (.int false) (.record (.int false) (.unit false))), (.record (.int false) (.record (.int false) (.unit false)))]), [((.lOpen .block), [])]), (([], []), [])),
    (((4, [(.int false), (.int false), (.record (.int false) (.record (.int false) (.unit false))), (.record (.int false) (.record (.int false) (.unit false)))]), [((.lOpen .block), []), ((.lOpen .block), [])]), (([], []), [])),
    (((12, [(.int false), (.int false), (.record (.int false) (.record (.int false) (.unit false))), (.record (.int false) (.record (.int false) (.unit false)))]), [((.lOpen .block), [(.retireLocal 3)])]), (([], []), [])),
    (((5, [(.int false), (.int false), (.record (.int false) (.record (.int false) (.unit false))), (.record (.int false) (.record (.int false) (.unit false)))]), [((.lOpen .block), [(.retireLocal 1)]), ((.lOpen .block), [])]), (([], []), [])),
    (((13, [(.int false), (.int false), (.record (.int false) (.record (.int false) (.unit false))), (.record (.int true) (.record (.int true) (.unit true)))]), [((.lOpen .block), [(.retireLocal 3)])]), (([], []), []))]

def table_0_8 : List Row8 := [
    (((6, [(.int false), (.int true), (.record (.int false) (.record (.int false) (.unit false))), (.record (.int false) (.record (.int false) (.unit false)))]), [((.lOpen .block), [(.retireLocal 1)]), ((.lOpen .block), [])]), (([], []), [])),
    (((7, [(.int false), (.int true), (.record (.int false) (.record (.int false) (.unit false))), (.record (.int false) (.record (.int false) (.unit false)))]), [((.lOpen .block), [(.retireLocal 1)]), ((.lOpen .block), [])]), (([], []), [])),
    (((8, [(.int false), (.int true), (.record (.int false) (.record (.int false) (.unit false))), (.record (.int false) (.record (.int false) (.unit false)))]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1)]), ((.lOpen .block), [])]), (([], []), [])),
    (((9, [(.int false), (.int true), (.record (.int true) (.record (.int true) (.unit true))), (.record (.int false) (.record (.int false) (.unit false)))]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1)]), ((.lOpen .block), [])]), (([], []), [])),
    (((10, [(.int false), (.int false), (.record (.int true) (.record (.int true) (.unit true))), (.record (.int false) (.record (.int false) (.unit false)))]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1)]), ((.lOpen .block), [])]), (([], []), []))]

def table_1_0 : List Row8 := [
    (((14, [(.int false), (.record (.int false) (.record (.int false) (.unit false))), (.unit false), (.int false), (.int false), (.int false), (.record (.int false) (.record (.int false) (.unit false)))]), []), (([], []), [])),
    (((15, [(.int false), (.record (.int false) (.record (.int false) (.unit false))), (.unit false), (.int false), (.int false), (.int false), (.record (.int false) (.record (.int false) (.unit false)))]), [((.lOpen .block), [])]), (([], []), [])),
    (((16, [(.int false), (.record (.int false) (.record (.int false) (.unit false))), (.unit false), (.int false), (.int false), (.int false), (.record (.int false) (.record (.int false) (.unit false)))]), [((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((17, [(.int false), (.record (.int true) (.record (.int true) (.unit true))), (.unit false), (.int false), (.int false), (.int false), (.record (.int false) (.record (.int false) (.unit false)))]), [((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((18, [(.int false), (.record (.int true) (.record (.int true) (.unit true))), (.unit false), (.int false), (.int false), (.int false), (.record (.int false) (.record (.int false) (.unit false)))]), [((.lOpen .block), [(.retireLocal 5), (.retireLocal 1)])]), (([], []), [])),
    (((19, [(.int false), (.record (.int true) (.record (.int true) (.unit true))), (.unit false), (.int false), (.int false), (.int false), (.record (.int false) (.record (.int false) (.unit false)))]), [((.lOpen .block), [(.retireLocal 5), (.retireLocal 1)])]), (([], []), [])),
    (((47, [(.int false), (.record (.int true) (.record (.int true) (.unit true))), (.unit false), (.int false), (.int false), (.int false), (.record (.int false) (.record (.int false) (.unit false)))]), [((.lOpen .block), [(.retireLocal 5), (.retireLocal 1)])]), (([], []), [])),
    (((20, [(.int false), (.record (.int true) (.record (.int true) (.unit true))), (.unit false), (.int false), (.int false), (.int false), (.record (.int false) (.record (.int false) (.unit false)))]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 5), (.retireLocal 1)])]), (([], []), []))]

def table_1_8 : List Row8 := [
    (((48, [(.int false), (.record (.int true) (.record (.int true) (.unit true))), (.unit false), (.int false), (.int false), (.int false), (.record (.int false) (.record (.int false) (.unit false)))]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 5), (.retireLocal 1)])]), (([], []), [])),
    (((21, [(.int false), (.record (.int true) (.record (.int true) (.unit true))), (.unit false), (.int false), (.int false), (.int false), (.record (.int false) (.record (.int false) (.unit false)))]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 5), (.retireLocal 1)])]), (([(5, (.loan (.loc (1, [.Snd, .Fst]))))], [(5, [])]), [])),
    (((49, [(.int false), (.record (.int true) (.record (.int true) (.unit true))), (.unit false), (.int false), (.int false), (.int true), (.record (.int false) (.record (.int false) (.unit false)))]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 5), (.retireLocal 1)])]), (([], []), [])),
    (((22, [(.int false), (.record (.int true) (.record (.int true) (.unit true))), (.unit false), (.int false), (.int false), (.int false), (.record (.int false) (.record (.int false) (.unit false)))]), [((.lOpen .block), [(.retireLocal 4)]), ((.lOpen .block), [(.retireLocal 5), (.retireLocal 1)])]), (([(5, (.loan (.loc (1, [.Snd, .Fst]))))], [(5, [])]), [])),
    (((50, [(.int false), (.record (.int true) (.record (.int true) (.unit true))), (.unit false), (.int false), (.int false), (.int true), (.record (.int false) (.record (.int false) (.unit false)))]), [((.lOpen .block), [(.retireLocal 5), (.retireLocal 1)])]), (([], []), [])),
    (((23, [(.int false), (.record (.int true) (.record (.int true) (.unit true))), (.unit false), (.int false), (.int false), (.int false), (.record (.int false) (.record (.int false) (.unit false)))]), [((.lOpen .block), [(.retireLocal 6), (.retireLocal 4)]), ((.lOpen .block), [(.retireLocal 5), (.retireLocal 1)])]), (([(5, (.loan (.loc (1, [.Snd, .Fst]))))], [(5, [])]), [])),
    (((51, [(.int false), (.record (.int true) (.record (.int true) (.unit true))), (.unit false), (.int false), (.int false), (.int true), (.record (.int false) (.record (.int false) (.unit false)))]), [((.lOpen .block), [(.retireLocal 5), (.retireLocal 1)])]), (([], []), [])),
    (((24, [(.int false), (.record (.int true) (.record (.int true) (.unit true))), (.unit false), (.int false), (.int false), (.int false), (.record (.int false) (.record (.int false) (.unit false)))]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 6), (.retireLocal 4)]), ((.lOpen .block), [(.retireLocal 5), (.retireLocal 1)])]), (([(5, (.loan (.loc (1, [.Snd, .Fst]))))], [(5, [])]), []))]

def table_1_16 : List Row8 := [
    (((25, [(.int false), (.record (.int true) (.record (.int true) (.unit true))), (.unit false), (.int false), (.int false), (.int false), (.record (.int false) (.record (.int false) (.unit false)))]), [((.lOpen .block), [(.retireLocal 3)]), ((.lOpen .block), [(.retireLocal 6), (.retireLocal 4)]), ((.lOpen .block), [(.retireLocal 5), (.retireLocal 1)])]), (([(5, (.loan (.loc (1, [.Snd, .Fst]))))], [(5, [])]), [])),
    (((26, [(.int false), (.record (.int true) (.record (.int true) (.unit true))), (.unit false), (.int true), (.int false), (.int false), (.record (.int false) (.record (.int false) (.unit false)))]), [((.lOpen .block), [(.retireLocal 3)]), ((.lOpen .block), [(.retireLocal 6), (.retireLocal 4)]), ((.lOpen .block), [(.retireLocal 5), (.retireLocal 1)])]), (([(5, (.loan (.loc (1, [.Snd, .Fst]))))], [(5, [])]), []))]

def table_2_0 : List Row8 := [
    (((52, [(.int false)]), []), (([], []), [])),
    (((53, [(.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((54, [(.int false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((55, [(.int true)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((56, [(.int true)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), []))]

def table_3_0 : List Row8 := [
    (((57, [(.int false), (.int true)]), []), (([], []), []))]

def table_4_0 : List Row8 := [
    (((58, []), []), (([], []), []))]

def table_5_0 : List Row8 := [
    (((59, [(.int false)]), []), (([], []), []))]

def table_6_0 : List Row8 := [
    (((60, [(.int false)]), []), (([], []), []))]

def table_7_0 : List Row8 := [
    (((61, [(.int true)]), []), (([], []), []))]

def table_8_0 : List Row8 := [
    (((62, [(.record (.int false) (.record (.int false) (.unit false)))]), []), (([], []), []))]

def g : Program :=
  OgData.program [((.mk [(.byBorrow, (.int ()))] (.owned (.record (.int ()) (.record (.int ()) (.unit ())))) [(.int ()), (.record (.int ()) (.record (.int ()) (.unit ()))), (.record (.int ()) (.record (.int ()) (.unit ())))] .skip (.returnOwned (.atom (.lit (.unit ()))))), 1), ((.mk [(.byBorrow, (.int ()))] (.owned (.int ())) [(.record (.int ()) (.record (.int ()) (.unit ()))), (.unit ()), (.int ()), (.int ()), (.int ()), (.record (.int ()) (.record (.int ()) (.unit ())))] .skip (.returnOwned (.atom (.lit (.unit ()))))), 14), ((.mk [] (.owned (.unit ())) [(.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 52), ((.mk [(.byBorrow, (.int ())), (.byTake, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 57), ((.mk [] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 58), ((.mk [(.byMut, (.int ()))] (.owned (.unit ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 59), ((.mk [(.byBorrow, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 60), ((.mk [(.byTake, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 61), ((.mk [(.byBorrow, (.record (.int ()) (.record (.int ()) (.unit ()))))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 62)]
  (code_0 ++ code_22 ++ code_44)
  [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none]

def ifc : Iface := fun _ => none
def own (_ : Nat) : Option (Nat × Nat) := none
def ph : List (Core2.Definition × Nat) := []
def evidence : List (List Row8) := [
  (table_0_0 ++ table_0_8),
  (table_1_0 ++ table_1_8 ++ table_1_16),
  (table_2_0),
  (table_3_0),
  (table_4_0),
  (table_5_0),
  (table_6_0),
  (table_7_0),
  (table_8_0)]
def main_rows : List Row8 := [(((0, []), []), (([], []), []))]
def start : Facts := []
def result : Ty := .unit ()
def after : Facts := []

theorem verdict : validate11 g ifc own ph evidence 0 start main_rows result after = false := by
  unfold validate11
  exact left (left (left (right (miss 1 (by rfl)))))
end Core0.OgGuardLiveBad

namespace Core0.OgGuardMoveBad
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphCallback GraphHandoff
open OgRows

def code_0 : List Node := [
    (.eval (.call 2 []) .give),
    (.openRegion .block 2),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.openRegion .block 4),
    (.declare 1 5),
    (.eval (.atom (.move (0, []))) (.store (.Owner (1, [])) 6)),
    (.declare 2 7),
    (.eval (.call 3 [(.lend (.Owner (1, [])))]) (.test 8 11)),
    (.openRegion .block 9),
    (.eval (.atom (.lit (.int (0)))) (.store (.Owner (2, [])) 10)),
    (.fallTo 28),
    (.openRegion .block 12),
    (.perform (.watch 2 (1, []) []) 13),
    (.eval (.call 0 [(.takeMove (1, []))]) (.test 14 19)),
    (.perform (.last 2) 15),
    (.openRegion .block 16),
    (.eval (.atom (.lit (.int (1)))) (.store (.Owner (2, [])) 17)),
    (.fallTo 18),
    (.fallTo 28),
    (.perform (.last 2) 20),
    (.fallTo 21),
    (.eval (.call 3 [(.lend (.Owner (1, [])))]) (.test 22 25))]

def code_22 : List Node := [
    (.openRegion .block 23),
    (.eval (.atom (.lit (.int (2)))) (.store (.Owner (2, [])) 24)),
    (.fallTo 28),
    (.openRegion .block 26),
    (.eval (.atom (.lit (.int (3)))) (.store (.Owner (2, [])) 27)),
    (.fallTo 28),
    (.eval (.atom (.move (2, []))) .give),
    (.openRegion .block 30),
    (.declare 0 31),
    (.eval (.atom (.lit (.record (.int (1)) (.record (.int (0)) (.record (.int (1)) (.unit ())))))) (.store (.Owner (0, [])) 32)),
    (.eval (.call 1 [(.takeMove (0, []))]) (.ignore 33)),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.eval (.atom (.lit (.int (0)))) .give)]

def table_0_0 : List Row8 := [
    (((1, [(.record (.int true) (.record (.int true) (.record (.int true) (.unit true))))]), []), (([], []), [])),
    (((2, [(.record (.int true) (.record (.int true) (.record (.int true) (.unit true))))]), [((.lOpen .block), [])]), (([], []), []))]

def table_1_0 : List Row8 := [
    (((3, [(.record (.int true) (.record (.int true) (.record (.int true) (.unit true)))), (.record (.int false) (.record (.int false) (.record (.int false) (.unit false)))), (.int false)]), []), (([], []), [])),
    (((4, [(.record (.int true) (.record (.int true) (.record (.int true) (.unit true)))), (.record (.int false) (.record (.int false) (.record (.int false) (.unit false)))), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((5, [(.record (.int true) (.record (.int true) (.record (.int true) (.unit true)))), (.record (.int false) (.record (.int false) (.record (.int false) (.unit false)))), (.int false)]), [((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((6, [(.record (.int false) (.record (.int false) (.record (.int false) (.unit false)))), (.record (.int true) (.record (.int true) (.record (.int true) (.unit true)))), (.int false)]), [((.lOpen .block), [(.retireLocal 1)])]), (([], []), [])),
    (((7, [(.record (.int false) (.record (.int false) (.record (.int false) (.unit false)))), (.record (.int true) (.record (.int true) (.record (.int true) (.unit true)))), (.int false)]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1)])]), (([], []), [])),
    (((8, [(.record (.int false) (.record (.int false) (.record (.int false) (.unit false)))), (.record (.int true) (.record (.int true) (.record (.int true) (.unit true)))), (.int false)]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1)])]), (([], []), [])),
    (((11, [(.record (.int false) (.record (.int false) (.record (.int false) (.unit false)))), (.record (.int true) (.record (.int true) (.record (.int true) (.unit true)))), (.int false)]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1)])]), (([], []), [])),
    (((9, [(.record (.int false) (.record (.int false) (.record (.int false) (.unit false)))), (.record (.int true) (.record (.int true) (.record (.int true) (.unit true)))), (.int false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 1)])]), (([], []), []))]

def table_1_8 : List Row8 := [
    (((12, [(.record (.int false) (.record (.int false) (.record (.int false) (.unit false)))), (.record (.int true) (.record (.int true) (.record (.int true) (.unit true)))), (.int false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 1)])]), (([], []), [])),
    (((10, [(.record (.int false) (.record (.int false) (.record (.int false) (.unit false)))), (.record (.int true) (.record (.int true) (.record (.int true) (.unit true)))), (.int true)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 1)])]), (([], []), [])),
    (((13, [(.record (.int false) (.record (.int false) (.record (.int false) (.unit false)))), (.record (.int true) (.record (.int true) (.record (.int true) (.unit true)))), (.int false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 2), (.retireLocal 1)])]), (([(2, (.loan (.loc (1, []))))], [(2, [])]), [])),
    (((28, [(.record (.int false) (.record (.int false) (.record (.int false) (.unit false)))), (.record (.int true) (.record (.int true) (.record (.int true) (.unit true)))), (.int true)]), [((.lOpen .block), [(.retireLocal 2), (.retireLocal 1)])]), (([], []), []))]

def table_2_0 : List Row8 := [
    (((29, [(.record (.int false) (.record (.int false) (.record (.int false) (.unit false))))]), []), (([], []), [])),
    (((30, [(.record (.int false) (.record (.int false) (.record (.int false) (.unit false))))]), [((.lOpen .block), [])]), (([], []), [])),
    (((31, [(.record (.int false) (.record (.int false) (.record (.int false) (.unit false))))]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((32, [(.record (.int true) (.record (.int true) (.record (.int true) (.unit true))))]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((33, [(.record (.int false) (.record (.int false) (.record (.int false) (.unit false))))]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), []))]

def table_3_0 : List Row8 := [
    (((34, [(.record (.int false) (.record (.int false) (.record (.int false) (.unit false))))]), []), (([], []), []))]

def g : Program :=
  OgData.program [((.mk [(.byTake, (.record (.int ()) (.record (.int ()) (.record (.int ()) (.unit ())))))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 1), ((.mk [(.byTake, (.record (.int ()) (.record (.int ()) (.record (.int ()) (.unit ())))))] (.owned (.int ())) [(.record (.int ()) (.record (.int ()) (.record (.int ()) (.unit ())))), (.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 3), ((.mk [] (.owned (.unit ())) [(.record (.int ()) (.record (.int ()) (.record (.int ()) (.unit ()))))] .skip (.returnOwned (.atom (.lit (.unit ()))))), 29), ((.mk [(.byBorrow, (.record (.int ()) (.record (.int ()) (.record (.int ()) (.unit ())))))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 34)]
  (code_0 ++ code_22)
  [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none]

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
end Core0.OgGuardMoveBad

namespace Core0.OgGuardSelfBad
open Pilot.Memory Pilot.Ownership CallGraph GraphIndex GraphCallback GraphHandoff
open OgRows

def code_0 : List Node := [
    (.eval (.call 1 []) .give),
    (.openRegion .block 2),
    (.declare 2 3),
    (.eval (.atom (.lit (.int (0)))) (.store (.Owner (2, [.Fst])) 4)),
    (.eval (.call 3 []) (.store (.Owner (2, [.Snd])) 5)),
    (.declare 3 6),
    (.perform (.inspect (.copyInt (.Via 1 []))) 7),
    (.eval (.call 4 [(.lend (.Via 1 [])), (.takeLiteral (.int (1)))]) (.test 8 15)),
    (.openRegion .block 9),
    (.eval (.call 2 [(.takeMove (2, []))]) (.test 10 14)),
    (.openRegion .block 11),
    (.eval (.atom (.lit (.int (1)))) (.store (.Owner (3, [])) 12)),
    (.fallTo 13),
    (.fallTo 18),
    (.fallTo 15),
    (.openRegion .block 16),
    (.eval (.call 6 [(.takeExpr (.call 5 [(.lend (.Owner (2, [.Snd])))]))]) (.store (.Owner (3, [])) 17)),
    (.fallTo 18),
    (.eval (.atom (.move (3, []))) .give),
    (.openRegion .block 20),
    (.declare 0 21),
    (.eval (.call 3 []) (.store (.Owner (0, [])) 22))]

def code_22 : List Node := [
    (.eval (.call 7 [(.lend (.Owner (0, []))), (.takeLiteral (.int (7)))]) (.ignore 23)),
    (.declare 1 24),
    (.eval (.atom (.lit (.int (1)))) (.store (.Owner (1, [])) 25)),
    (.eval (.call 0 [(.lend (.Owner (0, []))), (.lend (.Owner (1, [])))]) (.ignore 26)),
    (.eval (.atom (.lit (.unit ()))) .give),
    (.openRegion .block 28),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.int (0)))) .give),
    (.eval (.atom (.lit (.unit ()))) .give)]

def table_0_0 : List Row8 := [
    (((1, [(.int false), (.int false), (.record (.int false) (.int false)), (.int false)]), []), (([], []), [])),
    (((2, [(.int false), (.int false), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((3, [(.int false), (.int false), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((4, [(.int false), (.int false), (.record (.int true) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((5, [(.int false), (.int false), (.record (.int true) (.int true)), (.int false)]), [((.lOpen .block), [(.retireLocal 2)])]), (([], []), [])),
    (((6, [(.int false), (.int false), (.record (.int true) (.int true)), (.int false)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2)])]), (([], []), [])),
    (((7, [(.int false), (.int false), (.record (.int true) (.int true)), (.int false)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2)])]), (([], []), [])),
    (((8, [(.int false), (.int false), (.record (.int true) (.int true)), (.int false)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2)])]), (([], []), []))]

def table_0_8 : List Row8 := [
    (((15, [(.int false), (.int false), (.record (.int true) (.int true)), (.int false)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2)])]), (([], []), [])),
    (((9, [(.int false), (.int false), (.record (.int true) (.int true)), (.int false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 2)])]), (([], []), [])),
    (((16, [(.int false), (.int false), (.record (.int true) (.int true)), (.int false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 2)])]), (([], []), [])),
    (((10, [(.int false), (.int false), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 2)])]), (([], []), [])),
    (((14, [(.int false), (.int false), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 2)])]), (([], []), [])),
    (((17, [(.int false), (.int false), (.record (.int true) (.int true)), (.int true)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 2)])]), (([], []), [])),
    (((11, [(.int false), (.int false), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), []), ((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 2)])]), (([], []), [])),
    (((15, [(.int false), (.int false), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2)])]), (([], []), []))]

def table_0_16 : List Row8 := [
    (((18, [(.int false), (.int false), (.record (.int true) (.int true)), (.int true)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2)])]), (([], []), [])),
    (((12, [(.int false), (.int false), (.record (.int false) (.int false)), (.int true)]), [((.lOpen .block), []), ((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 2)])]), (([], []), [])),
    (((16, [(.int false), (.int false), (.record (.int false) (.int false)), (.int false)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 2)])]), (([], []), [])),
    (((13, [(.int false), (.int false), (.record (.int false) (.int false)), (.int true)]), [((.lOpen .block), []), ((.lOpen .block), [(.retireLocal 3), (.retireLocal 2)])]), (([], []), [])),
    (((18, [(.int false), (.int false), (.record (.int false) (.int false)), (.int true)]), [((.lOpen .block), [(.retireLocal 3), (.retireLocal 2)])]), (([], []), []))]

def table_1_0 : List Row8 := [
    (((19, [(.int false), (.int false)]), []), (([], []), [])),
    (((20, [(.int false), (.int false)]), [((.lOpen .block), [])]), (([], []), [])),
    (((21, [(.int false), (.int false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((22, [(.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((23, [(.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 0)])]), (([], []), [])),
    (((24, [(.int true), (.int false)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((25, [(.int true), (.int true)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), [])),
    (((26, [(.int true), (.int true)]), [((.lOpen .block), [(.retireLocal 1), (.retireLocal 0)])]), (([], []), []))]

def table_2_0 : List Row8 := [
    (((27, [(.record (.int true) (.int true))]), []), (([], []), [])),
    (((28, [(.record (.int true) (.int true))]), [((.lOpen .block), [])]), (([], []), []))]

def table_3_0 : List Row8 := [
    (((29, []), []), (([], []), []))]

def table_4_0 : List Row8 := [
    (((30, [(.int false), (.int true)]), []), (([], []), []))]

def table_5_0 : List Row8 := [
    (((31, [(.int false)]), []), (([], []), []))]

def table_6_0 : List Row8 := [
    (((32, [(.int true)]), []), (([], []), []))]

def table_7_0 : List Row8 := [
    (((33, [(.int false), (.int true)]), []), (([], []), []))]

def g : Program :=
  OgData.program [((.mk [(.byBorrow, (.int ())), (.byBorrow, (.int ()))] (.owned (.int ())) [(.record (.int ()) (.int ())), (.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 1), ((.mk [] (.owned (.unit ())) [(.int ()), (.int ())] .skip (.returnOwned (.atom (.lit (.unit ()))))), 19), ((.mk [(.byTake, (.record (.int ()) (.int ())))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 27), ((.mk [] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 29), ((.mk [(.byBorrow, (.int ())), (.byTake, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 30), ((.mk [(.byBorrow, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 31), ((.mk [(.byTake, (.int ()))] (.owned (.int ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 32), ((.mk [(.byMut, (.int ())), (.byTake, (.int ()))] (.owned (.unit ())) [] .skip (.returnOwned (.atom (.lit (.unit ()))))), 33)]
  (code_0 ++ code_22)
  [none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none, none]

def ifc : Iface := fun _ => none
def own (_ : Nat) : Option (Nat × Nat) := none
def ph : List (Core2.Definition × Nat) := []
def evidence : List (List Row8) := [
  (table_0_0 ++ table_0_8 ++ table_0_16),
  (table_1_0),
  (table_2_0),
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
  exact left (left (left (right (miss 0 (by rfl)))))
end Core0.OgGuardSelfBad
